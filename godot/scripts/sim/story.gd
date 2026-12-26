class_name Story
extends RefCounted
## The story of the game (docs/Design/Geschichte & Welt.md, user 23.12.2026): single sentences, very rarely, never
## explained. All texts come from data/story.json (tests/tools/godot/build_story.py takes them out of that note).
##   The final boss of a level says its sentence once, when it falls for the first time.
##   A ruin, altar, spring or camp gives a sentence of its level, at most one per run and not in every run.
##   In a third of the runs one skeleton whispers over its head.
##   Some lost lives and eleven items carry a line.
## A sentence never interrupts: it stands small in the lower part of the picture for SHOW seconds, never during a boss
## fight (cut short it comes back after it), and its clock stands with the run. Every sentence that was found stays in
## the chronicle (Chronicle), which names no speaker and counts nothing.
## What a save game has found lies in Saves.STORY. Off unless a real game or a picture switches it on (main.gd), with
## random numbers of its own: a run plays the same with and without it.

const PATH := "res://data/story.json"
const SHOW := 7.0                 # seconds a sentence stands, its fades included
const FADE := 0.8
const KEPT := 3.5                 # taken away by a boss before this second, it comes back after the fight
const PLACE_WAIT := 1.2           # after the message of the place
const FINAL_WAIT := 1.0           # after the fall of the final boss
const SPEAK := 0.5                # chance that the places of a run speak; after a silent run they do for certain
const WHISPERS := 1.0 / 3.0       # share of the runs with a whisper,
const WHISPER_FROM := 120.0       # at a random second in this span
const WHISPER_TO := 1440.0
const WHISPER_SHOW := 3.4
const WHISPER_NEAR := 110.0       # not on top of her and not at the edge of the picture
const WHISPER_FAR := 330.0
const WHISPER_ROOM := 90.0       # it stands clear of the others by this, when there is such a one
const BEASTS := {"tempel": [0, 1, 2], "schrein": [0]}     # world -> roles that are Laubpaviane there (WorldView.HORDE_FIGURES)
const LIFE_CHANCE := 1.0 / 3.0
const KING_LEVEL := 7             # counted from 0
const LAST_LEVEL := 8

static var _data := {}
static var _texts := {}           # id -> the entry of the file

var on := false
var found: Array = []             # the ids this save game has found, in the order it found them
var fresh: Array = []             # those since the chronicle was last looked at
var quiet := true                 # the places of the last run were silent: the next run speaks (so does the very first)
var name := ""                    # the name she gave at the end; the save game carries it from then on
var changed := false              # to be written (main.gd)
var speaks := false               # the places of this run speak
var whisper_at := -1.0            # second of the run from which the whisper waits for a skeleton, -1 none
var line := {}                    # the sentence that stands: {id, text, t, wait, a (0..1 to be seen), final}
var whisper := {}                 # the whisper that stands: {hid, x, y, text, t}
var life_text := ""               # the line under the window "Leben verloren"
var finale := Finale.new()        # the question at the very end and its two answers
var rng := RandomNumberGenerator.new()

# ---------------------------------------------------------------- the texts

static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		for part in ["final", "places", "items", "whisper", "life"]:
			for e in _data[part]:
				_texts[e["id"]] = e
	return _data

## The entry of an id ({} for one the file no longer has).
static func entry(id: String) -> Dictionary:
	data()
	return _texts.get(id, {})

## The item of the story an item belongs to (its name begins with the base name), {} for a silent one.
static func item_entry(item_name: String) -> Dictionary:
	for e in data()["items"]:
		if item_name.begins_with(e["item"]):
			return e
	return {}

static func class_text(klass: String) -> String:
	return String(data()["class"].get(klass, ""))

# ---------------------------------------------------------------- the names

## What a boss is called. The king gave his name away: he has none in his own level, and once that level is done
## nowhere any more, neither in level 1. The twins get theirs in the last level, and everywhere from the same moment on.
func boss_name(sim, def) -> String:
	if on:
		var told: bool = sim.account.cleared > KING_LEVEL
		if def.id == "behemoth" and (told or sim.level_index == KING_LEVEL):
			return ""
		if def.id == "twins" and (told or sim.level_index == LAST_LEVEL):
			return "Ise und Brande"
	return def.name

# ---------------------------------------------------------------- the save game

func load_from(d: Dictionary) -> void:
	found = _known(d.get("found", []))
	fresh = _known(d.get("fresh", []))
	quiet = bool(d.get("quiet", true))
	name = String(d.get("name", ""))
	changed = false

func _known(ids) -> Array:
	var out: Array = []
	if ids is Array:
		for id in ids:
			if id is String and not entry(id).is_empty() and not out.has(id):
				out.append(id)
	return out

func snapshot() -> Dictionary:
	return {"found": found.duplicate(), "fresh": fresh.duplicate(), "quiet": quiet, "name": name}

## A sentence joins the chronicle; false when it is there already.
func learn(id: String) -> bool:
	if found.has(id):
		return false
	found.append(id)
	fresh.append(id)
	changed = true
	return true

## The chronicle was looked at: nothing in it is new any more.
func seen() -> void:
	if not fresh.is_empty():
		fresh.clear()
		changed = true

# ---------------------------------------------------------------- a run

## A run begins (main.gd, after the save game was read): whether its places speak and when a skeleton whispers. A run
## that goes on keeps what was drawn for it (kept, RunSave). What she carries is known.
func begin(sim, seed_value: int, kept: Dictionary = {}) -> void:
	on = true
	rng.seed = seed_value
	if kept.is_empty():
		speaks = quiet or rng.randf() < SPEAK
		if not speaks:
			quiet = true
			changed = true
		whisper_at = rng.randf_range(WHISPER_FROM, WHISPER_TO) if rng.randf() < WHISPERS else -1.0
	else:
		speaks = bool(kept.get("speaks", false))
		whisper_at = float(kept.get("whisper_at", -1.0))
	for item in sim.gear.worn.values() + sim.gear.bag:
		take(item)

