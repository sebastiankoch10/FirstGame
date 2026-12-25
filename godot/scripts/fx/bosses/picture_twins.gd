extends BossPicture
## The witches (Boss-Design E6a, the pattern of all): fire from one hand, ice from the other, between them the bond.

const TWINS := preload("res://scripts/sim/bosses/boss_twins.gd")
const FIRE := BossMatter.FIRE
const ICE := BossMatter.ICE
const FIRE_COL := Color(1.0, 0.45, 0.12)
const FIRE_THROWN := Color(1.0, 0.52, 0.12)
const ICE_PALE := Color(0.74, 0.92, 1.0)
const ICE_FIRE := Color(0.35, 0.72, 1.0)
const LOOKS := {
	"twins_lance": [ICE, "none", {}],
	"twins_lash": [FIRE, "burst", {"run": 0.16, "tall": 1.25}],
	"twins_meteor": [FIRE, "fall", {"carried": true}],
	"twins_brand": [FIRE, "fall", {"carried": true, "big": true}],
	"twins_embers": [FIRE, "stand", {"tall": 0.95, "low": true}],
	"twins_ice_rain": [ICE, "fall", {}],
	"twins_ring": [FIRE, "turn", {"duo": true}],
	"twins_fire_spiral": [FIRE, "turn", {"whirl": true}],
	"twins_ice_spiral": [ICE, "turn", {"whirl": true}],
	"twins_link": [FIRE, "own", {}],
	"twins_fire_cross": [FIRE, "ray", {}],
	"twins_ice_cross": [ICE, "ray", {}],
	"twins_strafe_fire": [FIRE, "burst", {"run": 0.12, "tall": 1.1}],
	"twins_strafe_ice": [ICE, "burst", {"run": 0.12, "stay": 1.6}],
	"twins_trail_fire": [FIRE, "stand", {"tall": 0.9, "low": true}],
	"twins_trail_ice": [ICE, "stand", {"low": true}],
	"twins_ice_flood": [ICE, "burst", {"run": 0.10}],
	"twins_fire_flood": [FIRE, "burst", {"run": 0.10}],
	"twins_blast": [FIRE, "burst", {"duo": true, "big": true, "run": 0.10, "tall": 1.5}],
	"twins_burning_frost": [ICE, "stand", {"embers": true}],
	"twins_fire_nova": [FIRE, "burst", {"run": 0.14, "tall": 1.3, "big": true}],
	"twins_ice_nova": [ICE, "burst", {"run": 0.14, "big": true}],
	"twins_dual_nova": [FIRE, "burst", {"duo": true, "run": 0.12, "tall": 1.2, "big": true}],
	"twins_fire_vortex": [FIRE, "burst", {"run": 0.08}],
	"twins_ice_vortex": [ICE, "burst", {"run": 0.08}],
}

func tint() -> Color:
	return Color(0.86, 0.74, 1.0)

func cage_mats(mats: Array[int]) -> Array[int]:
	return mats

func source(z: Dictionary, b: Dictionary) -> Vector3:
	return _hand(b, ICE if BossCraft.look(z)[0] == ICE else FIRE)

func frame(b: Dictionary) -> void:
	if b["state"] == "windup":
		_gather(b, rising(b))

## Where a witch's hand is in the world.
func _hand(b: Dictionary, w: int) -> Vector3:
	var g := TWINS.hand(b, w)
	return U.fig3(g.x, g.y + Hazards.FEET, TWINS.hand_height(b, w)) + Vector3(0, sim.map.floor_h(g.x, g.y) / M, 0)

## Before the bond burns: fire and frost reach out for each other from the two hands.
func signs(z: Dictionary, _mat: int, _o: Dictionary, q: float, _left: float) -> bool:
	var b := c.boss_of(z)
	if b.is_empty():
		return true
	var p := [_hand(b, 0), _hand(b, 1)]
	var mid: Vector3 = (p[0] + p[1]) * 0.5
	for w in 2:
		var to: Vector3 = (p[w] as Vector3).lerp(mid, q * q)
		if q > 0.25:
			c.craft.jet(p[w], to - p[w], 0.35 + 0.4 * q, FIRE_COL if w == 0 else ICE_FIRE, w * 9.0, 0.5 + 0.5 * q, 2.0)
	_ground_beam(z, 0.15 + 0.4 * q * q, minf(1.0, 0.3 + q), 0.0)
	return true

