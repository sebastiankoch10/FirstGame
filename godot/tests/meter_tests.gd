extends RefCounted
## Tests of the damage meter (K81 package 6, Teil 3b; damage_meter and run_spell_stats of the GameMaker version, K70):
## every source books what reached a life (weapon, abilities, discharges, reactions, burns by their source), healing
## and shielding, the rows are sorted with share and rate, the panel beside the map of
## a run, the large one on the status tab, the strip of the spells tab and the end of the run.

const ROOT := "user://_tests_meter/"

var T

func run_all(runner) -> void:
	T = runner
	var root0 := Saves.root
	Saves.root = ROOT
	Settings.reset()
	test_sources()
	test_burns()
	test_heal_block()
	test_rows()
	test_panel()
	test_menus()
	DirAccess.remove_absolute(ROOT + Settings.FILE)
	DirAccess.remove_absolute(ROOT)
	Settings.reset()
	DamageMeter.mode = 0
	Saves.root = root0

## An enemy that does not die from the tests' blows.
func _target(s: Sim) -> int:
	var H := s.horde
	var i := H.spawn(s, s.hero.x + 300.0, s.hero.y)
	H.max_hp[i] = 1000000.0
	H.hp[i] = 1000000.0
	return i

func _form(s: Sim, key: String) -> Form:
	for id in Abilities.pool():
		if Abilities.make(id).key == key:
			return s.abilities.give(s, id)
	return null

func test_sources() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	var H := s.horde
	var i := _target(s)
	var f := _form(s, "geschoss")
	var w := H.damage(s, i, 40.0, 0, 0.0, true)
	f.dmg(s, i, 50.0, 0.0)
	var fd := H.last_actual
	H.damage(s, i, 30.0, 0, 0.0, false, true, RunStats.DISCHARGE)
	H.damage(s, i, 20.0, 0, 0.0, false, true, RunStats.REACTION)
	H.damage(s, i, 10.0, 0, 0.0, false, true, RunStats.NONE)
	var S := s.stats
	var ok: bool = S.amount(RunStats.WEAPON, 0) == w and S.amount(f.id, 0) == fd and S.amount(RunStats.DISCHARGE, 0) == 30.0 \
		and S.amount(RunStats.REACTION, 0) == 20.0 and not S.by.has(RunStats.NONE) and S.by[f.id]["hits"] == 1
	T.check("meter: a blow books what reached the life to its source: the weapon, the ability, the discharges, the reactions (run_stats_damage)",
		ok, str(S.by))
	var sum := 0.0
	for k in S.by:
		sum += S.by[k]["damage"]
	T.check("meter: the sources add up to the damage of the run but what belongs to none", absf(sum + 10.0 - s.damage_dealt) < 0.01, "%f %f" % [sum, s.damage_dealt])

func test_burns() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	var H := s.horde
	var i := _target(s)
	var f := _form(s, "geschoss")
	f.burn(H, i, 60.0, 600.0)
	var j := _target(s)
	H.burn_max(j, 60.0, 300.0, RunStats.WEAPON)
	H.burn_max(j, 60.0, 100.0, RunStats.REACTION)    # a weaker flame on a burning enemy keeps its source
	for n in 30:
		H.step(s)
	var S := s.stats
	var ok: bool = S.amount(f.id, 0) > 0.0 and S.by[f.id]["hits"] == 0 and S.amount(RunStats.WEAPON, 0) > 0.0 and not S.by.has(RunStats.REACTION)
	T.check("meter: a burn ticks to the source of its flame, a weaker flame keeps the source, a tick is no hit (burn_spell_id)", ok, str(S.by))

func test_heal_block() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	var f := _form(s, "geschoss")
	s.hero.hp = s.hero.max_hp - 40.0
	var h := f.heal(s, 15.0)
	var sh := _form(s, "schild")
	sh.el = AbilityData.STEEL
	sh.cur = 50.0
	var left := s.abilities.absorb(s, 30.0)
	var S := s.stats
	T.check("meter: healing that reached her life books to its ability, what a shield took to the shield (run_stats_heal, .blocked)",
		h > 0.0 and S.amount(f.id, 1) == h and left == 0.0 and S.amount(sh.id, 2) == 30.0, "%f %f %f" % [h, left, S.amount(sh.id, 2)])

