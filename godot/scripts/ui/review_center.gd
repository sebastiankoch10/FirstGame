class_name ReviewCenter
extends Control
## The Review-Center screen of the title (review_center_step and review_center_draw of the GameMaker version, K81
## package 6 part 6) in the kit of the title: four tabs (Offen, Freigegeben, Nicht gut, Archiv) with their counts, the
## entries of the tab grouped by category on the left, the card of the marked entry on the right with what to look
## at and the start. Tab or left and right switch the tab, up and down or a click mark, Enter, a double click or the
## button start the scenario (Review.launch), the wheel scrolls, Esc goes back. TitleMenu hands it the input.

signal start(launch: Dictionary)
signal closed

const W := 1920.0
const H := 1080.0
const LX := 150.0
const LY := 352.0
const LW := 960.0
const RH := 46.0
const TAB_Y := 286.0
const TAB_W := 210.0
const CARD := Rect2(1150, 286, 660, 664)
const DOUBLE := 0.35              # a second click on the same row within this starts it

var audio: Sfx
var time := 0.0
var note := ""
var note_t := 0.0
var _click_row := -1
var _click_t := 0.0

func setup(a: Sfx) -> void:
	audio = a
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false

## The screen opens with the verdicts read anew and the place of the list kept (review_center_open).
func open() -> void:
	Review.load_local()
	visible = true
	note_t = 0.0
	_fix_sel()

func _process(dt: float) -> void:
	time += dt
	note_t = maxf(0.0, note_t - dt)
	_click_t = maxf(0.0, _click_t - dt)
	if visible:
		queue_redraw()

func vis() -> int:
	return int((H - 130.0 - LY) / RH)

func rows() -> Array:
	return Review.rows(int(Review.ui["filter"]))

func tab_rect(i: int) -> Rect2:
	return Rect2(LX + i * (TAB_W + 10.0), TAB_Y, TAB_W, 46)

func row_rect(k: int) -> Rect2:
	return Rect2(LX, LY + (k - int(Review.ui["scroll"])) * RH, LW, RH - 6)

func start_rect() -> Rect2:
	return Rect2(CARD.position.x + 24, CARD.end.y - 24 - 58, CARD.size.x - 48, 58)

func back_rect() -> Rect2:
	return Rect2(W - 132 - 150, H - 96, 150, 40)

## The marked entry ({} none).
func marked() -> Dictionary:
	var R := rows()
	var s := int(Review.ui["sel"])
	if s >= 0 and s < R.size() and not R[s]["header"]:
		return R[s]["entry"]
	return {}

## The mark on an entry, not a heading: from where it is in direction d; scrolled into view.
func _fix_sel() -> void:
	var R := rows()
	var n := R.size()
	if n == 0:
		Review.ui["sel"] = 0
		Review.ui["scroll"] = 0
		return
	var s := clampi(int(Review.ui["sel"]), 0, n - 1)
	var k := s
	while k < n and R[k]["header"]:
		k += 1
	if k >= n:                        # nothing below: the last entry above
		k = s
		while k > 0 and R[k]["header"]:
			k -= 1
	Review.ui["sel"] = k
	var sc := int(Review.ui["scroll"])
	if k < sc + 1:
		sc = maxi(0, k - 1)          # its heading stays in view
	if k >= sc + vis():
		sc = k - vis() + 1
	Review.ui["scroll"] = clampi(sc, 0, maxi(0, n - vis()))

func _move(d: int) -> void:
	var R := rows()
	var k := int(Review.ui["sel"])
	for i in R.size():
		k += d
		if k < 0 or k >= R.size():
			return
		if not R[k]["header"]:
			Review.ui["sel"] = k
			_fix_sel()
			audio.play("ui_hover", 0.4)
			return

func _filter(f: int) -> void:
	Review.ui["filter"] = (f + Review.FILTERS.size()) % Review.FILTERS.size()
	Review.ui["sel"] = 0
	Review.ui["scroll"] = 0
	_fix_sel()
	audio.play("ui_click", 0.7)

