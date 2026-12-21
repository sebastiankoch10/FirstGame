class_name Shots
extends RefCounted
## Hostile shots in patterns (bullet_patterns of the GameMaker version): a shooter fires one of ten named patterns, an
## emitter releases its waves, and every shot flies straight, bends or swings. A shot hits only the small core in the
## middle of the hero's body (in a jump its column), takes at least Hero.HURT_BULLET of her life, and for half a
## second after a hit further shots fly through. The Samurai's blade cuts shots in its arc. A lobbed shot of a boss
## (single with a burst: the spit of the Sumpfbehemoth) flies to the place it was aimed at and bursts there into an
## area of its owner's blocks; where it meets her core first, it bursts on her (bv2_bullet with splash_radius).

const RADIUS := 7.0
const CAP := 300
const MUZZLE := 12.0
const GUARD := 0.5
const LIFE := 5.0
# who fired (the colour of the shot)
const FAM_HORDE := 0
const FAM_ELITE := 1
const FAM_DARK := 2       # a boss: void orbs and salvos (the Perle family 4 of GameMaker)
const FAM_WIND := 3       # a boss: gusts of wind (family 6)
const FAM_POISON := 4     # a boss: spit of poison
const FAM_FIRE := 5       # a boss: flames (the fire witch's salvo)
const FAM_ICE := 6        # a boss: shards of ice (the ice witch's salvo)
const FAM_PEARL := 7      # a boss: pearls of silk (the fans of the court bosses)
const FAM_GLASS := 8      # a boss: shards of coloured glass (the Glasheilige's wing fans)
const FAM_STAR := 9       # a boss: stars of gold (the Grabastronom's star dust)
const FAM_ROSE := 10      # a boss: burning roses (the Aschebraut's Rosenwurf)
const FAM_DIRGE := 11     # a boss: crimson notes of mourning (the Maskenprozession's Totenlied)
const NAMES: Array[String] = ["fan", "fan_small", "fan_wide", "ring", "ring_double", "spiral", "wave", "grid", "salvo", "flower"]
const DEFS := {
	"fan": {"shape": "fan", "n": 5, "spread": 50.0, "speed": 150.0, "waves": 1, "gap": 0.0, "turn": 0.0, "aim": true, "rest": 2.6},
	"fan_small": {"shape": "fan", "n": 3, "spread": 28.0, "speed": 140.0, "waves": 1, "gap": 0.0, "turn": 0.0, "aim": true, "rest": 0.0},
	"fan_wide": {"shape": "fan", "n": 9, "spread": 110.0, "speed": 135.0, "waves": 2, "gap": 0.45, "turn": 0.0, "aim": true, "rest": 3.2},
	"ring": {"shape": "ring", "n": 16, "speed": 120.0, "waves": 1, "gap": 0.0, "turn": 0.0, "hole": 40.0, "aim": false, "rest": 3.0},
	"ring_double": {"shape": "ring", "n": 18, "speed": 115.0, "waves": 2, "gap": 0.5, "turn": 10.0, "hole": 36.0, "aim": false, "rest": 3.6},
	"spiral": {"shape": "spiral", "n": 3, "speed": 125.0, "waves": 14, "gap": 0.11, "turn": 17.0, "aim": false, "rest": 3.8},
	"wave": {"shape": "wave", "n": 3, "spread": 30.0, "speed": 120.0, "waves": 4, "gap": 0.35, "turn": 0.0, "wob": 22.0, "wob_hz": 1.6, "aim": true, "rest": 3.2},
	"grid": {"shape": "grid", "n": 7, "spread": 44.0, "speed": 105.0, "waves": 3, "gap": 0.6, "turn": 0.0, "hole": 1.0, "aim": true, "rest": 3.6},
	"salvo": {"shape": "salvo", "n": 1, "speed": 190.0, "waves": 3, "gap": 0.16, "turn": 0.0, "aim": true, "rest": 2.4},
	"flower": {"shape": "flower", "n": 12, "speed": 95.0, "waves": 2, "gap": 0.7, "turn": 15.0, "curve": 48.0, "aim": false, "rest": 3.8},
}
# bp_crowd_config: the plain horde fires small patterns now and then
const CROWD_RATE0 := 0.8
const CROWD_RATE30 := 2.4
const CROWD_REACH := 380.0
const CROWD_NEAR := 60.0
const CROWD_PAUSE := 5.0
const CROWD_PAUSE_RAND := 2.0
const CROWD_NAMES: Array[String] = ["fan_small", "salvo"]

