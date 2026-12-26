class_name Bot
extends RefCounted
## She plays by herself, the same way every run: for recordings, measurements and the tests of a whole run.
## She walks from the start through the gate of the boss place nearest to it into the place and rounds it, stops to
## fight, rolls out of heavy strikes and danger areas, jumps and dives now and then, takes every level-up card and stands
## up after a lost life. She walks to a rune or a chest near her and puts every rune into the first ability
## with a free socket. Her ways are those of the hall of the Versunkener Tempel, fitted to the boss place of the world.
## Once the level closes (Course) she follows the way to its open gate whenever she is outside the boss place.
## On a generated map (MapGen) the zones form a maze: she finds her way to each goal over the cells of the way field.

# round the middle of the boss place (metres; the hall of the Versunkener Tempel, 14.7 by 12.7 m from its middle)
const LOOP := [[0.0, -8.5], [8.5, -7.5], [9.5, 0.0], [8.5, 7.5], [0.0, 8.5], [-8.5, 7.5], [-9.5, 0.0], [-8.5, -7.5]]
const LOOP_HALF := [14.7, 12.7]
const ENTRY_OUT := 4.0            # metres before the gate, then one behind it
const ENTRY_IN := 1.0
var ENTRY: Array = []             # [x, y] metres, from the gate the start is nearest to
var loop_m: Array = []
const STAY := 50                  # steps she holds each place and fights
const TRIP_EVERY := 5             # every n-th place she leaves the hall through the nearest gate and comes back
const KITE_R := 110.0             # the arcanist fights from a distance: she backs off from whoever comes this near
const KITE_PULL := 0.6            # share of the way to her next place in that step back (so no wall holds her)

var leg := 0
var hold := 0
var _hunt := Vector2(-1.0e6, 0)    # where the miniboss stood that holds the jump up,
var _hunt_n := -1000               # and the step she looked
var places := 0
var trip: Array = []
var stuck := 0
var best_d := 1.0e9
var jump_in := 600
var _field := PackedInt32Array()  # on a generated map: steps to her goal over the free cells of the way field (Nav)
var _field_goal := -1
var dive_in := -1
var steps := 0
var tripped_at := -1
var answers := true               # false: she leaves the windows open (pictures of the windows)

## Her ways in this world: the gate nearest to the start, the round of the boss place scaled to its size.
func _ways(sim: Sim) -> void:
	var d: Dictionary = sim.map.data
	var h: Array = d["hall"]
	var c := Vector2((float(h[0]) + float(h[2])) * 0.5, (float(h[1]) + float(h[3])) * 0.5)
	var k := minf((float(h[2]) - float(h[0])) * 0.5 / LOOP_HALF[0], (float(h[3]) - float(h[1])) * 0.5 / LOOP_HALF[1])
	loop_m = []
	for p in LOOP:
		loop_m.append([c.x + float(p[0]) * k, c.y + float(p[1]) * k])
	ENTRY = []
	var gates: Array = d.get("gates", [])
	if gates.is_empty():
		return
	var st := Vector2(float(d["start"][0]), float(d["start"][1]))
	var g: Array = gates[0]
	for q in gates:
		if st.distance_to(Vector2(float(q[0]), float(q[1]))) < st.distance_to(Vector2(float(g[0]), float(g[1]))):
			g = q
	var gp := Vector2(float(g[0]), float(g[1]))
	var out := (gp - c).normalized()
	ENTRY = [[gp.x + out.x * ENTRY_OUT, gp.y + out.y * ENTRY_OUT], [gp.x - out.x * ENTRY_IN, gp.y - out.y * ENTRY_IN]]

func _goal(sim: Sim) -> Vector2:
	if sim.course.phase == "won":          # the fight is won: she takes what the boss left, then the portal
		trip = []
		var best := Vector2.INF
		var bd := 700.0
		for L: Array in [sim.pickups.list, sim.gear.drops]:
			for p in L:
				var d := U.pdist(p["x"], p["y"], sim.hero.x, sim.hero.y)
				if d < bd and (p.get("kind", "") != "rune" or sim.runes.can_take(sim)):
					bd = d
					best = Vector2(p["x"], p["y"] + 6.0)
		if best != Vector2.INF and sim.course.t < 25.0:
			return best
		return sim.course.portal if sim.course.portal != Vector2.INF else sim.course.spot
	if not trip.is_empty():
		return trip[0]
	var e := ENTRY.size()
	if leg < e:
		return U.m_to_u(ENTRY[leg][0], ENTRY[leg][1])
	var p: Array = loop_m[(leg - e) % loop_m.size()]
	return U.m_to_u(p[0], p[1])

