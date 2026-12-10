#!/usr/bin/env python3
"""Regenerate the 3MF print projects (and optionally the STLs) for the
19-inch split rack mount.

Requires `openscad` and `prusa-slicer` on PATH. Usage:

    python3 make_print_files.py          # rebuild all 3MF projects
    python3 make_print_files.py --stl    # also rewrite the model-orientation STLs

Face-down projects put both halves on one 256 x 256 mm plate, front face down,
with automatic supports. Flat-bottom projects hold one half each, standing on
its floor, with automatic supports off and support enforcers in the upper half
of the fan openings (the only overhangs that need support in that
orientation). Print settings are stored as per-object overrides, so they apply
on top of whatever printer and filament profile is selected.

PrusaSlicer's command-line auto-arrange crashes (2.9.x), so parts are placed
here and exported with --dont-arrange.
"""

import argparse
import os
import re
import shutil
import subprocess
import tempfile
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(HERE, "dgx_spark_rack_mount_19.scad")
BASE = "dgx_spark_rack_mount_19"

HALF_WIDTH = 241.3
PANEL_HEIGHT = 88.0
BED = 256.0
PLATE_GAP = 10.0

AUTO_SUPPORT = [("support_material", "1"), ("support_material_auto", "1"),
                ("perimeters", "3"), ("fill_density", "30%")]
ENFORCED_SUPPORT = [("support_material", "1"), ("support_material_auto", "0"),
                    ("perimeters", "3"), ("fill_density", "30%")]

# Committed STLs (model orientation, face_down teardrops).
STL_PARTS = ["left_half", "right_half", "left_blank_half", "right_blank_half"]

# (output 3MF, orientation, [(part, object name), ...])
PROJECTS = [
    (f"{BASE}.3mf", "face_down",
     [("left_half", "19in left half"), ("right_half", "19in right half")]),
    (f"{BASE}_single.3mf", "face_down",
     [("left_half", "19in left half"),
      ("right_blank_half", "19in right blank half")]),
    (f"{BASE}_flat_left_half.3mf", "flat_bottom",
     [("left_half", "19in left half flat")]),
    (f"{BASE}_flat_right_half.3mf", "flat_bottom",
     [("right_half", "19in right half flat")]),
    (f"{BASE}_flat_right_blank_half.3mf", "flat_bottom",
     [("right_blank_half", "19in right blank half flat")]),
]


def run(cmd, **kw):
    result = subprocess.run(cmd, capture_output=True, text=True, **kw)
    if result.returncode != 0:
        raise SystemExit(f"{' '.join(cmd)} failed ({result.returncode}):\n"
                         f"{result.stdout}\n{result.stderr}")
    return result


def openscad(out, part, orientation="face_down"):
    run(["openscad", "-o", out, "-D", f'part="{part}"',
         "-D", f'print_orientation="{orientation}"', SCAD])


def read_stl(path):
    """Triangles from an ASCII STL as lists of three (x, y, z) tuples."""
    verts = [tuple(map(float, m.groups())) for m in re.finditer(
        r"vertex\s+(\S+)\s+(\S+)\s+(\S+)", open(path).read())]
    return [verts[i:i + 3] for i in range(0, len(verts), 3)]


def write_stl(path, tris, name="part"):
    with open(path, "w") as f:
        f.write(f"solid {name}\n")
        for tri in tris:
            f.write(" facet normal 0 0 0\n  outer loop\n")
            for v in tri:
                f.write(f"   vertex {v[0]:.6f} {v[1]:.6f} {v[2]:.6f}\n")
            f.write("  endloop\n endfacet\n")
        f.write(f"endsolid {name}\n")


def model_depth(tris):
    return max(v[1] for t in tris for v in t)


def place(tris, orientation, slot, right, depth):
    """Move a part from model coordinates to its spot on the bed. `depth` is
    the part's front-to-rear depth (used to center flat-bottom parts), so an
    enforcer is placed with the same offset as its part."""
    dx = -HALF_WIDTH if right else 0.0
    if orientation == "face_down":
        # Rotate +90 deg about X: model +Y (rear) becomes print +Z.
        y0 = (BED - 2 * PANEL_HEIGHT - PLATE_GAP) / 2
        ox = (BED - HALF_WIDTH) / 2 + dx
        oy = y0 + PANEL_HEIGHT + slot * (PANEL_HEIGHT + PLATE_GAP)
        fn = lambda x, y, z: (x + ox, -z + oy, y)
    else:
        ox = (BED - HALF_WIDTH) / 2 + dx
        oy = (BED - depth) / 2
        fn = lambda x, y, z: (x + ox, y + oy, z)
    return [[fn(*v) for v in t] for t in tris]


