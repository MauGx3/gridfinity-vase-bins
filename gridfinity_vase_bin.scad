// Gridfinity vase-mode bin generator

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
    layer_height > 0 ? layer_height : min(nozzle / 2, 0.3);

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
