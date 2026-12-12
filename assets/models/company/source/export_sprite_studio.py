#!/usr/bin/env python3
"""Export the commander sprite studio separately from the playable Web build."""

import argparse
import mmap
import os
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory


ROOT = Path(__file__).resolve().parents[4]
STUDIO = "res://assets/models/company/source/render_commander_sprites.tscn"


def stage_project(project: Path) -> None:
    for folder in ("assets", "data", "scripts", "visuals", "web"):
        shutil.copytree(ROOT / folder, project / folder)
    studio_path = Path(STUDIO.removeprefix("res://"))
    (project / studio_path.parent / ".gdignore").unlink(missing_ok=True)
    for file in (*ROOT.glob("*.json"), *ROOT.glob("*.tscn")):
        shutil.copy2(file, project / file.name)
    templates = ROOT / ".tools/templates"
    if templates.is_dir():
        (project / ".tools").mkdir()
        (project / ".tools/templates").symlink_to(templates, target_is_directory=True)
    settings = (ROOT / "project.godot").read_text()
    settings = settings.replace('run/main_scene="res://main.tscn"', f'run/main_scene="{STUDIO}"', 1)
    if f'run/main_scene="{STUDIO}"' not in settings:
        raise ValueError("The studio needs an explicit main scene")
    (project / "project.godot").write_text(settings)
    presets = (ROOT / "export_presets.cfg").read_text()
    (project / "export_presets.cfg").write_text(presets.replace("assets/models/company/source/*,", ""))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="Directory for the standalone studio")
    output = parser.parse_args().output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    engine = os.environ.get("GODOT_BIN", "godot")
    with TemporaryDirectory(prefix="sprite-studio-", dir=output.parent) as folder:
        project = Path(folder)
        stage_project(project)
        for label, args in [
            ("import", ["--editor", "--import"]),
            ("export", ["--export-release", "Web", str(output / "index.html")]),
        ]:
            log = output / f"studio-{label}.log"
            command = [engine, "--headless", "--path", str(project), "--log-file", str(log), *args]
            console_log = output / f"studio-{label}-output.log"
            with console_log.open("w") as console:
                result = subprocess.run(command, stdout=console, stderr=subprocess.STDOUT)
            if result.returncode:
                raise SystemExit(f"Godot could not {label} the studio. See {console_log}.")
    scene_entry = STUDIO.removeprefix("res://").encode() + b".remap"
    with (output / "index.pck").open("rb") as source, mmap.mmap(source.fileno(), 0, access=mmap.ACCESS_READ) as pack:
        if pack.find(scene_entry) < 0:
            raise ValueError(f"The Web pack is missing {STUDIO}. Inspect {output / 'studio-export.log'}.")
    print(output / "index.html")


if __name__ == "__main__":
    main()
