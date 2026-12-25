"""Godot version (K81): import, tests without a window, pictures and recordings.

    python tests/tools/godot/run.py import              take the project's files into Godot (after new assets)
    python tests/tools/godot/run.py test [only=NAME|long]  game logic without a window: PASS / FAIL lines
                                                        (only=behemoth: just godot/tests/behemoth_tests.gd)
    python tests/tools/godot/run.py shot NAME [--at N] [options]      one picture after N steps
    python tests/tools/godot/run.py record NAME [--steps N] [options] a film (mp4), every step one picture
    python tests/tools/godot/run.py frames NAME [--steps N] [--every K] [options]  small pictures of every K-th step
    python tests/tools/godot/run.py perf [--enemies 150[,300]] [options]   the load test: PASS when 60 pictures per second hold
                                                        (scenarios mage, samurai, mage_nofx: without own effects; LoadTest;
                                                        --only NAME,NAME: just these)
    python tests/tools/godot/run.py perf --boss twins[,dragon] [options]   40 seconds of a boss fight instead, played by the bot
    python tests/tools/godot/run.py perf --parts [--only PART,PART]        what each part of the picture costs in it (LoadParts)
    python tests/tools/godot/run.py previews [WORLD ...] the pictures of the worlds in the level choice of the title
                                                        (godot/assets/ui/lv_<world>.png, then run import)

Options are those of godot/scripts/main.gd, e.g. demo nofx seed=3 time=900 level=24 at=0,-6; with the option title
the picture shows the title instead (godot/scripts/title.gd: title_mode=slots|main|class|levels|talents, title_fill).
Pictures and films go to %LOCALAPPDATA%/FirstGame-Tests/godot, never into the project.

Pictures and films need a real window. By default it lies below all screens and takes no focus, so the PC stays
usable while they run (user 20.12.2026); --front shows it in full screen instead. Either way it opens on the screen of
the laptop, never on the external monitor (user 25.12.2026; screens.py): Godot shows a corner of it until the game has
loaded and moves it away.
"""
import os
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import screens  # noqa: E402

ROOT = Path(__file__).resolve().parents[3]
PROJECT = ROOT / "godot"
GODOT = Path(os.environ.get("GODOT_BIN", r"C:\Godot\Godot_v4.8-stable_win64_console.exe"))
OUT = Path(os.environ.get("LOCALAPPDATA", str(Path.home()))) / "FirstGame-Tests" / "godot"
# Only while a picture run starts: Godot reads this file beside project.godot, and the window then takes no focus.
# The game removes a left-over file itself when it is started normally (Ui.prepare_window, godot/scripts/ui/ui.gd).
OVERRIDE = PROJECT / "override.cfg"
FRONT = False


def godot(args, timeout=600, quiet=False):
    """Runs Godot on the project and returns (exit code, output)."""
    cmd = [str(GODOT), "--path", str(PROJECT)] + args
    p = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=timeout)
    out = (p.stdout or "") + (p.stderr or "")
    if not quiet:
        seen = set()
        for line in out.splitlines():
            if ("ERROR" in line or "WARNING" in line) and "OBJ: Ambient light" not in line and line not in seen:
                seen.add(line)
                print(line[:300])
    return p.returncode, out


def cmd_import():
    code, _ = godot(["--headless", "--import"], timeout=5400)   # cut off, it saves nothing and begins anew next time
    print("import:", "PASS" if code == 0 else f"FAIL (exit {code})")
    return code


def cmd_test(extra=()):
    # extra: options of the runner, e.g. only=behemoth (one file of tests) or long (the whole run)
    code, out = godot(["--headless", "-s", "res://tests/run_tests.gd", "--"] + list(extra), quiet=True)
    for line in out.splitlines():
        if line.startswith(("FAIL", "GODOT TESTS", "SCRIPT ERROR", "ERROR")):
            print(line[:300])
    if "GODOT TESTS" not in out:
        print("GODOT TESTS: BLOCKED (the run did not finish)")
        return 2
    return code


