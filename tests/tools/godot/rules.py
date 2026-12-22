"""Measures the five rules of "Wucht ohne Fuelle" in the Godot version (K81 package 7, Teil 3).

    python tests/tools/godot/rules.py [forms] [horde] [--only 101,630] [--keep]

Method (docs/Design/Faehigkeiten, VFX & Audio.md 3 "Messverfahren"): the same scene is recorded with the same seed
several times; the difference of the pictures is what the own effects add (two runs without effects are bit for bit
the same). Pictures 480 px wide every 2nd step, without HUD, numbers and shake. Runs:
    A  with own effects (and the log of her events: what the effects did for each)
    B  without own effects (option nofx)
    D  with own effects but without their lights (fx_probe=nolight): D against B is the picture of the effect
    C  as D, and without every effect more than 0.3 m over the floor (fx_probe=air,nolight): what lies on the ground
    O  as D, without hers (fx_probe=nolight,others): only the effects of the others (enemies, deaths, pickups)
forms: each of the 15 forms in fire (the language "Glutkern"), alone at rank 9 in the test room with the dummy, her
weapon off (noweapon), no horde: A, B, C, D. horde: Samurai and Arkanistin with the test build of minute 15 among 150
enemies (load=150): B, O, D; rule 5 reads her effects (D against O), all own effects (D against B) are shown.
Particles take their own random paths (GPU), so two runs with effects differ by about a point.

How the rules are read (first values of the plan K81; the effect the user approves becomes the reference):
 1  Helligkeit statt Flaeche: of the picture of an effect (D against B), at most 15 % is core (brightness >= 0.85)
    and at least 70 % still shows the world (changed by less than half the range).
 2  Boden: at least 70 % of the picture stays when everything above the ground is left out (pixels changed in D and
    in C against B).
 3  Kurzer Hoehepunkt: the brightness of the whole effect (A against B), averaged over the events of one kind and
    aligned at them, less the brightness just before; the kind with the brightest peak is the peak of the effect and
    is judged: above half its peak (sought in the first 0.3 s) at most 0.1 s, 0.3 s after the peak at most a quarter,
    1 s after it at most 5 %; each curve ends at the next event of its kind (what comes sooner is not judged). Kinds
    that come more often than every 0.5 s (they overlap) and lasting forms (shield, aura, companion, step, wall,
    field) are not judged.
 4  Die Welt reagiert: (a) in the pictures where her effects give light, the light (A against D) reaches at least
    twice as far as the picture (D against B; radius from the area; both counted from 8 of 255, light is soft);
    (b) every impact (IMPACT: burst, chain, nova, shield break, strike, land, snap, flare, quake) plays a sound and at
    least two of shake, heat haze (bend), debris (grains, shards) and a trace on the ground (mark, wash, ground);
    small hits and casts are shown, not judged; what an effect does later (_after) and what it holds in the world
    over time (a shot in flight, a field) are not in the log.
 5  Masse (horde): the pictures of her effects (D against O) cover at most 10 % of the screen on average, and more
    than 20 % never longer than 0.1 s at a time (her peaks; enemy attacks stay the clearest, G6, and are not hers).
Pictures go to %LOCALAPPDATA%/FirstGame-Tests/godot/rules and are removed afterwards (--keep keeps them).
"""
import json
import re
import shutil
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import run  # noqa: E402

OUT = run.OUT / "rules"
EVERY = 2
STEPS = 660
FROM = 60
STEP_S = 1.0 / 60.0
VIS = 24            # a pixel counts as changed when one channel moves by more than this
SOFT = 8            # for the light (rule 4a): light is soft, it counts where it brightens the world visibly
CORE = 0.85 * 255   # brightness of the core
COVER = 128         # change by more than half the range: the world is hidden there
FIRE = {101: "Geschoss", 630: "Kette", 640: "Nova", 650: "Regen", 660: "Flaeche", 670: "Wirbel", 680: "Welle",
        690: "Beschwoerung", 610: "Faecher", 620: "Strahl", 700: "Aura", 710: "Schild", 720: "Begleiter", 730: "Schritt", 740: "Wall"}
