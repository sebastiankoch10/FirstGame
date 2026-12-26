extends BossPicture
## Der Grabastronom (Boss-Design E6f; Graf Geonor and Zalmarath of Path of Exile 2): moons of grey stone that roll,
## fall, tear craters and stay lying, the night that closes in, starlight that only a moon keeps off.

const MOON := BossMatter.MOON
const NIGHT := BossMatter.NIGHT
const STONE := Color(0.42, 0.40, 0.46)
const LOOKS := {
	"grave_moon": [MOON, "own", {}],
	"grave_crater": [MOON, "own", {}],
	"grave_cover": [MOON, "own", {}],
	"grave_glare": [MOON, "own", {}],
	"grave_axis": [NIGHT, "ray", {}],
	"grave_wave": [MOON, "burst", {"run": 0.16, "tall": 0.8}],
	"grave_eclipse": [NIGHT, "turn", {"tall": 1.1}],
	"grave_rage": [NIGHT, "turn", {}],
	"grave_chain": [MOON, "smash", {"run": 0.13, "swipe": 1.0}],
}
const RING := 75.0                # the middle of his broken globe over his foot (art pixels; BossView._grave)
const DROP := 0.72                # a moon falls this long

func tint() -> Color:
	return Color(0.62, 0.62, 0.95)

func cage_mats(_mats: Array[int]) -> Array[int]:
	return [MOON]

func takes(z: Dictionary, mat: int) -> bool:
	return mat == MOON and z["kind"] == "ons_blast"

func _at(x: float, y: float, h: float = 0.0) -> Vector3:
	return c.ground_at(x, y + Hazards.FEET) + Vector3(0, h, 0)

func _globe(b: Dictionary) -> Vector3:
	return U.fig3(b["x"], float(b["y"]) - 3.0, RING + float(b["court"]["hop"])) + Vector3(0, sim.map.floor_h(b["x"], b["y"]) / M, 0)

func source(z: Dictionary, b: Dictionary) -> Vector3:
	return _globe(b) if U.pdist(z["x"], z["y"], b["x"], float(b["y"]) - Hazards.FEET) < 40.0 else Vector3.INF

func frame(b: Dictionary) -> void:
	var q := rising(b)
	var p := _globe(b)
	c.lamp(p, BossMatter.LAMP[MOON], 0.7 + 1.8 * q, 6.5)
	if c.beat("night", 0.14):                            # night hangs from his cloak
		c.matter.puff(p + Vector3(c.between(-0.9, 0.9), c.between(-1.2, -0.2), -0.2), c.between(1.0, 1.6), 1.6, Color(BossMatter.HAZE[NIGHT], 0.26), Vector3(c.between(-0.3, 0.3), -0.25, 0))
	if q > 0.0 and c.beat("stars", lerpf(0.10, 0.03, q)):
		var off := c.way(c.between(0.0, TAU), c.between(-0.5, 0.8)) * c.between(1.4, 2.8)
		c.craft.streak(p + off, -off * 2.0, p.y - 6.0, 0.05, 0.14, 0.45, Color(0.86, 0.84, 1.0), 1.0, 0.0, 0.2)

## A moon in this picture. turn: how far it has rolled along `way` (radians).
func _moon(p: Vector3, r: float, own: float, glow: float, turn: float = 0.0, a: float = 0.0, flash: float = 0.0) -> void:
	var axis := Vector3(sin(a), 0, cos(a))
	c.thing("moon", Transform3D(Basis(axis, turn) * Basis(Vector3(0.3, 1.0, 0.1).normalized(), own) * Basis.from_scale(Vector3.ONE * r * 2.0), p), STONE, own, glow, flash)

