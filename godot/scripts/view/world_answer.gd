class_name WorldAnswer
extends Node3D
## The answer of a world to the fight (Weltregel, Visuelles Leitbild 4.3a point 5; Qualitaetsstandard W5), for the eye
## only: nothing of the game reads it, and it has its own random numbers.
## - Prints: her steps stay on the ground for a while (sand keeps traces), a heavy landing leaves a dish.
## - Pushes: an impact sends a front outward over the ground (shader values world_push0..3, world_answer.gdshaderinc):
##   crowns and palms shake as it passes, standing glass lights up, the ember under the glass wakes. Dust or shards
##   fly where it began.
## - Steps: her last two steps as shader values (world_step0, 1): the black glass glows under her feet.
## - Near: lights of a kind grow as she comes near (the turquoise signs of the golden city).

const PRINTS := 120
const STEP := 31.0                # units she walks between two prints
const FOOT := Vector2(0.30, 0.50) # metres: a print of hers
const FOOT_OFF := 7.0             # units a foot lies beside her line
const PUSH_GAP := 0.12            # seconds in which a second, weaker push is left out
const PUSH_LIFE := 1.3            # seconds a push of strength 1 runs (world_answer.gdshaderinc)
## what a world answers with: prints [colour and strength of the pressed ground, colour thrown up, seconds a print
## stays], steps (strength of the glow under her feet), dust (colour of what an impact throws up; lit by the world),
## shards (colour of sparks that glow), near {kind of light: [radius in metres, how much brighter right at it]}
const WORLDS := {
	"goldstadt": {"prints": [Color(0.15, 0.09, 0.05, 0.68), Color(0.96, 0.82, 0.58), 18.0], "dust": Color(0.90, 0.74, 0.50),
		"near": {"licht_pflanze": [5.0, 1.6]}},
	"wald": {"dust": Color(0.52, 0.50, 0.30), "near": {"licht_pflanze": [6.0, 2.2]}},
	"tempel": {"dust": Color(0.74, 0.70, 0.60), "near": {"licht_pflanze": [6.5, 1.9], "licht_laterne": [4.0, 1.4]}},
	"nebelgrat": {"steps": 0.0, "dust": Color(0.62, 0.64, 0.68), "near": {"licht_laterne": [5.0, 1.7], "licht_kerze": [4.0, 1.7]}},
	"schrein": {"steps": 1.0, "dust": Color(0.86, 0.78, 0.62), "near": {"licht_laterne": [5.0, 1.7], "licht_pflanze": [6.0, 1.8]}},
	"glaswueste": {"steps": 1.0, "shards": Color(0.55, 0.9, 1.0)},
}
## events of the game that strike the ground -> strength of their push (1: a landing elite); with a radius it scales
const IMPACTS := {"wel_blast": 0.8, "rx_land": 0.7, "ar_land": 0.7, "ar_shatter": 0.8, "rx_shatter": 0.7, "elite_land": 1.0,
	"boss_land": 1.3, "foe_slam": 0.6, "land": 0.4, "elite_death": 0.6, "boss_death": 1.5, "boss_strike": 0.7}

var sim: Sim
var fx: Fx
var W: Dictionary = {}
var time := 0.0
var prints: MultiMeshInstance3D
var print_next := 0
var print_count := 0
var _step_at := 0.0
var _left := false
var _last := Vector2()
var _way := Vector2(0, 1)
var pushes: Array = []            # four of [x, z (metres), seconds since, strength]
var steps: Array = []             # two of the same
var step_next := 0
var _push_t := 1.0
var _push_k := 0.0
var rng := RandomNumberGenerator.new()
var panes: Array = []

func setup(s: Sim) -> void:
	sim = s
	W = WORLDS.get(sim.map.world, {})
	rng.seed = 2412
	for i in 4:
		pushes.append([0.0, 0.0, 99.0, 0.0])
	for i in 2:
		steps.append([0.0, 0.0, 99.0, 0.0])
	_last = Vector2(sim.hero.x, sim.hero.y)
	_step_at = sim.hero.travel
	if W.has("prints"):
		var P: Array = W["prints"]
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shaders/ground_print.gdshader")
		mat.render_priority = -1
		mat.set_shader_parameter("dark", P[0])
		mat.set_shader_parameter("rim", P[1])
		var plane := PlaneMesh.new()
		plane.size = Vector2(1.0, 1.0)
		plane.material = mat
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = plane
		mm.instance_count = PRINTS
		mm.visible_instance_count = 0
		prints = MultiMeshInstance3D.new()
		prints.multimesh = mm
		prints.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		prints.custom_aabb = AABB(Vector3(-400, -5, -400), Vector3(800, 10, 800))
		add_child(prints)
	stage()
	_send()

