class_name Population
extends RefCounted
## How many enemies there are and where they come from (population_step, horde_inflow, horde_event_* of the GameMaker
## version). Every fifth of a second: the wanted size follows the minute, a steady inflow keeps the horde streaming
## in from the edges of the picture, stragglers far behind come back in front of the hero, and every minute and a
## half a horde event arrives: a ring, a wall or a pack of scouts; every two and a half minutes a swarm. While the level
## closes (Course.population) capped waves take the place of the inflow (population_wave_step).
##
## The horde walks in troops (user 24.12.2026: "man findet keine Luecken"; not in the GameMaker version). What flows in
## comes as a whole troop at one place outside the picture, most troops from the front, a direction that wanders round
## her, so the other side stays open for a while. A troop stays together and keeps a lane to the troop beside it
## (_formation), so the ground between troops stays free and she can slip through. Warriors and guards walk in
## troops; scouts run alone (but for the pack of a horde event), as do the creatures of the forest. The amount that
## flows in per second is the old one. Now and then a troop is a blue or a yellow pack (FoePacks).

const TICK := 0.2
const TIMES := [0.0, 60.0, 180.0, 300.0, 600.0, 1200.0, 1800.0]
const COUNTS := [36.0, 60.0, 90.0, 130.0, 180.0, 220.0, 260.0]   # user 25.12.2026: half as many at the start (before: 72, 108, 140, 200, 240, 250, 260)
const CAP := 300
const VISIBLE_SHARE := 0.6
const NEAR_MARGIN := 150.0
const FAR_MARGIN := 650.0
const INFLOW_SECONDS := 12.0      # the whole horde streams in anew in this time
const INFLOW_MAX := 12
const KILL_FOLLOW := 0.1
const KILL_SECONDS := 6.0
const KILL_MAX_SHARE := 0.5
const EVENT_FIRST := 75.0
const EVENT_EVERY := 90.0
const EVENT_JITTER := 20.0
const EVENT_KINDS: Array[String] = ["ring", "wall", "pack"]
const EVENT_SIZE := {"ring": [20.0, 60.0], "wall": [16.0, 48.0], "pack": [12.0, 30.0]}
const SWARM_EVERY := 150.0
const SWARM_SIZE := [40.0, 110.0]
const TROOP_SIZE := [7.0, 16.0]   # members of a troop of the inflow at the start and from minute 25 (each 25 % more or less)
const TROOP_SPACING := 32.0       # its members appear about this far apart (each up to TROOP_SCATTER off its place)
const TROOP_SCATTER := 7.0
const TROOP_LANE := 70.0          # free ground two troops keep between each other
const TROOP_LANE_K := 0.6         # share of their pace troops that stand too close are steered apart with
const TROOP_HOLD_K := 0.3         # share of its pace a member that strays sideways is steered back with (no more than
                                  # the horde's own spacing pushes: a troop holds together without standing in each other)
const TROOP_RING := 7             # members of one troop of a ring or a wall (the swarm: twice as many, in two rows)
const FRONT_SPREAD := 65.0        # troops appear up to this far either side of the front (degrees)
const FRONT_HOLD := [14.0, 22.0]  # seconds the front stays where it is
const FRONT_TURN := [70.0, 150.0] # degrees it wanders on then, to either side

var tick_t := 0.0
var acc := 0.0
var kill_rate := 0.0
var kills_seen := 0
var event_t := EVENT_FIRST
var event_n := 0
var swarm_t := SWARM_EVERY
var minimum := 0
var alive := 0
var nearby := 0
var visible := 0
var on := true
var hold := false                 # a main boss fights: no horde comes (K79)
var events_fired := 0
var swarms_fired := 0
var front := 0.0                  # the direction most troops come from (degrees as U.pdir: 0 east, 90 north)
var front_t := 0.0
var troop_next := 0               # the number of the troop made last
var troop_size := 0               # members the next troop of the inflow waits for
var troops := {}                  # number -> [x, y, members, radius, push, tangent x, tangent y] of every troop (each tick)

func setup(sim) -> void:
	event_n = sim.rng.randi_range(0, 2)
	front = sim.rng.randf() * 360.0
	front_t = sim.rng.randf_range(FRONT_HOLD[0], FRONT_HOLD[1])

static func profile(t: float) -> float:
	var n := TIMES.size()
	if t >= TIMES[n - 1]:
		return COUNTS[n - 1]
	for i in range(1, n):
		if t <= TIMES[i]:
			return lerpf(COUNTS[i - 1], COUNTS[i], (t - TIMES[i - 1]) / (TIMES[i] - TIMES[i - 1]))
	return COUNTS[n - 1]

