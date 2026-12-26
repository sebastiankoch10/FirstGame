class_name Screens
extends Control
## The windows of a run in the look of K75: the choice of a level-up (concept C: the game darkened, a mark with the
## level, cards with symbol, name, ranks, text and values before and after), the window of a lost life, the end of the
## run with its numbers, the pause with its tabs (PauseMenu; Ausruestung and Talente are the character window and the
## talent window) and the drag menu of the element containers (K57 concept "B Ueber dem Spiel", scripts/element_drag).
## The windows only report what the player chose; main hands it to the game logic.

signal restart
signal leave
signal next_level
signal quit

const W := 1920.0
const H := 1080.0
const CARD_W := 410.0
const CARD_H := 640.0             # finished abilities need the room (user 24.12.2026: the offer shows them)
const FOOT_STEP := 20.0           # step of the lines above the button of a card
const EL_S := 84.0                # the places of the drag menu (edrag_layout)
const EL_GAP := 8.0
const EL_SPLIT := 26.0
const EL_Y := H - 354.0            # the active ones; the passive ones stand above them, as in the bar of the HUD
const EL_Y2 := EL_Y - 152.0
const END_BAR_FROM := 0.5         # the bar of the account level on the end screen runs from here for END_BAR_LEN s
const END_BAR_LEN := 1.3
const ACCOUNT_HI := Color("9CC8FF")   # the account: blue beside the golden experience of the run
const ACCOUNT_LO := Color("4F86D6")

var sim: Sim
var audio: Sfx
var mode := ""                    # "", "choice", "life", "end", "pause", "element", "gear", "talents"
var age := 0.0
var sel := 0
var paused := false
var choose := -1                  # the card the player took (main reads it once)
var reroll := false               # "Neu wuerfeln" was pressed (main reads it once)
var link: Array = []              # [place, element] the drag menu linked (main reads it once)
var held := -1                    # the element out in the drag menu, -1 while it is closed
var el_sel := 0                   # the marked place of the drag menu
var el_sock := -1                 # K85: the socket chosen at that place (up/down or the pointer on it), -1: where the orb goes by itself
var dragging := false             # the element hangs at the pointer while the button is held
var by_keys := false              # chosen with the keys: the element floats above the marked place
var mouse_guard := false          # the press that closed the menu must not make her walk
var confirm := false
var buttons: Array = []           # [{rect, id}] of the picture drawn last
var hover := ""
var time := 0.0
var pix := PixLayer.new()
var gear_open := false            # the character window [C] is open: the run rests
var gear_win := GearWindow.new()
var talent_open := false          # the talent window [T] is open: the run rests
var talent_win := TalentWindow.new()
var map_open := false             # the world map [Tab] is open: the run rests
var map_win := MapWindow.new()
var tale := TaleEnd.new()         # the end of the story: the question and its answers
var pause := PauseMenu.new()      # the pause: tabs, actions and the pages Status, Zauber, Optionen
var to_title := false             # the game came from the title: leaving goes back there (else the game ends)
var dev := false                  # a test session: every level of the campaign is open (campaign_unlocked)

class PixLayer:
	extends Control
	var items: Array = []         # [texture, rect]
	func _draw() -> void:
		for it in items:
			draw_texture_rect(it[0], it[1], false)

func setup(s: Sim, a: Sfx) -> void:
	sim = s
	audio = a
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	pix.set_anchors_preset(Control.PRESET_FULL_RECT)
	pix.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pix.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(pix)
	gear_win.setup(s, a)
	add_child(gear_win)
	talent_win.setup(s, a)
	add_child(talent_win)
	map_win.setup(s, a)
	add_child(map_win)
	tale.setup(s, a)
	add_child(tale)
	pause.setup(s, a)
	add_child(pause)                  # above the two windows of its tabs
	pause.pick_tab.connect(show_tab)
	pause.act.connect(_press)
	gear_win.framed = true            # the tab names them; their own heading gives way to the bar of the pause
	talent_win.framed = true
	gear_win.hint = "Esc oder C: weiter  -  der Lauf ruht"
	talent_win.hint = "Esc oder T: weiter  -  Klick: lernen  -  Rechtsklick: zuruecknehmen  -  Shift+Klick: planen  -  der Lauf ruht"

func take_choose() -> int:
	var k := choose
	choose = -1
	return k

func take_reroll() -> bool:
	var r := reroll
	reroll = false
	return r

func take_link() -> Array:
	var l := link
	link = []
	return l

## The drag menu, the character window, the talent window and the world map hold the game.
func holding() -> bool:
	return held >= 0 or gear_open or talent_open or map_open

## Opens the world map ([Tab], world_map_open): only in the running game, not over a window or in the pause.
func open_map() -> bool:
	if sim.over or sim.life_lost or sim.story.telling() or not sim.progress.choice.is_empty() or held >= 0 or gear_open or talent_open or paused or map_open:
		return false
	map_open = true
	map_win.open_window()
	return true

func close_map() -> void:
	map_open = false
	map_win.close_window()
	mouse_guard = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

## Opens the pause (Esc) at tab t, -1 the one of the last pause (pause_tab_get); not over another window or after the
## run.
func open_pause(t: int = -1) -> bool:
	if sim.over or sim.life_lost or sim.story.telling() or not sim.progress.choice.is_empty() or held >= 0 or map_open:
		return false
	paused = true
	show_tab(pause.tab if t < 0 else t)
	return true

## The pause shows tab t (pause_tab_set): Ausruestung and Talente open their window, the others close it.
func show_tab(t: int) -> void:
	pause.tab = clampi(t, 0, pause.tabs().size() - 1)
	var g := paused and pause.tab == PauseMenu.GEAR
	var k := paused and pause.tab == PauseMenu.TALENTS
	if g != gear_open:
		gear_open = g
		if g:
			gear_win.open_window()
		else:
			gear_win.close_window(false)
	if k != talent_open:
		talent_open = k
		if k:
			talent_win.open_window()
		else:
			talent_win.close_window(false)

func close_pause() -> void:
	if not paused:
		return
	paused = false
	show_tab(pause.tab)
	audio.play("ui_back", 0.8)
	mouse_guard = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

## The character window ([C]) is the tab Ausruestung of the pause.
func open_gear() -> bool:
	return open_pause(PauseMenu.GEAR)

func close_gear() -> void:
	close_pause()

## The talent window ([T]) is the tab Talente of the pause.
func open_talents() -> bool:
	return open_pause(PauseMenu.TALENTS)

func close_talents() -> void:
	close_pause()

func take_confirm() -> bool:
	var c := confirm
	confirm = false
	return c

func open() -> bool:
	return mode != ""

func _process(dt: float) -> void:
	time += dt
	var m := ""
	if sim.over:
		m = "end"
	elif sim.life_lost:
		m = "life"
	elif sim.story.telling():
		m = "tale"
	elif not sim.progress.choice.is_empty():
		m = "choice"
	elif held >= 0:
		m = "element"
	elif gear_open:
		m = "gear"
	elif talent_open:
		m = "talents"
	elif map_open:
		m = "map"
	elif paused:
		m = "pause"
	if m != mode:
		mode = m
		age = 0.0
		sel = 0
		hover = ""
	age += dt
	pause.visible = paused and mode in ["pause", "gear", "talents"]
	pause.to_title = to_title
	pause.searching = talent_open and talent_win.searching
	queue_redraw()

func _press(id: String) -> void:
	match id:
		"card":
			if age >= 0.35 and not (sim.progress.choice[sel] as Dictionary).get("has", false):
				choose = sel
				audio.play("spell_select", 0.9)
				if sim.runes.on:
					age = 0.0                 # a rune asks on in the same window
		"back":
			if age >= 0.35 and sim.runes.back_label(sim) != "":
				choose = sim.progress.choice.size()
				age = 0.0
				audio.play("ui_back", 0.8)
		"reroll":
			if age >= 0.35 and sim.progress.can_reroll():
				reroll = true
				age = 0.0
				audio.play("spell_select", 0.7)
		"continue":
			if age >= 0.5:
				confirm = true
				audio.play("ui_click", 0.8)
		"resume":
			close_pause()
		"restart":
			paused = false
			audio.play("ui_click", 0.8)
			restart.emit()
		"leave":
			leave.emit()
		"quit":
			quit.emit()
		"next":
			audio.play("ui_click", 0.8)
			next_level.emit()
		"gear":
			open_gear()
		"talents":
			open_talents()

