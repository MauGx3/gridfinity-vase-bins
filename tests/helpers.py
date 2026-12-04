"""Helpers that drive the OpenSCAD CLI for the test suite."""
import json
import re
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCAD = ROOT / "gridfinity_vase_bin.scad"
OPENSCAD = "openscad"


def _define_value(value):
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, str):
        return json.dumps(value)
    return repr(value)


def scad_run(defines, out=None, top=None, timeout=600):
    """Run OpenSCAD on SCAD (or on a temp file that `use`s SCAD and contains `top`).

    `out` None means an echo-only run. Never raises on OpenSCAD failure.
    """
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        src = SCAD
        if top is not None:
            src = tmp / "top.scad"
            src.write_text(f"use <{SCAD}>\n{top}\n")
        target = Path(out) if out is not None else tmp / "run.echo"
        cmd = [OPENSCAD, "-o", str(target)]
        for name, value in (defines or {}).items():
            cmd += ["-D", f"{name}={_define_value(value)}"]
        cmd.append(str(src))
        result = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        if target.suffix == ".echo" and target.exists():
            # OpenSCAD writes echoes to the .echo file as well as stderr; keep both.
            result.stderr += "\n" + target.read_text()
        return result


def echoes(result):
    """The ECHO: lines of a run, without duplicates, in order."""
    seen, lines = set(), []
    for line in result.stderr.splitlines():
        if line.startswith("ECHO:") and line not in seen:
            seen.add(line)
            lines.append(line)
    return lines


def settings(result):
    """GVB_SETTING key=value pairs echoed by a run, as a dict of strings."""
    out = {}
    for line in echoes(result):
        if "GVB_SETTING " in line:
            key, _, value = line.split("GVB_SETTING ", 1)[1].rstrip('"').partition("=")
            out[key] = value
    return out


def scad_setting_from(result, key):
    return settings(result)[key]


def scad_setting(defines, key):
    return scad_setting_from(scad_run(defines, None), key)


def section_polygons(stl, z):
    """Shapely polygons (with holes) of the mesh cut by the plane at height z."""
    import trimesh

    mesh = trimesh.load(stl, force="mesh")
    section = mesh.section(plane_origin=[0, 0, z], plane_normal=[0, 0, 1])
    if section is None:
        return []
    import numpy as np
    to_xy = np.eye(4)
    to_xy[2, 3] = -z   # keep the world X/Y frame
    planar, _ = section.to_2D(to_2D=to_xy)
    return list(planar.polygons_full)


def scad_eval(expr):
    """Evaluate an OpenSCAD expression with the main file's functions in scope."""
    result = scad_run({}, None, top=f"echo(GVB_RESULT={expr});")
    for line in echoes(result):
        m = re.match(r"ECHO: GVB_RESULT = (.*)$", line)
        if m:
            return json.loads(m.group(1))
    raise AssertionError(f"no GVB_RESULT for {expr!r}:\n{result.stderr}")
