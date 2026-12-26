class_name Campaign
extends RefCounted
## The campaign (campaign_config and level_definitions of the GameMaker version, numbers unchanged): three acts of three
## levels, 30 minutes each. Per level the life and damage factor of enemies and bosses, the factor of the account
## experience, the main bosses of minute 10, 20 and 30 (boss_order: every boss is the end boss of exactly one level) and
## the world it runs in. No level has elements of its own (user 25.12.2026): everything falls in all seven alike. Act 1
## is one way: Verzauberter Wald, Tempel, Versunkener Tempel; act 2 opens with the Burg Nebelgrat, levels 5 and 6 are the desert (user 24.12.2026): the desert of glass, then the golden city; act 3 is the
## forest with its own factors until its own worlds exist (user 30.11.2026).
## The boss "storm_warden" of the template is the dragon Aschenfluegel ("dragon" here).

const DEFAULT := 2                # the Versunkener Tempel, the level of packages 1 to 4 (tests, a start without campaign=)
const LEVELS := [
	{"hp": 1.00, "dmg": 1.00, "xp": 1.0, "bosses": ["behemoth", "twins", "dragon"], "world": "wald"},
	{"hp": 1.35, "dmg": 1.15, "xp": 1.3, "bosses": ["twins", "dragon", "silk"], "world": "tempel"},
	{"hp": 1.80, "dmg": 1.30, "xp": 1.6, "bosses": ["behemoth", "silk", "hydra"], "world": "schrein"},
	{"hp": 2.40, "dmg": 1.50, "xp": 2.0, "bosses": ["dragon", "silk", "glass"], "world": "nebelgrat"},
	{"hp": 3.20, "dmg": 1.70, "xp": 2.4, "bosses": ["behemoth", "glass", "grave"], "world": "glaswueste"},
	{"hp": 4.20, "dmg": 1.95, "xp": 2.9, "bosses": ["twins", "grave", "ash"], "world": "goldstadt"},
	{"hp": 5.50, "dmg": 2.20, "xp": 3.4, "bosses": ["glass", "ash", "masks"], "world": "wald"},
	{"hp": 7.20, "dmg": 2.50, "xp": 4.0, "bosses": ["grave", "masks", "behemoth"], "world": "wald"},
	{"hp": 9.50, "dmg": 2.85, "xp": 4.7, "bosses": ["ash", "masks", "twins"], "world": "wald"},
]
const WORLD_NAMES := {"wald": "Verzauberter Wald", "tempel": "Tempel", "schrein": "Versunkener Tempel", "nebelgrat": "Burg Nebelgrat",
	"glaswueste": "Die Wueste aus Glas", "goldstadt": "Die goldene Stadt"}
## The Zwischenlevel behind a level (user 26.12.2026, Leitbild 2; Interlude): one place in the world of the level, an
## enemy who is to be the same in all of them, the Erzrivale (Boss-Design E7): beaten he leaves, and at the next meeting he
## has one attack more ("attacks": those of the row before and a new one; Unleashed). So far the forest as a trial, with a
## boss out of Bosses.DEFS in his place until the user has chosen his looks: that is this one word, "boss".
const INTERS := {
	0: {"name": "Die Lichtung im Moor", "world": "wald", "boss": "behemoth", "boss_name": "ENTFESSELTER SUMPFBEHEMOTH",
		"attacks": ["star", "beat", "wheel"], "waits": "Er schlaeft. Schlag zu, wenn du bereit bist.",
		"done": "Er geht. Ihr seht euch wieder.", "title": "LICHTUNG BEZWUNGEN"},
}
## Worlds that are being built and belong to no level yet: the start option world=<key> plays this level (index) in that
## world, with the numbers of the level unchanged.
const TRY_WORLDS := {}
static var try_world := ""
## The line of a world in the level choice (desc of level_definitions, unchanged).
const WORLD_DESCS := {"wald": "Daemmriger Waldruinen-Grund mit Feuerschalen, Moos und alten Mauern. Skelettkrieger, -spaeher und -wachen.",
	"tempel": "Tempel im Wald: offene Hoefe, Becken, Saeulengaenge, im Norden die Halle des Abstiegs. Die Horde sind Laubpaviane.",
	"schrein": "Versunkener Tempel: knoecheltiefes Wasser, alte Saeulen und ein trockener Saal in der Mitte. Gegner des Waldes.",
	"nebelgrat": "Schieferburg auf dem Bergruecken: Hoefe, Wachstube, Schlafsaal und Lager, Wehrgang ueber dem Nebeltal. Gegner des Waldes.",
	"glaswueste": "Eine Wueste, von Blitzen zu schwarzem Glas gebrannt: erstarrte Wellen, Glasbaeume, dunkle Ruinen, unter dem Boden gluehendes Glas. Gegner des Waldes.",
	"goldstadt": "Die goldene Stadt im Riss der Wueste: Plaetze ueber der Tiefe, Bruecken, darueber die umgedrehte Pyramide. Gegner des Waldes."}

