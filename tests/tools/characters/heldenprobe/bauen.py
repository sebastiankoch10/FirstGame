"""Reproduce the standalone 3D study, with no writes to the GameMaker project."""
import argparse
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "assets"))
from art_paths import HERO_STUDY_3D

if __name__ == "__main__":
    cli = argparse.ArgumentParser()
    cli.add_argument("action", choices=["check", "export", "film"])
    args = cli.parse_args()
    tool = "aufnahme.cjs" if args.action == "film" else "modelle.cjs"
    subprocess.run(["node", str(HERE / tool), args.action], cwd=HERO_STUDY_3D, check=True)
