"""Label recess: a shallow panel on the outside of one wall for a stick-on label."""
import numpy as np
import pytest
import trimesh
from shapely.geometry import Point

from helpers import scad_eval, scad_run, section_polygons, settings

# Defaults: 0.8 nozzle, w 1.05, 0.4 mm layers; z_floor 7.2.
# 4 units: z_top 31.6, so the opening spans z 11.7-26.6 (d 1.2, back 12.5).


# --- functions ---

@pytest.mark.parametrize("w,depth,expected", [
    (1.05, 0, 1.2), (0.5, 0, 1.2), (1.3, 0, 1.3), (1.6, 0, 1.6), (1.05, 2, 2),
    (1.234, 0, 1.24), (1.201, 0, 1.21)])
def test_depth(w, depth, expected):
    assert scad_eval(f"gvb_label_depth({w}, {depth})") == pytest.approx(expected)


@pytest.mark.parametrize("gx,gy,wall,width,expected", [
    (1, 1, "front", 0, 25.5), (2, 1, "front", 0, 67.5), (2, 1, "left", 0, 25.5),
    (3, 2, "back", 0, 80), (1, 3, "right", 0, 80), (3, 2, "front", 50, 50)])
def test_width(gx, gy, wall, width, expected):
    assert scad_eval(f'gvb_label_width({gx}, {gy}, "{wall}", {width})') == pytest.approx(expected)


@pytest.mark.parametrize("wall,axis", [("front", "y"), ("back", "y"), ("left", "x"), ("right", "x")])
def test_axis(wall, axis):
    assert scad_eval(f'gvb_label_axis("{wall}")') == axis


def test_opening_and_min_units():
    assert scad_eval("gvb_label_opening(12, 1.2)") == pytest.approx(14.9)
    assert scad_eval("gvb_label_min_units(12, 1.2, 1.05, 0.4, 0.4, 7.2)") == 4
    assert scad_eval("gvb_label_min_units(24, 1.2, 1.05, 0.4, 0.4, 7.2)") == 6
    assert scad_eval("gvb_label_min_units(12, 1.2, 1.05, 0.4, 0.4, 10.4)") == 5   # stub base


def _errs(label=True, wall="front", h=12, d=0, width=0, handles=False, ends="short",
          gx=1, gy=1, u=4, lip=False):
    return scad_eval(f'gvb_label_errors({str(label).lower()}, "{wall}", {h}, {d}, {width}, '
                     f'{str(handles).lower()}, "{ends}", {gx}, {gy}, {u}, 1.05, 0.4, 0.4, 7.2, '
                     f'lip={str(lip).lower()})')


def test_errors_ok():
    assert _errs(label=False, u=2, wall="top") == []
    assert _errs() == []
    assert _errs(handles=True, u=5) == []                      # handles on X, label on front
    assert _errs(handles=True, ends="long", wall="left", u=5) == []
    assert _errs(gx=3, gy=2, width=109.5) == []                # exactly 8 mm clear of each corner


@pytest.mark.parametrize("kwargs,needle", [
    (dict(u=3), "height_units 4"),
    (dict(h=24, u=5), "height_units 6"),
    (dict(wall="top"), "label_wall"),
    (dict(h=0), "label_height"),
    (dict(d=-1), "label_depth"),
    (dict(d=6), "label_depth"),
    (dict(width=5), "label_width"),
    (dict(width=26), "too wide"),
    (dict(handles=True, u=5, wall="right"), "handle"),         # 1x1 short handles are on +-X
    (dict(handles=True, u=5, ends="long"), "handle"),          # 1x1 long handles are on +-Y
    (dict(handles=True, u=5, gx=1, gy=2, wall="back"), "handle"),
])
def test_errors(kwargs, needle):
    e = _errs(**kwargs)
    assert len(e) == 1 and e[0].startswith("GVB error: ") and needle in e[0], e


