extends BossPicture
## The attacks of a Zwischenlevel (Unleashed, Boss-Design E7): they belong to the place, so they look the same whatever
## boss stands there, and wear the colours of its world (BossMatter.REALMS). An old seal lies under the place: it glows while
## the boss sleeps, flares with every beat of the Herzschlag, carries the column of the Weltenrad and closes in when the
## place shrinks. The blocks are drawn here (signs, body, blow), all else from the state of the unleashed boss (frame).

const REALM := BossMatter.REALM
const LOOKS := {
	"realm_beat": [REALM, "own", {}],
	"realm_star": [REALM, "own", {"big": true}],
	"realm_wheel": [REALM, "own", {}],
}
const SEAL := 4.4                 # metres of the seal under the place
const COMES := 0.80               # a star is on its way this long
const SKY := Vector3(-5.5, 15.0, -7.0)   # from here it comes
const FAR := 14.0                 # a wave of the outer ground runs this far (metres)

var _waves: Array = []            # walls of light that run outwards: {x, y, from, to, t0, dur, high}
var _there := 0.0                 # how clearly the seal lies there
var _turn := 0.0                  # how far it has turned: slowly, six times as fast with the Weltenrad
var _seen := 0.0

func setup(craft: BossCraft) -> void:
	super(craft)
	ink = "seal"
	ink_col = BossMatter.TONE[REALM]

func tint() -> Color:
	return Color.WHITE.lerp(BossMatter.LAMP[REALM], 0.55)

func _col() -> Color:
	return BossMatter.LAMP[REALM]

func _at(p: Vector2, h: float = 0.0) -> Vector3:
	return c.ground_at(p.x, p.y) + Vector3(0, h, 0)

func _body(b: Dictionary, h: float) -> Vector3:
	return U.fig3(b["x"], b["y"], h) + Vector3(0, sim.map.floor_h(b["x"], b["y"]) / M, 0)

# ---------------------------------------------------------------- the place itself

func frame(b: Dictionary) -> void:
	var F: Dictionary = b["free"]
	_there = lerpf(_there, 0.0 if b["dying"] else 1.0, 0.03)
	_lies(b, F)
	_run_waves()
	if b["dying"]:
		_goes(b)
		return
	_stones(b, F)
	if F["sunk"]:
		_rim(F)
	if float(F["stun"]) > 0.0:
		_bound(b, minf(1.0, float(F["stun"]) / 0.4))
	if float(F["rise_t"]) > 0.0:
		_gets_up(b, 1.0 - float(F["rise_t"]) / Unleashed.RISE_TIME)

## How strongly the last beat still glows, 0..1.
static func beating(b: Dictionary) -> float:
	var k := 0.0
	for t: float in b["free"]["beats"]:
		var d := float(b["clock"]) - t
		if d >= 0.0:
			k = maxf(k, 1.0 - d / 0.45)
	return clampf(k, 0.0, 1.0)

## The seal under the place.
func _lies(b: Dictionary, F: Dictionary) -> void:
	var foot := _at(F["c"])
	var glow := 0.15                                # in the fight it stays back: only what strikes shines
	if not F["awake"]:
		glow = 0.55 + 0.25 * sin(c.time * 1.6)      # it breathes with the sleeper
		c.lamp(foot + Vector3(0, 0.8, 1.6), _col(), 1.1 + 0.6 * sin(c.time * 1.6), 7.0)
	elif F["act"] == "wheel":
		glow = 0.55
	glow = maxf(glow, 0.5 * beating(b))
	glow *= _there
	if glow <= 0.02 or not c.seen(float(F["c"].x), float(F["c"].y), SEAL):
		return
	_turn += clampf(c.time - _seen, 0.0, 0.1) * (0.48 if F["act"] == "wheel" else 0.08)
	_seen = c.time
	var turn := _turn
	_circle(foot, SEAL, turn, 56, glow, 7)
	_circle(foot, SEAL * 0.86, -turn, 48, glow * 0.7, 0)
	_circle(foot, SEAL * 0.36, turn, 24, glow * 0.8, 6)
	for i in 7:                                         # a star of seven points between the circles
		var a := turn + i * TAU / 7.0
		stroke(foot + c.way(a) * SEAL * 0.86, foot + c.way(a + 3.0 * TAU / 7.0) * SEAL * 0.86, 0.045, i * 3.0, glow * 0.9)
	for i in 28:                                        # signs along the rim
		var a := turn + (i + 0.5) * TAU / 28.0
		var h := c.chance(i * 5.1)
		stroke_arc(foot, SEAL * 0.89, a - 0.02 * h, SEAL * 0.97, a + 0.03 * (h - 0.5), 0.045, i * 9.0, glow)
		if h > 0.5:
			stroke_arc(foot, SEAL * 0.93, a - 0.035, SEAL * 0.93, a + 0.035, 0.04, i * 11.0, glow * 0.9)

