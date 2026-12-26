extends BossPicture
## The three doors, the minibosses (Boss-Design E6j; Jamanra and Kabala of Path of Exile 2): the Waldwaechter calls
## lightning between iron stakes, the Runenwaechter writes the ground full before it breaks, the Dornenhueter lets thorns
## come out of it. One file for the three: they share their attacks (boss_mini.gd).

const STORM := BossMatter.STORM
const NIGHT := BossMatter.NIGHT
const THORN := BossMatter.THORN
const FIRE := BossMatter.FIRE
const LOOKS := {
	"mini_lightning": [STORM, "own", {}],
	"mini_lob": [FIRE, "fall", {}],
	"mini_charge": [NIGHT, "own", {}],
	"mini_thorns": [THORN, "own", {}],
	"mini_fist": [NIGHT, "own", {}],
	"mini_rift": [NIGHT, "own", {}],
	"mini_rod": [STORM, "own", {}],
	"mini_chain": [STORM, "own", {}],
	"mini_half": [NIGHT, "own", {}],
	"mini_wreath": [THORN, "own", {}],
	"mini_heart": [THORN, "own", {}],
}
const BARK := Color(0.24, 0.105, 0.07)
const IRON := Color(0.17, 0.16, 0.17)
const BOLT := Color(0.55, 0.82, 1.0)
const ROD := 2.1                  # how high a stake stands (metres)

var _rods: Array = []             # stakes that stay after a task: {p, until}

func setup(craft: BossCraft) -> void:
	super.setup(craft)
	ink = "glyph"
	ink_col = Color(0.86, 0.74, 1.0)

func tint() -> Color:
	return Color(0.86, 0.90, 1.0)

func _at(x: float, y: float, h: float = 0.0) -> Vector3:
	return c.ground_at(x, y + Hazards.FEET) + Vector3(0, h, 0)

func _chest(b: Dictionary) -> Vector3:
	return U.fig3(b["x"], float(b["y"]) - 2.0, (b["def"] as BossDef).height * 0.6) + Vector3(0, sim.map.floor_h(b["x"], b["y"]) / M, 0)

func frame(b: Dictionary) -> void:
	var q := rising(b)
	var p := _chest(b)
	var mat: int = {"sentinel": STORM, "warden": NIGHT}.get((b["def"] as BossDef).id, THORN)
	c.lamp(p, BossMatter.LAMP[mat], 0.5 + 1.6 * q, 5.0)
	if mat == STORM and c.beat("arcs", lerpf(0.30, 0.05, q)):   # sparks jump over its body, more while it winds up
		var a := c.way(c.between(0.0, TAU), c.between(-0.6, 0.9)) * c.between(0.5, 1.0)
		c.craft.strand(p + a, p - a * c.between(0.2, 0.9) + Vector3(0, c.between(-0.5, 0.5), 0), 0.06 + 0.06 * q, 0.22, BOLT, 0.10, 0.0, 1.0, 0.3)
	elif mat == NIGHT and q > 0.0 and c.beat("reads", 0.05):
		var a := c.way(c.between(0.0, TAU), c.between(-0.2, 0.8)) * c.between(1.0, 2.0)
		c.craft.streak(p + a, -a * 2.0, p.y - 5.0, 0.05, 0.12, 0.45, c.tone(NIGHT, 1.0), 1.0, 0.0, 0.2)
	elif mat == THORN and q > 0.0 and c.beat("stirs", 0.09):
		var g := c.ground_at(float(b["x"]) + c.between(-70.0, 70.0), float(b["y"]) + c.between(-10.0, 30.0))
		c.plant("vine", g, c.between(0.0, TAU), Vector3.ONE * c.between(0.4, 0.8), BARK, 0.7, {"grow": 0.25, "curl": c.between(1.0, 2.6)})
	var keep: Array = []
	for r in _rods:
		if c.time < float(r["until"]):
			keep.append(r)
			_rod(r["p"], 1.0, clampf((float(r["until"]) - c.time) / 0.6, 0.0, 1.0), 0.15)
	_rods = keep

