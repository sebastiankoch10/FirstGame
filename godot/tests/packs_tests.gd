extends RefCounted
## Tests of the packages (Packs, user 25.12.2026 "Pakete: ein Zauber je Hieb"): no ability leaves without a hit of her
## weapon, the order of hits and abilities, the time each hit takes, the charge, the forms of the Ladungshieb, the
## finale, the air hit, the packages after the main bosses and their windows, the second orb, the saved run. For both
## classes. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)
const CLASSES := ["samurai", "mage"]
const ECHO_ALL := Packs.ECHO_GAP * Packs.ECHO_MORE + 2       # steps until the last cast of an Echo; the next hit takes longer

func run_all(runner) -> void:
	T = runner
	test_only_hits()
	test_order()
	test_time()
	test_air()
	test_patterns()
	test_every_ability()
	test_damage()
	test_switch()
	test_clock()
	test_windows()
	test_kept()
	test_mixed()
	test_mixed_menu()
	test_orb_in_wind_up()
	test_preview()

## A quiet run with all three packages, dummies that never die at these points round her, these abilities.
func _run(at: Array, ids: Array, muster: Array = ["faecher", "rundum"], rank: int = 1, klass: String = "samurai") -> Sim:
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
	s.packs.got = Packs.COUNT
	s.packs.muster.assign(muster)
	s.take_events()
	return s

## Steps n times; every strike as {at, pack, hit, k, casts (ability id -> casts in that strike), air}.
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
				var now: Dictionary = s.packs.now
				out.append({"at": k, "pack": now["pack"], "hit": now["hit"], "k": now["k"], "casts": {}, "points": s.packs.points})
		for f in s.abilities.active:
			if f.casts > int(casts[f.id]) and not out.is_empty():
				out[-1]["casts"][f.id] = int(out[-1]["casts"].get(f.id, 0)) + f.casts - int(casts[f.id])
			casts[f.id] = f.casts
	return out

## The order of the user (25.12.2026): "die Sachen werden trotzdem die ganze Zeit ausgeloest, auch wenn es nicht vom
## Auto-Hit ist". Every cast of every active ability falls into the step of a hit or belongs to the Echo of one.
func test_only_hits() -> void:
	for klass in CLASSES:
		for row in [[[Vector2(60, 0)], ""], [[Vector2(330, 0)], ", nobody in reach of her blade"], [[Vector2(70, 0), Vector2(-200, 60), Vector2(300, -90)], ", three enemies"]]:
			var s := _run(row[0], [101, 610, 660], ["faecher", "rundum"], 1, klass)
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
			T.check("packs: %s%s: no ability ever leaves without a hit" % [klass, row[1]], loose.is_empty() and n > 10, "%d casts, loose %s" % [n, str(loose.slice(0, 5))])
		var none := _run([Vector2(2000, 0)], [101, 610, 660], ["faecher", "rundum"], 1, klass)
		T.run(none, 600)
		T.check("packs: %s: with nobody in reach nothing leaves at all" % klass, none.abilities.active.all(func(f): return f.casts == 0))
		# the passive ones go on by themselves
		var p := _run([Vector2(60, 0)], [101, 404], ["echo", "echo"], 1, klass)
		var own := 0
		for k in 600:
			p.step({})
			for ev in p.take_events():
				own += 1 if ev.get("id", 0) == 404 else 0
		T.check("packs: %s: a passive ability works by itself as before" % klass, own > 0, str(own))

func _all(L: Array, what: Callable) -> bool:
	return not L.is_empty() and L.all(what)

