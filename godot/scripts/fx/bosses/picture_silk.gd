extends BossPicture
## Die Amme (Boss-Design E6d; Kabala of Path of Exile 2): spun silk as real threads that hang slack and snap taut, webs
## that creep over the ground, cocoons on their threads, a cage that draws together.

const SILK := BossMatter.SILK
const SPUN := Color(0.50, 0.44, 0.50)
const LOOKS := {
	"silk_thread": [SILK, "own", {}],
	"silk_rage": [SILK, "own", {}],
	"silk_fang": [SILK, "own", {}],
	"silk_land": [SILK, "own", {}],
	"silk_pendulum": [SILK, "own", {}],
	"silk_veil": [SILK, "own", {}],
	"silk_claw": [SILK, "own", {}],
	"silk_shot": [SILK, "own", {}],
	"silk_cage": [SILK, "own", {}],
	"silk_crush": [SILK, "own", {}],
	"silk_tie": [SILK, "own", {}],
}
const SNARES := ["silk_fang", "silk_land", "silk_crush", "ons_blast", "ons_zone"]
const HIGH := 0.34                # a thread hangs this high over the ground (metres): her knees

var _webs: Array = []             # webs that stay on the ground: x, y, r (world), own, until, at

func tint() -> Color:
	return Color(0.90, 0.80, 0.94)

func takes(z: Dictionary, mat: int) -> bool:
	return mat == SILK and (z["kind"] == "ons_lane" or (SNARES.has(z["kind"]) and z["shape"] == "circle"))

func _at(x: float, y: float, h: float) -> Vector3:
	return c.ground_at(x, y + Hazards.FEET) + Vector3(0, h, 0)

## Her threads tremble in her hands while she casts; loose silk drifts round her.
func frame(b: Dictionary) -> void:
	var keep: Array = []
	for w in _webs:
		if c.time < float(w["until"]):
			keep.append(w)
			var u := clampf((float(w["until"]) - c.time) / 1.6, 0.0, 1.0)
			_web(w["x"], w["y"], w["r"], 1.0, w["own"], 0.16 + 0.9 * exp(-(c.time - float(w["at"])) * 5.0), 0.8 * u, 0.0)
	_webs = keep
	var q := rising(b)
	var p := c.ground_at(b["x"], b["y"]) + Vector3(0, 1.6 + float(b["court"]["hop"]) / M, 0.15)
	if c.beat("drift", 0.16):
		c.craft.streak(p + Vector3(c.between(-0.9, 0.9), c.between(-0.9, 0.6), 0), Vector3(c.between(-0.5, 0.5), c.between(-0.1, 0.4), c.between(-0.2, 0.2)), p.y - 3.0, 0.03, 0.22, 1.6, c.tone(SILK, 0.6), 0.3, -0.5, 0.6, 0.0, 0.5)
	if q > 0.0 and b["cast_key"] != "strike":
		c.lamp(p, BossMatter.LAMP[SILK], 1.6 * q, 6.0)
		if c.beat("spins", lerpf(0.09, 0.03, q)):
			var off := c.way(c.between(0.0, TAU), c.between(-0.3, 0.9)) * c.between(1.0, 2.2)
			c.craft.strand(p + off, p, 0.03, 0.05, BossMatter.LAMP[SILK], 0.16, 0.0, 0.4, 0.6, 0.6)

func signs(z: Dictionary, mat: int, _o: Dictionary, q: float, left: float) -> bool:
	match String(z["kind"]):
		"silk_thread":
			_thread(z, q, left, -1.0, 0.0)
		"silk_cage", "silk_rage":
			_cage(z, clampf(float(z["age"]) / 0.5, 0.0, 1.0) if z["kind"] == "silk_cage" else q, 0.35 + 0.5 * q)
		"silk_tie":
			_web(z["x"], z["y"], z["r"], q * 1.6, float(z["id"]), 0.15 + 0.5 * q * q, 0.9, 0.0)
			c.ground_of(z, SILK, 0.10 + 0.25 * q * q, minf(1.0, 0.3 + q), 0.0, 0.3)
			_tie(z, left)
		"silk_claw":
			c.ground_of(z, SILK, 0.10 + 0.30 * q * q, minf(1.0, 0.3 + q), 0.0, 0.7)
			_threatens(z, q)
		"silk_pendulum":
			_bale(z, q, 0.0)
			_way(z, q)
		var k when SNARES.has(k):
			c.ground_of(z, SILK, 0.10 + 0.25 * q * q, minf(1.0, 0.3 + q), 0.0, fmod(float(z["id"]) * 0.618, 1.0))
			_web(z["x"], z["y"], z["r"], q * 1.5, float(z["id"]), 0.15 + 0.9 * q * q, 1.0, 0.10 * clampf(1.0 - left / 0.25, 0.0, 1.0))
		_:
			return false
	return mat == SILK

