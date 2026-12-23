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


def errs(dx, dy, slit=0, gap=0, gx=1, gy=1, handles="false", ends="short", z_top=38.8, extra=""):
    return scad_eval(f"gvb_divider_errors({dx}, {dy}, {slit}, {gap}, "
                     + ERR_ARGS.format(gx=gx, gy=gy, handles=handles, ends=ends, z_top=z_top)
                     + (", " + extra if extra else "") + ")")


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
    args = '1, 1, 4, 0.8, 0, 0, 0, 2, false, "printed", false, "short", dividers_x=1'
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
    args = f'1, 1, 4, 0.8, 0, 0, 0, 2, false, "printed", false, "short", dividers_x={dx}, dividers_y={dy}'
    pitch = scad_eval("gvb_seat_pitch(4, 1.05, 0.4, 0.4)")
    out = tmp_path / "x.stl"
    r = scad_run({}, out, top=f"intersection() {{ gvb_as_printed({args}); "
                              f"translate([0,0,{pitch}]) gvb_as_printed({args}); }}")
    assert "ERROR" not in r.stderr, r.stderr
    vol = 0.0 if (not out.exists() or out.stat().st_size == 0) \
        else abs(trimesh.load(out, force="mesh").volume)
    assert vol < 0.5


# --- with the stacking lip, label recess, scoop and magnets (#7, #3, #5, #4) ---

def overlap(tmp_path, args, dz):
    top = f"intersection() {{ gvb_as_printed({args}); translate([0,0,{dz}]) gvb_as_printed({args}); }}"
    out = tmp_path / "x.stl"
    r = scad_run({}, out, top=top)
    assert "ERROR" not in r.stderr, r.stderr
    if not out.exists() or out.stat().st_size == 0:
        return 0.0
    m = trimesh.load(out, force="mesh")
    return 0.0 if m.is_empty else abs(m.volume)


def test_top_follows_rim_clearance():
    # with the lip, rim = gvb_rim_clear(): 4 units -> lip starts 26.1, fins stop 0.5 below
    rim = scad_eval("gvb_rim_clear(4, 1.05, 0.4, 0.4, true)")
    z_top = scad_eval("gvb_z_top(4, 1.05, 0.4, 0.4, true)")
    assert scad_eval(f"gvb_divider_top({z_top}, 0.4, 0.4, {rim})") == pytest.approx(25.6)
    assert scad_eval("gvb_divider_top(31.6, 0.4, 0.4)") == pytest.approx(26.4)    # default rim unchanged


def test_stacking_lip_fins_stop_below_the_lip(tmp_path):
    out, r = render(tmp_path, height_units=4, stacking_lip=True, dividers_x=2)
    s = settings(r)
    z_fin, lip_start = float(s["divider_top"]), float(s["lip_start"])
    assert z_fin == pytest.approx(25.6) and z_fin <= lip_start - 0.5 + 1e-6
    d = float(s["divider_depth"])
    ref = section_polygons(out, z_fin + 0.2)[0].length          # plain wall just above the fins
    p = section_polygons(out, z_fin - 0.2)
    assert len(p) == 1 and p[0].length == pytest.approx(ref + 2 * 2 * 2 * d, abs=0.1)
    for z in (z_fin + 0.2, lip_start + 0.2, float(s["z_top"]) - 0.2):   # lip: no slits
        polys = section_polygons(out, z)
        assert len(polys) == 1 and len(polys[0].interiors) == 0
        assert polys[0].contains(Point(-6.57, 20.0)) or z > lip_start     # wall whole at the fin spot


@pytest.mark.parametrize("dx,dy", [(2, 0), (0, 1)])
def test_stacking_lip_seats_with_dividers(tmp_path, dx, dy):
    args = (f'1, 1, 4, 0.8, 0, 0, 0, 2, false, "printed", false, "short", stacking_lip=true, '
            f'dividers_x={dx}, dividers_y={dy}')
    assert overlap(tmp_path, args, 28 + 0.01) < 0.5          # seated at 7 mm per unit, feet clear the fins


