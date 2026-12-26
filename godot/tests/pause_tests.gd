extends RefCounted
## Tests of the pause with tabs (K81 package 6, Teil 3; pause_tabs and menu_v3 of the GameMaker version): one menu for
## Esc, C and T with six tabs, the last tab stays, Held and Talente are the two windows, Q/E and T/C switch,
## the actions, the five places of the spells tab and the reactions she can set off, the settings and test helpers.

const ROOT := "user://_tests_pause/"

var T

func run_all(runner) -> void:
	T = runner
	var root0 := Saves.root
	Saves.root = ROOT
	test_tabs()
	test_keys()
	test_layout()
	test_spells()
	test_drag()
	test_circle()
	test_reactions()
	test_options()
	test_cheats()
	test_number()
	DirAccess.remove_absolute(ROOT + Settings.FILE)
	DirAccess.remove_absolute(ROOT)
	Settings.reset()
	Settings.apply_audio()
	Saves.root = root0

func _screens() -> Screens:
	var s := Sim.new(Campaign.DEFAULT, 1)
	var scr := Screens.new()
	scr.setup(s, Sfx.new())
	return scr

func _free(scr: Screens) -> void:
	var a := scr.audio
	scr.free()
	a.free()

func _key(k: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.pressed = true
	return e

func _click(p: Vector2) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = p
	return e

func test_tabs() -> void:
	var scr := _screens()
	var opened := scr.open_pause()
	var hero := scr.paused and scr.pause.tab == PauseMenu.HERO and scr.gear_open and scr.gear_win.visible and not scr.talent_open
	scr.show_tab(PauseMenu.MAP)
	var own := not scr.gear_open and not scr.gear_win.visible and not scr.talent_open
	scr.show_tab(PauseMenu.TALENTS)
	var tal := scr.talent_open and scr.talent_win.visible and not scr.gear_open and not scr.gear_win.visible
	scr.close_pause()
	var closed := not scr.paused and not scr.talent_open and not scr.talent_win.visible
	scr.open_pause()
	var kept := scr.pause.tab == PauseMenu.TALENTS and scr.talent_open
	scr.close_pause()
	T.check("pause: Esc opens one menu with six tabs, Held first; Held and Talente open their window, the others close it; the last tab stays (pause_tab_set)",
		opened and hero and own and tal and closed and kept, "%s %s %s %s %s %s" % [opened, hero, own, tal, closed, kept])
	scr.open_gear()
	var c := scr.paused and scr.pause.tab == PauseMenu.HERO and scr.gear_open
	scr.close_gear()
	scr.open_talents()
	var t := scr.paused and scr.pause.tab == PauseMenu.TALENTS and scr.talent_open
	scr.close_talents()
	T.check("pause: C opens the tab Held, T the tab Talente; closing a window ends the pause", c and t and not scr.paused)
	scr.sim.over = true
	T.check("pause: no pause after the end of the run", not scr.open_pause())
	_free(scr)

func test_keys() -> void:
	var scr := _screens()
	var P := scr.pause
	scr.open_pause(PauseMenu.HERO)
	P.input(_key(KEY_E))
	var e := P.tab == PauseMenu.SPELLS
	P.input(_key(KEY_Q))
	P.input(_key(KEY_Q))
	var q := P.tab == PauseMenu.OPTIONS
	P.input(_key(KEY_T))
	var t := P.tab == PauseMenu.TALENTS and scr.talent_open
	P.searching = true
	var typed := not P.input(_key(KEY_E))
	P.searching = false
	P.input(_key(KEY_T))
	var shut := not scr.paused
	T.check("pause: Q and E switch the tabs around, T and C open their tab and close the pause on it; while the talent search takes letters they stay its own",
		e and q and t and typed and shut, "%s %s %s %s %s" % [e, q, t, typed, shut])
	scr.open_pause(PauseMenu.SPELLS)
	P.input(_key(KEY_ESCAPE))
	var esc := not scr.paused
	scr.open_pause(PauseMenu.HERO)
	var to_window := not P.input(_key(KEY_ESCAPE))
	P.input(_click(P.tab_rect(PauseMenu.OPTIONS).get_center()))
	var clicked := P.tab == PauseMenu.OPTIONS and not scr.gear_open
	P.input(_click(P.resume_rect().get_center()))
	T.check("pause: Esc on an own tab goes on, on Held the window takes it (a drag first); a click on a tab opens it, Weiterspielen goes on",
		esc and to_window and clicked and not scr.paused, "%s %s %s %s" % [esc, to_window, clicked, scr.paused])
	# a new run ends this one: it asks once more; leaving keeps the run and goes at once
	var said: Array = []
	P.act.connect(func(id): said.append(id))
	P.tab = PauseMenu.OPTIONS
	P.input(_click(P.action_rect(0).get_center()))
	var asks: bool = said.is_empty() and P.asked == "restart"
	P.input(_click(Vector2(960, 1000)))
	var forgets := P.asked == ""
	P.input(_click(P.action_rect(0).get_center()))
	P.input(_click(P.action_rect(0).get_center()))
	T.check("pause: Neuer Lauf asks once more, a click elsewhere forgets it", asks and forgets and said == ["restart"], str([asks, forgets, said]))
	_free(scr)

func test_layout() -> void:
	var P := PauseMenu.new()
	P.sim = Sim.new(Campaign.DEFAULT, 1)
	var ok := true
	var bar := Rect2(0, 0, 1920, PauseMenu.BAR_H)
	var rects: Array = [P.resume_rect(), Rect2(40, 20, 300, 50)]        # the way back; the clock and the place
	for i in PauseMenu.TABS.size():
		rects.append(P.tab_rect(i))
	for i in rects.size():
		ok = ok and bar.encloses(rects[i])
		for j in range(i + 1, rects.size()):
			ok = ok and not (rects[i] as Rect2).intersects(rects[j])
	T.check("pause: clock, tabs and the way back lie in the bar without overlapping", ok, str(rects))
	P.to_title = false
	var two: bool = P.actions().map(func(a): return a[1]) == ["restart", "quit"]
	P.to_title = true
	var three: bool = P.actions().map(func(a): return a[1]) == ["restart", "leave", "quit"]
	var area := PauseMenu.AREA
	var below := area.position.y >= PauseMenu.BAR_H and area.encloses(TalentWindow.MAP) and area.encloses(TalentWindow.LEFT) and area.encloses(TalentWindow.RIGHT) and area.encloses(GearWindow.CARD)
	T.check("pause: every page lies in one window below the bar; Zum Titel only from the title, Spiel beenden always", two and three and below)
	var rows_ok := true
	for k in 4:
		var r := P.spell_row_rect(k)
		rows_ok = rows_ok and area.encloses(r)
		for j in range(k + 1, 4):
			rows_ok = rows_ok and not r.intersects(P.spell_row_rect(j))
	for i in Settings.count():
		rows_ok = rows_ok and area.encloses(P.option_rect(i)) and not P.option_rect(i).intersects(P.cheat_rect(0))
	for i in 3:
		rows_ok = rows_ok and area.encloses(P.action_rect(i)) and not P.action_rect(i).intersects(P.cheat_rect(1))
	T.check("pause: the four places of the spells tab, the rows and buttons of the settings lie in the page without overlapping", rows_ok and area.encloses(P.meter_rect()))
	for n in [P.icons, P.ground, P.signs]:
		n.free()
	P.free()

func test_spells() -> void:
	var P := PauseMenu.new()
	var s := Sim.new(Campaign.DEFAULT, 1)
	P.sim = s
	var rows := P.spell_rows()
	var empty := rows.size() == 4 and rows.all(func(r): return r["f"] == null)
	var none: Array = P.owned()["pairs"]
	s.abilities.start_with(s, "all", 1)
	rows = P.spell_rows()
	var filled: bool = rows[0]["f"] != null and rows[0]["group"] == 0 and rows[3]["group"] == 1
	var O := P.owned()
	var els := {}
	for f: Form in s.abilities.active:
		if f.el >= 0:
			els[f.el] = true
	T.check("pause: four places, three for attacks and one for what protects her; the circle joins every two elements of her active abilities",
		empty and none.is_empty() and filled and els.size() >= 2 and O["pairs"].size() == els.size() * (els.size() - 1) / 2, str(O["pairs"]))
	var E := P.element_geo()
	var spread := true
	for i in ElementBank.COUNT:
		for j in range(i + 1, ElementBank.COUNT):
			spread = spread and P.element_pos(E, i).distance_to(P.element_pos(E, j)) > 60.0
	var q0: Array = O["pairs"][0]
	var mid: Vector2 = (P.element_pos(E, q0[0]) + P.element_pos(E, q0[1])) * 0.5
	var line := P.line_at(E, O, mid)
	T.check("pause: the seven elements stand apart on their circle, the pointer on a line finds its pair", spread and line == q0, str(line))
	for n in [P.icons, P.ground, P.signs]:
		n.free()
	P.free()

## The runes of the spells tab go from ability to ability with the mouse (user 26.12.2026).
func test_drag() -> void:
	var scr := _screens()
	var P := scr.pause
	var A: Abilities = scr.sim.abilities
	for f in A.active + A.passive:
		f.runes.clear()
	A.active.clear()
	A.passive.clear()
	var a: Form = A.give(scr.sim, 101, 5)
	var b: Form = A.give(scr.sim, 103, 1)
	var g: Form = A.give(scr.sim, 302, 3)
	a.runes.assign(["faecher", "echo"])
	scr.open_pause(PauseMenu.SPELLS)
	var up := func(p: Vector2) -> InputEventMouseButton:
		var ev := _click(p)
		ev.pressed = false
		return ev
	P.input(_click(P.stone_at(0, 1)))
	var held: bool = P.drag.get("rune", "") == "echo"
	P.input(up.call(P.spell_row_rect(1).get_center()))
	T.check("pause: a rune dragged onto another ability moves there", held and P.drag.is_empty() and a.runes == ["faecher"] and b.runes == ["echo"] and P.spell_sel == 1, str([held, a.runes, b.runes]))
	P.input(_click(P.stone_at(0, 0)))
	P.input(up.call(P.stone_at(1, 0)))
	T.check("pause: let go on a rune both change places", a.runes == ["echo"] and b.runes == ["faecher"], str([a.runes, b.runes]))
	P.input(_click(P.stone_at(1, 0)))
	P.input(up.call(P.spell_row_rect(3).get_center()))
	T.check("pause: one that does not fit stays where it was and the menu says why", b.runes == ["faecher"] and g.runes.is_empty() and String(P.answer[0]).contains("nur in angreifende"), str(P.answer))
	P.input(_click(P.stone_at(1, 0)))
	P.input(up.call(Vector2(1500, 900)))
	T.check("pause: let go beside the list nothing happens", b.runes == ["faecher"] and P.drag.is_empty())
	var inside := true
	for k in 4:
		for j in 5:
			inside = inside and P.spell_row_rect(k).encloses(Rect2(P.stone_at(k, j) - Vector2.ONE * 14.0, Vector2.ONE * 28.0))
	T.check("pause: five runes lie inside each place of the list", inside)
	_free(scr)

## The circle beside the cards of a level-up (user 26.12.2026): what the card under the pointer would join.
func test_circle() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	var A := s.abilities
	T.check("circle: with nothing yet a card has no line to show", ElementCircle.links(A, 101).is_empty() and String(ElementCircle.says(A, {"id": 101})[0]) == "DEIN ERSTES ELEMENT")
	s.abilities.start_with(s, "101:4,113:2", 1)     # fire and light
	var L := ElementCircle.links(A, 104)
	T.check("circle: a card of ice joins fire and light, both new", L.size() == 2 and L.all(func(o): return o["fresh"]) and L.map(func(o): return o["pair"]) == [[0, 1], [1, 5]] and L[0]["with"] == ["Feuerball"], str(L))
	var same := ElementCircle.links(A, 610)          # fire again: light is joined already
	T.check("circle: an element she has brings no new line", same.size() == 1 and not same[0]["fresh"] and String(ElementCircle.says(A, {"id": 610})[0]) == "SCHON VERBUNDEN", str(same))
	T.check("circle: a rank more brings none either", ElementCircle.links(A, 101).all(func(o): return not o["fresh"]))
	T.check("circle: a protecting ability that strikes nobody joins nothing", ElementCircle.links(A, 751).is_empty() and String(ElementCircle.says(A, {"id": 751})[2]).contains("trifft niemanden"))
	T.check("circle: it stands beside abilities, not beside runes", Screens.shows_circle([{"id": 101}, {"id": 104}]) and not Screens.shows_circle([{"id": -100, "type": "rune"}]) and not Screens.shows_circle([{"id": 0, "info": true}]))
	T.check("circle: the cards and the circle fit side by side", 3 * ChoiceWindow.CARD_W + 3 * ChoiceWindow.GAP + ChoiceWindow.CIRCLE_W <= Screens.W - 80.0)

## The panel "Elemente und Reaktionen" (user 25.12.2026): only her active abilities light up; a line joins every
## two of their elements; her weapon has its ring; nothing twice, nothing outside.
func test_reactions() -> void:
	var P := PauseMenu.new()
	var on := func(list: Array) -> Array: return range(ElementBank.COUNT).filter(func(i): return list[i])
	var count := func(O: Dictionary) -> int: return P.reaction_rows(O).size()
	# Feuerball and Hagelschlag active; Windspiel protects her
	var s := Sim.new(Campaign.DEFAULT, 1)
	P.sim = s
	s.abilities.start_with(s, "101:1,651:1,703:1", 1)
	var O := P.owned()
	T.check("reactions: only the elements of the active abilities light up; fire and ice of two abilities react", s.abilities.passive.size() == 1 and on.call(O["spell"]) == [0, 1]
		and O["pairs"] == [[0, 1]] and on.call(O["weapon"]) == [] and count.call(O) == 1, str(O))
	s.abilities.give(s, 103, 1)
	O = P.owned()
	T.check("reactions: a third ability of lightning: three pairs", on.call(O["spell"]) == [0, 1, 2] and O["pairs"] == [[0, 1], [0, 2], [1, 2]] and count.call(O) == 3, str(O))
	# her first hits carry Dunkelheit: a ring, nothing more
	var g: String = s.talents.group_id("core")
	s.bank.owned[ElementBank.key(g, 6)] = true
	s.bank.active[g] = 6
	O = P.owned()
	T.check("reactions: the element of her weapon has its ring, but neither light nor a line", not O["spell"][6] and O["weapon"][6] and O["pairs"].size() == 3, str(O))
	var E := P.element_geo()
	var mid: Vector2 = (P.element_pos(E, 6) + P.element_pos(E, 0)) * 0.5
	T.check("reactions: the pointer finds no line at her weapon's element", P.line_at(E, O, mid) == [])
	s.abilities.active.assign([s.abilities.active[0]])
	T.check("reactions: one ability alone: no reaction", P.owned()["pairs"] == [] and count.call(P.owned()) == 0)
	# as many reactions as there could ever be: every row in its place
	var all: Array = []
	for a in ElementBank.COUNT:
		for b in range(a + 1, ElementBank.COUNT):
			all.append([a, b])
	var bad: Array = []
	for n in 16:
		var rows := P.reaction_rows({"pairs": all.slice(0, n)})
		if rows.size() != n:
			bad.append([n, "missing"])
		for i in rows.size():
			if not P.reaction_area().encloses(rows[i]["rect"]) or (i > 0 and (rows[i]["rect"] as Rect2).intersects(rows[i - 1]["rect"])):
				bad.append([n, i])
	T.check("reactions: the names keep clear of the circle", P.reaction_area().position.x > float(E["cx"]) + float(E["R"]) + 28.0)
	T.check("reactions: up to fifteen reactions stay inside the panel, each once", bad.is_empty(), str(bad.slice(0, 6)))
	for n in [P.icons, P.ground, P.signs]:
		n.free()
	P.free()

func test_options() -> void:
	Settings.reset()
	var scr := _screens()
	var P := scr.pause
	scr.open_pause(PauseMenu.OPTIONS)
	P.input(_click(P.option_rect(Settings.KEYS.find("shake")).get_center()))
	var shake := Settings.shake_k() == 0.5
	P.input(_click(P.cheat_rect(0).get_center()))
	var god := scr.sim.cheat_god and not scr.sim.cheat_oneshot
	P.input(_click(P.cheat_rect(1).get_center()))
	P.input(_click(P.cheat_rect(0).get_center()))
	var one := not scr.sim.cheat_god and scr.sim.cheat_oneshot
	T.check("pause: Einstellungen holds the one list of the settings (a click turns a row on) and the test helpers of the run", shake and god and one)
	_free(scr)
	Settings.reset()

func test_cheats() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	s.cheat_god = true
	var hp := s.hero.hp
	s.hero.receive(s, 30.0, 0.0, s.hero.x + 10.0, s.hero.y)
	var safe := s.hero.hp == hp
	s.cheat_god = false
	s.cheat_oneshot = true
	var H := s.horde
	var i := H.spawn(s, s.hero.x + 200.0, s.hero.y)
	var full := H.hp[i] > 1.0
	H.damage(s, i, 1.0, 0, 0.0)
	var kills := full and H.hp[i] <= 0.0
	T.check("pause: Unverwundbar keeps her life, Jeder Treffer toetet takes all of an enemy's life (dev_cheats)", safe and kills, "%s %s %d" % [safe, kills, i])

func test_number() -> void:
	T.check("pause: large numbers with the decimal comma (mv3_number)",
		PauseMenu.number(950.0) == "950" and PauseMenu.number(12345.0) == "12,3 Tsd." and PauseMenu.number(2500000.0) == "2,50 Mio." and PauseMenu.clock(125.0) == "02:05")
