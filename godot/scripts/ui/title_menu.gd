class_name TitleMenu
extends Control
## The screens of the title (title_menu of the GameMaker version, K81 package 6) in the kit of the Godot version:
## once per program start the name of the game while the world behind builds (splash), then the three save games
## (slots: load, new, delete after a second press), the main list (Spiel fortsetzen while a run is kept, new game,
## talents, the chronicle of the story (Chronicle), settings, Musik und Lizenzen (the music and the fonts with their licences), change the save game, quit; the account of the save game at the bottom right; a new game while a
## run is kept asks first, new_confirm, K74), the class, the level of the campaign (three acts of three,
## open after the end boss of the level before), the settings (Settings, for all save games), the talent net of
## either class over the title, the Review-Center (ReviewCenter, before the test mode while it has entries) and the
## test mode (TestMenu, the last entry of the main list). Keys: arrows or
## WASD choose, Enter or Space confirm, Esc back, Del deletes a save game; the mouse marks and clicks.
## Everything is drawn in picture points of 1920 x 1080; the rectangles come from the same functions for drawing and
## for the pointer.

signal start_run(klass: String, level: int)
signal resume_run(data: Dictionary)
signal start_test(launch: Dictionary)

const W := 1920.0
const H := 1080.0
const INK := Color("07090D")
const SPLASH_MIN := 1.2           # TITLE_SPLASH_MIN: the name stands at least this long
const SPLASH_ON := 1.4            # then it goes on by itself
const CLASSES := ["samurai", "mage"]
const CLASS_NAMES := ["Samurai", "Arkanistin"]
const CLASS_TEXT := ["Nodachi: Schnitt, Stich und Faecher mit weiter Reichweite", "Sternenstab, maechtige Viererkombo"]
const MAIN := ["Neues Spiel", "Talente", CHRONICLE, "Einstellungen", "Musik und Lizenzen", "Spielstand wechseln", "Beenden"]
const CHRONICLE := "Chronik"        # the sentences of the story the save game has found
const CREDITS := "Musik und Lizenzen"   # the music and the fonts with their licences (title_credits_draw, K74)
const FONTS := [["Barlow, Barlow Condensed", "Jeremy Tribby"], ["Cinzel", "Natanael Gama"], ["Alegreya, Alegreya Sans", "Huerta Tipografica"]]
const RESUME := "Spiel fortsetzen"   # first while the save game keeps a run (RunSave)
const CONFIRM := ["Gespeicherten Lauf verwerfen", "Zurueck"]
const TEST := "Testmodus"         # the last entry while TestMenu.ENABLED (boss_test_enabled)
const REVIEW := "Review-Center"   # before it while Review.available (REVIEW_CENTER_ENABLED)
const TEST_X := 150.0             # the rows of the test mode and the card beside them
const TEST_W := 1040.0
const TEST_Y := 290.0
const SLOT_W := 440.0
const LEVEL_W := 380.0

static var booted := false        # the splash was shown in this program run
static var chosen := false        # a save game was chosen in this program run

var audio: Sfx
var built := false                # the world behind stands (title.gd)
var mode := "splash"
var sel := 0
var age := 0.0
var time := 0.0
var splash := 0.0
var confirm := -1                 # the slot whose delete asks once more
var klass := 0                    # the chosen class (CLASSES)
var note := ""
var note_t := 0.0
var peeks: Array = []             # what the slots hold (Saves.peek), read when their screen opens
var main_list: Array = MAIN.duplicate()   # the entries of the main list: Spiel fortsetzen first while a run is kept
var saved := {}                   # the kept run of the save game in play (Saves.run_read)
var account := Account.new()      # the account of the save game in play (its card on the main list)
var bank := ElementBank.new()
var story := Story.new()          # what the save game in play has found of the story, and its name
var chronicle := Chronicle.new()
var tsim: Sim                     # the talents of a class over the title: its own Sim (talents, account, element account)
var talent_win: TalentWindow
var tabs := Layer.new()           # the class tabs above the talent window
var center: ReviewCenter = null   # the screen of the Review-Center (mode review), made when it first opens
var _hover := -1
var _mouse := Vector2(-1, -1)     # the pointer marks an entry only when it moves (ui_pointer_moved)

class Layer:
	extends Control
	var fn: Callable
	func _draw() -> void:
		if fn.is_valid():
			fn.call(self)

func setup(a: Sfx) -> void:
	audio = a
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tabs.set_anchors_preset(Control.PRESET_FULL_RECT)
	tabs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tabs.fn = _draw_tabs
	tabs.visible = false
	Review.current = {}
	if booted:
		# back from a run: straight to the main list of the save game in play; "Zurueck zum Review-Center" to its list
		_go("main" if chosen and Saves.exists(Saves.slot) else "slots")
		if Review.back and chosen:
			_go("review")
	Review.back = false
	if Saves.note != "":               # a run that was left says where it goes on
		_note(Saves.note)
		Saves.note = ""

## Pictures: a screen at once (title.gd, title_mode=).
func show_mode(m: String, s: int, k: int, ask: bool) -> void:
	booted = true
	klass = clampi(k, 0, CLASSES.size() - 1)
	if m == "talents":
		_open_talents(klass)
		return
	_go(m, s)
	if ask:
		confirm = s

func _go(m: String, s: int = 0) -> void:
	mode = m
	sel = s
	age = 0.0
	confirm = -1
	_hover = -1
	if m == "review":
		_center().open()
	elif center != null:
		center.visible = false
	if m == "slots":
		peeks.clear()
		for n in range(1, Saves.SLOTS + 1):
			peeks.append(Saves.peek(n))
	if m == "main" or m == "levels":
		account.load_from(Saves.read(Saves.ACCOUNT))
		bank.load_from(Saves.read(Saves.ELEMENTS))
	if m == "main" or m == "chronicle":
		story.load_from(Saves.read(Saves.STORY))
	if m == "main" or m == "new_confirm":
		saved = Saves.run_read()
		main_list = ([RESUME] if not saved.is_empty() else []) + MAIN + ([REVIEW] if Review.available() else []) + ([TEST] if TestMenu.ENABLED else [])
	if m == "test":
		TestMenu.seed_fresh = true

func _center() -> ReviewCenter:
	if center == null:
		center = ReviewCenter.new()
		center.setup(audio)
		center.start.connect(func(L: Dictionary): start_test.emit(L))
		center.closed.connect(_back)
		add_child(center)
	return center

## The main list with entry `label` marked.
func _go_main(label: String) -> void:
	_go("main", 0)
	sel = maxi(0, main_list.find(label))

func _note(s: String) -> void:
	note = s
	note_t = 4.0

func _init() -> void:
	add_child(tabs)                    # its first child; a child from the start, so it goes with the menu

## Where the pointer stands when the menu comes up: it marks an entry only after it moved (setup runs before the menu
## is in the tree, where there is no pointer yet).
func _enter_tree() -> void:
	_mouse = Ui.mouse(self)

