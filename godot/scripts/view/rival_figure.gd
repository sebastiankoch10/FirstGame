class_name RivalFigure
extends MeshInstance3D
## The Erzrivale, the knight without a face (user, 26.12.2026: choice A). A puppet of painted pieces: helmet, trunk, arms,
## legs, cape and sword are cut out of one painted picture per view (tests/tools/bildki/ritter.py) and moved here, so
## every blow can follow the clock of the fight, and at a later meeting new pieces (wing, wreath of blades) join him.
## One motion serves all eight views: hands, sword and feet are given in space (ahead, to his sword side, up) and seen
## from the view. Picture only: places, hits and timing come from the rules.

const ACTOR := "res://assets/figures/rival"
## Its eight views (U.DIR_NAMES) from five painted ones: [painted view, mirrored].
const VIEWS := DragonFigure.VIEWS
const FACING := {"down": 270.0, "down_left": 225.0, "left": 180.0, "up_left": 135.0, "up": 90.0}
const FLAT := 0.5                       # how much of a way over the ground is seen as up or down in the picture
const STANCE := 0.6                     # share of a step a foot stands
const REACH := 74.0                     # half a step, image pixels
const BODY := 25.0                      # image pixels: nearer to us than this a hand or a blade is before his body
const EARTH := 0.83                    # from here on down a blade in the ground ends in torn earth
const CAPE := Vector2i(9, 12)           # its net

## What a pose is made of. Hands: turn (degrees from ahead to his sword side), height (degrees up, 90 straight up, over
## 90 behind him) and reach (shares of the arm); A holds the sword, B is free. HOLD: 0 as painted, 1 as given here.
## KNEE: the knee of leg B on the ground.
enum F {SINK, AHEAD, LEAN, NOD, A_TURN, A_UP, A_FAR, A_HOLD, S_TURN, S_UP, B_TURN, B_UP, B_FAR, B_HOLD, BOTH, FOOT_A, RISE_A, FOOT_B, RISE_B, EYE, WIND, KNEE}
const REST := {F.SINK: 0.0, F.AHEAD: 0.0, F.LEAN: 0.0, F.NOD: 0.0, F.A_TURN: 30.0, F.A_UP: -70.0, F.A_FAR: 0.95, F.A_HOLD: 0.0, F.S_TURN: 20.0, F.S_UP: -60.0,
	F.B_TURN: 40.0, F.B_UP: -75.0, F.B_FAR: 0.95, F.B_HOLD: 0.0, F.BOTH: 0.0, F.FOOT_A: 0.0, F.RISE_A: 0.0, F.FOOT_B: 0.0, F.RISE_B: 0.0, F.EYE: 1.0, F.WIND: 0.0, F.KNEE: 0.0}
enum E {SOFT, FALL, OUT}                # how a pose is reached: gently, faster and faster, at once and then slower

