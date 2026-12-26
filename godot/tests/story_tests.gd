extends RefCounted
## Tests of the story (docs/Design/Geschichte & Welt.md): the texts keep the rules of the note, a run without the story
## stays as it was, a final boss speaks once, the places speak at most once per run and never twice in a row not at
## all, a boss takes the sentence away and gives it back, a skeleton whispers, lost lives and items carry their lines,
## a save game and a kept run hold it all, the chronicle shows only what was found.

const ROOT := "user://_tests_story/"

var T

func run_all(runner) -> void:
	T = runner
	var root0 := Saves.root
	var slot0 := Saves.slot
	Saves.root = ROOT
	_clean()
	test_texts()
	test_off()
	test_final()
	test_places()
	test_rhythm()
	test_boss_hides()
	test_whisper()
	test_names()
	test_end()
	test_question()
	test_life()
	test_items()
	test_saved()
	test_chronicle()
	test_pages()
	_clean()
	Saves.root = root0
	Saves.slot = slot0

func _clean() -> void:
	for n in range(1, Saves.SLOTS + 1):
		Saves.delete(n)
	DirAccess.remove_absolute(ROOT + Saves.ADOPTED)
	DirAccess.remove_absolute(ROOT)

func _sim(level: int = 0, found: Array = [], calm: bool = true) -> Sim:
	var s := Sim.new(level, 7)
	s.test_no_death = true
	if calm:                          # nobody comes and nothing is cast
		s.abilities.enabled = false
		s.population.on = false
		s.foe_packs.on = false
	s.story.found = found.duplicate()
	s.story.begin(s, 7)
	return s

func _steps(s: Sim, n: int) -> void:
	for i in n:
		s.step({})

func test_texts() -> void:
	var D := Story.data()
	var initials := ""
	for e in D["final"]:
		initials += String(e["text"]).left(1)
	var bad: Array = []
	var ids := {}
	for part in ["final", "places", "items", "whisper", "life"]:
		for e in D[part]:
			var t := String(e["text"])
			if t.length() > 90 or t.contains("!") or t.to_lower().contains(" tod") or (t.contains("König") and t.contains("Sumpf")) or ids.has(e["id"]):
				bad.append(t)
			ids[e["id"]] = true
	T.check("story: the initials of the nine final bosses give the name; no sentence is long, loud, doubled or says what the Gast is",
		initials == D["name"] and D["final"].size() == Campaign.count() and bad.is_empty(), "%s %s" % [initials, str(bad)])
	var full := true
	for l in Campaign.count():
		for kind in ["ruin", "altar", "spring", "camp"]:
			full = full and D["places"].any(func(e): return int(e["level"]) == l and e["place"] == kind)
	T.check("story: every level has a sentence for each kind of place", full and D["places"].size() == 46)
	var names: Array = []
	for k in Gear.NAMES:
		names.append_array(Gear.NAMES[k])
	T.check("story: every item with a line exists in the game", D["items"].all(func(e): return names.has(e["item"])))
	var font := Ui.book() as FontFile
	var all := ""
	for id in ids:
		all += Story.entry(id)["text"]
	var missing := ""
	for ch in all + D["ask"] + D["wrong"] + "".join(D["right"]):
		if not font.has_char(ch.unicode_at(0)) and not missing.contains(ch):
			missing += ch
	T.check("story: the font of the sentences has every letter of them", missing == "", missing)

## The rules of the run and its random numbers do not know the story.
func test_off() -> void:
	var a := Sim.new(0, 7)
	var b := _sim(0, [], false)
	a.test_no_death = true
	_steps(a, 900)
	_steps(b, 900)
	T.check("story: a run plays the same with and without it", a.state_hash() == b.state_hash() and a.story.found.is_empty() and not a.story.on)

