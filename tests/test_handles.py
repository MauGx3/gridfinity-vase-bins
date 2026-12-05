import pytest

from helpers import scad_eval


@pytest.mark.parametrize("z_floor,z_top,expected", [
    (7.2, 38.8, [22, 9]),          # tall enough: full pocket
    (7.2, 31.8, [17.6, 6.8]),      # 4 units, 0.8 nozzle: shallower
    (7.0, 32.2, [18.2, 7.1]),      # 4 units, 0.4 nozzle (Review Focus 1)
    (7.2, 24.8, []),               # 3 units: too short
])
def test_profile(z_floor, z_top, expected):
    assert scad_eval(f"gvb_handle_profile({z_floor}, {z_top})") == pytest.approx(expected)


@pytest.mark.parametrize("gx,gy,ends,axis", [
    (1, 1, "short", "x"), (1, 1, "long", "y"), (2, 1, "short", "x"), (2, 1, "long", "y"),
    (1, 2, "short", "y"), (3, 2, "long", "y")])
def test_axis(gx, gy, ends, axis):
    assert scad_eval(f'gvb_handle_axis({gx}, {gy}, "{ends}")') == axis


@pytest.mark.parametrize("gx,gy,axis,width", [
    (1, 1, "x", 25.5), (2, 1, "x", 25.5), (2, 1, "y", 67.5), (3, 2, "x", 67.5), (3, 2, "y", 80)])
def test_width(gx, gy, axis, width):   # (3,2,"y") is Review Focus 2
    assert scad_eval(f'gvb_handle_width({gx}, {gy}, "{axis}")') == pytest.approx(width)


def test_min_units():
    assert scad_eval("gvb_handle_min_units(1.05, 0.3, 0.3, 7.2)") == 4
    assert scad_eval("gvb_handle_min_units(1.05, 0.3, 0.3, 10.2)") == 5   # stub base (Review Focus 3)


def test_handle_errors():
    assert scad_eval('gvb_handle_errors(false, "short", 3, 1.05, 0.3, 0.3, 7.2)') == []
    assert scad_eval('gvb_handle_errors(true, "short", 4, 1.05, 0.3, 0.3, 7.2)') == []
    e = scad_eval('gvb_handle_errors(true, "short", 3, 1.05, 0.3, 0.3, 7.2)')
    assert len(e) == 1 and e[0].startswith("GVB error: ") and "height_units" in e[0] and "4" in e[0]
    e = scad_eval('gvb_handle_errors(true, "sides", 5, 1.05, 0.3, 0.3, 7.2)')   # Review Focus 4
    assert len(e) == 1 and "handle_ends" in e[0]


# --- geometry (Task 2) ---

import trimesh
from shapely.geometry import Point

from helpers import scad_run, section_polygons, settings


def render(tmp_path, gx, gy, u, handles, ends="short", name="b.stl"):
    out = tmp_path / name
    r = scad_run({"grid_x": gx, "grid_y": gy, "height_units": u,
                  "handles": handles, "handle_ends": ends}, out)
    assert r.returncode == 0, r.stderr
    return out, r


def test_handles_off_unchanged(tmp_path):
    # Must fail if pockets leak into the default path: check the walls directly
    # and pin the volume rendered before handles existed (main 4bb06b7).
    out = tmp_path / "base.stl"
    # Pinned at 0.3 mm layers, the auto value when the volume was recorded.
    assert scad_run({"grid_x": 2, "grid_y": 1, "height_units": 5, "layer_height": 0.3}, out).returncode == 0
    p = section_polygons(out, 22.8)[0]
    for pt in [(40.5, 0), (-40.5, 0), (0, 19.5), (0, -19.5)]:
        assert p.contains(Point(*pt))
    assert trimesh.load(out).volume == pytest.approx(120183.78, abs=0.05)


def test_full_pocket_1x1(tmp_path):
    out, r = render(tmp_path, 1, 1, 5, True)
    assert trimesh.load(out).is_watertight
    s = settings(r)
    assert float(s["handle_depth"]) == pytest.approx(9) and float(s["handle_height"]) == pytest.approx(22)
    polys = section_polygons(out, 22.8)          # back face spans z 20.7-24.7
    assert len(polys) == 1
    p = polys[0]
    assert not p.contains(Point(19, 0)) and not p.contains(Point(-19, 0))   # pockets at +-X
    assert p.contains(Point(19, 16)) and p.contains(Point(0, 19))          # beside the pocket; Y walls intact
    above = section_polygons(out, 35.0)
    assert len(above) == 1 and above[0].contains(Point(19, 0))             # above the pocket: full wall


def test_shallow_pocket_4_units(tmp_path):
    out, _ = render(tmp_path, 1, 1, 4, True)
    p = section_polygons(out, 18.0)[0]           # back face spans z 16.0-20.0, D = 6.8
    assert not p.contains(Point(20.75 - 6.5, 0)) and p.contains(Point(20.75 - 7.2, 0))


@pytest.mark.parametrize("gx,gy,ends,inside,pocket", [
    (2, 1, "short", (0, 0), (40.5, 0)),          # X ends, 25.5 wide
    (2, 1, "long", (0, 0), (30, 19.5)),          # Y walls, 67.5 wide
    (1, 1, "long", (19, 0), (0, 19.5)),          # square: long = Y (Review Focus 5)
])
def test_placement(tmp_path, gx, gy, ends, inside, pocket):
    out, _ = render(tmp_path, gx, gy, 5, True, ends)
    p = section_polygons(out, 22.8)[0]
    assert p.contains(Point(*inside)) and not p.contains(Point(*pocket))


def test_too_short_fails(tmp_path):
    out = tmp_path / "bad.stl"
    r = scad_run({"height_units": 3, "handles": True}, out)
    assert r.returncode != 0 and "GVB error: " in r.stderr and not out.exists()


def test_stacking_unchanged_with_handles(tmp_path):
    args = '1, 1, 5, 0.8, 0, 0, 0, 2, false, "printed", true, "short"'
    pitch = scad_eval("gvb_seat_pitch(5, 1.05, 0.4, 0.4)")      # auto 0.4 mm layers
    out = tmp_path / "x.stl"
    r = scad_run({}, out, top=f"intersection() {{ gvb_as_printed({args}); "
                              f"translate([0,0,{pitch}]) gvb_as_printed({args}); }}")
    assert "ERROR" not in r.stderr, r.stderr
    vol = 0.0 if (not out.exists() or out.stat().st_size == 0) \
        else abs(trimesh.load(out, force="mesh").volume)
    assert vol < 0.5
