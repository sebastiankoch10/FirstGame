class_name PauseMenu
extends Control
## The pause with its tabs (pause_tabs and menu_v3 of the GameMaker version, K81 package 6 Teil 3): one menu for Esc,
## C and T. Along the top its name, the six tabs (Status, Ausruestung, Zauber, Talente, Chronik, Optionen; a click, Q and E,
## or the arrows switch; the last one stays for the next pause) and the actions (Fortsetzen, Neuer Lauf, Zum Titel,
## Beenden). Ausruestung and Talente show the character window and the talent window of the run under the bar
## (Screens opens them); Status, Zauber, Chronik (Chronicle) and Optionen are drawn here. Since the windows keep their own bottom rows, the
## actions stand at the top right instead of the template's bar along the bottom.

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
const BAR_H := 86.0
const TAB_X := 176.0
const TAB_Y := 22.0
const TAB_W := 128.0
const TAB_H := 42.0
const TAB_GAP := 8.0
const ACT_W := 176.0
const AREA := Rect2(48, 106, 1824, 944)
const ROW_H := 114.0               # a place of the spells tab: name and rank, below them the runes, large enough to drag
const STONE := 14.0                # a rune in the list
const GROUP_GAP := 66.0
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
const RULE := "Ein Treffer eines Zaubers hinterlaesst dessen Element auf dem Gegner. Trifft ein Zauber mit einem anderen Element, zuendet die Reaktion und verbraucht es. Reaktionen stapeln sich nicht: Jeder Gegner nimmt nur den Schaden von einer."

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
var chronicle := Chronicle.new()  # the page Chronik
var drag := {}                     # the rune she drags in the spells tab: {f (its ability), rune}
var answer: Array = []            # what became of the last one: [line, colour, when]
var moved := {}                   # the stone that lights up after it: {rune, f, t}
var _stones: Array = []           # the runes of the detail as drawn last: [{f, rune, c}]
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

func _process(dt: float) -> void:
	time += dt
	var reading := visible and tab == CHRONICLE
	if _reading and not reading:
		sim.story.seen()
	_reading = reading
	if not visible or tab != SPELLS:
		drag = {}
	if visible:
		queue_redraw()
		icons.queue_redraw()

func own_tab() -> bool:
	return tab == STATUS or tab == SPELLS or tab == CHRONICLE or tab == OPTIONS

func tabs() -> Array:
	return TABS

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

## The spells tab (mv3_spell_geometry): her card, the list of the four places, the detail and the element window.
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
		var held: Array = sim.abilities.active if g == 0 else sim.abilities.passive
		for i in _slots(g == 0):
			out.append({"group": g, "slot": i, "f": held[i] if i < held.size() else null})
	return out

static func _slots(active: bool) -> int:
	return Runes.SPELLS if active else Runes.GUARDS

func spell_row_rect(k: int) -> Rect2:
	var G := spell_geo()
	var na := _slots(true)
	var g := 1 if k >= na else 0
	var i := k - na if g == 1 else k
	return Rect2(G["lx"] + 14.0, AREA.position.y + 62.0 + g * (na * ROW_H + GROUP_GAP) + i * ROW_H, G["lw"] - 28.0, ROW_H - 8.0)

## Where rune j of place k lies in the list.
func stone_at(k: int, j: int) -> Vector2:
	return spell_row_rect(k).position + Vector2(24.0 + j * 36.0, 80.0)

## The rune of the list or of the detail at p: {f, rune, c}, empty without one.
func rune_at(p: Vector2) -> Dictionary:
	var rows := spell_rows()
	for k in rows.size():
		var f: Form = rows[k]["f"]
		if f != null:
			for j in f.runes.size():
				if p.distance_to(stone_at(k, j)) <= STONE + 4.0:
					return {"f": f, "rune": f.runes[j], "c": stone_at(k, j)}
	for s in _stones:
		if p.distance_to(s["c"]) <= STONE + 4.0 and (s["f"] as Form).runes.has(s["rune"]):
			return s
	return {}

