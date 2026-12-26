class_name TitleMenu
extends Control
## The screens of the title: once per program start the name of the game while the world behind builds (splash), then
## the three save games (slots: load, new, delete after a second press), the main list (main: Spiel fortsetzen while a run
## is kept, new game, talents, the chronicle of the story; smaller below settings, Musik und Lizenzen, the save games,
## quit), the world map (levels: the heroine walks from level to level on a round world that turns under her, WorldGlobe;
## beside it the place she stands at and both heroines, each on her own way, user 26.12.2026), the settings, the talent net of either class
## and the test mode (TestMenu). Every heroine goes the campaign
## for herself and has a kept run of her own (Account.use, Saves.run_read): on the map it goes on where she left it, and a
## level that would cost it asks first (new_confirm).
## Keys: arrows or WASD, Enter or Space confirm, Esc back, Del deletes a save game, Q and E the class; the mouse marks
## and clicks. The look is the kit of Ui (metal, slate, gold for what is chosen). Everything is drawn in picture points
## of 1920 x 1080; the rectangles come from the same functions for drawing and for the pointer.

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
const CLASS_TEXT := ["Nodachi. Schnitt, Stich und Faecher.", "Sternenstab. Eine Folge aus vier Angriffen."]
const MAIN := ["Neues Spiel", "Talente", CHRONICLE, "Einstellungen", "Musik und Lizenzen", "Spielstand wechseln", "Beenden"]
const CHRONICLE := "Chronik"        # the sentences of the story the save game has found
const CREDITS := "Musik und Lizenzen"   # the music and the fonts with their licences (title_credits_draw, K74)
const FONTS := [["Barlow, Barlow Condensed", "Jeremy Tribby"], ["Cinzel", "Natanael Gama"], ["Alegreya, Alegreya Sans", "Huerta Tipografica"]]
const RESUME := "Spiel fortsetzen"   # first while the save game keeps a run (RunSave)
const CONFIRM := ["Gespeicherten Lauf verwerfen", "Zurueck"]
const TEST := "Testmodus"         # the last entry while TestMenu.ENABLED (boss_test_enabled)
const TEST_X := 150.0             # the rows of the test mode and the card beside them
const TEST_W := 1040.0
const TEST_Y := 290.0
const SLOT_W := 440.0
const FIRST := [RESUME, "Neues Spiel", "Talente", CHRONICLE]   # the large entries of the main list; the others stand small below
const MAP_W := 1440.0             # the world map; the window of the level beside it
## The places between the levels (user 26.12.2026): on the map she can stop at each. Behind level i lies STOPS[i]; those
## that are built stand in Campaign.INTERS, with their own name.
const STOPS := ["Die Lichtung im Moor", "Der Hof ueber der Zisterne", "Die Koralleninsel", "Der Turm ueber den Wolken", "Der Krater", "Die Sonnenscheibe"]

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
var saved := {}                   # the kept run the page speaks of: the last one played, on the map the heroine's
var runs := {}                    # class -> her kept run
var pending := 0                  # the place whose level would cost her kept run (new_confirm)
var account := Account.new()      # the account of the save game in play (its card on the main list)
var bank := ElementBank.new()
var story := Story.new()          # what the save game in play has found of the story, and its name
var chronicle := Chronicle.new()
var tsim: Sim                     # the talents of a class over the title: its own Sim (talents, account, element account)
var talent_win: TalentWindow
var tabs := Layer.new()           # the class tabs above the talent window
var globe: WorldGlobe             # the round world of the level choice, built while the menus stand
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
	if booted:
		# back from a run: straight to the main list of the save game in play
		_go("main" if chosen and Saves.exists(Saves.slot) else "slots")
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
	_go("levels" if m == "class" else m, s)
	if ask:
		confirm = s

func _go(m: String, s: int = 0) -> void:
	mode = m
	sel = s
	age = 0.0
	confirm = -1
	_hover = -1
	if m == "slots":
		_left.clear()
		peeks.clear()
		for n in range(1, Saves.SLOTS + 1):
			peeks.append(Saves.peek(n))
	if m == "main" or m == "levels":
		account.load_from(Saves.read(Saves.ACCOUNT))
		account.use(CLASSES[klass])
		bank.load_from(Saves.read(Saves.ELEMENTS))
		for k in CLASSES:
			runs[k] = Saves.run_read(Saves.slot, k)
	if m == "main" or m == "chronicle":
		story.load_from(Saves.read(Saves.STORY))
	if m == "new_confirm":
		saved = Saves.run_read(Saves.slot, CLASSES[klass])
	if m == "main":
		saved = Saves.run_read()
		main_list = ([RESUME] if not saved.is_empty() else []) + MAIN + ([TEST] if TestMenu.ENABLED else [])
	if m == "test":
		TestMenu.seed_fresh = true
	if globe != null:
		globe.render_target_update_mode = SubViewport.UPDATE_ALWAYS if m == "levels" else SubViewport.UPDATE_DISABLED
		if m == "levels":
			_enter_map()

## The map opens on the marked level: she stands there.
func _enter_map() -> void:
	globe.klass = CLASSES[klass]
	globe.open(account.cleared)
	for k in CLASSES:
		globe.others[k] = _place_of(k)
	globe.stand(sel)

## Where a heroine stands on the map: where she was left, else at the place of her last run (Account.place_of). Every
## heroine goes the way for herself (user 26.12.2026).
static var _left := {}
func _place_of(k: String) -> int:
	if _left.has(k):
		return _left[k]
	var P := account.place_of(k)
	return _node(P["level"], P["beyond"])

## The places in their order: every level, and behind the first ones a stop.
static func places() -> Array:
	var out: Array = []
	for i in Campaign.count():
		out.append({"level": i, "stop": false})
		if i < STOPS.size():
			out.append({"level": i, "stop": true})
	return out

