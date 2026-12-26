class_name PortalView
extends Node3D
## The portals of the course (Course; user 26.12.2026): the one that throws her into the boss place, the one a beaten
## boss leaves, and the one she comes out of on the next stage. Upright, leaning back like the figures, it consists of
## what the boss was (its matter, BossMatter): thorny vines of the Behemoth, burning strands of the dragon, threads of the
## Amme, water of the choir ... The one before a fight is made of the broken glass of the picture.
## Layers: far the whirl in its opening, core the ring of three wound strands, near the pieces that circle and are drawn
## in; on the ground its light. It only reads Course.

const OVAL := Vector2(1.45, 2.10)          # half its width and height (metres)
const LEAN := -30.0                        # degrees it leans back towards the camera
const RINGED := 64                         # pieces that circle it, and those it draws in
const DRAWN := 90
const BEHIND := 0.55                       # it stands this much behind the spot, so she is before it
## What a portal is made of: matter of the strands and of the pieces (BossMatter), thickness, how knotted, how much it
## flows, the piece's length and slimness, how fast they circle, how much it glows.
const LOOKS := {
	"entry": {"ring": "night", "bits": "glass", "fat": 0.060, "rough": 0.9, "melt": 0.6, "bit": 0.42, "slim": 0.30, "speed": 0.07, "glow": 0.90, "deep": "night"},
	"behemoth": {"ring": "thorn", "bits": "thorn", "fat": 0.115, "rough": 1.0, "melt": 0.0, "bit": 0.40, "slim": 0.20, "speed": 0.004, "glow": 0.12, "deep": "mire"},
	"twins": {"ring": "fire", "bits": "ice", "fat": 0.070, "rough": 0.8, "melt": 1.0, "bit": 0.26, "slim": 0.26, "speed": 0.07, "glow": 1.00, "deep": "fire", "ring2": "ice"},
	"dragon": {"ring": "fire", "bits": "fire", "fat": 0.095, "rough": 1.0, "melt": 1.0, "bit": 0.13, "slim": 0.40, "speed": 0.09, "glow": 1.20, "deep": "fire"},
	"silk": {"ring": "silk", "bits": "silk", "fat": 0.034, "rough": 0.5, "melt": 0.0, "bit": 0.34, "slim": 0.04, "speed": 0.03, "glow": 0.10, "deep": "grief"},
	"hydra": {"ring": "water", "bits": "water", "fat": 0.085, "rough": 0.7, "melt": 1.0, "bit": 0.09, "slim": 0.70, "speed": 0.08, "glow": 0.45, "deep": "water"},
	"glass": {"ring": "glass", "bits": "glass", "fat": 0.060, "rough": 0.9, "melt": 0.0, "bit": 0.36, "slim": 0.24, "speed": 0.05, "glow": 0.55, "deep": "glass"},
	"grave": {"ring": "moon", "bits": "night", "fat": 0.110, "rough": 1.0, "melt": 0.0, "bit": 0.22, "slim": 0.34, "speed": 0.03, "glow": 0.80, "deep": "moon"},
	"ash": {"ring": "ash", "bits": "ash", "fat": 0.075, "rough": 1.0, "melt": 0.7, "bit": 0.15, "slim": 0.50, "speed": 0.05, "glow": 1.00, "deep": "ash"},
	"masks": {"ring": "grief", "bits": "rune", "fat": 0.070, "rough": 0.6, "melt": 0.5, "bit": 0.24, "slim": 0.42, "speed": 0.05, "glow": 0.80, "deep": "grief"},
}

var look := ""
var grown := 0.0
var shown := ""                            # pictures: a portal of this boss stands beside her all the time (portal_show=)
var shown_at := Vector2.ZERO
var _root := Node3D.new()
var _disc := ShaderMaterial.new()
var _strands: Array[ShaderMaterial] = []
var _bits := ShaderMaterial.new()
var _floor_mat := ShaderMaterial.new()
var _floor := MeshInstance3D.new()
var _light := OmniLight3D.new()
var _lamp := Color.WHITE
var _now := 0.0

