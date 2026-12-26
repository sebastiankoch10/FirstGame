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
var backdrop := Backdrop.new()    # the game behind a window, out of focus
const PAGES := ["pause", "gear", "talents"]      # the modes of the pause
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
	add_child(backdrop)
	backdrop.visible = false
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
	talent_win.framed = true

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
	var g := paused and pause.tab == PauseMenu.HERO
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
	return open_pause(PauseMenu.HERO)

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
		if not (m in PAGES and mode in PAGES):      # from page to page of the pause the picture behind stays blurred
			age = 0.0
		mode = m
		sel = 0
		hover = ""
	age += dt
	backdrop.visible = mode in ["choice", "life", "end"] + PAGES
	pause.visible = paused and mode in PAGES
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
	if paused and mode in PAGES:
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

## The damage meter in the window of the end of a run, right below her build.
func end_meter() -> Rect2:
	return Rect2(END.position.x + 670.0, END.position.y + 446.0, END.size.x - 730.0, END.size.y - 446.0 - 52.0)

func _button(r: Rect2, label: String, id: String, strong: bool = true) -> void:
	var over := r.has_point(Ui.mouse(self))
	if over and hover != id:
		hover = id
		audio.play("ui_hover", 0.4)
	Ui.button(self, r, label, 0 if strong else 1, over)
	buttons.append({"rect": r, "id": id})

## A button beside the main thing; `may` false: it stands there, but does nothing now.
func quiet_button(r: Rect2, label: String, id: String, may: bool = true) -> void:
	if may:
		_button(r, label, id, false)
	else:
		Ui.button(self, r, label, 1)
		draw_rect(r.grow(2.0), Color(0.02, 0.02, 0.03, 0.55))

func _draw() -> void:
	buttons.clear()
	pix.items.clear()
	if mode != "" and mode != "tale":
		var a := clampf(age / 0.18, 0.0, 1.0)
		backdrop.set_amount(a)
		match mode:
			"choice":
				_choice(a)
			"life":
				_life()
			"end":
				_end()
	pix.queue_redraw()

func _choice(a: float) -> void:
	var cards: Array = sim.progress.choice
	if sel >= cards.size() or cards[sel].get("has", false):
		sel = maxi(0, cards.find_custom(func(c): return not c.get("has", false)))
	if RuneWindow.asks(sim):
		_rune_choice(a)
	else:
		ChoiceWindow.draw(self, a)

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
	RuneSigns.stone(self, Vector2(W * 0.5, 54.0), 36.0, cards[0]["rune"], 0.8)
	Ui.text(self, Ui.serif_b(), W * 0.5, 116.0, named[0], 40, Ui.GOLD_HI, 1, 0.9)
	Ui.text(self, Ui.sans(), W * 0.5, 156.0, named[1], 23, Ui.TEXT2, 1, 0.8)
	var R := RuneWindow.rects(sim, 234.0 + (1.0 - a) * 26.0)
	var mouse := Ui.mouse(self)
	var hits: Array = []
	for i in cards.size():
		var had: bool = cards[i].get("has", false)
		if (R[i] as Rect2).has_point(mouse) and sel != i and not had:
			sel = i
			audio.play("ui_hover", 0.4)
		var r: Rect2 = R[i]
		if i == sel:
			r.position.y -= 10.0
		var label := RuneWindow.ask_card(self, sim, r, cards[i], i == sel, age, hits, mouse)
		if label != "":
			if i == sel:
				var b := Rect2(r.get_center().x - 105.0, r.end.y - 25.0, 210.0, 50.0)
				Ui.button(self, b, label, 0, b.has_point(mouse))
			buttons.append({"rect": r.merge(Rect2(r.position, r.size + Vector2(0, 26))), "id": "card%d" % i})
	quiet_button(Rect2(W * 0.5 - 150, (R[0] as Rect2).end.y + 52.0, 300, 46), sim.runes.back_label(sim), "back")
	ChoiceWindow.tips(self, sim, hits, mouse)