## What letting go of the rune she drags at p would do: {to (the ability, null), other (the rune it changes places
## with), why (it cannot: the reason)}.
func drop_at(p: Vector2) -> Dictionary:
	var rows := spell_rows()
	for k in rows.size():
		var f: Form = rows[k]["f"]
		if f == null or not spell_row_rect(k).has_point(p) or f == drag["f"]:
			continue
		var on := rune_at(p)
		var other: String = on["rune"] if not on.is_empty() else ""
		if other != "" and Runes.bar(drag["f"], f, drag["rune"], other) != "" and Runes.bar(drag["f"], f, drag["rune"]) == "":
			other = ""                       # it cannot change places, but there is room beside it
		return {"to": f, "other": other, "why": Runes.bar(drag["f"], f, drag["rune"], other)}
	return {"to": null, "other": "", "why": ""}

## She lets the rune go at p.
func _drop(p: Vector2) -> void:
	var D := drop_at(p)
	var to: Form = D["to"]
	var from: Form = drag["f"]
	var r: String = drag["rune"]
	drag = {}
	if to == null:
		return
	if D["why"] != "":
		answer = [D["why"], Ui.ACCENT, time]
		audio.play("ui_back", 0.7)
		return
	sim.runes.move(from, to, r, D["other"])
	answer = ["%s sitzt jetzt in %s." % [Runes.stone(r), to.title()] if D["other"] == "" else "%s und %s haben getauscht." % [Runes.stone(r), Runes.stone(D["other"])], Ui.UP, time]
	moved = {"rune": r, "f": to, "t": time}
	spell_sel = spell_rows().find_custom(func(row): return row["f"] == to)
	audio.play("spell_select", 0.9)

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
	return {"cx": G["ex"] + G["ew"] * 0.5, "cy": AREA.position.y + 108.0 + R, "R": R}

func element_pos(E: Dictionary, i: int) -> Vector2:
	return ElementCircle.pos(E, i)

## The elements of her active abilities, those on her weapon's hits and the reactions of the panel
##.
func owned() -> Dictionary:
	var O := ElementCircle.owned(sim.abilities)
	var weapon: Array = []
	weapon.resize(ElementBank.COUNT)
	weapon.fill(false)
	for p in sim.blows.got:
		var we := sim.hit_element(p)
		if we >= 0 and we < ElementBank.COUNT:
			weapon[we] = true
	O["weapon"] = weapon
	return O

## The rows under the circle from y0 down to y1: [{kind, rect, pair, text}], kind "pair" (a reaction she can set off) or
## "hint" (none). Few reactions stand with their line of text; the more there are, the closer they stand, at last in two
## columns, so that none ever leaves the panel (at most 15).
func reaction_rows(O: Dictionary, x: float, w: float, y0: float, y1: float) -> Array:
	var out: Array = []
	for step in 3:
		out = _reaction_rows(O, x, w, y0, step)
		if (out[-1]["rect"] as Rect2).end.y <= y1:
			break
	return out

func _reaction_rows(O: Dictionary, x: float, w: float, y0: float, step: int) -> Array:
	if O["pairs"].is_empty():
		return [{"kind": "hint", "rect": Rect2(x, y0, w, 26.0)}]
	var out: Array = []
	var y := y0
	var cols := 2 if step == 2 else 1
	var n: int = O["pairs"].size()
	for i in n:
		var q: Array = O["pairs"][i]
		var h := 30.0
		var text := String(Reactions.pair(q[0], q[1]).get("text", "")) if step == 0 else ""
		if text != "":
			h = 32.0 + Ui.sans().get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, w - 4.0, 16).y
		out.append({"kind": "pair", "rect": Rect2(x + (i % cols) * w / cols, y, w / cols, h), "pair": q, "text": text})
		if i % cols == cols - 1 or i == n - 1:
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
			elif k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
				act.emit("resume")
			return true
		return false
	if ev is InputEventMouseButton and not ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and not drag.is_empty():
		_drop(ev.position)
		return true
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
				var stone := rune_at(p)
				if not stone.is_empty():           # a press on a rune takes it along (user 26.12.2026)
					drag = {"f": stone["f"], "rune": stone["rune"]}
					answer = []
					audio.play("ui_click", 0.8)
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
	_stones.clear()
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
	_bar()
	if tab == STATUS:
		_buffs()
	if not drag.is_empty():
		RuneSigns.stone(self, Ui.mouse(self), STONE * 1.35, drag["rune"], 1.0)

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
	Ui.text(self, Ui.sans(), cx, y + 114, "Zeit  " + clock(sim.clock()), 18, Ui.MUTED, 1, 0.5)
	if r.size.x < 360.0:
		return
	var rows: Array = [["Kraft", "%.1f" % hero.power], ["Kritisch", "%d %%" % roundi(hero.crit * 100.0)],
		["Wirkflaeche", "%d %%" % roundi(hero.spell_area * 100.0)], ["Ausholzeit", "%d %%" % roundi(hero.spell_cdr * 100.0)]]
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

