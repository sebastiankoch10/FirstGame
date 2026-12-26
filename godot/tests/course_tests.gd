extends RefCounted
## Tests of the course of a level (user 26.12.2026; Course, Kampf & Begegnungen 10): at minute 10, 20 and 30 she is
## pulled into the boss place, wherever she stands; a miniboss that lives has to fall first; the gates shut, nobody else
## comes and the clock stands; a beaten main boss always leaves a magnet and three potions; the gates open, a portal
## stands and takes her only when she steps into it; the next stage begins without what lay on the old map; after minute
## 30 the level is done. All levels and all six worlds: course_worlds_tests. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_free()
	test_waits_for_miniboss()
	test_halt()
	test_halt_saved()
	test_jump()
	test_fight()
	test_won()
	test_next_stage()
	test_done()
	test_skip()
	test_save()
	test_old_save()
	test_held()
	test_bot()

## A quiet run `before` seconds before the jump of slot (1, 3, 5).
func _run(lv: int = Campaign.DEFAULT, slot: int = 1, before: float = 0.0, gen: bool = false, run_seed: int = 1) -> Sim:
	var s := Sim.new(lv, run_seed)
	s.abilities.enabled = false
	s.population.on = false
	s.foe_packs.on = false
	s.test_no_death = true
	if gen:
		s.use_gen(1 + slot / 2)
	s.time = Bosses.SLOTS[slot] - before
	s.bosses.next_slot = slot
	return s

func _until(s: Sim, phase: String, steps: int = 1200) -> bool:
	for n in steps:
		if s.course.phase == phase:
			return true
		s.step({})
	return s.course.phase == phase

func _beat(s: Sim) -> void:
	var i := s.horde.index_of(s.course.hid)
	if i >= 0:
		s.horde.hp[i] = 0.0

func _kinds(s: Sim) -> Dictionary:
	var out := {}
	for p in s.pickups.list:
		out[p["kind"]] = int(out.get(p["kind"], 0)) + 1
	return out

func test_free() -> void:
	var s := _run(Campaign.DEFAULT, 1, 20.0)
	s.step({})
	T.check("course: before minute 10 the map is free, the gates of the boss place stand open", s.course.phase == "open" and s.course.gates.size() == 4
		and s.course.gates.all(func(g): return not g["shut"]) and s.course.hud(s).is_empty() and not s.course.holding())
	s.time = 595.0
	s.step({})
	T.check("course: the last ten seconds count down in the HUD", String(s.course.hud(s).get("text", "")) == "Es zieht dich in den Saal: 5", str(s.course.hud(s)))
	var q := _run()
	q.bosses.on = false
	q.step({})
	T.check("course: without bosses there is no course", q.course.phase == "open" and not q.course.enabled(q))
	var t := _run()
	t.bosses.start_test(t, "warden", 1)
	t.step({})
	T.check("course: the boss test stays where it is", t.course.phase == "open" and t.bosses.list.size() == 1)
	T.check("course: a run that starts later stands on its stage", Course.stage_at(0.0) == 1 and Course.stage_at(600.0) == 1
		and Course.stage_at(900.0) == 2 and Course.stage_at(1500.0) == 3)

## The miniboss of the minutes before still lives: no jump, the HUD says so; it falls, six seconds for its loot, then.
func test_waits_for_miniboss() -> void:
	var s := _run(Campaign.DEFAULT, 1, 0.0)
	s.bosses.next_slot = 0
	s.time = 590.0
	s.step({})
	var b := s.bosses.lead()
	T.check("course: the miniboss is up", not b.is_empty() and not b["main"])
	s.time = 600.0
	for n in 120:
		s.step({})
	T.check("course: while a miniboss lives there is no jump, and the HUD names it", s.course.phase == "open" and absf(s.clock() - 600.0) < 0.05
		and String(s.course.hud(s).get("text", "")).contains("bis der Miniboss faellt"), "%f %s" % [s.clock(), s.course.hud(s)])
	s.horde.hp[s.horde.index_of(b["hid"])] = 0.0
	var fell := -1
	var n := 0
	while s.course.phase == "open" and n < 1500:
		s.step({})
		n += 1
		if fell < 0 and s.bosses.list.is_empty():
			fell = n
	T.check("course: it falls, six seconds later the jump comes", s.course.phase == "leave" and fell > 0 and absi(n - fell - int(Course.GRACE * 60.0)) <= 3,
		"%s fell %d jump %d" % [s.course.phase, fell, n])

