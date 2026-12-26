extends RefCounted
## Tests of the test mode of the title (K81 package 6, Teil 5a; boss_test_mode of the GameMaker version): the rows of
## the five modes and how they change, the seed typed in, what each test hands the game (Saves.launch: class, level,
## options) with a random boss and class drawn from the seed, the entry in the main list and its way back; on the
## side of the game the heroine of a minute (balanced and random valid build), the difficulty of the boss, the talent
## points left free, the scene (one more spell, a set of equipment, no bosses, no horde) and the run from minute X.

var T
var _cfg0: Dictionary

func run_all(runner) -> void:
	T = runner
	_cfg0 = TestMenu.cfg.duplicate()
	test_rows()
	test_seed()
	test_launch_boss()
	test_launch_scene_run()
	test_title()
	test_heroine()
	test_difficulty()
	test_scene_run_game()
	TestMenu.cfg = _cfg0
	TestMenu.message = ""

func _row(label: String) -> int:
	var rs := TestMenu.rows()
	for i in rs.size():
		if rs[i][0] == label:
			return i
	return -1

func _value(label: String) -> String:
	return String(TestMenu.rows()[_row(label)][1])

func test_rows() -> void:
	TestMenu.cfg = _cfg0.duplicate()
	TestMenu.cfg["mode"] = "boss"
	var boss := TestMenu.rows()
	TestMenu.change(0, 1)
	var scene := TestMenu.rows()
	TestMenu.change(0, 1)
	var run := TestMenu.rows()
	TestMenu.change(0, 1)
	var room := TestMenu.rows()
	TestMenu.change(0, 1)
	var runes := TestMenu.rows()
	TestMenu.cfg["rune_start"] = 0
	TestMenu.change(_row("Start"), 1)
	var L := TestMenu.launch()
	TestMenu.change(_row("Ausruestung und Talente"), 1)
	var bare := TestMenu.launch()
	T.check("testmode: the Runen-Probe starts a run of the runes from its minute, another one every time (no seed), without the keys of the tests; her equipment only when it is chosen",
		runes.size() == 7 and runes[-1][2] == "back" and L["opts"].get("runes") == "9" and L["opts"].has("own") and not L["opts"].has("seed") and not L["opts"].has("test")
			and not bare["opts"].has("own"), "%d %s %s" % [runes.size(), L, bare])
	TestMenu.change(0, 1)
	var again: bool = TestMenu.cfg["mode"] == "boss"
	var ends := true
	for list in [boss, scene, run, room]:
		ends = ends and list[-1][2] == "back" and list[0][0] == "Modus"
	T.check("testmode: the rows of Bosskampf, Freie Szene, Lauf ab Minute X and Testraum (boss_test_menu_labels), each ends with Zurueck",
		boss.size() == 12 and scene.size() == 12 and run.size() == 10 and room.size() == 6 and again and ends, "%d %d %d %d" % [boss.size(), scene.size(), run.size(), room.size()])
	var n := TestMenu.bosses().size()
	var mains := 0
	for e in TestMenu.bosses():
		mains += 1 if e[2] and e[0] != "random" else 0
	TestMenu.cfg["attack"] = 2
	var seen := {}
	for k in n:
		seen[TestMenu.cfg["boss"]] = true
		TestMenu.change(_row("Boss"), 1)
	T.check("testmode: Boss runs through the nine main bosses, the three minibosses and a random main boss, the attack back to Gesamtkampf",
		n == 13 and mains == 9 and seen.size() == 13 and TestMenu.cfg["boss"] == "dragon" and int(TestMenu.cfg["attack"]) == 0, "%d %d %d" % [n, mains, seen.size()])
	TestMenu.cfg["stage"] = 1
	var e1 := _value("Begegnung")
	TestMenu.change(_row("Begegnung"), 1)
	TestMenu.change(_row("Begegnung"), 1)
	var e3 := _value("Begegnung")
	var at := []
	for k in 10:
		TestMenu.change(_row("Angriff"), 1)
		at.append(_value("Angriff"))
	T.check("testmode: Begegnung 1 to 3 is minute 10, 20, 30 with 3, 6, 9 abilities; Angriff runs over the nine and back to Gesamtkampf",
		e1 == "Minute 10 - 3 Faehigkeiten" and e3 == "Minute 30 - 9 Faehigkeiten" and at[8] != "Gesamtkampf" and at[9] == "Gesamtkampf", "%s | %s | %s" % [e1, e3, at])
	TestMenu.cfg["boss"] = "warden"
	TestMenu.cfg["stage"] = 3
	var wn := mini(9, (TestMenu.boss_entry("warden")[4] as Array).size())
	T.check("testmode: a miniboss fights in the minute of its own slot with what it has", _value("Begegnung") == "Minute 15 - %d Faehigkeiten" % wn, _value("Begegnung"))
	TestMenu.cfg["mode"] = "run"
	TestMenu.cfg["level"] = 0
	TestMenu.cfg["run_minute"] = 24
	var info := TestMenu.info()
	var f := TestMenu.fought(24)
	T.check("testmode: Lauf ab Minute 24 says how far the run is and what comes next (run_test_fought, run_test_next)",
		f["mini"] == 2 and f["main"] == 2 and String(info[1]) == "Stufe 43, 48 Faehigkeitsstufen" and String(info[5]).begins_with("Minute 25 - Die dritte Tür"), str(info))
	TestMenu.change(_row("Startminute"), 1)
	TestMenu.change(_row("Startminute"), 6)
	T.check("testmode: the start minute runs from 0 to 29 and round", int(TestMenu.cfg["run_minute"]) == 1, str(TestMenu.cfg["run_minute"]))

