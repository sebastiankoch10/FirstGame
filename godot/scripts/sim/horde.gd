class_name Horde
extends RefCounted
## The horde as a list: every enemy is an entry in these fields, there is no object per enemy
## (Technische Architektur 8). Behaviour and numbers of the skeleton warrior as in GameMaker
## (population_spawn_enemy_base, master_skeleton_step, enemy_pursue).

const WARRIOR_HP := 78.0
const WARRIOR_DAMAGE := 11.0
const WARRIOR_SPEED := 1.12
const MONSTER_SPEED := 1.08       # combat_config().monster_speed
const HORDE_SPEED := 1.485        # horde_config().speed
const RUSH := 1.8                 # outside the picture the horde rushes in
const SPACING := 30.0
const CONTACT_R := 11.0
const BODY_R := 9.0
const ATTACK_FROM := 48.0
const ATTACK_REACH := 43.0
const CELL := 48.0

const A_IDLE := 0
const A_WALK := 1
const A_ATTACK := 2
const A_HURT := 3

var count := 0
var next_id := 1
var ids := PackedInt32Array()
var x := PackedFloat32Array()
var y := PackedFloat32Array()
var hp := PackedFloat32Array()
var max_hp := PackedFloat32Array()
var dmg := PackedFloat32Array()
var speed := PackedFloat32Array()
var vx := PackedFloat32Array()
var vy := PackedFloat32Array()
var hit_stun := PackedFloat32Array()
var hurt_timer := PackedFloat32Array()
var hitstop := PackedFloat32Array()
var attack_time := PackedFloat32Array()   # < 0: not attacking
var facing := PackedFloat32Array()
var action := PackedInt32Array()
var clock := PackedFloat32Array()
var flash := PackedFloat32Array()         # white flash of a hit, 1 -> 0 (picture only)
var burn_time := PackedFloat32Array()     # steps
var burn_dps := PackedFloat32Array()
var last_dir := PackedFloat32Array()      # direction of the last hit taken
var last_kind := PackedInt32Array()       # 0 blade, 1 fire

var target_count := 0
var spawn_timer := 0.0
var _grid := {}

func _resize(n: int) -> void:
	for a in [ids, action, last_kind]:
		a.resize(n)
	for a in [x, y, hp, max_hp, dmg, speed, vx, vy, hit_stun, hurt_timer, hitstop, attack_time, facing, clock, flash, burn_time, burn_dps, last_dir]:
		a.resize(n)

func spawn(px: float, py: float) -> int:
	var i := count
	count += 1
	if count > ids.size():
		_resize(maxi(64, count * 2))
	ids[i] = next_id
	next_id += 1
	x[i] = px
	y[i] = py
	hp[i] = WARRIOR_HP
	max_hp[i] = WARRIOR_HP
	dmg[i] = WARRIOR_DAMAGE
	speed[i] = WARRIOR_SPEED
	vx[i] = 0.0
	vy[i] = 0.0
	hit_stun[i] = 0.0
	hurt_timer[i] = 0.0
	hitstop[i] = 0.0
	attack_time[i] = -1.0
	facing[i] = 270.0
	action[i] = A_IDLE
	clock[i] = 0.0
	flash[i] = 0.0
	burn_time[i] = 0.0
	burn_dps[i] = 0.0
	last_dir[i] = 0.0
	last_kind[i] = 0
	return i

func _remove(i: int) -> void:
	var l := count - 1
	if i != l:
		ids[i] = ids[l]
		action[i] = action[l]
		last_kind[i] = last_kind[l]
		for a in [x, y, hp, max_hp, dmg, speed, vx, vy, hit_stun, hurt_timer, hitstop, attack_time, facing, clock, flash, burn_time, burn_dps, last_dir]:
			a[i] = a[l]
	count = l

func index_of(id: int) -> int:
	for i in count:
		if ids[i] == id:
			return i
	return -1

## Distance from a point to the body of enemy i (combat_body_distance: measured 10 above the feet).
func body_distance(i: int, px: float, py: float) -> float:
	return maxf(0.0, U.pdist(px, py, x[i], y[i] - 10.0) - CONTACT_R)

## Nearest living enemy within reach of a point (combat_nearest), -1 without one.
func nearest(px: float, py: float, reach: float) -> int:
	var best := reach + 0.001
	var t := -1
	for i in count:
		if hp[i] <= 0.0:
			continue
		var d := body_distance(i, px, py)
		if d < best:
			best = d
			t = i
	return t

func in_radius(px: float, py: float, radius: float) -> PackedInt32Array:
	var out := PackedInt32Array()
	for i in count:
		if hp[i] > 0.0 and body_distance(i, px, py) <= radius:
			out.append(i)
	return out

## Damage to enemy i. kind: 0 blade, 1 fire. dir: direction the blow travels in (for sparks and the tipping body).
func damage(sim, i: int, amount: float, kind: int, dir: float) -> void:
	if hp[i] <= 0.0 or amount <= 0.0:
		return
	hp[i] -= amount
	flash[i] = 1.0
	hurt_timer[i] = 8.0
	last_dir[i] = dir
	last_kind[i] = kind
	sim.emit({"t": "enemy_hit", "x": x[i], "y": y[i], "amount": amount, "kind": kind, "dir": dir, "dead": hp[i] <= 0.0})

func ignite(i: int, time: float, dps: float) -> void:
	if burn_time[i] <= 0.0 or dps >= burn_dps[i]:
		burn_dps[i] = dps
	burn_time[i] = maxf(burn_time[i], time)

