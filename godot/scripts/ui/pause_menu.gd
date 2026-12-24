class_name PauseMenu
extends Control
## The pause with its tabs (pause_tabs and menu_v3 of the GameMaker version, K81 package 6 Teil 3): one menu for Esc,
## C and T. Along the top its name, the six tabs (Status, Ausruestung, Zauber, Talente, Chronik, Optionen; a click, Q and E,
## or the arrows switch; the last one stays for the next pause) and the actions (Fortsetzen, Neuer Lauf, Zum Titel,
## Beenden). Ausruestung and Talente show the character window and the talent window of the run under the bar
## (Screens opens them); Status, Zauber, Chronik (Chronicle) and Optionen are drawn here. Since the windows keep their own bottom rows, the
## actions stand at the top right instead of the template's bar along the bottom.
## In a scenario of the Review-Center a tab more, Review, comes last (review_pause_labels): what to look at, the two
## verdicts "Gut" and "Nicht gut" with their dialog (a real text box: typed, pasted or dictated with Win+H; Tab
## switches komplett weg / anders umsetzen, Enter saves, Esc closes without saving) and the helpers of the scenario.

signal pick_tab(t: int)
signal act(id: String)

const W := 1920.0
const H := 1080.0
const TABS := ["Status", "Ausruestung", "Zauber", "Talente", "Chronik", "Optionen"]
const STATUS := 0
const GEAR := 1
const SPELLS := 2
const TALENTS := 3
const CHRONICLE := 4
const OPTIONS := 5
const REVIEW := 6                 # only in a scenario of the Review-Center (tabs())
const REVIEW_W := 600.0           # the column of its actions
const BAR_H := 86.0
const TAB_X := 176.0
const TAB_Y := 22.0
const TAB_W := 128.0
const TAB_H := 42.0
const TAB_GAP := 8.0
const ACT_W := 176.0
const AREA := Rect2(48, 106, 1824, 944)
const ROW_H := 48.0
const GOOD := Color8(126, 224, 170)
const CARD_LO := Color("11141B")
const CARD_HI := Color("1E2330")
const LINE := Color("343C4E")
const SEL := Color("2B2518")
const TRACK := Color("2A303C")
const INK := Color("07090D")      # dark text on amber
# element_role_text: what an element does
const ROLE := ["Brennt und explodiert: Schaden ueber Zeit und in der Flaeche (Feuerball, Flaechenbrand).",
	"Verlangsamt und friert ein: haelt Gegner auf Abstand (Frostnova, Frostlanze, Frosthauch).",
	"Springt von Ziel zu Ziel: trifft viele schnell hintereinander (Kettenblitz, Donnerluchs).",
	"Schneidet und wirbelt: Klingen ziehen durch die Gegner (Klingenwirbel).",
	"Bricht den Boden auf: schwere Treffer, haelt fest (Lawine).",
	"Richtet von oben und schuetzt: Saeulen, Sterne und Heilung (Sternenfall, Sonnenurteil, Lichtfee).",
	"Zieht zusammen und frisst Seelen: Sog und Seelen der Toten (Gravitationsbrunnen, Nachtraben)."]
const RULE := "Zauber hinterlassen ihr Element. Trifft ein Zauber oder Combo-Hit mit einem anderen Element, zuendet die Reaktion."

var sim: Sim
var audio: Sfx
var tab := STATUS
var spell_sel := 0
var to_title := false             # leaving goes back to the title (else only Beenden)
var buttons: Array = []           # [{rect, id}] of the picture drawn last
var hover := ""
var time := 0.0
var searching := false            # the talent window takes letters (Screens sets it): Q, E, T and C stay its own
var icons := Layer.new()          # the pixel symbols of the abilities, sharp
var dlg: Layer = null             # the verdict dialog above the page (made in setup)
var review_sel := 0               # the marked row of the tab Review
var review := {}                  # the entry of the Review-Center in play ({}: none, no tab Review)
var fb := {}                      # the open verdict dialog: verdict good|bad, decision keep|remove|change
var box: TextEdit = null          # its comment (made in setup)
var saved_note := ""              # what the last save said, for a few seconds
var saved_t := 0.0
var chronicle := Chronicle.new()  # the page Chronik
var _reading := false             # it is open: what is new in it is known once it closes
var _icons: Array = []            # [texture, rect]

class Layer:
	extends Control
	var fn: Callable
	func _draw() -> void:
		if fn.is_valid():
			fn.call(self)