# ---------------------------------------------------------------- the drag menu (edrag_*)

## Opens the drag menu with element `el` (-1: the first container with a charge); `slot` marks a place (-1: the first
## that can take it). False when nothing can be opened.
func open_element(el: int = -1, drag: bool = false, slot: int = -1) -> bool:
	if sim.over or sim.paused() or paused or sim.story.telling():
		return false
	var full: Array = sim.elements.full()
	if full.is_empty():
		return false
	if el < 0 or not full.has(el):
		el = full[0]
	held = el
	dragging = drag
	by_keys = not drag
	el_sel = slot if slot >= 0 else _first_slot(el)
	el_sock = -1
	audio.play("ui_click", 0.8)
	return true

func close_element(linked: bool = false) -> void:
	held = -1
	dragging = false
	mouse_guard = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if not linked:
		audio.play("ui_back", 0.8)

func _first_slot(el: int) -> int:
	for k in _slot_count():
		if _slot_ok(k, el):
			return k
	return 0

## The places of the menu: the six of the abilities and, last, her weapon (K85, Elements.weapon_slot).
func _slot_count() -> int:
	return Elements.weapon_slot() + 1

func _slot_ok(k: int, el: int) -> bool:
	if k == Elements.weapon_slot():
		return sim.elements.weapon_el != el
	var f: Form = sim.abilities.at_slot(k)
	return f != null and sim.abilities.can_take(f, el, _sock(k, el))

## The socket of place k the held orb would go into (K85): the one chosen there while it can take the orb, else where
## it goes by itself (Abilities.socket_for); -1 none.
func _sock(k: int, el: int) -> int:
	var f: Form = sim.abilities.at_slot(k)
	if f == null:
		return -1
	if k == el_sel and el_sock >= 0 and sim.abilities.can_take(f, el, el_sock):
		return el_sock
	return sim.abilities.socket_for(f, el)

## Places of the menu, large, above the bar and ordered like it (user 25.12.2026): the active abilities below, the
## passive ones above them, her weapon at the side. Its rectangle is the last of the list (its place number).
func _slot_rects() -> Array:
	var na := AbilityData.slots(true)
	var n := Elements.weapon_slot()
	var step := EL_S + EL_GAP
	var x0 := roundf((W - na * step - EL_SPLIT - EL_S) * 0.5)
	var out: Array = []
	for k in n:
		out.append(Rect2(x0 + (k if k < na else k - na) * step, EL_Y if k < na else EL_Y2, EL_S, EL_S))
	out.append(Rect2(x0 + na * step + EL_SPLIT, EL_Y, EL_S, EL_S))
	return out

## The panel around the places.
func _slot_panel() -> Rect2:
	var R := _slot_rects()
	var x := (R[0] as Rect2).position.x - 14.0
	return Rect2(x, EL_Y2 - 34.0, (R[-1] as Rect2).end.x + 14.0 - x, EL_Y + EL_S + 34.0 - EL_Y2 + 34.0)

func _slot_at(p: Vector2) -> int:
	var R := _slot_rects()
	for k in R.size():
		if (R[k] as Rect2).grow_individual(0.0, 14.0, 0.0, 0.0).has_point(p):     # the sockets stand on the upper edge
			return k
	return -1

## Middle of socket j of n on the upper edge of a place (K85).
static func _sock_pos(r: Rect2, j: int, n: int) -> Vector2:
	return Vector2(r.end.x - 8.0 - (n - 1 - j) * 27.0, r.position.y - 2.0)

## The socket of place k under the pointer, -1 none.
func _sock_at(k: int, p: Vector2) -> int:
	var f: Form = sim.abilities.at_slot(k)
	if f == null:
		return -1
	var n := Abilities.sockets(f)
	for j in n:
		if p.distance_to(_sock_pos(_slot_rects()[k], j, n)) <= 14.0:
			return j
	return -1

## Links the held element to place k; a refusal when it cannot take it.
func _link(k: int) -> void:
	if k < 0 or not _slot_ok(k, held):
		audio.play("ui_back", 0.8)
		return
	link = [k, held] if k == Elements.weapon_slot() else [k, held, _sock(k, held)]
	close_element(true)

func _element_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var key: int = ev.physical_keycode
		var n := _slot_count()
		if key == KEY_ESCAPE or key == KEY_B:
			close_element()
		elif key == KEY_LEFT or key == KEY_A:
			el_sel = (el_sel + n - 1) % n
			el_sock = -1
			by_keys = true
			audio.play("ui_hover", 0.4)
		elif key == KEY_RIGHT or key == KEY_D:
			el_sel = (el_sel + 1) % n
			el_sock = -1
			by_keys = true
			audio.play("ui_hover", 0.4)
		elif key == KEY_UP or key == KEY_DOWN or key == KEY_W or key == KEY_S:
			# K85: the other socket of the marked place, while it can take the orb
			var f: Form = sim.abilities.at_slot(el_sel)
			var other := 1 - _sock(el_sel, held)
			if f != null and other >= 0 and other <= 1 and sim.abilities.can_take(f, held, other):
				el_sock = other
				by_keys = true
				audio.play("ui_hover", 0.4)
			else:
				audio.play("ui_back", 0.5)
		elif key == KEY_ENTER or key == KEY_KP_ENTER or key == KEY_SPACE:
			_link(el_sel)
		elif key == KEY_E or key == KEY_TAB:
			# the next container with a charge
			var full: Array = sim.elements.full()
			if full.size() > 1:
				held = full[(full.find(held) + 1) % full.size()]
				audio.play("ui_click", 0.6)
	elif ev is InputEventMouseMotion:
		var k := _slot_at(Ui.mouse(self))
		if k >= 0:
			el_sel = k
			el_sock = _sock_at(k, Ui.mouse(self))
		by_keys = false
	elif ev is InputEventMouseButton:
		var p := Ui.mouse(self)
		if ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed:
			close_element()
		elif ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
			var o := Hud.orb_at(p)
			if o >= 0:
				if sim.elements.count(o) > 0 and o != held:
					held = o
					audio.play("ui_click", 0.6)
				dragging = true
				by_keys = false
			elif _slot_at(p) >= 0:
				_link(_slot_at(p))
		elif ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed and dragging:
			dragging = false
			if _slot_at(p) >= 0:
				_link(_slot_at(p))
	get_viewport().set_input_as_handled()