func signs(z: Dictionary, _mat: int, _o: Dictionary, q: float, left: float) -> bool:
	match String(z["kind"]):
		"grave_moon":
			if z.get("release", false):                  # it is still on its orbit
				return true
			_rises(z, q, left)
		"grave_crater", "grave_cover", "ons_blast":
			c.ground_of(z, MOON, 0.10 + 0.34 * q * q + 0.3 * clampf(1.0 - left / 0.2, 0.0, 1.0), minf(1.0, 0.25 + q), 0.25 * q, fmod(float(z["id"]) * 0.618, 1.0))
			_shadow(z, q)
			_falls(z, left)
		"grave_glare":
			_gathers(z, left)
		_:
			return false
	return true

func body(z: Dictionary, _mat: int, _o: Dictionary, since: float, act: float) -> void:
	if z["kind"] == "grave_moon":
		_rolls(z, since, act)

func blow(z: Dictionary, _mat: int, _o: Dictionary) -> void:
	match String(z["kind"]):
		"grave_moon":
			c.sound(MOON, "cast", 0.7)
			c.fx.rig.add_trauma(0.14)
		"grave_crater", "ons_blast":
			_strikes(z, c.between(4.0, 6.5))
		"grave_cover":
			_strikes(z, 4.2)
		"grave_glare":
			_shines(z)

# ---------------------------------------------------------------- a moon that rolls

func _rises(z: Dictionary, q: float, left: float) -> void:
	c.ground_of(z, MOON, 0.15 + 0.4 * q * q, minf(1.0, 0.4 + q), 0.4 * q, 0.6)
	var r := float(z["r"]) / M * 1.25
	var foot := _at(z["x"], z["y"])
	_moon(foot + Vector3(0, r * lerpf(-1.0, 0.85, smoothstep(0.1, 0.9, q)), 0), r, float(z["id"]), 0.3 + 0.8 * q, q * 0.8, 0.0, 0.12 * clampf(1.0 - left / 0.12, 0.0, 1.0))
	if c.beat("rise%d" % int(z["id"]), 0.05):
		c.craft.streak(foot + c.way(c.between(0.0, TAU)) * r * 0.8, c.way(c.between(0.0, TAU), 1.0) * c.between(1.0, 2.6), foot.y, c.between(0.06, 0.13), 0.05, 0.7, c.tone(MOON, 0.2), 0.0, -10.0, 0.8, 0.0, 0.3)
		c.matter.puff(foot, c.between(0.8, 1.4), 0.9, c.matter.earth(0.34), Vector3(0, 0.5, 0))
	if z.has("path"):                                    # its way: the ground trembles along it
		var a := Hazards.path_point(z["path"], 0.0)
		var e := Hazards.path_point(z["path"], minf(1.0, 0.25 + q))
		if not z["path"]["orbit"] and c.beat("way%d" % int(z["id"]), 0.04):
			var p := a.lerp(e, c.between(0.0, 1.0))
			c.lick(_at(p.x, p.y), MOON, left)

