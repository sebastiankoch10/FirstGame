class_name TestRoomUi
extends Control
## The picture and the input of the test room (troom_draw_gui, troom_list_draw, troom_list_step, troom_menu_step):
## the damage box under the minimap, DPS above the dummy, the answer to the last click, the list of all 120 abilities
## at the left edge [L] and the test menu [P] over the darkened room (it holds the game). It comes after the screens in
## the layer, so it gets the input first; a press on the list or on a place of the bar does not make her walk.
## The list (user 16.12.2026): a click puts an ability on place 1 of its group, a drag to the right carries it onto
## place 1, 2 or 3 of the bar (the fitting ones light up, the others dim), a drag up or down and the wheel scroll.
## Below: the rank 1-9 of the chosen place (a click on a place of the bar chooses it), A/B for its choice ranks 3, 6, 9,
## Plaetze leeren and Fusion. The menu keeps the two columns of GameMaker at 1.5 times their size.

const W := 1920.0
const H := 1080.0
const S := 1.5                    # the GUI of GameMaker (1280 x 720) to this one
const LX := 16.0                  # the list: below the lines of the test (top left), above the key hint (bottom left)
const LY := 150.0
const LW := 430.0
const RH := 42.0
const VIS := 13
const TOP := LY + 106.0
const BOTTOM := TOP + VIS * RH
const FY := BOTTOM + 8.0
const LH := FY + 150.0 - LY
const BX := 1545.0                # the damage box, below the minimap
const BY := 310.0
const BW := 345.0
const BH := 123.0
const TEAL := Color8(130, 210, 200)
const DIM := Color8(185, 178, 165)
const SEL := Color("22304A")
const NOTE_COL := Color8(255, 140, 120)
const DPS_COL := Color8(255, 226, 150)

var sim: Sim
var room: TestRoom
var screens: Screens
var cam: Camera3D
var audio: Sfx
var scroll := 0.0                 # pixels of the list scrolled; whole rows are drawn
var mode := ""                    # the press on the list: "wait" (on a row), "drag", "scroll", "rank"
var row := -1
var press := Vector2.ZERO
var scroll0 := 0.0
var time := 0.0
var force_mouse := Vector2.INF    # pictures: the pointer stands here
var strip := PacksStrip.new()     # prototype "ein Zauber je Hieb" [H]

func setup(s: Sim, sc: Screens, camera: Camera3D, sfx: Sfx) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # the symbols of the abilities
	sim = s
	room = s.room
	screens = sc
	cam = camera
	audio = sfx
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.setup(s)
	strip.show_behind_parent = true    # the menu [P] darkens it like the room
	add_child(strip)

func _mouse() -> Vector2:
	return force_mouse if force_mouse != Vector2.INF else Ui.mouse(self)

func _process(dt: float) -> void:
	time += dt
	if not _free():
		mode = ""
	queue_redraw()

## The room is in play: no window, no pause, no end (the list and P act only then).
func _free() -> bool:
	return screens.mode == "" and not screens.paused and not sim.over

func open_panel() -> void:
	room.panel = true
	mode = ""
	audio.play("ui_click", 0.8)

func close_panel() -> void:
	room.panel = false
	audio.play("ui_back", 0.8)
	screens.mouse_guard = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)   # the press that closed it does not walk

# ---------------------------------------------------------------- geometry

static func list_rect() -> Rect2:
	return Rect2(LX, LY, LW, LH)

static func rank_rect() -> Rect2:
	return Rect2(LX + 16.0, FY + 28.0, LW - 32.0, 32.0)

static func rank_at(p: Vector2) -> int:
	var r := rank_rect()
	return 1 + clampi(int(floorf((p.x - r.position.x) / (r.size.x / 9.0))), 0, 8)

func first() -> int:
	return roundi(scroll / RH)

func scroll_by(px: float) -> void:
	scroll = clampf(scroll + px, 0.0, maxf(0.0, (TestRoom.book().size() - VIS) * RH))