func body(z: Dictionary, _mat: int, _o: Dictionary, since: float, act: float) -> void:
	match String(z["kind"]):
		"silk_thread":
			_thread(z, 1.0, 0.0, since, act)
		"silk_cage", "silk_rage":
			_cage(z, 1.0, 1.0 * clampf((act - since) / 0.12, 0.0, 1.0))
		"silk_pendulum":
			_bale(z, 1.0, since)
		"silk_veil":
			_veil(z, since, act)

func blow(z: Dictionary, mat: int, _o: Dictionary) -> void:
	match String(z["kind"]):
		"silk_thread":
			_snaps_taut(z)
		var k when SNARES.has(k):
			_snaps_shut(z, k == "silk_land")
		"silk_claw":
			_lashes(z)
		"silk_shot", "ons_lane":
			c.sound(mat, "cast", 0.8)
			c.trace(z, mat, 2.0, 0.9)
			_snaps_taut(z, 0.7)
			var b := c.boss_of(z)
			if not b.is_empty():
				var a := deg_to_rad(float(z["angle"]))
				var from := c.ground_at(b["x"], b["y"]) + Vector3(0, 1.3, 0.1)
				for i in 3:
					var far := float(z["r"]) * (0.45 + 0.27 * i)
					c.tie(from, _at(float(z["x"]) + cos(a) * far, float(z["y"]) - sin(a) * far, 0.05), 0.05 - 0.01 * i, SPUN, 0.75, {"grow": 0.07, "glow": 0.7, "delay": 0.03 * i})
		"silk_cage":
			c.sound(mat, "big")
			c.fx.rig.add_trauma(0.18)
		"silk_tie":
			_yanks(z)
		"silk_pendulum":
			c.sound(mat, "big", 0.6)
		"silk_veil":
			c.sound(mat, "cast")
			c.trace(z, mat, 1.6, 0.8)

# ---------------------------------------------------------------- a thread

## From end to end: slack on the ground first, it lifts and tightens; taut it cuts, and it trembles where it was struck.
## Its web lies under it, so its line reads on the ground.
func _thread(z: Dictionary, q: float, left: float, since: float, act: float) -> void:
	var a := deg_to_rad(float(z["angle"]))
	var r: float = z["r"]
	var e := Vector2(float(z["x"]) + cos(a) * r, float(z["y"]) - sin(a) * r)
	var from := _at(z["x"], z["y"], 0.0)
	var to := _at(e.x, e.y, 0.0)
	var taut := since >= 0.0
	var up := clampf((act - since) / 0.3, 0.0, 1.0) if taut else 1.0
	var out := clampf(float(z["age"]) / 0.35, 0.0, 1.0)                        # it is shot across
	var own := float(z["id"])
	var h := HIGH if taut else HIGH * smoothstep(0.55, 1.0, q)
	var glow := (0.35 + 1.1 * exp(-since * 9.0)) if taut else 0.12 + 0.5 * clampf(1.0 - left / 0.25, 0.0, 1.0)
	var end := from.lerp(to, out)
	var lift := Vector3(0, h + 0.05, 0)
	var shakes := (0.9 * exp(-since * 3.0) + 0.05) if taut else 0.25 * clampf(1.0 - left / 0.3, 0.0, 1.0)
	var side := Vector3(sin(a), 0, cos(a))
	c.rope(from + lift, end + lift, 0.050 * up, SPUN, own, glow, 0.0 if taut else 0.06, shakes)
	for i in 5:                                          # finer ones wound round it: they cross it and hang between its ends
		var s := 1.0 if i % 2 == 0 else -1.0
		var u0 := c.chance(own + i * 3.1) * 0.55 if i > 1 else 0.0
		var u1 := u0 + 0.30 + 0.15 * c.chance(own + i * 5.7) if i > 1 else 1.0
		var w0 := lift * (1.0 + 0.45 * s * c.chance(own + i)) + side * 0.13 * s
		var w1 := lift * (1.0 - 0.40 * s * c.chance(own + i * 2.0)) - side * 0.14 * s
		c.rope(from.lerp(end, u0) + w0, from.lerp(end, minf(1.0, u1)) + w1, 0.022 * up, SPUN, own + 3.0 + i, glow * 0.7, 0.05 + 0.10 * c.chance(i * 7.0 + own) * (0.4 if taut else 1.0), shakes)
	c.ground_of(z, SILK, (0.42 if taut else 0.12 + 0.30 * q) * up, minf(1.0, 0.3 + q), 0.3 * up, fmod(own * 0.618, 1.0))
	for k in 2:                                          # wound round the pegs at its ends
		var foot := from if k == 0 else end
		c.rope(foot, foot + lift * 2.4 + side * 0.08, 0.055 * up, SPUN, own + 7.0 + k, 0.2)
	if taut and c.beat("hum%d" % int(own), 0.12):
		var u := c.between(0.05, 0.95)
		c.craft.streak(from.lerp(to, u) + lift, Vector3(c.between(-0.5, 0.5), c.between(-0.4, 0.8), c.between(-0.5, 0.5)), from.y, 0.03, 0.12, 0.6, c.tone(SILK, 1.0), 0.8, -1.5, 1.0)