func _process(dt: float) -> void:
	time += dt
	age += dt
	note_t = maxf(0.0, note_t - dt)
	if mode == "splash":
		splash += dt
		if built and splash >= SPLASH_MIN + SPLASH_ON:
			_leave_splash()
	var mp := Ui.mouse(self)
	if mode == "test" and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_test_slide(mp)                    # the start minute follows the pointer while it drags on the slider
	if mode != "talents" and mp != _mouse:
		_mouse = mp
		var h := _at(mp)
		if h != _hover:
			_hover = h
			if h >= 0 and h != sel:
				sel = h
				TestMenu.seed_fresh = true
				if mode == "slots":
					confirm = -1
				audio.play("ui_hover", 0.4)
	queue_redraw()
	tabs.queue_redraw()

func _leave_splash() -> void:
	booted = true
	var first := 0
	for n in range(1, Saves.SLOTS + 1):
		if Saves.exists(n):
			first = n - 1
			break
	_go("slots", first)

# ---------------------------------------------------------------- input

func _input(ev: InputEvent) -> void:
	if mode == "talents":
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			for i in CLASSES.size():
				if _tab_rect(i).has_point(ev.position):
					if i != klass:
						audio.play("ui_click", 0.8)
						_open_talents(i)
					get_viewport().set_input_as_handled()
					return
		talent_win.input(ev)
		if talent_win.closing:
			talent_win.closing = false
			_close_talents()
		get_viewport().set_input_as_handled()
		return
	if mode == "review":
		_center().input(ev)
		get_viewport().set_input_as_handled()
		return
	if mode == "splash":
		if built and splash >= SPLASH_MIN and ((ev is InputEventKey and ev.pressed and not ev.echo) or (ev is InputEventMouseButton and ev.pressed)):
			_leave_splash()
		return
	if mode == "chronicle" and chronicle.input(ev):
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_click(ev.position)
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		_key(ev.physical_keycode)

func _key(k: int) -> void:
	if mode == "test" and _test_key(k):
		return
	match k:
		KEY_UP, KEY_W:
			_move(-1 if mode != "levels" else -100)
		KEY_DOWN, KEY_S:
			_move(1 if mode != "levels" else 100)
		KEY_LEFT, KEY_A:
			_move(-1 if mode == "slots" else (-3 if mode == "levels" else 0))
		KEY_RIGHT, KEY_D:
			if mode == "settings" and sel < Settings.count():
				_activate(sel)               # a setting goes on to its next value
			else:
				_move(1 if mode == "slots" else (3 if mode == "levels" else 0))
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_activate(sel)
		KEY_DELETE:
			if mode == "slots":
				_delete(sel)
		KEY_ESCAPE:
			_back()
	sel = clampi(sel, 0, maxi(0, _count() - 1))   # the count of the screen it is on now (Enter may have changed it)

## Up and down; in the level choice up and down run within an act (±100 marks that), left and right go from act to act.
func _move(d: int) -> void:
	if d == 0:
		return
	var n := _count()
	var was := sel
	if mode == "levels":
		@warning_ignore("integer_division")
		var act := sel / 3
		var st := sel % 3
		if absi(d) == 100:
			st = (st + (2 if d < 0 else 1)) % 3
		else:
			act = (act + (2 if d < 0 else 1)) % 3
		sel = clampi(act * 3 + st, 0, n - 1)
	else:
		sel = (sel + d + n) % n
	if mode == "slots":
		confirm = -1
	if sel != was:
		TestMenu.seed_fresh = true
		audio.play("ui_hover", 0.4)

func _click(p: Vector2) -> void:
	if mode not in ["main", "slots", "credits"] and _back_rect().has_point(p):
		_back()
		return
	var i := _at(p)
	if i < 0:
		return
	sel = i
	if mode == "test" and _test_slide(p):
		return
	if mode == "slots" and Saves.exists(i + 1) and _delete_rect(i).has_point(p):
		_delete(i)
		return
	_activate(i)

func _back() -> void:
	match mode:
		"slots":
			if confirm >= 0:
				confirm = -1
				audio.play("ui_back", 0.8)
			elif chosen and Saves.exists(Saves.slot):
				audio.play("ui_back", 0.8)
				_go_main("Spielstand wechseln")
		"class":
			audio.play("ui_back", 0.8)
			_go_main("Neues Spiel")
		"new_confirm":
			audio.play("ui_back", 0.8)
			_go_main("Neues Spiel")
		"levels":
			audio.play("ui_back", 0.8)
			_go("class", klass)
		"settings":
			audio.play("ui_back", 0.8)
			_go_main("Einstellungen")
		"test":
			audio.play("ui_back", 0.8)
			_go_main(TEST)
		"review":
			audio.play("ui_back", 0.8)
			_go_main(REVIEW)
		"credits":
			audio.play("ui_back", 0.8)
			_go_main(CREDITS)
		"chronicle":
			audio.play("ui_back", 0.8)
			story.seen()                   # nothing in it is new any more
			if story.changed:
				Saves.write(Saves.STORY, story.snapshot())
			_go_main(CHRONICLE)

## The marked entry, as Enter presses it (pictures: title_go=).
func press() -> void:
	_activate(sel)

func _activate(i: int) -> void:
	match mode:
		"slots":
			audio.play("ui_click", 0.8)
			Saves.select(i + 1)
			chosen = true
			_go("main", 0)
		"main":
			audio.play("ui_click", 0.8)
			match main_list[i]:
				RESUME:
					_resume()
				"Neues Spiel":
					if saved.is_empty():
						_go("class", klass)
					else:
						_go("new_confirm", 1)    # ask first: the kept run would be lost
				"Talente":
					_open_talents(klass)
				"Einstellungen":
					_go("settings", 0)
				CHRONICLE:
					_go("chronicle", 0)
				CREDITS:
					_go("credits", 0)
				"Spielstand wechseln":
					_go("slots", Saves.slot - 1)
				"Beenden":
					get_tree().quit()
				TEST:
					_go("test", 0)
				REVIEW:
					_go("review", 0)
		"new_confirm":
			audio.play("ui_click", 0.8)
			if i == 0:
				Saves.run_delete()
				_note("Gespeicherter Lauf verworfen")
				_go("class", klass)
			else:
				_go_main("Neues Spiel")
		"class":
			audio.play("ui_click", 0.8)
			klass = i
			_go("levels", mini(account.cleared, Campaign.count() - 1))
		"levels":
			# every level can be entered (user 24.12.2026); a locked one keeps its mark and moves nothing in the
			# campaign (Account.clear_level)
			start_run.emit(CLASSES[klass], i)
		"settings":
			if i < Settings.count():
				audio.play("ui_click", 0.8)
				Settings.change_row(i, get_window() if is_inside_tree() else null)
			else:
				_back()
		"test":
			_test_change(i, 1)
		"credits", "chronicle":
			_back()                        # the one button: Zurueck

## Spiel fortsetzen (run_resume_start): the kept run goes on in its level and class.
func _resume() -> void:
	var S := Saves.run_read()
	if S.is_empty():
		_note("Kein gespeicherter Lauf")
		_go("main", 0)
		return
	resume_run.emit(S)

## Delete: the first press asks, the second one on the same slot deletes (savegame_delete).
func _delete(i: int) -> void:
	if not Saves.exists(i + 1):
		return
	if confirm == i:
		var called := Saves.title(Saves.peek(i + 1)["name"], i + 1)
		Saves.delete(i + 1)
		confirm = -1
		audio.play("ui_back", 0.8)
		_note("%s geloescht" % called)
		_go("slots", i)
	else:
		confirm = i
		audio.play("ui_click", 0.8)

