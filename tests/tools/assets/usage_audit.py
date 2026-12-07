# -*- coding: utf-8 -*-
"""Which project resources and functions are no longer used?

Reads FirstGame.yyp and every GML / .yy file and reports, per resource type, the resources nothing refers to:
  - sprites, objects, rooms, sounds, scripts, tilesets, shaders registered in the project file
  - script functions that are defined but never called

A resource counts as used when its name appears
  - as an identifier in game code (scripts/, objects/),
  - in another resource's .yy file (object sprite, room instance, tileset sprite, parent object ...),
  - inside a string literal of the game code, or starts with a string literal that ends in "_" and is concatenated
    (dynamic names such as "spr_fg_"+actor+"_"+action+"_"+dir).
Test and QA code (tests/, QA/tools/) is listed separately: a resource only tests refer to is reported as "tests only".

usage: python tests/tools/assets/usage_audit.py [--json FILE] [--type sprites|objects|rooms|sounds|scripts|functions]
The tool only reads. Deleting is a separate, deliberate step.
"""
import argparse, io, json, os, re, sys
from collections import defaultdict

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
TYPES = ("sprites", "objects", "rooms", "sounds", "scripts", "tilesets", "shaders", "fonts")
IDENT = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")
STRING = re.compile(r'"((?:[^"\\\n]|\\.)*)"')
FUNC = re.compile(r"^\s*function\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(", re.M)


def read(path):
    with io.open(path, encoding="utf-8", errors="replace") as f:
        return f.read()


def project_resources(root):
    """name -> type, from the resource list of the project file."""
    text = read(os.path.join(root, "FirstGame.yyp"))
    out = {}
    for m in re.finditer(r'"name":"([^"]+)","path":"([a-z]+)/[^"]+\.yy"', text):
        if m.group(2) in TYPES:
            out[m.group(1)] = m.group(2)
    return out


def gml_files(root, tops):
    for top in tops:
        base = os.path.join(root, top)
        for dp, dn, fn in os.walk(base):
            dn[:] = [d for d in dn if d not in ("_legacy", "baseline", "logs", "data", "__pycache__")]
            for f in fn:
                if f.endswith(".gml"):
                    yield os.path.join(dp, f)


def strip_comments(code):
    code = re.sub(r"/\*.*?\*/", " ", code, flags=re.S)
    return re.sub(r"(?m)//[^\n]*$", " ", code) if '"' not in code else "\n".join(_strip_line(l) for l in code.split("\n"))


def _strip_line(line):
    """Cut a // comment that is not inside a string literal."""
    i, n, inside = 0, len(line), False
    while i < n:
        c = line[i]
        if c == "\\" and inside:
            i += 2; continue
        if c == '"':
            inside = not inside
        elif c == "/" and not inside and line[i:i + 2] == "//":
            return line[:i]
        i += 1
    return line


def scan(root):
    res = project_resources(root)
    idents = {"game": defaultdict(set), "tests": defaultdict(set)}     # identifier -> set of files
    literals = {"game": set(), "tests": set()}
    prefixes = {"game": set(), "tests": set()}
    funcs = {}                                                           # function -> defining file
    for scope, tops in (("game", ("scripts", "objects")), ("tests", ("tests", os.path.join("QA", "tools")))):
        for path in gml_files(root, tops):
            code = strip_comments(read(path)); rel = os.path.relpath(path, root).replace("\\", "/")
            if scope == "game":
                for m in FUNC.finditer(code):
                    funcs.setdefault(m.group(1), rel)
            for m in STRING.finditer(code):
                lit = m.group(1); literals[scope].add(lit)
                if lit.endswith("_") and len(lit) >= 4:
                    prefixes[scope].add(lit)
            bare = STRING.sub(' "" ', code)
            for m in IDENT.finditer(bare):
                idents[scope][m.group(0)].add(rel)
            # identifiers inside strings (script names given as text, e.g. asset_get_index("name"))
            for lit in STRING.findall(code):
                for m in IDENT.finditer(lit):
                    idents[scope]["\x00" + m.group(0)].add(rel)
    # references from other resources' .yy files
    yy_refs = defaultdict(set)
    for kind in TYPES:
        base = os.path.join(root, kind)
        if not os.path.isdir(base): continue
        for name in os.listdir(base):
            p = os.path.join(base, name, name + ".yy")
            if not os.path.isfile(p): continue
            for m in re.finditer(r'"name":"([A-Za-z_][A-Za-z0-9_]*)",\s*"path":"([a-z]+)/', read(p)):
                if m.group(1) != name and m.group(1) in res:
                    yy_refs[m.group(1)].add(kind + "/" + name)
    # options (start room is the first room in the room order; splash etc.)
    yyp = read(os.path.join(root, "FirstGame.yyp"))
    m = re.search(r'"RoomOrderNodes":\[(.*?)\]', yyp, re.S)
    room_order = re.findall(r'"name":"([^"]+)"', m.group(1)) if m else []
    return res, idents, literals, prefixes, funcs, yy_refs, room_order