static func count() -> int:
	return LEVELS.size()

static func clamp_index(i: int) -> int:
	return clampi(i, 0, LEVELS.size() - 1)

## A level with what follows from its place: act, stage, label ("Akt 1 - Level 3"), the name of its world, its
## name in the level choice, the file of its world, its line and picture in the level choice (a picture of the world from
## the Godot version: run.py previews).
static func level(i: int) -> Dictionary:
	i = clamp_index(i)
	var d: Dictionary = (LEVELS[i] as Dictionary).duplicate(true)
	if try_world != "" and int(TRY_WORLDS.get(try_world, -1)) == i:
		d["world"] = try_world
	d["index"] = i
	d["act"] = i / 3 + 1
	d["stage"] = i % 3 + 1
	d["label"] = "Akt %d - Level %d" % [d["act"], d["stage"]]
	d["world_name"] = WORLD_NAMES[d["world"]]
	d["name"] = "%s: %s" % [d["label"], d["world_name"]]
	d["stage_path"] = stage_path(d["world"])
	d["desc"] = WORLD_DESCS[d["world"]]
	d["preview"] = "lv_%s" % d["world"]
	return d

static func has_inter(i: int) -> bool:
	return INTERS.has(i)

## The Zwischenlevel behind level i with its index and the name of its world; {} without one.
static func inter(i: int) -> Dictionary:
	if not INTERS.has(i):
		return {}
	var d: Dictionary = (INTERS[i] as Dictionary).duplicate()
	d["index"] = i
	d["world_name"] = WORLD_NAMES[d["world"]]
	return d

## The way of one heroine through the campaign, for the world map (user 26.12.2026: every heroine goes it for herself, and
## one sees where the other stands): a row per level and per Zwischenlevel, in their order. kind "level": state "done",
## "open" or "locked". kind "inter": "locked" its level is not done yet, "ready" the build that won waits before it
## (run: her saved run, Saves.run_read), "open" it can be reached again by winning the level, "won", "lost".
## here: the classes that stand there.
static func journey(account: Account, klass: String, run: Dictionary = {}) -> Array:
	var out: Array = []
	var stands := {}
	for k: String in Saves.CLASSES:
		stands[k] = account.place_of(k)
	var n := account.cleared_of(klass)
	for i in LEVELS.size():
		var L := level(i)
		out.append({"kind": "level", "level": i, "name": L["name"], "world": L["world"], "world_name": L["world_name"],
			"state": "done" if i < n else ("open" if i == n else "locked"), "here": _here(stands, i, false)})
		if has_inter(i):
			var I := inter(i)
			var s := account.inter_of(i, klass)
			if bool(run.get("inter", false)) and int(run.get("lvl", -1)) == i and String(run.get("cls", "")) == klass:
				s = "ready"
			elif s == "":
				s = "open" if i < n else "locked"
			out.append({"kind": "inter", "level": i, "name": I["name"], "world": I["world"], "world_name": I["world_name"], "state": s, "here": _here(stands, i, true)})
	return out

static func _here(stands: Dictionary, i: int, beyond: bool) -> Array:
	return stands.keys().filter(func(k): return int(stands[k]["level"]) == i and bool(stands[k]["beyond"]) == beyond)

static func stage_path(world: String) -> String:
	return "res://assets/world/%s/stage.json" % world

## The first level that runs in a world (the option world= of a start).
static func first_in(world: String) -> int:
	if TRY_WORLDS.has(world):
		try_world = world
		return TRY_WORLDS[world]
	for i in LEVELS.size():
		if LEVELS[i]["world"] == world:
			return i
	return DEFAULT