func _build_grid() -> void:
	_grid.clear()
	for i in count:
		var k := Vector2i(int(floorf(x[i] / CELL)), int(floorf(y[i] / CELL)))
		if _grid.has(k):
			_grid[k].append(i)
		else:
			_grid[k] = PackedInt32Array([i])

func step(sim) -> void:
	var dt := U.DT
	var hero: Hero = sim.hero
	var map: WorldMap = sim.map
	_populate(sim)
	_build_grid()
	var view := Rect2(hero.x - U.VIEW_W * 0.5, hero.y - U.VIEW_H * 0.65, U.VIEW_W, U.VIEW_H * 1.25)
	for i in count:
		flash[i] = maxf(0.0, flash[i] - dt * 7.0)
		if burn_time[i] > 0.0:
			var b0 := burn_time[i]
			burn_time[i] = b0 - 1.0
			if int(b0) % 30 == 0 and hp[i] > 0.0:
				hp[i] -= burn_dps[i] * 0.5
		if hitstop[i] > 0.0:
			hitstop[i] -= dt
			continue
		var dist := U.pdist(x[i], y[i], hero.x, hero.y)
		var attacking := attack_time[i] >= 0.0
		if not attacking and dist < ATTACK_FROM and hit_stun[i] <= 0.0:
			attacking = true
			attack_time[i] = 0.0
		var strike := false
		var act := A_WALK if dist > 55.0 else A_IDLE
		if attacking:
			attack_time[i] += dt
			strike = attack_time[i] >= 0.20 and attack_time[i] < 0.36
			act = A_ATTACK
			if attack_time[i] >= 0.72:
				attack_time[i] = -1.0
				attacking = false
				strike = false
		if hurt_timer[i] > 0.0 or hit_stun[i] > 0.0:
			hurt_timer[i] = maxf(0.0, hurt_timer[i] - 1.0)
			act = A_HURT
			strike = false
		if strike and dist <= ATTACK_REACH:
			hero.receive(sim, dmg[i], x[i], y[i])
		var angle := U.pdir(x[i], y[i], hero.x, hero.y)
		if not attacking or attack_time[i] < 0.12:
			facing[i] = angle
		if act != action[i]:
			clock[i] = 0.0
			action[i] = act
		clock[i] += dt
		# pursue
		if hit_stun[i] > 0.0:
			hit_stun[i] = maxf(0.0, hit_stun[i] - dt)
			vx[i] = 0.0
			vy[i] = 0.0
			continue
		if attacking:
			vx[i] = 0.0
			vy[i] = 0.0
			continue
		var pace := speed[i] * MONSTER_SPEED * HORDE_SPEED
		if not view.has_point(Vector2(x[i], y[i])):
			pace *= RUSH
		var dir := angle
		if not map.line_free(x[i], y[i], hero.x, hero.y) and map.gates.size() > 0:
			var g: Array = map.gates[0]
			dir = U.pdir(x[i], y[i], g[0], g[1])
		var wx := U.ldx(pace, dir) if dist > 34.0 else 0.0
		var wy := U.ldy(pace, dir) if dist > 34.0 else 0.0
		# keep room between enemies
		var cx := int(floorf(x[i] / CELL))
		var cy := int(floorf(y[i] / CELL))
		var nx := 0.0
		var ny := 0.0
		for gy in range(cy - 1, cy + 2):
			for gx in range(cx - 1, cx + 2):
				var cell = _grid.get(Vector2i(gx, gy))
				if cell == null:
					continue
				for j in cell:
					if j == i:
						continue
					var ddx := x[i] - x[j]
					var ddy := y[i] - y[j]
					var d2 := ddx * ddx + ddy * ddy
					if d2 < SPACING * SPACING and d2 > 0.0001:
						var d := sqrt(d2)
						var push := (SPACING - d) / SPACING
						nx += ddx / d * push
						ny += ddy / d * push
		wx += nx * pace * 1.6
		wy += ny * pace * 1.6
		vx[i] = lerpf(vx[i], wx, 0.35)
		vy[i] = lerpf(vy[i], wy, 0.35)
		var p := map.resolve(x[i] + vx[i], y[i] + vy[i], BODY_R)
		x[i] = p.x
		y[i] = p.y
	# the fallen leave the list
	var i2 := count - 1
	while i2 >= 0:
		if hp[i2] <= 0.0:
			sim.emit({"t": "enemy_death", "x": x[i2], "y": y[i2], "dir": last_dir[i2], "kind": last_kind[i2], "facing": facing[i2], "burning": burn_time[i2] > 0.0})
			sim.kills += 1
			_remove(i2)
		i2 -= 1

## Keeps the stage filled: new enemies appear out of the picture, in the court and in the hall.
func _populate(sim) -> void:
	if count >= target_count:
		return
	spawn_timer -= U.DT
	if spawn_timer > 0.0:
		return
	spawn_timer = 0.1
	var hero: Hero = sim.hero
	var map: WorldMap = sim.map
	for attempt in 10:
		var a: float = sim.rng.randf() * 360.0
		var d: float = 560.0 + sim.rng.randf() * 120.0
		var px := hero.x + U.ldx(d, a)
		var py := hero.y + U.ldy(d, a) * 0.8
		if not map.play.grow(-20.0).has_point(Vector2(px, py)):
			continue
		if map.blocked(px, py, 16.0):
			continue
		spawn(px, py)
		return
