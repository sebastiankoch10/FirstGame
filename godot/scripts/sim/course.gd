class_name Course
extends RefCounted
## The course of a level (dwp_* of scripts/world_progression of the GameMaker version; Kampf & Begegnungen 9 and 10),
## all numbers unchanged. The boss place of the floor plan (WorldMap.hall) stands from the start with all its gates
## open. At minute 25 the level closes: one gate stays open, drawn from the seed of the run (first the side, then a gate
## of it), the others shut while they are out of view; a mist comes from the far edge toward the boss place, one layer
## of 128 units at a time, and stands before it after 55 s; outside the zone it drains life in small steady ticks. The
## horde comes in capped waves instead of the steady inflow. The miniboss of minute 25 waits in the boss place and the
## final boss wakes there from minute 30 (Bosses, the boss place); after the final boss the level is done.
## Phases: open -> closing -> arena (she is in the boss place) -> boss -> cleared -> done.

const CELL := 128.0               # DWP_CELL: one layer of the mist
const T_TRANSITION := 1500.0      # minute 25
const T_BOSS := 1800.0            # minute 30
const POP_CLOSING := 0.5          # shares of the normal population while the level closes,
const POP_COURT := 0.4            # in the boss place without a boss,
const POP_FIGHT := 0.25           # in the boss place while a boss lives
const WAVE_PAUSE := 6.0           # seconds between two waves at least
const WAVE_CLEAR := 220.0         # no enemy appears this close to the line between her and the boss
const CLOSE_SECONDS := 55.0       # the mist reaches the boss place after this time
const VIEW_MARGIN := 128.0
const ROUTE_MARGIN := 150.0       # the way round the boss place runs this far outside its walls
const MIST_GRACE := 1.2           # in the mist: grace before it hurts,
const MIST_TICK := 0.5            # tick length,
const MIST_DAMAGE_PCT := 0.03     # share of the maximum life per tick
const CLEAR_SECONDS := 10.0       # from the fall of the final boss to the end of the level (clear_timer)
const SIDE_NAMES: Array[String] = ["West", "Ost", "Nord", "Sued"]
const HINT_COL := Color8(214, 236, 190)
const MIST_COL := Color8(255, 150, 170)
const ARROW_COL := Color8(0xba, 0xf0, 0xb0)   # uk_hex($b0f0ba): BGR of GameMaker
## Words of the course per world (dwp_text): the mist drives into the boss place (forest: the clearing before the outer
## gate of the temple; temple: the hall of the descent; sunken temple: the dry hall; Nebelgrat: the upper court).
const TEXTS := {
	"schrein": {"begin": "Nebel zieht ueber das Wasser! In den Saal durch das ", "mist": "Im Nebel! Zurueck auf den Weg in den Saal.",
		"closing": "Der Nebel schliesst den Tempel in ", "goal": "in den Saal", "closed": "Der Tempel liegt im Nebel", "wake": "Der Saal erwacht in ",
		"stir": "Etwas regt sich im Saal ...", "guard": "Ein Waechter stellt sich dir in den Weg.", "seal": "Der Saal bebt ...",
		"boss": "Der Waechter des versunkenen Tempels erwacht.", "done": "Der versunkene Tempel ist bezwungen.",
		"title": "VERSUNKENER TEMPEL BEZWUNGEN", "place": "Saal", "gate": "tor"},
	"tempel": {"begin": "Nebel zieht durch die Hoefe! Zur Halle des Abstiegs durch das ", "mist": "Im Nebel! Zurueck auf den Weg zur Halle.",
		"closing": "Der Nebel schliesst den Tempel in ", "goal": "zur Halle", "closed": "Der Tempel liegt im Nebel", "wake": "Die Halle erwacht in ",
		"stir": "Etwas regt sich in der Halle ...", "guard": "Ein Waechter stellt sich dir in den Weg.", "seal": "Die Halle bebt ...",
		"boss": "Der Waechter des Abstiegs erwacht.", "done": "Der Tempel ist bezwungen.", "title": "TEMPEL BEZWUNGEN",
		"place": "Halle des Abstiegs", "gate": "tor"},
	"wald": {"begin": "Nebel zieht durch den Wald! Zur Lichtung am Tempeltor ueber den ", "mist": "Im Nebel! Zurueck auf den Weg zur Lichtung.",
		"closing": "Der Nebel schliesst den Wald in ", "goal": "zur Lichtung", "closed": "Der Wald liegt im Nebel", "wake": "Die Lichtung erwacht in ",
		"stir": "Etwas regt sich auf der Lichtung ...", "guard": "Ein Waechter stellt sich dir in den Weg.", "seal": "Das Tempeltor bebt ...",
		"boss": "Der Waechter des Tempeltors erwacht.", "done": "Der Wald ist bezwungen.", "title": "WALD BEZWUNGEN",
		"place": "Lichtung am Tempeltor", "gate": "pfad"},
	"nebelgrat": {"begin": "Nebel steigt aus dem Tal! In den Oberen Hof durch das ", "mist": "Im Nebel! Zurueck auf den Weg zum Oberen Hof.",
		"closing": "Der Nebel schliesst die Burg in ", "goal": "zum Oberen Hof", "closed": "Die Burg liegt im Nebel", "wake": "Der Obere Hof erwacht in ",
		"stir": "Etwas regt sich vor dem Bergfried ...", "guard": "Ein Waechter stellt sich dir in den Weg.", "seal": "Das Tor des Bergfrieds bebt ...",
		"boss": "Der Waechter von Nebelgrat erwacht.", "done": "Burg Nebelgrat ist bezwungen.", "title": "NEBELGRAT BEZWUNGEN",
		"place": "Oberer Hof", "gate": "tor"},
	"glaswueste": {"begin": "Das Gewitter zieht sich zusammen! In den Glutkrater durch die ", "mist": "Im Glasstaub! Zurueck auf den Weg zum Krater.",
		"closing": "Glasstaub schliesst die Wueste in ", "goal": "zum Glutkrater", "closed": "Die Wueste liegt im Glasstaub", "wake": "Der Krater erwacht in ",
		"stir": "Etwas zieht seine Kreise unter dem Glas ...", "guard": "Ein Waechter stellt sich dir in den Weg.", "seal": "Das Glas bekommt Risse ...",
		"boss": "Der Waechter des Glutkraters erwacht.", "done": "Die Wueste aus Glas ist bezwungen.", "title": "WUESTE AUS GLAS BEZWUNGEN",
		"place": "Glutkrater", "gate": "bresche"},
	"goldstadt": {"begin": "Ein Sandsturm zieht auf! In die Pyramide ueber die ", "mist": "Im Sandsturm! Zurueck auf den Weg zur Pyramide.",
		"closing": "Der Sandsturm schliesst die Stadt in ", "goal": "zur Pyramide", "closed": "Die Stadt liegt im Sandsturm", "wake": "Die Pyramide erwacht in ",
		"stir": "Etwas regt sich in der Pyramide ...", "guard": "Ein Waechter stellt sich dir in den Weg.", "seal": "Das Sonnentor bebt ...",
		"boss": "Der Waechter der goldenen Stadt erwacht.", "done": "Die goldene Stadt ist bezwungen.", "title": "GOLDENE STADT BEZWUNGEN",
		"place": "Pyramide", "gate": "bruecke"},
}

