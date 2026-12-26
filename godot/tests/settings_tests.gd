extends RefCounted
## Tests of the settings (K81 package 6, Teil 2; settings_list of the GameMaker version): the rows and defaults of the
## template, the cycles of every row, the file for all save games (in a folder of the tests, never the real one), and
## what the settings do: share of particles, flashes, shake, damage numbers, the buses of the sound.

const ROOT := "user://_tests_settings/"

var T

func run_all(runner) -> void:
	T = runner
	var root0 := Saves.root
	Saves.root = ROOT
	_clean()
	test_rows()
	test_cycles()
	test_file()
	test_effects()
	test_numbers()
	test_shake()
	test_audio()
	test_title()
	_clean()
	Settings.reset()
	Settings.focused = true
	Settings.apply_audio()
	Saves.root = root0

func _clean() -> void:
	DirAccess.remove_absolute(ROOT + Settings.FILE)
	DirAccess.remove_absolute(ROOT)

func _values() -> Array:
	var out: Array = []
	for r in Settings.rows():
		out.append(r[1])
	return out

func test_rows() -> void:
	Settings.reset()
	var labels: Array = []
	var keys: Array = []
	for r in Settings.rows():
		labels.append(r[0])
		keys.append(r[2])
	T.check("settings: the nine rows of the template in its order (settings_rows), then the mouse pointer",
		labels == ["Anzeige", "Gesamtlautstaerke", "Musik", "Effekte", "Ton im Hintergrund", "Effektqualitaet", "Lichtblitze", "Bildschirmwackeln", "Schadenszahlen", "Mauszeiger"]
		and keys == Settings.KEYS, str(labels))
	T.check("settings: defaults of the template (sound 100/65/80 %, background off, quality Hoch, flashes normal, shake Normal, numbers summed up); the Godot version starts in full screen",
		_values() == ["Vollbild im Fenstermodus", "100 %", "65 %", "80 %", "Aus", "Hoch", "Normal", "Normal", "Zusammengefasst", "Gross"], str(_values()))

func _cycle(key: String, n: int) -> Array:
	var seen: Array = []
	var i := Settings.KEYS.find(key)
	for k in n:
		Settings.change(key)
		seen.append(Settings.rows()[i][1])
	return seen

func test_cycles() -> void:
	Settings.reset()
	T.check("settings: display goes window, full screen, full screen window (render_set_display_mode)",
		_cycle("display", 3) == ["Fenster", "Vollbild", "Vollbild im Fenstermodus"])
	var music := _cycle("music", 5)
	T.check("settings: a volume goes up by 25 % and from 100 % back to 0 (fg_audio_cycle_volume)",
		music == ["90 %", "100 %", "0 %", "25 %", "50 %"], str(music))
	T.check("settings: quality Hoch, Mittel, Niedrig, Hoch (vfx_quality_cycle)", _cycle("quality", 3) == ["Mittel", "Niedrig", "Hoch"])
	T.check("settings: shake Normal, Schwach, Aus, Normal (gf_shake_cycle)", _cycle("shake", 3) == ["Schwach", "Aus", "Normal"])
	T.check("settings: numbers Zusammengefasst, Aus, Alle (gf_dmg_cycle)", _cycle("numbers", 3) == ["Aus", "Alle", "Zusammengefasst"])
	T.check("settings: the mouse pointer goes Gross, Sehr gross, Klein; on a 4K screen it is twice as high (user 26.12.2026)",
		_cycle("pointer", 3) == ["Sehr gross", "Klein", "Gross"] and Pointer.height(1080.0) == 54 and Pointer.height(2160.0) == 108, "%d %d" % [Pointer.height(1080.0), Pointer.height(2160.0)])
	T.check("settings: background and flashes switch on and off",
		_cycle("background", 2) == ["Ein", "Aus"] and _cycle("flashes", 2) == ["Reduziert", "Normal"])

func test_file() -> void:
	Settings.reset()
	Settings.change("quality")
	Settings.change("master")
	Settings.change("flashes")
	var saved := _values()
	Settings.reset()
	Settings.load_file()
	T.check("settings: every change is stored at once and read back (one file for all save games)",
		_values() == saved and FileAccess.file_exists(ROOT + Settings.FILE), str(_values()))
	var f := FileAccess.open(ROOT + Settings.FILE, FileAccess.WRITE)
	f.store_string("{\"quality\": 7, \"music\": 0.6, \"shake\": \"x\"")
	f.close()
	Settings.load_file()
	T.check("settings: a broken file keeps the defaults", _values() == ["Vollbild im Fenstermodus", "100 %", "65 %", "80 %", "Aus", "Hoch", "Normal", "Normal", "Zusammengefasst", "Gross"])
	f = FileAccess.open(ROOT + Settings.FILE, FileAccess.WRITE)
	f.store_string("{\"quality\": 7, \"music\": 1.7}")
	f.close()
	Settings.load_file()
	T.check("settings: values out of range are held to the list (quality at most Hoch, a volume at most 100 %)",
		Settings.quality() == 2 and is_equal_approx(float(Settings.v["music"]), 1.0), str(Settings.v))
	Settings.set_from("quality:0,shake:1,numbers:2,flashes:1")
	T.check("settings: pictures set rows with set=key:value", Settings.quality() == 0 and Settings.shake_k() == 0.5 and Settings.numbers() == 2 and Settings.flash_k() < 1.0)