static func _node(level: int, beyond: bool = false) -> int:
	var P := places()
	for i in P.size():
		if P[i]["level"] == level and P[i]["stop"] == beyond:
			return i
	return 0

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
	_globe_step(dt)
	var mp := Ui.mouse(self)
	if mode == "test" and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_test_slide(mp)                    # the start minute follows the pointer while it drags on the slider
	if mode != "talents" and mp != _mouse:
		_mouse = mp
		var h := _at(mp)
		if h != _hover:
			_hover = h
			if h >= 0 and h != sel and mode != "levels":      # on the map a click sends her, not the pointer
				sel = h
				TestMenu.seed_fresh = true
				if mode == "slots":
					confirm = -1
				audio.play("ui_hover", 0.4)
	queue_redraw()
	tabs.queue_redraw()

## The round world: made once the world behind stands, built on in every menu, walked on the map.
func _globe_step(dt: float) -> void:
	if not built or not is_inside_tree():
		return
	if globe == null:
		globe = WorldGlobe.new()
		add_child(globe)
		if mode == "levels":
			_go("levels", sel)
		return
	globe.build(5.0 if mode != "levels" else 14.0)
	if mode == "levels":
		globe.klass = CLASSES[klass]
		globe.step(minf(dt, 0.05))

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
			_move(1 if mode == "levels" else -1)
		KEY_DOWN, KEY_S:
			_move(-1 if mode == "levels" else 1)
		KEY_LEFT, KEY_A:
			_move(-1 if mode in ["slots", "levels"] else 0)
		KEY_RIGHT, KEY_D:
			if mode == "settings" and sel < Settings.count():
				_activate(sel)               # a setting goes on to its next value
			else:
				_move(1 if mode in ["slots", "levels"] else 0)
		KEY_Q, KEY_E, KEY_TAB:
			if mode == "levels":
				_choose_class(1 - klass)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_activate(sel)
		KEY_N:
			if mode == "levels" and _waits_anew(sel):
				_anew()
		KEY_DELETE:
			if mode == "slots":
				_delete(sel)
		KEY_ESCAPE:
			_back()
	sel = clampi(sel, 0, maxi(0, _count() - 1))   # the count of the screen it is on now (Enter may have changed it)

func _move(d: int) -> void:
	if d == 0:
		return
	var n := _count()
	var was := sel
	sel = clampi(sel + d, 0, n - 1) if mode == "levels" else (sel + d + n) % n
	if mode == "slots":
		confirm = -1
	if sel != was:
		TestMenu.seed_fresh = true
		audio.play("ui_hover", 0.4)
		_send_her()

## On the map: she walks to the marked level.
func _send_her() -> void:
	_left[CLASSES[klass]] = sel
	if mode == "levels" and globe != null:
		globe.walk(sel)

## Films of the world map (title_walk=): a place to walk to, or "q" for the other heroine.
func film_step(what: String) -> void:
	if what == "q":
		_choose_class(1 - klass)
	else:
		sel = int(what)
		_send_her()

## The other heroine takes over, where she stands.
func _choose_class(k: int) -> void:
	if k == klass:
		return
	_left[CLASSES[klass]] = sel
	klass = k
	account.use(CLASSES[k])
	sel = _place_of(CLASSES[k])
	audio.play("ui_click", 0.8)
	if globe != null:
		globe.open(account.cleared)
		for c in CLASSES:
			globe.others[c] = _place_of(c)
		globe.take(CLASSES[k], sel)

## A click on the map: a class, the button, a level (she walks there; a second click on it enters it).
func _click_map(p: Vector2) -> void:
	for i in CLASSES.size():
		if _class_rect(i).has_point(p):
			_choose_class(i)
			return
	if _waits_anew(sel) and _anew_rect().has_point(p):
		_anew()
		return
	if _enter_rect().has_point(p):
		_activate(sel)
		return
	var i := _at(p)
	if i == sel and globe != null and not globe.moving():
		_activate(sel)
	elif i >= 0:
		sel = i
		audio.play("ui_click", 0.8)
		_send_her()

func _click(p: Vector2) -> void:
	if mode not in ["main", "slots", "credits"] and _back_rect().has_point(p):
		_back()
		return
	if mode == "levels":
		_click_map(p)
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
		"new_confirm":
			audio.play("ui_back", 0.8)
			_go("levels", pending)
		"levels":
			audio.play("ui_back", 0.8)
			_go_main("Neues Spiel")
		"settings":
			audio.play("ui_back", 0.8)
			_go_main("Einstellungen")
		"test":
			audio.play("ui_back", 0.8)
			_go_main(TEST)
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
					_go("levels", _place_of(CLASSES[klass]))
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
		"new_confirm":
			audio.play("ui_click", 0.8)
			if i == 0:
				Saves.run_delete(Saves.slot, CLASSES[klass])
				_start(pending)
			else:
				_go("levels", pending)
		"levels":
			if _waits(i):                  # her kept run goes on
				_left.clear()
				resume_run.emit(runs[CLASSES[klass]])
			elif places()[i]["stop"]:
				audio.play("ui_back", 0.8)
				_note(_stop_text(i))
			elif (runs[CLASSES[klass]] as Dictionary).is_empty():
				_start(i)
			else:
				_anew()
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

## Every level can be entered (user 24.12.2026); a locked one keeps its mark and moves nothing in the campaign
## (Account.clear_level).
func _start(i: int) -> void:
	_left.clear()                          # after the run she stands where it was
	start_run.emit(CLASSES[klass], places()[i]["level"])

