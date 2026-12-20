class_name Heavy
extends RefCounted
## The Samurai's heavy hits: table, shapes, timing and hit test as in GameMaker (scripts/samurai_heavy).
## Package 0 plays combo 1 (cut, thrust, fan); combo 2 and the finale follow with package 2.

const WEAPON_DAMAGE := 40.0       # weapon_balance: Samurai 40 / 60
const WEAPON_COOLDOWN := 60.0
const POWER_SCALE := 1.5
const HEAVY_H := 14.0             # blade height over the floor (world units)

## frames: length of the eight poses in steps (1-3 wind-up, the third held; 4-5 blow; 6-8 follow-through).
## strokes: arc or thrust, sweep from/to in half angles, pose of the start. stop: hit-stop steps, stagger: seconds.
const TABLE := [
	{"sheet": 1, "frames": [6, 6, 14, 3, 3, 8, 10, 10], "hold": 2, "strokes": [{"stab": false, "from": 1.0, "to": -1.0, "pose": 3}], "ground": false, "stop": 4, "stagger": 0.3, "cd": 1.0},
	{"sheet": 2, "frames": [6, 6, 14, 3, 3, 8, 10, 10], "hold": 2, "strokes": [{"stab": true, "from": 0.0, "to": 0.0, "pose": 3}], "ground": false, "stop": 4, "stagger": 0.3, "cd": 1.0},
	{"sheet": 3, "frames": [6, 7, 14, 3, 4, 8, 9, 9], "hold": 2, "strokes": [{"stab": false, "from": -1.0, "to": 1.0, "pose": 3}], "ground": true, "stop": 6, "stagger": 0.45, "cd": 1.0},
]
## Reach, half angle and damage factor per hit (heavy_shape).
const SHAPE := [[136.0, 46.0, 1.0], [172.0, 15.0, 1.0], [142.0, 84.0, 1.0]]

var on := false
var k := 0
var seq := 0
var clock := 0.0
var length := 0.0
var dir := 0.0
var stop := 0
var radius := 0.0
var starts: Array = [0, 0, 0, 0, 0, 0, 0, 0, 0]
var frames: Array = []
var strokes: Array = []
var finished := false
var base := 0.0

static func ease_out(p: float) -> float:
	var q := 1.0 - clampf(p, 0.0, 1.0)
	return 1.0 - q * q

func seq_peek() -> int:
	return seq % 3 + 1

func pose_frame() -> int:
	for i in range(7, -1, -1):
		if clock >= starts[i]:
			return i
	return 0

func step(sim) -> void:
	var hero: Hero = sim.hero
	hero.weapon_cooldown = maxf(0.0, hero.weapon_cooldown - 1.0)
	if on:
		_blow(sim)
	if on or hero.weapon_cooldown > 0.0 or hero.dodge_timer > 0.0:
		return
	var sh: Array = SHAPE[seq_peek() - 1]
	var t: int = sim.horde.nearest(hero.x, hero.y, sh[0] + 8.0)
	if t >= 0:
		_start(sim, t)

func _start(sim, target: int) -> void:
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	k = seq_peek()
	seq = k
	var T: Dictionary = TABLE[k - 1]
	var sh: Array = SHAPE[k - 1]
	on = true
	clock = 0.0
	stop = 0
	finished = false
	dir = U.pdir(hero.x, hero.y, H.x[target], H.y[target])
	radius = sh[0]
	frames = T["frames"]
	var acc := 0
	for i in 8:
		starts[i] = acc
		acc += int(frames[i])
	starts[8] = acc
	length = acc
	base = float(U.gm_round(WEAPON_DAMAGE + hero.power * POWER_SCALE))
	var dmg := maxf(1.0, float(U.gm_round(base * sh[2])))
	strokes = []
	for S in T["strokes"]:
		var p: int = S["pose"]
		strokes.append({"stab": S["stab"], "from": S["from"], "to": S["to"], "t0": float(starts[p]),
			"t1": float(starts[p] + frames[p] + (frames[p + 1] if p < 7 else 0)), "r": radius, "span": sh[1], "dmg": dmg,
			"hits": [], "contact": false, "started": false, "done": false, "x": hero.x, "y": hero.y, "dir": dir,
			"finisher": k % 3 == 0})
	hero.weapon_cooldown = 0.0 if T["cd"] <= 0.0 else maxf(roundf(24.0 * T["cd"]), ceilf(WEAPON_COOLDOWN * T["cd"]))
	hero.attack_sheet = T["sheet"]
	hero.attack_direction = dir
	hero.attack_timer = int(length)

