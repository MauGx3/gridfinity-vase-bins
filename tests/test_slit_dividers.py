"""Slit dividers (EXPERIMENTAL): fins folded in through thin slits from opposite walls."""
import pytest
import trimesh
from shapely.geometry import Point

from helpers import scad_eval, scad_run, section_polygons, settings

W = 1.05          # auto line width, 0.8 nozzle
SLIT = 0.15       # auto slit
GAP = 2.1         # auto gap at w 1.05


# --- functions ---

def test_auto_values():
    assert scad_eval("gvb_divider_slit(0)") == pytest.approx(0.15)
    assert scad_eval("gvb_divider_slit(0.12)") == pytest.approx(0.12)
    assert scad_eval("gvb_divider_gap(0, 1.05)") == pytest.approx(2.1)
    assert scad_eval("gvb_divider_gap(0, 0.5)") == pytest.approx(2)     # 0.4 nozzle: 2 mm floor
    assert scad_eval("gvb_divider_gap(5, 1.05)") == pytest.approx(5)


def test_axis():
    assert scad_eval("gvb_divider_axis(0, 0)") == ""
    assert scad_eval("gvb_divider_axis(2, 0)") == "x"
    assert scad_eval("gvb_divider_axis(0, 1)") == "y"


def test_positions_and_depth():
    assert scad_eval("gvb_divider_positions(0, 41.5, 1.05)") == []
    assert scad_eval("gvb_divider_positions(1, 41.5, 1.05)") == pytest.approx([0])
    assert scad_eval("gvb_divider_positions(2, 41.5, 1.05)") == pytest.approx([-39.4 / 6, 39.4 / 6])
    assert scad_eval("gvb_divider_positions(3, 125.5, 1.05)") == pytest.approx([-30.85, 0, 30.85])
    # fins end gap apart: 2 * (depth + w) + gap = run length
    assert scad_eval("gvb_divider_depth(41.5, 1.05, 2.1)") == pytest.approx(18.65)


def test_max_and_top():
    assert scad_eval("gvb_divider_max(41.5, 1.05, 0.15)") == 3      # 1x1
    assert scad_eval("gvb_divider_max(83.5, 1.05, 0.15)") == 8
    assert scad_eval("gvb_divider_cell(3, 41.5, 1.05, 0.15)") >= 6
    assert scad_eval("gvb_divider_cell(4, 41.5, 1.05, 0.15)") < 6
    # 4 units, 0.4 layers: z_top 31.6, fins stop at 26.4 (5 mm below, snapped down)
    assert scad_eval("gvb_divider_top(31.6, 0.4, 0.4)") == pytest.approx(26.4)
    assert scad_eval("gvb_divider_top(32.2, 0.2, 0.2)") == pytest.approx(27.2)


ERR_ARGS = "1.05, {gx}, {gy}, {handles}, \"{ends}\", 7.2, {z_top}"


def errs(dx, dy, slit=0, gap=0, gx=1, gy=1, handles="false", ends="short", z_top=38.8):
    return scad_eval(f"gvb_divider_errors({dx}, {dy}, {slit}, {gap}, "
                     + ERR_ARGS.format(gx=gx, gy=gy, handles=handles, ends=ends, z_top=z_top) + ")")


def test_no_errors_when_valid_or_off():
    assert errs(0, 0) == []
    assert errs(0, 0, slit=-1, gap=-1) == []      # ignored when off
    assert errs(2, 0) == []
    assert errs(0, 3) == []
    assert errs(1, 0, gx=3, gy=2, handles="true") == []   # pockets on X walls, fin far from them


@pytest.mark.parametrize("kwargs,needle", [
    (dict(dx=1, dy=1), "not both"),
    (dict(dx=1.5, dy=0), "dividers_x must be a whole number"),
    (dict(dx=0, dy=-1), "dividers_y must be a whole number"),
    (dict(dx=4, dy=0), "use at most 3"),
    (dict(dx=1, dy=0, slit=0.6), "divider_slit"),
    (dict(dx=1, dy=0, slit=-0.1), "divider_slit must be 0"),
    (dict(dx=1, dy=0, gap=0.4), "divider_gap"),
    (dict(dx=1, dy=0, gap=-2), "divider_gap must be 0"),
    (dict(dx=1, dy=0, gap=40), "no room"),
    (dict(dx=0, dy=1, gx=3, gy=2, handles="true"), "handle pocket"),     # fin out of a pocketed wall
    (dict(dx=3, dy=0, handles="true"), "handle pocket"),                 # 1x1: outer fins hit the pocket's wall
])
def test_errors(kwargs, needle):
    e = errs(**kwargs)
    assert len(e) >= 1 and all(m.startswith("GVB error: ") for m in e)
    assert any(needle in m for m in e), e