## A round line of n strokes; every `gap`-th is left out (0: none).
func _circle(foot: Vector3, r: float, turn: float, n: int, glow: float, gap: int) -> void:
	for i in n:
		if gap == 0 or i % gap != gap - 1:
			stroke_arc(foot, r, turn + i * TAU / n, r, turn + (i + 1.06) * TAU / n, 0.05, i, glow)

## The edge of the dry place: signs along it and a low hem of light.
func _rim(F: Dictionary) -> void:
	var mid: Vector2 = F["c"]
	var r := float(F["r"]) / M
	var foot := _at(mid)
	var moving: bool = float(F["t"]) < Unleashed.SHRINK
	var n := int(TAU * r / 0.95)
	for i in n:
		var a := i * TAU / n
		var px := mid.x + cos(a) * float(F["r"])
		var py := mid.y - sin(a) * float(F["r"])
		if not c.seen(px, py):
			continue
		var h := c.chance(i * 3.7)
		if i % 4 != 3:
			stroke_arc(foot, r, a, r, a + TAU / n, 0.10, i, 0.9)
		if h > 0.45:
			stroke_arc(foot, r - 0.28, a + 0.01, r - 0.06, a + 0.035 * (h - 0.2), 0.06, i * 2.0, 0.8)
		var high := (0.75 if moving else 0.42) + 0.35 * h
		c.matter.blaze(_at(Vector2(px, py), -0.06), 1.15, high * (0.85 + 0.15 * sin(c.time * 3.0 + i)), c.flame(REALM), i * 3.0, 0.75, 0.4)

# ---------------------------------------------------------------- Herzschlag

func _wave(z: Dictionary) -> void:
	var inner := float(z["inner"]) / M
	var out := minf(float(z["r"]) / M, FAR)
	_waves.append({"x": z["x"], "y": float(z["y"]) + Hazards.FEET, "from": maxf(0.7, inner), "to": out, "t0": c.time, "dur": 0.34 if inner <= 0.0 else 0.62,
		"high": 1.9 if inner <= 0.0 else 2.2})

## A closed wall of light runs outwards over the ground that was struck, a lower one behind it.
func _run_waves() -> void:
	for i in range(_waves.size() - 1, -1, -1):
		var w: Dictionary = _waves[i]
		var u := (c.time - float(w["t0"])) / float(w["dur"])
		if u >= 1.0:
			_waves.remove_at(i)
			continue
		var rim := lerpf(w["from"], w["to"], u)
		var foot := c.ground_at(w["x"], w["y"])
		var fades := 1.0 - smoothstep(0.75, 1.0, u)
		c.lay(foot, Vector2(rim, rim), 0.0, Color(8.0 * REALM + 1.0, clampf((rim - 1.5) / maxf(0.1, rim), 0.0, 0.97), 0, 0), 1.5 * fades, 1.0, 0.0, 0.3)       # its foot: one closed band of light
		for row in 2:
			var v := u - 0.14 * row
			if v <= 0.0:
				continue
			var r := lerpf(w["from"], w["to"], v)
			var high := float(w["high"]) * (1.0 if row == 0 else 0.55) * minf(1.0, v * 9.0) * (1.0 - smoothstep(0.72, 1.0, v))
			var n := clampi(int(TAU * r / 0.72), 10, 110)
			for k in n:
				var a := (k + 0.5 * row) * TAU / n
				var px := float(w["x"]) + cos(a) * r * M
				var py := float(w["y"]) - sin(a) * r * M
				if c.seen(px, py):
					c.matter.blaze(c.ground_at(px, py) - Vector3(0, 0.10, 0), 1.9, high * (0.8 + 0.4 * c.chance(k * 5.3)), c.flame(REALM), k * 3.0 + row, 1.0, 0.3)
			if row == 0 and c.beat("realmwave%d" % i, 0.03):
				for k in 3:
					var a := c.between(0.0, TAU)
					var px := float(w["x"]) + cos(a) * r * M
					var py := float(w["y"]) - sin(a) * r * M
					if c.seen(px, py):
						if c.dry(px, py):
							c.craft.slab(c.ground_at(px, py) + Vector3(0, 0.015, 0), a, c.between(0.6, 1.1), c.between(0.4, 0.8), c.between(0.10, 0.24), c.between(0.7, 1.1))
						c.craft.streak(c.ground_at(px, py) + Vector3(0, 0.3, 0), c.way(a, 0.7) * c.between(3.0, 6.0), foot_y(px, py), 0.07, 0.10, 0.8, c.tone(REALM, 1.0), 1.0, -9.0, 1.2)