## Both hands on the sword, its point in the ground before him.
const PLANTED := {F.A_TURN: -55.0, F.A_UP: -62.0, F.A_FAR: 0.85, F.A_HOLD: 1.0, F.S_TURN: 0.0, F.S_UP: -90.0, F.BOTH: 1.0}
## The motions: [second, how, what changes, ...]; "hit": when the blow lands (a longer or shorter warning stretches what lies
## before it), "loop": it goes round, "keep": the last pose stays.
const MOVES := {
	"idle": {"len": 4.0, "loop": true, "keys": [[0.0, E.SOFT, {}]]},
	"sleep": {"len": 1.0, "keep": true, "keys": [[0.0, E.SOFT, {}], [0.7, E.SOFT, PLANTED], [1.0, E.SOFT, {F.NOD: 1.0, F.LEAN: 5.0, F.EYE: 0.0}]]},
	"wake": {"len": 1.7, "keys": [[0.0, E.SOFT, "sleep"], [0.35, E.OUT, {F.EYE: 1.6, F.WIND: 0.5}], [0.9, E.SOFT, {F.NOD: -0.5, F.LEAN: -4.0, F.EYE: 1.3}], [1.7, E.SOFT, "rest"]]},
	"cleave": {"len": 1.95, "hit": 0.95, "keys": [[0.0, E.SOFT, {}],
		[0.3, E.SOFT, {F.A_TURN: -8.0, F.A_UP: 20.0, F.A_FAR: 0.75, F.A_HOLD: 1.0, F.S_TURN: 10.0, F.S_UP: 70.0, F.BOTH: 1.0, F.LEAN: -5.0}],
		[0.75, E.SOFT, {F.A_TURN: 10.0, F.A_UP: 92.0, F.A_FAR: 0.92, F.S_TURN: 6.0, F.S_UP: 138.0, F.LEAN: -11.0, F.NOD: -0.4, F.AHEAD: -16.0, F.FOOT_B: -34.0, F.EYE: 1.4}],
		[0.86, E.SOFT, {F.S_UP: 146.0, F.LEAN: -12.0}],
		[0.95, E.FALL, {F.A_TURN: -20.0, F.A_UP: -40.0, F.A_FAR: 1.0, F.S_TURN: 0.0, F.S_UP: -56.0, F.LEAN: 20.0, F.NOD: 0.7, F.AHEAD: 40.0, F.SINK: 40.0, F.FOOT_A: 62.0, F.EYE: 1.8, F.WIND: 1.0}],
		[1.35, E.SOFT, {F.A_UP: -43.0, F.S_UP: -59.0, F.EYE: 1.2, F.WIND: 0.0}], [1.95, E.SOFT, "rest"]]},
	"sweep": {"len": 1.75, "hit": 0.8, "keys": [[0.0, E.SOFT, {}],
		[0.62, E.SOFT, {F.A_TURN: 62.0, F.A_UP: -2.0, F.A_FAR: 0.62, F.A_HOLD: 1.0, F.S_TURN: 142.0, F.S_UP: 20.0, F.BOTH: 1.0, F.LEAN: -5.0, F.AHEAD: -10.0, F.FOOT_B: -26.0, F.EYE: 1.4}],
		[0.8, E.FALL, {F.A_TURN: -14.0, F.A_UP: -14.0, F.A_FAR: 0.95, F.S_TURN: 0.0, F.S_UP: -8.0, F.LEAN: 12.0, F.AHEAD: 24.0, F.SINK: 14.0, F.FOOT_A: 46.0, F.EYE: 1.8, F.WIND: -1.0}],
		[0.93, E.OUT, {F.A_TURN: -62.0, F.A_FAR: 0.72, F.S_TURN: -112.0, F.S_UP: 6.0, F.WIND: -0.5}],
		[1.2, E.SOFT, {F.S_TURN: -120.0, F.EYE: 1.1, F.WIND: 0.0}], [1.75, E.SOFT, "rest"]]},
	"plunge": {"len": 2.5, "hit": 0.95, "keys": [[0.0, E.SOFT, {}],
		[0.35, E.SOFT, PLANTED],
		[0.8, E.SOFT, {F.A_TURN: 4.0, F.A_UP: 77.0, F.A_FAR: 0.92, F.S_UP: -90.0, F.LEAN: -9.0, F.NOD: -0.5, F.SINK: -6.0, F.EYE: 1.6}],
		[0.95, E.FALL, {F.A_TURN: -40.0, F.A_UP: -64.0, F.A_FAR: 0.76, F.LEAN: 24.0, F.NOD: 1.0, F.SINK: 66.0, F.FOOT_A: 40.0, F.FOOT_B: -40.0, F.EYE: 2.2, F.WIND: 0.8}],
		[1.9, E.SOFT, {F.EYE: 1.6, F.WIND: 0.2}], [2.5, E.SOFT, "rest"]]},
	"call": {"len": 2.9, "hit": 1.0, "keys": [[0.0, E.SOFT, {}],
		[0.45, E.SOFT, {F.A_TURN: 50.0, F.A_UP: 10.0, F.A_FAR: 0.85, F.A_HOLD: 1.0, F.S_TURN: 30.0, F.S_UP: 40.0, F.LEAN: -3.0}],
		[1.0, E.OUT, {F.A_TURN: 50.0, F.A_UP: 76.0, F.A_FAR: 1.0, F.S_TURN: 20.0, F.S_UP: 88.0, F.B_TURN: 80.0, F.B_UP: -26.0, F.B_FAR: 1.0, F.B_HOLD: 1.0, F.LEAN: -8.0, F.NOD: -1.0, F.EYE: 2.2, F.WIND: 0.7}],
		[2.2, E.SOFT, {F.WIND: 0.4}], [2.9, E.SOFT, "rest"]]},
	"hurt": {"len": 0.5, "keys": [[0.0, E.SOFT, {}], [0.09, E.OUT, {F.LEAN: -13.0, F.NOD: -1.0, F.AHEAD: -20.0, F.FOOT_B: -22.0, F.EYE: 0.5, F.WIND: -0.6}], [0.5, E.SOFT, "rest"]]},
	"kneel": {"len": 0.9, "keep": true, "keys": [[0.0, E.SOFT, {}], [0.2, E.OUT, {F.LEAN: -8.0, F.NOD: -0.8, F.AHEAD: -14.0, F.EYE: 0.8}],
		[0.62, E.FALL, PLANTED, {F.SINK: 130.0, F.FOOT_A: 44.0, F.FOOT_B: -70.0, F.KNEE: 1.0, F.LEAN: 13.0, F.NOD: 0.6, F.AHEAD: 0.0, F.EYE: 0.35, F.A_TURN: -38.0, F.A_UP: -30.0, F.A_FAR: 0.66}], [0.9, E.SOFT, {F.NOD: 1.1, F.SINK: 140.0, F.EYE: 0.16}]]},
	"rise": {"len": 2.1, "keys": [[0.0, E.SOFT, "kneel"], [0.6, E.OUT, {F.EYE: 2.4, F.NOD: 0.2}], [1.45, E.SOFT, {F.SINK: 0.0, F.KNEE: 0.0, F.LEAN: -7.0, F.NOD: -0.9, F.A_TURN: -55.0, F.A_UP: -62.0, F.A_FAR: 0.85, F.FOOT_A: 0.0, F.FOOT_B: 0.0, F.EYE: 2.0, F.WIND: 0.9}], [2.1, E.SOFT, "rest"]]},
	"leave": {"len": 0.9, "keep": true, "keys": [[0.0, E.SOFT, {}], [0.45, E.SOFT, {F.A_TURN: 40.0, F.A_UP: -6.0, F.A_FAR: 0.75, F.A_HOLD: 1.0, F.S_TURN: 0.0, F.S_UP: 84.0}],
		[0.9, E.SOFT, {F.A_TURN: 10.0, F.A_UP: -52.0, F.A_FAR: 0.75, F.S_TURN: -12.0, F.S_UP: 121.0, F.EYE: 0.8}]]}}