func test_final() -> void:
	var s := _sim(2)
	var spoke := s.story.final_words(s)
	var L := s.story.line
	T.check("story: the final boss of level 3 says its sentence when it falls for the first time", spoke and L["id"] == "f3" and s.story.found == ["f3"], str(L))
	T.check("story: the second time it is silent", not s.story.final_words(s))
	var plain := Sim.new(2, 7)
	T.check("story: without the story no boss speaks", not plain.story.final_words(plain) and plain.story.line.is_empty())
	# in the course of the level: its words stand in place of the message, and leave before the level is done
	var c := _sim(2)
	c.bosses.on = true
	c.course.prepare(c)
	c.course.slot = 5
	c.course.hid = -1
	c.course.phase = "fight"
	c.bosses.next_slot = 6
	c.bosses.final_down = true
	c.step({})
	var quiet_hud: bool = c.course.hud(c).is_empty()
	var said: bool = c.story.line.get("id", "") == "f3"
	_steps(c, 150)
	var up: bool = c.story.line.get("a", 0.0) > 0.99
	_steps(c, 60 * 7)
	T.check("story: after the final boss its words stand instead of the message and are gone before the end screen", quiet_hud and said and up and c.story.line.is_empty() and not c.over,
		"%s %s %s %s %s" % [quiet_hud, said, up, str(c.story.line), c.over])

func test_places() -> void:
	var s := _sim(0)
	T.check("story: the places of the very first run speak", s.story.speaks)
	s.story.place(s, "shrine")
	var none := s.story.line.is_empty() and s.story.speaks
	s.story.place(s, "ruin")
	var first: String = s.story.line.get("id", "")
	s.story.line = {}
	s.story.place(s, "altar")
	T.check("story: the first explored place says a sentence of its level and kind, a second one in the same run nothing",
		none and first == "p1_ruin_1" and s.story.line.is_empty() and s.story.found == ["p1_ruin_1"], "%s %s" % [first, str(s.story.found)])
	var t := _sim(0, ["p1_ruin_1"])
	t.story.place(t, "ruin")
	T.check("story: a later run goes on with the next sentence of that kind", t.story.line.get("id", "") == "p1_ruin_2")
	var u := _sim(0, ["p1_spring_1"])
	u.story.place(u, "spring")
	T.check("story: a place whose sentences are all found stays silent and leaves the word to the next", u.story.line.is_empty() and u.story.speaks)
	# through the places of a run
	var v := _sim(0)
	v.places.on = true
	v.places._explored(v, {"kind": "camp", "x": 100.0, "y": 100.0})
	T.check("story: exploring a camp brings it", v.story.line.get("id", "") == "p1_camp_1")

func test_rhythm() -> void:
	var story := Story.new()
	var s := Sim.new(0, 1)
	var speaking := 0
	var silent_twice := false
	var was := true
	for i in 400:
		story.found.clear()
		story.begin(s, i + 1)
		var now := story.speaks
		silent_twice = silent_twice or (not now and not was)
		was = now
		if now:
			speaking += 1
			s.story = story
			story.place(s, "altar")
	T.check("story: about two of three runs have a sentence to give, never two silent ones in a row", speaking > 230 and speaking < 305 and not silent_twice, str(speaking))

func test_boss_hides() -> void:
	var s := _sim(0)
	s.story.say("p1_altar_1")
	_steps(s, 90)
	var up: bool = s.story.line["a"] > 0.99
	s.bosses.start_test(s, "sentinel", 1)
	_steps(s, 60)
	var hidden: bool = not s.story.line.is_empty() and s.story.line["a"] <= 0.0
	s.bosses.remove_all(s)
	_steps(s, 60 * 3)
	var back: bool = s.story.line.get("a", 0.0) > 0.99
	_steps(s, 60 * 3)
	s.bosses.start_test(s, "sentinel", 1)
	_steps(s, 60)
	T.check("story: a boss takes the sentence away; cut short it comes back after the fight, else it is done", up and hidden and back and s.story.line.is_empty(),
		"%s %s %s %s" % [up, hidden, back, str(s.story.line)])
	var p := _sim(0)
	p.story.say("p1_altar_1")
	_steps(p, 30)
	var t0: float = p.story.line["t"]
	p.life_lost = true
	_steps(p, 120)
	T.check("story: its clock stands while a window holds the run", p.story.line["t"] == t0)