## The scenario of the marked entry starts (review_start), or a line says why it cannot.
func go() -> void:
	var e := marked()
	if e.is_empty():
		return
	var why := Review.blocked(e)
	var L := Review.launch(e)
	if why != "" or L.is_empty():
		note = why if why != "" else "Dieses Szenario startet in der Godot-Fassung nicht."
		note_t = 4.0
		audio.play("ui_back", 0.8)
		return
	audio.play("ui_click", 0.8)
	start.emit(L)

func input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.physical_keycode:
			KEY_ESCAPE:
				closed.emit()
			KEY_TAB, KEY_RIGHT, KEY_D, KEY_E:
				_filter(int(Review.ui["filter"]) + 1)
			KEY_LEFT, KEY_A, KEY_Q:
				_filter(int(Review.ui["filter"]) - 1)
			KEY_UP, KEY_W:
				_move(-1)
			KEY_DOWN, KEY_S:
				_move(1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				go()
		return
	if not (ev is InputEventMouseButton and ev.pressed):
		return
	var p: Vector2 = ev.position
	var n := rows().size()
	if ev.button_index == MOUSE_BUTTON_WHEEL_UP or ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		var d := -3 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else 3
		Review.ui["scroll"] = clampi(int(Review.ui["scroll"]) + d, 0, maxi(0, n - vis()))
		return
	if ev.button_index != MOUSE_BUTTON_LEFT:
		return
	if back_rect().has_point(p):
		closed.emit()
		return
	for i in Review.FILTERS.size():
		if tab_rect(i).has_point(p):
			if i != int(Review.ui["filter"]):
				_filter(i)
			return
	if start_rect().has_point(p) and not marked().is_empty():
		go()
		return
	var sc := int(Review.ui["scroll"])
	for k in range(sc, mini(n, sc + vis())):
		if row_rect(k).has_point(p) and not rows()[k]["header"]:
			if k == int(Review.ui["sel"]) and _click_row == k and _click_t > 0.0:
				go()
				return
			Review.ui["sel"] = k
			_click_row = k
			_click_t = DOUBLE
			audio.play("ui_click", 0.6)
			return

# ---------------------------------------------------------------- drawing

func _draw() -> void:
	draw_rect(Rect2(150, 128, 72, 7), Ui.ACCENT)
	Ui.text(self, Ui.serif_b(), 146, 192, "REVIEW-CENTER", 64, Ui.TEXT, 0, 0.8)
	Ui.text(self, Ui.sans(), 150, 252, "Jeder Eintrag startet ein spielbares Szenario mit den echten Systemen. Im Spiel: Esc, Reiter Review: Gut oder Nicht gut, mit Kommentar.", 21, Ui.TEXT2, 0, 0.7)
	var mouse := get_local_mouse_position()
	for i in Review.FILTERS.size():
		var r := tab_rect(i)
		var on := i == int(Review.ui["filter"])
		var over := not on and r.has_point(mouse)
		draw_rect(r, Color("2B2518") if on else Color(Color("1E2330") if over else Color("161A23"), 0.95 if over else 0.8))
		draw_rect(r, Color(Ui.ACCENT, 0.6) if on else Color(1, 1, 1, 0.16 if over else 0.07), false, 1.5 if on else 1.0)
		Ui.text(self, Ui.cond_b(), r.get_center().x, r.get_center().y, ("%s (%d)" % [Review.FILTERS[i], Review.count(i)]).to_upper(), 18, Ui.ACCENT if on else (Ui.TEXT if over else Ui.TEXT2), 1, 0.5)
	_list(mouse)
	_card(mouse)
	_hints()
	if note_t > 0.0 and note != "":
		var a := minf(1.0, note_t)
		var w := Ui.text_w(Ui.sans(), note, 20) + 56.0
		var r := Rect2(W * 0.5 - w * 0.5, H - 150, w, 46)
		draw_rect(r, Color(0.059, 0.071, 0.098, 0.94 * a))
		draw_rect(r, Color(Ui.HP, 0.6 * a), false, 1.5)
		Ui.text(self, Ui.sans(), W * 0.5, r.get_center().y, note, 20, Color(Ui.TEXT, a), 1, 0.0)

func _list(mouse: Vector2) -> void:
	var R := rows()
	var n := R.size()
	if n == 0:
		Ui.text(self, Ui.sans(), LX + 8, LY + 24, "Keine offenen Pruefungen." if int(Review.ui["filter"]) == 0 else "Keine Eintraege.", 21, Ui.MUTED, 0, 0.0)
		return
	var sc := int(Review.ui["scroll"])
	for k in range(sc, mini(n, sc + vis())):
		var r := row_rect(k)
		var row: Dictionary = R[k]
		if row["header"]:
			Ui.text(self, Ui.cond_b(), r.position.x + 4, r.get_center().y + 6, String(row["text"]).to_upper(), 16, Ui.MUTED, 0, 0.0)
			draw_rect(Rect2(r.position.x, r.end.y - 2, LW, 1), Color(1, 1, 1, 0.12))
			continue
		var on := k == int(Review.ui["sel"])
		var over := r.has_point(mouse)
		if on:
			draw_rect(r, Color(Color("1A1E27"), 0.94))
			draw_rect(r, Color(1, 1, 1, 0.16), false, 1.0)
			draw_rect(Rect2(r.position.x, r.position.y + 8, 5, r.size.y - 16), Ui.ACCENT)
		else:
			draw_rect(r, Color(Color("0F1219"), 0.9 if over else 0.78))
			draw_rect(r, Color(1, 1, 1, 0.16 if over else 0.07), false, 1.0)
		var e: Dictionary = row["entry"]
		var st := String(row["state"])
		var bad := st == "local_bad" or st == "rejected"
		var col := Ui.UP if st == "local" else (Ui.HP if bad else (Ui.TEXT if st == "open" else Ui.MUTED))
		var pre := "[OK] " if st in ["local", "approved", "processed"] else ("[X] " if bad else ("[-] " if st == "withdrawn" else ""))
		var rt := "Min %d   Rev. %d" % [Review.minute(e.get("scenario", {})), int(e.get("revision", 1))]
		var rw := Ui.text(self, Ui.cond_b(), r.end.x - 18, r.get_center().y, rt.to_upper(), 16, Ui.MUTED, 2, 0.0)
		var label := _cut(pre + String(e.get("title", "")), LW - 40 - rw - 30, 20)
		Ui.text(self, Ui.sans_b() if on else Ui.sans(), r.position.x + 22, r.get_center().y, label, 20, col, 0, 0.4)
	if n > vis():
		var tr := Rect2(LX + LW + 10, LY, 5, vis() * RH)
		var bh := tr.size.y * vis() / n
		draw_rect(tr, Color("2A303C"))
		draw_rect(Rect2(tr.position.x, tr.position.y + (tr.size.y - bh) * float(sc) / maxf(1.0, n - vis()), 5, bh), Ui.TEXT2)

## A line cut with "..." before it runs into the right column (the full title stands on the card).
func _cut(s: String, w: float, size: int) -> String:
	var f := Ui.sans_b()
	if Ui.text_w(f, s, size) <= w:
		return s
	while s.length() > 4 and Ui.text_w(f, s + "...", size) > w:
		s = s.left(s.length() - 1)
	return s + "..."

func _card(mouse: Vector2) -> void:
	Ui.panel(self, CARD, Color(0.059, 0.071, 0.098, 0.92), Ui.GOLD_LO)
	var e := marked()
	if e.is_empty():
		return
	var x := CARD.position.x + 26
	var w := CARD.size.x - 52
	var f := Ui.serif_b()
	var title := String(e.get("title", ""))
	var y := CARD.position.y + 24
	draw_multiline_string(f, Vector2(x, y + f.get_ascent(26)), title, HORIZONTAL_ALIGNMENT_LEFT, w, 26, -1, Ui.ACCENT)
	y += f.get_multiline_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, w, 26).y + 14
	var s := Ui.sans()
	for l in PauseMenu.entry_lines(e):
		Ui.text(self, Ui.cond_b(), x, y + 11, String(l[0]).to_upper(), 14, Ui.MUTED, 0, 0.0)
		var t := String(l[1])
		draw_multiline_string(s, Vector2(x + 130, y + s.get_ascent(17)), t, HORIZONTAL_ALIGNMENT_LEFT, w - 130, 17, -1, Ui.TEXT2)
		y += s.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, w - 130, 17).y + 8
	y += 8
	draw_rect(Rect2(x, y + 7, 3, 14), Ui.ACCENT)
	Ui.text(self, Ui.cond_b(), x + 14, y + 14, "WORAUF ACHTEN", 16, Ui.TEXT2, 0, 0.0)
	y += 34
	var b := start_rect()
	var lines := int((b.position.y - 14 - y) / s.get_height(18))
	if lines > 0:
		draw_multiline_string(s, Vector2(x, y + s.get_ascent(18)), String(e.get("goal", "")), HORIZONTAL_ALIGNMENT_LEFT, w, 18, lines, Ui.TEXT)
	var why := Review.blocked(e)
	var over := b.has_point(mouse) and why == ""
	draw_rect(b, Color(0.16, 0.12, 0.07, 0.95) if over else Color(0.1, 0.08, 0.05, 0.95))
	if over:
		Ui.fade_v(self, b, Color(Ui.GOLD_HI, 0.3), Color(Ui.GOLD_LO, 0.05))
	draw_rect(b, Ui.GOLD_HI if over else (Ui.GOLD if why == "" else Ui.GOLD_LO), false, 2.0)
	Ui.text(self, Ui.serif_b(), b.get_center().x, b.get_center().y, "SZENARIO STARTEN  (ENTER / DOPPELKLICK)" if why == "" else "IN GODOT NICHT STARTBAR", 20,
		Ui.GOLD_HI if over else (Ui.TEXT2 if why == "" else Ui.MUTED), 1, 0.7)

