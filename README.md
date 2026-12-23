# Gridfinity vase-mode bins for large nozzles

An OpenSCAD generator for plain [Gridfinity](https://gridfinity.xyz/) bins printed in
**vase (spiral) mode**, with every detail sized from your **line width**. That makes it
work with 0.6, 0.8 and 1.0 mm nozzles as well as 0.4 mm: fewer, wider lines give faster
prints and stronger walls.

- Any size from 1×1 to 8×8, any height from 2 units (7 mm each).
- Seats in standard Gridfinity baseplates.
- One print, no post-processing, and one slicer profile per layer height for every bin size.

## How it prints

The base (the feet that sit in the baseplate) prints as normal layers. The feet are
hollow, with a bridged ceiling. Once the base is done, the slicer switches to a single
spiral wall for the rest of the bin. You tell the slicer where to switch with the
**bottom shell layers** setting. The script works that number out from your layer
height, and it's the same for every bin size.

The wall is one line thick, so the **line width is the wall thickness**.

## Quick start

1. Open `gridfinity_vase_bin.scad` in OpenSCAD (2021.01 or newer), or in MakerWorld's
   Parametric Model Maker.
2. Set the size (`grid_x`, `grid_y`, `height_units`) and your `nozzle`. Leave the
   other settings at 0 for the defaults.
3. Render (F6) and export the STL. The console shows the slicer settings, for example:

   ```
   GVB_SETTING bottom_shell_layers=18
   Slicer setup (Bambu Studio / OrcaSlicer): Spiral vase = on; Bottom shell layers = 18; ...
   ```

4. Apply those settings in your slicer, then slice and print.

## Slicer settings

| What | Bambu Studio / OrcaSlicer | PrusaSlicer |
|---|---|---|
| Vase mode | Others → Special mode → **Spiral vase** | Print settings → Layers and perimeters → **Spiral vase** |
| Where the spiral starts | **Bottom shell layers** = echoed value | Solid layers → **Bottom** = echoed value |
| Bottom thickness override | Bottom shell thickness = 0 (greyed out in vase mode, which is fine) | Minimum shell thickness → Bottom = 0 |
| Wall thickness | Line width → **Outer wall** = echoed line width | Extrusion width → **External perimeters** = echoed line width |
| Layers | Layer height and Initial layer height as echoed | Layer height and First layer height as echoed |

Bambu Studio's names are confirmed in its manual and issue tracker. The OrcaSlicer and
PrusaSlicer names are from their settings panels as commonly documented
(unverified against official docs; check the tooltip if a name differs).

Defaults by nozzle (when `line_width` and `layer_height` are 0):

| Nozzle | Line width (wall) | Layer height | Bottom shell layers |
|---|---|---|---|
| 0.4 | 0.5 | 0.2 | 35 |
| 0.6 | 0.8 | 0.3 | 24 |
| 0.8 | 1.05 | 0.4 | 18 |
| 1.0 | 1.3 | 0.4 | 18 |

Layer height is capped at 0.4 mm by default. With a 0.8 mm nozzle that matches Bambu
Studio's default process ("0.40mm Standard": 0.4 mm layers and first layer). Thicker
layers turn the angled faces of the feet into steps that can stop the bin seating in
the baseplate, so the script warns above 0.4 mm.

Bottom shell layers by layer height (first layer = layer height): **18** at 0.4 mm,
**24** at 0.3 mm, **35** at 0.2 mm. To print a 0.8 mm nozzle at 0.3 mm, set
`layer_height = 0.3`. The console always echoes the matching value.

Line width: Bambu Studio's 0.8 mm nozzle profile uses 0.82 mm lines; the script's auto
wall is 1.05 mm. Both work. Set the slicer's outer wall line width to whatever the
script echoes, or set `line_width = 0.82` to keep Bambu's value.

## Print time and filament

Estimates for a plain bin (hollow feet; no handles, lip, label or magnets) at each
nozzle's defaults from the table above, in PLA. They are **estimates from the model,
not slicer output**: see "How these were made" below.

Standard hotend, bins 6 units (42 mm) tall: time · grams · metres

| Bin | 0.4 mm | 0.6 mm | 0.8 mm | 1.0 mm |
|---|---:|---:|---:|---:|
| 1×1 | 21 min · 9 g · 3.0 m | 15 min · 12 g · 4.1 m | 12 min · 15 g · 4.9 m | 12 min · 17 g · 5.7 m |
| 2×1 | 28 min · 16 g · 5.4 m | 22 min · 22 g · 7.3 m | 19 min · 27 g · 8.8 m | 21 min · 30 g · 10.0 m |
| 2×2 | 44 min · 29 g · 9.7 m | 35 min · 39 g · 12.8 m | 34 min · 46 g · 15.2 m | 37 min · 52 g · 17.0 m |
| 3×2 | 1 h 00 min · 42 g · 13.9 m | 49 min · 55 g · 18.3 m | 48 min · 66 g · 21.6 m | 52 min · 73 g · 24.0 m |
| 4×2 | 1 h 15 min · 55 g · 18.2 m | 1 h 04 min · 72 g · 23.8 m | 1 h 03 min · 85 g · 28.0 m | 1 h 08 min · 94 g · 31.1 m |
| 4×4 | 2 h 18 min · 103 g · 34.0 m | 2 h 01 min · 133 g · 43.8 m | 1 h 57 min · 155 g · 51.1 m | 2 h 04 min · 170 g · 56.0 m |

For another height, add or take away this much per height unit (7 mm), standard hotend:

| Bin | 0.4 mm | 0.6 mm | 0.8 mm | 1.0 mm |
|---|---:|---:|---:|---:|
| 1×1 | 2.3 min · 0.6 g · 0.21 m | 1.6 min · 1.0 g · 0.33 m | 1.2 min · 1.3 g · 0.43 m | 1.2 min · 1.7 g · 0.56 m |
| 2×1 | 2.3 min · 1.0 g · 0.32 m | 1.6 min · 1.6 g · 0.52 m | 1.3 min · 2.0 g · 0.67 m | 1.6 min · 2.6 g · 0.85 m |
| 2×2 | 2.3 min · 1.3 g · 0.43 m | 1.6 min · 2.1 g · 0.70 m | 1.7 min · 2.7 g · 0.90 m | 2.2 min · 3.5 g · 1.15 m |
| 3×2 | 2.3 min · 1.6 g · 0.55 m | 1.7 min · 2.7 g · 0.88 m | 2.2 min · 3.4 g · 1.13 m | 2.8 min · 4.4 g · 1.45 m |
| 4×2 | 2.3 min · 2.0 g · 0.66 m | 2.0 min · 3.2 g · 1.05 m | 2.6 min · 4.1 g · 1.37 m | 3.4 min · 5.3 g · 1.75 m |
| 4×4 | 2.3 min · 2.7 g · 0.88 m | 2.7 min · 4.3 g · 1.41 m | 3.5 min · 5.6 g · 1.84 m | 4.5 min · 7.1 g · 2.35 m |

High-flow hotend, 6 units tall: time only (filament is the same as above)

| Bin | 0.4 mm | 0.6 mm | 0.8 mm | 1.0 mm |
|---|---:|---:|---:|---:|
| 1×1 | 21 min | 14 min | 11 min | 10 min |
| 2×1 | 28 min | 19 min | 15 min | 14 min |
| 2×2 | 44 min | 29 min | 24 min | 23 min |
| 3×2 | 1 h 00 min | 40 min | 32 min | 32 min |
| 4×2 | 1 h 15 min | 50 min | 42 min | 42 min |
| 4×4 | 2 h 18 min | 1 h 31 min | 1 h 19 min | 1 h 18 min |

What the numbers say:

- **Wider nozzles are faster, up to 0.8 mm.** With the standard hotend the filament's
  flow limit (21 mm³/s), not the wall speed, sets the pace from 0.6 mm up, so the 1.0 mm
  nozzle's thicker wall makes it slightly *slower* than 0.8 mm. With a high-flow hotend
  (40 mm³/s), 1.0 mm catches up with 0.8 mm.
- **The base takes most of the time on larger bins.** The base is printed solid up to
  the floor (about 7 mm), so on a 4×4 it is 80–90% of the time and about 80–85% of the
  filament. The wall itself is cheap.
- **Small bins wait on cooling.** Each layer takes at least 4 seconds (the filament's
  minimum layer time), which is why a 0.4 mm nozzle adds 2.3 minutes per unit whatever
  the bin's size.
- **Wider lines use more filament**, because the wall and the feet's walls are thicker:
  1.6–1.9× the 0.4 mm nozzle's grams at 1.0 mm.
- Handles, a label, the stacking lip, magnet holes and solid feet aren't estimated. Solid
  feet add the most, since they fill the base's hollows.

### How these were made

- **Not sliced in Bambu Studio.** `scripts/estimate.py` renders each bin with OpenSCAD,
  cuts the mesh into layers and adds up the plastic: the base's layers as solid, the
  wall as one line of the echoed width. Time per layer is the path length at Bambu
  Studio's P2S "Standard" profile speeds (wall 200 mm/s, solid infill 250 mm/s, bridges
  and first layer slower), capped by Bambu PLA Basic's flow limit (21 mm³/s standard,
  40 mm³/s high-flow) and a 4 s minimum layer time. The base's time is then scaled up
  to cover acceleration and travel, by a factor fitted to PrusaSlicer 2.7's estimate
  with the same speeds (the wall matched PrusaSlicer without one).