func signs(z: Dictionary, mat: int, _o: Dictionary, q: float, left: float) -> bool:
	var last := clampf(1.0 - left / 0.16, 0.0, 1.0)
	var id := int(z["id"])
	var seed := fmod(id * 0.618, 1.0)
	match String(z["kind"]):
		"mini_lightning":
			c.ground_of(z, STORM, 0.14 + 0.36 * q * q + 0.5 * last, minf(1.0, 0.3 + q), 0.25 * q, seed)
			_crackles(z, q)
		"mini_thorns", "mini_wreath", "mini_heart":
			c.ground_of(z, THORN, 0.20 + 0.30 * q * q + 0.4 * last, 0.25 + 0.75 * q, 0.95 * smoothstep(0.0, 0.5, q), seed)      # torn up earth: dark on pale sand, too
			_sprouts(z, q)
		"mini_charge":
			c.ground_of(z, NIGHT, 0.12 + 0.34 * q * q + 0.4 * last, 0.2 + 0.8 * q, 0.35 * q, seed)
			script(z, q)
		"mini_half":
			c.ground_of(z, NIGHT, 0.10 + 0.34 * q * q + 0.4 * last, 0.2 + 0.8 * q, 0.45 * q, seed)
			_writes(z, q)
		"mini_rod":
			var p := _at(z["x"], z["y"])
			c.ground_of(z, STORM, 0.10 + 0.12 * absf(sin(c.time * 3.0)), 1.0, 0.0, seed)
			_rod(p, clampf(q * 6.0, 0.0, 1.0), 1.0, 0.3 + 0.9 * q)
			if c.beat("rod%d" % id, lerpf(0.16, 0.04, q)):    # it draws the lightning: arcs run down to it from the sky
				c.craft.strand(p + Vector3(c.between(-1.2, 1.2), ROD + c.between(1.5, 4.5), c.between(-1.5, 0.0)), p + Vector3(0, ROD, 0), 0.05 + 0.10 * q, 0.35, BOLT, 0.12, 0.0, 1.0, 0.2)
		"mini_chain":
			_posts(z, q)
			c.ground_of(z, STORM, 0.08 + 0.20 * q, 1.0, 0.2 * q, seed)
			if c.beat("feel%d" % id, lerpf(0.22, 0.06, q)):
				_chain(z, 0.35 * q, 0.5)
		_:                                                 # a blow: its element breaks up where it will strike
			c.ground_of(z, mat, 0.16 + 0.40 * q * q + 0.45 * last, 0.25 + 0.75 * q, 0.35 * q, seed)
			if mat == THORN:
				_sprouts(z, q * 0.8)
			elif mat == STORM:
				_crackles(z, q)
	return true

func body(z: Dictionary, mat: int, _o: Dictionary, since: float, act: float) -> void:
	var up := clampf((act - since) / maxf(0.1, act * 0.6), 0.0, 1.0)
	match String(z["kind"]):
		"mini_chain":
			_posts(z, 1.0)
			var k := clampf(since / 0.08, 0.0, 1.0) * clampf((act - since) / 0.2, 0.0, 1.0)
			c.ground_of(z, STORM, 0.75 * k, 1.0, 0.3 * k, 0.4)
			if c.beat("chain%d" % int(z["id"]), 0.045):
				_chain(z, 1.0, 1.0)
		"mini_charge":
			c._quake(z, NIGHT, {}, since, act)
		_:
			if mat == THORN or mat == NIGHT:
				c.ground_of(z, mat, 0.6 * up, 1.0, 0.3 * up, 0.3)

