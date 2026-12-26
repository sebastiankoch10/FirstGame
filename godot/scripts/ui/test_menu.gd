class_name TestMenu
extends RefCounted
## The test mode of the title (boss_test_mode of the GameMaker version, K81 package 6 part 5): a development menu with
## four kinds of test that start the game with options of main.gd (Saves.launch["opts"]).
## Bosskampf: one boss as in one of its encounters, its whole fight or one ability, with the heroine of that minute
## (balanced or a random valid build), a difficulty for the boss, a seed and a talent preset.
## Freie Szene: any level and minute without bosses, an empty, balanced or random build, one more spell at a chosen
## rank, a full set of equipment, with or without the horde, a talent preset.
## Lauf ab Minute X: a normal run that starts at that minute: the bosses before it count as won, the enemies have its
## strength, the heroine is as strong as after that time (level, ability ranks, talents, equipment).
## Testraum: a level without bosses, places and horde, the strength of the enemies of a minute; the training dummy, the
## list of all 120 abilities and the test menu [P] (TestRoom, TestRoomUi). The packages of her hits are those of its minute.
## Runen-Probe: the trial of the runes (Runes, user 26.12.2026): a whole run with runes in the abilities, from the start or
## shortly before a main boss, with the equipment and talents of the save game or without; every start draws anew.
## The settings live as long as the program (boss_test_settings); a restart of the test plays the same test again, a
## random boss or class is drawn here once. Tests never touch the save game (main.gd: no real game, frozen account).
## The game side (setup_game, run_from, game_line) is called by main.gd with its options.
## A boss fight plays in the Versunkener Tempel as `-- boss=` does; scene and run in the chosen level.

const ENABLED := true             # BOSS_TEST_MENU_ENABLED: false hides the entry for a release without the test menu
const MODES := ["boss", "scene", "run", "room", "runes"]
const MODE_NAMES := {"boss": "Bosskampf", "scene": "Freie Szene", "run": "Lauf ab Minute X", "room": "Testraum", "runes": "Runen-Probe"}
const CLASS_KEYS := ["samurai", "mage", "random"]
const CLASS_NAMES := ["Samurai", "Arkanistin", "Zufaellig"]
const DIFFICULTY: Array[float] = [0.8, 1.0, 1.25]
const DIFF_NAMES := ["Leicht", "Normal", "Hart"]
const SCENE_MINUTES: Array[int] = [0, 1, 3, 5, 10, 15, 20, 25, 30]
const SPELL_RANKS: Array[int] = [1, 3, 5, 7, 9]
const GEAR_NAMES := ["Keine", "Magisch", "Selten", "Legendaer"]
const RUN_GEAR := ["Passend zur Minute", "Keine", "Magisch", "Selten", "Legendaer"]
const RUN_TALENTS := ["Automatisch verteilt", "Selbst verteilen", "Akt 1", "Akt 2", "Akt 3", "Alle Talente"]
const RUNE_STARTS: Array[int] = [0, 9, 19]      # the minutes a Runen-Probe may start at
const LEAD := 10                  # Direkt: Wandel: ten seconds before minute 25
const SEED_MAX := 999999999

static var cfg := {"mode": "boss", "boss": "dragon", "stage": 3, "klass": 0, "random_build": false, "difficulty": 1,
	"attack": 0, "seed": 1337, "talents": 4, "level": 0, "scene_minute": 5, "build": 1, "spell": 0, "spell_rank": 9,
	"gear": 0, "enemies": 0, "run_minute": 24, "run_talents": 0, "run_gear": 0, "room_minute": 10, "rune_start": 0, "rune_own": true}
static var message := ""          # why a test did not start; the help of the mode when empty
static var seed_text := ""        # the digits typed on the seed row
static var seed_fresh := true     # the seed row was just marked: the next digit starts a new seed
static var _bosses: Array = []    # [key, name, main, slot, abilities] of every boss, then the random main boss

# ---------------------------------------------------------------- what can be tested

## Every boss of the test (boss_test_bosses): the main bosses, the minibosses of minute 5, 15, 25, a random main boss.
static func bosses() -> Array:
	if _bosses.is_empty():
		var minis: Array = []
		for key in Bosses.DEFS:
			var def: BossDef = load(Bosses.DEFS[key]).new()
			var called: String = def.name if def.name != def.name.to_upper() else def.name.capitalize()
			var e := [key, called, def.main, int(def.get("slot")) if not def.main else -1, def.abilities.duplicate()]
			if def.main:
				_bosses.append(e)
			else:
				minis.append(e)
		minis.sort_custom(func(a, b): return a[3] < b[3])
		_bosses.append_array(minis)
		_bosses.append(["random", "Zufaelliger Hauptboss", true, -1, []])
	return _bosses