def split(argv, defaults):
    """Separates --name value pairs of this tool from the options passed on to the game."""
    vals = dict(defaults)
    rest = []
    i = 0
    while i < len(argv):
        a = argv[i]
        if a.startswith("--") and a[2:] in vals:
            vals[a[2:]] = argv[i + 1]
            i += 2
        else:
            rest.append(a)
            i += 1
    return vals, rest


def window_run(args, timeout=600):
    """Runs the game in a window (pictures, films). In the background unless --front was given: the window lies
    far below every screen and cannot take the focus."""
    size = ["--windowed", "--resolution", "1920x1080"]
    lap = screens.laptop()
    if FRONT:
        place = ["--position", f"{lap[0]},{lap[1]}"] if lap else []
        return godot(["--fullscreen"] + place + args, timeout=timeout)
    # The project starts as full screen; for pictures it is a plain window that takes no focus. Godot keeps the start
    # position on a screen, on the main one if it lies on none: so the window starts in the lower right corner of the
    # laptop (a third of it shows for a moment); the game then moves it away (option background).
    place = f"{lap[0] + lap[2] - 640},{lap[1] + lap[3] - 360}" if lap else "0,20000"
    OVERRIDE.write_text("[display]\n\nwindow/size/no_focus=true\nwindow/size/mode=0\n", encoding="utf-8")
    try:
        return godot(size + ["--position", place] + args + ["background"], timeout=timeout)
    finally:
        OVERRIDE.unlink(missing_ok=True)


def cmd_shot(argv):
    name, argv = argv[0], argv[1:]
    vals, rest = split(argv, {"at": "180"})
    OUT.mkdir(parents=True, exist_ok=True)
    png = OUT / f"{name}.png"
    code, _ = window_run(["--fixed-fps", "60", "--"] + rest + ["mute", f"shot={png}", f"shot_at={vals['at']}"])
    print(png if png.exists() else f"FAIL: no picture (exit {code})")
    return 0 if png.exists() else 1


def cmd_record(argv):
    name, argv = argv[0], argv[1:]
    vals, rest = split(argv, {"steps": "1200"})
    OUT.mkdir(parents=True, exist_ok=True)
    avi = OUT / f"{name}.avi"
    mp4 = OUT / f"{name}.mp4"
    code, _ = window_run(["--write-movie", str(avi), "--fixed-fps", "60", "--"] + rest + [f"quit_at={vals['steps']}"], timeout=1800)
    if not avi.exists():
        print(f"FAIL: no film (exit {code})")
        return 1
    ff = shutil.which("ffmpeg")
    if ff:
        subprocess.run([ff, "-y", "-loglevel", "error", "-i", str(avi), "-c:v", "libx264", "-crf", "18", "-pix_fmt", "yuv420p",
                        "-c:a", "aac", "-b:a", "160k", str(mp4)], check=False)
        if mp4.exists():
            avi.unlink()
            print(mp4)
            return 0
    print(avi)
    return 0


def cmd_frames(argv):
    name, argv = argv[0], argv[1:]
    vals, rest = split(argv, {"steps": "1200", "every": "6", "width": "480", "from": "0"})
    folder = OUT / name
    if folder.exists():
        shutil.rmtree(folder)
    folder.mkdir(parents=True)
    code, _ = window_run(["--fixed-fps", "60", "--"] + rest + ["mute", "nohud", f"frames={folder}", f"frames_every={vals['every']}",
                                                             f"frames_width={vals['width']}", f"frames_from={vals['from']}", f"quit_at={vals['steps']}"], timeout=1800)
    n = len(list(folder.glob("*.png")))
    print(f"{folder}: {n} pictures")
    return 0 if n else 1