var n := 0
var x := PackedFloat32Array()
var y := PackedFloat32Array()
var px := PackedFloat32Array()
var py := PackedFloat32Array()
var vx := PackedFloat32Array()
var vy := PackedFloat32Array()
var age := PackedFloat32Array()
var dmg := PackedFloat32Array()
var curve := PackedFloat32Array()
var wob := PackedFloat32Array()
var wob_hz := PackedFloat32Array()
var fam := PackedInt32Array()     # colour family of the shooter (picture only)
var sid := PackedInt32Array()     # a number of its own per shot (picture only)
var own := PackedInt32Array()     # id of the enemy that fired it (the shield abilities answer it)
var life := PackedFloat32Array()  # how long it flies (LIFE; a boss sets its own)
var reach := PackedFloat32Array() # how far a lobbed shot still flies before it bursts (INF: it flies its life)
var bursts := {}                  # sid -> the area a lobbed shot bursts into: {reach, r, active, kind, name, o}
var emitters: Array = []          # {src, def, aim, free, wave, t, dmg, fam}
var crowd_budget := 0.0
var crowd_on := true
var fired := 0
var cut := 0
var next_sid := 1
var near := 0.0                   # 0..1: a shot is close to her core (her core shows)
var _arrays: Array = []

func _init() -> void:
	_arrays = [x, y, px, py, vx, vy, age, dmg, curve, wob, wob_hz, fam, sid, own, life, reach]

func clear() -> void:
	n = 0
	emitters.clear()
	bursts.clear()

func fire(sim, src: int, name: String, damage: float, mods: Dictionary = {}, charge: float = 0.4, family: int = 0) -> void:
	var H: Horde = sim.horde
	var i := H.index_of(src)
	if i < 0:
		return
	var def: Dictionary = DEFS.get(name, DEFS["fan"])
	if not mods.is_empty():
		def = def.duplicate()
		for key in mods:
			def[key] = mods[key]
	emitters.append({"src": src, "def": def, "aim": U.pdir(H.x[i], H.y[i], sim.hero.x, sim.hero.y), "free": float(sim.rng.randi_range(0, 359)),
		"wave": 0, "t": charge, "dmg": damage, "fam": family})
	sim.emit({"t": "shots_charge", "x": H.x[i], "y": H.y[i], "id": src, "time": charge, "fam": family})

