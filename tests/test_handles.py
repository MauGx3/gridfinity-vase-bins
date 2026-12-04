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
