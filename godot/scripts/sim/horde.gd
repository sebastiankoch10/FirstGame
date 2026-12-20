class_name Horde
extends RefCounted
## The horde as a list: every enemy is an entry in these fields, there is no object per enemy
## (Technische Architektur 8). Kinds, numbers and behaviour as in GameMaker: population_spawn_enemy_base,
## ObjectMonster Step, enemy_pursue, master_skeleton_step, forest_enemies, foe_heavy, elite_*.

const K_WARRIOR := 0
const K_SCOUT := 1
const K_GUARD := 2
const K_FAIRY := 3
const K_SNAKE := 4
const K_WISP := 5
const K_WISP_ELITE := 6
const KIND_NAMES: Array[String] = ["skeleton_warrior", "skeleton_scout", "skeleton_guard", "fairy", "snake", "wisp", "wisp_elite"]
## life, damage, pace, drawn scale of the three skeleton roles (before the multipliers of level and minute)
const BASE := [[78.0, 11.0, 1.12, 1.4], [50.0, 8.0, 1.55, 1.25], [165.0, 15.0, 0.82, 1.65]]
## forest_enemy_config, by kind - K_FAIRY: share %, from second, life, damage, pace, keeps distance, cast from, cast to,
## pause, warning, radius, share of its damage the attack deals
const FOREST := [
	[5.0, 300.0, 62.0, 12.0, 0.9, 215.0, 120.0, 340.0, 4.8, 0.95, 50.0, 0.65],
	[7.0, 210.0, 54.0, 9.0, 1.5, 0.0, 120.0, 280.0, 4.2, 0.7, 7.0, 0.55],
	[5.0, 330.0, 74.0, 12.0, 0.8, 0.0, 0.0, 74.0, 3.6, 0.9, 66.0, 1.1],
	[0.6, 600.0, 420.0, 16.0, 0.7, 0.0, 0.0, 110.0, 4.4, 1.1, 116.0, 1.3],
]
const FOREST_ROLL := [K_WISP_ELITE, K_FAIRY, K_WISP, K_SNAKE]      # order of the roll (forest_enemy_roll)
const RARE_HP := 5.0              # tough_config: forest enemies have five times the life, and more per hero level
const RARE_PER_LEVEL := 0.06
const MONSTER_SPEED := 1.08       # combat_config().monster_speed
const HORDE_SPEED := 1.485        # horde_config().speed
const RUSH := 1.8                 # outside the picture the horde rushes in
const SPACING := 30.0
const CONTACT_R := 11.0
const BODY_R := 9.0
const ATTACK_FROM := 48.0
const ATTACK_REACH := 43.0
const STUN := 0.12                # combat_config: a heavy hit staggers
const STUN_LOCKOUT := 0.42
const HITSTOP := 2.0 / 60.0
const HITSTOP_HEAVY := 3.0 / 60.0
const CELL := 30.0                # cells of the neighbour search: the spacing, so 3 x 3 cells hold every neighbour
# elite_config
const ELITE_FROM := 120.0
const ELITE_GAP_START := 55.0
const ELITE_GAP_END := 40.0
const ELITE_TWO_FROM := 900.0
const ELITE_DAMAGE := 1.25
const ELITE_SCALE := 1.2
const ELITE_TRAITS: Array[String] = ["fast", "shield", "caller", "frost", "guard"]
const ELITE_LIFE_SECONDS := 20.0
const ELITE_DPS := [[2.0, 650.0], [5.0, 770.0], [8.0, 890.0], [11.0, 1170.0], [15.0, 1520.0], [20.0, 3090.0], [25.0, 4660.0], [30.0, 5660.0]]
const ELITE_PATTERNS: Array[String] = ["ring_double", "spiral", "grid", "fan_wide", "flower", "wave"]
const LEAP_COOLDOWN := 5.0
const LEAP_MIN := 120.0
const LEAP_MAX := 360.0
const LEAP_RADIUS := 70.0
const LEAP_FLIGHT := 0.9
const LEAP_WINDUP := 0.5
const LEAP_DAMAGE := 1.6
const TOXIC_RADIUS := 85.0
const TOXIC_WARNING := 0.6
const TOXIC_ACTIVE := 3.0
const TOXIC_DAMAGE := 0.35
const FAST_MULT := 1.6
const SHIELD_SHARE := 0.34
const CALL_EVERY := 6.0
const CALL_N := 3
const CALL_MAX := 12
const CALL_RANGE := 620.0
const FROST_EVERY := 0.55
const FROST_RADIUS := 30.0
const FROST_WARNING := 0.45
const FROST_ACTIVE := 2.4
const FROST_DAMAGE := 0.2
const GUARD_RADIUS := 170.0
const GUARD_FACTOR := 0.5
# foe_heavy
const FH_GAP := 3.0               # seconds between two heavy strikes of the whole horde
const FH_PERFECT := 0.3
const FH_STAGGER := 1.2
const FH_RECOVER := 0.45

const F_ELITE := 1
const F_HEAVY := 2
const F_FOREST := 4

const A_IDLE := 0
const A_WALK := 1
const A_ATTACK := 2
const A_HURT := 3
const A_CAST := 4
const A_HEAVY := 5