## Zauber (mv3_spells_draw): the three active places and the one that protects her, the detail of the chosen one and the window of
## the elements and reactions.
func _spells() -> void:
	var G := spell_geo()
	var rows := spell_rows()
	spell_sel = clampi(spell_sel, 0, rows.size() - 1)
	_hero_card(Rect2(AREA.position, Vector2(G["hw"], AREA.size.y)))
	var L := Rect2(G["lx"], AREA.position.y, G["lw"], AREA.size.y)
	Ui.panel(self, L, Ui.CARD, Ui.GOLD_LO)
	var na := _slots(true)
	for g in 2:
		_ribbon(L.position.x + 14, AREA.position.y + 18.0 + g * (na * ROW_H + GROUP_GAP), L.size.x - 28, "Angreifende Zauber" if g == 0 else "Schutzzauber")
	var mouse := Ui.mouse(self)
	var over := {} if drag.is_empty() else drop_at(mouse)
	for k in rows.size():
		_spell_row(k, rows[k]["f"], mouse, over)
	_rune_help(L, over)
	var D := Rect2(G["dx"], AREA.position.y, G["dw"], AREA.size.y)
	Ui.panel(self, D, Ui.CARD, Ui.GOLD_LO)
	if not over.is_empty() and over["to"] != null and over["why"] == "":
		_move_detail(D, over)
	else:
		_detail(D, rows[spell_sel])
	_element_window(Rect2(G["ex"], AREA.position.y, G["ew"], AREA.size.y))

## A place of the list: symbol, name, rank and element, below them its runes and empty sockets. While she drags a rune
## the abilities that take it light up and the others fade.
func _spell_row(k: int, f: Form, mouse: Vector2, over: Dictionary) -> void:
	var r := spell_row_rect(k)
	var on := k == spell_sel
	draw_rect(r, SEL if on else (CARD_HI if r.has_point(mouse) and drag.is_empty() else CARD_LO))
	draw_rect(r, Ui.ACCENT if on else LINE, false, 1.5)
	if f == null:
		Ui.text(self, Ui.sans(), r.position.x + 68, r.position.y + 32, "- frei -", 18, Ui.TEXT2 if on else Ui.MUTED, 0, 0.4)
		return
	_icons.append([Ui.ability_icon(f.id), Rect2(r.position.x + 8, r.position.y + 7, 48, 48)])
	var nm := f.title()
	var nw := r.size.x - 104.0
	var ns := Ui.fit_size(Ui.sans_b(), nm, 18, nw, 13)
	Ui.text(self, Ui.sans_b(), r.position.x + 68, r.position.y + 20, DamageMeter.fit(Ui.sans_b(), nm, nw, ns), ns, Ui.GOLD_HI if on else Ui.TEXT, 0, 0.5)
	for p in 9:
		draw_circle(Vector2(r.position.x + 72 + p * 13, r.position.y + 44), 3.6, (Ui.GOLD_HI if on else Ui.ACCENT) if p < f.rank else TRACK)
	if f.el >= 0:
		Ui.element_gem(self, r.end.x - 18.0, r.position.y + 30.0, 9.0, f.el)
	for j in maxi(f.runes.size(), Runes.sockets(f.rank)):
		var c := stone_at(k, j)
		if j >= f.runes.size():
			RuneSigns.socket(self, c, STONE)
			continue
		var q := f.runes[j]
		if not drag.is_empty() and drag["f"] == f and drag["rune"] == q:
			RuneSigns.socket(self, c, STONE)      # it is in her hand
			continue
		var fresh: bool = not moved.is_empty() and moved["f"] == f and moved["rune"] == q
		var glow := clampf(1.0 - (time - float(moved["t"])) / 1.2, 0.0, 1.0) if fresh else 0.0
		if (drag.is_empty() and c.distance_to(mouse) <= STONE + 4.0) or (not over.is_empty() and over["to"] == f and over["other"] == q and over["why"] == ""):
			glow = 1.0
		RuneSigns.stone(self, c, STONE, q, glow)
	if drag.is_empty() or drag["f"] == f:
		return
	var free := Runes.bar(drag["f"], f, drag["rune"]) == ""
	var trade := f.runes.any(func(q): return Runes.bar(drag["f"], f, drag["rune"], q) == "")
	if not free and not trade:
		draw_rect(r, Color(0.02, 0.02, 0.03, 0.62))
	elif over["to"] == f and over["why"] == "":
		draw_rect(r.grow(1.0), RuneSigns.col(drag["rune"]), false, 3.0)
	else:
		draw_rect(r, Color(RuneSigns.col(drag["rune"]), 0.35 + 0.3 * (0.5 + 0.5 * sin(time * 6.0))), false, 2.0)

