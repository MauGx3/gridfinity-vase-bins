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

/* [Dividers (EXPERIMENTAL)] */
// EXPERIMENTAL, not print-tested: check the slicer preview before printing.
// Each divider is a fin the wall folds into through a thin slit, so the bin
// still prints as one spiral. Keep the slicer's "Slice gap closing radius" at
// its default (0.049 mm) or lower, or the slits close and the fins vanish.
// Dividers splitting the X length into equal compartments (fins run along Y)
dividers_x = 0; // [0:1:10]
// Dividers splitting the Y length (fins run along X). One axis at a time
dividers_y = 0; // [0:1:10]
// Slit width (mm). 0 = auto (0.15)
divider_slit = 0;
// Clear opening between the two fin ends in the middle (mm). 0 = auto (2 line widths, min 2)
divider_gap = 0;

/* [Magnets] */
// Magnet holes in the bottom of each foot, 4 per cell (for 6x2 mm magnets)
magnet_holes = false;
// Hole diameter (mm). 6.5 = loose fit for glue; try about 6.1-6.2 for a press fit
magnet_diameter = 6.5;
// Hole depth (mm). 2.4 = a 2 mm magnet plus 0.4 mm clearance
magnet_depth = 2.4;

/* [Hidden] */
gvb_bin(grid_x, grid_y, height_units, nozzle, line_width, layer_height,
        first_layer_height, foot_wall_lines, solid_feet, base_style,
        handles, handle_ends, dividers_x, dividers_y, divider_slit, divider_gap,
        magnet_holes, magnet_diameter, magnet_depth);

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
// Magnet holes apply to the printed style only (stub is a test-only block).
module gvb_base(style, grid_x, grid_y, w, foot_wall_lines, first, layer, solid_feet,
                magnet_holes = false, magnet_diameter = 6.5, magnet_depth = 2.4) {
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
            if (hollow && !magnet_holes)
                for (c = _gvb_cell_centres(grid_x, grid_y))
                    translate([c[0], c[1], 0]) _gvb_cavity(w, foot_wall_lines, first, layer, z_floor);
            if (hollow && magnet_holes)
                for (c = _gvb_cell_centres(grid_x, grid_y))
                    translate([c[0], c[1], 0]) difference() {   // leave a solid boss around each hole
                        _gvb_cavity(w, foot_wall_lines, first, layer, z_floor);
                        _gvb_magnet_bosses(magnet_diameter, magnet_depth, w, foot_wall_lines, first, layer);
                    }
            if (magnet_holes)
                for (c = _gvb_cell_centres(grid_x, grid_y))
                    translate([c[0], c[1], 0]) _gvb_magnet_holes(magnet_diameter, magnet_depth, first, layer);
        }
    }
}

// === magnets ===
// Optional magnet holes in the bottom of each foot, 4 per cell, opening downward.
// Size and spacing follow gridfinity-rebuilt-openscad src/core/standard.scad and base.scad:
// MAGNET_HOLE_RADIUS = 6.5 / 2, MAGNET_HOLE_DEPTH = 2 + 2 * 0.2 = 2.4, holes at
// foot bottom (35.6) / 2 - HOLE_DISTANCE_FROM_BOTTOM_EDGE (4.8) = 13 mm from the cell centre.
// The base prints as normal layers, so the vase rule doesn't apply here. In a hollow
// foot each hole gets a solid boss from z 0 to the hole top + GVB_CEILING_LAYERS layers.

GVB_MAGNET_OFFSET = 13;     // hole centre, +-X and +-Y from the cell centre
GVB_MAGNET_FN = 48;         // polygon sides; circumscribed, so the flats are at the nominal size

function _gvb_foot_bottom_half() = (gvb_pitch() - gvb_cell_gap()) / 2 - 2.95;   // 17.8

// Hole top, snapped up to a layer boundary so the hole is at least magnet_depth deep.
function gvb_magnet_hole_top(depth, first, layer) = gvb_snap_up(depth, first, layer);