func test_seed() -> void:
	TestMenu.cfg = _cfg0.duplicate()
	TestMenu.seed_fresh = true
	for k in [4, 2]:
		TestMenu.type_seed(k)
	var typed := int(TestMenu.cfg["seed"])
	TestMenu.type_seed(-1)
	var back := int(TestMenu.cfg["seed"])
	for k in 12:
		TestMenu.type_seed(9)
	var capped := int(TestMenu.cfg["seed"])
	TestMenu.type_seed(-2)
	var fresh := int(TestMenu.cfg["seed"])
	T.check("testmode: the first digit starts a new seed, Backspace takes one back, nine digits at most, R draws a new one",
		typed == 42 and back == 4 and capped == 499999999 and fresh >= 1 and fresh <= TestMenu.SEED_MAX, "%d %d %d %d" % [typed, back, capped, fresh])

func test_launch_boss() -> void:
	TestMenu.cfg = _cfg0.duplicate()
	TestMenu.cfg.merge({"mode": "boss", "boss": "hydra", "stage": 2, "attack": 4, "difficulty": 2, "talents": 1, "klass": 1, "seed": 77}, true)
	var L := TestMenu.launch()
	var o: Dictionary = L["opts"]
	var hydra: Array = TestMenu.boss_entry("hydra")
	T.check("testmode: Test starten hands the game the boss, its encounter, the ability, the difficulty, talents and seed (boss_test_start)",
		L["class"] == "mage" and int(L["level"]) == Campaign.DEFAULT and o["boss"] == "hydra" and o["stage"] == "2" and o["ability"] == hydra[4][3][0]
		and o["difficulty"] == "1.25" and o["talents"] == "1" and o["seed"] == "77" and not o.has("random_build"), str(L))
	TestMenu.cfg.merge({"boss": "random", "klass": 2, "random_build": true}, true)
	var a := TestMenu.launch()
	var b := TestMenu.launch()
	var ka: String = a["opts"]["boss"]
	T.check("testmode: a random main boss and a random class are drawn from the seed, the same each time (test_restart_remember)",
		ka != "random" and TestMenu.boss_entry(ka)[2] and a == b and a["class"] in ["samurai", "mage"] and a["opts"].has("random_build"), str(a))
	var d := TestMenu.launch(true)
	T.check("testmode: Direkt: Drache is its third encounter with the whole fight", d["opts"]["boss"] == "dragon" and d["opts"]["stage"] == "3" and not d["opts"].has("ability"), str(d))

