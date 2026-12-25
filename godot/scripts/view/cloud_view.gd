class_name CloudView
extends Node3D
## The sea of clouds the castle stands over (Weltregel W2, 25.12.2026), for the eye only: four sheets under the lowest
## courts, reaching far past the map. All motion is in cloud_sea.gdshader.

const WORLDS := ["nebelgrat"]
const PAST := 70.0                # metres the sheets reach past the map
const SHEETS := [[-13.5, 1.0, Vector2(0.006, 0.002), 0.011], [-10.6, 0.0, Vector2(0.010, 0.003), 0.016],
	[-8.4, 0.0, Vector2(0.015, 0.006), 0.021], [-6.2, 0.0, Vector2(0.021, 0.007), 0.027]]   # height, closed, drift, grain

func setup(s: Sim) -> void:
	for c in get_children():
		c.queue_free()
	if not s.map.world in WORLDS or not s.map.data.has("gen"):
		return
	var size := MapGen.SIZE / U.UNITS_PER_M + 2.0 * PAST
	var i := 0
	for e in SHEETS:
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shaders/cloud_sea.gdshader")
		mat.set_shader_parameter("noise_tex", preload("res://assets/fx/noise.png"))
		mat.set_shader_parameter("closed", e[1])
		mat.set_shader_parameter("drift", e[2])
		mat.set_shader_parameter("grain", e[3])
		mat.render_priority = -12 + i
		var plane := PlaneMesh.new()
		plane.size = Vector2(size, size)
		plane.material = mat
		var m := MeshInstance3D.new()
		m.mesh = plane
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.position = U.to3(MapGen.SIZE * 0.5, MapGen.SIZE * 0.5) + Vector3(0.0, e[0], 0.0)
		add_child(m)
		i += 1