var world := "schrein"
var phase := "open"
var t := 0.0                      # seconds since the level began to close
var gate_seed := 1                # of the gate draw: the seed of the run (plus the clock in a real game)
var clock := 0                    # a real game adds this to the seed, so the way in changes from run to run
var rng := 1
var tick := 0.0
var built := false
var gates: Array = []             # {side 0 W 1 O 2 N 3 S, x, y, ox, oy (where the way arrives outside), w, shut}
var gate_open := -1
var gate := {}                    # the gate the way leads to (dwp_gate_set)
var inner := Rect2()              # the boss place inside its walls (ix0..ix1)
var outer := Rect2()              # with its walls (ax0..ax1)
var c := Vector2()                # its middle
var zone_r := 1.0e9               # the mist stands beyond this distance from the middle
var zone_max := 1.0e9
var zone_min := 0.0
var zone_layers := 1
var exposure := 0.0
var mist_timer := 0.0
var mist_hits := 0
var clear_timer := -1.0
var msg := ""
var msg_time := 0.0
var p0 := Vector2()
var path_len := 1.0
var placed := 0                   # gates shut
var wave_pause := 0.0             # the capped waves of the closing level (population_wave_step)
var waves := 0
var wave_cap := 0

## The level has a course: a boss place, the timed schedule and no boss test (dwp_level_enabled).
func enabled(sim) -> bool:
	return sim.map.hall.has_area() and sim.bosses.on and sim.bosses.test.is_empty()