## Until that miniboss falls the clock and the horde stand: nobody comes, nobody is to be felled, nothing is to be
## gathered (user 26.12.2026). The miniboss and its brood go on.
func test_halt() -> void:
	var s := _run(Campaign.DEFAULT, 1, 0.0)
	s.bosses.next_slot = 0
	s.time = 590.0
	s.step({})
	var b := s.bosses.lead()
	var H := s.horde
	for k in 24:
		H.spawn_base(s, s.hero.x + U.ldx(120.0, k * 15.0), s.hero.y + U.ldy(120.0, k * 15.0))
	var g := H.make_guardian(s, s.hero.x + 260.0, s.hero.y)
	H.escort(H.spawn_base(s, s.hero.x + 300.0, s.hero.y), H.ids[g])
	H.summon(b["hid"], s.hero.x - 200.0, s.hero.y, 1.0e6, 0.0, 0.0, 10.0, 999.0, 3)
	s.step({})
	s.hazards.circle(0, "foe_venom", s.hero.x, s.hero.y, 60.0, 0.5, 5.0, 10.0, "Gift")
	s.shots.single(H.ids[H.count - 3], s.hero.x + 300.0, s.hero.y, 180.0, 60.0, 5.0, 0)
	s.shots.single(b["hid"], s.hero.x + 900.0, s.hero.y, 0.0, 10.0, 5.0, 0)
	s.population.on = true
	s.foe_packs.on = true
	s.foe_packs.blue_next = 0.0
	s.time = 600.0
	var all := H.count
	s.step({})
	T.check("course: at minute 10 the horde stands as a picture, the miniboss and its brood go on", H.still.size() == all - 2 and H.count == 2
		and H.index_of(b["hid"]) >= 0 and H.brood_count(b["hid"]) == 1 and T.events(s, "time_halt").size() == 1, "%d of %d, %d go on" % [H.still.size(), all, H.count])
	T.check("course: what the horde had laid on the ground or thrown is gone, a shot of the miniboss flies on", s.hazards.count_of(0) == 0 and s.shots.n >= 1
		and range(s.shots.n).all(func(i): return s.shots.own[i] == b["hid"]), str(s.shots.n))
	T.check("course: the clock stands on the minute, not before it", s.clock() >= 600.0)
	var c0 := s.clock()
	var kills := s.kills
	var xp := [s.progress.level, s.progress.xp, s.progress.n]
	for n in 1200:
		s.step({"mx": 1.0 if n % 240 < 120 else -1.0, "my": 0.0, "attack": n % 30 == 0})
	T.check("course: twenty seconds later the clock has not moved and nobody has come", absf(s.clock() - c0) < 0.001 and H.count <= 5 and H.still.size() == all - 2,
		"%f %f, %d" % [c0, s.clock(), H.count])
	T.check("course: nobody fell and no experience came of it", s.kills == kills and [s.progress.level, s.progress.xp, s.progress.n] == xp, "%d %d %s" % [kills, s.kills, xp])
	T.check("course: an arrow leads to the miniboss", s.course.holder(s).distance_to(Vector2(b["x"], b["y"])) < 1.0)
	H.hp[H.index_of(b["hid"])] = 0.0
	for n in 3:
		s.step({})
	T.check("course: while it dies the HUD no longer asks for its fall", s.bosses.list.size() == 1 and s.course.holder(s) == Vector2.INF
		and String(s.course.hud(s).get("text", "")).begins_with("Es zieht dich"), str(s.course.hud(s)))
	T.check("course: it falls, the jump comes and takes the standing horde along", _until(s, "arrive") and H.still.is_empty() and H.count == 0
		and s.course.holder(s) == Vector2.INF, "%s %d" % [s.course.phase, H.still.size()])

