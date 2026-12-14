# K63 (14.12.2026): local listening page for the recorded sounds, old against new, with the source of every file.
#   python Audio/Sources/listen_page.py        writes %LOCALAPPDATA%\FirstGame-Tests\hoerprobe\index.html
# The page lives outside the project and is never published (Sonniss licence: no single files in public places).
# "New" is mixed here exactly as fg_sfx plays it (all layers of a cue together, each at min(1, 1.2/sqrt(layers))).
# "Old" comes from git: the 8-bit sounds as they were in commit OLD_REF, before K63 replaced them.
import html, io, json, os, re, subprocess, sys
import numpy as np
import soundfile as sf

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(os.environ["LOCALAPPDATA"], "FirstGame-Tests", "hoerprobe")
OLD_REF = "c3634cdaa"
ELS = ["ohne Element", "Feuer", "Eis", "Blitz", "Wind", "Erde", "Licht", "Dunkelheit"]
ELK = ["steel", "fire", "ice", "bolt", "wind", "earth", "light", "dark"]
FORMS = ["geschoss", "faecher", "strahl", "kette", "nova", "regen", "flaeche", "wirbel", "welle", "beschwoerung"]
VOICE = {410: ("Eisenwaechter", "b_golem"), 691: ("Winterwoelfe", "b_wolf"), 693: ("Sturmfalke", "b_falcon"), 694: ("Sandwurm", "b_worm"),
         696: ("Nachtraben", "b_raven")}  # Lavakroete, Donnerluchs, Lichtkranich: no recording (gaps)
PETS = [("Eisenhund", "b_dog"), ("Glutmotte", "b_moth+e_fire_cast"), ("Schattenkatze", "b_cat+e_dark_hit")]


def cues():
    t = io.open(os.path.join(ROOT, "scripts", "audio_manager", "audio_manager.gml"), encoding="utf-8").read()
    body = t[t.index("function fg_audio_cues()"):t.index("function fg_rec_slot(")]
    return dict(re.findall(r'(\w+):"([^"]+)"', body))


def slot_files(slot):
    out = []
    for i in range(1, 5):
        p = os.path.join(ROOT, "sounds", "sfx_rec_%s_%d" % (slot, i), "sfx_rec_%s_%d.wav" % (slot, i))
        if not os.path.exists(p): break
        out.append(p)
    return out


def mix(spec, v):
    """Variant v of cue spec as fg_sfx plays it; None when no layer exists."""
    L = [slot_files(s) for s in spec.split("+")]; L = [x for x in L if x]
    if not L: return None
    lg = min(1.0, 1.2 / len(L) ** .5); parts = [sf.read(x[v % len(x)], dtype="float32")[0] for x in L]
    y = np.zeros(max(len(p) for p in parts), "float32")
    for p in parts: y[:len(p)] += p * lg
    return y


def write_mix(spec, v):
    y = mix(spec, v)
    if y is None: return None
    name = "%s_%d.wav" % (re.sub(r"[^a-z0-9_]+", "-", spec), v + 1); p = os.path.join(OUT, "neu", name)
    if not os.path.exists(p): sf.write(p, np.clip(y, -1, 1), 44100, subtype="PCM_16")
    return "neu/" + name


def variants(spec):
    n = max([len(slot_files(s)) for s in spec.split("+")] + [0])
    return [u for u in (write_mix(spec, v) for v in range(n)) if u]


def old(cue):
    name = "sfx_fg_" + ("coin" if cue == "pickup" else cue); p = os.path.join(OUT, "alt", name + ".wav")
    if not os.path.exists(p):
        r = subprocess.run(["git", "show", "%s:sounds/%s/%s.wav" % (OLD_REF, name, name)], cwd=ROOT, capture_output=True)
        if r.returncode: return None
        io.open(p, "wb").write(r.stdout)
    return "alt/" + name + ".wav"


def player(u): return '<audio controls preload="none" src="%s"></audio>' % html.escape(u)


