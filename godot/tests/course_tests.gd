extends RefCounted
## Tests of the course of a level (K81 package 5, Teil 2; dwp_* of scripts/world_progression of the GameMaker version):
## at minute 25 one gate of the boss place stays open, drawn from the seed (first the side, then a gate of it), the
## others shut out of view; the mist runs in from the edge and drains her outside the zone; the horde comes in capped
## waves; the way leads round the boss place; the HUD says where to go; 10 s after the final boss the level is done.
## Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_begin()
	test_draw()
	test_gates()
	test_mist()
	test_route()
	test_hud()
	test_waves()
	test_done()
	test_bot()

## A run in level `lv` that has just reached minute 25 (the minibosses before it are done), quiet.
func _closing(lv: int = Campaign.DEFAULT, run_seed: int = 1) -> Sim:
	var s := Sim.new(lv, run_seed)
	s.abilities.enabled = false
	s.population.on = false
	s.shots.crowd_on = false
	s.bosses.next_slot = 4
	s.time = Course.T_TRANSITION
	s.step({})
	return s

func _gate_index(s: Sim, id: String) -> int:
	var info: Array = s.map.data["gate_info"]
	for i in info.size():
		if info[i]["id"] == id:
			return i
	return -1

func test_begin() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	s.abilities.enabled = false
	s.population.on = false
	s.bosses.next_slot = 4
	s.time = 1490.0
	s.step({})
	T.check("course: before minute 25 the boss place stands with all gates open", s.course.phase == "open" and s.course.built
		and s.course.gates.size() == 4 and s.course.placed == 0)
	s.time = Course.T_TRANSITION
	s.step({})
	var e: Array = T.events(s, "course_begin")
	T.check("course: at minute 25 the level closes and names the gate of this run", s.course.phase == "closing" and e.size() == 1
		and String(e[0]["text"]).begins_with("Nebel zieht ueber das Wasser! In den Saal durch das ") and s.course.gate_open >= 0, str(e))
	var q := Sim.new(Campaign.DEFAULT, 1)
	q.bosses.on = false
	q.time = Course.T_TRANSITION
	q.step({})
	T.check("course: without bosses (and in the boss test) there is no course", q.course.phase == "open" and not q.course.enabled(q))
	var w := _closing(0)
	T.check("course: the forest has five ways into the clearing, named after their side", w.course.gates.size() == 5
		and w.course.gate_name(_gate_index(w, "tor_w")) == "Westpfad" and w.course.gate_name(_gate_index(w, "tor_nw")) == "Nordwestpfad"
		and w.course.gate_name(_gate_index(w, "tor_no")) == "Nordostpfad", w.course.gate_name(_gate_index(w, "tor_nw")))
	T.check("course: the Versunkener Tempel names its gates plainly", s.course.gate_name(_gate_index(s, "tor_n")) == "Nordtor"
		and s.course.gate_name(_gate_index(s, "tor_o")) == "Osttor")

## First the side, then a gate of it: two gates in the north of the forest do not make the north twice as likely.
func test_draw() -> void:
	var w := _closing(0)
	var C: Course = w.course
	var sides := [0, 0, 0, 0]
	var same := true
	for k in 400:
		C.rng = k + 1
		var g: int = C._draw_gate()
		sides[C.gates[g]["side"]] += 1
		C.rng = k + 1
		same = same and C._draw_gate() == g
	var even := true
	for n in sides:
		even = even and n > 400 * 0.17 and n < 400 * 0.33
	T.check("course: the draw is fixed by the seed and each side comes about as often", same and even, str(sides))
	var a := _closing(Campaign.DEFAULT, 3).course.gate_open
	var b := _closing(Campaign.DEFAULT, 3).course.gate_open
	var seen := {}
	for k in 12:
		seen[_closing(Campaign.DEFAULT, 20 + k).course.gate_open] = true
	T.check("course: the same seed opens the same gate, other seeds others", a == b and seen.size() >= 3, str(seen.keys()))