func test_rows() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	var f := _form(s, "geschoss")
	var S := s.stats
	S.damage(RunStats.WEAPON, 100.0, 0.0)
	S.damage(f.id, 300.0, 0.0)
	S.damage(RunStats.REACTION, 50.0, 6.0)
	S.heal(f.id, 20.0, 2.0)
	s.time = 10.0
	var D := S.rows(s, 0)
	var R: Array = D["rows"]
	var names := R.map(func(r): return r["name"])
	var ok: bool = names == [f.title(), "Waffe", "Reaktionen"] and absf(R[0]["share"] - 300.0 / 450.0) < 0.001 \
		and absf(R[0]["dps"] - 30.0) < 0.001 and absf(R[2]["dps"] - 12.5) < 0.001 and D["total"] == 450.0 and absf(D["dps"] - 52.5) < 0.001
	T.check("meter: the rows are sorted, with their share and their rate since their first hit; the head sums them (dmeter_rows)", ok, str(R))
	var heal: Array = S.rows(s, 1)["rows"]
	T.check("meter: the page Heilung holds only what healed, Schutz nothing yet", heal.size() == 1 and heal[0]["amount"] == 20.0 and S.rows(s, 2)["rows"].is_empty())
	var col_ok: bool = DamageMeter.color(R[1]) == DamageMeter.STEEL and DamageMeter.color(R[2]) == DamageMeter.AMBER and DamageMeter.color(R[0]) == (Ui.element_col(f.el) if f.el >= 0 else DamageMeter.PLAIN)
	T.check("meter: a row in its element, steel for the weapon, amber for the reactions; short numbers (dmeter_color, dmeter_short)",
		col_ok and DamageMeter.short(950.0) == "950" and DamageMeter.short(12345.0) == "12.3k" and DamageMeter.short(1204000.0) == "1.20M", "%s %s %s" % [DamageMeter.color(R[0]), DamageMeter.short(12345.0), DamageMeter.short(1204000.0)])

func test_panel() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	var m := MeterPanel.new()
	m.setup(s)
	T.check("meter panel: nothing before its first sum", not m.rect().has_area())
	m.step(0.016)
	var empty := m.rect().size.y
	var f := _form(s, "geschoss")
	s.stats.damage(RunStats.WEAPON, 100.0, 0.0)
	m.step(0.016)
	var waits: bool = (m.pages[0]["rows"] as Array).is_empty()
	m.step(MeterPanel.TAKT)
	T.check("meter panel: it sums four times a second", waits and m.pages[0]["rows"].size() == 1)
	s.stats.damage(f.id, 300.0, 0.0)
	m.step(MeterPanel.TAKT)
	var before: float = m._row[RunStats.WEAPON]["y"]
	for i in 120:
		m.step(0.016)
	T.check("meter panel: a row that is overtaken glides down one place", before < 0.99 and absf(m._row[RunStats.WEAPON]["y"] - 1.0) < 0.01 and absf(m._row[f.id]["y"]) < 0.01, str(m._row))
	s.stats.damage(RunStats.WEAPON, 203.0, 0.0)
	m.step(MeterPanel.TAKT)
	var near: bool = m.pages[0]["rows"][0]["sid"] == f.id
	s.stats.damage(RunStats.WEAPON, 30.0, 0.0)
	m.step(MeterPanel.TAKT)
	T.check("meter panel: a source passes another only with a clear lead", near and m.pages[0]["rows"][0]["sid"] == RunStats.WEAPON)
	var two := m.rect().size.y
	s.stats.heal(f.id, 20.0, 2.0)
	s.stats.block(f.id, 20.0)
	m.step(MeterPanel.TAKT)
	T.check("meter panel: healing and shielding stand below once there is some", two > empty and m.rect().size.y > two + 100.0, "%f %f %f" % [empty, two, m.rect().size.y])
	for k in 14:
		s.stats.damage(Abilities.pool()[k], 10.0, 0.0)
	s.stats.heal(RunStats.REACTION, 5.0, 0.0)
	s.stats.heal(RunStats.WEAPON, 5.0, 0.0)
	m.step(MeterPanel.TAKT)
	T.check("meter panel: full, below the lines of the boss test, it ends above the key hint and left of the plate",
		112.0 + m.rect().size.y < 1016.0 and m.rect().end.x < Hud.PLATE_X - 100.0, str(m.rect()))
	T.check("meter panel: a small share never reads as none", MeterPanel.percent(0.003) == "< 1 %" and MeterPanel.percent(0.0) == "0 %" and MeterPanel.percent(0.416) == "42 %")
	m.stands = false
	T.check("meter panel: none beside the list of the test room", not m.rect().has_area())
	m.free()

func test_menus() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	var scr := Screens.new()
	scr.setup(s, Sfx.new())
	var P := scr.pause
	DamageMeter.mode = 0
	scr.open_pause(PauseMenu.STATUS)
	var M := P.status_meter()
	var inside := P.status_card().encloses(M) and M.position.y > PauseMenu.AREA.position.y + 50.0
	P.input(_click(DamageMeter.tab_rect(M.position.x, M.position.y, M.size.x, 1).get_center()))
	var page := DamageMeter.mode == 1
	P.input(_click(DamageMeter.tab_rect(M.position.x, M.position.y, M.size.x, 2).get_center()))
	page = page and DamageMeter.mode == 2
	scr.close_pause()
	var E := scr.end_meter_rect()
	var free := E.position.y >= Hud.MAP_FY + 236.0 + 40.0 and E.position.x > Screens.W * 0.5 + 400.0 + 30.0 and E.end.x <= Screens.W and E.end.y <= Screens.H
	T.check("meter: the status tab holds the meter below its ribbon and its pages switch by click; at the end of the run it stands right of the card, below the minimap (run_end_meter_rect)",
		inside and page and free and scr.end_meter().size.y > 400.0, "%s %s %s %s" % [inside, page, free, E])
	DamageMeter.mode = 0
	var a := scr.audio
	scr.free()
	a.free()

func _click(p: Vector2) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = p
	return e
