extends RefCounted
## Tests of the hits of her weapon (Blows, user 26.12.2026 "Jeder Hieb mit Runen"): no ability leaves without a hit, the
## order of hits and abilities, the time each hit takes, every third one, the air hit, the rows after the main bosses,
## the saved run, the preview of the talent window. For both classes. What the runes make of a throw: rune_tests. Called
## from run_tests.gd.

var T                              # the runner (run_tests.gd)
const CLASSES := ["samurai", "mage"]

func run_all(runner) -> void:
	T = runner
	test_only_hits()
	test_order()
	test_third()
	test_time()
	test_air()
	test_same()
	test_switch()
	test_clock()
	test_kept()
	test_preview()

## A quiet run with all nine hits, dummies that never die at these points round her, these abilities.
func _run(at: Array, ids: Array, rank: int = 1, klass: String = "samurai") -> Sim:
	var s: Sim = T.quiet()
	s.set_class(klass)
	s.test_invulnerable = true
	s.horde.look(s.hero.x, s.hero.y)
	for p: Vector2 in at:
		var i: int = T.dummy(s, p.x, p.y, 1.0e6)
		s.horde.dmg[i] = 0.0
	for id in ids:
		s.abilities.give(s, id, rank)
	s.abilities.enabled = true
	s.blows.got = Blows.COUNT
	s.runes.opened = Runes.SPELLS      # no window of a new place in between
	s.take_events()
	return s

## Steps n times; every strike as {at, row, hit, third, k, casts (ability id -> casts in that strike)}.
func _log(s: Sim, n: int) -> Array:
	var out: Array = []
	var home := []
	for i in s.horde.count:
		home.append(Vector2(s.horde.x[i], s.horde.y[i]))
	var casts := {}
	for f in s.abilities.active:
		casts[f.id] = f.casts
	for k in n:
		for i in home.size():
			s.horde.x[i] = home[i].x
			s.horde.y[i] = home[i].y
			s.horde.hp[i] = 1.0e6
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "heavy_start" or ev["t"] == "ar_cast":
				var now: Dictionary = s.blows.now
				out.append({"at": k, "row": now["row"], "hit": now["hit"], "third": now["third"], "k": now["k"], "casts": {}})
		for f in s.abilities.active:
			if f.casts > int(casts[f.id]) and not out.is_empty():
				out[-1]["casts"][f.id] = int(out[-1]["casts"].get(f.id, 0)) + f.casts - int(casts[f.id])
			casts[f.id] = f.casts
	return out

## The order of the user (25.12.2026): "die Sachen werden trotzdem die ganze Zeit ausgeloest, auch wenn es nicht vom
## Auto-Hit ist". Every cast of every active ability falls into the step of a hit.
func test_only_hits() -> void:
	for klass in CLASSES:
		for row in [[[Vector2(60, 0)], ""], [[Vector2(330, 0)], ", nobody in reach of her blade"], [[Vector2(70, 0), Vector2(-200, 60), Vector2(300, -90)], ", three enemies"]]:
			var s := _run(row[0], [101, 610, 660], 1, klass)
			var loose := []
			var n := 0
			var before := 0
			for k in 1500:
				s.step({})
				var hit := false
				for ev in s.take_events():
					hit = hit or (ev["t"] == "ab_release" and not ev.has("echo"))
				var sum := 0
				for f in s.abilities.active:
					sum += f.casts
				if sum > before:
					n += sum - before
					if not hit:
						loose.append(k)
				before = sum
			T.check("blows: %s%s: no ability ever leaves without a hit" % [klass, row[1]], loose.is_empty() and n > 10, "%d casts, loose %s" % [n, str(loose.slice(0, 5))])
		var none := _run([Vector2(2000, 0)], [101, 610, 660], 1, klass)
		T.run(none, 600)
		T.check("blows: %s: with nobody in reach nothing leaves at all" % klass, none.abilities.active.all(func(f): return f.casts == 0))
		# the passive ones go on by themselves
		var p := _run([Vector2(60, 0)], [101, 404], 1, klass)
		var own := 0
		for k in 600:
			p.step({})
			for ev in p.take_events():
				own += 1 if ev.get("id", 0) == 404 else 0
		T.check("blows: %s: a passive ability works by itself as before" % klass, own > 0, str(own))

func _all(L: Array, what: Callable) -> bool:
	return not L.is_empty() and L.all(what)