// Top of the solid over the hole: GVB_CEILING_LAYERS layers above the bridged hole top.
function gvb_magnet_roof_top(depth, first, layer) =
    gvb_magnet_hole_top(depth, first, layer) + GVB_CEILING_LAYERS * layer;

// Highest the roof may reach: the bin floor (solid feet), or the bottom of the
// foot's bridged ceiling (hollow feet), so a boss never cuts into that ceiling.
function gvb_magnet_roof_limit(hollow, z_floor, layer) =
    hollow ? z_floor - GVB_CEILING_LAYERS * layer : z_floor;

// Boss radius around a hole: the hole plus foot_wall_lines lines.
function gvb_magnet_boss_r(diameter, w, foot_wall_lines) = diameter / 2 + foot_wall_lines * w;

// Hole edge to the foot's bottom outline (inset 2.95); must be at least one line width.
function gvb_magnet_edge_margin(diameter) =
    _gvb_foot_bottom_half() - GVB_MAGNET_OFFSET - diameter / 2;

function gvb_magnet_errors(magnet_holes, diameter, depth, w, first, layer, z_floor, hollow) =
    !magnet_holes ? [] : [
        if (!is_num(diameter) || diameter <= 0)
            str("GVB error: magnet_diameter must be over 0 mm (got ", diameter, ")"),
        if (!is_num(depth) || depth <= 0)
            str("GVB error: magnet_depth must be over 0 mm (got ", depth, ")"),
        if (is_num(diameter) && diameter > 0 && gvb_magnet_edge_margin(diameter) < w - GVB_EPS)
            str("GVB error: magnet_diameter ", diameter, " mm leaves under one line width (", w,
                " mm) between the hole and the edge of the foot; use ",
                _gvb_r2(2 * (_gvb_foot_bottom_half() - GVB_MAGNET_OFFSET - w)), " mm or less"),
        if (is_num(depth) && depth > 0 && gvb_magnet_roof_top(depth, first, layer)
                > gvb_magnet_roof_limit(hollow, z_floor, layer) + GVB_EPS)
            str("GVB error: magnet_depth ", depth, " mm leaves no room for a ", GVB_CEILING_LAYERS,
                "-layer roof over the hole below the ", hollow ? "hollow foot's ceiling" : "bin floor",
                "; use ", _gvb_r2(gvb_magnet_roof_limit(hollow, z_floor, layer) - GVB_CEILING_LAYERS * layer),
                " mm or less"),
    ];

function _gvb_magnet_spots() = [
    for (sx = [-1, 1], sy = [-1, 1]) [sx * GVB_MAGNET_OFFSET, sy * GVB_MAGNET_OFFSET]
];

// The 4 holes of one cell, centred, open at the bottom (start below z 0).
module _gvb_magnet_holes(diameter, depth, first, layer) {
    zt = gvb_magnet_hole_top(depth, first, layer);
    r = diameter / 2 / cos(180 / GVB_MAGNET_FN);
    for (p = _gvb_magnet_spots())
        translate([p[0], p[1], -1]) cylinder(r = r, h = zt + 1, $fn = GVB_MAGNET_FN);
}

// The 4 solid bosses of one cell, taken out of the cavity, from below z 0 to the roof top.
module _gvb_magnet_bosses(diameter, depth, w, foot_wall_lines, first, layer) {
    for (p = _gvb_magnet_spots())
        translate([p[0], p[1], -1])
            cylinder(r = gvb_magnet_boss_r(diameter, w, foot_wall_lines),
                     h = gvb_magnet_roof_top(depth, first, layer) + 1, $fn = GVB_MAGNET_FN);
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
                translate([half, 0, 0]) rotate([90, 0, 0]) linear_extrude(w, center = true)
                    polygon([[1, zb], [0, zb], [-d, zb + d], [-d, zt - d], [0, zt], [1, zt]]);
    }
}