func step(sim) -> void:
	var dt := U.DT
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	if crowd_on:
		_crowd(sim, dt)
	var ei := emitters.size() - 1
	while ei >= 0:
		var em: Dictionary = emitters[ei]
		var src := H.index_of(em["src"])
		if src < 0 or H.hp[src] <= 0.0:
			emitters.remove_at(ei)
		else:
			em["t"] -= dt
			var def: Dictionary = em["def"]
			while em["t"] <= 0.0 and em["wave"] < def["waves"]:
				_wave(sim, em, src)
				em["wave"] += 1
				em["t"] += maxf(0.02, def["gap"])
			if em["wave"] >= def["waves"]:
				emitters.remove_at(ei)
		ei -= 1
	# flight and hits
	var guard: bool = sim.time < hero.bullet_guard_until
	var jh := maxf(0.0, hero.jump_height)
	var cx := hero.x
	var cy := hero.y - Hero.CORE_H
	var rr := minf(RADIUS, 4.0) + Hero.CORE_R
	var closest := 0.0
	var i := n - 1
	while i >= 0:
		var ox := x[i]
		var oy := y[i]
		if curve[i] != 0.0:
			var sp := sqrt(vx[i] * vx[i] + vy[i] * vy[i])
			var d := U.pdir(0, 0, vx[i], vy[i]) + curve[i] * dt
			vx[i] = U.ldx(sp, d)
			vy[i] = U.ldy(sp, d)
		px[i] += vx[i] * dt
		py[i] += vy[i] * dt
		if wob[i] != 0.0:
			var s := sin((age[i] + dt) * wob_hz[i] * TAU) * wob[i]
			var sp2 := maxf(1.0, sqrt(vx[i] * vx[i] + vy[i] * vy[i]))
			x[i] = px[i] - vy[i] / sp2 * s
			y[i] = py[i] + vx[i] / sp2 * s
		else:
			x[i] = px[i]
			y[i] = py[i]
		age[i] += dt
		if reach[i] < INF:
			reach[i] -= U.pdist(ox, oy, x[i], y[i])
		var remove := reach[i] <= 0.0 or age[i] >= life[i] or x[i] < 0.0 or y[i] < 0.0 or x[i] > U.WORLD_HALF * 2.0 or y[i] > U.WORLD_HALF * 2.0
		var man := absf(x[i] - cx) + absf(y[i] - (cy - jh))
		if man < 170.0:
			closest = maxf(closest, 1.0 - man / 170.0)
		if not remove and not guard and man < 80.0 + jh:
			var hit := false
			if jh <= 0.0:
				hit = _point_seg(cx, cy, ox, oy, x[i], y[i]) <= rr
			else:
				hit = _seg_seg(ox, oy, x[i], y[i], cx, cy, cx, cy - jh) <= rr
			if hit and bursts.has(sid[i]):
				remove = true                      # it bursts on her: the area does the harm (no shield answers it)
			elif hit:
				sim.hit_by = own[i]
				if sim.abilities.bullet(sim, own[i], vx[i], vy[i], dmg[i]):     # the Gegenwind sends it back (spell_bullet_intercept)
					pass
				else:
					if hero.receive(sim, dmg[i], Hero.HURT_BULLET, x[i], y[i] + Hero.CORE_H, "Geschoss"):
						hero.bullet_guard_until = sim.time + GUARD
						guard = true
					sim.emit({"t": "shot_hit", "x": x[i], "y": y[i] + Hero.CORE_H, "fam": fam[i]})
				sim.hit_by = 0
				remove = true
		if remove:
			if bursts.has(sid[i]):
				_burst(sim, i)
			_remove(i)
		i -= 1
	near = lerpf(near, closest, 1.0 - exp(-10.0 * dt))

## Every shot of one shooter is gone (boss_cleanup: a miniboss changes phase or comes back near her).
func drop_own(src: int) -> void:
	for i in range(n - 1, -1, -1):
		if own[i] == src:
			_remove(i)

func _remove(i: int) -> void:
	bursts.erase(sid[i])                   # a cut lobbed shot is gone without its area
	var l := n - 1
	if i != l:
		for a in _arrays:
			a[i] = a[l]
	n = l

func _shot(em: Dictionary, sx: float, sy: float, dir: float, speed: float, cv: float, wb: float, hz: float) -> void:
	if n >= CAP:
		return
	if n >= x.size():
		var size := maxi(64, n * 2)
		for a in _arrays:
			a.resize(size)
	sx += U.ldx(MUZZLE, dir)
	sy += U.ldy(MUZZLE, dir)
	x[n] = sx
	y[n] = sy
	px[n] = sx
	py[n] = sy
	vx[n] = U.ldx(speed, dir)
	vy[n] = U.ldy(speed, dir)
	age[n] = 0.0
	life[n] = LIFE
	reach[n] = INF
	dmg[n] = em["dmg"]
	curve[n] = cv
	wob[n] = wb
	wob_hz[n] = hz
	fam[n] = em["fam"]
	sid[n] = next_sid
	own[n] = em["src"]
	next_sid += 1
	n += 1
	fired += 1

