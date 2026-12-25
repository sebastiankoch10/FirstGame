class_name Shots
extends RefCounted
## What hostile hands and mouths send through the air: the shots of the bosses, and the knives, splinters and leaves of
## the horde (FoeAttacks). Every shot flies straight or bends. Readable hits (user 25.12.2026, after Path of Exile 2):
## a shot hits only when it crosses the circle under her feet, which is as wide as her body; it flies low, throws its
## shadow on that very ground and passes behind her where it passes behind (WorldView). A hit takes at least
## Hero.HURT_BULLET of her life, and for half a second after it further shots fly through. The Samurai's blade cuts
## shots in its arc. A lobbed shot of a boss (single with a burst: the spit of the Sumpfbehemoth) flies to the place it
## was aimed at and bursts there into an area of its owner's blocks; where it meets her first, it bursts on her
## (bv2_bullet with splash_radius).
## x, y lie Hero.CORE_H north of the ground under the shot (the plane the GameMaker version reckoned in, which the bosses
## still aim in); the ground is ground_y. How high it is drawn is height().

const HIT_R := 4.0                # half the width of a shot; it touches her at this much more than Hero.BODY_R
const FLY_H := 15.0               # art pixels over the ground: the height of her shins
const FALL_T := 0.35              # it leaves hand or mouth at the height of her breast and sinks to FLY_H in this time
const CAP := 300
const GUARD := 0.5
const LIFE := 5.0
# what flies, or whose it is (the colour of the shot)
const FAM_KNIFE := 0      # the horde: a thrown knife
const FAM_SPLINTER := 1   # the horde: a splinter of glass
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
const FAM_LEAF := 12      # the horde: a leaf of the Waldfee
const FAMILIES := 13
## The things of the horde: bodies of their own (FoeCraft), they stop at walls. Name: what hurt her.
const THINGS := {FAM_KNIFE: "Wurfmesser", FAM_SPLINTER: "Glassplitter", FAM_LEAF: "Blattklinge"}

var n := 0
var x := PackedFloat32Array()
var y := PackedFloat32Array()
var vx := PackedFloat32Array()
var vy := PackedFloat32Array()
var age := PackedFloat32Array()
var dmg := PackedFloat32Array()
var curve := PackedFloat32Array()
var fam := PackedInt32Array()     # what it is (picture only)
var sid := PackedInt32Array()     # a number of its own per shot (picture only)
var own := PackedInt32Array()     # id of the enemy that fired it (the shield abilities answer it)
var life := PackedFloat32Array()  # how long it flies (LIFE; a boss sets its own)
var reach := PackedFloat32Array() # how far a lobbed shot still flies before it bursts (INF: it flies its life)
var bursts := {}                  # sid -> the area a lobbed shot bursts into: {reach, r, active, kind, name, o}
var fired := 0
var cut := 0
var next_sid := 1
var _arrays: Array = []

func _init() -> void:
	_arrays = [x, y, vx, vy, age, dmg, curve, fam, sid, own, life, reach]

func clear() -> void:
	n = 0
	bursts.clear()

## The ground below shot i.
func ground_y(i: int) -> float:
	return y[i] + Hero.CORE_H

## How high over that ground it is drawn (art pixels).
func height(i: int) -> float:
	return lerpf(Hero.CORE_H, FLY_H, smoothstep(0.0, FALL_T, age[i]))