func foot_y(x: float, y: float) -> float:
	return c.ground_at(x, y).y

## The ground that the next beat takes glows, its border toward the safe ground is written in signs.
func _beat_signs(z: Dictionary, q: float, left: float) -> void:
	var open := smoothstep(0.24, 0.62, q)            # first the border alone: the beat before still runs over the other ground
	if open > 0.0:
		c.ground_of(z, REALM, (0.20 + 0.42 * q * q) * open + 0.55 * clampf(1.0 - left / 0.16, 0.0, 1.0), open, 0.16 * q, fmod(float(z["id"]) * 0.618, 1.0))
	var r: float = (float(z["inner"]) if float(z["inner"]) > 0.0 else float(z["r"])) / M
	var foot := c.ground_at(z["x"], float(z["y"]) + Hazards.FEET)
	var n := 40
	for i in n:
		if i % 5 != 4 and float(i) / n < q * 2.2:
			stroke_arc(foot, r, i * TAU / n, r, (i + 1) * TAU / n, 0.09, i, 0.7 + 0.9 * q)
	var way := 1.0 if float(z["inner"]) > 0.0 else -1.0
	var long := (0.35 + 0.65 * minf(1.0, q * 2.5)) * way
	for i in 20:                                         # teeth that point into the ground that will be struck
		var a := (i + 0.5) * TAU / 20.0
		stroke_arc(foot, r + 0.25 * way, a - 0.05, r + 0.25 * way + long, a, 0.10, i * 3.0, 0.9 + 0.7 * q)
		stroke_arc(foot, r + 0.25 * way, a + 0.05, r + 0.25 * way + long, a, 0.10, i * 5.0, 0.9 + 0.7 * q)
	if left < 0.45 and c.beat("realmbeat", 0.03):
		var a := c.between(0.0, TAU)
		var d := c.between(0.5, r) if float(z["inner"]) <= 0.0 else c.between(r, r + 6.0)
		c.lick(foot + c.way(a) * d, REALM, left)

func _beat_blow(z: Dictionary) -> void:
	var foot := c.ground_at(z["x"], float(z["y"]) + Hazards.FEET)
	c.fx.audio.play("heartbeat", 1.0)
	c.fx.audio.play("e_earth_big", 0.8)
	c.sound(REALM, "cast", 0.5)
	c.fx.rig.add_trauma(0.30)
	c.trace(z, REALM, 0.45, 0.25)                    # it cools at once: the next moment this ground is the safe one
	c.fx.flash(foot + Vector3(0, 1.6, 1.0), _col(), 20.0, 13.0, 0.32)
	c.fx.bend(foot + Vector3(0, 0.4, 0), 8.0, 0.55, 0.26)
	_wave(z)

# ---------------------------------------------------------------- Sternensturz