def test_handles_parallel_ok():
    # 1x1, pockets on the X walls (D = 9), fins at +-6.57 along Y: 7.7 <= 20.75 - 9 - 2.1
    assert errs(2, 0, handles="true") == []


def test_warnings():
    assert scad_eval("gvb_divider_warnings(0, 0, 0.05, 1.05)") == []
    assert scad_eval("gvb_divider_warnings(1, 0, 0, 1.05)") == []
    assert scad_eval("gvb_divider_warnings(1, 0, 0, 0.5)") == []          # auto slit fine at 0.4 nozzle
    w = scad_eval("gvb_divider_warnings(1, 0, 0.05, 1.05)")
    assert len(w) == 1 and w[0].startswith("GVB warning: ") and "closing radius" in w[0]
    w = scad_eval("gvb_divider_warnings(1, 0, 0.45, 1.05)")
    assert len(w) == 1 and "fuse" in w[0]


# --- renders ---

def render(tmp_path, name="b.stl", **defines):
    out = tmp_path / name
    r = scad_run(defines, out)
    assert r.returncode == 0, r.stderr
    return out, r


def test_echo(tmp_path):
    r = scad_run({"dividers_x": 2}, None)
    s = settings(r)
    assert s["divider_axis"] == "x" and s["divider_count"] == "2"
    assert float(s["divider_slit"]) == pytest.approx(SLIT)
    assert float(s["divider_gap"]) == pytest.approx(GAP)
    assert float(s["divider_depth"]) == pytest.approx(18.65)
    assert float(s["divider_top"]) == pytest.approx(26.4)
    assert float(s["slice_closing_radius_max"]) == pytest.approx(0.075)
    assert "EXPERIMENTAL" in r.stderr and "Slice gap closing radius" in r.stderr
    assert "divider" not in scad_run({}, None).stderr      # off: nothing new echoed


def run_length(gx, gy, axis):
    return (42 * gy - 0.5) if axis == "x" else (42 * gx - 0.5)


@pytest.mark.parametrize("gx,gy,dx,dy", [
    (1, 1, 1, 0), (1, 1, 0, 3), (2, 3, 2, 0), (2, 3, 0, 4)])
def test_one_outline_and_fin_area(tmp_path, gx, gy, dx, dy):
    """Every slice above the floor is one outline; below the fin top it carries 2n slits."""
    out, r = render(tmp_path, grid_x=gx, grid_y=gy, height_units=4, dividers_x=dx, dividers_y=dy)
    s = settings(r)
    z_floor, z_top, layer = float(s["z_floor"]), float(s["z_top"]), float(s["layer_height"])
    z_fin = float(s["divider_top"])
    assert trimesh.load(out).is_watertight
    n, axis = (dx, "x") if dx else (dy, "y")
    d = float(s["divider_depth"])
    assert 2 * (d + W) + GAP == pytest.approx(run_length(gx, gy, axis), abs=0.02)
    full = section_polygons(out, z_top - 0.2)
    assert len(full) == 1 and len(full[0].interiors) == 0
    z = z_floor + layer / 2
    while z < z_top:
        polys = section_polygons(out, z)
        assert len(polys) == 1 and len(polys[0].interiors) == 0, z
        p = polys[0]
        if z < z_fin:
            assert p.length == pytest.approx(full[0].length + 2 * n * 2 * d, abs=0.1), z
            assert p.area == pytest.approx(full[0].area - 2 * n * d * SLIT, abs=0.1), z
        else:
            assert p.length == pytest.approx(full[0].length, abs=0.01), z
        z += layer


