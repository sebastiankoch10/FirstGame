class_name Review
extends RefCounted
## The Review-Center of the Godot version (review_center of the GameMaker version, K81 package 6 part 6): the user
## starts the scenarios of review/registry.json from the title, plays them with the real systems and gives each a
## verdict in the pause, "Gut" or "Nicht gut" (komplett weg or anders umsetzen), with a comment.
## The registry comes as res://data/review_registry.json (tests/tools/review/review.py build writes it, never by hand).
## The verdicts go where the template writes them, %LOCALAPPDATA%\FirstGame\review_approvals.json (temp file and
## rename, the old one kept as .bak, a damaged one copied aside) plus the append-only review_approvals.log, so
## review.py sync reads both games the same way; the records say engine "godot". Agents never write verdicts: the
## tests use a folder of their own (dir) and mark theirs as test verdicts, which review.py ignores.
## A scenario starts as a test of the title (TestMenu.launch, Saves.launch["opts"]): boss scenarios as the boss test
## of the Versunkener Tempel, scenes and showrooms as the free scene; what the Godot version has no counterpart for is
## named in a line at the start (missing()).

const ENABLED := true              # REVIEW_CENTER_ENABLED: false hides the entry of the title for a release
const DATA := "res://data/review_registry.json"
const COMMENT_MAX := 600           # REVIEW_COMMENT_MAX
const FILTERS := ["Offen", "Freigegeben", "Nicht gut", "Archiv"]
const NOTE_COL := Color8(150, 220, 255)
# the bosses of the template under their names here; a miniboss of the template is "mini_<key>"
const BOSS_KEYS := {"storm_warden": "dragon"}
# the classes of the template: the Held swings the sword as the Samurai does; the Waldlaeufer is not in the Godot
# version yet (Bugs & Ideen), his scenarios play with the Samurai
const CLASS_KEYS := {"Mage": "mage", "Samurai": "samurai", "Sword": "samurai", "Ranger": "samurai"}
const CLASS_NAMES := {"Mage": "Arkanistin", "Samurai": "Samurai", "Sword": "Held", "Ranger": "Waldlaeufer"}
# keys of a scenario without a counterpart here (the talent net of K80 has other nodes, the choreographed sequences and
# the magnet orb of the template are not ported)
const NOT_HERE := {"talents": "Talente", "talent_points": "Talentpunkte", "sequence": "Sequenz", "magnet_orb": "Magnetkugel"}

static var dir := ""               # the folder of the verdicts; empty: %LOCALAPPDATA%/FirstGame (tests set their own)
static var test := false           # the verdicts are test verdicts (only the tests), and only those count then
static var current := {}           # the entry of the scenario in play ({}: none): the pause shows its tab
static var start := {}             # where she and the boss stood at the start (Positionen zuruecksetzen)
static var back := false           # "Zurueck zum Review-Center": the title opens the list again
static var ui := {"filter": 0, "sel": 0, "scroll": 0}   # the list keeps its place for the program run
static var _entries: Array = []
static var _local: Array = []
static var _loaded := false

# ---------------------------------------------------------------- the registry

## The entries of the registry in its order (review_entries); [] when the file is missing.
static func entries() -> Array:
	if _entries.is_empty() and FileAccess.file_exists(DATA):
		var d = _parse(FileAccess.get_file_as_string(DATA))
		if d is Dictionary and d.get("entries") is Array:
			_entries = d["entries"]
	return _entries

static func find(id: String) -> Dictionary:
	for e in entries():
		if String(e.get("id", "")) == id:
			return e
	return {}

## The Review-Center stands in the title when it is on and has entries.
static func available() -> bool:
	return ENABLED and not entries().is_empty()

# ---------------------------------------------------------------- the verdicts of the user

## JSON text as data, null when it is not (quietly: a damaged file is expected and handled).
static func _parse(t: String) -> Variant:
	var J := JSON.new()
	return J.data if J.parse(t) == OK else null

static func folder() -> String:
	if dir != "":
		return dir
	var la := OS.get_environment("LOCALAPPDATA")
	return (la if la != "" else OS.get_user_data_dir()).replace("\\", "/") + "/FirstGame"