## The map stands (anew): where no print lies (the windows in the floor), and the old prints go.
func stage() -> void:
	panes = (sim.map.data.get("gen", {}) as Dictionary).get("panes", [])
	print_next = 0
	print_count = 0
	if prints != null:
		prints.multimesh.visible_instance_count = 0

## The effects of the game throw the dust and the shards (their kinds are made once).
func bind(f: Fx) -> void:
	fx = f
	var ZB := GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD
	if W.has("dust"):
		var c: Color = W["dust"]
		fx.kind("world_dust", 6, 12, 0.9, fx.quad(Vector2(0.8, 0.6), "fx_mix", "puff"), ZB, {
			"direction": Vector3(0, 1, 0), "spread": 75.0, "flatness": 0.7, "initial_velocity_min": 0.6, "initial_velocity_max": 2.2,
			"gravity": Vector3(0, 0.25, 0), "damping_min": 1.6, "damping_max": 2.6, "scale_min": 0.6, "scale_max": 1.3,
			"scale_curve": FxKit.curve([[0.0, 0.45], [0.4, 1.0], [1.0, 1.35]]),
			"color_ramp": FxKit.ramp([[0.0, Color(c.r, c.g, c.b, 0.0)], [0.15, Color(c.r, c.g, c.b, 0.34)], [0.6, Color(c.r, c.g, c.b, 0.18)], [1.0, Color(c.r, c.g, c.b, 0.0)]]),
			"angle_min": 0.0, "angle_max": 360.0, "emission_shape": ParticleProcessMaterial.EMISSION_SHAPE_SPHERE, "emission_sphere_radius": 0.45,
			"lifetime_randomness": 0.3}, 0.85)
		fx.kind("world_step_dust", 6, 4, 0.55, fx.quad(Vector2(0.34, 0.26), "fx_mix", "puff"), ZB, {
			"direction": Vector3(0, 1, 0), "spread": 60.0, "flatness": 0.6, "initial_velocity_min": 0.2, "initial_velocity_max": 0.7,
			"gravity": Vector3(0, 0.2, 0), "damping_min": 1.2, "damping_max": 2.0, "scale_min": 0.6, "scale_max": 1.1,
			"scale_curve": FxKit.curve([[0.0, 0.5], [1.0, 1.3]]),
			"color_ramp": FxKit.ramp([[0.0, Color(c.r, c.g, c.b, 0.0)], [0.2, Color(c.r, c.g, c.b, 0.22)], [1.0, Color(c.r, c.g, c.b, 0.0)]]),
			"angle_min": 0.0, "angle_max": 360.0, "emission_shape": ParticleProcessMaterial.EMISSION_SHAPE_SPHERE, "emission_sphere_radius": 0.1,
			"lifetime_randomness": 0.3}, 0.9)
	if W.has("shards"):
		var c: Color = W["shards"]
		fx.kind("world_shards", 6, 10, 0.6, fx.quad(Vector2(0.07, 0.07), "fx_add", "soft", {"intensity": 3.0}), ZB, {
			"direction": Vector3(0, 1, 0), "spread": 70.0, "initial_velocity_min": 1.6, "initial_velocity_max": 4.2,
			"gravity": Vector3(0, -7.0, 0), "damping_min": 0.4, "damping_max": 1.0, "scale_min": 0.6, "scale_max": 1.4,
			"color_ramp": FxKit.ramp([[0.0, Color(1, 1, 1, 0.9)], [0.3, Color(c.r, c.g, c.b, 0.8)], [1.0, Color(c.r * 0.4, c.g * 0.4, c.b * 0.6, 0.0)]]),
			"emission_shape": ParticleProcessMaterial.EMISSION_SHAPE_SPHERE, "emission_sphere_radius": 0.3, "lifetime_randomness": 0.4}, 0.95)

## How strongly an event of the game strikes the ground (0: not at all).
static func strength(e: Dictionary) -> float:
	var t: String = e["t"]
	if t == "heavy_hit":
		return 0.6 if e.get("finisher", false) else 0.0
	if not IMPACTS.has(t) or not e.has("x"):
		return 0.0
	var k: float = IMPACTS[t]
	if e.has("r"):
		k *= clampf(float(e["r"]) / 70.0, 0.6, 1.4)
	return k

func handle(e: Dictionary) -> void:
	var k := strength(e)
	if k <= 0.0:
		return
	push(e["x"], e["y"], k)
	if e["t"] in ["elite_land", "boss_land"]:
		_print(e["x"], e["y"], 0.0, 1.0, 2.4 * k, 1.0)