func test_order() -> void:
	for klass in CLASSES:
		var L := _log(_run([Vector2(60, 0)], [101, 610, 660, 103], 1, klass), 1500)
		var seq := L.slice(0, 10).map(func(e): return [e["row"], e["hit"], e["k"]])
		T.check("blows: %s: nine hits in three rows, then from the first again" % klass,
			seq == [[0, 0, 1], [0, 1, 2], [0, 2, 3], [1, 0, 4], [1, 1, 5], [1, 2, 6], [2, 0, 7], [2, 1, 8], [2, 2, 9], [0, 0, 1]], str(seq))
		T.check("blows: %s: every third hit is the strong one" % klass, L.slice(0, 9).map(func(e): return e["third"]) == [false, false, true, false, false, true, false, false, true])
		var got := L.slice(0, 8).map(func(e): return e["casts"])
		T.check("blows: %s: every hit throws exactly one of the four abilities, one after the other" % klass,
			got == [{101: 1}, {610: 1}, {660: 1}, {103: 1}, {101: 1}, {610: 1}, {660: 1}, {103: 1}], str(got))
	var one := _log(_run([Vector2(60, 0)], [101]), 260)
	T.check("blows: with one ability every hit throws it", _all(one.slice(0, 3), func(e): return e["casts"] == {101: 1}), str(one))
	var two := _log(_run([Vector2(60, 0)], [101, 610]), 260)
	T.check("blows: with two abilities the hits go 1-2-1", two.slice(0, 3).map(func(e): return e["casts"].keys()) == [[101], [610], [101]], str(two))
	var none := _log(_run([Vector2(60, 0)], []), 400)
	T.check("blows: without abilities she strikes on", none.size() >= 5 and _all(none, func(e): return e["casts"].is_empty()), str(none.size()))

## What talents, equipment and the Arkanistin take from the strong strike comes with every third hit.
func test_third() -> void:
	var s := _run([Vector2(60, 0)], [101])
	var n := 0
	for k in 900:
		s.step({})
		n += s.take_events().filter(func(e): return e["t"] == "third_hit").size()
	T.check("blows: every third hit is reported once and counted", n >= 4 and n == s.blows.thirds, "%d %d" % [n, s.blows.thirds])
	T.check("blows: what equipment gives the last strike counts for every third hit", T.near(s.finish_factor(false), 1.0) and T.near(s.finish_factor(true), 1.0 + s.gear.stat("fin_pct") + s.talents.stat("finish_pct")))
	s.gear.cache["fin_pct"] = 0.5
	var lost: Array = []
	for k in 900:
		var on: bool = s.heavy.on
		s.step({})
		var hits: Array = s.take_events().filter(func(e): return e["t"] == "heavy_hit")
		if on and not hits.is_empty():
			lost.append([s.blows.now.get("third", false), hits.size()])
	T.check("blows: third hits land like the others", lost.any(func(e): return e[0]) and lost.any(func(e): return not e[0]), str(lost.size()))

func test_time() -> void:
	# nothing stands still: a hit starts when the one before is over, and that takes as long as its ability weighs
	for row in [[101, Blows.LIGHT], [104, Blows.MEDIUM], [113, Blows.MEDIUM], [660, Blows.HEAVY], [690, Blows.HEAVY]]:
		var m := _log(_run([Vector2(60, 0)], [row[0]], 1, "mage"), 300)
		T.check("blows: and as long with her staff (%s)" % AbilityData.title(row[0]), absf(m[1]["at"] - m[0]["at"] - row[1]) <= 2.0, str(m[1]["at"] - m[0]["at"]))
		var s := _run([Vector2(60, 0)], [row[0]])
		var L := _log(s, 420)
		var stops := 8                    # the hit-stop of the blow comes on top
		var gaps := [L[1]["at"] - L[0]["at"], L[2]["at"] - L[1]["at"]]
		T.check("blows: a hit with %s takes %d steps" % [AbilityData.title(row[0]), int(row[1])],
			gaps.all(func(g): return g >= row[1] and g <= row[1] + stops), str(gaps))
	var fast := _run([Vector2(60, 0)], [660])
	var slow := Blows.steps_of(fast, fast.abilities.active[0])
	fast.hero.spell_cdr = 0.7
	fast.abilities.active[0].tune(fast)
	T.check("blows: what shortens cooldowns shortens the wind-up", is_equal_approx(Blows.steps_of(fast, fast.abilities.active[0]), slow * 0.7), "%.1f" % Blows.steps_of(fast, fast.abilities.active[0]))
	# blow and follow-through are always short: the time lies in the wind-up
	var P := Blows.new()
	var ok := true
	for k in 9:
		for n in [30.0, 48.0, 72.0, 108.0, 150.0]:
			P.now = {"steps": n}
			var F := P.frames(Heavy.TABLE[k])
			var sum := 0
			for x in F:
				sum += x
			var after := 0
			for i in range(int(Heavy.TABLE[k]["strokes"][0]["pose"]), 8):
				after += F[i]
			ok = ok and F.size() == 8 and sum >= n and sum <= n + 4 and after <= 22
	T.check("blows: the time of a hit lies in its wind-up, for all nine rows", ok)

