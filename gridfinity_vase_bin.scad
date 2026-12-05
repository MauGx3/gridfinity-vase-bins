// Gridfinity vase-mode bin generator, sized for large nozzles (0.4-1.0 mm).
//
// PRINT IN VASE MODE. The model is solid on purpose: without vase mode you
// get a solid block. Slicer setup (the console echo shows the exact values):
//   - Spiral vase: on
//   - Bottom shell layers: the echoed value (18 at 0.4 mm layers, 24 at 0.3 mm,
//     35 at 0.2 mm).
//     The base prints normally; the spiral starts on top of it. This count is
//     the same for every bin size, so save it in a profile.
//   - Outer wall line width: the line width below (it is the wall thickness).
//   - Layer height and first layer height: as below.

/* [Bin] */
// Width in grid cells (42 mm each)
grid_x = 1; // [1:1:8]
// Depth in grid cells (42 mm each)
grid_y = 1; // [1:1:8]
// Height in Gridfinity units (7 mm each)
height_units = 4; // [2:1:20]

/* [Printing] */
// Nozzle diameter (mm)
nozzle = 0.8; // [0.4, 0.6, 0.8, 1.0]
// Line width (mm) = wall thickness in vase mode. 0 = auto
line_width = 0;
// Layer height (mm). 0 = auto (half the nozzle, max 0.4)
layer_height = 0;
// First layer height (mm). 0 = same as layer height
first_layer_height = 0;

/* [Advanced] */
// Wall thickness of the hollow feet, in line widths
foot_wall_lines = 2; // [1:1:6]
// Print the feet solid instead of hollow
solid_feet = false;
// Base style (more styles planned, e.g. a pure vase-mode base)
base_style = "printed"; // [printed]

/* [Handles] */
// Finger pockets on two opposite walls, for carrying (needs height_units 4+)
handles = false;
// Which walls: short = across the longer axis (X walls on square bins)
handle_ends = "short"; // [short, long]

/* [Label] */
// Shallow recess on the outside of one wall, for a stick-on label (needs height_units 4+)
label = false;
// Which wall: front = -Y, back = +Y, left = -X, right = +X
label_wall = "front"; // [front, back, left, right]
// Label height (mm): 12 fits 12 mm label tape (P-touch, Dymo)
label_height = 12; // [6:1:24]
// Recess depth (mm). 0 = auto (1.2 mm, at least one line width)
label_depth = 0;
// Recess width (mm). 0 = auto (wall length minus 16 mm, max 80 mm)
label_width = 0;

/* [Hidden] */
gvb_bin(grid_x, grid_y, height_units, nozzle, line_width, layer_height,
        first_layer_height, foot_wall_lines, solid_feet, base_style,
        handles, handle_ends,
        label, label_wall, label_height, label_depth, label_width);

// === functions ===

// Gridfinity constants (mm), per gridfinity-rebuilt-openscad standard.scad.
function gvb_pitch() = 42;
function gvb_cell_gap() = 0.5;
function gvb_top_radius() = 3.75;
function gvb_foot_height() = 4.75;
function gvb_base_height() = 7;
function gvb_height_unit() = 7;

GVB_EPS = 1e-6;

// Line width: explicit value wins; otherwise the auto table, else 1.3 x nozzle.
function gvb_line_width(nozzle, line_width) =
    line_width > 0 ? line_width
    : abs(nozzle - 0.4) < GVB_EPS ? 0.5
    : abs(nozzle - 0.6) < GVB_EPS ? 0.8
    : abs(nozzle - 0.8) < GVB_EPS ? 1.05
    : abs(nozzle - 1.0) < GVB_EPS ? 1.3
    : round(nozzle * 1.3 * 100) / 100;

function gvb_layer_height(nozzle, layer_height) =
    layer_height > 0 ? layer_height : min(nozzle / 2, 0.4);

function gvb_first_layer(layer_height, first_layer_height) =
    first_layer_height > 0 ? first_layer_height : layer_height;

// Layer boundaries are first + k * layer, k >= 0.
function gvb_snap_up(z, first, layer) =
    z <= first ? first : first + ceil((z - first) / layer - GVB_EPS) * layer;

