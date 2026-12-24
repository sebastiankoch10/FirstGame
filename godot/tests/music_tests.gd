extends RefCounted
## Tests of the music (K81 package 7, Teil 1; fg_music_set, fg_audio_tick, music_credits of the GameMaker version):
## the piece of each context, the boss themes in turn and the end boss theme, the same piece playing on across
## contexts, the two fade times, the ducks of pause and danger, muted runs, the credits as in the template and the
## screen Musik und Lizenzen of the title. The node stays outside the tree: no sound is played here.

var T

func run_all(runner) -> void:
	T = runner
	test_tracks()
	test_run()
	test_fades()
	test_ducks()
	test_credits()
	test_title()

func test_tracks() -> void:
	var ok := Music.track_for("menu", "schrein", false, 0) == "title" and Music.track_for("none", "wald", false, 1) == ""
	for w in Music.WORLDS:
		ok = ok and Music.track_for("level", w, false, 0) == w
	ok = ok and Music.track_for("level", "irgendwo", false, 0) == "wald"
	var own: bool = Music.track_for("level", "glaswueste", false, 0) == "glaswueste" and Music.track_for("level", "goldstadt", false, 0) == "wald"
	for o in Music.OWN:
		own = own and String(o[1]) in Music.WORLDS and FileAccess.file_exists(ProjectSettings.globalize_path("res://").path_join("../Audio/Music/ki/" + String(o[1]) + ".json"))
	T.check("music: the Wueste aus Glas plays its own piece, the goldene Stadt still the forest; every own piece has its note of origin (Music.OWN)", own)
	var turns: bool = Music.track_for("boss", "wald", false, 1) == "boss_a" and Music.track_for("boss", "wald", false, 2) == "boss_b" \
		and Music.track_for("boss", "wald", false, 3) == "boss_a" and Music.track_for("boss", "wald", true, 2) == "endboss"
	T.check("music: the title in the menu, the world's piece in a level (else the forest), none after the run (fg_music_set)", ok)
	T.check("music: the two boss themes take turns from fight to fight, the end boss has its own (boss_music_asset)", turns)
	var files := true
	for k in ["title", "boss_a", "boss_b", "endboss"] + Music.WORLDS:
		files = files and ResourceLoader.exists(Music.DIR + k + ".ogg")
	T.check("music: every piece is in the project (assets/music; import_assets.py music, own ones by tests/tools/musik/lied.py)", files)

func test_run() -> void:
	var s: Sim = T.quiet()
	var level: bool = Music.run_context(s) == "level" and Music.run_track(s) == (s.map.world if s.map.world in Music.WORLDS else "wald")
	s.bosses.start_test(s, "dragon", 1)
	var first: bool = Music.run_context(s) == "boss" and Music.run_track(s) == "boss_a"
	s.bosses.list.clear()
	s.bosses.start_test(s, "dragon", 2)
	var second: bool = Music.run_track(s) == "boss_b"
	s.bosses.list.clear()
	s.bosses.start_test(s, "hydra", 3)
	var final: bool = s.bosses.final_up() and Music.run_track(s) == "endboss"
	s.over = true
	var over: bool = Music.run_context(s) == "none" and Music.run_track(s) == ""
	T.check("music: a run plays its world, the boss themes in turn while bosses fight, the end boss theme at minute 30, nothing once it is over",
		level and first and second and final and over, "%s %s %s %s %s" % [level, first, second, final, over])

func test_fades() -> void:
	var m := Music.new()
	m.want("menu", "title")
	m.step(1.0)
	var begun: bool = m.track == "title" and m.starts == 1 and T.near(m.gain_current(), 1.0)
	m.want("level", "title")                 # the same piece in a new context plays on
	var on: bool = m.starts == 1 and m.context == "level" and T.near(m.fade, 1.0)
	m.free()
	m = Music.new()
	m.want("menu", "title")
	m.step(1.0)
	m.want("level", "schrein")
	var fast: bool = T.near(m.fade_time, Music.FAST) and m.starts == 2 and m.old >= 0 and m.cur != m.old
	m.step(Music.FAST * 0.5)
	var half: bool = T.near(m.gain_current(), 0.5) and T.near(m.gain_old(), 0.5)
	m.step(Music.FAST)
	var gone: bool = m.old == -1 and T.near(m.gain_current(), 1.0)
	m.want("boss", "boss_a")
	m.step(1.0)
	m.want("boss", "endboss")                # a new piece in the same context: slowly
	var slow: bool = T.near(m.fade_time, Music.SLOW)
	m.step(Music.SLOW * 0.5)
	var mid: bool = T.near(m.gain_current(), 0.5) and T.near(m.gain_old(), 0.5)
	m.want("none", "")
	var none: bool = m.track == "" and m.cur == -1 and T.near(m.gain_current(), 0.0) and m.gain_old() > 0.0 and T.near(m.fade_time, Music.FAST)
	T.check("music: the same piece plays on into the run; a change fades over 0.65 s, a new piece in the same context over 2.5 s; the old one fades out",
		begun and on and fast and half and gone and slow and mid and none, "%s %s %s %s %s %s %s %s" % [begun, on, fast, half, gone, slow, mid, none])
	m.free()
	var q := Music.new()
	q.muted = true
	q.want("menu", "title")
	T.check("music: pictures and tests (mute) play no piece", q.track == "" and q.starts == 0 and q.cur == -1)
	q.free()