def test_fin_positions(tmp_path):
    out, r = render(tmp_path, grid_x=2, grid_y=1, height_units=4, dividers_x=3)
    pos = [float(v) for v in settings(r)["divider_positions"].strip("[]").split(",")]
    assert pos == pytest.approx([-20.35, 0, 20.35], abs=0.01)     # (83.5 - 2.1) / 4
    p = section_polygons(out, 15)[0]
    for x in pos:
        for y in (20.0, 5.0, -5.0, -20.0):        # inside the slits, both walls
            assert not p.contains(Point(x, y)), (x, y)
        assert p.contains(Point(x + 0.2, 10)) and p.contains(Point(x, 0))   # beside the slit; the gap
    assert p.contains(Point(10, 20.0))            # between fins: plain wall


def test_y_axis_fins_run_along_x(tmp_path):
    out, _ = render(tmp_path, grid_x=1, grid_y=2, height_units=4, dividers_y=1)
    p = section_polygons(out, 15)[0]
    assert not p.contains(Point(15, 0)) and not p.contains(Point(-15, 0))   # slits at y 0 from +-X
    assert p.contains(Point(0, 0)) and p.contains(Point(15, 0.3))


def test_nozzle_04(tmp_path):
    out, r = render(tmp_path, nozzle=0.4, grid_x=1, grid_y=1, height_units=3, dividers_x=2)
    s = settings(r)
    assert float(s["divider_gap"]) == pytest.approx(2) and float(s["layer_height"]) == pytest.approx(0.2)
    z_floor, z_fin = float(s["z_floor"]), float(s["divider_top"])
    for z in (z_floor + 0.1, (z_floor + z_fin) / 2, z_fin - 0.1, z_fin + 0.1):
        assert len(section_polygons(out, z)) == 1


def test_as_printed_keeps_fins(tmp_path):
    args = '1, 1, 4, 0.8, 0, 0, 0, 2, false, "printed", false, "short", 1, 0, 0, 0'
    out = tmp_path / "p.stl"
    r = scad_run({}, out, top=f"gvb_as_printed({args});")
    assert r.returncode == 0, r.stderr
    polys = section_polygons(out, 15)
    assert len(polys) == 1 and len(polys[0].interiors) == 1        # one wall ring with its fins
    p = polys[0]
    assert p.contains(Point(SLIT / 2 + W / 2, 10)) and p.contains(Point(-SLIT / 2 - W / 2, -10))
    assert not p.contains(Point(5, 10)) and not p.contains(Point(0, 0))   # compartments; the gap
    above = section_polygons(out, 28)[0]
    assert not above.contains(Point(SLIT / 2 + W / 2, 10))         # no fins in the top 5 mm


def test_handles_and_dividers(tmp_path):
    out, _ = render(tmp_path, grid_x=3, grid_y=2, height_units=5, handles=True, dividers_x=2)
    for z in (8, 15, 22.8, 30, 38):
        assert len(section_polygons(out, z)) == 1, z


def test_error_render_fails(tmp_path):
    out = tmp_path / "bad.stl"
    r = scad_run({"dividers_x": 1, "dividers_y": 1}, out)
    assert r.returncode != 0 and "GVB error: " in r.stderr and not out.exists()
    r = scad_run({"grid_x": 3, "grid_y": 2, "height_units": 5, "handles": True, "dividers_y": 1}, out)
    assert r.returncode != 0 and "handle pocket" in r.stderr


@pytest.mark.parametrize("dx,dy", [(2, 0), (0, 2)])
def test_stacking_unchanged_with_dividers(tmp_path, dx, dy):
    args = f'1, 1, 4, 0.8, 0, 0, 0, 2, false, "printed", false, "short", {dx}, {dy}, 0, 0'
    pitch = scad_eval("gvb_seat_pitch(4, 1.05, 0.4, 0.4)")
    out = tmp_path / "x.stl"
    r = scad_run({}, out, top=f"intersection() {{ gvb_as_printed({args}); "
                              f"translate([0,0,{pitch}]) gvb_as_printed({args}); }}")
    assert "ERROR" not in r.stderr, r.stderr
    vol = 0.0 if (not out.exists() or out.stat().st_size == 0) \
        else abs(trimesh.load(out, force="mesh").volume)
    assert vol < 0.5
