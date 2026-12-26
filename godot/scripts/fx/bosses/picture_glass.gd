extends BossPicture
## Die Glasheilige (Boss-Design E6e; Doryani and Graf Geonor of Path of Exile 2): blades of light out of the rose window
## behind her head that burn glowing tracks into the stone, stained glass that falls, sticks in the ground and bursts.

const GLASS := BossMatter.GLASS
## The panes of her window: red, gold, rose, clear, a little blue.
const PANES: Array[Color] = [Color(0.66, 0.05, 0.09), Color(0.85, 0.48, 0.10), Color(0.72, 0.16, 0.24), Color(0.80, 0.66, 0.44), Color(0.08, 0.16, 0.46)]
const LOOKS := {
	"glass_ray": [GLASS, "own", {}],
	"glass_mirror": [GLASS, "own", {}],
	"glass_shard": [GLASS, "own", {}],
	"glass_wing": [GLASS, "own", {}],
	"glass_gaze": [GLASS, "own", {}],
	"glass_rage": [GLASS, "own", {}],
}
const HEAD := 132.0               # her rose window over her foot (art pixels; BossView._glass)

func tint() -> Color:
	return Color(1.0, 0.86, 0.70)

func takes(z: Dictionary, mat: int) -> bool:
	return mat == GLASS and z["kind"] == "ons_blast"

func _at(x: float, y: float, h: float = 0.0) -> Vector3:
	return c.ground_at(x, y + Hazards.FEET) + Vector3(0, h, 0)

func _head(b: Dictionary) -> Vector3:
	return U.fig3(b["x"], float(b["y"]) - 3.0, HEAD + float(b["court"]["hop"])) + Vector3(0, sim.map.floor_h(b["x"], b["y"]) / M, 0)

func source(z: Dictionary, b: Dictionary) -> Vector3:
	return _head(b) if U.pdist(z["x"], z["y"], b["x"], float(b["y"]) - Hazards.FEET) < 30.0 else Vector3.INF

func frame(b: Dictionary) -> void:
	var q := rising(b)
	var p := _head(b)
	c.shine(p, 1.1 + 1.4 * q, BossMatter.halo(GLASS) * (0.7 + 1.3 * q))
	c.lamp(p, BossMatter.LAMP[GLASS], 0.8 + 2.2 * q, 7.0)
	if q > 0.0 and c.beat("gathers", lerpf(0.10, 0.03, q)):          # light runs together in the window
		var off := c.way(c.between(0.0, TAU), c.between(-0.6, 0.9)) * c.between(1.2, 2.6)
		c.craft.streak(p + off, -off * 2.2, p.y - 6.0, 0.05, 0.14, 0.42, c.tone(GLASS, 1.0), 1.0, 0.0, 0.2)

## A pane that hangs in the air this picture: turned to `yaw`, tipped by `tip`.
func _pane(p: Vector3, yaw: float, tip: float, size: float, i: int, glow: float, flash: float = 0.0, gone: float = 0.0) -> void:
	c.thing("pane", Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3(1, 0, 0), tip) * Basis.from_scale(Vector3(size, size, size)), p), PANES[posmod(i, PANES.size())], i * 7.0, glow, flash, gone)

func signs(z: Dictionary, _mat: int, _o: Dictionary, q: float, left: float) -> bool:
	match String(z["kind"]):
		"glass_ray":
			_dawns(z, q, left)
		"glass_mirror":
			_mirror(z, q, 0.0)
			_dawns(z, q, left)
		"glass_shard", "ons_blast":
			c.ground_of(z, GLASS, 0.16 + 0.45 * q * q, minf(1.0, 0.25 + q), 0.50 * smoothstep(0.0, 0.4, q), fmod(float(z["id"]) * 0.618, 1.0))
			_falls(z, left)
		"glass_gaze":
			_opens(z, q, left)
		"glass_wing":
			c.ground_of(z, GLASS, 0.12 + 0.40 * q * q, minf(1.0, 0.25 + q), 0.0, 0.4)
			_spreads(z, q)
		_:
			return false
	return true