## Every verdict record (review_local_load): the append-only log in the order of saving, then what only the JSON
## holds (a log line that failed); a damaged JSON loses nothing the log has.
static func load_local() -> Array:
	var list: Array = []
	var seen := {}
	var lg := folder() + "/review_approvals.log"
	if FileAccess.file_exists(lg):
		for line in FileAccess.get_file_as_string(lg).split("\n"):
			if line.strip_edges().length() < 2:
				continue
			var a = _parse(line)
			if a is Dictionary and not seen.has(String(a.get("uid", ""))):
				list.append(a)
				seen[String(a.get("uid", ""))] = true
	var j := folder() + "/review_approvals.json"
	if FileAccess.file_exists(j):
		var d = _parse(FileAccess.get_file_as_string(j))
		if d is Dictionary and d.get("approvals") is Array:
			for a in d["approvals"]:
				if a is Dictionary and not seen.has(String(a.get("uid", ""))):
					list.append(a)
					seen[String(a.get("uid", ""))] = true
	_local = list
	_loaded = true
	return list

static func local() -> Array:
	if not _loaded:
		load_local()
	return _local

## The latest verdict of the user for this revision ({} none): the newest time, the later record within the same
## second; old records without a verdict count as "good". Test verdicts count only while `test` is on, the user's
## only while it is off.
static func verdict(id: String, rev: int) -> Dictionary:
	var out := {}
	var best := ""
	for a in local():
		if String(a.get("id", "")) == id and int(a.get("revision", -1)) == rev and bool(a.get("test", false)) == test:
			var at := String(a.get("at", a.get("approved_at", "")))
			if at >= best:
				best = at
				out = a
	return out

## open | local (good in the game, waiting for the sync) | local_bad | approved | processed | rejected | superseded |
## withdrawn (review_state): a newer verdict in the game counts until the next sync.
static func state(e: Dictionary) -> String:
	var st := String(e.get("status", "pending"))
	if st == "superseded":
		return st
	var v := verdict(String(e["id"]), int(e.get("revision", 1)))
	if not v.is_empty() and st != "processed" and st != "rejected":
		return "local_bad" if String(v.get("verdict", "good")) == "bad" else "local"
	if st in ["processed", "approved", "rejected", "withdrawn"]:
		return st
	return "open"

## The tabs of the list (review_filter_match): 0 Offen, 1 Freigegeben, 2 Nicht gut, 3 Archiv.
static func matches(f: int, st: String) -> bool:
	match f:
		0:
			return st == "open"
		1:
			return st == "local" or st == "approved"
		2:
			return st == "local_bad" or st == "rejected"
	return st in ["processed", "superseded", "withdrawn"]

static func count(f: int) -> int:
	var n := 0
	for e in entries():
		if matches(f, state(e)):
			n += 1
	return n

## The rows of a tab: the category as a heading, then its entries, categories in the order of the registry.
static func rows(f: int) -> Array:
	var cats: Array = []
	for e in entries():
		if matches(f, state(e)) and not cats.has(e["category"]):
			cats.append(e["category"])
	var out: Array = []
	for c in cats:
		out.append({"header": true, "text": c})
		for e in entries():
			var st := state(e)
			if e["category"] == c and matches(f, st):
				out.append({"header": false, "entry": e, "state": st})
	return out

## Writes the verdict of the user for an entry (review_save_verdict): "good" with "keep", or "bad" with "remove" or
## "change", and the comment as typed. True when it reads back.
static func save(e: Dictionary, v: String, decision: String, comment: String) -> bool:
	var d := folder()
	DirAccess.make_dir_recursive_absolute(d)
	var stamp := Time.get_datetime_string_from_system(false, false)
	var id := String(e["id"])
	var rev := int(e.get("revision", 1))
	var rec := {"uid": "%s@%d@%s@%d" % [id, rev, stamp, Time.get_ticks_usec() % 100000], "id": id, "revision": rev,
		"verdict": v, "decision": decision, "comment": comment.strip_edges().left(COMMENT_MAX), "at": stamp,
		"source": "godot_pause_dialog", "engine": "godot", "test": test, "project": "FirstGame", "title": String(e.get("title", ""))}
	if v == "good":
		rec["approved_at"] = stamp
	var path := d + "/review_approvals.json"
	var list: Array = []
	if FileAccess.file_exists(path):
		var t := FileAccess.get_file_as_string(path)
		var p = _parse(t) if t.strip_edges() != "" else {"approvals": []}
		if p is Dictionary and p.get("approvals") is Array:
			list = p["approvals"]
		else:                                # never drop old data silently
			DirAccess.copy_absolute(path, d + "/review_approvals_damaged_%d.json" % Time.get_ticks_usec())
	list.append(rec)
	var tmp := d + "/review_approvals.tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"schema": 1, "note": "Persoenliche Freigaben aus dem Review-Center. Nicht von Hand aendern.", "approvals": list}, "  "))
	f.close()
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(d + "/review_approvals.bak"):
			DirAccess.remove_absolute(d + "/review_approvals.bak")
		DirAccess.rename_absolute(path, d + "/review_approvals.bak")
	DirAccess.rename_absolute(tmp, path)
	var lp := d + "/review_approvals.log"
	var lg := FileAccess.open(lp, FileAccess.READ_WRITE if FileAccess.file_exists(lp) else FileAccess.WRITE)
	if lg != null:
		lg.seek_end()
		lg.store_line(JSON.stringify(rec))
		lg.close()
	load_local()
	return String(verdict(id, rev).get("uid", "")) == rec["uid"]