func test_order() -> void:
	var s := _run([Vector2(60, 0)], [101, 610, 660], ["faecher", "rundum"])
	var L := _log(s, 1500)
	T.check("packs: the Arkanistin plays the same packages with her spells", _log(_run([Vector2(60, 0)], [101, 610, 660], ["faecher", "rundum"], 1, "mage"), 1500).slice(0, 12).map(func(e): return [e["k"], e["casts"].keys().size()])
		== [[1, 1], [2, 1], [3, 1], [6, 1], [4, 1], [5, 1], [3, 1], [6, 1], [7, 1], [8, 1], [3, 1], [9, 3]])
	var seq := L.slice(0, 12).map(func(e): return [e["pack"], e["hit"]])
	T.check("packs: three packages of three hits and a strike of their own, then from the first again",
		seq == [[0, 0], [0, 1], [0, 2], [0, 3], [1, 0], [1, 1], [1, 2], [1, 3], [2, 0], [2, 1], [2, 2], [2, 3]] and L.size() > 12 and L[12]["pack"] == 0 and L[12]["hit"] == 0, str(seq))
	var plain := L.slice(0, 12).filter(func(e): return e["hit"] < 3)
	T.check("packs: every hit throws exactly one ability, hit 1, 2, 3 that of place 1, 2, 3",
		_all(plain, func(e): return e["casts"] == {[101, 610, 660][e["hit"]]: 1}), str(plain.map(func(e): return e["casts"])))
	T.check("packs: the Ladungshieb of package 1 throws ability 1, that of package 2 ability 2",
		L[3]["casts"].keys() == [101] and L[7]["casts"].keys() == [610], "%s %s" % [L[3]["casts"], L[7]["casts"]])
	T.check("packs: the finale throws all three at once", L[11]["casts"] == {101: 1, 610: 1, 660: 1} and L[11]["k"] == 9, str(L[11]))
	var one := _log(_run([Vector2(60, 0)], [101], ["echo", "echo"]), 260)
	T.check("packs: with one ability every hit throws it", _all(one.slice(0, 3), func(e): return e["casts"] == {101: 1}), str(one))
	var two := _log(_run([Vector2(60, 0)], [101, 610], ["echo", "echo"]), 260)
	T.check("packs: with two abilities the hits go 1-2-1", two.slice(0, 3).map(func(e): return e["casts"].keys()) == [[101], [610], [101]], str(two))
	var none := _log(_run([Vector2(60, 0)], []), 400)
	T.check("packs: without abilities she strikes on", none.size() >= 5 and _all(none, func(e): return e["casts"].is_empty()), str(none.size()))

func test_time() -> void:
	# nothing stands still: a hit starts when the one before is over, and that takes as long as its ability weighs
	for row in [[101, Packs.LIGHT], [104, Packs.MEDIUM], [113, Packs.MEDIUM], [660, Packs.HEAVY], [690, Packs.HEAVY]]:
		var m := _log(_run([Vector2(60, 0)], [row[0]], ["echo", "echo"], 1, "mage"), 300)
		T.check("packs: and as long with her staff (%s)" % AbilityData.title(row[0]), absf(m[1]["at"] - m[0]["at"] - row[1]) <= 2.0, str(m[1]["at"] - m[0]["at"]))
		var s := _run([Vector2(60, 0)], [row[0]])
		var L := _log(s, 420)
		var stops := 8                    # the hit-stop of the blow comes on top
		var gaps := [L[1]["at"] - L[0]["at"], L[2]["at"] - L[1]["at"]]
		T.check("packs: a hit with %s takes %d steps" % [AbilityData.title(row[0]), int(row[1])],
			gaps.all(func(g): return g >= row[1] and g <= row[1] + stops), str(gaps))
	var fast := _run([Vector2(60, 0)], [660])
	var slow := Packs.steps_of(fast, fast.abilities.active[0])
	fast.hero.spell_cdr = 0.7
	fast.abilities.active[0].tune(fast)
	T.check("packs: what shortens cooldowns shortens the wind-up", is_equal_approx(Packs.steps_of(fast, fast.abilities.active[0]), slow * 0.7), "%.1f" % Packs.steps_of(fast, fast.abilities.active[0]))
	# blow and follow-through are always short: the time lies in the wind-up
	var P := Packs.new()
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
	T.check("packs: the time of a hit lies in its wind-up, for all nine rows", ok)

