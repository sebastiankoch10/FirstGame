class_name FxTrail
extends Node3D
## The ribbons behind blades, shots and whatever flies (25.12.2026, Trail3D of Godot 4.8): broad and soft, frayed at
## the end, in the colour of the element. Ask for one in every picture (`follow`); as soon as nobody asks it stays in
## the air where it is, fades and goes back to the pool.

const CAP := 40                     # more fly without one
const SHADER := preload("res://shaders/fx_trail.gdshader")

var mat := ShaderMaterial.new()
var idle: Array = []                # Trail3D
var used := {}                      # key -> {node, asked, left}
var time := 0.0

func setup(noise: Texture2D, behind: bool) -> void:
	mat.shader = SHADER
	mat.set_shader_parameter("noise_tex", noise)
	mat.set_shader_parameter("behind_hero", behind)
	mat.render_priority = -1

func _new() -> Trail3D:
	var n := Trail3D.new()
	n.material_mode = LineBase3D.MATERIAL_MODE_CUSTOM
	n.material = mat
	n.tiling_mode = LineBase3D.TILING_MODE_STRETCH
	n.min_section_length = 0.12
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("air", true)
	add_child(n)
	return n

## The thing `key` is at p. wide: metres; life: seconds the ribbon stands behind it; light: 0 a veil .. 1 only light.
func follow(key: String, p: Vector3, wide: float, life: float, col: Color, heart: Color, light: float = 0.6, strength: float = 0.7) -> void:
	if not used.has(key):
		if used.size() >= int(CAP * Settings.particles()):
			return
		var fresh: Trail3D = idle.pop_back() if not idle.is_empty() else _new()
		fresh.position = p
		fresh.lifetime = life
		fresh.width = wide
		fresh.clear()
		fresh.visible = true
		fresh.set_instance_shader_parameter("own", randf())
		used[key] = {"node": fresh, "left": life}
	var row: Dictionary = used[key]
	var n: Trail3D = row["node"]
	n.position = p
	n.emitting = true                       # it may have paused for a picture
	n.set_instance_shader_parameter("tint", Color(col.r, col.g, col.b, strength))
	n.set_instance_shader_parameter("heart", Color(heart.r, heart.g, heart.b, light))
	row["asked"] = true
	row["life"] = life

func update(dt: float) -> void:
	time += dt
	for key in used.keys():
		var row: Dictionary = used[key]
		var n: Trail3D = row["node"]
		if row["asked"]:
			row["asked"] = false
			row["left"] = row["life"]
			continue
		n.emitting = false
		row["left"] -= dt
		if float(row["left"]) <= 0.0:
			n.visible = false
			n.clear()
			idle.append(n)
			used.erase(key)

func clear() -> void:
	for key in used:
		(used[key]["node"] as Trail3D).visible = false
		(used[key]["node"] as Trail3D).clear()
		idle.append(used[key]["node"])
	used.clear()