func step(sim) -> void:
	if not on or hold:
		return
	tick_t += U.DT
	if tick_t < TICK:
		return
	tick_t -= TICK
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var t: float = sim.time
	sim.set_multipliers()
	minimum = U.gm_round(profile(t))
	var view := U.view_rect(hero.x, hero.y)
	var near_r := view.grow(NEAR_MARGIN)
	var far_r := view.grow(FAR_MARGIN)
	# stragglers far behind the picture come back ahead of the hero, together as one troop (at most eight per tick)
	# a blue pack comes back by itself, a yellow one stays with its leader and walks after her as it does
	var back := PackedInt32Array()
	var of := -1
	var i := H.count - 1
	while i >= 0 and back.size() < (8 if of <= 0 else FoePacks.BLUE_SIZE[1]):
		if H.hp[i] > 0.0 and H.flags[i] & (Horde.F_ELITE | Horde.F_BOSS | Horde.F_MINION | Horde.F_REST) == 0 and not far_r.has_point(Vector2(H.x[i], H.y[i])):
			if (of < 0 or H.pack[i] == of) and sim.foe_packs.sort_of(H.pack[i]) != FoePacks.YELLOW:
				of = H.pack[i]
				back.append(i)
		i -= 1
	if not back.is_empty():
		var c := _place(sim, view, back.size(), hero.facing, 50.0)
		var id := _new_troop(c, back.size()) if c.x >= 0.0 else 0
		var turn: float = sim.rng.randf() * 360.0
		for k in back.size():                     # from the end of the list on: a drop moves only what came before
			var b := back[k]
			if c.x < 0.0:
				H.drop(b)
				continue
			var p := _spot(c, k, turn)
			if not sim.map.spawn_ok(p.x, p.y):
				p = c
			H.x[b] = p.x
			H.y[b] = p.y
			H.vx[b] = 0.0
			H.vy[b] = 0.0
			H.nav_t[b] = 0.0
			H.nav_dir[b] = -1.0
			H.lane_x[b] = 0.0
			H.lane_y[b] = 0.0
			H.troop[b] = 0
			_join(H, b, id)
	alive = 0
	nearby = 0
	visible = 0
	for j in H.count:
		if H.hp[j] <= 0.0:
			continue
		alive += 1
		var q := Vector2(H.x[j], H.y[j])
		if near_r.has_point(q):
			nearby += 1
			if view.has_point(q):
				visible += 1
	# kills raise the wanted size for a while
	var fresh: int = sim.kills - kills_seen
	kills_seen = sim.kills
	kill_rate = lerpf(kill_rate, fresh / TICK, KILL_FOLLOW)
	front_t -= TICK
	if front_t <= 0.0:
		front_t = sim.rng.randf_range(FRONT_HOLD[0], FRONT_HOLD[1])
		front = fposmod(front + sim.rng.randf_range(FRONT_TURN[0], FRONT_TURN[1]) * (1.0 if sim.rng.randi_range(0, 1) == 0 else -1.0), 360.0)
	_formation(sim)
	var enc: Dictionary = sim.mev.population(sim)    # an arena of a generated map first (population_encounter)
	if enc.is_empty():
		enc = sim.course.population(sim)
	if not enc.is_empty():
		_waves(sim, view, enc)
	else:
		_inflow(sim, view)
	# horde events
	event_t -= TICK
	if event_t <= 0.0:
		event_t = EVENT_EVERY + sim.rng.randf_range(-EVENT_JITTER, EVENT_JITTER)
		var kind: String = EVENT_KINDS[event_n % 3]
		event_n += 1
		var size: Array = EVENT_SIZE[kind]
		_event(sim, view, kind, mini(U.gm_round(lerpf(size[0], size[1], clampf(t / 1500.0, 0.0, 1.0))), maxi(0, CAP - H.count)))
	swarm_t -= TICK
	if swarm_t <= 0.0:
		swarm_t = SWARM_EVERY
		_event(sim, view, "swarm", mini(U.gm_round(lerpf(SWARM_SIZE[0], SWARM_SIZE[1], clampf(t / 1500.0, 0.0, 1.0))), maxi(0, CAP - H.count)))
	H.refresh_guards()