static var _meta := {}
static var _tables := {}

var mat: ShaderMaterial
var glow: ShaderMaterial               # the halo of the light in his helmet
var view := "down"
var mirrored := false
var clock := 0.0
var move := "idle"
var pose := PackedFloat32Array()        # the pose shown now
var from := PackedFloat32Array()        # the pose the motion began in
var into := 1.0                         # how far it has left that pose
var stride := 0.0                       # phase of the walk
var pace := 0.0                         # 0 stands, 1 walks
var last := Vector2.INF
var sway := Vector2.ZERO                # the hem of the cape, a spring behind the body, image pixels
var sway_v := Vector2.ZERO
var _verts := PackedVector3Array()
var _uvs := PackedVector2Array()
var _own := PackedVector2Array()        # the place inside the helmet, from its light
var _col := PackedColorArray()
var _idx := PackedInt32Array()
var _size := Vector2.ONE                # of the atlas
var _eye_at := Vector2.ZERO
var _tip := Vector2.ZERO

static func meta() -> Dictionary:
	if _meta.is_empty():
		_meta = JSON.parse_string(FileAccess.get_file_as_string(ACTOR + ".json"))
	return _meta

func _init() -> void:
	var tex: Texture2D = load(ACTOR + ".png")
	_size = tex.get_size()
	var edge := ShaderMaterial.new()
	edge.shader = load("res://shaders/figure_pieces_edge.gdshader")
	edge.set_shader_parameter("atlas", tex)
	edge.render_priority = -2             # like the soft rim of every painted figure (FigureBatch)
	mat = ShaderMaterial.new()
	mat.shader = load("res://shaders/figure_pieces.gdshader")
	mat.set_shader_parameter("atlas", tex)
	mat.next_pass = edge
	glow = ShaderMaterial.new()
	glow.shader = load("res://shaders/figure_pieces_glow.gdshader")
	mesh = ArrayMesh.new()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-30, -10, -30), Vector3(60, 50, 60))
	layers = 2
	pose = _full(REST)
	from = pose.duplicate()

func _tell(key: String, value: Variant) -> void:
	mat.set_shader_parameter(key, value)
	(mat.next_pass as ShaderMaterial).set_shader_parameter(key, value)
	glow.set_shader_parameter(key, value)

# ---------------------------------------------------------------- poses

static func _full(d: Dictionary) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(F.size())
	for k: int in d:
		out[k] = d[k]
	return out

## A motion as whole poses: [second, how, pose].
static func table(name: String) -> Array:
	if not _tables.has(name):
		var now := REST.duplicate()
		var out := []
		for key: Array in MOVES[name]["keys"]:
			if key[2] is String:
				now = REST.duplicate() if key[2] == "rest" else _end(key[2])
			else:
				for k in range(2, key.size()):
					now.merge(key[k], true)
			out.append([key[0], key[1], _full(now)])
		_tables[name] = out
	return _tables[name]

static func _end(name: String) -> Dictionary:
	var out := REST.duplicate()
	for key: Array in MOVES[name]["keys"]:
		for k in range(2, key.size()):
			out.merge(key[k], true)
	return out