def classify(root):
    res, idents, literals, prefixes, funcs, yy_refs, room_order = scan(root)
    report = {t: {"unused": [], "tests_only": [], "dynamic_only": []} for t in TYPES}
    for name, kind in sorted(res.items()):
        own = (kind + "/" + name + "/", "scripts/" + name + "/")
        def used_in(scope):
            files = idents[scope].get(name, set()) | idents[scope].get("\x00" + name, set())
            if kind in ("scripts", "objects"):
                files = {f for f in files if not f.startswith(kind + "/" + name + "/")}
            return bool(files) or name in literals[scope]
        def dynamic(scope):
            return any(name.startswith(p) for p in prefixes[scope])
        game = used_in("game") or bool(yy_refs.get(name)) or (kind == "rooms" and room_order[:1] == [name])
        if kind == "scripts":
            continue   # a script resource is used through its functions (see below)
        if game: continue
        if dynamic("game"):
            report[kind]["dynamic_only"].append(name)
            report[kind].setdefault("prefixes", {}).setdefault(max((p for p in prefixes["game"] if name.startswith(p)), key=len), []).append(name)
        elif used_in("tests") or dynamic("tests"): report[kind]["tests_only"].append(name)
        else: report[kind]["unused"].append(name)
    # functions
    freport = {"unused": [], "tests_only": []}
    per_script = defaultdict(lambda: [0, 0])
    for fn, where in sorted(funcs.items()):
        files = (idents["game"].get(fn, set()) | idents["game"].get("\x00" + fn, set()))
        calls = 0
        for f in files:
            code = strip_comments(read(os.path.join(root, f)))
            calls += len(re.findall(r"(?<![A-Za-z0-9_])" + re.escape(fn) + r"(?![A-Za-z0-9_])", code))
        per_script[where][0] += 1
        if calls > 1: continue                                  # more than the definition itself
        tests = idents["tests"].get(fn, set()) | idents["tests"].get("\x00" + fn, set())
        (freport["tests_only"] if tests else freport["unused"]).append((fn, where))
        per_script[where][1] += 1
    # script resources whose every function is unused
    for where, (total, dead) in per_script.items():
        if total and total == dead:
            report["scripts"]["unused"].append(where.split("/")[1])
    report["functions"] = freport
    return report


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--json"); ap.add_argument("--type"); ap.add_argument("--root", default=ROOT)
    a = ap.parse_args()
    rep = classify(a.root)
    if a.json:
        with io.open(a.json, "w", encoding="utf-8") as f:
            json.dump(rep, f, indent=1, ensure_ascii=False)
    for kind in list(TYPES) + ["functions"]:
        if a.type and a.type != kind: continue
        r = rep[kind]
        print("== %s: %d unused, %d tests only%s" % (kind, len(r["unused"]), len(r["tests_only"]),
              ", %d only through a name prefix" % len(r["dynamic_only"]) if "dynamic_only" in r else ""))
        for key in ("unused", "tests_only"):
            items = r[key]
            if not items: continue
            print("  -- " + key)
            for it in items[:400 if a.type else 40]:
                print("     " + (it if isinstance(it, str) else "%s  (%s)" % it))
            if len(items) > (400 if a.type else 40): print("     ... %d more (use --type %s)" % (len(items) - 40, kind))
        # Names that are only reached through a concatenated prefix cannot be judged by the tool: check each family by
        # hand against the code that builds the name (which values can the variable part take?).
        for prefix, names in sorted(r.get("prefixes", {}).items(), key=lambda kv: -len(kv[1])):
            print("  -- by prefix %-24s %4d  e.g. %s" % ('"' + prefix + '"', len(names), names[0]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
