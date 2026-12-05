# Gridfinity Vase-Mode Bins Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A single self-contained OpenSCAD file that generates plain Gridfinity bins for vase-mode printing. Every detail is sized from the line width, so 0.6–1.0 mm nozzles work, as well as 0.4 mm.

**Architecture:** Pure OpenSCAD functions compute all dimensions (line width, layer snapping, base heights, rim height, checks). Modules build the base (behind a `base_style` selector), the wall and an "as printed" test shape. The top-level customizer section calls `gvb_bin()` and echoes the slicer settings. Python/pytest drives the OpenSCAD CLI: it evaluates functions through `use <>` and slices the exported STLs with trimesh.

**Tech Stack:** OpenSCAD (CLI, Debian package), Python 3 + pytest + trimesh + shapely + numpy.

**Spec:** `docs/superpowers/specs/2026-12-04-gridfinity-vase-bins-design.md`. Read it before starting any task.

## Global Constraints

- One file, `gridfinity_vase_bin.scad`, with no `include`/`use` of external libraries.
- All functions and modules are prefixed `gvb_` and take explicit arguments. They never read customizer globals, so `use <gridfinity_vase_bin.scad>` gives tests access to them.
- Gridfinity constants (mm): pitch 42; cell top 41.5, radius 3.75; foot profile from the bottom up: 0.8 at 45°, 1.8 vertical, 2.15 at 45° (height 4.75; bottom 35.6 with radius 0.8); base height 7; height unit 7.
- Bin outline: (42·X − 0.5) × (42·Y − 0.5), radius 3.75.
- `w` is the line width. Errors: `w < nozzle` or `w ≥ 2.15`. Warning: `w > 1.6 × nozzle`.
- Auto line width: 0.4→0.5, 0.6→0.8, 0.8→1.05, 1.0→1.3, any other nozzle → 1.3 × nozzle rounded to 0.01.
- Auto layer height: min(nozzle / 2, 0.3). *(Later raised to 0.4; see the spec. The test code below shows the original 0.3 values.)* Auto first layer = layer height. Warning when `layer_height > 0.4`.
- `z_join` = first layer boundary ≥ 4.75. `z_floor` = first layer boundary ≥ 7. `z_top` = layer boundary nearest to `7·height_units + 4.75 − w`. Layer boundaries are `first + k·layer` (k ≥ 0).
- Bottom shell layers N = 1 + round((z_floor − first) / layer).
- Foot cavity: 1-layer solid floor (up to `first`), side walls ≥ `foot_wall_lines × w`, ceiling ≥ 2 layers.
- `grid_x`, `grid_y`: integers 1–8. `height_units`: integer ≥ 2.
- The exported model is solid. The customizer description must say vase mode is required.
- Floating point: every snap uses an epsilon of 1e-6, so exact multiples (e.g. 0.2 layers reaching 7.0) don't jump an extra layer.

## Review Focus

1. **Uneven first layer** (`first_layer_height = 0.25`, `layer_height = 0.3`): boundaries must be 0.25 + k·0.3, with N an integer. Test in Task 1.
2. **Exact multiples** (0.2 / 0.2 reaching exactly 7.0): `z_floor` = 7.0 and N = 35, not 7.2 / 36. Test in Task 1.
3. **Nozzle not in the table** (0.5): auto line width 0.65, no crash. Test in Task 1.
4. **`foot_wall_lines` so large the cavity disappears** (`foot_wall_lines = 20`, w = 1.3): the foot renders solid, with no CGAL error or negative size. Test in Task 3.
5. **Largest grid** (8×8, `height_units = 2`): renders within the time limit (MakerWorld PMM time-outs). Test in Task 4, marked `slow`.

---

### Task 1: Project scaffold, test harness, dimension functions

**Files:**
- Create: `gridfinity_vase_bin.scad`, `tests/helpers.py`, `tests/conftest.py`, `tests/test_dimensions.py`, `requirements-dev.txt`, `pytest.ini`, `.gitignore`

