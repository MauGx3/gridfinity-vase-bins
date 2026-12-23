# Slit dividers (EXPERIMENTAL) — short plan

**Spec:** `docs/superpowers/specs/2026-12-05-slit-dividers-design.md`

**Goal:** optional divider fins made by the vase-mode slit trick, off by default, one axis at a time.

## Tasks

1. **Functions and checks** (`gridfinity_vase_bin.scad`, new `// === dividers (EXPERIMENTAL) ===`
   section after handles): `gvb_divider_slit`, `gvb_divider_gap`, `gvb_divider_axis`,
   `gvb_divider_positions`, `gvb_divider_depth`, `gvb_divider_cell`, `gvb_divider_max`,
   `gvb_divider_top`, `gvb_divider_handle_clash`, `gvb_divider_errors`, `gvb_divider_warnings`.
   Tests: `tests/test_slit_dividers.py` function checks.
2. **Geometry**: `gvb_divider_cutters(..., grow)` (slit boxes; `grow` widens in XY for
   `gvb_as_printed`). `gvb_bin` subtracts them next to the handle cutters, concatenates the new
   errors/warnings and echoes the divider settings. New trailing parameters on `gvb_bin` and
   `gvb_as_printed`: `dividers_x, dividers_y, divider_slit, divider_gap`.
3. **Geometry tests**: one outline per layer (1×1, 2×3; both axes; 0.8 and 0.4 nozzles), perimeter
   and area match the modelled slits, fin positions, as-printed fins, handles + dividers, error
   renders, stacking overlap.
4. **Docs**: Customizer comments (EXPERIMENTAL), README section, Parameters, Limits.
5. **Verify**: off-path geometry unchanged (triangle sets equal to main); `pytest -m "not slow"`,
   then the full suite.