func test_whisper() -> void:
	var some := 0
	var s0 := Sim.new(0, 1)
	for i in 300:
		var st := Story.new()
		st.begin(s0, i + 1)
		if st.whisper_at >= 0.0:
			some += 1
	T.check("story: about every third run holds a whisper", some > 75 and some < 125, str(some))
	var s := _sim(0)
	s.story.whisper_at = 0.0
	s.step({})
	s.horde.look(s.hero.x, s.hero.y)
	var i := s.horde.spawn_kind(s, s.hero.x + 200.0, s.hero.y, Horde.K_WARRIOR)
	var hid := s.horde.ids[i]
	_steps(s, 2)
	var W := s.story.whisper.duplicate()
	T.check("story: a skeleton near her whispers, and the chronicle has it", W.get("text", "") != "" and s.story.whisper_at < 0.0 and s.story.found.size() == 1, str(W))
	i = s.horde.index_of(W.get("hid", hid))
	if i >= 0:
		s.horde.drop(i)
	_steps(s, 60)
	var stays: bool = not s.story.whisper.is_empty() and s.story.whisper_alpha() > 0.9
	_steps(s, 200)
	T.check("story: the word stays where the skeleton fell and fades", stays and s.story.whisper.is_empty())
	var t := _sim(1)
	t.story.whisper_at = 0.0
	t.horde.spawn_kind(t, t.hero.x + 200.0, t.hero.y, Horde.K_WARRIOR)
	_steps(t, 5)
	T.check("story: the Laubpaviane of the temple do not whisper", t.story.whisper.is_empty() and t.story.whisper_at < 0.0)
	var c := _sim(2)
	c.story.whisper_at = 0.0
	c.horde.spawn_kind(c, c.hero.x + 200.0, c.hero.y, Horde.K_WARRIOR)
	_steps(c, 5)
	var beast: bool = c.story.whisper.is_empty()
	c.horde.spawn_kind(c, c.hero.x - 200.0, c.hero.y, Horde.K_SCOUT)
	_steps(c, 5)
	T.check("story: in the Versunkener Tempel only its skeletons do", beast and not c.story.whisper.is_empty())

## The name of a boss as it comes, and the text of its banner.
func _called(level: int, key: String, done: int, story: bool = true) -> Array:
	var s := _sim(level)
	s.story.on = story
	s.account.cleared = done
	var b := s.bosses.spawn(s, load(Bosses.DEFS[key]).new(), 1, Vector2(s.hero.x + 300.0, s.hero.y))
	return [b["name"], s.bosses.banner.back()["text"]]

func test_names() -> void:
	T.check("story: the king has a name until level 8 is done, then nowhere; in level 8 never",
		_called(0, "behemoth", 7) == ["SUMPFBEHEMOTH", "SUMPFBEHEMOTH"] and _called(0, "behemoth", 8) == ["", ""] and _called(7, "behemoth", 7) == ["", ""])
	T.check("story: the twins are Ise und Brande in level 9 and, once level 8 is done, everywhere",
		_called(0, "twins", 7)[0] == "DIE ZWILLINGSHEXEN" and _called(1, "twins", 8)[0] == "Ise und Brande" and _called(8, "twins", 8)[0] == "Ise und Brande")
	T.check("story: outside a real game (boss test, test room) the names stay", _called(7, "behemoth", 9, false)[0] == "SUMPFBEHEMOTH")
	var names: Array = TestMenu.bosses().map(func(e): return e[1])
	T.check("story: the names of the story in the list of the boss test", names.has("Die Amme") and names.has("Der Chor") and names.has("Aschenflügel")
		and names.has("Die erste Tür") and names.has("Die dritte Tür"), str(names))

