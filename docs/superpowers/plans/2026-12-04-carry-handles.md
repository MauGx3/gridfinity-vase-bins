# Carry Handles Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Optional finger pockets on two opposite walls so a vase-mode bin is easy to carry, with no change to the base, the slicer settings or stacking.

**Architecture:** Pure functions size the pocket from `z_floor`/`z_top` and pick the walls. A cutter module subtracts two 45°-sloped pocket prisms from the solid bin in `gvb_bin` (and `gvb_as_printed`). New optional trailing parameters keep every existing caller valid.

**Tech Stack:** OpenSCAD 2021.01, pytest + trimesh + shapely (existing harness in `tests/helpers.py`).

**Spec:** `docs/superpowers/specs/2026-12-04-carry-handles-design.md` (base spec: `2026-12-04-gridfinity-vase-bins-design.md`)

## Global Constraints

- Defaults: `handles = false`, `handle_ends = "short"` (options `short`, `long`).
- Full pocket: H = 22, D = 9, B = H − 2D = 4. Width W = min(80, wall_length − 16), centred.
- Pocket top = `z_top − 5`; pocket bottom ≥ `z_floor + 2`. A = (z_top − 5) − (z_floor + 2): A ≥ 22 → [22, 9]; 16 ≤ A < 22 → [A, (A − 4)/2]; A < 16 → error naming the minimum `height_units`.
- `short` = pockets on the walls across the longer axis; when `grid_x >= grid_y` that's the walls at ±X. `long` = the other pair.
- Handles read only `z_floor`, `z_top`, `w`, the grid and the layer values; never base internals.
- Existing tests must keep passing unchanged (new parameters are optional and trailing).
- Ruling vs. spec: the height check lives in a new `gvb_handle_errors(...)` concatenated with `gvb_errors(...)` in `gvb_bin`, instead of changing `gvb_errors`' signature. Same user-facing effect; existing check tests stay valid.

## Review Focus

1. **0.4 mm nozzle** (w 0.5, layers 0.2): z_top/z_floor differ; pocket still sized and placed correctly. Test in Task 1.
2. **Width cap**: 3×2 `long` → walls of 125.5 mm → W = 80. Test in Task 1.
3. **Stub base with handles** (z_floor 10.2): the minimum height in the error reflects the taller floor. Test in Task 1.
4. **Invalid `handle_ends`** (CLI typo): clear `GVB error`, not a silent default. Test in Task 1.
5. **Square bins**: `short` and `long` pick different walls (X vs Y). Test in Task 2.

---

### Task 1: Handle sizing, placement and checks

**Files:**
- Modify: `gridfinity_vase_bin.scad` (new `// === handles ===` section after the checks section)
- Test: `tests/test_handles.py`

**Interfaces:**
- Produces:
  - `gvb_handle_profile(z_floor, z_top) -> [H, D]`, or `[]` when A < 16.
  - `gvb_handle_axis(grid_x, grid_y, handle_ends) -> "x" | "y"`: the axis normal to the pocketed walls.
  - `gvb_handle_width(grid_x, grid_y, axis) -> number`: min(80, length of the pocketed wall − 16).
  - `gvb_handle_min_units(w, first, layer, z_floor) -> integer`: the smallest `height_units` ≥ 2 whose `gvb_z_top` gives A ≥ 16.
  - `gvb_handle_errors(handles, handle_ends, height_units, w, first, layer, z_floor) -> [string]`: `[]` when handles are off or valid; texts start with `"GVB error: "` and mention `handle_ends` or `height_units` and the minimum.

- [ ] **Step 1: Write the failing tests**

