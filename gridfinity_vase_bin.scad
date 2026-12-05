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

/* [Scoop] */
// Curve the inside of one wall up from the floor, to scoop out small parts
scoop = false;
// Which wall: front = -Y, back = +Y, left = -X, right = +X
scoop_wall = "front"; // [front, back, left, right]
// How far in the wall starts at the floor (mm). 0 = auto (up to 7.5, less on short bins)
scoop_depth = 0; // [0:0.5:15]

/* [Hidden] */
gvb_bin(grid_x, grid_y, height_units, nozzle, line_width, layer_height,
        first_layer_height, foot_wall_lines, solid_feet, base_style,
        handles, handle_ends, scoop, scoop_wall, scoop_depth);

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

// === scoop ===
// Optional scoop: one wall starts inset by depth d at z_floor and rises to the
// full outline. Profile (t = height above z_floor, inset s(t)): a 45 degree
// chamfer, then a circular arc of radius 2d, tangent to the chamfer at 45
// degrees and to the wall at vertical. The inset never shrinks faster than it
// rises (|ds/dt| <= 1), so the wall's outward lean stays at 45 degrees or
// steeper. Rise = d * (2 * sqrt(2) - 1), about 1.83 d. Only z_floor / z_top
// and the handle pocket's height are read.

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

// Height the scoop may rise to above z_floor: up to the rim clearance zone, or
// up to the bottom of a handle pocket on the same wall.
function gvb_scoop_room(z_floor, z_top, clash) =
    let (rim = z_top - GVB_HANDLE_RIM - z_floor,
         prof = gvb_handle_profile(z_floor, z_top))
    clash && len(prof) == 2 ? rim - prof[0] : rim;

function _gvb_floor2(x) = floor(x * 100 + GVB_EPS) / 100;

// Largest depth that fits: by height (room) and by width (a third of the
// outline across the scoop wall).
function gvb_scoop_max_depth(grid_x, grid_y, scoop_wall, room) =
    let (size = gvb_outline_size(grid_x, grid_y),
         across = gvb_scoop_axis(scoop_wall) == "x" ? size[0] : size[1])
    _gvb_floor2(min(room / gvb_scoop_rise(1), across / 3));

// Depth used: the explicit value, or auto = min(7.5, rim space / 3, what fits).
function gvb_scoop_depth(grid_x, grid_y, scoop_wall, scoop_depth, z_floor, z_top, clash) =
    scoop_depth > 0 ? scoop_depth
    : _gvb_floor2(min(GVB_SCOOP_AUTO_MAX, (z_top - GVB_HANDLE_RIM - z_floor) / 3,
                      gvb_scoop_max_depth(grid_x, grid_y, scoop_wall,
                                          gvb_scoop_room(z_floor, z_top, clash))));

// Smallest height_units where the auto scoop (and same-wall pockets) fit.
function gvb_scoop_min_units(grid_x, grid_y, scoop_wall, w, first, layer, z_floor, clash, u = 2) =
    u > 200 ? u
    : let (z_top = gvb_z_top(u, w, first, layer))
      (!clash || len(gvb_handle_profile(z_floor, z_top)) == 2)
      && gvb_scoop_depth(grid_x, grid_y, scoop_wall, 0, z_floor, z_top, clash) >= GVB_SCOOP_MIN_D - GVB_EPS ? u
    : gvb_scoop_min_units(grid_x, grid_y, scoop_wall, w, first, layer, z_floor, clash, u + 1);

