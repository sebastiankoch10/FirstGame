class_name DragonFigure
extends MeshInstance3D
## The dragon Aschenfluegel, painted new (user, 23.12.2026: choice B, green with wings of ash): one picture per key
## pose and view (tests/tools/bildki/drache.py), moved without drawn in-between pictures. Every picture has the same
## named points (mouth, wing tips, feet ...); they breathe, step, lash and recoil here, the picture follows them, and
## a change of pose or view fades one picture into the next while both follow the same points
## (shaders/figure_morph.gdshaderinc). Picture only: places, hits and timing come from the rules (BossDragon).

const ACTOR := "res://assets/figures/dragon"
enum P {MOUTH, CROWN, BREAST, HIP, WING_L, CLAW_L, WING_R, CLAW_R, TAIL_MID, TAIL, FOOT_FL, FOOT_FR, FOOT_HL, FOOT_HR}
const N := 14
## A mirrored picture shows its other side: left and right of the animal change places.
const OTHER: Array[int] = [0, 1, 2, 3, 6, 7, 4, 5, 8, 9, 11, 10, 13, 12]
## Its eight views (U.DIR_NAMES) from five painted ones: [painted view, mirrored].
const VIEWS := [["left", true], ["up_left", true], ["up", false], ["up_left", false], ["left", false],
	["down_left", false], ["down", false], ["down_left", true]]
## Poses without a picture of their own, shown by another one whose points move: from behind its mouth cannot be seen,
## from the front it crashes down with open jaws.
const SAME := {"breath_up": "stand_up", "slam_up": "stand_up", "roar_up": "rear_up", "slam_down": "breath_down"}
## Seconds a change into a pose takes; a turn by 45 degrees; the stiffness (1/s) of the points and how they settle.
const INTO := {"stand": 0.22, "breath": 0.13, "rear": 0.3, "slam": 0.08, "roar": 0.28, "up": 0.24, "beat": 0.18, "lying": 0.36}
const TURN := 0.11
## How far the pictures bend toward each other in a change, and how long both are seen: poses of one view fit each other
## point by point, two views do not (the head comes to the front, a wing hides), there the body moves as a whole.
const BEND := {"pose": 0.8, "view": 0.2, "fall": 0.8}
const BLEND := {"pose": 0.5, "view": 0.35, "fall": 0.12}      # its death runs slowed: two heads would show for long
## The point a hidden one goes with.
const WITH: Array[int] = [P.CROWN, P.BREAST, P.BREAST, P.HIP, P.BREAST, P.BREAST, P.BREAST, P.BREAST, P.HIP, P.HIP, P.BREAST, P.BREAST, P.HIP, P.HIP]
const WINGS: Array[int] = [P.WING_L, P.CLAW_L, P.WING_R, P.CLAW_R]
const STIFF: Array[float] = [17.0, 16.0, 15.0, 15.0, 12.0, 14.0, 12.0, 14.0, 10.0, 7.5, 40.0, 40.0, 40.0, 40.0]
const SETTLE := 0.6
const STEP_FEET := {P.FOOT_HL: 0.0, P.FOOT_FL: 0.25, P.FOOT_HR: 0.5, P.FOOT_FR: 0.75}    # the walk of a heavy beast
const STANCE := 0.66                    # share of a step a foot stands
const FLAT := 0.79                      # ground depth in the picture (sin of the camera's pitch)
const EMBERS: Array[float] = [0.25, 0.6, 1.0, 1.5]      # the glow of its cracks per phase of the fight

static var _meta := {}

