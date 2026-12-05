# Scoop — short design

Date: 2026-12-05
Status: draft for review (PR C of `vase-bin-features-plan.md`)
Builds on: `2026-12-04-gridfinity-vase-bins-design.md`, `2026-12-04-carry-handles-design.md`

## Intent

A curved inside edge on one wall so small parts can be scooped out with a finger.
In vase mode there is no separate inside fillet (the wall is the only thing printed
above the floor), so the wall itself has to lean: at `z_floor` it starts moved inward
by the scoop depth and rises to the full outline.

## Goals, non-goals, anti-goals

- Goals: optional (`scoop = false` by default, geometry unchanged when off); any grid
  size; one closed outline at every height above `z_floor`; overhangs no flatter than 45°;
  rim clearance (`GVB_HANDLE_RIM`, 5 mm) untouched.
- Non-goals: scoops on two walls at once; a true fillet starting horizontal.
- Anti-goals: a silent no-op when the scoop doesn't fit; guessing when it lands on a
  handle wall and can't fit below the pocket.

## Approaches

1. **Plain 45° chamfer.** Simplest, deepest scoop for its rise (rise = depth), but a
   sharp crease where it meets the vertical wall.
2. **Quarter circle trimmed to 45..90°.** Smooth, but shallow: rise = 2.41 × depth.
3. **45° chamfer blended into a 45..90° arc (chosen).** The arc has radius 2d; the
   chamfer covers the bottom 0.41 d, the arc the rest. Tangent-continuous at both ends,
   no crease at the top, and rise = (2√2 − 1) d ≈ 1.83 d: much closer to the chamfer's
   efficiency than a pure arc. The slope is exactly 45° on the chamfer and steepens to
   vertical, so it never goes flatter than 45°.

## Design

- **Parameters** (Customizer group `[Scoop]`, appended to `gvb_bin()` / `gvb_as_printed()`):
  `scoop = false`, `scoop_wall = "front"` (`front` = −Y, `back` = +Y, `left` = −X,
  `right` = +X), `scoop_depth = 0` (0 = auto).
- **Profile:** inset s(t) at height t above `z_floor`: d − t on the chamfer
  (t ≤ (√2 − 1) d), then r − √(r² − (rise − t)²) with r = 2d up to rise, then 0.
- **Cross-section:** the outline with the scoop wall moved in by s(t), as a rounded
  rectangle with the normal 3.75 mm corner radius (the corners move with the wall).
  The solid is built by hulling thin slabs at the chamfer ends and 8 equal-angle arc
  steps; the hull of two parallel rounded rectangles with equal radii has rounded
  rectangles as sections, so every slice is one convex outline. Chords of the arc are
  never flatter than the steepest tangent they span, so the 45° limit holds on the mesh.
- **Auto depth:** `min(7.5, A / 3, fit)`, rounded down to 0.01, where A = space from
  `z_floor` to `z_top − 5`. At 0.8 mm nozzle: 1.8 mm (2 units), 4.2 (3), 6.46 (4), 7.5
  (5+). The auto scoop rises at most 0.61 A, so it ends well below the rim clearance.
- **Fit:** rise ≤ room (A, or the space below a same-wall handle pocket), and
  depth ≤ a third of the outline across the scoop wall.
- **Handles on the same wall:** keep the pocket above the scoop when both fit
  (room = pocket bottom − `z_floor`); auto depth shrinks to fit. Error when auto gives
  less than 1.5 mm (naming the minimum `height_units`) or an explicit depth doesn't fit
  (naming the largest depth that does). At 0.8 mm nozzle a 1×1 needs 5 units (2.51 mm
  scoop); 6 units gives 6.23 mm.
- **Base:** unchanged and full size, so the outside shows a ledge as wide as the depth.
- **Echoes:** `GVB_SETTING scoop_depth`, `GVB_SETTING scoop_rise`.
- **Base-swap provision:** only `z_floor`, `z_top` and the handle profile are read.

## Acceptance

- Off: same mesh as before (facet set compared; volume pinned in tests).
- On: one outline, no holes, at every 0.4 mm slice above `z_floor` for 1×1 and 2×3,
  each wall, 0.8 and 0.4 mm nozzles; inset at `z_floor` + 0.05 equals depth − 0.05;
  inset never drops more than dz per dz; full outline above the rise; base full size.
- Clash rules and bad inputs give `GVB error:` messages.
- Stacking overlap at the seat pitch stays ≈ 0.
