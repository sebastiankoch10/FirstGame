"""Relief and gloss of the materials of all worlds (25.12.2026, user: "alles verbessern").

  python tests/tools/world3d/relief.py [WORLD ...] [--only NAME ...] [--all]

Writes <material>_relief.png beside every <material>_farbe.png of the kits: red and green the direction of the surface
(normal map, green upwards), blue how rough it is (0 mirror, 1 dull), alpha how high it lies (the grounds blend by it). import_assets.py takes them into the game,
StageBuilder and the ground shaders read them. Where the height comes from:
  1. <material>_hoehe.png, if a material script wrote one (temple, bronze: tempel/quellen/materialien_gemalt.py);
  2. the height the material scripts of the castle and the two deserts compute for their baked light: their functions
     run again here and hand it over (their pictures are not written; one that no longer matches is reported);
  3. else the painted picture itself: what is darker than its surroundings lies deeper (Versunkener Tempel, cloth, wood).
Pictures that are data or light (DATA) get none. A relief newer than its picture stays, unless --all.
"""
from __future__ import annotations

import importlib.util
import inspect
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import art_paths as AP  # noqa: E402

STEPS = 8.0            # materialien_gemalt.write
SCRIPTS = {"wald": "materialien_wald_gemalt.py", "nebelgrat": "materialien_nebelgrat.py", "goldstadt": "materialien_goldstadt.py", "glaswueste": "materialien_glaswueste.py"}
# data of the glass ground, light, sky, flowing sand: no surface
DATA = {"glas_platten", "glas_adern", "glas_tiefe", "kaustik", "nebelmeer", "sandfall", "sandstrom", "tiefe", "decal_russ",
        "decal_einschlag", "decal_glutriss", "glas_schwarz", "glas_welle", "glas_violett", "glas_klar", "haus_tief",
        "dach_tief", "gasse_tief", "kanal_tief", "decal_glas",
        "wasserfall", "wasserspiegel", "leuchtstein", "laternenglas", "fensterglut"}
# [roughness, how much crowns are worn smooth, strength of the relief]; the first name that begins a material counts
GLOSS = [
    ("kupferdach", .46, .16, .9), ("inselsand", .84, .08, 1.0), ("inselgras", .82, .05, .8), ("seerose", .4, .05, .8), ("dachziegel", .36, .12, 1.0),
    ("decal_pfuetze", .10, .0, .4), ("decal_rinne", .16, .0, .6), ("wasser", .12, .0, .6), ("nassstein", .34, .20, 1.0),
    ("gold", .30, .10, .9), ("messing", .36, .12, .9), ("bronze", .46, .16, .8), ("tempel_bronze", .46, .16, .8), ("schalenbronze", .52, .16, .8),
    ("eisen", .56, .14, 1.0), ("fenster", .22, .0, .6), ("keramik", .42, .05, 1.0), ("kerze", .5, .0, 1.0),
    ("decal_mosaik", .34, .08, 1.0), ("boden_decke", .40, .10, 1.0), ("hallenfliesen", .50, .18, 1.0), ("fliesen", .42, .18, 1.0),
    ("boden_fliesen", .52, .16, 1.0), ("boden_pflaster", .68, .16, 1.0), ("boden_block", .70, .16, 1.0), ("decal_siegel", .5, .1, 1.0),
    ("pilz", .38, .10, 1.0), ("koralle", .45, .10, 1.0), ("bluete", .55, .05, 1.0), ("seerose", .4, .05, 1.0), ("schmelz", .40, .2, 1.0),
    ("laub", .74, .10, .8), ("birke_laub", .72, .1, .8), ("palmblatt", .55, .05, .8), ("schilf", .6, .05, .8),
    ("holz", .74, .12, 1.0), ("esche", .74, .12, 1.0), ("rinde", .92, .06, 1.0), ("tuch", .93, .0, 1.0), ("banner", .93, .0, 1.0),
    ("teppich", .95, .0, 1.0), ("indigo", .93, .0, 1.0), ("leinen", .94, .0, 1.0), ("boden_sand", .90, .05, 1.0), ("decal_sand", .90, .05, 1.0),
    ("sand", .80, .12, 1.0), ("schiefer", .66, .16, 1.0), ("kalkstein", .80, .14, 1.0), ("waldboden", .93, .05, 1.0), ("", .82, .12, 1.0),
]


def gloss(name):
    return next(g[1:] for g in GLOSS if name.startswith(g[0]))


def packed(name, h, alpha=None):
    """The relief picture of a height field (texels of height; it tiles)."""
    rough, worn, k = gloss(name)
    if alpha is not None:                       # nothing slopes down at a cut edge
        h = np.where(alpha > 90, h, h[alpha > 90].mean() if (alpha > 90).any() else 0.0)
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * .5 * k
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * .5 * k
    if alpha is not None:
        inner = ndimage.binary_erosion(alpha > 90, iterations=2)
        gx, gy = gx * inner, gy * inner
    ln = np.sqrt(gx * gx + gy * gy + 1)
    lie = h - ndimage.gaussian_filter(h, 10, mode="wrap")
    lie = np.clip(lie / max(.35, lie.std() * 2.2), -1, 1)
    r = np.clip(rough - worn * np.maximum(lie, 0) + .14 * np.maximum(-lie, 0), .04, 1)
    return np.dstack([.5 - .5 * gx / ln, .5 + .5 * gy / ln, r, .5 + .5 * lie])


