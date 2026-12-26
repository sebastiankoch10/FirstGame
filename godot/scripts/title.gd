extends Node3D
## The title of the game (title_menu of the GameMaker version, K81 package 6): the first scene. Behind the menus the
## world of the game lives instead of the old title picture: the path of the Verzauberter Wald at night (the first level
## of the campaign), the Samurai at rest, the air with its motes and fireflies, the camera drifting slowly; nothing fights. The menus (TitleMenu) choose the save game,
## the class and the level, open the talents; a chosen run starts the game (main.tscn) through Saves.launch, and the
## end of that run comes back here.
## Options after "--": none for the game. Any option of the game (campaign=, class=, demo, shot= of a picture of the
## game ...) starts the game straight away, as before the title. With "title" the title stays, for its pictures:
## title_mode=splash|slots|main|class|levels|talents|new_confirm|test|credits|chronicle, title_sel=N (the marked entry), title_class=1 (the
## Arkanistin), title_walk=<step>:<place>,<step>:q (films of the world map: she sets out, "q" takes the other heroine), title_confirm (the marked slot asks "WIRKLICH?"), title_fill (three save games for pictures in a folder
## of their own, never the real ones; slot 1 keeps a run, so the main list begins with Spiel fortsetzen), title_go=<step> (the marked entry is pressed: title_mode=levels title_go=30 starts that
## level, and shot= then pictures the game), test_set=mode:run,run_minute:12 (values of the test mode, TestMenu.cfg),
## shot=<png> shot_at=<step>, quit_at=<step>, mute, background.

const PICTURES := "user://_title_pictures/"   # the save games of pictures (title_fill), removed after the picture
const DRIFT := 38.0               # units the camera wanders about its point
const ASIDE := 190.0              # the camera looks this far left of her: she stands right of the menus
const BACKDROP := 0               # the level behind the title: the forest, where a new game begins

const PAD := preload("res://scripts/ui/pad_input.gd")
var opt := {}
var sim: Sim
var world: WorldView                 # made in _build: a start with options goes on to the run without them
var rig: CameraRig
var audio := Sfx.new()
var menu := TitleMenu.new()
var steps := 0
var t := 0.0
var _shot_done := false

func _ready() -> void:
	opt = Ui.options()
	if not opt.is_empty() and not opt.has("title"):
		Saves.from_title = false
		get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")
		return
	menu.klass = maxi(0, menu.CLASSES.find(String(Saves.launch.get("class", ""))))   # the heroine she played last
	Saves.launch = {}
	if opt.has("title"):
		# pictures of the title never touch the real save games
		Saves.root = PICTURES
		_remove_pictures()
		if opt.has("title_fill"):
			_fill()
	Settings.begin(get_window(), opt)     # pictures keep the defaults (option background)
	audio.muted = opt.has("mute")
	add_child(audio)
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	menu.setup(audio)
	menu.start_run.connect(_start_run)
	menu.resume_run.connect(_resume_run)
	menu.start_test.connect(_start_test)
	layer.add_child(menu)
	var pad := PAD.new()
	pad.in_menu = func() -> bool: return true
	add_child(pad)
	if opt.has("test_set"):               # pictures of the test mode: its values
		for pr in String(opt["test_set"]).split(","):
			var kv: PackedStringArray = pr.split(":")
			if kv.size() == 2 and TestMenu.cfg.has(kv[0]):
				TestMenu.cfg[kv[0]] = int(kv[1]) if kv[1].is_valid_int() else (kv[1] == "true" if kv[1] in ["true", "false"] else kv[1])
	if opt.has("title_mode"):
		menu.show_mode(String(opt["title_mode"]), int(opt.get("title_sel", "0")), int(opt.get("title_class", "0")), opt.has("title_confirm"))
	RenderingServer.frame_post_draw.connect(_after_draw)

## The world behind the menus, built in the second picture so that the splash stands first.
func _build() -> void:
	sim = Sim.new(BACKDROP, 1)
	sim.set_class("samurai")
	sim.places.on = false
	sim.hero.facing = PI * 0.62           # she looks down and a little to the left, towards the menus
	world = WorldView.new()
	rig = CameraRig.new()
	add_child(world)
	world.setup(sim)
	add_child(rig)
	rig.snap(_focus())
	menu.built = true

## The point the camera drifts about: left of her, so she stands in the free right half of the picture.
func _focus() -> Vector3:
	var h := sim.hero
	return U.to3(h.x - ASIDE + sin(t * 0.045) * DRIFT, h.y + cos(t * 0.037) * DRIFT * 0.6, sim.map.floor_h(h.x, h.y))