func _hints() -> void:
	var x := 132.0
	var y := H - 76.0
	for h in [[["Tab", "<", ">"], "Reiter"], [["^", "v"], "Waehlen"], [["Enter"], "Starten"], [["Rad"], "Blaettern"]]:
		for k in h[0]:
			var kw := maxf(34.0, Ui.text_w(Ui.cond_b(), k, 17) + 18.0)
			var r := Rect2(x, y - 17, kw, 34)
			draw_rect(r, Color(0.08, 0.09, 0.12, 0.9))
			draw_rect(r, Color(Ui.TEXT, 0.35), false, 1.5)
			Ui.text(self, Ui.cond_b(), r.get_center().x, y, k, 17, Ui.TEXT, 1, 0.0)
			x += kw + 6.0
		x += 6.0
		x += Ui.text(self, Ui.sans(), x, y, h[1], 19, Ui.TEXT2, 0, 0.6) + 34.0
	var r := back_rect()
	var over := r.has_point(get_local_mouse_position())
	if over:
		draw_rect(r.grow(4), Color(Ui.GOLD_HI, 0.08))
	var kr := Rect2(r.position.x, r.get_center().y - 17, 46, 34)
	draw_rect(kr, Color(0.08, 0.09, 0.12, 0.9))
	draw_rect(kr, Color(Ui.TEXT, 0.35), false, 1.5)
	Ui.text(self, Ui.cond_b(), kr.get_center().x, r.get_center().y, "Esc", 17, Ui.TEXT, 1, 0.0)
	Ui.text(self, Ui.sans(), kr.end.x + 12, r.get_center().y, "Zurueck", 19, Ui.GOLD_HI if over else Ui.TEXT2, 0, 0.6)