function gvb_snap_nearest(z, first, layer) =
    z <= first ? first : first + round((z - first) / layer) * layer;

function gvb_z_join(first, layer) = gvb_snap_up(gvb_foot_height(), first, layer);

function gvb_z_floor_printed(first, layer) = gvb_snap_up(gvb_base_height(), first, layer);

// Rim height that seats a bin above at 7 mm per unit (see spec, Stacking).
function gvb_z_top(height_units, w, first, layer) =
    gvb_snap_nearest(gvb_height_unit() * height_units + gvb_foot_height() - w, first, layer);

function gvb_bottom_layers(z_floor, first, layer) = 1 + round((z_floor - first) / layer);

// === base styles ===
// Every base style answers these three functions and builds its solid in
// gvb_base(). The wall, stacking and checks only read z_floor from here.

function gvb_base_z_floor(style, first, layer) =
    style == "stub" ? gvb_snap_up(10, first, layer)   // test-only: proves the base can be swapped
    : gvb_z_floor_printed(first, layer);

function gvb_base_bottom_layers(style, first, layer) =
    gvb_bottom_layers(gvb_base_z_floor(style, first, layer), first, layer);

function gvb_base_size_ok(style, grid_x, grid_y) = true;

// === checks ===

function _gvb_int_in(v, lo, hi) = is_num(v) && v == floor(v) && v >= lo && v <= hi;

// Errors stop the render; size_ok comes from the base style.
function gvb_errors(grid_x, grid_y, height_units, nozzle, w, size_ok) = [
    if (!_gvb_int_in(grid_x, 1, 8))
        str("GVB error: grid_x must be a whole number from 1 to 8 (got ", grid_x, ")"),
    if (!_gvb_int_in(grid_y, 1, 8))
        str("GVB error: grid_y must be a whole number from 1 to 8 (got ", grid_y, ")"),
    if (!_gvb_int_in(height_units, 2, 1e9))
        str("GVB error: height_units must be a whole number, 2 or more (got ", height_units, ")"),
    if (w < nozzle - GVB_EPS)
        str("GVB error: line width ", w, " mm is smaller than the nozzle (", nozzle, " mm)"),
    if (w >= 2.15 - GVB_EPS)
        str("GVB error: line width ", w, " mm must be under 2.15 mm, or bins can't seat when stacked"),
    if (!size_ok)
        str("GVB error: this base style doesn't support size ", grid_x, "x", grid_y),
];

function gvb_warnings(nozzle, w, layer) = [
    if (w > 1.6 * nozzle + GVB_EPS)
        str("GVB warning: line width ", w, " mm is over 1.6x the nozzle (", nozzle, " mm); extrusion may be poor"),
    if (layer > 0.4 + GVB_EPS)
        str("GVB warning: layer height ", layer, " mm is over 0.4 mm; layer steps may stop the bin seating in the baseplate"),
];

function gvb_outline_size(grid_x, grid_y) =
    [gvb_pitch() * grid_x - gvb_cell_gap(), gvb_pitch() * grid_y - gvb_cell_gap()];

// === geometry ===

GVB_SLICE = 0.01;   // thickness of the thin slabs hulled to make chamfers
GVB_FN = 32;        // segments per rounded corner

// 2D rounded rectangle, centred. r <= 0 gives a plain square.
module gvb_rounded_rect(size, r) {
    if (r > 0)
        offset(r = r, $fn = GVB_FN) square([size[0] - 2 * r, size[1] - 2 * r], center = true);
    else
        square(size, center = true);
}

// Thin slab of a cell outline inset by `inset` from the 41.5 mm cell top,
// with its top face at z (or bottom face at z when at_bottom).
module _gvb_cell_slab(z, inset, at_bottom = false) {
    s = gvb_pitch() - gvb_cell_gap() - 2 * inset;
    translate([0, 0, at_bottom ? z : z - GVB_SLICE])
        linear_extrude(GVB_SLICE) gvb_rounded_rect([s, s], gvb_top_radius() - inset);
}

