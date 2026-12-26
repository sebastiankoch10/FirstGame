extends BossPicture
## The Sumpfbehemoth (Boss-Design E6c; the King in the Mists of Path of Exile 2): roots that lift the ground and curl
## over, deep uneven pools that stay, mushrooms that swell until they burst, a wall of mud, a cauldron of roots grown
## into one another.

const BEHEMOTH := preload("res://scripts/sim/bosses/boss_behemoth.gd")
const MIRE := BossMatter.MIRE
const THORN := BossMatter.THORN
const CAP := Color(0.36, 0.30, 0.13)              # the skin of its mushrooms
const RIPE := Color(0.62, 0.66, 0.16)
const MUD := Color(0.23, 0.26, 0.08)
const LOOKS := {
	"swamp_paw": [MIRE, "smash", {"run": 0.14, "swipe": 1.0}],
	"swamp_vine": [THORN, "burst", {"run": 0.26, "tears": true, "stay": 0.9}],
	"swamp_tread": [MIRE, "own", {}],
	"swamp_acid": [MIRE, "burst", {"run": 0.10, "many": 60.0, "tall": 0.9}],
	"swamp_roots": [THORN, "burst", {"run": 0.10, "stay": 1.5}],
	"swamp_mushroom": [MIRE, "own", {}],
	"swamp_spores": [MIRE, "own", {}],
	"swamp_stomp": [MIRE, "quake", {}],
	"swamp_closing": [MIRE, "own", {}],
	"swamp_breath": [MIRE, "breath", {"run": 0.16}],
	"swamp_wave": [MIRE, "own", {}],
	"swamp_bloom": [MIRE, "own", {}],
	"swamp_bloom_core": [MIRE, "erupt", {"tall": 1.1}],
	"swamp_bloom_spores": [MIRE, "burst", {"run": 0.12, "tall": 1.1, "big": true}],
	"swamp_spit": [MIRE, "fall", {}],
	"swamp_emerge": [MIRE, "burst", {"run": 0.14, "tall": 1.4, "big": true}],
}

func tint() -> Color:
	return Color(0.80, 0.94, 0.66)

func _mouth(b: Dictionary) -> Vector3:
	var m := BEHEMOTH.mouth(b)
	return U.fig3(m.x, m.y + Hazards.FEET, BEHEMOTH.MOUTH_H) + Vector3(0, sim.map.floor_h(m.x, m.y) / M, 0)

func source(_z: Dictionary, b: Dictionary) -> Vector3:
	return _mouth(b)

func cage_mats(_mats: Array[int]) -> Array[int]:
	return [THORN]

## Its jaws fill with poison before it breathes or spits; slime always drips from them.
func frame(b: Dictionary) -> void:
	var p := _mouth(b)
	var q := rising(b)
	if q > 0.0 and b["cast_key"] in ["spit", "acid", "breath", "bloom"]:
		c.shine(p, (0.35 + 0.8 * q * q) * (1.0 + 0.1 * sin(c.time * 23.0)), BossMatter.core(MIRE))
		c.shine(p, 1.2 + 2.0 * q, BossMatter.halo(MIRE))
		c.lamp(p, BossMatter.LAMP[MIRE], 2.0 * q, 6.5)
		if c.beat("reeks", 0.09):
			c.matter.puff(p, c.between(0.8, 1.5) * (0.6 + q), 1.0, BossMatter.HAZE[MIRE], Vector3(c.between(-0.7, 0.7), 0.5, c.between(-0.2, 0.4)))
	if c.beat("slime", lerpf(0.22, 0.04, q)):
		c.craft.streak(p + Vector3(c.between(-0.3, 0.3), 0, 0), Vector3(c.between(-0.4, 0.4), c.between(-0.4, 0.3), c.between(0.0, 0.4)), p.y - 2.9, c.between(0.05, 0.11), 0.07, 1.2, c.tone(MIRE, 0.5), 0.3, -8.0, 0.4, 0.0, 0.6)
	if c.beat("fog", 0.24):                              # fog creeps round its feet
		var a := c.between(0.0, TAU)
		c.matter.puff(c.ground_at(float(b["x"]) + cos(a) * 130.0, float(b["y"]) - sin(a) * 90.0) + Vector3(0, 0.3, 0), c.between(1.8, 2.8), 2.2, Color(0.17, 0.21, 0.10, 0.20), c.way(a) * 0.5 + Vector3(0, 0.12, 0))

