#!/usr/bin/env python3
"""Estimate print time and filament for plain vase-mode bins.

This is an estimate from the mesh, not a slicer run. For each bin it:

1. renders the STL with the OpenSCAD CLI (same path as the tests), with the
   nozzle's default line width and layer height;
2. cuts the mesh into layers at the echoed layer height;
3. below `z_floor` (the base, printed as normal solid layers) counts the slice
   area as solid plastic; above it (the spiral wall) counts one line of the
   echoed width around the outline;
4. turns plastic into grams and metres of 1.75 mm filament, and into time with
   a simple model built from Bambu Studio's P2S profiles (see SPEEDS below):
   each layer's path length at the profile speed, capped by the filament's
   flow limit and stretched to the minimum layer time. The base's time is then
   scaled by BASE_OVERHEAD, fitted to PrusaSlicer's estimator.

Run from the repo root:

    python scripts/estimate.py                 # writes docs/estimates.csv
    python scripts/estimate.py --markdown      # also prints the README tables

Needs OpenSCAD and the packages in requirements-dev.txt.
"""
import argparse
import csv
import functools
import math
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tests"))

from helpers import scad_run, settings  # noqa: E402

SIZES = [(1, 1), (2, 1), (2, 2), (3, 2), (4, 2), (4, 4)]
NOZZLES = [0.4, 0.6, 0.8, 1.0]
HEIGHTS = [3, 6]          # 6 is the README's reference height; 3 gives the per-unit slope
REFERENCE_HEIGHT = 6

# Bambu PLA Basic (Bambu Studio filament profile for the P2S)
FILAMENT_DENSITY = 1.26   # g/cm3
FILAMENT_DIAMETER = 1.75  # mm
MAX_FLOW = {"standard": 21.0, "high_flow": 40.0}  # mm3/s, filament_max_volumetric_speed
MIN_LAYER_TIME = 4.0      # s, slow_down_layer_time
MIN_SPEED = 20.0          # mm/s, slow_down_min_speed

# Bambu Studio "Standard" process profiles for the P2S (0.20 mm @0.4 nozzle,
# 0.30 mm @0.6, 0.40 mm @0.8). The P2S has no 1.0 mm nozzle profile, so 1.0
# reuses the 0.8 mm speeds. Speeds in mm/s, line widths in mm.
SPEEDS = {
    0.4: dict(wall=200, solid=250, first=105, bridge=50, infill_w=0.42, first_w=0.50),
    0.6: dict(wall=200, solid=250, first=55, bridge=30, infill_w=0.62, first_w=0.62),
    0.8: dict(wall=200, solid=250, first=55, bridge=30, infill_w=0.82, first_w=0.82),
    1.0: dict(wall=200, solid=250, first=55, bridge=30, infill_w=1.02, first_w=1.02),
}


# Multiplier on the base's time for acceleration, short infill lines and
# travel, which the volume model leaves out. Fitted per nozzle and hotend to
# PrusaSlicer 2.7's time estimate with the same P2S speeds, accelerations and
# flow limits (1x1, 2x2 and 4x4 bins agreed within 0.03 of these values). The
# spiral wall needs no correction: it matched PrusaSlicer to within 0.1 min.
BASE_OVERHEAD = {
    "standard": {0.4: 1.68, 0.6: 1.27, 0.8: 1.15, 1.0: 1.17},
    "high_flow": {0.4: 1.68, 0.6: 1.52, 0.8: 1.32, 1.0: 1.29},
}


def bead_area(w, h):
    """Cross-section of one extruded line (rectangle with rounded ends)."""
    return (w - h) * h + math.pi * h * h / 4


def layer_time(length, speed, flow_limit, area):
    """Seconds to extrude `length` mm of line, with flow cap and min layer time."""
    if length <= 0:
        return 0.0
    v = min(speed, flow_limit / area)
    # Cooling slowdown: stretch short layers to MIN_LAYER_TIME, never below MIN_SPEED.
    if length / v < MIN_LAYER_TIME:
        v = max(length / MIN_LAYER_TIME, min(MIN_SPEED, v))
    return length / v


def slices(mesh, z):
    from shapely.geometry import Polygon
    from shapely.ops import unary_union

    section = mesh.section(plane_origin=[0, 0, z], plane_normal=[0, 0, 1])
    if section is None:
        return Polygon()
    import numpy as np

    to_xy = np.eye(4)
    to_xy[2, 3] = -z
    planar, _ = section.to_2D(to_2D=to_xy)
    return unary_union(list(planar.polygons_full))


@functools.lru_cache(maxsize=None)
def render(gx, gy, units, nozzle):
    """Mesh and echoed settings of a plain bin with the nozzle's defaults."""
    import trimesh

    with tempfile.TemporaryDirectory() as tmp:
        stl = Path(tmp) / "bin.stl"
        defines = dict(grid_x=gx, grid_y=gy, height_units=units, nozzle=nozzle)
        result = scad_run(defines, stl)
        if result.returncode != 0 or not stl.exists():
            raise RuntimeError(f"OpenSCAD failed for {defines}:\n{result.stderr}")
        return trimesh.load(stl, force="mesh"), settings(result)


