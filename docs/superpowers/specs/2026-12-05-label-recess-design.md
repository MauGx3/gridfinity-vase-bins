# Label recess — short design

Date: 2026-12-05
Status: draft, for review in the PR
Builds on: `2026-12-04-gridfinity-vase-bins-design.md`, `2026-12-04-carry-handles-design.md`

## Intent

A place for a stick-on label (12 mm label tape, e.g. Brother P-touch or Dymo, or a paper
slip). The usual Gridfinity label tab is a shelf that overhangs the inside of the bin; in
vase mode that's an island and a flat overhang, so it can't print. Instead: a shallow
recessed panel on the **outside** of one wall, just below the rim clearance zone.

## Goals, non-goals, anti-goals

- Goals: optional (`label = false` by default, geometry unchanged when off); any grid
  size; one closed outline per layer; rim kept intact for stacking.
- Non-goals: an overhanging tab, embossed text, labels on several walls.
- Anti-goals: a silent no-op when the bin is too short; a label and a handle fighting
  over one wall.

## Design

- **Parameters** (Customizer group `[Label]`, appended after the handle parameters):
  `label = false`, `label_wall = "front"` (`front` −Y, `back` +Y, `left` −X, `right` +X),
  `label_height = 12`, `label_depth = 0` (auto), `label_width = 0` (auto).
- **Profile:** the handle pocket's, shallower. From the outer face: 45° floor in to depth
  d, flat back `label_height + 0.5` tall (0.5 mm tolerance), 45° roof back out. Opening
  on the face = `label_height + 0.5 + 2d` (14.9 mm by default).
- **Depth:** auto d = max(1.2, line width), so it is always at least one line deep and
  visible. Explicit: 0 < d ≤ 5; under one line width gives a warning.
- **Width:** auto W = min(80, wall length − 16), centred (8 mm corner clearance, as for
  handles): 25.5 / 67.5 / 80 mm for walls of 1 / 2 / 3+ cells. Explicit: 10 mm or more
  and no more than wall length − 16, else an error.
- **Height:** top of the opening at `z_top − GVB_HANDLE_RIM` (5 mm). Its bottom must be
  at least `GVB_HANDLE_FLOOR` (2 mm) above `z_floor`; else an error naming the minimum
  `height_units` (4 for a 12 mm label at default settings; 3 units is too short).
- **Handles:** handles always take a pair of opposite walls. If
  `gvb_label_axis(label_wall) == gvb_handle_axis(...)` the label would share a wall
  with a pocket: error. (On a square bin, `short` handles are on ±X, so the default
  front label works with default handles.)
- **Vase-mode safety:** the recess stays 8 mm from the corners and is at most 5 mm deep
  against a ≥ 39 mm interior, so every layer stays one closed outline. Overhangs are 45°.
  `z_floor`, `z_top` and bottom shell layers are unchanged.
- **Code:** the handle pocket prism becomes `_gvb_wall_pocket(half, width, zb, zt, d)`,
  used by both `gvb_handle_cutters` and the new `gvb_label_cutter` (handle geometry
  verified unchanged). Pure functions: `gvb_label_axis`, `gvb_label_depth`,
  `gvb_label_width`, `gvb_label_opening`, `gvb_label_min_units`, `gvb_label_errors`,
  `gvb_label_warnings`. `gvb_as_printed` keeps the recess's own wall like the handles.
- **Echo:** `GVB_SETTING label_wall / label_width / label_height / label_depth /
  label_recess_height`.

## Acceptance

- Label off: same triangles as before (also with handles on).
- Label on: one outline, no holes, in every 0.4 mm slice above the floor (1×1, 2×3, each
  wall, with handles on the other walls).
- Cross-sections show depth d on the flat back over `label_height + 0.5`, half depth
  halfway up each 45° slope, and a whole wall above and below the opening.
- Too short, wall clash, bad wall name, bad depth/width/height: `GVB error:`.
- Stacking overlap ≈ 0 at the seat pitch with a label.

## Open points

- Not print-tested. Whether 12 mm tape sticks well on a 1.2 mm recess in a single-line
  wall (the inside bump flexes) needs a real print.
- With the stacking lip (planned), the recess should keep its 5 mm clearance below
  where the lip starts; revisit `zt` when the lip merges.