- Filament: Bambu PLA Basic, 1.26 g/cm³, 1.75 mm. Grams come out 3–8% below
  PrusaSlicer's figure, which assumes slightly overlapping lines.
- The P2S has no 1.0 mm nozzle profile; 1.0 mm uses the 0.8 mm profile's speeds with
  the script's 1.3 mm line.
- Times leave out the printer's start-up (heating, homing, calibration), usually a few
  minutes. Bambu Studio's own estimate hasn't been compared against these yet and
  may differ.
- Raw data: [`docs/estimates.csv`](docs/estimates.csv). To refresh it after changing the
  script, see Development.

## Carry handles

Set `handles = true` to add a finger pocket on each of two opposite walls, so you can
carry a bin level with one hand on each side. Each pocket dips inward with 45° slopes
above and below it, so the bin still prints as one spiral, and the footprint doesn't change.

- **Which walls:** `handle_ends = "short"` puts the pockets on the walls across the
  bin's longer axis (the X walls on a square bin). `long` uses the other pair.
- **Width:** up to 80 mm, always 8 mm clear of the corners. A wall one cell long gets
  25.5 mm (one finger, maybe two), two cells 67.5 mm, three or more 80 mm (four fingers).
- **Height:** a full pocket (22 mm tall, 9 mm deep) needs a bin 5 units tall. At 4 units
  the pocket is shallower. Below that the script stops with an error giving the minimum
  `height_units`.
