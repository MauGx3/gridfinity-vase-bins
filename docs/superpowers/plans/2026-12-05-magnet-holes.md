# Magnet Holes Implementation Plan

**Goal:** Optional 6.5 × 2.4 mm magnet holes, 4 per cell, in the base of a vase-mode bin.

**Spec:** `docs/superpowers/specs/2026-12-05-magnet-holes-design.md`

**Tech stack:** OpenSCAD 2021.01, pytest + trimesh + shapely (`tests/helpers.py`).

## Constraints

- Off by default; with it off the CSG tree is identical to `main` (separate `if`
  branches, no extra `group()`).
- New parameters appended at the end of `gvb_bin()`, `gvb_as_printed()` and `gvb_base()`.
- Nothing above `z_floor` changes.

## Tasks

1. **Functions and checks** (`// === magnets ===` section): `gvb_magnet_hole_top`,
   `gvb_magnet_roof_top`, `gvb_magnet_roof_limit`, `gvb_magnet_boss_r`,
   `gvb_magnet_edge_margin`, `gvb_magnet_errors`. Tests: values at 0.4 / 0.2 mm layers,
   errors name the parameter and the largest value that fits.
2. **Geometry:** `_gvb_magnet_holes` (subtracted from the base) and `_gvb_magnet_bosses`
   (subtracted from each cavity) in `gvb_base`. Tests: hole count, size and centres per
   cell at z first + 0.1; bottom layer openings; 3 roof layers; boss wall ≥ 2 lines; foot
   ceiling intact.
3. **Wiring:** `[Magnets]` Customizer group, errors concatenated in `gvb_bin`, echoes.
   Tests: one outline above the floor (1×1, 2×3; 0.8 and 0.4 nozzles), unchanged against
   magnets off, render stops on a bad depth, works with handles.
4. **Docs:** README section, parameters table, Limits.