func body(z: Dictionary, _mat: int, _o: Dictionary, since: float, act: float) -> void:
	match String(z["kind"]):
		"glass_ray":
			c._ray(z, GLASS, {}, since, act)
			_sears(z, act)
		"glass_mirror":
			_mirror(z, 1.0, clampf((act - since) / 0.25, 0.0, 1.0))
			c._ray(z, GLASS, {}, since, act)
			_sears(z, act)
		"glass_rage":
			_wreath(z, since, act)

func blow(z: Dictionary, _mat: int, _o: Dictionary) -> void:
	match String(z["kind"]):
		"glass_ray", "glass_mirror":
			c.sound(GLASS, "cast")
			c.fx.rig.add_trauma(0.16)
			c.trace(z, GLASS, 3.4, 1.0)
		"glass_shard", "ons_blast":
			_shatters(z)
		"glass_wing":
			_sweeps(z)
		"glass_gaze":
			_blinds(z)
		"glass_rage":
			c.sound(GLASS, "cast")

# ---------------------------------------------------------------- light

## Before a ray burns, its light already lies on the stone, thin and pale, and dust glitters in it.
func _dawns(z: Dictionary, q: float, left: float) -> void:
	if not c.ground_of(z, GLASS, 0.10 + 0.42 * q * q + 0.4 * clampf(1.0 - left / 0.15, 0.0, 1.0), minf(1.0, 0.2 + 1.2 * q), 0.0, fmod(float(z["id"]) * 0.618, 1.0)):
		return
	if not c.beat("dawn%d" % int(z["id"]), 0.05):
		return
	var a := deg_to_rad(float(z["angle"]))
	var span := c.cut(z)
	var p := _at(float(z["x"]) + cos(a) * lerpf(span.x, span.y, c.between(0.0, 1.0)), float(z["y"]) - sin(a) * lerpf(span.x, span.y, 0.5), 0.0)
	var u := lerpf(span.x, span.y, c.between(0.0, 1.0))
	p = _at(float(z["x"]) + cos(a) * u, float(z["y"]) - sin(a) * u, c.between(0.05, 0.9))
	c.craft.streak(p, Vector3(c.between(-0.2, 0.2), c.between(0.1, 0.6), 0), p.y - 1.0, 0.03, 0.04, 0.7, c.tone(GLASS, 1.0), 1.0, 0.0, 0.5)

## Where a ray runs, the stone melts along its middle and spits; it keeps glowing for a while.
func _sears(z: Dictionary, _act: float) -> void:
	var a := deg_to_rad(float(z["angle"]))
	var span := c.cut(z)
	for k in 2:
		if not c.beat("sear%d_%d" % [int(z["id"]), k], 0.035):
			continue
		var u := lerpf(span.x, span.y, c.between(0.0, 1.0))
		var p := _at(float(z["x"]) + cos(a) * u, float(z["y"]) - sin(a) * u)
		c.craft.streak(p + Vector3(0, 0.1, 0), Vector3(c.between(-1.6, 1.6), c.between(1.5, 4.5), c.between(-1.2, 1.2)), p.y, c.between(0.04, 0.09), 0.08, c.between(0.4, 0.9), Color(1.0, 0.62, 0.24), 1.0, -11.0, 1.0)
		if k == 0:
			c.matter.puff(p + Vector3(0, 0.2, 0), c.between(0.7, 1.2), 0.9, Color(0.20, 0.17, 0.15, 0.26), Vector3(0, 1.0, 0))
	if z.has("sweep_from") and c.beat("melt%d" % int(z["id"]), 0.16):        # a ray that turns leaves one track beside the other
		c.trace(z, GLASS, 1.4, 0.55)