**Interfaces:**
- Produces (OpenSCAD functions):
  - `gvb_line_width(nozzle, line_width) -> number`: returns `line_width` if > 0, else the auto value.
  - `gvb_layer_height(nozzle, layer_height) -> number`
  - `gvb_first_layer(layer_height, first_layer_height) -> number`
  - `gvb_snap_up(z, first, layer) -> number`: smallest boundary ≥ z; returns `first` if z ≤ first.
  - `gvb_snap_nearest(z, first, layer) -> number`
  - `gvb_z_join(first, layer) -> number`, `gvb_z_floor_printed(first, layer) -> number`
  - `gvb_z_top(height_units, w, first, layer) -> number`
  - `gvb_bottom_layers(z_floor, first, layer) -> integer`
  - `gvb_outline_size(grid_x, grid_y) -> [x, y]`
- Produces (Python, `tests/helpers.py`):
  - `SCAD: Path` (the main file)
  - `scad_eval(expr: str) -> Any`: writes a temp file containing `use <SCAD>; echo(GVB_RESULT=<expr>);`, runs `openscad -o <tmp>.echo`, and parses the value after `GVB_RESULT = ` with `json.loads`.
  - `scad_run(defines: dict, out: Path, top: str | None = None) -> subprocess.CompletedProcess`: runs openscad on SCAD (or on a temp file that `use`s SCAD and contains `top`), with each define passed as `-D name=value` (strings JSON-quoted). Never raises; the caller checks `returncode`, `stdout` and `stderr`.
  - `echoes(result) -> list[str]`: the `ECHO:` lines from stderr.

- [ ] **Step 1: Install tools**

Run: `sudo apt-get install -y openscad && pip install --break-system-packages pytest trimesh shapely numpy rtree manifold3d`
Expected: `openscad --version` prints a version, and `python3 -c "import trimesh, shapely"` succeeds. Record the OpenSCAD version in `requirements-dev.txt` as a comment, and list the pip packages there.

- [ ] **Step 2: Scaffold**

`git init`; `pytest.ini` registers a `slow` marker; `.gitignore` covers `__pycache__/`, `*.stl`, `.pytest_cache/`, `out/`. `gridfinity_vase_bin.scad` starts with an empty customizer section and a `// === functions ===` section.

- [ ] **Step 3: Write the failing tests** in `tests/test_dimensions.py`

```python
import pytest
from helpers import scad_eval

@pytest.mark.parametrize("nozzle,expected", [(0.4,0.5),(0.6,0.8),(0.8,1.05),(1.0,1.3),(0.5,0.65)])
def test_auto_line_width(nozzle, expected):
    assert scad_eval(f"gvb_line_width({nozzle}, 0)") == pytest.approx(expected)

def test_explicit_line_width_wins():
    assert scad_eval("gvb_line_width(0.8, 0.9)") == pytest.approx(0.9)

@pytest.mark.parametrize("nozzle,expected", [(0.4,0.2),(0.6,0.3),(0.8,0.3),(1.0,0.3)])
def test_auto_layer_height(nozzle, expected):
    assert scad_eval(f"gvb_layer_height({nozzle}, 0)") == pytest.approx(expected)

def test_first_layer_defaults_to_layer():
    assert scad_eval("gvb_first_layer(0.3, 0)") == pytest.approx(0.3)

@pytest.mark.parametrize("first,layer,z_join,z_floor,n", [
    (0.3, 0.3, 4.8, 7.2, 24),
    (0.2, 0.2, 4.8, 7.0, 35),      # Review Focus 2: exact multiple
    (0.25, 0.3, 4.75, 7.15, 24),   # Review Focus 1: uneven first layer
])
def test_base_heights(first, layer, z_join, z_floor, n):
    assert scad_eval(f"gvb_z_join({first}, {layer})") == pytest.approx(z_join)
    assert scad_eval(f"gvb_z_floor_printed({first}, {layer})") == pytest.approx(z_floor)
    assert scad_eval(f"gvb_bottom_layers({z_floor}, {first}, {layer})") == n

@pytest.mark.parametrize("u,w,first,layer,expected", [
    (4, 1.05, 0.3, 0.3, 31.8),
    (4, 0.5, 0.2, 0.2, 32.2),
])
def test_z_top(u, w, first, layer, expected):
    assert scad_eval(f"gvb_z_top({u}, {w}, {first}, {layer})") == pytest.approx(expected)

def test_outline_size():
    assert scad_eval("gvb_outline_size(3, 2)") == pytest.approx([125.5, 83.5])
```