func _star_signs(z: Dictionary, q: float, left: float) -> void:
	var foot := c.ground_at(z["x"], float(z["y"]) + Hazards.FEET)
	var r := float(z["r"]) / M
	var stands: bool = left <= float(z["lock"])
	c.ground_of(z, REALM, 0.24 + 0.36 * q * q + 0.5 * clampf(1.0 - left / 0.2, 0.0, 1.0), minf(1.0, 0.25 + q), 0.25 * q, fmod(float(z["id"]) * 0.618, 1.0))
	sigil(foot, r * (1.0 if stands else 1.0 + 0.35 * (1.0 - q)), float(int(z["id"]) % 4), minf(1.0, q * 1.6), 1.5 if stands else 0.8)
	if left < COMES:
		var u := 1.0 - left / COMES
		var p := foot + SKY * (1.0 - u * u)
		c.comet(p, SKY.normalized(), 1.0 + 0.5 * u, REALM, 1.7)
		c.shine(p, 1.6, Color(2.4, 2.3, 2.0))
		if c.beat("realmstar%d" % int(z["id"]), 0.03):
			c.craft.strand(p + SKY.normalized() * 5.0, p, 0.5, 0.02, _col(), 0.14, 0.0, 0.8, 0.9)
			c.craft.streak(p, SKY.normalized() * c.between(1.0, 4.0) + Vector3(c.between(-1.5, 1.5), 0, c.between(-1.5, 1.5)), foot.y, 0.08, 0.14, 0.7, c.tone(REALM, 1.0), 1.0, -5.0, 1.0)

func _star_blow(z: Dictionary, o: Dictionary) -> void:
	c.impact(z, REALM, o)
	var foot := c.ground_at(z["x"], float(z["y"]) + Hazards.FEET)
	var r := float(z["r"]) / M
	c.fireball(foot, r * 0.85, 0.8, REALM)
	c.fx.bend(foot + Vector3(0, 0.4, 0), 5.0, 0.7, 0.24)
	for i in 9:                                          # its light breaks over the ground like that of a star
		var a := i * TAU / 9.0 + c.between(-0.12, 0.12)
		c.craft.shaft(foot + Vector3(0, 0.12, 0), c.way(a) * r * c.between(1.3, 2.1), 0.16, _col(), c.between(0.35, 0.6), 0.0, 0.2, 0.0, 1.0)

## The Siegelsteine: crystals that hold the boss on threads of light. A star breaks them.
func _stones(b: Dictionary, F: Dictionary) -> void:
	var S: Array = F["stones"]
	var up := clampf(float(F["age"]) / 0.45, 0.0, 1.0)
	up *= clampf((float(F["len"]) - float(F["age"])) / 0.3, 0.0, 1.0)
	for i in S.size():
		var foot := _at(S[i])
		var pulse := 0.5 + 0.5 * sin(c.time * 5.0 + i * 2.0)
		sigil(foot, 1.15 + 0.1 * pulse, 3.0, up, 1.2)
		c.fly(foot - Vector3(0, 0.1, 0), Vector3(0.10, 2.3, 0.0) * up, 0.62 * up, c.tone(REALM, 0.55), i * 7.0 + 1.0, 1.0)
		for k in 6:
			var a := k * TAU / 6.0 + i
			c.fly(foot + c.way(a) * 0.30, (c.way(a) * 0.45 + Vector3(0, 0.75 + 0.5 * c.chance(k + i * 9.0), 0)) * up, 0.28 * up, c.tone(REALM, 0.25), i * 7.0 + k * 3.0 + 2.0, 1.0)
		var top := foot + Vector3(0.1, 2.0 * up, 0)
		c.shine(top, (0.8 + 0.3 * pulse) * up, BossMatter.core(REALM) * 0.6)
		c.lamp(foot + Vector3(0, 1.4, 0.4), _col(), 1.5 * up, 4.5)
		c.rope(top, _body(b, 60.0), 0.05, ink_col, i * 5.0, 0.8 * up, 0.5, 0.0, "seal")

## A stone broke: its light strikes the boss down.
func _breaks(e: Dictionary) -> void:
	var foot := _at(Vector2(e["x"], e["y"]))
	var body := U.fig3(e["tx"], e["ty"], 70.0) + Vector3(0, sim.map.floor_h(e["tx"], e["ty"]) / M, 0)
	c.sound(REALM, "big", 1.0)
	c.fx.audio.play("e_ice_big", 0.9)
	c.fx.rig.add_trauma(0.5)
	c.ice_star(foot, 2.2, e["x"], e["y"], REALM)
	c.fx.flare(foot + Vector3(0, 1.0, 0), Color.WHITE.lerp(_col(), 0.3), 4.5)
	c.craft.stroke(foot + Vector3(0, 1.4, 0), body, 0.55, _col(), 0.45, 0.02, 3, 7, 1.0)
	c.fx.flash(body, _col(), 26.0, 12.0, 0.5)
	c.spray(body, foot.y, 34, 6.0, REALM)
	c.fx.bend(body, 6.0, 0.8, 0.3)