func test_ducks() -> void:
	var m := Music.new()
	m.want("level", "wald")
	m.step(1.0)
	m.paused = true
	var pause: bool = T.near(m.gain_current(), Music.PAUSE_DUCK)
	m.paused = false
	m.warn = true
	m.step(1.0 / 60.0)
	var first: bool = T.near(m.danger, 1.0 + (Music.DANGER_DUCK - 1.0) * 0.1, 0.0001)
	for i in 120:
		m.step(1.0 / 60.0)
	var low: bool = T.near(m.danger, Music.DANGER_DUCK, 0.001)
	m.warn = false
	for i in 120:
		m.step(1.0 / 60.0)
	var back: bool = T.near(m.danger, 1.0, 0.001)
	T.check("music: 45 % while the run is held, smoothly 72 % while a boss hazard warns and back after (fg_audio_tick)",
		pause and first and low and back, "%s %s %s %s" % [pause, first, low, back])
	var warns: bool = Music.warning([{"age": 1.5, "warning": 1.0}, {"age": 0.2, "warning": 0.8}]) and not Music.warning([{"age": 1.0, "warning": 1.0}]) and not Music.warning([])
	T.check("music: a hazard warns while its age is below its warning", warns)
	m.free()

## The credits as music_credits and music_credit_line of the template say (scripts/audio_manager in the project).
func test_credits() -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../scripts/audio_manager/audio_manager.gml")
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		T.check("music: the credits are those of the template", false, "no " + path)
		return
	var gml := f.get_as_text()
	var re := RegEx.new()
	re.compile("\\[\"([^\"]+)\",\"([^\"]+)\"\\]")
	var at := gml.find("function music_credits()")
	var block := gml.substr(at, gml.find("return c;", at) - at)
	var got: Array = []
	for r in re.search_all(block):
		got.append([r.get_string(1), r.get_string(2)])
	var same: bool = got.size() == 8 and got == Music.CREDITS and gml.contains("return \"" + Music.CREDIT_LINE + "\"")
	T.check("music: the eight credits and the licence line are those of the template (music_credits)", same, str(got))

func _key(k: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.pressed = true
	e.physical_keycode = k
	return e

func test_title() -> void:
	var m := TitleMenu.new()
	m.audio = Sfx.new()
	m.audio.muted = true
	m._go("main", 0)
	var at := m.main_list.find(TitleMenu.CREDITS)
	var place: bool = at > 0 and m.main_list[at - 1] == "Einstellungen" and m.main_list[at + 1] == "Spielstand wechseln" and m._main_sub(TitleMenu.CREDITS) != ""
	m._activate(at)
	var opened: bool = m.mode == "credits" and m._count() == 1
	m._key(KEY_ENTER)
	var enter: bool = m.mode == "main" and m.main_list[m.sel] == TitleMenu.CREDITS
	m._activate(m.sel)
	m._key(KEY_ESCAPE)
	var esc: bool = m.mode == "main" and m.main_list[m.sel] == TitleMenu.CREDITS
	m._activate(m.sel)
	var on_screen: bool = Rect2(0, 0, 1920, 1080).encloses(m._credits_back_rect()) and m._at(m._credits_back_rect().get_center()) == 0
	T.check("music: Musik und Lizenzen stands after Einstellungen in the title; Enter, Esc or its button go back to it (title_credits_step)",
		place and opened and enter and esc and on_screen, "%s %s %s %s %s" % [place, opened, enter, esc, on_screen])
	var a := m.audio
	m.tabs.free()                            # made with the menu, a child only after setup
	m.free()
	a.free()
