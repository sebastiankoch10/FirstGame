extends RefCounted
## Tests of the test room (K81 package 6, Teil 5b; test_room.gml): the book of all 120 abilities, the room itself (no
## bosses, places, horde; the strength of one minute while the clock goes on; no end at 30:00), the training dummy
## (pinned, never dying, refilled below half, its meter), the places of the bar (put, one Fassung per form, no gaps,
## rank, A/B, fusion, empty), the menu (count, enemies of a kind, an elite of the minute, bosses with all nine abilities
## and the strength of the minute, the hydra only in its temple, bosses and enemies removed, level, points, equipment)
## and its mode in the test menu of the title.

var T

func run_all(runner) -> void:
	T = runner
	test_book()
	test_room()
	test_dummy()
	test_places()
	test_menu()
	test_bosses()
	test_title_mode()

func _room(m: int = 10, level: int = Campaign.DEFAULT) -> Sim:
	var s: Sim = T.quiet(1, level)
	s.room = TestRoom.new()
	s.room.setup(s, m)
	return s

func test_book() -> void:
	var B := TestRoom.book()
	var seen := {}
	var known := true
	for id in B:
		seen[id] = true
		known = known and AbilityData.has(id)
	var head := true
	for k in TestRoom.BOOK_FIRST.size():
		head = head and B[k] == TestRoom.BOOK_FIRST[k]
	T.check("room: the book holds 120 different abilities of the catalog, the first twenty of the skill book first (troom_book)",
		B.size() == 120 and seen.size() == 120 and known and head, "%d %d %s %s" % [B.size(), seen.size(), known, head])
	T.check("room: image numbers and their text (troom_book_no, troom_no_text)",
		TestRoom.book_no(630) == 1 and TestRoom.book_no(118) == 6 and TestRoom.book_no(9999) == 0 and TestRoom.no_text(7) == "007" and TestRoom.book()[20] == 401,
		"%d %d %s" % [TestRoom.book_no(630), TestRoom.book_no(118), TestRoom.book()[20]])

func test_room() -> void:
	var s := _room(10)
	var ev := s.take_events()
	var said := false
	for e in ev:
		said = said or (e["t"] == "test_start" and String(e["text"]).begins_with("Testraum"))
	var hp0 := s.level_hp * (1.0 + 10.0 * Sim.HP_PER_MINUTE)
	T.check("room: no bosses, places or horde, the enemies with the strength of minute 10, the line that says what it is (troom_setup)",
		not s.bosses.on and not s.population.on and not s.places.on and T.near(s.hp_mult, hp0, 0.0001) and said, "%s %s" % [s.hp_mult, hp0])
	s.time = 1500.0
	T.run(s, 30)
	var held: bool = T.near(s.hp_mult, hp0, 0.0001)
	s.room.set_minute(s, 35)
	var hi := s.room.minute
	s.room.set_minute(s, -3)
	T.check("room: the clock goes on but the strength stays that of the minute, which lies in 0-30 (troom_minute)",
		held and hi == 30 and s.room.minute == 0 and T.near(s.hp_mult, s.level_hp, 0.0001), "%s %d %d" % [held, hi, s.room.minute])
	s.time = Sim.RUN_SECONDS - 0.2
	T.run(s, 60)
	T.check("room: the run does not end at 30:00", not s.over and s.time > Sim.RUN_SECONDS, str(s.time))

