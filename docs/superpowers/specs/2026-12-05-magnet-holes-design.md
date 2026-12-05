# Magnet holes in the feet — short design

Date: 2026-12-05
Status: built as a draft PR (PR B in `vase-bin-features-plan.md`); not print-tested
Builds on: `2026-12-04-gridfinity-vase-bins-design.md`

## Intent

Optional pockets for 6 × 2 mm magnets in the bottom of each foot, so bins stick to a
magnetic baseplate. Standard Gridfinity layout: 4 holes per cell.

## Goals, non-goals, anti-goals

- Goals: off by default (`magnet_holes = false`); geometry unchanged when off; works
  with hollow and solid feet, every grid size and every nozzle.
- Non-goals: screw holes, crush ribs, "refined" side-insert holes, chamfered hole mouths.
- Anti-goals: anything above `z_floor` (the spiral wall must stay one outline); a hole
  roof that breaks into the hollow foot or its bridged ceiling; a hole that cuts the
  foot's outer edge.

## Source values

From gridfinity-rebuilt-openscad (`main`, fetched 2026-12-05):

- `src/core/standard.scad`: `MAGNET_HOLE_RADIUS = 6.5 / 2`,
  `MAGNET_HOLE_DEPTH = MAGNET_HEIGHT + (LAYER_HEIGHT * 2)` = 2 + 2 × 0.2 = **2.4**,
  `HOLE_DISTANCE_FROM_BOTTOM_EDGE = 4.8`.
- `src/core/base.scad` `_base_holes()`: hole centre = base bottom size / 2 − 4.8 in X
  and Y. The foot bottom is 41.5 − 2 × 2.95 = 35.6, so 17.8 − 4.8 = **±13 mm** from the
  cell centre, one hole per quadrant.
- Rebuilt's own press-fit options use smaller holes (refined hole 5.86 mm; crush ribs to
  5.9 mm), which is why 6.5 mm is a loose, glue-in fit.

## Design

- **Parameters** (Customizer group `[Magnets]`, appended to `gvb_bin()` and
  `gvb_as_printed()`): `magnet_holes = false`, `magnet_diameter = 6.5`, `magnet_depth = 2.4`.
- **Holes:** 4 per cell at (±13, ±13), open at z 0, top snapped up to a layer
  boundary (`gvb_magnet_hole_top`). 48-sided polygon, circumscribed, so the flats are
  at the nominal diameter.
- **Hollow feet:** the cavity (`_gvb_cavity`) is reduced by a cylinder boss per hole,
  radius = hole radius + `foot_wall_lines` × w, from z 0 to the roof top = hole top +
  `GVB_CEILING_LAYERS` (3) layers. Three layers, as for the foot ceiling: the first
  bridged layer over the 6.5 mm hole sags. The boss sits on the cavity's floor layer and
  merges with the foot wall, so it prints as ordinary supported layers.
- **Solid feet** (or a cavity that doesn't fit): the holes are just subtracted.
- **Base style:** printed only. `stub` (test-only) ignores the option.
- **Checks** (`gvb_magnet_errors`, `GVB error:`):
  - diameter and depth must be over 0;
  - hole edge to the foot's bottom outline (inset 2.95, the narrowest part of the
    foot) must be at least one line width: `17.8 − 13 − d/2 ≥ w`. 6.5 mm leaves
    1.55 mm. Max diameter: 7.5 at w 1.05, 8.6 at w 0.5;
  - roof top ≤ the bridged foot ceiling's underside (`z_floor − 3 layers`) for hollow
    feet, or ≤ `z_floor` for solid feet, so the boss never cuts into the ceiling.
    Max depth at 0.4 mm layers: 4.8 (hollow) and 6.0 (solid).
- **Echo:** `GVB_SETTING magnet_holes` (count), `magnet_diameter`, `magnet_depth`
  (snapped), `magnet_roof_top`.
- **Vase rule:** everything is below `z_floor`, where the slicer prints normal layers.
  Above `z_floor` nothing changes.

## Acceptance

- Off: CSG export identical to `main` (checked for 2×3 hollow and 1×1 solid + handles).
- On: 4 circular holes per foot at ±13 at z first + 0.1; holes are the only openings in
  the bottom layer; 3 solid layers over each hole; hollow again above the boss; the
  foot ceiling intact; one outline, same as with magnets off, above `z_floor` for 1×1
  and 2×3 at 0.8 and 0.4 nozzles.
- Too-deep or too-wide holes stop the render with the largest value that fits.
