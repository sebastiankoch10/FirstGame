class_name BossPicture
extends RefCounted
## What one boss adds to the common pieces of BossCraft: the kinds of its blocks (LOOKS), where its rays and breaths
## leave it, how it gathers its element, its walls, its cauldron, its Vernichtungsangriff. One file per boss.

const M := U.UNITS_PER_M

var c: BossCraft
var sim: Sim
var ink := "rune"                 # what its runes are drawn with (BossCraft.THINGS), and their colour
var ink_col := Color(0.95, 0.62, 0.22)

func setup(craft: BossCraft) -> void:
	c = craft
	sim = craft.sim

## The colour the room takes through its great attacks.
func tint() -> Color:
	return Color(1.0, 0.82, 0.70)

## Every picture while it is alive; b: the running fight.
func frame(_b: Dictionary) -> void:
	pass

## Where a ray or a breath of this block leaves the boss (the world); INF: from the ground where the block begins.
func source(_z: Dictionary, _b: Dictionary) -> Vector3:
	return Vector3.INF

## The signs, the lasting body and the blow of a block whose body is this boss's own ("own" in LOOKS); True: drawn here.
func signs(_z: Dictionary, _mat: int, _o: Dictionary, _q: float, _left: float) -> bool:
	return false

## Does this boss strike the blocks of the common onslaught (BossOnslaught, "ons_*") with a body of its own? They then
## come to signs() and blow() like its own blocks.
func takes(_z: Dictionary, _mat: int) -> bool:
	return false

func body(_z: Dictionary, _mat: int, _o: Dictionary, _since: float, _act: float) -> void:
	pass

func blow(_z: Dictionary, _mat: int, _o: Dictionary) -> void:
	pass

## Its Vernichtungsangriff falls.
func doom(_b: Dictionary) -> void:
	c.end_of_all(BossCraft.mats_of(_b))

## While its Vernichtungsangriff gathers: q 0..1, ebb: 1 until it has fallen, then it sinks back to 0.
func final(b: Dictionary, q: float, ebb: float) -> void:
	c.closing(BossCraft.mats_of(b)[0], q, ebb, lerpf(13.0, 0.8, q))

## The elements of the wall of its cauldron, out of those of its attacks.
func cage_mats(mats: Array[int]) -> Array[int]:
	return [mats[0]]

## A share of the warning that has run while it winds up, 0 else.
static func rising(b: Dictionary) -> float:
	return clampf(float(b["attack_age"]) / maxf(0.1, float(b["warning"])), 0.0, 1.0) if b["state"] == "windup" else 0.0

## A place it shows her before it strikes there (BossDef.show). k: how clearly it stands there now, q: the share of its
## time that has run. False: it glows like any warning.
func shown(_s: Dictionary, _mat: int, _k: float, _q: float) -> bool:
	return false

# ---------------------------------------------------------------- runes

## A rune drawn into the ground: two circles, a star of its own number of points between them, strokes along the rim.
## q: how much of it is drawn (one stroke after the other).
func sigil(foot: Vector3, r: float, own: float, q: float, glow: float, star: bool = true) -> void:
	if not c.seen(foot.x * M + U.WORLD_HALF, foot.z * M + U.WORLD_HALF, r) or glow <= 0.02:
		return
	var n := clampi(int(10 + r * 4.0), 12, 26)
	var turn := own * 1.7 + 0.12 * c.time * (1.0 if int(own) % 2 == 0 else -1.0)
	var wide := 0.05 + 0.007 * r
	for i in n:                                          # the outer circle, broken in three places
		if float(i) / n > q * 1.4 or i % maxi(5, n / 3) == 3:
			continue
		stroke_arc(foot, r, turn + i * TAU / n, r, turn + (i + 1) * TAU / n, wide, own + i, glow)
	var pts: int = [3, 4, 7, 8][int(own) % 4]             # a triangle, a square, stars of seven and eight points
	var skip := 1 if pts < 5 else 3
	for i in pts if star else 0:
		var u := clampf(q * (pts + 1.0) - i - 0.5, 0.0, 1.0)
		if u <= 0.0:
			continue
		var a := -turn * 1.5 + i * TAU / pts
		var b := a + skip * TAU / pts
		var p := foot + c.way(a) * r * 0.80
		var e := foot + c.way(b) * r * 0.80
		stroke(p, p.lerp(e, u), wide * 1.1, own + i * 3.0, glow * 1.1)
	for i in 8:                                          # signs between the circles
		if q < 0.35 + i * 0.07:
			break
		var a := turn + (i + 0.5) * TAU / 8.0
		var h := c.chance(own * 2.3 + i * 5.1)
		stroke_arc(foot, r * 0.84, a - 0.05, r * 0.95, a + 0.10 * (h - 0.5), wide * 0.8, own + i * 9.0, glow * 0.8)
		if h > 0.4:
			stroke_arc(foot, r * 0.89, a - 0.09, r * 0.89, a + 0.09, wide * 0.8, own + i * 11.0, glow * 0.8)