def test_auto_depth_never_under_line_width():
    # Auto depth rounds up, so an odd line width gets no shallow warning.
    d = scad_eval("gvb_label_depth(1.234, 0)")
    assert d >= 1.234
    assert scad_eval(f"gvb_label_warnings(true, 0, 1.234)") == []


def test_warning_shallow():
    w = scad_eval("gvb_label_warnings(true, 0.6, 1.05)")
    assert len(w) == 1 and w[0].startswith("GVB warning: ")
    assert scad_eval("gvb_label_warnings(true, 0, 1.05)") == []
    assert scad_eval("gvb_label_warnings(false, 0.6, 1.05)") == []


# --- geometry ---

def render(tmp_path, name="b.stl", **defines):
    out = tmp_path / name
    r = scad_run(defines, out)
    assert r.returncode == 0 and out.exists(), r.stderr
    return out, r


def _triangles(stl):
    # OpenSCAD 2021's STL triangle order varies run to run; compare the sorted set.
    m = trimesh.load(stl, force="mesh", process=False)
    return sorted(tuple(sorted(map(tuple, t))) for t in np.round(m.triangles, 5))


def test_label_off_unchanged(tmp_path):
    # label = false ignores every other label setting: same triangles as the defaults.
    a, _ = render(tmp_path, "a.stl", grid_x=2, grid_y=1, height_units=5, handles=True)
    b, _ = render(tmp_path, "b.stl", grid_x=2, grid_y=1, height_units=5, handles=True,
                  label=False, label_wall="left", label_height=20, label_depth=3, label_width=30)
    assert _triangles(a) == _triangles(b)


def test_echo(tmp_path):
    _, r = render(tmp_path, grid_x=2, label=True)
    s = settings(r)
    assert s["label_wall"] == "front"
    assert float(s["label_width"]) == pytest.approx(67.5)
    assert float(s["label_height"]) == pytest.approx(12)
    assert float(s["label_depth"]) == pytest.approx(1.2)
    assert float(s["label_recess_height"]) == pytest.approx(14.9)


def _one_outline_per_slice(stl, z_floor, z_top, step=0.4):
    z = z_floor + 0.2
    n = 0
    while z < z_top - 0.05:
        polys = section_polygons(stl, z)
        assert len(polys) == 1 and len(polys[0].interiors) == 0, (z, len(polys))
        z += step
        n += 1
    return n


@pytest.mark.parametrize("gx,gy,u,defines", [
    (1, 1, 4, {}),
    (2, 3, 4, {}),
    (2, 3, 5, {"label_wall": "right"}),
    (1, 1, 5, {"label_wall": "back", "handles": True}),                       # handles on +-X
    (2, 1, 5, {"label_wall": "left", "handles": True, "handle_ends": "long"}),
])
def test_one_outline_above_floor(tmp_path, gx, gy, u, defines):
    out, r = render(tmp_path, grid_x=gx, grid_y=gy, height_units=u, label=True, **defines)
    s = settings(r)
    assert trimesh.load(out).is_watertight
    n = _one_outline_per_slice(out, float(s["z_floor"]), float(s["z_top"]))
    assert n > 40


def test_recess_profile_front_1x1(tmp_path):
    out, _ = render(tmp_path, label=True)
    face, d, half_w = -20.75, 1.2, 25.5 / 2
    zt, zb = 26.6, 11.7
    # Flat back: full depth d from zb + d to zt - d (12.5 mm).
    for z in (zb + d + 0.1, 19.0, zt - d - 0.1):
        p = section_polygons(out, z)[0]
        assert not p.contains(Point(0, face + d - 0.05)), z
        assert p.contains(Point(0, face + d + 0.05)), z
        assert not p.contains(Point(half_w - 0.3, face + 0.3)), z            # recess spans W
        assert p.contains(Point(half_w + 0.3, face + 0.3)), z                # and stops there
        assert p.contains(Point(19.5, 0)) and p.contains(Point(0, 19.5))     # other walls whole
    # 45 degree slopes: half depth halfway up the roof and the floor.
    for z in (zt - d / 2, zb + d / 2):
        p = section_polygons(out, z)[0]
        assert not p.contains(Point(0, face + d / 2 - 0.1)), z
        assert p.contains(Point(0, face + d / 2 + 0.1)), z
    # Outside the opening the wall is whole: rim zone above, wall below.
    for z in (zt + 0.2, 30.0, zb - 0.2, 8.0):
        assert section_polygons(out, z)[0].contains(Point(0, face + 0.1)), z


