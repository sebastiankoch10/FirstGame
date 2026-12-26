extends RefCounted
## Tests of the kept run (K81 package 6, Teil 4; run_resume of the GameMaker version, K74): a run written to its file
## and read back goes on as it was (same map and gate, time, level, abilities with ranks and choices,
## elements, lives, the boss of the schedule that was fighting comes again, places with a found chest found again,
## goals, explored land, arenas, totals, the damage meter, the run on the account, the share of her life); an open
## level-up comes again at once; the file of a save game (read, another version, delete, gone with the slot); the line
## of the title; the main list with Spiel fortsetzen first and the question before a new game.

const ROOT := "user://_tests_resume/"

var T

func run_all(runner) -> void:
	T = runner
	var root0 := Saves.root
	var slot0 := Saves.slot
	Saves.root = ROOT
	_clean()
	test_round_trip()
	test_levelup()
	test_files()
	test_title()
	_clean()
	Saves.root = root0
	Saves.slot = slot0

func _clean() -> void:
	for n in range(1, Saves.SLOTS + 1):
		Saves.delete(n)
	DirAccess.remove_absolute(ROOT + Saves.ADOPTED)
	DirAccess.remove_absolute(ROOT)

## A run on a generated map of stage 2, as main.gd builds a real game: written, through JSON as in the file, read back.
func _run() -> Sim:
	var s := Sim.new(0, 7)
	s.set_class("mage")
	s.course.clock = 4242
	s.places.clock = 9191
	s.places.on = true
	s.use_gen(2)
	s.places.place(s)
	s.time = 734.0
	s.set_multipliers()
	s.progress.level = 11
	s.progress.xp = 6.0
	s.progress.xp_needed = float(Progress.cost(11))
	s.progress.reroll_left = 1
	s.hero.apply_level(11)
	s.abilities.give(s, 101, 6)
	s.abilities.find(101).runes.assign(["faecher", "echo"])
	s.abilities.give(s, 103, 3)
	s.abilities.give(s, 302, 2)
	s.reactions.seen["0-2"] = 4
	s.bank.run[1] = 120.0
	s.lives = 2
	s.kills = 418
	s.elite_kills = 3
	s.stats.damage(101, 500.0, 700.0)
	s.stats.heal(302, 40.0, 700.0)
	var P := s.places
	P.list[0]["found"] = true
	P.list[0]["done"] = true
	for o in P.list:
		if o["kind"] == "chest" and not o["done"]:
			o["found"] = true          # found, not opened: it lies there no more after the resume
			break
	P.explored[5] = 1
	P.goals[0]["progress"] = 1
	s.mev.mini_i = 2
	s.mev.arenas = 1
	if not s.mev.list.is_empty():
		s.mev.list[0]["found"] = true
		s.mev.list[0]["state"] = "done"
	s.bosses.next_slot = 3
	s.bosses.list.append({"slot": 2})        # the main boss of minute 10 is fighting: it comes again
	s.hero.hp = s.hero.max_hp * 0.5
	s.hero.last_stand_used = true
	s.account.run_xp = 300.0
	s.account.run_level = 2
	return s

func _back(S: Dictionary, xp: float = 5000.0) -> Sim:
	var j := JSON.new()
	j.parse(JSON.stringify(S))
	var D: Dictionary = j.data
	var r := Sim.new(int(D["lvl"]), int(D["seed"]))
	r.set_class(String(D["cls"]))
	RunSave.early(r, D)
	r.places.on = true
	r.use_gen(int(D["stage"]))
	r.account.load_from({"xp": xp})
	RunSave.restore(r, D)
	return r