var mat: ShaderMaterial
var clock := 0.0
var pose := "stand"
var view := 4
var pic_a: Array = []                   # [cell, mirrored]
var pic_b: Array = []
var pts_a := PackedVector2Array()       # the points of both pictures at rest
var pts_b := PackedVector2Array()
var seen_b: Array[bool] = []            # which of its points the picture b shows
var to_a := Transform2D.IDENTITY        # the body of b as it lies in a, and the other way round
var to_b := Transform2D.IDENTITY
var change := "pose"
var share := 1.0                        # how far the change from a to b is
var dur := 0.2
var arc := 0.0                          # how far the wing tips swing outward in a beat
var off := PackedVector2Array()         # what the points do on top of the pictures, and their speed
var vel := PackedVector2Array()
var stride := 0.0                       # phase of the walk
var last := Vector2.INF
var speed := 0.0
var embers := 0.3
var struck := 0.0
var gaze := 0.0                         # how far it turns after its sweeping fire
var landed := false

static func meta() -> Dictionary:
	if _meta.is_empty():
		_meta = JSON.parse_string(FileAccess.get_file_as_string(ACTOR + ".json"))
	return _meta

func _init() -> void:
	var edge := _material("res://shaders/figure_morph_edge.gdshader")
	edge.render_priority = -2             # like the soft rim of every painted figure (FigureBatch)
	mat = _material("res://shaders/figure_morph.gdshader")
	mat.next_pass = edge
	var quad := QuadMesh.new()
	quad.subdivide_width = 47
	quad.subdivide_depth = 39
	quad.material = mat
	mesh = quad
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-30, -10, -30), Vector3(60, 50, 60))
	layers = 2
	off.resize(N)
	vel.resize(N)

