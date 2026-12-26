class_name Screens
extends Control
## The windows of a run in the look of K75: the choice of a level-up (concept C: the game darkened, a mark with the
## level, cards with symbol, name, ranks, text and values before and after), the window of a lost life, the end of the
## run with its numbers, the pause with its tabs (PauseMenu; Ausruestung and Talente are the character window and the
## talent window); the windows of the runes are RuneWindow.
## The windows only report what the player chose; main hands it to the game logic.

signal restart
signal leave
signal next_level
signal quit

const W := 1920.0
const H := 1080.0
const CARD_W := 410.0
const CARD_H := 640.0             # finished abilities need the room (user 24.12.2026: the offer shows them)
const CIRCLE_W := 400.0            # the panel with her elements beside the abilities on offer
const FOOT_STEP := 20.0           # step of the lines above the button of a card
const END_BAR_FROM := 0.5         # the bar of the account level on the end screen runs from here for END_BAR_LEN s
const END_BAR_LEN := 1.3
const ACCOUNT_HI := Color("9CC8FF")   # the account: blue beside the golden experience of the run
const ACCOUNT_LO := Color("4F86D6")

var sim: Sim
var audio: Sfx
var mode := ""                    # "", "choice", "life", "end", "pause", "gear", "talents"
var age := 0.0
var sel := 0
var paused := false
var choose := -1                  # the card the player took (main reads it once)
var reroll := false               # "Neu wuerfeln" was pressed (main reads it once)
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
var map: MapOverlay               # the map over the running game [Tab]; main sets it
var hud: Hud                      # its minimap takes clicks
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

## The character window and the talent window hold the game; the map does not.
func holding() -> bool:
	return gear_open or talent_open

## The map over the running game on or off ([Tab]): it stays on until Tab is pressed again and hides under windows.
func switch_map() -> void:
	map.on = not map.on
	audio.play("ui_click" if map.on else "ui_back", 0.8)

## Opens the pause (Esc) at tab t, -1 the one of the last pause (pause_tab_get); not over another window or after the
## run.
func open_pause(t: int = -1) -> bool:
	if sim.over or sim.life_lost or sim.story.telling() or not sim.progress.choice.is_empty() or sim.course.passing():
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
	elif gear_open:
		m = "gear"
	elif talent_open:
		m = "talents"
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
				if (sim.progress.choice[sel] as Dictionary).get("type", "") in ["rune", "socket", "swap"]:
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

func _input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
		mouse_guard = false
	if sim.story.telling():
		tale.input(ev)
		get_viewport().set_input_as_handled()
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
	if mode == "" and not paused and map != null and _map_input(ev):
		get_viewport().set_input_as_handled()
		return
	if mode == "" and ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode in [KEY_T, KEY_C]:
		if (open_talents() if ev.physical_keycode == KEY_T else open_gear()):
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

## Tab or M switches the map; over the game its wheel and the right click are for the map, on the minimap a left click sets a
## mark and a right click takes one away. True when the event was for a map.
func _map_input(ev: InputEvent) -> bool:
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode in [KEY_TAB, KEY_M]:
		switch_map()
		return true
	if not (ev is InputEventMouseButton and ev.pressed):
		return false
	var p := Ui.mouse(self)
	if map.on:
		match ev.button_index:
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				map.turn(1 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
				return true
			MOUSE_BUTTON_RIGHT:
				audio.play("ui_click" if map.click(p) else "ui_back", 0.7)
				return true
		return false
	var w := hud.minimap_at(p) if hud != null else Vector2.INF
	if w == Vector2.INF or not (ev.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]):
		return false
	if ev.button_index == MOUSE_BUTTON_LEFT:
		sim.markers.add(w.x, w.y, U.size, Time.get_ticks_msec())
		audio.play("ui_click", 0.7)
		mouse_guard = true         # she does not walk to the corner
	elif sim.markers.remove_near(w.x, w.y, 14.0 / Hud.MAP_K, 9.0 / Hud.MAP_K):
		audio.play("ui_back", 0.7)
	return true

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
		draw_rect(Rect2(0, 0, W, H), Color(0.01, 0.008, 0.02, 0.62 * a))
		match mode:
			"choice":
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
	if RuneWindow.asks(sim):
		_rune_choice(a)
		return
	var draw_on: bool = P.choice_source == "levelup" and not cards[0].get("info", false)
	var head := "TRUHE" if P.choice_source == "chest" else "STUFE %d" % P.level
	var sub := ("Eine freie Wahl - " if P.choice_source == "chest" else "") + "Waehle mit Klick, Enter oder Leertaste" + (", R wuerfelt neu" if draw_on and P.reroll_left > 0 else "")
	var named := RuneWindow.head(sim)
	if not named.is_empty():
		head = named[0]
		sub = named[1]
	_title(122.0, head, Ui.GOLD_HI, sub)    # the taller cards end where they did: the title moved up, the HUD stays free
	var n := cards.size()
	var gap := 36.0
	var circle := shows_circle(cards)
	var x0 := W * 0.5 - (n * CARD_W + (n - 1) * gap + ((gap + CIRCLE_W) if circle else 0.0)) * 0.5
	var y0 := 218.0 + (1.0 - a) * 30.0
	var mouse := Ui.mouse(self)
	for i in n:
		var r := Rect2(x0 + i * (CARD_W + gap), y0, CARD_W, CARD_H)
		if r.has_point(mouse) and sel != i:
			sel = i
		_card(r, cards[i], i == sel, i)
	if circle:                         # her elements, and what the chosen card would join (user 26.12.2026)
		ElementCircle.panel(self, Rect2(x0 + n * (CARD_W + gap), y0, CIRCLE_W, CARD_H), sim.abilities, cards[sel], time)
	var back := sim.runes.back_label(sim)
	if draw_on:
		_button(Rect2(W * 0.5 - (150 if back == "" else 315), y0 + CARD_H + 16.0, 300, 42), "NEU WUERFELN  %d" % P.reroll_left, "reroll", false)
	if back != "":
		_button(Rect2(W * 0.5 + (15 if draw_on else -150), y0 + CARD_H + 16.0, 300, 42), back, "back", false)