## The place a boss makes her stand on next (Hazards.tower), the shadow from a glare, away from a gaze; INF: none.
func task_goal(sim: Sim) -> Vector2:
	var next := {}
	var free := Unleashed.bot_goal(sim)
	if free != Vector2.INF:
		return free
	for z in sim.hazards.list:
		var left := float(z["warning"]) - float(z["age"])
		if z["shape"] == "gaze" and left < 0.35 and left > -0.2:
			return Vector2(sim.hero.x * 2.0 - float(z["x"]), sim.hero.y * 2.0 - float(z["y"]))
		if z["shape"] == "glare" and left > -0.2 and left < 1.9:
			var o := Vector2(z["x"], z["y"])
			var her := Vector2(sim.hero.x, sim.hero.y - Hazards.FEET)
			var to := Vector2.INF
			for q: Vector2 in z["covers"]:
				var p := q + (q - o).normalized() * float(z["r"]) * 0.45
				if to == Vector2.INF or her.distance_to(p) < her.distance_to(to):
					to = p
			return to + Vector2(0, Hazards.FEET) if to.distance_to(her) > 8.0 else Vector2.INF
	for z in sim.hazards.list:                             # what she has to run out of: a cage through its gap, a tie straight away
		if z.get("leave", false) and float(z["age"]) < float(z["warning"]) + float(z["active"]):
			var r := maxf(float(z["r"]), float(z["grow_from"]))
			var her := Vector2(sim.hero.x, sim.hero.y - Hazards.FEET)
			if her.distance_to(Vector2(z["x"], z["y"])) > r + 24.0:
				continue
			var a := Hazards.gap_angle(z) if float(z["gap_w"]) > 0.0 else U.pdir(z["x"], z["y"], her.x, her.y)
			return Vector2(float(z["x"]) + U.ldx(r + 70.0, a), float(z["y"]) + U.ldy(r + 70.0, a) + Hazards.FEET)
	var kept := _remembered(sim)
	if kept != Vector2.INF:
		return kept
	for z in sim.hazards.list:                             # a throw: she stands where it does not carry her into harm
		if z["shape"] == "push" and z.has("stand") and float(z["age"]) < float(z["warning"]) and float(z["warning"]) - float(z["age"]) < 2.2:
			var d := U.pdist(z["x"], z["y"], sim.hero.x, sim.hero.y - Hazards.FEET)
			var a := U.pdir(z["x"], z["y"], sim.hero.x, sim.hero.y - Hazards.FEET)
			var want: Vector2 = z["stand"]
			if d < want.x or d > want.y:
				var to := (want.x + want.y) * 0.5
				return Vector2(float(z["x"]) + U.ldx(to, a), maxf(float(z["y"]), float(z["y"]) + U.ldy(to, a)) + Hazards.FEET)
			return Vector2.INF
	for z in sim.hazards.list:
		if z["shape"] == "tower" and float(z["age"]) < float(z["warning"]) and (next.is_empty() or float(z["warning"]) - float(z["age"]) < float(next["warning"]) - float(next["age"])):
			next = z
	if next.is_empty() or Hazards.contains(next, sim.hero.x, sim.hero.y - Hazards.FEET) and U.pdist(sim.hero.x, sim.hero.y, next["x"], float(next["y"]) + Hazards.FEET) < 8.0:
		return Vector2.INF
	return Vector2(next["x"], float(next["y"]) + Hazards.FEET)

## A pattern she was shown before (Hazards "plan"): the nearest place its next blow leaves out, and there she stays.
func _remembered(sim: Sim) -> Vector2:
	var soon := 2.0
	var blow: Array = []
	for z in sim.hazards.list:
		var left := float(z["warning"]) - float(z["age"])
		if not z.get("plan", false) or left < -float(z["active"]) or left > soon + 0.05:
			continue
		if left < soon - 0.05:
			blow = []
			soon = left
		blow.append(z)
	if blow.is_empty():
		return Vector2.INF
	var her := Vector2(sim.hero.x, sim.hero.y - Hazards.FEET)
	for r in range(0, 420, 20):
		for i in (1 if r == 0 else 16):
			var p := her + Vector2(U.ldx(r, i * 22.5), U.ldy(r, i * 22.5))
			if not blow.any(func(z: Dictionary) -> bool: return Hazards.threatens(z, p.x, p.y + Hazards.FEET, 9.0, 14.0)) and Form.open(sim, p.x, p.y, 16.0):
				return p + Vector2(0, Hazards.FEET)
	return Vector2.INF