static func boss_entry(key: String) -> Array:
	for e in bosses():
		if e[0] == key:
			return e
	return bosses()[0]

## Abilities of the encounter: 3, 6, 9 by the stage, no more than the boss has.
static func ability_count(e: Array, stage: int) -> int:
	return mini([3, 6, 9][clampi(stage, 1, 3) - 1], (e[4] as Array).size())

## The minute of the encounter: a main boss in minute 10, 20, 30 by the stage, a miniboss in that of its slot.
static func encounter_minute(e: Array, stage: int) -> int:
	return 10 * clampi(stage, 1, 3) if e[2] else int(Bosses.SLOTS[clampi(int(e[3]), 0, 5)] / 60.0)

## The active spells the scene adds (scene_test_spells): 101-118 of the catalog.
static func scene_spells() -> Array[int]:
	var out: Array[int] = []
	for id in range(101, 119):
		if AbilityData.has(id) and AbilityData.is_active(id):
			out.append(id)
	return out

## Talent presets (boss_test_talent_label): 0 none, 1-3 the points at the end of act 1-3, 4 every node.
static func talent_label(i: int) -> String:
	var p: Array = Talents.ACT_POINTS
	return ["Keine", "Akt 1 (%d Punkte)" % p[0], "Akt 2 (%d Punkte)" % p[1], "Akt 3 (%d Punkte)" % p[2], "Alle Talente"][clampi(i, 0, 4)]

## The act of a minute: the talents the boss test and an automatic run give (1 up to minute 10, 2 up to 20, else 3).
static func act_of(minute: float) -> int:
	return 1 if minute <= 10.0 else (2 if minute <= 20.0 else 3)

## Equipment that fits a minute (run_test_gear, an assumption of 28.11.): none, magic, rare, legendary.
static func gear_of(minute: int) -> int:
	return 0 if minute < 6 else (1 if minute < 14 else (2 if minute < 22 else 3))

## Slots of the schedule before the minute (run_test_fought): {mini, main}.
static func fought(minute: int) -> Dictionary:
	var out := {"mini": 0, "main": 0}
	for i in Bosses.SLOTS.size():
		if Bosses.SLOTS[i] < minute * 60.0:
			out["main" if i % 2 == 1 else "mini"] += 1
	return out

## The next boss of the schedule from the minute on (run_test_next).
static func next_event(level: int, minute: int) -> String:
	var order: Array = Campaign.level(level)["bosses"]
	for i in Bosses.SLOTS.size():
		if Bosses.SLOTS[i] >= minute * 60.0:
			@warning_ignore("integer_division")
			var key: String = order[i / 2] if i % 2 == 1 else Bosses.MINI_ORDER[i / 2]
			var extra := ", danach schliesst sich die Welt" if i == 4 else ""
			return "Minute %d - %s%s" % [int(Bosses.SLOTS[i] / 60.0), boss_entry(key)[1], extra]
	return "kein weiteres Ereignis"

# ---------------------------------------------------------------- the rows