## The steady refill and inflow of the open level: the same amount per second as ever, but it is saved up until a
## whole troop is due, which then appears at one place outside the picture.
func _inflow(sim, view: Rect2) -> void:
	var bonus: int = U.gm_round(minf(minimum * KILL_MAX_SHARE, kill_rate * KILL_SECONDS))
	# floor in the picture: fewer than visible_floor in sight raise the wanted size by the gap
	var visible_floor := int(floorf(minimum * VISIBLE_SHARE))
	var low := visible < visible_floor
	var wanted := mini(CAP, minimum + maxi(0, visible_floor - visible) + bonus)
	var room := maxi(0, CAP - alive)
	var budget := mini(1 if low else 0, mini(maxi(0, wanted - nearby), room))
	if troop_size <= 0:
		troop_size = _troop_size(sim)
	# steady inflow: the horde streams in from the edges even when it is full
	acc = minf(acc + minimum / INFLOW_SECONDS * TICK + budget, troop_size + float(INFLOW_MAX))
	for n in 3:
		var size := mini(troop_size, room)
		if acc < troop_size or size < mini(troop_size, 4):
			break
		var sort: int = sim.foe_packs.due(sim)       # now and then this troop is a blue or a yellow pack
		var made: int = sim.foe_packs.bring(sim, view, sort, front, FRONT_SPREAD, room) if sort != 0 else _troop(sim, view, size, front, FRONT_SPREAD)
		if made <= 0:
			break
		acc -= made
		room -= made
		troop_size = _troop_size(sim)

## Members of the next troop of the inflow: larger as the run goes on.
func _troop_size(sim) -> int:
	return maxi(3, U.gm_round(lerpf(TROOP_SIZE[0], TROOP_SIZE[1], clampf(sim.time / 1500.0, 0.0, 1.0)) * sim.rng.randf_range(0.75, 1.25)))

## The ground a troop of n covers: the radius of the round heap its members appear in.
static func troop_radius(n: int) -> float:
	return TROOP_SPACING * 0.525 * sqrt(maxf(1.0, n))

## The k-th place in the heap round c: a spiral of even spacing (turn: where it starts, degrees).
static func _spot(c: Vector2, k: int, turn: float) -> Vector2:
	var r := TROOP_SPACING * 0.525 * sqrt(k + 0.5)
	var a := deg_to_rad(turn + k * 137.508)
	return c + Vector2(cos(a), sin(a)) * r

## The middle of a troop of radius r that stands just outside the picture in direction a from her (degrees as U.pdir).
func troop_point(sim, view: Rect2, a: float, r: float) -> Vector2:
	var hero: Hero = sim.hero
	var cx := cos(deg_to_rad(a))
	var cy := -sin(deg_to_rad(a))
	var t := 1.0e9
	var k := 1.0                                 # how squarely the way out meets the edge it crosses
	if absf(cx) > 0.0001:
		var tx := ((view.end.x if cx > 0.0 else view.position.x) - hero.x) / cx
		if tx < t:
			t = tx
			k = absf(cx)
	if absf(cy) > 0.0001:
		var ty := ((view.end.y if cy > 0.0 else view.position.y) - hero.y) / cy
		if ty < t:
			t = ty
			k = absf(cy)
	t += (r + 30.0) / maxf(0.35, k)              # the whole heap lies outside that edge
	return Vector2(hero.x + cx * t, hero.y + cy * t)

## Free ground round c: the distance to the rim of the nearest troop.
func _free(c: Vector2) -> float:
	var free := 1.0e9
	for T in troops.values():
		free = minf(free, U.pdist(c.x, c.y, T[0], T[1]) - float(T[3]))
	return free

## Where a troop of n appears: outside the picture within `spread` degrees of the direction `mid`, at the freest of
## a few places; all round her when that side is closed (the edge of the level, a wall). (-1, -1): nowhere.
func _place(sim, view: Rect2, n: int, mid: float, spread: float) -> Vector2:
	var r := troop_radius(n)
	var best := Vector2(-1, -1)
	var best_free := -1.0e9
	for tries in 12:
		if tries == 5 and best.x >= 0.0:
			break
		var a: float = mid + sim.rng.randf_range(-spread, spread) if tries < 5 else sim.rng.randf() * 360.0
		var c := troop_point(sim, view, a, r)
		if not sim.map.spawn_ok(c.x, c.y):
			continue
		var free := _free(c)
		if free > best_free:
			best = c
			best_free = free
		if free >= r + TROOP_LANE:
			break
	return best

## A new troop of n round c is noted at once, so the next one of this tick keeps off it. Returns its number.
func _new_troop(c: Vector2, n: int) -> int:
	troop_next += 1
	troops[troop_next] = [c.x, c.y, n, troop_radius(n), 0.0, 0.0, 0.0]
	return troop_next