func setup(s: Sim, a: Sfx) -> void:
	sim = s
	audio = a
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false
	icons.set_anchors_preset(Control.PRESET_FULL_RECT)
	icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icons.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icons.fn = _draw_icons
	add_child(icons)
	dlg = Layer.new()
	dlg.set_anchors_preset(Control.PRESET_FULL_RECT)
	dlg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg.fn = _verdict_dialog
	add_child(dlg)
	box = TextEdit.new()
	box.visible = false
	box.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	box.placeholder_text = "Was war gut, was soll anders sein?"
	box.add_theme_font_override("font", Ui.sans())
	box.add_theme_font_size_override("font_size", 21)
	box.add_theme_color_override("font_color", Ui.TEXT)
	box.add_theme_color_override("font_placeholder_color", Color(Ui.MUTED, 0.7))
	box.add_theme_color_override("caret_color", Ui.ACCENT)
	box.add_theme_color_override("selection_color", Color(Ui.ACCENT, 0.35))
	for st in ["normal", "focus", "read_only"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("0B0E14")
		sb.border_color = Color(Ui.ACCENT, 0.7) if st == "focus" else Color(1, 1, 1, 0.16)
		sb.set_border_width_all(1)
		sb.set_content_margin_all(12)
		box.add_theme_stylebox_override(st, sb)
	box.text_changed.connect(_box_changed)
	add_child(box)

func _process(dt: float) -> void:
	time += dt
	saved_t = maxf(0.0, saved_t - dt)
	var reading := visible and tab == CHRONICLE
	if _reading and not reading:
		sim.story.seen()
	_reading = reading
	if visible:
		queue_redraw()
		icons.queue_redraw()
		if dlg != null:
			dlg.queue_redraw()

func own_tab() -> bool:
	return tab == STATUS or tab == SPELLS or tab == CHRONICLE or tab == OPTIONS or tab == REVIEW

## The tabs of this pause: the six, and Review in a scenario of the Review-Center.
func tabs() -> Array:
	return TABS + (["Review"] if not review.is_empty() else [])

# ---------------------------------------------------------------- geometry

func tab_rect(i: int) -> Rect2:
	return Rect2(TAB_X + i * (TAB_W + TAB_GAP), TAB_Y, TAB_W, TAB_H)

func actions() -> Array:
	var out: Array = [["FORTSETZEN", "resume"], ["NEUER LAUF", "restart"]]
	if to_title:
		out.append(["ZUM TITEL", "leave"])
	out.append(["BEENDEN", "quit"])
	return out

func action_rect(i: int) -> Rect2:
	var n := actions().size()
	return Rect2(W - 30.0 - n * ACT_W - (n - 1) * 8.0 + i * (ACT_W + 8.0), TAB_Y, ACT_W, TAB_H)

## The spells tab (mv3_spell_geometry): her card, the list of the six places, the detail and the element window.
func spell_geo() -> Dictionary:
	var hw := 300.0
	var lw := 340.0
	var lx := AREA.position.x + hw + 12.0
	var dx := lx + lw + 12.0
	var full := AREA.end.x - dx
	var dw := floorf((full - 12.0) * 0.5)
	return {"hw": hw, "lx": lx, "lw": lw, "dx": dx, "dw": dw, "ex": dx + dw + 12.0, "ew": full - dw - 12.0}

func spell_rows() -> Array:
	var out: Array = []
	for g in 2:
		for i in AbilityData.slots(g == 0):
			out.append({"group": g, "slot": i, "f": sim.abilities.at_slot(i + (0 if g == 0 else AbilityData.slots(true)))})
	return out

func spell_row_rect(k: int) -> Rect2:
	var G := spell_geo()
	var na := AbilityData.slots(true)
	var g := 1 if k >= na else 0
	var i := k - na if g == 1 else k
	return Rect2(G["lx"] + 14.0, AREA.position.y + 62.0 + g * (na * ROW_H + 74.0) + i * ROW_H, G["lw"] - 28.0, ROW_H - 6.0)

## The card right of her card on the status tab, and the damage meter on it (mv3_status_meter): below the ribbon,
## about 60 % of the height (the goals below).
func status_card() -> Rect2:
	var hw := 420.0
	return Rect2(AREA.position.x + hw + 16.0, AREA.position.y, AREA.size.x - hw - 16.0, AREA.size.y)

func status_meter() -> Rect2:
	var g := status_card()
	return Rect2(g.position.x + 32.0, g.position.y + 68.0, g.size.x - 64.0, maxf(120.0, AREA.size.y * 0.6 - 68.0))

## Where the signs of "Wirkt auf dich" stand on her card of the status tab (buff_menu_draw), below her values.
func buff_area() -> Rect2:
	return Rect2(AREA.position.x + 36.0, AREA.position.y + 664.0, 420.0 - 72.0, AREA.size.y - 664.0 - 16.0)

## The signs there with their places ([entry, rect]).
func buff_signs() -> Array:
	var B := buff_area()
	return Buffs.menu_layout(Buffs.list(sim), B.position.x, B.position.y, B.size.x)

func option_rect(i: int) -> Rect2:
	return Rect2(AREA.position.x + 32.0, AREA.position.y + 84.0 + i * 58.0, minf(760.0, AREA.size.x * 0.5 - 64.0), 48.0)

func cheat_rect(i: int) -> Rect2:
	return Rect2(AREA.position.x + AREA.size.x * 0.5 + 32.0, AREA.position.y + 84.0 + i * 58.0, minf(760.0, AREA.size.x * 0.5 - 64.0), 48.0)

func cheat_rows() -> Array:
	return [["Unverwundbar", sim.cheat_god], ["Jeder Treffer toetet", sim.cheat_oneshot]]

## The element circle (mv3_element_geo, larger for the picture of the Godot version).
func element_geo() -> Dictionary:
	var G := spell_geo()
	var R := clampf(minf(G["ew"] * 0.5 - 70.0, AREA.size.y * 0.19), 70.0, 150.0)
	return {"cx": G["ex"] + G["ew"] * 0.5, "cy": AREA.position.y + 92.0 + R, "R": R}

func element_pos(E: Dictionary, i: int) -> Vector2:
	var a := deg_to_rad(90.0 - i * 360.0 / ElementBank.COUNT)
	return Vector2(E["cx"] + cos(a) * E["R"], E["cy"] - sin(a) * E["R"])

## The elements of her active abilities (of a fusion both), those on her weapon's hits and the reactions of the panel
## (user 22.12.2026, unlike rx_owned of the GameMaker version): "pairs" between two elements of her active abilities,
## "wpairs" [her weapon's element, that of an active ability] without those of "pairs". Passive abilities stay out.
func owned() -> Dictionary:
	var spell: Array = []
	var weapon: Array = []
	spell.resize(ElementBank.COUNT)
	spell.fill(false)
	weapon.resize(ElementBank.COUNT)
	weapon.fill(false)
	for f in sim.abilities.active:
		for el in [f.el, f.el2, AbilityData.element_of(f.fused) if f.fused != 0 else -1]:     # K85: the orb in its second socket too
			if el >= 0:
				spell[el] = true
	for k in range(1, 10):
		var we := sim.hit_element(k)
		if we >= 0 and we < ElementBank.COUNT:
			weapon[we] = true
	var pairs: Array = []
	var wpairs: Array = []
	for a in ElementBank.COUNT:
		for b in range(a + 1, ElementBank.COUNT):
			if spell[a] and spell[b] and not Reactions.pair(a, b).is_empty():
				pairs.append([a, b])
	for we in ElementBank.COUNT:
		for b in ElementBank.COUNT:
			if weapon[we] and not spell[we] and spell[b] and not Reactions.pair(we, b).is_empty():
				wpairs.append([we, b])
	return {"spell": spell, "weapon": weapon, "pairs": pairs, "wpairs": wpairs}

## The rows under the circle from y0 down to y1: [{kind, rect, pair, text}], kind "pair" (a reaction of her active
## abilities), "hint" (none of them), "head" and "weapon" (those with her weapon, smaller). Few reactions stand with
## their line of text; the more there are, the closer they stand: first her weapon's without text, then all, then all
## in two columns, so that none ever leaves the panel (at most 15 and 6).
func reaction_rows(O: Dictionary, x: float, w: float, y0: float, y1: float) -> Array:
	var out: Array = []
	for step in 4:
		out = _reaction_rows(O, x, w, y0, step)
		if (out[-1]["rect"] as Rect2).end.y <= y1:
			break
	return out

func _reaction_rows(O: Dictionary, x: float, w: float, y0: float, step: int) -> Array:
	var out: Array = []
	var y := y0
	if O["pairs"].is_empty():
		out.append({"kind": "hint", "rect": Rect2(x, y, w, 26.0)})
		y += 26.0
	for part in [["pair", O["pairs"], step < 2, 19, 16, 30.0], ["weapon", O["wpairs"], step < 1, 16, 15, 25.0]]:
		if part[1].is_empty():
			continue
		if part[0] == "weapon":
			out.append({"kind": "head", "rect": Rect2(x, y + 12.0, w, 26.0)})
			y += 44.0
		var cols := 2 if step == 3 else 1
		var cw := w / cols
		for i in part[1].size():
			var q: Array = part[1][i]
			var h: float = part[5]
			var text := String(Reactions.pair(q[0], q[1]).get("text", "")) if part[2] else ""
			if text != "":
				h = part[3] + 13.0 + Ui.sans().get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, w - 4.0, part[4]).y
			out.append({"kind": part[0], "rect": Rect2(x + (i % cols) * cw, y, cw, h), "pair": q, "text": text, "size": part[3], "small": part[4]})
			if i % cols == cols - 1 or i == part[1].size() - 1:
				y += h + (10.0 if text != "" else 0.0)
	return out

## The connection line under the pointer ([a, b] or []): within 10 points, never over a node.
func line_at(E: Dictionary, O: Dictionary, p: Vector2) -> Array:
	for i in ElementBank.COUNT:
		if p.distance_to(element_pos(E, i)) <= 28.0:
			return []
	var best: Array = []
	var bd := 10.0
	for q in O["pairs"]:
		var c := Geometry2D.get_closest_point_to_segment(p, element_pos(E, q[0]), element_pos(E, q[1]))
		if p.distance_to(c) < bd:
			bd = p.distance_to(c)
			best = q
	return best

# ---------------------------------------------------------------- input

## The keys and clicks of the pause; true when it took them. The windows of Ausruestung and Talente get the rest.
func input(ev: InputEvent) -> bool:
	if typing():
		return _verdict_input(ev)
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var k: int = ev.physical_keycode
		if not searching:
			var nt := tabs().size()
			if k == KEY_Q or (own_tab() or tab == GEAR) and (k == KEY_LEFT or k == KEY_A):
				_switch((tab + nt - 1) % nt)
				return true
			if k == KEY_E or (own_tab() or tab == GEAR) and (k == KEY_RIGHT or k == KEY_D):
				_switch((tab + 1) % nt)
				return true
			# T and C open their tab, and close the pause on their own tab (talent_menu_toggle)
			if k == KEY_T or k == KEY_C:
				var want := TALENTS if k == KEY_T else GEAR
				if tab == want:
					act.emit("resume")
				else:
					_switch(want)
				return true
		if own_tab():
			if k == KEY_ESCAPE:
				act.emit("resume")
			elif tab == CHRONICLE and chronicle.input(ev):
				pass
			elif tab == SPELLS and (k == KEY_UP or k == KEY_W or k == KEY_DOWN or k == KEY_S):
				var n := spell_rows().size()
				spell_sel = (spell_sel + (n - 1 if k == KEY_UP or k == KEY_W else 1)) % n
				audio.play("ui_hover", 0.4)
			elif tab == REVIEW and (k == KEY_UP or k == KEY_W or k == KEY_DOWN or k == KEY_S):
				var n := review_rows().size()
				review_sel = (review_sel + (n - 1 if k == KEY_UP or k == KEY_W else 1)) % n
				audio.play("ui_hover", 0.4)
			elif tab == REVIEW and (k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE):
				_review_press(review_sel)
			elif k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
				act.emit("resume")
			return true
		return false
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = ev.position
		for i in tabs().size():
			if tab_rect(i).has_point(p):
				_switch(i)
				return true
		var A := actions()
		for i in A.size():
			if action_rect(i).has_point(p):
				act.emit(A[i][1])
				return true
		if p.y < BAR_H:
			return true
		if not own_tab():
			return false
		match tab:
			STATUS:
				var M := status_meter()
				if DamageMeter.click(p, M.position.x, M.position.y, M.size.x):   # its pages (mv3_status_step)
					audio.play("ui_click", 0.8)
			SPELLS:
				for k in spell_rows().size():
					if spell_row_rect(k).has_point(p) and k != spell_sel:
						spell_sel = k
						audio.play("ui_click", 0.7)
			OPTIONS:
				for i in Settings.count():
					if option_rect(i).has_point(p):
						audio.play("ui_click", 0.8)
						Settings.change_row(i, get_window() if is_inside_tree() else null)
				for i in cheat_rows().size():
					if cheat_rect(i).has_point(p):
						audio.play("ui_click", 0.8)
						if i == 0:
							sim.cheat_god = not sim.cheat_god
						else:
							sim.cheat_oneshot = not sim.cheat_oneshot
			REVIEW:
				for i in review_rows().size():
					if review_rect(i).has_point(p):
						review_sel = i
						_review_press(i)
		return true
	if tab == CHRONICLE:
		chronicle.input(ev)                # the wheel
	return own_tab() and ev is InputEventMouseButton