func _material(path: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(path)
	m.set_shader_parameter("atlas", load(ACTOR + ".png"))
	return m

func _tell(key: String, value: Variant) -> void:
	mat.set_shader_parameter(key, value)
	(mat.next_pass as ShaderMaterial).set_shader_parameter(key, value)

static func picture(p: String, dir8: int) -> Array:
	var V: Array = VIEWS[dir8]
	var name := p + "_" + String(V[0])
	return [meta()["cells"][SAME.get(name, name)], V[1]]

## The points of a picture at rest, image pixels right / up from its foot, named after the animal's own sides.
static func rest(pic: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(N)
	var pts: Array = pic[0]["points"]
	for i in N:
		var p: Array = pts[OTHER[i]] if pic[1] else pts[i]
		out[i] = Vector2(-float(p[0]) if pic[1] else float(p[0]), p[1])
	return out

## Which points of a picture are seen in it.
static func seen(pic: Array) -> Array[bool]:
	var out: Array[bool] = []
	var as_: Array = pic[0]["as"]
	for i in N:
		var k: int = OTHER[i] if pic[1] else i
		out.append(int(as_[k]) == k)
	return out

## The turn, stretch and shift that brings points onto others best; the fewer they agree, the more it is a mere shift.
static func fit(from: PackedVector2Array, to: PackedVector2Array, use: Array[bool]) -> Transform2D:
	var n := 0
	var fm := Vector2.ZERO
	var tm := Vector2.ZERO
	for i in N:
		if use[i]:
			n += 1
			fm += from[i]
			tm += to[i]
	if n < 3:
		return Transform2D.IDENTITY
	fm /= n
	tm /= n
	var sxx := 2.0e5
	var syy := 2.0e5
	var sxy := 0.0
	var gx := Vector2.ZERO                     # what x and y of a point add to where it goes
	var gy := Vector2.ZERO
	for i in N:
		if use[i]:
			var a := from[i] - fm
			var d := to[i] - tm - a
			sxx += a.x * a.x
			syy += a.y * a.y
			sxy += a.x * a.y
			gx += d * a.x
			gy += d * a.y
	var det := sxx * syy - sxy * sxy
	var T := Transform2D(Vector2(1, 0) + (gx * syy - gy * sxy) / det, Vector2(0, 1) + (gy * sxx - gx * sxy) / det, Vector2.ZERO)
	T.origin = tm - T * fm
	return T

## The way it looks, in the picture: right / up.
static func ahead(dir: float) -> Vector2:
	return Vector2(U.ldx(1.0, dir), -U.ldy(1.0, dir) * FLAT)

# ---------------------------------------------------------------- what it shows

## What it does, by the name of the attack that looks the same: a gust of fire is a breath, the rift a blow of its feet.
static func _key(b: Dictionary) -> String:
	if b["cast_key"] == "strike":
		return "arc" if b.get("blow", "") == "gust" else "stomp"
	return b["cast_key"]

## The pose for the state of the fight.
func _pose(b: Dictionary) -> String:
	var st: String = b["state"]
	var key := _key(b)
	if b["dying"]:
		return "lying" if float(b["death_t"]) > 0.14 else "stand"
	if b["air"] or float(b["lift"]) > 20.0:
		return "up" if fposmod(clock * 1.7, 1.0) < 0.52 else "beat"
	if st in ["intro", "transition", "enrage"]:
		return "roar"
	if b["fire"]:
		return "breath"
	if st == "windup" or st == "active":
		var on := st == "active"
		match key:
			"beam", "arc", "void", "volley", "bite":
				# the jaws open just before it breathes
				return "breath" if on or float(b["warning"]) - float(b["attack_age"]) < INTO["breath"] else "stand"
			"stomp", "slam":
				return ("slam" if float(b["state_age"]) < 0.9 else "stand") if on else "rear"
			"tail":
				return "stand"                 # it whirls about (show_boss), its tail lashes by its points alone (_wish)
			"wind":
				return "up" if (fposmod(float(b["state_age"]) * 2.2, 1.0) > 0.5 if on else true) else "beat"
			_:
				return "roar"
	return "stand"

func _turn_to(p: String, dir8: int, dt: float) -> void:
	if pic_b.is_empty():
		pose = p
		view = dir8
		pic_b = picture(p, dir8)
		pic_a = pic_b
		pts_b = rest(pic_b)
		seen_b = seen(pic_b)
		for i in N:
			if not seen_b[i]:
				pts_b[i] = pts_b[WITH[i]]
		pts_a = pts_b
	share = minf(1.0, share + dt / dur)
	if share < 1.0 or (p == pose and dir8 == view):
		return
	# it turns through the views between, one change after the other, and rears or takes wing only when it has turned
	var d := posmod(dir8 - view + 4, 8) - 4
	if d != 0 and p in ["rear", "roar", "up", "beat"]:
		p = pose
	arc = 1.0 if (pose == "up" and p == "beat") or (pose == "beat" and p == "up") else 0.0
	dur = TURN if p == pose else float(INTO[p])
	landed = landed and p == pose
	pose = p
	view = posmod(view + signi(d), 8)
	change = "pose" if d == 0 else "view"
	share = 0.0
	_pair(picture(pose, view))
	# from the front its head goes all the way from the sky to the ground: too far to pull the picture along
	if (to_b * pts_a[P.MOUTH]).distance_to(pts_b[P.MOUTH]) > 200.0:
		change = "view"
	if pose == "lying":
		change = "fall"

## The next picture: which of its points goes to which of the shown one. A point only one of them shows moves with the
## whole body; its wings are paired by their places (from the side one is hidden, seen from behind it is the other).
func _pair(pic: Array) -> void:
	pic_a = pic_b
	pts_a = pts_b
	var seen_a := seen_b
	pic_b = pic
	pts_b = rest(pic_b)
	seen_b = seen(pic_b)
	var stay := 0.0
	var cross := 0.0
	for k in 4:
		var i := WINGS[k]
		var j := WINGS[(k + 2) % 4]
		stay += pts_a[i].distance_squared_to(pts_b[i]) if seen_a[i] and seen_b[i] else 9.0e4
		cross += pts_a[i].distance_squared_to(pts_b[j]) if seen_a[i] and seen_b[j] else 9.0e4
	if cross < stay:
		for k in 2:
			var i := WINGS[k]
			var j := WINGS[k + 2]
			var p := pts_b[i]
			pts_b[i] = pts_b[j]
			pts_b[j] = p
			var s := seen_b[i]
			seen_b[i] = seen_b[j]
			seen_b[j] = s
	var both: Array[bool] = []
	for i in N:
		both.append(seen_a[i] and seen_b[i])
	to_b = fit(pts_a, pts_b, both)
	to_a = fit(pts_b, pts_a, both)
	for i in N:
		if i == P.MOUTH and not both[i]:
			# from behind its mouth is hidden, but its fire still starts there: before its head
			if not seen_b[i]:
				pts_b[i] = pts_b[P.CROWN]
			if not seen_a[i]:
				pts_a[i] = pts_a[P.CROWN]
		elif seen_a[i] and not seen_b[i]:
			pts_b[i] = to_b * pts_a[i]
		elif seen_b[i] and not seen_a[i]:
			pts_a[i] = to_a * pts_b[i]
		elif not both[i]:
			pts_a[i] = pts_a[WITH[i]]
			pts_b[i] = pts_b[WITH[i]]

func _kick(i: int, v: Vector2) -> void:
	vel[i] += v

## Where every point wants to be on top of its picture (image pixels right / up).
func _wish(b: Dictionary, dir: float) -> PackedVector2Array:
	var w := PackedVector2Array()
	w.resize(N)
	var t := clock
	var st: String = b["state"]
	var key := _key(b)
	var f := ahead(dir)
	var live := 0.0 if b["dying"] else 1.0
	var rough := 1.0 + 0.5 * float(int(b["phase"]) - 1)       # it breathes harder in every phase
	var br := sin(t * (1.6 + 0.25 * rough)) * live
	w[P.BREAST] = Vector2(0, 4.0 * br)
	w[P.CROWN] = Vector2(4.0 * sin(t * 0.8), 5.0 * sin(t * 1.6 - 0.6)) * live
	w[P.MOUTH] = Vector2(6.0 * sin(t * 0.8 - 0.3), 6.0 * sin(t * 1.6 - 0.9)) * live
	w[P.HIP] = Vector2(0, 2.0 * br)
	for i: int in [P.WING_L, P.WING_R]:
		var side := signf(pts_b[i].x) if absf(pts_b[i].x) > 1.0 else 1.0
		w[i] = Vector2(side * 7.0 * br, 9.0 * sin(t * 1.4 - 0.8)) * live
		w[i + 1] = Vector2(side * 3.0 * br, 6.0 * br)
	w[P.TAIL] = Vector2(20.0 * sin(t * 1.15), 8.0 * sin(t * 1.9)) * live
	w[P.TAIL_MID] = Vector2(8.0 * sin(t * 1.15 + 0.5), 3.0 * sin(t * 1.9)) * live
	if speed > 8.0 and pose in ["stand", "breath"]:
		_walk(w, b)
	if st == "windup":
		var e := smoothstep(0.0, 1.0, clampf(float(b["attack_age"]) / maxf(0.1, float(b["warning"])), 0.0, 1.0))
		var shake := Vector2(_n(1), _n(2)) * 3.0 * smoothstep(0.6, 1.0, e)
		match key:
			"beam", "arc", "void", "volley", "bite":
				w[P.MOUTH] += -f * 46.0 * e + Vector2(0, 20.0 * e) + shake
				w[P.CROWN] += -f * 40.0 * e + Vector2(0, 13.0 * e) + shake
				w[P.BREAST] += -f * 14.0 * e + Vector2(0, 7.0 * e)
				for i: int in [P.WING_L, P.WING_R]:
					w[i] += Vector2(signf(pts_b[i].x) * 14.0 * e, 22.0 * e)
					w[i + 1] += Vector2(0, 14.0 * e)
			"tail":
				var side := Vector2(-f.y, f.x * FLAT)
				w[P.TAIL] += side * 150.0 * e + Vector2(0, 20.0 * e)
				w[P.TAIL_MID] += side * 70.0 * e
				w[P.HIP] += side * 10.0 * e
				w[P.MOUTH] += f * 14.0 * e
			"stomp", "slam":
				w[P.BREAST] += Vector2(0, 14.0 * e)
				w[P.CROWN] += Vector2(0, 14.0 * e) + shake
				w[P.MOUTH] += Vector2(0, 16.0 * e) + shake
				w[P.FOOT_FL] = Vector2(6.0 * sin(t * 5.0), 16.0 * e)
				w[P.FOOT_FR] = Vector2(6.0 * sin(t * 5.0 + 2.0), 16.0 * e)
			_:
				w[P.MOUTH] += shake * 1.5
				w[P.CROWN] += shake
	elif st == "active" or b["fire"]:
		var age: float = b["state_age"]
		match "beam" if b["fire"] else key:
			"beam", "arc", "void", "volley":
				# the jaws stay where the fire starts, the head turns about them after it, the body holds against it
				var aim := ahead(b["fire_a"] if b["fire"] else b["aim"]) - f
				var jolt := Vector2(_n(3), _n(4)) * 3.0
				w[P.MOUTH] = aim * 14.0 + jolt
				w[P.CROWN] += aim * -46.0 + jolt * 0.7
				w[P.BREAST] += aim * 12.0 - f * 6.0 + jolt * 0.3
			"bite":
				var q := smoothstep(0.0, 0.09, age) * (1.0 - smoothstep(0.2, 0.5, age))
				w[P.MOUTH] += f * 95.0 * q
				w[P.CROWN] += f * 78.0 * q
				w[P.BREAST] += f * 34.0 * q
			"tail":
				var side := Vector2(-f.y, f.x * FLAT)
				var s := lerpf(1.0, -1.0, smoothstep(0.0, 0.3, age))
				w[P.TAIL] += side * 190.0 * s - f * 60.0 * (1.0 - absf(s))
				w[P.TAIL_MID] += side * 85.0 * s
				w[P.HIP] += side * -14.0 * s
			_:
				w[P.MOUTH] += Vector2(_n(5), _n(6)) * 3.0
	if st in ["transition", "enrage"] or pose == "roar":
		var jolt := Vector2(_n(7), _n(8)) * (4.0 if st == "enrage" else 2.5)
		w[P.MOUTH] += jolt
		w[P.CROWN] += jolt * 0.7
		for i: int in [P.WING_L, P.WING_R]:
			w[i] += Vector2(signf(pts_b[i].x) * 12.0, 8.0) * sin(t * 6.0)
	if pose == "up" or pose == "beat":
		for i: int in [P.BREAST, P.CROWN, P.MOUTH, P.HIP]:
			w[i] += Vector2(0, -10.0 if pose == "up" else 12.0)
		for i: int in [P.WING_L, P.WING_R]:      # the painted wings of some views hardly differ: the beat is theirs too
			w[i] += Vector2(0, 55.0 if pose == "up" else -75.0)
			w[i + 1] += Vector2(0, 26.0 if pose == "up" else -30.0)
	# a point the picture hides goes with the body beside it
	for i in N:
		if not seen_b[i]:
			w[i] = w[WITH[i]]
	return w

## Its walk: each foot stands on its place while the body passes over it, then swings forward; the shoulders and the
## hip rise and fall with the feet, head and tail sway against each other.
func _walk(w: PackedVector2Array, b: Dictionary) -> void:
	var go := ahead(b["dir"])
	var len := _reach()
	for i: int in STEP_FEET:
		var p := fposmod(stride + float(STEP_FEET[i]), 1.0)
		if p < STANCE:
			w[i] = go * len * (0.5 - p / STANCE)
		else:
			var q := (p - STANCE) / (1.0 - STANCE)
			w[i] = go * len * (smoothstep(0.0, 1.0, q) - 0.5) + Vector2(0, sin(q * PI) * 30.0)
	var a := stride * TAU
	w[P.BREAST] += Vector2(0, 6.0 * cos(a * 2.0 - 0.6))
	w[P.HIP] += Vector2(0, 5.0 * cos(a * 2.0 + 1.0))
	var sway := Vector2(-go.y, go.x)
	w[P.CROWN] += sway * 6.0 * sin(a) + Vector2(0, 7.0 * cos(a * 2.0 - 1.4))
	w[P.MOUTH] += sway * 9.0 * sin(a - 0.3) + Vector2(0, 9.0 * cos(a * 2.0 - 1.7))
	w[P.TAIL] += -sway * 26.0 * sin(a - 0.8)
	w[P.TAIL_MID] += -sway * 12.0 * sin(a - 0.4)

## The length of a step in image pixels: longer when it hurries.
func _reach() -> float:
	return clampf(64.0 + speed * 0.32, 64.0, 128.0)

func _n(i: int) -> float:
	return sin(clock * (31.0 + i * 5.3) + i * 1.7) * 0.6 + sin(clock * (47.0 + i * 3.1) + i) * 0.4

# ---------------------------------------------------------------- one picture

## b: the boss, at: its feet in the 3D world, lift: world units over the ground, flash: white of a hit, 0..1.
func show_boss(b: Dictionary, at: Vector3, lift: float, flash: float, dissolve: float, dt: float) -> void:
	position = at
	clock += dt
	var here := Vector2(b["x"], b["y"])
	if last != Vector2.INF and dt > 0.0:
		var v := here.distance_to(last) / dt
		speed = lerpf(speed, v if v < 600.0 else 0.0, 1.0 - exp(-dt * 9.0))
		# the feet stand still on the ground: the phase of the walk follows the way it goes (two image pixels per unit)
		stride = fposmod(stride + here.distance_to(last) * 2.0 * STANCE / _reach(), 1.0)
	last = here
	var dir: float = b["dir"]
	if b["fire"] and not b["dying"]:
		# its beam sweeps: it turns after it by one view, only in the picture. The lane still starts where it began to
		# breathe; the stream of fire leaves its jaws and flows into the lane (BossView._beam), two views off it could not
		var d := U.adiff(b["fire_a"], dir)
		if absf(d) > 30.0:
			gaze = signf(d) * 45.0
		elif absf(d) < 15.0:
			gaze = 0.0
		dir = fposmod(dir + gaze, 360.0)
	else:
		gaze = 0.0
	var lash: bool = b["cast_key"] == "tail" and b["state"] in ["windup", "active"] and not b["dying"]
	if lash:
		dir = fposmod(dir + 180.0, 360.0)     # it whirls about: the tail strikes where she stands
	var want := _pose(b)
	_turn_to(want, U.dir8(dir), dt)
	# a hit throws its head and breast back
	var hit := flash > 0.16
	if hit and struck <= 0.0 and not b["dying"]:
		struck = 0.35
		var f := ahead(dir)
		_kick(P.MOUTH, -f * 210.0 + Vector2(0, 90.0))
		_kick(P.CROWN, -f * 170.0 + Vector2(0, 60.0))
		_kick(P.BREAST, -f * 80.0)
	struck = maxf(0.0, struck - dt)
	if pose == "slam" and share >= 1.0 and not landed:
		landed = true                      # the crash runs through its body
		_kick(P.BREAST, Vector2(0, -260.0))
		_kick(P.CROWN, Vector2(0, -420.0))
		_kick(P.MOUTH, Vector2(0, -480.0))
		for i: int in [P.WING_L, P.WING_R]:
			_kick(i, Vector2(0, 520.0))
		_kick(P.TAIL, Vector2(0, 420.0))
	var w := _wish(b, dir)
	var left := minf(dt, 0.05)
	while left > 0.0:                        # small steps: a slow picture never makes the points swing wild
		var h := minf(left, 1.0 / 120.0)
		left -= h
		for i in N:
			var k := STIFF[i] * (2.0 if lash and i >= P.TAIL_MID and i <= P.TAIL else 1.0)
			vel[i] += ((w[i] - off[i]) * k * k - vel[i] * 2.0 * SETTLE * k) * h
			off[i] += vel[i] * h
	_draw_points()
	_glow(b, dt)
	_tell("lift", lift * 2.0)
	_tell("flash", flash)
	_tell("dissolve", dissolve)

func _draw_points() -> void:
	var e := smoothstep(0.0, 1.0, share)
	_bend("a", pts_a, _between(Transform2D.IDENTITY, to_b, e), e)
	_bend("b", pts_b, _between(to_a, Transform2D.IDENTITY, e), e)
	_cell("a", pic_a, 0.0)
	var half: float = BLEND[change] * 0.5
	_cell("b", pic_b, smoothstep(0.5 - half, 0.5 + half, share))

static func _between(s: Transform2D, t: Transform2D, e: float) -> Transform2D:
	return Transform2D(s.x.lerp(t.x, e), s.y.lerp(t.y, e), s.origin.lerp(t.origin, e))

## One picture on its way: the body goes along as a whole (T), its points a part of the way to where they shall be.
func _bend(which: String, at_rest: PackedVector2Array, T: Transform2D, e: float) -> void:
	var back := T.affine_inverse()
	var bend: float = BEND[change]
	var out: Array[Vector4] = []
	for i in N:
		var p := pts_a[i].lerp(pts_b[i], e)
		if arc > 0.0 and (i == P.WING_L or i == P.WING_R):
			p.x += signf(p.x) * 90.0 * sin(e * PI)
		p = (T * at_rest[i]).lerp(p, bend) + off[i]
		var left := at_rest[i] - back * p
		out.append(Vector4(p.x, p.y, left.x, left.y))
	_tell("pts_" + which, out)
	_tell("base_" + which, Vector4(back.x.x, back.x.y, back.y.x, back.y.y))
	_tell("shift_" + which, back.origin)

func _cell(which: String, pic: Array, part: float) -> void:
	var r: Array = pic[0]["rect"]
	var o: Array = pic[0]["foot"]
	_tell("rect_" + which, Vector4(r[0], r[1], r[2], r[3]))
	_tell("foot_" + which, Vector4(o[0], o[1], 1.0 if pic[1] else 0.0, part))

## Where a point of its body is now, image pixels right / up from its foot.
func point(i: int) -> Vector2:
	return pts_a[i].lerp(pts_b[i], smoothstep(0.0, 1.0, share)) + off[i]

## Its fire: the cracks glow stronger in every phase; before it breathes the heat gathers in its breast and climbs to
## the mouth; when it dies everything goes out.
func _glow(b: Dictionary, dt: float) -> void:
	var st: String = b["state"]
	var key := _key(b)
	var to := EMBERS[clampi(int(b["phase"]) - 1, 0, 3)] * (1.0 + 0.2 * sin(clock * 2.3))
	var spot := point(P.BREAST)
	var power := 0.0
	var size := 95.0
	if b["dying"]:
		to = -0.6
	elif st == "enrage":
		to = 2.2
		power = 1.0
	elif b["fire"] or (key in ["beam", "arc", "void", "volley"] and st in ["windup", "active"]):
		var q := 1.0 if b["fire"] or st == "active" else clampf(float(b["attack_age"]) / maxf(0.1, float(b["warning"])), 0.0, 1.0)
		spot = spot.lerp(point(P.MOUTH), smoothstep(0.45, 1.0, q))
		power = 1.3 * smoothstep(0.0, 0.5, q)
		size = lerpf(120.0, 75.0, q)
		to += 0.5 * q
	elif pose == "roar":
		spot = point(P.MOUTH)
		power = 0.8
	embers = lerpf(embers, to, 1.0 - exp(-dt * (5.0 if b["dying"] else 3.0)))
	_tell("embers", embers)
	_tell("heat", Vector4(spot.x, spot.y, size, power * (1.0 + 0.12 * _n(9))))