# ---------------------------------------------------------------- its own bodies

func signs(z: Dictionary, mat: int, _o: Dictionary, q: float, left: float) -> bool:
	match String(z["kind"]):
		"swamp_mushroom":
			_mushroom(z, q, left, float(z["r"]) / M * 1.05)
			return true
		"swamp_tread":
			_mushroom(z, q, left, 2.1)
			return true
		"swamp_bloom":                                    # a bud: small ones round a great one
			_mushroom(z, q, left, 1.5)
			return true
		"swamp_wave":
			_gathers(z, q, left)
			return true
		"swamp_closing":
			c.ground_of(z, mat, 0.12 + 0.3 * q, 0.4 + 0.6 * q, 0.0, 0.3)
			return true
	return z["kind"] == "swamp_spores"                    # its mushroom shows the place

## A mushroom shoots up out of its pool, swells and trembles; its veins glow; just before it bursts it turns pale.
func _mushroom(z: Dictionary, q: float, left: float, high: float) -> void:
	var id := float(z["id"])
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	if not c.seen(x, y, 2.0):
		return
	var taut := clampf(1.0 - left / 1.1, 0.0, 1.0)
	c.ground_of(z, MIRE, 0.14 + 0.30 * q * q + 0.55 * clampf(1.0 - left / 0.25, 0.0, 1.0), minf(1.0, 0.3 + 1.2 * q), 0.45 * q, fmod(id * 0.618, 1.0))
	var g := clampf(float(z["age"]) / 0.45, 0.0, 1.0)
	g = (1.0 - pow(1.0 - g, 3.0)) * (1.0 + 0.10 * sin(g * PI))
	var foot := c.ground_at(x, y)
	var beat := 1.0 + (0.02 + 0.05 * taut) * sin(c.time * lerpf(4.0, 26.0, taut) + id)
	var col := CAP.lerp(RIPE, 0.25 + 0.75 * taut)
	for i in 4:
		var s := c.chance(id + i * 3.7)
		var a := i * 2.1 + id
		var far := 0.0 if i == 0 else high * (0.34 + 0.16 * s)
		var k := high * (1.0 if i == 0 else 0.30 + 0.22 * s) * g * beat * (0.62 + 0.38 * q)
		var b := Basis(Vector3(1, 0, 0), -0.34) * Basis(Vector3.UP, a) * Basis(Vector3(0, 0, 1), 0.0 if i == 0 else -0.30) * Basis.from_scale(Vector3(k * (1.0 + 0.28 * taut), k, k * (1.0 + 0.28 * taut)))
		c.thing("mushroom", Transform3D(b, foot + c.way(a) * far - Vector3(0, 0.05, 0)), col, id + i * 2.3, 0.4 + 0.6 * taut, clampf(1.0 - left / 0.10, 0.0, 1.0) * 0.30, 0.0, taut)
	c.lamp(foot + Vector3(0, high * 0.6, 0.3), BossMatter.LAMP[MIRE], 0.5 + 1.8 * taut, 4.5)
	if c.beat("spore%d" % int(id), lerpf(0.20, 0.05, taut)):
		c.craft.streak(foot + Vector3(c.between(-0.5, 0.5) * high, high * 0.45, c.between(-0.3, 0.3)), Vector3(c.between(-0.4, 0.4), c.between(0.1, 0.9), c.between(-0.3, 0.3)), foot.y, 0.05, 0.05, 1.2, c.tone(MIRE, 1.0), 0.4, -0.4, 0.8)
	if g < 1.0 and c.beat("up%d" % int(id), 0.05):
		c.craft.streak(foot, c.way(c.between(0.0, TAU), 1.0) * c.between(1.5, 3.2), foot.y, 0.08, 0.06, 0.6, c.tone(MIRE, 0.2), 0.2, -11.0, 0.8, 0.0, 0.5)