func test_air() -> void:
	var s := _run([Vector2(330, 0)], [101, 610, 660])
	var L := _log(s, 700)
	T.check("blows: nobody in reach of the blade: she strikes into the air and the ability flies", L.size() >= 6 and _all(L.slice(0, L.size() - 1), func(e): return e["casts"].size() == 1), str(L.map(func(e): return e["casts"])))
	T.check("blows: the air hits go through all places", L.slice(0, 3).map(func(e): return e["casts"].keys()) == [[101], [610], [660]], str(L.slice(0, 3)))
	# the Frostnova reaches no one that far away: its turn goes to the next place
	var n := _log(_run([Vector2(330, 0)], [104, 101]), 300)
	T.check("blows: an ability that reaches nobody leaves its turn to the next one", n.size() >= 3 and _all(n, func(e): return not e["casts"].has(104)), str(n.map(func(e): return e["casts"])))
	var far := _log(_run([Vector2(900, 0)], [101, 610, 660]), 200)
	T.check("blows: nobody in reach of any ability: no hit", far.is_empty(), str(far))
	# no ability ever leaves without a hit
	var c := _run([Vector2(330, 0)], [101])
	var before := 0
	var loose := 0
	for k in 400:
		c.step({})
		var f: Form = c.abilities.active[0]
		if f.casts > before and not c.heavy.on:
			loose += 1
		before = f.casts
	T.check("blows: no ability leaves without a hit", loose == 0 and before > 3, "%d of %d" % [loose, before])

## Two runs with the same seed agree, with every row and with runes in the abilities.
func test_same() -> void:
	var h := []
	for klass in CLASSES:
		for k in 2:
			var r := _run([Vector2(60, 0), Vector2(200, 80)], [101, 672, 660], 5, klass)
			(r.abilities.active[0] as Form).runes.assign(["faecher", "echo"])
			T.run(r, 900)
			h.append(r.state_hash())
	T.check("blows: two runs with the same seed agree", h[0] == h[1] and h[2] == h[3])

## The list of the test room takes an ability off its place while a blow runs.
func test_switch() -> void:
	var s := _run([Vector2(60, 0)], [101, 610, 660])
	s.step({})
	var old: Form = s.abilities.active[0]
	s.abilities.active[0] = Abilities.make(103)
	T.run(s, 46)
	T.check("blows: an ability taken off its place while she winds up is not thrown", old.casts == 0 and s.blows.step == 1 and s.horde.forced == -1, "%d %d" % [old.casts, s.blows.step])

## A run with the schedule of the bosses at second t: the slots before it count as beaten.
func _boss_run(t: float, ids: Array = [101, 610, 660]) -> Sim:
	var s := _run([], ids)
	s.blows.got = 1
	s.bosses.on = true
	s.time = t
	s.bosses.start_at(t)
	return s

func _of_slot(s: Sim, slot: int) -> Dictionary:
	for b in s.bosses.list:
		if int(b["slot"]) == slot:
			return b
	return {}

## The boss of this slot falls: one blow, then its death plays. Returns [rows of hits while it dies, steps until it is gone].
func _fall(s: Sim, slot: int) -> Array:
	var b := _of_slot(s, slot)
	s.horde.hp[s.horde.index_of(b["hid"])] = 0.0
	var n := 0
	var while_dying := 1
	while not _of_slot(s, slot).is_empty() and n < 1200:
		while_dying = maxi(while_dying, s.blows.got)
		s.step({})
		n += 1
	return [while_dying, n]