func run_state() -> Dictionary:
	return {"speaks": speaks, "whisper_at": whisper_at}

## An item of hers: the line on it is in the chronicle from then on.
func take(item) -> void:
	if not on or not (item is Dictionary):
		return
	var e := item_entry(String(item.get("name", "")))
	if not e.is_empty():
		learn(e["id"])

## A place of the run was explored: the next sentence of its level and kind, once per run.
func place(sim, kind: String) -> void:
	if not on or not speaks:
		return
	for e in data()["places"]:
		if int(e["level"]) == sim.level_index and e["place"] == kind and not found.has(e["id"]):
			speaks = false
			quiet = false
			changed = true
			say(e["id"], PLACE_WAIT)
			return

## The final boss of the level fell: its sentence, the first time only. False when it has said it.
func final_words(sim) -> bool:
	if not on:
		return false
	for e in data()["final"]:
		if int(e["level"]) == sim.level_index and not found.has(e["id"]):
			say(e["id"], FINAL_WAIT)
			return true
	return false

## The sentence of an id stands in the picture and in the chronicle.
func say(id: String, wait: float = 0.0) -> void:
	var e := entry(id)
	if e.is_empty():
		return
	learn(id)
	line = {"id": id, "text": e["text"], "t": 0.0, "wait": wait, "a": 0.0, "final": id.begins_with("f")}

## The last level is won: is the question asked (Finale)? In every real run until the name was given.
func ask(sim) -> bool:
	if not on or name != "" or sim.level_index != LAST_LEVEL or finale.phase != "":
		return false
	finale.begin(sim)
	return true

## The end is being told: the fight stands, the picture is without the signs of the run.
func telling() -> bool:
	return finale.running()

## She lost a life: now and then a line under the window, each of them once per save game.
func life_lost() -> void:
	life_text = ""
	if not on or rng.randf() >= LIFE_CHANCE:
		return
	for e in data()["life"]:
		if learn(e["id"]):
			life_text = e["text"]
			return

## Every step of the run (Sim.step), so it all stands while a window holds the run.
func step(sim) -> void:
	if not on:
		return
	var fight: bool = not sim.bosses.list.is_empty()
	if not line.is_empty():
		_line_step(fight and not line["final"])
	if not whisper.is_empty():
		_whisper_step(sim)
	elif whisper_at >= 0.0 and sim.clock() >= whisper_at and not fight and line.is_empty():
		_whisper(sim)

func _line_step(hidden: bool) -> void:
	if line["wait"] > 0.0:
		if not hidden:
			line["wait"] -= U.DT
		return
	var up: bool = not hidden and line["t"] < SHOW - FADE
	line["a"] = move_toward(line["a"], 1.0 if up else 0.0, U.DT / FADE)
	if not hidden:
		line["t"] += U.DT
		if line["t"] >= SHOW and line["a"] <= 0.0:
			line = {}
	elif line["a"] <= 0.0:
		if line["t"] >= KEPT:
			line = {}
		else:
			line["t"] = 0.0
			line["wait"] = PLACE_WAIT

## One skeleton in the picture, neither an elite nor one that rests, says a word. The Laubpaviane do not speak.
func _whisper(sim) -> void:
	var beasts: Array = BEASTS.get(String(sim.map.world), [])
	if beasts.size() == 3 or sim.clock() > WHISPER_TO + 60.0:
		whisper_at = -1.0
		return
	var H: Horde = sim.horde
	var near: Array = []
	var clear: Array = []
	for i in H.count:
		if H.kind[i] > Horde.K_GUARD or beasts.has(H.kind[i]) or H.flags[i] & ~Horde.F_HEAVY != 0 or H.hp[i] <= 0.0 or not H.visible(i):
			continue
		var d := U.pdist(H.x[i], H.y[i], sim.hero.x, sim.hero.y)
		if d >= WHISPER_NEAR and d <= WHISPER_FAR:
			near.append(i)
			if H.in_radius(H.x[i], H.y[i], WHISPER_ROOM).size() <= 1:
				clear.append(i)
	if not clear.is_empty():
		near = clear
	if near.is_empty():
		return
	whisper_at = -1.0
	var W: Array = data()["whisper"].filter(func(e): return not found.has(e["id"]))
	if W.is_empty():
		W = data()["whisper"]
	var e: Dictionary = W[rng.randi() % W.size()]
	var i: int = near[rng.randi() % near.size()]
	learn(e["id"])
	whisper = {"hid": H.ids[i], "x": H.x[i], "y": H.y[i], "text": e["text"], "t": 0.0,
		"top": maxf(45.0, 40.0 * H.scale[i] * Horde.BASE_TOP[H.kind[i]] + 6.0) + (18.0 if H.kind[i] == Horde.K_GUARD else 0.0)}

## The word follows its skeleton and stays where it fell.
func _whisper_step(sim) -> void:
	whisper["t"] += U.DT
	var i: int = sim.horde.index_of(whisper["hid"])
	if i >= 0:
		whisper["x"] = sim.horde.x[i]
		whisper["y"] = sim.horde.y[i]
	if whisper["t"] >= WHISPER_SHOW:
		whisper = {}

## How strongly the whisper is to be seen, 0..1.
func whisper_alpha() -> float:
	if whisper.is_empty():
		return 0.0
	return clampf(whisper["t"] / 0.5, 0.0, 1.0) * clampf((WHISPER_SHOW - whisper["t"]) / 0.9, 0.0, 1.0)