## Below the list: how runes are moved, or what became of the last one.
func _rune_help(L: Rect2, over: Dictionary) -> void:
	var y := spell_row_rect(spell_rows().size() - 1).end.y + 26.0
	var x := L.position.x + 18.0
	var w := L.size.x - 36.0
	y = _para(x, y, "Runen umsetzen: Zieh eine Rune mit der Maus auf einen anderen Zauber. Laesst du sie auf einer Rune los, tauschen beide.", w, 16, Ui.MUTED) + 12.0
	if not over.is_empty() and over["why"] != "":
		_para(x, y, over["why"], w, 17, Ui.ACCENT)
	elif not answer.is_empty() and time - float(answer[2]) < 6.0:
		_para(x, y, answer[0], w, 17, answer[1])

## While a rune hovers over an ability that takes it: that one and the one it leaves, before and after.
func _move_detail(D: Rect2, over: Dictionary) -> void:
	var to: Form = over["to"]
	var from: Form = drag["f"]
	var r: String = drag["rune"]
	var a := to.runes.duplicate()
	var b := from.runes.duplicate()
	if over["other"] == "":
		a.append(r)
		b.erase(r)
	else:
		a[a.find(over["other"])] = r
		b[b.find(r)] = over["other"]
	var y := D.position.y + 22.0
	for q in [[to, a], [from, b]]:
		var f: Form = q[0]
		Ui.text(self, Ui.serif_b(), D.position.x + 40.0, y + 12.0, f.title(), 24, Ui.TEXT, 0, 0.6)
		y = RuneWindow.compare(self, sim, Rect2(D.position.x + 40.0, y + 36.0, D.size.x - 80.0, 0.0), f, f.runes, q[1], time) + 26.0

## The detail of the chosen place (mv3_spells_draw): symbol, name, kind, rank and element, its text, the values of its
## rank, its runes and what the next rank brings.
func _detail(D: Rect2, row: Dictionary) -> void:
	var f: Form = row["f"]
	var x := D.position.x + 28.0
	var tw := D.size.x - 56.0
	if f == null:
		draw_multiline_string(Ui.sans(), Vector2(x, D.position.y + 52), "Dieser Platz ist noch frei. Neue Zauber kommen beim Stufenaufstieg.", HORIZONTAL_ALIGNMENT_LEFT, tw, 20, -1, Ui.MUTED)
		return
	var frame := Rect2(x, D.position.y + 24, 76, 76)
	draw_rect(frame, CARD_LO)
	draw_rect(frame, LINE, false, 1.5)
	_icons.append([Ui.ability_icon(f.id), frame.grow(-6.0)])
	var rk := f.rank
	var nm := f.title()
	Ui.text(self, Ui.serif_b(), x + 96, D.position.y + 46, nm, Ui.fit_size(Ui.serif_b(), nm, 28, tw - 96.0, 14), Ui.TEXT, 0, 0.6)
	var kind := "Angriff" if row["group"] == 0 else "Schutz"
	var els := AbilityData.element_name(f.el)
	Ui.text(self, Ui.cond_b(), x + 98, D.position.y + 78, ("%s  |  Rang %d / 9  |  %s" % [kind, rk, els]).to_upper(), 16, Ui.TEXT2, 0, 0.4)
	for p in 9:
		Ui.diamond(self, x + 104 + p * 18.0, D.position.y + 102, 5.0, Ui.GOLD if p < rk else TRACK, Ui.GOLD_LO)
	var y := D.position.y + 130.0
	draw_line(Vector2(x, y), Vector2(D.end.x - 28, y), Color(Ui.MUTED, 0.4), 1.0)
	y += 18.0
	y = _para(x, y, AbilityData.text(f.id), tw, 18, Ui.TEXT2) + 16.0
	y = _runes(f, x, y, tw) + 14.0
	var values := func(a: int, b: int) -> Array: return f.all_rows(sim.hero.power, a, b)
	var lim := D.end.y - 150.0          # the strip of this run stands below it
	_ribbon(x, y, minf(260.0, tw), "Werte")
	y += 44.0
	for v in values.call(rk, rk):
		Ui.text(self, Ui.sans(), x, y, v[0], 18, Ui.MUTED, 0, 0.4)
		Ui.text(self, Ui.sans_b(), D.end.x - 28, y, v[1], 18, Ui.TEXT, 2, 0.4)
		y += 28.0
	y += 10.0
	if rk < AbilityData.MAX_RANK and y < lim - 80.0:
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