## Two great panes above her: the light breaks in them and falls down the field.
func _mirror(z: Dictionary, q: float, burns: float) -> void:
	var p := _at(z["x"], z["y"], 1.5 + 0.12 * sin(c.time * 2.0 + float(z["id"])))
	if not c.seen(z["x"], z["y"], 2.0):
		return
	var a := deg_to_rad(float(z["angle"]))
	var up := clampf(q * 2.5, 0.0, 1.0)
	_pane(p, a + PI * 0.5, -0.25, 2.7 * up, int(z["id"]) % 2, 0.5 + 0.7 * q + 0.8 * burns)
	for i in 4:
		var s := c.chance(float(z["id"]) + i * 3.0)
		_pane(p + c.way(a + PI * 0.5) * (i - 1.5) * 0.75 + Vector3(0, -0.5 + 1.1 * s, 0.1), a + PI * 0.5 + 0.6 * (s - 0.5), 0.5 * sin(c.time + i), (0.5 + 0.4 * s) * up, i + int(z["id"]), 0.5 + 0.8 * burns)
	c.shine(p, (1.0 + 1.2 * burns) * up, BossMatter.halo(GLASS) * (0.6 + 1.6 * maxf(burns, q * q)))
	c.lamp(p, BossMatter.LAMP[GLASS], 1.0 * q + 1.6 * burns, 6.0)

# ---------------------------------------------------------------- glass that falls

const DROP := 0.62

func _falls(z: Dictionary, left: float) -> void:
	if left > DROP:
		return
	var u := 1.0 - left / DROP
	var foot := _at(z["x"], z["y"])
	var h := c.chance(float(z["id"]))
	var k := float(z["r"]) / M
	var p := foot + Vector3(-1.6 + 3.2 * h, 9.5, -2.4) * (1.0 - u * u) + Vector3(0, k * 0.8, 0)
	for i in 3:
		var off := Vector3((i - 1) * 0.34 * k, 0.5 * k * float(i % 2), 0.1 * i)
		_pane(p + off, h * 6.0 + c.time * (4.0 + i), 0.5 + 0.4 * i, k * (1.7 if i == 1 else 1.0), i + int(z["id"]), 0.9)
	c.shine(p, 0.9 * k, BossMatter.halo(GLASS))
	if c.beat("drop%d" % int(z["id"]), 0.03):
		c.craft.streak(p, Vector3(c.between(-0.6, 0.6), c.between(0.5, 2.0), 0), foot.y, 0.05, 0.16, 0.4, c.tone(GLASS, 1.0), 1.0, -4.0, 0.8)

## It bursts: great panes stay stuck in the ground, the small ones fly.
func _shatters(z: Dictionary) -> void:
	c.sound(GLASS, "hit")
	c.fx.rig.add_trauma(0.13)
	c.trace(z, GLASS, 3.0, 1.0)
	if not c.seen(z["x"], z["y"], 1.0):
		return
	var foot := _at(z["x"], z["y"])
	var k := float(z["r"]) / M
	c.crater(z["x"], float(z["y"]) + Hazards.FEET, k, GLASS, 0.6)
	c.fx.flare(foot + Vector3(0, 0.6, 0), Color(1.0, 0.93, 0.78), minf(1.0 + k, 3.0))
	c.fx.flash(foot + Vector3(0, 1.0, 0), BossMatter.LAMP[GLASS], 13.0, 6.0, 0.3)
	_stand(foot, k, 5, c.between(3.5, 6.0))
	_burst(foot + Vector3(0, 0.4, 0), 16, 3.0 + 2.0 * k)

## Panes stuck in the ground round a place.
func _stand(foot: Vector3, k: float, n: int, life: float) -> void:
	for i in c.craft.some(n):
		var a := i * 2.39996 + c.between(0.0, 0.8)
		var s := k * c.between(0.75, 1.5) * (1.0 if i < 2 else 0.65)
		c.plant("pane", foot + c.way(a) * k * c.between(0.15, 0.75) + Vector3(0, s * 0.22, 0), c.between(0.0, TAU), Vector3.ONE * s, PANES[c.craft._rng.randi() % PANES.size()], life * c.between(0.6, 1.0), {"grow": 0.05, "glow": c.between(0.25, 0.5), "lean": c.between(-0.55, 0.55)})