func _snaps_taut(z: Dictionary, life: float = 0.0) -> void:
	c.sound(SILK, "cast", 0.8)
	c.fx.rig.add_trauma(0.10)
	c.trace(z, SILK, 2.0, 0.9)
	var a := deg_to_rad(float(z["angle"]))
	var span := c.cut(z)
	var u := span.x + 12.0
	if life <= 0.0:
		life = z["active"]
	while u < span.y:                                    # hooks of web between it and the ground
		var x := float(z["x"]) + cos(a) * u
		var y := float(z["y"]) - sin(a) * u
		var p := _at(x, y, HIGH)
		var s := 1.0 if c.craft._rng.randf() < 0.5 else -1.0
		var far := c.between(16.0, 34.0) * s
		c.tie(p, _at(x + sin(a) * far + c.between(-14.0, 14.0), y + cos(a) * far, 0.0), 0.026, SPUN, life, {"grow": 0.08, "glow": 0.30, "delay": u / 6000.0, "sag": 0.10})
		if c.craft._rng.randf() < 0.55:
			c.craft.streak(p, Vector3(sin(a), 0, cos(a)) * s * c.between(1.0, 3.5) + Vector3(0, c.between(0.8, 3.0), 0), p.y - HIGH, 0.045, 0.08, 0.6, c.tone(SILK, 1.0), 1.0, -8.0, 1.2, u / 6000.0)
		u += c.between(18.0, 34.0)

# ---------------------------------------------------------------- webs

## A web on the ground, spun out from its middle: spokes that are never quite even, rings of thread between them.
## q: how much of it is spun; up: how thick it still is; lift: its middle is drawn up (metres a metre).
func _web(x: float, y: float, r: float, q: float, own: float, glow: float, up: float, lift: float) -> void:
	if up <= 0.02 or q <= 0.0 or not c.seen(x, y, r / M):
		return
	var n := clampi(int(5 + r / 26.0), 7, 15)
	var rows := clampi(int(1 + r / 34.0), 2, 7)
	var mid := _at(x, y, 0.05 + lift * r / M)
	var wide := (0.020 + 0.012 * clampf(r / 200.0, 0.0, 1.0)) * up
	var last: Array = []
	var first: Array = []
	for i in n:
		var a := (i + 0.30 * (c.chance(own + i * 1.7) - 0.5)) * 360.0 / n + own * 47.0
		var far := r * (0.88 + 0.16 * c.chance(own + i * 2.9))
		var knots: Array = []
		for k in rows:
			var s := far * (k + 1.0) / rows * minf(1.0, q)
			knots.append(_at(x + U.ldx(s, a), y + U.ldy(s, a), 0.04 + lift * (r - s) / M))
		c.rope(mid, knots[-1], wide * 1.25, SPUN, own + i * 2.0, glow, 0.0, 0.0)
		if not last.is_empty():
			_rows(last, knots, wide, own + i, glow, q, n)
		else:
			first = knots
		last = knots
	_rows(last, first, wide, own + 90.0, glow, q, n)

