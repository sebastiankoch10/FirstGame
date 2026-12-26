extends BossPicture
## Die Aschebraut (Boss-Design E6g; the King in the Mists of Path of Exile 2): a train of fire she draws behind her,
## embers in her footprints, a dance whose steps the whole field burns to.

const ASH := BossMatter.ASH
const GLOW := Color(1.0, 0.30, 0.11)
const LOOKS := {
	"ash_trail": [ASH, "own", {}],
	"ash_ring": [ASH, "turn", {"tall": 1.0, "whirl": true}],
	"ash_train": [ASH, "own", {}],
	"ash_rose": [ASH, "fall", {}],
	"ash_hem": [ASH, "burst", {"run": 0.16, "tall": 0.95}],
	"ash_spark": [ASH, "erupt", {}],
	"ash_beat": [ASH, "own", {"run": 0.10, "many": 120.0, "fills": true, "spares": true, "tall": 0.85, "sign": 0.75}],
	"ash_rage": [ASH, "turn", {"whirl": true}],
}

var _last := Vector2.INF          # where her hem was when it last left something

func tint() -> Color:
	return Color(1.0, 0.70, 0.58)

func _at(x: float, y: float, h: float = 0.0) -> Vector3:
	return c.ground_at(x, y + Hazards.FEET) + Vector3(0, h, 0)

## Her hem smoulders: it leaves glowing footprints, embers and ash wherever she goes.
func frame(b: Dictionary) -> void:
	var x: float = b["x"]
	var y: float = b["y"]
	var foot := c.ground_at(x, y)
	var hop: float = b["court"]["hop"]
	c.lamp(foot + Vector3(0, 1.0, 0.2), BossMatter.LAMP[ASH], 1.3 + 1.6 * rising(b), 6.0)
	if hop < 4.0:
		for i in 3:
			var a := c.time * 0.9 + i * TAU / 3.0
			c.matter.blaze(foot + c.way(a) * 0.55 - Vector3(0, 0.10, 0.05), 0.75, 0.55 + 0.2 * sin(c.time * 5.0 + i * 2.0), GLOW, 40.0 + i * 3.0, 0.7, 0.4)
	if _last == Vector2.INF:
		_last = Vector2(x, y)
	var d := Vector2(x, y) - _last
	if d.length() > 34.0:
		var a := atan2(-d.y, d.x)
		if d.length() < 220.0 and hop < 4.0:
			c.keep(c.ground_at(x - d.x * 0.5, y - d.y * 0.5), Vector2(0.42, 0.24), a, Color(8.0 * ASH + 3.0, 0, 0, 0), 2.2, 0.75, c.time * 3.0)
			c.matter.puff(foot + Vector3(0, 0.3, 0), 1.3, 1.4, BossMatter.HAZE[ASH], Vector3(0, 0.5, 0))
		_last = Vector2(x, y)
	if c.beat("embers", 0.07):
		c.craft.streak(foot + Vector3(c.between(-0.6, 0.6), c.between(0.1, 1.4), 0.1), Vector3(c.between(-0.5, 0.5), c.between(0.6, 1.8), 0), foot.y, c.between(0.03, 0.07), 0.05, c.between(0.8, 1.6), c.tone(ASH, 1.0), 0.6, 0.6, 0.8)
	var q := rising(b)
	if q > 0.0 and c.beat("fans", lerpf(0.10, 0.03, q)):
		var a := c.between(0.0, TAU)
		c.craft.streak(foot + c.way(a) * c.between(1.2, 2.2) + Vector3(0, 0.2, 0), c.way(a + PI * 0.6, 0.5) * c.between(2.0, 4.0), foot.y, 0.06, 0.12, 0.6, c.tone(ASH, 1.0), 0.8, 1.0, 1.0)

func signs(z: Dictionary, mat: int, o: Dictionary, q: float, left: float) -> bool:
	match String(z["kind"]):
		"ash_beat":
			c.signs(z, [ASH, "burst", o], q)
			_step(z, smoothstep(0.0, 0.5, q))
		"ash_trail":
			_danced(z, left)
		"ash_train":
			_unrolls(z, mat, q, left)
		_:
			return false
	return true

