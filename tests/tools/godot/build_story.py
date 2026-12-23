"""The texts of the story for the Godot version: docs/Design/Geschichte & Welt.md -> godot/data/story.json.

    python tests/tools/godot/build_story.py          writes the file
    python tests/tools/godot/build_story.py check    only says whether the file still matches the note

The note is the one place where the sentences are written; change them there, then run this. The ids of the
sentences (what a save game has found) count the rows of a level and place in their order: add new rows below the old
ones of the same place, or a save game shows another sentence as found.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
NOTE = ROOT / "docs" / "Design" / "Geschichte & Welt.md"
OUT = ROOT / "godot" / "data" / "story.json"
PLACES = {"Ruine": "ruin", "Altar": "altar", "Quelle": "spring", "Lager": "camp"}
NAME = "ISEBRANDE"
# the end of level 9 (section 3 of the note, "Die zwei Enden")
ASK = "Wie heißt du?"
WRONG = "Dann frage ich weiter."
RIGHT = ["Du kommst spät.", "Aber freundlich."]
MAX_LEN = 90


def section(text, head):
    m = re.search(r"^### " + re.escape(head) + r"\n(.*?)(?=^##)", text, re.S | re.M)
    if m is None:
        raise SystemExit("section missing in the note: " + head)
    return m.group(1)


def table(part):
    rows = [[c.strip() for c in line.strip().strip("|").split("|")] for line in part.splitlines() if line.startswith("|")]
    return rows[2:]                       # without the heading and its line


def quotes(part, start):
    line = next(l for l in part.splitlines() if l.startswith(start))
    return re.findall(r"„([^“]+)“", line)


def build():
    text = NOTE.read_text(encoding="utf-8")
    out = {"name": NAME, "ask": ASK, "wrong": WRONG, "right": RIGHT}
    for s in [ASK, WRONG] + RIGHT:
        if "„%s“" % s not in text:
            raise SystemExit("not in the note any more: " + s)
    out["final"] = [{"id": "f%s" % r[0], "level": int(r[0]) - 1, "text": r[2]} for r in table(section(text, "Die neun Sätze der Endbosse"))]
    n = {}
    out["places"] = []
    for r in table(section(text, "Fundsätze")):
        key = "p%s_%s" % (r[0], PLACES[r[1]])
        n[key] = n.get(key, 0) + 1
        out["places"].append({"id": "%s_%d" % (key, n[key]), "level": int(r[0]) - 1, "place": PLACES[r[1]], "text": r[3]})
    out["items"] = [{"id": "i_" + r[0].lower(), "item": r[0], "text": r[1]} for r in table(section(text, "Gegenstände"))]
    rare = section(text, "Das Seltenste")
    out["whisper"] = [{"id": "w%d" % i, "text": s} for i, s in enumerate(quotes(rare, "- **Flüstern:**"), 1)]
    out["life"] = [{"id": "l%d" % i, "text": s} for i, s in enumerate(quotes(rare, "- **Leben verloren**"), 1)]
    cls = quotes(rare, "- **Klassenwahl:**")
    out["class"] = {"samurai": cls[0], "mage": cls[1]}
    problems = []
    if "".join(e["text"][0] for e in out["final"]) != NAME:
        problems.append("the initials of the nine sentences do not give " + NAME)
    for e in out["final"] + out["places"] + out["items"] + out["whisper"] + out["life"]:
        s = e["text"]
        if len(s) > MAX_LEN or "!" in s or re.search(r"\b(Tod|tot|tote[rns]?)\b", s, re.I) or ("König" in s and "Sumpf" in s):
            problems.append("breaks a rule of section 5: " + s)
    if problems:
        raise SystemExit("\n".join(problems))
    return json.dumps(out, ensure_ascii=False, indent=1) + "\n"


def main():
    data = build()
    if sys.argv[1:] == ["check"]:
        same = OUT.exists() and OUT.read_text(encoding="utf-8") == data
        print("story.json:", "PASS" if same else "FAIL (run tests/tools/godot/build_story.py)")
        return 0 if same else 1
    OUT.write_text(data, encoding="utf-8", newline="\n")
    d = json.loads(data)
    print("story.json: %d end bosses, %d places, %d items, %d whispers, %d lives" % tuple(len(d[k]) for k in ["final", "places", "items", "whisper", "life"]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