func _rows(A: Array, B: Array, wide: float, own: float, glow: float, q: float, _n: int) -> void:
	for k in A.size():
		var born := clampf((q * 1.15 - (k + 0.5) / A.size()) * 6.0, 0.0, 1.0)
		if born > 0.0 and c.chance(own * 3.3 + k * 7.1) > 0.10:                # here and there a thread is torn
			c.rope(A[k], (A[k] as Vector3).lerp(B[k], born), wide * 0.8, SPUN, own + k * 5.0, glow * 0.8, -0.04 * c.chance(own + k), 0.0)

## The web closes round whoever stands on it: from its rim threads shoot up and meet above its middle.
func _snaps_shut(z: Dictionary, big: bool) -> void:
	var x: float = z["x"]
	var y: float = z["y"]
	var r: float = z["r"]
	var own := float(z["id"])
	c.sound(SILK, "big" if big else "cast", 0.8)
	c.fx.rig.add_trauma(0.24 if big else 0.10)
	c.trace(z, SILK, 2.4, 0.8)
	_webs.append({"x": x, "y": y, "r": r, "own": own, "at": c.time, "until": c.time + c.between(5.0, 7.5)})
	if _webs.size() > 9:
		_webs.pop_front()
	var foot := _at(x, y, 0.0)
	var top := foot + Vector3(c.between(-0.1, 0.1), r / M * (1.0 if not big else 1.25) + 0.35, 0)
	c.fx.flash(foot + Vector3(0, 1.0, 0), BossMatter.LAMP[SILK], 14.0, 7.0, 0.3)
	var n := 13 if big else 9
	for i in n:
		var a := (i + c.between(-0.25, 0.25)) * 360.0 / n
		var p := _at(x + U.ldx(r * 0.92, a), y + U.ldy(r * 0.92, a), 0.0)
		var life := c.between(0.55, 0.95)
		c.tie(p, top + c.way(deg_to_rad(a)) * c.between(0.0, 0.16), c.between(0.040, 0.065), SPUN, life, {"grow": 0.07, "glow": 0.5, "sag": -0.22 * r / M, "delay": c.between(0.0, 0.04)})
		var a2 := a + 360.0 / n * c.between(0.8, 1.6)
		var p2 := _at(x + U.ldx(r * 0.92, a2), y + U.ldy(r * 0.92, a2), 0.0)
		var u := c.between(0.25, 0.75)
		c.tie(p.lerp(top, u), p2.lerp(top, u + c.between(-0.1, 0.1)), 0.024, SPUN, life, {"grow": 0.05, "glow": 0.35, "sag": -0.10, "delay": 0.07})
		if i % 2 == 0:
			c.craft.streak(top, c.way(c.between(0.0, TAU), c.between(0.2, 0.9)) * c.between(1.2, 3.5), foot.y, 0.04, 0.09, 0.8, c.tone(SILK, 1.0), 0.8, -6.0, 1.2, 0.07)
	if big:
		c.fx.bend(foot + Vector3(0, 0.4, 0), r / M, 0.4, 0.2)
	c.matter.puff(foot + Vector3(0, 0.25, 0), r / M * 1.1, 0.7, c.matter.earth(0.3))

# ---------------------------------------------------------------- her legs

## Her leg draws back: threads hang from it over the fan it will sweep.
func _threatens(z: Dictionary, q: float) -> void:
	var from := _at(z["x"], z["y"], 0.0) + Vector3(0, 1.5, 0.1)
	for i in 5:
		var a := float(z["angle"]) + float(z["span"]) * (i / 4.0 - 0.5) * 0.92
		var far := float(z["r"]) * (0.80 + 0.18 * c.chance(i * 3.0 + float(z["id"]))) * minf(1.0, q * 1.7)
		c.rope(from, _at(float(z["x"]) + U.ldx(far, a), float(z["y"]) + U.ldy(far, a), 0.03), 0.018 + 0.016 * q, SPUN, i * 4.0 + float(z["id"]), 0.15 + 0.5 * q * q, 0.35 * (1.0 - q))