## Index in the book of the row under p, -1 outside the rows.
func row_at(p: Vector2) -> int:
	if not Rect2(LX, TOP, LW - 12.0, BOTTOM - TOP).has_point(p):
		return -1
	var i := first() + int(floorf((p.y - TOP) / RH))
	return i if i < TestRoom.book().size() else -1

## The places of the bar (troom_slots_gui): {r, g (0 active, 1 passive), i (place 0-2)}.
static func slots() -> Array:
	var out: Array = []
	for g in 2:
		for i in AbilityData.slots(g == 0):
			out.append({"r": Rect2((Hud.ACTIVE_X if g == 0 else Hud.PASSIVE_X) + i * Hud.PITCH, Hud.SLOT_Y, Hud.SIZE, Hud.SIZE), "g": g, "i": i})
	return out

static func slot_at(p: Vector2) -> Dictionary:
	for q in slots():
		if (q["r"] as Rect2).grow(3.0).has_point(p):
			return q
	return {}

## The buttons below the rank: A/B for the three choice ranks (only when the chosen place has them), Plaetze leeren,
## Fusion (troom_list_buttons).
func list_buttons() -> Array:
	var out: Array = []
	var f := room.entry(sim)
	var aw := (LW - 32.0 - 16.0) / 3.0
	if room.has_choices(sim, f):
		for k in 3:
			out.append({"id": "ab", "r": (k + 1) * 3, "rect": Rect2(LX + 16.0 + k * (aw + 8.0), FY + 70.0, aw, 30.0)})
	var hw := (LW - 40.0) / 2.0
	out.append({"id": "clear", "r": 0, "rect": Rect2(LX + 16.0, FY + 108.0, hw, 34.0)})
	out.append({"id": "fuse", "r": 0, "rect": Rect2(LX + 24.0 + hw, FY + 108.0, hw, 34.0)})
	return out