func _process(dt: float) -> void:
	steps += 1
	t += dt
	if sim == null:
		if steps >= 2:
			_build()
	else:
		world.visible = menu.mode != "levels"      # the round world of the map covers it
		world.update(dt)
		rig.follow(_focus(), dt)
		world.clear_round_hero(rig.cam)
		world.atmos.frame(dt, rig)
	if menu.is_inside_tree():             # the title stays: its piece (fg_music_set "menu")
		var m := Music.at(get_tree())
		m.muted = opt.has("mute")
		m.want("menu", "title")
		m.paused = false
		m.warn = false
	for w: String in String(opt.get("title_walk", "")).split(",", false):
		if steps == int(w.get_slice(":", 0)):
			menu.film_step(w.get_slice(":", 1))
	if opt.has("title_go") and steps == int(opt["title_go"]):
		menu.press()
	if opt.has("quit_at") and steps >= int(opt["quit_at"]):
		get_tree().quit()

func _start_run(klass: String, level: int) -> void:
	Saves.launch = {"class": klass, "level": level}
	Saves.from_title = true
	audio.play("game_start", 0.7)
	get_tree().change_scene_to_file("res://scenes/main.tscn")

## A test of the test mode (TestMenu.launch): its class, level and options; the game is no real game then (main.gd).
func _start_test(launch: Dictionary) -> void:
	Saves.launch = launch
	Saves.from_title = true
	audio.play("game_start", 0.7)
	get_tree().change_scene_to_file("res://scenes/main.tscn")

## Spiel fortsetzen: the kept run in its level and class (run_resume_start); the game takes the rest (RunSave).
func _resume_run(data: Dictionary) -> void:
	Saves.launch = {"class": String(data["cls"]), "level": int(data["lvl"]), "resume": data}
	Saves.from_title = true
	audio.play("game_start", 0.7)
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _after_draw() -> void:
	if opt.has("shot") and not _shot_done and steps >= int(opt.get("shot_at", "120")):
		_shot_done = true
		get_viewport().get_texture().get_image().save_png(opt["shot"])
		_remove_pictures()
		if not opt.has("quit_at"):
			get_tree().quit()

## Three save games for pictures: a long one, a short one and an empty slot.
func _fill() -> void:
	Saves.write(Saves.ACCOUNT, {"xp": 9650.0, "runs": 17, "seconds": 26840.0, "cleared": 3, "created": "18.12.2026 19:02", "last": "21.12.2026 22:14"}, 1)
	Saves.write(Saves.ELEMENTS, {"stock": {"fire": 1840.0, "ice": 2310.0, "lightning": 640.0, "wind": 0.0, "earth": 380.0, "light": 120.0, "dark": 1525.0}, "seen": ["fire", "ice", "lightning", "earth", "light", "dark"]}, 1)
	Saves.write(Saves.STORY, {"found": ["f1", "p1_altar_1", "f2", "p1_camp_1", "i_silberring", "p2_spring_1", "w1", "f3", "p3_ruin_1"], "fresh": ["p3_ruin_1"], "quiet": false}, 1)
	Saves.write(Saves.ACCOUNT, {"xp": 1180.0, "runs": 2, "seconds": 2460.0, "cleared": 0, "created": "20.12.2026 17:40", "last": "20.12.2026 18:31"}, 2)
	# a kept run of the Arkanistin in the forest, minute 12: four abilities, two lives, a part of her life
	Saves.write(Saves.RUN, {"v": RunSave.V, "cls": "mage", "lvl": 0, "seconds": 734.0, "seed": 1, "clock": 0, "pclock": 0, "stage": 1,
		"level": 11, "xp": 6.0, "ab": {"active": [[101, 5], [103, 3], [104, 2]], "passive": [[302, 3]]}, "lives": 2, "hp": 0.72,
		"bosses": {"slot": 2}, "totals": {"kills": 418, "elite_kills": 3}}, 1)

## Without focus the sound goes quiet unless Ton im Hintergrund is on (fg_audio_apply_focus).
## The focus of the window; and the sound and the menus go with the title when they never got a parent (a start with
## options goes straight on to the run), or they would outlive it.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		Settings.focus(what == NOTIFICATION_APPLICATION_FOCUS_IN)
	elif what == NOTIFICATION_PREDELETE:
		for n: Node in [audio, menu]:
			if is_instance_valid(n) and n.get_parent() == null:
				n.free()

func _remove_pictures() -> void:
	if Saves.root != PICTURES:
		return
	for n in range(1, Saves.SLOTS + 1):
		Saves.delete(n)
	DirAccess.remove_absolute(PICTURES + Saves.ADOPTED)
	DirAccess.remove_absolute(PICTURES + Settings.FILE)
	DirAccess.remove_absolute(PICTURES)
