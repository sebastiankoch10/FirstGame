"""Disk hygiene for test artefacts; never touches project sources or the real game's save folder.

  python tests/tools/clean_test_artifacts.py            # prune (also run automatically by qa.py and record_scene.py)
  python tests/tools/clean_test_artifacts.py --dry-run  # only report
  python tests/tools/clean_test_artifacts.py --probes   # also remove one-off probe folders right away

Rules:
- %LOCALAPPDATA%/FirstGame-Tests/<folder>/<stamp>: the newest 2 runs of every suite folder stay. Which folders exist and
  how many runs the other tools keep comes from tests/tools/qa.py (SUITES[..]['dir'], TOOL_DIRS, KEEP_DIRS), so a new
  suite is known here as soon as qa.py knows it. One-off probe folders go when their newest run is older than 3 days, or
  at once with --probes; a run with a file written in the last 3 hours is never touched. The QA cache stays.
- Capture PNGs (*capture-*.png) left in the build save folders %LOCALAPPDATA%/FirstGame<Name>/ are deleted once they are
  older than BUSY_HOURS (a running recording keeps its pictures).
"""
from __future__ import annotations

import argparse
import fnmatch
import os
import re
import shutil
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from qa import KEEP_DIRS, SUITES, TOOL_DIRS  # noqa: E402  (the one list of test folders)

ROOT = Path(__file__).resolve().parents[2]
LOCAL = Path(os.environ.get('LOCALAPPDATA', str(Path.home())))
TESTS = LOCAL / 'FirstGame-Tests'
STAMP = re.compile(r'^(?:[A-Za-z0-9_.-]+-)?\d{8}-\d{6}$')  # career runs are named <label>-<stamp>
BUSY_HOURS = 3  # a run with a file written this recently may still be running: never touch it
KEEP_RUNS, PROBE_DAYS = 2, 3


def keep_count(name: str):
    """Runs to keep in a test folder, or None for a one-off probe folder."""
    if any(s.get('dir') == name for s in SUITES.values()):
        return KEEP_RUNS
    for pattern, keep in TOOL_DIRS.items():
        if fnmatch.fnmatch(name, pattern):
            return keep
    return None


def size(p: Path) -> int:
    if p.is_file():
        return p.stat().st_size
    return sum(f.stat().st_size for f in p.rglob('*') if f.is_file())


def remove(p: Path, dry: bool, out: list):
    out.append((p, size(p)))
    if not dry:
        shutil.rmtree(p, ignore_errors=True) if p.is_dir() else p.unlink(missing_ok=True)


def busy(run: Path) -> bool:
    """True when a file in the run was written in the last BUSY_HOURS (a simulation may still be running)."""
    limit = time.time() - BUSY_HOURS * 3600
    try:
        return any(f.stat().st_mtime > limit for f in run.rglob('*') if f.is_file())
    except OSError:
        return True


def clean(dry: bool = False, probes: bool = False, quiet: bool = False) -> int:
    gone: list = []
    if TESTS.is_dir():
        for d in TESTS.iterdir():
            if not d.is_dir() or d.name in KEEP_DIRS:
                continue
            runs = sorted((r for r in d.iterdir() if r.is_dir() and STAMP.match(r.name)), key=lambda r: r.name[-15:], reverse=True)
            keep = keep_count(d.name)
            newest_age = (time.time() - runs[0].stat().st_mtime) / 86400 if runs else 999
            if keep is None:
                if (probes or newest_age > PROBE_DAYS) and not busy(d):
                    remove(d, dry, gone)
                continue
            for r in runs[keep:]:
                if busy(r): continue
                remove(r, dry, gone)
            if not dry and not any(d.iterdir()):
                d.rmdir()
    for save in LOCAL.glob('FirstGame*'):
        if save.is_dir() and save != TESTS and save.name != 'FirstGame':
            limit = time.time() - BUSY_HOURS * 3600
            for c in save.rglob('*capture-*.png'):
                # a recording may still be writing (02.12.2026: a cleanup after a parallel suite took the first 1368
                # pictures of a running video): only pictures older than BUSY_HOURS go
                if c.stat().st_mtime > limit: continue
                remove(c, dry, gone)
    freed = sum(s for _, s in gone)
    if not quiet or gone:
        print(f"{'Wuerde entfernen' if dry else 'Entfernt'}: {len(gone)} Eintraege, {freed / 1e6:.0f} MB")
    return freed


if __name__ == '__main__':
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--dry-run', action='store_true')
    ap.add_argument('--probes', action='store_true')
    a = ap.parse_args()
    clean(a.dry_run, a.probes)