// === dividers (EXPERIMENTAL) ===
// Vase mode can't print a free-standing inner wall (it adds an island). Instead
// a thin slit is cut from the outside face inward: the slicer's one perimeter
// runs in along one side of the slit and back out along the other, so the two
// passes make a double-wall fin (2w + slit thick) inside the bin. Fins come in
// from both opposite walls and stop divider_gap apart in the middle, so the
// outline stays one loop. Slicers fill cracks narrower than 2x their "slice gap
// closing radius" (default 0.049 mm in Bambu Studio, OrcaSlicer, PrusaSlicer),
// so the slit must be wider than 0.098 mm, but much narrower than w so the
// passes fuse. Fins stop GVB_HANDLE_RIM below the rim, clear of a stacked bin's feet.
// Only z_floor / z_top are read.

GVB_DIVIDER_SLIT = 0.15;            // auto slit: 1.5x the default closing width (2 x 0.049)
GVB_SLICE_CLOSING_RADIUS = 0.049;   // slicer default (Bambu Studio, OrcaSlicer, PrusaSlicer)
GVB_DIVIDER_MIN_CELL = 6;           // narrowest clear compartment

function gvb_divider_slit(divider_slit) = divider_slit > 0 ? divider_slit : GVB_DIVIDER_SLIT;

function gvb_divider_gap(divider_gap, w) = divider_gap > 0 ? divider_gap : _gvb_r2(max(2, 2 * w));

// The axis that gets split ("x": fins run along Y, cut in from the +-Y walls), or "".
function gvb_divider_axis(dividers_x, dividers_y) =
    dividers_x > 0 ? "x" : dividers_y > 0 ? "y" : "";

// [length split by the dividers, length the fins run along].
function _gvb_divider_lengths(grid_x, grid_y, axis) =
    let (size = gvb_outline_size(grid_x, grid_y))
    axis == "x" ? [size[0], size[1]] : [size[1], size[0]];

// Fin centres along the split axis: equal steps across the inside (length - 2w).
function gvb_divider_positions(n, length, w) =
    n < 1 ? [] : let (lin = length - 2 * w) [for (i = [1 : n]) -lin / 2 + i * lin / (n + 1)];

// Slit depth from the outer face. The printed fin ends w past the slit tip,
// so the two fin ends are exactly `gap` apart.
function gvb_divider_depth(run_length, w, gap) = (run_length - gap - 2 * w) / 2;

// Clear width of the narrowest compartment (between two fins, or fin and wall).
function gvb_divider_cell(n, length, w, slit) = (length - 2 * w) / (n + 1) - 2 * w - slit;

function gvb_divider_max(length, w, slit) =
    max(0, floor((length - 2 * w) / (GVB_DIVIDER_MIN_CELL + 2 * w + slit) + GVB_EPS) - 1);

// Fin top: GVB_HANDLE_RIM below the rim, snapped down to a layer boundary.
function gvb_divider_top(z_top, first, layer) =
    let (z = z_top - GVB_HANDLE_RIM) first + floor((z - first) / layer + GVB_EPS) * layer;

// True when a fin would run into a handle pocket (or its wall).
function gvb_divider_handle_clash(grid_x, grid_y, axis, n, w, slit, handle_ends, z_floor, z_top) =
    let (prof = gvb_handle_profile(z_floor, z_top),
         h_axis = gvb_handle_axis(grid_x, grid_y, handle_ends),
         len_ = _gvb_divider_lengths(grid_x, grid_y, axis),
         pos = gvb_divider_positions(n, len_[0], w),
         half_fin = slit / 2 + w)
    len(prof) != 2 || n < 1 ? false
    : h_axis == axis
        // pockets on the walls parallel to the fins: keep w clear of the pocket's wall
        ? max([for (p = pos) abs(p)]) + half_fin > len_[0] / 2 - prof[1] - 2 * w + GVB_EPS
        // pockets on the walls the fins come out of: stay w clear of the pocket width
        : min([for (p = pos) abs(p)]) - half_fin < gvb_handle_width(grid_x, grid_y, h_axis) / 2 + w - GVB_EPS;