func _count() -> int:
	match mode:
		"slots":
			return Saves.SLOTS
		"main":
			return main_list.size()
		"new_confirm":
			return CONFIRM.size()
		"class":
			return CLASSES.size()
		"levels":
			return Campaign.count()
		"settings":
			return Settings.count() + 1   # and the way back
		"test":
			return TestMenu.rows().size()
		"credits":
			return 1
	return 0

## The entry under the pointer, -1 for none.
func _at(p: Vector2) -> int:
	for i in _count():
		var r: Rect2
		match mode:
			"slots":
				r = _slot_rect(i)
			"main":
				r = _main_rows()[i]
			"class":
				r = _class_rect(i)
			"levels":
				r = _level_rect(i)
			"settings", "new_confirm":
				r = _list_rows(_count())[i]
			"test":
				r = _test_rows(_count())[i]
			"credits":
				r = _credits_back_rect()
		if r.has_point(p):
			return i
	return -1

# ---------------------------------------------------------------- the test mode (boss_test_menu_step)

## Keys of the test mode: left and right change the marked row, digits, Backspace and R the seed. True when used.
func _test_key(k: int) -> bool:
	var kind: String = TestMenu.rows()[clampi(sel, 0, _count() - 1)][2]
	match k:
		KEY_LEFT, KEY_A:
			if kind in ["pick", "seed", "minute"]:
				_test_change(sel, -1)
			return true
		KEY_RIGHT, KEY_D:
			if kind in ["pick", "seed", "minute"]:
				_test_change(sel, 1)
			return true
	if kind != "seed":
		return false
	if k >= KEY_0 and k <= KEY_9:
		TestMenu.type_seed(k - KEY_0)
	elif k >= KEY_KP_0 and k <= KEY_KP_9:
		TestMenu.type_seed(k - KEY_KP_0)
	elif k == KEY_BACKSPACE:
		TestMenu.type_seed(-1)
	elif k == KEY_R:
		TestMenu.type_seed(-2)
		audio.play("ui_click", 0.8)
	else:
		return false
	return true

## A row of the test mode changes (left, right, Enter, a click); a start hands the test to the title, Zurueck goes back.
func _test_change(i: int, d: int) -> void:
	var was: String = TestMenu.cfg["mode"]
	var r := TestMenu.change(i, d)
	if r.has("back"):
		_back()
		return
	if r.has("start"):
		audio.play("ui_click", 0.8)
		start_test.emit(r["start"])
		return
	audio.play("ui_back" if TestMenu.message != "" else "ui_click", 0.8)
	if TestMenu.cfg["mode"] != was:
		sel = 0                          # another mode has other rows (menu_index = 0)

## The track of the start-minute slider in its row (boss_test_slider_track).
func _slider(r: Rect2) -> Rect2:
	return Rect2(r.position.x + 330, r.get_center().y - 14, r.size.x - 330 - 190, 28)

## The pointer on the slider sets the start minute (0..29); true when it was on it.
func _test_slide(p: Vector2) -> bool:
	var list := TestMenu.rows()
	for i in list.size():
		if list[i][2] == "minute":
			var tr := _slider(_test_rows(list.size())[i])
			if tr.grow_individual(10, 12, 10, 12).has_point(p):
				var m := clampi(roundi((p.x - tr.position.x) / tr.size.x * 29.0), 0, 29)
				if m != int(TestMenu.cfg["run_minute"]):
					TestMenu.cfg["run_minute"] = m
					TestMenu.message = ""
					audio.play("ui_hover", 0.3)
				sel = i
				return true
	return false

## Rows of the test mode: closer when there are many, the help line and the hints stay free below.
func _test_rows(n: int) -> Array:
	var st := minf(62.0, (H - 150.0 - TEST_Y) / maxf(1.0, n))
	var rows: Array = []
	for i in n:
		rows.append(Rect2(TEST_X, TEST_Y + i * st, TEST_W, st - 6.0))
	return rows

## The test mode (boss_test_menu_draw): the rows with their values on the right, the slider of the start minute, the
## card of what the test is beside them, the help or the reason a test did not start below.
func _test() -> void:
	_head("TESTMODUS", "Nur fuer die Entwicklung: Tests aendern keinen Spielstand.")
	var list := TestMenu.rows()
	var rows := _test_rows(list.size())
	var mouse := Ui.mouse(self)
	for i in list.size():
		var r: Rect2 = rows[i]
		var on := i == sel
		var over := r.has_point(mouse)
		var kind: String = list[i][2]
		if on:
			draw_rect(r, Color(Color("1A1E27"), 0.94))
			draw_rect(r, Color(1, 1, 1, 0.08))
			draw_rect(r, Color(1, 1, 1, 0.16), false, 1.0)
			draw_rect(Rect2(r.position.x, r.position.y + 10, 6, r.size.y - 20), Ui.ACCENT)
		else:
			draw_rect(r, Color(Color("0F1219"), 0.9 if over else 0.8))
			draw_rect(r, Color(1, 1, 1, 0.16 if over else 0.07), false, 1.0)
		var cy := r.get_center().y
		var lc := Ui.ACCENT if kind == "go" else (Color("8FD8CF") if i == 0 else Color(Ui.TEXT, 1.0 if on else 0.82))
		Ui.text(self, Ui.cond_b(), r.position.x + 30, cy, String(list[i][0]).to_upper(), 22, lc, 0, 0.6)
		var v := String(list[i][1])
		if kind == "minute":
			_test_slider(r, int(TestMenu.cfg["run_minute"]), on)
		elif kind == "seed" and on:
			var caret := "_" if fmod(time, 1.0) < 0.55 else " "
			var sv := (v if TestMenu.seed_fresh else TestMenu.seed_text) + caret
			Ui.text(self, Ui.cond_b(), r.end.x - 30, cy, sv, 21, Ui.ACCENT, 2, 0.6)
			Ui.text(self, Ui.sans(), r.end.x - 190, cy, "Ziffern tippen, R neu", 17, Ui.MUTED, 2, 0.0)
		elif v != "":
			var vx := r.end.x - (52.0 if on and kind == "pick" else 30.0)
			var vw := Ui.text(self, Ui.cond_b(), vx, cy, v.to_upper(), 21, Ui.ACCENT if on else Ui.TEXT2, 2, 0.6)
			if on and kind == "pick":
				var lx := vx - vw - 22.0
				draw_colored_polygon(PackedVector2Array([Vector2(lx + 6, cy - 8), Vector2(lx - 5, cy), Vector2(lx + 6, cy + 8)]), Color(Ui.ACCENT, 0.8))
				var rx := r.end.x - 30.0
				draw_colored_polygon(PackedVector2Array([Vector2(rx - 6, cy - 8), Vector2(rx + 5, cy), Vector2(rx - 6, cy + 8)]), Color(Ui.ACCENT, 0.8))
	_test_card(Rect2(TEST_X + TEST_W + 40, TEST_Y, W - TEST_X - TEST_W - 40 - 110, 0))
	Ui.text(self, Ui.sans(), TEST_X, H - 124, TestMenu.help(), 19, Ui.HP if TestMenu.message != "" else Ui.MUTED, 0, 0.0)
	var hints := [[["^", "v"], "Waehlen"], [["<", ">"], "Aendern"], [["Enter"], "Bestaetigen"]]
	if String(list[clampi(sel, 0, list.size() - 1)][2]) == "seed":
		hints.append([["0-9", "R"], "Seed"])
	_hints(132, hints)
	_back_hint()