## The rows of the mode: [label, value, kind]; kind "pick" changes with left and right, "seed" takes digits, "minute"
## is the slider of the start minute, "go" starts, "back" returns to the title.
static func rows() -> Array:
	var s := cfg
	var cls: String = CLASS_NAMES[clampi(int(s["klass"]), 0, 2)]
	var out: Array = [["Modus", MODE_NAMES[s["mode"]], "pick"]]
	match String(s["mode"]):
		"runes":
			var rs := int(s["rune_start"])
			out.append_array([["Level", Campaign.level(int(s["level"]))["name"], "pick"], ["Klasse", cls, "pick"],
				["Start", "Von Anfang an" if rs == 0 else "Minute %d (eine Minute vor dem Boss)" % rs, "pick"],
				["Ausruestung und Talente", "Aus dem Spielstand" if s["rune_own"] else "Keine", "pick"], ["Probe starten", "", "go"]])
		"room":
			out.append_array([["Level", Campaign.level(int(s["level"]))["name"], "pick"], ["Spielminute", "%d (Staerke der Monster)" % int(s["room_minute"]), "pick"],
				["Klasse", cls, "pick"], ["Testraum starten", "", "go"]])
		"scene":
			var sp := scene_spells()
			var spell := "Keiner" if int(s["spell"]) == 0 else AbilityData.title(sp[clampi(int(s["spell"]) - 1, 0, sp.size() - 1)])
			out.append_array([["Level", Campaign.level(int(s["level"]))["name"], "pick"], ["Spielminute", str(s["scene_minute"]), "pick"],
				["Klasse", cls, "pick"], ["Build", ["Leer", "Ausgewogen", "Zufaellig (gueltig)"][int(s["build"])], "pick"],
				["Zauber dazu", spell, "pick"], ["Zauberstufe", str(s["spell_rank"]), "pick"], ["Ausruestung", GEAR_NAMES[int(s["gear"])], "pick"],
				["Gegner", ["Normal", "Keine"][int(s["enemies"])], "pick"], ["Talente", talent_label(int(s["talents"])), "pick"],
				["Szene starten", "", "go"]])
		"run":
			var rt := int(s["run_talents"])
			out.append_array([["Level", Campaign.level(int(s["level"]))["name"], "pick"], ["Startminute", str(s["run_minute"]), "minute"],
				["Klasse", cls, "pick"], ["Build", "Zufaellig (gueltig)" if s["random_build"] else "Ausgewogen", "pick"],
				["Talente", RUN_TALENTS[rt] if rt < 2 else talent_label(rt - 1), "pick"], ["Ausruestung", RUN_GEAR[int(s["run_gear"])], "pick"],
				["Lauf starten", "", "go"], ["Direkt: Wandel ab Minute 25", "Start 24:50", "go"]])
		_:
			var e := boss_entry(String(s["boss"]))
			var st := int(s["stage"])
			var n := ability_count(e, st)
			var at := int(s["attack"])
			var attack := "Gesamtkampf" if at == 0 or at > n else String(e[4][at - 1][1])
			var enc := "Minute %d - %d Faehigkeiten" % [encounter_minute(e, st), n] if e[0] != "random" else "Minute %d" % (10 * st)
			out.append_array([["Boss", e[1], "pick"], ["Begegnung", enc, "pick"], ["Klasse", cls, "pick"],
				["Build", "Zufaellig (gueltig)" if s["random_build"] else "Ausgewogen", "pick"], ["Schwierigkeit", DIFF_NAMES[int(s["difficulty"])], "pick"],
				["Angriff", attack, "pick"], ["Seed", str(s["seed"]), "seed"], ["Talente", talent_label(int(s["talents"])), "pick"],
				["Test starten", "", "go"], ["Direkt: Drache", "dritte Begegnung, alle neun", "go"]])
	out.append(["Zurueck", "", "back"])
	return out

## Lines of the card beside the rows: what the test is and what it starts with.
static func info() -> Array:
	var s := cfg
	match String(s["mode"]):
		"runes":
			return ["RUNEN-PROBE", "Jeder Hieb wirft den naechsten", "Zauber mit all seinen Runen", "", "ZAUBER", "1 am Start, der 2. ab Minute 3", "der 3. und 4. nach den Bossen",
				"von Minute 10 und 20", "", "RUNEN", "Faecher, Echo, Salve,", "Rundum, Splitter, Spur", "Plaetze bei Rang 1, 3, 5, 7, 9"]
		"room":
			return ["TESTRAUM", "Ohne Bosse, Fundorte und Horde", "Trainingspuppe mit Schadensmesser", "Monster mit der Staerke von Minute %d" % int(s["room_minute"]),
				"", "IM SPIEL", "L: alle 120 Faehigkeiten", "P: Testmenue (Monster, Bosse, Figur)", "Klick auf ein Paket ueber der Leiste: andere Form"]
		"run":
			var m := int(s["run_minute"])
			var pre := Bosses.test_preset(m)
			var f := fought(m)
			return ["STAND BEI MINUTE %d" % m, "Stufe %d, %d Faehigkeitsstufen" % [pre["level"], pre["steps"]],
				"%d Minibosse und %d Hauptbosse besiegt" % [f["mini"], f["main"]], "", "ALS NAECHSTES", next_event(int(s["level"]), m)]
		"scene":
			var pre := Bosses.test_preset(maxf(5.0, float(s["scene_minute"])))
			return ["FREIE SZENE", "Ohne Bosse und ohne Fundorte", "Build der Minute %d: Stufe %d, %d Faehigkeitsstufen" % [maxi(5, int(s["scene_minute"])), pre["level"], pre["steps"]] if int(s["build"]) > 0 else "Ohne Faehigkeiten"]
		_:
			var e := boss_entry(String(s["boss"]))
			var st := int(s["stage"])
			if e[0] == "random":
				return ["ZUFAELLIGER HAUPTBOSS", "Aus dem Seed gezogen, Begegnung %d" % st]
			var lines: Array = ["FAEHIGKEITEN DER BEGEGNUNG"]
			var n := ability_count(e, st)
			for k in n:
				lines.append("%d  %s" % [k + 1, e[4][k][1]])
			var pre := Bosses.test_preset(encounter_minute(e, st))
			lines.append_array(["", "Heldin der Minute %d: Stufe %d, %d Faehigkeitsstufen" % [encounter_minute(e, st), pre["level"], pre["steps"]]])
			return lines