func _input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
		mouse_guard = false
	if sim.story.telling():
		tale.input(ev)
		get_viewport().set_input_as_handled()
		return
	if mode == "element":
		_element_input(ev)
		return
	if paused and mode in ["pause", "gear", "talents"]:
		# the bar of the pause and its own pages first, the windows of Ausruestung and Talente get the rest
		if not pause.input(ev):
			if mode == "gear":
				gear_win.input(ev)
				if gear_win.closing:
					gear_win.closing = false
					close_pause()
			elif mode == "talents":
				talent_win.input(ev)
				if talent_win.closing:
					talent_win.closing = false
					close_pause()
		get_viewport().set_input_as_handled()
		return
	if mode == "map":
		map_win.input(ev)
		if map_win.closing:
			map_win.closing = false
			close_map()
		get_viewport().set_input_as_handled()
		return
	if mode == "" and not paused and ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_TAB:
		if open_map():
			get_viewport().set_input_as_handled()
			return
	if mode == "" and not paused and ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		# a click on the minimap is for the map (hud_minimap_step): left sets a mark, right removes the one under it
		var w := Hud.minimap_at(Ui.mouse(self))
		if w != Vector2.INF:
			var k := Hud.MAP_LAND.size.x / U.size
			if ev.button_index == MOUSE_BUTTON_LEFT:
				sim.markers.add(w.x, w.y, U.size, Time.get_ticks_msec())
				audio.play("ui_click", 0.7)
				mouse_guard = true     # she does not walk to the corner
			elif sim.markers.remove_near(w.x, w.y, 12.0 / k, 10.0 / k):
				audio.play("ui_back", 0.7)
			get_viewport().set_input_as_handled()
			return
	if mode == "" and ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode in [KEY_T, KEY_C]:
		if (open_talents() if ev.physical_keycode == KEY_T else open_gear()):
			get_viewport().set_input_as_handled()
			return
	if mode == "" and not paused:
		# a click on a container with a charge, or E, opens the drag menu
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			var o := -1 if sim.runes.on else Hud.orb_at(Ui.mouse(self))
			if o >= 0 and sim.elements.count(o) > 0 and open_element(o, true):
				get_viewport().set_input_as_handled()
				return
		elif ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_E and not sim.runes.on:
			if open_element():
				get_viewport().set_input_as_handled()
				return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var key: int = ev.physical_keycode
		if key == KEY_ESCAPE:
			if mode == "":
				if open_pause():
					audio.play("ui_click", 0.7)
			elif mode == "end":
				_press("leave")
			elif mode == "choice":
				_press("back")
			get_viewport().set_input_as_handled()
			return
		if mode == "":
			return
		var enter := key == KEY_ENTER or key == KEY_KP_ENTER or key == KEY_SPACE
		match mode:
			"choice":
				var n := sim.progress.choice.size()
				if key == KEY_LEFT or key == KEY_A:
					sel = _next_card(sel, n - 1)
				elif key == KEY_RIGHT or key == KEY_D:
					sel = _next_card(sel, 1)
				elif enter:
					_press("card")
				elif key == KEY_R:
					_press("reroll")
				elif key >= KEY_1 and key <= KEY_9 and key - KEY_1 < n:
					sel = key - KEY_1
					_press("card")
			"life":
				if enter:
					_press("continue")
			"end":
				if enter:
					_press("restart")
		get_viewport().set_input_as_handled()
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and mode != "":
		var p := Ui.mouse(self)
		for b in buttons:
			if (b["rect"] as Rect2).has_point(p):
				if (b["id"] as String).begins_with("card"):
					sel = int((b["id"] as String).substr(4))
					_press("card")
				else:
					_press(b["id"])
				break
		if mode == "end":
			age = maxf(age, END_BAR_FROM + END_BAR_LEN)   # a click skips the run of the bar
			var M := end_meter()
			if DamageMeter.click(p, M.position.x, M.position.y, M.size.x):   # its pages (dmeter_menu_step)
				audio.play("ui_click", 0.8)
		get_viewport().set_input_as_handled()

## The card of the damage meter beside the end of the run (run_end_meter_rect): right of the card in the middle.
func end_meter_rect() -> Rect2:
	var rw := minf(380.0, W - (W + 800.0) * 0.5 - 46.0)
	var ry := Hud.MAP_FY + 296.0           # below the minimap and its line of floors
	return Rect2(W - rw - 12.0, ry, rw, H - ry - 20.0)

func end_meter() -> Rect2:
	var R := end_meter_rect()
	return Rect2(R.position.x + 16.0, R.position.y + 52.0, R.size.x - 32.0, R.size.y - 64.0)

func _button(r: Rect2, label: String, id: String, strong: bool = true) -> void:
	var over := r.has_point(Ui.mouse(self))
	if over and hover != id:
		hover = id
		audio.play("ui_hover", 0.4)
	var hi := over or strong
	draw_rect(r, Color(0.16, 0.12, 0.07, 0.95) if hi else Color(0.06, 0.05, 0.06, 0.95))
	if hi:
		Ui.fade_v(self, r, Color(Ui.GOLD_HI, 0.3 if over else 0.16), Color(Ui.GOLD_LO, 0.05))
	draw_rect(r, Ui.GOLD_HI if over else (Ui.GOLD if strong else Ui.GOLD_LO), false, 2.0)
	Ui.text(self, Ui.serif_b(), r.get_center().x, r.get_center().y, label, 20, Ui.GOLD_HI if hi else Ui.TEXT2, 1, 0.8)
	buttons.append({"rect": r, "id": id})

func _draw() -> void:
	buttons.clear()
	pix.items.clear()
	if mode != "" and mode != "tale":
		var a := clampf(age / 0.18, 0.0, 1.0)
		draw_rect(Rect2(0, 0, W, H), Color(0.01, 0.008, 0.02, (0.3 if mode == "element" else 0.62) * a))
		match mode:
			"element":
				_element()
			"choice":
				if sim.progress.choice_source == "element":
					_element_choice(a)
				elif sim.progress.choice_source == "form":
					_form_choice(a)
				else:
					_choice(a)
			"life":
				_life()
			"end":
				_end()
	pix.queue_redraw()

func _title(y: float, text: String, col: Color, sub: String = "") -> void:
	Ui.text(self, Ui.serif_b(), W * 0.5, y, text, 46, col, 1, 0.9)
	Ui.piece(self, "divider", W * 0.5, y + 40.0)
	if sub != "":
		Ui.text(self, Ui.sans(), W * 0.5, y + 70.0, sub, 20, Ui.MUTED, 1, 0.7)

func _choice(a: float) -> void:
	var P := sim.progress
	var cards: Array = P.choice
	if sel >= cards.size() or cards[sel].get("has", false):
		sel = maxi(0, cards.find_custom(func(c): return not c.get("has", false)))
	if sim.runes.on and RuneWindow.asks(sim):
		_rune_choice(a)
		return
	var draw_on: bool = P.choice_source == "levelup" and not cards[0].get("info", false)
	var head := "TRUHE" if P.choice_source == "chest" else "STUFE %d" % P.level
	var sub := ("Eine freie Wahl - " if P.choice_source == "chest" else "") + "Waehle mit Klick, Enter oder Leertaste" + (", R wuerfelt neu" if draw_on and P.reroll_left > 0 else "")
	if cards[0].has("variant"):
		draw_on = false
		head = "WAHLRANG %d" % cards[0]["rank"]
		sub = "%s: eine der beiden Aenderungen gilt ab jetzt" % cards[0]["owner"]
	var named: Array = RuneWindow.head(sim) if sim.runes.on else []
	if not named.is_empty():
		head = named[0]
		sub = named[1]
	_title(122.0, head, Ui.GOLD_HI, sub)    # the taller cards end where they did: the title moved up, the HUD stays free
	var n := cards.size()
	var gap := 36.0
	var x0 := W * 0.5 - (n * CARD_W + (n - 1) * gap) * 0.5
	var y0 := 218.0 + (1.0 - a) * 30.0
	var mouse := Ui.mouse(self)
	for i in n:
		var r := Rect2(x0 + i * (CARD_W + gap), y0, CARD_W, CARD_H)
		if r.has_point(mouse) and sel != i:
			sel = i
		_card(r, cards[i], i == sel, i)
	var back := sim.runes.back_label(sim)
	if draw_on:
		_button(Rect2(W * 0.5 - (150 if back == "" else 315), y0 + CARD_H + 16.0, 300, 42), "NEU WUERFELN  %d" % P.reroll_left, "reroll", false)
	if back != "":
		_button(Rect2(W * 0.5 + (15 if draw_on else -150), y0 + CARD_H + 16.0, 300, 42), back, "back", false)

## The next card in this direction she can take.
func _next_card(k: int, by: int) -> int:
	var cards: Array = sim.progress.choice
	for i in cards.size():
		k = (k + by) % cards.size()
		if not cards[k].get("has", false):
			break
	return k

## The windows of a rune (Runes): in which ability, over which other one.
func _rune_choice(a: float) -> void:
	var cards: Array = sim.progress.choice
	var named := RuneWindow.head(sim)
	_title(122.0, named[0], RuneSigns.col(cards[0]["rune"]), named[1])
	var R := RuneWindow.rects(sim, 218.0 + (1.0 - a) * 30.0)
	var mouse := Ui.mouse(self)
	for i in cards.size():
		var r: Rect2 = R[i]
		var had: bool = cards[i].get("has", false)
		if r.has_point(mouse) and sel != i and not had:
			sel = i
			audio.play("ui_hover", 0.4)
		var label := RuneWindow.ask_card(self, sim, r, cards[i], i == sel, age)
		if label != "":
			_button(Rect2(r.position.x + 32, r.end.y - 62, r.size.x - 64, 42), label, "card%d" % i, i == sel)
			buttons.append({"rect": r, "id": "card%d" % i})
	_button(Rect2(W * 0.5 - 150, (R[0] as Rect2).end.y + 18.0, 300, 42), sim.runes.back_label(sim), "back", false)