## Five legs' lengths of thread whip through the fan one after the other; where they cut, the ground stays furrowed.
func _lashes(z: Dictionary) -> void:
	c.sound(SILK, "cast", 0.9)
	c.fx.audio.play("w_sword_swing", 0.8)
	c.fx.rig.add_trauma(0.16)
	c.trace(z, SILK, 1.8, 0.8)
	var x: float = z["x"]
	var y: float = z["y"]
	var a0: float = float(z["angle"]) - float(z["span"]) * 0.5
	var from := _at(x, y, 0.0) + Vector3(0, 1.5, 0.1)
	c.fx.flash(_at(x + U.ldx(90.0, z["angle"]), y + U.ldy(90.0, z["angle"]), 1.0), BossMatter.LAMP[SILK], 12.0, 7.0, 0.3)
	var n := 11
	for row in 4:
		var r := float(z["r"]) * (0.42 + 0.18 * row)
		var last := Vector3.INF
		for i in n + 1:
			var a := a0 + float(z["span"]) * i / n
			var p := _at(x + U.ldx(r, a), y + U.ldy(r, a), 0.10 + 0.55 * sin(PI * i / n) * (1.0 - 0.18 * row))
			var delay := 0.13 * i / n + 0.012 * row
			if last != Vector3.INF:
				c.tie(last, p, 0.052 * sin(PI * (i - 0.3) / n) + 0.012, SPUN, 0.20, {"grow": 0.02, "glow": 1.0, "delay": delay})
			if row == 3 and i % 2 == 0:
				c.tie(from, p, 0.034, SPUN, 0.13, {"grow": 0.03, "glow": 0.6, "delay": delay})
			if row % 2 == 1:
				var v := c.way(deg_to_rad(a + 90.0), 0.25) * c.between(2.0, 5.5)
				c.craft.streak(p, v, p.y - 0.4, 0.05, 0.12, 0.6, c.tone(SILK, 1.0), 0.8, -7.0, 1.2, delay)
				c.matter.puff(p, c.between(0.7, 1.1), 0.55, c.matter.earth(0.32), v * 0.25)
			last = p
	for i in 4:                                          # four furrows stay
		var a := float(z["angle"]) + float(z["span"]) * c.between(-0.42, 0.42)
		var r := float(z["r"]) * c.between(0.5, 0.75)
		c.keep(_at(x + U.ldx(r, a), y + U.ldy(r, a), 0.0), Vector2(c.between(1.0, 1.7), 0.22), deg_to_rad(a + 90.0), Color(8.0 * SILK + 3.0, 1.0, 0, 0), 1.0, 0.9, i * 0.37)

# ---------------------------------------------------------------- the cage

## Threads stand up in a ring and lean together over her; between them the web is woven; one side stays open.
func _cage(z: Dictionary, up: float, glow: float) -> void:
	var x: float = z["x"]
	var y: float = z["y"]
	var R: float = (float(z["r"]) + float(z["inner"])) * 0.5
	if not c.seen(x, y, R / M):
		return
	c.ground_of(z, SILK, 0.55 * glow * up, 1.0, 0.3 * up, 0.4)
	var gap := Hazards.gap_angle(z)
	var free: float = z["gap_w"]
	var n := 22
	var tall := 2.3 * up if z["kind"] == "silk_cage" else 1.2 * up
	var top := _at(x, y, 3.1)
	var last := Vector3.INF
	var last_mid := Vector3.INF
	for i in n + 1:
		var a := gap + free * 0.5 + i * (360.0 - free) / n
		var h := c.chance(i * 3.9 + 0.7)
		var p := _at(x + U.ldx(R, a), y + U.ldy(R, a), 0.0)
		var q := p.lerp(top, 0.42) * Vector3(1, 0, 1) + Vector3(0, p.y + tall * (0.85 + 0.25 * h), 0)
		var edge := i == 0 or i == n                     # the posts of the way out are thick
		c.rope(p, q, 0.085 if edge else 0.042, SPUN, i * 2.0, glow * (1.1 if edge else 0.7), 0.0, 0.08)
		var mid := p.lerp(q, 0.52)
		if last != Vector3.INF:
			c.rope(last, q if i % 2 == 0 else mid, 0.026, SPUN, i * 5.0, glow * 0.6, 0.05)
			c.rope(last_mid, mid, 0.030, SPUN, i * 7.0, glow * 0.6, 0.06)
			if i % 2 == 0:
				c.rope(last_mid, p, 0.022, SPUN, i * 9.0, glow * 0.6, 0.04)
		last = p
		last_mid = mid
	c.lamp(_at(x, y, 1.6), BossMatter.LAMP[SILK], 1.4 * glow * up, 6.5)