## Enemy i walks in troop id: warriors and guards (pack: scouts too); an elite and a creature of the forest walk alone.
func _join(H: Horde, i: int, id: int, pack: bool = false) -> void:
	var kd := H.kind[i]
	if id > 0 and H.flags[i] & Horde.F_ELITE == 0 and (kd == Horde.K_WARRIOR or kd == Horde.K_GUARD or (pack and kd == Horde.K_SCOUT)):
		H.troop[i] = id

## A troop of n of the usual mix appears outside the picture (_place). Returns how many came.
func _troop(sim, view: Rect2, n: int, mid: float, spread: float) -> int:
	var H: Horde = sim.horde
	var c := _place(sim, view, n, mid, spread)
	if c.x < 0.0:
		return 0
	var id := _new_troop(c, n)
	var keep := view.grow(18.0)
	var turn: float = sim.rng.randf() * 360.0
	var made := 0
	for k in n:
		var p := _spot(c, k, turn) + Vector2(sim.rng.randf_range(-TROOP_SCATTER, TROOP_SCATTER), sim.rng.randf_range(-TROOP_SCATTER, TROOP_SCATTER))
		if sim.map.spawn_ok(p.x, p.y) and not keep.has_point(p):
			_join(H, H.spawn(sim, p.x, p.y), id)
			made += 1
	return made

## Every tick: where each troop stands and what steers its members sideways (Horde.lane_x, lane_y; Horde._pursue adds
## it to the way to her). Seen from her, a troop that stands too close beside another is steered away from it, so a
## lane of TROOP_LANE stays between them; troops behind each other are left alone. A member that strays further
## sideways than its troop is wide is steered back, so a troop does not flow round her. Nothing changes how fast
## anybody comes nearer.
func _formation(sim) -> void:
	var H: Horde = sim.horde
	var hx: float = sim.hero.x
	var hy: float = sim.hero.y
	troops.clear()
	for i in H.count:
		var id := H.troop[i]
		if id == 0 or H.hp[i] <= 0.0:
			continue
		var T = troops.get(id)
		if T == null:
			troops[id] = [H.x[i], H.y[i], 1, 0.0, 0.0, 0.0, 0.0]
		else:
			T[0] += H.x[i]
			T[1] += H.y[i]
			T[2] += 1
	var list: Array = troops.values()
	for T in list:
		var n: int = T[2]
		T[0] /= n
		T[1] /= n
		T[3] = troop_radius(n)
		var ax: float = T[0] - hx
		var ay: float = T[1] - hy
		var d := sqrt(ax * ax + ay * ay)
		if d > 24.0:                              # a troop that stands on her has no side
			T[5] = -ay / d
			T[6] = ax / d
	for a in list.size():
		var A: Array = list[a]
		for b in range(a + 1, list.size()):
			var B: Array = list[b]
			var dx: float = A[0] - B[0]
			var dy: float = A[1] - B[1]
			var reach: float = A[3] + B[3] + TROOP_LANE
			if absf(dx) >= reach or absf(dy) >= reach:
				continue
			var d2 := sqrt(dx * dx + dy * dy)
			if d2 >= reach or d2 < 0.01:
				continue
			var w := minf(1.0, (reach - d2) / TROOP_LANE)
			A[4] += (dx * A[5] + dy * A[6]) / d2 * w
			B[4] -= (dx * B[5] + dy * B[6]) / d2 * w
	for i in H.count:
		var id := H.troop[i]
		if id == 0:
			continue
		var T = troops.get(id)
		if T == null:
			continue
		var off: float = (H.x[i] - T[0]) * T[5] + (H.y[i] - T[1]) * T[6]
		var half: float = maxf(TROOP_SPACING * 1.5, T[3] * 1.3)
		var steer: float = T[4] * TROOP_LANE_K
		if absf(off) > half:
			steer -= signf(off) * minf(1.0, (absf(off) - half) / TROOP_SPACING) * TROOP_HOLD_K
		steer = clampf(steer, -Horde.TROOP_STEER, Horde.TROOP_STEER)
		H.lane_x[i] = T[5] * steer
		H.lane_y[i] = T[6] * steer