static func pose_at(name: String, t: float) -> PackedFloat32Array:
	var keys := table(name)
	var i := 0
	while i < keys.size() - 1 and keys[i + 1][0] <= t:
		i += 1
	if i == keys.size() - 1:
		return keys[i][2]
	var a: Array = keys[i]
	var b: Array = keys[i + 1]
	var q: float = clampf((t - a[0]) / maxf(b[0] - a[0], 0.001), 0.0, 1.0)
	match b[1]:
		E.FALL: q = q * q * q
		E.OUT: q = 1.0 - pow(1.0 - q, 3.0)
		_: q = smoothstep(0.0, 1.0, q)
	return _mix(a[2], b[2], q)

static func _mix(a: PackedFloat32Array, b: PackedFloat32Array, q: float) -> PackedFloat32Array:
	var out := a.duplicate()
	for k in out.size():
		out[k] = lerpf(a[k], b[k], q)
	return out

## The second of a motion for the clock of a blow: warned: share of its warning that is over, after: seconds since it landed.
static func second(name: String, warned: float, after: float) -> float:
	var hit: float = MOVES[name].get("hit", 0.0)
	return hit * clampf(warned, 0.0, 1.0) if warned < 1.0 else hit + after

# ---------------------------------------------------------------- what it shows

## at: his feet in the 3D world, here: the same place in units, dir: where he looks (degrees), name and t: the motion
## and its second, lift: units over the ground, flash: white of a hit.
func show_pose(at: Vector3, here: Vector2, dir: float, name: String, t: float, dt: float, lift := 0.0, flash := 0.0, dissolve := 0.0) -> void:
	position = at
	clock += dt
	var way := Vector2.ZERO
	if last != Vector2.INF and dt > 0.0 and here.distance_to(last) < 60.0:
		way = here - last
	last = here
	pace = lerpf(pace, clampf(way.length() / maxf(dt, 0.001) / 60.0, 0.0, 1.0), 1.0 - exp(-dt * 10.0))
	stride = fposmod(stride + way.length() * 2.0 * STANCE / (2.0 * REACH), 1.0)      # the feet stand still on the ground
	var V: Array = VIEWS[U.dir8(dir)]
	view = V[0]
	mirrored = V[1]
	if name != move:
		from = pose.duplicate()
		move = name
		into = 0.0
	into = minf(1.0, into + dt / 0.14)
	if MOVES[name].get("loop", false):
		t = fposmod(t, MOVES[name]["len"])
	pose = _mix(from, pose_at(name, t), smoothstep(0.0, 1.0, into)) if into < 1.0 else pose_at(name, t)
	_cloth(way, dir, dt)
	_build()
	_tell("lift", lift * 2.0)
	_tell("flash", flash)
	_tell("dissolve", dissolve)

## The hem stays behind when he goes and swings on when he stops; a blow throws it.
func _cloth(way: Vector2, dir: float, dt: float) -> void:
	var v := Vector2(way.x, -way.y * FLAT) / maxf(dt, 0.001)
	if mirrored:
		v.x = -v.x
	var side := _side()
	var wish := (-v * 0.32).limit_length(80.0) + side * pose[F.WIND] * -70.0 + Vector2(0, absf(pose[F.WIND]) * 26.0)
	var left := minf(dt, 0.05)
	while left > 0.0:
		var h := minf(left, 1.0 / 120.0)
		left -= h
		sway_v += ((wish - sway) * 55.0 - sway_v * 7.0) * h
		sway += sway_v * h

# ---------------------------------------------------------------- the puppet

func _ahead() -> Vector2:
	var a := deg_to_rad(FACING[view])
	return Vector2(cos(a), sin(a) * FLAT)

func _side() -> Vector2:
	var a := deg_to_rad(FACING[view] - 90.0 * float(meta()["views"][view]["side"]))
	return Vector2(cos(a), sin(a) * FLAT)

## A direction in space, as the picture shows it.
func _seen(turn: float, up: float) -> Vector2:
	var t := deg_to_rad(turn)
	var e := deg_to_rad(up)
	return (_ahead() * cos(t) + _side() * sin(t)) * cos(e) + Vector2(0, sin(e))

## How far such a direction points at the viewer.
func _near(turn: float, up: float) -> float:
	var t := deg_to_rad(turn)
	return -(sin(deg_to_rad(FACING[view])) * cos(t) + sin(deg_to_rad(FACING[view] - 90.0 * float(meta()["views"][view]["side"]))) * sin(t)) * cos(deg_to_rad(up))

func _joint(name: String) -> Vector2:
	var p: Array = meta()["views"][view]["joints"][name]
	return Vector2(p[0], p[1])

## The elbow between shoulder and hand: away from the body and down.
static func _elbow(s: Vector2, h: Vector2, upper: float, lower: float, out: Vector2) -> Vector2:
	var d := h - s
	var far := maxf(d.length(), 1.0)
	var n := d / far
	var along := far * upper / (upper + lower)
	var bulge := sqrt(maxf(0.0, upper * upper - along * along)) * 0.75
	var o := out - n * out.dot(n)
	return s + n * along + o * bulge