## Her kept run waits at place i: at its level, or in the Zwischenlevel behind it.
func _waits(i: int) -> bool:
	var S: Dictionary = runs.get(CLASSES[klass], {})
	var P: Dictionary = places()[i]
	return not S.is_empty() and int(S["lvl"]) == P["level"] and bool(S.get("inter", false)) == P["stop"]

## There the level can also begin anew; a Zwischenlevel belongs to the build that won the level.
func _waits_anew(i: int) -> bool:
	return _waits(i) and not places()[i]["stop"]

## The marked level from its beginning, which costs her kept run: ask first.
func _anew() -> void:
	audio.play("ui_click", 0.8)
	pending = sel
	_go("new_confirm", 1)

## How it stands with the Zwischenlevel at place i for her (Campaign.journey): "" it is not built yet.
func _stop_state(i: int) -> String:
	for J in Campaign.journey(account, CLASSES[klass], runs.get(CLASSES[klass], {})):
		if J["kind"] == "inter" and J["level"] == places()[i]["level"]:
			return J["state"]
	return ""

func _stop_text(i: int) -> String:
	match _stop_state(i):
		"":
			return "Kommt noch. Bis dahin geht es hier nur vorbei."
		"ready":
			return "Dein Build aus dem letzten Sieg wartet hier."
	return "Nach einem Sieg im Level davor kommst du mit deinem Build hierher."

## Spiel fortsetzen (run_resume_start): the kept run goes on in its level and class.
func _resume() -> void:
	var S := Saves.run_read()
	if S.is_empty():
		_note("Kein gespeicherter Lauf")
		_go("main", 0)
		return
	_left.clear()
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
		"levels":
			return places().size()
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
			"settings", "new_confirm":
				r = _list_rows(_count())[i]
			"test":
				r = _test_rows(_count())[i]
			"credits":
				r = _credits_back_rect()
		if r.has_point(p):
			return i
	if mode == "levels" and globe != null and p.x < MAP_W:      # the places in the world itself
		for i in _count():
			if _place_seen(i).distance_to(p) < 46.0:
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
	_head("Testmodus", "Kein Spielstand aendert sich.")
	var list := TestMenu.rows()
	var rows := _test_rows(list.size())
	var mouse := Ui.mouse(self)
	for i in list.size():
		var r: Rect2 = rows[i]
		var on := i == sel
		var over := r.has_point(mouse)
		var kind: String = list[i][2]
		draw_rect(r, Color(INK, 0.5))
		Ui.field(self, r, 0.6 if on else (0.3 if over else 0.0))
		if on:
			draw_rect(Rect2(r.position, Vector2(4, r.size.y)), Ui.GOLD)
		var cy := r.get_center().y
		var lc := Ui.GOLD_HI if kind == "go" else (Color.WHITE if on else Ui.TEXT)
		Ui.text(self, Ui.sans_b(), r.position.x + 24, cy, String(list[i][0]), 21, lc, 0, 0.5)
		var v := String(list[i][1])
		if kind == "minute":
			_test_slider(r, int(TestMenu.cfg["run_minute"]), on)
		elif kind == "seed" and on:
			var caret := "_" if fmod(time, 1.0) < 0.55 else " "
			var sv := (v if TestMenu.seed_fresh else TestMenu.seed_text) + caret
			Ui.text(self, Ui.sans_b(), r.end.x - 30, cy, sv, 20, Ui.ACCENT, 2, 0.6)
			Ui.text(self, Ui.sans(), r.end.x - 190, cy, "Ziffern tippen, R neu", 17, Ui.MUTED, 2, 0.0)
		elif v != "":
			var vx := r.end.x - (52.0 if on and kind == "pick" else 30.0)
			var vw := Ui.text(self, Ui.sans_b(), vx, cy, v, 20, Ui.ACCENT if on else Ui.TEXT2, 2, 0.6)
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
	Ui.text(self, Ui.sans_b(), r.end.x - 30, r.get_center().y, "Minute %d" % m, 20, Ui.ACCENT if on else Ui.TEXT2, 2, 0.6)

## The card beside the rows (TestMenu.info): headings in amber, the lines under them, an empty line a gap.
func _test_card(r: Rect2) -> void:
	var lines := TestMenu.info()
	var h := 40.0
	for line in lines:
		h += 14.0 if String(line) == "" else 34.0
	var box := Rect2(r.position, Vector2(r.size.x, h))
	Ui.slate(self, box)
	Ui.metal(self, box, "s")
	var y := r.position.y + 38
	for line in lines:
		var t := String(line)
		if t == "":
			y += 14
			continue
		if t == t.to_upper() and not t[0].is_valid_int():
			Ui.text(self, Ui.cond_b(), r.position.x + 26, y, t, 18, Ui.GOLD, 0, 0.0)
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
		if on:
			Ui.fade_v(ci, r, Color("E9C678"), Color("B0823C"))
		else:
			Ui.field(ci, r, 0.55 if over else 0.0)
		Ui.text(ci, Ui.cond_b(), r.get_center().x, r.get_center().y, CLASS_NAMES[i].to_upper(), 19, Color("17100A") if on else (Color.WHITE if over else Ui.TEXT2), 1, 0.0 if on else 0.5)
	Ui.text(ci, Ui.sans(), W - 40, 48, "%s  ·  Kontostufe %d" % [Saves.title(story.name), tsim.account.level()], 19, Ui.TEXT2, 2, 0.6)

# ---------------------------------------------------------------- geometry

func _slot_rect(i: int) -> Rect2:
	var x0 := W * 0.5 - (3.0 * SLOT_W + 2.0 * 60.0) * 0.5
	return Rect2(x0 + i * (SLOT_W + 60.0), 330, SLOT_W, 470)

