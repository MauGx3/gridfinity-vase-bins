import re

from helpers import SCAD


def test_self_contained():
    src = SCAD.read_text()
    assert not re.search(r"^\s*(include|use)\s*<", src, re.M)


def test_customizer_groups_and_vase_note():
    src = SCAD.read_text()
    for group in ("/* [Bin] */", "/* [Printing] */", "/* [Advanced] */", "/* [Handles] */", "/* [Magnets] */",
                  "/* [Stacking lip] */", "/* [Label] */", "/* [Scoop] */", "/* [Strength] */",
                  "/* [Part] */", "/* [Hidden] */"):
        assert group in src
    assert src.index("/* [Stacking lip] */") < src.index("/* [Label] */") < src.index("/* [Scoop] */") \
        < src.index("/* [Strength] */") < src.index("/* [Part] */") < src.index("/* [Hidden] */")
    preamble = src.split("/* [Bin] */")[0].lower()          # note before the first group
    assert "vase mode" in preamble and "bottom shell layers" in preamble


def test_readme_has_slicer_steps():
    text = (SCAD.parent / "README.md").read_text().lower()
    for word in ("spiral vase", "bottom shell layers", "line width", "makerworld notes"):
        assert word in text