function _gvb_divider_axis_name(axis) = axis == "x" ? "dividers_x" : "dividers_y";

function gvb_divider_errors(dividers_x, dividers_y, divider_slit, divider_gap, w,
                            grid_x, grid_y, handles, handle_ends, z_floor, z_top) =
    let (axis = gvb_divider_axis(dividers_x, dividers_y),
         n = axis == "x" ? dividers_x : dividers_y,
         slit = gvb_divider_slit(divider_slit),
         gap = gvb_divider_gap(divider_gap, w),
         ok_n = _gvb_int_in(dividers_x, 0, 1e9) && _gvb_int_in(dividers_y, 0, 1e9),
         len_ = axis == "" ? [0, 0] : _gvb_divider_lengths(grid_x, grid_y, axis))
    [
        if (!_gvb_int_in(dividers_x, 0, 1e9))
            str("GVB error: dividers_x must be a whole number, 0 or more (got ", dividers_x, ")"),
        if (!_gvb_int_in(dividers_y, 0, 1e9))
            str("GVB error: dividers_y must be a whole number, 0 or more (got ", dividers_y, ")"),
        if (ok_n && dividers_x > 0 && dividers_y > 0)
            "GVB error: set dividers_x or dividers_y, not both: crossing slits would split the wall into separate outlines",
        if (axis != "" && !(is_num(divider_slit) && divider_slit >= 0))
            str("GVB error: divider_slit must be 0 (auto) or a positive width in mm (got ", divider_slit, ")"),
        if (axis != "" && !(is_num(divider_gap) && divider_gap >= 0))
            str("GVB error: divider_gap must be 0 (auto) or a positive width in mm (got ", divider_gap, ")"),
        if (axis != "" && is_num(divider_slit) && slit >= w / 2 - GVB_EPS)
            str("GVB error: divider_slit ", slit, " mm must be under half the line width (", w / 2,
                " mm), or the two passes of each fin can't fuse"),
        if (axis != "" && is_num(divider_gap) && gap < w / 2 - GVB_EPS)
            str("GVB error: divider_gap ", gap, " mm must be at least half the line width (", w / 2,
                " mm), or the slicer may split the outline where the fins meet"),
        if (axis != "" && ok_n && is_num(divider_slit) && n > gvb_divider_max(len_[0], w, slit))
            str("GVB error: too many dividers: ", _gvb_divider_axis_name(axis), " = ", n,
                " leaves compartments under ", GVB_DIVIDER_MIN_CELL, " mm; use at most ",
                gvb_divider_max(len_[0], w, slit), " for this size"),
        if (axis != "" && ok_n && is_num(divider_gap) && gvb_divider_depth(len_[1], w, gap) < w)
            str("GVB error: divider_gap ", gap, " mm leaves no room for the fins on this size"),
        if (axis != "" && ok_n && handles && is_num(divider_slit)
            && gvb_divider_handle_clash(grid_x, grid_y, axis, n, w, slit, handle_ends, z_floor, z_top))
            str("GVB error: a divider runs into a handle pocket; change ", _gvb_divider_axis_name(axis),
                " or handle_ends, or turn handles off"),
    ];

function gvb_divider_warnings(dividers_x, dividers_y, divider_slit, w) =
    let (slit = gvb_divider_slit(divider_slit))
    gvb_divider_axis(dividers_x, dividers_y) == "" || !is_num(divider_slit) ? [] : [
        if (slit <= 2 * GVB_SLICE_CLOSING_RADIUS + GVB_EPS)
            str("GVB warning: divider_slit ", slit, " mm is not wider than 2x the slicer's default slice gap closing radius (",
                GVB_SLICE_CLOSING_RADIUS, " mm); set that radius below ", slit / 2, " mm or the fins vanish"),
        if (slit > w / 3 + GVB_EPS)
            str("GVB warning: divider_slit ", slit, " mm is over a third of the line width; the fin's two passes may not fuse"),
    ];

