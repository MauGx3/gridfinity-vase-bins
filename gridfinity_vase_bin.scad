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

/* [Magnets] */
// Magnet holes in the bottom of each foot, 4 per cell (for 6x2 mm magnets)
magnet_holes = false;
// Hole diameter (mm). 6.5 = loose fit for glue; try about 6.1-6.2 for a press fit
magnet_diameter = 6.5;
// Hole depth (mm). 2.4 = a 2 mm magnet plus 0.4 mm clearance
magnet_depth = 2.4;

/* [Stacking lip] */
// Formed socket at the top: the bin above drops its feet in and stays put. Its throat (narrowest point) is 2.95 mm in from the outline per side
stacking_lip = false;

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

/* [Scoop] */
// Curve the inside of one wall up from the floor, to scoop out small parts
scoop = false;
// Which wall: front = -Y, back = +Y, left = -X, right = +X
scoop_wall = "front"; // [front, back, left, right]
// How far in the wall starts at the floor (mm). 0 = auto (up to 7.5, less on short bins)
scoop_depth = 0; // [0:0.5:15]

/* [Strength] */
// Vertical V-grooves pressed into the walls (corrugation), so wide walls don't bow. Skips walls with a handle or label
wall_ribs = false;
// Distance between rib centres (mm)
rib_pitch = 10; // [6:1:30]
// Horizontal V-grooves around the whole bin, like the rings on a tin can, so the open top doesn't squeeze in (0 = none)
wall_beads = 0; // [0:1:4]
// Depth of the ribs and beads (mm). Each groove is twice as wide as it is deep (45 degree sides)
groove_depth = 2; // [1:0.25:4]
// Leave room under the rim for a separately printed hoop that stiffens the top edge (print it with part = hoop)
top_hoop = false;
// Hoop height (mm)
hoop_height = 6; // [3:1:12]
// Hoop thickness (mm). 0 = auto (whole line widths, at least 2.5 mm)
hoop_thickness = 0;
// Gap between the hoop and the wall (mm). Raise it if the hoop is too tight
hoop_clearance = 0.2;

/* [Part] */
// What to render: the bin (vase mode), or the hoop (print it normally, not in vase mode)
part = "bin"; // [bin, hoop]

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

/* [Hidden] */
if (part == "hoop")
    gvb_hoop(grid_x, grid_y, height_units, nozzle, line_width, layer_height,
             first_layer_height, foot_wall_lines, solid_feet, base_style,
             handles, handle_ends, magnet_holes, magnet_diameter, magnet_depth,
             stacking_lip,
             label, label_wall, label_height, label_depth, label_width,
             scoop, scoop_wall, scoop_depth,
             wall_ribs, rib_pitch, wall_beads, groove_depth,
             top_hoop, hoop_height, hoop_thickness, hoop_clearance,
             dividers_x, dividers_y, divider_slit, divider_gap);
else
    gvb_bin(grid_x, grid_y, height_units, nozzle, line_width, layer_height,
            first_layer_height, foot_wall_lines, solid_feet, base_style,
            handles, handle_ends, magnet_holes, magnet_diameter, magnet_depth,
            stacking_lip,
            label, label_wall, label_height, label_depth, label_width,
            scoop, scoop_wall, scoop_depth,
            wall_ribs, rib_pitch, wall_beads, groove_depth,
            top_hoop, hoop_height, hoop_thickness, hoop_clearance,
            dividers_x, dividers_y, divider_slit, divider_gap);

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

function gvb_snap_down(z, first, layer) =
    z <= first ? first : first + floor((z - first) / layer + GVB_EPS) * layer;

function gvb_z_join(first, layer) = gvb_snap_up(gvb_foot_height(), first, layer);

function gvb_z_floor_printed(first, layer) = gvb_snap_up(gvb_base_height(), first, layer);

// Rim height that seats a bin above at 7 mm per unit (see spec, Stacking).
// With the stacking lip the seat is the lip's 45 degree face, fixed at exactly
// 7 mm per unit; the rim is snapped down so it never pokes above that face.
function gvb_z_top(height_units, w, first, layer, lip = false) =
    lip ? gvb_snap_down(gvb_lip_z_seat(height_units) + gvb_foot_height() - w, first, layer)
    : gvb_snap_nearest(gvb_height_unit() * height_units + gvb_foot_height() - w, first, layer);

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
function gvb_foot_profile() = [[0, 2.95], [0.8, 2.15], [2.6, 2.15], [gvb_foot_height(), 0]];

