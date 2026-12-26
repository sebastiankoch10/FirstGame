class_name Passage
extends CanvasLayer
## The way into the boss place and on to the next stage as a picture (user 26.12.2026, after the example he named, Final
## Fantasy X: the picture breaks, everything is drawn into the middle and winds up into a portal). It only shows what
## Course says: its phase and its seconds. leave: the last picture of the game breaks where she stands, its pieces hang
## for a moment, then they are wound into the eye of a whirl. arrive: the eye opens, behind it lies the boss place. away:
## the whole picture turns into the portal she went through, in its colour. land: the same backwards, the new map comes together.
## The pieces are real glass: a mesh with thickness, turned in space by shaders/passage_shard.gdshader, in a picture of its
## own (SubViewport) over the game.
## It breaks into fine splinters that go in arms (user 26.12.2026, chosen of three films).

const FOV := 38.0
const VIOLET: Array[Color] = [Color(0.035, 0.015, 0.08), Color(0.45, 0.24, 0.95), Color(0.93, 0.88, 1.0),
	Color(0.72, 0.62, 1.0)]       # deep, glow, hottest, the gleam of the glass: the way into the boss place
const OPEN_T := 0.62              # of arrive: the eye opens this long
const LAND_T := 0.78              # of land: the picture is whole again
const COVER_AT := 0.16            # of leave: from here the game behind is not to be seen
const SHOWN := 0.45               # of away: she is in the portal, the picture goes after her

var on := false
var view := SubViewport.new()     # the glass and the whirl
var cam := Camera3D.new()
var shell := TextureRect.new()    # the picture over the game
var world_shot: SubViewport       # the new map before anybody sees it
var shot_cam := Camera3D.new()
var _shot_age := -1
var _glass := MeshInstance3D.new()
var _glass_mat := ShaderMaterial.new()
var _deep_mat := ShaderMaterial.new()
var _out := ShaderMaterial.new()
var portal: PortalView            # the way of the picture in away, and its colours; main sets it
var _aspect := 0.0
var _picture: Texture2D
var _last := ""
var _hit := Vector2.ZERO
var _turn := 0.0
var _pull := 0.0
var _prev := 0.0
var _hint := Label.new()          # how to hurry it, once she has seen it

func setup() -> void:
	layer = 8
	visible = false
	var noise: Texture2D = load("res://assets/fx/noise.png")
	view.own_world_3d = true
	view.transparent_bg = false
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	view.handle_input_locally = false
	add_child(view)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	cam.environment = env
	cam.fov = FOV
	cam.near = 0.05
	cam.far = 30.0
	cam.position = Vector3(0, 0, 1.0 / tan(deg_to_rad(FOV * 0.5)))
	cam.current = true
	view.add_child(cam)
	_deep_mat.shader = preload("res://shaders/passage_deep.gdshader")
	_deep_mat.set_shader_parameter("noise_tex", noise)
	_deep_mat.render_priority = -10
	var back := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	q.material = _deep_mat
	back.mesh = q
	back.custom_aabb = AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100))
	view.add_child(back)
	_glass_mat.shader = preload("res://shaders/passage_shard.gdshader")
	_glass.material_override = _glass_mat
	_glass.custom_aabb = AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100))
	view.add_child(_glass)
	_out.shader = preload("res://shaders/passage_out.gdshader")
	_out.set_shader_parameter("noise_tex", noise)
	shell.texture = view.get_texture()
	shell.material = _out
	shell.set_anchors_preset(Control.PRESET_FULL_RECT)
	shell.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shell.stretch_mode = TextureRect.STRETCH_SCALE
	shell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shell)
	_hint.text = "Rolle: ueberspringen"
	_hint.add_theme_font_override("font", Ui.sans())
	_hint.add_theme_font_size_override("font_size", 22)
	_hint.add_theme_color_override("font_color", Color(0.86, 0.82, 0.96, 0.8))
	_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	_hint.add_theme_constant_override("outline_size", 6)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 36)
	_hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(_hint)

## The mesh fits the shape of the window; built once, before the first jump.
func ready_for(size: Vector2) -> void:
	var a := size.x / maxf(1.0, size.y)
	if absf(a - _aspect) < 0.002 and _glass.mesh != null:
		return
	_aspect = a
	_glass.mesh = PassageGlass.splinters(a)
	_deep_mat.set_shader_parameter("aspect", a)
	_out.set_shader_parameter("aspect", a)

