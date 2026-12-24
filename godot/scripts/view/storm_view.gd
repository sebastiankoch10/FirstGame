class_name StormView
extends Node3D
## The thunderstorm over the desert of glass (24.12.2026), for the eye only: it never hurts and has its own random
## numbers, so the draw of the game stays as it is.
## - Sheet lightning runs through the clouds every few seconds; the black glass and everything that stands shows it
##   (shader global storm, storm_sky.gdshaderinc), the sky light and the moon rise with it.
## - Now and then a stroke hits a high piece of glass or an old lightning rod in the picture: first the piece lights up
##   for half a second, then the stroke stands in it, and it crackles for a while. It hits only pieces, never the
##   ground, and nothing near her, so it is never mistaken for an attack.
## - The light under the glass where she walks (glass_at), so that her dark figure stands out from the black ground.
## - What swims under the glass of the crater (the slot of the Glutwal, glass_ground.gdshader swim): a dark body with a
##   glowing rim that wanders deep under the boss place until something fights there. No figure, only light and shade.
## "Lichtblitze: Reduziert" (Settings.flash_k) makes every flash weaker, not rarer.

const GAP := [4.5, 10.0]          # seconds between two flashes in the clouds
const STRIKE_SHARE := 0.45        # of them a stroke that hits something in the picture
const WARM := 0.55                # seconds a piece lights up before the stroke
const AFTER := 1.6                # and crackles after it
const STROKE := Color(0.80, 0.74, 1.0)
const TOP := 17.0                 # metres: the stroke comes from above the picture
signal struck                     # a stroke hits a piece: its thunder (main.gd)
const NEAR := 3.2                 # metres round her where nothing is hit
const FAR := 15.0
## pieces a stroke can hit -> height of their tip in metres
const TARGETS := {"blitzbaum_a_krone": 3.4, "blitzbaum_b_krone": 3.0, "blitzbaum_c_krone": 4.4, "grosser_blitzbaum_krone": 5.4,
	"blitzfaenger": 6.0, "stachel_1": 5.4, "stachel_2": 4.2, "turm_geschmolzen": 5.8}
const SWIM_DEEP := 5.2            # metres under the glass while it wanders
const SWIM_K := 0.62              # its strength there

var sim: Sim
var env: Environment
var moon: DirectionalLight3D
var ambient0 := 1.0               # the light of the world without a flash
var moon0 := 1.0
var rng := RandomNumberGenerator.new()
var time := 0.0
var next_t := 2.0
var pulses: Array = []            # of the running flash: [start, strength]
var spot := Vector2()             # where in the clouds it stands (storm_sky)
var targets: Array = []           # [tip (Vector3)]
var strikes: Array = []           # {tip, t, seed}
var strips: Array = []            # meshes of the strokes
var hot := OmniLight3D.new()      # the light of the stroke
var ground: ShaderMaterial        # of the glass, for what swims under it
var swim_k := 0.0
var level := 0.0                  # the flash now (tests, picture)

func setup(s: Sim, e: Environment, m: DirectionalLight3D) -> void:
	sim = s
	env = e
	moon = m
	ambient0 = env.ambient_light_energy
	moon0 = moon.light_energy
	rng.seed = 24122026
	var strip := _strip()
	for i in 7:
		var n := MeshInstance3D.new()
		n.mesh = strip
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visible = false
		add_child(n)
		strips.append(n)
	hot.light_color = STROKE
	hot.omni_range = 13.0
	hot.omni_attenuation = 1.1
	hot.light_specular = 1.0
	hot.shadow_enabled = false
	hot.visible = false
	add_child(hot)

## The map stands (anew): what a stroke can hit, and the glass.
func stage(ground_node: MeshInstance3D) -> void:
	targets.clear()
	strikes.clear()
	for p in sim.map.data.get("parts", []):
		if TARGETS.has(p["p"]):
			var at := StageBuilder.from_m(p["pos"])
			var k: float = float((p.get("scale", [1, 1, 1]) as Array)[2])
			targets.append(Vector3(at.x, at.y + float(TARGETS[p["p"]]) * k, at.z))
	ground = ground_node.mesh.surface_get_material(0) as ShaderMaterial if ground_node != null else null