func test_launch_scene_run() -> void:
	TestMenu.cfg = _cfg0.duplicate()
	TestMenu.cfg.merge({"mode": "scene", "level": 3, "scene_minute": 3, "build": 2, "spell": 2, "spell_rank": 7, "gear": 3, "enemies": 1, "talents": 0}, true)
	var o: Dictionary = TestMenu.launch()["opts"]
	T.check("testmode: Szene starten: level, minute, the build of minute 5 at least, one more spell, the set, no horde (scene_test_start)",
		o.has("scene") and o.has("test") and o["time"] == "180" and o["preset"] == "5" and o.has("random_build") and o["extra"] == "%d:7" % TestMenu.scene_spells()[1]
		and o["gear"] == "3" and o.has("noenemies") and o["talents"] == "0" and int(TestMenu.launch()["level"]) == 3, str(o))
	TestMenu.cfg["build"] = 0
	TestMenu.cfg["gear"] = 0
	var empty: Dictionary = TestMenu.launch()["opts"]
	T.check("testmode: an empty build and no equipment give neither", not empty.has("preset") and not empty.has("gear"), str(empty))
	TestMenu.cfg.merge({"mode": "run", "run_minute": 24, "run_talents": 0, "run_gear": 0, "random_build": false}, true)
	var r: Dictionary = TestMenu.launch()["opts"]
	TestMenu.cfg["run_talents"] = 1
	TestMenu.cfg["run_gear"] = 2
	var r2: Dictionary = TestMenu.launch()["opts"]
	TestMenu.cfg["run_talents"] = 5
	var r3: Dictionary = TestMenu.launch()["opts"]
	var w: Dictionary = TestMenu.launch(true)["opts"]
	T.check("testmode: Lauf starten: the minute, the heroine of it, talents of its act (or left free, or a preset), equipment of the minute (run_test_start)",
		r["run"] == "24" and r["time"] == "1440" and r["preset"] == "24" and r["talents"] == "3" and r["gear"] == "3"
		and r2["talents_free"] == "3" and r2["gear"] == "1" and r3["talents"] == "4" and not r.has("scene"), "%s | %s | %s" % [r, r2, r3])
	T.check("testmode: Direkt: Wandel starts ten seconds before minute 25", w["run"] == "25" and float(w["time"]) == 1490.0, str(w))

func test_title() -> void:
	TestMenu.cfg = _cfg0.duplicate()
	var m := TitleMenu.new()
	m.audio = Sfx.new()
	m.audio.muted = true
	m._go("main", 0)
	var last: bool = m.main_list[-1] == TitleMenu.TEST and m._main_sub(TitleMenu.TEST) != ""
	m._activate(m.main_list.size() - 1)
	var opened: bool = m.mode == "test" and m.sel == 0 and m._count() == 12
	m._key(KEY_RIGHT)
	var scene: bool = TestMenu.cfg["mode"] == "scene" and m._count() == 12
	m._key(KEY_LEFT)
	T.check("testmode: Testmodus is the last entry of the main list; it opens the test mode, left and right change the mode",
		last and opened and scene and TestMenu.cfg["mode"] == "boss", "%s %s %s" % [last, opened, scene])
	var got := {}
	m.start_test.connect(func(d): got.merge(d))
	m._activate(_row("Test starten"))
	var started: bool = got.get("opts", {}).get("boss", "") == String(TestMenu.cfg["boss"])
	m._activate(TestMenu.rows().size() - 1)
	var back: bool = m.mode == "main" and m.main_list[m.sel] == TitleMenu.TEST
	m._go("test", 0)
	m._key(KEY_ESCAPE)
	T.check("testmode: Test starten hands the test to the title; Zurueck and Esc go back to the main list on Testmodus",
		started and back and m.mode == "main" and m.main_list[m.sel] == TitleMenu.TEST, "%s %s" % [started, back])
	m.tabs.free()
	m.free()