## The strip of the bond on the ground: its fiery and its frozen half.
func _ground_beam(z: Dictionary, glow: float, spread: float, worn: float) -> void:
	var a := deg_to_rad(float(z["angle"]))
	var r: float = z["r"]
	for w in 2:
		var u := r * (0.25 + 0.5 * w)
		c.lay(c.ground_at(float(z["x"]) + cos(a) * u, float(z["y"]) + Hazards.FEET - sin(a) * u), Vector2(r * 0.25, float(z["width"]) * 0.5) / M, a + (PI if w == 1 else 0.0),
			Color(8.0 * w + 3.0, 0, 0, 0), glow, spread, worn, 0.3)

## The bond between them: fire streams from one hand, frost from the other, and where they meet it hisses. Below it
## the ground burns and freezes as it sweeps by.
func body(z: Dictionary, _mat: int, _o: Dictionary, since: float, act: float) -> void:
	var b := c.boss_of(z)
	if b.is_empty():
		return
	var up := clampf(since / 0.12, 0.0, 1.0) * clampf((act - since) / 0.2, 0.0, 1.0)
	var p := [_hand(b, 0), _hand(b, 1)]
	var meet: float = 0.5 + 0.10 * sin(c.time * 5.3) + 0.04 * sin(c.time * 17.0)
	var mid: Vector3 = (p[0] as Vector3).lerp(p[1], meet)
	for w in 2:
		var d: Vector3 = mid - p[w]
		var n := maxi(2, int(d.length() / 1.1))
		var side := d.normalized().cross(Vector3.UP).normalized()
		for i in n:
			var f := float(i) / n
			var sway := side * sin(c.time * 11.0 + i * 1.7 + w * 2.0) * 0.10 + Vector3.UP * cos(c.time * 9.0 + i * 2.1) * 0.10
			c.craft.jet((p[w] as Vector3) + d * f + sway, d / n * 2.1, (0.95 + 0.25 * sin(c.time * 13.0 + i)) * up, FIRE_COL if w == 0 else ICE_FIRE, i * 5.0 + w, up, 2.4)
		c.shine(p[w], (1.1 + 0.15 * sin(c.time * 31.0)) * up, Color(3.0, 1.7, 0.7) if w == 0 else Color(1.2, 2.3, 3.0))
	if c.beat("bond", 0.045):
		c.craft.strand(p[1], mid, 0.20, 0.30, Color(0.62, 0.85, 1.0), 0.10, 0.0, 1.0)
		var v := c.way(c.between(0.0, TAU), c.between(-0.3, 1.2)) * c.between(2.0, 6.0)
		c.craft.streak(mid, v, mid.y - 1.6, c.between(0.05, 0.11), 0.07, c.between(0.4, 0.9), FIRE_THROWN if c.craft._rng.randf() < 0.5 else ICE_PALE, 1.0, -9.0, 1.2)
	if c.beat("hiss", 0.13):
		c.matter.puff(mid, c.between(1.2, 1.9), 1.0, Color(0.85, 0.88, 0.95, 0.34), Vector3(c.between(-0.5, 0.5), 1.6, 0.0))
	c.shine(mid, 1.9 * up, Color(2.2, 1.9, 2.3))
	c.lamp(mid, Color(0.95, 0.78, 1.0), 3.0 * up, 8.0)
	_ground_beam(z, 0.85 * up, 1.0, 0.0)
	# where it has just been the ground answers
	if c.beat("under", 0.05):
		var a := deg_to_rad(float(z["angle"]))
		for w in 2:
			var u := float(z["r"]) * (c.between(0.03, 0.5) + 0.5 * w)
			var foot := c.ground_at(float(z["x"]) + cos(a) * u, float(z["y"]) + Hazards.FEET - sin(a) * u)
			if w == 0:
				var high := c.between(0.45, 1.0)
				c.matter.blaze_up(foot, high * 1.2, high, c.between(0.5, 0.9), FIRE_COL)
			else:
				c.splinter(foot, c.between(0.4, 0.9), Vector2.ZERO, c.between(0.5, 0.9))