```python
import pytest
from helpers import scad_eval

@pytest.mark.parametrize("z_floor,z_top,expected", [
    (7.2, 38.8, [22, 9]),          # 5 units, 0.8 nozzle: full pocket
    (7.2, 31.8, [17.6, 6.8]),      # 4 units: shallower
    (7.0, 32.2, [18.2, 7.1]),      # 4 units, 0.4 nozzle (Review Focus 1)
    (7.2, 24.8, []),               # 3 units: too short
])
def test_profile(z_floor, z_top, expected):
    assert scad_eval(f"gvb_handle_profile({z_floor}, {z_top})") == pytest.approx(expected)

@pytest.mark.parametrize("gx,gy,ends,axis", [
    (1,1,"short","x"), (1,1,"long","y"), (2,1,"short","x"), (2,1,"long","y"),
    (1,2,"short","y"), (3,2,"long","y")])
def test_axis(gx, gy, ends, axis):
    assert scad_eval(f'gvb_handle_axis({gx}, {gy}, "{ends}")') == axis

@pytest.mark.parametrize("gx,gy,axis,width", [
    (1,1,"x",25.5), (2,1,"x",25.5), (2,1,"y",67.5), (3,2,"x",67.5), (3,2,"y",80)])  # Review Focus 2
def test_width(gx, gy, axis, width):
    assert scad_eval(f'gvb_handle_width({gx}, {gy}, "{axis}")') == pytest.approx(width)

def test_min_units():
    assert scad_eval("gvb_handle_min_units(1.05, 0.3, 0.3, 7.2)") == 4
    assert scad_eval("gvb_handle_min_units(1.05, 0.3, 0.3, 10.2)") == 5   # stub base (Review Focus 3)

def test_handle_errors():
    assert scad_eval('gvb_handle_errors(false, "short", 3, 1.05, 0.3, 0.3, 7.2)') == []
    assert scad_eval('gvb_handle_errors(true, "short", 4, 1.05, 0.3, 0.3, 7.2)') == []
    e = scad_eval('gvb_handle_errors(true, "short", 3, 1.05, 0.3, 0.3, 7.2)')
    assert len(e) == 1 and e[0].startswith("GVB error: ") and "height_units" in e[0] and "4" in e[0]
    e = scad_eval('gvb_handle_errors(true, "sides", 5, 1.05, 0.3, 0.3, 7.2)')  # Review Focus 4
    assert len(e) == 1 and "handle_ends" in e[0]
```

- [ ] **Step 2: Run to confirm they fail.** `python3 -m pytest tests/test_handles.py -q` → FAIL (undefined functions).
- [ ] **Step 3: Implement** the five functions. Round H and D to 0.01 mm so the echoes and tests stay clean.
- [ ] **Step 4: Run to confirm they pass.** `python3 -m pytest tests/test_handles.py -q` → PASS; `python3 -m pytest -q -m "not slow"` → all PASS.
- [ ] **Step 5: Commit** `feat: carry-handle sizing and checks`

---

### Task 2: Pocket geometry, wiring, customizer, README

**Files:**
- Modify: `gridfinity_vase_bin.scad` (handles section, `gvb_bin`, `gvb_as_printed`, customizer)
- Modify: `README.md`
- Test: `tests/test_handles.py`, `tests/test_packaging.py`

**Interfaces:**
- Consumes: everything from Task 1.
- Produces:
  - `module gvb_handle_cutters(grid_x, grid_y, handle_ends, z_floor, z_top)`: two pocket prisms on the chosen walls. Each prism is the profile polygon (x inward: (−1, zb), (0, zb), (D, zb + D), (D, zb + D + B), (0, zt), (−1, zt), with zt = z_top − 5 and zb = zt − H), extruded W wide, mirrored onto both walls.
  - `gvb_bin(..., base_style, handles = false, handle_ends = "short")` and `gvb_as_printed(...)` with the same trailing parameters. When `handles` is on, `gvb_bin` asserts `concat(gvb_errors(...), gvb_handle_errors(...))` is empty, and subtracts the cutters from the wall only (never the base). When on, it also echoes `GVB_SETTING handle_depth=<D>` and `GVB_SETTING handle_height=<H>`.
  - Customizer group `/* [Handles] */` before `/* [Hidden] */`: `handles = false;` and `handle_ends = "short"; // [short, long]`. The top-level call passes both.

- [ ] **Step 1: Write the failing tests** (append to `tests/test_handles.py`; one more line in `test_packaging.py`)