## The last level is won: the finale runs until the question stands. Returns the run and the kinds of its events.
func _won(level: int = 8) -> Array:
	var s := _sim(level)
	s.places.on = false
	for k in 6:
		s.horde.spawn_kind(s, s.hero.x + 40.0 * k - 100.0, s.hero.y + 60.0, Horde.K_WARRIOR)
	s.course.prepare(s)
	s.bosses.on = true
	s.course.slot = 5
	s.course.phase = "won"
	s.course.portal = Vector2(s.hero.x, s.hero.y)      # she stands in the open portal of the last boss
	s.course.portal_t = 5.0
	s.bosses.next_slot = 6
	s.bosses.final_down = true
	s.time = 1810.0
	s.take_events()
	for k in 16:
		s.step({})
	return [s, []]

func _run_end(s: Sim, seconds: float, inp: Dictionary = {}) -> Array:
	var kinds: Array = []
	for k in int(seconds * 60.0):
		s.step(inp)
		for e in s.take_events():
			kinds.append(e["t"])
	return kinds

func test_end() -> void:
	T.check("story: only the last level ends with the question", not (_won(7)[0] as Sim).story.telling() and (_won(8)[0] as Sim).story.telling())
	var s: Sim = _won()[0]
	var hp := s.hero.hp
	var ev := _run_end(s, 6.5, {"mx": 1.0})
	var H := s.horde
	var near := 1.0e9
	var idle := true
	for i in H.count:
		near = minf(near, U.pdist(H.x[i], H.y[i], s.hero.x, s.hero.y))
	var quiet := not ev.has("tale_knock")
	ev = _run_end(s, 3.0)
	T.check("story: the mist and the horde come, it knocks once, then he asks; nothing hurts and she stands",
		quiet and ev.count("tale_knock") == 1 and s.story.finale.phase == "ask" and s.hero.hp == hp and not s.over and s.time < 1811.0, "%s %s" % [s.story.finale.phase, str(s.hero.hp)])
	_run_end(s, 6.0)
	for i in H.count:
		idle = idle and H.action[i] == Horde.A_IDLE
	T.check("story: the horde waits in queues round her, nobody closer than arm's length", H.count > 30 and near > 50.0 and idle, "%d %.0f" % [H.count, near])
	ev = _run_end(s, 1.0, {"answer": "ISOLDE"})
	var said: String = s.story.finale.lines[0]["text"]
	ev += _run_end(s, 6.0)
	T.check("story: a wrong name: he asks on, no bell, and the level ends as always", said == Story.data()["wrong"] and s.over and s.won and s.done_title == s.course.text("title")
		and s.story.name == "" and not ev.has("tale_bell") and ev.count("run_won") == 1, s.done_title)
	var q: Sim = _won()[0]
	_run_end(q, 9.5)
	ev = _run_end(q, 17.0, {"answer": "ISEBRANDE"})
	var lines: Array = q.story.finale.lines.map(func(l): return l["text"])
	T.check("story: the name: one stroke of the bell, the horde lies down, two sentences, and the save game carries the name",
		ev.count("tale_bell") == 1 and ev.count("lie_down") > 30 and q.horde.count == 0 and lines == Story.data()["right"] and q.over and q.done_title == "ISEBRANDE"
		and q.story.name == "Isebrande" and Saves.title(q.story.name, 1) == "Isebrande", "%s %s" % [str(lines), q.done_title])
	var w := _sim(8)
	w.story.name = "Isebrande"
	T.check("story: whoever has the name is not asked again", not w.story.ask(w))
	var r := _sim(8)
	r.bosses.on = true
	r.bosses.final_down = true
	r.bosses.next_slot = Bosses.SLOTS.size()
	r.time = 1810.0
	_steps(r, 4)
	T.check("course: a run left after the fall of its final boss goes on beside its portal", r.course.phase == "won" and r.course.slot == 5, r.course.phase)

func _typed(c: String) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.unicode = c.unicode_at(0)
	ev.pressed = true
	return ev