## Waves of a closing level (population_wave_step): no steady refill; at most cap enemies live (the share of the
## level's stock), a new wave only when the field has thinned out to a third of it and the pause since the last is
## over. Enemies that wait outside the view while the field is over the cap go without drops, so the horde of the open
## level does not pile up in the boss place; no spawn point lies near the line between her and the boss.
func _waves(sim, view: Rect2, enc: Dictionary) -> void:
	var C: Course = sim.course
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	C.wave_pause = maxf(0.0, C.wave_pause - TICK)
	var cap := mini(CAP, U.gm_round(minimum * float(enc["share"])))
	C.wave_cap = cap
	var v := view.grow(90.0)
	var live := alive
	var gone := 0
	var i := H.count - 1
	while i >= 0 and live - gone > cap and gone < 10:
		if H.hp[i] > 0.0 and H.flags[i] & (Horde.F_ELITE | Horde.F_BOSS | Horde.F_MINION | Horde.F_REST) == 0 and not v.has_point(Vector2(H.x[i], H.y[i])):
			H.drop(i)
			gone += 1
		i -= 1
	live -= gone
	if cap <= 0 or C.wave_pause > 0.0 or live > cap * 0.34:
		return
	var guard: Dictionary = enc["guard"]
	var side: int = sim.rng.randi_range(0, 3)
	var anchor: float = sim.rng.randf_range(0.12, 0.88)
	var made := 0
	var id := 0                                  # those that come at one place are a troop
	var sort: int = sim.foe_packs.due(sim)       # the first of them are a blue or a yellow pack, if one is due
	var who: Array = []
	var size: int = sim.foe_packs.size_of(sim, sort) if sort != 0 else 0
	var kd: int = sim.foe_packs.kind_of(sim) if sort != 0 else 0
	for n in cap - live:
		var p := Vector2(-1, -1)
		for tries in 16:
			p = spawn_point(sim, view, side, clampf(anchor + sim.rng.randf_range(-0.12, 0.12), 0.03, 0.97))
			if p.x >= 0.0 and enc["court"] and not C.in_court(p.x, p.y):
				p = Vector2(-1, -1)
			if p.x >= 0.0 and not guard.is_empty() and seg_dist(p, Vector2(hero.x, hero.y), Vector2(guard["x"], guard["y"])) < float(enc["clear"]):
				p = Vector2(-1, -1)
			if p.x >= 0.0:
				break
			side = (side + 1) % 4
			anchor = sim.rng.randf_range(0.1, 0.9)
		if p.x >= 0.0:
			if id == 0:
				id = _new_troop(p, 1)
			var k := H.spawn_kind(sim, p.x, p.y, kd) if who.size() < size else H.spawn(sim, p.x, p.y)
			_join(H, k, id)
			made += 1
			if who.size() < size:
				who.append(k)
				if who.size() < size:
					continue                     # a pack comes at one place
		if sim.rng.randi_range(0, 3) == 0:
			side = (side + 1 + sim.rng.randi_range(0, 1)) % 4
			anchor = sim.rng.randf_range(0.1, 0.9)
			id = 0
	if who.size() >= 3:
		sim.foe_packs.make(sim, who, sort)
	if made > 0:
		C.wave_pause = float(enc["pause"])
		C.waves += 1

## Distance of p from the segment a-b (boss_point_segment_distance).
static func seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 0.0001:
		return p.distance_to(a)
	return p.distance_to(a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0))

## A place on one side of the picture, just outside it (population_spawn_point). side: 0 top, 1 right, 2 bottom, 3 left.
## Returns (-1, -1) when the place is outside the level, too near to the hero or blocked.
func spawn_point(sim, view: Rect2, side: int, offset: float) -> Vector2:
	var margin: float = sim.rng.randf_range(24.0, 42.0)
	var px := 0.0
	var py := 0.0
	match side:
		0:
			px = lerpf(view.position.x, view.end.x, offset)
			py = view.position.y - margin
		1:
			px = view.end.x + margin
			py = lerpf(view.position.y, view.end.y, offset)
		2:
			px = lerpf(view.position.x, view.end.x, offset)
			py = view.end.y + margin
		_:
			px = view.position.x - margin
			py = lerpf(view.position.y, view.end.y, offset)
	var play: Rect2 = sim.map.play
	if px < play.position.x + 18.0 or py < play.position.y + 18.0 or px > play.end.x - 18.0 or py > play.end.y - 18.0:
		return Vector2(-1, -1)
	if U.pdist(px, py, sim.hero.x, sim.hero.y) < 190.0 or sim.map.blocked(px, py - 6.0, 12.0):
		return Vector2(-1, -1)
	return Vector2(px, py)