## A run left while the clock stands goes on with it standing.
func test_halt_saved() -> void:
	var s := _run(Campaign.DEFAULT, 1, 0.0, true)
	s.bosses.next_slot = 0
	s.time = 599.9
	for n in 300:
		s.step({})
	T.check("course: a generated map holds the clock too", s.course.held_up and absf(s.clock() - 600.0) < 0.05, "%f" % s.clock())
	var a := _again(RunSave.capture(s))
	a.population.on = true
	for n in 120:
		a.step({})
	T.check("course: saved and resumed, the miniboss is there and the clock stands on", a.course.held_up and a.course.phase == "open" and absf(a.clock() - s.clock()) < 0.05
		and a.bosses.list.size() == 1 and a.horde.count <= 4, "%s %f %d %d" % [a.course.phase, a.clock(), a.bosses.list.size(), a.horde.count])

func test_jump() -> void:
	var s := _run(Campaign.DEFAULT, 1, 0.02)
	s.population.on = true
	s.hero.x = s.map.start.x
	s.hero.y = s.map.start.y
	for k in 30:
		s.horde.spawn(s, s.hero.x + 200.0 + k * 4.0, s.hero.y)
	T.check("course: the jump begins at minute 10", _until(s, "leave", 5) and T.events(s, "jump_leave").size() == 1)
	var time0 := s.time
	var x0 := s.hero.x
	for n in 60:
		s.step({"mx": 1.0})
	T.check("course: the game stands while the picture breaks", T.near(s.time, time0) and T.near(s.hero.x, x0) and s.horde.count >= 30)
	T.check("course: she is in the boss place", _until(s, "arrive", 200) and s.map.hall.has_point(Vector2(s.hero.x, s.hero.y)) and s.horde.count == 0
		and s.bosses.list.is_empty() and s.course.hidden())
	var look := s.course.look()
	var gate: Dictionary = s.course.gates[s.course.show_gate]
	T.check("course: the camera looks at a gate in the north first", gate["side"] == 2 and look.distance_to(Vector2(gate["x"], gate["y"])) < 100.0)
	for n in 30:
		s.step({})
	T.check("course: all gates shut before her eyes", s.course.gates.all(func(g): return g["shut"]) and T.events(s, "gate_shut").size() == 4
		and s.map.blocked(gate["x"], gate["y"], 6.0))
	T.check("course: the portal throws her out onto free ground, then the boss is there", _until(s, "fight", 300)
		and T.events(s, "portal_out").size() == 1 and T.events(s, "portal_landed").size() == 1
		and s.hero.motion == Hero.GROUNDED and T.near(s.hero.jump_height, 0.0)
		and U.pdist(s.hero.x, s.hero.y, s.course.spot.x, s.course.spot.y) < 1.0
		and s.bosses.list.size() == 1 and s.bosses.list[0]["slot"] == 1 and s.bosses.next_slot == 2,
		"%s out %d landed %d motion %d height %f away %f bosses %d next %d" % [s.course.phase, T.events(s, "portal_out").size(), T.events(s, "portal_landed").size(),
		s.hero.motion, s.hero.jump_height, U.pdist(s.hero.x, s.hero.y, s.course.spot.x, s.course.spot.y), s.bosses.list.size(), s.bosses.next_slot])

func test_fight() -> void:
	var s := _run(Campaign.DEFAULT, 1)
	s.population.on = true
	_until(s, "fight")
	var c0 := s.clock()
	for n in 600:
		s.step({})
		s.hero.hp = s.hero.max_hp
	var others := 0
	for i in s.horde.count:
		others += int(s.horde.flags[i] & (Horde.F_BOSS | Horde.F_MINION) == 0)
	T.check("course: in the fight nobody else comes and the clock stands", s.course.phase == "fight" and others == 0 and T.near(s.clock(), c0, 0.001)
		and s.time > 609.0, "%d others, clock %f" % [others, s.clock()])
	# she runs against every gate and stays inside
	var out := 0
	for g in s.course.gates:
		var p := Vector2(g["x"], g["y"])
		var from := p.lerp(s.course.c, 0.2)
		var q := from
		for n in 200:
			q += (p - s.course.c).normalized() * 3.0
			q = s.map.resolve(q.x, q.y, Hero.BODY_R)
		out += int(not s.map.hall.grow(20.0).has_point(q))
	T.check("course: no gate lets her out", out == 0, "%d gates open" % out)
	var hid := s.course.hid
	s.bosses.restart(s)
	s.step({})
	T.check("course: after a lost life the same fight goes on", s.course.phase == "fight" and s.course.hid == hid)

