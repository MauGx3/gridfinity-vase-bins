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
  a bin stacked on top still seats.
- The slit shows on the outside as a fine vertical line.
- With `handles` on, fins must stay clear of the pockets; the script stops with an error if one
  would run into a pocket.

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
| `dividers_x`, `dividers_y` | EXPERIMENTAL: number of slit dividers across X or Y (one axis at a time; see Dividers) |
| `divider_slit` | Slit width in mm. 0 = auto (0.15) |
| `divider_gap` | Opening between the fin ends in mm. 0 = auto (2 line widths, at least 2) |
| `magnet_holes` | Add 4 magnet holes per cell in the feet (see Magnet holes) |
| `magnet_diameter`, `magnet_depth` | Hole size in mm (default 6.5 × 2.4, for 6 × 2 mm magnets) |

Bad inputs stop the render with a `GVB error:` message. Risky ones print a `GVB warning:`.

## Limits

- **Stacking is best-effort.** There's no formed stacking lip: a bin on top rests on
  the rim of the one below, which is fine for small, light bins. The rim height is set
  so stacked bins sit about 7 mm per unit apart (within about one layer).
- No label tabs yet. Carry handles are finger pockets, not see-through holes.
- Dividers are experimental and not print-tested. They're fins with a gap in the middle, not
  sealed walls; one axis at a time; they stop 5 mm below the rim; and they rely on the slicer's
  slice gap closing radius staying below 0.075 mm.
- Magnet holes are plain glue-in pockets: no screw holes, crush ribs or side-insert
  ("refined") holes. They are not print-tested yet; the press-fit diameter needs a test
  print on your printer.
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