## The runes of ability f from (x, y): each stone with what it does, then the empty sockets; returns the y below.
func _runes(f: Form, x: float, y: float, w: float) -> float:
	_ribbon(x, y, minf(260.0, w), "Runen")
	y += 40.0
	for r in f.runes:
		var c := Vector2(x + 15.0, y + 15.0)
		_stones.append({"f": f, "rune": r, "c": c})
		RuneSigns.stone(self, c, STONE, r, 1.0 if drag.is_empty() and c.distance_to(Ui.mouse(self)) <= STONE + 4.0 else 0.0)
		Ui.text(self, Ui.sans_b(), x + 40.0, y + 6.0, Runes.NAMES[r], 17, RuneSigns.col(r), 0, 0.4)
		var t := Runes.text_in(f, r)
		Ui.text(self, Ui.sans(), x + 40.0, y + 25.0, t, Ui.fit_size(Ui.sans(), t, 15, w - 44.0, 12), Ui.TEXT2, 0, 0.4)
		y += 42.0
	for j in Runes.empty_in(f):
		RuneSigns.socket(self, Vector2(x + 15.0 + j * 32.0, y + 13.0), 13.0)
	if Runes.empty_in(f) > 0:
		y += 32.0
	return y

## This run (the strip of mv3_spells_draw, K70): damage, healing, casts and hits of the ability.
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
## Below the rule, her reactions; the pointer on an element, a line or a row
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
	var y := _para(x, float(E["cy"]) + float(E["R"]) + 60.0, RULE, tw, 17, Ui.MUTED) + 14.0
	var rows := reaction_rows(O, x, tw, y, R.end.y - 20.0)
	var tip := {}                      # the row under the pointer that stands without its text
	for r in rows:
		if r.has("pair") and (r["rect"] as Rect2).has_point(mouse):
			if r["kind"] == "pair":
				hot = r["pair"]
			if r["text"] == "":
				tip = r
	for q in O["pairs"]:
		ElementCircle.line(self, E, q, hot == q)
	for i in ElementBank.COUNT:
		ElementCircle.node(self, E, i, O["spell"][i], O["weapon"][i], Ui.CARD)
	for r in rows:
		var q: Rect2 = r["rect"]
		match r["kind"]:
			"hint":
				_para(q.position.x, q.position.y, "Noch keine: Deine aktiven Zauber tragen noch keine zwei Elemente.", q.size.x, 17, Ui.MUTED)
			_:
				ElementCircle.equation(self, q.position.x, q.position.y + 12, r["pair"][0], r["pair"][1], String(Reactions.pair(r["pair"][0], r["pair"][1]).get("name", "")), 19, Ui.TEXT)
				if r["text"] != "":
					_para(q.position.x + 4, q.position.y + 30.0, r["text"], q.size.x - 4, 16, Ui.MUTED)
	# the explanations under the pointer lie on top
	for i in ElementBank.COUNT:
		if mouse.distance_to(element_pos(E, i)) <= 26.0:
			_element_tip(R, i, O, mouse)
			return
	if not tip.is_empty():
		_pair_tip(R, tip["pair"][0], tip["pair"][1], (tip["rect"] as Rect2).end.y + 4.0)
	elif line_at(E, O, mouse) == hot and not hot.is_empty():
		_pair_tip(R, hot[0], hot[1], float(E["cy"]) + float(E["R"]) + 64.0)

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
	var s: String = ROLE[i]
	if not who.is_empty():
		s += "\nDeine aktiven Zauber: " + ", ".join(who)
	if O["weapon"][i]:
		s += "\nGoldring: Deine Auto-Hits tragen dieses Element."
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
	ElementCircle.equation(self, r.position.x + 14, r.position.y + 28, a, b, String(P.get("name", "")), 20)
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