func _switch(t: int) -> void:
	if t == tab:
		return
	audio.play("ui_click", 0.8)
	pick_tab.emit(t)

# ---------------------------------------------------------------- drawing

func _draw() -> void:
	buttons.clear()
	_icons.clear()
	match tab:
		STATUS:
			_status()
		SPELLS:
			_spells()
		CHRONICLE:
			Ui.panel(self, AREA, Ui.CARD, Ui.GOLD_LO)
			chronicle.draw(self, AREA, sim.story)
		OPTIONS:
			_options()
		REVIEW:
			if typing():                   # the dialog stands alone on the empty card
				Ui.panel(self, AREA, Ui.CARD, Ui.GOLD_LO)
			else:
				_review()
	_bar()
	if tab == STATUS:
		_buffs()

func _draw_icons(ci: Control) -> void:
	for it in _icons:
		ci.draw_texture_rect(it[0], it[1], false)

## The bar along the top (pause_tabs_draw, concept C): the name with its amber bar, the tabs as quiet labels with the
## open one in amber and a mark on Talente while points are free, Q and E beside them, the actions on the right.
func _bar() -> void:
	draw_rect(Rect2(0, 0, W, BAR_H), Color(0.035, 0.04, 0.055, 0.96))
	draw_rect(Rect2(0, BAR_H - 1.0, W, 1.0), Color(1, 1, 1, 0.08))
	draw_rect(Rect2(32, 30, 24, 3), Ui.ACCENT)
	Ui.text(self, Ui.serif_b(), 30, 54, "PAUSE", 24, Ui.TEXT, 0, 0.6)
	var mouse := Ui.mouse(self)
	var T := tabs()
	for i in T.size():
		var r := tab_rect(i)
		var on := i == tab
		var over := not on and r.has_point(mouse)
		if on:
			draw_rect(r, SEL)
			draw_rect(r, Color(Ui.ACCENT, 0.6), false, 1.5)
		else:
			draw_rect(r, Color(CARD_HI if over else Color("161A23"), 0.95 if over else 0.7))
			draw_rect(r, Color(1, 1, 1, 0.16 if over else 0.06), false, 1.0)
		Ui.text(self, Ui.cond_b(), r.get_center().x, r.get_center().y, String(T[i]).to_upper(), 17, Ui.ACCENT if on else (Ui.TEXT if over else Ui.TEXT2), 1, 0.5)
		if i == CHRONICLE and tab != CHRONICLE and not sim.story.fresh.is_empty():
			draw_circle(Vector2(r.end.x - 11, r.position.y + 10), 3.5, Color(Chronicle.INK, 0.8))
		if i == TALENTS and sim.talents.points_free(sim) > 0:
			draw_circle(Vector2(r.end.x - 11, r.position.y + 10), 4.0, Color(Ui.ACCENT, 0.65 + 0.35 * sin(time * 6.0)))
	_keycap(tab_rect(0).position.x - 22.0, TAB_Y + TAB_H * 0.5, "Q")
	_keycap(tab_rect(T.size() - 1).end.x + 22.0, TAB_Y + TAB_H * 0.5, "E")
	var A := actions()
	for i in A.size():
		_button(action_rect(i), A[i][0], A[i][1], i == 0)

func _keycap(cx: float, cy: float, k: String) -> void:
	var r := Rect2(cx - 14, cy - 14, 28, 28)
	draw_rect(r, Color(0.08, 0.09, 0.12, 0.9))
	draw_rect(r, Color(Ui.TEXT, 0.35), false, 1.5)
	Ui.text(self, Ui.serif_b(), cx, cy + 1, k, 17, Ui.TEXT, 1, 0.0)   # the Q of the sans faces reads like a 0

func _button(r: Rect2, label: String, id: String, strong: bool = false) -> void:
	var over := r.has_point(Ui.mouse(self))
	if over and hover != id:
		hover = id
		audio.play("ui_hover", 0.4)
	elif not over and hover == id:
		hover = ""
	draw_rect(r, Color(0.16, 0.12, 0.07, 0.95) if over else (Color(0.1, 0.08, 0.05, 0.95) if strong else Color(0.06, 0.05, 0.06, 0.95)))
	if over:
		Ui.fade_v(self, r, Color(Ui.GOLD_HI, 0.3), Color(Ui.GOLD_LO, 0.05))
	draw_rect(r, Ui.GOLD_HI if over else (Ui.GOLD if strong else Ui.GOLD_LO), false, 2.0)
	Ui.text(self, Ui.serif_b(), r.get_center().x, r.get_center().y, label, 18, Ui.GOLD_HI if over or strong else Ui.TEXT2, 1, 0.8)
	buttons.append({"rect": r, "id": id})

## Section heading (mv3_ribbon): an amber bar, spaced capitals, a hairline under them.
func _ribbon(x: float, y: float, w: float, s: String) -> void:
	draw_rect(Rect2(x + 2, y + 7, 3, 14), Ui.ACCENT)
	Ui.text(self, Ui.cond_b(), x + 16, y + 14, s.to_upper(), 17, Ui.TEXT2, 0, 0.4)
	draw_rect(Rect2(x, y + 30, w, 1), Color(1, 1, 1, 0.08))

static func number(v: float) -> String:
	var n := roundi(v)
	if n < 10000:
		return str(n)
	if n < 1000000:
		return ("%.1f" % (n / 1000.0)).replace(".", ",") + " Tsd."     # the decimal comma of German (uk_num)
	return ("%.2f" % (n / 1000000.0)).replace(".", ",") + " Mio."

static func clock(seconds: float) -> String:
	var s := int(seconds)
	@warning_ignore("integer_division")
	return "%02d:%02d" % [s / 60, s % 60]

## Her card (mv3_hero_card): the figure at rest, class, level, life and time, then her values.
func _hero_card(r: Rect2) -> void:
	Ui.panel(self, r, Ui.CARD, Ui.GOLD_LO)
	var hero := sim.hero
	var cx := r.get_center().x
	var foot := r.position.y + 318.0           # her head stays clear of the frame
	draw_set_transform(Vector2(cx, foot), 0.0, Vector2(1.0, 0.25))
	draw_circle(Vector2.ZERO, 110.0, Color(Ui.ACCENT, 0.06))
	draw_set_transform(Vector2.ZERO)
	Ui.figure(self, hero.klass, cx, foot, time, 0.9)
	var y := foot + 50.0
	Ui.text(self, Ui.serif_b(), cx, y, "ARKANISTIN" if hero.klass == "mage" else "SAMURAI", 32, Ui.TEXT, 1, 0.7)
	Ui.text(self, Ui.cond_b(), cx, y + 36, "STUFE %d" % sim.progress.level, 18, Ui.ACCENT, 1, 0.5)
	draw_line(Vector2(cx - 80, y + 60), Vector2(cx + 80, y + 60), Color(Ui.MUTED, 0.5), 1.0)
	Ui.diamond(self, cx, y + 60, 4.0, Ui.GOLD)
	Ui.text(self, Ui.sans_b(), cx, y + 86, "%d / %d Leben" % [int(ceilf(hero.hp)), int(hero.max_hp)], 20, Ui.TEXT, 1, 0.5)
	Ui.text(self, Ui.sans(), cx, y + 114, "Zeit  " + clock(sim.time), 18, Ui.MUTED, 1, 0.5)
	if r.size.x < 360.0:
		return
	var rows: Array = [["Kraft", "%.1f" % hero.power], ["Kritisch", "%d %%" % roundi(hero.crit * 100.0)],
		["Wirkflaeche", "%d %%" % roundi(hero.spell_area * 100.0)], ["Abklingzeit", "%d %%" % roundi(hero.spell_cdr * 100.0)]]
	var yy := y + 168.0
	for row in rows:
		Ui.text(self, Ui.sans(), r.position.x + 36, yy, row[0], 18, Ui.MUTED, 0, 0.5)
		Ui.text(self, Ui.sans_b(), r.end.x - 36, yy, row[1], 18, Ui.TEXT, 2, 0.5)
		draw_line(Vector2(r.position.x + 36, yy + 15), Vector2(r.end.x - 36, yy + 15), Color(Ui.GOLD_LO, 0.25), 1.0)
		yy += 34.0