def test_label_clash_functions():
    # 1x1, fin at 0 on the label's wall: always in the recess
    assert scad_eval('gvb_divider_label_clash(1, 1, "x", 1, 1.05, 0.15, "front", 0, 0)') is True
    # 2x1, fins at +-13.57: a 20 mm label fits between them, auto (68.5) doesn't
    assert scad_eval('gvb_divider_label_clash(2, 1, "x", 2, 1.05, 0.15, "front", 0, 20)') is False
    assert scad_eval('gvb_divider_label_clash(2, 1, "x", 2, 1.05, 0.15, "front", 0, 0)') is True
    # label on a wall parallel to the fins: only its depth matters, and compartments of
    # 6 mm or more leave room for the deepest (5 mm) recess plus its wall
    assert scad_eval('gvb_divider_label_clash(1, 1, "x", 3, 1.05, 0.15, "left", 0, 0)') is False
    assert scad_eval('gvb_divider_label_clash(1, 1, "x", 3, 1.05, 0.15, "left", 5, 0)') is False
    # the shared rule: same wall axis -> depth vs the outer fin; else width vs the inner fin
    clash = "_gvb_divider_wall_clash([-9.85, 0, 9.85], [41.5, 41.5], 1.125, 1.05, {}, {}, {})"
    assert scad_eval(clash.format("true", 7.6, 0)) is False and scad_eval(clash.format("true", 7.7, 0)) is True
    assert scad_eval(clash.format("false", 1, 0)) is True                 # fin at 0


def test_label_errors():
    e = errs(1, 0, extra='label=true, label_wall="back"')
    assert len(e) == 1 and "cut through the label recess" in e[0] and "label_width" in e[0]
    assert errs(1, 0, extra='label=true, label_wall="left"') == []
    assert errs(0, 1, extra='label=true, label_wall="front"') == []
    assert errs(3, 0, extra='label=true, label_wall="right", label_depth=5') == []


def test_label_error_render_fails(tmp_path):
    out = tmp_path / "bad.stl"
    r = scad_run({"dividers_x": 1, "label": True}, out)
    assert r.returncode != 0 and "label recess" in r.stderr and not out.exists()


def test_label_and_dividers_render(tmp_path):
    # 2x1, label on the front between the fins (fins at +-13.57, recess 20 mm wide)
    out, r = render(tmp_path, grid_x=2, grid_y=1, height_units=4, dividers_x=2,
                    label=True, label_wall="front", label_width=20)
    s = settings(r)
    z_floor, z_top, z_fin = float(s["z_floor"]), float(s["z_top"]), float(s["divider_top"])
    z_mid = z_top - 5 - float(s["label_recess_height"]) / 2       # middle of the recess
    p = section_polygons(out, z_mid)
    assert len(p) == 1 and len(p[0].interiors) == 0
    p = p[0]
    assert not p.contains(Point(0, -20.75 + 0.3))                  # recess
    for x in (-13.57, 13.57):
        assert not p.contains(Point(x, -15.0)) and not p.contains(Point(x, 15.0))   # slits outside it
    for z in (z_floor + 0.2, (z_floor + z_fin) / 2, z_fin + 0.2):
        assert len(section_polygons(out, z)) == 1, z
    # label on a wall parallel to the fins
    out, _ = render(tmp_path, "l2.stl", height_units=4, dividers_x=2, label=True, label_wall="left")
    for z in (8, 15, 22, 27):
        assert len(section_polygons(out, z)) == 1, z


def test_scoop_functions():
    # fins out of the scoop's wall: slits too short only when the scoop is nearly as deep
    assert scad_eval('gvb_divider_scoop_short(1, 1, "x", 1.05, 2.1, "front", 7.5)') is False
    assert scad_eval('gvb_divider_scoop_short(1, 1, "x", 1.05, 10, "front", 13.8)') is True
    assert scad_eval('gvb_divider_scoop_short(1, 1, "x", 1.05, 10, "left", 13.8)') is False
    # scoop parallel to the fins: 1x1, 3 fins (outer at 9.85): fine at 7.5, clash at 9
    assert scad_eval('gvb_divider_scoop_clash(1, 1, "x", 3, 1.05, 0.15, "left", 7.5)') is False
    assert scad_eval('gvb_divider_scoop_clash(1, 1, "x", 3, 1.05, 0.15, "left", 9)') is True
    assert scad_eval('gvb_divider_scoop_clash(1, 1, "x", 3, 1.05, 0.15, "front", 9)') is False


