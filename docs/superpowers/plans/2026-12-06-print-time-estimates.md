# Print-time and filament table: decisions

Goal: a README table of estimated print time and filament (grams and metres) per bin
size and nozzle, with the method next to it and the data regenerable from the repo.

## Scope

- Sizes 1×1, 2×1, 2×2, 3×2, 4×2, 4×4. One reference height (6 units, 42 mm) plus a
  per-unit table worked out from 3 and 6 units, so any height can be estimated.
- All four nozzles at the script's defaults (README "Defaults by nozzle").
- Plain bin only: hollow feet, no handles, lip, label or magnet holes.
- Grams and metres, no currency. No change to `gridfinity_vase_bin.scad`.

## Method

Bambu Studio and OrcaSlicer couldn't run where this was built (no download access), so
the numbers come from the mesh (`scripts/estimate.py`), labelled as estimates:

- Render with the OpenSCAD CLI through `tests/helpers.py`.
- Slice the mesh at the echoed layer height. Base layers (below `z_floor`) count as
  solid; wall layers as one line of the echoed width, centred half a line inside the
  outline, with a rounded-end bead cross-section.
- Time per layer: path length at the Bambu Studio P2S "Standard" profile speeds,
  capped by Bambu PLA Basic's max volumetric speed (21 mm³/s standard, 40 mm³/s
  high-flow), stretched to the 4 s minimum layer time (not below 20 mm/s).
- The base's time is multiplied by a per-nozzle, per-hotend factor fitted to
  PrusaSlicer 2.7's estimate with the same speeds, accelerations (10 000 mm/s²,
  5 000 on walls, 500 on the first layer) and flow limits. Fitted on 1×1, 2×2 and 4×4;
  the factor held within 0.03 across sizes. The wall matched PrusaSlicer within 0.1 min
  with no factor.
- The P2S has no 1.0 mm nozzle profile; 1.0 mm reuses the 0.8 mm speeds.

## Guard

`tests/test_estimates.py` checks that the CSV covers the grid and that the README tables
match what `scripts/estimate.py --from-csv --markdown` prints from the CSV. It does not
re-render, so a geometry change still needs a manual regeneration (README Development).

## Open

- Compare against Bambu Studio's own estimate on a P2S for at least one bin, and a
  real print.
