import time

import pytest
import trimesh

from helpers import echoes, scad_run, scad_setting, section_polygons, settings

MATRIX = [(gx, gy, n) for gx, gy in [(1, 1), (2, 1), (3, 2)] for n in (0.4, 0.6, 0.8)]


@pytest.mark.parametrize("gx,gy,nozzle", MATRIX)
def test_bin_renders_and_slices(tmp_path, gx, gy, nozzle):
    out = tmp_path / "bin.stl"
    r = scad_run({"grid_x": gx, "grid_y": gy, "nozzle": nozzle}, out)
    assert r.returncode == 0, r.stderr
    s = settings(r)
    z_floor, z_top = float(s["z_floor"]), float(s["z_top"])
    m = trimesh.load(out)
    assert m.is_watertight
    assert m.extents == pytest.approx([42 * gx - 0.5, 42 * gy - 0.5, z_top], abs=0.01)
    for z in (z_floor + 0.01, (z_floor + z_top) / 2, z_top - 0.01):
        assert len(section_polygons(out, z)) == 1
    assert len(section_polygons(out, 2.0)) == gx * gy


def test_settings_echo_default():
    s = settings(scad_run({}, None))
    assert s["spiral_vase"] == "on"
    assert s["line_width"] == "1.05"
    assert s["layer_height"] == "0.4"
    assert s["first_layer_height"] == "0.4"
    assert s["bottom_shell_layers"] == "18"
    assert s["bottom_shell_thickness"] == "0"
    assert float(s["z_floor"]) == pytest.approx(7.2)
    assert float(s["z_top"]) == pytest.approx(31.6)


def test_readable_instructions_name_the_settings():
    text = "\n".join(echoes(scad_run({}, None)))
    assert "Bottom shell layers" in text and "Spiral vase" in text


def test_bottom_layers_independent_of_size():
    n = {scad_setting({"grid_x": gx, "grid_y": gy}, "bottom_shell_layers") for gx, gy in [(1, 1), (4, 3), (8, 8)]}
    assert n == {"18"}


@pytest.mark.parametrize("layer,bottom", [(0.2, "35"), (0.3, "24"), (0.4, "18")])
def test_bottom_layers_per_layer_height(layer, bottom):
    # The counts the README and header comment list for each layer height.
    s = settings(scad_run({"layer_height": layer}, None))
    assert s["bottom_shell_layers"] == bottom


def test_0_4_layers_no_warning_on_0_8_nozzle():
    # Bambu Studio's default for a 0.8 nozzle is 0.40 mm layers.
    lines = echoes(scad_run({"nozzle": 0.8, "layer_height": 0.4}, None))
    assert not any("GVB warning" in line for line in lines)


def test_invalid_input_fails_with_message(tmp_path):
    # OpenSCAD 2021.01 exits 0 on echo-only runs even when an assert fails,
    # so render to STL: that run exits non-zero and writes no file.
    out = tmp_path / "bad.stl"
    r = scad_run({"line_width": 0.5, "nozzle": 0.8}, out)
    assert r.returncode != 0 and "GVB error: " in r.stderr and not out.exists()


def test_warning_is_echoed():
    assert any("GVB warning: " in line for line in echoes(scad_run({"nozzle": 1.0, "layer_height": 0.5}, None)))


@pytest.mark.slow
def test_largest_grid_renders_in_time(tmp_path):            # Review Focus 5
    t = time.time()
    r = scad_run({"grid_x": 8, "grid_y": 8, "height_units": 2}, tmp_path / "big.stl")
    assert r.returncode == 0, r.stderr
    assert time.time() - t < 120