## The buttons of the menu (troom_buttons) in GameMaker's units times S: {id, r, label, on}. Built anew every frame.
func buttons() -> Array:
	var out: Array = []
	var x0 := 350.0
	var yy := 88.0
	var bw := 270.0
	var bh := 24.0
	var gap := 6.0
	var tw := floorf((bw - 2.0 * gap) / 3.0)
	# column 1: dummy, figure, equipment, minute
	_btn(out, "dummy", x0, yy, bw, bh, "Puppe entfernen" if room.dummy_index(sim) >= 0 else "Puppe aufstellen", false)
	yy += bh + gap
	_btn(out, "meter", x0, yy, bw, bh, "Schadenszaehler zuruecksetzen", false)
	yy += bh + gap * 3.0 + 18.0
	_btn(out, "lv-1", x0, yy, tw, bh, "Stufe -1", false)
	_btn(out, "lv+1", x0 + tw + gap, yy, tw, bh, "Stufe +1", false)
	_btn(out, "lv+10", x0 + 2.0 * (tw + gap), yy, tw, bh, "Stufe +10", false)
	yy += bh + gap
	_btn(out, "tp10", x0, yy, tw, bh, "+10 Punkte", false)
	_btn(out, "tp100", x0 + tw + gap, yy, tw, bh, "+100 Punkte", false)
	_btn(out, "respec", x0 + 2.0 * (tw + gap), yy, tw, bh, "Talente neu", false)
	yy += bh + gap
	_btn(out, "talents", x0, yy, bw, bh, "Talente verteilen (T)", false)
	yy += bh + gap
	_btn(out, "heal", x0, yy, bw, bh, "Voll heilen", false)
	yy += bh + gap
	_btn(out, "god", x0, yy, bw, bh, "Unverwundbar: " + ("an" if sim.cheat_god else "aus"), sim.cheat_god)
	yy += bh + gap
	_btn(out, "oneshot", x0, yy, bw, bh, "Jeder Treffer toetet: " + ("an" if sim.cheat_oneshot else "aus"), sim.cheat_oneshot)
	yy += bh + gap * 3.0 + 18.0
	_btn(out, "gear1", x0, yy, tw, bh, "Magisch", false)
	_btn(out, "gear2", x0 + tw + gap, yy, tw, bh, "Selten", false)
	_btn(out, "gear3", x0 + 2.0 * (tw + gap), yy, tw, bh, "Legendaer", false)
	yy += bh + gap
	_btn(out, "gear0", x0, yy, bw, bh, "Ausruestung ablegen", false)
	yy += bh + gap * 3.0 + 18.0
	_btn(out, "min-5", x0, yy, tw, bh, "Minute -5", false)
	_btn(out, "min-1", x0 + tw + gap, yy, tw, bh, "Minute -1", false)
	_btn(out, "min+1", x0 + 2.0 * (tw + gap), yy, tw, bh, "Minute +1", false)
	yy += bh + gap
	_btn(out, "min+5", x0, yy, tw, bh, "Minute +5", false)
	# column 2: enemies, bosses
	var x2 := 660.0
	var y2 := 88.0
	var sw := 270.0
	var hw := floorf((sw - gap) / 2.0)
	var kinds: Array = TestRoom.KINDS
	for i in kinds.size():
		_btn(out, "en:" + String(kinds[i][0]), x2 + (i % 2) * (hw + gap), y2 + int(i / 2.0) * (bh + gap), hw, bh, kinds[i][1], false)
	y2 += ceilf(kinds.size() / 2.0) * (bh + gap)
	_btn(out, "cnt-", x2, y2, 26.0, bh, "-", false)
	_btn(out, "count", x2 + 28.0, y2, hw - 56.0, bh, "Anzahl: %d" % room.count, false)
	_btn(out, "cnt+", x2 + hw - 26.0, y2, 26.0, bh, "+", false)
	_btn(out, "clear", x2 + hw + gap, y2, hw, bh, "Monster entfernen", false)
	y2 += bh + gap * 3.0 + 18.0
	var bl := TestRoom.boss_list()
	for i in bl.size():
		_btn(out, "boss:" + String(bl[i][0]), x2 + (i % 2) * (hw + gap), y2 + int(i / 2.0) * (bh + gap), hw, bh, bl[i][1], false)
	y2 += ceilf(bl.size() / 2.0) * (bh + gap)
	_btn(out, "noboss", x2, y2, sw, bh, "Boss entfernen", false)
	_btn(out, "close", x2, 560.0, sw, 30.0, "Zurueck ins Spiel (P)", false)   # GameMaker 640: above the bar here
	return out

func _btn(out: Array, id: String, x: float, y: float, w: float, h: float, label: String, on: bool) -> void:
	out.append({"id": id, "r": Rect2(x * S, y * S, w * S, h * S), "label": label, "on": on, "col": 0 if x < 640.0 else 1})

# ---------------------------------------------------------------- input

func _input(ev: InputEvent) -> void:
	if room == null:
		return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
		screens.mouse_guard = false
	if room.panel:
		_panel_input(ev)
		get_viewport().set_input_as_handled()
		return
	if not _free():
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.physical_keycode == KEY_P:
			open_panel()
			get_viewport().set_input_as_handled()
			return
		if ev.physical_keycode == KEY_L:
			room.show_list = not room.show_list
			mode = ""
			audio.play("ui_click" if room.show_list else "ui_back", 0.7)
			get_viewport().set_input_as_handled()
			return
		if ev.physical_keycode == KEY_H:
			room.turn_packs(sim)
			audio.play("ui_click", 0.7)
			get_viewport().set_input_as_handled()
			return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed and strip.click(_mouse()):
		audio.play("ui_click", 0.7)
		_take()
		return
	if room.show_list:
		_list_input(ev)