## Gates shut only while they are out of view; an enemy in the opening is set in front of it; the shut gate blocks.
func test_gates() -> void:
	var s := _closing()
	var C: Course = s.course
	var q := -1
	for i in C.gates.size():
		if i != C.gate_open and q < 0:
			q = i
	var g: Dictionary = C.gates[q]
	var open_before := not s.map.blocked(g["x"], g["y"], 6.0)
	s.hero.x = g["ox"]
	s.hero.y = g["oy"]
	var foe: int = s.horde.ids[s.horde.spawn(s, g["x"] + 4.0, g["y"] + 4.0)]
	for n in 12:
		s.step({})
	var others := 0
	for i in C.gates.size():
		if i != q and i != C.gate_open and C.gates[i]["shut"]:
			others += 1
	T.check("course: the gate in view stays open, the others out of view shut", not g["shut"] and others == C.gates.size() - 2
		and not C.gates[C.gate_open]["shut"], "%s %d" % [str(g["shut"]), others])
	s.hero.x = U.WORLD_HALF * 2.0 - 200.0 if g["x"] < U.WORLD_HALF else 200.0
	s.hero.y = U.WORLD_HALF * 2.0 - 200.0 if g["y"] < U.WORLD_HALF else 200.0
	var k := s.horde.index_of(foe)
	s.horde.x[k] = g["x"]
	s.horde.y[k] = g["y"]
	for n in 12:
		s.step({})
	var e: Array = T.events(s, "gate_shut")
	T.check("course: out of view it shuts, its opening blocks", open_before and g["shut"] and s.map.blocked(g["x"], g["y"], 6.0)
		and C.placed == C.gates.size() - 1, "%s %d" % [str(g["shut"]), C.placed])
	T.check("course: the enemy in the opening stands in front of it", s.horde.index_of(foe) >= 0
		and U.pdist(s.horde.x[s.horde.index_of(foe)], s.horde.y[s.horde.index_of(foe)], g["ox"], g["oy"]) < 60.0)
	var open: Dictionary = C.gates[C.gate_open]
	T.check("course: the gate of this run never shuts", not open["shut"] and not s.map.blocked(open["x"], open["y"], 6.0), str(e.size()))

## The mist runs in one layer at a time and stands before the boss place after 55 s; outside the zone it drains 3 % of
## her life every 0.5 s after a grace of 1.2 s; in the boss place nothing.
func test_mist() -> void:
	var s := _closing()
	var C: Course = s.course
	T.check("course: the mist begins beyond the farthest corner", T.near(C.zone_r, C.zone_max) and C.zone_max > C.zone_min + Course.CELL - 0.01)
	C.t = 27.49
	s.step({})
	var mid := C.zone_r
	C.t = Course.CLOSE_SECONDS - 0.01
	s.step({})
	T.check("course: halfway it is halfway, after 55 s it stands before the boss place", mid < C.zone_max and mid > C.zone_min
		and T.near(C.zone_r, C.zone_min), "%f %f %f" % [C.zone_max, mid, C.zone_r])
	T.check("course: the boss place and the way round it stay clear", not C.overgrown(C.c.x, C.c.y)
		and not C.overgrown(C.outer.position.x - Course.ROUTE_MARGIN, C.outer.position.y - Course.ROUTE_MARGIN))
	var a := 0.7
	s.hero.x = C.c.x + cos(a) * (C.zone_min + 500.0)
	s.hero.y = C.c.y + sin(a) * (C.zone_min + 500.0)
	var hp0 := s.hero.hp
	for n in 60:
		s.step({})
	var early := C.mist_hits
	for n in 120:
		s.step({})
	T.check("course: outside the zone it drains her after a grace, in steady ticks", early == 0 and C.mist_hits >= 3 and C.mist_hits <= 5
		and s.hero.hp < hp0, "%d %d" % [early, C.mist_hits])
	var line := C.hud(s)
	T.check("course: in the mist the HUD warns with a red edge", not line.is_empty() and line["veil"] > 0.0 and line["text"] == C.text("mist"))
	s.hero.x = C.c.x
	s.hero.y = C.c.y
	var hits := C.mist_hits
	for n in 120:
		s.step({})
	T.check("course: in the boss place the mist does nothing", C.mist_hits == hits and C.phase == "arena")

## The way leads round the boss place when the gate lies behind it.
func test_route() -> void:
	var s := _closing()
	var C: Course = s.course
	C.gate_open = _gate_index(s, "tor_n")
	C.gate = C.gates[C.gate_open]
	var px := C.c.x
	var py := C.outer.end.y + 400.0
	var r := C.route(s, px, py)
	var straight := U.pdist(px, py, C.gate["x"], C.gate["y"])
	T.check("course: from the south the way to the north gate runs round a corner of the boss place",
		(T.near(r["x"], C.outer.position.x - Course.ROUTE_MARGIN) or T.near(r["x"], C.outer.end.x + Course.ROUTE_MARGIN)) and r["len"] > straight + 200.0,
		"%s %f" % [str(r), straight])
	var r2 := C.route(s, C.gate["ox"], C.gate["oy"] - 60.0)
	T.check("course: in front of the gate the way leads into it", T.near(r2["x"], C.gate["x"]) and T.near(r2["y"], C.gate["y"]), str(r2))
	s.hero.x = px
	s.hero.y = py
	var g := C.goal(s)
	T.check("course: the edge arrow shows the next point of the way", T.near(g.x, r["x"]) and T.near(g.y, r["y"]))
	s.hero.x = C.c.x
	s.hero.y = C.c.y
	s.step({})
	T.check("course: in the boss place no arrow", C.goal(s) == Vector2.INF)

