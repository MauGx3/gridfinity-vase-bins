"""Strength options: ribbed walls, beads, and the separately printed top hoop."""
import math

import pytest
import trimesh
from shapely.geometry import Point

from helpers import scad_eval, scad_run, section_polygons, settings

# Defaults: 0.8 nozzle, w 1.05, 0.4 mm layers; z_floor 7.2, so the strength zone starts at 9.2.
# 4 units: z_top 31.6, rim 5 -> zone top 26.6 (20.6 with the 6 mm hoop).
HALF = 20.75


# --- functions ---

@pytest.mark.parametrize("w,t,expected", [(1.05, 0, 3.15), (0.5, 0, 2.5), (1.3, 0, 2.6), (1.05, 4, 4)])
def test_hoop_thickness(w, t, expected):
    assert scad_eval(f"gvb_hoop_thickness({w}, {t})") == pytest.approx(expected)


def test_zone():
    assert scad_eval("gvb_strength_bottom(7.2)") == pytest.approx(9.2)
    assert scad_eval("gvb_strength_top(31.6, 5)") == pytest.approx(26.6)
    assert scad_eval("gvb_strength_top(31.6, 5, true, 6)") == pytest.approx(20.6)


def test_rib_spots():
    assert scad_eval("gvb_rib_spots(41.5, 10, 2)") == pytest.approx([-10, 0, 10])
    assert scad_eval("gvb_rib_spots(83.5, 10, 2)") == pytest.approx([-30, -20, -10, 0, 10, 20, 30])
    assert scad_eval("gvb_rib_spots(41.5, 30, 2)") == pytest.approx([0])
    assert scad_eval("gvb_rib_spots(18, 10, 2)") == []                 # no straight wall left


def test_beads():
    assert scad_eval("gvb_bead_tops(0, 9.2, 26.6)") == []
    assert scad_eval("gvb_bead_tops(2, 9.2, 40.6)") == pytest.approx([24.9, 40.6])
    pts = scad_eval("gvb_bead_points(1, 9.2, 26.6, 2)")
    assert pts == [pytest.approx(p) for p in ([22.6, 0], [24.6, 2], [26.6, 0])]   # 45 degrees in and out


def test_pocket_and_rib_walls():
    assert scad_eval('gvb_pocket_walls(1, 1, false, "short", false, "front")') == []
    assert scad_eval('gvb_pocket_walls(1, 1, true, "short", true, "front")') == ["front", "left", "right"]
    assert scad_eval('gvb_rib_walls(1, 1, true, "short", true, "front")') == ["back"]
    assert scad_eval('gvb_rib_walls(2, 1, false, "short", true, "back")') == ["front", "left", "right"]
    assert scad_eval('gvb_rib_count(1, 1, false, "short", false, "front", 10, 2)') == 12


def test_min_units():
    mu = "gvb_strength_min_units({}, 1.05, 0.4, 0.4, 7.2)"
    assert scad_eval(mu.format("true, 0, 2, false, 6")) == 3
    assert scad_eval(mu.format("false, 2, 2, false, 6")) == 3
    assert scad_eval(mu.format("false, 1, 2, true, 6")) == 4
    assert scad_eval(mu.format("true, 4, 2, true, 6")) == 6


def _errs(ribs=False, pitch=10, beads=0, d=2, hoop=False, hh=6, ht=0, hc=0.2,
          handles=False, label=False, ld=0, u=4, lip=False):
    b = lambda v: str(v).lower()
    return scad_eval(f"gvb_strength_errors({b(ribs)}, {pitch}, {beads}, {d}, {b(hoop)}, {hh}, {ht}, {hc}, "
                     f"{b(handles)}, {b(label)}, {ld}, {u}, 1.05, 0.4, 0.4, 7.2, lip={b(lip)})")


def test_errors_ok():
    assert _errs(u=2, d=99, pitch=0) == []                         # all off: nothing checked
    assert _errs(ribs=True) == []
    assert _errs(beads=2) == []
    assert _errs(ribs=True, beads=1, hoop=True) == []
    assert _errs(hoop=True, label=True) == []                      # notch 1.2 in a 3.15 hoop
    assert _errs(ribs=True, beads=1, lip=True, handles=True, label=True, u=5) == []


