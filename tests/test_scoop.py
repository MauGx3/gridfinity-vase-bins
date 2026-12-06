"""Scoop: one wall starts inset at the floor and curves up to the full outline."""
import math

import numpy as np
import pytest
import trimesh
from shapely.geometry import Point

from helpers import scad_eval, scad_run, section_polygons, settings

RISE = 2 * math.sqrt(2) - 1      # rise per mm of depth


# --- functions ---

def test_rise():
    assert scad_eval("gvb_scoop_rise(5)") == pytest.approx(5 * RISE)


def test_inset_profile():
    d = 6
    c = d * (math.sqrt(2) - 1)                      # top of the 45 degree chamfer
    assert scad_eval(f"gvb_scoop_inset({d}, 0)") == pytest.approx(d)
    assert scad_eval(f"gvb_scoop_inset({d}, 1)") == pytest.approx(d - 1)          # chamfer
    assert scad_eval(f"gvb_scoop_inset({d}, {c})") == pytest.approx(d - c)
    assert scad_eval(f"gvb_scoop_inset({d}, {d * RISE})") == pytest.approx(0)
    assert scad_eval(f"gvb_scoop_inset({d}, 50)") == 0
    # never flatter than 45 degrees: the inset drops at most dt per dt
    ts = [i * 0.25 for i in range(int(d * RISE / 0.25) + 2)]
    s = scad_eval("[" + ", ".join(f"gvb_scoop_inset({d}, {t})" for t in ts) + "]")
    for a, b in zip(s, s[1:]):
        assert 0 <= a - b <= 0.25 + 1e-9


@pytest.mark.parametrize("wall,axis", [("front", "y"), ("back", "y"), ("left", "x"), ("right", "x")])
def test_axis(wall, axis):
    assert scad_eval(f'gvb_scoop_axis("{wall}")') == axis


# 0.8 nozzle defaults: w 1.05, 0.4 mm layers, z_floor 7.2.
@pytest.mark.parametrize("u,z_top,depth", [
    (2, 17.6, 1.8),        # rim space 5.4 -> a third
    (3, 24.8, 4.2),
    (4, 31.6, 6.46),       # rise 11.8 mm
    (5, 38.8, 7.5),        # capped: rise 13.7 mm
    (8, 59.6, 7.5),
])
def test_auto_depth(u, z_top, depth):
    assert scad_eval(f"gvb_z_top({u}, 1.05, 0.4, 0.4)") == pytest.approx(z_top)
    d = scad_eval(f'gvb_scoop_depth(1, 1, "front", 0, 7.2, {z_top}, false)')
    assert d == pytest.approx(depth)
    assert 7.2 + d * RISE <= z_top - 5 + 1e-9        # never into the rim clearance


def test_auto_depth_below_same_wall_pockets():
    # 5 units: pocket 22 tall from z 11.8, so the scoop may rise 4.6 mm
    assert scad_eval('gvb_scoop_room(7.2, 38.8, true)') == pytest.approx(4.6)
    assert scad_eval('gvb_scoop_depth(1, 1, "front", 0, 7.2, 38.8, true)') == pytest.approx(2.51)
    assert scad_eval('gvb_scoop_depth(1, 1, "front", 0, 7.2, 45.6, true)') == pytest.approx(6.23)


def test_explicit_depth_wins():
    assert scad_eval('gvb_scoop_depth(1, 1, "front", 3, 7.2, 31.6, false)') == 3


def test_clash():
    # 1x1: short = X walls, long = Y walls
    assert scad_eval('gvb_scoop_handle_clash(1, 1, "front", true, "long")') is True
    assert scad_eval('gvb_scoop_handle_clash(1, 1, "front", true, "short")') is False
    assert scad_eval('gvb_scoop_handle_clash(1, 1, "left", true, "short")') is True
    assert scad_eval('gvb_scoop_handle_clash(1, 1, "left", false, "short")') is False


ERR = 'gvb_scoop_errors(true, "{wall}", {d}, {gx}, {gy}, {u}, {h}, "{ends}", 1.05, 0.4, 0.4, 7.2)'


def errors(wall="front", d=0, gx=1, gy=1, u=4, h="false", ends="short"):
    return scad_eval(ERR.format(wall=wall, d=d, gx=gx, gy=gy, u=u, h=h, ends=ends))


