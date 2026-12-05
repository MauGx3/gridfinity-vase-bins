import pytest

from helpers import scad_eval


@pytest.mark.parametrize("nozzle,expected", [(0.4, 0.5), (0.6, 0.8), (0.8, 1.05), (1.0, 1.3), (0.5, 0.65)])
def test_auto_line_width(nozzle, expected):
    assert scad_eval(f"gvb_line_width({nozzle}, 0)") == pytest.approx(expected)


def test_explicit_line_width_wins():
    assert scad_eval("gvb_line_width(0.8, 0.9)") == pytest.approx(0.9)


@pytest.mark.parametrize("nozzle,expected", [(0.4, 0.2), (0.6, 0.3), (0.8, 0.4), (1.0, 0.4)])
def test_auto_layer_height(nozzle, expected):
    assert scad_eval(f"gvb_layer_height({nozzle}, 0)") == pytest.approx(expected)


def test_explicit_layer_height_wins():
    assert scad_eval("gvb_layer_height(0.8, 0.4)") == pytest.approx(0.4)


def test_first_layer_defaults_to_layer():
    assert scad_eval("gvb_first_layer(0.3, 0)") == pytest.approx(0.3)
    assert scad_eval("gvb_first_layer(0.3, 0.25)") == pytest.approx(0.25)


@pytest.mark.parametrize("first,layer,z_join,z_floor,n", [
    (0.3, 0.3, 4.8, 7.2, 24),
    (0.2, 0.2, 4.8, 7.0, 35),      # Review Focus 2: exact multiple
    (0.25, 0.3, 4.75, 7.15, 24),   # Review Focus 1: uneven first layer
])
def test_base_heights(first, layer, z_join, z_floor, n):
    assert scad_eval(f"gvb_z_join({first}, {layer})") == pytest.approx(z_join)
    assert scad_eval(f"gvb_z_floor_printed({first}, {layer})") == pytest.approx(z_floor)
    assert scad_eval(f"gvb_bottom_layers({z_floor}, {first}, {layer})") == n


def test_snap_up_below_first_returns_first():
    assert scad_eval("gvb_snap_up(0.1, 0.3, 0.3)") == pytest.approx(0.3)


@pytest.mark.parametrize("u,w,first,layer,expected", [
    (4, 1.05, 0.3, 0.3, 31.8),
    (4, 0.5, 0.2, 0.2, 32.2),
])
def test_z_top(u, w, first, layer, expected):
    assert scad_eval(f"gvb_z_top({u}, {w}, {first}, {layer})") == pytest.approx(expected)


def test_outline_size():
    assert scad_eval("gvb_outline_size(3, 2)") == pytest.approx([125.5, 83.5])