func step(sim) -> void:
	var dt := U.DT
	var hero: Hero = sim.hero
	var guard: bool = sim.time < hero.bullet_guard_until
	var cx := hero.x
	var cy := hero.y - Hero.CORE_H
	var rr := Hero.BODY_R + HIT_R
	var i := n - 1
	while i >= 0:
		var ox := x[i]
		var oy := y[i]
		if curve[i] != 0.0:
			var sp := sqrt(vx[i] * vx[i] + vy[i] * vy[i])
			var d := U.pdir(0, 0, vx[i], vy[i]) + curve[i] * dt
			vx[i] = U.ldx(sp, d)
			vy[i] = U.ldy(sp, d)
		x[i] += vx[i] * dt
		y[i] += vy[i] * dt
		age[i] += dt
		if reach[i] < INF:
			reach[i] -= U.pdist(ox, oy, x[i], y[i])
		var remove := reach[i] <= 0.0 or age[i] >= life[i] or x[i] < 0.0 or y[i] < 0.0 or x[i] > U.size or y[i] > U.size
		if not remove and not guard and absf(x[i] - cx) + absf(y[i] - cy) < 80.0 and _point_seg(cx, cy, ox, oy, x[i], y[i]) <= rr:
			if not bursts.has(sid[i]):                 # else it bursts on her: the area does the harm (no shield answers it)
				sim.hit_by = own[i]
				if sim.abilities.bullet(sim, own[i], vx[i], vy[i], dmg[i]):     # the Gegenwind sends it back (spell_bullet_intercept)
					pass
				else:
					if hero.receive(sim, dmg[i], Hero.HURT_BULLET, x[i], y[i] + Hero.CORE_H, THINGS.get(fam[i], "Geschoss")):
						hero.bullet_guard_until = sim.time + GUARD
						guard = true
					sim.emit({"t": "shot_hit", "x": x[i], "y": y[i] + Hero.CORE_H, "fam": fam[i]})
				sim.hit_by = 0
			remove = true
		elif THINGS.has(fam[i]) and (remove or sim.map.blocked(x[i], y[i] + Hero.CORE_H, 3.0)):
			remove = true                              # it falls to the ground or sticks in the wall
			sim.emit({"t": "shot_end", "x": x[i], "y": y[i] + Hero.CORE_H, "fam": fam[i], "dir": U.pdir(0, 0, vx[i], vy[i])})
		if remove:
			if bursts.has(sid[i]):
				_burst(sim, i)
			_remove(i)
		i -= 1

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

## One shot from (sx, sy) in the plane of the shots (CORE_H north of the ground) along dir; bend turns its flight by that
## many degrees a second (the curved fans of the court bosses, the leaves of the Waldfee).
func single(src: int, sx: float, sy: float, dir: float, speed: float, damage: float, family: int, flight: float = LIFE,
		burst: Dictionary = {}, bend: float = 0.0) -> void:
	if n >= CAP:
		return
	if n >= x.size():
		var size := maxi(64, n * 2)
		for a in _arrays:
			a.resize(size)
	x[n] = sx
	y[n] = sy
	vx[n] = U.ldx(speed, dir)
	vy[n] = U.ldy(speed, dir)
	age[n] = 0.0
	life[n] = flight
	reach[n] = INF
	dmg[n] = damage
	curve[n] = bend
	fam[n] = family
	sid[n] = next_sid
	own[n] = src
	if not burst.is_empty():
		reach[n] = float(burst.get("reach", INF))
		bursts[next_sid] = burst
	next_sid += 1
	n += 1
	fired += 1

## A lobbed shot ends: its area forms at once where it is (on the ground below it), while its owner still fights.
func _burst(sim, i: int) -> void:
	var B: Dictionary = bursts[sid[i]]
	bursts.erase(sid[i])
	var b: Dictionary = sim.bosses.by_hid(own[i])
	if b.is_empty() or b["dying"]:
		return
	sim.hazards.circle(own[i], B["kind"], x[i], y[i] + Hero.CORE_H - Hazards.FEET, B["r"], 0.0, float(B.get("active", 0.18)), dmg[i], B["name"],
		B.get("o", {}))

## The blade cuts the shots in a sector (bp_cut_sector) round (cx, cy), which lies Hazards.FEET over the ground like the
## middle of every blow; a sweep of 180 degrees and more is the full circle.
func cut_sector(sim, cx: float, cy: float, r: float, a0: float, a1: float) -> int:
	if n == 0:
		return 0
	cy -= Hero.CORE_H - Hazards.FEET       # into the plane of the shots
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