func test_round_trip() -> void:
	var s := _run()
	var S := RunSave.capture(s)
	var r := _back(S)
	T.check("resume: the same map and gate: seed, clocks and stage (run_resume_early)",
		r.stage == 2 and r.map.start == s.map.start and r.course.clock == 4242 and r.places.seed_of(r) == s.places.seed_of(s), "%s %s" % [r.map.start, s.map.start])
	T.check("resume: time, hero level and experience, draws left go on (run_resume_apply)",
		absf(r.time - 734.0) < 0.01 and r.progress.level == 11 and absf(r.progress.xp - 6.0) < 0.01 and r.progress.reroll_left == 1 and r.hero.level_n == s.hero.level_n)
	var ids: Array = r.abilities.active.map(func(f): return [f.id, f.rank])
	var pas: Array = r.abilities.passive.map(func(f): return [f.id, f.rank])
	T.check("resume: the abilities in their places with ranks and runes (active_spells)",
		ids == [[101, 6], [103, 3]] and pas == [[302, 2]] and r.abilities.find(101).runes == ["faecher", "echo"], "%s %s" % [ids, pas])
	T.check("resume: the reactions seen, the particles of the run",
		int(r.reactions.seen.get("0-2", 0)) == 4 and absf(r.bank.run[1] - 120.0) < 0.01)
	T.check("resume: lives, kills and the damage meter (run_lives, run_kills, run_spell_stats)",
		r.lives == 2 and r.kills == 418 and r.elite_kills == 3 and absf(r.stats.amount(101, 0) - 500.0) < 0.01 and absf(r.stats.amount(302, 1) - 40.0) < 0.01,
		str(r.stats.by))
	T.check("resume: the boss that was fighting comes again (its slot opens), the one after it waits",
		r.bosses.next_slot == 2 and r.bosses.list.is_empty())
	var same := r.places.list.size() == s.places.list.size()
	var chest_again := false
	for i in mini(r.places.list.size(), s.places.list.size()):
		var a: Dictionary = r.places.list[i]
		var b: Dictionary = s.places.list[i]
		same = same and a["kind"] == b["kind"] and absf(a["x"] - b["x"]) < 0.01 and absf(a["y"] - b["y"]) < 0.01 and a["done"] == b["done"]
		if b["kind"] == "chest" and b["found"] and not b["done"]:
			chest_again = not a["found"]
	T.check("resume: the places where they were with their state; a chest found but not opened is found again",
		same and r.places.list[0]["done"] and chest_again and r.places.placed and r.places.explored[5] == 1 and int(r.places.goals[0]["progress"]) == 1)
	var ev_ok: bool = r.mev.mini_i == 2 and r.mev.arenas == 1 and (r.mev.list.is_empty() or (r.mev.list[0]["found"] and r.mev.list[0]["state"] == "done"))
	T.check("resume: arenas and wave circles done stay done, the guardians go on in turn (mev_state)", ev_ok)
	T.check("resume: the share of her life, Ueberlebenswille spent, the run on the account for the end screen",
		absf(r.hero.hp / r.hero.max_hp - 0.5) < 0.02 and r.hero.last_stand_used and absf(r.account.run_xp - 300.0) < 0.01 and r.account.run_level == 2
		and absf(r.account.run_xp0 - 4700.0) < 0.01)
	var said := false
	for e in r.take_events():
		said = said or (e["t"] == "run_resumed" and String(e["text"]) == "Lauf fortgesetzt: Minute 12")
	T.check("resume: the run says that it goes on (feedback_toast_add)", said)
	s.life_lost = true
	T.check("resume: a lost life whose window is open goes on with full life", absf(float(RunSave.capture(s)["hp"]) - 1.0) < 0.001)

func test_levelup() -> void:
	var s := Sim.new(Campaign.DEFAULT, 3)
	s.time = 200.0
	s.progress.level = 5
	s.progress.xp = 1.0
	s.progress.xp_needed = float(Progress.cost(5))
	s.progress.choice = [{"id": 101, "title": "x", "rank": 1, "text": "", "rows": []}]
	s.progress.choice_source = "levelup"
	var S := RunSave.capture(s)
	var back: bool = int(S["level"]) == 4 and absf(float(S["xp"]) - (1.0 + Progress.cost(4))) < 0.01 and absf(float(S["next"]) - 200.0) < 0.01
	var r := Sim.new(Campaign.DEFAULT, 3)
	RunSave.restore(r, S)
	r.take_events()
	r.step({})
	T.check("resume: an open level-up is taken back and comes again at once (run_resume_write)",
		back and r.progress.level == 5 and not r.progress.choice.is_empty() and r.progress.choice_source == "levelup", "%s %d" % [back, r.progress.level])
	s.progress.choice_source = "chest"
	T.check("resume: the choice of a chest is not kept", int(RunSave.capture(s)["level"]) == 5)

func test_files() -> void:
	Saves.select(2)
	var none := Saves.run_read().is_empty() and not Saves.run_exists()
	var s := Sim.new(Campaign.DEFAULT, 1)
	s.set_class("mage")
	s.time = 734.0
	Saves.write(Saves.RUN, RunSave.capture(s))
	var kept := Saves.run_exists(2) and not Saves.run_exists(1)
	T.check("resume: a save game keeps its run in a file of its own; without one there is none (run_resume_read)", none and kept)
	var info := RunSave.info(Saves.run_read())
	T.check("resume: the line of the title names class, level and minute (run_resume_info)",
		info == "Arkanistin - %s - Minute 12" % Campaign.level(Campaign.DEFAULT)["label"], info)
	var S := Saves.run_read()
	S["stage"] = 3
	T.check("resume: a deeper stage is named too", RunSave.info(S).ends_with(" - Etage 3"))
	Saves.write(Saves.RUN, {"v": 99, "cls": "mage", "lvl": 0, "seconds": 10.0})
	T.check("resume: a file of another version is no run", not Saves.run_exists())
	Saves.write(Saves.RUN, RunSave.capture(s))
	Saves.run_delete()
	var gone := not Saves.run_exists()
	Saves.write(Saves.RUN, RunSave.capture(s))
	Saves.delete(2)
	T.check("resume: a death, a victory or a restart removes it; a deleted save game takes it along (run_resume_delete)", gone and not Saves.run_exists(2))

