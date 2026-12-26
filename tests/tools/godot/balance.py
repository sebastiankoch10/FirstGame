"""Balancing of the abilities of the Godot version (user 22.12.2026: abilities too strong against the normal horde).

    python tests/tools/godot/balance.py measure NAME [--ranks 1,9] [--only 101,601] [--kind active|passive] [--jobs 14]
    python tests/tools/godot/balance.py report NAME [--md FILE]
    python tests/tools/godot/balance.py tune NAME [--damp .8] [--write]      new factors into ability_tune.json
    python tests/tools/godot/balance.py runs NAME [--levels 0,2] [--seeds 2,3] [--talents 1] [--min 30] [--weapon] [--gear]   (talents -1: by act)
    python tests/tools/godot/balance.py runs-report NAME [NAME2 ...]
    python tests/tools/godot/balance.py heal NAME [--ranks 1,5,9] [--fit]    what the protecting abilities heal, the bot plays
    python tests/tools/godot/balance.py level NAME [--builds 16] [--tuned]   whole builds at five points of a run

measure  Every ability alone on a rank in the scene of godot/tests/bench.gd, twice: against the real horde of its
         minute (what it takes from the damage her weapon would deal, what it does to one target that never dies) and
         against a horde that does not die (what one hit takes of a warrior's life, how many it hits with a cast).
tune     Brings every ability to the targets below and writes the factors to tests/tools/godot/ability_tune.json;
         build_abilities.py puts them on the numbers of the template (godot/data/abilities.json). Bosses keep the
         damage they took before (Form.boss_k divides the factor out again).
runs     Whole runs of the bot: how much of the horde reaches her in every five minutes, the share of the abilities,
         healing, how long the elites stood.
Results lie under %LOCALAPPDATA%/FirstGame-Tests/godot/balance, never in the project.

Targets (first values of 22.12.2026, DECISIONS):
  SHARE     the share of all damage to the horde that ONE active ability takes beside her weapon in the bench scene
  PASSIVE   a passive ability: this part of the odds of an active one
  ELITE     on one target: this many times the damage per second of her weapon on one target
  HIT_*     one hit takes at most this share of a warrior's life: a wide hit (six or more enemies with one cast) a
            third, a narrow one (more than one and a half) two thirds; a hit on one enemy has no bound
  Control and healing cost damage as on 16.12.2026: light control 15 %, strong control 25 %, healing 20 %, at most 35 %.
"""
import argparse
import atexit
import concurrent.futures as cf
import json
import math
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
PROJECT = ROOT / "godot"
GODOT = Path(os.environ.get("GODOT_BIN", r"C:\Godot\Godot_v4.8-stable_win64_console.exe"))
OUT = Path(os.environ.get("LOCALAPPDATA", str(Path.home()))) / "FirstGame-Tests" / "godot" / "balance"
DATA = PROJECT / "data" / "abilities.json"
BASE = Path(__file__).with_name("ability_base.json")
TUNE = Path(__file__).with_name("ability_tune.json")