## A fan written full: broken arcs round its point, signs between them; q: how far outward they are drawn.
func written(z: Dictionary, q: float, glow: float) -> void:
	if glow <= 0.03:
		return
	var foot := c.ground_at(z["x"], float(z["y"]) + Hazards.FEET)
	var a0 := deg_to_rad(float(z["angle"]) - float(z["span"]) * 0.5 + 3.0)
	var wide := deg_to_rad(float(z["span"]) - 6.0)
	var own := float(z["id"])
	var r := 1.7
	var row := 0
	while r < 13.0 and r < float(z["r"]) / M:
		var g := glow * clampf(q * 3.0 - r / 13.0 * 2.0, 0.0, 1.0)
		var next := r * 1.24 + 0.75
		if g > 0.03:
			var n := maxi(2, int(ceilf(r * wide / 1.15)))
			for i in n:
				var a := a0 + wide * i / n
				var at := foot + c.way(a) * r
				if (i + row) % 5 != 4 and c.seen(at.x * M + U.WORLD_HALF, at.z * M + U.WORLD_HALF, 1.0):
					stroke_arc(foot, r, a, r, a + wide / n, 0.06, own + i, g)
			var mid := (r + next) * 0.5
			var tall := (next - r) * 0.30
			var many := maxi(1, int(mid * wide / 1.7))
			for i in many:
				var a := a0 + wide * (i + 0.5) / many
				var at := foot + c.way(a) * mid
				if not c.seen(at.x * M + U.WORLD_HALF, at.z * M + U.WORLD_HALF, 1.0):
					continue
				var h := c.chance(own * 1.3 + row * 7.7 + i * 3.1)
				var da := 0.26 / mid                        # an upright stave and one or two twigs, like carved letters
				stroke_arc(foot, mid - tall, a, mid + tall, a, 0.055, own + i * 2.0, g)
				stroke_arc(foot, mid + tall * 0.9, a, mid + tall * 0.25, a + (da if h < 0.5 else -da), 0.045, own + i * 5.0, g * 0.9)
				if h > 0.3:
					stroke_arc(foot, mid + tall * 0.2, a, mid - tall * 0.45, a + (da if h < 0.7 else -da), 0.045, own + i * 9.0, g * 0.9)
		r = next
		row += 1

func stroke_arc(foot: Vector3, r0: float, a0: float, r1: float, a1: float, wide: float, own: float, glow: float) -> void:
	stroke(foot + c.way(a0) * r0, foot + c.way(a1) * r1, wide, own, glow)

func stroke(p: Vector3, e: Vector3, wide: float, own: float, glow: float) -> void:
	c.rope(p + Vector3(0, 0.05, 0), e + Vector3(0, 0.05, 0), wide, ink_col, own, glow, 0.0, 0.0, ink)

## Signs written along a strip, one after the other.
func script(z: Dictionary, q: float) -> void:
	var a := deg_to_rad(float(z["angle"]))
	var span := c.cut(z)
	var u := span.x + 20.0
	var i := 0
	while u < span.y and i < 26:
		var g := clampf(q * 1.5 - (u - span.x) / maxf(1.0, span.y - span.x) * 0.9, 0.0, 1.0)
		if g > 0.0:
			var h := c.chance(float(z["id"]) + i * 3.3)
			var p := c.ground_at(float(z["x"]) + cos(a) * u, float(z["y"]) + Hazards.FEET - sin(a) * u)
			var w := float(z["width"]) / M * 0.34
			var side := c.way(a + PI * 0.5) * w
			stroke(p - side, p + side, 0.03, i * 2.0, 0.9 * g)
			stroke(p - side * (1.0 - 2.0 * h), p + c.way(a) * 0.45 + side * (h - 0.5), 0.03, i * 3.0, 0.9 * g)
		u += 46.0
		i += 1