func active() -> bool:
	return phase != "open" and phase != "done"

func text(key: String) -> String:
	return String(TEXTS.get(world, TEXTS["schrein"]).get(key, ""))

func _rand(limit: int) -> int:
	rng = (rng * 16807) % 2147483647
	return int(floorf(float(rng) / 2147483647.0 * limit))

func _message(s: String, seconds: float = 5.0) -> void:
	msg = s
	msg_time = seconds

func in_court(x: float, y: float) -> bool:
	return x > inner.position.x and x < inner.end.x and y > inner.position.y and y < inner.end.y

## Taken by the mist: further from the boss place than the edge of the zone, never inside the place (dwp_overgrown).
func overgrown(x: float, y: float) -> bool:
	if not active():
		return false
	if x > outer.position.x and x < outer.end.x and y > outer.position.y and y < outer.end.y:
		return false
	return Vector2(x, y).distance_to(c) > zone_r

# ---------------------------------------------------------------- gates

## The boss place of the floor plan with its gates; until minute 25 every gate is open (dwp_prepare_fixed).
func prepare(sim) -> void:
	var M: WorldMap = sim.map
	world = M.world
	inner = M.hall
	outer = M.hall.grow(32.0)
	c = M.hall.get_center()
	gates = []
	for i in M.gates.size():
		var g: Array = M.gates[i]
		var side: int = M.gate_side[i]
		var dx: float = [-1.0, 1.0, 0.0, 0.0][side]
		var dy: float = [0.0, 0.0, -1.0, 1.0][side]
		gates.append({"side": side, "x": g[0], "y": g[1], "ox": g[0] + dx * 200.0, "oy": g[1] + dy * 200.0, "w": M.gate_w[i], "shut": false})
	if gates.is_empty():
		return
	_use_nearest(sim.hero.x, sim.hero.y)
	built = true

func _use_nearest(px: float, py: float) -> void:
	var best := 0
	var bd := 1.0e12
	for q in gates.size():
		var d := U.pdist(px, py, gates[q]["ox"], gates[q]["oy"])
		if d < bd:
			bd = d
			best = q
	gate = gates[best]

## First the side from the seed of the run, then a gate of that side (two gates in the north must not make the north
## twice as likely; dwp_gate_draw).
func _draw_gate() -> int:
	var sides: Array = []
	for g in gates:
		if not sides.has(g["side"]):
			sides.append(g["side"])
	_rand(2)
	_rand(2)          # the first numbers of a small seed are small: two steps mix them
	var side: int = sides[_rand(sides.size())]
	var pick: Array = []
	for i in gates.size():
		if gates[i]["side"] == side:
			pick.append(i)
	return pick[_rand(pick.size())]

## Name of a gate for the hint: its side, and where a side has two gates, which of them (dwp_gate_name).
func gate_name(q: int) -> String:
	var g: Dictionary = gates[q]
	var word: String = SIDE_NAMES[g["side"]]
	var twin := false
	for i in gates.size():
		if i != q and gates[i]["side"] == g["side"]:
			twin = true
	if twin:
		if g["side"] >= 2:
			word += "west" if g["x"] < c.x else "ost"
		else:
			word = ("Nord" if g["y"] < c.y else "Sued") + word.to_lower()
	return word + text("gate")

## The opening of gate q, as thick as its wall (w3_gate_rect).
func gate_rect(q: int, pad: float = 0.0) -> Rect2:
	var g: Dictionary = gates[q]
	var hw: float = g["w"] * 0.5 + pad
	var th := 20.0 + pad
	if g["side"] >= 2:
		return Rect2(g["x"] - hw, g["y"] - th, 2.0 * hw, 2.0 * th)
	return Rect2(g["x"] - th, g["y"] - hw, 2.0 * th, 2.0 * hw)