func _life() -> void:
	var r := Rect2(W * 0.5 - 300, 356, 600, 300)
	Ui.window(self, r)
	var cx := W * 0.5
	Ui.text(self, Ui.serif_b(), cx, r.position.y + 66, "Gefallen", 48, Ui.HP, 1, 0.9)
	for i in Sim.LIVES:
		Ui.piece(self, "heart_0" if i < sim.lives else "heart_1", cx + (i - (Sim.LIVES - 1) * 0.5) * 48.0, r.position.y + 130)
	Ui.text(self, Ui.sans_b(), cx, r.position.y + 178, "Letztes Leben" if sim.lives == 1 else "Noch %d Leben" % sim.lives, 23, Ui.TEXT, 1, 0.7)
	if sim.last_hurt != "":
		Ui.text(self, Ui.sans(), cx, r.position.y + 210, "durch " + sim.last_hurt, 19, Ui.MUTED, 1, 0.6)
	_button(Rect2(cx - 120, r.end.y - 27, 240, 54), "Aufstehen", "continue")
	if sim.story.life_text != "":        # a line of the story, rarely
		Ui.text(self, Ui.book(), cx, r.end.y + 78, sim.story.life_text, 32, Color(Chronicle.INK, clampf((age - 0.6) / 1.2, 0.0, 1.0)), 1, 0.8)

const END := Rect2(230, 84, 1460, 876)

## The end of a run: its numbers and what it brought her left, her build and the damage right.
func _end() -> void:
	var t := int(sim.clock())
	@warning_ignore("integer_division")
	var rows: Array = [["Zeit", "%02d:%02d" % [t / 60, t % 60]], ["Stufe", str(sim.progress.level)],
		["Gegner besiegt", PauseMenu.number(sim.kills)], ["Eliten besiegt", str(sim.elite_kills)], ["Schaden", PauseMenu.number(sim.damage_dealt)],
		["Getroffen worden", str(sim.hits_taken)], ["Perfekt ausgewichen", str(sim.perfect_dodges)], ["Geschosse zerschnitten", str(sim.shots_cut)]]
	if not sim.won and sim.last_hurt != "":
		rows.append(["Gefallen durch", sim.last_hurt])
	Ui.window(self, END)
	var cx := END.get_center().x
	# the title: the level done after its final boss (dwp_complete_title), the clock survived in a level without a boss
	# place, or the fall; below it the level of the campaign
	var title := ("Sieg" if sim.done_title == "" else sim.done_title) if sim.won else "Gefallen"
	Ui.fade_v(self, Rect2(END.position, Vector2(END.size.x, 170)), Color(Ui.GOLD if sim.won else Ui.HP, 0.16), Color(Ui.GOLD if sim.won else Ui.HP, 0.0))
	Ui.text(self, Ui.serif_b(), cx, END.position.y + 68, title, Ui.fit_size(Ui.serif_b(), title, 56, END.size.x - 200.0, 30), Ui.GOLD_HI if sim.won else Ui.HP, 1, 0.9)
	Ui.text(self, Ui.sans(), cx, END.position.y + 118, String(sim.level.get("name", "Versunkener Tempel")), 22, Ui.TEXT2, 1, 0.6)
	var x0 := END.position.x + 60.0
	var x1 := x0 + 540.0
	var y := END.position.y + 178.0
	Ui.section(self, x0, x1, y, "Lauf")
	y += 36.0
	for row in rows:
		var room := x1 - x0 - Ui.text_w(Ui.sans(), row[0], 20) - 20.0       # long names get smaller
		var vs := Ui.fit_size(Ui.sans_b(), row[1], 20, room, 14)
		Ui.row(self, x0, x1, y, row[0], DamageMeter.fit(Ui.sans_b(), row[1], room, vs), 20)
		draw_rect(Rect2(x0, y + 16.0, x1 - x0, 1), Ui.LINE)
		y += 33.0
	if not sim.account.frozen:           # the boss test has none
		y = END.end.y - 304.0
		Ui.section(self, x0, x1, y, "Mitgenommen")
		_crystals(Rect2(x0, y + 12.0, x1 - x0, 96))
		_account(Rect2(x0, y + 112.0, x1 - x0, 100))
	# her build
	var bx := x1 + 70.0
	var bx1 := END.end.x - 60.0
	y = END.position.y + 178.0
	Ui.section(self, bx, bx1, y, "Zauber")
	var A: Array = sim.abilities.active + sim.abilities.passive
	var w := (bx1 - bx - 20.0) * 0.5
	for i in A.size():
		@warning_ignore("integer_division")
		_build_tile(Rect2(bx + (i % 2) * (w + 20.0), y + 24.0 + (i / 2) * 94.0, w, 82.0), A[i])
	var M := end_meter()
	Ui.section(self, bx, bx1, M.position.y - 24.0, "Schadensmesser")
	DamageMeter.menu_draw(self, sim, M, DamageMeter.mode, Ui.mouse(self), pix.items)
	# after a won level the next one, if it is open (round_menu_labels, campaign_next_available)
	var labels: Array = [["Neuer Lauf", "restart"], ["Zum Titel" if to_title else "Beenden", "leave"]]
	if next_open():
		labels.push_front([next_label(), "next"])
	var bw := 250.0
	for i in labels.size():
		_button(Rect2(cx + (i - labels.size() * 0.5) * (bw + 18.0) + 9.0, END.end.y - 28.0, bw, 56.0), labels[i][0], labels[i][1], i == 0)