## The slider of the start minute: a mark every five minutes (red where a boss comes), the filled part up to the
## knob, the minute at the right.
func _test_slider(r: Rect2, m: int, on: bool) -> void:
	var tr := _slider(r)
	var cy := tr.get_center().y - 5
	var kx := lerpf(tr.position.x, tr.end.x, m / 29.0)
	draw_rect(Rect2(tr.position.x, cy - 2, tr.size.x, 4), Color("343E4C"))
	draw_rect(Rect2(tr.position.x, cy - 2, kx - tr.position.x, 4), Ui.ACCENT)
	for m5 in range(0, 30, 5):
		var tx := lerpf(tr.position.x, tr.end.x, m5 / 29.0)
		draw_rect(Rect2(tx - 1.5, cy - 8, 3, 16), Color("F0704E") if m5 > 0 else Color("8C99A8"))
		Ui.text(self, Ui.sans_b(), tx, cy + 17, str(m5), 15, Color("A9B4C2"), 1, 0.0)
	draw_rect(Rect2(kx - 5, cy - 11, 10, 22), Color.WHITE if on else Color(Ui.TEXT, 0.8))
	draw_rect(Rect2(kx - 5, cy - 11, 10, 22), Ui.ACCENT, false, 1.5)
	Ui.text(self, Ui.cond_b(), r.end.x - 30, r.get_center().y, "MINUTE %d" % m, 21, Ui.ACCENT if on else Ui.TEXT2, 2, 0.6)

## The card beside the rows (TestMenu.info): headings in amber, the lines under them, an empty line a gap.
func _test_card(r: Rect2) -> void:
	var lines := TestMenu.info()
	var h := 40.0
	for line in lines:
		h += 14.0 if String(line) == "" else 34.0
	Ui.panel(self, Rect2(r.position, Vector2(r.size.x, h)), Color(0.059, 0.071, 0.098, 0.92), Ui.GOLD_LO, 0.0)
	var y := r.position.y + 38
	for line in lines:
		var t := String(line)
		if t == "":
			y += 14
			continue
		if t == t.to_upper() and not t[0].is_valid_int():
			Ui.text(self, Ui.cond_b(), r.position.x + 26, y, t, 17, Ui.ACCENT, 0, 0.0)
		else:
			Ui.text(self, Ui.sans(), r.position.x + 26, y, t, 19, Ui.TEXT2, 0, 0.0)
		y += 34

# ---------------------------------------------------------------- the talents over the title

## The talent net of a class (title_talents_open): its own Sim holds the talents of the class, the account and the
## element account of the save game; what changes is written when the class changes or the window closes.
func _open_talents(k: int) -> void:
	_save_talents()
	if talent_win != null:
		talent_win.queue_free()
	klass = k
	tsim = Sim.new(Campaign.DEFAULT, 1)
	tsim.set_class(CLASSES[k])
	tsim.account.load_from(Saves.read(Saves.ACCOUNT))
	tsim.bank.load_from(Saves.read(Saves.ELEMENTS))
	tsim.talents.load_from(Saves.read(Saves.talents_file(CLASSES[k])), tsim)
	talent_win = TalentWindow.new()
	talent_win.setup(tsim, audio)
	talent_win.hint = "Esc: zurueck zum Titel  -  Klick: lernen  -  Rechtsklick: zuruecknehmen  -  Shift+Klick: planen"
	add_child(talent_win)
	move_child(tabs, -1)
	tabs.visible = true
	talent_win.open_window()
	mode = "talents"
	age = 0.0

func _close_talents() -> void:
	_save_talents()
	talent_win.queue_free()
	talent_win = null
	tsim = null
	tabs.visible = false
	_go_main("Talente")

func _save_talents() -> void:
	if tsim == null:
		return
	if tsim.talents.changed:
		Saves.write(Saves.talents_file(tsim.hero.klass), tsim.talents.snapshot())
	if tsim.bank.changed:
		Saves.write(Saves.ELEMENTS, tsim.bank.snapshot())
	if tsim.account.changed:
		tsim.account.last = Saves.stamp()
		Saves.write(Saves.ACCOUNT, tsim.account.snapshot())

func _tab_rect(i: int) -> Rect2:
	return Rect2(30 + i * 186, 26, 176, 44)

func _draw_tabs(ci: Control) -> void:
	if talent_win == null:
		return
	for i in CLASSES.size():
		var r := _tab_rect(i)
		var on := i == klass
		var over := r.has_point(Ui.mouse(ci))
		ci.draw_rect(r, Color(0.16, 0.12, 0.07, 0.95) if on or over else Color(0.06, 0.05, 0.06, 0.95))
		if on:
			Ui.fade_v(ci, r, Color(Ui.GOLD_HI, 0.22), Color(Ui.GOLD_LO, 0.04))
		ci.draw_rect(r, Ui.GOLD if on else (Ui.GOLD_HI if over else Ui.GOLD_LO), false, 2.0)
		Ui.text(ci, Ui.cond_b(), r.get_center().x, r.get_center().y, CLASS_NAMES[i].to_upper(), 19, Ui.GOLD_HI if on or over else Ui.TEXT2, 1, 0.7)
	Ui.text(ci, Ui.cond_b(), W - 30, 48, "%s   KONTOSTUFE %d" % [Saves.title(story.name).to_upper(), tsim.account.level()], 17, Ui.TEXT2, 2, 0.6)

# ---------------------------------------------------------------- geometry

func _slot_rect(i: int) -> Rect2:
	var x0 := W * 0.5 - (3.0 * SLOT_W + 2.0 * 36.0) * 0.5
	return Rect2(x0 + i * (SLOT_W + 36.0), 330, SLOT_W, 450)

func _delete_rect(i: int) -> Rect2:
	var r := _slot_rect(i)
	return Rect2(r.end.x - 30 - 150, r.end.y - 30 - 46, 150, 46)

func _load_rect(i: int, used: bool) -> Rect2:
	var r := _slot_rect(i)
	return Rect2(r.position.x + 30, r.end.y - 30 - 46, r.size.x - 60 - (162.0 if used else 0.0), 46)

func _main_sub(label: String) -> String:
	match label:
		RESUME:
			return RunSave.info(saved)
		"Einstellungen":
			return "Bild, Ton und Effekte"
		CHRONICLE:
			return "Was man sich erzaehlt"
		CREDITS:
			return "Musik, Schriften und ihre Lizenzen"
		"Neues Spiel":
			return "Klasse und Level waehlen"
		"Talente":
			return "Das Talentnetz jeder Klasse - %d Punkte im Konto" % account.points_total()
		"Spielstand wechseln":
			return "%s ist geladen" % Saves.title(story.name)
		TEST:
			return "Bosskampf, freie Szene oder Lauf ab Minute X - nur fuer die Entwicklung"
		REVIEW:
			return "%d offen - Inhalte im Spiel pruefen: Gut oder Nicht gut, mit Kommentar" % Review.count(0)
	return ""