## One shot of a boss's own pattern (dragon_encounter_bullets): from (sx, sy) in the plane of her core along dir;
## bend turns its flight by that many degrees a second (the curved fans of the court bosses).
func single(src: int, sx: float, sy: float, dir: float, speed: float, damage: float, family: int, flight: float = LIFE,
		burst: Dictionary = {}, bend: float = 0.0) -> void:
	var k := n
	_shot({"dmg": damage, "fam": family, "src": src}, sx - U.ldx(MUZZLE, dir), sy - U.ldy(MUZZLE, dir), dir, speed, bend, 0.0, 0.0)
	if n > k:
		life[k] = flight
		if not burst.is_empty():
			reach[k] = float(burst.get("reach", INF))
			bursts[sid[k]] = burst

## A lobbed shot ends: its area forms at once where it is (on the ground below it), while its owner still fights.
func _burst(sim, i: int) -> void:
	var B: Dictionary = bursts[sid[i]]
	bursts.erase(sid[i])
	var b: Dictionary = sim.bosses.by_hid(own[i])
	if b.is_empty() or b["dying"]:
		return
	sim.hazards.circle(own[i], B["kind"], x[i], y[i] + Hero.CORE_H - Hazards.FEET, B["r"], 0.0, float(B.get("active", 0.18)), dmg[i], B["name"],
		B.get("o", {}))

## One wave of a pattern (bp_wave). The shots start at the shooter's middle, at the height of the hero's core.
func _wave(sim, em: Dictionary, src: int) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var D: Dictionary = em["def"]
	var ox := H.x[src]
	var oy := H.y[src] - Hero.CORE_H
	var shape: String = D["shape"]
	if D["aim"] and (shape == "salvo" or shape == "wave" or shape == "grid"):
		em["aim"] = U.pdir(ox, oy, hero.x, hero.y - Hero.CORE_H)       # aimed patterns follow the hero
	var base: float = (em["aim"] if D["aim"] else em["free"]) + D["turn"] * em["wave"]
	var cnt: int = D["n"]
	var speed: float = D["speed"]
	match shape:
		"fan", "wave", "salvo":
			for k in cnt:
				var a := base + (float(k) / (cnt - 1) - 0.5) * float(D["spread"]) if cnt > 1 else base
				if shape == "wave":
					_shot(em, ox, oy, a, speed, 0.0, float(D["wob"]) * (-1.0 if k % 2 == 1 else 1.0), D["wob_hz"])
				else:
					_shot(em, ox, oy, a, speed, 0.0, 0.0, 0.0)
		"ring", "spiral", "flower":
			var hole: float = D.get("hole", 0.0)
			var lane: float = em["free"] + D["turn"] * em["wave"]
			for k in cnt:
				var a2 := base + k * 360.0 / cnt
				if hole > 0.0 and absf(U.adiff(a2, lane)) < hole * 0.5:
					continue
				_shot(em, ox, oy, a2, speed, float(D["curve"]) * (-1.0 if k % 2 == 1 else 1.0) if shape == "flower" else 0.0, 0.0, 0.0)
		"grid":
			var side := base + 90.0
			var skip: int = (int(em["wave"]) * 3 + 1) % cnt        # the open lane wanders from wave to wave
			for k in cnt:
				if absf(k - skip) < float(D["hole"]):
					continue
				var off := (k - (cnt - 1) * 0.5) * float(D["spread"])
				_shot(em, ox + U.ldx(off, side), oy + U.ldy(off, side), base, speed, 0.0, 0.0, 0.0)
	sim.emit({"t": "shots_wave", "x": H.x[src], "y": H.y[src], "fam": em["fam"]})