func test_dummy() -> void:
	var s := _room(10)
	var R: TestRoom = s.room
	var H := s.horde
	var i := R.dummy_index(s)
	T.check("room: the dummy stands right of her, a body that never strikes (F_BOSS | F_DUMMY, no damage, a million of life)",
		i >= 0 and H.flags[i] == Horde.F_BOSS | Horde.F_DUMMY and H.dmg[i] == 0.0 and H.max_hp[i] == TestRoom.DUMMY_HP and absf(H.x[i] - s.hero.x - TestRoom.DUMMY_DX) < 30.0,
		"%d %d" % [i, H.flags[i] if i >= 0 else -1])
	H.damage(s, i, 500.0, 0, 0.0)
	T.run(s, 1)
	var one := [R.total, R.maxhit, R.dps()]
	H.damage(s, i, 300.0, 0, 0.0)
	T.run(s, 1)
	T.check("room: the meter counts what it loses: total, the largest hit, damage per second since the first hit (at least half a second)",
		one[0] == 500.0 and one[1] == 500.0 and T.near(one[2], 1000.0) and R.total == 800.0 and R.maxhit == 500.0 and T.near(R.dps(), 1600.0),
		"%s %s %s" % [one, R.total, R.dps()])
	H.hp[i] = TestRoom.DUMMY_HP * 0.4
	T.run(s, 1)
	var refilled := H.hp[i] == TestRoom.DUMMY_HP
	H.hp[i] = 0.0
	H.x[i] += 200.0
	T.run(s, 2)
	i = R.dummy_index(s)
	T.check("room: below half its life it is full again; at zero it does not die, moved it is back at its post",
		refilled and i >= 0 and H.hp[i] == TestRoom.DUMMY_HP and H.x[i] == R.post.x, "%s %d" % [refilled, i])
	R.clock += 10.0
	T.run(s, 1)
	T.check("room: after five quiet seconds the damage per second is zero again, the total stays", R.dps() == 0.0 and R.total > 0.0, "%s %s" % [R.dps(), R.total])
	R.reset_meter(s)
	var reset := R.total == 0.0 and R.first < 0.0 and R.maxhit == 0.0
	R.remove_dummy(s)
	T.check("room: reset of the meter; the dummy taken away and set up again", reset and R.dummy_index(s) < 0 and R.dummy == 0, str(reset))
	R.spawn_dummy(s)
	R.spawn_dummy(s)
	var n := 0
	for k in H.count:
		n += 1 if H.flags[k] & Horde.F_DUMMY != 0 else 0
	T.check("room: only one dummy at a time", n == 1 and R.dummy_index(s) >= 0, str(n))

func test_places() -> void:
	var s := _room(10)
	var R: TestRoom = s.room
	var A := s.abilities
	R.rank = 5
	var p0 := R.put(s, 101, 0)
	var f: Form = A.active[0]
	T.check("room: a click puts an ability on place 1 of its group at the rank of the list, its choices on A",
		p0 == 0 and f.id == 101 and f.rank == 5 and R.sel == Vector2i(0, 0) and R.picks_text(s, 101) == "AAA", "%d %d %s" % [p0, f.rank, R.picks_text(s, 101)])
	var p2 := R.put(s, 103, 2)
	T.check("room: the bar has no gaps: place 3 of a bar with one ability is place 2", p2 == 1 and A.active.size() == 2 and R.note.begins_with("Die Leiste hat keine Luecken"), R.note)
	var other := Abilities.fassung(101, 2)
	if other == 101 or other <= 0:
		other = Abilities.fassung(101, 1)
	var p1 := R.put(s, other, 1)
	T.check("room: one Fassung per form: another of the form of place 1 goes, and so does the ability on the place it is put on (troom_list_put)",
		A.active.size() == 1 and A.find(101) == null and A.find(103) == null and A.find(other) != null and R.note.ends_with("(je Form nur eine Fassung)") and p1 == 0,
		"%d %s %d" % [p1, R.note, A.active.size()])
	R.put(s, 301, 0)
	R.set_rank(s, 9)
	T.check("room: a passive goes to the passive places; the rank of the chosen place changes at once",
		A.passive.size() == 1 and A.passive[0].rank == 9 and R.sel == Vector2i(1, 0), str(R.sel))
	R.clear_places(s)
	R.rank = 3
	R.put(s, 101, 0)
	R.put(s, 103, 1)
	R.sel = Vector2i(0, 0)
	R.variant(s, 3)
	T.check("room: A/B switches a choice rank and the note names it (troom_list_variant)",
		A.picks_of(101).get(3, "") == "b" and R.picks_text(s, 101) == "BAA" and R.note.begins_with("Rang 3 B: ") and R.pick_of(s, R.entry(s), 3) == "b", R.note)
	R.fuse(s)
	var e: Form = A.active[0]
	var fk := R.fusion_key(s, e)
	T.check("room: Fusion joins the chosen place with the next one whose element reacts: both rank 9, the fusion rank 9 on A/A/A (troom_list_fuse)",
		A.active.size() == 1 and e.id == 101 and e.fused == 103 and e.rank == 9 and e.frank == 9 and s.reactions.fused.size() == 1 and fk != "" and R.note.begins_with("Fusion: "),
		"%d %s %s" % [A.active.size(), fk, R.note])
	R.variant(s, 6)
	T.check("room: on a fused place A/B switches the choices of the fusion", (A.picks.get("x" + fk, {}) as Dictionary).get(6, "") == "b" and R.note.begins_with("Fusion Rang 6 B"), R.note)
	R.fuse(s)
	var twice := R.note == "Dieser Platz traegt schon eine Fusion"
	R.put(s, 104, 0)
	T.check("room: a fusion that leaves its place takes its partner along", twice and s.reactions.fused.is_empty() and A.active[0].id == 104, str(twice))
	R.sel = Vector2i(1, 0)
	R.fuse(s)
	var passive_no := R.note == "Fuer eine Fusion einen aktiven Platz waehlen"
	R.clear_places(s)
	T.check("room: Plaetze leeren empties all six places", passive_no and A.active.is_empty() and A.passive.is_empty() and R.sel == Vector2i.ZERO and R.note == "Alle Plaetze leer", R.note)
	s.abilities.enabled = true
	R.rank = 9
	R.put(s, 101, 0)
	R.put(s, 103, 1)
	T.run(s, 240)
	T.check("room: the abilities on the places cast at the dummy and it counts", R.total > 0.0 and R.dummy_index(s) >= 0, str(R.total))