## The rows of hits come from the main bosses (user 25.12.2026, "nach dem Boss"), not with the time.
func test_clock() -> void:
	# where no boss comes (tests, films) their minute counts, once it is over
	var s := _run([], [])
	T.check("blows: hits 1-3 from the start, 4-6 after minute 10, 7-9 after minute 20",
		[0.0, 600.0, 601.0, 1200.0, 1201.0, 1800.0].map(func(t): return Blows.count_at(t)) == [1, 1, 2, 2, 3, 3])
	s.blows.got = 1
	var seen := []
	for t in [0.0, 600.0, 600.1, 1200.0, 1200.1]:
		s.time = t
		s.blows.clock(s)
		seen.append(s.blows.got)
	T.check("blows: without bosses hits 4-6 come after minute 10, 7-9 after minute 20", seen == [1, 1, 2, 2, 3], str(seen))
	s = _run([Vector2(60, 0)], [101, 610, 660])
	s.blows.got = 1
	T.check("blows: until then she strikes 1-3 again and again", _log(s, 900).all(func(e): return e["row"] == 0))
	# the boss of minute 10 stands: three hits, however long it takes; it falls: six
	s = _boss_run(599.9)
	T.run(s, 60)
	var up := not _of_slot(s, 1).is_empty()
	s.time = 900.0
	T.run(s, 60)
	var waits: bool = up and s.blows.got == 1
	var f := _fall(s, 1)
	T.run(s, 2)
	T.check("blows: while the boss of minute 10 stands and while it dies she has hits 1-3, then 4-6 come by themselves",
		waits and f[0] == 1 and f[1] < 1200 and s.blows.got == 2, "%s %s %d" % [str(waits), str(f), s.blows.got])
	T.check("blows: and a line says so", T.events(s, "blows_open").size() == 1)
	T.check("blows: the miniboss of minute 15 brings none", s.bosses.next_slot >= 3 and s.blows.got == 2, str(s.bosses.next_slot))
	# whichever of the two main bosses falls first brings the second row
	s = _boss_run(599.9)
	T.run(s, 30)
	s.time = 1200.0
	T.run(s, 30)
	var both := not _of_slot(s, 1).is_empty() and not _of_slot(s, 3).is_empty()
	_fall(s, 3)
	T.run(s, 2)
	var one := s.blows.got
	_fall(s, 1)
	T.run(s, 2)
	T.check("blows: with both main bosses on the field each that falls brings one row", both and one == 2 and s.blows.got == 3, "%s %d %d" % [both, one, s.blows.got])
	# a run that starts later counts the bosses before it as beaten
	seen = []
	for m in [9, 10, 11, 20, 21]:
		s = _boss_run(m * 60.0)
		T.run(s, 2)
		seen.append(s.blows.got)
	T.check("blows: a run from minute X has the hits of the bosses before it", seen == [1, 1, 2, 2, 3], str(seen))
	# the test room has those of its minute, up and down
	var r := _run([], [])
	r.blows.got = 1
	r.blows.row = 0
	r.room = TestRoom.new()
	seen = []
	for m in [25, 15, 10, 0, 30]:
		r.room.minute = m
		r.blows.row = 2 if m == 15 else 0
		r.blows.clock(r)
		seen.append([r.blows.got, r.blows.row])
	T.check("blows: the test room has those of its minute", seen == [[3, 0], [2, 0], [1, 0], [1, 0], [3, 0]], str(seen))

## The saved run: the rows she has and where she is in them.
func test_kept() -> void:
	var s := _run([], [101])
	s.blows.got = 2
	s.blows.row = 1
	s.blows.step = 2
	s.blows.turn = 1
	s.time = 700.0
	var D: Dictionary = JSON.parse_string(JSON.stringify(RunSave.capture(s)))
	var r: Sim = T.quiet()
	RunSave.early(r, D)
	RunSave.restore(r, D)
	T.check("blows: a saved run brings the rows and her place in them back", r.blows.snapshot() == s.blows.snapshot(), str(r.blows.snapshot()))
	var bad := Blows.new()
	bad.load_from({"got": 9, "row": 7, "step": -3, "turn": -2})
	T.check("blows: a broken entry gives what is sound", bad.snapshot() == {"got": 3, "row": 2, "step": 0, "turn": 0}, str(bad.snapshot()))

## The preview of the talent window holds her on the hits whose element it shows, in the minute of its test room.
func test_preview() -> void:
	for klass in ["samurai", "mage"]:
		for g in ["core", "flow", "form2", "form3"]:
			var s := _run([Vector2(60, 0)], [], 1, klass)
			s.room = TestRoom.new()
			s.room.minute = TalentPreview.MINUTE
			var seen := {}
			var waves := 0
			for i in 900:
				TalentPreview.hold(s, g)
				s.step({})
				if not s.blows.now.is_empty():
					seen[int(s.blows.now["row"])] = true
				for ev in s.take_events():
					waves += 1 if ev["t"] == "discharge" else 0
			var want: int = {"core": 0, "flow": 1, "form2": 2, "form3": 2}[g]
			if klass == "mage" and g == "form2":
				T.check("blows: the preview of the Arkane Welle lets it go", waves > 0, str(waves))
			else:
				T.check("blows: the preview of %s %s strikes its own hits only" % [klass, g], seen.keys() == [want], str(seen.keys()))