## Rows of the main list: the chosen entry tall with its line, the others smaller (title_main_rows).
func _main_rows() -> Array:
	var n := main_list.size()
	var s := clampi(sel, 0, n - 1)
	var hs := 116.0 if _main_sub(main_list[s]) != "" else 80.0
	var st := minf(60.0, (972.0 - 372.0 - hs) / maxf(1.0, n - 1.0))
	var rows: Array = []
	var y := 372.0
	for i in n:
		var h := hs if i == s else st
		rows.append(Rect2(120, y, 780, h))
		y += h
	return rows

func _class_rect(i: int) -> Rect2:
	return Rect2(120, 330 + i * 112, 820, 100)

func _level_rect(i: int) -> Rect2:
	@warning_ignore("integer_division")
	var act := i / 3
	var x0 := W * 0.5 - (3.0 * LEVEL_W + 72.0) * 0.5
	return Rect2(x0 + act * (LEVEL_W + 36.0), 330 + (i % 3) * 126, LEVEL_W, 112)

## Rows of a list of the title (title_list_rows): x 150, 900 wide, 64 high with a gap of 8, closer when they would
## run into the hints.
func _list_rows(n: int, y: float = 320.0, h: float = 64.0, gap: float = 8.0) -> Array:
	var st := minf(h + gap, (H - 110.0 - y + gap) / maxf(1.0, n))
	var rows: Array = []
	for i in n:
		rows.append(Rect2(150, y + i * st, 900, st - gap))
	return rows

func _back_rect() -> Rect2:
	return Rect2(W - 132 - 150, H - 96, 150, 40)

# ---------------------------------------------------------------- drawing

func _draw() -> void:
	if mode == "talents":
		return
	if mode == "splash":
		_splash()
		return
	_scene_veil(0.55 if mode in ["slots", "class", "levels"] else (0.35 if mode in ["new_confirm", "test"] else (0.5 if mode in ["review", "credits", "chronicle"] else 0.0)))
	match mode:
		"slots":
			_slots()
		"main":
			_main()
		"class":
			_classes()
		"levels":
			_levels()
		"settings":
			_settings()
		"new_confirm":
			_new_confirm()
		"test":
			_test()
		"credits":
			_credits()
		"chronicle":
			_chronicle()
	_note_draw()

## The world dark to the left where the lists stand (title_scene_draw); screens with cards in the middle veil it evenly.
func _scene_veil(veil: float) -> void:
	var ink := INK
	_fade_x(0, 615, Color(ink, 0.9), Color(ink, 0.74))
	_fade_x(615, 1190, Color(ink, 0.74), Color(ink, 0.2))
	_fade_x(1190, W, Color(ink, 0.2), Color(ink, 0.06))
	Ui.fade_v(self, Rect2(0, 0, W, 324), Color(ink, 0.4), Color(ink, 0.0))
	Ui.fade_v(self, Rect2(0, 756, W, 324), Color(ink, 0.0), Color(ink, 0.6))
	if veil > 0.0:
		draw_rect(Rect2(0, 0, W, H), Color(ink, veil * clampf(age / 0.2, 0.0, 1.0)))

func _fade_x(x0: float, x1: float, a: Color, b: Color) -> void:
	draw_polygon(PackedVector2Array([Vector2(x0, 0), Vector2(x1, 0), Vector2(x1, H), Vector2(x0, H)]), PackedColorArray([a, b, b, a]))

## Heading of a title screen: the amber bar, the name, a line under it (title_head).
func _head(title: String, sub: String = "") -> void:
	draw_rect(Rect2(150, 128, 72, 7), Ui.ACCENT)
	Ui.text(self, Ui.serif_b(), 146, 192, title, 64, Ui.TEXT, 0, 0.8)
	if sub != "":
		Ui.text(self, Ui.sans(), 150, 252, sub, 22, Ui.TEXT2, 0, 0.7)

## Key hints at the bottom: [[keys], what they do] (uk_hints).
func _hints(x: float, list: Array) -> float:
	var y := H - 76.0
	for h in list:
		for k in h[0]:
			var kw := maxf(34.0, Ui.text_w(Ui.cond_b(), k, 17) + 18.0)
			var r := Rect2(x, y - 17, kw, 34)
			draw_rect(r, Color(0.08, 0.09, 0.12, 0.9))
			draw_rect(r, Color(Ui.TEXT, 0.35), false, 1.5)
			Ui.text(self, Ui.cond_b(), r.get_center().x, y, k, 17, Ui.TEXT, 1, 0.0)
			x += kw + 6.0
		x += 6.0
		x += Ui.text(self, Ui.sans(), x, y, h[1], 19, Ui.TEXT2, 0, 0.6) + 34.0
	return x

## "Esc Zurueck" at the bottom right; a click on it goes back as well.
func _back_hint() -> void:
	var r := _back_rect()
	var over := r.has_point(Ui.mouse(self))
	if over:
		draw_rect(r.grow(4), Color(Ui.GOLD_HI, 0.08))
	var kr := Rect2(r.position.x, r.get_center().y - 17, 46, 34)
	draw_rect(kr, Color(0.08, 0.09, 0.12, 0.9))
	draw_rect(kr, Color(Ui.TEXT, 0.35), false, 1.5)
	Ui.text(self, Ui.cond_b(), kr.get_center().x, r.get_center().y, "Esc", 17, Ui.TEXT, 1, 0.0)
	Ui.text(self, Ui.sans(), kr.end.x + 12, r.get_center().y, "Zurueck", 19, Ui.GOLD_HI if over else Ui.TEXT2, 0, 0.6)

func _button(r: Rect2, label: String, state: int) -> void:
	# state 0 quiet, 1 under the pointer, 2 the marked one
	var hi := state > 0
	draw_rect(r, Color(0.16, 0.12, 0.07, 0.95) if hi else Color(0.06, 0.05, 0.06, 0.95))
	if hi:
		Ui.fade_v(self, r, Color(Ui.GOLD_HI, 0.3 if state == 1 else 0.18), Color(Ui.GOLD_LO, 0.05))
	draw_rect(r, Ui.GOLD_HI if state == 1 else (Ui.GOLD if state == 2 else Ui.GOLD_LO), false, 2.0)
	Ui.text(self, Ui.serif_b(), r.get_center().x, r.get_center().y, label, 20, Ui.GOLD_HI if hi else Ui.TEXT2, 1, 0.8)

func _chip(right: float, y: float, s: String, col: Color) -> void:
	var w := Ui.text_w(Ui.cond_b(), s, 15) + 20.0
	var r := Rect2(right - w, y, w, 26)
	draw_rect(r, Color(col, 0.16))
	draw_rect(r, Color(col, 0.8), false, 1.5)
	Ui.text(self, Ui.cond_b(), r.get_center().x, r.get_center().y, s, 15, col, 1, 0.0)

