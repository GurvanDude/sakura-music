"""Renomme les captures exportées par xcresulttool avec leur nom lisible."""
import json
import shutil
import sys
from pathlib import Path


def main(source: Path, target: Path) -> None:
    target.mkdir(parents=True, exist_ok=True)
    manifest = json.loads((source / "manifest.json").read_text(encoding="utf-8"))
    for test in manifest:
        for item in test["attachments"]:
            exported = source / item["exportedFileName"]
            # Xcode suggère « 01-accueil_0_<UUID>.png » : on garde le début.
            name = item["suggestedHumanReadableName"].split("_")[0]
            if exported.suffix == ".png":
                shutil.copy(exported, target / f"{Path(name).stem}.png")
                print(name)


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