// Foot profile, bottom up: (z, inset) = (0, 2.95) (0.8, 2.15) (2.6, 2.15) (4.75, 0).
module _gvb_foot_outer(z_join) {
    p = [[0, 2.95], [0.8, 2.15], [2.6, 2.15], [gvb_foot_height(), 0]];
    for (i = [0 : len(p) - 2])
        hull() {
            _gvb_cell_slab(p[i][0], p[i][1], at_bottom = true);
            _gvb_cell_slab(p[i + 1][0], p[i + 1][1]);
        }
    translate([0, 0, gvb_foot_height() - GVB_SLICE])
        linear_extrude(z_join - gvb_foot_height() + GVB_SLICE)
            gvb_rounded_rect([gvb_pitch() - gvb_cell_gap(), gvb_pitch() - gvb_cell_gap()], gvb_top_radius());
}

// Cavity inside one foot: 1-layer floor, walls >= foot_wall_lines * w,
// 45 degree roof (3 mm per side) ending GVB_CEILING_LAYERS below z_floor
// (3: the first bridged layer sags, so 2 would leave about 1 usable floor layer).
function _gvb_cavity_side(w, foot_wall_lines) = 35.6 - 2 * foot_wall_lines * w;
GVB_ROOF = 3;
GVB_CEILING_LAYERS = 3;

module _gvb_cavity(w, foot_wall_lines, first, layer, z_floor) {
    c = _gvb_cavity_side(w, foot_wall_lines);
    r = max(0.8 - foot_wall_lines * w, 0);
    z_ct = z_floor - GVB_CEILING_LAYERS * layer;
    z_roof = z_ct - GVB_ROOF;
    translate([0, 0, first]) linear_extrude(z_roof - first) gvb_rounded_rect([c, c], r);
    hull() {
        translate([0, 0, z_roof - GVB_SLICE]) linear_extrude(GVB_SLICE) gvb_rounded_rect([c, c], r);
        translate([0, 0, z_ct - GVB_SLICE]) linear_extrude(GVB_SLICE)
            gvb_rounded_rect([c - 2 * GVB_ROOF, c - 2 * GVB_ROOF], max(r - GVB_ROOF, 0));
    }
}

function _gvb_cavity_fits(w, foot_wall_lines) = _gvb_cavity_side(w, foot_wall_lines) - 2 * GVB_ROOF > 2;

// One foot, centred, from z 0 to z_join (solid outer shape).
module gvb_foot(w, foot_wall_lines, first, layer, solid) {
    _gvb_foot_outer(gvb_z_join(first, layer));
}

function _gvb_cell_centres(grid_x, grid_y) = [
    for (i = [0 : grid_x - 1], j = [0 : grid_y - 1])
        [(i - (grid_x - 1) / 2) * gvb_pitch(), (j - (grid_y - 1) / 2) * gvb_pitch()]
];

// The base solid from z 0 to gvb_base_z_floor(style, ...), centred in XY.
module gvb_base(style, grid_x, grid_y, w, foot_wall_lines, first, layer, solid_feet) {
    z_floor = gvb_base_z_floor(style, first, layer);
    outline = gvb_outline_size(grid_x, grid_y);
    if (style == "stub") {
        linear_extrude(z_floor) gvb_rounded_rect(outline, gvb_top_radius());
    } else {
        z_join = gvb_z_join(first, layer);
        hollow = !solid_feet && _gvb_cavity_fits(w, foot_wall_lines);
        difference() {
            union() {
                for (c = _gvb_cell_centres(grid_x, grid_y))
                    translate([c[0], c[1], 0]) gvb_foot(w, foot_wall_lines, first, layer, solid_feet);
                translate([0, 0, z_join]) linear_extrude(z_floor - z_join)
                    gvb_rounded_rect(outline, gvb_top_radius());
            }
            if (hollow)
                for (c = _gvb_cell_centres(grid_x, grid_y))
                    translate([c[0], c[1], 0]) _gvb_cavity(w, foot_wall_lines, first, layer, z_floor);
        }
    }
}

// === handles ===
// Optional finger pockets on two opposite walls, for carrying.
// Profile, x inward from the outer face: 45 degree floor to depth D, flat back
// B = H - 2D, 45 degree roof back to the face. Only z_floor / z_top are read.