- **Placement:** the pocket's top stays 5 mm below the rim, so stacked bins still rest on
  an unbroken edge.
- **Inside the bin:** each pocket shows as a bump up to 9 mm deep on the inside of the wall.
- The slicer settings don't change. The console also echoes `handle_height` and
  `handle_depth`.
- With the stacking lip on, the pocket's top sits 0.5 mm below where the lip starts
  instead (about 5.8 mm below the rim with a 0.8 mm nozzle). 4 units still works.

## Stacking lip

Set `stacking_lip = true` to give the top of the bin a socket that the bin above drops
its feet into, so a stack can't slide apart. The single wall forms it: near the top it
steps inward at 45°, then flares back out at 45° toward the full outline. Its inside
follows the Gridfinity foot (0.8 mm chamfer, 1.8 mm straight, then the 45° seat), so
the outside of the upper bin's outer feet sits on the inside of the wall. It still
prints as one spiral and every slope is 45°.

- **Pitch:** stacked bins sit exactly 7 mm per height unit apart. The rim is snapped
  down to a layer, which only trims the top of the 45° seat: the final flare stops
  short of the full outline by less than one layer height per side (0.1–0.3 mm with
  the 0.8 mm nozzle defaults, depending on `height_units`).
- **Narrower opening:** the lip's throat, its narrowest point and level with where the
  bin above rests, is the size of a foot's bottom: 2.95 mm in from the outline on each
  side (35.6 × 35.6 mm on a 1×1). That is 2.95 − line width (about 1.9 mm) narrower per
  side than the plain wall's inside. Above the throat the wall flares back out, so at
  the very top the inside is only about 1.2–1.4 mm in from the outline (0.8 mm nozzle
  defaults). The lip takes the top 5.6 mm or so of the wall.