@pytest.mark.parametrize("kwargs,needle", [
    (dict(ribs=True, d=0), "groove_depth"),
    (dict(beads=1, d=5), "groove_depth"),
    (dict(beads=5), "wall_beads"),
    (dict(beads=1.5), "wall_beads"),
    (dict(ribs=True, pitch=4), "rib_pitch"),
    (dict(hoop=True, hh=0), "hoop_height"),
    (dict(hoop=True, ht=0.5), "hoop_thickness"),
    (dict(hoop=True, hc=-0.1), "hoop_clearance"),
    (dict(hoop=True, lip=True), "stacking lip"),
    (dict(hoop=True, handles=True, u=5), "handle"),
    (dict(hoop=True, label=True, ht=2), "notch"),
    (dict(ribs=True, u=2), "height_units 3"),
    (dict(hoop=True, beads=1, u=3), "height_units 4"),
    (dict(ribs=True, beads=4, hoop=True, u=5), "height_units 6"),
])
def test_errors(kwargs, needle):
    e = _errs(**kwargs)
    assert len(e) == 1 and e[0].startswith("GVB error: ") and needle in e[0], e


def test_warnings():
    assert scad_eval("gvb_strength_warnings(true, 2, 2, true, 1.05)") == []
    w = scad_eval("gvb_strength_warnings(true, 0, 0.8, false, 1.05)")
    assert len(w) == 1 and "groove_depth" in w[0]
    w = scad_eval("gvb_strength_warnings(false, 0, 2, true, 1.05)")
    assert len(w) == 1 and "friction" in w[0]


def test_too_short_fails(tmp_path):
    out = tmp_path / "bad.stl"
    r = scad_run({"height_units": 2, "wall_ribs": True}, out)
    assert r.returncode != 0 and "height_units 3" in r.stderr and not out.exists()


def test_off_by_default():
    s = settings(scad_run({}, None))
    for key in ("ribs", "bead_tops", "groove_depth", "hoop_bottom"):
        assert key not in s


def test_echoes():
    s = settings(scad_run({"height_units": 6, "wall_ribs": True, "wall_beads": 2}, None))
    assert s["ribs"] == "12" and s["rib_span"] == "9.2-40.6" and s["bead_tops"] == "24.9,40.6"
    assert s["groove_depth"] == "2"
    s = settings(scad_run({"wall_beads": 1, "top_hoop": True}, None))
    assert s["hoop_bottom"] == "20.6" and s["hoop_thickness"] == "3.15" and s["bead_tops"] == "20.6"


# --- geometry ---

def render(tmp_path, name="b.stl", **defines):
    out = tmp_path / name
    r = scad_run(defines, out)
    assert r.returncode == 0, r.stderr
    return out, settings(r)


CASES = [
    dict(wall_ribs=True),
    dict(wall_beads=2, height_units=5),
    dict(wall_ribs=True, wall_beads=1, top_hoop=True, label=True, height_units=5),
    dict(grid_x=2, wall_ribs=True, wall_beads=1, handles=True, height_units=5),
    dict(wall_ribs=True, wall_beads=1, stacking_lip=True, height_units=5),
    dict(wall_ribs=True, wall_beads=1, nozzle=0.4, groove_depth=1.5),
]


@pytest.mark.parametrize("case", CASES, ids=lambda c: "-".join(f"{k}={v}" for k, v in c.items()))
def test_one_outline_and_45_degrees_above_the_floor(tmp_path, case):
    out, s = render(tmp_path, **case)
    z_floor, z_top = float(s["z_floor"]), float(s["z_top"])
    mesh = trimesh.load(out)
    assert mesh.is_watertight
    n = int((z_top - z_floor) / 0.1)
    for k in range(n):
        z = z_floor + 0.05 + k * 0.1
        polys = section_polygons(out, z) if k == 0 else list(
            mesh.section(plane_origin=[0, 0, z], plane_normal=[0, 0, 1]).to_2D()[0].polygons_full)
        assert len(polys) == 1 and len(polys[0].interiors) == 0, f"z={z}"
    mid_z = mesh.triangles_center[:, 2]
    above = (mid_z > z_floor + 0.02) & (mid_z < z_top - 0.02)
    assert mesh.face_normals[above][:, 2].min() >= -math.sqrt(0.5) - 1e-3
    b = mesh.bounds        # grooves go in, never out
    size_x = 42 * case.get("grid_x", 1) - 0.5
    assert b[1][0] - b[0][0] == pytest.approx(size_x, abs=1e-3)


