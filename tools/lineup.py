"""Export the live Cast poses for art/cast/neighbors.py using the Luau CLI."""
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parents[1]
art = root / "art/cast"
client = root / "src/client"


def export():
    cast = (client / "Cast.luau").read_text(encoding="utf8")
    binding = "local Art = require(script.Parent.CastArt)"
    if binding not in cast or not cast.rstrip().endswith("return Cast"):
        raise ValueError("Update the Cast bindings in the lineup exporter")
    source = "\n".join([
        (art / "mock.luau").read_text(encoding="utf8"),
        "local Art = (function()",
        (client / "CastArt.luau").read_text(encoding="utf8"),
        "end)()",
        cast.replace(binding, "").rstrip().removesuffix("return Cast"),
        (art / "ensemble.luau").read_text(encoding="utf8"),
    ])
    script = art / "collection.luau"
    script.write_text(source, encoding="utf8")
    poses = subprocess.check_output(["luau", script], cwd=root)
    if poses.count(b"SCENE") != 13:
        raise ValueError("Expected ten people and three companions")
    (art / "team.txt").write_bytes(poses)


if __name__ == "__main__":
    export()