func _panel_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode in [KEY_P, KEY_ESCAPE]:
		close_panel()
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		var p := _mouse()
		for b in buttons():
			if (b["r"] as Rect2).has_point(p):
				audio.play("ui_click", 0.7)
				action(b["id"])
				return

func _list_input(ev: InputEvent) -> void:
	var p := _mouse()
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and list_rect().has_point(p):
			scroll_by((3.0 if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN else -3.0) * RH)
			get_viewport().set_input_as_handled()
			return
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			mode = ""
			var q := slot_at(p)
			if not q.is_empty():
				room.sel = Vector2i(q["g"], q["i"])
				audio.play("ui_click", 0.6)
				_take()
				return
			if not list_rect().has_point(p):
				return
			_take()
			var r := row_at(p)
			if r >= 0:
				mode = "wait"
				row = r
				press = p
				scroll0 = scroll
				return
			if rank_rect().has_point(p):
				mode = "rank"
				room.set_rank(sim, rank_at(p))
				return
			for b in list_buttons():
				if (b["rect"] as Rect2).has_point(p):
					audio.play("ui_click", 0.7)
					match String(b["id"]):
						"clear":
							room.clear_places(sim)
						"fuse":
							room.fuse(sim)
						_:
							room.variant(sim, int(b["r"]))
					return
			return
		match mode:                   # the button is up
			"wait":
				mode = ""
				room.put(sim, TestRoom.book()[row], 0)
				audio.play("spell_select", 0.6)
			"drag":
				mode = ""
				drop(p)
			_:
				mode = ""
	elif ev is InputEventMouseMotion:
		match mode:
			"wait":                   # a move to the right carries, up or down scrolls
				var d := p - press
				if (d.x > 10.0 and d.x >= absf(d.y) * 0.6) or p.x > LX + LW:
					mode = "drag"
				elif absf(d.y) > 6.0:
					mode = "scroll"
			"scroll":
				scroll = scroll0
				scroll_by(press.y - p.y)
			"rank":
				room.set_rank(sim, rank_at(p))

## The press is ours: she does not walk while it is held.
func _take() -> void:
	screens.mouse_guard = true
	get_viewport().set_input_as_handled()

## The carried ability let go at p: on a fitting place it goes there.
func drop(p: Vector2) -> void:
	var q := slot_at(p)
	if q.is_empty() or row < 0:
		return
	var id: int = TestRoom.book()[row]
	var act := AbilityData.is_active(id)
	if int(q["g"]) != (0 if act else 1):
		audio.play("ui_back", 0.7)
		room.say("Aktive nur auf die drei linken Plaetze" if act else "Passive nur auf die drei rechten Plaetze")
		return
	room.put(sim, id, int(q["i"]))
	audio.play("spell_select", 0.6)

## A button of the menu (troom_action).
func action(id: String) -> void:
	match id:
		"dummy":
			if room.dummy_index(sim) >= 0:
				room.remove_dummy(sim)
			else:
				room.spawn_dummy(sim)
		"meter":
			room.reset_meter(sim)
		"lv-1", "lv+1", "lv+10":
			room.level(sim, {"lv-1": -1, "lv+1": 1, "lv+10": 10}[id])
		"tp10", "tp100":
			room.points(sim, 10 if id == "tp10" else 100)
		"respec":
			room.respec(sim)
		"talents":
			close_panel()
			screens.open_talents()
		"heal":
			room.heal(sim)
		"god":
			sim.cheat_god = not sim.cheat_god
		"oneshot":
			sim.cheat_oneshot = not sim.cheat_oneshot
		"gear1", "gear2", "gear3":
			room.gear(sim, {"gear1": 1, "gear2": 2, "gear3": 3}[id])
		"gear0":
			room.gear(sim, -1)
		"min-5", "min-1", "min+1", "min+5":
			room.set_minute(sim, room.minute + {"min-5": -5, "min-1": -1, "min+1": 1, "min+5": 5}[id])
		"count":
			room.count = TestRoom.count_step(room.count, 1)
		"cnt+":
			room.count = TestRoom.count_step(room.count, 2)
		"cnt-":
			room.count = TestRoom.count_step(room.count, -1)
		"clear":
			room.clear_enemies(sim)
		"noboss":
			room.clear_boss(sim)
		"close":
			close_panel()
		_:
			if id.begins_with("en:"):
				room.spawn(sim, id.substr(3), room.count)
			elif id.begins_with("boss:"):
				close_panel()
				room.boss(sim, id.substr(5))

