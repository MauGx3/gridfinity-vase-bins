"""The README's print-time and filament tables match docs/estimates.csv."""
import csv
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import estimate  # noqa: E402


def _rows():
    with open(ROOT / "docs" / "estimates.csv", newline="") as f:
        return list(csv.DictReader(f))


def test_csv_covers_the_grid():
    keys = {(r["size"], int(r["height_units"]), float(r["nozzle"]), r["hotend"]) for r in _rows()}
    for gx, gy in estimate.SIZES:
        for units in estimate.HEIGHTS:
            for nozzle in estimate.NOZZLES:
                for hotend in estimate.MAX_FLOW:
                    assert (f"{gx}x{gy}", units, nozzle, hotend) in keys


def test_readme_tables_match_csv():
    readme = (ROOT / "README.md").read_text()
    for line in estimate.markdown(_rows()).splitlines():
        if line.startswith("| "):
            assert line in readme, f"README table out of date; rerun scripts/estimate.py:\n{line}"