GVB_HANDLE_H = 22;          // full pocket opening height
GVB_HANDLE_D = 9;           // full pocket depth
GVB_HANDLE_BACK = 4;        // flat back height (H - 2D at full size)
GVB_HANDLE_MIN_H = 16;      // smallest useful opening
GVB_HANDLE_RIM = 5;         // keep clear below the rim (stacked feet reach 4.75 - w)
GVB_HANDLE_FLOOR = 2;       // keep clear above the bin floor
GVB_HANDLE_MAX_W = 80;      // four fingers
GVB_HANDLE_CORNER = 8;      // keep clear of the rounded corners

function _gvb_r2(x) = round(x * 100) / 100;

function _gvb_handle_space(z_floor, z_top) =
    (z_top - GVB_HANDLE_RIM) - (z_floor + GVB_HANDLE_FLOOR);

// [H, D] for the pocket, or [] when the bin is too short.
function gvb_handle_profile(z_floor, z_top) =
    let (a = _gvb_handle_space(z_floor, z_top))
    a >= GVB_HANDLE_H - GVB_EPS ? [GVB_HANDLE_H, GVB_HANDLE_D]
    : a >= GVB_HANDLE_MIN_H - GVB_EPS ? [_gvb_r2(a), _gvb_r2((a - GVB_HANDLE_BACK) / 2)]
    : [];

// Axis normal to the pocketed walls. "short" = walls across the longer axis
// (the X walls when the bin is square); "long" = the other pair.
function gvb_handle_axis(grid_x, grid_y, handle_ends) =
    let (long_axis = grid_x >= grid_y ? "x" : "y")
    handle_ends == "long" ? (long_axis == "x" ? "y" : "x") : long_axis;

function gvb_handle_width(grid_x, grid_y, axis) =
    let (size = gvb_outline_size(grid_x, grid_y),
         wall = axis == "x" ? size[1] : size[0])
    min(GVB_HANDLE_MAX_W, wall - 2 * GVB_HANDLE_CORNER);

function gvb_handle_min_units(w, first, layer, z_floor, u = 2) =
    u > 200 ? u
    : len(gvb_handle_profile(z_floor, gvb_z_top(u, w, first, layer))) > 0 ? u
    : gvb_handle_min_units(w, first, layer, z_floor, u + 1);

function gvb_handle_errors(handles, handle_ends, height_units, w, first, layer, z_floor) =
    !handles ? [] : [
        if (handle_ends != "short" && handle_ends != "long")
            str("GVB error: handle_ends must be short or long (got ", handle_ends, ")"),
        if (len(gvb_handle_profile(z_floor, gvb_z_top(height_units, w, first, layer))) == 0)
            str("GVB error: the bin is too short for handles; use height_units ",
                gvb_handle_min_units(w, first, layer, z_floor), " or more (got ", height_units, ")"),
    ];

// One wall-pocket prism on the +X face at x = half, centred on Y, `width` wide.
// Opening zb..zt at the face: 45 degree floor in to depth d, flat back, 45
// degree roof out. Shared by the handles and the label recess.
module _gvb_wall_pocket(half, width, zb, zt, d) {
    translate([half, 0, 0]) rotate([90, 0, 0]) linear_extrude(width, center = true)
        polygon([[1, zb], [0, zb], [-d, zb + d], [-d, zt - d], [0, zt], [1, zt]]);
}

// Two pocket prisms on the walls normal to gvb_handle_axis(), centred, W wide.
module gvb_handle_cutters(grid_x, grid_y, handle_ends, z_floor, z_top) {
    prof = gvb_handle_profile(z_floor, z_top);
    if (len(prof) == 2) {
        h = prof[0];
        d = prof[1];
        zt = z_top - GVB_HANDLE_RIM;
        zb = zt - h;
        axis = gvb_handle_axis(grid_x, grid_y, handle_ends);
        size = gvb_outline_size(grid_x, grid_y);
        half = (axis == "x" ? size[0] : size[1]) / 2;
        w = gvb_handle_width(grid_x, grid_y, axis);
        rotate([0, 0, axis == "x" ? 0 : 90])
            for (m = [0, 1]) mirror([m, 0, 0])
                _gvb_wall_pocket(half, w, zb, zt, d);
    }
}