func _next() -> void:
	hold = STAY
	stuck = 0
	best_d = 1.0e9
	if not trip.is_empty():
		trip.pop_front()
		return
	leg += 1
	places += 1

func input(sim: Sim) -> Dictionary:
	if loop_m.is_empty():
		_ways(sim)
	steps += 1
	var out := {}
	var hero := sim.hero
	if not sim.progress.choice.is_empty():
		if answers:
			out["choose"] = sim.runes.bot_card(sim)
		return out
	if sim.story.telling():
		return {"answer": ""} if answers else out        # it has no name
	if sim.life_lost:
		if answers:
			out["confirm"] = true
		return out
	# roll out of a heavy strike that is about to fall, or out of an area that is about to hit
	if hero.dodge_cooldown <= 0.0 and hero.motion == Hero.GROUNDED:
		var away := -1.0
		for id in sim.horde.heavies:
			var S: Dictionary = sim.horde.heavies[id]
			if int(S["stage"]) == 0 and float(S["t"]) >= float(S["wind"]) - 0.12 and U.pdist(S["x"], S["y"], hero.x, hero.y) <= float(S["r"]) + 14.0:
				away = U.pdir(hero.x, hero.y, S["x"], S["y"])       # through the blow: a perfect dodge
		if away < 0.0:
			for z in sim.hazards.list:
				if z["hit_once"] and Hazards.threatens(z, hero.x, hero.y, 0.14, 6.0) and float(z["warning"]) - float(z["age"]) > -0.05:
					away = U.pdir(z["x"], z["y"] + 10.0, hero.x, hero.y) if U.pdist(z["x"], z["y"] + 10.0, hero.x, hero.y) > 4.0 else hero.facing
		# pressed by a crowd: roll on toward the next place
		if away < 0.0 and hero.hp < hero.max_hp * 0.75 and sim.horde.in_radius(hero.x, hero.y, 40.0).size() >= 4:
			var g := _goal(sim)
			away = U.pdir(hero.x, hero.y, g.x, g.y)
			hold = 0
		if away >= 0.0:
			return {"mx": U.ldx(1.0, away), "my": U.ldy(1.0, away), "dodge": true}
	# a jump with a dive now and then
	if hero.motion == Hero.GROUNDED and hero.dodge_timer <= 0.0:
		jump_in -= 1
		if jump_in <= 0:
			jump_in = 900 + (steps % 7) * 60
			dive_in = 14 if places % 2 == 0 else -1
			out["jump"] = true
	elif hero.motion == Hero.RISING or hero.motion == Hero.FALLING:
		if dive_in >= 0:
			dive_in -= 1
			if dive_in < 0:
				out["jump"] = true
	var task := task_goal(sim)
	if task != Vector2.INF:
		out["mx"] = task.x - hero.x
		out["my"] = task.y - hero.y
		return out
	for p in sim.pickups.list:
		if p["kind"] in ["chest", "rune"] and U.pdist(p["x"], p["y"], hero.x, hero.y) < 360.0 and (p["kind"] == "chest" or sim.runes.can_take(sim)):
			out["mx"] = float(p["x"]) - hero.x
			out["my"] = float(p["y"]) - hero.y
			return out
	if sim.hero.klass == "mage":
		var back := _away(sim)
		if back != Vector2.ZERO:
			var g := _goal(sim)
			if sim.gen_on:
				g = _toward(sim, g)
			var pull := Vector2(g.x - hero.x, g.y - hero.y).normalized()
			var dir := (back + pull * KITE_PULL).normalized()
			if U.pdist(hero.x, hero.y, _goal(sim).x, _goal(sim).y) < 40.0:
				_next()
			out["mx"] = dir.x
			out["my"] = dir.y
			return out
	if sim.course.phase == "won":          # from find to find and through the portal, without a stay
		hold = 0
		var want := _goal(sim)
		var next := _toward(sim, want) if sim.gen_on else want
		if sim.gen_on and _field[_cell(sim.nav, hero.x, hero.y)] in range(0, 4):
			next = want                    # near the goal the field leads her round her own cell: straight on
		out["mx"] = next.x - hero.x
		out["my"] = next.y - hero.y
		return out
	if sim.course.held_up and not sim.bosses.list.is_empty():      # a miniboss holds the jump up: she stays at it
		hold = 0
		var b: Dictionary = sim.bosses.list[0]
		var at := Vector2(b["x"], b["y"])
		var off := U.pdist(hero.x, hero.y, at.x, at.y)
		if off > 90.0:
			if sim.gen_on and off > 300.0:             # the field is dear: a new one once a second at most
				if steps - _hunt_n >= 60 and U.pdist(_hunt.x, _hunt.y, at.x, at.y) > 120.0:
					_hunt = at
					_hunt_n = steps
				at = _toward(sim, _hunt)
			out["mx"] = at.x - hero.x
			out["my"] = at.y - hero.y
		return out
	if hold > 0:
		hold -= 1
		return out
	var goal := _goal(sim)
	var d := U.pdist(hero.x, hero.y, goal.x, goal.y)
	var to := goal
	if sim.gen_on and d >= 18.0:
		to = _toward(sim, goal)
		var own := _field[_cell(sim.nav, hero.x, hero.y)]
		if own > 1:
			d = own * Nav.CELL         # the length of the way, not of the line: walking round a wall is no standstill
	if d < 18.0:
		_next()
		# a trip out of the hall and back through the nearest gate
		if trip.is_empty() and leg >= ENTRY.size() and places % TRIP_EVERY == 0 and places != tripped_at and not sim.map.gates.is_empty() \
				and sim.course.phase == "open":
			tripped_at = places
			var bg: Array = sim.map.gates[0]
			for g in sim.map.gates:
				if U.pdist(g[0], g[1], hero.x, hero.y) < U.pdist(bg[0], bg[1], hero.x, hero.y):
					bg = g
			var c := sim.map.hall.get_center()
			var o := Vector2(bg[0] - c.x, bg[1] - c.y).normalized()
			trip = [Vector2(bg[0], bg[1]) - o * 60.0, Vector2(bg[0], bg[1]) + o * 250.0, Vector2(bg[0], bg[1]) - o * 60.0]
		return out
	# held up (a pillar, a crowd): go on to the next place
	if d < best_d - 4.0:
		best_d = d
		stuck = 0
	else:
		stuck += 1
		if stuck > 240:
			_next()
			return out
	out["mx"] = to.x - hero.x
	out["my"] = to.y - hero.y
	return out