func test_question() -> void:
	var s: Sim = _won()[0]
	var scr := Screens.new()
	scr.setup(s, Sfx.new())
	scr._process(0.016)
	var shut := not scr.open_pause() and scr.open() and scr.mode == "tale"
	var Q := scr.tale
	Q.input(_typed("x"))
	var early := Q.typed == ""
	_run_end(s, 9.5)
	for c in ["i", "S", "1", "e", "q"]:
		Q.input(_typed(c))
	Q.input(_key(KEY_BACKSPACE))
	T.check("story: no pause during the end; letters are typed in any case, the back key takes one away", shut and early and Q.typed == "ISE", Q.typed)
	Q.input(_key(KEY_DOWN))                 # the board comes out at A,
	Q.input(_key(KEY_RIGHT))                # B
	Q.input(_key(KEY_ENTER))
	Q.input(_key(KEY_LEFT))
	Q.input(_key(KEY_LEFT))                 # round to the arrow back
	Q.input(_key(KEY_ENTER))
	var board := Q.typed == "ISE" and Q.answer == null
	Q.input(_key(KEY_RIGHT))
	Q.input(_key(KEY_RIGHT))
	Q.input(_key(KEY_ENTER))
	for c in ["r", "a", "n", "d", "e", "x"]:
		Q.input(_typed(c))
	Q.input(_key(KEY_ENTER))
	T.check("story: the board gives letters with the arrows, no more than nine fit, Enter answers once", board and Q.answer == "ISEBRANDE" and Q.take_answer() == "ISEBRANDE" and Q.take_answer() == null and not Q.asking(),
		"%s %s" % [Q.typed, str(board)])
	var a := scr.audio
	scr.free()
	a.free()

func test_life() -> void:
	var s := _sim(0)
	s.test_no_death = false
	var lines: Array = []
	for i in 200:
		s.lives = 3
		s.hero_fell()
		if s.story.life_text != "":
			lines.append(s.story.life_text)
	var once := {}
	for l in lines:
		once[l] = true
	T.check("story: a lost life now and then has a line, each of the three once per save game", lines.size() == 3 and once.size() == 3 and s.story.found == ["l1", "l2", "l3"], str(lines))

func test_items() -> void:
	var s := _sim(0)
	var ring := {"slot": "ring", "rarity": 1, "ilvl": 14, "name": "Silberring der Weisheit", "stats": {"cdr_pct": 0.05}, "order": ["cdr_pct"]}
	var plain := {"slot": "ring", "rarity": 0, "ilvl": 1, "name": "Kupferring", "stats": {}, "order": []}
	s.gear.receive(s, plain)
	var none := s.story.found.is_empty()
	s.gear.receive(s, ring)
	T.check("story: an item with a line brings it into the chronicle, without a word in the picture", none and s.story.found == ["i_silberring"] and s.story.line.is_empty())
	var L := Gear.tooltip(ring)
	T.check("story: its hint ends with the line, a silent item has none", L[-1][0] == Story.entry("i_silberring")["text"] and L[-1].size() == 4 and Gear.tooltip(plain)[-1][0] == "Keine Werte")
	var t := Sim.new(0, 1)
	t.gear.bag = [ring]
	t.story.begin(t, 1)
	T.check("story: what she carries from before counts as well", t.story.found == ["i_silberring"])