func _burst(p: Vector3, n: int, fast: float) -> void:
	for i in c.craft.some(n):
		var v := c.way(c.between(0.0, TAU), c.between(0.4, 1.4)) * fast * c.between(0.4, 1.1)
		c.craft.streak(p, v, p.y - 0.4, c.between(0.05, 0.15), 0.07, c.between(0.6, 1.2), PANES[c.craft._rng.randi() % PANES.size()].lightened(0.25), 0.8, -12.0, 0.9, 0.0, 1.0)

# ---------------------------------------------------------------- her wings

## Her feathers of glass spread over the fan they will cut.
func _spreads(z: Dictionary, q: float) -> void:
	var b := c.boss_of(z)
	if b.is_empty():
		return
	for i in 7:
		var u := (i + 0.5) / 7.0 - 0.5
		var a := deg_to_rad(float(z["angle"]) + float(z["span"]) * u * 0.9)
		var far := (0.8 + 1.2 * q) + 0.2 * sin(c.time * 6.0 + i)
		_pane(_at(z["x"], z["y"], 1.5 + 0.5 * q) + c.way(a) * far, a + PI * 0.5, -0.9, 0.55 + 0.35 * q, i, 0.4 + 0.8 * q)

## They cut through it: a row of panes flies out along the ground, the stone splits under them.
func _sweeps(z: Dictionary) -> void:
	c.sound(GLASS, "hit")
	c.fx.audio.play("e_ice_hit", 0.8)
	c.fx.rig.add_trauma(0.2)
	c.trace(z, GLASS, 3.0, 1.0)
	var from := _at(z["x"], z["y"], 0.7)
	c.fx.flash(from, BossMatter.LAMP[GLASS], 13.0, 8.0, 0.28)
	for i in c.craft.some(26):
		var u := (i % 13 + 0.5) / 13.0 - 0.5
		var a := deg_to_rad(float(z["angle"]) + float(z["span"]) * u)
		var v := c.way(a, 0.06) * c.between(13.0, 19.0) * (1.0 if i < 13 else 0.7)
		c.craft.streak(from + c.way(a) * 0.8, v, from.y - 0.7, c.between(0.12, 0.24), 0.05, c.between(0.22, 0.32), PANES[i % PANES.size()].lightened(0.2), 0.9, -3.0, 0.4, 0.004 * i, 1.0)
	for i in c.craft.some(34):                           # blades of glass break out of the ground behind them, row after row
		var far := sqrt((i + 0.5) / 34.0)
		var a := deg_to_rad(float(z["angle"]) + float(z["span"]) * (fmod(i * 0.61803399, 1.0) - 0.5) * 0.96)
		var p := _at(z["x"], z["y"]) + c.way(a) * float(z["r"]) / M * (0.22 + 0.74 * far)
		var s := c.between(0.55, 1.05) * (0.7 + 0.5 * far)
		c.plant("pane", p + Vector3(0, 0.30 * s, 0), a + PI * 0.5 + c.between(-0.5, 0.5), Vector3(s * 0.75, s * 1.35, s), PANES[i % PANES.size()], c.between(0.7, 1.5), {"delay": 0.03 + 0.10 * far, "grow": 0.05, "glow": c.between(0.35, 0.7), "lean": c.between(-0.5, 0.2)})
		if i % 3 == 0:
			c.craft.streak(p + Vector3(0, 0.2, 0), c.way(a, 0.7) * c.between(1.5, 4.0), p.y, 0.05, 0.1, 0.7, c.tone(GLASS, 1.0), 1.0, -11.0, 0.8, 0.05 + 0.10 * far)
	for i in 7:
		var a := deg_to_rad(float(z["angle"]) + float(z["span"]) * ((i + 0.5) / 7.0 - 0.5) * 0.95)
		var p := _at(z["x"], z["y"]) + c.way(a) * float(z["r"]) / M * c.between(0.55, 0.92)
		var s := c.between(0.7, 1.3)
		c.plant("pane", p + Vector3(0, 0.22 * s, 0), a + PI * 0.5, Vector3.ONE * s, PANES[i % PANES.size()], c.between(2.0, 3.6), {"delay": 0.10, "grow": 0.05, "glow": 0.35, "lean": c.between(-0.4, 0.4)})