## The main list without a kept run: MAIN, then the test mode while it is enabled.
func _plain() -> Array:
	return TitleMenu.MAIN + ([TitleMenu.TEST] if TestMenu.ENABLED else [])

## The world map (user 26.12.2026): every level and every stop is a place she walks to; only a level can be entered, and
## each heroine keeps the place where she stands.
func test_map(m: TitleMenu) -> void:
	var P := TitleMenu.places()
	var stops := P.filter(func(p): return p["stop"]).size()
	m._go("levels", 0)
	m._move(1)
	var at_stop: bool = m.sel == 1 and P[1]["stop"] and m._count() == P.size()
	var got: Array = []
	m.start_run.connect(func(k: String, l: int): got.append([k, l]))
	m._activate(m.sel)
	var shut := got.is_empty()
	m._choose_class(1)
	m.sel = TitleMenu._node(0)
	m._send_her()
	m._choose_class(0)
	var own: bool = m.sel == 1
	m._move(1)
	m._activate(m.sel)
	T.check("map: levels and stops are places in a row, a stop cannot be entered, a level can, and each heroine keeps her place",
		P.size() == Campaign.count() + stops and at_stop and shut and own and got == [["samurai", 1]], "%d %s %s %s %s" % [P.size(), at_stop, shut, own, got])

## Every heroine has a kept run of her own (user 26.12.2026): on the map it goes on at its place, another level asks before
## it costs her that run, and the run of the other one stays.
func test_runs_on_map(m: TitleMenu, s) -> void:
	var o := Sim.new(0, 3)
	o.set_class("mage")
	o.time = 1860.0
	var waits := RunSave.before_inter(o)
	Saves.run_write(RunSave.capture(s))
	Saves.run_write(JSON.parse_string(JSON.stringify(waits)))
	var on: Array = []
	var new: Array = []
	var f := func(d): on.append([d["cls"], int(d["lvl"]), bool(d.get("inter", false))])
	var g := func(k: String, l: int): new.append([k, l])
	m.resume_run.connect(f)
	m.start_run.connect(g)
	m._go_main("Neues Spiel")
	m._activate(m.sel)
	m.sel = TitleMenu._node(Campaign.DEFAULT)
	m._activate(m.sel)
	var goes_on: bool = m.mode == "levels" and on == [["samurai", Campaign.DEFAULT, false]] and new.is_empty()
	T.check("resume: at its place on the map the kept run goes on", goes_on, "%s %s %s" % [m.mode, on, new])
	m.sel = TitleMenu._node(0)
	m._activate(m.sel)
	var asks: bool = m.mode == "new_confirm" and m.sel == 1 and m._count() == 2
	m._activate(1)
	var back: bool = m.mode == "levels" and m.sel == TitleMenu._node(0) and Saves.run_exists(1, "samurai")
	m._activate(m.sel)
	m._activate(0)
	T.check("resume: another level asks first; Zurueck keeps the run, Verwerfen drops it and starts, the other heroine keeps hers (new_confirm)",
		asks and back and new == [["samurai", 0]] and not Saves.run_exists(1, "samurai") and Saves.run_exists(1, "mage"), "%s %s %s" % [asks, back, new])
	m._go("levels", 0)
	m._choose_class(1)
	m.sel = TitleMenu._node(0, true)
	m._activate(m.sel)
	var there: bool = on.size() == 2 and on[1] == ["mage", 0, true]
	m._choose_class(0)
	m.sel = TitleMenu._node(0, true)
	m._activate(m.sel)
	T.check("map: a Zwischenlevel opens only for the heroine whose build won the level before it", there and on.size() == 2 and new.size() == 1, "%s %s" % [on, new])
	m.resume_run.disconnect(f)
	m.start_run.disconnect(g)
	Saves.run_delete(1, "samurai")
	Saves.run_delete(1, "mage")

func test_title() -> void:
	Saves.select(1)
	var m := TitleMenu.new()
	m.audio = Sfx.new()
	m.audio.muted = true
	m._go("main", 0)
	var plain: bool = m.main_list == _plain()
	var s := Sim.new(Campaign.DEFAULT, 1)
	s.time = 400.0
	Saves.write(Saves.RUN, RunSave.capture(s))
	m._go("main", 0)
	var first: bool = m.main_list[0] == TitleMenu.RESUME and m.main_list.size() == _plain().size() + 1 and m._main_sub(TitleMenu.RESUME).ends_with("Minute 6")
	T.check("resume: Spiel fortsetzen stands first in the main list while a run is kept, with its line (menu_labels main)", plain and first, str(m.main_list))
	var got := {}
	m.resume_run.connect(func(d): got.merge(d))
	m._activate(0)
	T.check("resume: Spiel fortsetzen hands the kept run to the game (run_resume_start)", absf(float(got.get("seconds", 0.0)) - 400.0) < 0.01)
	test_runs_on_map(m, s)
	m._go("main", 0)
	T.check("resume: without a kept run the main list is as before", m.main_list == _plain())
	test_map(m)
	m.tabs.free()
	m.free()
	Saves.delete(1)
