"""Compile the game with Rojo and frame the editable home set for Studio."""
from __future__ import annotations

import argparse
import json
import math
from pathlib import Path
import shutil
import subprocess
import tempfile
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]


def unit(vec):
    n = math.hypot(*vec)
    return [v / n for v in vec]


def cross(a, b):
    return [a[i-2]*b[i-1] - a[i-1]*b[i-2] for i in range(3)]


def camera_pose(props, name, at, aim):
    cf = ET.SubElement(props, "CoordinateFrame", name=name)
    back = unit([v-w for v, w in zip(at, aim)])
    right = unit(cross([0, 1, 0], back))
    up = cross(back, right)
    for i, axis in enumerate("XYZ"):
        ET.SubElement(cf, axis).text = str(at[i])
        for j, vec in enumerate([right, up, back]):
            ET.SubElement(cf, f"R{i}{j}").text = str(round(vec[i], 8))


def preview(root):
    world = root.find("Item[@class='Workspace']")
    art = root.find("Item[@class='ReplicatedStorage']/Item/Properties/string[.='BayArt']/../..")
    folder = ET.SubElement(world, "Item", {"class": "Folder", "referent": "BayPreview"})
    ET.SubElement(ET.SubElement(folder, "Properties"), "string", name="Name").text = "BayPreview"
    for item in art.findall("Item"):
        name = item.findtext("Properties/string[@name='Name']")
        if name in ("Home", "Harbor"):
            art.remove(item)
            folder.append(item)
    cam = json.loads((ROOT / "art/bay/camera.json").read_text(encoding="utf8"))
    camera = ET.SubElement(world, "Item", {"class": "Camera", "referent": "PicoCamera"})
    props = ET.SubElement(camera, "Properties")
    ET.SubElement(props, "string", name="Name").text = "Camera"
    ET.SubElement(props, "float", name="FieldOfView").text = str(cam["fov"])
    camera_pose(props, "CFrame", cam["eye"], cam["focus"])
    camera_pose(props, "Focus", cam["focus"], [0, 0, -200])
    ET.SubElement(world.find("Properties"), "Ref", name="CurrentCamera").text = "PicoCamera"


def build(output, rojo):
    output.parent.mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory() as d:
        temp = Path(d) / "game.rbxlx"
        subprocess.run([rojo, "build", "default.project.json", "-o", str(temp)], cwd=ROOT, check=True)
        tree = ET.parse(temp)
        root = tree.getroot()
        preview(root)
        tree.write(temp, encoding="utf-8", xml_declaration=False)
        ET.parse(temp)
        shutil.copyfile(temp, output)
        print(f"{output.name}  {sum(1 for _ in root.iter('Item'))} instances, {output.stat().st_size:,} bytes")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--rojo", default="rojo")
    parser.add_argument("-o", "--output", type=Path, default=ROOT / "PicoBayRepairs.rbxlx")
    opts = parser.parse_args()
    build(opts.output, opts.rojo)