LASTING = {660, 700, 710, 720, 730, 740}
# the impacts: the kinds of events the world is to answer with weight (rules 3 and 4b); the small hits (pierce, pulse,
# zap, spark ...) and the cast are shown, not judged
IMPACT = {"ab_burst", "ab_chain", "ab_nova", "ab_shield_break", "ab_strike", "ab_land", "ab_snap", "ab_flare", "ab_quake"}
ROOM = ["test", "room=10", "scene", "noenemies", "nogen", "time=600", "talents=0", "room_nolist", "noweapon", "seed=1"]
HORDE = ["test", "scene", "campaign=1", "time=900", "preset=15", "gear=2", "talents=2", "demo", "seed=1337", "load=150"]
COMMON = ["set=shake:0", "nonumbers", "mute", "nohud", f"frames_every={EVERY}", "frames_width=480", f"frames_from={FROM}", f"quit_at={STEPS}"]
DEBRIS = re.compile(r"burst:.*(grain|shard|bone|rock|chip)")
EV = re.compile(r"EV (\d+) (\S+) (\S*) (-?\d+) sound=(\d+) shake=(\d+) kit=(.*)$")


def record(name, opts):
    folder = OUT / name
    if folder.exists():
        shutil.rmtree(folder)
    folder.mkdir(parents=True)
    code, out = run.window_run(["--fixed-fps", "60", "--"] + opts + COMMON + [f"frames={folder}"], timeout=1800)
    events = []
    for line in out.splitlines():
        m = EV.match(line.strip())
        if m:
            kit = {}
            for p in m.group(7).split(","):
                if p:
                    key, _, n = p.rpartition(":")
                    kit[key] = int(n)
            events.append({"step": int(m.group(1)), "t": m.group(2), "form": m.group(3), "el": int(m.group(4)),
                           "sound": int(m.group(5)), "shake": int(m.group(6)), "kit": kit})
    if not list(folder.glob("f*.png")):
        print(f"BLOCKED  {name}: no pictures (exit {code})")
    return folder, events


def load(folder):
    return {int(p.stem[1:]): np.asarray(Image.open(p).convert("RGB")).astype(np.int16) for p in sorted(folder.glob("f*.png"))}


def lum(a):
    return 0.2126 * a[..., 0] + 0.7152 * a[..., 1] + 0.0722 * a[..., 2]


def series(A, B, vis=VIS):
    """Per picture: changed pixels, their core and covering counts, the brightness of the change."""
    out = {}
    for s in sorted(A):
        if s not in B:
            continue
        d = np.abs(A[s] - B[s]).max(axis=2)
        m = d > vis
        out[s] = {"area": int(m.sum()), "share": float(m.mean()), "core": int((m & (lum(A[s]) >= CORE)).sum()),
                  "cover": int((d > COVER).sum()), "bright": float(np.abs(lum(A[s]) - lum(B[s]))[m].sum())}
    return out


def kept(C, D, B, vis=VIS):
    """Pixels of the picture of the effect (D against B) that stay when its parts above the ground are left out (C)."""
    n = 0
    for s in D:
        if s in B and s in C:
            n += int(((np.abs(D[s] - B[s]).max(axis=2) > vis) & (np.abs(C[s] - B[s]).max(axis=2) > vis)).sum())
    return n


def total(S, key):
    return sum(v[key] for v in S.values())


def ratio(a, b):
    return a / b if b > 0 else float("nan")


def rule1(S):
    area = total(S, "area")
    return ratio(total(S, "core"), area), 1.0 - ratio(total(S, "cover"), area), area


def rule3(S, events):
    """Per kind of event: the brightness aligned at its events and averaged; the kind with the brightest peak is the
    peak of the effect (main) and is judged."""
    keys = sorted(S)
    out = {}
    kinds = {}
    for e in events:
        if e["t"].startswith("ab_") and e["t"] != "ab_learn":
            kinds.setdefault(e["t"], set()).add(e["step"])
    for t, steps in kinds.items():
        steps = sorted(steps)
        gaps = np.diff(steps) if len(steps) > 1 else np.array([10 ** 6])
        if len(steps) < 2 or np.median(gaps) * STEP_S < 0.5:
            continue
        curves = []
        for i, s in enumerate(steps):
            base = [S[k]["bright"] for k in keys if s - 12 <= k < s]
            win = [k for k in keys if s <= k <= s + 84]
            if not base or len(win) < 40:
                continue
            b0 = float(np.median(base))
            stop = steps[i + 1] if i + 1 < len(steps) else 10 ** 9     # the next one of its kind: the curve ends there
            curves.append([max(0.0, S[k]["bright"] - b0) if k < stop else np.nan for k in win[:42]])
        curves = [cv for cv in curves if len(cv) == 42]
        if not curves:
            continue
        c = np.nanmean(np.array(curves), axis=0)
        if np.isnan(c[:10]).all():
            continue
        pk = int(np.nanargmax(c[:10]))         # the peak within 0.3 s of the event
        peak = float(c[pk])
        if peak <= 0:
            continue
        lo = hi = pk
        while lo > 0 and c[lo - 1] >= 0.5 * peak:
            lo -= 1
        while hi + 1 < len(c) and not np.isnan(c[hi + 1]) and c[hi + 1] >= 0.5 * peak:
            hi += 1
        dur = (hi - lo + 1) * EVERY * STEP_S

        def after(k):
            v = c[min(len(c) - 1, pk + k)]
            return None if np.isnan(v) else float(v) / peak
        at03 = after(9)          # 9 pictures of 2 steps = 0.3 s
        at1 = after(30)          # 1 s; None when the next one comes sooner
        out[t] = {"n": len(curves), "peak": peak, "dur": dur, "at03": at03, "at1": at1, "main": False}
    if out:
        out[max(out, key=lambda k: out[k]["peak"])]["main"] = True
    return out