def test_errors_none_when_ok():
    assert scad_eval('gvb_scoop_errors(false, "x", -1, 1, 1, 2, true, "long", 1.05, 0.4, 0.4, 7.2)') == []
    assert errors() == []
    assert errors(u=2) == []
    assert errors(d=10) == []
    assert errors(u=5, h="true", ends="long") == []          # pocket above the scoop
    assert errors(u=4, h="true", ends="short") == []         # pockets on the other walls


def test_error_bad_wall():
    e = errors(wall="top")
    assert len(e) == 1 and e[0].startswith("GVB error: ") and "scoop_wall" in e[0]


def test_error_too_deep():
    e = errors(d=11)                                        # rim space 19.4 / 1.83 = 10.61
    assert len(e) == 1 and e[0].startswith("GVB error: ") and "10.61" in e[0]
    e = errors(d=14, u=10)                                  # a third of 41.5 = 13.83
    assert len(e) == 1 and "13.83" in e[0]


def test_error_clash_with_handles():
    e = errors(u=4, h="true", ends="long")                  # pocket fills the wall
    assert len(e) == 1 and e[0].startswith("GVB error: ")
    assert "handle" in e[0] and "height_units 5" in e[0]
    e = errors(d=4, u=5, h="true", ends="long")             # explicit depth too big under the pocket
    assert len(e) == 1 and "handle" in e[0] and "2.51" in e[0]


# --- geometry ---

def render(tmp_path, name="b.stl", **defs):
    out = tmp_path / name
    r = scad_run(dict(defs), out)
    assert r.returncode == 0, r.stderr
    return out, settings(r)


def inset_at(polys, wall, half):
    b = polys[0].bounds        # minx, miny, maxx, maxy
    return {"front": b[1] + half[1], "back": half[1] - b[3],
            "left": b[0] + half[0], "right": half[0] - b[2]}[wall]


def check_one_outline(out, z_floor, z_top, step=0.4):
    for z in np.arange(z_floor + 0.05, z_top - 0.05, step):
        polys = section_polygons(out, z)
        assert len(polys) == 1, f"{len(polys)} outlines at z={z}"
        assert len(polys[0].interiors) == 0, f"hole at z={z}"


@pytest.mark.parametrize("gx,gy,u,wall,nozzle", [
    (1, 1, 4, "front", 0.8),
    (2, 3, 4, "front", 0.8),
    (2, 3, 3, "left", 0.8),
    (1, 1, 2, "back", 0.8),
    (2, 3, 5, "right", 0.4),
])
def test_one_outline_and_depth(tmp_path, gx, gy, u, wall, nozzle):
    out, s = render(tmp_path, grid_x=gx, grid_y=gy, height_units=u, nozzle=nozzle,
                    scoop=True, scoop_wall=wall)
    zf, zt, d = float(s["z_floor"]), float(s["z_top"]), float(s["scoop_depth"])
    m = trimesh.load(out)
    assert m.is_watertight
    assert m.extents == pytest.approx([42 * gx - 0.5, 42 * gy - 0.5, zt], abs=0.01)   # base stays full size
    check_one_outline(out, zf, zt)
    half = ((42 * gx - 0.5) / 2, (42 * gy - 0.5) / 2)
    assert inset_at(section_polygons(out, zf + 0.05), wall, half) == pytest.approx(d - 0.05, abs=0.02)
    assert inset_at(section_polygons(out, zf + d * RISE + 0.1), wall, half) == pytest.approx(0, abs=1e-3)
    assert inset_at(section_polygons(out, zf - 0.1), wall, half) == pytest.approx(0, abs=1e-3)   # base


def test_slope_never_flatter_than_45(tmp_path):
    out, s = render(tmp_path, height_units=6, scoop=True, scoop_depth=10)
    zf, d = float(s["z_floor"]), float(s["scoop_depth"])
    dz = 0.1
    zs = np.arange(zf + 0.02, zf + d * RISE + 0.5, dz)
    insets = [inset_at(section_polygons(out, z), "front", (20.75, 20.75)) for z in zs]
    assert insets[0] == pytest.approx(d - 0.02, abs=0.02)
    for a, b in zip(insets, insets[1:]):
        assert -1e-3 <= a - b <= dz + 1e-3       # only grows outward, at most dz per dz
    # and the arc really curves: the top half of the rise moves the wall much less than the bottom half
    mid = len(insets) // 2
    assert insets[0] - insets[mid] > 2 * (insets[mid] - insets[-1])