var count := 0
var next_id := 1
var ids := PackedInt32Array()
var kind := PackedInt32Array()
var flags := PackedInt32Array()
var action := PackedInt32Array()
var last_kind := PackedInt32Array()       # 0 blade, 1 fire
var phase := PackedInt32Array()           # counts steps: spreads separation and way finding
var far := PackedInt32Array()             # a walker out of the picture rests one step and moves two the next
var f_fired := PackedInt32Array()
var f_pose := PackedInt32Array()
var f_n := PackedInt32Array()
var f_bp := PackedInt32Array()            # 0 area, else 1 + index into Shots.NAMES
var bp_shots := PackedInt32Array()
var x := PackedFloat32Array()
var y := PackedFloat32Array()
var hp := PackedFloat32Array()
var max_hp := PackedFloat32Array()
var dmg := PackedFloat32Array()
var speed := PackedFloat32Array()
var scale := PackedFloat32Array()
var vx := PackedFloat32Array()
var vy := PackedFloat32Array()
var sep_x := PackedFloat32Array()
var sep_y := PackedFloat32Array()
var hit_stun := PackedFloat32Array()
var stun_lockout := PackedFloat32Array()
var hurt_timer := PackedFloat32Array()
var hitstop := PackedFloat32Array()       # picture only: the figure stands and shakes while > 0 (runs to -0.1: lockout)
var hitstop_x := PackedFloat32Array()
var hitstop_y := PackedFloat32Array()
var twitch := PackedFloat32Array()
var attack_time := PackedFloat32Array()   # < 0: not attacking
var facing := PackedFloat32Array()
var clock := PackedFloat32Array()
var flash := PackedFloat32Array()         # white flash of a hit, 1 -> 0 (picture only)
var burn_time := PackedFloat32Array()     # steps
var burn_dps := PackedFloat32Array()
var last_dir := PackedFloat32Array()      # direction of the last hit taken
var contact_next := PackedFloat32Array()
var nav_t := PackedFloat32Array()
var nav_dir := PackedFloat32Array()
var hp_trail := PackedFloat32Array()      # gold trail of its life bar
var trail_hold := PackedFloat32Array()
var bp_next := PackedFloat32Array()
var fh_cd := PackedFloat32Array()
var f_timer := PackedFloat32Array()
var f_cast := PackedFloat32Array()
var f_zx := PackedFloat32Array()
var f_zy := PackedFloat32Array()
var lift := PackedFloat32Array()          # picture only: height of a leaping elite

var elites := {}                  # id -> state of an elite (ability, traits, timers, shield)
var heavies := {}                 # id -> a heavy strike that runs (wind-up, cut, recovery)
var guards := PackedInt32Array()  # ids of the elites that guard their neighbours
var elite_next := ELITE_FROM
var elite_index := 0
var fh_next := 0.0
var fh_strikes := 0
var fh_wind_t := -10.0            # an enemy is winding up (the hero's own effects grow quieter)
var _ints: Array = []
var _floats: Array = []
const GRID_N := 138               # cells of the neighbour search per side of the world (4096 / CELL, rounded up)
var _grid := PackedInt32Array()   # cell -> first enemy in it; _next chains the others (no lists to build each step)
var _next := PackedInt32Array()
var _hx := 0.0                    # the hero's place and the bounds of this step (set in step)
var _hy := 0.0
var _pl := 0.0
var _pt := 0.0
var _pr := 0.0
var _pb := 0.0
var _busy := PackedByteArray()
var _mcols := 1
var _cl := 0.0
var _cr := 0.0
var _ct := 0.0
var _cb := 0.0
var _view := Rect2()

func _init() -> void:
	_ints = [ids, kind, flags, action, last_kind, phase, far, f_fired, f_pose, f_n, f_bp, bp_shots]
	_floats = [x, y, hp, max_hp, dmg, speed, scale, vx, vy, sep_x, sep_y, hit_stun, stun_lockout, hurt_timer, hitstop, hitstop_x, hitstop_y,
		twitch, attack_time, facing, clock, flash, burn_time, burn_dps, last_dir, contact_next, nav_t, nav_dir, hp_trail, trail_hold, bp_next,
		fh_cd, f_timer, f_cast, f_zx, f_zy, lift]

func _add() -> int:
	var i := count
	count += 1
	if count > ids.size():
		var n := maxi(64, count * 2)
		for a in _ints:
			a.resize(n)
		for a in _floats:
			a.resize(n)
	for a in _ints:
		a[i] = 0
	for a in _floats:
		a[i] = 0.0
	ids[i] = next_id
	next_id += 1
	attack_time[i] = -1.0
	facing[i] = 270.0
	hitstop[i] = -1.0
	nav_dir[i] = -1.0
	f_cast[i] = -1.0
	f_pose[i] = -1
	return i

func _remove(i: int) -> void:
	var id := ids[i]
	elites.erase(id)
	heavies.erase(id)
	var l := count - 1
	if i != l:
		for a in _ints:
			a[i] = a[l]
		for a in _floats:
			a[i] = a[l]
	ids[l] = 0
	count = l

func index_of(id: int) -> int:
	var i := ids.find(id)
	return i if i >= 0 and i < count else -1

func is_elite(i: int) -> bool:
	return flags[i] & F_ELITE != 0

func has_trait(i: int, t: String) -> bool:
	return flags[i] & F_ELITE != 0 and (elites[ids[i]]["traits"] as Array).has(t)

# ---------------------------------------------------------------- spawning