def rule4b(events):
    by = {}
    for e in events:
        if not e["t"].startswith("ab_") or e["t"] == "ab_learn":
            continue
        k = e["kit"]
        world = [e["shake"] > 0, k.get("bend", 0) > 0, any(DEBRIS.match(x) for x in k), any(x in k for x in ("mark", "wash", "ground"))]
        d = by.setdefault(e["t"], {"n": 0, "ok": 0, "sound": 0, "parts": [0, 0, 0, 0], "impact": e["t"] in IMPACT})
        d["n"] += 1
        d["sound"] += 1 if e["sound"] > 0 else 0
        d["ok"] += 1 if e["sound"] > 0 and sum(world) >= 2 else 0
        for i, w in enumerate(world):
            d["parts"][i] += 1 if w else 0
    return by


def pct(v):
    return "- (das naechste kommt frueher)" if v is None else f"{v * 100:.0f} %"


def word(ok):
    return "NOT RUN " if ok is None else ("PASS    " if ok else "FAIL    ")


def measure_form(fid, keep):
    name = FIRE[fid]
    build = [f"build={fid}:9"]
    fa, ev = record(f"{fid}_A", ROOM + build + ["events_log"])
    fb, _ = record(f"{fid}_B", ROOM + build + ["nofx"])
    fc, _ = record(f"{fid}_C", ROOM + build + ["fx_probe=air,nolight"])
    fd, _ = record(f"{fid}_D", ROOM + build + ["fx_probe=nolight"])
    A, B, C, D = load(fa), load(fb), load(fc), load(fd)
    whole = series(A, B)
    pic = series(D, B)
    core, seen, area = rule1(pic)
    if area < 50:
        print(f"NOT RUN  {fid} {name}: no picture of its own in this scene (changed pixels {area})")
        res = {"id": fid, "name": name, "measured": False}
    else:
        ground = ratio(kept(C, D, B), area)
        light = series(A, D, SOFT)
        soft = series(D, B, SOFT)
        lit = [s for s in light if light[s]["area"] > 0 and s in soft]
        reach = ratio(sum(light[s]["area"] for s in lit), sum(soft[s]["area"] for s in lit)) ** 0.5 if lit else float("nan")
        r3 = {} if fid in LASTING else rule3(whole, ev)
        r4 = rule4b(ev)
        mean_pic = float(np.mean([v["share"] for v in pic.values()]))
        mean_all = float(np.mean([v["share"] for v in whole.values()]))
        ok1 = core <= 0.15 and seen >= 0.70
        ok2 = ground >= 0.70
        ok3 = None if not r3 else all(p["dur"] <= 0.1 + 1e-6 and (p["at03"] is None or p["at03"] <= 0.25) and (p["at1"] is None or p["at1"] <= 0.05)
                                      for p in r3.values() if p["main"])
        ok4a = None if reach != reach else reach >= 2.0
        hits = {t: d for t, d in r4.items() if d["impact"]}
        ok4b = None if not hits else all(d["ok"] == d["n"] for d in hits.values())
        res = {"id": fid, "name": name, "measured": True, "core": core, "seen": seen, "ground": ground, "reach": reach,
               "share_picture": mean_pic, "share_with_light": mean_all, "peaks": r3, "events": r4,
               "ok": {"1": ok1, "2": ok2, "3": ok3, "4a": ok4a, "4b": ok4b}}
        p3 = "Dauerwirkung" if fid in LASTING else ("; ".join(f"{t}{' (Hoehepunkt)' if p['main'] else ''} ({p['n']}x) ueber der Haelfte {p['dur']:.2f} s, nach 0,3 s {pct(p['at03'])}, nach 1 s {pct(p['at1'])}"
                                                           for t, p in sorted(r3.items(), key=lambda kv: not kv[1]["main"])) or "kein Ereignis, das seltener als alle 0,5 s kommt")
        p4 = "; ".join(f"{t}{'' if d['impact'] else ' (klein)'} {d['ok']}/{d['n']} (Ton {d['sound']}, Wackeln {d['parts'][0]}, Flimmern {d['parts'][1]}, Truemmer {d['parts'][2]}, Bodenspur {d['parts'][3]})"
                       for t, d in sorted(r4.items(), key=lambda kv: (not kv[1]["impact"], kv[0]))) or "keine Ereignisse"
        if r4 and not hits:
            p4 = "kein Einschlag; " + p4
        print(f"{fid} {name}: Bild des Effekts im Mittel {mean_pic * 100:.1f} % des Bildschirms, mit Licht {mean_all * 100:.1f} %")
        print(f"  {word(ok1)}1 Kern {core * 100:.1f} % (<= 15), Welt sichtbar {seen * 100:.1f} % (>= 70)")
        print(f"  {word(ok2)}2 am Boden {ground * 100:.1f} % (>= 70)")
        print(f"  {word(ok3)}3 {p3}")
        print(f"  {word(ok4a)}4a Licht reicht {reach:.2f}-mal so weit wie das Bild (>= 2, beides ab {SOFT}/255 gezaehlt)")
        print(f"  {word(ok4b)}4b {p4}")
    if not keep:
        for f in (fa, fb, fc, fd):
            shutil.rmtree(f, ignore_errors=True)
    return res