- [ ] **Step 4: Run them to confirm they fail**

Run: `pytest tests/test_dimensions.py -v`
Expected: FAIL (the echo has no `GVB_RESULT` because the functions are undefined).

- [ ] **Step 5: Implement the functions** listed under Interfaces in `gridfinity_vase_bin.scad`, and the helpers in `tests/helpers.py`. Snap with `ceil((z - first)/layer - 1e-6)` and `round((z - first)/layer)`.

- [ ] **Step 6: Run the tests to confirm they pass**

Run: `pytest tests/test_dimensions.py -v`
Expected: all PASS.

- [ ] **Step 7: Commit** `feat: dimension functions and OpenSCAD test harness`

---

### Task 2: Parameter checks

**Files:**
- Modify: `gridfinity_vase_bin.scad` (functions section)
- Test: `tests/test_checks.py`

**Interfaces:**
- Consumes: `gvb_line_width`, `gvb_layer_height` (Task 1)
- Produces:
  - `gvb_errors(grid_x, grid_y, height_units, nozzle, w, size_ok) -> [string]`: an empty list when valid. `size_ok` comes from the base style (Task 3).
  - `gvb_warnings(nozzle, w, layer) -> [string]`
  - Error texts start with `"GVB error: "`; warnings start with `"GVB warning: "`.

- [ ] **Step 1: Write the failing tests**

```python
import pytest
from helpers import scad_eval

def test_valid_has_no_errors():
    assert scad_eval("gvb_errors(2, 1, 4, 0.8, 1.05, true)") == []

@pytest.mark.parametrize("args,fragment", [
    ("1, 1, 4, 0.8, 0.7, true", "line width"),      # w < nozzle
    ("1, 1, 4, 0.8, 2.15, true", "2.15"),           # w >= 2.15
    ("0, 1, 4, 0.8, 1.05, true", "grid_x"),
    ("1, 9, 4, 0.8, 1.05, true", "grid_y"),
    ("1.5, 1, 4, 0.8, 1.05, true", "grid_x"),
    ("1, 1, 1, 0.8, 1.05, true", "height_units"),
    ("1, 1, 4, 0.8, 1.05, false", "size"),
])
def test_errors(args, fragment):
    errs = scad_eval(f"gvb_errors({args})")
    assert len(errs) == 1 and fragment in errs[0] and errs[0].startswith("GVB error: ")

def test_warnings():
    assert scad_eval("gvb_warnings(0.8, 1.05, 0.3)") == []
    assert any("line width" in s for s in scad_eval("gvb_warnings(0.4, 0.7, 0.2)"))
    assert any("layer height" in s for s in scad_eval("gvb_warnings(1.0, 1.3, 0.5)"))
```

- [ ] **Step 2: Run them to confirm they fail.** `pytest tests/test_checks.py -v` → FAIL.
- [ ] **Step 3: Implement** `gvb_errors` and `gvb_warnings`. Each message names the parameter, the value given and the allowed range.
- [ ] **Step 4: Run them to confirm they pass.** `pytest tests/test_checks.py -v` → PASS.
- [ ] **Step 5: Commit** `feat: parameter checks`

---

### Task 3: Base styles (printed base, test stub)

**Files:**
- Modify: `gridfinity_vase_bin.scad`
- Test: `tests/test_base.py`