func _build() -> void:
	var P := pose
	var ah := _ahead()
	var breath := sin(clock * 1.7)
	var step := sin(stride * TAU)
	var swing := ah * cos(stride * TAU) * pace           # each arm against the leg of its side
	var bob := -absf(cos(stride * TAU)) * 7.0 * pace
	# the trunk leans round the hips
	var hip := _joint("hip")
	var neck := _joint("neck")
	var by := ah * P[F.AHEAD] + Vector2(step * 3.0 * pace * absf(ah.y) / FLAT, -P[F.SINK] + bob)
	var lean := deg_to_rad(P[F.LEAN] + 3.0 * pace)
	var T := Transform2D(-ah.x * sin(lean), Vector2.ZERO)      # ahead to the left: its head goes to the left
	var tall := cos(lean) + ah.y * sin(lean) * 0.9 + 0.006 * breath
	T.y *= tall
	T.origin = hip + by - T.basis_xform(hip)
	var N := deg_to_rad(P[F.NOD] * 13.0)
	var H := Transform2D(-ah.x * N, Vector2.ZERO)
	H.origin = T * neck + Vector2(ah.x * 6.0, -9.0 + ah.y * 14.0) * P[F.NOD] + Vector2(0, breath * 1.2) - H.basis_xform(neck)
	# the hands
	var sa := T * _joint("shoulder_a")
	var sb := T * _joint("shoulder_b")
	var reach: float = meta()["reach"]
	var up_len := reach * 0.5
	var out_a := (_side() + Vector2(0, -0.8)).normalized()
	var out_b := (-_side() + Vector2(0, -0.8)).normalized()
	var ha := sa + _seen(P[F.A_TURN], P[F.A_UP]) * reach * P[F.A_FAR]
	# painted: the arms hang and swing a little against the legs
	var R := Transform2D(0.012 * breath, Vector2.ZERO)
	var rest_ha := sa + R.basis_xform(T.basis_xform(_joint("hand_a") - _joint("shoulder_a"))) - swing * 13.0
	var rest_ea := sa + R.basis_xform(T.basis_xform(_joint("elbow_a") - _joint("shoulder_a"))) - swing * 6.0
	var ea := rest_ea.lerp(_elbow(sa, ha, up_len, up_len, out_a), P[F.A_HOLD])
	ha = rest_ha.lerp(ha, P[F.A_HOLD])
	var blade: float = meta()["blade"]
	var sw_rest := R.basis_xform(_joint("tip") - _joint("hand_a"))
	var sw := sw_rest.lerp(_seen(P[F.S_TURN], P[F.S_UP]) * blade, P[F.A_HOLD])
	if sw.length() < blade * 0.5:                   # it points at us: never a mere stump
		sw = (sw if sw.length() > 1.0 else Vector2(0, -1)).normalized() * blade * 0.5
	# its point goes into the ground: what is under it is not seen
	var ground := (cos(deg_to_rad(P[F.A_UP])) * cos(deg_to_rad(P[F.A_TURN])) * reach * P[F.A_FAR] + P[F.AHEAD]) * ah.y - 8.0
	var seen := 1.0
	if P[F.A_HOLD] > 0.5 and P[F.S_UP] < -45.0 and sw.y < -1.0 and ha.y + sw.y < ground:
		seen = clampf((ha.y - ground) / -sw.y, 0.2, 1.0)
	var Q := Transform2D(-0.012 * breath, Vector2.ZERO)
	var grip := ha - sw.normalized() * float(meta()["second"])
	var hb := sb + _seen(-P[F.B_TURN], P[F.B_UP]) * reach * P[F.B_FAR]
	var rest_hb := sb + Q.basis_xform(T.basis_xform(_joint("hand_b") - _joint("shoulder_b"))) + swing * 26.0
	var rest_eb := sb + Q.basis_xform(T.basis_xform(_joint("elbow_b") - _joint("shoulder_b"))) + swing * 11.0
	var eb := rest_eb.lerp(_elbow(sb, hb, up_len, up_len, out_b), P[F.B_HOLD])
	hb = rest_hb.lerp(hb, P[F.B_HOLD])
	eb = eb.lerp(_elbow(sb, grip, up_len, up_len, out_b), P[F.BOTH])
	hb = hb.lerp(grip, P[F.BOTH])
	# the feet
	var legs := {}
	for s: String in ["a", "b"]:
		var q := fposmod(stride + (0.0 if s == "a" else 0.5), 1.0)
		var go := 1.0 - 2.0 * q / STANCE if q < STANCE else -cos(PI * (q - STANCE) / (1.0 - STANCE))
		var high := 0.0 if q < STANCE else sin(PI * (q - STANCE) / (1.0 - STANCE))
		var foot := ah * (REACH * go * pace + P[F.FOOT_A if s == "a" else F.FOOT_B]) + Vector2(0, high * 30.0 * pace + P[F.RISE_A if s == "a" else F.RISE_B])
		var h0 := _joint("hip_" + s)
		var k0 := _joint("knee_" + s)
		var f0 := _joint("ankle_" + s)
		var h1 := h0 + by
		var f1 := f0 + foot
		var long := h0.distance_to(k0) + k0.distance_to(f0)
		var slack := maxf(0.0, long - h1.distance_to(f1))
		var k1 := k0 + (by + foot) * 0.5 + (ah + Vector2(0, 0.12)) * sqrt(slack * long) * 0.55
		if s == "b":
			k1 = k1.lerp(Vector2(k0.x + by.x * 0.6, 22.0) + ah * 14.0, P[F.KNEE])
		legs[s] = [h0, k0, f0, h1, k1, f1, high * pace]
	var sees: bool = meta()["views"][view]["joints"].has("eye")
	_eye_at = H * _joint("eye") if sees else H * (neck + Vector2(0, 46))
	_tip = ha + sw
	var J := {"cape": [], "trunk": T, "head": H,
		"arm_a": [_joint("shoulder_a"), _joint("elbow_a"), sa, ea], "fore_a": [_joint("elbow_a"), _joint("hand_a"), ea, ha],
		"arm_b": [_joint("shoulder_b"), _joint("elbow_b"), sb, eb], "fore_b": [_joint("elbow_b"), _joint("hand_b"), eb, hb]}
	J["pad_a"] = _leaned_pad("a", T, sa, ea)
	J["pad_b"] = _leaned_pad("b", T, sb, eb)
	for s: String in ["a", "b"]:
		var L: Array = legs[s]
		J["thigh_" + s] = [L[0], L[1], L[3], L[4]]
		J["shin_" + s] = [L[1], L[2], L[4], L[5]]
		var toes: float = ah.x * -0.35 * L[6] - (ah.x * 1.2 * P[F.KNEE] if s == "b" else 0.0)
		J["boot_" + s] = Transform2D(toes, L[5] - Transform2D(toes, Vector2.ZERO).basis_xform(L[2]))
	_verts.clear()
	_uvs.clear()
	_own.clear()
	_col.clear()
	_idx.clear()
	# the pieces, from the farthest to the nearest
	var order: Array = meta()["views"][view]["order"].duplicate()
	var part := Vector2(0, 1)                       # what of the sword lies over him, beside the whole sword behind him
	if P[F.A_HOLD] > 0.4:
		part = _layers(order, _near(P[F.A_TURN], P[F.A_UP]) * reach * P[F.A_FAR], _near(P[F.S_TURN], P[F.S_UP]) * blade, P)
	if ah.y < 0.0 and P[F.KNEE] > 0.5:              # the foot behind the knee on the ground
		order.erase("boot_b")
	if view in ["down", "down_left"] and ea.y > sa.y + 10.0:
		order.erase("pad_a")                        # a raised arm: the red cloth covers the shoulder
	for name: String in order:
		match name:
			"sword": _sword(ha, sw, seen)
			"sword_over": _sword(ha, sw, seen, part)
			"fist": _fist(ha, sw.normalized())
			"hand_b":
				if P[F.BOTH] > 0.6:
					_fist(hb, sw.normalized())
				else:
					_piece(name, J, T, by)
			_: _piece(name, J, T, by)
	_commit()