def estimate(gx, gy, units, nozzle, hotend="standard"):
    mesh, s = render(gx, gy, units, nozzle)
    w = float(s["line_width"])
    h = float(s["layer_height"])
    first = float(s["first_layer_height"])
    assert abs(first - h) < 1e-9, "model assumes first layer = layer height"
    base_layers = int(s["bottom_shell_layers"])
    z_top = float(s["z_top"])
    n_layers = round(z_top / h)
    sp = SPEEDS[nozzle]
    q = MAX_FLOW[hotend]

    base_mm3 = wall_mm3 = base_s = wall_s = 0.0
    prev = None
    for i in range(n_layers):
        poly = slices(mesh, (i + 0.5) * h)
        if i < base_layers:
            # Solid layer: area / line width = path length.
            iw = sp["first_w"] if i == 0 else sp["infill_w"]
            a = bead_area(iw, h)
            vol = poly.area * h
            base_mm3 += vol
            if i == 0:
                base_s += layer_time(vol / a, sp["first"], q, a)
                prev = poly
                continue
            # Area not over the layer below is bridged (the hollow feet's ceiling).
            bridged = poly.difference(prev.buffer(iw / 2)).area
            path_b = bridged * h / a
            path_s = (poly.area - bridged) * h / a
            t = layer_time(path_s, sp["solid"], q, a) if path_s > 0 else 0.0
            t += path_b / min(sp["bridge"], q / a)
            base_s += max(t, MIN_LAYER_TIME)
            prev = poly
        else:
            # Spiral wall: one line along the outline, centred w/2 inside it.
            path = poly.buffer(-w / 2).exterior.length if poly.geom_type == "Polygon" else sum(
                p.buffer(-w / 2).exterior.length for p in poly.geoms)
            a = bead_area(w, h)
            wall_mm3 += path * a
            wall_s += layer_time(path, sp["wall"], q, a)

    base_s *= BASE_OVERHEAD[hotend][nozzle]
    mm3 = base_mm3 + wall_mm3
    return dict(
        size=f"{gx}x{gy}",
        height_units=units,
        nozzle=nozzle,
        hotend=hotend,
        line_width=w,
        layer_height=h,
        bottom_shell_layers=base_layers,
        layers=n_layers,
        base_min=round(base_s / 60, 1),
        wall_min=round(wall_s / 60, 1),
        total_min=round((base_s + wall_s) / 60, 1),
        filament_mm3=round(mm3),
        filament_g=round(mm3 / 1000 * FILAMENT_DENSITY, 1),
        filament_m=round(mm3 / (math.pi * (FILAMENT_DIAMETER / 2) ** 2) / 1000, 2),
    )


FIELDS = ["size", "height_units", "nozzle", "hotend", "line_width", "layer_height",
          "bottom_shell_layers", "layers", "base_min", "wall_min", "total_min",
          "filament_mm3", "filament_g", "filament_m"]


def fmt_time(minutes):
    m = round(float(minutes))
    return f"{m // 60} h {m % 60:02d} min" if m >= 60 else f"{m} min"


def _cell(s):
    return s.replace("x", "×")


def markdown(rows):
    """The README's tables: standard hotend in full, per height unit, high-flow times."""
    by = {(r["size"], int(r["height_units"]), float(r["nozzle"]), r["hotend"]): r for r in rows}
    sizes = [f"{x}x{y}" for x, y in SIZES]
    head = "| Bin | " + " | ".join(f"{n} mm" for n in NOZZLES) + " |"
    sep = "|---|" + "---:|" * len(NOZZLES)
    ref, lo = REFERENCE_HEIGHT, min(HEIGHTS)

    out = ["Standard hotend, bins 6 units (42 mm) tall: time · grams · metres", "", head, sep]
    for s in sizes:
        cells = [f"{fmt_time(r['total_min'])} · {float(r['filament_g']):.0f} g · "
                 f"{float(r['filament_m']):.1f} m"
                 for r in (by[(s, ref, n, "standard")] for n in NOZZLES)]
        out.append(f"| {_cell(s)} | " + " | ".join(cells) + " |")

    out += ["", "Each extra height unit (7 mm) adds, standard hotend:", "", head, sep]
    for s in sizes:
        cells = []
        for n in NOZZLES:
            a, b = by[(s, lo, n, "standard")], by[(s, ref, n, "standard")]
            d = {k: (float(b[k]) - float(a[k])) / (ref - lo)
                 for k in ("total_min", "filament_g", "filament_m")}
            cells.append(f"{d['total_min']:.1f} min · {d['filament_g']:.1f} g · "
                         f"{d['filament_m']:.2f} m")
        out.append(f"| {_cell(s)} | " + " | ".join(cells) + " |")

    out += ["", "High-flow hotend, 6 units tall: time (filament is the same as above)", "",
            head, sep]
    for s in sizes:
        cells = [fmt_time(by[(s, ref, n, "high_flow")]["total_min"]) for n in NOZZLES]
        out.append(f"| {_cell(s)} | " + " | ".join(cells) + " |")
    return "\n".join(out)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--out", default=str(ROOT / "docs" / "estimates.csv"))
    ap.add_argument("--markdown", action="store_true", help="print the README tables")
    ap.add_argument("--from-csv", action="store_true",
                    help="skip rendering; print tables from the existing CSV")
    args = ap.parse_args()

    if args.from_csv:
        with open(args.out, newline="") as f:
            rows = list(csv.DictReader(f))
    else:
        rows = []
        for hotend in MAX_FLOW:
            for gx, gy in SIZES:
                for units in HEIGHTS:
                    for n in NOZZLES:
                        r = estimate(gx, gy, units, n, hotend)
                        rows.append(r)
                        print(",".join(str(r[k]) for k in FIELDS), file=sys.stderr)
        Path(args.out).parent.mkdir(parents=True, exist_ok=True)
        with open(args.out, "w", newline="") as f:
            wr = csv.DictWriter(f, fieldnames=FIELDS, lineterminator="\n")
            wr.writeheader()
            wr.writerows(rows)
    if args.markdown:
        print(markdown(rows))


if __name__ == "__main__":
    main()
