import pytest
import trimesh
from shapely.geometry import Polygon

from helpers import scad_eval, scad_run, section_polygons


def render_base(tmp_path, gx, gy, w=1.05, lines=2, solid=False, style="printed"):
    out = tmp_path / "base.stl"
    r = scad_run({}, out, top=f'gvb_base("{style}", {gx}, {gy}, {w}, {lines}, 0.3, 0.3, {str(solid).lower()});')
    assert r.returncode == 0, r.stderr
    return out


@pytest.mark.parametrize("gx,gy", [(1, 1), (2, 1), (3, 2)])
def test_islands_below_join_single_above(tmp_path, gx, gy):
    stl = render_base(tmp_path, gx, gy)
    assert trimesh.load(stl).is_watertight
    assert len(section_polygons(stl, 4.79)) == gx * gy   # z_join = 4.8
    assert len(section_polygons(stl, 7.19)) == 1          # below z_floor = 7.2


def test_base_extents(tmp_path):
    m = trimesh.load(render_base(tmp_path, 3, 2))
    assert m.extents == pytest.approx([125.5, 83.5, 7.2], abs=0.01)


def test_foot_profile(tmp_path):
    stl = render_base(tmp_path, 1, 1)
    for z, side in [(0.05, 35.7), (1.5, 37.2), (4.5, 41.0)]:
        b = section_polygons(stl, z)[0].bounds
        assert b[2] - b[0] == pytest.approx(side, abs=0.05)


def test_cavity_present_and_floor(tmp_path):
    stl = render_base(tmp_path, 1, 1)
    assert len(section_polygons(stl, 2.0)[0].interiors) == 1          # hollow foot
    assert len(section_polygons(stl, 0.15)[0].interiors) == 0         # solid first layer
    assert len(section_polygons(stl, 6.75)[0].interiors) == 0         # ceiling >= 2 layers


def test_ceiling_is_three_layers(tmp_path):
    # The first bridged layer over the ~25 mm cavity sags, so a 2-layer ceiling
    # leaves about 1 usable layer of bin floor. 3 layers: z_floor 7.2, layer 0.3.
    stl = render_base(tmp_path, 1, 1)
    assert len(section_polygons(stl, 7.2 - 2.5 * 0.3)[0].interiors) == 0
    assert len(section_polygons(stl, 7.2 - 3.5 * 0.3)[0].interiors) == 1


def test_cavity_wall_thickness(tmp_path):
    p = section_polygons(render_base(tmp_path, 1, 1), 2.0)[0]
    hole = Polygon(p.interiors[0])
    assert p.exterior.distance(hole.exterior) >= 2 * 1.05 - 0.01


def test_huge_foot_wall_falls_back_to_solid(tmp_path):       # Review Focus 4
    stl = render_base(tmp_path, 1, 1, w=1.3, lines=20)
    assert len(section_polygons(stl, 2.0)[0].interiors) == 0


def test_solid_feet_toggle(tmp_path):
    stl = render_base(tmp_path, 1, 1, solid=True)
    assert len(section_polygons(stl, 2.0)[0].interiors) == 0


def test_stub_base_is_a_block(tmp_path):
    m = trimesh.load(render_base(tmp_path, 2, 1, style="stub"))
    assert m.extents == pytest.approx([83.5, 41.5, 10.2], abs=0.01)


def test_base_functions():
    assert scad_eval('gvb_base_z_floor("printed", 0.3, 0.3)') == pytest.approx(7.2)
    assert scad_eval('gvb_base_z_floor("stub", 0.3, 0.3)') == pytest.approx(10.2)
    assert scad_eval('gvb_base_bottom_layers("printed", 0.3, 0.3)') == 24
    assert scad_eval('gvb_base_size_ok("printed", 8, 8)') is True