## An enemy of the usual mix (population_spawn_enemy_base). role "scout" forces a scout (pack of a horde event).
func spawn_base(sim, px: float, py: float, role: String = "") -> int:
	var i := _add()
	var elapsed: float = sim.time
	var roll: int = sim.rng.randi_range(0, 99)
	var runner := role == "scout" or (role == "" and elapsed >= 20.0 and roll < minf(30.0, 12.0 + elapsed / 15.0))
	var tank := role == "" and elapsed >= 90.0 and roll >= 88
	var kd := K_GUARD if tank else (K_SCOUT if runner else K_WARRIOR)
	var b: Array = BASE[kd]
	x[i] = px
	y[i] = py
	kind[i] = kd
	max_hp[i] = b[0] * sim.hp_mult
	dmg[i] = b[1] * sim.dmg_mult
	speed[i] = b[2]
	scale[i] = 1.0             # the three roles are drawn 1:1: their size is in the sheets
	# fairy, snake and wisp: rare, from minute 3.5 / 5 / 5.5 on
	if role == "":
		var fr := _forest_roll(sim, elapsed)
		if fr >= 0:
			var d: Array = FOREST[fr - K_FAIRY]
			kd = fr
			kind[i] = fr
			flags[i] |= F_FOREST
			max_hp[i] = d[2] * sim.hp_mult * RARE_HP * (1.0 + RARE_PER_LEVEL * maxf(0.0, sim.progress.level - 1.0))
			dmg[i] = d[3] * sim.dmg_mult
			speed[i] = d[4]
			f_timer[i] = d[8] * sim.rng.randf_range(0.4, 1.0)
	hp[i] = max_hp[i]
	hp_trail[i] = hp[i]
	if kd == K_GUARD:
		_heavy_enable(i)       # the guard strikes heavily
	return i

## population_spawn_enemy: the usual mix, and in the rhythm of the elites one of them becomes an elite.
func spawn(sim, px: float, py: float, role: String = "") -> int:
	var i := spawn_base(sim, px, py, role)
	if sim.time >= elite_next:
		elite_next = sim.time + lerpf(ELITE_GAP_START, ELITE_GAP_END, clampf(sim.time / 1800.0, 0.0, 1.0))
		elite_index += 1
		make_elite(sim, i, elite_index)
	return i

func _forest_roll(sim, elapsed: float) -> int:
	var r: float = sim.rng.randf() * 100.0
	var acc := 0.0
	for kd in FOREST_ROLL:
		var d: Array = FOREST[kd - K_FAIRY]
		if elapsed < d[1]:
			continue
		acc += d[0]
		if r < acc:
			return kd
	return -1

## Life of every elite: about ELITE_LIFE_SECONDS at the measured damage per second of its minute (elite_life).
static func elite_life(seconds: float) -> float:
	var m := seconds / 60.0
	var n := ELITE_DPS.size()
	var d: float = ELITE_DPS[n - 1][1]
	if m <= ELITE_DPS[0][0]:
		d = ELITE_DPS[0][1]
	else:
		for i in range(1, n):
			if m <= ELITE_DPS[i][0]:
				d = lerpf(ELITE_DPS[i - 1][1], ELITE_DPS[i][1], (m - ELITE_DPS[i - 1][0]) / (ELITE_DPS[i][0] - ELITE_DPS[i - 1][0]))
				break
	return ELITE_LIFE_SECONDS * d * Sim.LEVEL_HP

## The n-th elite of the run (elite_make): ability and traits in turn, a second trait from minute 15.
func make_elite(sim, i: int, n: int, traits = null) -> void:
	flags[i] |= F_ELITE
	dmg[i] *= ELITE_DAMAGE
	scale[i] *= ELITE_SCALE
	var tr: Array = []
	if traits != null:
		tr = traits
	else:
		tr.append(ELITE_TRAITS[n % 5])
		if sim.time >= ELITE_TWO_FROM:
			tr.append(ELITE_TRAITS[(n + 2) % 5])
	var E := {"ability": "leap" if n % 2 == 0 else "toxic", "traits": tr, "bp_n": n, "bp_t": 2.5, "timer": LEAP_COOLDOWN * 0.5, "leap": null,
		"shield": 0.0, "shield_max": 0.0, "call_t": CALL_EVERY * 0.5, "called": 0, "frost_t": FROST_EVERY, "n": n}
	max_hp[i] = elite_life(sim.time) / (1.0 + SHIELD_SHARE if tr.has("shield") else 1.0)
	hp[i] = max_hp[i]
	hp_trail[i] = hp[i]
	if tr.has("fast"):
		speed[i] *= FAST_MULT
	if tr.has("shield"):
		E["shield_max"] = max_hp[i] * SHIELD_SHARE
		E["shield"] = E["shield_max"]
	elites[ids[i]] = E
	_heavy_enable(i)           # every elite has the heavy strike
	sim.emit({"t": "elite_spawn", "x": x[i], "y": y[i], "traits": tr})

func _heavy_enable(i: int) -> void:
	flags[i] |= F_HEAVY
	fh_cd[i] = 2.0 + float(ids[i] % 5) * 0.6

func refresh_guards() -> void:
	guards = PackedInt32Array()
	for id in elites:
		if (elites[id]["traits"] as Array).has("guard"):
			guards.append(id)

# ---------------------------------------------------------------- queries

## Distance from a point to the body of enemy i (combat_body_distance: measured 10 above the feet).
func body_distance(i: int, px: float, py: float) -> float:
	return maxf(0.0, U.pdist(px, py, x[i], y[i] - 10.0) - CONTACT_R)

## Nearest living enemy in the picture within reach of a point (combat_nearest), -1 without one.
func nearest(px: float, py: float, reach: float) -> int:
	var best := reach + 0.001
	var t := -1
	var lim := reach + CONTACT_R + 12.0
	for i in count:
		if hp[i] <= 0.0 or absf(x[i] - px) > lim or absf(y[i] - py) > lim:
			continue
		if not _view.has_point(Vector2(x[i], y[i] - 10.0)):
			continue
		var d := body_distance(i, px, py)
		if d < best:
			best = d
			t = i
	return t