## Every frame. rig: the camera of the game; the sizes are those of the window.
func update(sim: Sim, rig: CameraRig, dt: float) -> void:
	var C := sim.course
	var ph := C.phase if C.passing() else ""
	if ph == "" and not on:
		return
	var root := get_viewport()
	var size := Vector2((root as Window).size if root is Window else root.get_visible_rect().size)
	if ph != _last:
		_enter(ph, sim, rig, size)
		_last = ph
	if ph == "":
		_close()
		return
	_hint.visible = C.may_skip and not C.hurry
	var t := C.t
	var step := maxf(0.0, t - _prev)
	_prev = t
	match ph:
		"leave":
			_leave(t, step)
		"arrive":
			_arrive(t, step)
		"away":
			_away(t, step, C.slot == 5, C.boss_key, rig)
		"land":
			_land(t, step, rig, dt)
	_deep_mat.set_shader_parameter("turns", _turn)
	_deep_mat.set_shader_parameter("pull", _pull)

func _enter(ph: String, sim: Sim, rig: CameraRig, size: Vector2) -> void:
	_prev = 0.0
	match ph:
		"leave":
			ready_for(size)
			_take(rig, Vector2(sim.hero.x, sim.hero.y), sim)
			_dye("entry")
			_start(size)
			_glass_mat.set_shader_parameter("flash", 1.0)
		"away":
			ready_for(size)
			_last = ph
		"land":
			_hit = Vector2.ZERO
			_start(size)
			_glass_mat.set_shader_parameter("flash", 0.12)
			_shoot(rig, size)

func _start(size: Vector2) -> void:
	on = true
	view.size = Vector2i(size)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_glass_mat.set_shader_parameter("hit", _hit)
	_glass_mat.set_shader_parameter("mid", Vector2.ZERO)
	_deep_mat.set_shader_parameter("clear", 0.0)
	_deep_mat.set_shader_parameter("mid", Vector2.ZERO)
	_deep_mat.set_shader_parameter("from", Vector2.ZERO)
	_out.set_shader_parameter("open", 0.0)
	_out.set_shader_parameter("veil", 1.0)
	_glass.visible = true
	visible = true

## The whirl in the colours of the portal of this boss (entry: her way in).
func _dye(key: String) -> void:
	var c := PortalView.tones(key) if key != "entry" else VIOLET
	_deep_mat.set_shader_parameter("deep", c[0])
	_deep_mat.set_shader_parameter("glow", c[1])
	_deep_mat.set_shader_parameter("hot", c[2])
	_glass_mat.set_shader_parameter("tint", c[3])

func _show(tex: Texture2D) -> void:
	_glass_mat.set_shader_parameter("picture", tex)
	_deep_mat.set_shader_parameter("picture", tex)

func _close() -> void:
	on = false
	visible = false
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if world_shot != null:
		world_shot.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_shot_age = -1

## The last picture of the game, with everything that stood on it.
func _take(rig: CameraRig, at: Vector2, sim: Sim) -> void:
	_picture = ImageTexture.create_from_image(get_viewport().get_texture().get_image())
	_show(_picture)
	_hit = _on_plane(rig, at, sim)

## A point of the ground on the plane of the picture (two high, its middle 0).
func _on_plane(rig: CameraRig, p: Vector2, sim: Sim, high: float = 26.0) -> Vector2:
	var g := U.fig3(p.x, p.y, high) + Vector3(0, sim.map.floor_h(p.x, p.y) / U.UNITS_PER_M, 0)
	var s := get_viewport().get_visible_rect().size
	var q := rig.cam.unproject_position(g) / s
	return Vector2((q.x * 2.0 - 1.0) * _aspect, 1.0 - q.y * 2.0)

func _leave(t: float, step: float) -> void:
	_glass_mat.set_shader_parameter("t", t)
	var k := smoothstep(0.3, 1.7, t)
	_turn += step * lerpf(0.10, 0.75, k)
	_pull += step * lerpf(0.05, 0.5, k)
	_deep_mat.set_shader_parameter("lit", smoothstep(0.1, 1.2, t))
	_deep_mat.set_shader_parameter("wound", 0.15 + 1.6 * smoothstep(0.1, 2.1, t))
	_deep_mat.set_shader_parameter("keep", 0.85 * smoothstep(0.1, 0.7, t) * (1.0 - 0.5 * smoothstep(1.3, 2.1, t)))
	_deep_mat.set_shader_parameter("eye", 0.02 + 0.13 * smoothstep(0.7, 1.7, t) + 0.02 * sin(t * 21.0) * smoothstep(1.2, 1.7, t))