# ---------------------------------------------------------------- Sieh nicht hin

## Where the light opens: over her own head, or, the second, over an empty place across the field.
func _eye(z: Dictionary) -> Vector3:
	var b := c.boss_of(z)
	if z.get("second", false) or b.is_empty():
		return _at(z["x"], z["y"], 2.6)
	return _head(b)

func _rose(p: Vector3, r: float, glow: float, flash: float, turn: float) -> void:
	for row in 2:
		var n := 8 + 5 * row
		for i in n:
			var a := i * TAU / n + turn * (1.0 if row == 0 else -0.7)
			var far := r * (0.52 + 0.55 * row)
			var out := Vector3(cos(a), sin(a), 0.0)
			var b := Basis(Vector3(0, 0, 1), a - PI * 0.5) * Basis.from_scale(Vector3(0.62, 0.95, 0.8) * r * (0.55 + 0.10 * row))
			c.thing("pane", Transform3D(b, p + out * far + Vector3(0, 0, -0.05 * row)), PANES[(i + row) % PANES.size()], i * 7.0 + row, glow, flash)

func _opens(z: Dictionary, q: float, left: float) -> void:
	var p := _eye(z)
	var r := 0.35 + 1.55 * smoothstep(0.0, 0.85, q)
	var last := clampf(1.0 - left / 0.35, 0.0, 1.0)
	_rose(p, r, 0.5 + 1.4 * q * q + 2.0 * last, 0.6 * last, c.time * 0.7)
	c.shine(p, r * (0.9 + 1.6 * last), BossMatter.core(GLASS) * (0.25 + 0.75 * q * q))
	c.shine(p, r * 3.4, BossMatter.halo(GLASS) * (0.5 + 1.4 * q))
	c.lamp(p + Vector3(0, 0, 0.5), BossMatter.LAMP[GLASS], 2.0 + 5.0 * q * q, 14.0)
	if c.beat("rays%d" % int(z["id"]), 0.05):            # blades of light feel their way over the floor
		var a := c.between(0.0, TAU)
		var far := c.between(3.0, 9.0)
		c.craft.strand(p, c.ground_at(float(z["x"]) + cos(a) * far * M, float(z["y"]) + Hazards.FEET - sin(a) * far * M), 0.10 + 0.22 * q, 0.0, BossMatter.LAMP[GLASS], 0.16, 0.0, 0.5 * q, 0.0, 0.5)
	if c.beat("gz%d" % int(z["id"]), 0.03):
		var off := c.way(c.between(0.0, TAU), c.between(-0.4, 1.0)) * c.between(1.6, 3.4)
		c.craft.streak(p + off, -off * 1.8, p.y - 6.0, 0.05, 0.16, 0.5, c.tone(GLASS, 1.0), 1.0, 0.0, 0.2)

## Its light breaks out over everything; whoever looked at it burns.
func _blinds(z: Dictionary) -> void:
	var p := _eye(z)
	c.sound(GLASS, "big", 1.0)
	c.fx.rig.add_trauma(0.4)
	c.fx.flare(p, Color(1.0, 0.96, 0.84), 7.0)
	c.fx.flash(p, BossMatter.LAMP[GLASS], 60.0, 26.0, 0.6)
	c.fx.bend(p, 6.0, 0.7, 0.3)
	for i in 22:
		var a := i * TAU / 22.0 + c.between(-0.08, 0.08)
		var far := c.between(5.0, 12.0)
		var g := c.ground_at(float(z["x"]) + cos(a) * far * M, float(z["y"]) + Hazards.FEET - sin(a) * far * M)
		c.craft.strand(p, g, c.between(0.4, 1.1), 0.0, BossMatter.LAMP[GLASS], c.between(0.3, 0.55), 0.0, 0.9, 0.0, 0.5)
		c.keep(p * Vector3(1, 0, 1) + (g - p) * Vector3(0.62, 0, 0.62) + Vector3(0, g.y, 0), Vector2(far * 0.36, 0.20), a, Color(8.0 * GLASS + 3.0, 0, 0, 0), 2.6, 0.7, i * 0.37)
	_burst(p, 26, 6.5)