def test_scoop_off_unchanged(tmp_path):
    # Same volume as pinned in test_handles (main 4bb06b7) with the scoop off but its
    # other parameters set: the default path must ignore them.
    out = tmp_path / "base.stl"
    r = scad_run({"grid_x": 2, "grid_y": 1, "height_units": 5, "layer_height": 0.3,
                  "scoop": False, "scoop_wall": "left", "scoop_depth": 5}, out)
    assert r.returncode == 0 and "scoop_depth" not in settings(r)
    assert trimesh.load(out).volume == pytest.approx(120183.78, abs=0.05)


def test_with_handles_on_other_walls(tmp_path):
    out, s = render(tmp_path, height_units=5, scoop=True, handles=True, handle_ends="short")
    zf, zt = float(s["z_floor"]), float(s["z_top"])
    assert float(s["scoop_depth"]) == pytest.approx(7.5)
    check_one_outline(out, zf, zt)


def test_with_handles_on_same_wall(tmp_path):
    out, s = render(tmp_path, height_units=6, scoop=True, handles=True, handle_ends="long")
    zf, zt, d = float(s["z_floor"]), float(s["z_top"]), float(s["scoop_depth"])
    assert d == pytest.approx(6.23)
    check_one_outline(out, zf, zt)
    pocket_bottom = zt - 5 - float(s["handle_height"])
    assert zf + d * RISE <= pocket_bottom + 1e-6
    # between the scoop's top and the pocket the front wall is at full size
    gap = section_polygons(out, (zf + d * RISE + pocket_bottom) / 2)
    assert inset_at(gap, "front", (20.75, 20.75)) == pytest.approx(0, abs=1e-3)


@pytest.mark.parametrize("defs,needle", [
    ({"height_units": 4, "scoop": True, "handles": True, "handle_ends": "long"}, "height_units 5"),
    ({"height_units": 4, "scoop": True, "scoop_depth": 12}, "scoop_depth"),
    ({"scoop": True, "scoop_wall": "top"}, "scoop_wall"),
])
def test_bad_inputs_fail(tmp_path, defs, needle):
    out = tmp_path / "bad.stl"
    r = scad_run(defs, out)
    assert r.returncode != 0 and "GVB error: " in r.stderr and needle in r.stderr and not out.exists()


def test_stacking_unchanged_with_scoop(tmp_path):
    args = '1, 1, 3, 0.8, 0, 0, 0, 2, false, "printed", scoop=true, scoop_wall="front", scoop_depth=0'
    pitch = scad_eval("gvb_seat_pitch(3, 1.05, 0.4, 0.4)")
    out = tmp_path / "x.stl"
    r = scad_run({}, out, top=f"intersection() {{ gvb_as_printed({args}); "
                              f"translate([0,0,{pitch}]) gvb_as_printed({args}); }}")
    assert "ERROR" not in r.stderr, r.stderr
    vol = 0.0 if (not out.exists() or out.stat().st_size == 0) \
        else abs(trimesh.load(out, force="mesh").volume)
    assert vol < 0.5


def test_as_printed_follows_scoop(tmp_path):
    out = tmp_path / "p.stl"
    r = scad_run({}, out, top='gvb_as_printed(1, 1, 4, 0.8, 0, 0, 0, 2, false, "printed", '
                              'scoop=true, scoop_wall="front", scoop_depth=0);')
    assert r.returncode == 0, r.stderr
    p = section_polygons(out, 7.2 + 1)[0]      # inset 5.46 at 1 mm up
    assert len(p.interiors) == 1
    assert p.bounds[1] == pytest.approx(-20.75 + 5.46, abs=0.02)
    hole = p.interiors[0].bounds
    assert hole[1] == pytest.approx(-20.75 + 5.46 + 1.05, abs=0.02)   # wall of width w follows the scoop


# --- with the stacking lip ---
# 0.8 nozzle defaults with the lip: rim clearance gvb_rim_clear() (lip start - 0.5).

LIP = "1.05, 0.4, 0.4, 7.2, true"


@pytest.mark.parametrize("u,depth,plain", [(3, 3.8, 4.2), (4, 6.13, 6.46), (5, 7.5, 7.5)])
def test_lip_auto_depth_shrinks(u, depth, plain):
    zt = scad_eval(f"gvb_z_top({u}, 1.05, 0.4, 0.4, true)")
    rim = scad_eval(f"gvb_rim_clear({u}, 1.05, 0.4, 0.4, true)")
    d = scad_eval(f'gvb_scoop_depth(1, 1, "front", 0, 7.2, {zt}, false, {rim})')
    assert d == pytest.approx(depth)
    assert d <= plain
    lip_start = scad_eval(f"gvb_lip_z_start({u}, 1.05)")
    assert 7.2 + d * RISE <= zt - rim + 1e-9 < lip_start      # below the lip