func blow(z: Dictionary, mat: int, _o: Dictionary) -> void:
	var foot := _at(z["x"], z["y"])
	var r := float(z["r"]) / M
	match String(z["kind"]):
		"mini_lightning":
			c.impact(z, STORM, {})
		"mini_thorns":
			c.sound(THORN, "hit", 0.7)
			c.fx.rig.add_trauma(0.12)
			c.trace(z, THORN, 2.8, 0.9)
			_thicket(foot, r, clampi(int(7 + 6 * r), 9, 18))
		"mini_wreath", "mini_heart":
			c.sound(THORN, "big", 0.9)
			c.fx.rig.add_trauma(0.35)
			c.trace(z, THORN, 3.0, 0.9)
			var S := c.spots_of(z)
			var n := mini(46, S.size())
			for i in n:
				var s: Vector3 = S[int(float(i) / n * S.size())]
				var foot2 := c.ground_at(s.x, s.y)
				_vine_at(foot2, c.between(1.6, 2.9), 0.10 * c.chance(i * 3.1), 1.1)
				_vine_at(foot2 + c.way(c.between(0.0, TAU)) * c.between(0.4, 0.8), c.between(0.7, 1.4), 0.04 + 0.12 * c.chance(i * 5.3), 1.0)
				if i % 4 == 0:
					c.matter.puff(c.ground_at(s.x, s.y) + Vector3(0, 0.3, 0), 1.6, 0.9, c.matter.earth(0.4))
		"mini_rod":
			var p := foot + Vector3(0, ROD, 0)
			c.fx.audio.play("e_bolt_big", 1.0)
			_rods.append({"p": foot, "until": c.time + 5.0})
			if z["soaked"]:                                # the stake takes it, and leads it into the ground round her
				c.sky_bolt(p, 0.7, STORM)
				c.fx.rig.add_trauma(0.3)
				for i in 9:
					c.craft.earth_bolt(foot + Vector3(0, 0.08, 0), i * TAU / 9.0, r * c.between(1.0, 2.2), BOLT, 0.04, 0.24)
				c.spray(p, foot.y, 18, 4.0, STORM)
				return
			c.fx.rig.add_trauma(0.7)
			var her := c.ground_at(sim.hero.x, sim.hero.y)
			c.sky_bolt(her, 2.4, STORM)
			for i in 12:                                   # nobody holds it: it comes down everywhere
				var q := her + c.way(i * 2.39996) * (1.6 + 1.7 * sqrt(i + 0.5))
				c.later(0.03 * i, func() -> void: c.sky_bolt(q, 0.9, STORM))
		"mini_chain":
			c.sound(STORM, "cast", 0.8)
			c.trace(z, STORM, 1.6, 0.7)
		"mini_charge":
			c.smash(z, NIGHT, {"run": 0.28})
		"mini_half":
			c.blow(z, NIGHT, {"run": 0.16, "many": 70.0})
			c.smash(z, NIGHT, {"run": 0.16})
			c.trace(z, NIGHT, 2.8, 0.9)
		"mini_fist":
			c.smash(z, mat, {"run": 0.10})
			_breaks(z, mat, 0.10, 14)
		"mini_rift":
			c.smash(z, mat, {"run": 0.18})
			_breaks(z, mat, 0.18, 16)

## What breaks out of the ground through a blow: thorns, lightning or dark fire.
func _breaks(z: Dictionary, mat: int, run: float, many: int) -> void:
	var S := c.spots_of(z)
	if S.is_empty():
		return
	if mat == NIGHT:
		c.blow(z, NIGHT, {"run": run, "many": 26.0, "tall": 0.8})
		return
	var from := Vector2(z["x"], float(z["y"]) + Hazards.FEET)
	var n := mini(many, S.size())
	for i in n:
		var s: Vector3 = S[int((i + 0.5) / n * S.size())]
		var wait := run * clampf(Vector2(s.x, s.y).distance_to(from) / maxf(1.0, float(z["r"])), 0.0, 1.0)
		var g := c.ground_at(s.x, s.y)
		if mat == THORN:
			_vine_at(g, c.between(0.8, 1.6), wait, 0.8)
		elif i % 2 == 0:
			c.later(wait, func() -> void: c.craft.strand(g + Vector3(c.between(-0.5, 0.5), c.between(1.2, 2.4), 0), g, 0.16, 0.3, BOLT, 0.16, 0.0, 1.0, 0.2))
	if mat == STORM:
		var a := deg_to_rad(float(z["angle"]))
		var p := c.ground_at(from.x, from.y) + Vector3(0, 0.1, 0)
		for i in 3:
			c.craft.earth_bolt(p, a + c.between(-0.12, 0.12) * (1.0 if z["shape"] == "line" else 4.0), minf(9.0, float(z["r"]) / M) * c.between(0.7, 1.0), BOLT, 0.03 * i, 0.26)
	c.trace(z, mat, 2.4, 0.9)

