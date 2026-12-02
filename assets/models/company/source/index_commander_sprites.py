#!/usr/bin/env python3
"""Pack commander art into small atlases without scaling the rendered pixels."""
import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[4]
ATLAS_WIDTH = 384
DIRECTIONS = ("south", "west", "east", "north")
CELLS_PER_ROW = 8
FRAMES = {
    "idle": (0, 1), "move": (2, 3), "act": (4, 5, 0),
    "hurt": (6,), "defeated": (7,),
}
TIMINGS = {
    "idle": (360, 360), "move": (145, 145), "act": (135, 125, 110),
    "hurt": (220,), "defeated": (330,),
}
ACTION_TIMES = {
    "Arcanist": (215, 90, 140), "Corsair": (145, 115, 145),
    "Knight": (160, 125, 145), "Ranger": (200, 110, 130),
    "Rider": (110, 115, 150),
}


def animation_clips(job):
    clips = {}
    for state, frames in FRAMES.items():
        timing = TIMINGS[state]
        if state == "move" and job == "Rider":
            timing = (110, 120)
        if state == "act":
            timing = ACTION_TIMES.get(job, timing)
        clips[state] = {
            direction: {
                "frames": [row * CELLS_PER_ROW + column for column in frames],
                "duration_ms": timing,
                "loop": state in ("idle", "move"),
                "cues": [{"frame_index": 1, "name": "contact"}] if state == "act" else [],
            }
            for row, direction in enumerate(DIRECTIONS)
        }
    return clips


def pack_image(source, frames):
    cell = source.width // CELLS_PER_ROW
    if source.size != (cell * CELLS_PER_ROW, cell * len(DIRECTIONS)):
        raise ValueError("Unexpected render sheet size")
    if len(frames) != CELLS_PER_ROW * len(DIRECTIONS):
        raise ValueError("A commander needs 32 frames")

    indexed = []
    for index, frame in enumerate(frames):
        left, top, width, height = map(int, frame["rect"])
        row, column = divmod(index, CELLS_PER_ROW)
        cell_origin = (column * cell, row * cell)
        region = source.crop((left, top, left + width, top + height))
        alpha = region.getchannel("A").point(lambda value: 255 if value >= 100 else 0)
        visible = alpha.getbbox()
        if visible is None or visible[0] < 1 or visible[1] < 1 or visible[2] >= width or visible[3] >= height:
            raise ValueError(f"Frame {index} has clipped pixels or no visible figure")
        if not (0 <= left - cell_origin[0] <= cell - width and
                0 <= top - cell_origin[1] <= cell - height):
            raise ValueError(f"Frame {index} crosses its source cell")
        indexed.append((index, region))

    placements = []
    x, y, shelf_height, used_width = 1, 1, 0, 1
    for index, region in sorted(indexed, key=lambda entry: -entry[1].height):
        if x + region.width >= ATLAS_WIDTH:
            x = 1
            y += shelf_height + 1
            shelf_height = 0
        placements.append((index, region, x, y))
        x += region.width + 1
        used_width = max(used_width, x)
        shelf_height = max(shelf_height, region.height)

    atlas = Image.new("RGBA", (used_width, y + shelf_height + 1))
    for index, region, x, y in placements:
        atlas.paste(region, (x, y))
        frames[index]["rect"] = [x, y, region.width, region.height]
    return atlas


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("renders", type=Path, help="Directory containing one PNG and frame JSON for each commander")
    parser.add_argument("--only", nargs="+", help="Replace the listed identities in the existing catalog")
    args = parser.parse_args()
    game_directory = ROOT / "assets/sprites/commanders"
    game_directory.mkdir(parents=True, exist_ok=True)
    sheets = []
    for catalog in ("commanders", "charter_commanders", "storybook_commanders"):
        profiles = json.loads((ROOT / "data" / f"{catalog}.json").read_text())
        for profile in profiles.values():
            identity = profile["id"]
            if args.only and identity not in args.only:
                continue
            data = json.loads((args.renders / f"{identity}.json").read_text())
            if data["job"] != profile["job"]:
                raise ValueError(f"Wrong class for {identity}")
            with Image.open(args.renders / f"{identity}.png") as source:
                atlas = pack_image(source.convert("RGBA"), data["frames"])
            sheets.append((identity, data, atlas))

    selected = {identity for identity, _, _ in sheets}
    if args.only and selected != set(args.only):
        raise ValueError("Unknown commander: " + ", ".join(sorted(set(args.only) - selected)))
    index_file = ROOT / "commander_visuals.json"
    output = json.loads(index_file.read_text()) if args.only else {"schema_version": 1, "assets": [], "sources": {}}
    output["assets"] = [entry for entry in output["assets"] if entry["id"].removeprefix("commander.") not in selected]
    for identity, data, atlas in sheets:
        texture_path = game_directory / f"{identity}.png"
        atlas.save(texture_path, optimize=True)
        texture = texture_path.relative_to(ROOT).as_posix()
        output["sources"][texture] = hashlib.sha256(texture_path.read_bytes()).hexdigest()
        output["assets"].append({
            "id": f"commander.{identity}", "kind": "map_unit", "texture": texture,
            "source_pixel_scale": .59 if data["job"] == "Rider" else .60,
            "logical_frame_px": [64, 64], "frames": data["frames"],
            "clips": animation_clips(data["job"]),
        })
    index_file.write_text(json.dumps(output, indent=2) + "\n")
    print(f"Packed {len(sheets)} commander atlases")


if __name__ == "__main__":
    main()