# ---------------------------------------------------------------- Status

## Status (mv3_status_draw): her card; the damage meter with its three pages (K70, before it the totals of the run)
## and above it kills, auto hits and hits taken in one line; below it the optional goals.
func _status() -> void:
	var hw := 420.0
	_hero_card(Rect2(AREA.position, Vector2(hw, AREA.size.y)))
	var g := status_card()
	Ui.panel(self, g, Ui.CARD, Ui.GOLD_LO)
	var x0 := g.position.x + 32.0
	var w := g.size.x - 64.0
	_ribbon(x0, g.position.y + 22.0, w, "Schadensmesser")
	var M := status_meter()
	var info := "Monster besiegt %s   |   Auto-Hits %s   |   Erlittene Treffer %s" % [number(sim.kills), number(sim.weapon_hits), number(sim.hits_taken)]
	Ui.text(self, Ui.sans(), x0 + w, M.position.y + DamageMeter.TAB_H * 0.5, info, 17, Ui.MUTED, 2, 0.4)
	var yy := DamageMeter.menu_draw(self, sim, M, DamageMeter.mode, Ui.mouse(self), _icons)
	yy = maxf(yy, M.end.y) + 18.0
	_ribbon(x0, yy, w, "Optionale Ziele")
	yy += 62.0
	var P := sim.places
	if not P.on or P.goals.is_empty():
		Ui.text(self, Ui.sans(), x0 + 4, yy, "In diesem Lauf gibt es keine optionalen Ziele.", 19, Ui.MUTED, 0, 0.5)
		return
	for goal in P.goals:
		var box := Rect2(x0 + 4, yy - 13, 26, 26)
		draw_rect(box, CARD_LO)
		draw_rect(box, Color(Ui.TEXT, 0.6), false, 1.5)
		var done: bool = goal["done"]
		if done:
			draw_polyline(PackedVector2Array([box.position + Vector2(5, 13), box.position + Vector2(11, 19), box.position + Vector2(21, 6)]), GOOD, 3.0)
		Ui.text(self, Ui.sans(), x0 + 46, yy, String(goal["text"]), 20, Ui.MUTED if done else Ui.TEXT, 0, 0.5)
		Ui.text(self, Ui.sans_b(), x0 + w, yy, "Erledigt" if done else "%d / %d" % [int(goal["progress"]), int(goal["target"])], 19, GOOD if done else Ui.MUTED, 2, 0.5)
		yy += 44.0
	Ui.text(self, Ui.sans(), x0 + 4, yy + 4, "Belohnung je Ziel: +%d Erfahrung" % int(Places.GOAL_XP), 17, Ui.MUTED, 0, 0.5)

## "Wirkt auf dich" under her card (buff_menu_draw, K78): the signs in rows, the hint of the one under the pointer on
## top of everything (buff_tip_draw).
func _buffs() -> void:
	var S := buff_signs()
	if S.is_empty():
		return
	var B := buff_area()
	_ribbon(B.position.x, B.position.y, B.size.x, "Wirkt auf dich")
	var mouse := Ui.mouse(self)
	var hit: Array = []
	for e in S:
		var r: Rect2 = e[1]
		Buffs.draw_sign(self, e[0], r.position.x, r.position.y, r.size.x, 0.0, false)
		if r.grow(3.0).has_point(mouse):
			hit = e
	if not hit.is_empty():
		var r: Rect2 = hit[1]
		Buffs.tip_draw(self, hit[0], Vector2(r.position.x, r.end.y + 10.0), Vector2(W, H))

# ---------------------------------------------------------------- Zauber

## Zauber (mv3_spells_draw): the three active and three passive places, the detail of the chosen one and the window of
## the elements and reactions.
func _spells() -> void:
	var G := spell_geo()
	var rows := spell_rows()
	spell_sel = clampi(spell_sel, 0, rows.size() - 1)
	_hero_card(Rect2(AREA.position, Vector2(G["hw"], AREA.size.y)))
	var L := Rect2(G["lx"], AREA.position.y, G["lw"], AREA.size.y)
	Ui.panel(self, L, Ui.CARD, Ui.GOLD_LO)
	var na := AbilityData.slots(true)
	for g in 2:
		_ribbon(L.position.x + 14, AREA.position.y + 18.0 + g * (na * ROW_H + 74.0), L.size.x - 28, "Aktive Zauber" if g == 0 else "Passive Zauber")
	var mouse := Ui.mouse(self)
	for k in rows.size():
		var r := spell_row_rect(k)
		var f: Form = rows[k]["f"]
		var on := k == spell_sel
		if on:
			draw_rect(r, SEL)
			draw_rect(r, Ui.ACCENT, false, 1.5)
		elif r.has_point(mouse):
			draw_rect(r, CARD_HI)
		if f == null:
			Ui.text(self, Ui.sans(), r.position.x + 50, r.get_center().y, "- frei -", 18, Ui.TEXT2 if on else Ui.MUTED, 0, 0.4)
			continue
		_icons.append_array(Ui.ability_icons(f, Rect2(r.position.x + 4, r.position.y + 3, 36, 36)))
		var nm := Reactions.name_of(f)
		var nw := r.size.x - 50.0 - (28.0 if f.fused == 0 else 50.0)
		var ns := Ui.fit_size(Ui.sans_b(), nm, 18, nw, 13)
		Ui.text(self, Ui.sans_b(), r.position.x + 50, r.position.y + 13, DamageMeter.fit(Ui.sans_b(), nm, nw, ns), ns, Ui.GOLD_HI if on else Ui.TEXT, 0, 0.5)
		var rk := f.frank if f.fused != 0 else f.rank
		for p in 9:
			draw_circle(Vector2(r.position.x + 54 + p * 11, r.position.y + 32), 3.0, (Ui.GOLD_HI if on else Ui.ACCENT) if p < rk else TRACK)
		var ex := r.end.x - 14.0
		if f.fused != 0 and AbilityData.element_of(f.fused) >= 0:
			Ui.element_gem(self, ex, r.get_center().y, 8.0, AbilityData.element_of(f.fused))
			ex -= 22.0
		if f.el2 >= 0:
			Ui.element_gem(self, ex, r.get_center().y, 8.0, f.el2)       # K85: the orb in its second socket
			ex -= 22.0
		if f.el >= 0:
			Ui.element_gem(self, ex, r.get_center().y, 8.0, f.el)
	var D := Rect2(G["dx"], AREA.position.y, G["dw"], AREA.size.y)
	Ui.panel(self, D, Ui.CARD, Ui.GOLD_LO)
	_detail(D, rows[spell_sel])
	_element_window(Rect2(G["ex"], AREA.position.y, G["ew"], AREA.size.y))

