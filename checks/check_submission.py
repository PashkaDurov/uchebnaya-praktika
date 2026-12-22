"""Проверка комплекта материалов одного дня."""
import argparse
import re
from pathlib import Path


def check(folder):
    required = ["README.md", "texts.md", "screenshots/README.md",
                "code/project.godot", "code/Player.cs", "code/player.tscn",
                "code/DodgeTheCreeps.csproj"]
    if folder.name in ("lesson_03", "lesson_04"):
        required = required[:4] + ["code/Game.gd", "code/Game.tscn"]
    if folder.name == "lesson_05":
        required = required[:3] + [
            "code/settings.gradle.kts", "code/gradlew.bat",
            "code/core/src/main/kotlin/ru/practice/coinquest/CoinQuest.kt",
            "code/lwjgl3/src/main/kotlin/ru/practice/coinquest/lwjgl3/Lwjgl3Launcher.kt",
            "code/assets/images/game.atlas", "code/assets/ui/uiskin.json",
        ]
    errors = [name for name in required if not (folder / name).is_file()]
    for doc in folder.rglob("*.md"):
        for target in re.findall(r"\]\(([^)]+)\)", doc.read_text(encoding="utf-8")):
            if "://" not in target and not (doc.parent / target).exists():
                errors.append(f"{doc.name} → {target}")
    shots = sorted((folder / "screenshots").glob("*.png"))
    if not shots:
        errors.append("Нет снимков")
    for number, shot in enumerate(shots, 1):
        if shot.name != f"{number:02}.png" or not shot.read_bytes().startswith(b"\x89PNG\r\n\x1a\n"):
            errors.append(shot.name)
    return errors


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--lesson", required=True)
    problems = check(Path("lesson_" + parser.parse_args().lesson))
    if problems:
        raise SystemExit("\n".join(problems))