func visible(i: int) -> bool:
	return _view.has_point(Vector2(x[i], y[i] - 10.0))

func in_radius(px: float, py: float, radius: float) -> PackedInt32Array:
	var out := PackedInt32Array()
	var lim := radius + CONTACT_R
	for i in count:
		if hp[i] > 0.0 and absf(x[i] - px) <= lim and absf(y[i] - 10.0 - py) <= lim and body_distance(i, px, py) <= radius:
			out.append(i)
	return out

## Sets the picture bounds the queries use (before the hero acts in a step).
func look(hero_x: float, hero_y: float) -> void:
	_view = U.view_rect(hero_x, hero_y, 22.0)
	var c := U.view_rect(hero_x, hero_y, -96.0)
	_cl = c.position.x
	_ct = c.position.y
	_cr = c.end.x
	_cb = c.end.y

# ---------------------------------------------------------------- damage

## Damage to enemy i (apply_attack_damage, hit_reaction). kind: 0 blade, 1 fire. dir: direction the blow travels in.
## weapon: a hit of the Samurai's blade (every one of them is heavy and staggers). Returns what reached its life.
func damage(sim, i: int, amount: float, kd: int, dir: float, weapon: bool = false) -> float:
	if hp[i] <= 0.0 or amount <= 0.0:
		return 0.0
	var elite := flags[i] & F_ELITE != 0
	var factor := 1.0
	if not elite and guards.size() > 0:        # a guarding elite halves the damage on its neighbours
		for gid in guards:
			var g := index_of(gid)
			if g >= 0 and hp[g] > 0.0 and U.pdist(x[g], y[g], x[i], y[i]) < GUARD_RADIUS:
				factor = GUARD_FACTOR
				break
	var actual := float(U.gm_round(maxf(1.0, amount * factor)))
	if elite:                                  # the shield trait takes damage first
		var E: Dictionary = elites[ids[i]]
		if E["shield"] > 0.0:
			var take := minf(E["shield"], actual)
			E["shield"] -= take
			actual -= take
			if E["shield"] <= 0.0:
				sim.emit({"t": "shield_break", "x": x[i], "y": y[i]})
	var before := hp[i]
	hp[i] = maxf(0.0, before - actual)
	var dealt := before - hp[i]
	hurt_timer[i] = maxf(hurt_timer[i], 15.0)
	flash[i] = 1.0
	last_dir[i] = dir
	last_kind[i] = kd
	sim.damage_dealt += dealt
	# hit reaction: a heavy hit staggers in place, the picture stops and twitches along the blow
	if not elite and weapon and stun_lockout[i] <= 0.0:
		hit_stun[i] = STUN
		stun_lockout[i] = STUN_LOCKOUT
	trail_hold[i] = 0.3
	var big := not weapon and dealt >= max_hp[i] * 0.25
	if (weapon or big) and hitstop[i] <= -0.1:
		hitstop[i] = HITSTOP_HEAVY if big else HITSTOP
		hitstop_x[i] = x[i]
		hitstop_y[i] = y[i]
	twitch[i] = 0.13 if big else 0.1
	if dealt > 0.0:
		sim.emit({"t": "enemy_hit", "id": ids[i], "x": x[i], "y": y[i], "amount": dealt, "kind": kd, "dir": dir, "dead": hp[i] <= 0.0,
			"top": maxf(45.0, 40.0 * scale[i] * BASE_TOP[kind[i]] + 6.0)})
	return dealt

## How far above the feet numbers and life bar start, relative to the warrior (the sheets differ in height).
const BASE_TOP := [1.4, 1.25, 1.65, 1.5, 0.9, 1.4, 2.2]

func ignite(i: int, time: float, dps: float) -> void:
	if burn_time[i] <= 0.0 or dps >= burn_dps[i]:
		burn_dps[i] = dps
	burn_time[i] = maxf(burn_time[i], time)

# ---------------------------------------------------------------- one step

func step(sim) -> void:
	var dt := U.DT
	var hero: Hero = sim.hero
	look(hero.x, hero.y)
	_deaths(sim)
	_build_grid()
	_hx = hero.x
	_hy = hero.y
	var play: Rect2 = sim.map.play
	_pl = play.position.x + BODY_R
	_pt = play.position.y + BODY_R
	_pr = play.end.x - BODY_R
	_pb = play.end.y - BODY_R
	_busy = sim.map.busy
	_mcols = sim.map.cols
	var n0 := count
	for i in n0:
		if flash[i] > 0.0:
			flash[i] = maxf(0.0, flash[i] - dt * 7.0)
		var in_cull := x[i] > _cl and x[i] < _cr and y[i] > _ct and y[i] < _cb
		var k := 1
		if not in_cull:
			# in the picture every step; outside it a plain walker rests one step and moves two the next
			if flags[i] == 0 and hit_stun[i] <= 0.0 and hurt_timer[i] <= 0.0 and attack_time[i] < 0.0:
				far[i] = 1 - far[i]
				k = 2 if far[i] == 1 else 0
		if k > 0:
			_pursue(sim, i, k, in_cull)
		if burn_time[i] > 0.0:
			var burn := minf(maxf(0.0, hp[i]), burn_dps[i] / 60.0)
			hp[i] -= burn
			burn_time[i] -= 1.0
			sim.damage_dealt += burn
		if hp[i] <= 0.0:
			continue
		var f := flags[i]
		if f & F_HEAVY != 0 and _foe_heavy(sim, i, dt):
			continue
		if f & F_ELITE != 0 and _elite(sim, i, dt):
			continue
		if k > 0:
			_skeleton(sim, i, dt * k)