func body(z: Dictionary, mat: int, _o: Dictionary, since: float, act: float) -> void:
	match String(z["kind"]):
		"ash_beat":
			_step(z, 1.0)
		"ash_trail":
			c.stand(z, mat, {"tall": 0.95}, since, act)
		"ash_train":
			if z.has("sweep_from"):
				c._ray(z, mat, {}, since, act)
			else:
				c.stand(z, mat, {"tall": 0.85, "low": true}, since, act)

## The step whose turn it is lies there again as she danced it: the same pale light, the fire keeps out of it.
func _step(z: Dictionary, k: float) -> void:
	var r := float(z["inner"]) / M
	c.lay(_at(z["x"], z["y"]), Vector2(r, r) * 0.94, 0.0, Color(8.0 * BossMatter.GLASS, 0, 0, 0), 0.26 * k, 1.0, 0.75 * k, fmod(float(z["id"]) * 0.618, 1.0))

func blow(z: Dictionary, mat: int, o: Dictionary) -> void:
	match String(z["kind"]):
		"ash_beat":
			c.blow(z, mat, o)
		"ash_trail":
			c.blow(z, mat, {"run": 0.10, "tall": 0.9})
		"ash_train":
			if z.has("sweep_from"):
				c.sound(mat, "big", 0.9)
				c.fx.rig.add_trauma(0.2)
				c.trace(z, mat, 1.8, 0.7)
			else:
				c.blow(z, mat, {"run": 0.26, "tall": 1.15})

## A step she dances: her train draws a line of embers behind her as she goes; before it burns the embers brighten.
func _danced(z: Dictionary, left: float) -> void:
	var u := clampf((float(z["age"]) - float(z["trace_start"])) / maxf(0.01, float(z["trace_duration"])), 0.0, 1.0)
	if u <= 0.0:
		return
	var a := deg_to_rad(float(z["angle"]))
	var long := float(z["r"]) * u
	var mid := Vector2(float(z["x"]) + cos(a) * long * 0.5, float(z["y"]) - sin(a) * long * 0.5)
	var last := clampf(1.0 - left / 0.3, 0.0, 1.0)
	c.lay(_at(mid.x, mid.y), Vector2(long * 0.5, float(z["width"]) * 0.5) / M, a, Color(8.0 * ASH + 3.0, 0, 0, 0), 0.22 + 0.16 * sin(c.time * 6.0 + float(z["id"])) + 0.5 * last, 1.0, 0.4, fmod(float(z["id"]) * 0.618, 1.0))
	if u < 1.0:
		var p := _at(float(z["x"]) + cos(a) * long, float(z["y"]) - sin(a) * long)
		c.matter.blaze(p - Vector3(0, 0.08, 0), 1.3, 1.5, GLOW, float(z["id"]) * 3.0, 0.95, 0.4)
		if c.beat("dances", 0.03):
			c.craft.streak(p + Vector3(0, 0.3, 0), c.way(a + PI + c.between(-0.6, 0.6), 0.5) * c.between(1.0, 3.5), p.y, 0.07, 0.1, 0.8, c.tone(ASH, 1.0), 0.8, -2.0, 1.0)
	elif c.beat("smoulder%d" % int(z["id"]), 0.07):
		var v := c.between(0.0, long)
		c.lick(_at(float(z["x"]) + cos(a) * v, float(z["y"]) - sin(a) * v), ASH, left)