**Interfaces:**
- Consumes: `gvb_z_join`, `gvb_z_floor_printed`, `gvb_bottom_layers`, `gvb_outline_size`
- Produces:
  - `gvb_base_z_floor(style, first, layer) -> number`: `"printed"` → `gvb_z_floor_printed`; `"stub"` → `gvb_snap_up(10, first, layer)`.
  - `gvb_base_bottom_layers(style, first, layer) -> integer` (via `gvb_bottom_layers` for both styles)
  - `gvb_base_size_ok(style, grid_x, grid_y) -> bool` (true for both styles in v1)
  - `module gvb_rounded_rect(size, r)`: 2D, centred; with r ≤ 0 it's a plain square.
  - `module gvb_foot(w, foot_wall_lines, first, layer, solid)`: one cell, centred at the origin, from z 0 to `gvb_z_join`.
  - `module gvb_base(style, grid_x, grid_y, w, foot_wall_lines, first, layer, solid_feet)`: the solid from z 0 to `gvb_base_z_floor`, centred in XY. `"stub"` is a plain block of the outline up to its `z_floor`. The stub exists only to test the provision for later styles and is not offered in the customizer.

Foot geometry: the outer surface is the hull of thin rounded-rect slices at (z, inset from 41.5, radius 3.75 − inset): (0, 2.95), (0.8, 2.15), (2.6, 2.15), (4.75, 0), then extruded straight up to `z_join`. The cavity is a rounded rect of side `35.6 − 2t` with radius `max(0.8 − t, 0)`, where t = `foot_wall_lines × w`. It runs from z = `first` to `z_ct − 3`, then a 45° roof shrinks it 3 mm per side up to `z_ct = z_floor − 2·layer`. Skip the cavity when `solid` is set, or when `35.6 − 2t − 6 ≤ 2` (Review Focus 4). The bridge is the outline from `z_join` to `z_floor`; the cavities may extend into it.

- [ ] **Step 1: Write the failing tests.** Add `section_polygons(stl, z) -> list[shapely.Polygon]` to helpers (trimesh `section(plane_origin=[0,0,z], plane_normal=[0,0,1]).to_planar()[0].polygons_full`).

```python
import trimesh, pytest
from helpers import scad_run, section_polygons

def render_base(tmp_path, gx, gy, w=1.05, lines=2, solid=False, style="printed"):
    out = tmp_path / "base.stl"
    r = scad_run({}, out, top=f'gvb_base("{style}", {gx}, {gy}, {w}, {lines}, 0.3, 0.3, {str(solid).lower()});')
    assert r.returncode == 0, r.stderr
    return out

@pytest.mark.parametrize("gx,gy", [(1,1),(2,1),(3,2)])
def test_islands_below_join_single_above(tmp_path, gx, gy):
    stl = render_base(tmp_path, gx, gy)
    assert trimesh.load(stl).is_watertight
    assert len(section_polygons(stl, 4.79)) == gx * gy   # z_join = 4.8
    assert len(section_polygons(stl, 7.19)) == 1          # below z_floor = 7.2

def test_base_extents(tmp_path):
    m = trimesh.load(render_base(tmp_path, 3, 2))
    assert m.extents == pytest.approx([125.5, 83.5, 7.2], abs=0.01)

def test_cavity_present_and_floor(tmp_path):
    stl = render_base(tmp_path, 1, 1)
    p = section_polygons(stl, 2.0)[0]
    assert len(p.interiors) == 1                    # hollow foot
    assert len(section_polygons(stl, 0.15)[0].interiors) == 0   # solid first layer
    assert len(section_polygons(stl, 6.75)[0].interiors) == 0   # ceiling ≥ 2 layers

def test_cavity_wall_thickness(tmp_path):
    from shapely.geometry import Polygon
    p = section_polygons(render_base(tmp_path, 1, 1), 2.0)[0]
    hole = Polygon(p.interiors[0])
    assert p.exterior.distance(hole.exterior) >= 2 * 1.05 - 0.01

def test_huge_foot_wall_falls_back_to_solid(tmp_path):       # Review Focus 4
    stl = render_base(tmp_path, 1, 1, w=1.3, lines=20)
    assert len(section_polygons(stl, 2.0)[0].interiors) == 0

def test_solid_feet_toggle(tmp_path):
    stl = render_base(tmp_path, 1, 1, solid=True)
    assert len(section_polygons(stl, 2.0)[0].interiors) == 0

def test_base_functions():
    from helpers import scad_eval
    assert scad_eval('gvb_base_z_floor("printed", 0.3, 0.3)') == pytest.approx(7.2)
    assert scad_eval('gvb_base_z_floor("stub", 0.3, 0.3)') == pytest.approx(10.2)
    assert scad_eval('gvb_base_bottom_layers("printed", 0.3, 0.3)') == 24
```