## The heroine of a minute (boss_test_apply_build): level and steps of the preset, balanced or as random chest choices.
func test_heroine() -> void:
	var pre := Bosses.test_preset(15)
	var a := Sim.new(Campaign.DEFAULT, 5)
	a.bosses.test_equip(a, 15.0, false)
	var b := Sim.new(Campaign.DEFAULT, 5)
	b.bosses.test_equip(b, 15.0, true)
	var c := Sim.new(Campaign.DEFAULT, 5)
	c.bosses.test_equip(c, 15.0, true)
	var ranks := func(s: Sim) -> Array:
		var out := []
		for f in s.abilities.active + s.abilities.passive:
			out.append([f.id, f.rank])
		return out
	var sum := func(s: Sim) -> int:
		var n := 0
		for f in s.abilities.active + s.abilities.passive:
			n += f.rank
		return n
	T.check("testmode: the heroine of minute 15: its level, its steps over the balanced build", a.progress.level == pre["level"] and sum.call(a) == pre["steps"]
		and a.abilities.rank_of(101) == 5 and a.abilities.rank_of(305) == 4, str(ranks.call(a)))
	var legal := b.abilities.active.size() <= AbilityData.slots(true) and b.abilities.passive.size() <= AbilityData.slots(false)
	T.check("testmode: a random valid build takes the same steps as chest choices, the same from the same seed, not the balanced one",
		sum.call(b) == pre["steps"] and legal and ranks.call(b) == ranks.call(c) and ranks.call(b) != ranks.call(a), str(ranks.call(b)))
	var t := Sim.new(Campaign.DEFAULT, 5)
	t.talents.preset(t, 2, false)
	var u := Sim.new(Campaign.DEFAULT, 5)
	u.talents.preset(u, 2)
	T.check("testmode: Selbst verteilen gives the points of act 2 and leaves them free; the preset spends them",
		t.talents.spent() == 0 and t.talents.points_free(t) == Talents.ACT_POINTS[1] and u.talents.spent() > 0, "%d %d %d" % [t.talents.spent(), t.talents.points_free(t), u.talents.spent()])

## The difficulty of the boss test (boss_v2_scaling): life and damage of the boss times it.
func test_difficulty() -> void:
	var hp := []
	var dmg := []
	for f in [1.0, 1.25]:
		var s := Sim.new(Campaign.DEFAULT, 1)
		s.bosses.difficulty = f
		var b: Dictionary = s.bosses.start_test(s, "dragon", 2)
		hp.append(s.horde.max_hp[s.horde.index_of(b["hid"])])
		dmg.append(float(b["scaling"]["damage"]))
	T.check("testmode: Hart gives the boss 1.25 times its life and damage", absf(hp[1] / hp[0] - 1.25) < 0.001 and absf(dmg[1] / dmg[0] - 1.25) < 0.001, "%s %s" % [hp, dmg])

## The scene and the run of the test mode as main.gd sets them up (TestMenu.setup_game, run_from, game_line).
func test_scene_run_game() -> void:
	var s := Sim.new(0, 3)
	s.set_class("samurai")
	var spell: int = TestMenu.scene_spells()[2]     # not in the balanced build: it takes the last of three active places
	var o := {"test": "", "scene": "", "time": "600", "preset": "10", "extra": "%d:7" % spell, "gear": "2", "noenemies": "", "seed": "3"}
	s.time = 600.0
	TestMenu.setup_game(s, o)
	var full := true
	for slot in Gear.SLOTS:
		full = full and s.gear.worn[slot] != null and int(s.gear.worn[slot]["rarity"]) == 2
	var actives := s.abilities.active.size()
	T.check("testmode: the scene: the build of minute 10, the spell at rank 7 on the last active place, a rare set, no bosses, no horde (scene_test_pending_start)",
		s.progress.level == Bosses.test_preset(10)["level"] and s.abilities.rank_of(spell) == 7 and actives == AbilityData.slots(true) and s.abilities.active[-1].id == spell and s.abilities.find(118) == null and full
		and not s.bosses.on and not s.population.on and s.hero.hp == s.hero.max_hp, "%d %d %d %s" % [s.progress.level, s.abilities.rank_of(spell), actives, full])
	var line := TestMenu.game_line(s, o)
	T.check("testmode: the line of a scene above the keys", line.begins_with("TESTSZENE | Akt 1 - Level 1") and line.contains("ab Minute 10"), line)
	var r := Sim.new(0, 3)
	r.time = 1440.0
	r.set_multipliers()
	r.bosses.start_at(r.time)
	r.bosses.test_equip(r, 24.0, false)
	var ro := {"test": "", "run": "24", "time": "1440", "preset": "24", "seed": "3"}
	TestMenu.run_from(r, 24)
	var ev: Array = r.take_events()
	var said: String = ev[-1]["text"] if not ev.is_empty() and ev[-1]["t"] == "test_start" else ""
	T.check("testmode: the run from minute 24: level-ups go on from now, four bosses count as won, it says so (run_test_apply)",
		r.progress.next_level_time == 1440.0 and r.bosses.next_slot == 4 and said == "Lauf ab Minute 24: Stufe 43, 4 Bosse gelten als besiegt"
		and TestMenu.game_line(r, ro).begins_with("LAUF AB MINUTE 24"), said)
