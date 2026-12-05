import pytest
import trimesh

from helpers import scad_eval, scad_run, scad_setting, scad_setting_from

ARGS = '1, 1, 2, 0.8, 0, 0, 0, 2, false, "{style}"'


def overlap_volume(tmp_path, dz, style="printed"):
    """Volume shared by two as-printed 1x1x2 bins, the second raised by dz."""
    args = ARGS.format(style=style)
    top = f"intersection() {{ gvb_as_printed({args}); translate([0,0,{dz}]) gvb_as_printed({args}); }}"
    out = tmp_path / "x.stl"
    r = scad_run({}, out, top=top)
    if r.returncode != 0 or not out.exists() or out.stat().st_size == 0:
        return 0.0   # touching shapes give an empty intersection
    m = trimesh.load(out, force="mesh")
    return 0.0 if m.is_empty else abs(m.volume)


def test_as_printed_wall_is_line_width(tmp_path):
    out = tmp_path / "p.stl"
    r = scad_run({}, out, top=f"gvb_as_printed({ARGS.format(style='printed')});")
    assert r.returncode == 0, r.stderr
    from helpers import section_polygons
    p = section_polygons(out, 12.0)[0]
    assert len(p.interiors) == 1
    import math
    def rounded(side, r):
        return side * side - (4 - math.pi) * r * r
    # outer 41.5 / r3.75, inner offset by w = 1.05 -> 39.4 / r2.7
    assert p.area == pytest.approx(rounded(41.5, 3.75) - rounded(39.4, 2.7), rel=0.01)


def test_pitch_is_nominal():
    p = scad_eval("gvb_seat_pitch(2, 1.05, 0.4, 0.4)")
    assert abs(p - 14) <= 0.2 + 1e-6                # within half a layer (0.4 mm auto)


def test_seated_bin_does_not_overlap(tmp_path):
    p = scad_eval("gvb_seat_pitch(2, 1.05, 0.4, 0.4)")
    assert overlap_volume(tmp_path, p) < 0.5         # mm^3, line contact only


def test_lower_seat_would_collide(tmp_path):         # proves real contact
    p = scad_eval("gvb_seat_pitch(2, 1.05, 0.4, 0.4)")
    assert overlap_volume(tmp_path, p - 0.4) > 5


def test_stub_base_keeps_rim_and_pitch(tmp_path):    # provision for pure vase
    r = scad_run({}, tmp_path / "s.stl", top='gvb_bin(1,1,2,0.8,0,0,0,2,false,"stub");')
    assert r.returncode == 0, r.stderr
    assert scad_setting_from(r, "z_floor") == "10"
    assert scad_setting_from(r, "z_top") == scad_setting({"height_units": 2}, "z_top")


# --- with the stacking lip (see test_stacking_lip.py for the geometry) ---

@pytest.mark.parametrize("u", [2, 3, 4])
def test_pitch_with_lip_is_exact(u):
    assert scad_eval(f"gvb_seat_pitch({u}, 1.05, 0.4, 0.4, true)") == pytest.approx(7 * u, abs=1e-9)
    assert scad_eval(f"gvb_seat_pitch({u}, 0.5, 0.2, 0.2, true)") == pytest.approx(7 * u, abs=1e-9)


def test_stub_base_keeps_lip_rim_and_pitch(tmp_path):
    r = scad_run({}, tmp_path / "s.stl", top='gvb_bin(1,1,2,0.8,0,0,0,2,false,"stub",false,"short",stacking_lip=true);')
    assert r.returncode == 0, r.stderr
    assert scad_setting_from(r, "z_top") == scad_setting({"height_units": 2, "stacking_lip": True}, "z_top")
    assert scad_setting_from(r, "stack_pitch") == "14"