// Slit cutters, one from each end of every fin. grow > 0 widens them in XY only
// (used by gvb_as_printed to keep the fin's printed material).
module gvb_divider_cutters(grid_x, grid_y, dividers_x, dividers_y, slit, gap, w,
                           z_floor, z_fin_top, grow = 0) {
    axis = gvb_divider_axis(dividers_x, dividers_y);
    if (axis != "") {
        n = axis == "x" ? dividers_x : dividers_y;
        len_ = _gvb_divider_lengths(grid_x, grid_y, axis);
        d = gvb_divider_depth(len_[1], w, gap);
        inner = len_[1] / 2 - d - grow;    // slit tip, from the centre
        outer = len_[1] / 2 + 1;           // past the outer face
        // Build for axis "x" (fins along Y), then swap X and Y for axis "y".
        multmatrix(axis == "x" ? [[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, 0]]
                               : [[0, 1, 0, 0], [1, 0, 0, 0], [0, 0, 1, 0]])
            for (p = gvb_divider_positions(n, len_[0], w), m = [-1, 1])
                translate([p - slit / 2 - grow, m > 0 ? inner : -outer, z_floor])
                    cube([slit + 2 * grow, outer - inner, z_fin_top - z_floor]);
    }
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
               dividers_x = 0, dividers_y = 0, divider_slit = 0, divider_gap = 0,
               magnet_holes = false, magnet_diameter = 6.5, magnet_depth = 2.4) {
    w = gvb_line_width(nozzle, line_width);
    layer = gvb_layer_height(nozzle, layer_height);
    first = gvb_first_layer(layer, first_layer_height);
    z_floor_ = gvb_base_z_floor(base_style, first, layer);
    z_top_ = gvb_z_top(height_units, w, first, layer);
    magnets = magnet_holes && base_style != "stub";
    hollow = !solid_feet && _gvb_cavity_fits(w, foot_wall_lines);
    errs = concat(gvb_errors(grid_x, grid_y, height_units, nozzle, w,
                             gvb_base_size_ok(base_style, grid_x, grid_y)),
                  gvb_handle_errors(handles, handle_ends, height_units, w, first, layer, z_floor_),
                  gvb_divider_errors(dividers_x, dividers_y, divider_slit, divider_gap, w,
                                     grid_x, grid_y, handles, handle_ends, z_floor_, z_top_),
                  gvb_magnet_errors(magnets, magnet_diameter, magnet_depth, w, first, layer,
                                    z_floor_, hollow));
    assert(len(errs) == 0, _gvb_join(errs));
    for (msg = concat(gvb_warnings(nozzle, w, layer),
                      gvb_divider_warnings(dividers_x, dividers_y, divider_slit, w))) echo(msg);
    z_floor = gvb_base_z_floor(base_style, first, layer);
    z_top = gvb_z_top(height_units, w, first, layer);
    _gvb_echo_settings(w, layer, first, gvb_base_bottom_layers(base_style, first, layer), z_floor, z_top);
    if (handles) {
        prof = gvb_handle_profile(z_floor, z_top);
        echo(str("GVB_SETTING handle_height=", prof[0]));
        echo(str("GVB_SETTING handle_depth=", prof[1]));
    }
    dividers = gvb_divider_axis(dividers_x, dividers_y) != "";
    slit = gvb_divider_slit(divider_slit);
    gap = gvb_divider_gap(divider_gap, w);
    z_fin_top = gvb_divider_top(z_top, first, layer);
    if (dividers) _gvb_echo_dividers(grid_x, grid_y, dividers_x, dividers_y, slit, gap, w, z_fin_top);
    if (magnets) {
        echo(str("GVB_SETTING magnet_holes=", 4 * grid_x * grid_y));
        echo(str("GVB_SETTING magnet_diameter=", magnet_diameter));
        echo(str("GVB_SETTING magnet_depth=", gvb_magnet_hole_top(magnet_depth, first, layer)));
        echo(str("GVB_SETTING magnet_roof_top=", gvb_magnet_roof_top(magnet_depth, first, layer)));
    }
    gvb_base(base_style, grid_x, grid_y, w, foot_wall_lines, first, layer, solid_feet,
             magnets, magnet_diameter, magnet_depth);
    difference() {
        translate([0, 0, z_floor - GVB_SLICE]) linear_extrude(z_top - z_floor + GVB_SLICE)
            gvb_rounded_rect(gvb_outline_size(grid_x, grid_y), gvb_top_radius());
        if (handles) gvb_handle_cutters(grid_x, grid_y, handle_ends, z_floor, z_top);
        if (dividers) gvb_divider_cutters(grid_x, grid_y, dividers_x, dividers_y, slit, gap, w,
                                          z_floor, z_fin_top);
    }
}