func test_menu() -> void:
	T.check("room: the count in steps of ten (troom_count_step)",
		TestRoom.count_step(1, 2) == 10 and TestRoom.count_step(10, 1) == 20 and TestRoom.count_step(100, 1) == 1 and TestRoom.count_step(100, 2) == 100
			and TestRoom.count_step(10, -1) == 1 and TestRoom.count_step(50, -1) == 40, "")
	var s := _room(20)
	var R: TestRoom = s.room
	var H := s.horde
	var t0 := s.time
	R.spawn(s, "warrior", 3)
	R.spawn(s, "scout", 2)
	R.spawn(s, "guard", 1)
	var kinds := [0, 0, 0]
	var life_ok := true
	for i in H.count:
		if H.flags[i] & Horde.F_BOSS != 0:
			continue
		kinds[H.kind[i]] += 1
		life_ok = life_ok and T.near(H.max_hp[i], Horde.BASE[H.kind[i]][0] * s.hp_mult, 0.01)
	T.check("room: enemies of one role with the strength of the minute (troom_spawn)", kinds == [3, 2, 1] and life_ok, "%s %s" % [kinds, life_ok])
	var e0 := H.elite_index
	R.spawn(s, "elite", 2)
	var elites := 0
	var two := true
	for i in H.count:
		if H.flags[i] & Horde.F_ELITE != 0:
			elites += 1
			two = two and (H.elites[H.ids[i]]["traits"] as Array).size() == 2
	T.check("room: an elite is a warrior made an elite of the minute (two traits from minute 15); the clock is unchanged",
		elites == 2 and H.elite_index == e0 + 2 and two and s.time == t0, "%d %s" % [elites, two])
	R.clear_enemies(s)
	T.check("room: Monster entfernen takes every enemy, not the dummy", H.count == 1 and R.dummy_index(s) >= 0, str(H.count))
	R.level(s, 10)
	var l11 := s.progress.level == 11 and s.hero.hp == s.hero.max_hp
	R.level(s, -100)
	T.check("room: her level up and down, never below 1, her life full", l11 and s.progress.level == 1, str(s.progress.level))
	var free := s.talents.points_free(s)
	R.points(s, 10)
	T.check("room: talent points on top (talent_test_points)", s.talents.points_free(s) == free + 10, "%d %d" % [free, s.talents.points_free(s)])
	R.gear(s, 3)
	var worn := 0
	var legend := true
	for k in s.gear.worn:
		if s.gear.worn[k] != null:
			worn += 1
			legend = legend and int(s.gear.worn[k]["rarity"]) == 3
	R.gear(s, -1)
	var none := true
	for k in s.gear.worn:
		none = none and s.gear.worn[k] == null
	T.check("room: one piece of a rarity a click, Ausruestung ablegen takes all of it (troom_gear)", worn == 1 and legend and none, "%d %s %s" % [worn, legend, none])