func _rolls(z: Dictionary, since: float, act: float) -> void:
	var x: float = z["x"]
	var y: float = z["y"]
	var was: Vector2 = z.get("was", Vector2(x, y))
	var v := Vector2(x, y) - was
	z["was"] = Vector2(x, y)
	z["rolled"] = float(z.get("rolled", 0.0)) + v.length() / maxf(1.0, float(z["r"]) * 1.25)
	if v.length() > 0.1:
		z["way"] = atan2(-v.y, v.x)
	var a: float = z.get("way", 0.0)
	if not c.seen(x, y, 1.5):
		return
	var r := float(z["r"]) / M * 1.25
	var foot := _at(x, y)
	_moon(foot + Vector3(0, r * 0.82, 0), r, float(z["id"]), 1.0, -float(z["rolled"]), a)
	c.lamp(foot + Vector3(0, 1.0, 0.3), BossMatter.LAMP[MOON], 1.3, 5.0)
	c.lay(foot, Vector2.ONE * r * 1.15, 0.0, Color(8.0 * MOON, 0, 0, 0), 0.55, 1.0, 0.6, 0.2)
	if c.beat("furrow%d" % int(z["id"]), 0.09):          # it grinds a furrow into the stone
		c.keep(foot - c.way(a) * 0.3, Vector2(0.55, r * 0.75), a, Color(8.0 * MOON + 3.0, 1.0, 0, 0), 0.9, 0.7, c.time * 5.0)
	if c.beat("grind%d" % int(z["id"]), 0.035):
		c.craft.slab(foot - c.way(a) * r * 0.6 + c.way(a + PI * 0.5) * c.between(-0.6, 0.6) * r, a, c.between(0.25, 0.5), c.between(0.3, 0.9), c.between(0.05, 0.2), c.between(0.5, 0.9))
		c.craft.streak(foot - c.way(a) * r * 0.5, c.way(a + PI + c.between(-0.7, 0.7), 0.7) * c.between(1.5, 4.0), foot.y, c.between(0.05, 0.12), 0.06, 0.7, c.tone(MOON, 0.6), 0.1, -11.0, 0.8, 0.0, 0.3)
		c.matter.puff(foot - c.way(a) * r * 0.8 + Vector3(0, 0.2, 0), c.between(1.0, 1.7), 1.0, c.matter.earth(0.36), Vector3(0, 0.6, 0))
	if act - since < 0.04 and not z.get("laid", false):
		z["laid"] = true
		if z.has("path") and z["path"]["orbit"] and sim.hazards.list.any(func(h): return h["owner"] == z["owner"] and h.get("release", false)):
			return                                       # it leaves its orbit and flies on
		c.crush("moon", foot, r, MOON)
		c.plant("moon", foot + Vector3(0, r * 0.62, 0), c.between(0.0, TAU), Vector3.ONE * r * 2.0, STONE, 3.5, {"grow": 0.01, "glow": 0.25})

# ---------------------------------------------------------------- a moon that falls

## Its shadow lies on the ground before it.
func _shadow(z: Dictionary, q: float) -> void:
	c.lay(_at(z["x"], z["y"]), Vector2.ONE * float(z["r"]) / M * (0.35 + 0.6 * q), 0.0, Color(8.0 * NIGHT, 0, 0, 0), 0.0, 1.0, 0.75 * q, 0.9)

func _falls(z: Dictionary, left: float) -> void:
	if left > DROP:
		return
	var u := 1.0 - left / DROP
	var r := float(z["r"]) / M * 0.95
	var foot := _at(z["x"], z["y"])
	var h := c.chance(float(z["id"]))
	var from := Vector3(-2.4 + 4.0 * h, 11.0, -3.2)
	var p := foot + from * (1.0 - u * u) + Vector3(0, r * 0.7, 0)
	_moon(p, r, float(z["id"]), 1.2, u * 3.0, h * 6.0)
	c.shine(p, 2.2 * r, BossMatter.halo(MOON) * 0.8)
	c.lamp(p, BossMatter.LAMP[MOON], 1.8, 7.0)
	if c.beat("fall%d" % int(z["id"]), 0.025):
		c.craft.streak(p + from.normalized() * r * 0.8, from.normalized() * c.between(1.0, 3.0) + Vector3(c.between(-0.8, 0.8), 0, c.between(-0.8, 0.8)), foot.y, c.between(0.05, 0.12), 0.16, 0.5, Color(0.86, 0.80, 1.0), 0.8, -3.0, 0.8)
		c.matter.puff(p + from.normalized() * r, 1.2 * r, 0.7, BossMatter.HAZE[MOON], from.normalized())