## The detail of the chosen place (mv3_spells_draw): symbol, name, kind, rank and element, its text, the values of its
## rank, the choices taken and what the next rank brings; a fusion says what it brings and, small, its reaction.
func _detail(D: Rect2, row: Dictionary) -> void:
	var f: Form = row["f"]
	var x := D.position.x + 28.0
	var tw := D.size.x - 56.0
	if f == null:
		draw_multiline_string(Ui.sans(), Vector2(x, D.position.y + 52), "Dieser Platz ist noch frei. Faehigkeiten kommen ueber Stufenaufstiege und Truhen.", HORIZONTAL_ALIGNMENT_LEFT, tw, 20, -1, Ui.MUTED)
		return
	var frame := Rect2(x, D.position.y + 24, 76, 76)
	draw_rect(frame, CARD_LO)
	draw_rect(frame, LINE, false, 1.5)
	_icons.append_array(Ui.ability_icons(f, frame.grow(-6.0)))
	var fusion := f.fused != 0
	var rk := f.frank if fusion else f.rank
	var nm := Reactions.name_of(f)
	Ui.text(self, Ui.serif_b(), x + 96, D.position.y + 46, nm, Ui.fit_size(Ui.serif_b(), nm, 28, tw - 96.0, 14), Ui.TEXT, 0, 0.6)
	var el2 := AbilityData.element_of(f.fused) if fusion else -1
	var kind := "Fusion" if fusion else ("Aktiv" if row["group"] == 0 else "Passiv")
	var els := AbilityData.element_name(f.el) + (" + " + AbilityData.element_name(f.el2) if f.el2 >= 0 else "") + (" + " + AbilityData.element_name(el2) if fusion else "")
	Ui.text(self, Ui.cond_b(), x + 98, D.position.y + 78, ("%s  |  Rang %d / 9  |  %s" % [kind, rk, els]).to_upper(), 16, Ui.TEXT2, 0, 0.4)
	for p in 9:
		Ui.diamond(self, x + 104 + p * 18.0, D.position.y + 102, 5.0, Ui.GOLD if p < rk else TRACK, Ui.GOLD_LO)
	var y := D.position.y + 130.0
	draw_line(Vector2(x, y), Vector2(D.end.x - 28, y), Color(Ui.MUTED, 0.4), 1.0)
	y += 18.0
	var text := AbilityData.text(f.id)
	var fk := Reactions.key(f.el, el2) if fusion and not Reactions.pair(f.el, el2).is_empty() else ""
	if fk != "":
		text = sim.reactions.fusion_text(sim, fk, f.id, f.fused)
		if rk < AbilityData.MAX_RANK and not sim.abilities.full():
			text += "\nRaenge der Fusion kommen, sobald alle Plaetze belegt und alle anderen Zauber auf Rang 9 sind."
	y = _para(x, y, text, tw, 18, Ui.TEXT2) + 16.0
	if f.el2 >= 0 and f.el2 == f.el:
		# K85: the orb in its second socket
		y = _para(x, y, "Zweite Kugel %s: Seine Treffer richten %d %% mehr Schaden an." % [AbilityData.element_name(f.el2), int(roundf((Abilities.SAME_MORE - 1.0) * 100.0))], tw, 16, Ui.MUTED) + 16.0
	elif f.el2 >= 0:
		var P2 := Reactions.pair(f.el, f.el2)
		var zw2 := Ui.text(self, Ui.sans(), x, y + 2.0, "Zweite Kugel %s zuendet selbst:" % AbilityData.element_name(f.el2), 16, Ui.MUTED, 0, 0.4)
		Ui.text(self, Ui.sans_b(), x + zw2 + 6.0, y + 2.0, P2["name"], 16, Ui.TEXT2, 0, 0.4)
		y = _para(x, y + 14.0, P2["text"], tw, 16, Ui.MUTED) + 16.0
	if fk != "":
		var P := Reactions.pair(f.el, el2)
		var zw := Ui.text(self, Ui.sans(), x, y + 2.0, "Zuendet:", 16, Ui.MUTED, 0, 0.4)
		Ui.text(self, Ui.sans_b(), x + zw + 6.0, y + 2.0, P["name"], 16, Ui.TEXT2, 0, 0.4)
		y = _para(x, y + 14.0, P["text"], tw, 16, Ui.MUTED) + 16.0
	var values := func(a: int, b: int) -> Array: return f.rows(sim.hero.power, a, b) if not fusion else (sim.reactions.fusion_rows(sim, fk, a, b) + [sim.reactions.cooldown_row(sim, f, sim.reactions.partner(f))] if fk != "" else [])
	var lim := D.end.y - 150.0          # the strip of this run stands below it
	if not fusion or fk != "":
		_ribbon(x, y, minf(260.0, tw), "Werte")
		y += 44.0
		for v in values.call(rk, rk):
			Ui.text(self, Ui.sans(), x, y, v[0], 18, Ui.MUTED, 0, 0.4)
			Ui.text(self, Ui.sans_b(), D.end.x - 28, y, v[1], 18, Ui.TEXT, 2, 0.4)
			y += 28.0
		y += 10.0
	var choices: Array = sim.reactions.fusion_picks(sim, fk, rk) if fk != "" else []
	for r in [3, 6, 9]:
		var t := f.pick_title(r) if not fusion else ""
		if t != "":
			choices.append("Rang %d: %s" % [r, t])
	if not choices.is_empty() and y < lim - 110.0:
		_ribbon(x, y, minf(260.0, tw), "Wahlraenge")
		y += 44.0
		for c in choices:
			Ui.text(self, Ui.sans(), x, y, c, 18, Ui.TEXT, 0, 0.4)
			y += 28.0
		y += 10.0
	if (not fusion or fk != "") and rk < AbilityData.MAX_RANK and y < lim - 80.0:
		_ribbon(x, y, minf(260.0, tw), "Naechste Stufe")
		y += 44.0
		for v in values.call(rk, rk + 1):
			if v[1] == v[2]:
				continue
			Ui.text(self, Ui.sans(), x, y, v[0], 18, Ui.MUTED, 0, 0.4)
			var wv := Ui.text(self, Ui.sans_b(), D.end.x - 28, y, v[2], 18, Ui.UP, 2, 0.4)
			Ui.text(self, Ui.sans(), D.end.x - 28 - wv - 10, y, v[1] + "  >", 17, Ui.MUTED, 2, 0.4)
			y += 28.0
			if y > lim - 10.0:
				break
	_run_strip(Rect2(x, D.end.y - 104.0, tw, 76.0), f)

## This run (the strip of mv3_spells_draw, K70): damage, healing, casts and hits of the ability, a fusion with its
## partner's.
func _run_strip(r: Rect2, f: Form) -> void:
	var s := sim.stats.of_ability(sim, f)
	_ribbon(r.position.x, r.position.y - 44.0, minf(260.0, r.size.x), "In diesem Lauf")
	draw_rect(r, CARD_LO)
	draw_rect(r, LINE, false, 1.0)
	var vals := [["Schaden", s["damage"]], ["Heilung", s["healing"]], ["Ausloesungen", s["casts"]], ["Treffer", s["hits"]]]
	var cw := r.size.x * 0.5
	for i in 4:
		var cx := r.position.x + 16.0 + (i % 2) * cw
		@warning_ignore("integer_division")
		var cy := r.position.y + 22.0 + (i / 2) * 32.0
		Ui.text(self, Ui.sans(), cx, cy, vals[i][0], 17, Ui.MUTED, 0, 0.4)
		Ui.text(self, Ui.sans_b(), cx + cw - 32.0, cy, number(float(vals[i][1])), 17, Ui.TEXT, 2, 0.4)

## A paragraph from (x, y) wrapped to width w; returns the line under its last line.
func _para(x: float, y: float, s: String, w: float, size: int, col: Color) -> float:
	var f := Ui.sans()
	var h := f.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, size).y
	draw_multiline_string(f, Vector2(x, y + f.get_ascent(size)), s, HORIZONTAL_ALIGNMENT_LEFT, w, size, -1, col)
	return y + h