## The fallen leave the list: experience, the death of an elite, the picture of the fall.
func _deaths(sim) -> void:
	var i := count - 1
	while i >= 0:
		if hp[i] <= 0.0:
			var elite := flags[i] & F_ELITE != 0
			sim.emit({"t": "enemy_death", "x": x[i], "y": y[i], "dir": last_dir[i], "kind": last_kind[i], "facing": facing[i],
				"burning": burn_time[i] > 0.0, "who": kind[i], "elite": elite, "scale": scale[i]})
			if elite:
				var E: Dictionary = elites[ids[i]]
				if E["ability"] == "toxic":
					var z: Dictionary = sim.zones.add("toxic", x[i], y[i], TOXIC_RADIUS, TOXIC_WARNING, TOXIC_ACTIVE, dmg[i] * TOXIC_DAMAGE, 0.0, "Giftfeld einer Elite")
					z["hit_once"] = false
					z["interval"] = 0.5
				sim.freeze(0.06)
				sim.emit({"t": "elite_death", "x": x[i], "y": y[i]})
				sim.elite_kills += 1
			sim.kills += 1
			sim.progress.drop(sim, x[i], y[i])
			sim.pickups.drop(sim, x[i], y[i], elite)
			_remove(i)
		i -= 1

## Removes an enemy without drops (a straggler that finds no place, the field cleared after a lost life).
func drop(i: int) -> void:
	_remove(i)

func _build_grid() -> void:
	if _grid.size() != GRID_N * GRID_N:
		_grid.resize(GRID_N * GRID_N)
	_grid.fill(-1)
	if _next.size() < count:
		_next.resize(count + 64)
	for i in count:
		var key := clampi(int(y[i] / CELL), 0, GRID_N - 1) * GRID_N + clampi(int(x[i] / CELL), 0, GRID_N - 1)
		_next[i] = _grid[key]
		_grid[key] = i

## Toward the hero (enemy_pursue): straight or along the way field, slower in a stagger, apart from the others.
func _pursue(sim, i: int, k: int, in_cull: bool) -> void:
	var hx := _hx
	var hy := _hy
	var px := x[i]
	var py := y[i]
	var rad := atan2(py - hy, hx - px)          # the direction to the hero (GameMaker: y grows to the south)
	# way round the walls (w3_nav_dir): tested every fourth step per enemy; a step of the field holds for ten steps
	if nav_t[i] > 0.0:
		nav_t[i] -= k
		rad = deg_to_rad(nav_dir[i])
	else:
		var on := nav_dir[i] >= 0.0
		if phase[i] % 4 >= k:
			if on:
				rad = deg_to_rad(nav_dir[i])
		else:
			var nd: float = sim.nav.dir(px, py, hx, hy, fposmod(rad_to_deg(rad), 360.0), on)
			nav_dir[i] = nd
			if nd >= 0.0:
				nav_t[i] = 10.0
				rad = deg_to_rad(nd)
	# reaction (enemy_reaction_step)
	var rdt := U.DT * k
	hit_stun[i] = maxf(0.0, hit_stun[i] - rdt)
	stun_lockout[i] = maxf(0.0, stun_lockout[i] - rdt)
	if hitstop[i] > -1.0:
		hitstop[i] -= rdt
	if twitch[i] > 0.0:
		twitch[i] -= rdt
	if hp_trail[i] < hp[i]:
		hp_trail[i] = hp[i]
	elif hp_trail[i] > hp[i]:
		if trail_hold[i] > 0.0:
			trail_hold[i] -= rdt
		else:
			hp_trail[i] = maxf(hp[i], hp_trail[i] - max_hp[i] * 1.5 * rdt)
	if hit_stun[i] > 0.0 or attack_time[i] >= 0.0:
		vx[i] = 0.0
		vy[i] = 0.0
		return
	var pace := speed[i] * MONSTER_SPEED * HORDE_SPEED
	if not in_cull:
		pace *= RUSH
	var dx := pace * cos(rad)
	var dy := -pace * sin(rad)
	# separation every second step in the picture and every fourth outside it; the stored push acts every step
	phase[i] += k
	if phase[i] % (2 if in_cull else 4) < k:
		_separate(i)
	var sx := sep_x[i]
	var sy := sep_y[i]
	var push := sqrt(sx * sx + sy * sy)
	if push > 0.0:
		var m := minf(push * 0.12, pace * 0.3)
		dx += sx / push * m
		dy += sy / push * m
	var lp := 0.3916 if k > 1 else 0.22       # two steps of the low-pass: 1 - (1 - .22)^2
	var nvx := lerpf(vx[i], dx, lp)
	var nvy := lerpf(vy[i], dy, lp)
	# the hero's body blocks the horde as theirs block her: at her body an enemy stops going further in
	var ex := px - hx
	var ey := py - hy
	var ed := sqrt(ex * ex + ey * ey)
	if ed < (Hero.BODY_R + CONTACT_R) * 0.9 + 2.0 and ed > 0.01:
		ex /= ed
		ey /= ed
		var dot := nvx * ex + nvy * ey
		if dot < 0.0:
			nvx -= dot * ex
			nvy -= dot * ey
	vx[i] = nvx
	vy[i] = nvy
	# open ground inside the level needs no wall test
	var tx := px + nvx * k
	var ty := py + nvy * k
	if tx > _pl and tx < _pr and ty > _pt and ty < _pb and _busy[int(ty / WorldMap.CELL) * _mcols + int(tx / WorldMap.CELL)] == 0:
		x[i] = tx
		y[i] = ty
	else:
		var p: Vector2 = sim.map.resolve(tx, ty, BODY_R)
		x[i] = p.x
		y[i] = p.y

