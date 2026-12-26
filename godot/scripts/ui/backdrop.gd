class_name Backdrop
extends ColorRect
## The blurred game behind a window (shaders/ui_backdrop.gdshader). Add it as a child: it draws behind its parent.

func _init(bright: float = 0.4) -> void:
	show_behind_parent = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/ui_backdrop.gdshader")
	m.set_shader_parameter("bright", bright)
	material = m

## 0 sharp .. 1 out of focus.
func set_amount(a: float) -> void:
	(material as ShaderMaterial).set_shader_parameter("amount", a)