static func _cell(N: Nav, x: float, y: float) -> int:
	return clampi(int((y - 6.0) / Nav.CELL), 0, N.rows - 1) * N.cols + clampi(int(x / Nav.CELL), 0, N.cols - 1)

## The point to walk to on the way to goal: two cells down the field of steps from her cell, built breadth first over
## the whole map when the goal moves to another cell. Where the field does not reach (or she is next to the goal),
## the goal itself.
func _toward(sim: Sim, goal: Vector2) -> Vector2:
	var N: Nav = sim.nav
	var cols := N.cols
	var g := _cell(N, goal.x, goal.y)
	if g != _field_goal or _field.size() != cols * N.rows:
		_field_goal = g
		_field = PackedInt32Array()
		_field.resize(cols * N.rows)
		_field.fill(-1)
		var q := PackedInt32Array([g])
		_field[g] = 0
		var qi := 0
		while qi < q.size():
			var k := q[qi]
			qi += 1
			var c := k % cols
			for nb in [k - 1 if c > 0 else -1, k + 1 if c < cols - 1 else -1, k - cols, k + cols]:
				if nb >= 0 and nb < _field.size() and _field[nb] < 0 and N.block[nb] == 0:
					_field[nb] = _field[k] + 1
					q.append(nb)
	var at := _cell(N, sim.hero.x, sim.hero.y)
	if _field[at] <= 1:
		return goal
	for rep in 2:
		var best := at
		for j in range(-1, 2):
			for i in range(-1, 2):
				@warning_ignore("integer_division")
				var r := at / cols
				var c := at % cols
				if (i == 0 and j == 0) or c + i < 0 or c + i >= cols or r + j < 0 or r + j >= N.rows:
					continue
				var nn := (r + j) * cols + c + i
				if _field[nn] < 0 or _field[nn] >= _field[best]:
					continue
				if i != 0 and j != 0 and (N.block[r * cols + c + i] == 1 or N.block[(r + j) * cols + c] == 1):
					continue           # never across a corner
				best = nn
		if best == at or _field[best] == 0:
			break
		at = best
	@warning_ignore("integer_division")
	return Vector2((at % cols + 0.5) * Nav.CELL, (at / cols + 0.5) * Nav.CELL + 6.0)

## The direction away from the enemies near her (the nearer one counts more); zero when nobody is near.
func _away(sim: Sim) -> Vector2:
	var H := sim.horde
	var sum := Vector2.ZERO
	for i in H.in_radius(sim.hero.x, sim.hero.y, KITE_R):
		var v := Vector2(sim.hero.x - H.x[i], sim.hero.y - H.y[i])
		sum += v / maxf(100.0, v.length_squared())
	return sum.normalized()