def test_lip_errors():
    e = scad_eval(f'gvb_scoop_errors(true, "front", 0, 1, 1, 2, false, "short", {LIP})')
    assert len(e) == 1 and "stacking lip" in e[0] and "height_units 3" in e[0]
    e = scad_eval(f'gvb_scoop_errors(true, "front", 11, 1, 1, 4, false, "short", {LIP})')
    assert len(e) == 1 and "stacking lip" in e[0] and "10.06" in e[0]      # 18.4 / 1.83
    assert scad_eval(f'gvb_scoop_errors(true, "front", 10, 1, 1, 4, false, "short", {LIP})') == []


@pytest.mark.parametrize("gx,gy,u,wall", [(1, 1, 4, "front"), (2, 1, 3, "right")])
def test_with_stacking_lip(tmp_path, gx, gy, u, wall):
    out, s = render(tmp_path, grid_x=gx, grid_y=gy, height_units=u, scoop=True, scoop_wall=wall,
                    stacking_lip=True)
    zf, zt, d = float(s["z_floor"]), float(s["z_top"]), float(s["scoop_depth"])
    lip_start = float(s["lip_start"])
    plain = scad_eval(f'gvb_scoop_depth({gx}, {gy}, "{wall}", 0, 7.2, gvb_z_top({u}, 1.05, 0.4, 0.4), false)')
    assert d < plain                                  # auto depth shrank for the lip
    assert zf + d * RISE < lip_start - 0.5 + 1e-6
    assert trimesh.load(out).is_watertight
    check_one_outline(out, zf, zt)
    half = ((42 * gx - 0.5) / 2, (42 * gy - 0.5) / 2)
    dz = 0.1
    zs = np.arange(zf + 0.02, zf + d * RISE + 0.5, dz)
    insets = [inset_at(section_polygons(out, z), wall, half) for z in zs]
    assert insets[0] == pytest.approx(d - 0.02, abs=0.02)
    for a, b in zip(insets, insets[1:]):
        assert -1e-3 <= a - b <= dz + 1e-3            # never flatter than 45 degrees
    # the lip is still there: 1.5 mm above its start the outline is 1.5 mm in on every side
    b = section_polygons(out, lip_start + 1.5)[0].bounds
    assert b == pytest.approx([-half[0] + 1.5, -half[1] + 1.5, half[0] - 1.5, half[1] - 1.5], abs=0.02)


def test_lip_as_printed_follows_scoop(tmp_path):
    out = tmp_path / "p.stl"
    r = scad_run({}, out, top='gvb_as_printed(1, 1, 4, 0.8, 0, 0, 0, 2, false, "printed", '
                              'stacking_lip=true, scoop=true, scoop_wall="front", scoop_depth=0);')
    assert r.returncode == 0, r.stderr
    p = section_polygons(out, 7.2 + 1)[0]      # depth 6.13: inset 5.13 at 1 mm up
    assert len(p.interiors) == 1
    assert p.bounds[1] == pytest.approx(-20.75 + 5.13, abs=0.02)
    assert p.interiors[0].bounds[1] == pytest.approx(-20.75 + 5.13 + 1.05, abs=0.02)


# --- with the label recess ---

LABEL = '1.05, 0.4, 0.4, 7.2, false, true, "{lw}", {lh}, 0'


def test_label_same_wall_room():
    # 4 units: rim space 19.4, label opening 14.9 -> the scoop may rise 4.5 mm
    assert scad_eval("gvb_scoop_label_above(\"front\", true, \"front\", 12, 0, 1.05)") == pytest.approx(14.9)
    assert scad_eval("gvb_scoop_label_above(\"front\", true, \"back\", 12, 0, 1.05)") == 0
    assert scad_eval("gvb_scoop_label_above(\"front\", false, \"front\", 12, 0, 1.05)") == 0
    assert scad_eval('gvb_scoop_room(7.2, 31.6, false, 5, 14.9)') == pytest.approx(4.5)
    assert scad_eval('gvb_scoop_depth(1, 1, "front", 0, 7.2, 31.6, false, 5, 14.9)') == pytest.approx(2.46)