func test_air() -> void:
	var s := _run([Vector2(330, 0)], [101, 610, 660])
	var L := _log(s, 700)
	T.check("packs: nobody in reach of the blade: she strikes into the air and the ability flies", L.size() >= 6 and _all(L.slice(0, L.size() - 1), func(e): return e["casts"].size() == 1), str(L.map(func(e): return e["casts"])))
	T.check("packs: an air hit gives no charge", _all(L, func(e): return e["hit"] < 3 and e["points"] == 0), str(L.map(func(e): return e["points"])))
	T.check("packs: the air hits go through all three places", L.slice(0, 3).map(func(e): return e["hit"]) == [0, 1, 2], str(L.slice(0, 3)))
	# the Frostnova reaches no one that far away: its turn goes to the next place
	var n := _log(_run([Vector2(330, 0)], [104, 101]), 300)
	T.check("packs: an ability that reaches nobody leaves its turn to the next one", n.size() >= 3 and _all(n, func(e): return not e["casts"].has(104)), str(n.map(func(e): return e["casts"])))
	var far := _log(_run([Vector2(900, 0)], [101, 610, 660]), 200)
	T.check("packs: nobody in reach of any ability: no hit", far.is_empty(), str(far))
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
	T.check("packs: no ability leaves without a hit", loose == 0 and before > 3, "%d of %d" % [loose, before])

## The Ladungshieb of package 1 with this ability and pattern: how often it cast, and the directions of its casts.
func _burst(id: int, pattern: String, at: Array) -> Dictionary:
	var s := _run(at, [id], [pattern, pattern])
	s.packs.points = Packs.NEED
	var out := {"casts": 0, "dirs": [], "count": s.horde.count}
	for k in _until_burst(s) + ECHO_ALL:
		for ev in s.take_events():
			if ev["t"] == "ab_cast" and ev.has("dir"):
				out["dirs"].append(fposmod(roundf(ev["dir"]), 360.0))
		s.step({})
	out["casts"] = s.abilities.active[0].casts
	out["count"] = s.horde.count - int(out["count"])
	out["forced"] = s.horde.forced
	return out

## Steps until the last strike goes off (its events stay); 0, so that what follows counts from there.
func _until_burst(s: Sim) -> int:
	for k in 240:
		s.step({})
		if s.events.any(func(ev): return ev["t"] == "ab_pack_burst"):
			break
		s.take_events()
	return 0

func test_patterns() -> void:
	var at := [Vector2(60, 0)]
	var fan := _burst(610, "faecher", at)
	T.check("packs: Faecher throws three side by side", fan["casts"] == 3 and fan["dirs"].size() == 3 and fan["dirs"].has(38.0) and fan["dirs"].has(322.0), str(fan))
	var echo := _burst(610, "echo", at)
	T.check("packs: Echo throws the same three times one after the other", echo["casts"] == 3, str(echo))
	var all := _burst(610, "rundum", at)
	var want := range(6).map(func(i): return i * 60.0)
	T.check("packs: Rundum throws in all directions", all["casts"] == 6 and want.all(func(d): return all["dirs"].has(d)), str(all))
	T.check("packs: the point it aims at leaves nothing behind in the horde", [fan, echo, all].all(func(r): return r["count"] == 0 and r["forced"] == -1))