func _init() -> void:
	name = "Portal"
	visible = false
	var noise: Texture2D = load("res://assets/fx/noise.png")
	add_child(_root)
	_root.rotation_degrees = Vector3(LEAN, 0, 0)
	var disc := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = OVAL * 2.0
	_disc.shader = preload("res://shaders/portal_disc.gdshader")
	_disc.set_shader_parameter("noise_tex", noise)
	q.material = _disc
	disc.mesh = q
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(disc)
	for k in 3:
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/portal_ring.gdshader")
		m.set_shader_parameter("noise_tex", noise)
		_strands.append(m)
		var s := MeshInstance3D.new()
		s.mesh = strand(k)
		s.material_override = m
		_root.add_child(s)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _piece()
	mm.instance_count = RINGED + DRAWN
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in mm.instance_count:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		var ring := i < RINGED
		mm.set_instance_custom_data(i, Color(rng.randf(), float(i) / RINGED, rng.randf_range(0.55, 1.15) * (1.0 if ring else 0.42), 0.0 if ring else 1.0))
	var pieces := MultiMeshInstance3D.new()
	pieces.multimesh = mm
	_bits.shader = preload("res://shaders/portal_piece.gdshader")
	_bits.set_shader_parameter("oval", OVAL)
	pieces.material_override = _bits
	pieces.custom_aabb = AABB(Vector3(-6, -6, -6), Vector3(12, 12, 12))
	_root.add_child(pieces)
	var fq := PlaneMesh.new()
	fq.size = Vector2(8.2, 6.4)
	_floor_mat.shader = preload("res://shaders/portal_floor.gdshader")
	_floor_mat.set_shader_parameter("noise_tex", noise)
	_floor_mat.render_priority = 1
	fq.material = _floor_mat
	_floor.mesh = fq
	_floor.position = Vector3(0, 0.05, 0.35)
	_floor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_floor)
	_light.shadow_enabled = false
	_light.omni_range = 6.5
	_light.omni_attenuation = 1.2
	add_child(_light)
	_root.position = Vector3(0, OVAL.y * cos(deg_to_rad(LEAN)) + 0.12, 0)
	_light.position = Vector3(0, 1.5, 1.1)

