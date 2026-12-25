class_name RainView
extends Node3D
## The shower of the temple (Weltregel W4, 25.12.2026), for the eye only: thin streaks that fall round her and small rings
## where drops meet the ground, both as strong as the weather of the run (world_age.z, WorldChange). Never bright, so
## that no streak is taken for a shot and no ring for a warning. One draw each; all motion is in rain.gdshader.

const WORLDS := ["tempel"]
const STREAKS := 420
const RINGS := 260

var sim: Sim
var mats: Array[ShaderMaterial] = []
var batches: Array[MultiMeshInstance3D] = []
var time := 0.0

func setup(s: Sim) -> void:
	sim = s
	for b in batches:
		b.queue_free()
	batches = []
	mats = []
	if not sim.map.world in WORLDS:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 2512
	for ring in [false, true]:
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shaders/rain.gdshader")
		mat.set_shader_parameter("ring", 1.0 if ring else 0.0)
		mat.render_priority = 1
		var mesh: PrimitiveMesh
		if ring:
			var p := PlaneMesh.new()
			p.size = Vector2(0.24, 0.24)
			mesh = p
		else:
			var q := QuadMesh.new()
			q.size = Vector2(0.018, 0.85)
			mesh = q
		mesh.material = mat
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = RINGS if ring else STREAKS
		for i in mm.instance_count:
			mm.set_instance_transform(i, Transform3D())
			mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
		var b := MultiMeshInstance3D.new()
		b.multimesh = mm
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.custom_aabb = AABB(Vector3(-400, -40, -400), Vector3(800, 80, 800))
		b.visible = false
		add_child(b)
		batches.append(b)
		mats.append(mat)

## blow: how hard the weather of the run blows (WorldChange).
func update(dt: float, blow: float) -> void:
	time += dt
	for i in batches.size():
		batches[i].visible = blow > 0.02
		if blow > 0.02:
			var at := U.to3(sim.hero.x, sim.hero.y)
			mats[i].set_shader_parameter("mid", Vector3(at.x, sim.map.floor_h(sim.hero.x, sim.hero.y) / U.UNITS_PER_M, at.z))
			mats[i].set_shader_parameter("t", time)
			mats[i].set_shader_parameter("k", blow)