## The window of a new package of her hits (Packs, after the bosses of minute 10 and 20): what is new in one line, then
## three large cards, one per form, each with a moving picture of its Ladungshieb thrown with her own ability and its orbs. The form package 1
## has is marked.
const FORM_W := 470.0
const FORM_H := 600.0
func _form_choice(a: float) -> void:
	var cards: Array = sim.progress.choice
	var p: int = cards[0]["pack"]
	var target: int = cards[0]["target"]
	var hits := "%d BIS %d" % [p * 3 + 1, p * 3 + 3]
	_title(100.0, "AUTO-HITS %s" % hits + ("" if p < 2 else " UND DAS FINALE"), Ui.GOLD_HI,
		"Der Boss ist besiegt: drei neue Auto-Hits mit einem eigenen Ladungshieb. Welche Form soll er haben?" if p < 2 else "Der Boss ist besiegt: Der dritte Ladungshieb ist jetzt das Finale mit allen Faehigkeiten. Dazu darfst du die Form des ersten wechseln.")
	var f: Form = sim.packs.spell(sim, target)
	var icon: Texture2D = null if f == null else Ui.ability_icon(f.id)
	var t2: Form = null if f == null else sim.packs.twin(f)
	var el := -1 if f == null else f.el
	var el2 := -1 if t2 == null else t2.el
	var gap := 40.0
	var n := cards.size()
	var x0 := roundf(W * 0.5 - (n * FORM_W + (n - 1) * gap) * 0.5)
	var y0 := 194.0 + (1.0 - a) * 30.0
	var mouse := Ui.mouse(self)
	for i in n:
		var c: Dictionary = cards[i]
		var r := Rect2(x0 + i * (FORM_W + gap), y0, FORM_W, FORM_H)
		if r.has_point(mouse) and sel != i:
			sel = i
			audio.play("ui_hover", 0.4)
		var on := i == sel
		Ui.panel(self, r, Ui.CARD, Ui.GOLD if on else Ui.GOLD_LO, 1.0 if on else 0.0)
		var cx := r.get_center().x
		PackSigns.scene(self, Rect2(r.position + Vector2(20, 20), Vector2(FORM_W - 40.0, 340.0)), c["form"], time, icon, el, el2)
		Ui.diamond(self, r.position.x + 62.0, r.position.y + 412.0, 34.0, PackSigns.DARK, Ui.GOLD_HI if on else Ui.GOLD)
		PackSigns.mark(self, Vector2(r.position.x + 62.0, r.position.y + 412.0), 34.0 / 38.0, c["form"], Ui.GOLD_HI, [el, el2])
		Ui.text(self, Ui.serif_b(), r.position.x + 114.0, r.position.y + 402.0, c["title"], 34, Ui.GOLD_HI if on else Ui.TEXT, 0, 0.8)
		Ui.text(self, Ui.cond_b(), r.position.x + 114.0, r.position.y + 432.0, "FORM FUER PAKET %d" % (target + 1) + ("  -  HAST DU SCHON" if c["held"] else ""), 16, Ui.ACCENT if c["held"] else Ui.MUTED, 0, 0.6)
		draw_multiline_string(Ui.sans(), Vector2(r.position.x + 32, r.position.y + 478.0), c["text"], HORIZONTAL_ALIGNMENT_LEFT, FORM_W - 64.0, 19, 3, Ui.TEXT2)
		_button(Rect2(r.position.x + 32, r.end.y - 62, FORM_W - 64, 42), "BEHALTEN" if c["held"] else "WAEHLEN", "card%d" % i, on)
		buttons.append({"rect": r, "id": "card%d" % i})
	if f != null:
		Ui.text(self, Ui.sans(), W * 0.5, y0 + FORM_H + 18.0, "Paket %d wirft im Ladungshieb: %s%s" % [target + 1, f.title(), "" if t2 == null else " im Wechsel mit " + t2.title()], 18, Ui.TEXT2, 1, 0.8)

## The choice of an element orb from an event of the map (echoice_draw, concept C of K75): three dark cards, the
## chosen one lifted with an amber edge, the glow of its element behind its stone, its name, a band in its colour and
## its key; the hints below. A click on a card, 1-3, left/right and Enter take one (the keys of every choice).
func _element_choice(a: float) -> void:
	var cards: Array = sim.progress.choice
	var n := cards.size()
	var cw := 270.0
	var ch := 300.0
	var gap := 36.0
	var x0 := roundf((W - (n * cw + (n - 1) * gap)) * 0.5)
	var y0 := roundf(H * 0.5 - ch * 0.5) + (1.0 - a) * 30.0
	Ui.text(self, Ui.serif_b(), W * 0.5, y0 - 84.0, "ELEMENTKUGEL WAEHLEN", 39, Ui.TEXT, 1, 0.9)
	Ui.text(self, Ui.sans(), W * 0.5, y0 - 45.0, "Die gewaehlte Kugel fuellt das Behaeltnis ihres Elements.", 20, Ui.TEXT2, 1, 0.7)
	var mouse := Ui.mouse(self)
	for i in n:
		var r := Rect2(x0 + i * (cw + gap), y0, cw, ch)
		if r.has_point(mouse) and sel != i:
			sel = i
			audio.play("ui_hover", 0.4)
		var on := i == sel
		var el: int = cards[i]["el"]
		var ec := Ui.element_col(el)
		var q := Rect2(r.position + Vector2(0, -9.0 if on else 0.0), r.size)
		draw_rect(Rect2(q.position + Vector2(6, 14), q.size), Color(0, 0, 0, 0.5 if on else 0.32))
		Ui.panel(self, q, Color("161B25") if on else Ui.CARD, Ui.ACCENT if on else Color(1, 1, 1, 0.08), 1.0 if on else 0.0)
		var cx := q.get_center().x
		draw_circle(Vector2(cx, q.position.y + 108.0), 75.0 if on else 63.0, Color(ec, 0.22 if on else 0.12))
		Ui.element_gem(self, cx, q.position.y + (99.0 if on else 108.0), 51.0 if on else 45.0, el)
		Ui.text(self, Ui.serif_b(), cx, q.position.y + 192.0, String(cards[i]["title"]).to_upper(), 26, Ui.TEXT if on else Ui.TEXT2, 1, 0.8)
		draw_rect(Rect2(cx - 39.0, q.end.y - 81.0, 78.0, 4.5), Color(ec, 1.0 if on else 0.6))
		_keycap(cx, q.end.y - 42.0, str(i + 1), 1.0 if on else 0.7)
		buttons.append({"rect": q, "id": "card%d" % i})
	var hints := [[["1", "2", "3"], "Direkt nehmen"], [["<", ">"], "Wechseln"], [["Enter"], "Nehmen"]]
	var tw := 0.0
	for h in hints:
		tw += _hint_w(h) + 42.0
	var hx := W * 0.5 - (tw - 42.0) * 0.5
	for h in hints:
		var x := hx
		for k in h[0]:
			x += _keycap(x, y0 + ch + 45.0, k, 1.0, 0) + 6.0
		Ui.text(self, Ui.sans(), x + 6.0, y0 + ch + 45.0, h[1], 18, Ui.TEXT2, 0, 0.6)
		hx += _hint_w(h) + 42.0

## A key on a small cap with its middle (align 1) or its left edge (0) at x; returns its width.
func _keycap(x: float, y: float, label: String, a: float, align: int = 1) -> float:
	var w := maxf(30.0, Ui.text_w(Ui.cond_b(), label, 17) + 18.0)
	var r := Rect2(roundf(x - (w * 0.5 if align == 1 else 0.0)), roundf(y - 15.0), w, 30.0)
	draw_rect(r, Color(0.08, 0.07, 0.09, 0.95 * a))
	draw_rect(r, Color(Ui.GOLD_LO, a), false, 1.5)
	Ui.text(self, Ui.cond_b(), r.get_center().x, y, label, 17, Color(Ui.TEXT, a), 1, 0.5)
	return w

func _hint_w(h: Array) -> float:
	var w := 0.0
	for k in h[0]:
		w += maxf(30.0, Ui.text_w(Ui.cond_b(), k, 17) + 18.0) + 6.0
	return w + 6.0 + Ui.text_w(Ui.sans(), h[1], 18)

