extends RefCounted
## Tests of what the HUD keeps between two pictures (25.12.2026, load test): its parts draw anew only when what they
## show changes (HudPart), and a text once laid out is kept (Ui.line).

var T

func run_all(runner) -> void:
	T = runner
	Ui.pad_pointer = Vector2(5, 5)      # there is no window whose mouse could be asked
	test_words()
	test_parts()
	test_bar()
	test_trail()
	Ui.pad_pointer = Vector2.INF
	test_lines()
	test_dodge()

## Looks at every part once more; how many of those with something to compare draw anew.
func _anew(h: Hud) -> int:
	var n := 0
	for p in h.parts:
		if p.look() and p.seen != null:
			n += 1
	return n

## How the texts of the code are read (Words.de).
func test_words() -> void:
	var bad: Array = []
	for w in [["Ueberladung", "Überladung"], ["Groesse", "Größe"], ["zerstoert", "zerstört"], ["Statue", "Statue"], ["neue", "neue"], ["Feuer", "Feuer"], ["Schuss", "Schuss"],
			["0.71 s", "0,71 s"], ["+12.5 %", "+12,5 %"], ["21.12.2026 22:14", "21.12.2026 22:14"], ["By Attribution 4.0 License", "By Attribution 4.0 License"],
			["http://creativecommons.org/licenses/by/4.0/", "http://creativecommons.org/licenses/by/4.0/"], ["ACE-Step 1.5", "ACE-Step 1.5"], ["Ende. 3 Gegner", "Ende. 3 Gegner"]]:
		if Words.de(w[0]) != w[1]:
			bad.append(Words.de(w[0]))
	T.check("words: umlauts and the comma where German has them; dates, versions and addresses keep their points", bad.is_empty(), str(bad))

func test_parts() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	s.set_class("mage")
	s.bosses.test_equip(s, 15.0)
	s.blows.got = 3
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
		"wind-up": func(): s.blows.now = {"row": 0, "hit": 0, "third": false, "forms": [f], "q": 0.2},
		"wind-up runs": func(): s.blows.now["q"] = 0.6,
		"wind-up over": func(): s.blows.now = {},
		"rank": func(): f.rank += 1,
		"element": func(): f.el = 3 if f.el != 3 else 4,
		"a rune": func(): f.runes.append("echo"),
		"another rune": func(): f.runes[0] = "salve",
		"a rune of the one that protects her": func(): g.runes.append("riese"),
		"small shell": func(): s.runes.work.shell = 5.0,
		"rank of a passive one": func(): g.rank += 1,
		"ability gone": func(): s.abilities.active.pop_back(),
		"charge": func(): s.arcane.charge += 1,
		"next hit": func(): s.blows.step = 1,
		"flawless charge": func(): s.arcane.flawless += 1,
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
	# a fresh start: one place is hers, the others say when they come; the Samurai has no charges
	var r := Sim.new(Campaign.DEFAULT, 1)
	r.set_class("samurai")
	r.take_events()
	h = Hud.new()
	h.setup(r)
	_anew(h)
	T.check("hud: the Samurai has no charges", h._charges_state() == HudPart.NONE)
	h.handle({"t": "blows_open", "row": 1})
	T.check("hud: new hits are announced", String(h.toasts[-1]["text"]).contains("4 bis 6"))
	h.handle({"t": "third_hit", "x": 0.0, "y": 0.0, "el": 0})
	T.check("hud: a third hit lets its point swell", h.charge_pop > 0.0)
	h.free()

## The bar (user 26.12.2026): three places for attacks in a row, the one that protects her in the round frame at the right.
func test_bar() -> void:
	var R: Array = range(Runes.SPELLS).map(func(i): return Hud.place(0, i)) + [Hud.place(1, 0)]
	var ok := R.all(func(r): return (r as Rect2).has_area())
	for a in R.size():
		for b in a:
			ok = ok and not (R[a] as Rect2).intersects(R[b])
	T.check("bar: four places, none over another, from left to right", ok and range(Runes.SPELLS).all(func(i): return (R[i] as Rect2).end.x < (R[i + 1] as Rect2).position.x), str(R))

## The gold part of a life bar runs down under steady damage too (user 26.12.2026).
func test_trail() -> void:
	var hp := 100.0
	var shown := 100.0
	var most := 0.0
	for k in 540:                       # nine seconds, a small hit every sixth step down to a tenth of the life
		if k % 6 == 0:
			hp -= 1.0
		shown = U.trail(shown, hp, 100.0, U.DT)
		if k > 60:
			most = maxf(most, shown - hp)
	T.check("life bar: under steady damage the gold part stays a narrow strip", T.near(hp, 10.0) and most < 4.0, "%.1f, life %.0f" % [most, hp])
	shown = 100.0                       # one great blow: seen for a moment, gone within a second
	shown = U.trail(shown, 40.0, 100.0, U.DT)
	var first := shown
	for k in 60:
		shown = U.trail(shown, 40.0, 100.0, U.DT)
	T.check("life bar: a great blow shows and is gone after a second", first > 90.0 and T.near(shown, 40.0), "%.1f, %.1f" % [first, shown])
	T.check("life bar: it never shows less than the life", U.trail(40.0, 70.0, 100.0, U.DT) == 70.0)

func test_lines() -> void:
	var off: Array = []
	for f in [Ui.hud(), Ui.hud_b(), Ui.serif_b(), Ui.cond_b(), Ui.book()]:
		for size in [13, 18, 24, 41]:
			for t in ["1 234", "Waechter des Waldes", ""]:
				if Ui.text_w(f, t, size) != f.get_string_size(Words.de(t), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x:
					off.append([t, size])
	T.check("text: a kept line is as wide as the engine draws it", off.is_empty(), str(off))
	T.check("text: the same text is the same line", is_same(Ui.line(Ui.hud(), "Probe", 18), Ui.line(Ui.hud(), "Probe", 18)))
	for k in Ui.LINES_KEPT + 5:
		Ui.line(Ui.hud(), str(k), 18)
	T.check("text: only so many lines are kept", Ui._line_n <= Ui.LINES_KEPT, str(Ui._line_n))

## A perfect dodge and a new element say nothing (user 26.12.2026); the dodge is a picture (DodgeView).
func test_dodge() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	var h := Hud.new()
	h.setup(s)
	s.take_events()
	s.bank.gain(s, 2, 3.0)
	s.horde._perfect(s, s.horde.spawn_base(s, s.hero.x + 60.0, s.hero.y))
	var E := s.take_events()
	var hits := E.filter(func(e): return e["t"] == "perfect_dodge")
	for e in E:
		h.handle(e)
	T.check("dodge: a perfect one opens the counter and puts no words on the screen", hits.size() == 1 and s.heavy.counter_until > s.time and h.toasts.is_empty(), str(h.toasts))
	var v := DodgeView.new()
	v.setup(s, WorldView.SAMURAI)
	v.handle(hits[0])
	v.update(0.1, Vector3.ZERO, 0, false, 0.0)
	v.handle(hits[0])
	T.check("dodge: the blow of many at once is one picture", T.near(v._t, 0.1))
	T.check("dodge: her outline glows while the counter waits", v._ready > 0.5)
	s.heavy.counter_until = -10.0
	for i in 60:
		v.update(0.02, Vector3.ZERO, 0, false, 0.0)
	T.check("dodge: a second later nothing of it is left", v._ready < 0.02 and v._t > DodgeView.TIME)
	v.free()
	h.free()