func _blow(sim) -> void:
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	if stop > 0:           # hit-stop: the blow and its picture stand still, the hero keeps moving
		stop -= 1
		return
	var c0 := clock
	clock += 1.0
	var first: Dictionary = strokes[0]
	# wind-up: she turns slowly toward the nearest target (the blow itself is committed)
	if clock < first["t0"]:
		var t := H.nearest(hero.x, hero.y, radius + 24.0)
		if t >= 0:
			var want := U.pdir(hero.x, hero.y, H.x[t], H.y[t])
			dir += clampf(U.adiff(want, dir), -4.0, 4.0)
	var T: Dictionary = TABLE[k - 1]
	var gl: float = starts[int(T["hold"]) + 1] - 8.0
	if c0 < gl and clock >= gl:
		sim.emit({"t": "heavy_glint", "x": hero.x, "y": hero.y, "dir": dir, "k": k})
	for s in strokes:
		if not s["started"] and clock >= s["t0"]:
			s["started"] = true
			s["x"] = hero.x
			s["y"] = hero.y
			s["dir"] = dir
			sim.emit({"t": "heavy_swing", "x": hero.x, "y": hero.y, "dir": dir, "span": s["span"], "r": s["r"], "from": s["from"],
				"to": s["to"], "stab": s["stab"], "dur": s["t1"] - s["t0"], "k": k})
		if s["started"] and not s["done"]:
			_sweep(sim, s, clampf((clock - s["t0"]) / maxf(1.0, s["t1"] - s["t0"]), 0.0, 1.0))
			if clock >= s["t1"] + 2.0:
				s["done"] = true
	hero.attack_direction = dir
	hero.attack_timer = maxi(1, int(ceilf(length - clock)))
	if clock >= length:
		on = false
		hero.attack_timer = 0

## Strikes every enemy the head of the cut has passed by progress p (from the place and direction where it started).
func _sweep(sim, s: Dictionary, p: float) -> void:
	var H: Horde = sim.horde
	var e1 := ease_out(p)
	var cx: float = s["x"]
	var cy: float = s["y"] - 10.0
	var cur := lerpf(s["from"], s["to"], e1)
	var lo := minf(s["from"], cur)
	var hi := maxf(s["from"], cur)
	var hits: Array = s["hits"]
	for i in H.count:
		if H.hp[i] <= 0.0 or hits.has(H.ids[i]):
			continue
		var d := H.body_distance(i, cx, cy)
		var rel: float = U.adiff(U.pdir(cx, cy, H.x[i], H.y[i] - 10.0), s["dir"]) / maxf(1.0, s["span"])
		if s["stab"]:
			if d > s["r"] * e1 or absf(rel) > 1.0:
				continue
		elif d > s["r"] or rel < lo - 0.02 or rel > hi + 0.02:
			continue
		hits.append(H.ids[i])
		_strike(sim, s, i)

func _strike(sim, s: Dictionary, e: int) -> void:
	var H: Horde = sim.horde
	var first: bool = not s["contact"]
	s["contact"] = true
	var T: Dictionary = TABLE[k - 1]
	# cut direction at the enemy: the thrust's direction, the tangent of an arc in its sense of sweep
	var cd: float = s["dir"] if s["stab"] else U.pdir(s["x"], s["y"] - 10.0, H.x[e], H.y[e] - 10.0) + (90.0 if s["to"] > s["from"] else -90.0)
	H.hit_stun[e] = maxf(H.hit_stun[e], T["stagger"])
	H.hitstop[e] = float(T["stop"]) / 60.0
	H.damage(sim, e, s["dmg"], 0, cd)
	sim.emit({"t": "heavy_hit", "x": H.x[e], "y": H.y[e], "dir": cd, "first": first, "finisher": s["finisher"], "k": k})
	if first:
		stop = int(T["stop"])
		if s["finisher"] and not finished:
			finished = true