static func _strip() -> ArrayMesh:
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	const SEG := 16
	for i in SEG + 1:
		var u := float(i) / SEG
		verts.append(Vector3(u, 0, 0))
		uvs.append(Vector2(u, 0))
		verts.append(Vector3(u, 0, 1))
		uvs.append(Vector2(u, 1))
	for i in SEG:
		var b := i * 2
		idx.append_array([b, b + 1, b + 2, b + 2, b + 1, b + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/fx_bolt.gdshader")
	mat.set_shader_parameter("pull", 0.0)            # it stands in the world: what is before it hides it
	m.surface_set_material(0, mat)
	m.custom_aabb = AABB(Vector3(-40, -40, -40), Vector3(80, 80, 80))
	return m

func _show(i: int, a: Vector3, b: Vector3, width: float, jag: float, strength: float, hot_k: float, rate: float) -> void:
	var n: MeshInstance3D = strips[i]
	n.position = (a + b) * 0.5
	n.set_instance_shader_parameter("from_p", a)
	n.set_instance_shader_parameter("to_p", b)
	n.set_instance_shader_parameter("shape", Vector4(width, jag, float(i) * 1.37, rate))
	n.set_instance_shader_parameter("tint", Color(STROKE.r * 1.6, STROKE.g * 1.6, STROKE.b * 1.9, strength))
	n.set_instance_shader_parameter("hot", hot_k)
	n.visible = strength > 0.01

## A flash in the clouds: one or two quick pulses and a slow one, somewhere over the picture.
func flash(strength: float = 1.0) -> void:
	spot = Vector2(rng.randf_range(-1.3, 1.3), rng.randf_range(-1.6, 0.4))
	pulses = [[time, 0.55 * strength], [time + rng.randf_range(0.10, 0.16), strength]]
	if rng.randf() < 0.5:
		pulses.append([time + rng.randf_range(0.42, 0.6), 0.45 * strength])

## A stroke into one of the high pieces in the picture; false if none stands well.
func strike() -> bool:
	var hero := U.to3(sim.hero.x, sim.hero.y)
	var good: Array = []
	for t in targets:
		var d := Vector2(t.x - hero.x, t.z - hero.z)
		if d.length() > NEAR and absf(d.x) < FAR and d.y > -10.0 and d.y < 4.5:      # in the picture, best beyond her
			good.append(t)
	if good.is_empty():
		return false
	strikes.append({"tip": good[rng.randi() % good.size()], "t": -WARM, "seed": rng.randf()})
	return true

func update(dt: float) -> void:
	if dt <= 0.0:
		return
	time += dt
	next_t -= dt
	if next_t <= 0.0:
		next_t = rng.randf_range(GAP[0], GAP[1])
		if not (rng.randf() < STRIKE_SHARE and strike()):
			flash(rng.randf_range(0.5, 0.95))
	var k := Settings.flash_k()
	level = 0.0
	for p in pulses:
		var a: float = time - float(p[0])
		if a >= 0.0:
			level = maxf(level, float(p[1]) * minf(1.0, a / 0.03) * exp(-maxf(0.0, a - 0.03) * 5.5))
	level *= k
	_strikes(dt, k)
	RenderingServer.global_shader_parameter_set("storm", Vector4(level, spot.x, spot.y, time))
	env.ambient_light_energy = ambient0 * (1.0 + 0.9 * level)
	moon.light_energy = moon0 * (1.0 + 0.8 * level)
	var foot := U.to3(sim.hero.x, sim.hero.y)
	RenderingServer.global_shader_parameter_set("glass_at", Vector4(foot.x, foot.z, 3.4, 1.0))
	_swimmer(dt)

func _strikes(dt: float, k: float) -> void:
	for n in strips:
		n.visible = false
	hot.visible = false
	var keep: Array = []
	for S in strikes:
		var before: float = S["t"]
		S["t"] = before + dt
		var t: float = S["t"]
		var tip: Vector3 = S["tip"]
		var foot := Vector3(tip.x, 0.1, tip.z)
		hot.visible = true
		if before < 0.0 and t >= 0.0:
			flash(1.0)
			struck.emit()
		if t < 0.0:                                 # the piece draws the stroke: sparks climb to its tip
			var w := 1.0 + t / WARM
			hot.position = tip
			hot.light_energy = 3.0 * w * w
			for i in 2:
				var off := Vector3(sin(float(i) * 2.7 + float(S["seed"]) * 9.0), 0.0, cos(float(i) * 4.1 + float(S["seed"]) * 5.0))
				_show(i, foot.lerp(tip, w * 0.6) + off * 0.35, tip + Vector3(0.0, 0.25, 0.0), 0.05, 0.28, w * 0.6, 0.6, 24.0)
		else:
			var f := exp(-t * 7.0)
			var top := tip + Vector3((float(S["seed"]) - 0.5) * 5.0, TOP, -3.0)
			var mid := tip.lerp(top, 0.45) + Vector3((fmod(float(S["seed"]) * 7.0, 1.0) - 0.5) * 2.4, 0.0, 0.0)
			hot.position = tip + Vector3(0.0, 0.6, 0.0)
			hot.light_energy = (16.0 * f + 2.4 * maxf(0.0, 1.0 - t / AFTER)) * (0.4 + 0.6 * k)
			if t < 0.32:
				var on := (1.0 - t / 0.32) * (0.45 + 0.55 * k)
				_show(0, mid, tip, 0.34, 0.7, on, 1.0, 20.0)
				_show(1, top, mid, 0.34, 0.9, on, 1.0, 20.0)
				_show(2, mid, mid + Vector3(2.6 * signf(float(S["seed"]) - 0.5), -2.2, 0.0), 0.14, 0.7, on * 0.7, 0.8, 24.0)
			var rest := maxf(0.0, 1.0 - t / AFTER)
			for i in 3:                                # it runs off over the piece into the ground
				if fmod(t * 5.0 + float(i) * 0.37 + float(S["seed"]), 1.0) < 0.45:
					var a := TAU * (float(i) / 3.0 + float(S["seed"]) + floorf(t * 5.0) * 0.21)
					var out := foot + Vector3(cos(a), 0.0, sin(a)) * 1.3
					_show(3 + i, tip.lerp(foot, 0.25 + 0.2 * i), out, 0.05, 0.4, rest * 0.75, 0.7, 26.0)
		if t < AFTER:
			keep.append(S)
	strikes = keep

## What swims under the crater: it draws slow loops deep under the boss place, comes up a little and sinks again. While
## something fights there it stays away (the Glutwal itself sets the slot then, swim_at).
func _swimmer(dt: float) -> void:
	if ground == null:
		return
	swim_k = move_toward(swim_k, 1.0 if sim.bosses.list.is_empty() else 0.0, dt * 0.5)
	var h := sim.map.hall
	var c := U.to3(h.get_center().x, h.get_center().y)
	var rx := h.size.x / U.UNITS_PER_M * 0.5 - 6.0
	var rz := h.size.y / U.UNITS_PER_M * 0.5 - 5.0
	var a := time * 0.21
	var at := Vector2(c.x + cos(a) * rx, c.z + sin(a * 2.0) * rz)
	var way := Vector2(-sin(a) * rx, 2.0 * cos(a * 2.0) * rz).normalized()
	var rise := 0.5 + 0.5 * sin(time * 0.37)
	swim_at(at, way, lerpf(SWIM_DEEP, 2.6, rise * rise), SWIM_K * swim_k * (0.55 + 0.45 * rise))

## at, way: metres on the ground (x, z); deep: metres under the glass; k: strength of its glow, 0 nothing.
func swim_at(at: Vector2, way: Vector2, deep: float, k: float, long: float = 6.4, wide: float = 2.1) -> void:
	if ground != null:
		ground.set_shader_parameter("swim", Vector4(at.x, at.y, deep, k))
		ground.set_shader_parameter("swim_dir", Vector4(way.x, way.y, long, wide))