## Her train runs out over the ground like cloth: a hem of small flames goes ahead of it.
func _unrolls(z: Dictionary, mat: int, q: float, left: float) -> void:
	var g := 0.18 + 0.36 * q * q + 0.5 * clampf(1.0 - left / 0.18, 0.0, 1.0)
	if not c.ground_of(z, mat, g, minf(1.0, 0.15 + 1.15 * q), 0.35 * q, fmod(float(z["id"]) * 0.618, 1.0)):
		return
	var a := deg_to_rad(float(z["angle"]))
	var span := c.cut(z)
	var far := float(z["r"]) * minf(1.0, q * 1.25)
	if far > span.x and far < span.y and q < 0.85:
		for i in 3:
			var v := (i - 1) * float(z["width"]) * 0.32
			var p := _at(float(z["x"]) + cos(a) * far + sin(a) * v, float(z["y"]) - sin(a) * far + cos(a) * v)
			c.matter.blaze(p - Vector3(0, 0.08, 0), 0.8, 0.75 + 0.2 * sin(c.time * 9.0 + i), GLOW, float(z["id"]) * 3.0 + i, 0.9, 0.4)

# ---------------------------------------------------------------- Aschenhochzeit

## The wedding dance: eight pairs of flame waltz round her in a ring that grows smaller, ash falls like petals.
func final(_b: Dictionary, q: float, ebb: float) -> void:
	var hx := sim.hero.x
	var hy := sim.hero.y
	var edge := lerpf(12.0, 2.0, q)
	c.closing(ASH, q, ebb, edge + 0.7, 0.55, 0.75)
	var n := 8
	for i in n:
		var a := i * TAU / n + c.time * (0.35 + 0.5 * q)
		var far := edge + 0.5 * sin(c.time * 1.6 + i * 2.0)
		var x := hx + cos(a) * far * M
		var y := hy - sin(a) * far * M
		if not c.seen(x, y, 1.0):
			continue
		var foot := c.ground_at(x, y)
		for k in 2:                                      # two flames that turn about each other: a pair
			var b := c.time * 4.2 + i + k * PI
			var p := foot + c.way(b) * 0.55
			var high := (2.1 + 0.4 * sin(c.time * 5.0 + i + k)) * ebb * smoothstep(0.0, 0.12, q)
			c.matter.blaze(p - Vector3(0, 0.08, 0), 1.1 * high * 0.7, high, GLOW if k == 0 else Color(1.0, 0.55, 0.30), i * 5.0 + k * 2.0, 1.0, 0.4)
			c.craft.jet(p + Vector3(0, 0.8 * high * 0.5, 0), c.way(b + PI * 0.5, 0.25) * 1.5 * ebb, 0.7, GLOW, i * 3.0 + k, 0.8 * ebb, 1.6)
		if c.beat("pair%d" % i, 0.35):
			c.keep(foot, Vector2.ONE * 0.8, 0.0, Color(8.0 * ASH, 0, 0, 0), 1.4, 0.5, c.time * 3.0 + i)
	if c.beat("petals", 0.03) and ebb >= 1.0:
		var a := c.between(0.0, TAU)
		var far := c.between(0.5, 9.0)
		var p := c.ground_at(hx + cos(a) * far * M, hy - sin(a) * far * M) + Vector3(0, c.between(4.0, 7.0), 0)
		c.craft.streak(p, Vector3(c.between(-0.8, 0.8), -1.6, c.between(-0.4, 0.4)), p.y - 9.0, c.between(0.06, 0.12), 0.02, 2.4, Color(0.95, 0.32, 0.20).lerp(Color(0.55, 0.50, 0.48), c.between(0.0, 1.0)), 0.3, -0.5, 1.2, 0.0, 0.4)

func doom(_b: Dictionary) -> void:
	c.end_of_all([ASH])
	var foot := c.ground_at(sim.hero.x, sim.hero.y)
	for i in 40:
		c.craft.streak(foot + Vector3(0, 0.8, 0), c.way(c.between(0.0, TAU), c.between(0.5, 1.6)) * c.between(2.0, 7.0), foot.y, c.between(0.06, 0.14), 0.03, c.between(1.2, 2.6), Color(0.95, 0.32, 0.20).lerp(Color(0.5, 0.46, 0.44), c.between(0.0, 1.0)), 0.3, -2.0, 1.4)