# ---------------------------------------------------------------- tied to a cocoon

## The cocoon drops beside her and hangs there; its thread runs to her. It thins and frays the farther she runs, and
## snaps when she is far enough.
func _tie(z: Dictionary, left: float) -> void:
	var foot := _at(z["x"], z["y"], 0.0)
	var fall := clampf(float(z["age"]) / 0.35, 0.0, 1.0)
	var own := float(z["id"])
	var h := 0.35 + 6.0 * (1.0 - fall) * (1.0 - fall)
	var sway := 0.10 * sin(c.time * 3.0 + own)
	var tight := clampf(1.0 - left / 0.5, 0.0, 1.0)
	c.lay(foot, Vector2.ONE * 0.9, 0.0, Color(8.0 * SILK, 0, 0, 0), 0.4 * fall, 1.0, 0.4 * fall, 0.2)
	c.thing("cocoon", Transform3D(Basis(Vector3(0, 0, 1), sway) * Basis.from_scale(Vector3(1.75, 1.75, 1.75) * (1.0 + 0.05 * tight * sin(c.time * 40.0))), foot + Vector3(0, h, 0)), SPUN, own, 0.7 + 1.4 * tight, clampf(1.0 - left / 0.12, 0.0, 1.0) * 0.25)
	c.rope(foot + Vector3(0, h + 1.7, 0), foot + Vector3(0.2, 9.0, -1.2), 0.05, SPUN, own + 1.0, 0.3)
	c.lamp(foot + Vector3(0, 1.2, 0.4), BossMatter.LAMP[SILK], 0.9 + 1.6 * tight, 5.0)
	if fall < 1.0:
		return
	var her := U.fig3(sim.hero.x, sim.hero.y, Hero.CORE_H) + Vector3(0, sim.map.floor_h(sim.hero.x, sim.hero.y) / M, 0)
	var u := U.pdist(z["x"], z["y"], sim.hero.x, sim.hero.y - Hazards.FEET) / float(z["r"])
	var from := foot + Vector3(0, h + 0.9, 0)
	if u < 1.0:
		z["torn"] = false
		c.rope(from, her, lerpf(0.085, 0.022, u), SPUN.lerp(Color(1.0, 0.45, 0.52), 0.65 * u), own + 2.0, 0.5 + 1.2 * u, 0.45 * (1.0 - u), 0.15 + 0.5 * u)
		if u > 0.6 and c.beat("frays", 0.04):
			c.craft.streak(from.lerp(her, c.between(0.1, 0.9)), Vector3(c.between(-1.5, 1.5), c.between(0.5, 2.0), c.between(-1.0, 1.0)), foot.y, 0.03, 0.10, 0.5, c.tone(SILK, 1.0), 1.0, -5.0, 1.2)
		return
	if not z.get("torn", false):                         # it snaps: its ends whip back
		z["torn"] = true
		c.fx.audio.play("w_bow_shot", 1.0)
		for k in 14:
			var p := from.lerp(her, k / 13.0)
			c.craft.streak(p, Vector3(c.between(-2.5, 2.5), c.between(0.5, 3.0), c.between(-1.5, 1.5)), foot.y, 0.05, 0.10, 0.6, c.tone(SILK, 1.0), 1.0, -9.0, 1.0)
	c.rope(from, from + Vector3(0.7 + 0.4 * sin(c.time * 6.0), -0.7, 0.3), 0.035, SPUN, own + 2.0, 0.3, 0.2)

