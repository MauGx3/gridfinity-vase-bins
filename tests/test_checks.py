import pytest

from helpers import scad_eval


def test_valid_has_no_errors():
    assert scad_eval("gvb_errors(2, 1, 4, 0.8, 1.05, true)") == []


@pytest.mark.parametrize("args,fragment", [
    ("1, 1, 4, 0.8, 0.7, true", "line width"),      # w < nozzle
    ("1, 1, 4, 0.8, 2.15, true", "2.15"),           # w >= 2.15
    ("0, 1, 4, 0.8, 1.05, true", "grid_x"),
    ("1, 9, 4, 0.8, 1.05, true", "grid_y"),
    ("1.5, 1, 4, 0.8, 1.05, true", "grid_x"),
    ("1, 1, 1, 0.8, 1.05, true", "height_units"),
    ("1, 1, 4, 0.8, 1.05, false", "size"),
])
def test_errors(args, fragment):
    errs = scad_eval(f"gvb_errors({args})")
    assert len(errs) == 1 and fragment in errs[0] and errs[0].startswith("GVB error: ")


def test_warnings():
    assert scad_eval("gvb_warnings(0.8, 1.05, 0.3)") == []
    assert any("line width" in s for s in scad_eval("gvb_warnings(0.4, 0.7, 0.2)"))
    assert any("layer height" in s for s in scad_eval("gvb_warnings(1.0, 1.3, 0.5)"))
    assert all(s.startswith("GVB warning: ") for s in scad_eval("gvb_warnings(1.0, 1.7, 0.5)"))
