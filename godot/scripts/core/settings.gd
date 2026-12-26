class_name Settings
extends RefCounted
## The one list of settings (settings_list of the GameMaker version, K76; K81 package 6): display, three volumes,
## sound in the background, effect quality, light flashes, screen shake and damage numbers. A row is
## [label, value, key]; change(key) cycles one row as the template does, stores the list and applies it. The settings
## hold for all save games: one file beside the slots (Saves.root + settings.json). A real game reads it; pictures run
## with the defaults (title.gd, main.gd), so they look the same on every PC.

const FILE := "settings.json"
const DISPLAY := ["Fenster", "Vollbild", "Vollbild im Fenstermodus"]
const QUALITY := ["Niedrig", "Mittel", "Hoch"]
const SHAKE := ["Aus", "Schwach", "Normal"]
const NUMBERS := ["Alle", "Zusammengefasst", "Aus"]
const POINTER := ["Klein", "Gross", "Sehr gross"]
const KEYS := ["display", "master", "music", "effects", "background", "quality", "flashes", "shake", "numbers", "pointer"]
const FLASH_REDUCED := 0.35       # fx_flash_k: reduced flashes keep this share of their strength
const KEEP := [0.35, 0.65, 1.0]   # spell_particle: Niedrig keeps 7 of 20 particles, Mittel 13 of 20
const MUSIC_BUS := "Musik"
const EFFECTS_BUS := "Effekte"
# GM defaults, except the display: the Godot version starts in full screen (window/size/mode of project.godot)
const DEFAULTS := {"display": 2, "master": 1.0, "music": 0.65, "effects": 0.8, "background": false, "quality": 2,
	"flashes": false, "shake": 2, "numbers": 1, "pointer": 1, "meter": true}   # meter: the small damage meter of the HUD (key M, [Anzeige] schadensmesser)

static var v := DEFAULTS.duplicate()
static var stamp := 0             # grows with every change: views that cache a setting compare it (world_view)
static var focused := true
static var pictures := false      # a picture run (option background): no display change, no mute without focus
static var shown := -1            # the display mode the window has (a new scene does not move or resize it again)

static func reset() -> void:
	v = DEFAULTS.duplicate()
	stamp += 1

static func path() -> String:
	return Saves.root + FILE

## Reads the file; what is missing or broken keeps its default.
static func load_file() -> void:
	reset()
	var d := Saves.read_path(path())
	for k in KEYS:
		if not d.has(k):
			continue
		match k:
			"background", "flashes":
				v[k] = bool(d[k])
			"master", "music", "effects":
				v[k] = clampf(float(d[k]), 0.0, 1.0)
			_:
				v[k] = clampi(int(d[k]), 0, 2)
	if d.has("meter"):
		v["meter"] = bool(d["meter"])

static func save_file() -> void:
	DirAccess.make_dir_recursive_absolute(Saves.root)
	var f := FileAccess.open(path(), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(v, "\t"))

## Pictures and tests: key:value pairs (set=quality:0,shake:1), stored nowhere.
static func set_from(s: String) -> void:
	for part in s.split(",", false):
		var kv := part.split(":")
		if kv.size() == 2 and (KEYS.has(kv[0]) or kv[0] == "meter"):
			var k := kv[0]
			if k in ["background", "flashes", "meter"]:
				v[k] = kv[1] == "1" or kv[1] == "true"
			elif k in ["master", "music", "effects"]:
				v[k] = clampf(float(kv[1]), 0.0, 1.0)
			else:
				v[k] = clampi(int(kv[1]), 0, 2)
	stamp += 1

static func percent(x: float) -> String:
	return "%d %%" % roundi(x * 100.0)

## [label, value, key] in the order of the template.
static func rows() -> Array:
	return [
		["Anzeige", DISPLAY[v["display"]], "display"],
		["Gesamtlautstaerke", percent(v["master"]), "master"],
		["Musik", percent(v["music"]), "music"],
		["Effekte", percent(v["effects"]), "effects"],
		["Ton im Hintergrund", "Ein" if v["background"] else "Aus", "background"],
		["Effektqualitaet", QUALITY[v["quality"]], "quality"],
		["Lichtblitze", "Reduziert" if v["flashes"] else "Normal", "flashes"],
		["Bildschirmwackeln", SHAKE[v["shake"]], "shake"],
		["Schadenszahlen", NUMBERS[v["numbers"]], "numbers"],
		["Mauszeiger", POINTER[v["pointer"]], "pointer"],
	]

static func count() -> int:
	return KEYS.size()