func _delete_rect(i: int) -> Rect2:
	var r := _slot_rect(i)
	return Rect2(r.end.x - 34 - 128, r.end.y - 34 - 50, 128, 50)

func _load_rect(i: int, used: bool) -> Rect2:
	var r := _slot_rect(i)
	return Rect2(r.position.x + 34, r.end.y - 34 - 50, r.size.x - 68 - (142.0 if used else 0.0), 50)

func _main_sub(label: String) -> String:
	match label:
		RESUME:
			return RunSave.info(saved)
		"Einstellungen":
			return "Bild und Ton"
		CHRONICLE:
			return ""
		CREDITS:
			return "Musik und Schriften"
		"Neues Spiel":
			return "Ort und Klasse waehlen"
		"Talente":
			return "%d Punkte im Konto" % account.points_total()
		"Spielstand wechseln":
			return "%s ist geladen" % Saves.title(story.name)
		TEST:
			return "Nur fuer die Entwicklung"
	return ""

## Rows of the main list: the large entries, the chosen one taller with its line; the others small below a gap.
func _main_rows() -> Array:
	var s := clampi(sel, 0, main_list.size() - 1)
	var rows: Array = []
	var y := 372.0
	var small := false
	for i in main_list.size():
		var big: bool = FIRST.has(main_list[i])
		if not big and not small:
			small = true
			y += 34.0
		var h := (106.0 if i == s else 70.0) if big else 42.0
		rows.append(Rect2(120, y, 640 if big else 460, h))
		y += h
	return rows

## Both classes in the window beside the map.
func _class_rect(i: int) -> Rect2:
	return Rect2(1500 + i * 188, 640, 172, 236)

func _enter_rect() -> Rect2:
	return Rect2(1500, 944, 232 if _waits_anew(sel) else 360, 62)

## Beside it, where a kept run waits: the level from its beginning.
func _anew_rect() -> Rect2:
	return Rect2(1744, 944, 116, 62)

## Where place i lies in the picture of the map (far outside when it is behind the curve).
func _place_seen(i: int, up: float = 0.0) -> Vector2:
	var L: Array = globe.nodes[i]["at"]
	return globe.seen(L[0], L[1], float(L[2]) + up)

## What place i is called.
static func _place_name(i: int) -> String:
	var P: Dictionary = places()[i]
	if not P["stop"]:
		return String(Campaign.level(P["level"])["name"])
	return Campaign.inter(P["level"]).get("name", STOPS[P["level"]])

## Rows of a list of the title (title_list_rows): x 150, 900 wide, 64 high with a gap of 8, closer when they would
## run into the hints.
func _list_rows(n: int, y: float = 336.0, h: float = 64.0, gap: float = 8.0) -> Array:
	var st := minf(h + gap, (H - 152.0 - y + gap) / maxf(1.0, n))
	var rows: Array = []
	for i in n:
		rows.append(Rect2(150, y + i * st, 900, st - gap))
	return rows

func _back_rect() -> Rect2:
	return Rect2(W - 132 - 150, H - 96, 150, 40)

# ---------------------------------------------------------------- drawing

func _draw() -> void:
	if mode == "talents":                 # the window lies over it; its head stands on the same dark bar as in the pause
		Ui.fade_v(self, Rect2(0, 0, W, H), Color(0.02, 0.022, 0.032, 0.95), Color(0.02, 0.022, 0.032, 0.8))
		return
	if mode == "splash":
		_splash()
		return
	if mode == "levels":
		_map()
		_note_draw()
		return
	_scene_veil(0.55 if mode == "slots" else (0.35 if mode in ["new_confirm", "test"] else (0.5 if mode in ["credits", "chronicle"] else 0.0)))
	match mode:
		"slots":
			_slots()
		"main":
			_main()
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

## Heading of a title screen: the name, a line that runs out under it.
func _head(title: String, sub: String = "") -> void:
	var w := Ui.text(self, Ui.serif_b(), 146, 176, title, 58, Ui.GOLD_HI, 0, 0.9)
	var y := 222.0
	Ui.diamond(self, 154, y, 5.0, Ui.GOLD)
	draw_polygon(PackedVector2Array([Vector2(168, y - 0.5), Vector2(maxf(520.0, 200.0 + w), y - 0.5), Vector2(maxf(520.0, 200.0 + w), y + 1), Vector2(168, y + 1)]),
		PackedColorArray([Color(Ui.GOLD, 0.8), Color(Ui.GOLD, 0.0), Color(Ui.GOLD, 0.0), Color(Ui.GOLD, 0.8)]))
	if sub != "":
		Ui.text(self, Ui.sans(), 150, 254, sub, 21, Ui.TEXT2, 0, 0.7)

func _hints(x: float, list: Array) -> void:
	Ui.keys(self, x, H - 76.0, list)

## "Esc Zurueck" at the bottom right; a click on it goes back as well.
func _back_hint() -> void:
	var r := _back_rect()
	var over := r.has_point(Ui.mouse(self))
	var w := Ui.key(self, r.position.x, r.get_center().y, "Esc")
	Ui.text(self, Ui.sans(), r.position.x + w + 12, r.get_center().y, "Zurueck", 19, Ui.GOLD_HI if over else Ui.TEXT2, 0, 0.6)

## A card: slate in the metal frame, the marked one lit.
func _card(r: Rect2, on: bool, over: bool) -> void:
	draw_rect(r.grow(14), Color(0, 0, 0, 0.4))
	Ui.slate(self, r)
	if on:
		Ui.fade_v(self, r, Color(Ui.GOLD, 0.16), Color(Ui.GOLD, 0.0))
	Ui.metal(self, r, "m", 0.8 if on else (0.25 if over else 0.0))

