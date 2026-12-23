extends RefCounted
## Tests of the Review-Center (K81 package 6, Teil 6; review_center.gml): the registry of the project, the verdicts
## (states and tabs, the latest wins, test verdicts apart, JSON with .bak and the log, a damaged file kept aside, the
## comment as typed and at most 600 characters), the start of a scenario (boss, scene, showroom, the classes and bosses
## of the template, what Godot leaves out), its rest in the game (abilities, equipment, life, a pack of enemies, the
## positions and the refill), the tab Review of the pause with its dialog and the screen of the title.
## Every verdict here goes into a folder of the tests and is a test verdict: never into %LOCALAPPDATA%\FirstGame.

var T
var _dir := ""

func run_all(runner) -> void:
	T = runner
	_dir = OS.get_user_data_dir().replace("\\", "/") + "/review_tests"
	Review.dir = _dir
	Review.test = true
	_clean()
	test_registry()
	test_verdicts()
	test_files()
	test_launch()
	test_game()
	test_pause()
	test_title()
	_clean()
	Review.dir = ""
	Review.test = false
	Review.current = {}
	Review.load_local()

func _clean() -> void:
	DirAccess.make_dir_recursive_absolute(_dir)
	for f in DirAccess.get_files_at(_dir):
		DirAccess.remove_absolute(_dir + "/" + f)
	Review.load_local()

func _entry(id: String, status: String = "pending", scenario: Dictionary = {"type": "scene"}) -> Dictionary:
	return {"id": id, "title": "Test " + id, "category": "Test", "content": "Inhalt", "goal": "Ziel", "task": "Auftrag",
		"revision": 2, "status": status, "created": "2026-12-22", "scenario": scenario}