## Do these cards offer abilities? Then her elements stand beside them.
static func shows_circle(cards: Array) -> bool:
	return cards.all(func(c): return not c.has("type") and not c.get("info", false))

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
	# symbol in its frame
	draw_rect(Rect2(cx - 70, y + 30, 140, 140), Color(0.02, 0.015, 0.02, 1.0))
	draw_rect(Rect2(cx - 70, y + 30, 140, 140), Ui.GOLD if on else Ui.GOLD_LO, false, 2.0)
	pix.items.append([Ui.ability_icon(c["id"]), Rect2(cx - 64, y + 36, 128, 128)])
	Ui.text(self, Ui.serif_b(), cx, y + 204.0, c["title"], 30, Ui.GOLD_HI if on else Ui.TEXT, 1, 0.8)
	# chips: kind and element
	var chips: Array = [c["kind"], c["element"], "Aktiv" if c["active"] else "Schutz"]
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
	for k in 9:
		var px := cx + (k - 4) * 26.0
		if k + 1 < rank:
			Ui.diamond(self, px, y + 284, 7.0, Ui.GOLD, Ui.GOLD_LO)
		elif k + 1 == rank:
			Ui.diamond(self, px, y + 284, 9.0, Color.WHITE.lerp(Ui.GOLD_HI, 0.5 + 0.5 * sin(time * 5.0)), Ui.GOLD_HI)
		else:
			Ui.diamond(self, px, y + 284, 6.0, Color(0.1, 0.08, 0.09), Ui.GOLD_LO)
	var line := ("NEU  -  RANG %d VON 9" if c["new"] else "RANG %d VON 9") % rank
	if rank == 6 and c["active"]:
		line += "  -  GROSSER SPRUNG"
	var gold: bool = c["new"] or c.get("socket", false)
	Ui.text(self, Ui.cond_b(), cx, y + 310, line, 16, Ui.GOLD_HI if gold else Ui.MUTED, 1, 0.6)
	# above the button: what a new ability reacts with, the socket a rank brings
	var foot: Array = []
	if c.has("mates"):
		for m in (c["mates"] as Array).slice(0, 2):
			foot.append(["Reagiert mit %s: %s" % [m["with"], m["name"]], Ui.GOLD])
	elif c.get("socket", false):
		foot = [["+1 Runenplatz", Ui.GOLD_HI]]
	var fit := card_fit(c, foot.size())
	var size: int = fit["size"]
	draw_multiline_string(Ui.sans(), Vector2(r.position.x + 32, y + 350), c["text"], HORIZONTAL_ALIGNMENT_LEFT, CARD_W - 64, size, fit["lines"], Ui.TEXT2)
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
	var size := 17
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
	var t := int(sim.clock())
	@warning_ignore("integer_division")
	var rows: Array = [["Zeit", "%02d:%02d" % [t / 60, t % 60]], ["Stufe", str(sim.progress.level)], ["Zauber", _build_line(sim.abilities.active)], ["Schutz", _build_line(sim.abilities.passive)],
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
func next_open() -> bool:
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
