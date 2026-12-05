# Stacking lip — short design

Date: 2026-12-05
Status: built by Claude for review (draft PR); not print-tested
Builds on: `2026-12-04-gridfinity-vase-bins-design.md` (Stacking), `2026-12-04-carry-handles-design.md`

## Intent

Today a bin above rests on the plain rim of the bin below ("stacking is
best-effort"). Add an optional **formed stacking lip**, made by the single vase
wall itself, so the upper bin's feet drop into a socket and can't slide off.

## Goals, non-goals, anti-goals

- Goals: optional (`stacking_lip = false` by default, output unchanged when off);
  every size; stacked bins sit at exactly 7 mm per height unit; works together
  with carry handles.
- Non-goals: the solid, filleted lip of gridfinity-rebuilt (a vase wall can't
  make a solid ledge); grid ridges that let smaller bins lock onto cell positions.
- Anti-goals: anything that breaks the single closed outline per layer; an
  overhang flatter than 45°; a lip that pokes out past the Gridfinity outline.

## Design

**Profile.** The foot is (z, inset) = (0, 2.95) (0.8, 2.15) (2.6, 2.15)
(4.75, 0). With `s` = the seated upper bin's bottom, the wall's **inner** face
follows the foot exactly, so its **outer** face is the foot inset − w:

| z | outer-face inset | slope |
|---|---|---|
| below `s − (2.95 − w)` | 0 (full outline) | vertical |
| `s − (2.95 − w)` → `s` | 0 → 2.95 − w | 45° in |
| `s` → `s + 0.8` | 2.95 − w → 2.15 − w | 45° out (the 0.8 mm step: 0.8 out over 0.8 up, exactly 45°) |
| `s + 0.8` → `s + 2.6` | 2.15 − w | vertical |
| `s + 2.6` → `z_top` | 2.15 − w → about 0 | 45° out (the seat face) |

The foot's 4.75 mm chamfer would reach inset 0 at `s + 4.75`, but the wall's
inner face can't go past inset w (the outer face would leave the outline), so
the wall ends where the chamfer meets inset w: `s + 4.75 − w`. That is the same
contact point as the plain rim, so the rim height barely changes.

Every slope is exactly 45° and every horizontal section is one rounded
rectangle (outline inset by 0–2.95 − w), so it prints as one spiral. The
narrowest opening is the foot's bottom: outline − 2 × 2.95 (35.6 mm on a 1×1),
i.e. the opening near the top narrows by 2.95 − w on each side compared with
the plain wall's inside, or 2.95 mm per side measured from the outline.

**Rim height and pitch (Claude's call).** The seat is the 45° face, not the rim
top, so its height doesn't depend on layers: `s = 7 · height_units` exactly.
`z_top = s + 4.75 − w` **snapped down** to a layer boundary. Snapping down only
trims under one layer off the top of the seat face; snapping up would let the
rim hit the upper foot. With the lip, `gvb_seat_pitch = 7 · height_units`
exactly (without it, it stays within half a layer, as before).

Check: the seat face left under the rim must be at least 0.3 mm tall, else
`GVB error` (only very wide lines, e.g. 2.1 mm at 0.4 mm layers, hit this).

**Handles.** Without the lip the pocket keeps `GVB_HANDLE_RIM` (5 mm) below
`z_top`. With it, the pocket's top sits 0.5 mm (`GVB_LIP_GAP`) below where the
lip starts stepping in: rim clearance = `z_top − lip_start + 0.5` (5.8 mm at
0.8 nozzle defaults). Handles keep their 4-unit minimum (4 units gives a 16.4 mm
pocket, 5 units a full 22 mm one).

**Comparison with gridfinity-rebuilt-openscad.** Its lip line is 0.7 / 1.8 / 1.9
(2.6 deep, 4.4 tall), slightly smaller than the foot for clearance, plus a solid
support under it and a 0.6 mm fillet on the tip. Vase mode can't print the solid
support; here the 45° step-in *is* the support. This design follows the foot
exactly (no clearance) as requested; the seat is a 45° face, so any printed
oversize just makes the upper bin sit a little higher.

**Code.** `gvb_lip_profile()`, `gvb_lip_z_seat()`, `gvb_lip_z_start()`,
`gvb_rim_clear()`, `gvb_lip_opening()`, `gvb_lip_errors()`; `gvb_z_top()` and
`gvb_seat_pitch()` take a trailing `lip = false`. The wall is built from the
profile by `_gvb_profile_solid()` (hulls of thin slabs, trimmed so 45° stays
exactly 45°). Handle functions take an optional `rim` / `lip`. Only `z_floor`,
`z_top`, `w` and the outline are read, so the base-swap provision holds.

## Acceptance

- Off: geometry unchanged (same triangle set as before for 1×1×3, 1×1×4, 2×3×5 with handles).
- On: one outline per slice above the floor and no face steeper-down than 45°,
  for 1×1, 2×3, 1×1 at 0.4 mm, and with handles.
- As printed: a stacked copy at 7·u has no overlap; 0.4 mm lower collides;
  shifted 0.8 mm sideways collides (the socket holds it).
- Handles + lip render, stack and keep the pocket below the lip.

## Doubts for the owner

- No clearance between foot and socket. Real prints have elephant's foot and
  layer steps; if bins stick, a small clearance option is easy (it would lower
  the pitch by the same amount unless the profile is shifted up).
- The model's feet are up to 0.01 mm fatter than nominal on their chamfers
  (hull-slab construction of the existing foot); the tests seat 0.01 mm higher.