## A card: the panel of the kit, the marked one lit and framed in amber.
func _card(r: Rect2, on: bool, over: bool) -> void:
	if on:
		draw_rect(r.grow(7), Color(Ui.ACCENT, 0.12))
	Ui.panel(self, r, Color(0.086, 0.1, 0.137, 0.97) if on else Color(0.059, 0.071, 0.098, 0.9), Ui.GOLD if on else (Ui.GOLD_LO.lightened(0.2) if over else Ui.GOLD_LO), 1.0 if on else 0.0)

func _splash() -> void:
	var a := clampf(splash / 0.5, 0.0, 1.0)
	draw_rect(Rect2(0, 0, W, H), INK)
	draw_rect(Rect2(924, 374, 72, 7), Color(Ui.ACCENT, a))
	Ui.text(self, Ui.serif_b(), W * 0.5, 470, "FIRSTGAME", 132, Color(Ui.TEXT, a), 1, 0.0)
	var k := 1.0 if built else clampf(splash / SPLASH_MIN, 0.0, 0.9)
	draw_rect(Rect2(750, 640, 420, 6), Color(1, 1, 1, 0.12 * a))
	draw_rect(Rect2(750, 640, maxf(6.0, 420.0 * k), 6), Color(Ui.ACCENT, a))
	Ui.text(self, Ui.sans(), W * 0.5, 692, "Weiter mit einer Taste" if built and splash >= SPLASH_MIN else "Lade ...", 20, Color(Ui.TEXT2, a), 1, 0.0)

## A list of the title with a value on the right (title_list_draw): the marked row lit with its amber bar.
func _list(labels: Array, values: Array) -> void:
	var rows := _list_rows(labels.size())
	var mouse := Ui.mouse(self)
	for i in labels.size():
		var r: Rect2 = rows[i]
		var on := i == sel
		var over := r.has_point(mouse)
		# plain rows with a thin line (uk_panel), no corner marks: the rows stand close together
		if on:
			draw_rect(r, Color(Color("1A1E27"), 0.92))
			draw_rect(r, Color(1, 1, 1, 0.08))
			draw_rect(r, Color(1, 1, 1, 0.16), false, 1.0)
			draw_rect(Rect2(r.position.x, r.position.y + 12, 6, r.size.y - 24), Ui.ACCENT)
		else:
			draw_rect(r, Color(Color("0F1219"), 0.9 if over else 0.78))
			draw_rect(r, Color(1, 1, 1, 0.16 if over else 0.07), false, 1.0)
		if String(labels[i]) == CONFIRM[0]:          # throwing a run away is marked as such
			draw_rect(r, Color(0.82, 0.22, 0.18, 0.16))
			draw_rect(r, Color(0.82, 0.22, 0.18, 0.8), false, 1.0)
		var cy := r.get_center().y
		Ui.text(self, Ui.cond_b(), r.position.x + 32, cy, String(labels[i]).to_upper(), 24, Color(Ui.TEXT, 1.0 if on else 0.8), 0, 0.6)
		var v := String(values[i]).to_upper()
		if v != "":
			var vw := Ui.text(self, Ui.cond_b(), r.end.x - 30, cy, v, 22, Ui.ACCENT if on else Ui.TEXT2, 2, 0.6)
			if on:
				var ax := r.end.x - 30 - vw - 22
				draw_colored_polygon(PackedVector2Array([Vector2(ax - 6, cy - 9), Vector2(ax + 5, cy), Vector2(ax - 6, cy + 9)]), Color(Ui.ACCENT, 0.8))

## The settings (title_settings_draw): the one list of Settings and the way back; Enter, a click or the right arrow
## turns a row on to its next value.
func _settings() -> void:
	_head("EINSTELLUNGEN", "Gilt fuer alle Spielstaende.")
	var labels: Array = []
	var values: Array = []
	for r in Settings.rows():
		labels.append(r[0])
		values.append(r[1])
	labels.append("Zurueck zum Titel")
	values.append("")
	_list(labels, values)
	_hints(132, [[["^", "v"], "Waehlen"], [["Enter"], "Aendern"]])
	_back_hint()

func _credits_back_rect() -> Rect2:
	return Rect2(W * 0.5 - 170, H - 150, 340, 52)

## Musik und Lizenzen (title_credits_draw): the eight pieces of Kevin MacLeod with the line his licence asks for, under
## them our own pieces (Music.OWN), and the fonts under the SIL Open Font License; Esc, Enter or the button go back.
func _credits() -> void:
	_head("MUSIK UND LIZENZEN")
	var x0 := 150.0
	var y0 := 300.0
	var cw := (1620.0 - 90.0) * 0.5
	var card := Rect2(x0, y0, 1620, H - 150 - 36 - y0)
	Ui.panel(self, card, Color(0.059, 0.071, 0.098, 0.82), Ui.GOLD_LO)
	Ui.text(self, Ui.cond_b(), x0 + 30, y0 + 32, "MUSIK - KEVIN MACLEOD (INCOMPETECH.COM)", 17, Ui.ACCENT, 0, 0.0)
	for i in Music.CREDITS.size():
		var y := y0 + 66 + i * 40
		draw_rect(Rect2(x0 + 30, y, cw, 1), Color(1, 1, 1, 0.07))
		Ui.text(self, Ui.sans(), x0 + 30, y + 21, Music.CREDITS[i][0], 19, Ui.MUTED, 0, 0.0)
		Ui.text(self, Ui.sans_b(), x0 + 30 + cw * 0.42, y + 21, "\"%s\"" % Music.CREDITS[i][1], 19, Ui.TEXT, 0, 0.0)
	var oy := _para(x0 + 30, y0 + 66 + Music.CREDITS.size() * 40 + 22, Music.CREDIT_LINE, cw) + 22.0
	Ui.text(self, Ui.cond_b(), x0 + 30, oy, "EIGENE MUSIK", 17, Ui.ACCENT, 0, 0.0)
	for i in Music.OWN.size():
		var y := oy + 20 + i * 40
		draw_rect(Rect2(x0 + 30, y, cw, 1), Color(1, 1, 1, 0.07))
		Ui.text(self, Ui.sans(), x0 + 30, y + 21, Music.OWN[i][0], 19, Ui.MUTED, 0, 0.0)
		Ui.text(self, Ui.sans_b(), x0 + 30 + cw * 0.42, y + 21, "Eigenes Stueck", 19, Ui.TEXT, 0, 0.0)
	_para(x0 + 30, oy + 20 + Music.OWN.size() * 40 + 22, Music.OWN_LINE, cw)
	var fx := x0 + 60 + cw
	Ui.text(self, Ui.cond_b(), fx, y0 + 32, "SCHRIFTEN - SIL OPEN FONT LICENSE 1.1", 17, Ui.ACCENT, 0, 0.0)
	for i in FONTS.size():
		var y := y0 + 66 + i * 40
		draw_rect(Rect2(fx, y, cw, 1), Color(1, 1, 1, 0.07))
		Ui.text(self, Ui.sans_b(), fx, y + 21, FONTS[i][0], 19, Ui.TEXT, 0, 0.0)
		Ui.text(self, Ui.sans(), fx + cw, y + 21, FONTS[i][1], 19, Ui.MUTED, 2, 0.0)
	_para(fx, y0 + 66 + FONTS.size() * 40 + 22, "Die Schriften liegen mit ihren Lizenztexten unter assets/fonts und duerfen frei genutzt und weitergegeben werden.", cw)
	var b := _credits_back_rect()
	_button(b, "ZURUECK", 1 if b.has_point(Ui.mouse(self)) else 2)

