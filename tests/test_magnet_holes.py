import math

import pytest
import trimesh
from shapely.geometry import Point, Polygon

from helpers import scad_eval, scad_run, section_polygons, settings

HOLE_AREA = math.pi * 3.25 ** 2          # 6.5 mm hole; the polygon is circumscribed


# --- functions and checks ---

def test_hole_top_and_roof():
    assert scad_eval("gvb_magnet_hole_top(2.4, 0.4, 0.4)") == pytest.approx(2.4)
    assert scad_eval("gvb_magnet_hole_top(2.3, 0.4, 0.4)") == pytest.approx(2.4)   # snapped up
    assert scad_eval("gvb_magnet_roof_top(2.4, 0.4, 0.4)") == pytest.approx(3.6)
    assert scad_eval("gvb_magnet_roof_top(2.4, 0.2, 0.2)") == pytest.approx(3.0)


def test_edge_margin():
    # Foot bottom outline is 35.6 wide (inset 2.95); hole centre 13 mm out.
    assert scad_eval("gvb_magnet_edge_margin(6.5)") == pytest.approx(1.55)


@pytest.mark.parametrize("args", [
    "false, 99, 99, 1.05, 0.4, 0.4, 7.2, true",       # off: no checks
    "true, 6.5, 2.4, 1.05, 0.4, 0.4, 7.2, true",      # defaults, hollow
    "true, 7.5, 4.8, 1.05, 0.4, 0.4, 7.2, true",      # largest that fit, hollow
    "true, 6.5, 6.0, 1.05, 0.4, 0.4, 7.2, false",     # solid feet: roof up to z_floor
    "true, 6.5, 2.4, 0.5, 0.2, 0.2, 7.0, true",       # 0.4 nozzle
])
def test_no_errors(args):
    assert scad_eval(f"gvb_magnet_errors({args})") == []


@pytest.mark.parametrize("args,word,limit", [
    ("true, 7.6, 2.4, 1.05, 0.4, 0.4, 7.2, true", "magnet_diameter", "7.5"),
    ("true, 6.5, 4.9, 1.05, 0.4, 0.4, 7.2, true", "magnet_depth", "4.8"),
    ("true, 6.5, 6.1, 1.05, 0.4, 0.4, 7.2, false", "magnet_depth", "6"),
    ("true, 0, 2.4, 1.05, 0.4, 0.4, 7.2, true", "magnet_diameter", None),
    ("true, 6.5, -1, 1.05, 0.4, 0.4, 7.2, true", "magnet_depth", None),
])
def test_errors(args, word, limit):
    e = scad_eval(f"gvb_magnet_errors({args})")
    assert len(e) == 1 and e[0].startswith("GVB error: ") and word in e[0]
    if limit:
        assert f"use {limit} mm or less" in e[0]


def test_bad_depth_stops_render(tmp_path):
    out = tmp_path / "bad.stl"
    r = scad_run({"magnet_holes": True, "magnet_depth": 5}, out)
    assert r.returncode != 0 and "GVB error: magnet_depth" in r.stderr and not out.exists()


# --- geometry ---

def render(tmp_path, gx, gy, nozzle=0.8, solid=False, u=3, **extra):
    out = tmp_path / f"m{gx}{gy}.stl"
    d = {"grid_x": gx, "grid_y": gy, "height_units": u, "nozzle": nozzle,
         "solid_feet": solid, "magnet_holes": True}
    d.update(extra)
    r = scad_run(d, out)
    assert r.returncode == 0, r.stderr
    return out, settings(r)


def _holes(poly):
    """Interiors of a section that are magnet holes (area close to the 6.5 mm circle)."""
    return [Polygon(i) for i in poly.interiors if abs(Polygon(i).area - HOLE_AREA) < 0.5]


def _expected_centres(gx, gy):
    return sorted((round((i - (gx - 1) / 2) * 42 + sx * 13, 1), round((j - (gy - 1) / 2) * 42 + sy * 13, 1))
                  for i in range(gx) for j in range(gy) for sx in (-1, 1) for sy in (-1, 1))


@pytest.mark.parametrize("gx,gy,nozzle,solid", [
    (1, 1, 0.8, False), (2, 3, 0.8, False), (1, 1, 0.4, False), (2, 1, 0.8, True)])