- **Fit:** the socket has no clearance: it's the exact foot shape. The seat is a 45°
  face, so a slightly oversized print just sits a little higher. Not print-tested yet.
- Only bins of the same size nest in each other's lip.
- The console also echoes `stack_pitch`, `lip_start` (where the step-in starts) and
  `lip_opening`. Very wide lines (around 2 mm) leave no seat and stop with a `GVB error:`.

## Dividers (EXPERIMENTAL)

> **Experimental and not print-tested.** Check the slicer preview before printing: each
> divider should show as a fin going into the bin. If a fin is missing, see the slicer setting below.

Vase mode can't print a separate inner wall: it prints one outline per layer. So each divider is
the outer wall folded inward. The model has a thin slit (0.15 mm) cut in from the outside; the
slicer's single wall runs in along one side of the slit and back out along the other, and the two
passes make a double-wall fin. Fins come in from both opposite walls and stop a small gap apart
in the middle, so the wall stays one loop.

- `dividers_x = N` splits the X length into N + 1 equal compartments (fins run along Y).
  `dividers_y` does the same for Y. **Use one axis at a time**: crossing fins would cut the wall
  into separate pieces, so setting both is an error.
- `divider_gap` is the opening between the two fin ends in the middle. Auto: 2 line widths,
  at least 2 mm (2.1 mm with a 0.8 mm nozzle). Small parts can pass through it.
- `divider_slit` is the slit width. Auto: 0.15 mm.
- Fins are about 2 line widths thick (2.25 mm with a 0.8 nozzle) and stop 5 mm below the rim, so
  a bin stacked on top still seats. With `stacking_lip` on they stop below the lip instead (the
  same clearance handles, the label and the scoop keep), so the lip and the feet of the bin on
  top stay clear.
- The slit shows on the outside as a fine vertical line.
- With `handles` on, fins must stay clear of the pockets; the script stops with an error if one
  would run into a pocket.
- With `label` on, fins must not cut through the label recess. If the label is on a wall the fins
  come out of and a fin lands inside the recess's width, the script stops with an error: narrow
  `label_width`, move the label to a wall parallel to the fins, or split the other axis.
- With `wall_ribs` on, ribs that would land on a fin (within the rib's half width plus a line
  width either side) are left out on the walls the fins come out of; `ribs` in the console
  counts only the ribs made. `wall_beads` run round the whole bin, and the slits cut through
  them. With `top_hoop` on, the fins stop under the hoop, so it drops in over them.
- With `scoop` on a wall the fins come out of, the slits run through the scooped face, so those
  fins start at the scooped wall and are shorter at the floor (the gap in the middle stays the
  same). A scoop on a wall parallel to the fins must leave the outer fins clear, or it's an error.