func _splash() -> void:
	var a := clampf(splash / 0.5, 0.0, 1.0)
	draw_rect(Rect2(0, 0, W, H), INK)
	Ui.text(self, Ui.serif_b(), W * 0.5, 480, "FIRSTGAME", 132, Color(Ui.GOLD_HI, a), 1, 0.0)
	var k := 1.0 if built else clampf(splash / SPLASH_MIN, 0.0, 0.9)
	draw_rect(Rect2(750, 616, 420, 3), Color(1, 1, 1, 0.12 * a))
	draw_rect(Rect2(960 - 210 * k, 616, 420.0 * k, 3), Color(Ui.GOLD, a))
	Ui.text(self, Ui.sans(), W * 0.5, 668, "Weiter mit einer Taste" if built and splash >= SPLASH_MIN else "Lade ...", 20, Color(Ui.TEXT2, a), 1, 0.0)

## A list of the title with a value on the right (title_list_draw), drawn like the settings of the pause; keys: the
## settings behind the first rows.
func _list(labels: Array, values: Array, keys: Array = []) -> void:
	var rows := _list_rows(labels.size())
	var mouse := Ui.mouse(self)
	var box := Rect2(rows[0].position, Vector2(rows[0].size.x, rows[-1].end.y - rows[0].position.y)).grow_individual(20, 22, 20, 22)
	draw_rect(box.grow(14), Color(0, 0, 0, 0.4))
	Ui.slate(self, box)
	for i in labels.size():
		var r: Rect2 = rows[i]
		var on := i == sel
		var over := r.has_point(mouse)
		var cy := r.get_center().y
		if i < keys.size():
			PauseMenu.option_row(self, r, labels[i], values[i], on or over, keys[i])
		elif String(labels[i]) == CONFIRM[0]:          # throwing a run away is marked as such
			Ui.field(self, r, 0.0, Ui.HP if on or over else Ui.GOLD_LO)
			Ui.text(self, Ui.sans_b(), r.position.x + 20, cy, labels[i], 21, Color("FFB0A6"), 0, 0.5)
		else:
			Ui.field(self, r, 0.55 if on or over else 0.0)
			Ui.text(self, Ui.sans_b(), r.position.x + 20, cy, labels[i], 21, Color.WHITE if on or over else Ui.TEXT, 0, 0.5)
		if on:
			draw_rect(Rect2(r.position, Vector2(4, r.size.y)), Ui.HP if String(labels[i]) == CONFIRM[0] else Ui.GOLD)
	Ui.metal(self, box, "m")

## The settings (title_settings_draw): the one list of Settings and the way back; Enter, a click or the right arrow
## turns a row on to its next value.
func _settings() -> void:
	_head("Einstellungen", "Gilt fuer alle Spielstaende.")
	var labels: Array = []
	var values: Array = []
	var keys: Array = []
	for r in Settings.rows():
		labels.append(r[0])
		values.append(r[1])
		keys.append(r[2])
	labels.append("Zurueck zum Titel")
	values.append("")
	_list(labels, values, keys)
	var box := Rect2(1190, 336 - 22, 560, 494)
	draw_rect(box.grow(14), Color(0, 0, 0, 0.4))
	Ui.slate(self, box)
	PauseMenu.key_list(self, box.position.x + 34, box.end.x - 34, box.position.y + 44, 1)
	Ui.metal(self, box, "m")
	_hints(132, [[["^", "v"], "Waehlen"], [["Enter"], "Aendern"]])
	_back_hint()

func _credits_back_rect() -> Rect2:
	return Rect2(W * 0.5 - 170, H - 150, 340, 52)

## Musik und Lizenzen (title_credits_draw): the pieces of Kevin MacLeod with the line his licence asks for, under
## them our own pieces (Music.OWN), and the fonts under the SIL Open Font License; Esc, Enter or the button go back.
func _credits() -> void:
	_head("Musik und Lizenzen")
	var x0 := 150.0
	var y0 := 300.0
	var cw := (1620.0 - 90.0) * 0.5
	var card := Rect2(x0, y0, 1620, H - 150 - 36 - y0)
	Ui.slate(self, card)
	Ui.metal(self, card, "m")
	Ui.text(self, Ui.cond_b(), x0 + 30, y0 + 32, "MUSIK  ·  KEVIN MACLEOD (INCOMPETECH.COM)", 18, Ui.GOLD, 0, 0.0)
	for i in Music.CREDITS.size():
		var y := y0 + 66 + i * 35
		draw_rect(Rect2(x0 + 30, y, cw, 1), Color(1, 1, 1, 0.07))
		Ui.text(self, Ui.sans(), x0 + 30, y + 19, Music.CREDITS[i][0], 19, Ui.MUTED, 0, 0.0)
		Ui.text(self, Ui.sans_b(), x0 + 30 + cw * 0.42, y + 19, "\"%s\"" % Music.CREDITS[i][1], 19, Ui.TEXT, 0, 0.0)
	var oy := _para(x0 + 30, y0 + 66 + Music.CREDITS.size() * 35 + 22, Music.CREDIT_LINE, cw) + 22.0
	Ui.text(self, Ui.cond_b(), x0 + 30, oy, "EIGENE MUSIK", 18, Ui.GOLD, 0, 0.0)
	for i in Music.OWN.size():
		var y := oy + 20 + i * 40
		draw_rect(Rect2(x0 + 30, y, cw, 1), Color(1, 1, 1, 0.07))
		Ui.text(self, Ui.sans(), x0 + 30, y + 21, Music.OWN[i][0], 19, Ui.MUTED, 0, 0.0)
		Ui.text(self, Ui.sans_b(), x0 + 30 + cw * 0.42, y + 21, "Eigenes Stueck", 19, Ui.TEXT, 0, 0.0)
	_para(x0 + 30, oy + 20 + Music.OWN.size() * 40 + 22, Music.OWN_LINE, cw)
	var fx := x0 + 60 + cw
	Ui.text(self, Ui.cond_b(), fx, y0 + 32, "SCHRIFTEN  ·  SIL OPEN FONT LICENSE 1.1", 18, Ui.GOLD, 0, 0.0)
	for i in FONTS.size():
		var y := y0 + 66 + i * 40
		draw_rect(Rect2(fx, y, cw, 1), Color(1, 1, 1, 0.07))
		Ui.text(self, Ui.sans_b(), fx, y + 21, FONTS[i][0], 19, Ui.TEXT, 0, 0.0)
		Ui.text(self, Ui.sans(), fx + cw, y + 21, FONTS[i][1], 19, Ui.MUTED, 2, 0.0)
	_para(fx, y0 + 66 + FONTS.size() * 40 + 22, "Die Schriften liegen mit ihren Lizenztexten unter assets/fonts und duerfen frei genutzt und weitergegeben werden.", cw)
	var b := _credits_back_rect()
	Ui.button(self, b, "Zurueck", 0, b.has_point(Ui.mouse(self)))