RANKS = (1, 5, 6, 9)               # the measured ranks; build_abilities.py lays the others between them
# How strong a whole build may be at a rank, as a share of the numbers of the template: found with `level` (whole
# builds, the bot plays): with these the horde presses at minute 9, 15, 22 and 28 as it does at minute 4 with plain
# forms on rank 2, the start the user called good on 22.12.2026.
LEVEL = {1: 1.0, 5: 0.35, 6: 0.28, 9: 0.12}
# One hit takes at most this share of a warrior's life: a wide ability (a cast hits WIDE_FROM enemies or more) a
# third, a narrow one (NARROW_FROM or more) two thirds; who hits a single enemy has no bound.
HIT_WIDE, HIT_NARROW = 1 / 3, 2 / 3
WIDE_FROM, NARROW_FROM = 8.0, 2.0
WIDE_PASSIVE = ("aura", "wall", "schild")
LIGHT, STRONG, HEAL = .15, .25, .20
# Control and healing per ability (QA/tools/analyze_spell_bench.py of the template, read from what each ability does).
UTILITY = {
    601: "S", 602: "L", 603: "L", 604: "L", 605: "H", 606: "H",
    611: "S", 612: "L", 613: "L", 614: "L", 616: "H",
    622: "L", 623: "L", 624: "S", 626: "H",
    631: "S", 103: "L", 633: "L",
    104: "S", 642: "S", 643: "S", 644: "L", 645: "L", 646: "H",
    651: "L", 652: "L", 654: "L", 656: "L",
    661: "S", 663: "S", 664: "L", 666: "L",
    671: "L", 672: "L", 114: "S",
    681: "S", 682: "L", 683: "S", 684: "L", 685: "H",
    410: "S", 691: "L", 693: "L", 694: "L", 695: "HL",
    305: "L", 306: "H", 311: "S", 503: "S", 721: "S", 722: "L", 726: "HL",
    731: "S", 732: "L", 733: "L", 734: "L",
    308: "L", 741: "L", 742: "L", 743: "S", 745: "H", 746: "H",
    703: "S", 704: "L", 713: "L", 716: "S",
}
NO_DAMAGE = {303, 304, 307, 310, 301, 750, 751, 752, 753, 754, 755, 756}   # nothing to bring down: shields, aura, the heals
WEAPON_BOOST = {504, 726}          # Riposte and the curse of the Schattenkatze raise the weapon's damage instead


def discount(sid):
    u = UTILITY.get(sid, "")
    return min(.35, LIGHT * u.count("L") + STRONG * u.count("S") + HEAL * u.count("H"))


def catalog():
    return json.loads(DATA.read_text(encoding="utf-8"))["catalog"]


def ids_of(kind, only):
    out = []
    for k, e in sorted(catalog().items(), key=lambda kv: int(kv[0])):
        sid = int(k)
        active = int(e["type"]) == 1
        if only and sid not in only:
            continue
        if kind == "active" and not active or kind == "passive" and active:
            continue
        if not active and not e.get("form") and not e.get("form_key"):
            continue                       # the three of before without a form are not in the game
        out.append(sid)
    return out


RUN_FROM = PROJECT                 # with --snap: a frozen copy of scripts and data, so the project can change meanwhile


def snapshot(name):
    """Copies what the game logic reads (scripts, data, tests, the plans of the worlds) beside the results and lets
    the measurements run from there. Every measurement has its own copy, so two chats never take each other's away."""
    global RUN_FROM
    import shutil
    snap = OUT / ("snap_" + name)
    shutil.rmtree(snap, ignore_errors=True)
    atexit.register(shutil.rmtree, snap, ignore_errors=True)
    for name in ("scripts", "data", "tests"):
        shutil.copytree(PROJECT / name, snap / name)
    shutil.copy2(PROJECT / "project.godot", snap / "project.godot")
    (snap / ".godot").mkdir()
    for name in ("global_script_class_cache.cfg", "uid_cache.bin"):
        if (PROJECT / ".godot" / name).exists():
            shutil.copy2(PROJECT / ".godot" / name, snap / ".godot" / name)
    for stage in (PROJECT / "assets" / "world").glob("*/stage.json"):
        (snap / "assets" / "world" / stage.parent.name).mkdir(parents=True)
        shutil.copy2(stage, snap / "assets" / "world" / stage.parent.name / "stage.json")
    RUN_FROM = snap


def run_godot(args, timeout=3600):
    cmd = [str(GODOT), "--headless", "--path", str(RUN_FROM), "-s", "res://tests/bench.gd", "--"] + args
    p = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=timeout)
    rows, bad = [], []
    for line in ((p.stdout or "") + "\n" + (p.stderr or "")).splitlines():
        if line.startswith(("BENCH ", "RUN ", "BOSS ", "HEAL ", "HALL ")):
            rows.append(json.loads(line.split(" ", 1)[1]))
        elif "ERROR" in line or "SCRIPT ERROR" in line:
            bad.append(line[:240])
    return rows, bad


