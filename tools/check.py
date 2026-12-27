"""Run the offline checks for the place in the working tree."""
from __future__ import annotations

import argparse
from pathlib import Path
import subprocess
from xml.etree import ElementTree as ET

from build import ROOT, verify


def check(binary_dir=None):
    files = sorted((ROOT / "src").rglob("*.luau"))
    tools = sorted((ROOT / "tools").glob("*.luau"))
    tests = sorted((ROOT / "tests").glob("*.spec.luau"))
    if not files or not tests:
        raise ValueError("Missing game code or tests")
    for tool, args in [
        ("luau-compile", ["--null", *files, *tests, *tools]),
        ("luau-analyze", [*files, *tests, *tools]),
        ("luau", tests),
    ]:
        executable = binary_dir / tool if binary_dir else tool
        subprocess.run([executable, *args], cwd=ROOT, check=True)
    verify(ET.parse(ROOT / "PicoBayRepairs.rbxlx").getroot())
    print(f"PASS  All {len(files)} packaged scripts match the source and all workshop models are present")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--bin", type=Path, help="directory containing the Luau executables")
    check(parser.parse_args().bin)