## The chronicle (Chronicle): what this save game has found of the story.
func _chronicle() -> void:
	_head("CHRONIK")
	var r := Rect2(132, 262, 1656, 704)
	Ui.panel(self, r, Color(0.059, 0.071, 0.098, 0.94), Ui.GOLD_LO)
	chronicle.draw(self, r, story)
	_hints(132, [[["^", "v"], "Blaettern"]])
	_back_hint()

## A paragraph in lines of the width w; returns the y under its last line.
func _para(x: float, y: float, s: String, w: float) -> float:
	for line in TalentWindow.wrap_text(Ui.sans(), s, 17, w):
		Ui.text(self, Ui.sans(), x, y, line, 17, Ui.MUTED, 0, 0.0)
		y += 24.0
	return y

## "Neues Spiel" while a run is kept (title_new_confirm_draw): what would be lost, then drop it or go back.
func _new_confirm() -> void:
	_head("NEUES SPIEL", "Ein neues Spiel ersetzt den gespeicherten Lauf:")
	Ui.text(self, Ui.sans_b(), 150, 290, RunSave.info(saved), 22, Ui.ACCENT, 0, 0.7)
	_list(CONFIRM, ["", ""])
	_hints(132, [[["^", "v"], "Waehlen"], [["Enter"], "Bestaetigen"]])
	_back_hint()

func _slots() -> void:
	_head("SPIELSTAND WAEHLEN", "Gespeichert wird automatisch.")
	var mouse := Ui.mouse(self)
	for i in Saves.SLOTS:
		var r := _slot_rect(i)
		var info: Dictionary = peeks[i]
		var on := i == sel
		_card(r, on, r.has_point(mouse))
		Ui.text(self, Ui.cond_b(), r.position.x + 30, r.position.y + 38, Saves.title(info["name"], i + 1).to_upper(), 17, Ui.ACCENT if on else Ui.MUTED, 0, 0.0)
		if info["exists"]:
			Ui.text(self, Ui.serif_b(), r.position.x + 30, r.position.y + 92, "KONTOSTUFE %d" % int(info["level"]), 38, Ui.TEXT, 0, 0.7)
			var rows := [["Laeufe", str(info["runs"])], ["Spielzeit", Account.time_text(info["seconds"])],
				["Level geschafft", "%d / %d" % [int(info["cleared"]), Campaign.count()]], ["Zuletzt", "-" if info["last"] == "" else String(info["last"])]]
			for k in rows.size():
				var ry: float = r.position.y + 140 + k * 46
				draw_rect(Rect2(r.position.x + 30, ry, r.size.x - 60, 1), Color(1, 1, 1, 0.07))
				Ui.text(self, Ui.sans(), r.position.x + 30, ry + 24, rows[k][0], 18, Ui.MUTED, 0, 0.0)
				Ui.text(self, Ui.sans_b(), r.end.x - 30, ry + 24, rows[k][1], 18, Ui.TEXT, 2, 0.0)
			var d := _delete_rect(i)
			if confirm == i:
				draw_rect(d, Ui.HP)
				Ui.text(self, Ui.serif_b(), d.get_center().x, d.get_center().y, "WIRKLICH?", 18, Color.WHITE, 1, 0.0)
				Ui.text(self, Ui.sans(), r.position.x + 30, r.end.y - 104, "Nochmal druecken loescht ihn.", 17, Ui.HP, 0, 0.0)
			else:
				_button(d, "LOESCHEN", 1 if d.has_point(mouse) else 0)
		else:
			Ui.text(self, Ui.serif_b(), r.get_center().x, r.position.y + 210, "LEER", 46, Color(Ui.TEXT, 0.45), 1, 0.0)
			Ui.text(self, Ui.sans(), r.get_center().x, r.position.y + 262, "Neues Spiel beginnen", 20, Ui.TEXT2, 1, 0.0)
		var b := _load_rect(i, info["exists"])
		_button(b, "LADEN" if info["exists"] else "NEU", 2 if on else (1 if b.has_point(mouse) else 0))
	_hints(132, [[["<", ">"], "Waehlen"], [["Enter"], "Laden"], [["Entf"], "Loeschen"]])
	if chosen and Saves.exists(Saves.slot):
		_back_hint()

func _main() -> void:
	var rows := _main_rows()
	var mouse := Ui.mouse(self)
	draw_rect(Rect2(150, 128, 72, 7), Ui.ACCENT)
	Ui.text(self, Ui.serif_b(), 142, 232, "FIRSTGAME", 120, Ui.TEXT, 0, 0.6)
	for i in main_list.size():
		var r: Rect2 = rows[i]
		var label: String = main_list[i]
		if i == sel:
			var sub := _main_sub(label)
			draw_rect(Rect2(120, r.position.y + 4, 6, 82.0 if sub != "" else 50.0), Ui.ACCENT)
			Ui.text(self, Ui.serif_b(), 150, r.position.y + 36, label.to_upper(), 50, Ui.TEXT, 0, 0.8)
			if sub != "":
				Ui.text(self, Ui.sans(), 152, r.position.y + 84, sub, 21, Color("D7DCE5"), 0, 0.7)
		else:
			Ui.text(self, Ui.serif_b(), 150, r.position.y + 30, label.to_upper(), 32, Color(Ui.TEXT, 0.85 if r.has_point(mouse) else 0.6), 0, 0.7)
	_account_card()
	_hints(132, [[["^", "v"], "Waehlen"], [["Enter"], "Bestaetigen"]])

## The account at the bottom right: save game, runs and time, account level with its bar, the element stock.
func _account_card() -> void:
	var r := Rect2(W - 48 - 450, H - 48 - 212, 450, 212)
	Ui.panel(self, r, Color(0.059, 0.071, 0.098, 0.86), Ui.GOLD_LO)
	var x0 := r.position.x
	var y0 := r.position.y
	var p := Account.progress_of(account.xp)
	Ui.text(self, Ui.cond_b(), x0 + 26, y0 + 32, Saves.title(story.name).to_upper(), 16, Ui.ACCENT, 0, 0.0)
	Ui.text(self, Ui.cond_b(), r.end.x - 26, y0 + 32, ("%d LAEUFE - %s" % [account.runs, Account.time_text(account.seconds)]).to_upper(), 16, Ui.MUTED, 2, 0.0)
	Ui.text(self, Ui.serif_b(), x0 + 26, y0 + 74, "KONTOSTUFE %d" % int(p[0]), 32, Ui.TEXT, 0, 0.6)
	Ui.text(self, Ui.sans(), r.end.x - 26, y0 + 76, "%d / %d EP" % [int(p[1]), int(p[2])], 17, Ui.MUTED, 2, 0.0)
	var bar := Rect2(x0 + 26, y0 + 104, r.size.x - 52, 6)
	draw_rect(bar, Color(1, 1, 1, 0.1))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(float(p[1]) / maxf(1.0, float(p[2])), 0.0, 1.0), bar.size.y)), Ui.ACCENT)
	for e in ElementBank.COUNT:
		var cx := x0 + 54 + e * (r.size.x - 108) / (ElementBank.COUNT - 1)
		var v := bank.stock[e]
		Ui.element_gem(self, cx, y0 + 144, 13.0, e, v > 0.0)
		Ui.text(self, Ui.cond_b(), cx, y0 + 180, str(int(v)) if v > 0.0 else "-", 17, Color(Ui.TEXT, 1.0 if v > 0.0 else 0.55), 1, 0.0)