func test_bosses() -> void:
	var s := _room(20)
	var R: TestRoom = s.room
	var B := s.bosses
	var ok := R.boss(s, "sentinel")
	var b: Dictionary = B.list[0] if not B.list.is_empty() else {}
	var sc := Bosses.scaling(1200.0, s.level_hp, s.level_dmg)
	T.check("room: a boss with all nine abilities and the strength of the minute (troom_boss, boss_test.unlock = 9)",
		ok and B.list.size() == 1 and int(b["unlocked"]) == 9 and T.near(float(b["scaling"]["hp"]), float(sc["hp"]), 0.001), "%s %s" % [ok, b.get("scaling", {})])
	R.spawn(s, "warrior", 4)
	R.boss(s, "behemoth")
	var main: bool = B.list.size() == 1 and B.list[0]["key"] == "behemoth"
	var only_bodies := true
	for i in s.horde.count:
		only_bodies = only_bodies and s.horde.flags[i] & Horde.F_BOSS != 0
	T.check("room: the next boss takes the place of the last; a main boss sweeps the horde, not the dummy", main and only_bodies and R.dummy_index(s) >= 0, str(main))
	R.clear_boss(s)
	var left := 0
	for i in s.horde.count:
		left += 1 if s.horde.flags[i] & Horde.F_BOSS != 0 and s.horde.flags[i] & Horde.F_DUMMY == 0 else 0
	T.check("room: Boss entfernen ends the fight without its death: no body, no blocks, no test, nothing falls",
		B.list.is_empty() and left == 0 and B.test.is_empty() and s.pickups.list.is_empty() and not s.population.hold, str(left))
	var w := _room(10, 0)
	T.check("room: the hydra lives in the Versunkener Tempel only", not w.room.boss(w, "hydra") and w.room.note == "Der Chor lebt im Versunkenen Tempel (Level 3)" and w.bosses.list.is_empty(), w.room.note)
	var bl := TestRoom.boss_list()
	T.check("room: the menu calls the three minibosses, then the nine main bosses", bl.size() == 12 and bl[0][0] == "sentinel" and bl[3][0] == "dragon", str(bl.size()))

func test_title_mode() -> void:
	var cfg0: Dictionary = TestMenu.cfg.duplicate()
	TestMenu.cfg["mode"] = "room"
	TestMenu.cfg["room_minute"] = 10
	TestMenu.cfg["level"] = 1
	TestMenu.cfg["klass"] = 1
	var rows := TestMenu.rows()
	var labels := []
	for r in rows:
		labels.append(r[0])
	T.check("room: the rows of Testraum (Modus, Level, Spielminute, Klasse, Hiebe, start, Zurueck)",
		labels == ["Modus", "Level", "Spielminute", "Klasse", "Hiebe", "Testraum starten", "Zurueck"] and String(rows[2][1]) == "10 (Staerke der Monster)", str(labels))
	for k in 6:
		TestMenu.change(2, 1)
	var hi := int(TestMenu.cfg["room_minute"])
	TestMenu.change(2, -1)
	var L: Dictionary = TestMenu.change(5, 1).get("start", {})
	var o: Dictionary = L.get("opts", {})
	T.check("room: the minute goes in steps of five up to 30; the start hands the game the room (no horde, the floor plan, no talents)",
		hi == 30 and o.get("room", "") == "25" and o.get("time", "") == "1500" and o.has("nogen") and o.has("noenemies") and o.has("test") and o.get("talents", "") == "0"
			and L.get("class", "") == "mage" and int(L.get("level", -1)) == 1, "%d %s" % [hi, L])
	var s := _room(25)
	T.check("room: the line of the test in the game", TestMenu.game_line(s, {"seed": "7"}) == "TESTRAUM | %s | Minute 25 | Seed 7" % Campaign.level(s.level_index)["name"],
		TestMenu.game_line(s, {"seed": "7"}))
	TestMenu.cfg = cfg0
	TestMenu.message = ""