**Slicer setting to keep:** *Slice gap closing radius* (Bambu Studio / OrcaSlicer: Quality →
Precision; PrusaSlicer: Print Settings → Advanced → Slicing) fills any crack narrower than twice
its value. Its default is 0.049 mm in all three slicers, which leaves the 0.15 mm slit open.
**Keep it below half the slit (0.075 mm)**, or the slits close and the fins vanish. The console
echoes the limit as `slice_closing_radius_max`, along with `divider_positions`, `divider_depth`
and `divider_top`.

## Magnet holes

Set `magnet_holes = true` to add 4 magnet pockets to the bottom of each foot, for
6 × 2 mm magnets and magnetic baseplates. Size and layout follow
gridfinity-rebuilt-openscad: 6.5 mm across, 2.4 mm deep, 13 mm out from each cell's
centre in X and Y.

- **Where:** the holes are in the base, which prints as normal layers, so vase mode
  isn't affected. The spiral wall above the floor is unchanged.
- **Hollow feet:** each hole gets a solid boss inside the hollow foot, with 3 solid
  layers over the hole so its bridged roof prints cleanly. With `solid_feet = true`
  the holes are simply cut out.
- **Fit (press fit vs glue):** 6.5 mm is a loose fit: drop the magnet in with a dab of
  glue (CA or epoxy). For a press fit, try about 6.1–6.2 mm, after a test print: how
  tight it ends up depends on your printer, nozzle and filament. Check the magnets'
  polarity matches the baseplate before the glue sets.
- **Depth:** 2.4 mm suits 2 mm magnets. The hole top is rounded up to a whole layer.
  The script stops with a `GVB error:` if the hole is too wide for the foot (its edge
  must stay at least one line width inside the foot's bottom edge; about 7.5 mm max at
  a 1.05 mm line width) or too deep to leave the 3-layer roof below the floor (about
  4.8 mm max with hollow feet at 0.4 mm layers). Both messages give the largest value
  that fits.
- The slicer settings don't change. The console also echoes `magnet_holes` (the
  count), `magnet_diameter`, `magnet_depth` and `magnet_roof_top`.

## Label recess

A label shelf that sticks out over the inside of the bin can't print in vase mode. Set
`label = true` instead to get a shallow recessed panel on the **outside** of one wall,
sized for 12 mm label tape (Brother P-touch, Dymo) or a paper slip.

- **Which wall:** `label_wall = "front"` (−Y, the default), `back` (+Y), `left` (−X) or
  `right` (+X).
- **Size:** the flat back of the panel is `label_height` + 0.5 mm tall (12.5 mm by
  default). The panel's top and bottom slope at 45°, so the opening on the wall is
  `label_height` + 0.5 + 2 × depth tall (14.9 mm by default).
- **Depth:** auto is 1.2 mm, or one line width (rounded up to 0.01 mm) if that's more.
  Set `label_depth` (up to 5 mm) to change it; under one line width gives a warning.
- **Width:** auto is the wall length minus 16 mm (8 mm clear of each corner), up to 80 mm:
  25.5 mm on a one-cell wall, 67.5 mm on two cells, 80 mm on three or more. Set
  `label_width` (10 mm or more) to choose; it can't come closer than 8 mm to a corner.
- **Placement:** the panel's top is 5 mm below the rim, like the handles, so stacked bins
  still rest on an unbroken edge. With the stacking lip on it sits 0.5 mm below where
  the lip starts instead (5.8–6 mm below the rim with a 0.8 mm nozzle), like the
  handles.
- **Height:** a 12 mm label needs a bin 4 units tall, with or without the stacking lip.
  The lip moves the panel down about 1 mm, so a few label heights need one more unit
  with it (a 14 mm label: 4 units, or 5 with the lip). A shorter bin stops with an
  error giving the minimum `height_units`.
- **With handles:** the label can't share a wall with a handle. Handles take a pair of
  opposite walls, so with handles on the X walls put the label on `front` or `back`, and
  the other way round. A clash stops with an error.
- **Inside the bin:** the panel shows as a 1.2 mm bump on the inside of the wall.
- The console echoes `label_width`, `label_height`, `label_depth` and `label_recess_height`.

## Scoop