func blow(z: Dictionary, mat: int, _o: Dictionary) -> void:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var foot := c.ground_at(x, y)
	match String(z["kind"]):
		"swamp_mushroom", "swamp_bloom":
			c.sound(mat, "hit")
			c.fx.rig.add_trauma(0.12)
			c.trace(z, mat, 3.0, 1.0)
			_bursts(foot, float(z["r"]) / M)
		"swamp_tread":
			if z["soaked"]:                               # trodden out: it gives way under her foot
				c.fx.audio.play("swamp_mud", 0.7)
				c.keep(foot, Vector2.ONE * 0.8, 0.0, Color(8.0 * MIRE, 0, 0, 0), 0.8, 0.8, float(z["id"]))
				c.matter.puff(foot + Vector3(0, 0.3, 0), 1.6, 0.8, BossMatter.HAZE[MIRE])
				_scraps(foot, 7, 2.2)
				return
			c.sound(mat, "big", 1.0)
			c.fx.rig.add_trauma(0.55)
			c.trace(z, mat, 3.0, 1.0)
			_bursts(foot, 3.4)
			for k in 3:                                   # its poison rolls over the whole field
				c.later(0.10 * k, func() -> void: c.matter.ring(foot + Vector3(0, 0.1, 0), 13.0 - 3.0 * k, 1.3, Color(0.24, 0.36, 0.06, 0.55)))
			for i in 34:
				var a := i * 2.39996
				var far := 1.0 + 8.0 * sqrt((i + 0.5) / 34.0)
				var p := c.ground_at(x + cos(a) * far * M, y - sin(a) * far * M)
				c.later(0.035 * far, func() -> void:
					c.matter.puff(p + Vector3(0, 0.6, 0), c.between(4.2, 6.0), 1.7, Color(0.22, 0.33, 0.06, 0.34), c.way(a) * 2.6 + Vector3(0, 0.4, 0)))
		"swamp_wave":
			c.sound(mat, "big")
			c.fx.rig.add_trauma(0.3)
		"swamp_closing":
			c.sound(mat, "cast")

## The cap tears, poison and flesh fly.
func _bursts(foot: Vector3, r: float) -> void:
	c.bursts_open(foot + Vector3(0, 0.5, 0), r, MIRE)
	c.fx.flare(foot + Vector3(0, 1.0, 0), Color(0.86, 1.0, 0.55), minf(1.2 + r * 0.5, 3.4))
	_scraps(foot + Vector3(0, 0.8, 0), 14, 3.0 + r)

func _scraps(p: Vector3, n: int, fast: float) -> void:
	for i in c.craft.some(n):
		c.craft.streak(p, c.way(c.between(0.0, TAU), c.between(0.3, 1.2)) * fast * c.between(0.5, 1.2), p.y - 0.8, c.between(0.10, 0.22), 0.03, c.between(0.6, 1.1), CAP.lerp(RIPE, c.between(0.0, 0.8)), 0.0, -13.0, 0.7, 0.0, 0.5)

func body(z: Dictionary, mat: int, _o: Dictionary, since: float, act: float) -> void:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var id := int(z["id"])
	var up := clampf(since / 0.3, 0.0, 1.0) * clampf((act - since) / 0.6, 0.0, 1.0)
	match String(z["kind"]):
		"swamp_spores":
			if not c.ground_of(z, mat, 0.40 * up, 1.0, 0.7 * up, fmod(id * 0.618, 1.0)):
				return
			var foot := c.ground_at(x, y)
			var r := float(z["r"]) / M
			for i in 6:
				var a := i * 1.05 + c.time * 0.35 + id
				var h := c.chance(i * 3.1 + id)
				c.matter.cloud(foot + c.way(a) * r * (0.25 + 0.5 * h) + Vector3(0, 0.45 + 0.5 * h, 0), r * (1.0 + 0.5 * h), Color(0.30, 0.42, 0.09, 0.40 * up), id * 7.0 + i)
			if c.beat("sp%d" % id, 0.05):
				var a := c.between(0.0, TAU)
				c.craft.streak(foot + c.way(a) * r * c.between(0.1, 0.9) + Vector3(0, c.between(0.1, 1.2), 0), Vector3(c.between(-0.5, 0.5), c.between(0.2, 0.8), c.between(-0.4, 0.4)), foot.y, 0.06, 0.05, 1.0, c.tone(MIRE, 1.0), 0.5, -0.3, 0.8)
			c.lamp(foot + Vector3(0, 0.8, 0), BossMatter.LAMP[MIRE], 1.0 * up, 4.5)
		"swamp_wave":
			_rolls(z, since, act)
		"swamp_closing":
			_closes(z, up)