function gvb_scoop_errors(scoop, scoop_wall, scoop_depth, grid_x, grid_y, height_units,
                          handles, handle_ends, w, first, layer, z_floor) =
    !scoop ? []
    : !_gvb_scoop_wall_ok(scoop_wall) ?
        [str("GVB error: scoop_wall must be front, back, left or right (got ", scoop_wall, ")")]
    : !is_num(scoop_depth) || scoop_depth < 0 ?
        [str("GVB error: scoop_depth must be 0 (auto) or a positive number of mm (got ", scoop_depth, ")")]
    : let (z_top = gvb_z_top(height_units, w, first, layer),
           clash = gvb_scoop_handle_clash(grid_x, grid_y, scoop_wall, handles, handle_ends),
           room = gvb_scoop_room(z_floor, z_top, clash),
           dmax = gvb_scoop_max_depth(grid_x, grid_y, scoop_wall, room),
           d = gvb_scoop_depth(grid_x, grid_y, scoop_wall, scoop_depth, z_floor, z_top, clash),
           where = clash ? "below the handle pockets on the same wall" : "below the 5 mm rim clearance")
    [
        if (scoop_depth > 0 && d > dmax + GVB_EPS)
            str("GVB error: scoop_depth ", d, " mm does not fit ", where, " on this bin; use ",
                max(dmax, 0), " mm or less, or 0 for auto",
                clash ? ", or move the scoop or the handles (handle_ends) to another wall" : ""),
        if (scoop_depth == 0 && d < GVB_SCOOP_MIN_D - GVB_EPS)
            clash ? str("GVB error: the scoop and the handle pockets share the ", scoop_wall,
                        " wall and don't both fit; use height_units ",
                        gvb_scoop_min_units(grid_x, grid_y, scoop_wall, w, first, layer, z_floor, true),
                        " or more, or put the scoop on a wall without pockets (got ", height_units, ")")
                  : str("GVB error: the bin is too short for a scoop; use height_units ",
                        gvb_scoop_min_units(grid_x, grid_y, scoop_wall, w, first, layer, z_floor, false),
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
               scoop = false, scoop_wall = "front", scoop_depth = 0) {
    w = gvb_line_width(nozzle, line_width);
    layer = gvb_layer_height(nozzle, layer_height);
    first = gvb_first_layer(layer, first_layer_height);
    z_floor_ = gvb_base_z_floor(base_style, first, layer);
    errs = concat(gvb_errors(grid_x, grid_y, height_units, nozzle, w,
                             gvb_base_size_ok(base_style, grid_x, grid_y)),
                  gvb_handle_errors(handles, handle_ends, height_units, w, first, layer, z_floor_),
                  gvb_scoop_errors(scoop, scoop_wall, scoop_depth, grid_x, grid_y, height_units,
                                   handles, handle_ends, w, first, layer, z_floor_));
    assert(len(errs) == 0, _gvb_join(errs));
    for (msg = gvb_warnings(nozzle, w, layer)) echo(msg);
    z_floor = gvb_base_z_floor(base_style, first, layer);
    z_top = gvb_z_top(height_units, w, first, layer);
    _gvb_echo_settings(w, layer, first, gvb_base_bottom_layers(base_style, first, layer), z_floor, z_top);
    if (handles) {
        prof = gvb_handle_profile(z_floor, z_top);
        echo(str("GVB_SETTING handle_height=", prof[0]));
        echo(str("GVB_SETTING handle_depth=", prof[1]));
    }
    d = scoop ? gvb_scoop_depth(grid_x, grid_y, scoop_wall, scoop_depth, z_floor, z_top,
                                gvb_scoop_handle_clash(grid_x, grid_y, scoop_wall, handles, handle_ends))
              : 0;
    if (scoop) {
        echo(str("GVB_SETTING scoop_depth=", d));
        echo(str("GVB_SETTING scoop_rise=", _gvb_r2(gvb_scoop_rise(d))));
    }
    gvb_base(base_style, grid_x, grid_y, w, foot_wall_lines, first, layer, solid_feet);
    difference() {
        if (scoop)
            gvb_scoop_wall(grid_x, grid_y, scoop_wall, d, z_floor, z_top);
        else
            translate([0, 0, z_floor - GVB_SLICE]) linear_extrude(z_top - z_floor + GVB_SLICE)
                gvb_rounded_rect(gvb_outline_size(grid_x, grid_y), gvb_top_radius());
        if (handles) gvb_handle_cutters(grid_x, grid_y, handle_ends, z_floor, z_top);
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
                      scoop = false, scoop_wall = "front", scoop_depth = 0) {
    w = gvb_line_width(nozzle, line_width);
    layer = gvb_layer_height(nozzle, layer_height);
    first = gvb_first_layer(layer, first_layer_height);
    z_floor = gvb_base_z_floor(base_style, first, layer);
    z_top = gvb_z_top(height_units, w, first, layer);
    outline = gvb_outline_size(grid_x, grid_y);
    difference() {
        gvb_bin(grid_x, grid_y, height_units, nozzle, line_width, layer_height,
                first_layer_height, foot_wall_lines, solid_feet, base_style,
                handles, handle_ends, scoop, scoop_wall, scoop_depth);
        difference() {
            if (scoop)
                gvb_scoop_wall(grid_x, grid_y, scoop_wall,
                               gvb_scoop_depth(grid_x, grid_y, scoop_wall, scoop_depth, z_floor, z_top,
                                               gvb_scoop_handle_clash(grid_x, grid_y, scoop_wall,
                                                                      handles, handle_ends)),
                               z_floor + GVB_SLICE, z_top + 1, shrink = w);
            else
                translate([0, 0, z_floor]) linear_extrude(z_top - z_floor + 1)
                    offset(delta = -w) gvb_rounded_rect(outline, gvb_top_radius());
            // keep the pocket's own wall: the cutter grown by w
            if (handles) minkowski() {
                gvb_handle_cutters(grid_x, grid_y, handle_ends, z_floor, z_top);
                cube(2 * w, center = true);
            }
        }
    }
}