// === label recess ===
// Optional shallow recess on the outside of one wall for a stick-on label
// (an overhanging label shelf can't print in vase mode). Same profile as the
// handle pocket: 45 degree floor, flat back label_height + GVB_LABEL_TOL tall,
// 45 degree roof. Top of the opening at z_top - GVB_HANDLE_RIM.

GVB_LABEL_TOL = 0.5;        // extra height on the flat back so the label fits easily
GVB_LABEL_DEPTH = 1.2;      // auto depth (raised to one line width)
GVB_LABEL_MAX_DEPTH = 5;
GVB_LABEL_MAX_W = 80;       // auto width cap
GVB_LABEL_MIN_W = 10;

function gvb_label_walls() = ["front", "back", "left", "right"];

// Axis normal to the wall ("x" for left/right), the same sense as gvb_handle_axis().
function gvb_label_axis(label_wall) =
    label_wall == "left" || label_wall == "right" ? "x" : "y";

// Rotation about Z that takes the +X face to the label wall.
function _gvb_label_angle(label_wall) =
    label_wall == "right" ? 0 : label_wall == "back" ? 90 : label_wall == "left" ? 180 : 270;

function gvb_label_depth(w, label_depth) =
    label_depth > 0 ? label_depth : _gvb_r2(max(GVB_LABEL_DEPTH, w));

function gvb_label_wall_length(grid_x, grid_y, label_wall) =
    let (size = gvb_outline_size(grid_x, grid_y))
    gvb_label_axis(label_wall) == "x" ? size[1] : size[0];

// Explicit width wins; auto = wall length minus the corner clearance, capped.
function gvb_label_width(grid_x, grid_y, label_wall, label_width) =
    label_width > 0 ? label_width
    : min(GVB_LABEL_MAX_W, gvb_label_wall_length(grid_x, grid_y, label_wall) - 2 * GVB_HANDLE_CORNER);

// Total opening height on the outer face: flat back + two 45 degree slopes.
function gvb_label_opening(label_height, d) = label_height + GVB_LABEL_TOL + 2 * d;

function _gvb_label_fits(label_height, d, z_floor, z_top) =
    (z_top - GVB_HANDLE_RIM) - gvb_label_opening(label_height, d) >= z_floor + GVB_HANDLE_FLOOR - GVB_EPS;

function gvb_label_min_units(label_height, d, w, first, layer, z_floor, u = 2) =
    u > 200 ? u
    : _gvb_label_fits(label_height, d, z_floor, gvb_z_top(u, w, first, layer)) ? u
    : gvb_label_min_units(label_height, d, w, first, layer, z_floor, u + 1);

function gvb_label_errors(label, label_wall, label_height, label_depth, label_width,
                          handles, handle_ends, grid_x, grid_y, height_units,
                          w, first, layer, z_floor) =
    !label ? [] :
    let (wall_ok = len([for (s = gvb_label_walls()) if (s == label_wall) s]) > 0,
         h_ok = is_num(label_height) && label_height > 0,
         d_ok = is_num(label_depth) && label_depth >= 0 && label_depth <= GVB_LABEL_MAX_DEPTH,
         d = gvb_label_depth(w, label_depth),
         max_w = gvb_label_wall_length(grid_x, grid_y, label_wall) - 2 * GVB_HANDLE_CORNER)
    [
        if (!wall_ok)
            str("GVB error: label_wall must be front, back, left or right (got ", label_wall, ")"),
        if (!h_ok)
            str("GVB error: label_height must be over 0 mm (got ", label_height, ")"),
        if (!d_ok)
            str("GVB error: label_depth must be 0 (auto) or up to ", GVB_LABEL_MAX_DEPTH,
                " mm (got ", label_depth, ")"),
        if (!is_num(label_width) || label_width < 0 || (label_width > 0 && label_width < GVB_LABEL_MIN_W))
            str("GVB error: label_width must be 0 (auto) or at least ", GVB_LABEL_MIN_W,
                " mm (got ", label_width, ")"),
        if (wall_ok && is_num(label_width) && label_width > max_w + GVB_EPS)
            str("GVB error: label_width ", label_width, " mm is too wide for the ", label_wall,
                " wall; the most is ", max_w, " mm (", GVB_HANDLE_CORNER, " mm clear of each corner)"),
        if (wall_ok && handles && gvb_label_axis(label_wall) == gvb_handle_axis(grid_x, grid_y, handle_ends))
            str("GVB error: the label recess and a handle are both on the ", label_wall,
                " wall; move the label (label_wall) or the handles (handle_ends)"),
        if (h_ok && d_ok && !_gvb_label_fits(label_height, d, z_floor, gvb_z_top(height_units, w, first, layer)))
            str("GVB error: the bin is too short for a ", label_height, " mm label; use height_units ",
                gvb_label_min_units(label_height, d, w, first, layer, z_floor), " or more (got ", height_units, ")"),
    ];