- [ ] **Step 2: Run them to confirm they fail.** `pytest tests/test_base.py -v` → FAIL.
- [ ] **Step 3: Implement** the functions and modules above. Use `$fn = 32` per corner in `gvb_rounded_rect` (a builder's choice, revisited in Task 4's timing test).
- [ ] **Step 4: Run them to confirm they pass.** `pytest tests/test_base.py -v` → PASS.
- [ ] **Step 5: Commit** `feat: printed base with hollow feet and base-style selector`

---

### Task 4: Full bin, customizer, slicer settings echo

**Files:**
- Modify: `gridfinity_vase_bin.scad` (bin module, customizer section, top-level call)
- Test: `tests/test_bin.py`

**Interfaces:**
- Consumes: everything from Tasks 1–3
- Produces:
  - `module gvb_bin(grid_x, grid_y, height_units, nozzle, line_width, layer_height, first_layer_height, foot_wall_lines, solid_feet, base_style)`: resolves the auto values, `assert`s that `gvb_errors(...)` is empty (message = the joined errors), echoes each warning, echoes the settings, then builds the base plus the outline extruded from `z_floor` to `z_top`.
  - Settings echo: one `echo(str("GVB_SETTING ", key, "=", value))` per key. Keys: `spiral_vase=on`, `line_width`, `layer_height`, `first_layer_height`, `bottom_shell_layers`, `bottom_shell_thickness=0`, `z_floor`, `z_top`. Plus readable lines naming the setting in Bambu Studio/OrcaSlicer and PrusaSlicer.
  - Customizer globals (defaults from the spec table): `grid_x=1`, `grid_y=1`, `height_units=4`, `nozzle=0.8` (dropdown 0.4/0.6/0.8/1.0), `line_width=0`, `layer_height=0`, `first_layer_height=0`, `foot_wall_lines=2`, `solid_feet=false`, `base_style="printed"` (dropdown: `printed` only). The first comment block of the customizer says vase mode is required and how to apply the echoed settings.

- [ ] **Step 1: Verify the slicer setting names.** Check the current Bambu Studio, OrcaSlicer and PrusaSlicer docs for: spiral vase, bottom shell layers / bottom solid layers, bottom shell thickness / minimum, outer wall / external perimeter line width. Write the confirmed names into the readable echo lines. Mark any name that can't be confirmed `(unverified)` in the text.

- [ ] **Step 2: Write the failing tests**

