extends RefCounted
## Tests of what the HUD keeps between two pictures (25.12.2026, load test): its parts draw anew only when what they
## show changes (HudPart), and a text once laid out is kept (Ui.line).

var T

func run_all(runner) -> void:
	T = runner
	Ui.pad_pointer = Vector2(5, 5)      # there is no window whose mouse could be asked
	test_parts()
	Ui.pad_pointer = Vector2.INF
	test_lines()

## Looks at every part once more; how many of those with something to compare draw anew.
func _anew(h: Hud) -> int:
	var n := 0
	for p in h.parts:
		if p.look() and p.seen != null:
			n += 1
	return n

func test_parts() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	s.set_class("mage")
	s.bosses.test_equip(s, 15.0)
	s.take_events()
	var h := Hud.new()
	h.setup(s)
	h.hint = "WASD laufen"
	_anew(h)
	T.check("hud: nothing happened, no part draws anew", _anew(h) == 0)
	var live := h.parts.filter(func(p): return p.seen == null).size()
	T.check("hud: only a few parts move all the time", live <= 6, str(live))
	# everything a part shows has to be in its state: each of these changes must reach the picture
	var f: Form = s.abilities.active[0]
	var g: Form = s.abilities.passive[0]
	var changes := {
		"time": func(): s.time += 1.0,
		"life": func(): s.hero.hp -= 7.0,
		"most life": func(): s.hero.max_hp += 5.0,
		"a hit": func(): s.hero.hurt_flash = 0.1,
		"guard": func(): s.hero.guard_time = 1.0,
		"lives": func(): s.lives -= 1,
		"experience": func(): s.progress.xp += 1.0,
		"level": func(): s.progress.level += 1,
		"level pop": func(): h.level_pop = 0.4,
		"cooldown": func(): f.cooldown = 50.0,
		"cooldown runs": func(): f.cooldown -= 1.0,
		"rank": func(): f.rank += 1,
		"element": func(): f.el = 3 if f.el != 3 else 4,
		"second orb": func(): f.el2 = 5 if f.el2 != 5 else 6,
		"rank of a passive one": func(): g.rank += 1,
		"ability gone": func(): s.abilities.active.pop_back(),
		"charge": func(): s.arcane.charge += 1,
		"hit of the combo": func(): s.arcane.seq += 1,
		"flawless charge": func(): s.arcane.flawless += 1,
		"orb in the weapon": func(): s.elements.weapon_el = 2 if s.elements.weapon_el != 2 else 1,
		"container filled": func(): s.elements.orbs[4] += 1,
		"second charge": func(): s.elements.orbs[4] += 1,
		"hint": func(): h.hint = "Tab Karte",
		"test helper": func(): s.cheat_god = true,
		"line of a test": func(): h.test_line = "TESTSZENE",
	}
	var lost: Array = []
	for k in changes:
		changes[k].call()
		if _anew(h) == 0:
			lost.append(k)
	T.check("hud: every change of what it shows is drawn", lost.is_empty(), str(lost))
	T.check("hud: and then it rests again", _anew(h) == 0)
	h.free()
	# prototype "ein Zauber je Hieb" (Packs): the bars of the combo go, only what the next hit throws has its frame
	var r := Sim.new(Campaign.DEFAULT, 1)
	r.set_class("samurai")
	r.bosses.test_equip(r, 15.0)
	r.take_events()
	h = Hud.new()
	h.setup(r)
	_anew(h)
	for q in r.abilities.active:
		q.cooldown = 0.0
	_anew(h)
	r.heavy.packs = Packs.new()
	T.check("hud: the prototype changes the combo and the frames", _anew(h) >= 2 and h._combo_state() == HudPart.NONE)
	h.free()

func test_lines() -> void:
	var off: Array = []
	for f in [Ui.hud(), Ui.hud_b(), Ui.serif_b(), Ui.cond_b(), Ui.book()]:
		for size in [13, 18, 24, 41]:
			for t in ["1 234", "Waechter des Waldes", ""]:
				if Ui.text_w(f, t, size) != f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x:
					off.append([t, size])
	T.check("text: a kept line is as wide as the engine draws it", off.is_empty(), str(off))
	T.check("text: the same text is the same line", is_same(Ui.line(Ui.hud(), "Probe", 18), Ui.line(Ui.hud(), "Probe", 18)))
	for k in Ui.LINES_KEPT + 5:
		Ui.line(Ui.hud(), str(k), 18)
	T.check("text: only so many lines are kept", Ui._line_n <= Ui.LINES_KEPT, str(Ui._line_n))