## Helpless: bands of light tie it to the ground.
func _bound(b: Dictionary, k: float) -> void:
	var at := Vector2(b["x"], b["y"])
	sigil(_at(at), 2.7, 3.0, 1.0, 0.7 * k)
	for i in 8:
		var a := i * TAU / 8.0 + 0.3
		var from := _at(at + Vector2(cos(a), -sin(a)) * 2.7 * M)
		var to := _body(b, 66.0 + 16.0 * (i % 3)) + Vector3(cos(a) * 0.5, 0, 0.35)
		c.rope(from, to, 0.05, ink_col, i * 3.0, 1.3 * k, 0.15, 0.3 * absf(sin(c.time * 7.0 + i)), "seal")
	c.lamp(_body(b, 60.0) + Vector3(0, 0, 0.8), _col(), 2.6 * k, 7.0)
	if c.beat("realmbound", 0.10):
		c.craft.crawl(_at(at), 1.3, 2.6, _col(), 0.0, 1.0)

# ---------------------------------------------------------------- Weltenrad

func _wheel_way(z: Dictionary) -> float:
	return signf(float(z["sweep_to"]) - float(z["sweep_from"]))

func _wheel_signs(z: Dictionary, q: float, left: float) -> void:
	c.ground_of(z, REALM, 0.36 + 0.34 * q * q + 0.5 * clampf(1.0 - left / 0.2, 0.0, 1.0), minf(1.0, 0.45 + q), 0.15 * q, fmod(float(z["id"]) * 0.618, 1.0))
	var foot := c.ground_at(z["x"], float(z["y"]) + Hazards.FEET)
	var a := deg_to_rad(float(z["angle"]))
	var half := float(z["width"]) * 0.5 / M
	var to := minf(1.0, 0.25 + q * 2.0) * (c.cut(z).y / M)
	for side: float in [-1.0, 1.0]:                    # both edges of every beam, written outwards from the middle
		var off := c.way(a + PI * 0.5) * half * side
		var u := 1.2
		while u < to:
			stroke(foot + off + c.way(a) * u, foot + off + c.way(a) * minf(to, u + 1.5), 0.07, u * 3.0 + side, 0.8 + 0.6 * q)
			u += 1.75
	var turn := _wheel_way(z)
	for r: float in [2.6, 4.6, 6.8, 9.2]:              # hooks that show which way it will turn
		var far := minf(1.0, q * 1.5) * 1.5 / r
		for k in 4:
			stroke_arc(foot, r, a + turn * far * k / 4.0, r, a + turn * far * (k + 1) / 4.0, 0.08, r + k, 1.1)
		stroke_arc(foot, r - 0.32, a + turn * far * 0.72, r, a + turn * far, 0.08, r * 3.0, 1.2)
		stroke_arc(foot, r + 0.32, a + turn * far * 0.72, r, a + turn * far, 0.08, r * 5.0, 1.2)
	_column(foot, q * 0.7)

## The shaft of light the beams hang on.
func _column(foot: Vector3, k: float) -> void:
	if not c.beat("realmcolumn", 0.04):
		return
	var top := foot + Vector3(-0.9, 10.0, -2.4)
	c.craft.strand(top, foot, 1.5 * k, 0.0, _col(), 0.07, 0.0, 1.0)
	c.craft.strand(top, foot, 3.4 * k, 0.02, _col(), 0.07, 0.0, 0.1, 0.0, 0.35)