```python
import time, trimesh, pytest
from helpers import scad_run, echoes, section_polygons

MATRIX = [(gx, gy, n) for gx, gy in [(1,1),(2,1),(3,2)] for n in (0.4, 0.6, 0.8)]

@pytest.mark.parametrize("gx,gy,nozzle", MATRIX)
def test_bin_renders_and_slices(tmp_path, gx, gy, nozzle):
    out = tmp_path / "bin.stl"
    r = scad_run({"grid_x": gx, "grid_y": gy, "nozzle": nozzle}, out)
    assert r.returncode == 0, r.stderr
    s = dict(l.split("GVB_SETTING ")[1].strip('"').split("=") for l in echoes(r) if "GVB_SETTING" in l)
    z_floor, z_top = float(s["z_floor"]), float(s["z_top"])
    m = trimesh.load(out)
    assert m.is_watertight
    assert m.extents == pytest.approx([42*gx-0.5, 42*gy-0.5, z_top], abs=0.01)
    for z in (z_floor + 0.01, (z_floor + z_top) / 2, z_top - 0.01):
        assert len(section_polygons(out, z)) == 1
    assert len(section_polygons(out, 2.0)) == gx * gy

def test_settings_echo_default():
    r = scad_run({}, None)   # echo-only run: output to .echo
    s = " ".join(echoes(r))
    for key in ("spiral_vase=on", "line_width=1.05", "layer_height=0.3",
                "bottom_shell_layers=24", "bottom_shell_thickness=0"):
        assert key in s

def test_bottom_layers_independent_of_size():
    n = {scad_setting({"grid_x": gx, "grid_y": gy}, "bottom_shell_layers") for gx, gy in [(1,1),(4,3),(8,8)]}
    assert n == {"24"}

def test_invalid_input_fails_with_message():
    r = scad_run({"line_width": 0.5, "nozzle": 0.8}, None)
    assert r.returncode != 0 and "GVB error: " in r.stderr

def test_warning_is_echoed():
    assert any("GVB warning: " in l for l in echoes(scad_run({"nozzle": 1.0, "layer_height": 0.5}, None)))

@pytest.mark.slow
def test_largest_grid_renders_in_time(tmp_path):            # Review Focus 5
    t = time.time()
    r = scad_run({"grid_x": 8, "grid_y": 8, "height_units": 2}, tmp_path / "big.stl")
    assert r.returncode == 0 and time.time() - t < 120
```

Add `scad_setting(defines, key) -> str` to helpers. When `out` is None, `scad_run` writes to a temp `.echo` file.

- [ ] **Step 3: Run them to confirm they fail.** `pytest tests/test_bin.py -v` → FAIL.
- [ ] **Step 4: Implement** `gvb_bin`, the customizer section and the top-level call `gvb_bin(grid_x, grid_y, ...)`.
- [ ] **Step 5: Run all tests to confirm they pass.** `pytest -v` (including slow) → PASS. If the 8×8 test exceeds 120 s, lower `$fn` or use `--backend=manifold` (if this OpenSCAD has it) before relaxing the limit, and note the result in the commit message.
- [ ] **Step 6: Commit** `feat: full bin, customizer and slicer settings echo`

---

### Task 5: As-printed shape, stacking and base-swap checks

**Files:**
- Modify: `gridfinity_vase_bin.scad`
- Test: `tests/test_stacking.py`

**Interfaces:**
- Consumes: `gvb_bin`, `gvb_base_z_floor`, `gvb_z_top`
- Produces:
  - `module gvb_as_printed(<same args as gvb_bin>)`: `gvb_bin(...)` minus the outline offset by −w, extruded from `z_floor` to `z_top + 1`. Used only by tests.
  - `function gvb_seat_pitch(height_units, w, first, layer) -> number` = `gvb_z_top(...) − (4.75 − w)`

- [ ] **Step 1: Write the failing tests** (1×1, `height_units=2`, defaults otherwise, to keep renders fast)