module _gvb_foot_outer(z_join) {
    p = gvb_foot_profile();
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

function _gvb_handle_space(z_floor, z_top, rim = GVB_HANDLE_RIM) =
    (z_top - rim) - (z_floor + GVB_HANDLE_FLOOR);

// [H, D] for the pocket, or [] when the bin is too short. rim: clearance kept
// below z_top (GVB_HANDLE_RIM, or gvb_rim_clear() with the stacking lip).
function gvb_handle_profile(z_floor, z_top, rim = GVB_HANDLE_RIM) =
    let (a = _gvb_handle_space(z_floor, z_top, rim))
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

function gvb_handle_min_units(w, first, layer, z_floor, u = 2, lip = false) =
    u > 200 ? u
    : len(gvb_handle_profile(z_floor, gvb_z_top(u, w, first, layer, lip),
                             gvb_rim_clear(u, w, first, layer, lip))) > 0 ? u
    : gvb_handle_min_units(w, first, layer, z_floor, u + 1, lip);

function gvb_handle_errors(handles, handle_ends, height_units, w, first, layer, z_floor, lip = false) =
    !handles ? [] : [
        if (handle_ends != "short" && handle_ends != "long")
            str("GVB error: handle_ends must be short or long (got ", handle_ends, ")"),
        if (len(gvb_handle_profile(z_floor, gvb_z_top(height_units, w, first, layer, lip),
                                   gvb_rim_clear(height_units, w, first, layer, lip))) == 0)
            str("GVB error: the bin is too short for handles", lip ? " with the stacking lip" : "",
                "; use height_units ", gvb_handle_min_units(w, first, layer, z_floor, 2, lip),
                " or more (got ", height_units, ")"),
    ];

// One wall-pocket prism on the +X face at x = half, centred on Y, `width` wide.
// Opening zb..zt at the face: 45 degree floor in to depth d, flat back, 45
// degree roof out. Shared by the handles and the label recess.
module _gvb_wall_pocket(half, width, zb, zt, d) {
    translate([half, 0, 0]) rotate([90, 0, 0]) linear_extrude(width, center = true)
        polygon([[1, zb], [0, zb], [-d, zb + d], [-d, zt - d], [0, zt], [1, zt]]);
}

// Two pocket prisms on the walls normal to gvb_handle_axis(), centred, W wide.
module gvb_handle_cutters(grid_x, grid_y, handle_ends, z_floor, z_top, rim = GVB_HANDLE_RIM) {
    prof = gvb_handle_profile(z_floor, z_top, rim);
    if (len(prof) == 2) {
        h = prof[0];
        d = prof[1];
        zt = z_top - rim;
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

// === stacking lip ===
// Optional formed socket at the top of the wall. Near the top the single vase
// wall steps inward at 45 degrees and flares back out at 45 degrees toward
// the outline (the snapped-down z_top stops the flare up to one layer short),
// so its inner face is the Gridfinity foot profile: the outer face of the
// upper bin's outer feet seats on it. Outer-face insets are foot inset - w.
// Every slope is 45 degrees and every cross-section is one rounded rectangle.
// Only z_floor / z_top / w are read, never base internals.

GVB_LIP_GAP = 0.5;        // flat wall between a handle pocket's top and the lip
GVB_LIP_MIN_SEAT = 0.3;   // least height of the 45 degree seat face left under the rim

// Bottom of the bin above, when seated: exactly 7 mm per unit.
function gvb_lip_z_seat(height_units) = gvb_height_unit() * height_units;

// Where the wall starts stepping inward (45 degrees down to the seat's crease).
function gvb_lip_z_start(height_units, w) =
    gvb_lip_z_seat(height_units) - (gvb_foot_profile()[0][1] - w);

// Outer-face profile [[z, inset], ...] from the lip start to z_top.
function gvb_lip_profile(height_units, w, first, layer) =
    let (s = gvb_lip_z_seat(height_units),
         zt = gvb_z_top(height_units, w, first, layer, true),
         fp = gvb_foot_profile())
    concat([[gvb_lip_z_start(height_units, w), 0]],
           [for (q = fp) if (s + q[0] < zt - GVB_EPS) [s + q[0], q[1] - w]],
           [[zt, max(0, s + gvb_foot_height() - w - zt)]]);

// Clearance a handle pocket keeps below z_top.
function gvb_rim_clear(height_units, w, first, layer, lip = false) =
    !lip ? GVB_HANDLE_RIM
    : gvb_z_top(height_units, w, first, layer, true) - gvb_lip_z_start(height_units, w) + GVB_LIP_GAP;

// Narrowest opening inside the lip (the foot's bottom size).
function gvb_lip_opening(grid_x, grid_y) =
    let (o = gvb_outline_size(grid_x, grid_y), i = gvb_foot_profile()[0][1])
    [o[0] - 2 * i, o[1] - 2 * i];

function gvb_lip_errors(lip, height_units, w, first, layer) =
    !lip ? [] : [
        if (gvb_z_top(height_units, w, first, layer, true)
            - (gvb_lip_z_seat(height_units) + gvb_foot_profile()[2][0]) < GVB_LIP_MIN_SEAT - GVB_EPS)
            str("GVB error: line width ", w, " mm is too wide for the stacking lip at ", layer,
                " mm layers; the seat face would be cut off. Use a thinner line width or turn stacking_lip off"),
    ];

// Solid from a [[z, inset], ...] profile of rounded-rectangle sections
// (insets measured in from the outline), bottom up. Each segment is the hull
// of two thin slabs, trimmed to the segment's z range. The slabs are placed so
// the outer face runs exactly through the profile points: just above both ends
// when the segment goes outward, just below both when it goes in or straight
// up. (Slabs inside the segment would make 45 degree faces slightly flatter.)
module _gvb_profile_solid(outline, pts) {
    big = max(outline[0], outline[1]) + 10;
    for (i = [0 : len(pts) - 2]) {
        dz = pts[i + 1][1] < pts[i][1] ? 0 : -GVB_SLICE;
        intersection() {
            hull() {
                translate([0, 0, pts[i][0] + dz]) linear_extrude(GVB_SLICE)
                    gvb_rounded_rect([outline[0] - 2 * pts[i][1], outline[1] - 2 * pts[i][1]],
                                     gvb_top_radius() - pts[i][1]);
                translate([0, 0, pts[i + 1][0] + dz]) linear_extrude(GVB_SLICE)
                    gvb_rounded_rect([outline[0] - 2 * pts[i + 1][1], outline[1] - 2 * pts[i + 1][1]],
                                     gvb_top_radius() - pts[i + 1][1]);
            }
            translate([-big / 2, -big / 2, pts[i][0]]) cube([big, big, pts[i + 1][0] - pts[i][0]]);
        }
    }
}

// The solid wall from z_floor to z_top with the lip formed in it.
module gvb_lip_wall(grid_x, grid_y, height_units, w, first, layer, z_floor) {
    _gvb_profile_solid(gvb_outline_size(grid_x, grid_y),
                       concat([[z_floor - GVB_SLICE, 0]], gvb_lip_profile(height_units, w, first, layer)));
}

// The inside of the printed wall (outer face moved in by w), to z_top + 1.
module _gvb_lip_hollow(grid_x, grid_y, height_units, w, first, layer, z_floor) {
    prof = gvb_lip_profile(height_units, w, first, layer);
    top = prof[len(prof) - 1];
    _gvb_profile_solid(gvb_outline_size(grid_x, grid_y),
                       concat([[z_floor, w]], [for (q = prof) [q[0], q[1] + w]], [[top[0] + 1, top[1] + w]]));
}

// === label recess ===
// Optional shallow recess on the outside of one wall for a stick-on label
// (an overhanging label shelf can't print in vase mode). Same profile as the
// handle pocket: 45 degree floor, flat back label_height + GVB_LABEL_TOL tall,
// 45 degree roof. Top of the opening at z_top - GVB_HANDLE_RIM, or, with the
// stacking lip, GVB_LIP_GAP below the lip start (gvb_rim_clear(), as handles).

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

// Auto depth is rounded UP to 0.01 mm so it's never under one line width.
function gvb_label_depth(w, label_depth) =
    label_depth > 0 ? label_depth : ceil(max(GVB_LABEL_DEPTH, w) * 100 - 1e-6) / 100;

function gvb_label_wall_length(grid_x, grid_y, label_wall) =
    let (size = gvb_outline_size(grid_x, grid_y))
    gvb_label_axis(label_wall) == "x" ? size[1] : size[0];

// Explicit width wins; auto = wall length minus the corner clearance, capped.
function gvb_label_width(grid_x, grid_y, label_wall, label_width) =
    label_width > 0 ? label_width
    : min(GVB_LABEL_MAX_W, gvb_label_wall_length(grid_x, grid_y, label_wall) - 2 * GVB_HANDLE_CORNER);

// Total opening height on the outer face: flat back + two 45 degree slopes.
function gvb_label_opening(label_height, d) = label_height + GVB_LABEL_TOL + 2 * d;

function _gvb_label_fits(label_height, d, z_floor, z_top, rim = GVB_HANDLE_RIM) =
    (z_top - rim) - gvb_label_opening(label_height, d) >= z_floor + GVB_HANDLE_FLOOR - GVB_EPS;

function gvb_label_min_units(label_height, d, w, first, layer, z_floor, u = 2, lip = false) =
    u > 200 ? u
    : _gvb_label_fits(label_height, d, z_floor, gvb_z_top(u, w, first, layer, lip),
                      gvb_rim_clear(u, w, first, layer, lip)) ? u
    : gvb_label_min_units(label_height, d, w, first, layer, z_floor, u + 1, lip);

function gvb_label_errors(label, label_wall, label_height, label_depth, label_width,
                          handles, handle_ends, grid_x, grid_y, height_units,
                          w, first, layer, z_floor, lip = false) =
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
        if (h_ok && d_ok && !_gvb_label_fits(label_height, d, z_floor,
                                             gvb_z_top(height_units, w, first, layer, lip),
                                             gvb_rim_clear(height_units, w, first, layer, lip)))
            str("GVB error: the bin is too short for a ", label_height, " mm label",
                lip ? " with the stacking lip" : "", "; use height_units ",
                gvb_label_min_units(label_height, d, w, first, layer, z_floor, 2, lip),
                " or more (got ", height_units, ")"),
    ];

function gvb_label_warnings(label, label_depth, w) =
    label && is_num(label_depth) && label_depth > 0 && label_depth < w - GVB_EPS
        ? [str("GVB warning: label_depth ", label_depth, " mm is under one line width (", w,
               " mm); the recess may barely show")]
        : [];

// The recess prism on the chosen wall.
module gvb_label_cutter(grid_x, grid_y, label_wall, label_height, label_depth, label_width, w, z_top,
                        rim = GVB_HANDLE_RIM) {
    d = gvb_label_depth(w, label_depth);
    zt = z_top - rim;
    zb = zt - gvb_label_opening(label_height, d);
    size = gvb_outline_size(grid_x, grid_y);
    half = (gvb_label_axis(label_wall) == "x" ? size[0] : size[1]) / 2;
    rotate([0, 0, _gvb_label_angle(label_wall)])
        _gvb_wall_pocket(half, gvb_label_width(grid_x, grid_y, label_wall, label_width), zb, zt, d);
}

// === scoop ===
// Optional scoop: one wall starts inset by depth d at z_floor and rises to the
// full outline. Profile (t = height above z_floor, inset s(t)): a 45 degree
// chamfer, then a circular arc of radius 2d, tangent to the chamfer at 45
// degrees and to the wall at vertical. The inset never shrinks faster than it
// rises (|ds/dt| <= 1), so the wall's outward lean stays at 45 degrees or
// steeper. Rise = d * (2 * sqrt(2) - 1), about 1.83 d. The scoop stays below
// the rim clearance (rim: GVB_HANDLE_RIM, or gvb_rim_clear() with the stacking
// lip, as handles and the label do) and below a handle pocket or the label
// recess on the same wall (those sit at the top, the scoop at the bottom).
// Only z_floor / z_top / rim and the pocket / recess heights are read.

GVB_SCOOP_AUTO_MAX = 7.5;   // auto depth cap (rise about 13.7 mm)
GVB_SCOOP_MIN_D = 1.5;      // smaller is not worth printing
GVB_SCOOP_ARC_STEPS = 8;    // segments in the arc

function gvb_scoop_rise(d) = d * (2 * sqrt(2) - 1);

// Inset of the scoop wall at height t above z_floor.
function gvb_scoop_inset(d, t) =
    let (r = 2 * d, rise = gvb_scoop_rise(d), c = d * (sqrt(2) - 1))
    t <= 0 ? d
    : t >= rise ? 0
    : t <= c ? d - t
    : r - sqrt(r * r - (rise - t) * (rise - t));

// "x" when the scoop is on a +-X wall, else "y".
function gvb_scoop_axis(scoop_wall) =
    scoop_wall == "left" || scoop_wall == "right" ? "x" : "y";

function _gvb_scoop_wall_ok(scoop_wall) =
    scoop_wall == "front" || scoop_wall == "back" || scoop_wall == "left" || scoop_wall == "right";

// True when handle pockets sit on the scoop's wall.
function gvb_scoop_handle_clash(grid_x, grid_y, scoop_wall, handles, handle_ends) =
    handles && gvb_handle_axis(grid_x, grid_y, handle_ends) == gvb_scoop_axis(scoop_wall);

// Opening height of a label recess on the scoop's wall, else 0.
function gvb_scoop_label_above(scoop_wall, label, label_wall, label_height, label_depth, w) =
    label && label_wall == scoop_wall && is_num(label_height) && label_height > 0
    && is_num(label_depth) && label_depth >= 0
        ? gvb_label_opening(label_height, gvb_label_depth(w, label_depth)) : 0;

// Height the scoop may rise to above z_floor: up to the rim clearance zone
// (rim below z_top), or up to the bottom of a handle pocket (clash) or of a
// label recess `above` mm tall on the same wall.
function gvb_scoop_room(z_floor, z_top, clash, rim = GVB_HANDLE_RIM, above = 0) =
    let (space = z_top - rim - z_floor,
         prof = gvb_handle_profile(z_floor, z_top, rim))
    space - max(clash && len(prof) == 2 ? prof[0] : 0, above);

function _gvb_floor2(x) = floor(x * 100 + GVB_EPS) / 100;

// Largest depth that fits: by height (room) and by width (a third of the
// outline across the scoop wall).
function gvb_scoop_max_depth(grid_x, grid_y, scoop_wall, room) =
    let (size = gvb_outline_size(grid_x, grid_y),
         across = gvb_scoop_axis(scoop_wall) == "x" ? size[0] : size[1])
    _gvb_floor2(min(room / gvb_scoop_rise(1), across / 3));

// Depth used: the explicit value, or auto = min(7.5, rim space / 3, what fits).
function gvb_scoop_depth(grid_x, grid_y, scoop_wall, scoop_depth, z_floor, z_top, clash,
                         rim = GVB_HANDLE_RIM, above = 0) =
    scoop_depth > 0 ? scoop_depth
    : _gvb_floor2(min(GVB_SCOOP_AUTO_MAX, (z_top - rim - z_floor) / 3,
                      gvb_scoop_max_depth(grid_x, grid_y, scoop_wall,
                                          gvb_scoop_room(z_floor, z_top, clash, rim, above))));

// Smallest height_units where the auto scoop (and same-wall pockets / label) fit.
function gvb_scoop_min_units(grid_x, grid_y, scoop_wall, w, first, layer, z_floor, clash, u = 2,
                             lip = false, above = 0) =
    u > 200 ? u
    : let (z_top = gvb_z_top(u, w, first, layer, lip),
           rim = gvb_rim_clear(u, w, first, layer, lip))
      (!clash || len(gvb_handle_profile(z_floor, z_top, rim)) == 2)
      && gvb_scoop_depth(grid_x, grid_y, scoop_wall, 0, z_floor, z_top, clash, rim, above)
         >= GVB_SCOOP_MIN_D - GVB_EPS ? u
    : gvb_scoop_min_units(grid_x, grid_y, scoop_wall, w, first, layer, z_floor, clash, u + 1, lip,
                           above);

function gvb_scoop_errors(scoop, scoop_wall, scoop_depth, grid_x, grid_y, height_units,
                          handles, handle_ends, w, first, layer, z_floor, lip = false,
                          label = false, label_wall = "front", label_height = 12, label_depth = 0) =
    !scoop ? []
    : !_gvb_scoop_wall_ok(scoop_wall) ?
        [str("GVB error: scoop_wall must be front, back, left or right (got ", scoop_wall, ")")]
    : !is_num(scoop_depth) || scoop_depth < 0 ?
        [str("GVB error: scoop_depth must be 0 (auto) or a positive number of mm (got ", scoop_depth, ")")]
    : let (z_top = gvb_z_top(height_units, w, first, layer, lip),
           rim = gvb_rim_clear(height_units, w, first, layer, lip),
           clash = gvb_scoop_handle_clash(grid_x, grid_y, scoop_wall, handles, handle_ends),
           above = gvb_scoop_label_above(scoop_wall, label, label_wall, label_height, label_depth, w),
           room = gvb_scoop_room(z_floor, z_top, clash, rim, above),
           dmax = gvb_scoop_max_depth(grid_x, grid_y, scoop_wall, room),
           d = gvb_scoop_depth(grid_x, grid_y, scoop_wall, scoop_depth, z_floor, z_top, clash, rim, above),
           where = clash ? "below the handle pockets on the same wall"
                   : above > 0 ? "below the label recess on the same wall"
                   : lip ? str("below the stacking lip (", _gvb_r2(rim), " mm rim clearance)")
                   : str("below the ", _gvb_r2(rim), " mm rim clearance"))
    [
        if (scoop_depth > 0 && d > dmax + GVB_EPS)
            str("GVB error: scoop_depth ", d, " mm does not fit ", where, " on this bin; use ",
                max(dmax, 0), " mm or less, or 0 for auto",
                clash ? ", or move the scoop or the handles (handle_ends) to another wall"
                : above > 0 ? ", or move the scoop or the label (label_wall) to another wall" : ""),
        if (scoop_depth == 0 && d < GVB_SCOOP_MIN_D - GVB_EPS)
            clash ? str("GVB error: the scoop and the handle pockets share the ", scoop_wall,
                        " wall and don't both fit; use height_units ",
                        gvb_scoop_min_units(grid_x, grid_y, scoop_wall, w, first, layer, z_floor, true, 2, lip),
                        " or more, or put the scoop on a wall without pockets (got ", height_units, ")")
            : above > 0 ? str("GVB error: the scoop and the label recess share the ", scoop_wall,
                        " wall and don't both fit (the label sits at the top, the scoop below it); use height_units ",
                        gvb_scoop_min_units(grid_x, grid_y, scoop_wall, w, first, layer, z_floor, false, 2, lip,
                                            above),
                        " or more, or put the scoop or the label (label_wall) on another wall (got ",
                        height_units, ")")
                  : str("GVB error: the bin is too short for a scoop", lip ? " with the stacking lip" : "",
                        "; use height_units ",
                        gvb_scoop_min_units(grid_x, grid_y, scoop_wall, w, first, layer, z_floor, false, 2, lip),
                        " or more (got ", height_units, ")"),
    ];

// Heights (above z_floor) where the profile is sampled: the chamfer's bottom,
// then the arc in equal angle steps from 45 degrees (the chamfer's top) to 90.
function _gvb_scoop_ts(d) =
    let (rise = gvb_scoop_rise(d), r = 2 * d)
    concat([0], [for (i = [0 : GVB_SCOOP_ARC_STEPS])
                    rise - r * sin(45 * (1 - i / GVB_SCOOP_ARC_STEPS))]);

// The outline with one wall moved in by s, corners kept at the top radius,
// optionally shrunk by `shrink` (for the as-printed hollow).
module _gvb_scoop_outline(grid_x, grid_y, scoop_wall, s, shrink = 0) {
    size = gvb_outline_size(grid_x, grid_y);
    ax = gvb_scoop_axis(scoop_wall) == "x";
    sign = scoop_wall == "front" || scoop_wall == "left" ? 1 : -1;   // toward the centre
    offset(delta = -shrink)
        translate(ax ? [sign * s / 2, 0] : [0, sign * s / 2])
            gvb_rounded_rect(ax ? [size[0] - s, size[1]] : [size[0], size[1] - s], gvb_top_radius());
}

// The wall solid from z_floor (minus a slice) to z_top, with the scoop.
// Consecutive profile samples are hulled; each piece's sections are linear
// blends of two rounded rectangles, so every slice is one rounded rectangle.
module gvb_scoop_wall(grid_x, grid_y, scoop_wall, d, z_floor, z_top, shrink = 0) {
    ts = _gvb_scoop_ts(d);
    rise = gvb_scoop_rise(d);
    for (i = [0 : len(ts) - 2])
        hull() {
            translate([0, 0, z_floor + ts[i] - (i == 0 ? GVB_SLICE : 0)]) linear_extrude(GVB_SLICE)
                _gvb_scoop_outline(grid_x, grid_y, scoop_wall, gvb_scoop_inset(d, ts[i]), shrink);
            translate([0, 0, z_floor + ts[i + 1] - GVB_SLICE]) linear_extrude(GVB_SLICE)
                _gvb_scoop_outline(grid_x, grid_y, scoop_wall, gvb_scoop_inset(d, ts[i + 1]), shrink);
        }
    translate([0, 0, z_floor + rise - GVB_SLICE]) linear_extrude(z_top - z_floor - rise + GVB_SLICE)
        _gvb_scoop_outline(grid_x, grid_y, scoop_wall, 0, shrink);
}

// === wall ===
// The solid wall from z_floor to z_top, with the stacking lip and/or the scoop
// (d = scoop depth, 0 = none). The scoop stays below the lip, so their
// intersection is the lip at the top and the scoop at the bottom.
module gvb_wall(grid_x, grid_y, height_units, w, first, layer, z_floor, z_top, lip, scoop_wall, d) {
    if (d > 0 && lip)
        intersection() {
            gvb_lip_wall(grid_x, grid_y, height_units, w, first, layer, z_floor);
            gvb_scoop_wall(grid_x, grid_y, scoop_wall, d, z_floor, z_top + 1);
        }
    else if (d > 0)
        gvb_scoop_wall(grid_x, grid_y, scoop_wall, d, z_floor, z_top);
    else if (lip)
        gvb_lip_wall(grid_x, grid_y, height_units, w, first, layer, z_floor);
    else
        translate([0, 0, z_floor - GVB_SLICE]) linear_extrude(z_top - z_floor + GVB_SLICE)
            gvb_rounded_rect(gvb_outline_size(grid_x, grid_y), gvb_top_radius());
}

// The inside of the printed wall (outer face moved in by w), to z_top + 1.
module _gvb_wall_hollow(grid_x, grid_y, height_units, w, first, layer, z_floor, z_top, lip, scoop_wall, d) {
    if (d > 0 && lip)
        intersection() {
            _gvb_lip_hollow(grid_x, grid_y, height_units, w, first, layer, z_floor);
            gvb_scoop_wall(grid_x, grid_y, scoop_wall, d, z_floor + GVB_SLICE, z_top + 2, shrink = w);
        }
    else if (d > 0)
        gvb_scoop_wall(grid_x, grid_y, scoop_wall, d, z_floor + GVB_SLICE, z_top + 1, shrink = w);
    else if (lip)
        _gvb_lip_hollow(grid_x, grid_y, height_units, w, first, layer, z_floor);
    else
        translate([0, 0, z_floor]) linear_extrude(z_top - z_floor + 1)
            offset(delta = -w) gvb_rounded_rect(gvb_outline_size(grid_x, grid_y), gvb_top_radius());
}

// === strength ===
// Optional stiffening that keeps the single vase wall (one outline per slice,
// no slope flatter than 45 degrees), plus an optional separately printed hoop.
// - Ribs: vertical V-grooves pressed into the straight part of each wall,
//   groove_depth deep and twice as wide. Each ends in a 45 degree point, top
//   and bottom. Walls with a handle or label pocket get none.
// - Beads: horizontal V-grooves all round the bin (in 45 degrees, out 45),
//   built into the wall's profile like the stacking lip. Near a handle or
//   label pocket the bead is filled back in (a vertical end face), so it
//   never crosses the pocket.
// - Hoop: a ring that drops in from the top and sits on the top bead (or the
//   rib tops) just under the rim clearance, so stacked bins still seat.
// All of it lives between gvb_strength_bottom() and gvb_strength_top().

GVB_GROOVE_GAP = 1;         // least flat wall between two beads (mm)
GVB_GROOVE_MAX = 4;         // deepest groove (mm)
GVB_RIB_MIN_LEN = 2;        // least straight (full depth) length of a rib (mm)
GVB_BEADS_MAX = 4;
GVB_BEAD_PLUG = 3;          // bead stops this far either side of a pocket (mm)
GVB_HOOP_AUTO_T = 2.5;      // auto hoop thickness: whole line widths, at least this

function gvb_strength_bottom(z_floor) = z_floor + GVB_HANDLE_FLOOR;

// Top of the ribs and beads: under the rim clearance, and under the hoop if any.
function gvb_strength_top(z_top, rim, hoop = false, hoop_height = 6) =
    z_top - rim - (hoop ? hoop_height : 0);

function gvb_hoop_thickness(w, hoop_thickness) =
    hoop_thickness > 0 ? hoop_thickness
    : _gvb_r2(ceil(GVB_HOOP_AUTO_T / w - GVB_EPS) * w);

// Height the ribs and beads need between gvb_strength_bottom() and gvb_strength_top().
function gvb_strength_need(ribs, beads, d) =
    max(ribs ? 2 * d + GVB_RIB_MIN_LEN : 0, beads * (2 * d + GVB_GROOVE_GAP), 0);

// Bead tops, bottom up: the top bead ends at zt, the rest are evenly spaced.
function gvb_bead_tops(beads, zs, zt) =
    beads < 1 ? [] : let (sp = (zt - zs) / beads) [for (k = [beads - 1 : -1 : 0]) zt - k * sp];

// Outer-face profile points [[z, inset], ...] of the beads, bottom up.
function gvb_bead_points(beads, zs, zt, d) =
    [for (t = gvb_bead_tops(beads, zs, zt), q = [[t - 2 * d, 0], [t - d, d], [t, 0]]) q];

// Outer-face profile of the whole wall from z_floor to z_top (beads and lip).
function gvb_wall_profile(height_units, w, first, layer, z_floor, lip, beads, zs, zt, d) =
    concat([[z_floor - GVB_SLICE, 0]],
           gvb_bead_points(beads, zs, zt, d),
           lip ? gvb_lip_profile(height_units, w, first, layer)
               : [[gvb_z_top(height_units, w, first, layer), 0]]);

// Rib centres along a wall `len` long, kept GVB_HANDLE_CORNER clear of the corners.
function gvb_rib_spots(len, pitch, d) =
    let (usable = len - 2 * GVB_HANDLE_CORNER,
         n = usable < 2 * d ? 0 : floor((usable - 2 * d) / pitch + GVB_EPS) + 1)
    [for (k = [0 : 1 : n - 1]) (k - (n - 1) / 2) * pitch];

// Walls with a handle or label pocket (named as label_wall).
function gvb_pocket_walls(grid_x, grid_y, handles, handle_ends, label, label_wall) =
    let (ax = handles ? gvb_handle_axis(grid_x, grid_y, handle_ends) : "")
    [for (s = gvb_label_walls())
        if ((label && s == label_wall) || (ax != "" && gvb_label_axis(s) == ax)) s];

// Walls that get ribs: not a pocketed wall, nor the scoop's wall.
function gvb_rib_walls(grid_x, grid_y, handles, handle_ends, label, label_wall,
                       scoop = false, scoop_wall = "front") =
    let (pw = concat(gvb_pocket_walls(grid_x, grid_y, handles, handle_ends, label, label_wall),
                     scoop ? [scoop_wall] : []))
    [for (s = gvb_label_walls()) if (len([for (p = pw) if (p == s) p]) == 0) s];

// Rib centres on wall s. avoid = [fin axis, fin positions, clearance] from
// gvb_divider_rib_avoid(): on a wall the divider fins come out of, ribs within
// the clearance of a fin are left out (fins are symmetric, so the sign of the
// wall's own coordinate doesn't matter).
function gvb_rib_spots_on(grid_x, grid_y, s, pitch, d, avoid = ["", [], 0]) =
    [for (y = gvb_rib_spots(gvb_label_wall_length(grid_x, grid_y, s), pitch, d))
        if (avoid[0] == "" || gvb_label_axis(s) == avoid[0]
            || len([for (p = avoid[1]) if (abs(y - p) < avoid[2] - GVB_EPS) p]) == 0) y];

function gvb_rib_count(grid_x, grid_y, handles, handle_ends, label, label_wall, pitch, d,
                       scoop = false, scoop_wall = "front", avoid = ["", [], 0]) =
    let (walls = gvb_rib_walls(grid_x, grid_y, handles, handle_ends, label, label_wall, scoop, scoop_wall))
    len([for (s = walls, y = gvb_rib_spots_on(grid_x, grid_y, s, pitch, d, avoid)) y]);

function gvb_strength_min_units(ribs, beads, d, hoop, hoop_height, w, first, layer, z_floor,
                                u = 2, lip = false) =
    u > 200 ? u
    : gvb_strength_top(gvb_z_top(u, w, first, layer, lip), gvb_rim_clear(u, w, first, layer, lip),
                       hoop, hoop_height) - gvb_strength_bottom(z_floor)
      >= gvb_strength_need(ribs, beads, d) - GVB_EPS ? u
    : gvb_strength_min_units(ribs, beads, d, hoop, hoop_height, w, first, layer, z_floor, u + 1, lip);

function gvb_strength_errors(ribs, pitch, beads, d, hoop, hoop_height, hoop_thickness, hoop_clearance,
                             handles, label, label_depth, height_units, w, first, layer, z_floor,
                             lip = false) =
    !(ribs || beads != 0 || hoop) ? [] :
    let (d_ok = is_num(d) && d > 0 && d <= GVB_GROOVE_MAX,
         b_ok = _gvb_int_in(beads, 0, GVB_BEADS_MAX),
         p_ok = !ribs || !d_ok || (is_num(pitch) && pitch >= 2 * d + GVB_GROOVE_GAP - GVB_EPS),
         h_ok = !hoop || (is_num(hoop_height) && hoop_height > 0),
         t = gvb_hoop_thickness(w, hoop_thickness),
         zt = gvb_z_top(height_units, w, first, layer, lip),
         rim = gvb_rim_clear(height_units, w, first, layer, lip))
    [
        if ((ribs || beads != 0) && !d_ok)
            str("GVB error: groove_depth must be over 0 and up to ", GVB_GROOVE_MAX, " mm (got ", d, ")"),
        if (!b_ok)
            str("GVB error: wall_beads must be a whole number from 0 to ", GVB_BEADS_MAX, " (got ", beads, ")"),
        if (!p_ok)
            str("GVB error: rib_pitch ", pitch, " mm is too small for ", d,
                " mm deep ribs; use ", 2 * d + GVB_GROOVE_GAP, " mm or more"),
        if (!h_ok)
            str("GVB error: hoop_height must be over 0 mm (got ", hoop_height, ")"),
        if (hoop && (!is_num(hoop_thickness) || hoop_thickness < 0
                     || (hoop_thickness > 0 && hoop_thickness < w - GVB_EPS)))
            str("GVB error: hoop_thickness must be 0 (auto) or at least one line width (", w,
                " mm) (got ", hoop_thickness, ")"),
        if (hoop && (!is_num(hoop_clearance) || hoop_clearance < 0 || hoop_clearance > 1))
            str("GVB error: hoop_clearance must be from 0 to 1 mm (got ", hoop_clearance, ")"),
        if (hoop && lip)
            str("GVB error: the top hoop can't pass the narrow stacking lip; turn off stacking_lip or top_hoop"),
        if (hoop && handles)
            str("GVB error: the handle pockets would cut the top hoop in two; turn off handles or top_hoop"),
        if (hoop && label && is_num(hoop_thickness) && hoop_thickness >= 0
                 && t - gvb_label_depth(w, label_depth) < w - GVB_EPS)
            str("GVB error: the hoop's notch for the label recess leaves under one line width; use",
                " hoop_thickness ", _gvb_r2(gvb_label_depth(w, label_depth) + w), " mm or more"),
        if (d_ok && b_ok && h_ok
                && gvb_strength_top(zt, rim, hoop, hoop_height) - gvb_strength_bottom(z_floor)
                   < gvb_strength_need(ribs, beads, d) - GVB_EPS)
            str("GVB error: the bin is too short for ",
                _gvb_join([if (ribs) "ribs", if (beads > 0) str(beads, " bead", beads > 1 ? "s" : ""),
                           if (hoop) "the top hoop"], " and "),
                " at groove_depth ", d, "; use height_units ",
                gvb_strength_min_units(ribs, beads, d, hoop, hoop_height, w, first, layer, z_floor, 2, lip),
                " or more (got ", height_units, ")"),
    ];

function gvb_strength_warnings(ribs, beads, d, hoop, w) = [
    if ((ribs || beads > 0) && is_num(d) && d < w - GVB_EPS)
        str("GVB warning: groove_depth ", d, " mm is under one line width (", w,
            " mm); the grooves add little stiffness"),
    if (hoop && !ribs && beads == 0)
        "GVB warning: top_hoop without wall_beads or wall_ribs has nothing to sit on; it is held by friction only",
];

// One rib cutter on the +X face at x = half, centred at y = yc, from zs to zt.
// Hull of thin V slabs placed outside each 45 degree segment, so the slopes are exact.
module _gvb_rib_cutter(half, yc, zs, zt, d) {
    module v(z, t) translate([0, 0, z]) linear_extrude(GVB_SLICE)
        polygon([[half + 1, yc - t - 1], [half + 1, yc + t + 1], [half - t, yc]]);
    hull() {
        v(zs - GVB_SLICE, 0);
        v(zs + d, d);
        v(zt - d - GVB_SLICE, d);
        v(zt, 0);
    }
}

module gvb_rib_cutters(grid_x, grid_y, handles, handle_ends, label, label_wall, pitch, d, zs, zt,
                       scoop = false, scoop_wall = "front", avoid = ["", [], 0]) {
    size = gvb_outline_size(grid_x, grid_y);
    for (s = gvb_rib_walls(grid_x, grid_y, handles, handle_ends, label, label_wall, scoop, scoop_wall)) {
        half = (gvb_label_axis(s) == "x" ? size[0] : size[1]) / 2;
        rotate([0, 0, _gvb_label_angle(s)])
            for (y = gvb_rib_spots_on(grid_x, grid_y, s, pitch, d, avoid))
                _gvb_rib_cutter(half, y, zs, zt, d);
    }
}

// Boxes on the pocketed walls where a bead is filled back in, `depth` deep from the face.
module gvb_bead_plug_boxes(grid_x, grid_y, handles, handle_ends, label, label_wall, label_width,
                           zs, zt, depth) {
    size = gvb_outline_size(grid_x, grid_y);
    for (s = gvb_pocket_walls(grid_x, grid_y, handles, handle_ends, label, label_wall)) {
        half = (gvb_label_axis(s) == "x" ? size[0] : size[1]) / 2;
        pw = max(label && s == label_wall ? gvb_label_width(grid_x, grid_y, s, label_width) : 0,
                 handles && gvb_label_axis(s) == gvb_handle_axis(grid_x, grid_y, handle_ends)
                     ? gvb_handle_width(grid_x, grid_y, gvb_label_axis(s)) : 0);
        rotate([0, 0, _gvb_label_angle(s)])
            translate([half - depth, -pw / 2 - GVB_BEAD_PLUG, zs])
                cube([depth, pw + 2 * GVB_BEAD_PLUG, zt - zs]);
    }
}

// The scoop leans the wall in up to z_floor + its rise; that must stay below the hoop.
function gvb_hoop_scoop_errors(hoop, d_scoop, z_floor, hoop_bottom) =
    hoop && d_scoop > 0 && z_floor + gvb_scoop_rise(d_scoop) > hoop_bottom + GVB_EPS
        ? [str("GVB error: the scoop (", d_scoop, " mm deep) rises into the top hoop; use scoop_depth ",
               _gvb_floor2((hoop_bottom - z_floor) / gvb_scoop_rise(1)),
               " or less, or more height_units")]
        : [];

// The solid wall with beads (and the lip, if on), beads filled in by pockets.
module gvb_beaded_wall(grid_x, grid_y, height_units, w, first, layer, z_floor, lip, beads, zs, zt, d,
                       handles, handle_ends, label, label_wall, label_width) {
    outline = gvb_outline_size(grid_x, grid_y);
    _gvb_profile_solid(outline, gvb_wall_profile(height_units, w, first, layer, z_floor,
                                                lip, beads, zs, zt, d));
    intersection() {   // fill the beads back in next to a pocket
        gvb_bead_plug_boxes(grid_x, grid_y, handles, handle_ends, label, label_wall, label_width,
                            zs, zt, 2 * d + 1);
        translate([0, 0, zs]) linear_extrude(zt - zs) gvb_rounded_rect(outline, gvb_top_radius());
    }
}

// Its as-printed hollow: the profile moved in by w, to z_top + 1, no ridge where filled in.
module _gvb_beaded_hollow(grid_x, grid_y, height_units, w, first, layer, z_floor, z_top, lip, beads,
                          zs, zt, d, handles, handle_ends, label, label_wall, label_width) {
    outline = gvb_outline_size(grid_x, grid_y);
    prof = gvb_wall_profile(height_units, w, first, layer, z_floor, lip, beads, zs, zt, d);
    last = prof[len(prof) - 1];
    _gvb_profile_solid(outline, concat([[z_floor, w]],
                                       [for (i = [1 : len(prof) - 1]) [prof[i][0], prof[i][1] + w]],
                                       [[last[0] + 1, last[1] + w]]));
    intersection() {
        gvb_bead_plug_boxes(grid_x, grid_y, handles, handle_ends, label, label_wall, label_width,
                            zs, zt, 2 * d + 1 + w);
        translate([0, 0, z_floor]) linear_extrude(z_top - z_floor + 1)
            offset(delta = -w) gvb_rounded_rect(outline, gvb_top_radius());
    }
}

// The hoop's ring, at z 0..hoop_height, before any notch.
module _gvb_hoop_ring(outline, w, t, c, h) {
    o = w + c;
    linear_extrude(h) difference() {
        gvb_rounded_rect([outline[0] - 2 * o, outline[1] - 2 * o], max(gvb_top_radius() - o, 0));
        gvb_rounded_rect([outline[0] - 2 * (o + t), outline[1] - 2 * (o + t)],
                         max(gvb_top_radius() - o - t, 0));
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
// passes fuse. Fins stop the rim clearance below the rim (GVB_HANDLE_RIM, or
// gvb_rim_clear() with the stacking lip, as handles / label / scoop), clear of a
// stacked bin's feet and of the lip. On a scooped wall the fins start at the
// scooped face; they must stay clear of handle pockets and the label recess.
// Only z_floor / z_top / rim and the pocket / recess / scoop sizes are read.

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

// Fin top: rim below z_top (GVB_HANDLE_RIM, or gvb_rim_clear() with the
// stacking lip, as handles / label / scoop), snapped down to a layer boundary.
// With the top hoop, fins also stop under the hoop (at gvb_strength_top(), the
// hoop's bottom), so the hoop drops in over them and can rest on them.
function gvb_divider_top(z_top, first, layer, rim = GVB_HANDLE_RIM, hoop = false, hoop_height = 6) =
    let (z = gvb_strength_top(z_top, rim, hoop, hoop_height))
    first + floor((z - first) / layer + GVB_EPS) * layer;

// [fin axis, fin positions, clearance] for gvb_rib_spots_on(): a rib keeps its
// half width (d) plus the fin and one line width of flat wall clear of each fin.
function gvb_divider_rib_avoid(dividers_x, dividers_y, divider_slit, grid_x, grid_y, w, d) =
    let (axis = gvb_divider_axis(dividers_x, dividers_y))
    axis == "" ? ["", [], 0]
    : [axis,
       gvb_divider_positions(axis == "x" ? dividers_x : dividers_y,
                             _gvb_divider_lengths(grid_x, grid_y, axis)[0], w),
       d + gvb_divider_slit(divider_slit) / 2 + 2 * w];

// True when a fin runs into something `depth` deep and `width` wide set into a wall
// (a handle pocket, the label recess, the scoop). same_axis: it is on a wall
// parallel to the fins, so the outer fins keep w clear of its inner face; else
// it is on a wall the fins come out of, so the fins keep w clear of its width.
function _gvb_divider_wall_clash(pos, len_, half_fin, w, same_axis, depth, width) =
    same_axis
        ? max([for (p = pos) abs(p)]) + half_fin > len_[0] / 2 - depth - 2 * w + GVB_EPS
        : min([for (p = pos) abs(p)]) - half_fin < width / 2 + w - GVB_EPS;

// True when a fin would run into a handle pocket (or its wall).
function gvb_divider_handle_clash(grid_x, grid_y, axis, n, w, slit, handle_ends, z_floor, z_top,
                                  rim = GVB_HANDLE_RIM) =
    let (prof = gvb_handle_profile(z_floor, z_top, rim),
         h_axis = gvb_handle_axis(grid_x, grid_y, handle_ends),
         len_ = _gvb_divider_lengths(grid_x, grid_y, axis))
    len(prof) != 2 || n < 1 ? false
    : _gvb_divider_wall_clash(gvb_divider_positions(n, len_[0], w), len_, slit / 2 + w, w,
                              h_axis == axis, prof[1], gvb_handle_width(grid_x, grid_y, h_axis));

// True when a fin would cut through the label recess (fins on the label's wall
// inside its width; they always overlap it in height), or, with the label on a
// wall parallel to the fins, would run into the recess's inner wall.
function gvb_divider_label_clash(grid_x, grid_y, axis, n, w, slit, label_wall, label_depth, label_width) =
    let (len_ = _gvb_divider_lengths(grid_x, grid_y, axis))
    n < 1 ? false
    : _gvb_divider_wall_clash(gvb_divider_positions(n, len_[0], w), len_, slit / 2 + w, w,
                              gvb_label_axis(label_wall) == axis, gvb_label_depth(w, label_depth),
                              gvb_label_width(grid_x, grid_y, label_wall, label_width));

// Scoop d mm deep (0 = none) on a wall parallel to the fins: true when the outer
// fins would run into the scooped wall. (On a wall the fins come out of, the
// slits run through the scooped face; see gvb_divider_scoop_short.)
function gvb_divider_scoop_clash(grid_x, grid_y, axis, n, w, slit, scoop_wall, d) =
    let (len_ = _gvb_divider_lengths(grid_x, grid_y, axis))
    n < 1 || d <= 0 || gvb_scoop_axis(scoop_wall) != axis ? false
    : _gvb_divider_wall_clash(gvb_divider_positions(n, len_[0], w), len_, slit / 2 + w, w, true, d, 0);

// Scoop d mm deep on a wall the fins come out of: the slits are cut from outside
// the full outline, so on that wall they start at the scooped (inset) face and
// the fins there are d shorter at the floor. True when that leaves under w of slit.
function gvb_divider_scoop_short(grid_x, grid_y, axis, w, gap, scoop_wall, d) =
    let (len_ = _gvb_divider_lengths(grid_x, grid_y, axis))
    d > 0 && gvb_scoop_axis(scoop_wall) != axis && gvb_divider_depth(len_[1], w, gap) - d < w - GVB_EPS;

function _gvb_divider_axis_name(axis) = axis == "x" ? "dividers_x" : "dividers_y";

// rim: as gvb_divider_top(). label_*: the label recess, if label. d_scoop: the
// scoop depth in use (0 = no scoop), on scoop_wall.
function gvb_divider_errors(dividers_x, dividers_y, divider_slit, divider_gap, w,
                            grid_x, grid_y, handles, handle_ends, z_floor, z_top,
                            rim = GVB_HANDLE_RIM,
                            label = false, label_wall = "front", label_depth = 0, label_width = 0,
                            scoop_wall = "front", d_scoop = 0,
                            groove = 0, hoop = false, hoop_height = 6) =
    let (axis = gvb_divider_axis(dividers_x, dividers_y),
         n = axis == "x" ? dividers_x : dividers_y,
         slit = gvb_divider_slit(divider_slit),
         gap = gvb_divider_gap(divider_gap, w),
         ok_n = _gvb_int_in(dividers_x, 0, 1e9) && _gvb_int_in(dividers_y, 0, 1e9),
         ok = axis != "" && ok_n && is_num(divider_slit) && is_num(divider_gap),
         len_ = axis == "" ? [0, 0] : _gvb_divider_lengths(grid_x, grid_y, axis),
         label_ok = label && len([for (s = gvb_label_walls()) if (s == label_wall) s]) > 0
                    && is_num(label_depth) && label_depth >= 0 && is_num(label_width) && label_width >= 0,
         name = _gvb_divider_axis_name(axis))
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
            str("GVB error: too many dividers: ", name, " = ", n,
                " leaves compartments under ", GVB_DIVIDER_MIN_CELL, " mm; use at most ",
                gvb_divider_max(len_[0], w, slit), " for this size"),
        if (axis != "" && ok_n && is_num(divider_gap) && gvb_divider_depth(len_[1], w, gap) < w)
            str("GVB error: divider_gap ", gap, " mm leaves no room for the fins on this size"),
        if (ok && handles
            && gvb_divider_handle_clash(grid_x, grid_y, axis, n, w, slit, handle_ends, z_floor, z_top, rim))
            str("GVB error: a divider runs into a handle pocket; change ", name,
                " or handle_ends, or turn handles off"),
        if (ok && label_ok
            && gvb_divider_label_clash(grid_x, grid_y, axis, n, w, slit, label_wall, label_depth, label_width))
            gvb_label_axis(label_wall) == axis
                ? str("GVB error: a divider runs into the label recess on the ", label_wall,
                      " wall; use a shallower label_depth or fewer ", name)
                : str("GVB error: a divider would cut through the label recess on the ", label_wall,
                      " wall (fins come out of that wall); narrow label_width to keep the fins ",
                      w, " mm clear of it, move the label (label_wall) to a wall parallel to the fins, or use ",
                      axis == "x" ? "dividers_y" : "dividers_x", " instead"),
        if (ok && d_scoop > 0 && gvb_divider_scoop_clash(grid_x, grid_y, axis, n, w, slit, scoop_wall, d_scoop))
            str("GVB error: a divider runs into the scoop on the ", scoop_wall, " wall (", d_scoop,
                " mm deep); use a smaller scoop_depth or fewer ", name, ", or move the scoop"),
        if (ok && d_scoop > 0 && gvb_divider_scoop_short(grid_x, grid_y, axis, w, gap, scoop_wall, d_scoop))
            str("GVB error: the scoop on the ", scoop_wall, " wall (", d_scoop,
                " mm deep) leaves the dividers' slits too short there; use a smaller scoop_depth or a smaller divider_gap"),
        if (ok && is_num(groove) && groove > 0 && n >= 1
            && _gvb_divider_wall_clash(gvb_divider_positions(n, len_[0], w), len_, slit / 2 + w, w, true, groove, 0))
            str("GVB error: the outer dividers run into the ", groove,
                " mm wall ribs / beads on the walls parallel to them; use a smaller groove_depth or fewer ", name),
        if (ok && hoop && is_num(hoop_height)
            && gvb_strength_top(z_top, rim, true, hoop_height) < z_floor + GVB_HANDLE_FLOOR + w)
            str("GVB error: with the top hoop the dividers have no height left; use more height_units or a lower hoop_height"),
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
               magnet_holes = false, magnet_diameter = 6.5, magnet_depth = 2.4,
               stacking_lip = false,
               label = false, label_wall = "front", label_height = 12, label_depth = 0,
               label_width = 0,
               scoop = false, scoop_wall = "front", scoop_depth = 0,
               wall_ribs = false, rib_pitch = 10, wall_beads = 0, groove_depth = 2,
               top_hoop = false, hoop_height = 6, hoop_thickness = 0, hoop_clearance = 0.2,
               dividers_x = 0, dividers_y = 0, divider_slit = 0, divider_gap = 0) {
    w = gvb_line_width(nozzle, line_width);
    layer = gvb_layer_height(nozzle, layer_height);
    first = gvb_first_layer(layer, first_layer_height);
    z_floor_ = gvb_base_z_floor(base_style, first, layer);
    z_top_ = gvb_z_top(height_units, w, first, layer, stacking_lip);
    rim_ = gvb_rim_clear(height_units, w, first, layer, stacking_lip);
    magnets = magnet_holes && base_style != "stub";
    hollow = !solid_feet && _gvb_cavity_fits(w, foot_wall_lines);
    scoop_errs = gvb_scoop_errors(scoop, scoop_wall, scoop_depth, grid_x, grid_y, height_units,
                                  handles, handle_ends, w, first, layer, z_floor_, stacking_lip,
                                  label, label_wall, label_height, label_depth);
    // scoop depth for the divider checks, only once the scoop inputs are known good
    d_scoop_ = scoop && len(scoop_errs) == 0
        ? gvb_scoop_depth(grid_x, grid_y, scoop_wall, scoop_depth, z_floor_, z_top_,
                          gvb_scoop_handle_clash(grid_x, grid_y, scoop_wall, handles, handle_ends),
                          rim_, gvb_scoop_label_above(scoop_wall, label, label_wall, label_height,
                                                      label_depth, w))
        : 0;
    errs = concat(gvb_errors(grid_x, grid_y, height_units, nozzle, w,
                             gvb_base_size_ok(base_style, grid_x, grid_y)),
                  gvb_handle_errors(handles, handle_ends, height_units, w, first, layer, z_floor_,
                                    stacking_lip),
                  gvb_magnet_errors(magnets, magnet_diameter, magnet_depth, w, first, layer,
                                    z_floor_, hollow),
                  gvb_lip_errors(stacking_lip, height_units, w, first, layer),
                  gvb_label_errors(label, label_wall, label_height, label_depth, label_width,
                                   handles, handle_ends, grid_x, grid_y, height_units,
                                   w, first, layer, z_floor_, stacking_lip),
                  scoop_errs,
                  gvb_strength_errors(wall_ribs, rib_pitch, wall_beads, groove_depth, top_hoop,
                                      hoop_height, hoop_thickness, hoop_clearance, handles, label,
                                      label_depth, height_units, w, first, layer, z_floor_,
                                      stacking_lip),
                  gvb_divider_errors(dividers_x, dividers_y, divider_slit, divider_gap, w,
                                     grid_x, grid_y, handles, handle_ends, z_floor_, z_top_, rim_,
                                     label, label_wall, label_depth, label_width,
                                     scoop_wall, d_scoop_,
                                     wall_ribs || wall_beads != 0 ? groove_depth : 0,
                                     top_hoop, hoop_height));
    assert(len(errs) == 0, _gvb_join(errs));
    for (msg = concat(gvb_warnings(nozzle, w, layer), gvb_label_warnings(label, label_depth, w),
                      gvb_strength_warnings(wall_ribs, wall_beads, groove_depth, top_hoop, w),
                      gvb_divider_warnings(dividers_x, dividers_y, divider_slit, w)))
        echo(msg);
    z_floor = gvb_base_z_floor(base_style, first, layer);
    z_top = gvb_z_top(height_units, w, first, layer, stacking_lip);
    rim = gvb_rim_clear(height_units, w, first, layer, stacking_lip);
    _gvb_echo_settings(w, layer, first, gvb_base_bottom_layers(base_style, first, layer), z_floor, z_top);
    if (handles) {
        prof = gvb_handle_profile(z_floor, z_top, rim);
        echo(str("GVB_SETTING handle_height=", prof[0]));
        echo(str("GVB_SETTING handle_depth=", prof[1]));
    }
    if (stacking_lip) {
        op = gvb_lip_opening(grid_x, grid_y);
        echo(str("GVB_SETTING stack_pitch=", gvb_seat_pitch(height_units, w, first, layer, true)));
        echo(str("GVB_SETTING lip_start=", gvb_lip_z_start(height_units, w)));
        echo(str("GVB_SETTING lip_opening=", op[0], "x", op[1]));
    }
    if (magnets) {
        echo(str("GVB_SETTING magnet_holes=", 4 * grid_x * grid_y));
        echo(str("GVB_SETTING magnet_diameter=", magnet_diameter));
        echo(str("GVB_SETTING magnet_depth=", gvb_magnet_hole_top(magnet_depth, first, layer)));
        echo(str("GVB_SETTING magnet_roof_top=", gvb_magnet_roof_top(magnet_depth, first, layer)));
    }
    if (label) {
        d = gvb_label_depth(w, label_depth);
        echo(str("GVB_SETTING label_wall=", label_wall));
        echo(str("GVB_SETTING label_width=", gvb_label_width(grid_x, grid_y, label_wall, label_width)));
        echo(str("GVB_SETTING label_height=", label_height));
        echo(str("GVB_SETTING label_depth=", d));
        echo(str("GVB_SETTING label_recess_height=", gvb_label_opening(label_height, d)));
    }
    d_scoop = scoop ? gvb_scoop_depth(grid_x, grid_y, scoop_wall, scoop_depth, z_floor, z_top,
                                      gvb_scoop_handle_clash(grid_x, grid_y, scoop_wall, handles, handle_ends),
                                      rim, gvb_scoop_label_above(scoop_wall, label, label_wall, label_height,
                                                                 label_depth, w))
                    : 0;
    if (scoop) {
        echo(str("GVB_SETTING scoop_depth=", d_scoop));
        echo(str("GVB_SETTING scoop_rise=", _gvb_r2(gvb_scoop_rise(d_scoop))));
    }
    zs = gvb_strength_bottom(z_floor);
    zt = gvb_strength_top(z_top, rim, top_hoop, hoop_height);
    d = groove_depth;
    rib_avoid = gvb_divider_rib_avoid(dividers_x, dividers_y, divider_slit, grid_x, grid_y, w, d);
    hoop_errs = gvb_hoop_scoop_errors(top_hoop, d_scoop, z_floor, zt);
    assert(len(hoop_errs) == 0, _gvb_join(hoop_errs));
    if (wall_ribs) {
        echo(str("GVB_SETTING ribs=", gvb_rib_count(grid_x, grid_y, handles, handle_ends, label,
                                                   label_wall, rib_pitch, d, scoop, scoop_wall, rib_avoid)));
        echo(str("GVB_SETTING rib_span=", _gvb_r2(zs), "-", _gvb_r2(zt)));
    }
    if (wall_beads > 0) echo(str("GVB_SETTING bead_tops=",
                                 _gvb_join([for (t = gvb_bead_tops(wall_beads, zs, zt)) _gvb_r2(t)], ",")));
    if (wall_ribs || wall_beads > 0) echo(str("GVB_SETTING groove_depth=", d));
    if (top_hoop) {
        echo(str("GVB_SETTING hoop_bottom=", _gvb_r2(zt)));
        echo(str("GVB_SETTING hoop_thickness=", gvb_hoop_thickness(w, hoop_thickness)));
    }
    dividers = gvb_divider_axis(dividers_x, dividers_y) != "";
    slit = gvb_divider_slit(divider_slit);
    gap = gvb_divider_gap(divider_gap, w);
    z_fin_top = gvb_divider_top(z_top, first, layer, rim, top_hoop, hoop_height);
    if (dividers) _gvb_echo_dividers(grid_x, grid_y, dividers_x, dividers_y, slit, gap, w, z_fin_top);
    gvb_base(base_style, grid_x, grid_y, w, foot_wall_lines, first, layer, solid_feet,
             magnets, magnet_diameter, magnet_depth);
    difference() {
        if (wall_beads > 0 && d_scoop > 0)
            intersection() {
                gvb_beaded_wall(grid_x, grid_y, height_units, w, first, layer, z_floor, stacking_lip,
                                wall_beads, zs, zt, d, handles, handle_ends, label, label_wall, label_width);
                gvb_scoop_wall(grid_x, grid_y, scoop_wall, d_scoop, z_floor, z_top + 1);
            }
        else if (wall_beads > 0)
            gvb_beaded_wall(grid_x, grid_y, height_units, w, first, layer, z_floor, stacking_lip,
                            wall_beads, zs, zt, d, handles, handle_ends, label, label_wall, label_width);
        else
            gvb_wall(grid_x, grid_y, height_units, w, first, layer, z_floor, z_top, stacking_lip,
                     scoop_wall, d_scoop);
        if (wall_ribs) gvb_rib_cutters(grid_x, grid_y, handles, handle_ends, label, label_wall,
                                       rib_pitch, d, zs, zt, scoop, scoop_wall, rib_avoid);
        if (handles) gvb_handle_cutters(grid_x, grid_y, handle_ends, z_floor, z_top, rim);
        if (label) gvb_label_cutter(grid_x, grid_y, label_wall, label_height, label_depth,
                                    label_width, w, z_top, rim);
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
function gvb_seat_pitch(height_units, w, first, layer, lip = false) =
    lip ? gvb_lip_z_seat(height_units)
    : gvb_z_top(height_units, w, first, layer) - (gvb_foot_height() - w);

// The bin as vase mode prints it: hollow above z_floor with a wall of width w.
// Used only by tests (virtual stacking, overlap checks).
module gvb_as_printed(grid_x, grid_y, height_units, nozzle, line_width, layer_height,
                      first_layer_height, foot_wall_lines, solid_feet, base_style,
                      handles = false, handle_ends = "short",
                      magnet_holes = false, magnet_diameter = 6.5, magnet_depth = 2.4,
                      stacking_lip = false,
                      label = false, label_wall = "front", label_height = 12, label_depth = 0,
                      label_width = 0,
                      scoop = false, scoop_wall = "front", scoop_depth = 0,
                      wall_ribs = false, rib_pitch = 10, wall_beads = 0, groove_depth = 2,
                      top_hoop = false, hoop_height = 6, hoop_thickness = 0, hoop_clearance = 0.2,
                      dividers_x = 0, dividers_y = 0, divider_slit = 0, divider_gap = 0) {
    w = gvb_line_width(nozzle, line_width);
    layer = gvb_layer_height(nozzle, layer_height);
    first = gvb_first_layer(layer, first_layer_height);
    z_floor = gvb_base_z_floor(base_style, first, layer);
    z_top = gvb_z_top(height_units, w, first, layer, stacking_lip);
    rim = gvb_rim_clear(height_units, w, first, layer, stacking_lip);
    d_scoop = scoop ? gvb_scoop_depth(grid_x, grid_y, scoop_wall, scoop_depth, z_floor, z_top,
                                      gvb_scoop_handle_clash(grid_x, grid_y, scoop_wall, handles, handle_ends),
                                      rim, gvb_scoop_label_above(scoop_wall, label, label_wall, label_height,
                                                                 label_depth, w))
                    : 0;
    outline = gvb_outline_size(grid_x, grid_y);
    zs = gvb_strength_bottom(z_floor);
    zt = gvb_strength_top(z_top, rim, top_hoop, hoop_height);
    difference() {
        gvb_bin(grid_x, grid_y, height_units, nozzle, line_width, layer_height,
                first_layer_height, foot_wall_lines, solid_feet, base_style,
                handles, handle_ends, magnet_holes, magnet_diameter, magnet_depth,
                stacking_lip,
                label, label_wall, label_height, label_depth, label_width,
                scoop, scoop_wall, scoop_depth,
                wall_ribs, rib_pitch, wall_beads, groove_depth,
                top_hoop, hoop_height, hoop_thickness, hoop_clearance,
                dividers_x, dividers_y, divider_slit, divider_gap);
        difference() {
            if (wall_beads > 0 && d_scoop > 0)
                intersection() {
                    _gvb_beaded_hollow(grid_x, grid_y, height_units, w, first, layer, z_floor, z_top,
                                       stacking_lip, wall_beads, zs, zt, groove_depth,
                                       handles, handle_ends, label, label_wall, label_width);
                    gvb_scoop_wall(grid_x, grid_y, scoop_wall, d_scoop, z_floor + GVB_SLICE, z_top + 2,
                                   shrink = w);
                }
            else if (wall_beads > 0)
                _gvb_beaded_hollow(grid_x, grid_y, height_units, w, first, layer, z_floor, z_top,
                                   stacking_lip, wall_beads, zs, zt, groove_depth,
                                   handles, handle_ends, label, label_wall, label_width);
            else
                _gvb_wall_hollow(grid_x, grid_y, height_units, w, first, layer, z_floor, z_top,
                                 stacking_lip, scoop_wall, d_scoop);
            // keep the pocket's own wall: the cutter grown by w
            if (handles) minkowski() {
                gvb_handle_cutters(grid_x, grid_y, handle_ends, z_floor, z_top, rim);
                cube(2 * w, center = true);
            }
            if (label) minkowski() {
                gvb_label_cutter(grid_x, grid_y, label_wall, label_height, label_depth,
                                 label_width, w, z_top, rim);
                cube(2 * w, center = true);
            }
            // the rib's wall: each cutter grown by w sideways (vase walls are offset per layer)
            if (wall_ribs)
                for (s = gvb_rib_walls(grid_x, grid_y, handles, handle_ends, label, label_wall,
                                       scoop, scoop_wall))
                    rotate([0, 0, _gvb_label_angle(s)])
                        for (y = gvb_rib_spots_on(grid_x, grid_y, s, rib_pitch, groove_depth,
                                                  gvb_divider_rib_avoid(dividers_x, dividers_y, divider_slit,
                                                                        grid_x, grid_y, w, groove_depth)))
                            minkowski() {
                                _gvb_rib_cutter((gvb_label_axis(s) == "x" ? outline[0] : outline[1]) / 2,
                                                y, zs, zt, groove_depth);
                                cube([2 * w, 2 * w, GVB_SLICE], center = true);
                            }
            // keep each fin's printed material: the slit grown by w (in XY only)
            gvb_divider_cutters(grid_x, grid_y, dividers_x, dividers_y, gvb_divider_slit(divider_slit),
                                gvb_divider_gap(divider_gap, w), w, z_floor,
                                gvb_divider_top(z_top, first, layer, rim, top_hoop, hoop_height), grow = w);
        }
    }
}

// === hoop (separate part) ===
// A ring printed normally (not in vase mode) that drops in from the top of the
// bin and sits at gvb_strength_top() .. + hoop_height, hoop_clearance inside
// the printed wall. With a label recess it gets a notch that slides past the
// recess's inward bulge. Rendered flat at z 0, or in place in the bin (tests).
module gvb_hoop(grid_x, grid_y, height_units, nozzle, line_width, layer_height,
                first_layer_height, foot_wall_lines, solid_feet, base_style,
                handles = false, handle_ends = "short",
                magnet_holes = false, magnet_diameter = 6.5, magnet_depth = 2.4,
                stacking_lip = false,
                label = false, label_wall = "front", label_height = 12, label_depth = 0,
                label_width = 0,
                scoop = false, scoop_wall = "front", scoop_depth = 0,
                wall_ribs = false, rib_pitch = 10, wall_beads = 0, groove_depth = 2,
                top_hoop = true, hoop_height = 6, hoop_thickness = 0, hoop_clearance = 0.2,
                dividers_x = 0, dividers_y = 0, divider_slit = 0, divider_gap = 0,
                in_place = false) {
    w = gvb_line_width(nozzle, line_width);
    layer = gvb_layer_height(nozzle, layer_height);
    first = gvb_first_layer(layer, first_layer_height);
    z_floor = gvb_base_z_floor(base_style, first, layer);
    // the hoop always gets its zone, whether or not top_hoop is set on the bin
    errs = concat(gvb_errors(grid_x, grid_y, height_units, nozzle, w,
                             gvb_base_size_ok(base_style, grid_x, grid_y)),
                  gvb_strength_errors(wall_ribs, rib_pitch, wall_beads, groove_depth, true,
                                      hoop_height, hoop_thickness, hoop_clearance, handles, label,
                                      label_depth, height_units, w, first, layer, z_floor,
                                      stacking_lip));
    assert(len(errs) == 0, _gvb_join(errs));
    if (!top_hoop)
        echo("GVB warning: top_hoop is off; print the bin with top_hoop on so it leaves room for this hoop");
    z_top = gvb_z_top(height_units, w, first, layer, stacking_lip);
    rim = gvb_rim_clear(height_units, w, first, layer, stacking_lip);
    zb = gvb_strength_top(z_top, rim, true, hoop_height);
    d_scoop = scoop ? gvb_scoop_depth(grid_x, grid_y, scoop_wall, scoop_depth, z_floor, z_top,
                                      gvb_scoop_handle_clash(grid_x, grid_y, scoop_wall, handles, handle_ends),
                                      rim, gvb_scoop_label_above(scoop_wall, label, label_wall, label_height,
                                                                 label_depth, w))
                    : 0;
    hoop_errs = gvb_hoop_scoop_errors(true, d_scoop, z_floor, zb);
    assert(len(hoop_errs) == 0, _gvb_join(hoop_errs));
    t = gvb_hoop_thickness(w, hoop_thickness);
    c = hoop_clearance;
    outline = gvb_outline_size(grid_x, grid_y);
    echo(str("GVB_SETTING part=hoop"));
    echo(str("GVB_SETTING hoop_bottom=", _gvb_r2(zb)));
    echo(str("GVB_SETTING hoop_thickness=", t));
    echo(str("GVB_SETTING hoop_size=", _gvb_r2(outline[0] - 2 * (w + c)), "x",
             _gvb_r2(outline[1] - 2 * (w + c))));
    echo("Print the hoop normally (spiral vase OFF), flat on the bed.");
    translate([0, 0, in_place ? zb : 0]) difference() {
        _gvb_hoop_ring(outline, w, t, c, hoop_height);
        if (label)   // the recess's inward bulge, plus the wall and the clearance
            translate([0, 0, -zb]) minkowski() {
                gvb_label_cutter(grid_x, grid_y, label_wall, label_height, label_depth,
                                 label_width, w, z_top, rim);
                cube(2 * (w + c), center = true);
            }
    }
}