func _separate(i: int) -> void:
	var px := x[i]
	var py := y[i]
	var cx := clampi(int(px / CELL), 0, GRID_N - 1)
	var cy := clampi(int(py / CELL), 0, GRID_N - 1)
	var nx := 0.0
	var ny := 0.0
	var lim := count
	for gy in range(maxi(0, cy - 1), mini(GRID_N, cy + 2)):
		for gx in range(maxi(0, cx - 1), mini(GRID_N, cx + 2)):
			var j := _grid[gy * GRID_N + gx]
			while j >= 0 and j < lim:
				var ddx := px - x[j]
				var ddy := py - y[j]
				var d2 := ddx * ddx + ddy * ddy
				if d2 < 900.0 and j != i:              # SPACING squared
					var d := sqrt(d2)
					var w := (SPACING - d) / SPACING
					if d > 0.01:
						nx += ddx / d * w
						ny += ddy / d * w
					else:
						var a := float((ids[i] * 137) % 360)        # two on one spot part in their own directions
						nx += U.ldx(w, a)
						ny += U.ldy(w, a)
				j = _next[j]
	sep_x[i] = nx
	sep_y[i] = ny

## Blow, pose and the attacks of the forest enemies (master_skeleton_step).
func _skeleton(sim, i: int, sdt: float) -> void:
	var hero: Hero = sim.hero
	var hdx := _hx - x[i]
	var hdy := _hy - y[i]
	var dist := sqrt(hdx * hdx + hdy * hdy)
	var kd := kind[i]
	var special := kd >= K_FAIRY
	var melee := not special or kd == K_SNAKE         # only the snake also bites like a skeleton
	var attacking := attack_time[i] >= 0.0
	if melee and not attacking and dist < ATTACK_FROM and hit_stun[i] <= 0.0 and not (special and f_cast[i] >= 0.0):
		attacking = true
		attack_time[i] = 0.0
	var strike := false
	var act := A_WALK if dist > 55.0 else A_IDLE
	if attacking:
		var before := attack_time[i] >= 0.20
		attack_time[i] += sdt
		strike = attack_time[i] >= 0.20 and attack_time[i] < 0.36
		act = A_ATTACK
		if strike and not before and not special:
			sim.emit({"t": "enemy_swing", "x": x[i], "y": y[i], "dir": U.pdir(x[i], y[i], hero.x, hero.y), "who": kd})
		if attack_time[i] >= 0.72:
			attack_time[i] = -1.0
			strike = false
	if hurt_timer[i] > 0.0 or hit_stun[i] > 0.0:
		hurt_timer[i] = maxf(0.0, hurt_timer[i] - 1.0)
		act = A_HURT
		strike = false
	if strike and dist <= ATTACK_REACH:
		_contact(sim, i)
	if special and _forest(sim, i, sdt, dist) and act != A_HURT:
		act = A_CAST
		attack_time[i] = -1.0
	# the facing is locked once the telegraphed strike begins
	if attack_time[i] < 0.12:
		facing[i] = fposmod(rad_to_deg(atan2(-hdy, hdx)), 360.0)
	if act != action[i]:
		clock[i] = 0.0
		action[i] = act
	clock[i] += sdt

## A blow of an ordinary enemy meets the hero (player_contact): only the roll and the start of a slide protect; all
## ordinary enemies together take at most Hero.BURST_SHARE of her life per window.
func _contact(sim, i: int) -> void:
	var hero: Hero = sim.hero
	if hero.protected() or sim.time < contact_next[i]:
		return
	var amount := minf(maxf(dmg[i], hero.max_hp * Hero.HURT_NORMAL), hero.burst(sim))
	if amount <= 0.0:
		return
	if not hero.receive(sim, amount, minf(Hero.HURT_NORMAL, amount / maxf(1.0, hero.max_hp)), x[i], y[i],
			"Elite im Nahkampf" if is_elite(i) else "Gegner im Nahkampf"):
		return
	hero.burst_left -= amount
	contact_next[i] = sim.time + Hero.CONTACT_INTERVAL