func test_won() -> void:
	var s := _run(Campaign.DEFAULT, 1)
	s.population.on = true
	_until(s, "fight")
	_beat(s)
	T.check("course: the boss falls, the way is open", _until(s, "won", 600) and s.course.gates.all(func(g): return not g["shut"])
		and T.events(s, "gate_open").size() == 4)
	var k := _kinds(s)
	T.check("course: it always leaves a magnet and three potions beside its chest", k.get("magnet", 0) == 1 and k.get("heal", 0) == 3 and k.get("chest", 0) >= 1, str(k))
	for n in 120:
		s.step({})
	var p := s.course.portal
	T.check("course: a portal stands on free ground in the boss place, not under her feet", p != Vector2.INF and s.map.hall.has_point(p)
		and not s.map.blocked(p.x, p.y, 40.0) and p.distance_to(Vector2(s.hero.x, s.hero.y)) > 100.0 and s.course.goal() == p, str(p))
	var c0 := s.clock()
	s.hero.x = s.map.start.x
	s.hero.y = s.map.start.y
	for n in 1200:
		s.step({"choose": 0})
	T.check("course: she may go anywhere: nobody comes, the clock stands, the portal waits", s.course.phase == "won" and s.horde.count == 0
		and T.near(s.clock(), c0, 0.001) and s.course.portal == p, "%d enemies, %s" % [s.horde.count, s.course.phase])
	s.hero.x = p.x + Course.ENTER_R + 30.0
	s.hero.y = p.y
	for n in 120:
		s.step({"choose": 0})
	T.check("course: beside the portal nothing happens", s.course.phase == "won")
	s.hero.x = p.x + 5.0
	for n in 30:
		s.step({"choose": 0})
	T.check("course: in the portal it takes her", s.course.phase == "away" and T.events(s, "jump_away").size() == 1)

func test_next_stage() -> void:
	var s := _run(Campaign.DEFAULT, 1, 0.0, true)
	_until(s, "fight")
	_beat(s)
	_until(s, "won", 600)
	for n in 100:
		s.step({"choose": 0})
	var hp := s.horde.count
	var world := s.map.world
	var old_places := s.places.list.duplicate()
	s.hero.x = s.course.portal.x
	s.hero.y = s.course.portal.y
	T.check("stage: through the portal to the next stage", _until(s, "land", 400) and s.stage == 2 and T.events(s, "stage_next").size() == 1
		and s.map.world == world and hp == 0, "%s stage %d" % [s.course.phase, s.stage])
	T.check("stage: what lay on the old map is lost, nothing lies there as a gift", s.pickups.list.is_empty() and s.gear.drops.is_empty() and s.progress.n == 0)
	T.check("stage: she comes out at the start and the clock goes on from minute 10", _until(s, "open", 300) and U.pdist(s.hero.x, s.hero.y, s.map.start.x, s.map.start.y) < 60.0
		and T.near(s.clock(), 600.0, 0.5), "%f" % s.clock())
	s.places.on = true
	for n in 60:
		s.step({"choose": 0})
	T.check("stage: the clock runs, the normal enemies are 20 percent stronger", s.clock() > 600.8 and T.near(s.stage_factor(), 1.2) and s.places.list != old_places)
	T.check("stage: the next jump is that of minute 20", s.course.next_main(s) == 3 and s.course.gates.all(func(g): return not g["shut"]))

func test_done() -> void:
	var s := _run(Campaign.DEFAULT, 5)
	T.check("course: at minute 30 the clock does not end the level, the boss comes", _until(s, "fight") and not s.over and s.bosses.final_up())
	_beat(s)
	T.check("course: after the last boss a portal too, no end by itself", _until(s, "won", 600) and not s.over)
	for n in 1500:
		s.step({"choose": 0})
	T.check("course: she may take her time", s.course.phase == "won" and not s.over)
	s.hero.x = s.course.portal.x
	s.hero.y = s.course.portal.y
	for n in 300:
		s.step({"choose": 0})
	var w: Array = T.events(s, "run_won")
	T.check("course: through the last portal the level is done", s.over and s.won and s.done_title == "VERSUNKENER TEMPEL BEZWUNGEN"
		and w.size() == 1 and w[0]["title"] == s.done_title, "%s %s" % [s.course.phase, s.done_title])