# ---------------------------------------------------------------- the last phase

## A wreath of panes that turns and closes; one side of it is open.
func _wreath(z: Dictionary, since: float, act: float) -> void:
	var x: float = z["x"]
	var y: float = z["y"]
	var R: float = (float(z["r"]) + float(z["inner"])) * 0.5
	if not c.seen(x, y, R / M):
		return
	var up := clampf(since / 0.15, 0.0, 1.0) * clampf((act - since) / 0.25, 0.0, 1.0)
	c.ground_of(z, GLASS, 0.6 * up, 1.0, 0.0, 0.3)
	var gap := Hazards.gap_angle(z)
	var free: float = z["gap_w"]
	var n := 26
	for i in n:
		var a := gap + free * 0.5 + (i + 0.5) * (360.0 - free) / n
		var h := c.chance(i * 3.1)
		_pane(_at(x + U.ldx(R, a), y + U.ldy(R, a), 0.55 + 0.4 * h), deg_to_rad(a + 90.0) + 0.5 * sin(c.time * 3.0 + i), 0.3 * (h - 0.5), (0.8 + 0.5 * h) * up, i, 0.9)
	c.lamp(_at(x, y, 1.4), BossMatter.LAMP[GLASS], 1.6 * up, 7.0)

# ---------------------------------------------------------------- Glasgericht

## A cathedral of glass closes round her: panes taller than she is hang in three rings, turn their points to her and come
## nearer, and behind them it grows light.
func final(b: Dictionary, q: float, ebb: float) -> void:
	var hx := sim.hero.x
	var hy := sim.hero.y
	var edge := lerpf(12.0, 1.5, q)
	c.closing(GLASS, q, ebb, edge + 0.6, 0.5, 0.55)
	for row in 3:
		var n := 14 + 4 * row
		for i in n:
			var h := c.chance(i * 5.7 + row * 31.0)
			var a := (i + 0.5 * row) * TAU / n + c.time * (0.10 if row % 2 == 0 else -0.08)
			var far := edge * (1.0 + 0.10 * row) + 0.5 * h
			var g := smoothstep(0.02 + 0.10 * row, 0.22 + 0.10 * row, q) * ebb
			var x := hx + cos(a) * far * M
			var y := hy - sin(a) * far * M
			if g <= 0.02 or not c.seen(x, y, 1.0):
				continue
			var p := c.ground_at(x, y) + Vector3(0, 1.1 + 1.35 * row + 0.2 * sin(c.time * 1.7 + i), 0)
			_pane(p, a + PI * 0.5, 0.35 * q * (row + 1), (1.3 + 0.8 * h) * g, i + row * 2, 0.30 + 0.38 * q * q, 0.10 * clampf((q - 0.94) / 0.06, 0.0, 1.0))
	var p := _head(b)
	_rose(p, 1.0 + 1.3 * q, (0.6 + 1.5 * q) * ebb, 0.0, c.time * 0.5)
	c.lamp(p, BossMatter.LAMP[GLASS], (2.0 + 5.0 * q) * ebb, 15.0)
	if c.beat("judge", 0.04) and ebb >= 1.0:
		var a := c.between(0.0, TAU)
		c.craft.strand(c.ground_at(hx + cos(a) * edge * M, hy - sin(a) * edge * M) + Vector3(0, c.between(1.0, 3.6), 0), c.ground_at(hx, hy) + Vector3(0, 0.6, 0), 0.05 + 0.10 * q, 0.0, BossMatter.LAMP[GLASS], 0.12, 0.0, 0.5 * q, 0.0, 0.5)

func doom(_b: Dictionary) -> void:
	c.end_of_all([GLASS])
	var foot := c.ground_at(sim.hero.x, sim.hero.y)
	_stand(foot, 2.6, 14, 3.2)
	_burst(foot + Vector3(0, 1.0, 0), 44, 8.0)