func _card(r: Rect2, c: Dictionary, on: bool, index: int) -> void:
	Ui.panel(self, r, Ui.CARD, Ui.GOLD if on else Ui.GOLD_LO, 1.0 if on else 0.0)
	var cx := r.get_center().x
	var y := r.position.y
	if c.get("info", false):
		Ui.text(self, Ui.serif_b(), cx, y + 120, c["title"], 30, Ui.GOLD_HI if on else Ui.TEXT, 1, 0.8)
		Ui.text(self, Ui.cond_b(), cx, y + 170, "MAXIMUM", 16, Ui.GOLD_HI, 1, 0.6)
		for k in 9:
			Ui.diamond(self, cx + (k - 4) * 26.0, y + 214, 7.0, Ui.GOLD, Ui.GOLD_LO)
		draw_multiline_string(Ui.sans(), Vector2(r.position.x + 32, y + 270), c["text"], HORIZONTAL_ALIGNMENT_CENTER, CARD_W - 64, 17, 5, Ui.TEXT2)
		_button(Rect2(r.position.x + 32, r.end.y - 62, CARD_W - 64, 42), "WEITER", "card%d" % index, on)
		return
	if c.get("type", "") == "rune":
		RuneWindow.stone_card(self, sim, r, c, on, age)
		_button(Rect2(r.position.x + 32, r.end.y - 62, CARD_W - 64, 42), "WAEHLEN", "card%d" % index, on)
		return
	var vp: bool = c.has("variant")
	# symbol in its frame
	draw_rect(Rect2(cx - 70, y + 30, 140, 140), Color(0.02, 0.015, 0.02, 1.0))
	draw_rect(Rect2(cx - 70, y + 30, 140, 140), Ui.GOLD if on else Ui.GOLD_LO, false, 2.0)
	var gift: bool = c.get("gift", false)
	if gift:
		# a gift: the stones of its two elements, one of her abilities and one of her weapon
		Ui.element_gem(self, cx - 26, y + 100, 34.0, c["el"])
		Ui.element_gem(self, cx + 26, y + 100, 34.0, c["el2"])
	else:
		pix.items.append([Ui.ability_icon(c["id"]), Rect2(cx - 64, y + 36, 128, 128)])
	Ui.text(self, Ui.serif_b(), cx, y + 204.0, c["title"], 30, Ui.GOLD_HI if on else Ui.TEXT, 1, 0.8)
	# chips: kind and element
	var chips: Array = ["Wahl " + (c["variant"] as String).to_upper(), c["owner"]] if vp else ([c["kind"], c["element"]] if gift else [c["kind"], c["element"], "Aktiv" if c["active"] else "Passiv"])
	var cs := 16                       # the chips stay in the card: with a long name they get smaller
	var cw := chips_w(chips, cs)
	while cs > 11 and cw > CARD_W - 32.0:
		cs -= 1
		cw = chips_w(chips, cs)
	var chx := cx - cw * 0.5
	for s in chips:
		var label := (s as String).to_upper()
		var w := Ui.text_w(Ui.cond_b(), label, cs) + cs + 12.0
		draw_rect(Rect2(chx, y + 232, w, 24), Color(0.12, 0.09, 0.06, 0.95))
		draw_rect(Rect2(chx, y + 232, w, 24), Color(Ui.BRONZE, 0.9), false, 1.0)
		Ui.text(self, Ui.cond_b(), chx + w * 0.5, y + 244, label, cs, Ui.element_col(c["el"]) if s == c["element"] else Ui.TEXT2, 1, 0.6)
		chx += w + 8.0
	# nine ranks: the ones held gold, the one this card gives bright
	var rank: int = c["rank"]
	for k in (0 if gift else 9):
		var px := cx + (k - 4) * 26.0
		if k + 1 < rank:
			Ui.diamond(self, px, y + 284, 7.0, Ui.GOLD, Ui.GOLD_LO)
		elif k + 1 == rank:
			Ui.diamond(self, px, y + 284, 9.0, Color.WHITE.lerp(Ui.GOLD_HI, 0.5 + 0.5 * sin(time * 5.0)), Ui.GOLD_HI)
		else:
			Ui.diamond(self, px, y + 284, 6.0, Color(0.1, 0.08, 0.09), Ui.GOLD_LO)
	var line := ("NEU  -  RANG %d VON 9" if c["new"] else "RANG %d VON 9") % rank
	if vp:
		line = "WAHLRANG %d" % rank
	elif c.get("variants", false):
		line += "  -  WAHLRANG"
	if gift:
		line = "EINMAL JE LAUF  -  OHNE PLATZ"
	if rank == 6 and c["active"]:
		line += "  -  GROSSER SPRUNG"
	var gold: bool = c["new"] or vp or c.get("variants", false)
	Ui.text(self, Ui.cond_b(), cx, y + 310, line, 16, Ui.GOLD_HI if gold else Ui.MUTED, 1, 0.6)
	# above the button: the change a choice replaces, what a new ability reacts with
	var foot: Array = []
	if vp:
		foot = [["Statt: " + c["other"], Ui.MUTED]]
	elif c.has("mates"):
		for m in (c["mates"] as Array).slice(0, 2):
			foot.append(["Reagiert mit %s: %s" % [m["with"], m["name"]], Ui.GOLD])
	elif c.get("variants", false):
		foot = [["Danach waehlst du eine von zwei Aenderungen.", Ui.GOLD]]
	elif c.get("socket", false):
		foot = [["+1 Runenplatz", Ui.GOLD_HI]]
	var fit := card_fit(c, foot.size())
	var size: int = fit["size"]
	draw_multiline_string(Ui.sans(), Vector2(r.position.x + 32, y + 350), c["text"], HORIZONTAL_ALIGNMENT_LEFT, CARD_W - 64, size, fit["lines"], Ui.TEXT2 if not vp else Ui.TEXT)
	var ry: float = y + float(fit["ry"])
	var fn: int = fit["foot"]
	for k in fn:
		var ft: String = foot[k][0]
		Ui.text(self, Ui.sans(), cx, r.end.y - 79.0 - (fn - 1 - k) * FOOT_STEP, ft, Ui.fit_size(Ui.sans(), ft, 15, CARD_W - 64.0, 12), foot[k][1], 1, 0.5)
	# values before and after
	var rs: float = fit["rs"]
	var rf := clampi(int(rs) - 6, 14, 17)
	for row in c["rows"]:
		Ui.text(self, Ui.sans(), r.position.x + 32, ry, row[0], rf, Ui.MUTED, 0, 0.5)
		var changed: bool = row[1] != row[2] and not c["new"]
		var wv := Ui.text(self, Ui.sans_b(), r.end.x - 32, ry, row[2], rf + 1, Ui.UP if changed else Ui.TEXT, 2, 0.5)
		if changed:
			Ui.text(self, Ui.sans(), r.end.x - 32 - wv - 10, ry, row[1] + "  >", rf, Ui.MUTED, 2, 0.5)
		ry += rs
	_button(Rect2(r.position.x + 32, r.end.y - 62, CARD_W - 64, 42), "WAEHLEN", "card%d" % index, on)

## How the text and the values of a card fit between its rank line and what stands above its button. A finished
## ability has up to seven lines of text and six values: first the text gets smaller, then the values move closer,
## then the second line above the button goes, at last the text ends early. Returns {size (of the text), lines (how
## many of it, -1: all), rs (step of the values), ry (middle of the first value, from the top of the card), foot
## (lines kept above the button)}.
static func card_fit(c: Dictionary, foot_n: int) -> Dictionary:
	var f := Ui.sans()
	var size := 19 if c.has("variant") else 17
	var n: int = (c["rows"] as Array).size()
	var rs := 24.0
	var foot := foot_n
	while true:
		var limit := card_limit(foot)
		var bottom := 350.0 - f.get_ascent(size) + f.get_multiline_string_size(c["text"], HORIZONTAL_ALIGNMENT_LEFT, CARD_W - 64, size).y
		var ry := maxf(bottom + 8.0 + rs * 0.5, minf(452.0, limit - rs * 0.5 - (n - 1) * rs))
		if (n == 0 and bottom <= limit) or (n > 0 and ry + (n - 1) * rs + rs * 0.5 <= limit):
			return {"size": size, "lines": -1, "rs": rs, "ry": ry, "foot": foot}
		if size > 14:
			size -= 1
		elif rs > 18.0:
			rs -= 2.0
		elif foot > 1:
			foot -= 1
		else:
			break
	var top := 350.0 - f.get_ascent(size)
	var room := card_limit(foot) - n * rs - 8.0 - top
	return {"size": size, "lines": maxi(1, int(room / f.get_height(size))), "rs": rs, "ry": card_limit(foot) - rs * 0.5 - (n - 1) * rs, "foot": foot}