## Every ability of the book in every pattern: it casts, and nothing is left behind. One run for all of them.
func test_every_ability(with_orb: bool = false) -> void:
	var at := [Vector2(70, 0), Vector2(-90, 40), Vector2(120, -60)]
	var s := _run(at, [])
	var P: Packs = s.packs
	var bad := []
	var n := 0
	for id in TestRoom.book():
		if not AbilityData.is_active(id) or (with_orb and AbilityData.element_of(id) < 0):
			continue
		for pattern: String in Packs.MUSTER:
			s.horde.count = 0
			for p: Vector2 in at:
				s.horde.dmg[T.dummy(s, p.x, p.y, 1.0e6)] = 0.0
			s.abilities.active.clear()
			s.abilities.give(s, id, 1)
			var f: Form = s.abilities.active[0]
			if with_orb:
				f.el2 = (f.el + 1) % Elements.COUNT
			P.muster.assign([pattern, pattern])
			P.pack = 0
			P.step = 0
			P.points = Packs.NEED
			P.now = {}
			P.later.clear()
			s.heavy.on = false
			s.take_events()
			T.run(s, _until_burst(s) + ECHO_ALL)
			s.take_events()
			n += 1
			# several Schicksalsbaender on the same enemies feed each other until they fall, in the game as well (Bugs & Ideen)
			var two: int = P.twin(f).casts if with_orb else 0
			if f.casts + two < (1 if id == 119 else 3) or (with_orb and two < 1) or (s.horde.count != 3 and id != 636 and not (with_orb and P.twin(f).id == 636)) or s.horde.forced != -1:
				bad.append([id, pattern, f.casts, s.horde.count])
	T.check("packs: every ability casts in every pattern%s (%d)" % [", mixed with its second orb" if with_orb else "", n], bad.is_empty() and n > (180 if with_orb else 200), str(bad))

func test_damage() -> void:
	var s := _run([Vector2(60, 0)], [101])
	var L := _log(s, 110)
	T.check("packs: hits that land give charges", L.size() >= 2 and s.packs.points >= 1, str(s.packs.points))
	s.packs.broken(s.time)
	T.check("packs: damage on her sets the running package back", s.packs.points == 0 and s.packs.step == 0)
	s.packs.points = Packs.NEED
	s.packs.broken(s.time)
	T.check("packs: a full charge stays", s.packs.charged())
	# two runs with the same seed agree
	var h := []
	for klass in CLASSES:
		for k in 2:
			var r := _run([Vector2(60, 0), Vector2(200, 80)], [101, 672, 660], ["faecher", "rundum"], 1, klass)
			T.run(r, 900)
			h.append(r.state_hash())
	T.check("packs: two runs with the same seed agree", h[0] == h[1] and h[2] == h[3])

## What the list and the signs of the test room do while a blow runs.
func test_switch() -> void:
	var s := _run([Vector2(60, 0)], [101, 610, 660])
	s.step({})
	var old: Form = s.abilities.active[0]
	s.abilities.active[0] = Abilities.make(103)
	T.run(s, 46)
	T.check("packs: an ability taken off its place while she winds up is not thrown", old.casts == 0 and s.packs.step == 1 and s.horde.forced == -1, "%d %d" % [old.casts, s.packs.step])
	var r := _run([Vector2(60, 0)], [101, 610, 660])
	T.run(r, 10)
	var was := []
	for k in 6:
		r.packs.turn(0)
		r.packs.turn(2)                  # the finale has no form
		was.append(r.packs.muster[0])
		T.run(r, 25)
	T.check("packs: a click on a sign turns the form of its package, in the middle of a blow", was == ["echo", "rundum", "faecher", "echo", "rundum", "faecher"] and r.packs.muster == ["faecher", "rundum"] and r.horde.forced == -1, str(was))
	# the choice Nachhall also echoes what unfolds round her
	var e := _run([Vector2(60, 0)], [405], ["faecher", "faecher"], 9)
	var f: Form = e.abilities.active[0]
	f._flags["f_echo"] = true
	f._flags_rank = f.rank
	e.packs.points = Packs.NEED
	var most := 0
	for k in 120:
		e.step({})
		most = maxi(most, e.abilities.echoes.size())
		if most > 0:
			break
	T.check("packs: Nachhall echoes all three of a Faecher round her", most == 3, str(most))

## A run with the schedule of the bosses at second t: the slots before it count as beaten.
func _boss_run(t: float, ids: Array = [101, 610, 660]) -> Sim:
	var s := _run([], ids)
	s.packs.got = 1
	s.bosses.on = true
	s.time = t
	s.bosses.start_at(t)
	return s