## The chronicle (Chronicle): what this save game has found of the story.
func _chronicle() -> void:
	_head("Chronik")
	var r := Rect2(132, 262, 1656, 704)
	Ui.slate(self, r)
	Ui.metal(self, r, "m")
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
	_head("Neues Spiel", "Damit geht dieser Lauf verloren: %s" % RunSave.info(saved))
	_list(CONFIRM, ["", ""])
	_hints(132, [[["^", "v"], "Waehlen"], [["Enter"], "Bestaetigen"]])
	_back_hint()

func _slots() -> void:
	_head("Spielstand")
	var mouse := Ui.mouse(self)
	for i in Saves.SLOTS:
		var r := _slot_rect(i)
		var info: Dictionary = peeks[i]
		var on := i == sel
		_card(r, on, r.has_point(mouse))
		var x0 := r.position.x + 34
		var x1 := r.end.x - 34
		if info["exists"]:
			Ui.text(self, Ui.serif_b(), x0, r.position.y + 58, Saves.title(info["name"], i + 1), 36, Ui.GOLD_HI if on else Ui.TEXT, 0, 0.8)
			Ui.text(self, Ui.sans(), x0, r.position.y + 100, "Kontostufe %d" % int(info["level"]), 21, Ui.TEXT2, 0, 0.6)
			var rows := [["Level geschafft", "%d von %d" % [int(info["cleared"]), Campaign.count()]], ["Laeufe", str(info["runs"])],
				["Spielzeit", Account.time_text(info["seconds"])], ["Zuletzt", "-" if info["last"] == "" else String(info["last"])]]
			for k in rows.size():
				var ry: float = r.position.y + 150 + k * 44
				draw_rect(Rect2(x0, ry - 22, x1 - x0, 1), Color(1, 1, 1, 0.07))
				Ui.row(self, x0, x1, ry, rows[k][0], rows[k][1])
			var d := _delete_rect(i)
			if confirm == i:
				Ui.text(self, Ui.sans(), x0, d.position.y - 26, "Nochmal druecken loescht ihn.", 18, Color("FF8D86"), 0, 0.6)
			Ui.button(self, d, "Wirklich?" if confirm == i else "Loeschen", 1, d.has_point(mouse), confirm == i)
		else:
			Ui.text(self, Ui.serif_b(), r.get_center().x, r.get_center().y - 40, "Leer", 40, Color(Ui.TEXT, 0.4), 1, 0.6)
		var b := _load_rect(i, info["exists"])
		Ui.button(self, b, "Laden" if info["exists"] else "Neu beginnen", 0 if on else 1, b.has_point(mouse))
	_hints(150, [[["<", ">"], "Waehlen"], [["Enter"], "Laden"], [["Entf"], "Loeschen"]])
	if chosen and Saves.exists(Saves.slot):
		_back_hint()

func _main() -> void:
	var rows := _main_rows()
	var mouse := Ui.mouse(self)
	Ui.text(self, Ui.serif_b(), 142, 212, "FIRSTGAME", 112, Ui.GOLD_HI, 0, 0.9)
	draw_polygon(PackedVector2Array([Vector2(150, 296), Vector2(860, 296), Vector2(860, 298), Vector2(150, 298)]),
		PackedColorArray([Color(Ui.GOLD, 0.9), Color(Ui.GOLD, 0.0), Color(Ui.GOLD, 0.0), Color(Ui.GOLD, 0.9)]))
	for i in main_list.size():
		var r: Rect2 = rows[i]
		var label: String = main_list[i]
		var on := i == sel
		var over := r.has_point(mouse)
		if on:
			draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
				PackedColorArray([Color(Ui.GOLD, 0.24), Color(Ui.GOLD, 0.0), Color(Ui.GOLD, 0.0), Color(Ui.GOLD, 0.24)]))
			draw_rect(Rect2(r.position, Vector2(4, r.size.y)), Ui.GOLD)
		if FIRST.has(label):
			var col := Ui.GOLD_HI if on else Color(Ui.TEXT, 0.95 if over else 0.8)
			Ui.text(self, Ui.serif_b(), 150, r.position.y + (40 if on else 35), label, 44 if on else 36, col, 0, 0.85)
			if on:
				Ui.text(self, Ui.sans(), 152, r.position.y + 82, _main_sub(label), 20, Ui.TEXT2, 0, 0.7)
		else:
			var w := Ui.text(self, Ui.sans(), 150, r.get_center().y, label, 21, Ui.GOLD_HI if on else Color(Ui.TEXT2, 1.0 if over else 0.75), 0, 0.7)
			if on and _main_sub(label) != "":
				Ui.text(self, Ui.sans(), 150 + w + 22, r.get_center().y, _main_sub(label), 18, Ui.MUTED, 0, 0.7)
	_account_card()