function gvb_label_warnings(label, label_depth, w) =
    label && is_num(label_depth) && label_depth > 0 && label_depth < w - GVB_EPS
        ? [str("GVB warning: label_depth ", label_depth, " mm is under one line width (", w,
               " mm); the recess may barely show")]
        : [];

// The recess prism on the chosen wall.
module gvb_label_cutter(grid_x, grid_y, label_wall, label_height, label_depth, label_width, w, z_top) {
    d = gvb_label_depth(w, label_depth);
    zt = z_top - GVB_HANDLE_RIM;
    zb = zt - gvb_label_opening(label_height, d);
    size = gvb_outline_size(grid_x, grid_y);
    half = (gvb_label_axis(label_wall) == "x" ? size[0] : size[1]) / 2;
    rotate([0, 0, _gvb_label_angle(label_wall)])
        _gvb_wall_pocket(half, gvb_label_width(grid_x, grid_y, label_wall, label_width), zb, zt, d);
}

// === bin ===

function _gvb_join(list, sep = "\n", i = 0) =
    i >= len(list) ? "" : str(list[i], i < len(list) - 1 ? sep : "", _gvb_join(list, sep, i + 1));

module _gvb_echo_settings(w, layer, first, bottom_layers, z_floor, z_top) {
    echo(str("GVB_SETTING spiral_vase=on"));
    echo(str("GVB_SETTING line_width=", w));
    echo(str("GVB_SETTING layer_height=", layer));
    echo(str("GVB_SETTING first_layer_height=", first));
    echo(str("GVB_SETTING bottom_shell_layers=", bottom_layers));
    echo(str("GVB_SETTING bottom_shell_thickness=0"));
    echo(str("GVB_SETTING z_floor=", z_floor));
    echo(str("GVB_SETTING z_top=", z_top));
    echo(str("Slicer setup (Bambu Studio / OrcaSlicer): Spiral vase = on; Bottom shell layers = ",
             bottom_layers, "; Bottom shell thickness = 0 (greyed out in vase mode is fine); Layer height = ",
             layer, "; Initial layer height = ", first, "; Outer wall line width = ", w, " mm"));
    echo(str("Slicer setup (PrusaSlicer): Spiral vase = on; Solid layers Bottom = ", bottom_layers,
             "; Minimum shell thickness Bottom = 0; Layer height = ", layer, "; First layer height = ", first,
             "; Extrusion width External perimeters = ", w, " mm"));
}