func _of_slot(s: Sim, slot: int) -> Dictionary:
	for b in s.bosses.list:
		if int(b["slot"]) == slot:
			return b
	return {}

## The boss of this slot falls: one blow, then its death plays. Returns [packages while it dies, steps until it is gone].
func _fall(s: Sim, slot: int) -> Array:
	var b := _of_slot(s, slot)
	s.horde.hp[s.horde.index_of(b["hid"])] = 0.0
	var n := 0
	var while_dying := 1
	while not _of_slot(s, slot).is_empty() and n < 1200:
		while_dying = maxi(while_dying, s.packs.got if s.progress.choice.is_empty() else 9)
		s.step({})
		n += 1
	return [while_dying, n]

## The packages come from the main bosses (user 25.12.2026, "nach dem Boss"), not with the time.
func test_clock() -> void:
	# where no boss comes (tests, films) their minute counts, once it is over
	var s := _run([], [])
	s.packs.got = 1
	var seen := []
	for t in [0.0, 600.0, 600.1, 1200.0, 1200.1]:
		s.time = t
		s.packs.clock(s)
		seen.append(s.packs.got)
	T.check("packs: without bosses package 2 comes after minute 10, package 3 after minute 20", seen == [1, 1, 2, 2, 3], str(seen))
	s = _run([Vector2(60, 0)], [101, 610, 660])
	s.packs.got = 1
	T.check("packs: until then she plays package 1 again and again", _log(s, 900).all(func(e): return e["pack"] == 0))
	# the boss of minute 10 stands: three hits, however long it takes; it falls: six
	s = _boss_run(599.9)
	T.run(s, 60)
	var up := not _of_slot(s, 1).is_empty()
	s.time = 900.0
	T.run(s, 60)
	var waits: bool = up and s.packs.got == 1
	var f := _fall(s, 1)
	T.run(s, 2)
	T.check("packs: while the boss of minute 10 stands and while it dies there is only package 1, then package 2 comes by itself",
		waits and f[0] == 1 and f[1] < 1200 and s.packs.got == 2, "%s %s %d" % [str(waits), str(f), s.packs.got])
	T.check("packs: the miniboss of minute 15 brings none", s.bosses.next_slot >= 3 and s.packs.got == 2, str(s.bosses.next_slot))
	# whichever of the two main bosses falls first brings the second package
	s = _boss_run(599.9)
	T.run(s, 30)
	s.time = 1200.0
	T.run(s, 30)
	var both := not _of_slot(s, 1).is_empty() and not _of_slot(s, 3).is_empty()
	_fall(s, 3)
	T.run(s, 2)
	var one := s.packs.got
	_fall(s, 1)
	T.run(s, 2)
	T.check("packs: with both main bosses on the field each that falls brings one package", both and one == 2 and s.packs.got == 3, "%s %d %d" % [both, one, s.packs.got])
	# a run that starts later counts the bosses before it as beaten
	seen = []
	for m in [9, 10, 11, 20, 21]:
		s = _boss_run(m * 60.0)
		T.run(s, 2)
		seen.append(s.packs.got)
	T.check("packs: a run from minute X has the packages of the bosses before it", seen == [1, 1, 2, 2, 3], str(seen))
	# the test room has those of its minute, up and down
	var r := _run([], [])
	r.packs.got = 1
	r.packs.pack = 0
	r.room = TestRoom.new()
	seen = []
	for m in [25, 15, 10, 0, 30]:
		r.room.minute = m
		r.packs.pack = 2 if m == 15 else 0
		r.packs.clock(r)
		seen.append([r.packs.got, r.packs.pack])
	T.check("packs: the test room has those of its minute", seen == [[3, 0], [2, 0], [1, 0], [1, 0], [3, 0]], str(seen))
	# the boss test: the boss of minute 20 is fought with the two packages she has then
	T.check("packs: against the boss of minute 10 one package, minute 20 two, minute 30 three", [600.0, 1200.0, 1800.0].map(func(t): return Packs.count_at(t)) == [1, 2, 3])