# ---------------------------------------------------------------- the wall of mud

func _gathers(z: Dictionary, q: float, left: float) -> void:
	c.ground_of(z, MIRE, 0.15 + 0.4 * q, 0.3 + 0.7 * q, 0.5 * q, 0.31)
	_crest(z, 0.35 * q * q + 0.25 * clampf(1.0 - left / 0.25, 0.0, 1.0), 0.0)
	var a := deg_to_rad(float(z["angle"]))
	if c.beat("lane%d" % int(z["id"]), 0.05):             # its lane grows wet: that is where it will roll
		var u := c.between(40.0, minf(float(z["wave"]) * q, 900.0))
		var v := c.between(-0.5, 0.5) * float(z["width"])
		var p := c.ground_at(float(z["x"]) + cos(a) * u + sin(a) * v, float(z["y"]) + Hazards.FEET - sin(a) * u + cos(a) * v)
		c.lick(p, MIRE, left)
	var long := minf(float(z["wave"]) * q, 1100.0) * 0.5
	if long > 20.0:
		c.lay(c.ground_at(float(z["x"]) + cos(a) * long, float(z["y"]) + Hazards.FEET - sin(a) * long), Vector2(long, float(z["width"]) * 0.5) / M, a, Color(8.0 * MIRE + 3.0, 0, 0, 0), 0.10 + 0.14 * q, 1.0, 0.35 * q, 0.77)

func _rolls(z: Dictionary, since: float, act: float) -> void:
	var up := clampf(since / 0.2, 0.0, 1.0) * clampf((act - since) / 0.5, 0.0, 1.0)
	_crest(z, lerpf(0.6, 1.0, clampf(since / 0.2, 0.0, 1.0)) * clampf((act - since) / 0.5, 0.0, 1.0), up)

func _crest(z: Dictionary, high: float, runs: float) -> void:
	var a := deg_to_rad(float(z["angle"]))
	var wide := float(z["width"]) / M
	var far := float(z["r"]) * 0.8
	var x := float(z["x"]) + cos(a) * far
	var y := float(z["y"]) + Hazards.FEET - sin(a) * far
	if high < 0.02 or not c.seen(x, y, 3.0):
		return
	var foot := c.ground_at(x, y)
	var tall := 1.9
	c.thing("wave", Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3(1.5, tall, wide * 1.06)), foot), MUD, float(z["id"]) * 1.7, 2.6, 0.0, 0.0, high)
	c.lamp(foot + c.way(a) * 1.2 + Vector3(0, 0.8, 0), BossMatter.LAMP[MIRE], 1.0 * high, 5.0)
	if runs <= 0.0:
		return
	c.lay(foot, Vector2(1.4, wide * 0.5), a, Color(8.0 * MIRE + 3.0, 1.0, 0, 0), 0.5 * runs, 1.0, 0.6 * runs, 0.2)
	var side := Vector3(sin(a), 0, cos(a))
	if c.beat("spume", 0.03):
		for i in 3:
			var p := foot + side * c.between(-0.5, 0.5) * wide + c.way(a) * 0.5 + Vector3(0, tall * high * c.between(0.5, 1.0), 0)
			c.craft.streak(p, c.way(a, 0.6) * c.between(2.0, 5.5) + side * c.between(-1.0, 1.0), foot.y, c.between(0.07, 0.16), 0.07, c.between(0.5, 0.9), c.tone(MIRE, c.between(0.0, 0.8)), 0.2, -12.0, 0.7, 0.0, 0.55)
	if c.beat("spray", 0.07):
		c.matter.puff(foot + side * c.between(-0.5, 0.5) * wide + Vector3(0, tall * high * 0.9, 0), c.between(1.2, 2.0), 0.8, BossMatter.HAZE[MIRE], c.way(a) * 2.0 + Vector3(0, 0.6, 0))
	if c.beat("wake", 0.26):                              # it leaves the ground wet behind it
		c.keep(foot - c.way(a) * 1.0, Vector2(1.5, wide * 0.5), a, Color(8.0 * MIRE + 3.0, 1.0, 0, 0), 1.0, 0.75, c.time * 3.0)