func _yanks(z: Dictionary) -> void:
	var foot := _at(z["x"], z["y"], 0.0)
	c.sound(SILK, "hit", 0.8)
	c.keep(foot, Vector2.ONE * 1.3, 0.0, Color(8.0 * SILK, 0, 0, 0), 1.4, 0.9, float(z["id"]))
	c.spray(foot + Vector3(0, 1.2, 0), foot.y, 24, 4.0, SILK)
	c.matter.puff(foot + Vector3(0, 0.9, 0), 2.2, 1.0, BossMatter.HAZE[SILK])
	for i in 7:                                          # the cocoon bursts: its husk hangs in rags
		var a := i * TAU / 7.0
		c.tie(foot + Vector3(0, 0.9, 0), foot + c.way(a) * c.between(0.7, 1.5), 0.04, SPUN, 2.4, {"grow": 0.1, "sag": 0.15, "glow": 0.3})

# ---------------------------------------------------------------- a cocoon that swings

func _bale(z: Dictionary, q: float, since: float) -> void:
	var foot := _at(z["x"], z["y"], 0.0)
	if not c.seen(z["x"], z["y"], 2.0):
		return
	var own := float(z["id"])
	var h := lerpf(3.4, 0.10, smoothstep(0.0, 1.0, q))
	var up := foot + Vector3(0, 9.0, -1.4)
	var lean := 0.0
	if z.has("path"):
		var was: Vector2 = z.get("was", Vector2(z["x"], z["y"]))
		var v := (float(z["x"]) - was.x) / 3.0
		lean = clampf(-v * 0.35, -0.6, 0.6)
		z["was"] = Vector2(z["x"], z["y"])
	c.thing("cocoon", Transform3D(Basis(Vector3(0, 0, 1), lean) * Basis.from_scale(Vector3.ONE * 1.9), foot + Vector3(0, h, 0)), SPUN, own, 0.5 + 0.6 * q)
	c.rope(foot + Vector3(-lean * 1.7, h + 1.8, 0), up, 0.06, SPUN, own + 1.0, 0.3)
	c.lay(foot, Vector2.ONE * float(z["r"]) / M, 0.0, Color(8.0 * SILK, 0, 0, 0), 0.25 + 0.45 * q, 1.0, 0.3, 0.6)
	if since > 0.0 and c.beat("bale%d" % int(own), 0.05):
		c.craft.streak(foot + Vector3(c.between(-0.3, 0.3), h + c.between(0.2, 1.2), 0), Vector3(c.between(-0.8, 0.8), c.between(-0.5, 0.8), 0), foot.y, 0.04, 0.14, 0.7, c.tone(SILK, 1.0), 0.6, -2.0, 0.8)
		c.matter.puff(foot + Vector3(0, 0.2, 0), c.between(0.7, 1.2), 0.6, c.matter.earth(0.34), Vector3(0, 0.4, 0))

## The web shows the way it will swing.
func _way(z: Dictionary, q: float) -> void:
	if not z.has("path"):
		return
	var a := Hazards.path_point(z["path"], 0.0)
	var b := Hazards.path_point(z["path"], 0.5)
	var d := b - a
	var mid := (a + b) * 0.5
	c.lay(_at(mid.x, mid.y, 0.0), Vector2(d.length() * 0.5, float(z["r"])) / M, atan2(-d.y, d.x), Color(8.0 * SILK + 3.0, 0, 0, 0), 0.10 + 0.30 * q, minf(1.0, 0.3 + q), 0.2 * q, 0.9)

# ---------------------------------------------------------------- the veil