def measure(a):
    only = {int(x) for x in a.only.split(",")} if a.only else None
    ids = ids_of(a.kind, only)
    ranks = [int(x) for x in a.ranks.split(",")]
    jobs = [(0, r) for r in ranks] + [(-1, r) for r in ranks] + [(i, r) for i in ids for r in ranks]
    chunks = []
    for pot in ((False, True) if a.pot else (False,)):
        part = [j for j in jobs if not (pot and j[0] <= 0)]
        n = max(1, math.ceil(len(part) / (a.jobs * 4)))
        for k in range(0, len(part), n):
            chunks.append((pot, part[k:k + n]))
    rows, bad = [], []

    tune_now = json.loads(TUNE.read_text(encoding="utf-8")) if TUNE.exists() else {}

    def work(c):
        pot, part = c
        args = ["mode=bench", "jobs=" + ",".join("%d:%d" % j for j in part), "seed=%d" % a.seed, "talents=%d" % a.talents]
        return run_godot(args + (["pot", "warm=6", "span=14"] if pot else ["warm=10", "span=40"]))

    with cf.ThreadPoolExecutor(a.jobs) as ex:
        for r, b in ex.map(work, chunks):
            rows += r
            bad += b
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / (a.name + ".json")).write_text(json.dumps({"rows": rows, "tune": tune_now}), encoding="utf-8")
    want = sum(len(c[1]) for c in chunks)
    print("measure %s: %d of %d rows, %d error lines -> %s" % (a.name, len(rows), want, len(bad), OUT / (a.name + ".json")))
    for line in sorted(set(bad))[:12]:
        print("  " + line)
    return 0 if len(rows) == want and not bad else 1


# The points of a run for whole builds: name -> (minute, her level, rank of every ability, attacking abilities). "early" is the start the
# user called good (22.12.2026): plain forms on rank 2 at minute 4; the others are measured against it.
LEVEL_POINTS = {"early": (4, 14, 2, 2), "mid": (9, 30, 5, 2), "late15": (15, 45, 9, 3), "late22": (22, 60, 9, 4), "late28": (28, 70, 9, 4)}
LEVEL_SCALES = {"early": [1.0], "mid": [1.0, .6, .4, .28, .2, .14], "late15": [1.0, .5, .3, .2, .14, .1, .07],
                "late22": [1.0, .5, .3, .2, .14, .1, .07], "late28": [1.0, .5, .3, .2, .14, .1, .07]}


def level(a):
    """Whole builds (the attacking abilities of that minute and one that protects her, without runes) at points of a run, all damage of abilities times a scale: which
    scale leaves as many enemies at her as the start of the run does?"""
    import random
    rnd = random.Random(a.seed)
    cat = catalog()
    act = [i for i in ids_of("active", None)]
    pas = [i for i in ids_of("passive", None)]
    plain_a = [i for i in act if cat[str(i)].get("pool")]
    plain_p = [i for i in pas if cat[str(i)].get("pool")]
    jobs = []
    for name, (minute, hlevel, rank, places) in LEVEL_POINTS.items():
        if a.points and name not in a.points.split(","):
            continue
        r2 = random.Random(a.seed)           # the same builds at every late point
        for b in range(a.builds):
            src_a, src_p = (plain_a, plain_p) if name == "early" else (act, pas)
            build = r2.sample(src_a, places) + r2.sample(src_p, 1)
            for sc in ([1.0] if a.tuned else LEVEL_SCALES[name]):
                jobs.append((name, b, sc, ["mode=bench", "jobs=%s:%d" % ("+".join(map(str, build)), rank), "minute=%d" % minute, "hlevel=%d" % hlevel,
                                           "scale=%g" % sc, "warm=15", "span=75", "bot", "seed=%d" % (3 + b), "talents=%d" % a.talents]))
    out = []

    def work(j):
        rows, bad = run_godot(j[3])
        return j, rows, bad

    with cf.ThreadPoolExecutor(a.jobs) as ex:
        for j, rows, bad in ex.map(work, jobs):
            for r in rows:
                r.update(point=j[0], b=j[1])
                out.append(r)
            for line in bad[:2]:
                print("  " + line)
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / ("level_" + a.name + ".json")).write_text(json.dumps(out), encoding="utf-8")
    print("level %s: %d of %d rows" % (a.name, len(out), len(jobs)))
    return level_report(a)