# ---------------------------------------------------------------- the ring of poison that closes in

func _closes(z: Dictionary, up: float) -> void:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	c.ground_of(z, MIRE, 0.5 * up, 1.0, 0.7 * up, 0.3)
	for i in 3:
		if not c.beat("closes%d" % i, 0.035):
			continue
		var a := c.between(0.0, TAU)
		var r: float = float(z["inner"]) + (c.between(0.0, 30.0) if i < 2 else c.between(30.0, 360.0))
		var px := x + cos(a) * r
		var py := y - sin(a) * r
		if c.seen(px, py):
			c.gush(c.ground_at(px, py), c.between(0.3, 1.0), Vector2(-cos(a), sin(a)) * 0.6, 0.0, 1.1, 0.8, MIRE)
			c.matter.puff(c.ground_at(px, py) + Vector3(0, 0.6, 0), c.between(1.8, 2.8), 1.5, Color(BossMatter.HAZE[MIRE], 0.42), Vector3(-cos(a), 0.4, sin(a)) * 0.8)

# ---------------------------------------------------------------- Moorgrab

## The moor rises: black water comes from every side, great roots stand up out of it and bend over her, and what is
## left of dry ground grows smaller and smaller.
func final(_b: Dictionary, q: float, ebb: float) -> void:
	var hx := sim.hero.x
	var hy := sim.hero.y
	var edge := lerpf(12.0, 1.0, q)
	c.closing(MIRE, q, ebb, edge, 1.1, 0.15)
	c.lay(c.ground_at(hx, hy), Vector2(15.0, 15.0), 0.0, Color(8.0 * MIRE + 1.0, clampf(edge * 1.25 / 15.0, 0.0, 0.98), 0, 0), 0.10 * ebb, 1.0, 0.85 * ebb, 0.6)
	for i in 26:
		var h := c.chance(i * 7.3 + 1.0)
		var a := (i + 0.5 * h) * TAU / 26.0
		var far := edge + 0.6 + 3.2 * c.chance(i * 3.9)
		var g := clampf((q - 0.10 - 0.45 * h) / 0.16, 0.0, 1.0) * ebb
		c.vine(c.ground_at(hx + cos(a) * far * M, hy - sin(a) * far * M), a + PI, 2.6 + 2.8 * h, 0.5 + 1.0 * q + 0.5 * h, g, c.tone(THORN, 0.2 * h), i * 3.0, 0.5 * q)
	if c.beat("moor", 0.05):
		var a := c.between(0.0, TAU)
		var far := edge + c.between(0.0, 5.0)
		c.matter.puff(c.ground_at(hx + cos(a) * far * M, hy - sin(a) * far * M) + Vector3(0, 0.5, 0), c.between(2.2, 3.6), 1.8, Color(0.13, 0.17, 0.06, 0.46), Vector3(-cos(a), 0.3, sin(a)) * 0.9)

func doom(_b: Dictionary) -> void:
	c.end_of_all([MIRE])
	var foot := c.ground_at(sim.hero.x, sim.hero.y)
	for i in 12:
		var a := i * TAU / 12.0
		c.plant("vine", foot + c.way(a) * c.between(1.0, 2.4), a + PI, Vector3.ONE * c.between(2.6, 4.4), c.tone(THORN, 0.1), 1.6, {"curl": 2.2, "grow": 0.14, "glow": 0.6})