## Her veil sweeps round her: sheets of threads drawn along the ring; the raised hem is the gap.
func _veil(z: Dictionary, since: float, act: float) -> void:
	var x: float = z["x"]
	var y: float = z["y"]
	var up := clampf(since / 0.12, 0.0, 1.0) * clampf((act - since) / 0.25, 0.0, 1.0)
	if not c.seen(x, y, float(z["r"]) / M):
		return
	c.ground_of(z, SILK, 0.55 * up, 1.0, 0.3 * up, 0.5)
	var gap := Hazards.gap_angle(z)
	var free: float = z["gap_w"]
	var spin := signf(float(z["spin"]))
	for row in 4:
		var r := lerpf(float(z["inner"]) + 8.0, float(z["r"]) - 6.0, row / 3.0)
		var n := 11 + row * 2
		for i in n:
			var a0 := gap + free * 0.5 + i * (360.0 - free) / n
			var a1 := gap + free * 0.5 + (i + 1.25) * (360.0 - free) / n
			if i == n - 1:
				a1 = gap + free * 0.5 + (360.0 - free)
			var h0 := 0.25 + 0.30 * row + 0.22 * sin(c.time * 9.0 * spin + i * 1.3 + row)
			var h1 := 0.25 + 0.30 * row + 0.22 * sin(c.time * 9.0 * spin + (i + 1.25) * 1.3 + row)
			c.rope(_at(x + U.ldx(r, a0), y + U.ldy(r, a0), h0), _at(x + U.ldx(r, a1), y + U.ldy(r, a1), h1), (0.055 - 0.008 * row) * up, SPUN, i * 3.0 + row * 17.0, 0.8, -0.10, 0.2)
	if c.beat("veil", 0.04):
		var a := deg_to_rad(gap + free * 0.5 + c.between(0.03, 0.97) * (360.0 - free))
		var r := lerpf(float(z["inner"]), float(z["r"]), c.between(0.1, 0.9))
		var p := _at(x + cos(a) * r, y - sin(a) * r, c.between(0.2, 1.2))
		var v := c.way(a - spin * PI * 0.5) * -c.between(2.0, 5.0) + Vector3(0, c.between(0.2, 1.4), 0)
		c.craft.streak(p, v, p.y - 1.0, 0.04, 0.12, 0.6, c.tone(SILK, 1.0), 0.8, -2.0, 1.0)
		c.matter.puff(p, c.between(1.0, 1.7), 0.7, BossMatter.HAZE[SILK], v * 0.4)

# ---------------------------------------------------------------- Seidengrab

## Threads shoot in from every side and close over her: a great cocoon is spun round the place where she stands.
func final(b: Dictionary, q: float, ebb: float) -> void:
	var hx := sim.hero.x
	var hy := sim.hero.y
	c.closing(SILK, q, ebb, lerpf(12.5, 1.6, q), 0.9, 0.36)
	var top := c.ground_at(hx, hy) + Vector3(0, lerpf(7.5, 3.4, q), 0)
	var n := 46
	for i in n:
		var born := 0.05 + 0.75 * float(i) / n
		var g := clampf((q - born) / 0.05, 0.0, 1.0) * ebb
		if g <= 0.0:
			continue
		var a := i * 2.39996
		var far := lerpf(9.5, 1.9, q) * (0.85 + 0.3 * c.chance(i * 5.1))
		var p := c.ground_at(hx + cos(a) * far * M, hy - sin(a) * far * M)
		c.rope(p, p.lerp(top + c.way(a) * 0.3, g), 0.016 + 0.022 * c.chance(i * 2.2), SPUN, i * 3.0, 0.22 + 0.30 * q, (0.9 - 0.5 * c.chance(i * 6.1)) * (1.0 - 0.8 * q), 0.05 + 0.15 * q)
		var a2 := a + 0.5
		var p2 := c.ground_at(hx + cos(a2) * far * M, hy - sin(a2) * far * M)
		if g >= 1.0:
			c.rope(p.lerp(top, 0.25 + 0.4 * c.chance(i * 1.7)), p2.lerp(top, 0.25 + 0.4 * c.chance(i * 1.3)), 0.022, SPUN, i * 7.0, 0.10 + 0.25 * q, 0.1)
	c.rope(c.ground_at(b["x"], b["y"]) + Vector3(0, 1.6, 0), top, 0.055, SPUN, 77.0, 0.20 * ebb, 0.5 * (1.0 - q), 0.1)

func doom(_b: Dictionary) -> void:
	c.end_of_all([SILK])
	var foot := c.ground_at(sim.hero.x, sim.hero.y)
	for i in 16:
		var a := i * TAU / 16.0
		c.tie(foot + Vector3(0, 2.6, 0), foot + c.way(a) * c.between(1.6, 3.4), 0.05, SPUN, 1.6, {"grow": 0.08, "glow": 0.4, "sag": -0.3})