## The order of the pieces for a sword held like this. hand and way: how far the hand is before his body, and how much
## nearer the point of the sword than the hand. A sword that goes through that plane, as on his shoulder, is drawn whole
## behind him and its near part once more over him; returned is that part (shares of its length).
func _layers(order: Array, hand: float, way: float, P: PackedFloat32Array) -> Vector2:
	var front := view in ["down", "down_left"]
	var point := hand + way
	var part := Vector2(0, 1)
	if hand > BODY and point > -BODY:               # wholly before him
		if not front:
			for name: String in ["fore_a", "sword", "fist"] + (["fore_b", "hand_b"] if P[F.BOTH] > 0.6 else []):
				order.erase(name)
				order.append(name)
		elif P[F.A_UP] > 50.0 and P[F.S_UP] < 0.0:  # it hangs down from raised hands: before the upper arm too
			order.erase("sword")
			order.insert(order.find("fore_a"), "sword")
	else:
		order.erase("sword")
		order.insert(0 if view in ["up", "up_left"] else 1, "sword")
		if (hand > 0.0) != (point > 0.0) and absf(way) > 1.0:
			var pic: Dictionary = meta()["sword"]
			var q: float = (pic["at"][1] + float(meta()["blade"]) * -hand / way) / pic["rect"][3]
			part = Vector2(0, q) if hand > 0.0 else Vector2(q, 1)
			if hand > 0.0:
				order.insert(order.find("arm_a"), "sword_over")
			else:
				order.append("sword_over")
	if (front or view == "left") and P[F.A_UP] > 50.0:                  # arms over his head pass behind it, his light stays free
		order.erase("head")
		order.append("head")
	return part

