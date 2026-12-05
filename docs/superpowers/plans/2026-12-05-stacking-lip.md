# Stacking Lip Implementation Plan

**Goal:** Optional formed stacking lip in the single vase wall, with stacked bins at exactly 7 mm per unit.

**Spec:** `docs/superpowers/specs/2026-12-05-stacking-lip-design.md`

## Global constraints

- `stacking_lip = false` by default; appended last to `gvb_bin()` and `gvb_as_printed()`; own Customizer group `[Stacking lip]`.
- Off: identical geometry. On: one outline per slice above `z_floor`, slopes exactly 45° or vertical.
- No includes; OpenSCAD 2021.01.

## Tasks

1. **Functions** (`tests/test_stacking_lip.py`, function part): `gvb_snap_down`, `gvb_foot_profile`,
   `gvb_lip_z_seat`, `gvb_lip_z_start`, `gvb_lip_profile`, `gvb_lip_opening`, `gvb_lip_errors`,
   `gvb_rim_clear`; `gvb_z_top(..., lip)` snaps down to the seat face; `gvb_seat_pitch(..., lip)` = 7·u.
   Handle functions take `rim` / `lip`. Tests: pitch exact and rim on a layer for several nozzles,
   profile = foot − w at 45°, errors, rim clearance and handle minimum height with the lip.
2. **Geometry**: `_gvb_profile_solid` (slab hulls trimmed to each segment, slabs placed so faces are
   exact), `gvb_lip_wall`, `_gvb_lip_hollow` for `gvb_as_printed`; wire into `gvb_bin`; echo
   `stack_pitch`, `lip_start`, `lip_opening`. Tests: slices (1×1, 2×3, 0.4 nozzle, handles), face
   normals ≥ −cos 45°, section widths at the crease / vertical part, virtual stacking (no overlap at
   7·u, collision 0.4 mm lower and 0.8 mm sideways), handles + lip.
3. **Stacking tests**: lip cases in `tests/test_stacking.py` (pitch exact, stub base keeps lip pitch).
4. **Docs**: README section, parameter row, Limits; this plan and the spec.
5. Verify lip-off output is unchanged (triangle sets of 1×1×3, 1×1×4, 2×3×5+handles), run
   `pytest -m "not slow"`, then the full suite; branch `claude/stacking-lip`, draft PR.
