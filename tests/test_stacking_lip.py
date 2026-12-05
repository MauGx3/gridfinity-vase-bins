import math

import pytest
import trimesh
from shapely.geometry import Point

from helpers import scad_eval, scad_run, section_polygons, settings

FOOT = [[0, 2.95], [0.8, 2.15], [2.6, 2.15], [4.75, 0]]


# --- functions ---

@pytest.mark.parametrize("u,w,first,layer", [
    (2, 1.05, 0.4, 0.4), (3, 1.05, 0.4, 0.4), (5, 1.05, 0.4, 0.4),    # 0.8 nozzle defaults
    (3, 0.5, 0.2, 0.2), (4, 0.8, 0.3, 0.3), (3, 1.3, 0.4, 0.4),       # 0.4 / 0.6 / 1.0 nozzles
    (7, 0.82, 0.2, 0.4),                                              # odd first layer
])
def test_pitch_exact_and_rim_on_a_layer(u, w, first, layer):
    assert scad_eval(f"gvb_seat_pitch({u}, {w}, {first}, {layer}, true)") == pytest.approx(7 * u, abs=1e-9)
    zt = scad_eval(f"gvb_z_top({u}, {w}, {first}, {layer}, true)")
    k = (zt - first) / layer
    assert k == pytest.approx(round(k), abs=1e-6)                     # on a layer boundary
    assert 7 * u + 4.75 - w - layer < zt <= 7 * u + 4.75 - w + 1e-9   # snapped down, by under a layer


def test_without_lip_pitch_unchanged():
    assert scad_eval("gvb_z_top(3, 1.05, 0.4, 0.4)") == pytest.approx(24.8)
    assert scad_eval("gvb_z_top(3, 1.05, 0.4, 0.4, false)") == pytest.approx(24.8)
    assert scad_eval("gvb_seat_pitch(3, 1.05, 0.4, 0.4)") == pytest.approx(21.1)


@pytest.mark.parametrize("u,w,first,layer", [(3, 1.05, 0.4, 0.4), (2, 0.5, 0.2, 0.2), (4, 1.3, 0.4, 0.4)])
def test_profile_is_the_foot_moved_out_by_w_at_45_degrees(u, w, first, layer):
    prof = scad_eval(f"gvb_lip_profile({u}, {w}, {first}, {layer})")
    s = 7 * u
    assert prof[0] == pytest.approx([s - (2.95 - w), 0])
    for z, inset in prof[1:-1]:                    # foot points below the rim: inset - w
        assert [z - s, inset + w] in [pytest.approx(p) for p in FOOT]
    zt = scad_eval(f"gvb_z_top({u}, {w}, {first}, {layer}, true)")
    assert prof[-1][0] == pytest.approx(zt)
    for (z0, i0), (z1, i1) in zip(prof, prof[1:]):
        assert z1 > z0
        assert abs(i1 - i0) == pytest.approx(0, abs=1e-9) or abs(i1 - i0) == pytest.approx(z1 - z0)
    assert min(i for _, i in prof) >= 0            # never outside the outline


def test_opening_and_start():
    assert scad_eval("gvb_lip_opening(1, 1)") == pytest.approx([35.6, 35.6])
    assert scad_eval("gvb_lip_opening(2, 3)") == pytest.approx([77.6, 119.6])
    assert scad_eval("gvb_lip_z_start(3, 1.05)") == pytest.approx(19.1)


def test_lip_errors():
    assert scad_eval("gvb_lip_errors(false, 3, 2.1, 0.4, 0.4)") == []
    assert scad_eval("gvb_lip_errors(true, 3, 1.05, 0.4, 0.4)") == []
    assert scad_eval("gvb_lip_errors(true, 3, 1.3, 0.4, 0.4)") == []     # 1.0 nozzle auto
    e = scad_eval("gvb_lip_errors(true, 3, 2.1, 0.4, 0.4)")
    assert len(e) == 1 and e[0].startswith("GVB error: ") and "stacking lip" in e[0]


