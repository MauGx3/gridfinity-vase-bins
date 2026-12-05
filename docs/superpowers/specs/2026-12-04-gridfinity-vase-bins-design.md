# Gridfinity vase-mode bins for large nozzles — design

Date: 2026-12-04
Status: approved by the user, 2026-12-04

## Intent

A parametric OpenSCAD script that generates plain Gridfinity bins meant to be
printed in vase (spiral) mode with **large nozzles (0.6–1.0 mm)**, while still
working at 0.4 mm.

**Why:** every vase-mode Gridfinity script the user has found only prints well
at 0.4 mm. Larger nozzles print faster, and wider lines make walls stronger.
Most existing designs either hard-code a 0.4 mm line width or ship fixed STLs
tuned for a single width.

## Goals

- Any grid size X×Y (integers, 1–8 each) and any height in Gridfinity units.
- Every detail that depends on the wall is computed from the **line width**
  (the real wall thickness in vase mode), not from a fixed number.
- Seats in any standard Gridfinity baseplate.
- Bins can rest on each other (best-effort; the user said stacking isn't a
  priority, so stack strength and large or loaded stacks aren't requirements).
- One print, no post-processing, and **one slicer profile per layer height**
  that works for every bin size.
- Can be published as a MakerWorld Parametric Model Maker customizer.

## Non-goals (v1)

- Dividers, magnet or screw holes, label tabs.
- A formed stacking lip (see Stacking below).
- Half-grid or other non-42 mm sizes.
- A custom vase-specific base. That's planned for later, once this works.
- STEP output and a Python version.

## Anti-goals (would count as failure even if it technically works)

- Needs per-bin slicer fiddling, such as a different layer count for each size.
- Details that vanish or merge at ~1 mm line width.
- Doesn't seat firmly in a standard baseplate.
- Fails to print or to seat in a baseplate at 0.4 mm. (Matching existing
  0.4 mm bins' stacking is not required.)

## Constraints

### Gridfinity dimensions (from gridfinity-rebuilt-openscad `standard.scad`, which follows the spec)

- Grid pitch 42 mm. Each cell's base top is 41.5 × 41.5 mm, corner radius 3.75 mm
  (0.5 mm gap between neighbouring cells).
- Base (foot) profile, bottom up: 45° chamfer of 0.8 mm, vertical 1.8 mm, 45° chamfer
  of 2.15 mm. Total 4.75 mm tall, 2.95 mm inset at the bottom, so the bottom is
  35.6 × 35.6 mm with radius 0.8 mm.
- Base height including the part that ties the feet together: 7 mm.
- Height unit: 7 mm.
- Baseplate profile: 0.7 / 1.8 / 2.15 mm (4.65 mm tall). Its ridges between cells
  fill almost the whole gap between neighbouring feet, so **no material can
  join feet below z ≈ 4.75 mm.**

### Vase mode

- Above the bottom solid layers, every layer must be **one closed outline**.
  Below z = 4.75 mm a multi-cell bin is several separate islands (one per foot),
  so the base can't be spiralled.
- In vase mode the wall is exactly one outer line. Its inner surface is the
  model's outer surface offset inward by the line width `w`.
- The slicer prints the first N layers ("bottom shell layers") normally, then
  spirals. Seen working at N≈18 with a 0.8 mm nozzle (mebert's Printables
  design 1121870).

## Approaches considered

1. **Normal printed base, vase walls (chosen).** The feet are printed as normal
   layers, hollow inside with a bridged ceiling. Bottom shell layers are set so
   the spiral starts just above the base. The script computes that layer count
   from the layer height, so it's the same for every bin size. Pros: any size,
   proper baseplate fit, light feet, one print. Cons: one slicer setting to
   apply; the base isn't pure spiral.
2. **Solid feet.** Same as 1, but the feet are solid. Simpler, but uses more filament
   and time. Kept as a fallback toggle.
3. **1×1 only, pure spiral from layer 1.** No slicer setting needed, but only one
   size.
4. *(Rejected)* **Thin web joining the feet.** Collides with the baseplate ridges.
5. *(Rejected for v1)* **Python/build123d** or **writing G-code directly.** These
   lose the MakerWorld customizer; G-code is also tied to specific printers.

The user picked **1, in OpenSCAD**.

## Design

### Parameters (customizer)

| Name | Default | Notes |
|---|---|---|
| `grid_x`, `grid_y` | 1, 1 | integers 1–8 |
| `height_units` | 4 | integer ≥ 2; 7 mm per unit |
| `nozzle` | 0.8 | 0.4 / 0.6 / 0.8 / 1.0; used for defaults and checks |
| `line_width` | 0 = auto | auto: 0.4→0.5, 0.6→0.8, 0.8→1.05, 1.0→1.3 *(Claude's call: about 1.3 × nozzle, matching the proven 0.8 mm / 1.05 mm setup)* |
| `layer_height` | 0 = auto | auto: half the nozzle, capped at 0.4 mm *(changed 2026-12-05 from 0.3 to match Bambu Studio's 0.40 mm default for a 0.8 nozzle)* |
| `first_layer_height` | 0 = same as layer height | |
| `foot_wall_lines` | 2 | wall of the hollow feet, in line widths |
| `solid_feet` | false | fallback for approach 2 |

### Geometry (bottom up)

1. **Feet (z 0 → 4.75).** One foot per cell with the exact spec outer profile.
   Each foot is **hollow**: a closed cavity whose side walls are at least
   `foot_wall_lines × w` thick everywhere, with a 1-layer solid floor at the bottom
   *(Claude's call, matching the proven design; gives bed adhesion)*. The roof shape
   is left to the builder (flat, or chamfered at 45° to shorten bridges), as long as
   the ceiling is at least 2 layers thick.
2. **Bridge / floor (z `z_join` → `z_floor`).** `z_join` is the first layer
   boundary at or above 4.75 mm, and the feet run straight up to it *(review fix:
   slicers cut each layer at mid-height, so an unsnapped join could print material
   below the 4.65 mm ridge tops)*. One rounded rectangle,
   (42·X − 0.5) × (42·Y − 0.5) mm, radius 3.75 mm, joining all feet.
   `z_floor` = the first layer boundary at or above 7 mm:
   `first_layer_height + k·layer_height`, with k the smallest integer that reaches 7 mm.
3. **Wall (z_floor → `z_top`).** The same outline extruded straight up, solid in
   the model. The slicer's vase mode makes it a single wall of width `w`.

### Stacking (Claude's call, replaces the formed lip)

The wall stays straight to the top. A bin set on top of it drops its feet into the
opening and rests where its upper 45° foot chamfer meets the inner edge of the rim.
Both outlines are offsets of the same rounded rectangle, so they touch along the
whole outer edge, which centres the upper bin by itself. That happens at
`h_seat = 4.75 − w` above the upper bin's bottom (valid while `w < 2.15`).

To keep the stack pitch at 7 mm per unit for any line width:
`z_top = 7·height_units + (4.75 − w)`, snapped to the nearest layer boundary.
The pitch is nominal, within about ±1 layer: the spiral's last loop ramps up,
so the rim has a one-layer step at the seam *(review finding)*. On bins larger
than 1×1, contact breaks for a few mm where the feet's corners meet; the bin
still centres itself.

### Model vs. printed shape (Claude's call, from review)

The exported model is **solid**, as vase mode needs. The tests use a separate
"as printed" shape, the solid hollowed to a wall of `w` above `z_floor`, for the
virtual stack and overlap checks. Risk: someone who prints the MakerWorld file
without vase mode gets a solid block, so the customizer description must say
vase mode is required.

A formed lip that matches the spec stays possible later if this proves too loose.

### Slicer output

The script prints these with `echo()` (and shows them in the customizer
description where possible):

- spiral vase mode: on
- outer wall line width = `w`
- layer height, first layer height
- **bottom shell layers = N**, where N is the number of layers up to `z_floor`;
  bottom shell thickness = 0 so the layer count decides. *(Verify the setting
  names in Bambu Studio, OrcaSlicer and PrusaSlicer before writing the text.)*

N depends only on the layer heights, never on the bin size, so one saved profile
covers every bin.

### Checks (assert or warn)

- `w ≥ nozzle` and `w < 2.15` (otherwise the bin can't seat when stacked); warn
  if `w > 1.6 × nozzle`.
- Layer-height warning based on baseplate clearance, not the nozzle *(review
  fix)*: the chamfers have ~0.35 mm horizontal clearance, and layer steps take up
  to half a layer on each side. Warn when `layer_height / 2 + 0.1 > 0.3`
  (assumes a baseplate printed at 0.2 mm), i.e. above 0.4 mm. The auto layer
  height becomes half the nozzle size, capped at 0.4 mm, the most this check
  allows *(changed 2026-12-05 from 0.3 mm: Bambu Studio's default for a 0.8 mm
  nozzle is 0.40 mm, and the geometry tests pass at 0.4 mm)*.
- `grid_x`, `grid_y`, `height_units` are integers in range.

### Provision for a later pure vase-mode version (requested by the user)

A pure vase-mode version comes after v1. It spirals from the first layers, needs
no special bottom-layer count, and will probably be 1×1 first and later use
the custom base. v1 doesn't build it, but it must leave room for it:

- The base sits behind one selector, `base_style` (v1 only offers `"printed"`),
  in its own module that returns the base solid and `z_floor`. Walls, stacking
  (`z_top`, `h_seat`) and checks only read `z_floor`, `w` and the outline, never
  base internals.
- The echoed slicer settings come from the base style. A pure-vase base would
  report its own (small) bottom-layer count.
- The size checks also come from the base style, so a pure-vase base can limit
  sizes (e.g. 1×1 only) without touching anything else.
- Acceptance for v1 includes a stub check: swapping in a dummy base with a different
  `z_floor` still renders and keeps the 7 mm stack pitch.

### Packaging

- One self-contained `.scad` file with customizer annotations and no external
  libraries, so it runs in MakerWorld's Parametric Model Maker. *(Builder: confirm
  which OpenSCAD version and features PMM supports.)*

## Acceptance

- Renders without errors from the OpenSCAD CLI for 1×1, 2×1 and 3×2 at
  nozzles 0.4, 0.6 and 0.8, and the mesh is manifold.
- Automated slice checks on the exported STL: a single closed outline at
  every z ≥ `z_floor`; one island per cell below 4.75 mm.
- A virtual stack (two bins in OpenSCAD) shows no overlap and a pitch of
  7·height_units mm.
- Printed by the user with a 0.8 mm nozzle: a 1×1 and a 2×1 seat firmly
  in a standard baseplate and print as one job using the echoed settings.
  A 1×1 at 0.4 mm prints and seats.

## Decided by the user

- Purpose: large nozzles for speed and strength.
- Plain bin only in v1.
- Multi-cell bins are needed. Custom base later.
- OpenSCAD.
- Normal printed base with vase walls (approach 1).
- Make room for a pure vase-mode version after v1.
- Stacking isn't a priority: keep the simple rim; a lip may come later if test
  prints call for it.

## Left to the builder

- Shape of the cavity roof, within the constraints above.
- Code structure, `$fn`, file layout, test tooling (e.g. Python + trimesh
  for the slice checks).
- Exact slicer setting names and the wording of the echoed instructions.