def test_label_errors():
    ok = scad_eval('gvb_scoop_errors(true, "front", 0, 1, 1, 4, false, "short", ' + LABEL.format(lw="front", lh=12) + ')')
    assert ok == []
    # a 14 mm label fits on its own at 4 units, but then the scoop doesn't
    e = scad_eval('gvb_scoop_errors(true, "front", 0, 1, 1, 4, false, "short", ' + LABEL.format(lw="front", lh=14) + ')')
    assert scad_eval('gvb_label_errors(true, "front", 14, 0, 0, false, "short", 1, 1, 4, 1.05, 0.4, 0.4, 7.2)') == []
    assert len(e) == 1 and e[0].startswith("GVB error: ")
    assert "label" in e[0] and "front" in e[0] and "height_units 5" in e[0]
    e = scad_eval('gvb_scoop_errors(true, "front", 4, 1, 1, 4, false, "short", ' + LABEL.format(lw="front", lh=12) + ')')
    assert len(e) == 1 and "label" in e[0] and "2.46" in e[0]
    # on another wall the label doesn't limit the scoop
    assert scad_eval('gvb_scoop_errors(true, "front", 0, 1, 1, 4, false, "short", '
                     + LABEL.format(lw="back", lh=14) + ')') == []


def test_label_same_wall_both_fit(tmp_path):
    out, s = render(tmp_path, height_units=4, scoop=True, label=True, label_wall="front")
    zf, zt, d = float(s["z_floor"]), float(s["z_top"]), float(s["scoop_depth"])
    assert d == pytest.approx(2.46)
    assert trimesh.load(out).is_watertight
    check_one_outline(out, zf, zt)
    recess_bottom = zt - 5 - float(s["label_recess_height"])
    assert zf + d * RISE <= recess_bottom + 1e-6       # label at the top, scoop below it
    gap = section_polygons(out, (zf + d * RISE + recess_bottom) / 2)
    assert inset_at(gap, "front", (20.75, 20.75)) == pytest.approx(0, abs=1e-3)
    # the recess is there (front face pushed in at the label's middle)
    mid = section_polygons(out, recess_bottom + float(s["label_recess_height"]) / 2)[0]
    assert mid.exterior.distance(Point(0, -20.75)) == pytest.approx(float(s["label_depth"]), abs=0.02)
    assert inset_at(section_polygons(out, zf + 0.05), "front", (20.75, 20.75)) == pytest.approx(d - 0.05, abs=0.02)


def test_label_same_wall_too_short_stops_render(tmp_path):
    out = tmp_path / "bad.stl"
    r = scad_run({"height_units": 4, "scoop": True, "label": True, "label_wall": "front", "label_height": 14}, out)
    assert r.returncode != 0 and "GVB error: " in r.stderr and "label recess" in r.stderr
    assert "height_units 5" in r.stderr and not out.exists()


def test_label_other_wall(tmp_path):
    out, s = render(tmp_path, height_units=4, scoop=True, label=True, label_wall="back")
    zf, zt = float(s["z_floor"]), float(s["z_top"])
    assert float(s["scoop_depth"]) == pytest.approx(6.46)         # unchanged by the label
    assert trimesh.load(out).is_watertight
    check_one_outline(out, zf, zt)


def test_label_same_wall_with_lip(tmp_path):
    out, s = render(tmp_path, height_units=5, scoop=True, label=True, label_wall="left", scoop_wall="left",
                    stacking_lip=True)
    zf, zt, d = float(s["z_floor"]), float(s["z_top"]), float(s["scoop_depth"])
    rim = zt - float(s["lip_start"]) + 0.5
    assert zf + d * RISE <= zt - rim - float(s["label_recess_height"]) + 1e-6
    check_one_outline(out, zf, zt)


# --- with magnets ---

def test_with_magnets_renders(tmp_path):
    out, s = render(tmp_path, height_units=3, scoop=True, magnet_holes=True)
    zf, zt = float(s["z_floor"]), float(s["z_top"])
    assert s["magnet_holes"] == "4" and float(s["scoop_depth"]) == pytest.approx(4.2)
    m = trimesh.load(out)
    assert m.is_watertight
    check_one_outline(out, zf, zt)
    # the four holes in the first layer (the foot cavity starts above it)
    p = section_polygons(out, 0.2)
    assert sum(len(q.interiors) for q in p) == 4