func _strikes(z: Dictionary, stays: float) -> void:
	var r := float(z["r"]) / M
	c.sound(MOON, "big" if r > 1.5 else "hit")
	c.fx.rig.add_trauma(0.18 + 0.10 * r)
	c.trace(z, MOON, 3.4, 1.0)
	if not c.seen(z["x"], z["y"], 1.0):
		return
	var foot := _at(z["x"], z["y"])
	c.crater(z["x"], float(z["y"]) + Hazards.FEET, r, MOON, 1.0)
	c.matter.thud(foot, r * 2.6, 1.0)
	c.fx.flare(foot + Vector3(0, 0.5, 0), Color(0.90, 0.88, 1.0), minf(1.2 + r, 3.4))
	c.fx.flash(foot + Vector3(0, 1.0 + 2.2 * r, 1.0 + r), BossMatter.LAMP[MOON], 7.0, 5.0 + 3.0 * r, 0.35)      # beside the moon, not in it: it stays stone
	c.fx.bend(foot + Vector3(0, 0.3, 0), r * 1.6, 0.4, 0.2)
	c.spray(foot + Vector3(0, 0.3, 0), foot.y, 22, 3.0 + r * 1.5, MOON)
	c.crush("moon", foot, r * 0.95, MOON)
	# it lies half in its crater and crumbles only late
	c.plant("moon", foot + Vector3(0, r * 0.38, 0), c.between(0.0, TAU), Vector3.ONE * r * 1.9, STONE, stays, {"grow": 0.02, "glow": 0.35})

# ---------------------------------------------------------------- Hinter den Mond

## All his stars run together over him; their light already lies on the ground, and behind each moon lies its shadow.
func _gathers(z: Dictionary, left: float) -> void:
	var b := c.boss_of(z)
	if b.is_empty():
		return
	var whole: float = float(z["warning"]) - float(z["from"])
	var q := clampf(1.0 - left / whole, 0.0, 1.0)
	var p := _globe(b) + Vector3(0, 1.6 * smoothstep(0.0, 0.5, q), 0)
	if q <= 0.0:
		return
	var last := clampf(1.0 - left / 0.3, 0.0, 1.0)
	c.shine(p, 0.5 + 1.6 * q + 2.0 * last, Color(2.2, 2.2, 3.0) * (0.3 + 0.7 * q))
	c.shine(p, 5.0 + 4.0 * q, Color(0.30, 0.28, 0.62) * (0.4 + 1.2 * q))
	c.lamp(p, Color(0.82, 0.82, 1.0), 2.0 + 6.0 * q * q, 18.0)
	_shades(z, 0.85 * smoothstep(0.0, 0.35, q))
	for k in 2:
		if c.beat("star%d" % k, 0.03):
			var off := c.way(c.between(0.0, TAU), c.between(-0.3, 1.0)) * c.between(2.0, 5.0)
			c.craft.streak(p + off, -off * 1.7, p.y - 8.0, 0.06, 0.18, 0.55, Color(0.88, 0.88, 1.0), 1.0, 0.0, 0.2)
	if c.beat("beam", 0.06):
		var a := c.between(0.0, TAU)
		var g := c.ground_at(float(z["x"]) + cos(a) * 9.0 * M, float(z["y"]) + Hazards.FEET - sin(a) * 9.0 * M)
		c.craft.strand(p, g, 0.08 + 0.25 * q, 0.0, Color(0.78, 0.78, 1.0), 0.16, 0.0, 0.5 * q, 0.0, 0.5)

func _shades(z: Dictionary, k: float) -> void:
	var o := Vector2(z["x"], z["y"])
	for q: Vector2 in z["covers"]:
		var d := (q - o).normalized()
		var mid := q + d * float(z["r"]) * 0.5
		c.lay(_at(mid.x, mid.y), Vector2(float(z["r"]) * 0.5, float(z["width"]) * 0.5) / M, atan2(-d.y, d.x), Color(8.0 * NIGHT + 3.0, 0, 0, 0), 0.0, BossCraft.PAST, k, 0.4)      # safe: dark, without the glowing edge of a danger