## The account at the bottom right: save game, account level with its bar, the element stock.
func _account_card() -> void:
	var r := Rect2(W - 70 - 430, H - 70 - 190, 430, 190)
	draw_rect(r.grow(10), Color(0, 0, 0, 0.35))
	Ui.slate(self, r)
	var x0 := r.position.x + 26
	var x1 := r.end.x - 26
	var y0 := r.position.y
	var p := Account.progress_of(account.xp)
	Ui.text(self, Ui.serif_b(), x0, y0 + 38, Saves.title(story.name), 26, Ui.GOLD_HI, 0, 0.7)
	Ui.text(self, Ui.sans(), x1, y0 + 40, "%d Laeufe, %s" % [account.runs, Account.time_text(account.seconds)], 17, Ui.MUTED, 2, 0.5)
	Ui.text(self, Ui.sans_b(), x0, y0 + 78, "Kontostufe %d" % int(p[0]), 20, Ui.TEXT, 0, 0.6)
	Ui.text(self, Ui.sans(), x1, y0 + 78, "%d / %d Erfahrung" % [int(p[1]), int(p[2])], 17, Ui.MUTED, 2, 0.5)
	var bar := Rect2(x0, y0 + 98, x1 - x0, 6)
	draw_rect(bar, Color(0, 0, 0, 0.7))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(float(p[1]) / maxf(1.0, float(p[2])), 0.0, 1.0), bar.size.y)), Ui.GOLD)
	for e in ElementBank.COUNT:
		var cx := x0 + 20 + e * (r.size.x - 92) / (ElementBank.COUNT - 1)
		var v := bank.stock[e]
		Ui.element_gem(self, cx, y0 + 134, 12.0, e, v > 0.0)
		Ui.text(self, Ui.cond_b(), cx, y0 + 166, str(int(v)) if v > 0.0 else "-", 17, Color(Ui.TEXT, 1.0 if v > 0.0 else 0.5), 1, 0.4)
	Ui.metal(self, r, "s")

# ---------------------------------------------------------------- the world map

func _map() -> void:
	draw_rect(Rect2(0, 0, W, H), INK)
	if globe != null:
		draw_texture_rect(globe.get_texture(), Rect2(0, 0, MAP_W, H), false)
		_map_names()
		if globe.ready_share < 1.0:
			draw_rect(Rect2(0, 0, MAP_W, H), Color(INK, 0.55))
			draw_rect(Rect2(MAP_W * 0.5 - 160, 540, 320, 3), Color(1, 1, 1, 0.14))
			draw_rect(Rect2(MAP_W * 0.5 - 160, 540, 320 * globe.ready_share, 3), Ui.GOLD)
	Ui.fade_v(self, Rect2(0, 0, MAP_W, 150), Color(INK, 0.6), Color(INK, 0.0))
	Ui.fade_v(self, Rect2(0, 900, MAP_W, 180), Color(INK, 0.0), Color(INK, 0.85))
	Ui.keys(self, 60, H - 34.0, [[["<", ">"], "Laufen"], [["Q", "E"], "Klasse"]]
		+ ([[["Enter"], "Fortsetzen"], [["N"], "Neu beginnen"]] if _waits_anew(sel) else [[["Enter"], "Betreten"]]))
	var b := _back_rect()
	var kw := Ui.key(self, b.position.x, b.get_center().y, "Esc")
	Ui.text(self, Ui.sans(), b.position.x + kw + 12, b.get_center().y, "Zurueck", 19, Ui.GOLD_HI if b.has_point(Ui.mouse(self)) else Ui.TEXT2, 0, 0.6)
	_level_window()

## The names of the places over the world, once they come up behind its curve; the stops smaller.
func _map_names() -> void:
	var mouse := Ui.mouse(self)
	for i in _count():
		var N: Dictionary = globe.nodes[i]
		var way := absf(float(N["at"][0]) - globe.at)
		if way < 1.6 or way > 34.0:
			continue
		var p := _place_seen(i, 1.6 if N["stop"] else 3.0)
		if p.x < 40 or p.x > MAP_W - 40 or p.y < 60 or p.y > 980:
			continue
		var a := smoothstep(34.0, 29.0, way) * (smoothstep(1.6, 4.0, way) if float(N["at"][0]) > globe.at else smoothstep(5.0, 8.0, way))   # behind her it does not lie on her
		var open := account.unlocked(int(N["level"])) if not N["stop"] else account.cleared > int(N["level"])
		var over := _place_seen(i).distance_to(mouse) < 46.0
		var name := _place_name(i)
		var size := 19 if N["stop"] else 25
		var w := Ui.text_w(Ui.serif_b(), name, size) + (26.0 if not open else 0.0)
		Ui.fade_h(self, Rect2(p.x - w * 0.5 - 46, p.y - size * 0.9, w + 92, size * 1.8), Color(INK, 0.6 * a), 0.3)
		if not open:
			_lock(p.x - w * 0.5 + 6, p.y, size / 31.0, Color(Ui.MUTED, a))
		Ui.text(self, Ui.serif_b(), p.x + (13.0 if not open else 0.0), p.y, name, size,
			Color(Color.WHITE if over else (Ui.GOLD_HI if open else Ui.TEXT2), a), 1, 0.9)
		if over:
			draw_arc(_place_seen(i), 30.0, 0.0, TAU, 40, Color(Ui.GOLD_HI, 0.8 * a), 2.0, true)