Set `scoop = true` to curve the inside of one wall up from the floor, so small parts
slide out with a finger instead of hiding in the corner. Vase mode has no separate
inside fillet: the wall itself leans. At the floor the chosen wall starts moved in by
the scoop depth and rises to the full outline along a concave curve.

- **Shape:** a 45° chamfer at the bottom that blends into a quarter-circle arc (radius
  twice the depth) ending vertical. The wall never leans flatter than 45°, so it prints
  without support. It rises about 1.83 × the depth.
- **Which wall:** `scoop_wall = "front"` (−Y, the default), `back` (+Y), `left` (−X) or `right` (+X).
- **Depth:** `scoop_depth = 0` picks it for you: a third of the space between the floor
  and the rim clearance, at most 7.5 mm (about 13.7 mm of rise). That gives 1.8 mm at
  2 units, 4.2 mm at 3 units, 6.5 mm at 4 units and 7.5 mm from 5 units up (0.8 mm nozzle).
  Set a number to choose it yourself; it must stay below the 5 mm rim clearance and at
  most a third of the bin's size across that wall.
- **Outside:** the base stays full size, so a small ledge (as wide as the depth) shows on
  the outside of that wall, just above the feet.
- **With handles:** if the pockets land on the scoop's wall (for example `scoop_wall =
  "front"` with `handle_ends = "long"` on a square bin), the scoop has to fit below the
  pocket. Auto depth shrinks to fit; if less than 1.5 mm fits, or your depth doesn't fit,
  the script stops with an error saying what to change (usually `height_units` 6 or more).
  Pockets on the other walls don't affect the scoop.
- **With the stacking lip:** the scoop stays below the lip's rim clearance (0.5 mm below
  where the lip starts, like handles and the label), so auto depth is a little smaller:
  3.8 mm at 3 units and 6.13 mm at 4 units (0.8 mm nozzle); 7.5 mm from 5 units up.
- **With a label on the same wall:** the label recess stays at the top and the scoop goes
  below it, so auto depth shrinks to fit (2.46 mm for a 12 mm label at 4 units). If less
  than 1.5 mm fits, the script stops with an error giving the minimum `height_units`, or
  move the scoop or the label to another wall. A label on another wall doesn't matter.
- **With magnet holes:** no effect; the holes are in the base.
- The console echoes `scoop_depth` and `scoop_rise`. The slicer settings don't change.

## Strength: ribs, beads and the top hoop

A vase-mode bin is a single 1 mm wall, so big bins flex: long walls bow and the open top
edge squeezes in when you grab it. Vase mode can't make the wall thicker, but it can
shape it. All of these are off by default.

- **Ribs** (`wall_ribs = true`): vertical V-grooves pressed into each wall, like
  corrugated card. They stop flat walls bowing. Each groove is `groove_depth` deep
  (default 2 mm) and twice as wide, `rib_pitch` apart (default 10 mm), at least 8 mm
  from the corners: 3 per one-cell wall, 7 per two-cell wall. They run from 2 mm above
  the floor to just under the rim clearance and end in 45° points, so nothing overhangs.
  Walls with a handle, the label recess or the scoop get no ribs.
- **Beads** (`wall_beads = 1` to `4`): horizontal V-grooves all the way round, like
  the rings on a tin can. They stop the top edge squeezing in. The top bead sits just
  under the rim clearance; the others are spaced evenly below it. Next to a handle or
  label the bead is filled back in, so it stops 3 mm short of the pocket.
- **Top hoop** (`top_hoop = true`, then render again with `part = "hoop"`): a ring
  you print separately, **normally (spiral vase off)**, and drop into the bin from the
  top. It works like a thicker rim. It sits just under the rim clearance, so stacked
  bins still seat. With beads it rests on the top bead (with ribs only, on the rib
  tops); without either it is held by friction only and you get a warning.
  - Default size: 6 mm tall (`hoop_height`), 3.15 mm thick on a 0.8 nozzle (auto:
    whole line widths, at least 2.5 mm; `hoop_thickness`), with 0.2 mm clearance to
    the wall (`hoop_clearance`; raise it if the hoop is too tight).
  - With the label recess the hoop gets a notch that slides past the recess's bump on
    the inside of the wall.
  - Not with handles (the 9 mm pocket would cut the ring in two) or the stacking lip
    (the hoop can't pass the lip's narrow throat). Both stop with an error.
  - Render the bin with `top_hoop = true` too: that leaves the hoop's 6 mm free of
    ribs and beads. Use the same size and options for the bin and the hoop.
- **With the scoop:** beads follow the scoop's lean, and the scoop must stay below the
  hoop (an explicit `scoop_depth` that rises into it stops with an error).
- **Height:** ribs need a bin 3 units tall, one bead 3 units, a bead plus the hoop
  4 units (at default settings). A shorter bin stops with an error giving the minimum
  `height_units`.
- **Inside the bin:** each groove shows as a ridge on the inside, so the bin holds a
  little less.
- The console echoes `ribs` (how many), `rib_span`, `bead_tops`, `groove_depth`, and
  `hoop_bottom` / `hoop_thickness` / `hoop_size` (the hoop's outer size).

## Parameters

| Parameter | What it does |
|---|---|
| `grid_x`, `grid_y` | Size in 42 mm grid cells (1–8) |
| `height_units` | Height in 7 mm units (2 or more) |
| `nozzle` | Your nozzle diameter, used for defaults and checks |
| `line_width` | Wall thickness = outer wall line width. 0 = auto. Must be at least the nozzle and under 2.15 mm |
| `layer_height`, `first_layer_height` | 0 = auto (half the nozzle, max 0.4; first = same) |
| `foot_wall_lines` | Thickness of the hollow feet's walls, in line widths (default 2) |
| `solid_feet` | Print the feet solid instead of hollow (more filament, simpler bridging) |
| `base_style` | `printed` for now; a pure vase-mode base is planned |
| `handles` | Add carry finger pockets (see Carry handles) |
| `handle_ends` | `short` or `long`: which pair of walls gets the pockets |
| `magnet_holes` | Add 4 magnet holes per cell in the feet (see Magnet holes) |
| `magnet_diameter`, `magnet_depth` | Hole size in mm (default 6.5 × 2.4, for 6 × 2 mm magnets) |
| `stacking_lip` | Form a stacking socket at the top of the wall (see Stacking lip) |
| `label` | Add a recessed label panel (see Label recess) |
| `label_wall` | `front` (−Y), `back` (+Y), `left` (−X) or `right` (+X) |
| `label_height` | Height of the label it holds, in mm (default 12) |
| `label_depth`, `label_width` | Recess depth and width in mm. 0 = auto |
| `scoop` | Curve one wall up from the floor for scooping parts (see Scoop) |
| `scoop_wall` | `front` (−Y), `back`, `left` or `right` |
| `scoop_depth` | How far in the wall starts at the floor, mm. 0 = auto |
| `wall_ribs`, `rib_pitch` | Vertical V-grooves in the walls, and their spacing in mm (see Strength) |
| `wall_beads` | Horizontal V-grooves round the bin, 0–4 |
| `groove_depth` | Depth of ribs and beads in mm (default 2, up to 4) |
| `top_hoop` | Leave room under the rim for the separately printed hoop |
| `hoop_height`, `hoop_thickness`, `hoop_clearance` | Hoop size in mm (thickness 0 = auto) |
| `part` | `bin` (vase mode) or `hoop` (print normally) |
| `dividers_x`, `dividers_y` | EXPERIMENTAL: number of slit dividers across X or Y (one axis at a time; see Dividers) |
| `divider_slit` | Slit width in mm. 0 = auto (0.15) |
| `divider_gap` | Opening between the fin ends in mm. 0 = auto (2 line widths, at least 2) |

Bad inputs stop the render with a `GVB error:` message. Risky ones print a `GVB warning:`.

## Limits

- **Stacking without the lip is best-effort.** By default a bin on top rests on the
  rim of the one below, which is fine for small, light bins. The rim height is set so
  stacked bins sit about 7 mm per unit apart (within about one layer). Turn on
  `stacking_lip` for a formed socket at exactly 7 mm per unit; its throat (the
  narrowest point) is 2.95 mm in from the outline on each side, and it isn't
  print-tested yet.
- No overhanging label tabs (a tab can't print in vase mode). Carry handles are finger
  pockets, not see-through holes.
- Dividers are experimental and not print-tested. They're fins with a gap in the middle, not
  sealed walls; one axis at a time; they stop below the rim clearance (5 mm, or below the
  stacking lip); and they rely on the slicer's slice gap closing radius staying below 0.075 mm.
- The label recess is a shallow panel on the outside of one wall, on one wall only, and
  not on a wall that has a handle. It needs a bin at least 4 units tall for a 12 mm label.
- Magnet holes are plain glue-in pockets: no screw holes, crush ribs or side-insert
  ("refined") holes. They are not print-tested yet; the press-fit diameter needs a test
  print on your printer.
- The scoop is on one wall only, and it is a lean of the wall, not a true fillet: its
  bottom starts at 45°, never flat, and it leaves a small ledge outside that wall. A scoop
  and handle pockets on the same wall need a tall bin (6 units for a useful scoop).
- 0.4 mm prints and seats, but its 0.5 mm wall is thin.
- Ribs, beads and the top hoop are not print-tested yet. The hoop's 0.2 mm clearance
  may need adjusting for your printer.

## MakerWorld notes

- Parametric Model Maker (PMM) has no official reference page. Bambu staff say it follows
  the standard OpenSCAD Customizer. This script uses only Customizer groups, sliders and
  dropdowns, and no libraries or includes, which PMM doesn't handle reliably for local files.
- **Bins wider than about 5 cells (over ~235 mm) may fail 3MF generation on MakerWorld**,
  which auto-arranges on a plate. Bambu staff mention a practical limit of about 240 × 235 mm.
  Larger bins render fine in desktop OpenSCAD.
- Whether PMM shows the `echo` slicer settings to users is unverified. That's why the
  same instructions are in the file's header comment. Put them in the MakerWorld
  description too.
- The PMM OpenSCAD version is unverified. The script needs OpenSCAD 2019.05 or newer
  (it uses `assert` and list comprehensions with `if`).

Sources: Bambu forum threads collected in
[nelsonjchen/unofficial-makerworld-parametric-model-maker-openscad-docs](https://github.com/nelsonjchen/unofficial-makerworld-parametric-model-maker-openscad-docs)
(compatibility rules and gotchas pages).

## Development

Design and plan: `docs/superpowers/specs/` and `docs/superpowers/plans/`.

```
sudo apt-get install openscad
pip install -r requirements-dev.txt
pytest            # full suite, includes an 8×8 render (about 1 minute)
pytest -m "not slow"
```

The tests drive the OpenSCAD CLI. They evaluate the script's functions and slice the
exported meshes with trimesh to check the geometry: one outline per foot below the
join, one outline above the floor, the hollow feet's wall thickness, and the stacking
pitch.

The print-time and filament tables come from `scripts/estimate.py`. After any change
that affects the plain bin's shape or the nozzle defaults (wall, feet, base, line width,
layer height), regenerate them:

```
python scripts/estimate.py --markdown   # renders 48 bins (a few minutes), rewrites
                                        # docs/estimates.csv and prints the tables
```

Paste the printed tables into "Print time and filament" and update the notes under them
if the pattern changed. `--from-csv --markdown` reprints the tables without rendering.

## License

[MIT](LICENSE). Gridfinity was created by Zack Freedman; the dimensions here follow
[gridfinity-rebuilt-openscad](https://github.com/kennetek/gridfinity-rebuilt-openscad) (MIT).