def from_picture(rgb, alpha):
    """Height read from a painted picture: hollows are painted darker, at three sizes."""
    y = rgb.astype(np.float32) @ np.array([.3, .59, .11], np.float32)
    if alpha is not None:
        y = np.where(alpha > 90, y, y[alpha > 90].mean() if (alpha > 90).any() else 0)
    out = np.zeros_like(y)
    for s, w in ((1.2, .35), (3.5, .8), (9.0, 1.3)):
        out += w * (ndimage.gaussian_filter(y, s * .45, mode="wrap") - ndimage.gaussian_filter(y, s, mode="wrap"))
    return np.clip(out / 9.0, -7, 7)


def computed(world, wanted):
    """{material: height} of the scripts of a world: their relief() and save() report to us while the functions run."""
    script = AP.WORLD3D_DIRS[world] / "quellen" / SCRIPTS[world]
    spec = importlib.util.spec_from_file_location("material_" + world, script)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    found, state = {}, {"h": None}
    mods = [mod]
    for m in mods:                              # the scripts load each other: glass -> golden city -> castle
        mods += [x for x in (getattr(m, "g", None), getattr(m, "m", None), getattr(m, "mb", None)) if x is not None and hasattr(x, "relief") and x not in mods]
    base = mods[-1].relief

    def relief(h, k=1.0, light=(-1.0, -1.0, 1.3)):
        state["h"] = h.astype(np.float32) if state["h"] is None else state["h"] + h
        return base(h, k, light)

    def save(name, rgb, alpha=None, glow=None):
        old = AP.WORLD3D_DIRS[world] / "materialien" / name / f"{name}_farbe.png"
        if state["h"] is not None and old.is_file():
            now = np.asarray(Image.open(old).convert("RGB")).astype(int)
            new = np.clip(rgb, 0, 255).astype(int)
            if now.shape != new.shape or np.abs(now - new).mean() > 2.0:
                print(f"{world}/{name}: picture and script differ, height read from the picture")
            else:
                found[name] = state["h"]
        state["h"] = None

    for m in mods:
        m.relief, m.save = relief, save
    lit = [f for x in mods for f, fn in inspect.getmembers(x, inspect.isfunction) if f != "relief" and "relief(" in inspect.getsource(fn)]
    for name, job in mod.JOBS.items():
        code = inspect.getsource(job)
        if (not wanted or name in wanted) and name not in DATA and any(f + "(" in code for f in ["relief"] + lit):
            state["h"] = None
            job()
    return found


def stale(folder):
    """Is the relief of a material missing or older than its picture or its height?"""
    out = folder / f"{folder.name}_relief.png"
    src = [p for p in (folder / f"{folder.name}_farbe.png", folder / f"{folder.name}_hoehe.png") if p.is_file()]
    return bool(src) and (not out.is_file() or out.stat().st_mtime < max(p.stat().st_mtime for p in src))


def world_reliefs(world, only, every):
    home = AP.WORLD3D_DIRS[world] / "materialien"
    if not every:
        due = [p.name for p in home.iterdir() if p.is_dir() and p.name not in DATA and stale(p) and (not only or p.name in only)]
        if not due:
            return f"{world}: nothing new"
        only = due
    heights = computed(world, only) if (home.parent / "quellen" / SCRIPTS.get(world, "-")).is_file() else {}
    counts = {"height": 0, "script": 0, "picture": 0}
    for folder in sorted(p for p in home.iterdir() if p.is_dir()):
        name = folder.name
        pic = folder / f"{name}_farbe.png"
        if name in DATA or not pic.is_file() or (only and name not in only):
            continue
        a = np.asarray(Image.open(pic).convert("RGBA"))
        alpha = a[..., 3] if a[..., 3].min() < 250 else None
        deep = folder / f"{name}_hoehe.png"
        if deep.is_file():
            h, how = (np.asarray(Image.open(deep).convert("L")).astype(np.float32) - 128) / STEPS, "height"
            h = ndimage.gaussian_filter(h, .6, mode="wrap")          # 8 bit: no steps in the slopes
        elif name in heights:
            h, how = heights[name], "script"
        else:
            h, how = from_picture(a[..., :3], alpha), "picture"
        counts[how] += 1
        out = np.clip(packed(name, h, alpha) * 255 + .5, 0, 255).astype(np.uint8)
        Image.fromarray(out).save(folder / f"{name}_relief.png", compress_level=4)
    return f"{world}: " + ", ".join(f"{v} from {k}" for k, v in counts.items())


def main():
    args = [a for a in sys.argv[1:] if a != "--all"]
    only = args[args.index("--only") + 1:] if "--only" in args else []
    worlds = [a for a in (args[:args.index("--only")] if "--only" in args else args)] or list(AP.WORLD3D_DIRS)
    with ProcessPoolExecutor(max_workers=min(4, len(worlds))) as pool:
        for line in pool.map(world_reliefs, worlds, [only] * len(worlds), ["--all" in sys.argv] * len(worlds)):
            print(line)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
