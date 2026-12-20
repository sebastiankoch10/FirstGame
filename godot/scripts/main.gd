extends Node3D
## Entry of the game (state: package 0, stage and pattern).
## Options after "--" on the command line: fassung=A|B|C, demo (she plays by herself), nofx (no own effects),
## seed=N, enemies=N, at=x,y (start, metres), shot=<png> shot_at=<step>, frames=<folder> frames_every=K frames_from=N frames_at=A-B,C-D
## frames_width=W, quit_at=<step>, mute, nohud.

const STAGE := "res://assets/world/schrein/stage.json"
const NAMES := {"A": "Glutkern", "B": "Druckwelle", "C": "Feuerbluete"}

var opt := {}
var sim: Sim
var world := WorldView.new()
var rig := CameraRig.new()
var fx := Fx.new()
var audio := Sfx.new()
var steps := 0
var hud: Label
var _ctrl_was := false
var _shot_done := false
var _frame_step := -1

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		opt[kv[0]] = kv[1] if kv.size() > 1 else "1"
	sim = Sim.new(STAGE, int(opt.get("seed", "1")))
	sim.horde.target_count = int(opt.get("enemies", "30"))
	if opt.has("at"):
		var at: PackedStringArray = opt["at"].split(",")
		var p := U.m_to_u(float(at[0]), float(at[1]))
		sim.hero.x = p.x
		sim.hero.y = p.y
	add_child(world)
	world.setup(sim)
	add_child(rig)
	rig.snap(U.to3(sim.hero.x, sim.hero.y, sim.map.floor_h(sim.hero.x, sim.hero.y)))
	audio.muted = opt.has("mute")
	add_child(audio)
	add_child(fx)
	fx.setup(sim, world, rig, audio)
	fx.version = opt.get("fassung", "A")
	fx.enabled = not opt.has("nofx")
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(28, 22)
	hud.add_theme_font_size_override("font_size", 22)
	hud.add_theme_color_override("font_color", Color(0.86, 0.9, 1.0, 0.85))
	hud.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	hud.add_theme_constant_override("outline_size", 6)
	hud.visible = not opt.has("nohud")
	layer.add_child(hud)
	_hud()
	RenderingServer.frame_post_draw.connect(_after_draw)

func _input_state() -> Dictionary:
	if opt.has("demo"):
		return Demo.input(sim)
	var mx := Input.get_axis("ui_left", "ui_right") + (1.0 if Input.is_physical_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_physical_key_pressed(KEY_A) else 0.0)
	var my := Input.get_axis("ui_up", "ui_down") + (1.0 if Input.is_physical_key_pressed(KEY_S) else 0.0) - (1.0 if Input.is_physical_key_pressed(KEY_W) else 0.0)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and mx == 0.0 and my == 0.0:
		var p := rig.ground_point(get_viewport().get_mouse_position(), sim.map.floor_h(sim.hero.x, sim.hero.y) / U.UNITS_PER_M)
		if U.pdist(sim.hero.x, sim.hero.y, p.x, p.y) > 6.0:
			mx = p.x - sim.hero.x
			my = p.y - sim.hero.y
	var ctrl := Input.is_physical_key_pressed(KEY_CTRL)
	var roll := ctrl and not _ctrl_was
	_ctrl_was = ctrl
	return {"mx": mx, "my": my, "dodge": roll}

func _physics_process(_dt: float) -> void:
	sim.step(_input_state())
	steps += 1
	for e in sim.take_events():
		if e["t"] == "enemy_death":
			world.add_ghost(e)
		fx.handle(e)

func _process(dt: float) -> void:
	world.update(dt, sim.heavy.pose_frame())
	var hero := sim.hero
	rig.follow(U.to3(hero.x, hero.y, sim.map.floor_h(hero.x, hero.y)), dt)
	fx.frame(dt)
	if opt.has("quit_at") and steps >= int(opt["quit_at"]):
		get_tree().quit()

## Pictures for checks: one picture (shot=) or a row of small ones (frames=<folder>, every frames_every-th step).
func _after_draw() -> void:
	if opt.has("shot") and not _shot_done and steps >= int(opt.get("shot_at", "120")):
		_shot_done = true
		get_viewport().get_texture().get_image().save_png(opt["shot"])
		if not opt.has("quit_at"):
			get_tree().quit()
	if opt.has("frames") and steps != _frame_step and _in_ranges(steps) and steps % int(opt.get("frames_every", "6")) == 0:
		_frame_step = steps
		var img := get_viewport().get_texture().get_image()
		var w := int(opt.get("frames_width", "480"))
		if w < img.get_width():
			img.resize(w, w * img.get_height() / img.get_width(), Image.INTERPOLATE_BILINEAR)
		img.save_png("%s/f%05d.png" % [opt["frames"], steps])

## frames_at=400-440,1028-1068 limits the row of pictures to these steps.
func _in_ranges(step: int) -> bool:
	if not opt.has("frames_at"):
		return step >= int(opt.get("frames_from", "0"))
	for r in opt["frames_at"].split(","):
		var ab: PackedStringArray = r.split("-")
		if step >= int(ab[0]) and step <= int(ab[1]):
			return true
	return false

func _hud() -> void:
	hud.text = "Fassung %s  %s%s\n1 2 3 Fassung   4 Gegner: %d   F Effekte an/aus   WASD oder Maus laufen   Strg Rolle   Esc Ende" % [
		fx.version, NAMES[fx.version], "" if fx.enabled else "   (eigene Effekte aus)", sim.horde.target_count]

func _unhandled_key_input(ev: InputEvent) -> void:
	if not ev.pressed or ev.echo:
		return
	match ev.physical_keycode:
		KEY_ESCAPE:
			get_tree().quit()
		KEY_1:
			fx.version = "A"
		KEY_2:
			fx.version = "B"
		KEY_3:
			fx.version = "C"
		KEY_4:
			sim.horde.target_count = 150 if sim.horde.target_count < 150 else 30
		KEY_F:
			fx.enabled = not fx.enabled
	_hud()