def test_scoop_errors():
    e = errs(3, 0, extra='scoop_wall="right", d_scoop=9')
    assert len(e) == 1 and "runs into the scoop" in e[0]
    e = errs(1, 0, gap=10, extra='scoop_wall="back", d_scoop=13.8')
    assert len(e) == 1 and "too short" in e[0]
    assert errs(2, 0, extra='scoop_wall="front", d_scoop=7.5') == []


def test_scoop_error_render_fails(tmp_path):
    out = tmp_path / "bad.stl"
    r = scad_run({"dividers_x": 3, "scoop": True, "scoop_wall": "left", "scoop_depth": 9}, out)
    assert r.returncode != 0 and "runs into the scoop" in r.stderr and not out.exists()


@pytest.mark.parametrize("wall", ["front", "back"])
def test_scoop_on_fin_wall_one_outline_slits_from_scooped_face(tmp_path, wall):
    """Fins out of the scooped wall start at the scooped face: one outline, slits intact."""
    common = dict(grid_x=1, grid_y=1, height_units=4, scoop=True, scoop_wall=wall)
    out, r = render(tmp_path, "d.stl", dividers_x=2, **common)
    ref, _ = render(tmp_path, "ref.stl", **common)
    s = settings(r)
    z_floor, z_fin, layer = float(s["z_floor"]), float(s["divider_top"]), float(s["layer_height"])
    d, ds = float(s["divider_depth"]), float(s["scoop_depth"])
    sign = -1 if wall == "front" else 1
    z = z_floor + layer / 2
    while z < z_fin:
        polys = section_polygons(out, z)
        assert len(polys) == 1 and len(polys[0].interiors) == 0, z
        inset = scad_eval(f"gvb_scoop_inset({ds}, {z - z_floor})")
        base = section_polygons(ref, z)[0]
        # two fins; each has a full slit from the plain wall and one from the scooped face
        expect = base.length + 2 * 2 * d + 2 * 2 * (d - inset)
        assert polys[0].length == pytest.approx(expect, abs=0.15), z
        p = polys[0]
        for x in (-6.57, 6.57):
            tip = 20.75 - d                                   # slit tip, from the centre
            assert not p.contains(Point(x, sign * (tip + 0.3)))          # slit, scooped side
            assert not p.contains(Point(x, -sign * (tip + 0.3)))         # slit, plain side
            assert p.contains(Point(x, 0))                               # the gap
        z += 3 * layer


def test_scoop_parallel_to_fins_renders(tmp_path):
    out, r = render(tmp_path, height_units=4, dividers_x=2, scoop=True, scoop_wall="left")
    s = settings(r)
    z_floor, z_fin = float(s["z_floor"]), float(s["divider_top"])
    for z in (z_floor + 0.2, z_floor + 3, z_floor + 8, z_fin - 0.2):
        polys = section_polygons(out, z)
        assert len(polys) == 1 and len(polys[0].interiors) == 0, z


def test_scoop_as_printed_keeps_fins(tmp_path):
    args = ('1, 1, 4, 0.8, 0, 0, 0, 2, false, "printed", false, "short", '
            'scoop=true, scoop_wall="front", dividers_x=1')
    out = tmp_path / "p.stl"
    r = scad_run({}, out, top=f"gvb_as_printed({args});")
    assert r.returncode == 0, r.stderr
    polys = section_polygons(out, 9.0)            # in the scoop
    assert len(polys) == 1 and len(polys[0].interiors) == 1
    p = polys[0]
    assert p.contains(Point(SLIT / 2 + W / 2, -10)) and p.contains(Point(SLIT / 2 + W / 2, 10))


def test_magnets_and_dividers_render(tmp_path):
    out, r = render(tmp_path, grid_x=2, grid_y=1, height_units=4, dividers_x=2, magnet_holes=True)
    s = settings(r)
    assert s["magnet_holes"] == "8" and s["divider_count"] == "2"
    assert trimesh.load(out).is_watertight
    for z in (float(s["z_floor"]) + 0.2, 15, float(s["divider_top"]) + 0.2):
        assert len(section_polygons(out, z)) == 1, z


# --- with the strength options (#9): ribs, beads, top hoop ---

def intersect_volume(tmp_path, a, b):
    out = tmp_path / "x.stl"
    r = scad_run({}, out, top=f"intersection() {{ {a} {b} }}")
    assert "ERROR" not in r.stderr, r.stderr
    if not out.exists() or out.stat().st_size == 0:
        return 0.0
    m = trimesh.load(out, force="mesh")
    return 0.0 if m.is_empty else abs(m.volume)