# ---------------------------------------------------------------- lightning

## Before a bolt the ground crackles: small arcs run over the place, sand jumps.
func _crackles(z: Dictionary, q: float) -> void:
	if not c.beat("crack%d" % int(z["id"]), lerpf(0.13, 0.04, q)):
		return
	var S := c.spots_of(z)
	if S.is_empty():
		return
	var s: Vector3 = S[c.craft._rng.randi() % S.size()]
	var g := c.ground_at(s.x, s.y) + Vector3(0, 0.06, 0)
	c.craft.strand(g, g + c.way(c.between(0.0, TAU)) * c.between(0.4, 1.0) + Vector3(0, c.between(0.0, 0.35), 0), 0.05 + 0.05 * q, 0.2, BOLT, 0.12, 0.0, 1.0, 0.2)
	c.craft.streak(g, Vector3(c.between(-0.4, 0.4), c.between(0.8, 1.6 + 2.0 * q), 0), g.y, 0.04, 0.08, 0.5, c.tone(STORM, 1.0), 1.0, -6.0, 0.8)

## A stake of iron in the ground, lightning in its tip. up: how far it has come out, there: 1 until it falls to dust.
func _rod(foot: Vector3, up: float, there: float, glow: float) -> void:
	if up <= 0.0 or there <= 0.0:
		return
	var tip := foot + Vector3(0.10, ROD * up * there, 0)
	c.rope(foot - Vector3(0, 0.1, 0), tip, 0.085 * there, IRON, foot.x * 3.0, 0.05)
	for i in 3:                                           # thorns of iron at its foot, a wound wire below the tip
		c.rope(foot + c.way(i * 2.1 + foot.x) * 0.30, foot + Vector3(0.03, 0.55 * up, 0), 0.05 * there, IRON, i + foot.x, 0.05)
	c.shine(tip, (0.35 + 0.5 * glow) * there, BossMatter.core(STORM) * (0.4 + 0.6 * glow))
	c.lamp(tip, BossMatter.LAMP[STORM], 1.6 * glow * there, 5.0)

## The two stakes of a chain.
func _posts(z: Dictionary, q: float) -> void:
	for e in _ends(z):
		_rod(e, clampf(q * 3.0, 0.0, 1.0), 1.0, 0.25 + 0.4 * q)

func _ends(z: Dictionary) -> Array[Vector3]:
	var a := deg_to_rad(float(z["angle"]))
	var x: float = z["x"]
	var y: float = z["y"]
	var out: Array[Vector3] = [_at(x, y), _at(x + cos(a) * float(z["r"]), y - sin(a) * float(z["r"]))]
	return out

## Lightning jumps from stake to stake: at three heights, down to the ground between them.
func _chain(z: Dictionary, wide: float, hot: float) -> void:
	var E := _ends(z)
	for i in 3:
		var h := ROD * (0.95 - 0.36 * i)
		c.craft.strand(E[0] + Vector3(0, h, 0), E[1] + Vector3(0, h, 0), (0.26 - 0.05 * i) * maxf(0.25, wide), 0.55, BOLT, 0.10, 0.012 * i, hot, 0.15)
	if wide > 0.6:
		var p: Vector3 = E[0].lerp(E[1], c.between(0.1, 0.9))
		c.craft.strand(p + Vector3(0, ROD * 0.8, 0), p, 0.10, 0.3, BOLT, 0.10, 0.0, 1.0, 0.2)
		c.craft.streak(p + Vector3(0, 0.3, 0), Vector3(c.between(-1.5, 1.5), c.between(1.0, 3.0), c.between(-1.0, 1.0)), p.y, 0.05, 0.09, 0.5, c.tone(STORM, 1.0), 1.0, -8.0, 0.8)