def test_recess_custom_size(tmp_path):
    out, r = render(tmp_path, grid_x=3, grid_y=2, height_units=6, label=True,
                    label_wall="right", label_height=18, label_depth=2, label_width=40)
    s = settings(r)
    zt = float(s["z_top"]) - 5
    assert float(s["label_recess_height"]) == pytest.approx(22.5)
    p = section_polygons(out, zt - 2 - 9)[0]                                 # middle of the back
    face = 62.75
    assert not p.contains(Point(face - 1.9, 0)) and p.contains(Point(face - 2.1, 0))
    assert not p.contains(Point(face - 0.3, 19.7)) and p.contains(Point(face - 0.3, 20.3))
    assert p.contains(Point(-face + 0.3, 0))                                 # left wall whole


def test_errors_stop_render(tmp_path):
    out = tmp_path / "bad.stl"
    r = scad_run({"height_units": 3, "label": True}, out)
    assert "GVB error: " in r.stderr and "height_units 4" in r.stderr and not out.exists()
    r = scad_run({"height_units": 5, "label": True, "handles": True, "handle_ends": "long"}, out)
    assert "GVB error: " in r.stderr and "handle" in r.stderr and not out.exists()


def test_stacking_unchanged_with_label(tmp_path):
    args = '1, 1, 4, 0.8, 0, 0, 0, 2, false, "printed", label=true, label_wall="front", label_height=12'
    pitch = scad_eval("gvb_seat_pitch(4, 1.05, 0.4, 0.4)")
    out = tmp_path / "x.stl"
    r = scad_run({}, out, top=f"intersection() {{ gvb_as_printed({args}); "
                              f"translate([0,0,{pitch}]) gvb_as_printed({args}); }}")
    assert "ERROR" not in r.stderr, r.stderr
    vol = 0.0 if (not out.exists() or out.stat().st_size == 0) \
        else abs(trimesh.load(out, force="mesh").volume)
    assert vol < 0.5


def test_as_printed_keeps_recess_wall(tmp_path):
    # The printed wall follows the recess: a w-thick wall at the back of the recess.
    args = '1, 1, 4, 0.8, 0, 0, 0, 2, false, "printed", label=true, label_wall="front", label_height=12'
    out = tmp_path / "p.stl"
    r = scad_run({}, out, top=f"gvb_as_printed({args});")
    assert r.returncode == 0 and out.exists(), r.stderr
    polys = section_polygons(out, 19.0)
    assert len(polys) == 1 and len(polys[0].interiors) == 1                # a ring
    p = polys[0]
    face = -20.75
    assert not p.contains(Point(0, face + 0.6))                              # recess
    assert p.contains(Point(0, face + 1.2 + 0.5))                            # recess back wall
    assert not p.contains(Point(0, face + 1.2 + 1.05 + 0.3))                 # inside the bin


# --- with the stacking lip ---
# u 4 at defaults: z_top 31.6, lip starts at 26.1, so the recess top is 0.5 mm below
# it at 25.6 (rim clearance 6) and the opening spans z 10.7-25.6.

def test_lip_min_units():
    args = "1.2, 1.05, 0.4, 0.4, 7.2"
    assert scad_eval(f"gvb_label_min_units(12, {args}, 2, true)") == 4
    assert scad_eval(f"gvb_label_min_units(14, {args})") == 4
    assert scad_eval(f"gvb_label_min_units(14, {args}, 2, true)") == 5     # lip lowers the panel