## A roll hurries a passage she knows, never the first one.
func test_skip() -> void:
	var a := _run()
	var b := _run()
	b.course.may_skip = true
	var na := 0
	while a.course.phase != "fight" and na < 1000:
		a.step({"dodge": na == 30})
		na += 1
	var nb := 0
	while b.course.phase != "fight" and nb < 1000:
		b.step({"dodge": nb == 30})
		nb += 1
	T.check("course: a roll hurries a passage she has seen before", na > 300 and nb < 120 and b.course.phase == "fight"
		and T.near(a.hero.x, b.hero.x, 0.01), "%d and %d steps" % [na, nb])

## A saved run: in the fight the jump comes again, after a victory she stands beside the portal, and the clock keeps.
func test_save() -> void:
	var s := _run(Campaign.DEFAULT, 1, 0.0, true)
	_until(s, "fight")
	for n in 300:
		s.step({})
	var a := _again(RunSave.capture(s))
	T.check("course: left in the fight, the jump comes again", T.near(a.clock(), s.clock(), 0.1) and _until(a, "fight") and a.bosses.list.size() == 1
		and a.bosses.list[0]["slot"] == 1, "%s %f" % [a.course.phase, a.clock()])
	_beat(s)
	_until(s, "won", 600)
	for n in 100:
		s.step({"choose": 0})
	var b := _again(RunSave.capture(s))
	for n in 100:
		b.step({"choose": 0})
	T.check("course: left after the victory, she stands beside the portal", b.course.phase == "won" and b.course.portal != Vector2.INF
		and b.bosses.list.is_empty() and b.map.hall.has_point(Vector2(b.hero.x, b.hero.y)) and b.bosses.next_slot == 2, "%s %s" % [b.course.phase, b.course.portal])

## A save of the closing level (before 26.12.2026) had counted both bosses of the boss place already.
func test_old_save() -> void:
	var s := _run(Campaign.DEFAULT, 5, -30.0, true)
	var S := RunSave.capture(s)
	S.erase("held")
	S["bosses"] = {"slot": 6, "final": false, "hall_mini": true}
	var a := _again(S)
	T.check("course: an old save past minute 30 still brings the last boss", _until(a, "fight") and a.bosses.final_up(), "%s %d" % [a.course.phase, a.bosses.next_slot])
	S["bosses"] = {"slot": 6, "final": false, "hall_mini": false}
	var b := _again(S)
	b.step({})
	T.check("course: an old save brings the miniboss of minute 25 that had not come yet", b.course.phase == "open" and b.bosses.list.size() == 1
		and b.bosses.list[0]["slot"] == 4, "%s %d" % [b.course.phase, b.bosses.list.size()])

## What goes by the minute goes by the clock of the run, not by the seconds she stood in the boss place.
func test_held() -> void:
	var s := _run(Campaign.DEFAULT, 2, 0.0)
	s.step({})
	var b: Dictionary = s.bosses.list[0]
	var before: float = b["def"].hurt(s, b, 100.0)
	s.time += 240.0
	s.held += 240.0
	var after: float = b["def"].hurt(s, b, 100.0)
	T.check("course: four minutes in the boss place make no miniboss stronger", T.near(after, before, 0.001), "%f %f" % [before, after])
	s.foe_packs.on = true
	s.foe_packs.yellow_next = s.clock() + 60.0
	s.foe_packs.blue_next = s.clock() + 60.0
	T.check("course: and bring no pack before its time", s.foe_packs.due(s) == 0)

func _again(S: Dictionary) -> Sim:
	var t := Sim.new(int(S["lvl"]), int(S["seed"]))
	t.use_gen(int(S["stage"]))
	RunSave.restore(t, S)
	t.population.on = false
	t.abilities.enabled = false
	return t

## The bot takes what the boss left and goes through the portal by itself.
func test_bot() -> void:
	var s := _run(Campaign.DEFAULT, 1, 0.0, true, 5)
	_until(s, "fight")
	_beat(s)
	_until(s, "won", 600)
	var bot := Bot.new()
	var n := 0
	while n < 3600 and s.stage == 1:
		s.step(bot.input(s))
		n += 1
	T.check("course: the bot goes through the portal", s.stage == 2, "%s after %d steps" % [s.course.phase, n])