def sources(spec, prov):
    rows = []
    for s in spec.split("+"):
        for n in range(1, 5):
            e = prov.get("sfx_rec_%s_%d" % (s, n))
            if not e: break
            lib = e["file"].split("/")[0] if "/" in e["file"] else e["part"].rsplit("/", 1)[-1]
            rows.append("%s_%d: %s · <i>%s</i>" % (s, n, html.escape(lib), html.escape(os.path.basename(e["file"]))))
    return "<br>".join(rows)


def form_spec(k, el, sid=None):
    body = "f_geschoss" if k == "kette" else "f_" + k
    if sid in VOICE: return body + "+" + VOICE[sid][1]
    return body + "+e_%s_cast" % ELK[el + 1]


def main():
    for d in ("", "neu", "alt"): os.makedirs(os.path.join(OUT, d), exist_ok=True)
    prov = json.load(io.open(os.path.join(ROOT, "Audio", "Recorded", "sources.json"), encoding="utf-8"))
    C = cues(); H = []
    H.append("<h2>Fähigkeiten: Form + Element</h2><p>So klingt der Auslöser jeder aktiven Form mit jedem Element "
             "(Körper der Form und Element zusammen). Alt war fast überall derselbe Feuerball-Klang: %s</p>"
             % (player(old("skill_101")) if old("skill_101") else "nicht gefunden"))
    H.append("<table><tr><th>Form</th>" + "".join("<th>%s</th>" % e for e in ELS) + "</tr>")
    for k in FORMS:
        H.append("<tr><td>%s</td>" % k + "".join("<td>%s</td>" % "".join(player(u) for u in variants(form_spec(k, el))[:1]) for el in range(-1, 7)) + "</tr>")
    H.append("</table><h2>Beschwörung und Begleiter: eigene Stimmen</h2><table><tr><th>Wesen</th><th>neu</th><th>Quellen</th></tr>")
    for sid, (name, _) in VOICE.items():
        spec = form_spec("beschwoerung", -1, sid)
        H.append("<tr><td>%s</td><td>%s</td><td>%s</td></tr>" % (name, "".join(player(u) for u in variants(spec)), sources(spec, prov)))
    for name, spec in PETS:
        H.append("<tr><td>%s</td><td>%s</td><td>%s</td></tr>" % (name, "".join(player(u) for u in variants(spec)), sources(spec, prov)))
    H.append("</table><h2>Alle Klänge unter ihren alten Namen: alt gegen neu</h2><table><tr><th>Name</th><th>alt</th><th>neu (Varianten)</th><th>Quellen</th></tr>")
    for cue, spec in C.items():
        o = old(cue)
        H.append("<tr><td>%s<br><small>%s</small></td><td>%s</td><td>%s</td><td>%s</td></tr>"
                 % (cue, html.escape(spec), player(o) if o else "–", "".join(player(u) for u in variants(spec)), sources(spec, prov)))
    H.append("</table><h2>Alle Bausteine</h2><table><tr><th>Baustein</th><th>Varianten</th><th>Quellen</th></tr>")
    for s in sorted({v["cue"] for v in prov.values()}):
        H.append("<tr><td>%s</td><td>%s</td><td>%s</td></tr>" % (s, "".join(player(u) for u in variants(s)), sources(s, prov)))
    page = ("<!DOCTYPE html><meta charset=utf-8><title>FirstGame Hörprobe K63</title><style>body{font:14px sans-serif;margin:24px;"
            "background:#16171b;color:#ddd}table{border-collapse:collapse;margin-bottom:24px}td,th{border:1px solid #333;padding:4px 6px;"
            "vertical-align:top}audio{height:28px;width:150px;display:block}small,i{color:#999}</style><h1>Hörprobe: Klänge aus echten "
            "Aufnahmen (K63)</h1><p>Nur lokal, nicht teilen (Lizenz der Sonniss-Sammlungen). Urteil per Ohr: was nicht passt, "
            "einfach mit Namen nennen.</p>" + "".join(H))
    io.open(os.path.join(OUT, "index.html"), "w", encoding="utf-8").write(page)
    print(os.path.join(OUT, "index.html"))


if __name__ == "__main__":
    main()