## Fairy, snake, wisp (forest_enemy_step): an area with a warning, or a pattern of shots. True while the attack runs.
func _forest(sim, i: int, sdt: float, dist: float) -> bool:
	var hero: Hero = sim.hero
	var kd := kind[i]
	var d: Array = FOREST[kd - K_FAIRY]
	f_pose[i] = -1
	# the fairy stops at her distance; everyone stands still while the attack runs
	speed[i] = 0.0 if (f_cast[i] >= 0.0 or (d[5] > 0.0 and dist < d[5])) else d[4]
	if f_cast[i] >= 0.0:
		f_cast[i] += sdt
		if f_cast[i] < d[9]:
			f_pose[i] = 0
			return true
		if f_fired[i] == 0:
			f_fired[i] = 1
			if f_bp[i] > 0:        # its cast pose is the wind-up: the pattern fires without a charge
				var nm: String = Shots.NAMES[f_bp[i] - 1]
				sim.shots.fire(sim, ids[i], nm, dmg[i] * d[11], Shots.RARE_MODS.get(nm, {}), 0.0, Shots.FAM_WISP if kd >= K_WISP else Shots.FAM_FOREST)
			else:
				sim.emit({"t": "forest_burst", "x": f_zx[i], "y": f_zy[i] + 10.0, "who": kd, "r": d[10]})
		f_pose[i] = 1
		if f_cast[i] >= d[9] + 0.35:
			f_cast[i] = -1.0
			f_timer[i] = d[8]
		return true
	f_timer[i] -= sdt
	if f_timer[i] > 0.0 or hit_stun[i] > 0.0 or dist < d[6] or dist > d[7] or not visible(i):
		return false
	# an area's target is fixed when the warning appears; a pattern aims when it fires
	f_n[i] += 1
	var bp := ""
	if kd == K_SNAKE:
		bp = "salvo"
	elif f_n[i] % (4 if kd == K_WISP else 2) == 0:   # the others every second attack, the wisp every fourth
		bp = "flower" if kd == K_FAIRY else ("ring" if kd == K_WISP else "spiral")
	f_bp[i] = 0 if bp == "" else 1 + Shots.NAMES.find(bp)
	if bp == "":
		if kd == K_FAIRY:
			f_zx[i] = hero.x
			f_zy[i] = hero.y - 10.0
			sim.zones.add("fairy", hero.x, hero.y - 10.0, d[10], d[9], 0.25, dmg[i] * d[11], 0.0, "Waldfee")
		else:
			f_zx[i] = x[i]
			f_zy[i] = y[i] - 10.0
			sim.zones.add("wisp", x[i], y[i] - 10.0, d[10], d[9], 0.25, dmg[i] * d[11], 0.0, "Irrwisch")
	f_cast[i] = 0.0
	f_fired[i] = 0
	f_pose[i] = 0
	return true

## The heavy strike of guards and elites (foe_heavy_step): it stands, aims for two thirds of the wind-up, the blade
## glints, then a cut of a tenth of a second sweeps its fan. A roll through the blow is a perfect dodge: the enemy
## staggers and the Samurai's next hit is a counter. True while the strike runs.
func _foe_heavy(sim, i: int, dt: float) -> bool:
	var hero: Hero = sim.hero
	var id := ids[i]
	var S = heavies.get(id)
	if S == null:
		fh_cd[i] -= dt
		if fh_cd[i] > 0.0 or hit_stun[i] > 0.0 or hero.hp <= 0.0 or sim.time < fh_next:
			return false
		var elite := flags[i] & F_ELITE != 0
		if elite and elites[id]["leap"] != null:
			return false
		var r := 96.0 if elite else 78.0
		if U.pdist(x[i], y[i], hero.x, hero.y) > r * 0.85 or not visible(i):
			return false
		fh_next = sim.time + FH_GAP
		fh_strikes += 1
		attack_time[i] = -1.0          # the plain blow it may have begun is dropped
		S = {"t": 0.0, "r": r, "span": 65.0 if elite else 60.0, "wind": 0.9 if elite else 0.8, "cd": 6.0 if elite else 7.0, "mult": 1.6,
			"stage": 0, "dir": U.pdir(x[i], y[i], hero.x, hero.y), "x": x[i], "y": y[i], "done": false, "glint": false,
			"sense": 1.0 if fh_strikes % 2 == 0 else -1.0, "elite": elite, "id": id}
		heavies[id] = S
		sim.emit({"t": "foe_wind", "x": x[i], "y": y[i], "id": id})
	S["t"] += dt
	x[i] = S["x"]              # it stands (the pursuit moved it this step)
	y[i] = S["y"]
	var t: float = S["t"]
	var span: float = S["span"]
	var r2: float = S["r"]
	if S["stage"] == 0:
		# a long hold breaks the wind-up; the short stagger of a hit does not (so her own hits cannot cancel every strike)
		if hit_stun[i] > 0.75:
			heavies.erase(id)
			fh_cd[i] = S["cd"]
			return false
		fh_wind_t = sim.time
		if t < S["wind"] * 0.66:
			var want := U.pdir(x[i], y[i], hero.x, hero.y)
			S["dir"] += clampf(U.adiff(want, S["dir"]), -200.0 * dt, 200.0 * dt)
		if not S["glint"] and t >= S["wind"] - 0.25:
			S["glint"] = true
			sim.emit({"t": "foe_glint", "x": x[i], "y": y[i], "top": 40.0 * scale[i] * BASE_TOP[kind[i]]})
		if t >= S["wind"]:
			S["stage"] = 1
			S["t"] = 0.0
			sim.emit({"t": "foe_cut", "x": x[i], "y": y[i], "dir": S["dir"], "span": span, "r": r2, "sense": S["sense"]})
	elif S["stage"] == 1:      # the cut, 0.1 s
		var p := clampf(t / 0.1, 0.0, 1.0)
		var sense: float = S["sense"]
		var a := lerpf(sense, -sense, Heavy.ease_out(p))
		var lo := minf(sense, a)
		var hi := maxf(sense, a)
		if not S["done"]:
			var d := U.pdist(x[i], y[i] - 10.0, hero.x, hero.y - 10.0)
			var rel: float = U.adiff(U.pdir(x[i], y[i] - 10.0, hero.x, hero.y - 10.0), S["dir"]) / span
			if d <= r2 + Hero.BODY_R and rel >= lo - 0.02 and rel <= hi + 0.02:
				S["done"] = true
				if hero.protected():       # the roll's protection meets the blow
					_perfect(sim, i)
				else:
					hero.receive(sim, maxf(1.0, float(U.gm_round(dmg[i] * S["mult"]))), Hero.HURT_HEAVY if S["elite"] else 0.0, x[i], y[i],
						"Schwerer Hieb einer Elite" if S["elite"] else "Schwerer Hieb")
		if p >= 1.0:
			if not S["done"]:
				S["done"] = true
				# rolled out of the fan just before the cut
				if sim.time - hero.roll_t <= FH_PERFECT + 0.1:
					var d2 := U.pdist(x[i], y[i] - 10.0, hero.roll_x, hero.roll_y - 10.0)
					var rel2: float = U.adiff(U.pdir(x[i], y[i] - 10.0, hero.roll_x, hero.roll_y - 10.0), S["dir"]) / span
					if d2 <= r2 + Hero.BODY_R and absf(rel2) <= 1.0:
						_perfect(sim, i)
			sim.emit({"t": "foe_slam", "x": x[i] + U.ldx(r2 * 0.5, S["dir"]), "y": y[i] + U.ldy(r2 * 0.5, S["dir"])})
			S["stage"] = 2
			S["t"] = 0.0
	elif t >= FH_RECOVER:      # it stands a moment after the blow, then walks again
		heavies.erase(id)
		fh_cd[i] = S["cd"]
		return false
	action[i] = A_HEAVY
	facing[i] = S["dir"]
	return true