func test_effects() -> void:
	Settings.reset()
	var hoch := Settings.particles()
	Settings.change("quality")
	var mittel := Settings.particles()
	Settings.change("quality")
	var niedrig := Settings.particles()
	T.check("settings: effect quality keeps all, 13 of 20 or 7 of 20 particles (spell_particle)",
		is_equal_approx(hoch, 1.0) and is_equal_approx(mittel, 0.65) and is_equal_approx(niedrig, 0.35))
	Settings.reset()
	var full := Settings.flash_k()
	Settings.change("flashes")
	T.check("settings: reduced flashes keep 35 % of their strength (fx_flash_k)", full == 1.0 and is_equal_approx(Settings.flash_k(), 0.35))
	Settings.reset()
	var env := Environment.new()
	Settings.set_from("quality:0")
	Settings.apply_env(env)
	var low := not env.glow_enabled and not env.ssao_enabled
	Settings.set_from("quality:1")
	Settings.apply_env(env)
	var mid := env.glow_enabled and not env.ssao_enabled
	Settings.set_from("quality:2")
	Settings.apply_env(env)
	var high := env.glow_enabled and env.ssao_enabled
	T.check("settings: Niedrig has no glow and no shading of corners, Mittel adds the glow, Hoch has everything", low and mid and high)

func test_numbers() -> void:
	var o := Overlay.new()
	Settings.reset()
	for k in 3:
		o.handle({"t": "enemy_hit", "id": 7, "x": 0.0, "y": 0.0, "top": 40.0, "amount": 10.0, "kind": 0})
	var summed: bool = o.numbers.size() == 1 and is_equal_approx(float(o.numbers[0]["amount"]), 30.0)
	o.numbers.clear()
	Settings.set_from("numbers:0")
	for k in 3:
		o.handle({"t": "enemy_hit", "id": 7, "x": 0.0, "y": 0.0, "top": 40.0, "amount": 10.0, "kind": 0})
	var each: bool = o.numbers.size() == 3
	o.numbers.clear()
	Settings.set_from("numbers:2")
	o.handle({"t": "enemy_hit", "id": 7, "x": 0.0, "y": 0.0, "top": 40.0, "amount": 10.0, "kind": 0})
	var none: bool = o.numbers.is_empty()
	T.check("settings: damage numbers summed up on one target, each hit its own, or none (gf_dmg_mode)", summed and each and none)
	o.free()
	Settings.reset()

func test_shake() -> void:
	var rig := CameraRig.new()
	Settings.reset()
	rig.add_trauma(0.4)
	var normal := rig.trauma
	rig.trauma = 0.0
	Settings.set_from("shake:0")
	rig.add_trauma(0.4)
	var off := rig.trauma
	T.check("settings: shake Aus adds no trauma, Schwach shakes with half the amplitude (gf_shake_add)",
		is_equal_approx(normal, 0.4) and off == 0.0 and Settings.shake_k() == 0.0, "%s %s" % [normal, off])
	rig.free()
	Settings.reset()

func test_audio() -> void:
	Settings.reset()
	Settings.apply_audio()
	var fx := AudioServer.get_bus_index(Settings.EFFECTS_BUS)
	var mu := AudioServer.get_bus_index(Settings.MUSIC_BUS)
	T.check("settings: sound has a bus for music and one for effects below the master, at their volumes",
		fx > 0 and mu > 0 and AudioServer.get_bus_send(fx) == "Master" and is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(fx)), 0.8)
		and is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(mu)), 0.65))
	Settings.focus(false)
	var quiet := AudioServer.is_bus_mute(0)
	Settings.change("background")
	var heard := not AudioServer.is_bus_mute(0)
	Settings.focus(true)
	T.check("settings: without focus the sound goes quiet unless sound in the background is on (fg_audio_apply_focus)", quiet and heard)
	Settings.reset()
	Settings.set_from("effects:0")
	Settings.apply_audio()
	T.check("settings: a volume of 0 mutes its bus", AudioServer.is_bus_mute(fx))
	Settings.reset()
	Settings.apply_audio()
	var s := Sfx.new()
	s._ready()
	var on_bus := true
	for p in s.players:
		on_bus = on_bus and (p as AudioStreamPlayer).bus == Settings.EFFECTS_BUS
	T.check("settings: the sounds of the game play on the bus of the effects", on_bus and s.players.size() > 0)
	s.free()

func test_title() -> void:
	Settings.reset()
	var m := TitleMenu.new()
	m.audio = Sfx.new()
	m._go("main", 0)
	var at := TitleMenu.MAIN.find("Einstellungen")
	m._activate(at)
	var opened := m.mode == "settings" and m._count() == Settings.count() + 1
	m._activate(Settings.KEYS.find("quality"))
	var changed := Settings.quality() == 1
	m._activate(Settings.count())
	var back := m.mode == "main" and m.sel == at
	T.check("title: Einstellungen opens the list, a row changes its setting, the last row leads back (menu_activate settings)", opened and changed and back, "%s %s %s" % [opened, changed, back])
	var inside := true
	var rows: Array = m._list_rows(Settings.count() + 1)
	for i in rows.size():
		inside = inside and Rect2(0, 0, 1920, 1080 - 110).encloses(rows[i])
		if i > 0:
			inside = inside and not (rows[i] as Rect2).intersects(rows[i - 1])
	T.check("title: the rows of the settings lie above the hints without overlapping (title_list_rows)", inside)
	m.audio.free()
	m.tabs.free()
	m.free()
	Settings.reset()
