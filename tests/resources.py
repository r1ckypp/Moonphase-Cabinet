"""Audit only the active campaign's dependencies, excluding Godot's extracted GLB textures."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1] / "game"
seen = set()

def visit(path):
    if path in seen:
        return
    assert path.is_file() and path.resolve().is_relative_to(root), path
    seen.add(path)
    if path.suffix in {".gd", ".gdshader", ".tscn", ".godot", ".tres"}:
        for ref in re.findall(r'res://([^"\n]+)', path.read_text(encoding="utf-8")):
            visit(root / ref)

visit(root / "project.godot")
assert root / "campaign" / "game.tscn" in seen, "Expected the campaign as the main entry"
for path in root.rglob("*"):
    if not path.is_file() or ".godot" in path.parts or path.suffix in {".import", ".uid"} or path.name.startswith("."):
        continue
    if re.fullmatch(r".+_Image_\d+\.png",path.name):
        assert path.with_name(path.name.rsplit("_Image_",1)[0]+".glb") in seen, path
    else:
        assert path in seen, path
print("PASS",len(seen),"resources including project configuration and icon")