## A gate counts as visible while its opening, with what closes it (up to 2.5 m tall), touches the view.
func gate_visible(sim, q: int) -> bool:
	var v := U.view_rect(sim.hero.x, sim.hero.y)
	var r := gate_rect(q)
	var m := VIEW_MARGIN
	return r.end.x > v.position.x - m and r.position.x < v.end.x + m and r.end.y > v.position.y - m and r.position.y < v.end.y + m + 120.0

## Every 0.1 s from minute 25 on: gates that are not this run's way in shut as soon as they are out of view; an enemy
## in the opening is set in front of it first (dwp_gates_step).
func _gates_step(sim) -> void:
	for i in gates.size():
		var g: Dictionary = gates[i]
		if i == gate_open or g["shut"] or gate_visible(sim, i):
			continue
		var r := gate_rect(i, 30.0)
		var H: Horde = sim.horde
		var k := 0
		for j in H.count:
			if H.hp[j] > 0.0 and r.has_point(Vector2(H.x[j], H.y[j])):
				H.x[j] = g["ox"] + ((k % 5) - 2) * 18.0
				@warning_ignore("integer_division")
				H.y[j] = g["oy"] + (((k / 5) % 3) - 1) * 18.0
				k += 1
		g["shut"] = true
		placed += 1
		var shut := gate_rect(i)
		sim.map.add_box(shut)
		sim.nav.refresh(shut)
		sim.emit({"t": "gate_shut", "gate": i})

## Does the segment touch the rectangle? (Liang-Barsky, dwp_seg_rect)
static func seg_rect(x0: float, y0: float, x1: float, y1: float, r: Rect2) -> bool:
	var dx := x1 - x0
	var dy := y1 - y0
	var t0 := 0.0
	var t1 := 1.0
	var p := [-dx, dx, -dy, dy]
	var q := [x0 - r.position.x, r.end.x - x0, y0 - r.position.y, r.end.y - y0]
	for i in 4:
		if p[i] == 0.0:
			if q[i] < 0.0:
				return false
		else:
			var k: float = q[i] / p[i]
			if p[i] < 0.0:
				if k > t1:
					return false
				t0 = maxf(t0, k)
			else:
				if k < t0:
					return false
				t1 = minf(t1, k)
	return true

## The way to the open gate leads round the boss place when the gate lies behind it: way points are the four corners of
## the place (with room to walk) and the point in front of the gate; walls are the place and the piece on its north side
## that reaches the rim (dwp_route). Returns the next point to walk to and the length of the whole way to the gate.
func route(sim, px: float, py: float) -> Dictionary:
	var m := ROUTE_MARGIN
	var tail := U.pdist(gate["ox"], gate["oy"], gate["x"], gate["y"])
	var wall := outer.grow(40.0)      # ax0 - 40 .. ax1 + 40: in the place or one of its openings (walls are solid)
	if wall.has_point(Vector2(px, py)):
		return {"x": c.x, "y": c.y, "len": U.pdist(px, py, c.x, c.y)}
	if U.pdist(px, py, gate["x"], gate["y"]) < tail:
		return {"x": gate["x"], "y": gate["y"], "len": U.pdist(px, py, gate["x"], gate["y"])}
	var F: Rect2 = sim.map.front
	var hf := F.has_area()
	var front := F.grow(30.0)
	var P := [Vector2(px, py), outer.position - Vector2(m, m), Vector2(outer.end.x + m, outer.position.y - m), outer.end + Vector2(m, m),
		Vector2(outer.position.x - m, outer.end.y + m), Vector2(gate["ox"], gate["oy"])]
	var n := 6
	var far := 1.0e12
	var dist: Array = []
	var prev: Array = []
	var used: Array = []
	for i in n:
		dist.append(far)
		prev.append(-1)
		used.append(false)
	dist[0] = 0.0
	for rep in n:
		var k := -1
		for i in n:
			if not used[i] and dist[i] < far and (k < 0 or dist[i] < dist[k]):
				k = i
		if k < 0 or k == n - 1:
			break
		used[k] = true
		for j in range(1, n):
			if used[j]:
				continue
			var a: Vector2 = P[k]
			var b: Vector2 = P[j]
			if seg_rect(a.x, a.y, b.x, b.y, wall) or (hf and seg_rect(a.x, a.y, b.x, b.y, front)):
				continue
			var d: float = dist[k] + a.distance_to(b)
			if d < dist[j]:
				dist[j] = d
				prev[j] = k
	if prev[n - 1] < 0:
		return {"x": gate["ox"], "y": gate["oy"], "len": U.pdist(px, py, gate["ox"], gate["oy"]) + tail}
	var w := n - 1
	while prev[w] > 0:
		w = prev[w]
	if w == n - 1 and U.pdist(px, py, gate["ox"], gate["oy"]) < 90.0:
		return {"x": gate["x"], "y": gate["y"], "len": U.pdist(px, py, gate["x"], gate["y"])}
	return {"x": P[w].x, "y": P[w].y, "len": dist[n - 1] + tail}