## The line under the rows: why a test did not start, else the help of the mode.
static func help() -> String:
	if message != "":
		return message
	match String(cfg["mode"]):
		"runes":
			return "Runen-Probe: ein ganzer Lauf zum Ausprobieren. Dein Spielstand bleibt unveraendert, das normale Spiel auch."
		"scene":
			return "Freie Szene: ohne Bosse; im Spiel F1 Schutz, F2 Heilen, F9 Gegenstand, F10 Koerperboxen."
		"run":
			return "Lauf ab Minute X: normaler Lauf ab dieser Zeit, Figur so stark wie nach X Minuten. Regler: Maus ziehen oder Links / Rechts."
		"room":
			return "Testraum: Puppe, alle Faehigkeiten, Monster und Bosse auf Knopfdruck; die Spielminute geht in Schritten von 5."
	return "Test-Presets ersetzen nur diese Entwicklungsrunde; der Spielstand bleibt unberuehrt."

# ---------------------------------------------------------------- changing them

static func _cycle(v: int, n: int, d: int) -> int:
	return (v + n * 4 + d) % n

static func _step_in(list: Array, v: int, d: int) -> int:
	return list[_cycle(maxi(0, list.find(v)), list.size(), d)]

## Left and right on a row (boss_test_menu_change); "go" and "back" rows answer with what to do: {"start": launch} or
## {"back": true}, else {}.
static func change(row: int, d: int) -> Dictionary:
	var s := cfg
	message = ""
	var r: Array = rows()[clampi(row, 0, rows().size() - 1)]
	var label: String = r[0]
	if r[2] == "back":
		return {"back": true}
	if r[2] == "go":
		var L := launch(label.begins_with("Direkt"))
		if L.is_empty():
			message = "Dieser Test kann so nicht starten."
			return {}
		return {"start": L}
	match label:
		"Modus":
			s["mode"] = MODES[_cycle(MODES.find(s["mode"]), MODES.size(), d)]
		"Klasse":
			s["klass"] = _cycle(int(s["klass"]), 3, d)
		"Level":
			s["level"] = _cycle(int(s["level"]), Campaign.count(), d)
		"Boss":
			var keys: Array = []
			for e in bosses():
				keys.append(e[0])
			s["boss"] = keys[_cycle(maxi(0, keys.find(s["boss"])), keys.size(), d)]
			s["attack"] = 0
		"Begegnung":
			s["stage"] = _cycle(int(s["stage"]) - 1, 3, d) + 1
			s["attack"] = 0
		"Build":
			if s["mode"] == "scene":
				s["build"] = _cycle(int(s["build"]), 3, d)
			else:
				s["random_build"] = not s["random_build"]
		"Schwierigkeit":
			s["difficulty"] = _cycle(int(s["difficulty"]), 3, d)
		"Angriff":
			var n := ability_count(boss_entry(String(s["boss"])), int(s["stage"]))
			s["attack"] = _cycle(int(s["attack"]), n + 1, d)
		"Seed":
			s["seed"] = clampi(int(s["seed"]) + d, 1, SEED_MAX)
			seed_fresh = true
		"Talente":
			if s["mode"] == "run":
				s["run_talents"] = _cycle(int(s["run_talents"]), RUN_TALENTS.size(), d)
			else:
				s["talents"] = _cycle(int(s["talents"]), 5, d)
		"Spielminute":
			if s["mode"] == "room":
				s["room_minute"] = clampi(int(s["room_minute"]) + 5 * d, 0, 30)
			else:
				s["scene_minute"] = _step_in(Array(SCENE_MINUTES), int(s["scene_minute"]), d)
		"Zauber dazu":
			s["spell"] = _cycle(int(s["spell"]), scene_spells().size() + 1, d)
		"Zauberstufe":
			s["spell_rank"] = _step_in(Array(SPELL_RANKS), int(s["spell_rank"]), d)
		"Ausruestung":
			if s["mode"] == "run":
				s["run_gear"] = _cycle(int(s["run_gear"]), RUN_GEAR.size(), d)
			else:
				s["gear"] = _cycle(int(s["gear"]), 4, d)
		"Gegner":
			s["enemies"] = _cycle(int(s["enemies"]), 2, d)
		"Start":
			s["rune_start"] = _step_in(Array(RUNE_STARTS), int(s["rune_start"]), d)
		"Ausruestung und Talente":
			s["rune_own"] = not s["rune_own"]
		"Startminute":
			s["run_minute"] = _cycle(int(s["run_minute"]), 30, d)
	return {}