def test_rib_spots_skip_fins():
    avoid = scad_eval("gvb_divider_rib_avoid(2, 0, 0, 2, 1, 1.05, 2)")
    assert avoid[0] == "x" and avoid[1] == pytest.approx([-13.57, 13.57], abs=0.01)
    assert avoid[2] == pytest.approx(2 + 0.075 + 2.1)
    avoid_s = "gvb_divider_rib_avoid(2, 0, 0, 2, 1, 1.05, 2)"
    all_ = scad_eval('gvb_rib_spots_on(2, 1, "front", 10, 2)')
    kept = scad_eval(f'gvb_rib_spots_on(2, 1, "front", 10, 2, {avoid_s})')
    assert len(kept) < len(all_)
    assert all(min(abs(y - p) for p in avoid[1]) >= avoid[2] for y in kept)
    # walls parallel to the fins keep all their ribs
    assert scad_eval(f'gvb_rib_spots_on(2, 1, "left", 10, 2, {avoid_s})') == \
        scad_eval('gvb_rib_spots_on(2, 1, "left", 10, 2)')
    assert scad_eval('gvb_divider_rib_avoid(0, 0, 0, 2, 1, 1.05, 2)') == ["", [], 0]


def test_ribs_and_dividers(tmp_path):
    _, r0 = render(tmp_path, "r0.stl", grid_x=2, grid_y=1, height_units=4, wall_ribs=True)
    out, r = render(tmp_path, grid_x=2, grid_y=1, height_units=4, wall_ribs=True, dividers_x=2)
    s = settings(r)
    assert int(s["ribs"]) == 16 and int(settings(r0)["ribs"]) == 20     # 2 ribs per fin wall left out
    z_floor, z_fin = float(s["z_floor"]), float(s["divider_top"])
    for z in (z_floor + 0.2, z_floor + 4, 15, z_fin - 0.2, z_fin + 0.2):
        polys = section_polygons(out, z)
        assert len(polys) == 1 and len(polys[0].interiors) == 0, z
    p = section_polygons(out, 15)[0]
    for x in (-13.57, 13.57):
        assert not p.contains(Point(x, 15.0)) and not p.contains(Point(x, -15.0))   # slits
        assert p.contains(Point(x + 0.4, -20.75 + 0.3))                           # no rib at the fin root


def test_beads_and_dividers(tmp_path):
    out, r = render(tmp_path, grid_x=1, grid_y=1, height_units=6, wall_beads=2, dividers_y=1)
    s = settings(r)
    tops = [float(t) for t in s["bead_tops"].split(",")]
    z_floor, z_fin = float(s["z_floor"]), float(s["divider_top"])
    for z in [z_floor + 0.2] + [t - 2 for t in tops] + [t - 0.5 for t in tops] + [z_fin + 0.2]:
        polys = section_polygons(out, z)
        assert len(polys) == 1 and len(polys[0].interiors) == 0, z
        if z < z_fin:
            assert not polys[0].contains(Point(15, 0)) and not polys[0].contains(Point(-15, 0)), z


def test_hoop_and_dividers(tmp_path):
    out, r = render(tmp_path, height_units=6, wall_beads=1, top_hoop=True, dividers_x=2)
    s = settings(r)
    assert float(s["divider_top"]) <= float(s["hoop_bottom"]) + 1e-6
    assert float(s["divider_top"]) == pytest.approx(34.4)
    p = section_polygons(out, float(s["hoop_bottom"]) + 1)[0]          # hoop zone: no slits
    assert p.contains(Point(-6.57, 20.3)) and p.contains(Point(6.57, -20.3))
    args = ('1, 1, 6, 0.8, 0, 0, 0, 2, false, "printed", wall_beads=1, top_hoop=true, dividers_x=2')
    assert intersect_volume(tmp_path, f"gvb_as_printed({args});", f"gvb_hoop({args}, in_place=true);") < 0.05
    # the hoop part renders the same with dividers set
    h = tmp_path / "h.stl"
    r = scad_run({"part": "hoop", "top_hoop": True, "wall_beads": 1, "height_units": 6, "dividers_x": 2}, h)
    assert r.returncode == 0 and settings(r)["part"] == "hoop" and trimesh.load(h).is_watertight
