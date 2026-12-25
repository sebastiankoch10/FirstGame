class_name LanternView
extends Node3D
## Paper lanterns on the water of the sunken temple (Weltregel W4 and own idea, 25.12.2026), for the eye only: with the
## dusk they come drifting along the channels, more as the night goes on; an impact near them rocks them. They keep to
## water deep enough to carry them and stay near what she sees.

const WORLDS := ["schrein"]
const MOST := 34
const FROM := 0.15                # from this glow of the world on (WorldChange)
const REACH := 1250.0             # units round her
const DEEP := -70.0               # they swim where the ground lies lower than this (units)

var sim: Sim
var lamps: MultiMeshInstance3D
var halos: MultiMeshInstance3D
var bed := PackedFloat32Array()
var swim: Array = []              # {x, y, vx, vy, phase, k}
var rng := RandomNumberGenerator.new()

func setup(s: Sim) -> void:
	sim = s
	for n in [lamps, halos]:
		if n != null:
			n.queue_free()
	lamps = null
	halos = null
	swim = []
	if not sim.map.world in WORLDS or not sim.map.data.has("gen"):
		return
	bed = (sim.map.data["map"] as Dictionary).get("relief", {}).get("bed", PackedFloat32Array())
	if bed.is_empty():
		return
	rng.seed = 2512
	var box := BoxMesh.new()
	box.size = Vector3(0.42, 0.6, 0.42)
	lamps = _batch(box, 0.0, 2)
	var plane := PlaneMesh.new()
	plane.size = Vector2(3.4, 3.4)
	halos = _batch(plane, 1.0, 1)

func _batch(mesh: PrimitiveMesh, halo: float, priority: int) -> MultiMeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/lantern_drift.gdshader")
	mat.render_priority = priority
	mat.set_shader_parameter("halo", halo)
	mat.set_shader_parameter("noise_tex", preload("res://assets/fx/noise.png"))
	mesh.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = MOST
	mm.visible_instance_count = 0
	var b := MultiMeshInstance3D.new()
	b.multimesh = mm
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.custom_aabb = AABB(Vector3(-400, -40, -400), Vector3(800, 80, 800))
	add_child(b)
	return b

func deep(x: float, y: float) -> bool:
	return MapRelief.at(bed, x, y) < DEEP

## dt 0 while the game stands. glow: how far the night of the world has come (0..1).
func update(dt: float, glow: float) -> void:
	if lamps == null:
		return
	var want := int(round(MOST * clampf((glow - FROM) / (1.0 - FROM), 0.0, 1.0)))
	for t in 6:                                    # a few tries a picture, so they come one by one
		if swim.size() >= want:
			break
		var x := sim.hero.x + rng.randf_range(-REACH, REACH)
		var y := sim.hero.y + rng.randf_range(-REACH, REACH)
		if deep(x, y):
			var a := rng.randf_range(-0.5, 0.5) + (0.0 if fposmod(y, MapGen.Z) < 300.0 or fposmod(y, MapGen.Z) > MapGen.Z - 300.0 else PI * 0.5)
			var v := rng.randf_range(9.0, 19.0)
			swim.append({"x": x, "y": y, "vx": cos(a) * v, "vy": sin(a) * v, "phase": rng.randf(), "k": 0.0})
	var i := swim.size() - 1
	while i >= 0:
		var e: Dictionary = swim[i]
		var nx: float = e["x"] + e["vx"] * dt
		var ny: float = e["y"] + e["vy"] * dt
		if deep(nx, ny):
			e["x"] = nx
			e["y"] = ny
		else:                                      # it turns at a shore
			e["vx"] = -e["vx"]
			e["vy"] = -e["vy"]
		var near := absf(e["x"] - sim.hero.x) < REACH * 1.1 and absf(e["y"] - sim.hero.y) < REACH * 1.1
		e["k"] = move_toward(e["k"], 1.0 if near and i < want else 0.0, dt * 0.5)
		if e["k"] <= 0.0 and dt > 0.0 and (not near or i >= want):
			swim.remove_at(i)
		i -= 1
	var level := sim.map.water_h / U.UNITS_PER_M
	for n in mini(swim.size(), MOST):
		var e: Dictionary = swim[n]
		var at := U.to3(e["x"], e["y"]) + Vector3(0.0, level, 0.0)
		var data := Color(e["phase"], e["k"], 0.0, 0.0)
		lamps.multimesh.set_instance_transform(n, Transform3D(Basis(Vector3.UP, float(e["phase"]) * TAU), at + Vector3(0.0, 0.3, 0.0)))
		lamps.multimesh.set_instance_custom_data(n, data)
		halos.multimesh.set_instance_transform(n, Transform3D(Basis(), at + Vector3(0.0, 0.03, 0.0)))
		halos.multimesh.set_instance_custom_data(n, data)
	lamps.multimesh.visible_instance_count = mini(swim.size(), MOST)
	halos.multimesh.visible_instance_count = mini(swim.size(), MOST)