## A beam as broad as a gate: a white core, a pale veil, fire along its foot, its light trailing after it.
func _wheel_body(z: Dictionary, since: float, act: float) -> void:
	var up := clampf(since / 0.15, 0.0, 1.0) * clampf((act - since) / 0.2, 0.0, 1.0)
	var foot := c.ground_at(z["x"], float(z["y"]) + Hazards.FEET)
	var deg: float = z["angle"]
	var a := deg_to_rad(deg)
	var turn := _wheel_way(z)
	var p := c.place(z, REALM)
	if not p.is_empty():
		c.lay(p[0], p[1], p[2], p[3], 1.0 * up, 1.0, 0.0, 0.3)
	for k in 3:                                         # the ground it left cools behind it
		var w := z.duplicate()
		w["angle"] = deg - turn * (3.5 + 3.5 * k)
		var t := c.place(w, REALM)
		if not t.is_empty() and since > 0.12 * (k + 1):
			c.lay(t[0], t[1], t[2], t[3], (0.34 - 0.10 * k) * up, BossCraft.PAST, 0.0, 0.3 + 0.2 * k)
	var span := c.cut(z)
	if span.y <= span.x:
		return
	var from := maxf(span.x, 40.0)
	var wide := float(z["width"]) / M
	if c.beat("realmbeam%d" % int(z["id"]), 0.03):
		var near := foot + c.way(a) * from / M + Vector3(0, 0.5, 0)
		var end := foot + c.way(a) * span.y / M + Vector3(0, 0.5, 0)
		c.craft.strand(near, end, wide * 0.75 * up, 0.0, _col(), 0.055, 0.0, 1.0)
		c.craft.strand(near, end, wide * 2.2 * up, 0.02, _col(), 0.055, 0.0, 0.1, 0.0, 0.45)
		var g := c.between(from, span.y)
		c.craft.streak(foot + c.way(a) * g / M + Vector3(0, 0.4, 0), c.way(a + turn * PI * 0.5) * -c.between(1.0, 4.0) + Vector3(0, c.between(1.5, 4.0), 0), foot.y, c.between(0.05, 0.10), 0.09, c.between(0.5, 0.9), c.tone(REALM, 1.0), 1.0, -7.0, 1.2)
	var u := from
	var i := 0
	while u < span.y:
		var g := foot + c.way(a) * u / M
		if c.seen(g.x * M + U.WORLD_HALF, g.z * M + U.WORLD_HALF):
			c.matter.blaze(c.ground_at(g.x * M + U.WORLD_HALF, g.z * M + U.WORLD_HALF) - Vector3(0, 0.05, 0), 1.25, (0.85 + 0.5 * c.chance(i * 4.1)) * up, c.flame(REALM), i * 3.0 + deg, 0.85, 0.3)
		u += 0.95 * M
		i += 1
	_column(foot, up)
	c.lamp(foot + c.way(a) * 4.0 + Vector3(0, 0.9, 0), _col(), 2.2 * up, 7.5)

# ---------------------------------------------------------------- it gets up, the place shrinks, it wakes

func _gets_up(b: Dictionary, q: float) -> void:
	var foot := _at(Vector2(b["x"], b["y"]))
	sigil(foot, 3.4, 3.0, q * 1.4, 1.6)
	c.lamp(foot + Vector3(0, 1.8, 1.0), _col(), 1.0 + 4.0 * q, 11.0)
	if c.beat("realmrise", 0.04):
		c.craft.strand(foot + Vector3(-0.8, 10.0, -2.0), foot, 0.5 + 1.6 * q, 0.0, _col(), 0.07, 0.0, 1.0)
		var a := c.between(0.0, TAU)                     # what it lost comes back to it
		var p := foot + c.way(a) * c.between(3.0, 6.0) + Vector3(0, 0.2, 0)
		c.craft.streak(p, (foot + Vector3(0, 1.6, 0) - p) * 1.7, foot.y - 1.0, 0.09, 0.16, 0.6, c.tone(REALM, 1.0), 1.0, 0.0, 0.2)
	if q > 0.94 and c.beat("realmrisen", 1.0):
		c.fx.flare(foot + Vector3(0, 1.5, 0), Color.WHITE.lerp(_col(), 0.3), 7.0)
		c.fx.flash(foot + Vector3(0, 1.8, 0), _col(), 36.0, 18.0, 0.5)
		c.fx.bend(foot + Vector3(0, 0.6, 0), 9.0, 1.0, 0.35)
		c.fx.rig.add_trauma(0.6)
		c.crater(b["x"], b["y"], 3.2, REALM, 1.0)
		c.craft.sweep(foot + Vector3(0, 0.3, 0), 1.0, 11.0, 0.7, _col(), 1.0, {"inner": 0.72, "high": 0.9, "turns": 2.0, "cover": 0.1})