def test_hole_count_and_position(tmp_path, gx, gy, nozzle, solid):
    out, s = render(tmp_path, gx, gy, nozzle, solid)
    assert s["magnet_holes"] == str(4 * gx * gy)
    first = float(s["first_layer_height"])
    polys = section_polygons(out, first + 0.1)
    assert len(polys) == gx * gy                      # one foot each, below the join
    centres = []
    for p in polys:
        holes = _holes(p)
        assert len(holes) == 4                        # 4 circular holes per foot
        for h in holes:
            # circular: area matches the 6.5 mm circle and its extents are 6.5 across
            b = h.bounds
            assert b[2] - b[0] == pytest.approx(6.5, abs=0.1) and b[3] - b[1] == pytest.approx(6.5, abs=0.1)
            centres.append(tuple(round(c, 1) for c in h.centroid.coords[0]))
    assert sorted(centres) == _expected_centres(gx, gy)
    # the bottom layer: the holes are the only openings, so they open downward
    bottom = section_polygons(out, first / 2)
    assert sum(len(p.interiors) for p in bottom) == 4 * gx * gy


@pytest.mark.parametrize("nozzle", [0.8, 0.4])
def test_roof_and_boss(tmp_path, nozzle):
    out, s = render(tmp_path, 1, 1, nozzle)
    layer = float(s["layer_height"])
    w = float(s["line_width"])
    top = float(s["magnet_depth"])
    roof = float(s["magnet_roof_top"])
    assert top == pytest.approx(2.4) and roof == pytest.approx(top + 3 * layer)
    hole = Point(13, 13)
    below = section_polygons(out, top - layer / 2)[0]
    assert not below.contains(hole)                   # last layer of the hole
    for k in range(3):                                # 3 solid roof layers over the hole
        assert section_polygons(out, top + (k + 0.5) * layer)[0].contains(hole)
    # the boss ends at the roof top: hollow foot above it
    assert not section_polygons(out, roof + layer / 2)[0].contains(hole)
    # boss wall: at least foot_wall_lines (2) lines between each hole and the cavity
    p = section_polygons(out, 1.5)[0]
    cavity = [Polygon(i) for i in p.interiors if Polygon(i).area > 200]
    assert len(cavity) == 1
    for h in _holes(p):
        assert h.distance(cavity[0].exterior) >= 2 * w - 0.05
        # the hole edge stays inside the foot outline with a margin
        assert h.exterior.distance(p.exterior) >= w - 0.05


def test_ceiling_unbroken(tmp_path):
    # The hollow foot's bridged ceiling (the 3 layers under z_floor) stays solid,
    # and just under it the cavity is still one opening.
    out, s = render(tmp_path, 1, 1)
    z_floor, layer = float(s["z_floor"]), float(s["layer_height"])
    assert len(section_polygons(out, z_floor - 2.5 * layer)[0].interiors) == 0
    assert len(section_polygons(out, z_floor - 3.5 * layer)[0].interiors) == 1


@pytest.mark.parametrize("gx,gy,nozzle", [(1, 1, 0.8), (2, 3, 0.8), (1, 1, 0.4), (2, 3, 0.4)])
def test_single_outline_above_floor(tmp_path, gx, gy, nozzle):
    out, s = render(tmp_path, gx, gy, nozzle)
    assert trimesh.load(out).is_watertight
    z_floor, z_top = float(s["z_floor"]), float(s["z_top"])
    ref = None
    for z in [z_floor + 0.1, z_floor + 1, (z_floor + z_top) / 2, z_top - 0.1]:
        polys = section_polygons(out, z)
        assert len(polys) == 1 and len(polys[0].interiors) == 0
        ref = ref or polys[0].area
        assert polys[0].area == pytest.approx(ref, rel=1e-6)


def test_above_floor_unchanged(tmp_path):
    on, s = render(tmp_path, 2, 1)
    off = tmp_path / "off.stl"
    assert scad_run({"grid_x": 2, "grid_y": 1, "height_units": 3}, off).returncode == 0
    z_floor = float(s["z_floor"])
    for z in [z_floor + 0.1, 15.0]:
        a, b = section_polygons(on, z)[0], section_polygons(off, z)[0]
        assert a.symmetric_difference(b).area < 1e-3
    # the only change is in the base: less material (holes) plus bosses
    assert trimesh.load(on).volume != pytest.approx(trimesh.load(off).volume, abs=1)


def test_off_echoes_nothing(tmp_path):
    r = scad_run({}, None)
    assert not any(k.startswith("magnet") for k in settings(r))


def test_with_handles(tmp_path):
    out, _ = render(tmp_path, 1, 1, u=5, handles=True)
    assert trimesh.load(out).is_watertight
    assert len(_holes(section_polygons(out, 0.5)[0])) == 4


def test_with_stacking_lip(tmp_path):
    out, s = render(tmp_path, 1, 1, stacking_lip=True)
    assert s["magnet_holes"] == "4" and "lip_start" in s
    z_floor, z_top = float(s["z_floor"]), float(s["z_top"])
    for z in [z_floor + 0.1, (z_floor + z_top) / 2, z_top - 0.1]:
        assert len(section_polygons(out, z)) == 1     # one outline: the spiral still works
    assert len(_holes(section_polygons(out, float(s["first_layer_height"]) / 2)[0])) == 4