def test_rib_and_bead_shape_1x1(tmp_path):
    out, _ = render(tmp_path, wall_ribs=True, wall_beads=1)   # zone 9.2-26.6, bead 22.6-26.6
    p = section_polygons(out, 15.0)[0]
    assert not p.contains(Point(HALF - 1.9, 0))       # rib groove on the right wall, 2 mm deep
    assert p.contains(Point(HALF - 2.1, 0))
    assert p.contains(Point(HALF - 0.1, 5))           # flat between ribs (pitch 10, groove 4 wide)
    p = section_polygons(out, 9.7)[0]                 # 0.5 mm above the rib's pointed end
    assert not p.contains(Point(HALF - 0.4, 0)) and p.contains(Point(HALF - 0.6, 0))
    p = section_polygons(out, 24.6)[0]                # bead crease: inset 2 all round
    bx = p.bounds
    assert (bx[2] - bx[0]) / 2 == pytest.approx(HALF - 2, abs=2e-3)
    p = section_polygons(out, 28.0)[0]                # rim zone: full outline
    assert (p.bounds[2] - p.bounds[0]) / 2 == pytest.approx(HALF, abs=1e-3)


def test_bead_stops_at_label(tmp_path):
    out, _ = render(tmp_path, wall_beads=1, label=True)       # label on front (-Y), 25.5 wide
    p = section_polygons(out, 24.6)[0]
    assert p.contains(Point(0, -HALF + 1.5))          # bead filled in behind the 1.2 mm recess
    assert not p.contains(Point(0, -HALF + 1.0))      # the recess itself is still there
    assert not p.contains(Point(16.5, -HALF + 1.5))   # past the label + 3 mm: bead again
    assert not p.contains(Point(HALF - 1.5, 0))       # other walls keep the bead


def test_ribs_skip_pocket_walls(tmp_path):
    out, s = render(tmp_path, wall_ribs=True, label=True, handles=True, height_units=5)
    assert s["ribs"] == "3"                            # back wall only
    p = section_polygons(out, 15.0)[0]
    assert not p.contains(Point(0, HALF - 1.5))        # back wall rib
    assert p.contains(Point(10, -HALF + 0.1))          # front wall: label, no rib at x=10


# --- stacking and the hoop (as printed) ---

def intersect_volume(tmp_path, a, b):
    out = tmp_path / "x.stl"
    r = scad_run({}, out, top=f"intersection() {{ {a} {b} }}")
    assert "ERROR" not in r.stderr, r.stderr
    if not out.exists() or out.stat().st_size == 0:
        return 0.0
    m = trimesh.load(out, force="mesh")
    return 0.0 if m.is_empty else abs(m.volume)


BASE = '1, 1, {u}, 0.8, 0, 0, 0, 2, false, "printed"'


def test_stacking_unchanged_with_ribs_and_beads(tmp_path):
    args = BASE.format(u=4) + ", wall_ribs=true, wall_beads=2"
    pitch = scad_eval("gvb_seat_pitch(4, 1.05, 0.4, 0.4)")
    v = intersect_volume(tmp_path, f"gvb_as_printed({args});",
                         f"translate([0,0,{pitch}]) gvb_as_printed({args});")
    assert v < 0.5


def test_as_printed_follows_the_bead(tmp_path):
    out = tmp_path / "p.stl"
    args = BASE.format(u=4) + ", wall_beads=1"
    assert scad_run({}, out, top=f"gvb_as_printed({args});").returncode == 0
    p = section_polygons(out, 24.6)[0]                 # bead crease
    assert len(p.interiors) == 1
    hole = p.interiors[0].bounds
    assert (hole[2] - hole[0]) / 2 == pytest.approx(HALF - 2 - 1.05, abs=2e-3)