## A push from a point of the game (units). A weaker one right after a stronger is left out.
func push(x: float, y: float, k: float) -> void:
	if _push_t < PUSH_GAP and k <= _push_k:
		return
	_push_t = 0.0
	_push_k = k
	var best := 0
	var worst := -1.0
	for i in pushes.size():
		var P: Array = pushes[i]
		var spent: float = float(P[2]) / maxf(0.01, float(P[3])) if float(P[3]) > 0.0 else 1e9
		if spent > worst:
			worst = spent
			best = i
	var p := U.to3(x, y)
	pushes[best] = [p.x, p.z, 0.0, k]
	if fx == null or not fx.enabled:
		return
	var at := U.to3(x, y, sim.map.floor_h(x, y)) + Vector3(0.0, 0.15, 0.0)
	if W.has("dust") and sim.map.is_dry(x, y):
		fx.burst("world_dust", at, clampf(k, 0.3, 1.0))
	if W.has("shards") and k >= 0.6:
		fx.burst("world_shards", at, clampf(k * 0.8, 0.3, 1.0))

## A push from a point of the picture (metres on the ground: x, z), as a stroke of the storm gives it.
func push_m(x: float, z: float, k: float) -> void:
	push(U.WORLD_HALF + x * U.UNITS_PER_M, U.WORLD_HALF + z * U.UNITS_PER_M, k)

## How much brighter a light of the stage shines because she is near it (1: as always).
func near(l: OmniLight3D, hero3: Vector3) -> float:
	var N: Dictionary = W.get("near", {})
	if N.is_empty() or not N.has(l.get_meta("kind")):
		return 1.0
	var R: Array = N[l.get_meta("kind")]
	var d := Vector2(l.position.x - hero3.x, l.position.z - hero3.z).length()
	return 1.0 + float(R[1]) * (1.0 - smoothstep(float(R[0]) * 0.3, float(R[0]), d))

func _print(x: float, y: float, turn: float, kind: float, size: float, k: float) -> void:
	if prints == null or not sim.map.is_dry(x, y):
		return
	for v in panes:
		if x >= float(v[0]) and x <= float(v[2]) and y >= float(v[1]) and y <= float(v[3]):
			return
	var mm := prints.multimesh
	var sc := Vector3(FOOT.x * size, 1.0, FOOT.y * size) if kind < 0.5 else Vector3(size, 1.0, size)
	var at := U.to3(x, y, sim.map.floor_h(x, y)) + Vector3(0.0, 0.03, 0.0)
	mm.set_instance_transform(print_next, Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(sc), at))
	mm.set_instance_custom_data(print_next, Color(time, kind, k, float(W["prints"][2]) * (1.6 if kind > 0.5 else 1.0)))
	print_next = (print_next + 1) % PRINTS
	print_count = mini(PRINTS, print_count + 1)
	mm.visible_instance_count = print_count

## dt 0 while the game stands.
func update(dt: float) -> void:
	time += dt
	_push_t += dt
	for P in pushes:
		P[2] = float(P[2]) + dt
		if float(P[2]) > PUSH_LIFE * 1.2:
			P[3] = 0.0
	for S in steps:
		S[2] = float(S[2]) + dt
		if float(S[2]) > 1.2:
			S[3] = 0.0
	var hero := sim.hero
	var here := Vector2(hero.x, hero.y)
	if here.distance_to(_last) > 2.0:
		_way = (here - _last).normalized()
		_last = here
	if hero.travel - _step_at > STEP and hero.jump_height <= 0.0 and dt > 0.0:
		_step_at = hero.travel
		_left = not _left
		var side := Vector2(-_way.y, _way.x) * (FOOT_OFF if _left else -FOOT_OFF)
		var fx_x := hero.x + side.x
		var fx_y := hero.y + side.y
		# the picture of a print points along -z of its plane; the game's y runs down the picture like z
		_print(fx_x, fx_y, atan2(-_way.x, -_way.y), 0.0, 1.0, 1.0)
		if W.has("steps"):
			var p := U.to3(fx_x, fx_y)
			steps[step_next] = [p.x, p.z, 0.0, float(W["steps"])]
			step_next = (step_next + 1) % 2
		if W.has("dust") and fx != null and fx.enabled and _left and sim.map.is_dry(fx_x, fx_y):
			fx.burst("world_step_dust", U.to3(fx_x, fx_y, sim.map.floor_h(fx_x, fx_y)) + Vector3(0.0, 0.08, 0.0), 1.0)
	if prints != null:
		(prints.multimesh.mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("now", time)
	_send()

func _send() -> void:
	for i in 4:
		var P: Array = pushes[i]
		RenderingServer.global_shader_parameter_set("world_push%d" % i, Vector4(P[0], P[1], P[2], P[3]))
	for i in 2:
		var S: Array = steps[i]
		RenderingServer.global_shader_parameter_set("world_step%d" % i, Vector4(S[0], S[1], S[2], S[3]))

func _exit_tree() -> void:
	for i in 4:
		RenderingServer.global_shader_parameter_set("world_push%d" % i, Vector4())
	for i in 2:
		RenderingServer.global_shader_parameter_set("world_step%d" % i, Vector4())