# ---------------------------------------------------------------- the scenario

## The minute of a scenario (review_minute): its own, else 15 for a boss and 0 for a scene.
static func minute(s: Dictionary) -> int:
	return int(s.get("minute", 15 if String(s.get("type", "")) == "boss" else 0))

## The stage of the boss abilities (review_unlock): 3, 6, 9 as 1, 2, 3; without one minute 5 / 10 / from 15.
static func stage(s: Dictionary) -> int:
	var m := minute(s)
	var u := int(s.get("unlock", 9 if m >= 15 else (6 if m >= 10 else 3)))
	return clampi(ceili(u / 3.0), 1, 3)

## The key of a boss of the template here, "" when the Godot version has no such boss.
static func boss_key(gm: String) -> String:
	var k := String(BOSS_KEYS.get(gm, gm.trim_prefix("mini_")))
	return k if Bosses.DEFS.has(k) else ""

static func class_name_of(s: Dictionary) -> String:
	return String(CLASS_NAMES.get(String(s.get("class", "Sword")), "Held"))

## What the title hands the game for an entry (review_start): class, level and options; {} when it cannot start here.
static func launch(e: Dictionary) -> Dictionary:
	if e.is_empty():
		return {}
	var s: Dictionary = e.get("scenario", {})
	var o := {"test": "", "review": String(e["id"]), "seed": str(int(s.get("seed", 1337)))}
	var level := clampi(int(s.get("arena", s.get("level_index", 0))), 0, Campaign.count() - 1)
	var build := String(s.get("build", "balanced"))
	if String(s.get("type", "")) == "boss":
		var key := boss_key(String(s.get("boss", "")))
		if key == "":
			return {}
		level = Campaign.DEFAULT           # as the boss test: the floor plan of the Versunkener Tempel with its boss place
		o.merge({"boss": key, "stage": str(stage(s)), "difficulty": str(float(s.get("difficulty", 1)))})
		var ab := int(s.get("ability", -1))
		var be: Array = TestMenu.boss_entry(key)
		if ab > 0 and be[0] == key and ab <= (be[4] as Array).size():
			o["ability"] = String(be[4][ab - 1][0])
		if build == "random":
			o["random_build"] = ""
		elif build == "empty":
			o["bare"] = ""
		if s.has("boss_hp"):
			o["boss_hp"] = str(float(s["boss_hp"]))
	else:
		var m := minute(s)
		o.merge({"scene": "", "time": str(m * 60), "talents": "0"})
		if build != "empty":
			o["preset"] = str(maxi(5, m))
			if build == "random":
				o["random_build"] = ""
		if String(s.get("type", "")) == "showroom" or String(s.get("enemies", "normal")) == "none":
			o["noenemies"] = ""
	if s.has("level"):
		o["level"] = str(int(s["level"]))
	if bool(s.get("invulnerable", false)):
		o["protect"] = ""
	var g = s.get("godot", {})               # options of main.gd for the Godot version, written by an agent
	if g is Dictionary:
		for k in g:
			o[String(k)] = str(g[k])
	return {"class": String(CLASS_KEYS.get(String(s.get("class", "Sword")), "samurai")), "level": level, "opts": o}

## Why an entry does not start here ("" when it does).
static func blocked(e: Dictionary) -> String:
	var s: Dictionary = e.get("scenario", {})
	if String(s.get("type", "")) == "boss" and boss_key(String(s.get("boss", ""))) == "":
		return "Den Boss %s gibt es in der Godot-Fassung nicht." % String(s.get("boss", ""))
	return ""

