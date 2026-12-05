# Label Recess Implementation Plan

**Goal:** Optional shallow label panel recessed into the outside of one wall, printable in vase mode.

**Spec:** `docs/superpowers/specs/2026-12-05-label-recess-design.md`

**Tech stack:** OpenSCAD 2021.01, pytest + trimesh + shapely (`tests/helpers.py`).

## Global constraints

- `label = false` by default; geometry unchanged when off. New parameters trail
  `handle_ends` in `gvb_bin()` and `gvb_as_printed()`.
- Opening top at `z_top − 5`, bottom ≥ `z_floor + 2`; flat back `label_height + 0.5`;
  45° slopes; auto depth max(1.2, w); auto width min(80, wall − 16).
- Error on a handle clash (`gvb_label_axis == gvb_handle_axis`), too-short bin, bad inputs.

## Tasks

1. [x] Extract `_gvb_wall_pocket()` from `gvb_handle_cutters`; check handle renders
   give the same triangles as `main`.
2. [x] Label functions, errors and warnings; `gvb_label_cutter`; wire into `gvb_bin`
   (assert list, warnings, echo, difference) and `gvb_as_printed` (keep the recess wall).
3. [x] `tests/test_label.py`: function values, error cases, echo, off-unchanged,
   one outline per slice above the floor, recess depth/height cross-sections, custom
   size, stacking overlap, as-printed wall.
4. [x] README section, Parameters table, Limits; packaging test knows `[Label]`.
5. [x] `pytest -m "not slow"`, then the full suite.