## Beaten it goes: light rises where it walks, until nothing of it is left.
func _goes(b: Dictionary) -> void:
	var q := clampf(float(b["death_t"]) / Unleashed.LEAVES, 0.0, 1.0)
	var foot := _at(Vector2(b["x"], b["y"]))
	c.lamp(foot + Vector3(0, 1.4, 0.8), _col(), 3.0 * sin(PI * q), 8.0)
	if q > 0.3 and c.beat("realmgoes", 0.03):
		var a := c.between(0.0, TAU)
		c.craft.streak(foot + c.way(a) * c.between(0.1, 1.5) + Vector3(0, c.between(0.1, 2.2), 0), Vector3(c.between(-0.4, 0.4), c.between(1.4, 3.6), c.between(-0.3, 0.3)), foot.y - 1.0,
			c.between(0.05, 0.12), 0.12, c.between(0.8, 1.5), c.tone(REALM, 1.0), 1.0, 1.0, 0.6)
	if q > 0.96 and c.beat("realmgone", 1.0):
		c.fx.flare(foot + Vector3(0, 1.4, 0), Color.WHITE.lerp(_col(), 0.3), 4.0)
		c.fx.flash(foot + Vector3(0, 1.4, 0), _col(), 18.0, 12.0, 0.6)

## What the place does, told by its events (Fx).
func event(e: Dictionary) -> void:
	match String(e["t"]):
		"realm_act":
			c.fx.audio.play("st_bell", 0.9)
			c.fx.rig.add_trauma(0.12)
			var foot := _at(Vector2(e["cx"], e["cy"]))
			c.fx.flash(foot + Vector3(0, 1.5, 1.0), _col(), 14.0, 12.0, 0.5)
		"realm_break":
			_breaks(e)
		"realm_sinks":
			c.fx.audio.play("e_earth_big", 1.0)
			c.fx.audio.play("f_welle", 0.9)
			c.fx.audio.play("st_bell", 1.0)
			c.fx.rig.add_trauma(0.7)
		"realm_leaves":
			c.fx.audio.play("boss_defeated", 1.0)
			c.fx.rig.add_trauma(0.4)
			var loot := _at(Vector2(e["lx"], e["ly"]))
			c.fx.flash(loot + Vector3(0, 1.2, 0.5), _col(), 22.0, 12.0, 0.6)
			c.craft.shaft(loot, Vector3(-0.4, 7.0, -1.4), 0.7, _col(), 2.4, 0.0, 1.6, 0.0, 0.9)
		"realm_rise":
			c.fx.audio.play("boss_spawn", 1.0)
			c.sound(REALM, "big", 1.0)
			c.fx.rig.add_trauma(0.5)
		"boss_spawn":                                       # she woke it: the seal under it bursts
			var at := _at(Vector2(e["x"], e["y"]))
			c.fx.flare(at + Vector3(0, 0.8, 0), Color.WHITE.lerp(_col(), 0.4), 5.0)
			c.fx.flash(at + Vector3(0, 1.5, 0), _col(), 30.0, 16.0, 0.6)
			c.fx.bend(at + Vector3(0, 0.5, 0), 8.0, 0.8, 0.3)
			c.crater(e["x"], e["y"], 2.6, REALM, 1.0)
			c.craft.sweep(at + Vector3(0, 0.3, 0), 1.0, 10.0, 0.8, _col(), 0.9, {"inner": 0.75, "high": 0.7, "turns": 2.0, "cover": 0.1})

# ---------------------------------------------------------------- the blocks

func signs(z: Dictionary, _mat: int, _o: Dictionary, q: float, left: float) -> bool:
	match String(z["kind"]):
		"realm_beat":
			_beat_signs(z, q, left)
		"realm_star":
			_star_signs(z, q, left)
		"realm_wheel":
			_wheel_signs(z, q, left)
	return true

func body(z: Dictionary, _mat: int, _o: Dictionary, since: float, act: float) -> void:
	if z["kind"] == "realm_wheel":
		_wheel_body(z, since, act)

func blow(z: Dictionary, _mat: int, o: Dictionary) -> void:
	match String(z["kind"]):
		"realm_beat":
			_beat_blow(z)
		"realm_star":
			_star_blow(z, o)
		"realm_wheel":
			if c.beat("realmwheel", 0.5):
				c.sound(REALM, "big", 1.0)
				c.fx.audio.play("f_strahl", 0.8)
				c.fx.rig.add_trauma(0.35)
				c.fx.flash(c.ground_at(z["x"], z["y"]) + Vector3(0, 2.0, 0), _col(), 30.0, 16.0, 0.5)