## The HUD line: the gate first, then the countdown with the way, in the boss place the countdown to minute 30.
func test_hud() -> void:
	var s := _closing()
	var C: Course = s.course
	s.hero.x = C.c.x
	s.hero.y = C.outer.end.y + 600.0
	var first := C.hud(s)
	C.msg_time = 0.0
	var line := C.hud(s)
	T.check("course: the HUD names the gate, then counts down the way", String(first["text"]).begins_with(C.text("begin"))
		and String(line["text"]).begins_with(C.text("closing") + "0:5") and String(line["text"]).contains("zum " + C.gate_name(C.gate_open))
		and String(line["text"]).ends_with(" m)"), String(line["text"]))
	C.t = 60.0
	line = C.hud(s)
	T.check("course: after 55 s it says the level lies in the mist", String(line["text"]).begins_with(C.text("closed")), String(line["text"]))
	s.hero.x = C.c.x
	s.hero.y = C.c.y
	s.step({})
	line = C.hud(s)
	T.check("course: in the boss place it counts to minute 30", String(line["text"]) == C.text("wake") + "5:00", String(line["text"]))

## The capped waves of the closing level: half the population while it closes, 0.4 in the boss place, 0.25 with a boss.
func test_waves() -> void:
	var s := _closing()
	var C: Course = s.course
	T.check("course: while it closes the horde is held to half", T.near(C.population(s)["share"], Course.POP_CLOSING)
		and not C.population(s)["court"])
	s.population.on = true
	s.test_no_death = true
	s.population.event_t = 1.0e9      # no horde event or swarm on top of the waves here
	s.population.swarm_t = 1.0e9
	for n in 600:
		s.step({"choose": 0})        # her blade kills and she levels: take the first card
	T.check("course: the horde comes in waves up to the cap", C.waves >= 1 and C.wave_cap > 0 and s.horde.count <= C.wave_cap + 12,
		"%d waves, cap %d, %d alive" % [C.waves, C.wave_cap, s.horde.count])
	s.hero.x = C.c.x
	s.hero.y = C.c.y
	s.progress.choice = []
	s.step({})
	var e := C.population(s)
	T.check("course: in the boss place without a boss 0.4, only inside it", C.phase == "arena" and T.near(e["share"], Course.POP_COURT) and e["court"],
		"%s %s" % [C.phase, str(e)])
	var n0 := Sim.new(Campaign.DEFAULT, 1)
	T.check("course: before minute 25 the steady inflow stays", n0.course.population(n0).is_empty())

## 10 s after the final boss the level is done; the clock alone does not end a level with a course.
func test_done() -> void:
	var s := _closing()
	var C: Course = s.course
	s.test_no_death = true
	s.bosses.hall["mini"] = true      # the miniboss of minute 25 is done
	s.hero.x = C.c.x
	s.hero.y = C.c.y
	s.time = 1800.5
	s.step({})
	T.check("course: at minute 30 the clock does not end the level", not s.over)
	C.phase = "boss"
	s.bosses.final_down = true
	s.step({})
	var e: Array = T.events(s, "course_cleared")
	T.check("course: after the final boss it is cleared", C.phase == "cleared" and e.size() == 1 and e[0]["text"] == C.text("done"))
	for n in int(9.5 * 60.0):
		s.step({})
	var early := s.over
	for n in 40:
		s.step({})
	var w: Array = T.events(s, "run_won")
	T.check("course: 10 s later the level is done", not early and s.over and s.won and s.done_title == "VERSUNKENER TEMPEL BEZWUNGEN"
		and w.size() == 1 and w[0]["title"] == s.done_title, "%s %s" % [str(early), s.done_title])

## The bot follows the way of the course into the boss place.
func test_bot() -> void:
	var s := Sim.new(Campaign.DEFAULT, 5)
	s.test_no_death = true
	s.bosses.next_slot = 4
	s.time = Course.T_TRANSITION
	var bot := Bot.new()
	var n := 0
	while n < 5400 and s.course.phase != "arena":
		s.step(bot.input(s))
		s.events.clear()
		n += 1
	T.check("course: the bot finds the open gate into the boss place", s.course.phase == "arena", "%s after %d steps, gate %s" % [s.course.phase, n, s.course.gate_name(maxi(0, s.course.gate_open))])