## Strand k of three: a tube that runs from the foot round the oval and back, wound round its middle line.
static func strand(k: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 150
	var sides := 9
	var wind := [5.0, 7.0, -6.0][k] as float
	var wide := [0.085, 0.13, 0.105][k] as float
	var at := func(u: float) -> Vector3:
		var w := -PI * 0.5 + u * TAU
		var a := u * TAU * wind + k * TAU / 3.0
		var d := 1.0 + cos(a) * wide * 0.75
		return Vector3(cos(w) * OVAL.x * d, sin(w) * OVAL.y * (1.0 + cos(a) * wide * 0.5), sin(a) * wide * 1.25)
	for i in steps + 1:
		var u := float(i) / steps
		var p: Vector3 = at.call(u)
		var along: Vector3 = ((at.call(u + 0.002) as Vector3) - (at.call(u - 0.002) as Vector3)).normalized()
		var side := along.cross(Vector3(0, 0, 1)).normalized()
		var up := side.cross(along).normalized()
		for j in sides + 1:
			var v := float(j) / sides
			var nrm := side * cos(v * TAU) + up * sin(v * TAU)
			st.set_normal(nrm)
			st.set_tangent(Plane(along, 1.0))
			st.set_uv(Vector2(u, v))
			st.set_uv2(Vector2(k, 0))
			st.add_vertex(p)
	for i in steps:
		for j in sides:
			var a := i * (sides + 1) + j
			var b := a + sides + 1
			for x in [a, b, a + 1, a + 1, b, b + 1]:
				st.add_index(x)
	return st.commit()

## A splinter: two points and four flat sides, one long.
static func _piece() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := Vector3(0, 0.5, 0)
	var low := Vector3(0, -0.5, 0)
	var belt: Array = []
	for k in 4:
		var w := k * PI * 0.5
		belt.append(Vector3(cos(w) * 0.5, -0.12 + 0.05 * float(k % 2), sin(w) * (0.5 if k % 2 == 0 else 0.3)))
	for k in 4:
		var a: Vector3 = belt[k]
		var b: Vector3 = belt[(k + 1) % 4]
		for tri: Array in [[top, a, b], [low, b, a]]:
			var nrm: Vector3 = (tri[2] - tri[0]).cross(tri[1] - tri[0]).normalized()
			for p: Vector3 in tri:
				st.set_normal(nrm)
				st.set_uv(Vector2(0.5, p.y + 0.5))
				st.add_vertex(p)
	return st.commit()

func dress(key: String) -> void:
	if key == look:
		return
	look = key
	var L: Dictionary = LOOKS.get(key, LOOKS["entry"])
	var a := BossMatter.of(L["ring"])
	var a2 := BossMatter.of(L.get("ring2", L["ring"]))
	var b := BossMatter.of(L["bits"])
	var d := BossMatter.of(L["deep"])
	for k in 3:
		var m := _strands[k]
		var mat := a2 if k == 1 else a
		m.set_shader_parameter("body", _dark(mat, 0.16))
		m.set_shader_parameter("tip", (BossMatter.TONE[mat] as Color).darkened(0.25))
		m.set_shader_parameter("hot", _v(BossMatter.HOT[mat]))
		m.set_shader_parameter("fat", float(L["fat"]) * [1.0, 0.72, 0.5][k])
		m.set_shader_parameter("rough", L["rough"])
		m.set_shader_parameter("melt", L["melt"])
		m.set_shader_parameter("shine", BossMatter.SHINE[mat])
		m.set_shader_parameter("glows", L["glow"])
	_bits.set_shader_parameter("body", _dark(b, 0.4))
	_bits.set_shader_parameter("tip", BossMatter.PALE[b])
	_bits.set_shader_parameter("hot", _v(BossMatter.HOT[b]))
	_bits.set_shader_parameter("shine", BossMatter.SHINE[b])
	_bits.set_shader_parameter("glows", L["glow"])
	_bits.set_shader_parameter("slim", L["slim"])
	_bits.set_shader_parameter("speed", L["speed"])
	_bits.set_shader_parameter("long", L["bit"])
	var hot: Color = BossMatter.HOT[d]
	_disc.set_shader_parameter("deep", _v(BossMatter.DEEP[d]) * 0.05)
	_disc.set_shader_parameter("glow", _v(BossMatter.DEEP[d]) * 0.85)
	_disc.set_shader_parameter("hot", _v(hot) * 0.75)
	_floor_mat.set_shader_parameter("glow", _v(BossMatter.DEEP[d]) * 0.55)
	_lamp = BossMatter.LAMP[d]
	_light.light_color = _lamp

## Its matter burnt dark: what the blow leaves of it (BossMatter.LEFT) with a share of its own colour.
static func _dark(mat: int, share: float) -> Color:
	var left: Color = BossMatter.LEFT[mat]
	return Color(left.r, left.g, left.b).lerp(BossMatter.TONE[mat], share)

## The colours of its whirl: how deep, its glow, its hottest, the gleam of the glass (Passage: the picture that goes after her into it).
static func tones(key: String) -> Array[Color]:
	var d := BossMatter.of((LOOKS.get(key, LOOKS["entry"]) as Dictionary)["deep"])
	var g: Color = BossMatter.DEEP[d]
	g = g * (0.85 / maxf(0.01, maxf(g.r, maxf(g.g, g.b))))
	var h: Color = BossMatter.HOT[d]
	h = h * (1.0 / maxf(1.0, maxf(h.r, maxf(h.g, h.b))))
	return [Color(g.r * 0.07, g.g * 0.07, g.b * 0.07), Color(g.r, g.g, g.b), Color(h.r, h.g, h.b).lerp(Color.WHITE, 0.45), Color(g.r, g.g, g.b).lerp(Color.WHITE, 0.55)]

## The middle of its eye in the world.
func eye() -> Vector3:
	return _root.global_position

static func _v(col: Color) -> Vector3:
	return Vector3(col.r, col.g, col.b)

func update(sim: Sim, dt: float) -> void:
	var C := sim.course
	var at := Vector2.INF
	var k := 0.0
	var greed := 0.0
	var key: String = C.boss_key if LOOKS.has(C.boss_key) else "entry"
	match C.phase:
		"arrive":
			key = "entry"
			at = C.gate_in
			k = smoothstep(1.45, 2.4, C.t) * (1.0 - smoothstep(3.1, 3.6, C.t))
			greed = _pulse(C.t, Course.OUT[0])
		"land":
			at = C.gate_in
			k = smoothstep(0.1, 0.7, C.t) * (1.0 - smoothstep(1.2, 1.62, C.t))
			greed = _pulse(C.t, Course.LAND_OUT[0])
		"won":
			at = C.portal
			k = smoothstep(0.0, 1.0, C.portal_t)
		"away":
			at = C.portal
			k = 1.0
			greed = smoothstep(0.0, 0.4, C.t)
	if shown != "":
		key = shown
		at = Vector2(sim.hero.x, sim.hero.y) + shown_at
		k = smoothstep(0.0, 1.0, _now)
	visible = at != Vector2.INF and k > 0.002 or shown != ""
	grown = k
	if not visible:
		return
	if not sim.paused():
		_now += dt
	dress(key)
	position = U.to3(at.x, at.y, sim.map.floor_h(at.x, at.y)) - Vector3(0, 0, BEHIND)
	for m: ShaderMaterial in [_disc, _bits, _floor_mat] + _strands:
		m.set_shader_parameter("now", _now)
		m.set_shader_parameter("grow", k)
		m.set_shader_parameter("greed", greed)
	_light.light_energy = (1.5 + 0.3 * sin(_now * 5.0) + 5.0 * greed) * k

## It flares as it throws her out.
static func _pulse(t: float, at: float) -> float:
	return smoothstep(at - 0.35, at, t) * (1.0 - smoothstep(at, at + 0.5, t))