def cmd_sheet(argv):
    """Lays pictures of a frames folder side by side: sheet NAME [--cols N] [--crop x,y,w,h] [--from A] [--to B]."""
    from PIL import Image
    name, argv = argv[0], argv[1:]
    vals, _ = split(argv, {"cols": "6", "crop": "", "from": "0", "to": "999999", "scale": "1"})
    files = [f for f in sorted((OUT / name).glob("f*.png")) if int(vals["from"]) <= int(f.stem[1:]) <= int(vals["to"])]
    if not files:
        print("FAIL: no pictures")
        return 1
    tiles = []
    for f in files:
        im = Image.open(f).convert("RGB")
        if vals["crop"]:
            x, y, w, h = [int(v) for v in vals["crop"].split(",")]
            im = im.crop((x, y, x + w, y + h))
        if vals["scale"] != "1":
            k = float(vals["scale"])
            im = im.resize((int(im.width * k), int(im.height * k)), Image.LANCZOS)
        tiles.append(im)
    cols = int(vals["cols"])
    rows = (len(tiles) + cols - 1) // cols
    w, h = tiles[0].size
    sheet = Image.new("RGB", (cols * w + (cols - 1) * 2, rows * h + (rows - 1) * 2), (60, 60, 60))
    for i, t in enumerate(tiles):
        sheet.paste(t, ((i % cols) * (w + 2), (i // cols) * (h + 2)))
    out = OUT / f"{name}_sheet.png"
    sheet.save(out)
    print(out, sheet.size, f"{len(tiles)} pictures from step {files[0].stem[1:]} to {files[-1].stem[1:]}")
    return 0


PREVIEW_WORLDS = ["wald", "tempel", "schrein", "nebelgrat", "glaswueste", "goldstadt"]
# worlds whose generated maps show more than their floor plan: seed and place (metres) of the picture
PREVIEW_AT = {"goldstadt": ["seed=3", "at=-29,-87", "noenemies"]}
PREVIEW_SIZE = (768, 432)   # twice the 384 x 216 of the level choice (the kit stores its pieces at twice their size)


# The load test (K81 package 7, Teil 2): the scenario "horde" of tests/perf_harness.gml in Godot. Forest, minute 15,
# the test heroine of the minute with a rare set and the talents of act 2, seed 1337, the bot plays; the horde is held
# at the count (load=N, godot/scripts/core/load_test.gd), 600 pictures after a warm-up of 120 are measured without
# V-Sync. The goal (Faehigkeiten, VFX & Audio 3, Plan K81): 60 pictures per second with 150 enemies; it holds when
# the mean is at least 60 and 95 % of the pictures take at most 1/60 s (the harness of the template judged 30 so).
PERF_BASE = ["test", "scene", "campaign=1", "time=900", "preset=15", "gear=2", "talents=2", "demo", "seed=1337", "mute"]
PERF_SCENARIOS = [("mage", ["class=mage"]), ("samurai", []), ("mage_nofx", ["class=mage", "nofx"])]


PERF_BOSS = ["campaign=2", "stage=3", "boss_hp=0.6", "demo", "seed=3", "mute"]   # a later --option of the call wins


def cmd_perf_parts(rest, n, only):
    """What each part of the picture costs in the load test (LoadParts): the medians with the full picture and without
    the part, taken in turns in the same run. Nothing is judged."""
    import json
    code, out = window_run(["--"] + PERF_BASE + ["class=mage"] + rest + [f"load={n}", f"load_parts={only or 1}"], timeout=600)
    rows = [json.loads(l[len("PERF_PART "):]) for l in out.splitlines() if l.startswith("PERF_PART ")]
    if not rows:
        print(f"BLOCKED  perf parts: no result (exit {code})")
        return 1
    print(f"{'without':14} {'picture ms':>20} {'renderer CPU ms':>20} {'graphics card ms':>20} {'draw calls':>16}")
    for r in rows:
        f, o = r["full"], r["out"]
        print(f"{r['part']:14}" + "".join(f" {f[k]:7.2f} -> {o[k]:5.2f} {f[k] - o[k]:+5.2f}" for k in range(3)) + f" {f[3]:7.0f} -> {o[3]:.0f}")
    return 0


def cmd_perf(argv):
    import json
    parts = "--parts" in argv
    vals, rest = split([a for a in argv if a != "--parts"], {"enemies": "150", "only": "", "boss": ""})
    if parts:
        return cmd_perf_parts(rest, int(vals["enemies"].split(",")[0]), vals["only"])
    only = [x for x in vals["only"].split(",") if x]
    unknown = [x for x in only if x not in [s[0] for s in PERF_SCENARIOS]]
    if unknown:
        print(f"BLOCKED  perf: unknown {', '.join(unknown)}; there are {', '.join(s[0] for s in PERF_SCENARIOS)}")
        return 1
    failed = 0
    runs = [(n, name, PERF_BASE + extra) for n in [int(x) for x in vals["enemies"].split(",") if x.strip()]
            for name, extra in PERF_SCENARIOS if not only or name in only]
    if vals["boss"]:
        runs = [(0, b, PERF_BOSS + [f"boss={b}"]) for b in vals["boss"].split(",")]
    for n, name, base in runs:
        code, out = window_run(["--"] + base + rest + [f"load={n}"], timeout=600)
        line = next((l for l in out.splitlines() if l.startswith("PERF_RESULT ")), "")
        if not line:
            print(f"BLOCKED  perf {name} {n}: no result (exit {code})")
            failed += 1
            continue
        r = json.loads(line[len("PERF_RESULT "):])
        ok = r["fps_mean"] >= 60.0 and r["within_budget"] >= 0.95
        failed += 0 if ok else 1
        print(f"{'PASS' if ok else 'FAIL':8} perf {name} {n}: {r['fps_mean']} pictures/s, frame ms mean {r['frame_ms_mean']} "
              f"p95 {r['frame_ms_p95']} p99 {r['frame_ms_p99']} max {r['frame_ms_max']}, within 1/60 s {r['within_budget'] * 100:.1f} %, "
              f"enemies {r['enemies']}, shots {r['shots']}, particles {r['particles']}, draw calls {r['draw_calls']}, "
              f"process {r['process_ms']} ms, physics {r['physics_ms']} ms")
    return 1 if failed else 0


def cmd_previews(only):
    """A picture of every world (or of those named) before the horde comes, without HUD; scaled down into
    godot/assets/ui. At its start on the floor plan, or where PREVIEW_AT says."""
    from PIL import Image
    OUT.mkdir(parents=True, exist_ok=True)
    for w in only or PREVIEW_WORLDS:
        png = OUT / f"preview_{w}.png"
        code, _ = window_run(["--fixed-fps", "60", "--", f"world={w}", "nohud", "noplaces", "nonumbers", *PREVIEW_AT.get(w, ["nogen", "seed=1"]),
                              "mute", f"shot={png}", "shot_at=8"])
        if code != 0 or not png.exists():
            print(f"preview {w}: FAIL")
            return 1
        Image.open(png).convert("RGB").resize(PREVIEW_SIZE, Image.LANCZOS).save(PROJECT / "assets" / "ui" / f"lv_{w}.png")
        png.unlink()
        print(f"preview {w}: PASS")
    return 0


def main():
    global FRONT
    if "--front" in sys.argv:
        FRONT = True
        sys.argv.remove("--front")
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    c = sys.argv[1]
    if c == "import":
        return cmd_import()
    if c == "test":
        return cmd_test(sys.argv[2:])
    if c == "shot":
        return cmd_shot(sys.argv[2:])
    if c == "record":
        return cmd_record(sys.argv[2:])
    if c == "frames":
        return cmd_frames(sys.argv[2:])
    if c == "sheet":
        return cmd_sheet(sys.argv[2:])
    if c == "previews":
        return cmd_previews(sys.argv[2:])
    if c == "perf":
        return cmd_perf(sys.argv[2:])
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