## They draw their element out of the air into their hands.
func _gather(b: Dictionary, q: float) -> void:
	for w in 2:
		var p := _hand(b, w)
		if not c.seen(TWINS.witch(b, w).x, TWINS.witch(b, w).y, 1.0):
			continue
		var beat := 1.0 + 0.12 * sin(c.time * 29.0 + w)
		c.shine(p, (0.35 + 0.85 * q) * beat, Color(3.0, 1.6, 0.6) if w == 0 else Color(1.1, 2.2, 3.0))
		c.shine(p, (1.0 + 2.0 * q) * beat, Color(0.6, 0.18, 0.04) if w == 0 else Color(0.08, 0.26, 0.5))
		c.lamp(p, BossMatter.LAMP[w], 1.6 * q, 5.0)
		if c.beat("hand%d" % w, lerpf(0.05, 0.022, q)):
			var off := c.way(c.between(0.0, TAU), c.between(-0.9, 0.9)) * c.between(1.0, 1.9)
			var life := c.between(0.22, 0.34)
			c.craft.streak(p + off, -off / life, p.y - 6.0, c.between(0.04, 0.09), 0.10, life, FIRE_THROWN if w == 0 else ICE_PALE, 0.8, 0.0, 0.0)
		if w == 0:
			for i in 3:
				c.craft.jet(p - Vector3(0, 0.1, 0), Vector3(sin(c.time * 8.0 + i * 2.1) * 0.35, 0.7 + 0.5 * q, 0.0) * (0.5 + q), 0.35 + 0.45 * q, FIRE_COL, i * 11.0, 0.6 + 0.4 * q, 1.8)
		else:
			for i in 4:                                    # splinters of ice circle her staff
				var a := c.time * 5.0 + i * TAU / 4.0
				c.fly(p + Vector3(cos(a), 0.25 * sin(a * 1.3), sin(a)) * (0.75 - 0.35 * q), Vector3(-sin(a), 0.5, cos(a)) * (0.25 + 0.3 * q), 0.10 + 0.05 * q, ICE_PALE, 0.2 + i * 0.2)

## Ewige Sonnenwende: from one side the field burns, from the other it freezes, and both close in on her until the sky
## itself falls.
func final(_b: Dictionary, q: float, ebb: float) -> void:
	var hx := sim.hero.x
	var hy := sim.hero.y
	var edge := lerpf(13.0, 0.8, q) * M
	for w in 2:
		var s := -1.0 if w == 0 else 1.0
		var half := (13.5 * M - edge) * 0.5
		if half > 10.0:
			c.lay(c.ground_at(hx + s * (edge + half), hy - 30.0), Vector2(half, 9.5 * M) / M, PI if w == 0 else 0.0, Color(8.0 * w + 3.0, 0, 0, 0), (0.5 + 0.4 * q) * ebb, 1.0, 0.35 * ebb, 0.2 + 0.5 * w)
		for i in 21:
			var h := c.chance(i * 5.3 + w)
			var py := hy + (i / 20.0 - 0.55) * 17.0 * M
			var px := hx + s * (edge + (h - 0.3) * 0.9 * M)
			if w == 0:
				var high := (1.6 + 1.6 * h) * (0.6 + 0.7 * q) * ebb * (0.85 + 0.15 * sin(c.time * 4.0 + i))
				c.matter.blaze(c.ground_at(px, py), high, high, FIRE_COL, i * 3.0, 1.0, 0.3)
				if i % 2 == 0:
					var back := px - c.between(0.8, 6.0) * M
					if c.beat("sol%d" % i, 0.35) and c.seen(back, py):
						c.matter.blaze_up(c.ground_at(back, py), c.between(1.2, 2.2), c.between(1.0, 2.0), 0.8, FIRE_COL)
			elif c.beat("sol_i%d" % i, 0.24):
				var great := c.craft._rng.randf()
				c.splinter(c.ground_at(px + c.between(-0.5, 0.5) * M, py + c.between(-0.4, 0.4) * M), lerpf(0.5, 2.6, great * great) * (0.7 + 0.5 * q), Vector2(c.between(-1.0, 0.1), c.between(-0.5, 0.5)), 1.6)
				if great < 0.7:
					var tuft := Vector2(px + c.between(0.4, 3.4) * M, py + c.between(-0.6, 0.6) * M)
					for k in 1 + c.craft._rng.randi() % 3:                # tufts with gaps between them, no rows
						c.splinter(c.ground_at(tuft.x + c.between(-0.3, 0.3) * M, tuft.y + c.between(-0.25, 0.25) * M), c.between(0.3, 1.5), Vector2(c.between(-0.7, 0.7), c.between(-0.6, 0.6)), 2.2)
	if ebb < 1.0:
		return
	# a sun and a moon draw together over her
	var her := c.ground_at(hx, hy)
	for w in 2:
		var s := -1.0 if w == 0 else 1.0
		var p := her + Vector3(s * lerpf(4.2, 0.0, q * q), 5.4, -2.0)
		c.comet(p, Vector3(s * 0.8, 0.6, -0.2).normalized(), 0.8 + 0.9 * q, BossMatter.FIRE if w == 0 else BossMatter.ICE, 0.7)