def test_rim_clear_and_handles_with_lip():
    assert scad_eval("gvb_rim_clear(5, 1.05, 0.4, 0.4)") == 5
    # z_top 38.4, lip starts at 33.1, plus the 0.5 mm gap
    assert scad_eval("gvb_rim_clear(5, 1.05, 0.4, 0.4, true)") == pytest.approx(5.8)
    assert scad_eval("gvb_handle_min_units(1.05, 0.4, 0.4, 7.2)") == 4
    assert scad_eval("gvb_handle_min_units(1.05, 0.4, 0.4, 7.2, 2, true)") == 4
    assert scad_eval("gvb_handle_min_units(1.05, 0.4, 0.4, 10.4, 2, true)") == 5   # stub base
    e = scad_eval('gvb_handle_errors(true, "short", 3, 1.05, 0.4, 0.4, 7.2, true)')
    assert len(e) == 1 and "stacking lip" in e[0] and "height_units 4" in e[0]


def test_echoes():
    r = scad_run({"grid_x": 2, "grid_y": 3, "height_units": 3, "stacking_lip": True}, None)
    s = settings(r)
    assert s["stack_pitch"] == "21" and s["lip_start"] == "19.1" and s["lip_opening"] == "77.6x119.6"
    assert s["z_top"] == "24.4"
    off = settings(scad_run({"height_units": 3}, None))
    assert "stack_pitch" not in off and off["z_top"] == "24.8"


def test_too_wide_line_fails(tmp_path):
    out = tmp_path / "bad.stl"
    r = scad_run({"stacking_lip": True, "nozzle": 1.0, "line_width": 2.1}, out)
    assert r.returncode != 0 and "GVB error: " in r.stderr and not out.exists()


# --- geometry ---

def render(tmp_path, name, **defines):
    out = tmp_path / name
    r = scad_run(dict(stacking_lip=True, **defines), out)
    assert r.returncode == 0, r.stderr
    return out, settings(r)


CASES = [
    dict(grid_x=1, grid_y=1, height_units=3),                              # 0.8 nozzle, 0.4 mm layers
    dict(grid_x=2, grid_y=3, height_units=3),
    dict(grid_x=1, grid_y=1, height_units=2, nozzle=0.4),                  # 0.5 wall, 0.2 mm layers
    dict(grid_x=2, grid_y=1, height_units=5, handles=True),
    dict(grid_x=2, grid_y=3, height_units=5, handles=True, handle_ends="long"),
]


@pytest.mark.parametrize("case", CASES, ids=lambda c: "-".join(f"{v}" for v in c.values()))
def test_one_outline_and_45_degrees_above_the_floor(tmp_path, case):
    out, s = render(tmp_path, "b.stl", **case)
    z_floor, z_top = float(s["z_floor"]), float(s["z_top"])
    mesh = trimesh.load(out)
    assert mesh.is_watertight
    n = int((z_top - z_floor) / 0.1)
    for k in range(n):
        z = z_floor + 0.05 + k * 0.1
        sec = mesh.section(plane_origin=[0, 0, z], plane_normal=[0, 0, 1])
        polys = list(sec.to_2D()[0].polygons_full)
        assert len(polys) == 1 and len(polys[0].interiors) == 0, f"z={z}"
    # overhangs: no face above the floor points down more steeply than 45 degrees
    mid_z = mesh.triangles_center[:, 2]
    above = (mid_z > z_floor + 0.02) & (mid_z < z_top - 0.02)
    assert mesh.face_normals[above][:, 2].min() >= -math.sqrt(0.5) - 1e-3


def test_lip_shape_1x1(tmp_path):
    out, s = render(tmp_path, "b.stl", height_units=3)
    w, seat = 1.05, 21.0

    def half_width(z):
        b = section_polygons(out, z)[0].bounds
        return (b[2] - b[0]) / 2

    assert half_width(18.0) == pytest.approx(20.75, abs=1e-3)             # below the lip: full outline
    assert half_width(seat + 0.01) == pytest.approx(20.75 - (2.95 - w) + 0.01, abs=2e-3)   # crease
    assert half_width(seat + 1.7) == pytest.approx(20.75 - (2.15 - w), abs=2e-3)           # vertical part
    assert half_width(float(s["z_top"]) - 0.01) > 20.75 - 0.5                               # back out at the rim