## A digit typed on the seed row, -1 for Backspace, -2 for R (a new seed). The first digit after the row was marked
## replaces the seed, Backspace edits it.
static func type_seed(k: int) -> void:
	message = ""
	if seed_fresh:
		seed_fresh = false
		seed_text = "" if k >= 0 else str(cfg["seed"])
	if k == -2:
		cfg["seed"] = randi_range(1, SEED_MAX)
		seed_text = str(cfg["seed"])
		return
	if k == -1:
		seed_text = seed_text.left(maxi(0, seed_text.length() - 1))
	elif seed_text.length() < 9:
		seed_text += str(k)
	if seed_text != "":
		cfg["seed"] = maxi(1, int(seed_text))

# ---------------------------------------------------------------- the start

## What the title hands the game (Saves.launch): the class, the level and the options of main.gd. A random boss or class
## is drawn here, so a restart plays the same test (test_restart_remember). Empty when it cannot start.
static func launch(direct: bool = false) -> Dictionary:
	var s := cfg
	var rng := RandomNumberGenerator.new()
	rng.seed = int(s["seed"])
	var ci := int(s["klass"])
	var klass: String = CLASS_KEYS[ci] if ci < 2 else CLASS_KEYS[rng.randi_range(0, 1)]
	var o := {"seed": str(s["seed"])}
	var level := 0
	match String(s["mode"]):
		"runes":
			level = int(s["level"])
			klass = CLASS_KEYS[ci] if ci < 2 else CLASS_KEYS[randi_range(0, 1)]
			o = {"runes": str(s["rune_start"])}       # no seed: every start is another run
			if s["rune_own"]:
				o["own"] = ""
		"room":
			level = int(s["level"])
			var rm := int(s["room_minute"])
			o.merge({"test": "", "room": str(rm), "scene": "", "noenemies": "", "nogen": "", "time": str(rm * 60), "talents": "0"})
		"scene":
			level = int(s["level"])
			var m := int(s["scene_minute"])
			o.merge({"test": "", "scene": "", "time": str(m * 60), "talents": str(s["talents"])})
			if int(s["build"]) > 0:
				o["preset"] = str(maxi(5, m))
				if int(s["build"]) == 2:
					o["random_build"] = ""
			if int(s["spell"]) > 0:
				o["extra"] = "%d:%d" % [scene_spells()[int(s["spell"]) - 1], int(s["spell_rank"])]
			if int(s["gear"]) > 0:
				o["gear"] = str(s["gear"])
			if int(s["enemies"]) == 1:
				o["noenemies"] = ""
		"run":
			level = int(s["level"])
			var m := 25 if direct else int(s["run_minute"])
			o.merge({"test": "", "run": str(m), "time": str(m * 60 - (LEAD if direct else 0)), "preset": str(m), "ask_forms": ""})
			if s["random_build"]:
				o["random_build"] = ""
			var rt := int(s["run_talents"])
			if rt == 0:
				o["talents"] = str(act_of(m))
			elif rt == 1:
				o["talents_free"] = str(act_of(m))
			else:
				o["talents"] = str(rt - 1)
			var g := gear_of(m) if int(s["run_gear"]) == 0 else int(s["run_gear"]) - 1
			if g > 0:
				o["gear"] = str(g)
		_:
			var key := "dragon" if direct else String(s["boss"])
			var stage := 3 if direct else int(s["stage"])
			if key == "random":
				var mains: Array = []
				for e in bosses():
					if e[2] and e[0] != "random":
						mains.append(e[0])
				key = mains[rng.randi_range(0, mains.size() - 1)]
			var e := boss_entry(key)
			if e[0] != key:
				return {}
			level = Campaign.DEFAULT       # as `-- boss=`: the floor plan of the Versunkener Tempel with its boss place
			o.merge({"boss": key, "stage": str(stage), "talents": str(s["talents"]), "difficulty": str(DIFFICULTY[int(s["difficulty"])])})
			var at := 0 if direct else int(s["attack"])
			if at > 0 and at <= ability_count(e, stage):
				o["ability"] = String(e[4][at - 1][0])
			if s["random_build"]:
				o["random_build"] = ""
	return {"class": klass, "level": level, "opts": o}

