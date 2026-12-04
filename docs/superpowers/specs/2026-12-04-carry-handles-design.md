# Carry handles (finger pockets) — short design

Date: 2026-12-04
Status: approved by the user, 2026-12-04
Builds on: `2026-12-04-gridfinity-vase-bins-design.md`

## Intent

An optional handle so a bin is easier to **carry around**: a place to hook your
fingers on each of two opposite walls, so the bin stays level. It must still print
as one spiral and keep the Gridfinity footprint.

## Goals, non-goals, anti-goals

- Goals: optional (`handles = false` by default); works for every grid size; no
  change to the base, the slicer settings or stacking.
- Non-goals: see-through holes, handles on all four walls, label tabs.
- Anti-goals: anything that breaks the single closed outline per layer; a pocket
  that weakens the rim where stacked bins rest; a silent no-op when the bin is too short.

## Approaches

1. **Inward finger pockets on two opposite end walls (chosen by the user).**
   Fits vase mode with 45° slopes; footprint unchanged.
2. Scoops cut into the rim: easiest, but a weak grip when the bin is full.
3. See-through crate holes: vase mode can't print a hole through the wall
   without doubled walls or a normal-print section.

## Design (all values are Claude's calls, agreed by the user)

- **Parameters** (new customizer group `[Handles]`):
  - `handles = false`
  - `handle_ends = "short"`, with options `short` and `long`. `short` puts the
    pockets on the two walls across the bin's longer axis; for a square bin,
    that's the walls at ±X.
- **Pocket profile** (vertical section through the wall; x measured inward from
  the outer face):
  - The floor rises at 45° to depth D, then there's a flat back B = H − 2D tall,
    then the roof returns at 45° to the face.
  - Full size: opening H = 22 mm, D = 9 mm, so B = 4 mm.
- **Width:** W = min(80, wall length − 16) mm, centred on the wall, so it stays
  8 mm clear of the rounded corners. The pocket's side faces are vertical.
  - Ends of 41.5 mm get W = 25.5 mm; ends of 83.5 mm get W = 67.5 mm; ends of
    125.5 mm or longer get W = 80 mm.
  - Correction: earlier I said a 2×1 bin gets 67 mm. With pockets on its short
    ends it gets 25.5 mm. 67.5 mm needs ends two cells long, e.g. a 2×2 or 3×2 bin.
- **Height:**
  - The pocket top sits at `z_top − 5`. That keeps it clear of the upper bin's
    feet, which reach 4.75 − w below the rim.
  - The pocket bottom must stay at least 2 mm above `z_floor`.
  - Available A = (z_top − 5) − (z_floor + 2):
    - A ≥ 22: full pocket.
    - 16 ≤ A < 22: H = A, D = (A − 4)/2.
    - A < 16: error, naming the minimum `height_units`.
  - Defaults: 4 units gives a shallower pocket (H ≈ 17.6, D ≈ 6.8); 5 units and up
    gives a full one; 3 units is an error.
- **Vase-mode safety:**
  - Each layer stays one closed outline, because the pocket never reaches a corner
    or the opposite wall (the interior is at least 39 mm long, and two pockets take
    at most 18 mm).
  - Bottom shell layers, `z_floor` and `z_top` are unchanged.
- **Code:**
  - `gvb_handle_profile(z_floor, z_top) -> [H, D]` or an error marker.
  - `module gvb_handle_cutters(grid_x, grid_y, handle_ends, z_floor, z_top)`.
  - `gvb_bin` subtracts the cutters when `handles` is on.
  - The new check is added to `gvb_errors`.
  - The handles only read `z_floor` and `z_top`, never base internals, so the
    base-swap provision holds.

## Acceptance

- With handles off, the geometry is unchanged (same volume as before).
- With handles on, a slice through the pocket is a single outline, shortened by
  2·D along the handle axis. Slices above the pocket keep the full outline.
- The width and the short/long placement are correct for 1×1, 2×1 and 3×2.
- A 3-unit bin with handles fails with the minimum-height message.
- Seated stacking is unchanged (overlap ≈ 0 at the seat pitch).
- README and customizer document the option.

## Left to the builder

The pocket solid's construction (polygon extrude vs. hull), test layout, and wording.