# ---------------------------------------------------------------- drawing

func _draw() -> void:
	if room == null:
		return
	_dps_label()
	_damage_box()
	if not room.panel:
		if room.show_list and _free():
			_list()
		_note(W * 0.5 - 420.0, 858.0 if sim.heavy.packs == null else 790.0, 840.0)
		return
	_menu()

## DPS of the dummy, in the world under the menu: below its feet on a dark plate (GameMaker wrote it above the head,
## where the numbers of its hits rise).
func _dps_label() -> void:
	var i := room.dummy_index(sim)
	if i < 0 or cam == null:
		return
	var x := sim.horde.x[i]
	var y := sim.horde.y[i]
	var p3 := U.to3(x, y, sim.map.floor_h(x, y))
	if cam.is_position_behind(p3):
		return
	var q := cam.unproject_position(p3) + Vector2(0, 30)
	var t := "DPS %d" % roundi(room.dps())
	var w := Ui.text_w(Ui.serif_b(), t, 20)
	draw_rect(Rect2(q.x - w * 0.5 - 10.0, q.y - 15.0, w + 20.0, 30.0), Color(Color8(12, 10, 18), 0.72))
	Ui.text(self, Ui.serif_b(), q.x, q.y, t, 20, DPS_COL, 1, 0.6)

## The damage box (always): the dummy's meter and the minute; the key of the menu below it.
func _damage_box() -> void:
	var r := Rect2(BX, BY, BW, BH)
	draw_rect(r, Color(Ui.PANEL, 0.88))
	draw_rect(r, Color(1, 1, 1, 0.12), false, 1.0)
	draw_rect(Rect2(BX, BY, 4.0, BH), Ui.GOLD)
	Ui.text(self, Ui.sans_b(), BX + 16.0, BY + 20.0, "Trainingspuppe", 19, Ui.GOLD_HI, 0, 0.5)
	Ui.text(self, Ui.cond(), BX + BW - 14.0, BY + 21.0, "Minute %d" % room.minute, 16, Ui.MUTED, 2, 0.5)
	Ui.text(self, Ui.sans_b(), BX + 16.0, BY + 50.0, "DPS (5 s): %d" % roundi(room.dps()), 18, Ui.TEXT, 0, 0.5)
	Ui.text(self, Ui.sans(), BX + 16.0, BY + 76.0, "Gesamt: %d in %.1f s" % [roundi(room.total), room.seconds()], 16, Ui.TEXT2, 0, 0.5)
	Ui.text(self, Ui.sans(), BX + 16.0, BY + 100.0, "Groesster Treffer: %d" % roundi(room.maxhit), 16, Ui.TEXT2, 0, 0.5)
	if not room.panel:
		Ui.text(self, Ui.cond_b(), BX + 4.0, BY + BH + 20.0, "P: Testmenue", 18, Ui.TEXT2, 0, 0.8)
		if sim.hero.klass == "samurai":
			Ui.text(self, Ui.cond_b(), BX + 4.0, BY + BH + 44.0, "H: Hiebe %s" % ("wie im Spiel" if sim.heavy.packs != null else "in Paketen (Probe)"), 18, Ui.TEXT2, 0, 0.8)