# ---------------------------------------------------------------- thorns

func _vine_at(g: Vector3, long: float, delay: float, life: float) -> void:
	c.plant("vine", g, c.between(0.0, TAU), Vector3.ONE * long, BARK, life * c.between(0.8, 1.3), {"delay": delay, "grow": 0.12, "curl": c.between(0.6, 2.2), "glow": 0.25})

## Thorned roots shoot up all over the place and claw together.
func _thicket(foot: Vector3, r: float, n: int) -> void:
	for i in n:
		var a := i * 2.39996 + c.between(-0.3, 0.3)
		var d := r * 0.88 * sqrt((i + 0.4) / n)
		c.plant("vine", foot + c.way(a) * d, a + PI, Vector3.ONE * c.between(0.9, 1.9), BARK, c.between(0.7, 1.2), {"delay": 0.05 * d / maxf(0.1, r), "grow": 0.11, "curl": c.between(0.5, 1.8), "glow": 0.25})
	c.spray(foot + Vector3(0, 0.3, 0), foot.y, 14, 3.0 + r, THORN)
	for i in 5:
		c.craft.slab(foot + c.way(i * 1.26) * r * 0.55, i * 1.26, c.between(0.4, 0.8), c.between(0.4, 0.9), c.between(0.12, 0.3), c.between(0.7, 1.2))
	c.matter.puff(foot + Vector3(0, 0.35, 0), 1.6 + r, 0.9, c.matter.earth(0.42), Vector3(0, 0.7, 0))

## The first tips come through the ground.
func _sprouts(z: Dictionary, q: float) -> void:
	var S := c.spots_of(z)
	if S.is_empty():
		return
	var id := int(z["id"])
	var n := clampi(int(S.size() * 0.7), 4, 40)
	for i in n:
		var h := c.chance(id * 1.7 + i * 2.9)
		var g := clampf((q - 0.15 - 0.55 * h) / 0.35, 0.0, 1.0)
		if g > 0.0:
			var s: Vector3 = S[(i * 5 + id) % S.size()]
			c.vine(c.ground_at(s.x, s.y), h * TAU, 0.42 + 0.35 * h, 0.8 + 1.6 * h, 0.75 * g, BARK, id + i * 3.0, 0.1 + 0.3 * q)

# ---------------------------------------------------------------- runes

## The half of the ground is written full, row by row outward.
func _writes(z: Dictionary, q: float) -> void:
	var b := c.boss_of(z)
	if b.is_empty():
		return
	var foot := _at(z["x"], z["y"])
	var mid := deg_to_rad(float(z["angle"]))
	var id := float(z["id"])
	for ring in 4:
		var r := 1.9 + 1.9 * ring
		var on := clampf(q * 1.7 - 0.22 * ring, 0.0, 1.0)
		var n := int(5 + 4 * ring)
		for i in n:
			var u := (i + 0.5) / n
			if u > on:
				break
			var a := mid + (u - 0.5) * PI * 0.94
			var w := PI * 0.94 / n * 0.36
			stroke_arc(foot, r, a - w, r, a + w, 0.045, id + i + ring * 9.0, 0.35 + 0.9 * q * q)
			var h := c.chance(id + i * 3.7 + ring * 11.0)
			stroke_arc(foot, r + 0.18, a + w * (h - 0.5), r + 0.75, a + w * (0.9 - h), 0.04, id + i * 2.0, 0.35 + 0.9 * q * q)
			if h > 0.45:
				stroke_arc(foot, r + 0.45, a - w * 0.6, r + 0.45, a + w * 0.6, 0.04, id + i * 5.0, 0.35 + 0.9 * q * q)