module _gvb_echo_dividers(grid_x, grid_y, dividers_x, dividers_y, slit, gap, w, z_fin_top) {
    axis = gvb_divider_axis(dividers_x, dividers_y);
    n = axis == "x" ? dividers_x : dividers_y;
    len_ = _gvb_divider_lengths(grid_x, grid_y, axis);
    echo(str("GVB warning: dividers are EXPERIMENTAL and not print-tested; check the slicer preview shows the fins"));
    echo(str("GVB_SETTING divider_axis=", axis));
    echo(str("GVB_SETTING divider_count=", n));
    echo(str("GVB_SETTING divider_slit=", slit));
    echo(str("GVB_SETTING divider_gap=", gap));
    echo(str("GVB_SETTING divider_depth=", _gvb_r2(gvb_divider_depth(len_[1], w, gap))));
    echo(str("GVB_SETTING divider_positions=", [for (p = gvb_divider_positions(n, len_[0], w)) _gvb_r2(p)]));
    echo(str("GVB_SETTING divider_top=", z_fin_top));
    echo(str("GVB_SETTING slice_closing_radius_max=", slit / 2));
    echo(str("Slicer setup (dividers): keep Slice gap closing radius (Bambu Studio / OrcaSlicer: Quality -> Precision; ",
             "PrusaSlicer: Print Settings -> Advanced -> Slicing) at the default ", GVB_SLICE_CLOSING_RADIUS,
             " mm; it must stay below ", slit / 2, " mm or the slits close and the fins vanish"));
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
                      dividers_x = 0, dividers_y = 0, divider_slit = 0, divider_gap = 0,
                      magnet_holes = false, magnet_diameter = 6.5, magnet_depth = 2.4) {
    w = gvb_line_width(nozzle, line_width);
    layer = gvb_layer_height(nozzle, layer_height);
    first = gvb_first_layer(layer, first_layer_height);
    z_floor = gvb_base_z_floor(base_style, first, layer);
    z_top = gvb_z_top(height_units, w, first, layer);
    outline = gvb_outline_size(grid_x, grid_y);
    difference() {
        gvb_bin(grid_x, grid_y, height_units, nozzle, line_width, layer_height,
                first_layer_height, foot_wall_lines, solid_feet, base_style,
                handles, handle_ends, dividers_x, dividers_y, divider_slit, divider_gap,
                magnet_holes, magnet_diameter, magnet_depth);
        difference() {
            translate([0, 0, z_floor]) linear_extrude(z_top - z_floor + 1)
                offset(delta = -w) gvb_rounded_rect(outline, gvb_top_radius());
            // keep the pocket's own wall: the cutter grown by w
            if (handles) minkowski() {
                gvb_handle_cutters(grid_x, grid_y, handle_ends, z_floor, z_top);
                cube(2 * w, center = true);
            }
            // keep each fin's printed material: the slit grown by w (in XY only)
            gvb_divider_cutters(grid_x, grid_y, dividers_x, dividers_y, gvb_divider_slit(divider_slit),
                                gvb_divider_gap(divider_gap, w), w, z_floor,
                                gvb_divider_top(z_top, first, layer), grow = w);
        }
    }
}