def level_report(a):
    rows = json.loads((OUT / ("level_" + a.name + ".json")).read_text(encoding="utf-8"))

    print("| Punkt | Faktor | an ihr (Median) | an ihr (Viertel) | Anteil Faehigkeiten | Kills/min | Schaden an ihr/min | erreichen sie | Stuerze/min | im Bild |")
    print("|---|---|---|---|---|---|---|---|---|---|")
    for name in LEVEL_POINTS:
        for sc in sorted({r["scale"] for r in rows if r["point"] == name}, reverse=True):
            g = [r for r in rows if r["point"] == name and r["scale"] == sc]
            near = sorted(r["near"] for r in g)
            sh = med([(r["horde"] + r["elite"]) / max(1.0, r["horde"] + r["elite"] + r["weapon"]) for r in g])
            mean = lambda k: sum(r[k] for r in g) / len(g)
            print("| %s | %g | %.1f | %.1f - %.1f | %.0f %% | %.0f | %.0f | %.0f %% | %.2f | %.0f |" % (
                name, sc, med(near), near[len(near) // 4], near[(3 * len(near)) // 4], sh * 100, med([r["kills"] for r in g]),
                mean("taken"), 100 * mean("reach"), mean("falls"), mean("around")))
    return 0


def load(name):
    """(rows by (id, rank, pot), the factors the measurement ran with)."""
    d = json.loads((OUT / (name + ".json")).read_text(encoding="utf-8"))
    T = {}
    for r in d["rows"]:
        T[(int(r["id"]), int(r["rank"]), bool(r["pot"]))] = r
    return T, d.get("tune", {})


def med(v):
    v = sorted(v)
    return v[len(v) // 2] if v else 0.0


def goals(T):
    """What counts as value 1 at each rank: the middle of the abilities that live from the horde and the middle of the
    best on one target, active and passive apart."""
    G = {}
    for rank in sorted({k[1] for k in T}):
        rows = [r for (sid, rk, pot), r in T.items() if rk == rank and not pot and sid > 0]
        out = {}
        for key, active in (("a", True), ("p", False)):
            g = [r for r in rows if bool(r["active"]) == active and r["id"] not in NO_DAMAGE and r["id"] not in WEAPON_BOOST]
            odds = [r["horde"] / max(1.0, r["weapon"]) for r in g]
            area = [o for o, r in zip(odds, g) if r["horde"] > 3 * r["elite"]]
            top = sorted((r["elite"] for r in g), reverse=True)[:(8 if active else 6)]
            out[key] = {"odds": med(area), "elite": med(top)}
        G[rank] = out
    return G


def judge(T, G, sid, rank, hits):
    """What the ability is worth against the goals of its rank."""
    real = T[(sid, rank, False)]
    g = G[rank]["a" if real["active"] else "p"]
    odds = real["horde"] / max(1.0, real["weapon"])
    d = discount(sid)
    v_h, v_e = odds / max(1e-6, g["odds"]), real["elite"] / max(1e-6, g["elite"])
    value = max(v_h, v_e) / (1 - d)
    per_cast = real["hits"] * 40.0 / max(1.0, real["casts"]) if real["active"] else 0.0
    if real["active"]:
        bound = HIT_WIDE if per_cast >= WIDE_FROM else (HIT_NARROW if per_cast >= NARROW_FROM else 0.0)
    else:
        bound = HIT_WIDE if real["form"] in WIDE_PASSIVE else HIT_NARROW
    return dict(real=real, odds=odds, share=odds / (1 + odds), v_h=v_h, v_e=v_e, value=value, discount=d, hit=hits.get((sid, rank), 0.0),
                per_cast=per_cast, bound=bound, by="H" if v_h >= v_e else "E")


def hit_sizes(pot_name, tune_now):
    """The size of a hit (share of a warrior's life) of every ability and rank with the factors of now: read once
    with a horde that does not die and carried on with the factor."""
    if not pot_name:
        return {}
    T, tune_then = load(pot_name)
    out = {}
    for (sid, rank, pot), r in T.items():
        if pot and sid > 0:
            then = float(tune_then.get(str(sid), {}).get(str(rank), 1.0))
            now = float(tune_now.get(str(sid), {}).get(str(rank), 1.0))
            out[(sid, rank)] = r["hit_half"] * now / max(1e-6, then)
    return out


def factor_for(j, damp, lo=0.25, hi=4.0):
    """The step that brings the ability to value 1 (at most a factor of four in one round) and whether the bound of
    a hit holds it lower."""
    f = min(hi, max(lo, (1 / max(1e-6, j["value"])) ** damp))
    capped = False
    if j["bound"] > 0 and j["hit"] * f > j["bound"]:
        f = j["bound"] / j["hit"]
        capped = True
    return f, capped


def report(a):
    T, tune_now = load(a.name)
    G = goals(load(a.goal)[0]) if a.goal else goals(T)
    hits = hit_sizes(a.pot, tune_now)
    cat = catalog()
    lines = ["# Messung der Faehigkeiten: %s" % a.name, ""]
    for rank in sorted({k[1] for k in T}):
        w, ws = T[(0, rank, False)], T[(-1, rank, False)]
        lines.append("## Rang %d (Minute %g, Stufe %d): Waffe an der Horde %.0f/s, an einem Ziel %.0f/s, Krieger %.0f Leben, %.1f Gegner an ihr"
                     % (rank, w["minute"], w["level"], w["weapon"], ws["weapon"], w["warrior"], w["near"]))
        lines.append("Wert 1 heisst: aktive %.2f der Waffe an der Horde oder %.0f/s an einem Ziel; passive %.2f oder %.0f/s"
                     % (G[rank]["a"]["odds"], G[rank]["a"]["elite"], G[rank]["p"]["odds"], G[rank]["p"]["elite"]))
        lines.append("")
        lines.append("| ID | Faehigkeit | Form | Faktor | Horde/s | Anteil | Ziel/s | Treffer (Leben) | je Einsatz | an ihr | Heilung/s | Abzug | Wert |")
        lines.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
        vals = {True: [], False: []}
        for sid in sorted({k[0] for k in T if k[0] > 0}):
            if (sid, rank, False) not in T:
                continue
            j = judge(T, G, sid, rank, hits)
            r = j["real"]
            if sid not in NO_DAMAGE and sid not in WEAPON_BOOST:
                vals[bool(r["active"])].append(j["value"])
            over = j["bound"] > 0 and j["hit"] > j["bound"] * 1.02
            lines.append("| %d | %s | %s | %.3f | %.0f | %.0f %% | %.0f | %.2f%s | %.1f | %.1f | %.2f | %d %% | %.2f %s |" % (
                sid, cat[str(sid)]["title"], r["form"], float(tune_now.get(str(sid), {}).get(str(rank), 1.0)), r["horde"], j["share"] * 100, r["elite"],
                j["hit"], " !" if over else "", j["per_cast"], r["near"], r["heal"], round(j["discount"] * 100), j["value"], j["by"]))
        lines.append("")
        for active in (True, False):
            vs = sorted(vals[active])
            if vs:
                band = sum(1 for v in vs if .8 <= v <= 1.25)
                lines.append("%s: Wert Mitte %.2f, kleinster %.2f, groesster %.2f; %d von %d zwischen 0,8 und 1,25"
                             % ("Aktive" if active else "Passive", med(vs), vs[0], vs[-1], band, len(vs)))
        lines.append("")
    if a.md:
        Path(a.md).write_text("\n".join(lines), encoding="utf-8")
        print("report -> %s" % a.md)
    for line in lines:
        if line.startswith("##") or line.startswith("Wert") or line.startswith("Aktive") or line.startswith("Passive"):
            print(line)
    return 0


def tune(a):
    T, tune_then = load(a.name)
    G = goals(load(a.goal)[0]) if a.goal else goals(T)
    hits = hit_sizes(a.pot, tune_then)
    new = {k: dict(v) for k, v in tune_then.items()}
    changed = capped_n = 0
    for sid in sorted({k[0] for k in T if k[0] > 0}):
        if sid in NO_DAMAGE or sid in WEAPON_BOOST:
            continue
        cur = new.setdefault(str(sid), {})
        for rank in RANKS:
            if (sid, rank, False) not in T:
                continue
            f, capped = factor_for(judge(T, G, sid, rank, hits), a.damp)
            capped_n += capped
            was = float(cur.get(str(rank), 1.0))
            now = round(min(a.max, max(a.min, was * f)), 4)
            changed += abs(now / was - 1) > 0.03
            cur[str(rank)] = now
    print("tune %s: %d factors change by more than 3 %%, %d held by the bound of a hit (damp %.2f)" % (a.name, changed, capped_n, a.damp))
    if a.write:
        return write_tune(new)
    return 0


def write_tune(new):
    TUNE.write_text(json.dumps(new, indent=0, sort_keys=True), encoding="utf-8")
    code = subprocess.run([sys.executable, str(Path(__file__).with_name("build_abilities.py"))]).returncode
    print("written -> %s, abilities.json rebuilt (exit %d)" % (TUNE.relative_to(ROOT), code))
    return code


def start(a):
    """Round 0: every ability gets the level of its rank (LEVEL); the measuring rounds make them equal from there."""
    new = {}
    for sid in ids_of("all", None):
        if sid in NO_DAMAGE or sid in WEAPON_BOOST:
            continue
        new[str(sid)] = {str(r): LEVEL[r] for r in RANKS}
    return write_tune(new)


def runs(a):
    specs = [(lv, sd) for lv in a.levels.split(",") for sd in a.seeds.split(",")]
    out = []

    def work(spec):
        args = ["mode=run", "level=%s" % spec[0], "seed=%s" % spec[1], "talents=%d" % a.talents, "min=%d" % a.min] + (["weapon"] if a.weapon else []) + (["gear=1"] if a.gear else []) + a.extra
        return run_godot(args, timeout=4 * 3600)

    with cf.ThreadPoolExecutor(max(1, min(a.jobs, len(specs)))) as ex:
        for r, b in ex.map(work, specs):
            out += r
            for line in sorted(set(b))[:5]:
                print("  " + line)
    OUT.mkdir(parents=True, exist_ok=True)
    halls = [r for r in out if "kills" not in r]         # the fights in the boss places (HALL)
    out = [r for r in out if "kills" in r]
    (OUT / ("halls_" + a.name + ".json")).write_text(json.dumps(halls), encoding="utf-8")
    for h in sorted(halls, key=lambda h: (h["level_i"], h["seed"], h["minute"])):
        print("Bosshalle: Level %d Lauf %d Minute %d %s: %.0f s, %d Tode, Schaden an ihr %.0f, Stufe %d" % (
            h["level_i"] + 1, h["seed"], h["minute"], h["boss"], h["seconds"], h["deaths"], h["taken"], h["hero_level"]))
    (OUT / ("runs_" + a.name + ".json")).write_text(json.dumps(out), encoding="utf-8")
    print("runs %s: %d lines of %d runs -> %s" % (a.name, len(out), len(specs), OUT / ("runs_" + a.name + ".json")))
    return runs_report(argparse.Namespace(names=[a.name]))


def runs_report(a):
    for name in a.names:
        rows = json.loads((OUT / ("runs_" + name + ".json")).read_text(encoding="utf-8"))
        print("## Ganze Laeufe: %s" % name)
        for lv in sorted({r["level_i"] for r in rows}):
            print("Level %d" % (lv + 1))
            print("| Minute | erreichen sie | an ihr | Anteil Faehigkeiten | Tode | Schaden an ihr | Heilung | Elite steht (s) | Stufe | Schaden (Mio) | Gegner | Raenge | Runen | Plaetze |")
            print("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
            for m in sorted({r["minute"] for r in rows if r["level_i"] == lv}):
                g = [r for r in rows if r["level_i"] == lv and r["minute"] == m]
                n = len(g)
                dmg = sum(r["weapon"] + r["ability"] + r["reaction"] + r["discharge"] for r in g)
                ab = sum(r["ability"] + r["reaction"] for r in g)
                el = [r["elite_life"] for r in g if r["elites"] > 0]
                print("| %d | %.0f %% | %.1f | %.0f %% | %.1f | %.0f | %.0f | %s | %.0f | %.2f | %.0f | %.0f | %.0f | %.0f |" % (
                    m, 100 * sum(r["reach"] for r in g) / n, sum(r["near"] for r in g) / n, 100 * ab / max(1.0, dmg), sum(r["deaths"] for r in g) / n,
                    sum(r["taken"] for r in g) / n, sum(r["healed"] for r in g) / n, ("%.0f" % (sum(el) / len(el))) if el else "-",
                    sum(r["hero_level"] for r in g) / n, dmg / n / 1e6, sum(r["kills"] for r in g) / n,
                    sum(r.get("ranks", 0) for r in g) / n, sum(r.get("runes", 0) for r in g) / n, sum(r.get("sockets", 0) for r in g) / n))
        print()
    return 0


# The pure heals: what the others are measured against (user 26.12.2026: half as much).
PURE = (750, 751, 752, 753, 754, 755, 756)
HEAL_PART = 0.5
GROW_LEAST = 0.05                  # every rank adds at least this part of the start to a heal
# What the bot does not do and a player does: the share of the time (Dreigestirn: triangles a second) counted for the fit.
BY_HAND = {310: .30, 311: .35, 730: .30, 735: 1 / 8}


def heal(a):
    """What every protecting ability heals a second when the bot plays: against the horde of the minute of its rank and
    against a boss that does not die. A row knows the worth of one deed it was measured with ("unit"), so measurements
    with different formulas count together (--also). --fit writes the formulas of ability_base.json "mend" so that each heals half of
    what the pure heals give against the horde (its rate there; build_abilities.py afterwards)."""
    base = json.loads(BASE.read_text(encoding="utf-8"))
    for name in filter(None, a.also.split(",")):
        a.old += json.loads((OUT / ("heal_" + name + ".json")).read_text(encoding="utf-8"))
    only = {int(x) for x in a.only.split(",")} if a.only else None
    ids = [i for i in ids_of("passive", only) if catalog()[str(i)].get("form_el") is not None]
    ranks = [int(x) for x in a.ranks.split(",")]
    scenes = [("", int(sd)) for sd in a.seeds.split(",") if sd] + [(k, 3) for k in a.bosses.split(",") if k]
    jobs = [(i, r, sc) for sc in scenes for r in ranks for i in ids]

    def work(job):
        i, r, (boss, seed) = job
        return run_godot(["mode=heal", "jobs=%d:%d" % (i, r), "seed=%d" % seed] + (["boss=" + boss] if boss else []), timeout=600)

    rows, bad = [], []
    with cf.ThreadPoolExecutor(a.jobs) as ex:
        for r, b in ex.map(work, jobs):
            rows += r
            bad += b
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / ("heal_" + a.name + ".json")).write_text(json.dumps(rows), encoding="utf-8")
    for line in sorted(set(bad))[:8]:
        print("  " + line)
    rows += a.old
    ranks = sorted({x["rank"] for x in rows})

    def mean(i, r, fight, per_unit=False):
        g = [x["heal"] / (x.get("unit", 1.0) if per_unit else 1.0) for x in rows if x["id"] == i and x["rank"] == r and bool(x["boss"]) == fight]
        return sum(g) / len(g) if g else 0.0

    pure = {(r, f): sum(mean(i, r, f) for i in PURE) / len(PURE) for r in ranks for f in (False, True)}
    print("| Zauber | " + " | ".join("Horde R%d" % r for r in ranks) + " | " + " | ".join("Boss R%d" % r for r in ranks) + " |")
    print("|---" * (1 + 2 * len(ranks)) + "|")
    print("| **reine Heilzauber** | " + " | ".join("%.2f" % pure[r, f] for f in (False, True) for r in ranks) + " |")
    for i in ids:
        print("| %d %s | " % (i, catalog()[str(i)]["title"]) + " | ".join("%.2f" % mean(i, r, f) for f in (False, True) for r in ranks) + " |")
    if a.fit:
        for i in ids:
            m = base["mend"].get(str(i))
            if m is None:
                continue
            want = []
            for r in ranks:
                got = BY_HAND[i] if i in BY_HAND else mean(i, r, False, True)
                if got > 0:
                    want.append((r, HEAL_PART * pure[r, False] / got))
            if len(want) < 2:
                print("no fit for %d: %s" % (i, want))
                continue
            # a line through the ranks, in shares of the value so the low ranks count as much as the high ones
            w = [1 / y ** 2 for _, y in want]
            sw, sx, sy = sum(w), sum(k * x for k, (x, _) in zip(w, want)), sum(k * y for k, (_, y) in zip(w, want))
            sxx, sxy = sum(k * x * x for k, (x, _) in zip(w, want)), sum(k * x * y for k, (x, y) in zip(w, want))
            slope = max(0.0, (sw * sxy - sx * sy) / (sw * sxx - sx * sx))
            start = max(0.0, (sy - slope * sx) / sw)
            if slope < GROW_LEAST * start:              # every rank is worth something: at least this much of the start
                slope = GROW_LEAST * sy / (sw + GROW_LEAST * sx)
                start = slope / GROW_LEAST
            m["heal"] = "%.4g+%.4g*lv" % (start, slope)
        BASE.write_text(json.dumps(base, ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")
    return 0


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--snap", action="store_true", help="measure from a frozen copy of scripts and data")
    sub = p.add_subparsers(dest="cmd", required=True)
    m = sub.add_parser("measure")
    m.add_argument("name")
    m.add_argument("--ranks", default="1,5,6,9")
    m.add_argument("--pot", action="store_true", help="also the size of a hit (a horde that does not die)")
    m.add_argument("--only", default="")
    m.add_argument("--kind", default="all")
    m.add_argument("--jobs", type=int, default=14)
    m.add_argument("--seed", type=int, default=3)
    m.add_argument("--talents", type=int, default=1)
    r = sub.add_parser("report")
    r.add_argument("name")
    r.add_argument("--md", default="")
    r.add_argument("--goal", default="", help="the measurement whose middle counts as value 1")
    r.add_argument("--pot", default="", help="the measurement that read the sizes of the hits")
    t = sub.add_parser("tune")
    t.add_argument("name")
    t.add_argument("--damp", type=float, default=.8)
    t.add_argument("--max", type=float, default=3.0)
    t.add_argument("--min", type=float, default=0.01)
    t.add_argument("--goal", default="")
    t.add_argument("--pot", default="")
    sub.add_parser("start")
    t.add_argument("--write", action="store_true")
    h = sub.add_parser("heal")
    h.add_argument("name")
    h.add_argument("--ranks", default="1,5,9")
    h.add_argument("--seeds", default="3,4")
    h.add_argument("--bosses", default="behemoth,silk")
    h.add_argument("--only", default="")
    h.add_argument("--jobs", type=int, default=12)
    h.add_argument("--also", default="", help="earlier measurements that count too when fitting")
    h.set_defaults(old=[])
    h.add_argument("--fit", action="store_true", help="write the formulas so each heals its part against the horde")
    w = sub.add_parser("runs")
    w.add_argument("name")
    w.add_argument("--levels", default="0,2")
    w.add_argument("--seeds", default="2,3")
    w.add_argument("--talents", type=int, default=1)
    w.add_argument("--min", type=int, default=30)
    w.add_argument("--jobs", type=int, default=8)
    w.add_argument("--weapon", action="store_true")
    w.add_argument("--gear", action="store_true", help="bring a full set of the level before")
    w.add_argument("--extra", action="append", default=[], help="another option of bench.gd, e.g. klass=mage")
    wr = sub.add_parser("runs-report")
    wr.add_argument("names", nargs="+")
    lv = sub.add_parser("level")
    lv.add_argument("name")
    lv.add_argument("--builds", type=int, default=16)
    lv.add_argument("--points", default="")
    lv.add_argument("--tuned", action="store_true", help="only scale 1: the check after the tuning")
    lv.add_argument("--jobs", type=int, default=16)
    lv.add_argument("--seed", type=int, default=7)
    lv.add_argument("--talents", type=int, default=1)
    a = p.parse_args()
    if a.snap:
        snapshot(str(getattr(a, "name", None) or a.cmd))
    return {"measure": measure, "report": report, "tune": tune, "runs": runs, "runs-report": runs_report, "level": level, "start": start, "heal": heal}[a.cmd](a)


if __name__ == "__main__":
    sys.exit(main())