## An ability of the build: its sign, name, rank and runes.
func _build_tile(r: Rect2, f: Form) -> void:
	Ui.field(self, r)
	var icon := Rect2(r.position + Vector2(8, 8), Vector2(66, 66))
	draw_texture_rect(Ui.ability_icon(f.id), icon, false)
	draw_rect(icon, Ui.GOLD_LO, false, 1.0)
	var x := icon.end.x + 14.0
	var w := Ui.text(self, Ui.sans(), r.end.x - 12.0, r.position.y + 24.0, "Rang %d" % f.rank, 17, Ui.MUTED, 2, 0.5)
	Ui.text(self, Ui.sans_b(), x, r.position.y + 24.0, f.title(), Ui.fit_size(Ui.sans_b(), f.title(), 20, r.end.x - x - w - 24.0, 13), Ui.TEXT, 0, 0.6)
	for j in maxi(f.runes.size(), Runes.sockets(f.rank)):
		var p := Vector2(x + 13.0 + j * 30.0, r.position.y + 56.0)
		if j < f.runes.size():
			RuneSigns.stone(self, p, 13.5, f.runes[j])
		else:
			RuneSigns.socket(self, p, 13.5)

## The level was done after its final boss and the next one of the campaign is open (campaign_next_available). Behind a
## Zwischenlevel it is open however that ended.
func next_open() -> bool:
	return (sim.won and sim.done_title != "" or sim.inter != null) and sim.level_index + 1 < Campaign.count() and sim.account.unlocked(sim.level_index + 1, dev)

## Where it leads: to the next level, or first into the Zwischenlevel behind this one.
func next_label() -> String:
	return "Naechstes Level" if sim.inter != null or not Campaign.has_inter(sim.level_index) else "Zwischenlevel"

## What the run brought the account (run_end_draw): the bar of the account level runs up, then the talent points won or
## the experience to the next level. A click skips the run of the bar.
func _account(box: Rect2) -> void:
	var s := sim.account.summary()
	var k := clampf((age - END_BAR_FROM) / END_BAR_LEN, 0.0, 1.0)
	var ke := 1.0 - pow(1.0 - k, 3.0)
	var pr := Account.progress_of(lerpf(float(s["xp0"]), float(s["xp1"]), ke))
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
		Ui.text(self, Ui.sans_b(), x, box.position.y + 68.0, "+%d" % roundi(sim.bank.run[e] * ke), 18, Ui.TEXT, 1, 0.6)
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