## A real game: after the bosses of minute 10 and 20 a window with the three forms opens by itself; the world waits, and
## nothing else can be chosen away.
func test_windows() -> void:
	var s := _boss_run(599.9)
	s.packs.ask = true
	T.run(s, 60)
	var early := s.progress.choice.is_empty() and not _of_slot(s, 1).is_empty()
	var f := _fall(s, 1)
	T.run(s, 2)
	var C: Array = s.progress.choice
	T.check("packs: once the boss of minute 10 is gone a window with the three forms opens for package 2 and the run waits", early and f[0] == 1 and s.progress.choice_source == "form" and s.paused() and s.packs.got == 1
		and C.map(func(c): return c["form"]) == Packs.MUSTER and C.all(func(c): return c["target"] == 1 and c["ability"] == 610 and not c["held"]), "%s %s %s" % [s.progress.choice_source, str(f), str(C.map(func(c): return c.get("form", "")))])
	var at := s.time
	T.run(s, 30)
	T.check("packs: no time passes while it is open", T.near(s.time, at, 0.0001))
	s.take_events()
	s.step({"choose": 1})
	var ev: Array = T.events(s, "pack_open")
	T.check("packs: the form goes to package 2, package 1 keeps its own", s.packs.got == 2 and s.packs.muster == ["faecher", "echo"] and s.progress.choice.is_empty() and ev.size() == 1 and ev[0]["pack"] == 1 and ev[0]["muster"] == "echo", "%d %s" % [s.packs.got, str(s.packs.muster)])
	s.bosses.on = false
	T.dummy(s, 60.0, 0.0, 1.0e9)
	var L := _log(s, 1100)
	T.check("packs: her Ladungshieb of package 2 throws ability 2 in it", L.any(func(e): return e["pack"] == 1 and e["hit"] == 3 and int(e["casts"].get(610, 0)) >= 2), str(L.filter(func(e): return e["hit"] == 3)))
	s.bosses.on = true
	s.bosses.start_at(1200.0)
	s.time = 1200.0
	T.run(s, 30)
	var stands := s.progress.choice.is_empty() and not _of_slot(s, 3).is_empty()
	_fall(s, 3)
	T.run(s, 2)
	C = s.progress.choice
	T.check("packs: after the boss of minute 20 the finale comes and the form of package 1 may be chosen anew, the one she has is marked",
		stands and s.progress.choice_source == "form" and C.size() == 3 and C.all(func(c): return c["target"] == 0 and c["ability"] == 101) and C.map(func(c): return c["held"]) == [true, false, false])
	T.run(s, 30)
	s.step({"choose": 2})
	T.check("packs: taken, all three packages are hers", s.packs.got == 3 and s.packs.muster == ["rundum", "echo"] and s.packs.due(s) == 0)
	T.run(s, 60)
	T.check("packs: and no window comes again", s.progress.choice.is_empty())
	# a level-up that is open goes first
	var q := _run([], [101])
	q.packs.got = 1
	q.packs.ask = true
	q.progress.choice = [q.abilities.card(q, {"id": 103, "level": 0, "active": true})]
	q.progress.choice_source = "levelup"
	q.time = 700.0
	T.run(q, 30)
	var first := q.progress.choice_source
	q.step({"choose": 0})
	T.run(q, 2)
	T.check("packs: an open choice comes first, then the window", first == "levelup" and q.progress.choice_source == "form" and q.packs.got == 1, "%s %s" % [first, q.progress.choice_source])