module gvb_bin(grid_x, grid_y, height_units, nozzle, line_width, layer_height,
               first_layer_height, foot_wall_lines, solid_feet, base_style,
               handles = false, handle_ends = "short",
               label = false, label_wall = "front", label_height = 12, label_depth = 0,
               label_width = 0) {
    w = gvb_line_width(nozzle, line_width);
    layer = gvb_layer_height(nozzle, layer_height);
    first = gvb_first_layer(layer, first_layer_height);
    z_floor_ = gvb_base_z_floor(base_style, first, layer);
    errs = concat(gvb_errors(grid_x, grid_y, height_units, nozzle, w,
                             gvb_base_size_ok(base_style, grid_x, grid_y)),
                  gvb_handle_errors(handles, handle_ends, height_units, w, first, layer, z_floor_),
                  gvb_label_errors(label, label_wall, label_height, label_depth, label_width,
                                   handles, handle_ends, grid_x, grid_y, height_units,
                                   w, first, layer, z_floor_));
    assert(len(errs) == 0, _gvb_join(errs));
    for (msg = concat(gvb_warnings(nozzle, w, layer), gvb_label_warnings(label, label_depth, w)))
        echo(msg);
    z_floor = gvb_base_z_floor(base_style, first, layer);
    z_top = gvb_z_top(height_units, w, first, layer);
    _gvb_echo_settings(w, layer, first, gvb_base_bottom_layers(base_style, first, layer), z_floor, z_top);
    if (handles) {
        prof = gvb_handle_profile(z_floor, z_top);
        echo(str("GVB_SETTING handle_height=", prof[0]));
        echo(str("GVB_SETTING handle_depth=", prof[1]));
    }
    if (label) {
        d = gvb_label_depth(w, label_depth);
        echo(str("GVB_SETTING label_wall=", label_wall));
        echo(str("GVB_SETTING label_width=", gvb_label_width(grid_x, grid_y, label_wall, label_width)));
        echo(str("GVB_SETTING label_height=", label_height));
        echo(str("GVB_SETTING label_depth=", d));
        echo(str("GVB_SETTING label_recess_height=", gvb_label_opening(label_height, d)));
    }
    gvb_base(base_style, grid_x, grid_y, w, foot_wall_lines, first, layer, solid_feet);
    difference() {
        translate([0, 0, z_floor - GVB_SLICE]) linear_extrude(z_top - z_floor + GVB_SLICE)
            gvb_rounded_rect(gvb_outline_size(grid_x, grid_y), gvb_top_radius());
        if (handles) gvb_handle_cutters(grid_x, grid_y, handle_ends, z_floor, z_top);
        if (label) gvb_label_cutter(grid_x, grid_y, label_wall, label_height, label_depth,
                                    label_width, w, z_top);
    }
}

// === test helpers ===

// Height of the seated bin's bottom above this bin's bottom.
function gvb_seat_pitch(height_units, w, first, layer) =
    gvb_z_top(height_units, w, first, layer) - (gvb_foot_height() - w);

// The bin as vase mode prints it: hollow above z_floor with a wall of width w.
// Used only by tests (virtual stacking, overlap checks).
module gvb_as_printed(grid_x, grid_y, height_units, nozzle, line_width, layer_height,
                      first_layer_height, foot_wall_lines, solid_feet, base_style,
                      handles = false, handle_ends = "short",
                      label = false, label_wall = "front", label_height = 12, label_depth = 0,
                      label_width = 0) {
    w = gvb_line_width(nozzle, line_width);
    layer = gvb_layer_height(nozzle, layer_height);
    first = gvb_first_layer(layer, first_layer_height);
    z_floor = gvb_base_z_floor(base_style, first, layer);
    z_top = gvb_z_top(height_units, w, first, layer);
    outline = gvb_outline_size(grid_x, grid_y);
    difference() {
        gvb_bin(grid_x, grid_y, height_units, nozzle, line_width, layer_height,
                first_layer_height, foot_wall_lines, solid_feet, base_style,
                handles, handle_ends,
                label, label_wall, label_height, label_depth, label_width);
        difference() {
            translate([0, 0, z_floor]) linear_extrude(z_top - z_floor + 1)
                offset(delta = -w) gvb_rounded_rect(outline, gvb_top_radius());
            // keep the pocket's own wall: the cutter grown by w
            if (handles) minkowski() {
                gvb_handle_cutters(grid_x, grid_y, handle_ends, z_floor, z_top);
                cube(2 * w, center = true);
            }
            if (label) minkowski() {
                gvb_label_cutter(grid_x, grid_y, label_wall, label_height, label_depth,
                                 label_width, w, z_top);
                cube(2 * w, center = true);
            }
        }
    }
}