func _perfect(sim, i: int) -> void:
	hit_stun[i] = maxf(hit_stun[i], FH_STAGGER)
	hitstop[i] = 0.15
	hitstop_x[i] = x[i]
	hitstop_y[i] = y[i]
	sim.heavy.counter_until = sim.time + Heavy.COUNTER_WINDOW
	sim.perfect_dodges += 1
	sim.emit({"t": "perfect_dodge", "x": sim.hero.x, "y": sim.hero.y, "ex": x[i], "ey": y[i]})

## Traits, shot patterns and the leap of an elite (elite_step). True while it leaps.
func _elite(sim, i: int, dt: float) -> bool:
	var hero: Hero = sim.hero
	var E: Dictionary = elites[ids[i]]
	var tr: Array = E["traits"]
	if tr.has("caller") and E["called"] < CALL_MAX:
		E["call_t"] -= dt
		if E["call_t"] <= 0.0 and U.pdist(x[i], y[i], hero.x, hero.y) < CALL_RANGE:
			E["call_t"] = CALL_EVERY
			for n in CALL_N:
				var a: float = n * 360.0 / CALL_N + E["called"] * 29.0
				var cx := x[i] + U.ldx(34.0, a)
				var cy := y[i] + U.ldy(34.0, a)
				if sim.map.spawn_ok(cx, cy):
					spawn_base(sim, cx, cy, "")
					E["called"] += 1
			sim.emit({"t": "elite_call", "x": x[i], "y": y[i]})
	if tr.has("frost"):
		E["frost_t"] -= dt
		if E["frost_t"] <= 0.0:
			E["frost_t"] = FROST_EVERY
			var z: Dictionary = sim.zones.add("frost", x[i], y[i], FROST_RADIUS, FROST_WARNING, FROST_ACTIVE, dmg[i] * FROST_DAMAGE, 0.0, "Frostspur einer Elite")
			z["hit_once"] = false
			z["interval"] = 0.5
	var L = E["leap"]
	if L == null:
		# shot patterns in turn, in sight and within 460 (elite_bp_step)
		E["bp_t"] -= dt
		if E["bp_t"] <= 0.0:
			if U.pdist(x[i], y[i], hero.x, hero.y) > 460.0 or not visible(i):
				E["bp_t"] = 0.5
			else:
				var nm: String = ELITE_PATTERNS[E["bp_n"] % ELITE_PATTERNS.size()]
				var D: Dictionary = Shots.DEFS[nm]
				E["bp_n"] += 1
				sim.shots.fire(sim, ids[i], nm, dmg[i] * 0.8, {}, 0.4, Shots.FAM_ELITE)
				E["bp_t"] = D["waves"] * D["gap"] + D["rest"]
	else:
		var was: float = L["t"]
		L["t"] += dt
		var p := clampf(L["t"] / LEAP_FLIGHT, 0.0, 1.0)       # t below 0: the wind-up, it stands
		if was < 0.0 and L["t"] >= 0.0:
			sim.emit({"t": "elite_jump", "x": x[i], "y": y[i]})
		x[i] = lerpf(L["sx"], L["tx"], p)
		y[i] = lerpf(L["sy"], L["ty"], p)
		lift[i] = sin(PI * p) * 56.0
		if p >= 1.0:
			E["leap"] = null
			E["timer"] = LEAP_COOLDOWN
			lift[i] = 0.0
			sim.emit({"t": "elite_land", "x": x[i], "y": y[i], "r": LEAP_RADIUS})
		action[i] = A_IDLE
		return true
	if E["ability"] != "leap":
		return false
	E["timer"] -= dt
	var d := U.pdist(x[i], y[i], hero.x, hero.y)
	if E["timer"] <= 0.0 and d >= LEAP_MIN and d <= LEAP_MAX and visible(i):
		# the target is fixed when the warning appears; it first winds up where it stands
		sim.zones.add("leap", hero.x, hero.y, LEAP_RADIUS, LEAP_WINDUP + LEAP_FLIGHT, 0.2, dmg[i] * LEAP_DAMAGE, Hero.HURT_HEAVY, "Sprung einer Elite")
		E["leap"] = {"sx": x[i], "sy": y[i], "tx": hero.x, "ty": hero.y, "t": -LEAP_WINDUP}
		sim.emit({"t": "elite_leap", "x": x[i], "y": y[i], "tx": hero.x, "ty": hero.y, "top": 40.0 * scale[i] * BASE_TOP[kind[i]]})
		return true
	return false