## Down to where the text and the values of a card may reach, from its top: the button, or the lines above it.
static func card_limit(foot: int) -> float:
	return CARD_H - 70.0 if foot == 0 else CARD_H - 79.0 - (foot - 1) * FOOT_STEP - 16.0

static func chips_w(chips: Array, size: int) -> float:
	var w := 8.0 * (chips.size() - 1)
	for s in chips:
		w += Ui.text_w(Ui.cond_b(), (s as String).to_upper(), size) + size + 12.0
	return w

func _life() -> void:
	var r := Rect2(W * 0.5 - 330, 340, 660, 330)
	Ui.panel(self, r, Ui.CARD, Ui.GOLD_LO)
	Ui.text(self, Ui.serif_b(), W * 0.5, r.position.y + 62, "LEBEN VERLOREN", 40, Ui.HP, 1, 0.9)
	Ui.piece(self, "divider", W * 0.5, r.position.y + 100)
	for i in Sim.LIVES:
		Ui.piece(self, "heart_0" if i < sim.lives else "heart_1", W * 0.5 + (i - (Sim.LIVES - 1) * 0.5) * 44.0, r.position.y + 140)
	Ui.text(self, Ui.sans(), W * 0.5, r.position.y + 190, "Noch %d Leben. Du stehst wieder auf, die Gegner um dich weichen." % sim.lives, 19, Ui.TEXT2, 1, 0.6)
	if sim.last_hurt != "":
		Ui.text(self, Ui.sans(), W * 0.5, r.position.y + 220, "Gefallen durch: " + sim.last_hurt, 17, Ui.MUTED, 1, 0.6)
	_button(Rect2(W * 0.5 - 130, r.end.y - 72, 260, 46), "WEITER", "continue")
	if sim.story.life_text != "":        # a line of the story, rarely
		Ui.text(self, Ui.book(), W * 0.5, r.end.y + 58, sim.story.life_text, 32, Color(Chronicle.INK, clampf((age - 0.6) / 1.2, 0.0, 1.0)), 1, 0.8)

func _end() -> void:
	var t := int(sim.time)
	@warning_ignore("integer_division")
	var rows: Array = [["Zeit", "%02d:%02d" % [t / 60, t % 60]], ["Stufe", str(sim.progress.level)], ["Aktiv", _build_line(sim.abilities.active)], ["Passiv", _build_line(sim.abilities.passive)],
		["Besiegte Gegner", str(sim.kills)], ["Besiegte Eliten", str(sim.elite_kills)], ["Schaden", str(int(sim.damage_dealt))],
		["Erlittene Treffer", str(sim.hits_taken)], ["Perfekt ausgewichen", str(sim.perfect_dodges)], ["Geschosse zerschnitten", str(sim.shots_cut)]]
	if not sim.won and sim.last_hurt != "":
		rows.append(["Gefallen durch", sim.last_hurt])
	# the card grows with its rows and the account below them (the boss test has none)
	var shows_account := not sim.account.frozen
	var h := 200.0 + rows.size() * 31.0 + (216.0 if shows_account else 0.0) + 110.0
	var r := Rect2(W * 0.5 - 400, roundf((H - h) * 0.5), 800, h)
	Ui.panel(self, r, Ui.CARD, Ui.GOLD if sim.won else Ui.GOLD_LO, 1.0 if sim.won else 0.0)
	# the title: the level done after its final boss (dwp_complete_title), the clock survived in a level without a boss
	# place, or the fall; below it the level of the campaign
	var title := ("SIEG" if sim.done_title == "" else sim.done_title) if sim.won else "GEFALLEN"
	var fs := 52
	while fs > 30 and Ui.text_w(Ui.serif_b(), title, fs) > r.size.x - 80.0:
		fs -= 2
	Ui.text(self, Ui.serif_b(), W * 0.5, r.position.y + 70, title, fs, Ui.GOLD_HI if sim.won else Ui.HP, 1, 0.9)
	Ui.piece(self, "divider", W * 0.5, r.position.y + 114)
	var where := String(sim.level.get("name", "Versunkener Tempel"))
	Ui.text(self, Ui.sans(), W * 0.5, r.position.y + 146, where + (" - 30 Minuten ueberstanden" if sim.won and sim.done_title == "" else ""), 20, Ui.MUTED, 1, 0.6)
	var y := r.position.y + 200.0
	for row in rows:
		Ui.text(self, Ui.sans(), r.position.x + 150, y, row[0], 20, Ui.MUTED, 0, 0.5)
		var room := r.size.x - 300.0 - Ui.text_w(Ui.sans(), row[0], 20) - 16.0       # long names get smaller
		var vs := Ui.fit_size(Ui.serif_b(), row[1], 20, room, 13)
		Ui.text(self, Ui.serif_b(), r.end.x - 150, y, DamageMeter.fit(Ui.serif_b(), row[1], room, vs), vs, Ui.TEXT, 2, 0.5)
		draw_line(Vector2(r.position.x + 150, y + 15), Vector2(r.end.x - 150, y + 15), Color(Ui.GOLD_LO, 0.25), 1.0)
		y += 31.0
	if shows_account:
		_crystals(Rect2(r.position.x + 100, y + 6.0, r.size.x - 200, 96))
		_account(Rect2(r.position.x + 150, y + 102.0, r.size.x - 300, 100))
	var MR := end_meter_rect()
	Ui.panel(self, MR, Ui.CARD, Ui.GOLD_LO)
	draw_rect(Rect2(MR.position.x + 16, MR.position.y + 17, 3, 14), Ui.ACCENT)
	Ui.text(self, Ui.cond_b(), MR.position.x + 30, MR.position.y + 24, "SCHADENSMESSER", 17, Ui.TEXT2, 0, 0.4)
	DamageMeter.menu_draw(self, sim, end_meter(), DamageMeter.mode, Ui.mouse(self), pix.items)
	# after a won level the next one, if it is open (round_menu_labels, campaign_next_available)
	var leave_label := "ZUM TITEL" if to_title else "BEENDEN"
	if next_open():
		_button(Rect2(W * 0.5 - 375, r.end.y - 76, 240, 48), "NAECHSTES LEVEL", "next")
		_button(Rect2(W * 0.5 - 120, r.end.y - 76, 240, 48), "NEUER LAUF", "restart", false)
		_button(Rect2(W * 0.5 + 135, r.end.y - 76, 240, 48), leave_label, "leave", false)
	else:
		_button(Rect2(W * 0.5 - 270, r.end.y - 76, 250, 48), "NEUER LAUF", "restart")
		_button(Rect2(W * 0.5 + 20, r.end.y - 76, 250, 48), leave_label, "leave", false)

## The level was done after its final boss and the next one of the campaign is open (campaign_next_available).
## Not after the trial of the runes: the next level would be a real game that writes the save game.
func next_open() -> bool:
	if sim.runes.on:
		return false
	return sim.won and sim.done_title != "" and sim.level_index + 1 < Campaign.count() and sim.account.unlocked(sim.level_index + 1, dev)