## The answer to the last click on a dark backing (troom_note_draw).
func _note(x: float, y: float, w: float) -> void:
	if room.note_t <= 0.0:
		return
	var f := Ui.sans_b()
	var sz := f.get_multiline_string_size(room.note, HORIZONTAL_ALIGNMENT_CENTER, w - 24.0, 18)
	draw_rect(Rect2(x, y - 6.0, w, sz.y + 12.0), Color(Color8(12, 10, 18), 0.85))
	draw_multiline_string(f, Vector2(x + 12.0, y + f.get_ascent(18)), room.note, HORIZONTAL_ALIGNMENT_CENTER, w - 24.0, 18, -1, NOTE_COL)

## A button of the kit: hover framed in amber, a switch that is on filled amber (mv3_button).
func _button(r: Rect2, label: String, hover: bool, on: bool, bold: bool) -> void:
	draw_rect(r, PauseMenu.CARD_HI if hover else Color("161A23"))
	if on:
		draw_rect(r, Ui.ACCENT)
	draw_rect(r, Ui.ACCENT if hover else Color(1, 1, 1, 0.12), false, 1.0)
	var t := label.to_upper()
	var f := Ui.cond_b() if bold else Ui.cond()
	var sz := 17
	while sz > 12 and Ui.text_w(f, t, sz) > r.size.x - 10.0:
		sz -= 1
	Ui.text(self, f, r.get_center().x, r.get_center().y, t, sz, PauseMenu.INK if on else Ui.TEXT, 1, 0.0)