## The light breaks over everything that has no shadow.
func _shines(z: Dictionary) -> void:
	var b := c.boss_of(z)
	var p := (_globe(b) if not b.is_empty() else _at(z["x"], z["y"], 2.0)) + Vector3(0, 1.6, 0)
	c.fx.audio.play("e_light_big", 1.0)
	c.sound(MOON, "big", 0.8)
	c.fx.rig.add_trauma(0.5)
	c.fx.flare(p, Color(0.94, 0.94, 1.0), 8.0)
	c.fx.flash(p, Color(0.84, 0.84, 1.0), 70.0, 30.0, 0.7)
	c.fx.bend(p, 8.0, 0.8, 0.35)
	var covers: Array = z["covers"]
	for i in 30:
		var a := i * TAU / 30.0 + c.between(-0.06, 0.06)
		var far := c.between(8.0, 13.0)
		for q: Vector2 in covers:                        # a moon in its way takes it
			var d := q - Vector2(z["x"], z["y"])
			if absf(U.adiff(rad_to_deg(a), U.pdir(0, 0, d.x, d.y))) < rad_to_deg(atan2(float(z["width"]) * 0.5, d.length())):
				far = minf(far, d.length() / M)
		var g := c.ground_at(float(z["x"]) + cos(a) * far * M, float(z["y"]) + Hazards.FEET - sin(a) * far * M)
		c.craft.strand(p, g, c.between(0.25, 0.65), 0.0, Color(0.84, 0.84, 1.0), c.between(0.25, 0.5), 0.0, 0.9, 0.0, 0.5)
	for q: Vector2 in covers:                            # the moons glow up on their bright side and break
		var foot := _at(q.x, q.y)
		c.spray(foot + Vector3(0, 0.9, 0), foot.y, 16, 4.5, MOON)
		c.matter.puff(foot + Vector3(0, 0.6, 0), 2.6, 1.2, c.matter.earth(0.4))

# ---------------------------------------------------------------- Ewige Nacht

## The night closes round her, and out of it the great moon comes down on her.
func final(_b: Dictionary, q: float, ebb: float) -> void:
	var hx := sim.hero.x
	var hy := sim.hero.y
	c.closing(NIGHT, q, ebb, lerpf(12.5, 1.6, q), 0.9, 0.7)
	var foot := c.ground_at(hx, hy)
	var u := q * q
	var p := foot + Vector3(-3.4, 15.0, -9.0).lerp(Vector3(-0.2, 4.4, -3.0), u)
	c.lay(foot, Vector2.ONE * lerpf(1.0, 3.4, q), 0.0, Color(8.0 * NIGHT, 0, 0, 0), 0.0, 1.0, 0.85 * q * ebb, 0.5)
	if ebb < 0.4:
		return
	_moon(p, 2.7, 5.0, 0.7 + 1.3 * q, c.time * 0.35, 0.6)
	c.shine(p, 8.0, BossMatter.halo(MOON) * (0.4 + 0.9 * q))
	c.lamp(p, BossMatter.LAMP[MOON], 2.0 + 4.0 * q, 16.0)
	if c.beat("great", 0.03):
		var off := c.way(c.between(0.0, TAU), c.between(-1.0, 1.0)).normalized() * 2.7
		c.craft.streak(p + off, Vector3(0.6, 2.4, 0.8) + off * 0.3, foot.y, c.between(0.06, 0.16), 0.2, 0.8, Color(0.84, 0.78, 1.0), 0.7, -2.0, 0.6)
		c.matter.puff(p + off, c.between(1.6, 2.6), 1.0, BossMatter.HAZE[MOON], Vector3(0.4, 1.4, 0))

func doom(_b: Dictionary) -> void:
	c.end_of_all([MOON, NIGHT])
	var foot := c.ground_at(sim.hero.x, sim.hero.y)
	c.matter.thud(foot, 11.0, 1.0)
	c.spray(foot + Vector3(0, 0.5, 0), foot.y, 50, 9.0, MOON)
	for i in 7:
		var a := i * TAU / 7.0 + c.between(-0.3, 0.3)
		var r := c.between(0.5, 1.2)
		c.plant("moon", foot + c.way(a) * c.between(2.0, 4.5) + Vector3(0, r * 0.35, 0), a, Vector3.ONE * r * 2.0, STONE, 3.5, {"grow": 0.05, "glow": 0.3})
