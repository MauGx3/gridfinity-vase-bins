# Strength options (ribs, beads, top hoop) — short design

Date: 2026-12-09
Status: draft, for review in the PR
Builds on: `2026-12-04-gridfinity-vase-bins-design.md`, `2026-12-05-stacking-lip-design.md`,
`2026-12-05-label-recess-design.md`

## Intent

Vase-mode bins are one line width thick, so large bins flex: flat walls bow and the open
top edge squeezes in. Add optional ways to stiffen them that keep the vase rule (one closed
outline per slice above `z_floor`, no slope flatter than 45°, top rim clearance intact),
plus one separately printed part.

## Goals, non-goals, anti-goals

- Goals: all off by default (geometry unchanged when off); works with the lip, handles,
  label and magnets where it can; clear errors where it can't.
- Non-goals: a thicker printed wall (vase mode can't), base stiffening (the base is already
  solid, 7.2 mm at 0.4 mm layers), corner braces (corners are the stiffest part already),
  lids.
- Anti-goals: a groove that crosses a handle or the label panel; a hoop that blocks stacking.

## Design

- **Zone:** ribs and beads live between `z_floor + 2` (`GVB_HANDLE_FLOOR`) and
  `z_top − rim − (top_hoop ? hoop_height : 0)`, where `rim` is `gvb_rim_clear()` (5 mm, or
  the lip clearance).
- **Ribs** (`wall_ribs`, `rib_pitch` 10, `groove_depth` 2): V-grooves with 45° sides,
  depth d and width 2d, cut into the straight part of each wall at `rib_pitch` spacing,
  8 mm clear of the corners. Each is a hull of thin V slabs placed outside each 45° segment,
  so the pointed ends are exactly 45°. Walls with a handle or the label get none.
  `rib_pitch ≥ 2d + 1`.
- **Beads** (`wall_beads` 0–4): built into the wall's outer-face profile (inset 0 → d → 0
  over 2d, 45° each way) and swept with `_gvb_profile_solid()` like the stacking lip. The
  top bead ends at the zone top; the rest are spaced evenly (`(top − bottom) / n`), each
  needing `2d + 1` of height. On pocketed walls the bead is filled back in over the pocket
  width + 3 mm either side (vertical end faces).
- **Hoop** (`top_hoop`, `part = "hoop"`, `hoop_height` 6, `hoop_thickness` 0 = auto,
  `hoop_clearance` 0.2): a ring with outer face `w + c` inside the outline, thickness t
  (auto: whole line widths ≥ 2.5 mm), sitting from the zone top up to `z_top − rim`. The
  top bead's inner ridge (or the rib tops) holds it up. With the label it gets a notch: the
  label cutter grown by `w + c`. Errors: with the stacking lip (can't pass the throat),
  with handles (the pocket would cut the ring), or when the label notch leaves under one
  line width. A hoop without beads or ribs warns (friction only).
- **Echoes:** `ribs`, `rib_span`, `bead_tops`, `groove_depth`, `hoop_bottom`,
  `hoop_thickness`, `hoop_size`, `part`.
- **as printed (tests):** the hollow follows the beaded profile moved in by w; ribs are
  grown by w sideways (vase walls are offset per layer).

## Tests

`tests/test_strength.py`: function values, every error, echoes, one outline per 0.1 mm
slice and the 45° face check on six combinations, groove shapes, bead plugs at the label,
stacking unchanged, hoop fits with no overlap and collides when pushed 0.5 mm lower, hoop
clears the stacked bin, hoop ring and label notch.