## The list of all 120 abilities (troom_list_draw): head with the chosen place, rows, scroll bar, rank, A/B, buttons;
## the places of the bar lit while carrying, the icon at the pointer.
func _list() -> void:
	var m := _mouse()
	var B := TestRoom.book()
	var f := room.entry(sim)
	if f != null:
		room.rank = f.rank
	var sel := f.id if f != null else -1
	var drag := mode == "drag"
	var R := list_rect()
	draw_rect(R, Color(Ui.PANEL, 0.92))
	draw_rect(R, Color(1, 1, 1, 0.1), false, 1.0)
	Ui.text(self, Ui.cond_b(), LX + 14.0, LY + 18.0, "FAEHIGKEITEN", 16, Ui.GOLD, 0, 0.4)
	Ui.text(self, Ui.cond(), LX + LW - 14.0, LY + 18.0, "L: ausblenden", 15, DIM, 2, 0.4)
	var where := "Platz %d %s" % [room.sel.y + 1, "aktiv" if room.sel.x == 0 else "passiv"]
	if f == null:
		Ui.text(self, Ui.serif_b(), LX + 14.0, LY + 52.0, where + " leer", 28, Ui.GOLD_HI, 0, 0.6)
	else:
		var xx := LX + 14.0
		var parts := [TestRoom.no_text(TestRoom.book_no(sel)), "Rang %d" % f.rank, room.picks_text(sim, sel)]
		for k in 3:
			if parts[k] == "":
				continue
			if k > 0:
				Ui.diamond(self, xx + 12.0, LY + 53.0, 3.5, Ui.GOLD)
				xx += 24.0
			xx += Ui.text(self, Ui.serif_b(), xx, LY + 52.0, parts[k], 28, Ui.GOLD_HI, 0, 0.6)
	Ui.text(self, Ui.sans(), LX + 14.0, LY + 84.0, (AbilityData.title(sel) + " - " + where) if f != null else "Klick: Platz 1, Ziehen: Platz 1-3", 16, Ui.TEXT, 0, 0.5)
	draw_line(Vector2(LX + 8.0, TOP - 6.0), Vector2(LX + LW - 8.0, TOP - 6.0), Ui.GOLD, 1.0)
	var top := first()
	for k in VIS:
		var i := top + k
		if i >= B.size():
			break
		var id: int = B[i]
		var ry := TOP + k * RH
		var act := AbilityData.is_active(id)
		var slot := room.slot_of(sim, id)
		var rr := Rect2(LX + 4.0, ry + 1.0, LW - 16.0, RH - 3.0)
		if id == sel:
			draw_rect(rr, SEL)
			draw_rect(rr, Ui.GOLD, false, 1.0)
		elif slot >= 0:
			draw_rect(rr, Color(PauseMenu.CARD_HI, 0.95))
		elif (not drag and rr.has_point(m)) or (drag and i == row):
			draw_rect(rr, Color(PauseMenu.CARD_HI, 0.7))
		Ui.text(self, Ui.cond_b(), LX + 12.0, ry + RH * 0.5, TestRoom.no_text(i + 1), 17, Ui.GOLD_HI if act else TEAL, 0, 0.4)
		draw_texture_rect(Ui.ability_icon(id), Rect2(LX + 52.0, ry + 3.0, 36.0, 36.0), false)
		Ui.text(self, Ui.sans(), LX + 98.0, ry + RH * 0.5, AbilityData.title(id), 17, Ui.TEXT, 0, 0.4)
		if not act:
			Ui.text(self, Ui.cond(), LX + LW - (48.0 if slot >= 0 else 20.0), ry + RH * 0.5, "passiv", 15, TEAL, 2, 0.4)
		if slot >= 0:
			var bx := LX + LW - 40.0
			draw_rect(Rect2(bx, ry + 10.0, 22.0, 22.0), Ui.GOLD)
			Ui.text(self, Ui.cond_b(), bx + 11.0, ry + 21.0, str(slot + 1), 16, PauseMenu.INK, 1, 0.0)
	var n := B.size()                 # the scroll bar
	var th := maxf(24.0, (BOTTOM - TOP) * VIS / n)
	var ty := TOP + (BOTTOM - TOP - th) * top / maxf(1.0, n - VIS)
	draw_rect(Rect2(LX + LW - 8.0, TOP, 3.0, BOTTOM - TOP), Color(1, 1, 1, 0.08))
	draw_rect(Rect2(LX + LW - 9.0, ty, 5.0, th), Ui.GOLD)
	Ui.text(self, Ui.cond(), LX + 16.0, FY + 12.0, "Rang fuer " + where, 15, Ui.GOLD, 0, 0.4)
	var rk := rank_rect()
	var cw := rk.size.x / 9.0
	for r in 9:
		var c := Rect2(rk.position.x + r * cw, rk.position.y, cw - 3.0, rk.size.y)
		var cur := r == room.rank - 1
		var on := r < room.rank
		draw_rect(c, Ui.ACCENT if cur else (Color("2A3142") if on else PauseMenu.CARD_LO))
		draw_rect(c, Ui.GOLD_HI if cur else Color(1, 1, 1, 0.1), false, 1.0)
		Ui.text(self, Ui.cond_b(), c.get_center().x, c.get_center().y, str(r + 1), 17, PauseMenu.INK if cur else (Ui.TEXT if on else Ui.MUTED), 1, 0.0)
	var Bt := list_buttons()
	if Bt.size() == 2 and f != null:
		Ui.text(self, Ui.cond(), LX + 16.0, FY + 85.0, "Keine Wahlraenge", 16, DIM, 0, 0.4)
	var fk := room.fusion_key(sim, f)
	for b in Bt:
		var r: Rect2 = b["rect"]
		var lit: bool = b["id"] == "ab" and room.pick_of(sim, f, int(b["r"])) == "b"
		var label := "Plaetze leeren" if b["id"] == "clear" else ("Fusion" if b["id"] == "fuse" else "%s %d: %s" % ["Fusion" if fk != "" else "Rang", int(b["r"]), "B" if lit else "A"])
		_button(r, label, r.has_point(m), lit, b["id"] != "ab")
	# the places of the bar: the chosen one framed; while carrying the fitting ones lit with their number, the others dim
	var want := (0 if AbilityData.is_active(B[row]) else 1) if drag and row >= 0 else -1
	var pulse := 0.6 + 0.4 * sin(time * 8.0)
	for q in slots():
		var r: Rect2 = q["r"]
		if not drag:
			if q["g"] == room.sel.x and q["i"] == room.sel.y:
				draw_rect(r.grow(2.0), Color("8FC4FF"), false, 2.0)
			continue
		if q["g"] != want:
			draw_rect(r, Color(0, 0, 0, 0.62))
			continue
		draw_rect(r, Color(Ui.GOLD_HI, 0.1 + 0.12 * pulse))
		if r.grow(3.0).has_point(m):
			draw_rect(r, Color(1, 1, 1, 0.3))
		draw_rect(r.grow(2.5), Color(Ui.GOLD_HI, pulse), false, 2.0)
		var tag := Rect2(r.get_center().x - 12.0, r.position.y - 30.0, 24.0, 21.0)
		draw_rect(tag, Color(Color8(12, 10, 18), 0.85))
		Ui.text(self, Ui.cond_b(), tag.get_center().x, tag.get_center().y, str(int(q["i"]) + 1), 17, Ui.GOLD_HI, 1, 0.0)
	if drag and row >= 0:
		var id: int = B[row]
		draw_texture_rect(Ui.ability_icon(id), Rect2(m.x - 24.0, m.y - 24.0, 48.0, 48.0), false)
		draw_rect(Rect2(m.x - 25.0, m.y - 25.0, 50.0, 50.0), Ui.GOLD_HI, false, 1.5)
		var tg := Rect2(m.x - 21.0, m.y + 28.0, 42.0, 21.0)
		draw_rect(tg, Color(Color8(12, 10, 18), 0.85))
		Ui.text(self, Ui.cond_b(), tg.get_center().x, tg.get_center().y, TestRoom.no_text(row + 1), 16, Ui.GOLD_HI, 1, 0.0)