## What the run brought the account (run_end_draw): the bar of the account level runs up, then the talent points won or
## the experience to the next level. A click skips the run of the bar.
func _account(box: Rect2) -> void:
	var s := sim.account.summary()
	var k := clampf((age - END_BAR_FROM) / END_BAR_LEN, 0.0, 1.0)
	var ke := 1.0 - pow(1.0 - k, 3.0)
	var pr := Account.progress_of(lerpf(float(s["xp0"]), float(s["xp1"]), ke))
	draw_line(box.position, Vector2(box.end.x, box.position.y), Color(Ui.GOLD_LO, 0.6), 1.0)
	var y := box.position.y + 28.0
	Ui.text(self, Ui.serif_b(), box.position.x, y, "Kontostufe %d" % int(pr[0]), 22, Ui.TEXT, 0, 0.6)
	Ui.text(self, Ui.sans(), box.end.x, y, "+%d Erfahrung" % roundi(float(s["xp"]) * ke), 18, Ui.MUTED, 2, 0.5)
	var bar := Rect2(box.position.x, y + 22.0, box.size.x, 12.0)
	draw_rect(bar, Color(0.03, 0.03, 0.05, 0.95))
	var part := clampf(float(pr[1]) / maxf(1.0, float(pr[2])), 0.0, 1.0)
	if part > 0.0:
		Ui.fade_v(self, Rect2(bar.position, Vector2(bar.size.x * part, bar.size.y)), ACCOUNT_HI, ACCOUNT_LO)
	draw_rect(bar, Color(Ui.GOLD_LO, 0.8), false, 1.0)
	if k >= 1.0:
		var n := int(s["points"])
		if n > 0:
			var pulse := 0.75 + 0.25 * sin(time * 7.0)
			Ui.text(self, Ui.sans_b(), box.get_center().x, bar.end.y + 26.0, "+%d Talentpunkt%s" % [n, "e" if n > 1 else ""], 20, Color(ACCOUNT_HI, pulse), 1, 0.6)
		else:
			Ui.text(self, Ui.sans(), box.get_center().x, bar.end.y + 26.0, "Naechste Kontostufe in %d Erfahrung" % ceili(float(pr[2]) - float(pr[1])), 18, Ui.TEXT2, 1, 0.5)

## The particles of the run by element (run_end_draw): a crystal in the colour of each, its number running up.
func _crystals(box: Rect2) -> void:
	var shown: Array = []
	for e in ElementBank.COUNT:
		if sim.bank.run[e] > 0.0:
			shown.append(e)
	draw_line(box.position, Vector2(box.end.x, box.position.y), Color(Ui.GOLD_LO, 0.6), 1.0)
	if shown.is_empty():
		Ui.text(self, Ui.sans(), box.get_center().x, box.position.y + 52.0, "Keine Elementarpartikel gesammelt", 18, Ui.MUTED, 1, 0.5)
		return
	var k := clampf((age - 0.4) / 1.6, 0.0, 1.0)
	var ke := 1.0 - pow(1.0 - k, 3.0)
	var cell := minf(110.0, box.size.x / shown.size())
	var x := box.get_center().x - cell * shown.size() * 0.5 + cell * 0.5
	for e in shown:
		var c := Vector2(x, box.position.y + 34.0)
		var col: Color = AbilityData.ramp(e)[2]
		_crystal(c, 18.0, col.darkened(0.6))
		_crystal(c, 18.0 * (0.3 + 0.7 * ke), col)
		Ui.text(self, Ui.serif_b(), x, box.position.y + 68.0, "+%d" % roundi(sim.bank.run[e] * ke), 18, Ui.TEXT, 1, 0.6)
		Ui.text(self, Ui.sans(), x, box.position.y + 86.0, ElementBank.NAMES[e], 15, Ui.MUTED, 1, 0.5)
		x += cell

## A six-sided crystal of half height h: its lit left side, its shaded right side.
func _crystal(c: Vector2, h: float, col: Color) -> void:
	var w := h * 0.6
	var top := c + Vector2(0, -h)
	var low := c + Vector2(0, h)
	draw_colored_polygon(PackedVector2Array([top, c + Vector2(-w, -h * 0.4), c + Vector2(-w, h * 0.4), low]), col.lightened(0.25))
	draw_colored_polygon(PackedVector2Array([top, c + Vector2(w, -h * 0.4), c + Vector2(w, h * 0.4), low]), col)
	draw_line(top, low, Color(1, 1, 1, 0.45 * col.v), 1.5)

## A half of the build in one line: every ability with its rank.
func _build_line(list: Array) -> String:
	var parts: Array = []
	for f in list:
		parts.append("%s %d" % [f.title(), f.rank])
	return "keine" if parts.is_empty() else ", ".join(parts)

func _element() -> void:
	var el := held
	var R: Array = AbilityData.ramp(el)
	# the banner
	var bw := 420.0
	Ui.panel(self, Rect2((W - bw) * 0.5, 24, bw, 34), Color(0.05, 0.06, 0.1, 0.94), Ui.GOLD_LO)
	Ui.text(self, Ui.cond_b(), W * 0.5, 41, "PAUSE - ELEMENT EINSETZEN", 15, Ui.TEXT, 1, 0.6)
	# the containers over the veil, the held one as an empty socket
	Hud.draw_orbs(self, sim, el, time)
	# her weapon and the six places, large
	var rects := _slot_rects()
	var na := AbilityData.slots(true)
	var wk := Elements.weapon_slot()
	var first: Rect2 = rects[wk]
	var panel := _slot_panel()
	Ui.panel(self, panel, Color(0.05, 0.06, 0.1, 0.94), Ui.GOLD_LO)
	Ui.text(self, Ui.cond_b(), first.position.x, EL_Y - 18.0, "WAFFE", 14, Ui.ACCENT, 0, 0.5)
	Ui.text(self, Ui.cond_b(), (rects[0] as Rect2).position.x, EL_Y - 18.0, "AKTIV", 14, Ui.ACCENT, 0, 0.5)
	Ui.text(self, Ui.cond_b(), (rects[na] as Rect2).position.x, EL_Y2 - 18.0, "PASSIV", 14, Ui.ACCENT, 0, 0.5)
	var mouse := Ui.mouse(self)
	var q: Rect2 = rects[clampi(el_sel, 0, rects.size() - 1)]
	# chosen with the keys the orb floats above the socket it would go into (K85)
	var rest := Vector2(q.get_center().x, q.position.y - 24.0)
	if _slot_ok(el_sel, el):
		rest = (_sock_pos(q, 0, 1) if el_sel == wk else _sock_pos(q, _sock(el_sel, el), Abilities.sockets(sim.abilities.at_slot(el_sel)))) + Vector2(0.0, -22.0)
	var tok := rest + Vector2(0.0, 2.0 * sin(time * 5.5)) if by_keys and not dragging else mouse
	# dashes from the container to the element at the pointer
	var o := Hud.orb_pos(el)
	var d := o.distance_to(tok)
	var k := 0.0
	while k < d:
		draw_line(o.lerp(tok, k / d), o.lerp(tok, minf(1.0, (k + 6.0) / d)), Color(R[1], 0.9), 2.0, true)
		k += 11.0
	for i in rects.size():
		var r: Rect2 = rects[i]
		var f: Form = sim.abilities.at_slot(i)
		var ok := _slot_ok(i, el)
		var on := i == el_sel
		draw_rect(r.grow(2), Color(0.16, 0.12, 0.07, 1.0) if on and ok else Color(0.07, 0.07, 0.1, 1.0))
		draw_rect(r.grow(2), (Ui.ACCENT if ok else Ui.HP) if on else Color(1, 1, 1, 0.1), false, 2.0 if on else 1.0)
		if i == wk:
			# K85: her weapon and its one socket
			pix.items.append([Ui.tex("eqi_weapon_%s_0" % ("mage" if sim.arcane.enabled else "samurai")), Rect2(r.position + Vector2(10, 10), Vector2(64, 64))])
			if not ok:
				draw_rect(r, Color(0, 0, 0, 0.5))
			_socket(_sock_pos(r, 0, 1), sim.elements.weapon_el, on and ok)
			Ui.text(self, Ui.sans_b(), r.get_center().x, r.end.y + 14.0, "Auto-Hit", 14, Color("F3EAD8"), 1, 0.6)
		elif f != null:
			pix.items.append([Ui.ability_icon(f.id), Rect2(r.position + Vector2(10, 10), Vector2(64, 64))])
			if not ok:
				draw_rect(r, Color(0, 0, 0, 0.5))
			var sn := Abilities.sockets(f)
			var aim := _sock(i, el) if on and ok else -1
			for j in sn:
				_socket(_sock_pos(r, j, sn), f.el if j == 0 else f.el2, aim == j)
			Ui.text(self, Ui.sans_b(), r.get_center().x, r.end.y + 14.0, _short(f.title()), 14, Color("F3EAD8"), 1, 0.6)
		else:
			Ui.text(self, Ui.sans(), r.get_center().x, r.get_center().y, "leer", 16, Color("7E869E"), 1, 0.4)
	_preview(q, el_sel, el)
	# the element at the pointer: a soft light, a bright drop of the element in a dark rim and its sign
	for j in 4:
		draw_circle(tok, 22.0 - j * 3.0, Color(R[1], 0.12))
	draw_circle(tok, 16.0, Ui.VOID)
	draw_circle(tok, 14.5, R[1])
	draw_circle(tok, 12.5, R[2])
	draw_circle(tok + Vector2(-3, -4), 5.0, Color(1, 1, 1, 0.35))
	var sign := Ui.tex("elem_%d" % el)
	draw_texture_rect(sign, Rect2(tok.x - 8.5, tok.y - 7.5, 17, 17), false, Color(0, 0, 0, 0.6))
	draw_texture_rect(sign, Rect2(tok.x - 8, tok.y - 8, 16, 16), false, Color.WHITE)
	Ui.text(self, Ui.cond(), W * 0.5, 78, "Halten und ziehen oder Pfeile und Enter - Hoch/Runter: anderer Sockel - E: naechstes Element - Rechtsklick oder Esc: zuruecklegen", 17, Ui.TEXT2, 1, 0.8)