## A small padlock.
func _lock(x: float, y: float, k: float, col: Color) -> void:
	draw_arc(Vector2(x, y - 3 * k), 5.5 * k, PI, TAU, 12, col, 2.4 * k, true)
	draw_rect(Rect2(x - 8 * k, y - 2 * k, 16 * k, 12 * k), col)

## The window beside the map: the level she stands at, both classes, the way in.
func _level_window() -> void:
	var P: Dictionary = places()[sel]
	var stop: bool = P["stop"]
	var d := Campaign.level(P["level"])
	var open := account.cleared > int(P["level"]) if stop else account.unlocked(P["level"])
	var done: bool = not stop and int(P["level"]) < account.cleared
	var mouse := Ui.mouse(self)
	draw_rect(Rect2(MAP_W, 0, W - MAP_W, H), INK)
	Ui.slate(self, Rect2(MAP_W, 0, W - MAP_W, H))
	draw_polygon(PackedVector2Array([Vector2(MAP_W - 40, 0), Vector2(MAP_W, 0), Vector2(MAP_W, H), Vector2(MAP_W - 40, H)]),
		PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.7), Color(0, 0, 0, 0.7), Color(0, 0, 0, 0)]))
	var r := Rect2(MAP_W + 32, 36, W - MAP_W - 64, H - 72)
	var x0 := 1500.0
	var x1 := 1860.0
	var pic := Ui.tex(d["preview"])
	var pr := Rect2(r.position, Vector2(r.size.x, 236))
	draw_texture_rect(pic, pr, false, Color.WHITE if open else Color(0.62, 0.64, 0.72))
	Ui.fade_v(self, Rect2(pr.position + Vector2(0, 110), Vector2(pr.size.x, 126)), Color(0.05, 0.055, 0.075, 0.0), Color(0.05, 0.055, 0.075, 1.0))
	var state := _stop_state(sel) if stop else ""
	done = done or state == "won"
	var st := ("Zwischenlevel" + (", geschafft" if done else "")) if stop else ("Geschafft" if done else ("Offen" if open else "Gesperrt"))
	Ui.text(self, Ui.sans_b(), x0, 288, st, 18, Ui.UP if done else (Ui.GOLD if open else Ui.MUTED), 0, 0.7)
	var name := _place_name(sel)
	Ui.text(self, Ui.serif_b(), x0, 328, name, Ui.fit_size(Ui.serif_b(), name, 34, x1 - x0, 22), Ui.GOLD_HI, 0, 0.8)
	var y := Words.para(self, Ui.sans(), "Ein einzelner Kampf gegen einen entfesselten Boss." if stop else String(d["desc"]), x0, 372, 20, x1 - x0, Ui.TEXT2)
	if stop:
		Words.para(self, Ui.sans(), _stop_text(sel), x0, y + 4, 18, x1 - x0, Ui.GOLD if state == "ready" else Ui.MUTED)
	else:
		if not open:
			Words.para(self, Ui.sans(), "Zaehlt erst, wenn der Weg bis hier frei ist.", x0, y + 2, 18, x1 - x0, Ui.MUTED)
		var rows := [["Gegner, Leben", "x " + _num(d["hp"])], ["Gegner, Schaden", "x " + _num(d["dmg"])], ["Erfahrung", "x " + _num(d["xp"])], ["Dauer", "30 Minuten"]]
		for k in rows.size():
			Ui.row(self, x0, x1, 492 + k * 32, rows[k][0], rows[k][1], 19)
	for i in CLASSES.size():
		var c := _class_rect(i)
		var on := i == klass
		var over := c.has_point(mouse)
		Ui.field(self, c, 1.0 if on else (0.3 if over else 0.0))
		_portrait(CLASSES[i], Rect2(c.position + Vector2(3, 3), Vector2(c.size.x - 6, 166)), 1.0 if on else (0.75 if over else 0.5))
		Ui.text(self, Ui.serif_b(), c.get_center().x, c.end.y - 45, CLASS_NAMES[i], 21, Ui.GOLD_HI if on else Ui.TEXT2, 1, 0.7)
		var place := _place_name(sel if on else _place_of(CLASSES[i]))
		Ui.text(self, Ui.sans(), c.get_center().x, c.end.y - 19, place, Ui.fit_size(Ui.sans(), place, 15, c.size.x - 14, 12), Ui.MUTED, 1, 0.5)
		if on:
			Ui.metal(self, c, "s", 0.7)
	Ui.text(self, Ui.sans(), (x0 + x1) * 0.5, 908, CLASS_TEXT[klass], 18, Ui.TEXT2, 1, 0.6)
	var b := _enter_rect()
	var shut := stop and state != "ready"
	Ui.button(self, b, "Noch verschlossen" if shut else ("Fortsetzen" if _waits_anew(sel) else "Betreten"), 1 if shut else 0, b.has_point(mouse) and not shut)
	if _waits_anew(sel):
		Ui.button(self, _anew_rect(), "Neu", 1, _anew_rect().has_point(mouse))
	Ui.metal(self, r, "l")

## Head and shoulders of a class in a box, cut from her large painting (tests/tools/ui/portraits.py).
func _portrait(k: String, r: Rect2, light: float) -> void:
	var t := Ui.tex("hero_" + k)
	var cut_ := {"samurai": Rect2(150, 0, 330, 326), "mage": Rect2(0, 0, 304, 300)}[k] as Rect2
	draw_texture_rect_region(t, r, cut_, Color(light, light, light))
	Ui.fade_v(self, Rect2(r.position + Vector2(0, r.size.y * 0.6), Vector2(r.size.x, r.size.y * 0.4)), Color(0.02, 0.024, 0.04, 0.0), Color(0.02, 0.024, 0.04, 0.95))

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