## What of the scenario the Godot version leaves out (shown at the start and in the list).
static func missing(e: Dictionary) -> Array:
	var s: Dictionary = e.get("scenario", {})
	var out: Array = []
	for k in NOT_HERE:
		if s.has(k):
			out.append(NOT_HERE[k])
	if String(s.get("class", "")) == "Ranger":
		out.append("Waldlaeufer (spielt als Samurai)")
	if s.has("boss_offset"):
		out.append("Abstand des Bosses")
	return out

## The rest of a scenario after the start (review_after_start), with the real systems: abilities and their ranks,
## equipment worn and in the backpack, her life, a pack of enemies round her; a line names the scenario.
static func setup_game(sim, e: Dictionary) -> void:
	var s: Dictionary = e.get("scenario", {})
	var A: Abilities = sim.abilities
	var sp = s.get("spells")
	if sp is Array:
		if bool(s.get("spells_replace", false)):
			A.active.clear()
			A.passive.clear()
		for one in sp:
			var id := int(one.get("id", 0))
			if AbilityData.has(id):
				A.give(sim, id, clampi(int(one.get("level", 1)), 1, 9))
	var G: Gear = sim.gear
	var g := int(s.get("gear", -1))
	if g >= 0:
		for slot in Gear.SLOTS:
			G.equip(sim, G.generate(slot, clampi(g, 0, 3), G.item_level(sim) + g))
	for it in s.get("gear_items", []):
		G.equip(sim, G.generate(String(it.get("slot", "chest")), clampi(int(it.get("rarity", 1)), 0, 3), G.item_level(sim) + int(it.get("bonus", 0))))
	for it in s.get("backpack", []):
		if G.bag.size() < Gear.BAG:
			G.bag.append(G.generate(String(it.get("slot", "chest")), clampi(int(it.get("rarity", 1)), 0, 3), G.item_level(sim) + int(it.get("bonus", 0))))
	sim.refresh_stats()
	sim.hero.hp = sim.hero.max_hp * clampf(float(s.get("hp", 1.0)), 0.01, 1.0)
	sim.hero.hp_trail = sim.hero.hp
	var pk = s.get("enemy_pack")
	if pk is Dictionary:
		var H: Horde = sim.horde
		var n := int(pk.get("count", 6))
		var d := float(pk.get("radius", 220))
		for k in n:
			var a := k * 360.0 / maxf(1.0, n)
			var p: Vector2 = sim.map.resolve(sim.hero.x + U.ldx(d, a), sim.hero.y + U.ldy(d, a), Horde.BODY_R)
			H.spawn_base(sim, p.x, p.y)
	sim.take_events()
	current = e
	mark_start(sim)
	var gone := missing(e)
	var line := "Review: %s  (Esc: pruefen, Gut oder Nicht gut)" % String(e.get("title", ""))
	if not gone.is_empty():
		line += "  -  nicht in Godot: " + ", ".join(gone)
	sim.emit({"t": "test_start", "text": line, "col": NOTE_COL})

## Where she and the boss stand now (Positionen zuruecksetzen goes back there).
static func mark_start(sim) -> void:
	start = {"px": sim.hero.x, "py": sim.hero.y}
	if not sim.bosses.list.is_empty():
		var b: Dictionary = sim.bosses.list[0]
		start["bx"] = b["x"]
		start["by"] = b["y"]

## Positionen zuruecksetzen (review_reset_positions): she and the boss of the scenario where they stood at the start.
static func reset_positions(sim) -> void:
	if start.is_empty():
		return
	sim.hero.x = start["px"]
	sim.hero.y = start["py"]
	if start.has("bx") and not sim.bosses.list.is_empty():
		var b: Dictionary = sim.bosses.list[0]
		b["x"] = start["bx"]
		b["y"] = start["by"]
		var i: int = sim.horde.index_of(b["hid"])
		if i >= 0:
			sim.horde.x[i] = b["x"]
			sim.horde.y[i] = b["y"]

## Leben und Abklingzeiten auffuellen (review_restore_player): her whole life, the roll and every ability ready.
static func restore(sim) -> void:
	sim.hero.hp = sim.hero.max_hp
	sim.hero.hp_trail = sim.hero.hp
	sim.hero.dodge_cooldown = 0.0
	for f in sim.abilities.active:
		f.cooldown = 0.0