## The menu over the darkened room (troom_draw_gui): heading, a heading above every group, the buttons in two columns
## (a row of one column takes the regular cut when one of its labels needs it), the answer to the last click.
func _menu() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(Color8(8, 10, 20), 0.82))
	draw_rect(Rect2(W * 0.5 - 18.0, 15.0, 36.0, 4.5), Ui.ACCENT)
	Ui.text(self, Ui.serif_b(), W * 0.5, 44.0, "TESTRAUM", 34, Ui.TEXT, 1, 0.6)
	Ui.text(self, Ui.sans(), W * 0.5, 80.0, "Faehigkeiten: Liste am linken Rand im Spiel (L blendet sie aus und ein)", 18, Ui.TEXT2, 1, 0.5)
	var m := _mouse()
	var Bs := buttons()
	var bl := TestRoom.boss_list()
	var heads := {"dummy": "Puppe", "lv-1": "Figur  (Stufe %d, %d Talentpunkte)" % [sim.progress.level, sim.talents.points_free(sim)],
		"gear1": "Ausruestung (ein Teil je Klick)", "min-5": "Spielminute %d (Staerke der Monster)" % room.minute, "en:warrior": "Monster rufen",
		"boss:" + String(bl[0][0]): "Bosse (alle Faehigkeiten)"}
	var tight := {}
	for b in Bs:
		var r: Rect2 = b["r"]
		if Ui.text_w(Ui.cond_b(), String(b["label"]).to_upper(), 17) > r.size.x - 10.0:
			tight["%d_%d" % [int(r.position.y), int(b["col"])]] = true
	for b in Bs:
		var r: Rect2 = b["r"]
		if heads.has(b["id"]):
			Ui.text(self, Ui.cond_b(), r.position.x, r.position.y - 20.0, String(heads[b["id"]]).to_upper(), 17, Ui.GOLD, 0, 0.5)
		_button(r, b["label"], r.has_point(m), b["on"], not tight.has("%d_%d" % [int(r.position.y), int(b["col"])]))
	_note(990.0, 660.0, 405.0)