## The seven elements in a circle (mv3_element_window): lit only those of her active abilities, a line in both colours
## between every two of them that react; the elements on her weapon's hits have a gold ring and neither light nor line.
## Below the rule, her reactions and, smaller, those with her weapon; the pointer on an element, a line or a row
## without its text explains it.
func _element_window(R: Rect2) -> void:
	Ui.panel(self, R, Ui.CARD, Ui.GOLD_LO)
	_ribbon(R.position.x + 22, R.position.y + 18, R.size.x - 44, "Elemente und Reaktionen")
	var E := element_geo()
	var O := owned()
	var mouse := Ui.mouse(self)
	var hot := line_at(E, O, mouse) if R.has_point(mouse) else []
	var x := R.position.x + 26.0
	var tw := R.size.x - 52.0
	var y := _para(x, float(E["cy"]) + float(E["R"]) + 72.0, RULE, tw, 17, Ui.MUTED) + 14.0
	var rows := reaction_rows(O, x, tw, y, R.end.y - 20.0)
	var tip := {}                      # the row under the pointer that stands without its text
	for r in rows:
		if r.has("pair") and (r["rect"] as Rect2).has_point(mouse):
			if r["kind"] == "pair":
				hot = r["pair"]
			if r["text"] == "":
				tip = r
	for q in O["pairs"]:
		var pa := element_pos(E, q[0])
		var pb := element_pos(E, q[1])
		var w := 6.0 if hot == q else 4.0
		var m := (pa + pb) * 0.5
		draw_line(pa, pb, Color(0.02, 0.02, 0.03), w + 4.0)
		draw_line(pa, m, Ui.element_col(q[0]), w)
		draw_line(m, pb, Ui.element_col(q[1]), w)
	for i in ElementBank.COUNT:
		var p := element_pos(E, i)
		var lit: bool = O["spell"][i]
		var col := Ui.element_col(i)
		if lit:
			draw_circle(p, 32.0, Color(col, 0.22))
		draw_circle(p, 24.0, CARD_LO)
		draw_arc(p, 24.0, 0.0, TAU, 40, col if lit else TRACK, 2.0)
		if O["weapon"][i]:
			draw_arc(p, 28.5, 0.0, TAU, 44, Ui.ACCENT, 2.5)
		Ui.element_gem(self, p.x, p.y, 13.0, i, lit)
		var nm := AbilityData.element_name(i)
		var nw := Ui.text_w(Ui.cond_b(), nm, 16)
		draw_rect(Rect2(p.x - nw * 0.5 - 4, p.y + 32, nw + 8, 22), Ui.CARD)
		Ui.text(self, Ui.cond_b(), p.x, p.y + 43, nm, 16, Ui.TEXT if lit else Ui.MUTED, 1, 0.3)
	for r in rows:
		var q: Rect2 = r["rect"]
		match r["kind"]:
			"hint":
				Ui.text(self, Ui.sans(), q.position.x, q.position.y + 12, "Deine aktiven Zauber reagieren noch nicht miteinander.", 17, Ui.MUTED, 0, 0.4)
			"head":
				draw_rect(Rect2(q.position.x, q.position.y, q.size.x, 1), LINE)
				draw_arc(q.position + Vector2(7, 17), 5.5, 0.0, TAU, 24, Ui.ACCENT, 2.0, true)
				Ui.text(self, Ui.cond_b(), q.position.x + 20, q.position.y + 17, "MIT DEINER WAFFE", 15, Ui.MUTED, 0, 0.3)
			_:
				var weapon: bool = r["kind"] == "weapon"
				_equation(q.position.x, q.position.y + 12, r["pair"][0], r["pair"][1], String(Reactions.pair(r["pair"][0], r["pair"][1]).get("name", "")), r["size"], Ui.TEXT2 if weapon else Ui.TEXT)
				if r["text"] != "":
					_para(q.position.x + 4, q.position.y + r["size"] + 11.0, r["text"], q.size.x - 4, r["small"], Ui.MUTED)
	# the explanations under the pointer lie on top
	for i in ElementBank.COUNT:
		if mouse.distance_to(element_pos(E, i)) <= 26.0:
			_element_tip(R, i, O, mouse)
			return
	if not tip.is_empty():
		_pair_tip(R, tip["pair"][0], tip["pair"][1], (tip["rect"] as Rect2).end.y + 4.0)
	elif line_at(E, O, mouse) == hot and not hot.is_empty():
		_pair_tip(R, hot[0], hot[1], float(E["cy"]) + float(E["R"]) + 64.0)

## "Feuer [gem] + Eis [gem] = Dampf" (mv3_rx_equation); y the middle of the line.
func _equation(x: float, y: float, a: int, b: int, name: String, size: int, col: Color = Ui.TEXT) -> void:
	var xx := x + 9.0
	Ui.element_gem(self, xx, y, 8.0, a)
	xx += 16.0
	xx += Ui.text(self, Ui.sans_b(), xx, y, "+", size, Ui.TEXT, 0, 0.3) + 12.0
	Ui.element_gem(self, xx, y, 8.0, b)
	xx += 16.0
	xx += Ui.text(self, Ui.sans_b(), xx, y, "=", size, Ui.TEXT, 0, 0.3) + 8.0
	Ui.text(self, Ui.sans_b(), xx, y, name, size, col, 0, 0.3)

func _tip_box(r: Rect2) -> void:
	draw_rect(Rect2(r.position + Vector2(4, 4), r.size), Color(0, 0, 0, 0.4))
	draw_rect(r, CARD_HI)
	draw_rect(r, LINE, false, 1.5)

## What an element does and which of her active abilities carry it (mv3_element_tip).
func _element_tip(R: Rect2, i: int, O: Dictionary, p: Vector2) -> void:
	var who: Array = []
	for f in sim.abilities.active:
		if f.el == i:
			who.append(f.title())
		if f.fused != 0 and AbilityData.element_of(f.fused) == i:
			who.append(AbilityData.title(f.fused))
	var s: String = ROLE[i]
	if not who.is_empty():
		s += "\nDeine aktiven Zauber: " + ", ".join(who)
	if O["weapon"][i]:
		s += "\nGoldring: Deine Combo-Hits tragen dieses Element."
	var w := 380.0
	var h := Ui.sans().get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w - 28, 17).y + 62.0
	var r := Rect2(minf(p.x + 18, R.end.x - w - 8), minf(p.y + 14, R.end.y - h - 8), w, h)
	_tip_box(r)
	Ui.text(self, Ui.sans_b(), r.position.x + 14, r.position.y + 22, AbilityData.element_name(i), 20, Ui.element_col(i), 0, 0.4)
	_para(r.position.x + 14, r.position.y + 40, s, w - 28, 17, Ui.TEXT)

## The card of a reaction (mv3_pair_tip): its band in both colours, the equation and its line, from y on or, where the
## panel ends, above.
func _pair_tip(R: Rect2, a: int, b: int, y: float) -> void:
	var P := Reactions.pair(a, b)
	var w := R.size.x - 52.0
	var s := String(P.get("text", ""))
	var h := Ui.sans().get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w - 28, 17).y + 70.0
	var r := Rect2(R.position.x + 26, y if y + h <= R.end.y - 8.0 else y - h - 38.0, w, h)
	_tip_box(r)
	draw_rect(Rect2(r.position.x + 1, r.position.y + 1, w * 0.5 - 1, 4), Ui.element_col(a))
	draw_rect(Rect2(r.position.x + w * 0.5, r.position.y + 1, w * 0.5 - 1, 4), Ui.element_col(b))
	_equation(r.position.x + 14, r.position.y + 28, a, b, String(P.get("name", "")), 20)
	_para(r.position.x + 14, r.position.y + 48, s, w - 28, 17, Ui.MUTED)

# ---------------------------------------------------------------- Optionen

## Optionen (mv3_options_draw): the settings on the left, the test helpers on the right; a click turns a row on.
func _options() -> void:
	Ui.panel(self, AREA, Ui.CARD, Ui.GOLD_LO)
	var r0 := option_rect(0)
	var c0 := cheat_rect(0)
	_ribbon(r0.position.x, AREA.position.y + 26, minf(420.0, r0.size.x), "Einstellungen")
	_ribbon(c0.position.x, AREA.position.y + 26, minf(420.0, c0.size.x), "Testhilfen")
	var mouse := Ui.mouse(self)
	var rows := Settings.rows()
	for i in rows.size():
		_option_row(option_rect(i), rows[i][0], rows[i][1], false, mouse)
	var cr := cheat_rows()
	for i in cr.size():
		_option_row(cheat_rect(i), cr[i][0], "Ein" if cr[i][1] else "Aus", cr[i][1], mouse)
	var ty := cheat_rect(cr.size()).position.y + 10.0
	_para(c0.position.x + 4, ty, "Nur zum Ausprobieren: gilt bis zum Ende des Laufs und wird nie gespeichert. Im Spiel zeigt oben links ein Hinweis, was eingeschaltet ist.", c0.size.x - 8, 17, Ui.MUTED)
	Ui.text(self, Ui.sans(), r0.position.x + 4, AREA.end.y - 36, "Klick auf eine Zeile schaltet weiter.", 17, Ui.MUTED, 0, 0.4)