def add_enforcer(model_xml, tris):
    """Append an enforcer mesh to object 1; return (xml, first, last) ids."""
    n_verts = len(re.findall(r"<vertex ", model_xml))
    n_tris = len(re.findall(r"<triangle ", model_xml))
    index, verts, faces = {}, [], []
    for t in tris:
        ids = []
        for v in t:
            key = tuple(round(c, 5) for c in v)
            if key not in index:
                index[key] = n_verts + len(verts)
                verts.append(key)
            ids.append(index[key])
        faces.append(ids)
    vxml = "".join(f'<vertex x="{x}" y="{y}" z="{z}"/>' for x, y, z in verts)
    txml = "".join(f'<triangle v1="{a}" v2="{b}" v3="{c}"/>'
                   for a, b, c in faces)
    assert model_xml.count("</vertices>") == 1
    model_xml = model_xml.replace("</vertices>", vxml + "</vertices>")
    model_xml = model_xml.replace("</triangles>", txml + "</triangles>")
    return model_xml, n_tris, n_tris + len(faces) - 1


def patch_3mf(path, overrides, enforcer=None):
    tmp = path + ".tmp"
    with zipfile.ZipFile(path) as zin, \
            zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as zout:
        model = zin.read("3D/3dmodel.model").decode()
        config = zin.read("Metadata/Slic3r_PE_model.config").decode()
        config = config.replace('.stl"/>', '"/>')
        extra = "".join(f'\n  <metadata type="object" key="{k}" value="{v}"/>'
                        for k, v in overrides)
        config = re.sub(
            r'(<metadata type="object" key="name" value="[^"]+"/>)',
            lambda m: m.group(1) + extra, config)
        if enforcer:
            model, first, last = add_enforcer(model, enforcer)
            volume = (
                f'  <volume firstid="{first}" lastid="{last}">\n'
                '   <metadata type="volume" key="name" '
                'value="fan opening support enforcer"/>\n'
                '   <metadata type="volume" key="volume_type" '
                'value="SupportEnforcer"/>\n'
                '   <metadata type="volume" key="matrix" '
                'value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>\n'
                '  </volume>\n')
            config = config.replace(" </object>", volume + " </object>", 1)
        for info in zin.infolist():
            data = zin.read(info.filename)
            if info.filename == "3D/3dmodel.model":
                data = model.encode()
            elif info.filename == "Metadata/Slic3r_PE_model.config":
                data = config.encode()
            zout.writestr(info, data)
    os.replace(tmp, path)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--stl", action="store_true",
                    help="also rewrite the model-orientation STL files")
    args = ap.parse_args()

    if args.stl:
        for part in STL_PARTS:
            out = os.path.join(HERE, f"{BASE}_{part}.stl")
            print("STL", os.path.basename(out))
            openscad(out, part)

    with tempfile.TemporaryDirectory() as work:
        for out_name, orientation, parts in PROJECTS:
            files, enforcer = [], None
            for slot, (part, obj_name) in enumerate(parts):
                raw = os.path.join(work, f"{part}_{orientation}.stl")
                if not os.path.exists(raw):
                    openscad(raw, part, orientation)
                right = part.startswith("right")
                tris = read_stl(raw)
                depth = model_depth(tris)
                placed = place(tris, orientation, slot, right, depth)
                path = os.path.join(work, f"{obj_name}.stl")
                write_stl(path, placed, obj_name)
                files.append(os.path.basename(path))
                if orientation == "flat_bottom" and "blank" not in part:
                    side = "right" if right else "left"
                    enf = os.path.join(work, f"{side}_enforcer.stl")
                    if not os.path.exists(enf):
                        openscad(enf, f"{side}_fan_support_enforcer")
                    enforcer = place(read_stl(enf), orientation, slot, right,
                                     depth)
            out = os.path.join(HERE, out_name)
            print("3MF", out_name)
            run(["prusa-slicer", "--merge", "--dont-arrange", "--export-3mf",
                 "-o", out] + files, cwd=work)
            patch_3mf(out,
                      ENFORCED_SUPPORT if orientation == "flat_bottom"
                      else AUTO_SUPPORT,
                      enforcer)


if __name__ == "__main__":
    main()