def test_lip_errors():
    assert _errs(lip=True) == []
    assert _errs(h=14) == []
    e = _errs(h=14, lip=True)
    assert len(e) == 1 and "stacking lip" in e[0] and "height_units 5" in e[0], e


def test_lip_too_short_stops_render(tmp_path):
    out = tmp_path / "bad.stl"
    r = scad_run({"height_units": 4, "label": True, "label_height": 14, "stacking_lip": True}, out)
    assert "GVB error: " in r.stderr and "stacking lip" in r.stderr and "height_units 5" in r.stderr
    assert not out.exists()


@pytest.mark.parametrize("gx,gy,u,defines", [
    (1, 1, 4, {}),
    (2, 1, 5, {"label_wall": "left", "handles": True, "handle_ends": "long"}),
])
def test_lip_one_outline_above_floor(tmp_path, gx, gy, u, defines):
    out, r = render(tmp_path, grid_x=gx, grid_y=gy, height_units=u, label=True,
                    stacking_lip=True, **defines)
    s = settings(r)
    assert trimesh.load(out).is_watertight
    n = _one_outline_per_slice(out, float(s["z_floor"]), float(s["z_top"]))
    assert n > 40


def test_lip_recess_below_lip(tmp_path):
    out, r = render(tmp_path, label=True, stacking_lip=True)
    s = settings(r)
    z_top, lip_start = float(s["z_top"]), float(s["lip_start"])
    assert (z_top, lip_start) == pytest.approx((31.6, 26.1))
    face, d = -20.75, 1.2
    zt = lip_start - 0.5
    zb = zt - float(s["label_recess_height"])
    assert zb == pytest.approx(10.7)
    # Flat back at full depth up to zt - d; the roof closes at zt.
    p = section_polygons(out, zt - d - 0.1)[0]
    assert not p.contains(Point(0, face + d - 0.05)) and p.contains(Point(0, face + d + 0.05))
    # Between the recess top and the lip start the wall is whole at the outline.
    for z in (zt + 0.1, lip_start - 0.1):
        assert section_polygons(out, z)[0].contains(Point(0, face + 0.1)), z
    assert section_polygons(out, zb - 0.2)[0].contains(Point(0, face + 0.1))


def test_lip_as_printed_stacks(tmp_path):
    args = ('1, 1, 4, 0.8, 0, 0, 0, 2, false, "printed", stacking_lip=true, '
            'label=true, label_wall="front"')
    out = tmp_path / "x.stl"
    r = scad_run({}, out, top=f"intersection() {{ gvb_as_printed({args}); "
                              f"translate([0,0,28.01]) gvb_as_printed({args}); }}")
    assert "ERROR" not in r.stderr, r.stderr
    vol = 0.0 if (not out.exists() or out.stat().st_size == 0) \
        else abs(trimesh.load(out, force="mesh").volume)
    assert vol < 0.5


# --- with magnets ---

def test_label_with_magnets_renders(tmp_path):
    out, r = render(tmp_path, grid_x=2, grid_y=1, label=True, magnet_holes=True)
    s = settings(r)
    assert s["magnet_holes"] == "8" and s["label_wall"] == "front"
    assert trimesh.load(out).is_watertight
    _one_outline_per_slice(out, float(s["z_floor"]), float(s["z_top"]))
    # The recess is there; a magnet hole opens in the bottom of a foot.
    p = section_polygons(out, 19.0)[0]
    assert not p.contains(Point(0, -20.75 + 0.6))
    feet = section_polygons(out, 1.0)
    assert any(f.contains(Point(-21 + 13, 13 + 4.3)) for f in feet)          # boss round the hole
    assert not any(f.contains(Point(-21 + 13, 13)) for f in feet)            # but a hole there