```python
def stack(tmp_path, dz, style="printed"):
    args = f'1, 1, 2, 0.8, 0, 0, 0, 2, false, "{style}"'
    top = f"intersection() {{ gvb_as_printed({args}); translate([0,0,{dz}]) gvb_as_printed({args}); }}"
    out = tmp_path / "x.stl"
    r = scad_run({}, out, top=top)
    return 0.0 if "empty" in r.stderr.lower() or not out.exists() else trimesh.load(out).volume

def test_pitch_is_nominal():
    p = scad_eval("gvb_seat_pitch(2, 1.05, 0.3, 0.3)")
    assert abs(p - 14) <= 0.15 + 1e-6               # within half a layer

def test_seated_bin_does_not_overlap(tmp_path):
    p = scad_eval("gvb_seat_pitch(2, 1.05, 0.3, 0.3)")
    assert stack(tmp_path, p) < 0.5                  # mm³, line contact only

def test_lower_seat_would_collide(tmp_path):         # proves real contact
    p = scad_eval("gvb_seat_pitch(2, 1.05, 0.3, 0.3)")
    assert stack(tmp_path, p - 0.3) > 5

def test_stub_base_keeps_rim_and_pitch(tmp_path):    # provision for pure vase
    r = scad_run({}, tmp_path / "s.stl",
                 top='gvb_bin(1,1,2,0.8,0,0,0,2,false,"stub");')
    assert r.returncode == 0
    assert scad_setting_from(r, "z_floor") == "10.2"
    # same rim as the printed base at the same height
    assert scad_setting_from(r, "z_top") == scad_setting({"height_units": 2}, "z_top")
```

Add `scad_setting_from(result, key) -> str` to helpers. The intersection is empty when the shapes only touch; OpenSCAD then exports nothing or warns, and `stack` treats that as 0.

- [ ] **Step 2: Run them to confirm they fail.** `pytest tests/test_stacking.py -v` → FAIL.
- [ ] **Step 3: Implement** `gvb_as_printed` and `gvb_seat_pitch`.
- [ ] **Step 4: Run them to confirm they pass.** `pytest tests/test_stacking.py -v` → PASS.
- [ ] **Step 5: Commit** `test: stacking and base-swap checks`

---

### Task 6: MakerWorld packaging and README

**Files:**
- Modify: `gridfinity_vase_bin.scad` (customizer annotations only)
- Create: `README.md`
- Test: `tests/test_packaging.py`

**Interfaces:**
- Consumes: the finished `gridfinity_vase_bin.scad`

- [ ] **Step 1: Verify the MakerWorld Parametric Model Maker constraints** from its current official docs or Bambu Lab's MakerLab pages: OpenSCAD version, supported customizer annotations (dropdowns, ranges, groups), whether `assert`/`echo` output is visible to users, and render-time limits. Write the findings at the top of `README.md` under "MakerWorld notes", marking anything unconfirmed as unverified.

- [ ] **Step 2: Write the failing tests**

```python
from helpers import SCAD
import re

def test_self_contained():
    src = SCAD.read_text()
    assert not re.search(r"^\s*(include|use)\s*<", src, re.M)

def test_customizer_groups_and_vase_note():
    src = SCAD.read_text()
    assert "/* [Bin] */" in src and "/* [Printing] */" in src and "/* [Hidden] */" in src
    assert "vase mode" in src.lower().split("/* [Bin] */")[0]   # note before the first group

def test_readme_has_slicer_steps():
    text = (SCAD.parent / "README.md").read_text().lower()
    for word in ("spiral vase", "bottom shell layers", "line width", "makerworld notes"):
        assert word in text
```

- [ ] **Step 3: Run them to confirm they fail.** `pytest tests/test_packaging.py -v` → FAIL.
- [ ] **Step 4: Implement.** Group the parameters as `[Bin]` (grid_x, grid_y, height_units), `[Printing]` (nozzle, line_width, layer_height, first_layer_height), `[Advanced]` (foot_wall_lines, solid_feet, base_style) and `[Hidden]` (constants). Adjust annotations to whatever Step 1 found PMM supports. README: what it is, quick start, the slicer steps for each slicer, what each parameter does, limits (stacking is best-effort, no lip), and how to run the tests.
- [ ] **Step 5: Run the full suite.** `pytest -v` → all PASS.
- [ ] **Step 6: Export sample STLs** to `out/` (1×1×4 and 2×1×4 at 0.8 nozzle; 1×1×4 at 0.4 nozzle) for the user's test prints, with the echoed settings saved next to each one as a `.txt`.
- [ ] **Step 7: Commit** `docs: MakerWorld packaging and README`