## A horde event: a ring of troops around the picture with one side left open, a wall of troops on one side, a pack
## of scouts at one point, or the swarm (a ring of larger troops, two rows deep). Between the troops of a ring or a
## wall lanes stay free. Points outside the level or in an obstacle are left out.
func _event(sim, view: Rect2, kind: String, n: int) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	if n <= 0:
		return
	var made := 0
	match kind:
		"ring", "swarm":
			var far := 0.0
			for c in [view.position, Vector2(view.end.x, view.position.y), view.end, Vector2(view.position.x, view.end.y)]:
				far = maxf(far, U.pdist(hero.x, hero.y, c.x, c.y))
			var radius := 36.0 + far
			var start: float = sim.rng.randf() * 360.0
			var rows := 2 if kind == "swarm" else 1
			var groups := maxi(1, int(ceilf(n / float(TROOP_RING * rows))))
			var arc := 300.0 / groups                      # degrees of the ring a troop has, its lane included
			var k := 0
			for g in groups:
				@warning_ignore("integer_division")
				var members := (n - k) / (groups - g)
				k += members
				var cols := int(ceilf(members / float(rows)))
				var gap := minf(arc * 0.6 / maxf(1.0, cols - 1.0), rad_to_deg(TROOP_SPACING / radius))
				var mid := start + 60.0 + arc * (g + 0.5)
				var id := _new_troop(Vector2(hero.x + U.ldx(radius, mid), hero.y + U.ldy(radius, mid)), members)
				for j in members:
					@warning_ignore("integer_division")
					var a := mid + (j / rows - (cols - 1) * 0.5) * gap
					var rr: float = radius + (j % rows) * 36.0 + sim.rng.randf_range(-TROOP_SCATTER, TROOP_SCATTER)
					var px := hero.x + U.ldx(rr, a)
					var py := hero.y + U.ldy(rr, a)
					if sim.map.spawn_ok(px, py):
						_join(H, H.spawn(sim, px, py), id)
						made += 1
		"wall":
			var side: int = sim.rng.randi_range(0, 3)
			var groups2 := maxi(1, int(ceilf(n / float(TROOP_RING + 1))))
			var k2 := 0
			for g in groups2:
				@warning_ignore("integer_division")
				var members2 := (n - k2) / (groups2 - g)
				k2 += members2
				var f := (g + 0.5) / groups2
				var out := 30.0 + troop_radius(members2)
				var c2 := Vector2.ZERO
				match side:
					0:
						c2 = Vector2(lerpf(view.position.x - 40.0, view.end.x + 40.0, f), view.position.y - out)
					1:
						c2 = Vector2(view.end.x + out, lerpf(view.position.y - 40.0, view.end.y + 40.0, f))
					2:
						c2 = Vector2(lerpf(view.position.x - 40.0, view.end.x + 40.0, f), view.end.y + out)
					_:
						c2 = Vector2(view.position.x - out, lerpf(view.position.y - 40.0, view.end.y + 40.0, f))
				var id2 := _new_troop(c2, members2)
				var turn: float = sim.rng.randf() * 360.0
				for j in members2:
					var p := _spot(c2, j, turn) + Vector2(sim.rng.randf_range(-TROOP_SCATTER, TROOP_SCATTER), sim.rng.randf_range(-TROOP_SCATTER, TROOP_SCATTER))
					if sim.map.spawn_ok(p.x, p.y):
						_join(H, H.spawn(sim, p.x, p.y), id2)
						made += 1
		"pack":
			var side2: int = sim.rng.randi_range(0, 3)
			var c := Vector2(-1, -1)
			for tries in 8:
				c = spawn_point(sim, view, side2, sim.rng.randf_range(0.3, 0.7))
				if c.x >= 0.0:
					break
				side2 = (side2 + 1) % 4
			if c.x >= 0.0:
				var ox: float = [0.0, 40.0, 0.0, -40.0][side2]
				var oy: float = [-40.0, 0.0, 40.0, 0.0][side2]
				var id3 := _new_troop(c + Vector2(ox, oy), n)
				for k3 in n:
					var px3: float = c.x + ox + sim.rng.randf_range(-46.0, 46.0)
					var py3: float = c.y + oy + sim.rng.randf_range(-46.0, 46.0)
					if sim.map.spawn_ok(px3, py3):
						_join(H, H.spawn(sim, px3, py3, "scout"), id3, true)
						made += 1
	if kind == "swarm":
		swarms_fired += 1
	else:
		events_fired += 1
	sim.emit({"t": "horde_event", "kind": kind, "n": made})