# ---------------------------------------------------------------- phases

## Minute 25: the gate of this run, the zone of the mist, the hint (dwp_begin).
func _begin(sim) -> void:
	if not built:
		prepare(sim)
	if not built:
		phase = "done"
		return
	gate_seed = (sim.run_seed + clock) % 2147483646
	rng = maxi(1, gate_seed % 2147483646)
	gate_open = _draw_gate()
	gate = gates[gate_open]
	p0 = Vector2(sim.hero.x, sim.hero.y)
	path_len = maxf(1.0, p0.distance_to(Vector2(gate["ox"], gate["oy"])))
	# from beyond the farthest corner of the level down to the boss place with a margin of one layer; the gate of this
	# run may lie behind the place, so the way round its corners stays clear of the mist too
	zone_min = maxf(inner.position.distance_to(inner.end) * 0.5 + CELL, c.distance_to(outer.position - Vector2(ROUTE_MARGIN, ROUTE_MARGIN)) + 96.0)
	var S := U.size
	var corner := maxf(maxf(c.length(), c.distance_to(Vector2(S, 0.0))), maxf(c.distance_to(Vector2(0.0, S)), c.distance_to(Vector2(S, S))))
	zone_max = maxf(zone_min + CELL, corner + CELL)
	zone_r = zone_max
	zone_layers = maxi(1, int(ceilf((zone_max - zone_min) / CELL)))
	phase = "closing"
	t = 0.0
	_message(text("begin") + gate_name(gate_open) + ".", 7.0)
	sim.emit({"t": "course_begin", "gate": gate_open, "text": msg})

## The rule of the horde while the level closes (dwp_population): {} for the normal population.
func population(sim) -> Dictionary:
	if not active():
		return {}
	var b: Dictionary = sim.bosses.lead()
	var share := 0.0 if phase == "cleared" else (POP_CLOSING if phase == "closing" else (POP_FIGHT if not b.is_empty() else POP_COURT))
	return {"share": share, "guard": b, "court": phase != "closing", "pause": WAVE_PAUSE, "clear": WAVE_CLEAR}

## Outside the zone: after a short grace it drains life in steady small ticks for as long as she stays in it
## (dwp_mist_step). Nothing to dodge and nothing to read: just move on.
func _mist_step(sim, dt: float) -> void:
	var hero: Hero = sim.hero
	var exposed := overgrown(hero.x, hero.y - 6.0)
	exposure = exposure + dt if exposed else maxf(0.0, exposure - dt * 3.0)
	if not exposed:
		mist_timer = 0.0
		return
	if exposure < MIST_GRACE:
		return
	mist_timer -= dt
	if mist_timer > 0.0:
		return
	mist_timer = MIST_TICK
	if hero.receive(sim, maxf(1.0, hero.max_hp * MIST_DAMAGE_PCT), 0.0, hero.x, hero.y, "Nebel", true):
		mist_hits += 1