## A socket of a place (K85): the orb in it as a plaque, an empty one as a dark hollow with a rim; the socket the held
## orb would go into glows in the colour of that orb.
func _socket(p: Vector2, el: int, aim: bool) -> void:
	if aim:
		draw_circle(p, 16.0 + 1.5 * sin(time * 7.0), Color(AbilityData.ramp(held)[1], 0.4))
	if el >= 0:
		_badge(p.x, p.y, el)
	else:
		draw_circle(p, 11.0, Ui.VOID)
		draw_circle(p, 9.5, Color(0.12, 0.11, 0.15))
		draw_arc(p, 9.5, 0.0, TAU, 24, Color(Ui.GOLD_LO, 0.95), 1.5, true)
		draw_circle(p + Vector2(-2.5, -3.0), 2.0, Color(1, 1, 1, 0.12))
	if aim:
		draw_arc(p, 12.5, 0.0, TAU, 28, Ui.ACCENT, 2.0, true)

## An element an ability carries: a small round plaque at the corner of its place.
func _badge(x: float, y: float, el: int) -> void:
	var R: Array = AbilityData.ramp(el)
	draw_circle(Vector2(x, y), 11.0, Ui.VOID)
	draw_circle(Vector2(x, y), 10.0, R[3])
	draw_circle(Vector2(x, y), 9.0, (R[3] as Color).lerp(R[2], 0.5))
	draw_texture_rect(Ui.tex("elem_%d" % el), Rect2(x - 6, y - 6, 12, 12), false, Color.WHITE)

func _short(t: String) -> String:
	return t if t.length() <= 12 else t.substr(0, 11) + "."

## The card beside the places, at the height of the marked one: what the ability becomes with the element, or why it cannot take it.
func _preview(q: Rect2, k: int, el: int) -> void:
	var cw := 380.0
	var weapon := k == Elements.weapon_slot()
	var f: Form = sim.abilities.at_slot(k)
	var ok := _slot_ok(k, el)
	var sock := -1 if weapon else _sock(k, el)
	var title := ""
	var sub := ""
	var txt := ""
	var old := -1
	var pv := {}
	var name := AbilityData.element_name(el)
	if weapon:
		# K85: the orb in the socket of her weapon
		title = String(WeaponElements.DEFS[el]["title"]) if ok and WeaponElements.DEFS.has(el) else "Auto-Hit"
		sub = "Auto-Hit + %s" % name
		txt = "%s\nGilt in diesem Lauf fuer alle Hits, denen die Talente kein Element geben." % WeaponElements.TEXT[el] if ok else "Traegt schon %s." % name
		old = sim.elements.weapon_el if ok else -1
	elif ok:
		pv = sim.abilities.preview(f, el, sock)
		title = pv["title"]
		sub = "%s + %s" % [pv["form"], name] if sock == 0 else "Zweiter Sockel: %s + %s" % [AbilityData.element_name(f.el), name]
		txt = pv["text"]
		old = pv["old"]
	elif f == null:
		title = "Leerer Platz"
		txt = "Hier liegt noch keine Faehigkeit."
	else:
		title = f.title()
		txt = "Traegt schon %s." % name if f.el == el else "Nimmt kein Element auf."
	var font := Ui.sans()
	var th := font.get_multiline_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, cw - 28.0, 16, -1).y
	var ch := (78.0 if ok else 46.0) + th + (34.0 if ok else 14.0) + (20.0 if old >= 0 else 0.0)
	var pan := _slot_panel()
	var cx := pan.position.x - cw - 10.0
	var cy := clampf(q.position.y, pan.position.y, maxf(pan.position.y, 830.0 - ch))     # the hearts below stay free
	var r := Rect2(cx, cy, cw, ch)
	Ui.panel(self, r, Ui.CARD, Ui.GOLD if ok else Ui.GOLD_LO)
	if ok:
		if weapon or sock == 1:
			# the ability (her weapon) stays what it is: its picture and the orb that joins it
			pix.items.append([Ui.tex("eqi_weapon_%s_0" % ("mage" if sim.arcane.enabled else "samurai")) if weapon else Ui.ability_icon(f.id), Rect2(cx + 14, cy + 14, 44, 44)])
			Ui.text(self, Ui.serif_b(), cx + 70, cy + 36, "+", 22, Ui.GOLD_HI, 1, 0.6)
			if sock == 1 and not pv["same"]:
				pix.items.append([Ui.ability_icon(Abilities.fassung(f.id, el)), Rect2(cx + 82, cy + 14, 44, 44)])     # the version its Ladungshieb mixes in
			else:
				var R: Array = AbilityData.ramp(el)
				draw_circle(Vector2(cx + 104, cy + 36), 19.0, Ui.VOID)
				draw_circle(Vector2(cx + 104, cy + 36), 17.5, R[3])
				draw_circle(Vector2(cx + 104, cy + 36), 15.5, (R[3] as Color).lerp(R[2], 0.5))
				draw_texture_rect(Ui.tex("elem_%d" % el), Rect2(cx + 94, cy + 26, 20, 20), false, Color.WHITE)
		else:
			pix.items.append([Ui.ability_icon(f.id), Rect2(cx + 14, cy + 14, 44, 44)])
			Ui.text(self, Ui.serif_b(), cx + 70, cy + 36, ">", 20, Ui.GOLD_HI, 1, 0.6)
			pix.items.append([Ui.ability_icon(Abilities.fassung(f.id, el)), Rect2(cx + 82, cy + 14, 44, 44)])
		Ui.text(self, Ui.serif_b(), cx + 140, cy + 26, title, 20, Ui.element_col(el), 0, 0.7)
		Ui.text(self, Ui.sans(), cx + 140, cy + 48, sub, 15, Ui.MUTED, 0, 0.5)
		var ty := cy + 78.0
		if old >= 0:
			Ui.text(self, Ui.sans_b(), cx + 14, ty + 6, "Ersetzt %s." % AbilityData.element_name(old), 15, Ui.HP, 0, 0.5)
			ty += 20.0
		draw_multiline_string(font, Vector2(cx + 14, ty + 12), txt, HORIZONTAL_ALIGNMENT_LEFT, cw - 28.0, 16, -1, Ui.TEXT2)
		Ui.text(self, Ui.sans_b(), cx + 14, cy + ch - 18, "Loslassen: verknuepfen" if dragging else "Klick oder Enter: verknuepfen", 15, Color("8FB6FF"), 0, 0.5)
	else:
		Ui.text(self, Ui.serif_b(), cx + 14, cy + 22, title, 19, Ui.TEXT, 0, 0.6)
		draw_multiline_string(font, Vector2(cx + 14, cy + 50), txt, HORIZONTAL_ALIGNMENT_LEFT, cw - 28.0, 16, -1, Color(0.85, 0.3, 0.3) if f != null or weapon else Ui.MUTED)