func _key(k: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.pressed = true
	return e

func test_registry() -> void:
	var E := Review.entries()
	var ok := not E.is_empty()
	for e in E:
		ok = ok and String(e.get("id", "")) != "" and e.get("scenario") is Dictionary and not e.has("approvals") and not e.has("revisions")
	var one: Dictionary = E[0] if not E.is_empty() else {}
	T.check("review: the registry of the project comes as data (review.py build), without history; find and available", ok
		and Review.find(String(one.get("id", "x"))) == one and Review.find("no.such.entry").is_empty() and Review.available(), str(E.size()))
	var archive := 0
	var heads := true
	for e in E:
		if Review.matches(3, Review.state(e)):
			archive += 1
	var R := Review.rows(3)
	var last_cat := ""
	for r in R:
		if r["header"]:
			last_cat = r["text"]
		else:
			heads = heads and r["entry"]["category"] == last_cat
	T.check("review: the archive holds the processed, superseded and withdrawn entries, each under its category", archive == Review.count(3) and heads
		and R.size() >= archive + 1, "%d %d" % [archive, R.size()])

func test_verdicts() -> void:
	_clean()
	var e := _entry("t.state")
	var open: bool = Review.state(e) == "open" and Review.matches(0, "open")
	Review.save(e, "good", "keep", "  genau so  ")
	var good: bool = Review.state(e) == "local" and Review.matches(1, "local") and Review.verdict("t.state", 2)["comment"] == "genau so"
	Review.save(e, "bad", "remove", "doch nicht")
	var v := Review.verdict("t.state", 2)
	var bad: bool = Review.state(e) == "local_bad" and Review.matches(2, "local_bad") and v["decision"] == "remove" and v["verdict"] == "bad"
	var other_rev := Review.verdict("t.state", 1).is_empty()
	T.check("review: open, then Gut in the game (local), then Nicht gut (the latest wins); a verdict holds only for its revision",
		open and good and bad and other_rev, "%s %s %s %s" % [open, good, bad, other_rev])
	var w := _entry("t.state", "withdrawn")
	var p := _entry("t.state", "processed")
	var s := _entry("t.state", "superseded")
	T.check("review: a verdict on a withdrawn entry counts (archive), processed and superseded stay what they are",
		Review.state(w) == "local_bad" and Review.state(p) == "processed" and Review.state(s) == "superseded")
	Review.test = false
	var user_only: bool = Review.verdict("t.state", 2).is_empty() and Review.state(e) == "open"
	Review.test = true
	T.check("review: test verdicts never count as the user's (and the other way round)", user_only)

func test_files() -> void:
	_clean()
	var e := _entry("t.files")
	var long := "x".repeat(700)
	var ok1 := Review.save(e, "good", "keep", "Schön, nur schneller")
	var ok2 := Review.save(e, "bad", "change", long)
	var j = JSON.parse_string(FileAccess.get_file_as_string(_dir + "/review_approvals.json"))
	var list: Array = j["approvals"] if j is Dictionary else []
	var log_lines := FileAccess.get_file_as_string(_dir + "/review_approvals.log").strip_edges().split("\n")
	var rec: Dictionary = list[0] if list.size() > 0 else {}
	var fields: bool = rec.get("engine") == "godot" and rec.get("test") == true and int(rec.get("revision", 0)) == 2 and rec.get("comment") == "Schön, nur schneller" \
		and rec.has("uid") and rec.has("at") and rec.has("approved_at") and String(rec.get("uid", "")).begins_with("t.files@2@")
	T.check("review: a verdict goes into review_approvals.json (the old one as .bak) and one line of the log; the comment as typed, umlauts kept",
		ok1 and ok2 and list.size() == 2 and log_lines.size() == 2 and FileAccess.file_exists(_dir + "/review_approvals.bak") and fields, "%d %d %s" % [list.size(), log_lines.size(), rec])
	T.check("review: a comment holds at most 600 characters", String(Review.verdict("t.files", 2)["comment"]).length() == Review.COMMENT_MAX)
	var f := FileAccess.open(_dir + "/review_approvals.json", FileAccess.WRITE)
	f.store_string("{kaputt")
	f.close()
	var ok3 := Review.save(e, "good", "keep", "nach dem Schaden")
	var damaged := false
	for n in DirAccess.get_files_at(_dir):
		damaged = damaged or n.begins_with("review_approvals_damaged_")
	var j2 = JSON.parse_string(FileAccess.get_file_as_string(_dir + "/review_approvals.json"))
	T.check("review: a damaged file is kept aside, never dropped; the log still holds every verdict", ok3 and damaged and j2 is Dictionary
		and (j2["approvals"] as Array).size() == 1 and Review.local().size() == 3 and Review.verdict("t.files", 2)["comment"] == "nach dem Schaden",
		"%s %s %s %d" % [ok3, damaged, j2, Review.local().size()])

func test_launch() -> void:
	var twins := TestMenu.boss_entry("twins")
	var b := _entry("t.boss", "pending", {"type": "boss", "boss": "twins", "minute": 15, "class": "Mage", "ability": 2, "seed": 4242, "build": "balanced", "boss_hp": 0.7})
	var L := Review.launch(b)
	var o: Dictionary = L.get("opts", {})
	T.check("review: a boss scenario starts as the boss test (class, temple, boss, stage of its minute, its ability, boss life, seed, review)",
		L.get("class") == "mage" and L.get("level") == Campaign.DEFAULT and o.get("boss") == "twins" and o.get("stage") == "3"
		and o.get("ability") == String(twins[4][1][0]) and float(o.get("boss_hp", "0")) == 0.7 and o.get("seed") == "4242"
		and o.get("review") == "t.boss" and o.has("test"), str(L))
	var d := Review.launch(_entry("t.d", "pending", {"type": "boss", "boss": "storm_warden", "minute": 5, "class": "Sword", "ability": -1, "build": "empty"}))
	var dok: bool = d["opts"]["boss"] == "dragon" and d["opts"]["stage"] == "1" and not d["opts"].has("ability") and d["opts"].has("bare") and d["class"] == "samurai"
	var mini := Review.launch(_entry("t.m", "pending", {"type": "boss", "boss": "mini_warden", "unlock": 6}))
	var gone := _entry("t.x", "pending", {"type": "boss", "boss": "nobody"})
	T.check("review: the bosses of the template under their names here (storm_warden the dragon, mini_ the minibosses), the stage of unlock; an unknown boss does not start",
		dok and mini["opts"]["boss"] == "warden" and mini["opts"]["stage"] == "2" and Review.launch(gone).is_empty() and Review.blocked(gone) != "", str(d))
	var sc := Review.launch(_entry("t.s", "pending", {"type": "scene", "class": "Mage", "minute": 10, "arena": 1, "build": "empty", "invulnerable": true, "level": 7}))
	var so: Dictionary = sc["opts"]
	var sok: bool = sc["level"] == 1 and so.has("scene") and so.get("time") == "600" and not so.has("preset") and so.has("protect") and so.get("level") == "7" and not so.has("noenemies")
	var sh := Review.launch(_entry("t.h", "pending", {"type": "showroom", "class": "Ranger", "minute": 5, "talents": [], "godot": {"nofx": 1}}))
	var hok: bool = sh["opts"].has("noenemies") and sh["opts"].get("preset") == "5" and sh["class"] == "samurai" and sh["opts"].get("nofx") == "1"
	var miss := Review.missing(_entry("t.h", "pending", {"type": "showroom", "class": "Ranger", "talents": [], "sequence": 1}))
	T.check("review: scenes and showrooms start as the free scene (level, minute, build, no horde, protection); the Waldlaeufer plays as the Samurai; godot options go on top; what Godot leaves out is named",
		sok and hok and miss.size() == 3, "%s %s %s" % [so, sh, miss])

func test_game() -> void:
	var s: Sim = T.quiet(1)
	var id: int = TestMenu.scene_spells()[0]
	var hn: int = s.horde.count
	var e := _entry("t.game", "pending", {"type": "scene", "spells": [{"id": id, "level": 5}], "spells_replace": true, "gear": 2,
		"backpack": [{"slot": "head", "rarity": 3}, {"slot": "chest", "rarity": 0}], "hp": 0.5, "enemy_pack": {"count": 6, "radius": 200}, "talents": []})
	Review.setup_game(s, e)
	var worn := true
	for slot in Gear.SLOTS:
		worn = worn and s.gear.worn[slot] != null and int(s.gear.worn[slot]["rarity"]) == 2
	var f: Form = s.abilities.find(id)
	var said := false
	for ev in s.events:
		said = said or (String(ev.get("t", "")) == "test_start" and String(ev.get("text", "")).contains("Review: Test t.game") and String(ev.get("text", "")).contains("Talente"))
	T.check("review: the rest of a scenario with the real systems: only its ability at its rank, a set of equipment, the backpack, half her life, six enemies round her, a line with what Godot leaves out",
		f != null and f.rank == 5 and s.abilities.active.size() + s.abilities.passive.size() == 1 and worn and s.gear.bag.size() == 2
		and T.near(s.hero.hp, s.hero.max_hp * 0.5) and s.horde.count == hn + 6 and Review.current == e and said, "%s %d %d %s" % [f, s.gear.bag.size(), s.horde.count - hn, said])
	var px: float = s.hero.x
	s.hero.x += 300.0
	Review.reset_positions(s)
	s.hero.hp = 1.0
	s.hero.dodge_cooldown = 2.0
	f.cooldown = 99.0
	Review.restore(s)
	T.check("review: Positionen zuruecksetzen puts her back, Leben und Abklingzeiten auffuellen fills life, roll and abilities",
		T.near(s.hero.x, px) and s.hero.hp == s.hero.max_hp and s.hero.dodge_cooldown == 0.0 and f.cooldown == 0.0)
	var b: Sim = T.quiet(1)
	b.bosses.start_test(b, "dragon", 3)
	Review.mark_start(b)
	var B: Dictionary = b.bosses.list[0]
	var bx: float = B["x"]
	B["x"] = bx + 250.0
	Review.reset_positions(b)
	var hi: int = b.horde.index_of(B["hid"])
	T.check("review: the boss of a scenario goes back to where it stood as well", T.near(B["x"], bx) and T.near(b.horde.x[hi], bx))
	Review.current = {}

func test_pause() -> void:
	_clean()
	var s := Sim.new(Campaign.DEFAULT, 1)
	var scr := Screens.new()
	scr.setup(s, Sfx.new())
	scr.audio.muted = true
	var plain: bool = scr.pause.tabs().size() == 6
	var e := _entry("t.pause", "pending", {"type": "boss", "boss": "twins", "ability": 3})
	scr.set_review(e)
	var more: bool = scr.pause.tabs().size() == 7 and scr.pause.tab == PauseMenu.REVIEW and scr.pause.tabs()[PauseMenu.REVIEW] == "Review"
	var ids: Array = []
	for r in scr.pause.review_rows():
		ids.append(r[1])
	var rows_ok: bool = ids == ["review_good", "review_bad", "restart", "review_attack", "review_reset", "review_restore", "review_back"]
	var inside := true
	for i in ids.size():
		inside = inside and PauseMenu.AREA.encloses(scr.pause.review_rect(i))
	T.check("pause: a scenario of the Review-Center adds the tab Review and opens there; the verdicts, restart, attack again (a boss with an ability), positions, refill, back",
		plain and more and rows_ok and inside, "%s %s" % [ids, inside])
	var acts: Array = []
	scr.review_act.connect(func(a): acts.append(a))
	scr._press("review_restore")
	scr._press("review_back")
	T.check("pause: the helpers of the tab Review reach the game", acts == ["restore", "back"], str(acts))
	scr.open_pause()
	var P := scr.pause
	P.open_verdict("bad")
	var opened: bool = P.typing() and P.fb["decision"] == "change" and P.box.visible
	P.input(_key(KEY_TAB))
	var toggled: bool = P.fb["decision"] == "remove"
	var letter: bool = not P.input(_key(KEY_A))        # letters go on to the text box
	P.box.text = "Die Wand ist zu frueh weg"
	P.input(_key(KEY_ENTER))
	var v := Review.verdict("t.pause", 2)
	var saved: bool = not P.typing() and v.get("decision") == "remove" and v.get("comment") == "Die Wand ist zu frueh weg" and P.saved_note.begins_with("TEST: Nicht gut (komplett weg)")
	P.open_verdict("good")
	var cleared: bool = P.box.text == ""                  # another verdict starts empty
	P.box.text = "nicht speichern"
	P.input(_key(KEY_ESCAPE))
	var label: String = P.review_rows()[1][0]
	T.check("pause: Nicht gut opens the dialog (anders umsetzen first, Tab switches, letters to the text box), Enter saves with the comment, Esc closes without saving",
		opened and toggled and letter and saved and cleared and not P.typing() and Review.verdict("t.pause", 2).get("verdict") == "bad" and label.contains("gespeichert"),
		"%s %s %s %s %s %s" % [opened, toggled, letter, saved, cleared, label])
	P.open_verdict("bad")
	T.check("pause: a verdict given before comes back with its decision and comment", P.fb["decision"] == "remove" and P.box.text == "Die Wand ist zu frueh weg")
	P.close_verdict()
	var a := scr.audio
	scr.free()
	a.free()

func test_title() -> void:
	var m := TitleMenu.new()
	m.audio = Sfx.new()
	m.audio.muted = true
	m._go("main", 0)
	var at := m.main_list.find(TitleMenu.REVIEW)
	var place: bool = at >= 0 and m.main_list[at + 1] == TitleMenu.TEST and m._main_sub(TitleMenu.REVIEW).contains("offen")
	m._activate(at)
	var opened: bool = m.mode == "review" and m.center != null and m.center.visible
	Review.ui = {"filter": 0, "sel": 0, "scroll": 0}
	m.center.input(_key(KEY_TAB))
	m.center.input(_key(KEY_TAB))
	m.center.input(_key(KEY_TAB))
	var arch: bool = int(Review.ui["filter"]) == 3 and not m.center.marked().is_empty()
	var first: Dictionary = m.center.marked()
	m.center.input(_key(KEY_DOWN))
	var moved: bool = m.center.marked() != first and not m.center.marked().is_empty()
	var got := {}
	m.start_test.connect(func(d): got.merge(d))
	var want := m.center.marked()
	m.center.input(_key(KEY_ENTER))
	var started: bool = got.get("opts", {}).get("review", "") == String(want["id"]) or Review.blocked(want) != ""
	m.center.input(_key(KEY_ESCAPE))
	T.check("review: the Review-Center stands before Testmodus in the title; Tab goes through its tabs, the arrows mark, Enter starts the scenario, Esc goes back",
		place and opened and arch and moved and started and m.mode == "main" and m.main_list[m.sel] == TitleMenu.REVIEW and not m.center.visible,
		"%s %s %s %s %s" % [place, opened, arch, moved, started])
	var rr := true
	for k in m.center.vis():
		rr = rr and Rect2(0, 0, 1920, 1080).encloses(m.center.row_rect(k + int(Review.ui["scroll"]))) and not m.center.row_rect(k + int(Review.ui["scroll"])).intersects(ReviewCenter.CARD)
	T.check("review: the rows of its list stay on the screen and beside the card", rr and ReviewCenter.CARD.encloses(m.center.start_rect()))
	Review.ui = {"filter": 0, "sel": 0, "scroll": 0}
	m.tabs.free()
	m.free()