## The saved run: packages, forms and the charge; a run saved before there were packages gets its windows.
func test_kept() -> void:
	var s := _run([], [101])
	s.packs.got = 2
	s.packs.muster.assign(["rundum", "echo"])
	s.packs.pack = 1
	s.packs.step = 2
	s.packs.points = 2
	s.time = 700.0
	var D: Dictionary = JSON.parse_string(JSON.stringify(RunSave.capture(s)))
	var r: Sim = T.quiet()
	RunSave.early(r, D)
	RunSave.restore(r, D)
	T.check("packs: a saved run brings packages, forms and the charge back", r.packs.got == 2 and r.packs.muster == ["rundum", "echo"] and r.packs.pack == 1 and r.packs.step == 2 and r.packs.points == 2, str(r.packs.state()))
	D.erase("packs")
	D["seconds"] = 1300.0
	var o: Sim = T.quiet()
	RunSave.early(o, D)
	RunSave.restore(o, D)
	o.packs.ask = true
	var asked := []
	for k in 2:
		T.run(o, 30)
		asked.append([o.progress.choice_source, o.progress.choice[0]["target"] if not o.progress.choice.is_empty() else -1])
		o.step({"choose": 1})
	T.check("packs: an older run at minute 21 gets both windows, one after the other", asked == [["form", 1], ["form", 0]] and o.packs.got == 3 and o.packs.muster == ["echo", "echo"], "%s %s" % [str(asked), str(o.packs.state())])
	var bad: Packs = Packs.new()
	bad.load_from({"got": 9, "muster": ["x", "rundum", "echo"], "pack": 7, "step": -3, "points": 99})
	T.check("packs: a broken entry gives what is sound", bad.state().slice(0, 4) == [3, 2, 0, 3] and bad.muster == ["faecher", "rundum"], str(bad.state()))

## The second orb colours the Ladungshieb (user 25.12.2026): [casts of the ability, casts of its second version] of one
## last strike of package p.
func _mixed(id: int, el2: int, pattern: String, p: int = 0) -> Array:
	var s := _run([Vector2(60, 0)], [id], [pattern, pattern])
	var f: Form = s.abilities.active[0]
	f.el2 = el2
	s.packs.pack = p
	s.packs.points = Packs.NEED
	T.run(s, _until_burst(s) + ECHO_ALL)
	var t := s.packs.twin(f)
	return [f.casts, 0 if t == null else t.casts, -1 if t == null else t.id]

func test_mixed() -> void:
	T.check("packs: Feuerball with ice, Faecher: Feuerball, Eisblume, Feuerball", _mixed(101, 1, "faecher") == [2, 1, 601], str(_mixed(101, 1, "faecher")))
	T.check("packs: Echo: the second one is the Eisblume", _mixed(101, 1, "echo") == [2, 1, 601], str(_mixed(101, 1, "echo")))
	T.check("packs: Rundum: by turns, no more throws than without the orb", _mixed(101, 1, "rundum") == [4, 4, 601] and _mixed(101, -1, "rundum") == [8, 0, -1], str(_mixed(101, 1, "rundum")))
	T.check("packs: in the finale the second version flies", _mixed(101, 1, "faecher", 2) == [0, 1, 601], str(_mixed(101, 1, "faecher", 2)))
	T.check("packs: a second orb of the same element mixes nothing in", _mixed(101, 0, "faecher") == [3, 0, -1], str(_mixed(101, 0, "faecher")))
	# the hits before throw the ability alone; every hit of it sets the reaction of its two orbs off, from the first on
	for klass in CLASSES:
		var m := _run([Vector2(60, 0)], [101], ["faecher", "rundum"], 1, klass)
		(m.abilities.active[0] as Form).el2 = 1
		var early := 0
		var before := -1
		for k in 420:
			m.horde.hp[0] = 1.0e6
			m.step({})
			for ev in m.take_events():
				if ev["t"] == "ab_pack_burst" and before < 0:
					before = m.packs.twin(m.abilities.active[0]).casts
				if ev["t"] == "rx_ignite" and before < 0:
					early += 1
		T.check("packs: %s: hits 1 to 3 throw the ability alone and react already, the Ladungshieb mixes its second version in" % klass, early >= 1 and before == 1, "%d %d" % [early, before])
	var s := _run([Vector2(60, 0)], [101])
	var f: Form = s.abilities.active[0]
	f.el2 = 1
	s.step({})
	# another orb takes the place of the first
	f.el2 = 2
	s.step({})
	T.check("packs: the second version is no ability of the build", s.abilities.find(602) == null and s.abilities.rank_of(602) == 0)
	T.check("packs: another orb, another version", s.packs.twin(f).id == 602 and s.packs.twins.size() == 1)
	f.el2 = 0
	s.step({})
	T.check("packs: with a second orb of its own element no second version is left", s.packs.twins.is_empty() and s.abilities.twins().is_empty())
	test_every_ability(true)
	var h := []
	for k in 2:
		var r := _run([Vector2(60, 0), Vector2(200, 80)], [101, 672, 660])
		for n in 3:
			r.abilities.active[n].el2 = [1, 3, 5][n]
		T.run(r, 900)
		h.append(r.state_hash())
	T.check("packs: two runs with second orbs and the same seed agree", h[0] == h[1])