## Main step, after the bosses (dwp_step).
func step(sim) -> void:
	if phase == "done" or not enabled(sim):
		return
	var dt := U.DT
	msg_time = maxf(0.0, msg_time - dt)
	if phase == "open":
		if not built:
			prepare(sim)           # the boss place stands from the start
		# minute 25: the level closes at once (a boss fight that is still running is finished first)
		if sim.time >= T_TRANSITION and sim.bosses.list.is_empty():
			_begin(sim)
		return
	t += dt
	# one layer of mist per step, from the edge toward the boss place, the last one at CLOSE_SECONDS
	if phase == "closing" or phase == "arena":
		zone_r = maxf(zone_min, zone_max - mini(zone_layers, int(floorf(t / (CLOSE_SECONDS / zone_layers)))) * CELL)
	var hero: Hero = sim.hero
	tick -= dt
	if tick <= 0.0:
		tick = 0.1
		if gate_open >= 0 and phase != "cleared":
			_gates_step(sim)
		if phase == "closing" or phase == "arena":
			if not in_court(hero.x, hero.y):
				_mist_step(sim, 0.1)
			else:
				exposure = 0.0
				mist_timer = 0.0
	if phase == "closing" and in_court(hero.x, hero.y):
		phase = "arena"
		sim.emit({"t": "course_arena"})
	if phase == "arena" and sim.bosses.final_up():
		phase = "boss"
	# final_down before the boss phase: a run that was left after the final boss had fallen and goes on now
	if phase in ["closing", "arena", "boss"] and sim.bosses.final_down:
		phase = "cleared"
		clear_timer = CLEAR_SECONDS
		_message(text("done"), 0.0 if sim.story.final_words(sim) else 8.0)   # its last words instead, the first time
		sim.emit({"t": "course_cleared", "text": msg})
	if phase == "cleared":
		clear_timer -= dt
		if clear_timer <= 0.0 and sim.progress.choice.is_empty() and not sim.story.ask(sim):
			phase = "done"
			sim.level_done(text("title"))

## Line of the HUD (dwp_hud_draw): where to go and how long it stays open, a warning while the mist drains her, the
## countdown of the boss place. {} when nothing stands there; "veil" > 0 for the red edge in the mist.
func hud(sim) -> Dictionary:
	if phase == "done" or sim.over or (phase == "open" and msg_time <= 0.0):
		return {}
	var hero: Hero = sim.hero
	var line := msg if msg_time > 0.0 else ""
	var col := HINT_COL
	var outside := (phase == "closing" or phase == "arena") and not in_court(hero.x, hero.y)
	var veil := 0.0
	if outside and exposure > 0.2:
		veil = 1.0
		line = text("mist")
		col = MIST_COL
	elif line == "" and outside:
		var left := maxi(0, int(ceilf(CLOSE_SECONDS - t)))
		var way := gate_open >= 0
		var dist := roundi((route(sim, hero.x, hero.y)["len"] if way else U.pdist(hero.x, hero.y, gate["x"], gate["y"])) / U.UNITS_PER_M)
		var goal := ("zum " + gate_name(gate_open)) if way else text("goal")
		var shut := (text("closed") + "  -  " + goal) if way else text("closed")
		line = (text("closing") + "0:%02d  -  %s (%d m)" % [left, goal, dist]) if left > 0 else "%s (%d m)" % [shut, dist]
	if line == "" and phase == "arena" and sim.time < T_BOSS:
		var left2 := int(ceilf(T_BOSS - sim.time))
		@warning_ignore("integer_division")
		line = text("wake") + "%d:%02d" % [left2 / 60, left2 % 60]
	if line == "":
		return {}
	return {"text": line, "col": col, "veil": veil}

## The point the edge arrow of the HUD shows (dwp_goal_arrow_draw): the open gate or the next corner of the way round
## the boss place; Vector2.INF when there is none.
func goal(sim) -> Vector2:
	var hero: Hero = sim.hero
	if phase != "closing" and not (phase == "arena" and not in_court(hero.x, hero.y)):
		return Vector2.INF
	if gate_open >= 0:
		var r := route(sim, hero.x, hero.y)
		return Vector2(r["x"], r["y"])
	return Vector2(gate["x"], gate["y"])

## Light of the seal of the boss place (dwp_lights): faint while it sleeps, stronger from minute 30, strong while it
## breaks. 0 when it is out.
func seal_light(sim) -> float:
	if phase != "arena" and phase != "closing":
		return 0.0
	if sim.bosses.hall["boss_t"] >= 0.0:
		return 0.8
	return 0.34 + 0.1 * sin(sim.time * 6.25) if sim.time >= T_BOSS else 0.1

func state_of() -> Array:
	return [phase, snappedf(t, 0.001), gate_open, placed, snappedf(zone_r, 0.01), mist_hits, waves]