func _classes() -> void:
	_head("KLASSE WAEHLEN", "Neues Spiel - zuerst die Klasse, danach das Level.")
	var mouse := Ui.mouse(self)
	for i in CLASSES.size():
		var r := _class_rect(i)
		var on := i == sel
		if on:
			draw_rect(r, Color(1, 1, 1, 0.07))
			draw_rect(r, Color(1, 1, 1, 0.12), false, 1.0)
			draw_rect(Rect2(r.position.x, r.position.y + 14, 6, r.size.y - 28), Ui.ACCENT)
		elif r.has_point(mouse):
			draw_rect(r, Color(1, 1, 1, 0.04))
		Ui.text(self, Ui.serif_b(), r.position.x + 36, r.position.y + 38, CLASS_NAMES[i].to_upper(), 38, Color(Ui.TEXT, 1.0 if on else 0.7), 0, 0.7)
		Ui.text(self, Ui.sans(), r.position.x + 38, r.position.y + 76, CLASS_TEXT[i], 19, Color("D7DCE5") if on else Ui.MUTED, 0, 0.6)
	# the card of the chosen class with her figure at rest
	var c := Rect2(1080, 300, 620, 590)
	Ui.panel(self, c, Color(0.059, 0.071, 0.098, 0.9), Ui.GOLD_LO)
	Ui.fade_v(self, Rect2(c.position + Vector2(1, 1), Vector2(c.size.x - 2, 300)), Color(Ui.ACCENT, 0.1), Color(Ui.ACCENT, 0.0))
	Ui.text(self, Ui.cond_b(), c.position.x + 30, c.position.y + 38, CLASS_NAMES[sel].to_upper(), 17, Ui.ACCENT, 0, 0.0)
	_figure(CLASSES[sel], c.get_center().x, c.position.y + 500)
	Ui.text(self, Ui.book(), c.get_center().x, c.end.y - 38, Story.class_text(CLASSES[sel]), 25, Chronicle.INK, 1, 0.6)
	_hints(132, [[["^", "v"], "Klasse"], [["Enter"], "Weiter"]])
	_back_hint()

## A class figure at rest, looking at the player (the first pictures of idle_down of its atlas).
func _figure(k: String, x: float, foot: float) -> void:
	Ui.figure(self, k, x, foot, time)

func _levels() -> void:
	_head("LEVEL WAEHLEN", "Drei Akte mit je drei Leveln. Der Endboss eines Levels oeffnet das naechste.")
	var mouse := Ui.mouse(self)
	for a in 3:
		var r0 := _level_rect(a * 3)
		Ui.text(self, Ui.cond_b(), r0.position.x + 2, r0.position.y - 20, "AKT %d" % (a + 1), 17, Ui.MUTED, 0, 0.0)
	for i in Campaign.count():
		var r := _level_rect(i)
		var d := Campaign.level(i)
		var open := account.unlocked(i)
		var done := i < account.cleared
		var fa := 1.0 if open else 0.45
		_card(r, i == sel, r.has_point(mouse))
		Ui.text(self, Ui.serif_b(), r.position.x + 24, r.position.y + 36, "LEVEL %d" % int(d["stage"]), 28, Color(Ui.TEXT, fa), 0, 0.6)
		var st := "GESCHAFFT" if done else ("FREI" if open else "GESPERRT")
		_chip(r.end.x - 20, r.position.y + 18, st, Ui.UP if done else (Ui.ACCENT if open else Ui.MUTED))
		Ui.text(self, Ui.sans(), r.position.x + 24, r.position.y + 70, d["world_name"], 19, Color(Ui.TEXT2, fa), 0, 0.0)
		Ui.text(self, Ui.sans(), r.position.x + 24, r.position.y + 94, "Gegner x%s Leben, x%s Schaden" % [_num(d["hp"]), _num(d["dmg"])], 15, Color(Ui.MUTED, fa), 0, 0.0)
		var main: Array = d["main"]
		for e in main.size():
			Ui.element_gem(self, r.end.x - 30 - e * 26, r.position.y + 92, 9.0, main[e], open)
	# the chosen level
	var d := Campaign.level(sel)
	var r0 := _level_rect(0)
	var p := Rect2(r0.position.x, r0.position.y + 3 * 126 + 20, 3 * LEVEL_W + 72, H - 96 - (r0.position.y + 3 * 126 + 20))
	Ui.panel(self, p, Color(0.059, 0.071, 0.098, 0.9), Ui.GOLD_LO)
	var tx := p.position.x + 30
	if d["preview"] != "":
		var tex := Ui.tex(d["preview"])
		var ih := p.size.y - 36
		var iw := tex.get_width() * ih / tex.get_height()
		var ir := Rect2(p.position.x + 18, p.position.y + 18, iw, ih)
		draw_texture_rect(tex, ir, false)
		draw_rect(ir, Color(Ui.GOLD_LO, 0.8), false, 1.5)
		tx = ir.end.x + 28
	Ui.text(self, Ui.cond_b(), tx, p.position.y + 34, String(d["label"]).to_upper(), 17, Ui.ACCENT, 0, 0.0)
	Ui.text(self, Ui.serif_b(), tx, p.position.y + 74, String(d["world_name"]).to_upper(), 34, Ui.TEXT, 0, 0.6)
	var line: String = d["desc"] + " 30 Minuten, drei Hauptbosse; der Endboss oeffnet das naechste Level." if account.unlocked(sel) \
		else d["desc"] + " Gesperrt, bis der Endboss von %s besiegt ist. Betreten geht trotzdem; der Fortschritt zaehlt erst, wenn es frei ist." % Campaign.level(sel - 1)["label"]
	draw_multiline_string(Ui.sans(), Vector2(tx, p.position.y + 122), line, HORIZONTAL_ALIGNMENT_LEFT, p.end.x - tx - 30, 19, 4, Ui.TEXT2)
	_hints(132, [[["^", "v", "<", ">"], "Waehlen"], [["Enter"], "Starten"]])
	_back_hint()

## A factor as the level choice writes it: two places, a comma.
static func _num(v: float) -> String:
	return ("%.2f" % v).replace(".", ",")

func _note_draw() -> void:
	if note_t <= 0.0 or note == "":
		return
	var a := minf(1.0, note_t)
	var w := Ui.text_w(Ui.sans(), note, 20) + 56.0
	var r := Rect2(W * 0.5 - w * 0.5, H - 150, w, 46)
	draw_rect(r, Color(0.059, 0.071, 0.098, 0.94 * a))
	draw_rect(r, Color(Ui.ACCENT, 0.5 * a), false, 1.5)
	Ui.text(self, Ui.sans(), W * 0.5, r.get_center().y, note, 20, Color(Ui.TEXT, a), 1, 0.0)