## The containers of the test room and what the menu says.
func test_mixed_menu() -> void:
	var s := _run([Vector2(60, 0)], [101])
	s.room = TestRoom.new()
	s.step({})
	s.step({"link": [0, 1]})
	s.step({})
	var f: Form = s.abilities.active[0]
	T.check("packs: in the test room every container holds an orb, also after one is spent", Array(s.elements.orbs).all(func(n): return n >= 1) and f.id == 101 and f.el2 == 1, str(s.elements.orbs))
	var text := String(s.abilities.preview(f, 2)["text"])
	T.check("packs: the menu names the reaction and the version that is mixed in", text.contains("Ueberladung") and text.contains("Donnerkeil"), text)
	var g := _run([Vector2(60, 0)], [101])
	T.run(g, 30)
	T.check("packs: in the game no container fills by itself", Array(g.elements.orbs).all(func(n): return n == 0), str(g.elements.orbs))

## An orb goes into the first socket while she winds up: the strike throws the new version, and the Ladungshieb too.
func test_orb_in_wind_up() -> void:
	for last in [false, true]:
		var s := _run([Vector2(60, 0), Vector2(60, 40)], [101], ["echo", "rundum"])
		if last:
			s.packs.points = Packs.NEED
		for i in 60:
			s.step({})
			if not s.packs.now.is_empty():
				break
		var f: Form = s.abilities.active[0]
		var was: int = s.packs.now["hit"]
		var n: Form = s.abilities.give_element(s, f, 1, 0)
		var name := "the Ladungshieb" if last else "a hit"
		T.check("packs: %s goes on with the version an orb made of its ability while she winds up" % name, (was == Packs.NEED) == last and n != f and s.packs.now["forms"] == [n])
		T.run(s, 130)
		T.check("packs: %s throws it" % name, n.casts >= (3 if last else 1), str(n.casts))

## The preview of the talent window holds her on the package whose element it shows, in the minute of its test room.
func test_preview() -> void:
	for klass in ["samurai", "mage"]:
		for g in ["core", "flow", "form2", "form3"]:
			var s := _run([Vector2(60, 0)], [], ["faecher", "rundum"], 1, klass)
			s.room = TestRoom.new()
			s.room.minute = TalentPreview.MINUTE
			var seen := {}
			var waves := 0
			for i in 900:
				TalentPreview.hold(s, g)
				s.step({})
				if not s.packs.now.is_empty():
					seen[int(s.packs.now["pack"])] = true
				for ev in s.take_events():
					waves += 1 if ev["t"] == "discharge" else 0
			var want: int = {"core": 0, "flow": 1, "form2": 2, "form3": 2}[g]
			if klass == "mage" and g == "form2":
				T.check("packs: the preview of the Arkane Welle lets it go", waves > 0, str(waves))
			else:
				T.check("packs: the preview of %s %s strikes its own package only" % [klass, g], seen.keys() == [want], str(seen.keys()))
