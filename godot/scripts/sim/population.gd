class_name Population
extends RefCounted
## How many enemies there are and where they come from (population_step, horde_inflow, horde_event_* of the GameMaker
## version). Every fifth of a second: the wanted size follows the minute, a steady inflow keeps the horde streaming
## in from the edges of the picture, stragglers far behind come back in front of the hero, and every minute and a
## half a horde event arrives: a ring, a wall or a pack of scouts; every two and a half minutes a swarm. While the level
## closes (Course.population) capped waves take the place of the inflow (population_wave_step).

const TICK := 0.2
const TIMES := [0.0, 60.0, 180.0, 300.0, 600.0, 1200.0, 1800.0]
const COUNTS := [72.0, 108.0, 140.0, 200.0, 240.0, 250.0, 260.0]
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

func setup(sim) -> void:
	event_n = sim.rng.randi_range(0, 2)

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
	# stragglers far behind the picture come back at the edge ahead of the hero (at most eight per tick)
	var moved := 0
	var ahead: int = [1, 0, 3, 2][int(roundf(fposmod(hero.facing, 360.0) / 90.0)) % 4]
	var i := H.count - 1
	while i >= 0 and moved < 8:
		if H.hp[i] > 0.0 and H.flags[i] & (Horde.F_ELITE | Horde.F_BOSS | Horde.F_MINION | Horde.F_REST) == 0 and not far_r.has_point(Vector2(H.x[i], H.y[i])):
			var p := spawn_point(sim, view, ahead, sim.rng.randf_range(0.15, 0.85))
			if p.x >= 0.0:
				H.x[i] = p.x
				H.y[i] = p.y
				H.vx[i] = 0.0
				H.vy[i] = 0.0
				H.nav_t[i] = 0.0
				H.nav_dir[i] = -1.0
			else:
				H.drop(i)
			moved += 1
		i -= 1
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

## The steady refill and inflow of the open level.
func _inflow(sim, view: Rect2) -> void:
	var H: Horde = sim.horde
	var bonus: int = U.gm_round(minf(minimum * KILL_MAX_SHARE, kill_rate * KILL_SECONDS))
	# floor in the picture: fewer than visible_floor in sight raise the wanted size by the gap
	var visible_floor := int(floorf(minimum * VISIBLE_SHARE))
	var low := visible < visible_floor
	var wanted := mini(CAP, minimum + maxi(0, visible_floor - visible) + bonus)
	var budget := mini(1 if low else 0, mini(maxi(0, wanted - nearby), maxi(0, CAP - alive)))
	# steady inflow: the horde streams in from the edges even when it is full
	acc = minf(acc + minimum / INFLOW_SECONDS * TICK, float(INFLOW_MAX))
	var flow := int(floorf(acc))
	acc -= flow
	var total := maxi(budget, mini(INFLOW_MAX, mini(budget + flow, maxi(0, CAP - alive))))
	if total > 0:
		var side: int = sim.rng.randi_range(0, 3)
		var anchor: float = sim.rng.randf_range(0.12, 0.88)
		for n in total:
			var p2 := Vector2(-1, -1)
			for tries in 12:
				p2 = spawn_point(sim, view, side, clampf(anchor + sim.rng.randf_range(-0.1, 0.1), 0.03, 0.97))
				if p2.x >= 0.0:
					break
				side = (side + 1) % 4
			if p2.x >= 0.0:
				H.spawn(sim, p2.x, p2.y)
			if sim.rng.randi_range(0, 2) == 0:
				side = (side + 1 + sim.rng.randi_range(0, 1)) % 4
				anchor = sim.rng.randf_range(0.1, 0.9)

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
			H.spawn(sim, p.x, p.y)
			made += 1
		if sim.rng.randi_range(0, 3) == 0:
			side = (side + 1 + sim.rng.randi_range(0, 1)) % 4
			anchor = sim.rng.randf_range(0.1, 0.9)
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

## A horde event: a ring around the picture, a wall on one side, a pack of scouts at one point, or the swarm (a
## double ring). Points outside the level or in an obstacle are left out.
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
			for k in n:
				var a := start + 60.0 + 300.0 * (k + 0.5) / n
				var rr := radius + (70.0 if kind == "swarm" and k % 2 == 1 else 0.0)
				var px := hero.x + U.ldx(rr, a)
				var py := hero.y + U.ldy(rr, a)
				if sim.map.spawn_ok(px, py):
					H.spawn(sim, px, py)
					made += 1
		"wall":
			var side: int = sim.rng.randi_range(0, 3)
			for k in n:
				var f := (k + 0.5) / n
				var out := 48.0 + (k % 2) * 36.0
				var px2 := 0.0
				var py2 := 0.0
				match side:
					0:
						px2 = lerpf(view.position.x - 40.0, view.end.x + 40.0, f)
						py2 = view.position.y - out
					1:
						px2 = view.end.x + out
						py2 = lerpf(view.position.y - 40.0, view.end.y + 40.0, f)
					2:
						px2 = lerpf(view.position.x - 40.0, view.end.x + 40.0, f)
						py2 = view.end.y + out
					_:
						px2 = view.position.x - out
						py2 = lerpf(view.position.y - 40.0, view.end.y + 40.0, f)
				if sim.map.spawn_ok(px2, py2):
					H.spawn(sim, px2, py2)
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
				for k in n:
					var px3: float = c.x + ox + sim.rng.randf_range(-46.0, 46.0)
					var py3: float = c.y + oy + sim.rng.randf_range(-46.0, 46.0)
					if sim.map.spawn_ok(px3, py3):
						H.spawn(sim, px3, py3, "scout")
						made += 1
	if kind == "swarm":
		swarms_fired += 1
	else:
		events_fired += 1
	sim.emit({"t": "horde_event", "kind": kind, "n": made})