```python
import trimesh
from shapely.geometry import Point
from helpers import scad_run, section_polygons, settings

def render(tmp_path, gx, gy, u, handles, ends="short", name="b.stl"):
    out = tmp_path / name
    r = scad_run({"grid_x": gx, "grid_y": gy, "height_units": u,
                  "handles": handles, "handle_ends": ends}, out)
    assert r.returncode == 0, r.stderr
    return out, r

def test_handles_off_unchanged(tmp_path):
    a, _ = render(tmp_path, 1, 1, 5, False, name="a.stl")
    out = tmp_path / "base.stl"
    assert scad_run({"grid_x": 1, "grid_y": 1, "height_units": 5}, out).returncode == 0
    assert trimesh.load(a).volume == pytest.approx(trimesh.load(out).volume, rel=1e-6)

def test_full_pocket_1x1(tmp_path):
    out, r = render(tmp_path, 1, 1, 5, True)
    assert trimesh.load(out).is_watertight
    s = settings(r)
    assert float(s["handle_depth"]) == pytest.approx(9) and float(s["handle_height"]) == pytest.approx(22)
    polys = section_polygons(out, 22.8)          # back face spans z 20.7–24.7
    assert len(polys) == 1
    p = polys[0]
    assert not p.contains(Point(19, 0)) and not p.contains(Point(-19, 0))   # pockets at ±X
    assert p.contains(Point(19, 16)) and p.contains(Point(0, 19))          # beside the pocket; Y walls intact
    assert len(section_polygons(out, 35.0)) == 1
    assert section_polygons(out, 35.0)[0].contains(Point(19, 0))           # above the pocket: full wall

def test_shallow_pocket_4_units(tmp_path):
    out, _ = render(tmp_path, 1, 1, 4, True)
    p = section_polygons(out, 18.0)[0]           # back face spans z 16.0–20.0, D = 6.8
    assert not p.contains(Point(20.75 - 6.5, 0)) and p.contains(Point(20.75 - 7.2, 0))

@pytest.mark.parametrize("gx,gy,ends,inside,pocket", [
    (2, 1, "short", (0, 0), (40.5, 0)),          # X ends, 25.5 wide
    (2, 1, "long", (0, 0), (30, 19.5)),          # Y walls, 67.5 wide
    (1, 1, "long", (19, 0), (0, 19.5)),          # square: long = Y (Review Focus 5)
])
def test_placement(tmp_path, gx, gy, ends, inside, pocket):
    out, _ = render(tmp_path, gx, gy, 5, True, ends)
    p = section_polygons(out, 22.8)[0]
    assert p.contains(Point(*inside)) and not p.contains(Point(*pocket))

def test_too_short_fails(tmp_path):
    out = tmp_path / "bad.stl"
    r = scad_run({"height_units": 3, "handles": True}, out)
    assert r.returncode != 0 and "GVB error: " in r.stderr and not out.exists()

def test_stacking_unchanged_with_handles(tmp_path):
    from helpers import scad_eval
    args = '1, 1, 5, 0.8, 0, 0, 0, 2, false, "printed", true, "short"'
    pitch = scad_eval("gvb_seat_pitch(5, 1.05, 0.3, 0.3)")      # z_top 38.7 → 35.0
    out = tmp_path / "x.stl"
    r = scad_run({}, out, top=f"intersection() {{ gvb_as_printed({args}); "
                              f"translate([0,0,{pitch}]) gvb_as_printed({args}); }}")
    vol = 0.0 if (r.returncode != 0 or not out.exists() or out.stat().st_size == 0) \
        else abs(trimesh.load(out, force="mesh").volume)
    assert vol < 0.5
```

In `tests/test_packaging.py`, add `"/* [Handles] */"` to the group list.

The point checks need world X/Y coordinates. Change `section_polygons` in `tests/helpers.py` to call `section.to_2D(to_2D=<4×4 translation by (0, 0, −z)>)`, so the 2D frame is the world XY. Today it lets trimesh fit its own frame. Existing tests only use counts, areas and distances, so they don't change.

Heights at 5 units (0.8 nozzle defaults): z_top = 38.7, so the pocket runs from 11.7 to 33.7 and its back face from 20.7 to 24.7. That puts z = 22.8 on the back face and z = 35.0 above the pocket.

- [ ] **Step 2: Run to confirm they fail.** `python3 -m pytest tests/test_handles.py tests/test_packaging.py -q` → the new tests FAIL. `test_handles_off_unchanged` may pass already: it guards the default.
- [ ] **Step 3: Implement** the cutter module, the wiring, the echoes and the customizer group. In the README, add a "Carry handles" section covering: what it is, the 4/5-unit heights, pocket widths (25.5 / 67.5 / 80 mm), `short`/`long`, and the 9 mm bump inside.
- [ ] **Step 4: Run the full suite.** `python3 -m pytest -q` → all PASS.
- [ ] **Step 5: Commit** `feat: carry-handle finger pockets`, then push the branch and open the PR against `main` (title "Add optional carry handles (finger pockets)"; body: summary, the design link, test results, the print check still to do).
