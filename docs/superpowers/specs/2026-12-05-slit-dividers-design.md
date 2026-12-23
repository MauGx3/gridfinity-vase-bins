# Slit dividers (EXPERIMENTAL) — short design

Date: 2026-12-05
Status: experimental, not print-tested. Needs a test print and a check in the slicer preview.
Builds on: `2026-12-04-gridfinity-vase-bins-design.md`, `2026-12-04-carry-handles-design.md`

## Intent

Dividers that split a vase-mode bin into equal compartments while it still prints as one spiral.

## Why a slit

A free-standing inner wall adds an island (or a hole) to the cross-section, and vase mode prints
only one closed outline. Instead the outer wall folds inward: a narrow slit is cut from the
outside face of the solid inward. The slicer's single perimeter runs in along one side of the slit,
round the tip and back out along the other side. The two passes sit side by side and make a
double-wall fin, 2w + slit thick, inside the bin. The slit stays visible on the outside as a fine
line. Fins come from both opposite walls and stop `divider_gap` apart in the middle, so the
outline is never cut in two.

This is the "unconventional vase mode" slit trick from RC-wing printing, written up in
[vorpal.se, 3D printing with unconventional vase mode (2025)](https://vorpal.se/posts/2025/jun/23/3d-printing-with-unconventional-vase-mode/).

## Slicer behaviour that sets the slit width

- All three slicers have `slice_closing_radius` ("Slice gap closing radius"), default **0.049 mm**.
  Tooltip: "Cracks smaller than 2x gap closing radius are being filled during the triangle mesh
  slicing." So any slit narrower than 0.098 mm is closed and the fin vanishes.
  - Bambu Studio: `src/libslic3r/PrintConfig.cpp`, `set_default_value(new ConfigOptionFloat(0.049))`
    ([source](https://github.com/bambulab/BambuStudio/blob/master/src/libslic3r/PrintConfig.cpp)).
    The common BBL process profile (`resources/profiles/BBL/process/fdm_process_common.json`) doesn't override it.
  - OrcaSlicer: same default in `src/libslic3r/PrintConfig.cpp`
    ([source](https://github.com/SoftFever/OrcaSlicer/blob/main/src/libslic3r/PrintConfig.cpp));
    shown under Quality → Precision ([wiki](https://www.orcaslicer.com/wiki/print_settings/quality/quality_settings_precision)).
  - PrusaSlicer 2.8.1: same default, category Advanced (Print Settings → Advanced → Slicing)
    ([source](https://github.com/prusa3d/PrusaSlicer/blob/version_2.8.1/src/libslic3r/PrintConfig.cpp)).
- Practitioners usually model a ~0.0001 mm slit and set the radius to 0 (vorpal.se above). We
  pick a slit that works with the **default** radius instead, so users don't have to change it.

## Design

- Parameters (new Customizer group `[Dividers (EXPERIMENTAL)]`, appended to `gvb_bin()` and
  `gvb_as_printed()`):
  - `dividers_x = 0`: dividers splitting the X length into equal compartments; fins run along Y,
    cut in from the ±Y walls.
  - `dividers_y = 0`: the same for Y; fins run along X from the ±X walls.
  - **One axis at a time.** Both set is an error: the two sets of slits cross, which cuts the solid
    into separate pieces (several outlines).
  - `divider_slit = 0` (auto **0.15 mm**): 1.5× the 0.098 mm closing width, so the default radius
    leaves it open, and well under w (0.5–1.3 mm) so the passes are 0.15 mm apart and can fuse.
  - `divider_gap = 0` (auto **max(2, 2w) mm**, 2.1 at w = 1.05): the clear opening between the two
    printed fin ends.
- Placement: fin centres at equal steps across the inside (length − 2w), n dividers → n + 1 equal
  centre spacings. Slit depth from the outer face d = (run length − gap − 2w) / 2, because the
  printed fin reaches w past the slit tip.
- Height: from `z_floor` to `z_top − GVB_HANDLE_RIM` (5 mm), snapped down to a layer boundary.
  A bin stacked on top seats at `z_top − (4.75 − w)`, and its feet fill most of the inside, so
  full-height fins would hold it up. Stopping 5 mm below the rim leaves w + 0.25 mm of clearance
  (the stacking test checks zero overlap) and keeps the rim intact.
- Errors (`GVB error:`): non-whole or negative counts; both axes; negative slit/gap; slit ≥ w/2
  (passes can't fuse); gap < w/2 (the slicer's w/2 inner offset could pinch the neck between the
  fin ends and split the outline); compartments under 6 mm clear (names the maximum count); gap
  too big for the size; a fin that runs into a handle pocket.
- Warnings: slit ≤ 0.098 mm (needs a lower closing radius); slit > w/3 (may not fuse); always a
  line saying dividers are experimental.
- Echoes: `divider_axis`, `divider_count`, `divider_slit`, `divider_gap`, `divider_depth`,
  `divider_positions`, `divider_top`, `slice_closing_radius_max` (= slit / 2), and a
  "Slicer setup (dividers)" line naming the setting to keep.
- Handles: fins parallel to the pocketed walls must stay 2w clear of the pocket back; fins coming
  out of a pocketed wall must stay w clear of the pocket width. Otherwise error.
- `gvb_as_printed` keeps the fins' printed material (slit grown by w in XY) so the stacking test
  sees them.

## Acceptance

- Off by default; with it off the geometry is unchanged (same triangle set as main).
- Every slice above the floor is one outline with no holes; below the fin top its perimeter grows
  by 4·n·d and its area drops by 2·n·d·slit (the modelled slits).
- Fin count and positions match the echo; error and warning cases as listed; stacking unchanged.

## Not verified

Not print-tested and not checked in any slicer. In particular: whether the 0.15 mm passes fuse,
how the Arachne wall generator (the code default in both Bambu Studio and OrcaSlicer) treats the slit in spiral mode, and how visible
the slit is from outside.