func _option_row(r: Rect2, label: String, value: String, lit: bool, mouse: Vector2) -> void:
	var over := r.has_point(mouse)
	draw_rect(r, CARD_HI if over else CARD_LO)
	draw_rect(r, Ui.ACCENT if over else Color("3A4252"), false, 1.0)
	Ui.text(self, Ui.sans_b(), r.position.x + 20, r.get_center().y, label, 19, Ui.TEXT, 0, 0.4)
	var v := value.to_upper()
	var bw := maxf(150.0, Ui.text_w(Ui.cond_b(), v, 16) + 28.0)
	var b := Rect2(r.end.x - 12 - bw, r.position.y + 7, bw, r.size.y - 14)
	if over or lit:
		draw_rect(b, Ui.ACCENT)
	else:
		draw_rect(b, Color("161A23"))
		draw_rect(b, Color(1, 1, 1, 0.1), false, 1.0)
	Ui.text(self, Ui.cond_b(), b.get_center().x, b.get_center().y, v, 16, INK if over or lit else Ui.TEXT, 1, 0.0)

# ---------------------------------------------------------------- Review (review_pause_labels, review_feedback_*)

## The rows of the tab Review: [label, action, kind]; kind good and bad are the two verdicts.
func review_rows() -> Array:
	var v := Review.verdict(String(review.get("id", "")), int(review.get("revision", 1)))
	var vv := String(v.get("verdict", "good")) if not v.is_empty() else ""
	var out: Array = [["Gut (gespeichert) - aendern" if vv == "good" else "Gut - freigeben", "review_good", "good"],
		["Nicht gut (gespeichert) - aendern" if vv == "bad" else "Nicht gut", "review_bad", "bad"],
		["Szenario neu starten", "restart", ""]]
	var s: Dictionary = review.get("scenario", {})
	if String(s.get("type", "")) == "boss" and int(s.get("ability", -1)) > 0:
		out.append(["Attacke erneut ausloesen", "review_attack", ""])
	out.append_array([["Positionen zuruecksetzen", "review_reset", ""], ["Leben und Abklingzeiten auffuellen", "review_restore", ""],
		["Zurueck zum Review-Center", "review_back", ""]])
	return out

func review_rect(i: int) -> Rect2:
	return Rect2(AREA.end.x - 32.0 - REVIEW_W, AREA.position.y + 84.0 + i * 70.0 + (18.0 if i >= 2 else 0.0), REVIEW_W, 60.0)

func _review_press(i: int) -> void:
	var r: Array = review_rows()[clampi(i, 0, review_rows().size() - 1)]
	match String(r[1]):
		"review_good":
			open_verdict("good")
		"review_bad":
			open_verdict("bad")
		_:
			act.emit(r[1])

## The verdict dialog (review_feedback_open): the row opens it, Speichern saves; closing never saves. A verdict given
## before for this revision comes back with its decision and comment.
func open_verdict(v: String, text: String = "") -> void:
	var old := Review.verdict(String(review.get("id", "")), int(review.get("revision", 1)))
	var same := not old.is_empty() and String(old.get("verdict", "good")) == v
	fb = {"verdict": v, "decision": String(old.get("decision", "change")) if same and v == "bad" else ("keep" if v == "good" else "change")}
	box.text = text if text != "" else (String(old.get("comment", "")) if same else "")
	var g := verdict_geo()
	box.position = g["text"].position
	box.size = g["text"].size
	box.visible = true
	box.set_caret_line(box.get_line_count() - 1)
	box.set_caret_column(box.get_line(box.get_line_count() - 1).length())
	if is_inside_tree():
		box.grab_focus()
	audio.play("ui_click", 0.8)

func close_verdict() -> void:
	if fb.is_empty():
		return
	fb = {}
	if box != null:
		box.visible = false
		if box.is_inside_tree():
			box.release_focus()

func typing() -> bool:
	return not fb.is_empty()

## One line, at most COMMENT_MAX characters (pasted line breaks become spaces).
func _box_changed() -> void:
	var t := box.text.replace("\r", "").replace("\n", " ")
	if t.length() > Review.COMMENT_MAX:
		t = t.left(Review.COMMENT_MAX)
	if t != box.text:
		var c := box.get_caret_column()
		box.text = t
		box.set_caret_line(0)
		box.set_caret_column(mini(c, t.length()))

func verdict_geo() -> Dictionary:
	var w := 900.0
	var h := 470.0
	var x0 := (W - w) * 0.5
	var y0 := (H - h) * 0.5
	var bad := String(fb.get("verdict", "good")) == "bad"
	var bw := (w - 60.0) * 0.5
	return {"r": Rect2(x0, y0, w, h), "remove": Rect2(x0 + 24, y0 + 132, bw, 52), "change": Rect2(x0 + 36 + bw, y0 + 132, bw, 52),
		"text": Rect2(x0 + 24, y0 + (204.0 if bad else 132.0), w - 48, 150.0 if bad else 222.0),
		"save": Rect2(x0 + w - 24 - 280, y0 + h - 76, 280, 52), "cancel": Rect2(x0 + 24, y0 + h - 76, 220, 52)}

## The keys and clicks of the dialog (review_feedback_step); false lets the text box have them.
func _verdict_input(ev: InputEvent) -> bool:
	var g := verdict_geo()
	if ev is InputEventKey and ev.pressed:
		match ev.physical_keycode:
			KEY_ESCAPE:
				close_verdict()
				audio.play("ui_back", 0.8)
				return true
			KEY_ENTER, KEY_KP_ENTER:
				_save_verdict()
				return true
			KEY_TAB:
				if fb["verdict"] == "bad" and not ev.echo:
					fb["decision"] = "change" if fb["decision"] == "remove" else "remove"
					audio.play("ui_hover", 0.5)
				return true
		return false
	if ev is InputEventMouseButton:
		var p: Vector2 = ev.position
		if g["text"].has_point(p):
			return false
		if ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if fb["verdict"] == "bad" and g["remove"].has_point(p):
				fb["decision"] = "remove"
				audio.play("ui_click", 0.7)
			elif fb["verdict"] == "bad" and g["change"].has_point(p):
				fb["decision"] = "change"
				audio.play("ui_click", 0.7)
			elif g["save"].has_point(p):
				_save_verdict()
			elif g["cancel"].has_point(p):
				close_verdict()
				audio.play("ui_back", 0.8)
		return true
	return false

func _save_verdict() -> void:
	var v := String(fb["verdict"])
	var d := String(fb["decision"])
	var ok := Review.save(review, v, d, box.text)
	close_verdict()
	saved_t = 5.0
	if ok:
		audio.play("chest_open" if v == "good" else "ui_click", 0.8)
		saved_note = ("TEST: " if Review.test else "") + ("Gut gespeichert" if v == "good" else ("Nicht gut (komplett weg) gespeichert" if d == "remove" else "Nicht gut (anders umsetzen) gespeichert"))
	else:
		audio.play("ui_back", 0.8)
		saved_note = "Urteil konnte nicht gespeichert werden - bitte erneut versuchen."

static func state_text(st: String) -> String:
	return {"open": "Offen - wartet auf deine Pruefung", "local": "Von dir als gut bewertet - wartet auf den Agenten",
		"processed": "Freigegeben und verarbeitet", "local_bad": "Von dir als nicht gut bewertet - wartet auf den Agenten",
		"rejected": "Nicht gut - der Agent setzt es um oder entfernt es", "superseded": "Durch neue Revision ersetzt",
		"withdrawn": "Zurueckgezogen - vom Agenten nach Design-Kanon entschieden (keine persoenliche Freigabe)"}.get(st, "Freigegeben")

## What the user said about a revision, in a line ("" none).
static func verdict_text(v: Dictionary) -> String:
	if v.is_empty():
		return ""
	var t := "gut" if String(v.get("verdict", "good")) == "good" else ("nicht gut, komplett weg" if String(v.get("decision", "change")) == "remove" else "nicht gut, anders umsetzen")
	var c := String(v.get("comment", ""))
	return t + (" - \"%s\"" % c if c != "" else "")

## The lines of an entry: [label, text] (the detail of review_center_draw).
static func entry_lines(e: Dictionary) -> Array:
	var s: Dictionary = e.get("scenario", {})
	var st := Review.state(e)
	var stt := state_text(st)
	var vt := verdict_text(Review.verdict(String(e["id"]), int(e.get("revision", 1))))
	if vt != "":
		stt += " | Dein Urteil: " + vt
	var ab := int(s.get("ability", -1))
	var sz := "Testraum ohne Gegner" if String(s.get("type", "")) == "showroom" else "Freie Szene"
	if String(s.get("type", "")) == "boss":
		var key := Review.boss_key(String(s.get("boss", "")))
		var bn: String = TestMenu.boss_entry(key)[1] if key != "" else String(s.get("boss", ""))
		sz = "Bosskampf %s, Stufe %d%s" % [bn, Review.stage(s), (", Attacke %d wiederholt" % ab) if ab > 0 else ", Rotation"]
	var pl := "%s, Minute %d" % [Review.class_name_of(s), Review.minute(s)]
	if s.has("level"):
		pl += ", Level %d" % int(s["level"])
	var out := [["Kategorie", String(e.get("category", ""))], ["Inhalt", String(e.get("content", ""))], ["Status", stt],
		["Spieler", pl], ["Szenario", sz], ["Revision", "%d  |  Auftrag: %s  |  seit %s" % [int(e.get("revision", 1)), String(e.get("task", "")), String(e.get("created", ""))]]]
	var gone := Review.missing(e)
	if not gone.is_empty():
		out.append(["Nicht in Godot", ", ".join(gone)])
	return out