HOOP_CASES = [
    BASE.format(u=4) + ", wall_beads=1, top_hoop=true",
    BASE.format(u=4) + ", wall_ribs=true, top_hoop=true",
    BASE.format(u=5) + ", wall_ribs=true, wall_beads=1, top_hoop=true, label=true",
]


@pytest.mark.parametrize("args", HOOP_CASES)
def test_hoop_fits_and_sits_on_its_seat(tmp_path, args):
    bin_ = f"gvb_as_printed({args});"
    assert intersect_volume(tmp_path, bin_, f"gvb_hoop({args}, in_place=true);") < 0.05
    # pushed 0.5 mm lower it runs into the bead or the rib tops: they hold it up
    assert intersect_volume(tmp_path, bin_, f"translate([0,0,-0.5]) gvb_hoop({args}, in_place=true);") > 0.3


def test_hoop_clears_stacked_bin(tmp_path):
    args = BASE.format(u=4) + ", wall_beads=1, top_hoop=true"
    pitch = scad_eval("gvb_seat_pitch(4, 1.05, 0.4, 0.4)")
    v = intersect_volume(tmp_path, f"gvb_hoop({args}, in_place=true);",
                         f"translate([0,0,{pitch}]) gvb_as_printed({args});")
    assert v < 0.01


def test_hoop_part(tmp_path):
    out, s = render(tmp_path, "h.stl", part="hoop", top_hoop=True, wall_beads=1)
    assert s["part"] == "hoop" and s["hoop_size"] == "39x39" and s["hoop_bottom"] == "20.6"
    mesh = trimesh.load(out)
    assert mesh.is_watertight
    assert mesh.bounds[0][2] == pytest.approx(0) and mesh.bounds[1][2] == pytest.approx(6)
    p = section_polygons(out, 3)
    assert len(p) == 1 and len(p[0].interiors) == 1    # one closed ring
    assert (p[0].bounds[2] - p[0].bounds[0]) == pytest.approx(39, abs=1e-3)
    hole = p[0].interiors[0].bounds
    assert (hole[2] - hole[0]) == pytest.approx(39 - 2 * 3.15, abs=1e-3)


def test_hoop_label_notch(tmp_path):
    out, _ = render(tmp_path, "h.stl", part="hoop", top_hoop=True, wall_beads=1, label=True)
    p = section_polygons(out, 3)[0]
    assert len(p.interiors) == 1
    assert not p.contains(Point(0, -19.5 + 0.6))       # notch on the front, 1.2 mm deep
    assert p.contains(Point(0, -19.5 + 1.8))
    assert p.contains(Point(0, 19.5 - 0.6))            # back: no notch


def test_hoop_errors_and_warning(tmp_path):
    r = scad_run({"part": "hoop", "stacking_lip": True}, tmp_path / "bad.stl")
    assert r.returncode != 0 and "stacking lip" in r.stderr
    r = scad_run({"part": "hoop", "top_hoop": False, "wall_beads": 1}, None)
    assert "top_hoop is off" in r.stderr


# --- with the scoop ---

def test_ribs_skip_the_scoop_wall():
    assert scad_eval('gvb_rib_walls(1, 1, false, "short", false, "front", true, "front")') == \
        ["back", "left", "right"]


@pytest.mark.parametrize("case", [
    dict(scoop=True, wall_ribs=True, wall_beads=2, height_units=5),
    dict(scoop=True, wall_beads=1, top_hoop=True, label=True, label_wall="back", height_units=5),
], ids=["ribs-beads", "hoop-label"])
def test_scoop_one_outline(tmp_path, case):
    test_one_outline_and_45_degrees_above_the_floor(tmp_path, case)


def test_scoop_into_hoop_fails(tmp_path):
    r = scad_run({"scoop": True, "scoop_depth": 7.5, "top_hoop": True, "wall_beads": 1}, tmp_path / "b.stl")
    assert r.returncode != 0 and "rises into the top hoop" in r.stderr


def test_hoop_fits_with_scoop(tmp_path):
    args = BASE.format(u=5) + ", scoop=true, wall_beads=1, top_hoop=true"
    assert intersect_volume(tmp_path, f"gvb_as_printed({args});", f"gvb_hoop({args}, in_place=true);") < 0.05