func _leaned_pad(s: String, T: Transform2D, a: Vector2, e: Vector2) -> Transform2D:
	var r0 := T.basis_xform(_joint("elbow_" + s) - _joint("shoulder_" + s))
	var turn := r0.angle_to(e - a)
	var R := Transform2D(clampf(turn * 0.3, -0.45, 0.45), Vector2.ZERO) * Transform2D(T.x, T.y, Vector2.ZERO)
	R.origin = a - R.basis_xform(_joint("shoulder_" + s))
	return R

func _piece(name: String, J: Dictionary, T: Transform2D, by: Vector2) -> void:
	var pics: Dictionary = meta()["views"][view]["pieces"]
	if not pics.has(name):
		return
	var pic: Dictionary = pics[name]
	if name == "cape":
		_cape(pic, T, by)
		return
	var how: Variant = J.get(name if name != "hand_b" else "fore_b")
	if how is Array:                                # a limb: from joint to joint, stretched along it, never wider
		var bone: Array = pic["bone"]
		var a0 := Vector2(bone[0][0], bone[0][1])
		var b0 := Vector2(bone[1][0], bone[1][1])
		var d0 := b0 - a0
		var d1: Vector2 = how[3] - how[2]
		var k := clampf(d1.length() / d0.length(), 0.45, 1.25)
		if name == "hand_b":
			_quad(pic, func(p: Vector2) -> Vector2: return how[3] + (p - b0).rotated(d0.angle_to(d1)), Color(0, 1, 1))
			return
		var u0 := d0.normalized()
		var u1 := d1.normalized()
		_quad(pic, func(p: Vector2) -> Vector2:
			var r := p - a0
			return how[2] + u1 * r.dot(u0) * k + u1.orthogonal() * r.dot(u0.orthogonal()), Color(0, 1, 1))
	else:
		var M: Transform2D = how
		_quad(pic, func(p: Vector2) -> Vector2: return M * p, Color(clampf(pose[F.EYE] / 4.0, 0.0, 1.0), 1, 1), _joint("eye") if name == "head" and meta()["views"][view]["joints"].has("eye") else Vector2.INF)

## The sword is one and the same in all views, painted upright with its point down; the fist lies over its grip.
func _sword(hand: Vector2, way: Vector2, seen: float, part := Vector2(0, 1)) -> void:
	var k := way.length() / float(meta()["blade"])
	var u := way.normalized()
	_quad(meta()["sword"], func(p: Vector2) -> Vector2: return hand + u * -p.y * (k if p.y < 0.0 else 1.0) + u.orthogonal() * -p.x, Color(0, 1, 1), Vector2.INF, seen, part)

func _fist(hand: Vector2, u: Vector2) -> void:
	_quad(meta()["fist"], func(p: Vector2) -> Vector2: return hand + u * -p.y + u.orthogonal() * -p.x, Color(0, 1, 1))

## Four corners of a piece; seen: the share of it below the hand that is not in the ground; put: where a point of the painted picture (image pixels right / up from his feet) goes.
func _quad(pic: Dictionary, put: Callable, col: Color, eye := Vector2.INF, seen := 1.0, part := Vector2(0, 1)) -> void:
	var r: Array = pic["rect"].duplicate()
	var at := Vector2(pic["at"][0], pic["at"][1])
	if part != Vector2(0, 1):                       # only from here to there of its height
		at.y -= part.x * r[3]
		r[1] += part.x * r[3]
		r[3] *= part.y - part.x
		seen = 1.0
	if seen < 1.0:                                  # only down to so far below the hand
		r[3] = at.y + (r[3] - at.y) * seen
	# rows from top to bottom, how far down on its left and right edge: one where the picture bends at his feet
	# (figure_pieces.gdshaderinc; without it a boot stands before a blade), one where the torn earth begins
	var rows: Array[Vector2] = [Vector2.ZERO, Vector2.ONE]
	var bend := Vector2(_crossing(put.call(at), put.call(at + Vector2(0, -r[3]))), _crossing(put.call(at + Vector2(r[2], 0)), put.call(at + Vector2(r[2], -r[3]))))
	if bend.x > 0.0 and bend.y > 0.0:
		rows.insert(1, bend)
	if seen < 1.0 and (bend.x < 0.0 or bend.y < 0.0 or (bend.x < EARTH) == (bend.y < EARTH)):
		rows.insert(2 if rows.size() > 2 and bend.x < EARTH else 1, Vector2(EARTH, EARTH))
	for y in rows.size():
		var n := _verts.size()
		for x in 2:
			var c := Vector2(x, rows[y][x])
			var p := at + Vector2(c.x * r[2], -c.y * r[3])
			var tone := Color(col.r, col.g, 1.0 - clampf((c.y - EARTH) / (1.0 - EARTH), 0.0, 1.0)) if seen < 1.0 else col
			_put(put.call(p), Vector2(r[0] + c.x * r[2], r[1] + c.y * r[3]), tone, p - eye if eye != Vector2.INF else Vector2(999, 999))
		if y < rows.size() - 1:
			_idx.append_array([n, n + 1, n + 3, n, n + 3, n + 2])
	_layer += 1