## One row on (settings_change): display window, full screen, full screen window; volumes +25 % and from 100 % back
## to 0; quality Hoch, Mittel, Niedrig; shake Normal, Schwach, Aus; numbers Alle, Zusammengefasst, Aus; pointer Klein, Gross,
## Sehr gross.
static func change(key: String, win: Window = null) -> void:
	match key:
		"display":
			v["display"] = (int(v["display"]) + 1) % 3
		"master", "music", "effects":
			var x: float = v[key]
			v[key] = 0.0 if x >= 1.0 else minf(1.0, x + 0.25)
		"background", "flashes":
			v[key] = not v[key]
		"quality", "shake":
			v[key] = (int(v[key]) + 2) % 3
		"numbers", "pointer":
			v[key] = (int(v[key]) + 1) % 3
		_:
			return
	stamp += 1
	save_file()
	apply_audio()
	if key == "display" and win != null:
		apply_display(win)
	elif key == "pointer":
		Pointer.apply(win)

## Key M in a run (dmeter_toggle): the small damage meter of the HUD on or off, stored with the settings.
static func toggle_meter() -> void:
	v["meter"] = not bool(v["meter"])
	stamp += 1
	save_file()

static func change_row(i: int, win: Window = null) -> void:
	if i >= 0 and i < KEYS.size():
		change(KEYS[i], win)

# ---------------------------------------------------------------- what the settings do

static func quality() -> int:
	return v["quality"]

## The share of particles a load keeps (spell_particle: 7/20, 13/20, all).
static func particles() -> float:
	return KEEP[quality()]

## Effect quality on the picture of the world (vfx_quality): Niedrig keeps only the grading (no glow, no shading of
## corners), Mittel adds the glow, Hoch has everything.
static func apply_env(env: Environment) -> void:
	env.glow_enabled = quality() >= 1
	env.ssao_enabled = quality() >= 2

## Strength of light flashes and pressure fronts (fx_flash_k).
static func flash_k() -> float:
	return FLASH_REDUCED if v["flashes"] else 1.0

## Amplitude of the screen shake (gf_shake: Schwach half, Aus none).
static func shake_k() -> float:
	return [0.0, 0.5, 1.0][int(v["shake"])]

static func numbers() -> int:
	return v["numbers"]

## The buses of music and effects below the master (made at run time; the project has no bus layout).
static func buses() -> void:
	for b in [MUSIC_BUS, EFFECTS_BUS]:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, b)
			AudioServer.set_bus_send(i, "Master")

static func _volume(bus: int, x: float) -> void:
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(x, 0.0001)))
	AudioServer.set_bus_mute(bus, x <= 0.0)

## Volumes on the buses; without focus the master is muted unless sound in the background is on (fg_audio_apply_focus).
static func apply_audio() -> void:
	buses()
	_volume(0, v["master"])
	_volume(AudioServer.get_bus_index(MUSIC_BUS), v["music"])
	_volume(AudioServer.get_bus_index(EFFECTS_BUS), v["effects"])
	if not focused and not v["background"] and not pictures:
		AudioServer.set_bus_mute(0, true)

static func focus(on: bool) -> void:
	focused = on
	apply_audio()

## The window (render_set_display_mode): a window of the largest whole multiple of 640 x 360 that fits the desktop
## (render_window_default), exclusive full screen, or full screen without a border. Never in picture runs; a new
## scene leaves a window as it is.
static func apply_display(win: Window) -> void:
	if pictures or win == null or DisplayServer.get_name() == "headless" or shown == int(v["display"]):
		return
	shown = int(v["display"])
	match shown:
		0:
			if win.mode != Window.MODE_WINDOWED:
				win.mode = Window.MODE_WINDOWED
			var scr := DisplayServer.window_get_current_screen()
			var area := DisplayServer.screen_get_usable_rect(scr)
			var n := 1
			while 640 * (n + 1) <= area.size.x - 48 and 360 * (n + 1) <= area.size.y - 96:
				n += 1
			win.size = Vector2i(640 * n, 360 * n)
			win.position = area.position + (area.size - win.size) / 2
		1:
			win.mode = Window.MODE_EXCLUSIVE_FULLSCREEN
		2:
			win.mode = Window.MODE_FULLSCREEN

## Start of a scene: the game reads the file and takes its window and sound; pictures keep the defaults.
static func begin(win: Window, opt: Dictionary) -> void:
	pictures = opt.has("background")
	if not pictures:
		load_file()
	else:
		reset()
	if opt.has("set"):
		set_from(String(opt["set"]))
	focused = true
	apply_audio()
	Pointer.follow(win)
	Pointer.apply.call_deferred(win)
	apply_display.call_deferred(win)   # after the first picture: before it the window still takes its mode from the project