func test_saved() -> void:
	Saves.select(2)
	var a := _sim(0)
	a.story.say("p1_altar_1")
	a.story.place(a, "ruin")
	a.story.name = "Isebrande"
	Saves.write(Saves.STORY, a.story.snapshot())
	var b := Story.new()
	b.load_from(Saves.read(Saves.STORY))
	T.check("story: a save game keeps what was found, what is new and the rhythm", b.found == ["p1_altar_1", "p1_ruin_1"] and b.fresh.size() == 2 and not b.quiet and not b.changed)
	T.check("story: from the end of the story on it carries her name, before that its number",
		Saves.title(String(Saves.peek(2)["name"]), 2) == "Isebrande" and Saves.title(String(Saves.peek(3)["name"]), 3) == "Spielstand 3")
	b.load_from({"found": ["p1_altar_1", "gone", 5, "p1_altar_1"], "fresh": "x"})
	T.check("story: ids the file no longer has, doubles and broken entries are left out", b.found == ["p1_altar_1"] and b.fresh.is_empty())
	Saves.delete(2)
	T.check("story: a deleted save game takes it along", Saves.read(Saves.STORY, 2).is_empty())
	# a run that is left and goes on
	var s := _sim(0)
	s.story.speaks = false
	s.story.whisper_at = 321.0
	var R: Dictionary = JSON.parse_string(JSON.stringify(RunSave.capture(s)))
	var t := Sim.new(0, 7)
	t.story.begin(t, 99, R["story"])
	T.check("story: a kept run goes on with what was drawn for it: no second sentence, the same whisper", not t.story.speaks and is_equal_approx(t.story.whisper_at, 321.0))

func test_chronicle() -> void:
	T.check("story: an empty chronicle has no rows and does not say what is missing", Chronicle.rows([]).is_empty() and Chronicle.finals([]).is_empty())
	var found := ["f2", "p3_ruin_1", "f1", "w2", "i_mondklinge", "p1_camp_1", "l1"]
	var R := Chronicle.rows(found)
	var ids: Array = R.map(func(e): return e["id"] if e["kind"] == "line" else e["kind"])
	T.check("story: the chronicle orders by level, then items, then the rest, and holds only what was found",
		ids == ["head", "p1_camp_1", "head", "p3_ruin_1", "rule", "i_mondklinge", "rule", "w2", "l1"], str(ids))
	T.check("story: the words of the final bosses stand in the order of the levels", Chronicle.finals(found).map(func(e): return e["id"]) == ["f1", "f2"])

func _key(k: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.pressed = true
	return e

func test_pages() -> void:
	var s := _sim(0)
	s.story.say("p1_altar_1")
	var scr := Screens.new()
	scr.setup(s, Sfx.new())
	scr.open_pause(PauseMenu.CHRONICLE)
	scr._process(0.016)
	var P := scr.pause
	P._process(0.016)
	var shown: bool = P.visible and P.own_tab() and P.tabs()[PauseMenu.CHRONICLE] == "Chronik" and not s.story.fresh.is_empty()
	P.chronicle._most = 500.0
	P.input(_key(KEY_DOWN))
	var scrolled := P.chronicle.scroll > 0.0
	P.input(_key(KEY_E))
	P._process(0.016)
	T.check("story: the pause has the page Chronik; it scrolls, and leaving it takes the marks of the new ones away", shown and scrolled and P.tab == PauseMenu.OPTIONS and s.story.fresh.is_empty(),
		"%s %s %d %s" % [shown, scrolled, P.tab, str(s.story.fresh)])
	var a := scr.audio
	scr.free()
	a.free()
	Saves.select(1)
	Saves.write(Saves.STORY, {"found": ["f1"], "fresh": ["f1"], "quiet": false})
	var booted := TitleMenu.booted
	var chosen := TitleMenu.chosen
	TitleMenu.booted = true
	TitleMenu.chosen = true
	var m := TitleMenu.new()
	var sfx := Sfx.new()
	m.setup(sfx)
	m._go_main(TitleMenu.CHRONICLE)
	m.press()
	var open: bool = m.mode == "chronicle" and m.story.found == ["f1"]
	m._key(KEY_ESCAPE)
	T.check("story: the title has the entry Chronik; Esc leads back to it and the save game knows it was read",
		open and m.mode == "main" and m.main_list[m.sel] == TitleMenu.CHRONICLE and (Saves.read(Saves.STORY)["fresh"] as Array).is_empty())
	m.free()
	sfx.free()
	TitleMenu.booted = booted
	TitleMenu.chosen = chosen
	Saves.delete(1)