## Where a line passes the height of his feet, 0 to 1 along it; -1: it does not.
static func _crossing(a: Vector2, b: Vector2) -> float:
	return a.y / (a.y - b.y) if a.y * b.y < 0.0 else -1.0

func _put(p: Vector2, uv: Vector2, col: Color, own: Vector2) -> void:
	_verts.append(Vector3(-p.x if mirrored else p.x, p.y, _layer))
	_uvs.append(uv / _size)
	_col.append(col)
	_own.append(own)

var _layer := 0

## The cape hangs from the shoulders; its hem swings behind the body and ripples.
func _cape(pic: Dictionary, T: Transform2D, by: Vector2) -> void:
	var r: Array = pic["rect"]
	var at := Vector2(pic["at"][0], pic["at"][1])
	var top := _joint("neck").y
	var hem: float = at.y - r[3]
	var n := _verts.size()
	for y in CAPE.y + 1:
		for x in CAPE.x + 1:
			var c := Vector2(float(x) / CAPE.x, float(y) / CAPE.y)
			var p := at + Vector2(c.x * r[2], -c.y * r[3])
			var v := clampf((top - p.y) / (top - hem), 0.0, 1.0)
			var w := smoothstep(0.0, 1.0, v)
			var q := (T * p).lerp(p + Vector2(by.x, maxf(by.y, -20.0) * 0.4), w)
			var wave := sin(clock * 2.3 + v * 4.2 - c.x * 3.0) * 5.0 + sin(clock * 3.7 + v * 6.0 + c.x * 5.0) * 2.5
			q += sway * pow(v, 1.5) + Vector2(wave * (1.0 + sway.length() * 0.02), wave * 0.35) * pow(v, 1.3)
			_put(q, Vector2(r[0] + c.x * r[2], r[1] + c.y * r[3]), Color(0, 1, 1), Vector2(999, 999))
	for y in CAPE.y:
		for x in CAPE.x:
			var i := n + y * (CAPE.x + 1) + x
			_idx.append_array([i, i + 1, i + CAPE.x + 2, i, i + CAPE.x + 2, i + CAPE.x + 1])
	_layer += 1

func _commit() -> void:
	_layer = 0
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _verts
	arrays[Mesh.ARRAY_TEX_UV] = _uvs
	arrays[Mesh.ARRAY_TEX_UV2] = _own
	arrays[Mesh.ARRAY_COLOR] = _col
	arrays[Mesh.ARRAY_INDEX] = _idx
	var m: ArrayMesh = mesh
	m.clear_surfaces()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	m.surface_set_material(0, mat)
	if pose[F.EYE] > 0.02:
		_halo(m)

## The halo round the light, seen from behind it stands behind his helmet.
func _halo(m: ArrayMesh) -> void:
	var sees: bool = meta()["views"][view]["joints"].has("eye")
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var at := PackedVector3Array()
	var way := PackedVector2Array()
	var col := PackedColorArray()
	for c: Vector2 in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var p := eye() + c * 170.0
		at.append(Vector3(p.x, p.y, 40.0 if sees else -2.0))
		way.append(c * 170.0)
		col.append(Color(clampf(pose[F.EYE] / 4.0, 0.0, 1.0), 1.0 if sees else 0.6, 1))
	arrays[Mesh.ARRAY_VERTEX] = at
	arrays[Mesh.ARRAY_TEX_UV] = way
	arrays[Mesh.ARRAY_TEX_UV2] = way
	arrays[Mesh.ARRAY_COLOR] = col
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	m.surface_set_material(1, glow)

## The light in his helmet and the point of his sword, image pixels right / up from his feet.
func eye() -> Vector2:
	return Vector2(-_eye_at.x if mirrored else _eye_at.x, _eye_at.y)

func tip() -> Vector2:
	return Vector2(-_tip.x if mirrored else _tip.x, _tip.y)