## The plain horde fires too (bp_crowd_step): a budget fills over time; the enemy nearest to the hero (with a little
## chance) fires a small pattern and then pauses.
func _crowd(sim, dt: float) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var t: float = sim.time
	crowd_budget = minf(1.5, crowd_budget + lerpf(CROWD_RATE0, CROWD_RATE30, clampf(t / 1800.0, 0.0, 1.0)) * dt)
	if crowd_budget < 1.0:
		return
	var best := -1
	var bs := 1000000.0
	for i in H.count:
		if H.hp[i] <= 0.0 or H.flags[i] & (Horde.F_ELITE | Horde.F_BOSS | Horde.F_MINION) != 0 or t < H.bp_next[i]:     # a boss fires its own patterns, its brood none
			continue
		if absf(H.x[i] - hero.x) > CROWD_REACH or absf(H.y[i] - hero.y) > CROWD_REACH:
			continue
		var d := U.pdist(H.x[i], H.y[i], hero.x, hero.y)
		if d > CROWD_REACH or d < CROWD_NEAR:
			continue
		var sc: float = d + sim.rng.randf() * 160.0
		if sc < bs:
			bs = sc
			best = i
	if best < 0 or not H.visible(best):
		if best >= 0:
			H.bp_next[best] = t + 1.0
		crowd_budget = 1.0
		return
	crowd_budget -= 1.0
	H.bp_next[best] = t + CROWD_PAUSE + sim.rng.randf() * CROWD_PAUSE_RAND
	var k := H.bp_shots[best]
	H.bp_shots[best] = k + 1
	fire(sim, H.ids[best], CROWD_NAMES[k % CROWD_NAMES.size()], H.dmg[best], {}, 0.4, FAM_HORDE)

## The blade cuts the shots in a sector (bp_cut_sector); a sweep of 180 degrees and more is the full circle.
func cut_sector(sim, cx: float, cy: float, r: float, a0: float, a1: float) -> int:
	if n == 0:
		return 0
	var mid := (a0 + a1) * 0.5
	var half := absf(a1 - a0) * 0.5 + 6.0
	var full := half >= 180.0
	var c := 0
	var i := n - 1
	while i >= 0:
		if absf(x[i] - cx) <= r + 8.0 and absf(y[i] - cy) <= r + 8.0 and U.pdist(cx, cy, x[i], y[i]) <= r + 8.0 \
				and (full or absf(U.adiff(U.pdir(cx, cy, x[i], y[i]), mid)) <= half):
			if c < 6:
				sim.emit({"t": "shot_cut", "x": x[i], "y": y[i] + Hero.CORE_H, "dir": U.pdir(cx, cy, x[i], y[i])})
			_remove(i)
			c += 1
		i -= 1
	cut += c
	sim.shots_cut += c
	return c

static func _point_seg(qx: float, qy: float, ax: float, ay: float, bx: float, by: float) -> float:
	var dx := bx - ax
	var dy := by - ay
	var l2 := dx * dx + dy * dy
	var t := 0.0 if l2 <= 0.0 else clampf(((qx - ax) * dx + (qy - ay) * dy) / l2, 0.0, 1.0)
	return U.pdist(qx, qy, ax + dx * t, ay + dy * t)

static func _seg_seg(ax: float, ay: float, bx: float, by: float, cx: float, cy: float, dx: float, dy: float) -> float:
	# do they cross?
	var d1 := (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
	var d2 := (bx - ax) * (dy - ay) - (by - ay) * (dx - ax)
	var d3 := (dx - cx) * (ay - cy) - (dy - cy) * (ax - cx)
	var d4 := (dx - cx) * (by - cy) - (dy - cy) * (bx - cx)
	if d1 * d2 < 0.0 and d3 * d4 < 0.0:
		return 0.0
	return minf(minf(_point_seg(ax, ay, cx, cy, dx, dy), _point_seg(bx, by, cx, cy, dx, dy)),
		minf(_point_seg(cx, cy, ax, ay, bx, by), _point_seg(dx, dy, ax, ay, bx, by)))