# --- stacking (as printed) ---

def overlap(tmp_path, args, dz, dx=0.0):
    top = f"intersection() {{ gvb_as_printed({args}); translate([{dx},0,{dz}]) gvb_as_printed({args}); }}"
    out = tmp_path / "x.stl"
    r = scad_run({}, out, top=top)
    assert "ERROR" not in r.stderr, r.stderr
    if not out.exists() or out.stat().st_size == 0:
        return 0.0
    m = trimesh.load(out, force="mesh")
    return 0.0 if m.is_empty else abs(m.volume)


LIP3 = '1, 1, 3, 0.8, 0, 0, 0, 2, false, "printed", false, "short", stacking_lip=true'

# The modelled foot is up to GVB_SLICE (0.01 mm) fatter than nominal on its
# chamfers (it is a hull of slabs placed inside each segment), while the lip
# is exact. So the model's feet touch the lip 0.01 mm above the nominal seat.
SLICE = 0.01


def test_as_printed_inner_face_is_the_foot(tmp_path):
    out = tmp_path / "p.stl"
    assert scad_run({}, out, top=f"gvb_as_printed({LIP3});").returncode == 0
    p = section_polygons(out, 21 + 1.7)[0]        # vertical part of the socket
    assert len(p.interiors) == 1
    hole = p.interiors[0].bounds
    assert (hole[2] - hole[0]) / 2 == pytest.approx(20.75 - 2.15, abs=2e-3)


def test_seated_bin_sits_at_7mm_per_unit_without_overlap(tmp_path):
    assert overlap(tmp_path, LIP3, 21 + SLICE) < 0.5
    assert overlap(tmp_path, LIP3, 21) < 2           # only the foot's 0.01 mm hull artefact


def test_lower_seat_would_collide(tmp_path):
    assert overlap(tmp_path, LIP3, 21 - 0.4) > 5


def test_lip_holds_the_bin_sideways(tmp_path):     # a straight rim would let it slide 2+ mm
    assert overlap(tmp_path, LIP3, 21 + 0.05, dx=0.8) > 5


@pytest.mark.slow
def test_handles_and_lip_stack_2x1(tmp_path):
    args = '2, 1, 5, 0.8, 0, 0, 0, 2, false, "printed", true, "short", stacking_lip=true'
    assert overlap(tmp_path, args, 35 + SLICE) < 0.5


def test_handles_with_lip(tmp_path):
    out, s = render(tmp_path, "h.stl", height_units=5, handles=True)
    # z_top 38.4; the lip starts at 33.1, the pocket top at 32.6 (0.5 mm below)
    assert float(s["handle_height"]) == pytest.approx(22) and float(s["handle_depth"]) == pytest.approx(9)
    p = section_polygons(out, 32.0)[0]           # pocket roof, 0.6 mm below its top
    assert not p.contains(Point(20.75 - 0.3, 0)) and p.contains(Point(20.75 - 0.8, 0))
    p = section_polygons(out, 32.8)[0]           # flat band between pocket and lip: full wall
    assert p.contains(Point(20.75 - 0.05, 0))
    args = '1, 1, 5, 0.8, 0, 0, 0, 2, false, "printed", true, "short", stacking_lip=true'
    assert overlap(tmp_path, args, 35 + SLICE) < 0.5


def test_handles_with_lip_4_units_shallower(tmp_path):
    _, s = render(tmp_path, "h4.stl", height_units=4, handles=True)
    # z_top 31.6, lip start 26.1, pocket top 25.6, floor clearance to 9.2
    assert float(s["handle_height"]) == pytest.approx(16.4)