def measure_horde(klass, keep):
    extra = ["class=mage"] if klass == "mage" else []
    fb, _ = record(f"horde_{klass}_B", HORDE + extra + ["nofx"])
    fo, _ = record(f"horde_{klass}_O", HORDE + extra + ["fx_probe=nolight,others"])
    fd, _ = record(f"horde_{klass}_D", HORDE + extra + ["fx_probe=nolight"])
    B, O, D = load(fb), load(fo), load(fd)
    S = series(D, O)
    every = series(D, B)
    all_mean = float(np.mean([v["share"] for v in every.values()])) if every else float("nan")
    shares = [S[k]["share"] for k in sorted(S)]
    mean = float(np.mean(shares)) if shares else float("nan")
    px = next(iter(D.values())).shape[0] * next(iter(D.values())).shape[1] if D else 1
    covered = float(np.mean([S[k]["cover"] / px for k in S])) if S else float("nan")
    longest = run_len = 0
    for v in shares:
        run_len = run_len + 1 if v > 0.20 else 0
        longest = max(longest, run_len)
    longest_s = longest * EVERY * STEP_S
    core, seen, _ = rule1(S)
    ok5 = mean <= 0.10 and longest_s <= 0.1 + 1e-6
    ok1 = core <= 0.15 and seen >= 0.70
    name = "Samurai" if klass == "samurai" else "Arkanistin"
    print(f"Horde {name} (150 Gegner, Minute 15): alle eigenen Effekte (Schalter F) im Mittel {all_mean * 100:.1f} % des Bildes")
    print(f"  {word(ok5)}5 Bild ihrer Effekte im Mittel {mean * 100:.1f} % (<= 10), hoechstens {max(shares) * 100:.1f} %, ueber 20 % am Stueck hoechstens {longest_s:.2f} s (<= 0,1); davon verdeckt (Welt um mehr als die Haelfte veraendert) im Mittel {covered * 100:.1f} %")
    print(f"  {word(ok1)}1 Kern {core * 100:.1f} % (<= 15), Welt sichtbar {seen * 100:.1f} % (>= 70)")
    if not keep:
        for f in (fb, fo, fd):
            shutil.rmtree(f, ignore_errors=True)
    return {"class": klass, "mean": mean, "mean_all": all_mean, "covered": covered, "max": max(shares) if shares else None, "longest_s": longest_s, "core": core, "seen": seen,
            "ok": {"5": ok5, "1": ok1}}


def main():
    args = sys.argv[1:]
    keep = "--keep" in args
    only = [int(x) for x in args[args.index("--only") + 1].split(",")] if "--only" in args else []
    what = [a for a in args if a in ("forms", "horde")] or ["forms", "horde"]
    OUT.mkdir(parents=True, exist_ok=True)
    results = {"forms": [], "horde": []}
    if "forms" in what:
        for fid in (only or list(FIRE)):
            results["forms"].append(measure_form(fid, keep))
    if "horde" in what:
        for k in ("samurai", "mage"):
            results["horde"].append(measure_horde(k, keep))
    print("RULES_RESULT " + json.dumps(results, default=float))
    if not keep:
        shutil.rmtree(OUT, ignore_errors=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