func _arrive(t: float, step: float) -> void:
	_glass.visible = false
	var k := clampf(t / OPEN_T, 0.0, 1.0)
	_turn += step * 0.7
	_pull += step * lerpf(0.6, 1.6, k)
	_deep_mat.set_shader_parameter("eye", 0.15 + 0.5 * k)
	_deep_mat.set_shader_parameter("wound", 1.75 + 1.2 * k)
	_deep_mat.set_shader_parameter("keep", 0.42 * (1.0 - k))
	var far := sqrt(_aspect * _aspect + 1.0) * 1.15
	_out.set_shader_parameter("open", maxf(0.001, far * k * k * (1.5 - 0.5 * k)))
	_out.set_shader_parameter("t", t)
	if t >= OPEN_T:
		_close()

## Her last step: the whole picture turns and goes after her into the portal; what is left of it is the whirl. No piece
## and no edge: far out it is mirrored, so it never ends.
func _away(t: float, step: float, last: bool, key: String, rig: CameraRig) -> void:
	if t < SHOWN:
		return
	if not on:
		_picture = ImageTexture.create_from_image(get_viewport().get_texture().get_image())
		_show(_picture)
		var q := rig.cam.unproject_position(portal.eye()) / get_viewport().get_visible_rect().size
		_hit = Vector2((q.x * 2.0 - 1.0) * _aspect, 1.0 - q.y * 2.0)
		_dye(key)
		_start(Vector2(view.size) if view.size.x > 8 else get_viewport().get_visible_rect().size)
		_glass.visible = false
		_deep_mat.set_shader_parameter("from", _hit)
	var s := t - SHOWN
	var w := smoothstep(0.0, 1.25, s)
	_turn += step * 0.65
	_pull += step * 0.5
	_deep_mat.set_shader_parameter("lit", smoothstep(0.0, 0.5, s))
	_deep_mat.set_shader_parameter("clear", 1.0 - smoothstep(0.05, 0.65, s))
	_deep_mat.set_shader_parameter("mid", _hit * (1.0 - smoothstep(0.1, 1.0, s)))
	_deep_mat.set_shader_parameter("wound", 1.7 * w * w)
	_deep_mat.set_shader_parameter("keep", 0.8 * (1.0 - 0.45 * smoothstep(0.6, 1.2, s)))
	_deep_mat.set_shader_parameter("eye", 0.03 + 0.10 * smoothstep(0.2, 1.0, s) * (1.0 - (smoothstep(1.0, 1.25, s) if last else 0.0)))

## The new map: photographed behind the whirl, it comes together out of the eye.
func _land(t: float, step: float, rig: CameraRig, _dt: float) -> void:
	var k := clampf(t / LAND_T, 0.0, 1.0)
	_turn -= step * lerpf(0.8, 0.1, k)
	_pull -= step * lerpf(0.6, 0.05, k)
	if world_shot != null:
		shot_cam.global_transform = rig.cam.global_transform
		shot_cam.fov = rig.cam.fov
	_glass_mat.set_shader_parameter("t", 1.62 * (1.0 - k) * (1.0 - 0.35 * k))
	_deep_mat.set_shader_parameter("eye", 0.15 * (1.0 - k) + 0.01)
	_deep_mat.set_shader_parameter("lit", 1.0 - 0.7 * k)
	_deep_mat.set_shader_parameter("wound", 1.6 * (1.0 - k) + 0.1)
	_deep_mat.set_shader_parameter("keep", smoothstep(0.12, 0.4, k) * 0.7)
	if t >= LAND_T:
		_close()

func _shoot(rig: CameraRig, size: Vector2) -> void:
	if world_shot == null:
		world_shot = SubViewport.new()
		world_shot.handle_input_locally = false
		add_child(world_shot)
		world_shot.add_child(shot_cam)
	var root := get_viewport()
	world_shot.world_3d = root.find_world_3d()
	world_shot.msaa_3d = root.msaa_3d
	world_shot.scaling_3d_scale = root.scaling_3d_scale
	world_shot.scaling_3d_mode = root.scaling_3d_mode
	world_shot.size = Vector2i(size)
	shot_cam.near = rig.cam.near
	shot_cam.far = rig.cam.far
	shot_cam.fov = rig.cam.fov
	shot_cam.cull_mask = rig.cam.cull_mask
	shot_cam.environment = rig.cam.environment
	shot_cam.current = true
	shot_cam.global_transform = rig.cam.global_transform
	world_shot.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_show(world_shot.get_texture())
	_hit = Vector2.ZERO
	_glass_mat.set_shader_parameter("hit", _hit)