## The tab Review: what the scenario is and what to look at on the left, the verdicts and the helpers on the right.
func _review() -> void:
	Ui.panel(self, AREA, Ui.CARD, Ui.GOLD_LO)
	var x := AREA.position.x + 36.0
	var w := AREA.size.x - 72.0 - REVIEW_W - 56.0
	_ribbon(x - 4, AREA.position.y + 26, minf(420.0, w), "Review")
	var y := _title_para(x, AREA.position.y + 74, String(review.get("title", "")), w)
	y += 14.0
	for l in entry_lines(review):
		Ui.text(self, Ui.cond_b(), x, y + 12, String(l[0]).to_upper(), 15, Ui.MUTED, 0, 0.0)
		y = _para(x + 170, y, String(l[1]), w - 170, 18, Ui.TEXT2) + 10.0
	y += 14.0
	_ribbon(x - 4, y, minf(420.0, w), "Worauf achten")
	_para(x, y + 46, String(review.get("goal", "")), w, 19, Ui.TEXT)
	var mouse := Ui.mouse(self)
	var rows := review_rows()
	for i in rows.size():
		_review_row(review_rect(i), rows[i], i == review_sel, mouse)
	var hr := review_rect(rows.size() - 1)
	var ty := hr.end.y + 30.0
	var v := Review.verdict(String(review.get("id", "")), int(review.get("revision", 1)))
	var hint := "Gut oder Nicht gut waehlen und dazuschreiben, was gut war oder was anders sein soll (tippen oder Win+H). Verlassen ohne Urteil laesst den Eintrag offen."
	if not v.is_empty():
		hint = "Du hast \"%s\" gespeichert%s Der Agent liest es beim naechsten Auftrag." % ["Gut" if String(v.get("verdict", "good")) == "good" else "Nicht gut",
			(": " + String(v.get("comment", ""))) if String(v.get("comment", "")) != "" else "."]
	ty = _para(hr.position.x + 4, ty, hint, REVIEW_W - 8, 17, Ui.MUTED)
	if saved_t > 0.0 and saved_note != "":
		Ui.text(self, Ui.sans_b(), hr.position.x + 4, ty + 22, saved_note, 18, Color(Ui.UP if not saved_note.begins_with("Urteil") else Ui.HP, minf(1.0, saved_t)), 0, 0.4)

func _title_para(x: float, y: float, s: String, w: float) -> float:
	var f := Ui.serif_b()
	var h := f.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, 30).y
	draw_multiline_string(f, Vector2(x, y + f.get_ascent(30)), s, HORIZONTAL_ALIGNMENT_LEFT, w, 30, -1, Ui.ACCENT)
	return y + h

## A row of the tab Review: the verdicts green with a check and red with a cross (darker once saved), the rest plain.
func _review_row(r: Rect2, row: Array, on: bool, mouse: Vector2) -> void:
	var over := r.has_point(mouse)
	var kind := String(row[2])
	var label := String(row[0])
	if kind == "":
		draw_rect(r, CARD_HI if over or on else CARD_LO)
		draw_rect(r, Ui.ACCENT if over or on else Color("3A4252"), false, 1.0)
		Ui.text(self, Ui.sans_b(), r.position.x + 22, r.get_center().y, label, 20, Ui.TEXT, 0, 0.4)
		return
	var good := kind == "good"
	var done := label.contains("gespeichert")
	var base := (Color8(40, 96, 58) if done else Color8(34, 112, 62)) if good else (Color8(104, 44, 40) if done else Color8(128, 48, 42))
	draw_rect(r, base.lightened(0.12) if over else base)
	draw_rect(r, Color.WHITE if over or on else (Ui.UP if good else Ui.HP), false, 2.0)
	var cx := r.position.x + 32.0
	var cy := r.get_center().y
	if good:
		draw_polyline(PackedVector2Array([Vector2(cx - 10, cy), Vector2(cx - 3, cy + 8), Vector2(cx + 11, cy - 9)]), Color.WHITE, 4.0, true)
	else:
		draw_line(Vector2(cx - 9, cy - 9), Vector2(cx + 9, cy + 9), Color.WHITE, 4.0, true)
		draw_line(Vector2(cx - 9, cy + 9), Vector2(cx + 9, cy - 9), Color.WHITE, 4.0, true)
	Ui.text(self, Ui.sans_b(), r.position.x + 62, cy, label, 21, Color.WHITE, 0, 0.5)

## The dialog over the pause (review_feedback_draw): heading, the question, komplett weg / anders umsetzen for "Nicht
## gut", the text box (TextEdit, a child above this layer), the count, Speichern and Abbrechen. Its own layer above the
## page, so the veil covers every line of it.
func _verdict_dialog(ci: Control) -> void:
	if not typing():
		return
	var g := verdict_geo()
	var r: Rect2 = g["r"]
	var good := String(fb["verdict"]) == "good"
	var col := Ui.UP if good else Ui.HP
	ci.draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.7))
	ci.draw_rect(Rect2(r.position + Vector2(0, 8), r.size), Color(0, 0, 0, 0.45))
	Ui.panel(ci, r, Color(0.07, 0.085, 0.12, 0.98), col)
	ci.draw_rect(Rect2(r.position.x + 24, r.position.y + 26, 40, 4), col)
	Ui.text(ci, Ui.serif_b(), r.position.x + 24, r.position.y + 62, "GUT - FREIGEBEN" if good else "NICHT GUT", 34, col, 0, 0.6)
	var q := "Was war gut? Wunsch dazu, z. B. \"genau so, nur etwas schneller\" (freiwillig)." if good \
		else "Soll es komplett weg oder anders umgesetzt werden? Was genau? (Tab oder Klick waehlt)"
	ci.draw_multiline_string(Ui.sans(), Vector2(r.position.x + 24, r.position.y + 90 + Ui.sans().get_ascent(18)), q, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 48, 18, -1, Ui.TEXT2)
	var mouse := Ui.mouse(ci)
	if not good:
		for k in ["remove", "change"]:
			var b: Rect2 = g[k]
			var on: bool = String(fb["decision"]) == k
			ci.draw_rect(b, SEL if on else (CARD_HI if b.has_point(mouse) else CARD_LO))
			ci.draw_rect(b, Ui.ACCENT if on else Color(1, 1, 1, 0.16), false, 1.5 if on else 1.0)
			Ui.text(ci, Ui.sans_b(), b.get_center().x, b.get_center().y, ("> " if on else "") + ("Komplett weg" if k == "remove" else "Anders umsetzen"), 20, Ui.ACCENT if on else Ui.TEXT2, 1, 0.4)
	var t: Rect2 = g["text"]
	Ui.text(ci, Ui.sans(), t.position.x, t.end.y + 20, "Tippen, einfuegen oder diktieren (Windows: Win+H)  |  %d / %d Zeichen" % [box.text.length(), Review.COMMENT_MAX], 16, Ui.MUTED, 0, 0.0)
	for k in ["save", "cancel"]:
		var b: Rect2 = g[k]
		var over := b.has_point(mouse)
		var strong: bool = k == "save"
		ci.draw_rect(b, Color(0.16, 0.12, 0.07, 0.95) if over else (Color(0.1, 0.08, 0.05, 0.95) if strong else Color(0.06, 0.05, 0.06, 0.95)))
		ci.draw_rect(b, Ui.GOLD_HI if over else (col if strong else Ui.GOLD_LO), false, 2.0)
		Ui.text(ci, Ui.sans_b(), b.get_center().x, b.get_center().y, "Speichern (Enter)" if strong else "Abbrechen (Esc)", 20, (col if strong else Ui.TEXT2) if not over else Ui.GOLD_HI, 1, 0.4)