# ---------------------------------------------------------------- the game side (main.gd)

## The scene and the run of the test mode (scene_test_pending_start): the heroine of a minute (preset=, random_build),
## one more ability (extra=ID:RANK, on the last active place when all are taken), a set of equipment (gear=1..3), no
## bosses (scene), no horde (noenemies); she starts with her whole life.
static func setup_game(sim, opt: Dictionary) -> void:
	if opt.has("preset"):
		sim.bosses.test_equip(sim, float(opt["preset"]), opt.has("random_build"))
	if opt.has("extra"):
		var kv: PackedStringArray = String(opt["extra"]).split(":")
		var id := int(kv[0])
		var A: Abilities = sim.abilities
		if AbilityData.has(id) and A.find(id) == null and AbilityData.is_active(id) and A.active.size() >= AbilityData.slots(true):
			A.active.remove_at(A.active.size() - 1)
		A.give(sim, id, int(kv[1]) if kv.size() > 1 else 1)
	if opt.has("gear"):
		var g: Gear = sim.gear
		var r := clampi(int(opt["gear"]), 1, 3)
		for slot in Gear.SLOTS:
			g.equip(sim, g.generate(slot, r, g.item_level(sim) + r))
	if opt.has("scene"):
		sim.bosses.on = false
	if opt.has("noenemies"):
		sim.population.on = false
	sim.refresh_stats()
	sim.hero.hp = sim.hero.max_hp
	sim.hero.hp_trail = sim.hero.hp
	sim.take_events()

## Lauf ab Minute X (run_test_apply), after her talents: level-ups go on from now; the bosses before the minute count as
## won (the miniboss of the boss place still waits there, Bosses.start_at); a line says how far the run is.
static func run_from(sim, minute: int) -> void:
	sim.progress.next_level_time = sim.time
	var won := 0
	for i in Bosses.SLOTS.size():
		if Bosses.SLOTS[i] < minute * 60.0 and not sim.bosses.hall_owns(sim, i):
			won += 1
	sim.hero.hp = sim.hero.max_hp
	sim.hero.hp_trail = sim.hero.hp
	sim.take_events()
	sim.emit({"t": "test_start", "text": "Lauf ab Minute %d: Stufe %d, %d Bosse gelten als besiegt" % [minute, sim.progress.level, won], "col": RunSave.NOTE_COL})

## The line of a test above its keys (boss_test_draw_gui): the boss test, else TESTSZENE or LAUF AB MINUTE with the
## level and the seed.
static func game_line(sim, opt: Dictionary) -> String:
	if sim.room != null:
		return "TESTRAUM | %s | Minute %d | Seed %s" % [Campaign.level(sim.level_index)["name"], sim.room.minute, str(sim.run_seed)]
	var line: String = sim.bosses.test_line()
	if line != "" or not (opt.has("scene") or opt.has("run")):
		return line
	var name: String = Campaign.level(sim.level_index)["name"]
	if opt.has("run"):
		return "LAUF AB MINUTE %d | %s | Seed %s" % [int(opt["run"]), name, str(sim.run_seed)]
	return "TESTSZENE | %s | ab Minute %d | Seed %s" % [name, int(float(opt.get("time", "0")) / 60.0), str(sim.run_seed)]
