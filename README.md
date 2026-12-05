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

## Label recess

A label shelf that sticks out over the inside of the bin can't print in vase mode. Set
`label = true` instead to get a shallow recessed panel on the **outside** of one wall,
sized for 12 mm label tape (Brother P-touch, Dymo) or a paper slip.

- **Which wall:** `label_wall = "front"` (−Y, the default), `back` (+Y), `left` (−X) or
  `right` (+X).
- **Size:** the flat back of the panel is `label_height` + 0.5 mm tall (12.5 mm by
  default). The panel's top and bottom slope at 45°, so the opening on the wall is
  `label_height` + 0.5 + 2 × depth tall (14.9 mm by default).
- **Depth:** auto is 1.2 mm, or one line width if that's more. Set `label_depth` (up to
  5 mm) to change it; under one line width gives a warning.
- **Width:** auto is the wall length minus 16 mm (8 mm clear of each corner), up to 80 mm:
  25.5 mm on a one-cell wall, 67.5 mm on two cells, 80 mm on three or more. Set
  `label_width` (10 mm or more) to choose; it can't come closer than 8 mm to a corner.
- **Placement:** the panel's top is 5 mm below the rim, like the handles, so stacked bins
  still rest on an unbroken edge.
- **Height:** a 12 mm label needs a bin 4 units tall. A shorter bin stops with an error
  giving the minimum `height_units`.
- **With handles:** the label can't share a wall with a handle. Handles take a pair of
  opposite walls, so with handles on the X walls put the label on `front` or `back`, and
  the other way round. A clash stops with an error.
- **Inside the bin:** the panel shows as a 1.2 mm bump on the inside of the wall.
- The console echoes `label_width`, `label_height`, `label_depth` and `label_recess_height`.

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
| `label` | Add a recessed label panel (see Label recess) |
| `label_wall` | `front` (−Y), `back` (+Y), `left` (−X) or `right` (+X) |
| `label_height` | Height of the label it holds, in mm (default 12) |
| `label_depth`, `label_width` | Recess depth and width in mm. 0 = auto |

Bad inputs stop the render with a `GVB error:` message. Risky ones print a `GVB warning:`.

## Limits

- **Stacking is best-effort.** There's no formed stacking lip: a bin on top rests on
  the rim of the one below, which is fine for small, light bins. The rim height is set
  so stacked bins sit about 7 mm per unit apart (within about one layer).
- No dividers or magnet holes yet. Carry handles are finger pockets, not see-through holes.
- No overhanging label tab (it can't print in vase mode). The label recess is a shallow
  panel on the outside of one wall, on one wall only, and not on a wall that has a handle.
  It needs a bin at least 4 units tall for a 12 mm label.
- 0.4 mm prints and seats, but its 0.5 mm wall is thin.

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

## License

[MIT](LICENSE). Gridfinity was created by Zack Freedman; the dimensions here follow
[gridfinity-rebuilt-openscad](https://github.com/kennetek/gridfinity-rebuilt-openscad) (MIT).
