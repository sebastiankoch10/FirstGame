class_name PauseMenu
extends Control
## The pause (user 26.12.2026, picture "Gemalt 1"): one menu for Esc, C and T. Along the top where and how long she is,
## the six tabs (a click, Q and E or the arrows; the last one stays for the next pause) and the way back into the run.
## Held is the page of GearWindow, Talente that of TalentWindow (Screens opens them); Zauber with the damage meter,
## Karte with the tasks and the numbers of the run, Chronik (Chronicle) and Einstellungen are drawn here. A new run and
## the way out stand on the last page, away from what is pressed every day; a new run asks once more.

signal pick_tab(t: int)
signal act(id: String)

const W := 1920.0
const H := 1080.0
const TABS := ["Held", "Zauber", "Talente", "Karte", "Chronik", "Einstellungen"]
const HERO := 0
const SPELLS := 1
const TALENTS := 2
const MAP := 3
const CHRONICLE := 4
const OPTIONS := 5
const MAP_AREA := Rect2(500.0, 150.0, 1348.0, 864.0)      # the map in the tab Karte
const BAR_H := 92.0
const TAB_Y := 47.0
const TAB_GAP := 64.0              # between two names of the bar
const AREA := Rect2(44, 126, 1832, 912)     # the window of every page
const ROW_H := 134.0               # a place of the spells tab: name and rank, below them the runes, large enough to drag
const STONE := 15.0                # a rune in the list
const LIST := Vector2(72, 432)     # the columns of the spells tab, from and to
const DETAIL := Vector2(476, 1112)
const RIGHT := Vector2(1156, 1848)
const GOOD := Color8(126, 224, 170)
const CARD_LO := Color("11141B")
const CARD_HI := Color("1E2330")
const LINE := Color("343C4E")
const SEL := Color("2B2518")
const TRACK := Color("2A303C")
const INK := Color("07090D")      # dark text on amber
# element_role_text: what an element does
const ROLE := ["Brennt nach und explodiert.", "Verlangsamt und friert ein.", "Springt von Ziel zu Ziel.", "Schneidet und wirbelt.",
	"Schlaegt schwer zu und haelt fest.", "Richtet von oben und heilt.", "Zieht zusammen und raubt Leben."]
const RULE := "Trifft ein zweites Element denselben Gegner, gibt es eine Reaktion."

var sim: Sim
var audio: Sfx
var tab := HERO
var spell_sel := 0
var to_title := false             # leaving goes back to the title (else only Beenden)
var asked := ""                   # "restart" once Neuer Lauf was pressed: the next press does it
var time := 0.0
var searching := false            # the talent window takes letters (Screens sets it): Q, E, T and C stay its own
var icons := Layer.new()          # the symbols of the meter, sharp
var chronicle := Chronicle.new()  # the page Chronik
var drag := {}                    # the rune she drags in the spells tab: {f (its ability), rune}
var answer: Array = []            # what became of the last one: [line, colour, when]
var moved := {}                   # the stone that lights up after it: {rune, f, t}
var _stones: Array = []           # the runes of the detail as drawn last: [{f, rune, c}]
var _hits: Array = []             # keywords of the picture drawn last (Words)
var _reading := false             # it is open: what is new in it is known once it closes
var _icons: Array = []            # [texture, rect]

class Layer:
	extends Control
	var fn: Callable
	func _draw() -> void:
		if fn.is_valid():
			fn.call(self)

var land: MapLand                 # what she knows of this stage (main)
var ground := MapLand.ground(0.0)
var signs := Control.new()

func setup(s: Sim, a: Sfx) -> void:
	sim = s
	audio = a
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	visible = false
	icons.set_anchors_preset(Control.PRESET_FULL_RECT)
	icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icons.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icons.fn = _draw_icons
	add_child(icons)
	ground.position = MAP_AREA.position
	ground.size = MAP_AREA.size
	ground.visible = false
	add_child(ground)
	signs.set_anchors_preset(Control.PRESET_FULL_RECT)
	signs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	signs.texture_filter = texture_filter
	signs.draw.connect(_signs)
	add_child(signs)

func _process(dt: float) -> void:
	time += dt
	var reading := visible and tab == CHRONICLE
	if _reading and not reading:
		sim.story.seen()
	_reading = reading
	var mapped := visible and tab == MAP and land != null
	ground.visible = mapped
	signs.visible = mapped
	if mapped:
		land.lay(ground, map_look(), time)
		signs.queue_redraw()
	if not visible or tab != SPELLS:
		drag = {}
	if not visible or tab != OPTIONS:
		asked = ""
	if visible:
		queue_redraw()
		icons.queue_redraw()

## Is the open page drawn here (not by the windows of Held and Talente)?
func own_tab() -> bool:
	return tab != HERO and tab != TALENTS

func tabs() -> Array:
	return TABS

# ---------------------------------------------------------------- geometry

## The name of tab i in the bar with some room round it.
func tab_rect(i: int) -> Rect2:
	var w: Array = TABS.map(func(t): return Ui.text_w(Ui.cond_b(), String(t).to_upper(), 23))
	var x: float = W * 0.5 - (w.reduce(func(a, b): return a + b, 0.0) + TAB_GAP * (TABS.size() - 1)) * 0.5
	for k in i:
		x += w[k] + TAB_GAP
	return Rect2(x - 20.0, 12, w[i] + 40.0, BAR_H - 16.0)

## Back into the run: the key and its word, right in the bar.
func resume_rect() -> Rect2:
	return Rect2(W - 250.0, 20, 226, 54)

## The buttons of the last page: [[label, id]].
func actions() -> Array:
	var out: Array = [["Neuer Lauf", "restart"]]
	if to_title:
		out.append(["Zum Titel", "leave"])
	out.append(["Spiel beenden", "quit"])
	return out

func action_rect(i: int) -> Rect2:
	return Rect2(1010, 440 + i * 66.0, 380, 52)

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
	var guard := 1 if k >= _slots(true) else 0
	return Rect2(LIST.x, 186.0 + k * ROW_H + guard * 52.0, LIST.y - LIST.x, ROW_H - 12.0)

## Where rune j of place k lies in the list.
func stone_at(k: int, j: int) -> Vector2:
	return spell_row_rect(k).position + Vector2(122.0 + j * 38.0, 94.0)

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

## The damage meter in the right column of the spells tab.
func meter_rect() -> Rect2:
	return Rect2(RIGHT.x, 612, RIGHT.y - RIGHT.x, 406)

func option_rect(i: int) -> Rect2:
	return Rect2(100, 206.0 + i * 62.0, 760, 50)

func cheat_rect(i: int) -> Rect2:
	return Rect2(1010, 206.0 + i * 62.0, 760, 50)

func cheat_rows() -> Array:
	return [["Unverwundbar", sim.cheat_god], ["Jeder Treffer toetet", sim.cheat_oneshot]]

## The element circle in the spells tab.
func element_geo() -> Dictionary:
	return {"cx": RIGHT.x + 186.0, "cy": 356.0, "R": 122.0}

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

## Where the names of her reactions stand, right of the circle.
func reaction_area() -> Rect2:
	return Rect2(RIGHT.x + 392.0, 196, RIGHT.y - RIGHT.x - 392.0, 330)

## The rows there: [{rect, pair}], the closer the more there are (at most 15).
func reaction_rows(O: Dictionary) -> Array:
	var n: int = O["pairs"].size()
	var A := reaction_area()
	var h := minf(38.0, A.size.y / maxf(1.0, n))
	return range(n).map(func(i): return {"rect": Rect2(A.position.x, A.position.y + i * h, A.size.x, h - 1.0), "pair": O["pairs"][i]})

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

## The keys and clicks of the pause; true when it took them. The windows of Held and Talente get the rest.
func input(ev: InputEvent) -> bool:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var k: int = ev.physical_keycode
		if not searching:
			var nt := tabs().size()
			if k == KEY_Q or tab != TALENTS and (k == KEY_LEFT or k == KEY_A):
				_switch((tab + nt - 1) % nt)
				return true
			if k == KEY_E or tab != TALENTS and (k == KEY_RIGHT or k == KEY_D):
				_switch((tab + 1) % nt)
				return true
			# T and C open their tab, and close the pause on their own tab (talent_menu_toggle)
			if k == KEY_T or k == KEY_C:
				var want := TALENTS if k == KEY_T else HERO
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
		if resume_rect().has_point(p):
			act.emit("resume")
			return true
		if p.y < BAR_H:
			return true
		if not own_tab():
			return false
		match tab:
			SPELLS:
				_press_spells(p)
			OPTIONS:
				_press_options(p)
		return true
	if tab == CHRONICLE:
		chronicle.input(ev)                # the wheel
	return own_tab() and ev is InputEventMouseButton

func _press_spells(p: Vector2) -> void:
	var M := meter_rect()
	if DamageMeter.click(p, M.position.x, M.position.y, M.size.x):   # its pages (mv3_status_step)
		audio.play("ui_click", 0.8)
		return
	var stone := rune_at(p)
	if not stone.is_empty():           # a press on a rune takes it along (user 26.12.2026)
		drag = {"f": stone["f"], "rune": stone["rune"]}
		answer = []
		audio.play("ui_click", 0.8)
	for k in spell_rows().size():
		if spell_row_rect(k).has_point(p) and k != spell_sel:
			spell_sel = k
			audio.play("ui_click", 0.7)

func _press_options(p: Vector2) -> void:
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
	var A := actions()
	var was := asked
	asked = ""
	for i in A.size():
		if action_rect(i).has_point(p):
			audio.play("ui_click", 0.8)
			if A[i][1] != "restart" or was == "restart":      # leaving keeps the run, a new one ends it
				act.emit(A[i][1])
			else:
				asked = "restart"

func _switch(t: int) -> void:
	if t == tab:
		return
	audio.play("ui_click", 0.8)
	pick_tab.emit(t)

# ---------------------------------------------------------------- drawing

func _draw() -> void:
	_icons.clear()
	_stones.clear()
	_hits.clear()
	if own_tab():
		Ui.window(self, AREA)
	match tab:
		SPELLS:
			_spells()
		MAP:
			_run_page()
		CHRONICLE:
			chronicle.draw(self, AREA.grow(-16.0), sim.story)
		OPTIONS:
			_options()
	_bar()
	if not drag.is_empty():
		RuneSigns.stone(self, Ui.mouse(self), STONE * 1.35, drag["rune"], 1.0)

func _draw_icons(ci: Control) -> void:
	for it in _icons:
		ci.draw_texture_rect(it[0], it[1], false)

## The bar along the top: time and place left, the tabs in the middle with the open one in gold, a light on Talente while
## points are free and on Chronik while something in it is new, the way back right.
func _bar() -> void:
	Ui.fade_v(self, Rect2(0, 0, W, BAR_H), Color(0.02, 0.022, 0.032, 0.97), Color(0.02, 0.022, 0.032, 0.88))
	Ui.fade_h(self, Rect2(0, BAR_H, W, 1.0), Color(Ui.GOLD_LO, 0.9), 0.1)
	var w := Ui.text(self, Ui.sans_b(), 40, TAB_Y, clock(sim.clock()), 21, Ui.TEXT, 0, 0.6)
	var where := String(sim.level.get("name", "")) + (", Etage %d" % sim.stage if sim.mev.on else "")
	Ui.text(self, Ui.sans(), 40 + w + 16.0, TAB_Y, where, Ui.fit_size(Ui.sans(), where, 20, tab_rect(0).position.x - w - 130.0, 14), Ui.MUTED, 0, 0.6)
	var mouse := Ui.mouse(self)
	var T := tabs()
	for i in T.size():
		var r := tab_rect(i)
		var on := i == tab
		var over := not on and r.has_point(mouse)
		var c := r.get_center().x
		if on:
			Ui.fade_h(self, Rect2(r.position.x, BAR_H - 3.0, r.size.x, 3.0), Ui.GOLD_HI, 0.35)
			for k in 4:
				draw_circle(Vector2(c, BAR_H), 34.0 - k * 7.0, Color(Ui.GOLD, 0.035))
		Ui.text(self, Ui.cond_b(), c, TAB_Y, String(T[i]).to_upper(), 23, Ui.GOLD_HI if on else (Ui.TEXT if over else Ui.MUTED), 1, 0.6)
		if (i == CHRONICLE and not on and not sim.story.fresh.is_empty()) or (i == TALENTS and sim.talents.points_free(sim) > 0):
			var dot := Vector2(r.end.x - 13.0, TAB_Y - 17.0)
			draw_circle(dot, 9.0, Color(Ui.FIRE, 0.22 + 0.12 * sin(time * 5.0)))
			draw_circle(dot, 4.5, Ui.FIRE)
	Ui.key(self, tab_rect(0).position.x - 8.0, TAB_Y, "Q", 2)
	Ui.key(self, tab_rect(T.size() - 1).end.x + 8.0, TAB_Y, "E", 0)
	var b := resume_rect()
	var lit := b.has_point(mouse)
	var ww := Ui.text(self, Ui.sans(), W - 40, TAB_Y, "Weiterspielen", 21, Ui.GOLD_HI if lit else Ui.TEXT2, 2, 0.6)
	Ui.key(self, W - 40 - ww - 14.0, TAB_Y, "Esc", 2)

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

# ---------------------------------------------------------------- Zauber

## Zauber: her places with their runes, the chosen one in the middle, her elements and the damage meter right.
func _spells() -> void:
	var rows := spell_rows()
	spell_sel = clampi(spell_sel, 0, rows.size() - 1)
	for x in [454.0, 1134.0]:
		Ui.fade_v(self, Rect2(x, 150, 1, 430), Color(Ui.GOLD_LO, 0.0), Color(Ui.GOLD_LO, 0.6))
		Ui.fade_v(self, Rect2(x, 580, 1, 430), Color(Ui.GOLD_LO, 0.6), Color(Ui.GOLD_LO, 0.0))
	Ui.section(self, LIST.x, LIST.y, 162, "Angriff")
	Ui.section(self, LIST.x, LIST.y, spell_row_rect(_slots(true)).position.y - 24.0, "Schutz")
	var mouse := Ui.mouse(self)
	var over := {} if drag.is_empty() else drop_at(mouse)
	for k in rows.size():
		_spell_row(k, rows[k]["f"], mouse, over)
	_rune_help(over)
	if not over.is_empty() and over["to"] != null and over["why"] == "":
		_move_detail(over)
	else:
		_detail(rows[spell_sel])
	_elements()
	var M := meter_rect()
	Ui.section(self, RIGHT.x, RIGHT.y, M.position.y - 24.0, "Schadensmesser")
	DamageMeter.menu_draw(self, sim, M, DamageMeter.mode, mouse, _icons)
	if drag.is_empty():
		_tips(mouse)

## A place of the list: symbol, name and rank, below them its runes and empty sockets. While she drags a rune the
## abilities that take it light up and the others fade.
func _spell_row(k: int, f: Form, mouse: Vector2, over: Dictionary) -> void:
	var r := spell_row_rect(k)
	var on := k == spell_sel
	var col := Ui.element_col(f.el) if f != null and f.el >= 0 else Ui.GOLD
	Ui.field(self, r, 1.0 if on else (0.25 if r.has_point(mouse) and drag.is_empty() else 0.0), Ui.GOLD if f == null else col)
	var pic := Rect2(r.position + Vector2(12, 12), Vector2(80, r.size.y - 24.0))
	if f == null:
		draw_rect(pic, Color(1, 1, 1, 0.12), false, 1.0)
		Ui.text(self, Ui.sans(), r.position.x + 106, r.get_center().y, "frei", 20, Ui.MUTED, 0, 0.4)
		return
	var tex := Ui.ability_icon(f.id)
	draw_rect(pic, Color(0, 0, 0, 0.75))
	draw_texture_rect(tex, Rect2(pic.get_center() - Vector2(39, 39), Vector2(78, 78)), false)
	draw_rect(pic, Color(Ui.GOLD_LO, 0.9), false, 1.0)
	var x := r.position.x + 106.0
	var w := r.end.x - x - 14.0
	Ui.text(self, Ui.sans_b(), x, r.position.y + 26, f.title(), Ui.fit_size(Ui.sans_b(), f.title(), 21, w, 14), Color.WHITE if on else Ui.TEXT, 0, 0.6)
	_ranks(Vector2(x, r.position.y + 49.0), w, f.rank, col, 5.0)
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

## The nine ranks as a row of small bars.
func _ranks(p: Vector2, w: float, rank: int, col: Color, h: float) -> void:
	var step := w / AbilityData.MAX_RANK
	for i in AbilityData.MAX_RANK:
		var b := Rect2(p.x + i * step, p.y, step - 4.0, h)
		draw_rect(b.grow(1.0), Color(0, 0, 0, 0.7))
		draw_rect(b, col if i < rank else Color(1, 1, 1, 0.13))

## Below the list: what stands against moving this rune, or what became of the last one.
func _rune_help(over: Dictionary) -> void:
	var y := spell_row_rect(spell_rows().size() - 1).end.y + 34.0
	var w := LIST.y - LIST.x
	if not over.is_empty() and over["why"] != "":
		Words.para(self, Ui.sans(), over["why"], LIST.x, y, 18, w, Ui.ACCENT)
	elif not answer.is_empty() and time - float(answer[2]) < 6.0:
		Words.para(self, Ui.sans(), answer[0], LIST.x, y, 18, w, answer[1])

## While a rune hovers over an ability that takes it: that one and the one it leaves, before and after.
func _move_detail(over: Dictionary) -> void:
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
	var y := 166.0
	for q in [[to, a], [from, b]]:
		var f: Form = q[0]
		Ui.text(self, Ui.serif_b(), DETAIL.x + 40.0, y, f.title(), 27, Ui.GOLD_HI, 0, 0.6)
		y = RuneWindow.compare(self, sim, Rect2(DETAIL.x + 40.0, y + 28.0, DETAIL.y - DETAIL.x - 80.0, 0.0), f, f.runes, q[1], time) + 42.0

## The chosen ability: its painting with name and rank, its sentence, its values now and with the next rank, its runes and
## what it did in this run.
func _detail(row: Dictionary) -> void:
	var f: Form = row["f"]
	var x0 := DETAIL.x
	var x1 := DETAIL.y
	var w := x1 - x0
	if f == null:
		Ui.text(self, Ui.serif_b(), (x0 + x1) * 0.5, 540, "Noch frei", 32, Ui.MUTED, 1, 0.7)
		Ui.text(self, Ui.sans(), (x0 + x1) * 0.5, 582, "Neue Zauber gibt es beim Stufenaufstieg.", 20, Ui.MUTED, 1, 0.5)
		return
	var col := Ui.element_col(f.el) if f.el >= 0 else Ui.GOLD
	var box := Rect2(x0, 150, w, 226)
	draw_rect(box, Color("0A0B10"))
	var pic := Ui.painting(f.id)
	if pic != null:
		var s := float(pic.get_width())
		var tall := s * box.size.y / box.size.x
		draw_texture_rect_region(pic, box, Rect2(0, (s - tall) * 0.36, s, tall))
	else:
		for i in 7:
			draw_circle(box.get_center() - Vector2(0, 20), 105.0 - i * 13.0, Color(col, 0.04))
		draw_texture_rect(Ui.ability_icon(f.id), Rect2(box.get_center() - Vector2(66, 90), Vector2(132, 132)), false)
	Ui.fade_v(self, Rect2(box.position + Vector2(0, 96), Vector2(w, 130.5)), Color("0A0B10", 0.0), Color("0A0B10", 0.96))
	draw_rect(box, Color(col, 0.45), false, 1.0)
	Ui.text(self, Ui.serif_b(), x0 + 22, 322, f.title(), Ui.fit_size(Ui.serif_b(), f.title(), 36, w - 230.0, 20), Color.WHITE, 0, 0.95)
	var kind := "%s  ·  %s" % [AbilityData.element_name(f.el), "Angriff" if row["group"] == 0 else "Schutz"]
	Ui.text(self, Ui.cond_b(), x0 + 23, 354, kind.to_upper(), 18, col.lerp(Color.WHITE, 0.25), 0, 0.8)
	Ui.text(self, Ui.sans_b(), x1 - 20, 328, "Rang %d" % f.rank, 21, Ui.TEXT, 2, 0.8)
	_ranks(Vector2(x1 - 20 - 180, 350), 184.0, f.rank, col, 6.0)
	var y := Words.draw(self, Ui.sans(), AbilityData.text(f.id), x0, 408, 21, w, Ui.TEXT, 0, _hits, Ui.mouse(self)) + 10.0
	y = _value_table(f, x0, x1, y)
	y = _runes(f, x0, x1, y + 18.0)
	# what it did in this run
	var s := sim.stats.of_ability(sim, f)
	Ui.section(self, x0, x1, 962, "In diesem Lauf")
	var vals := [["Schaden", s["damage"]], ["Heilung", s["healing"]], ["Ausloesungen", s["casts"]], ["Treffer", s["hits"]]]
	for i in 4:
		var cx := x0 + i * w / 4.0
		Ui.text(self, Ui.sans(), cx, 990, vals[i][0], 16, Ui.MUTED, 0, 0.4)
		Ui.text(self, Ui.sans_b(), cx, 1013, number(float(vals[i][1])), 19, Ui.TEXT, 0, 0.4)

## The values of ability f, now and with the next rank side by side; returns the y below.
func _value_table(f: Form, x0: float, x1: float, y: float) -> float:
	var more := f.rank < AbilityData.MAX_RANK
	var c1 := x1 - 170.0 if more else x1
	Ui.section(self, x0, c1 - 90.0, y, "Werte")
	if more:
		Ui.text(self, Ui.cond_b(), c1, y, "JETZT", 17, Ui.MUTED, 2, 0.5)
		Ui.text(self, Ui.cond_b(), x1, y, "RANG %d" % (f.rank + 1), 17, Ui.GOLD_HI, 2, 0.5)
	y += 32.0
	var rows: Array = f.all_rows(sim.hero.power, f.rank, mini(f.rank + 1, AbilityData.MAX_RANK))
	for i in rows.size():
		var v: Array = rows[i]
		if i > 0:
			draw_rect(Rect2(x0, y - 14.0, x1 - x0, 1.0), Ui.LINE)
		Ui.text(self, Ui.sans(), x0, y, v[0], 19, Ui.MUTED, 0, 0.4)
		Ui.text(self, Ui.sans_b(), c1, y, v[1], 19, Ui.TEXT, 2, 0.4)
		if more:
			var same: bool = v[1] == v[2]
			Ui.text(self, Ui.sans() if same else Ui.sans_b(), x1, y, v[2], 19, Color(Ui.MUTED, 0.6) if same else ChoiceWindow.change_col(v), 2, 0.4)
		y += 28.0
	var gift := AbilityData.rank_text(f.id, f.rank + 1) if more else ""
	if gift != "":
		Ui.text(self, Ui.sans(), x0, y + 4.0, "Rang %d:" % (f.rank + 1), 18, Ui.MUTED, 0, 0.4)
		Ui.text(self, Ui.sans_b(), x1, y + 4.0, gift, Ui.fit_size(Ui.sans_b(), gift, 18, x1 - x0 - 90.0, 13), Ui.UP, 2, 0.5)
		y += 30.0
	return y

## The runes of ability f: each stone with what it does, then the empty sockets; returns the y below.
func _runes(f: Form, x0: float, x1: float, y: float) -> float:
	Ui.section(self, x0, x1, y, "Runen")
	y += 34.0
	var mouse := Ui.mouse(self)
	for r in f.runes:
		var c := Vector2(x0 + 17.0, y)
		_stones.append({"f": f, "rune": r, "c": c})
		RuneSigns.stone(self, c, 16.0, r, 1.0 if drag.is_empty() and c.distance_to(mouse) <= STONE + 4.0 else 0.0)
		Ui.text(self, Ui.sans_b(), x0 + 46.0, y, Runes.NAMES[r], 19, RuneSigns.col(r), 0, 0.4)
		var t := Runes.text_in(f, r)
		var fs := Ui.fit_size(Ui.sans(), Words.plain(t), 18, x1 - x0 - 176.0, 13)
		Words.draw(self, Ui.sans(), t, x0 + 176.0, y, fs, 2000.0, Ui.TEXT2, 0, _hits, mouse)
		y += 38.0
	var free := Runes.empty_in(f)
	for j in free:
		RuneSigns.socket(self, Vector2(x0 + 17.0 + j * 38.0, y), 16.0)
	if free > 0:
		Ui.text(self, Ui.sans(), x0 + 17.0 + free * 38.0, y, "frei", 18, Ui.MUTED, 0, 0.4)
		y += 38.0
	return y

## Her elements in their circle: lit those of her active abilities, a line between every two that react; an element on her
## blows has a gold ring. The names of the reactions stand beside it, everything else comes with the pointer.
func _elements() -> void:
	var E := element_geo()
	var O := owned()
	var mouse := Ui.mouse(self)
	Ui.section(self, RIGHT.x, RIGHT.y, 162, "Elemente und Reaktionen")
	var hot := line_at(E, O, mouse)
	var rows := reaction_rows(O)
	for r in rows:
		if (r["rect"] as Rect2).has_point(mouse):
			hot = r["pair"]
	for q in O["pairs"]:
		ElementCircle.line(self, E, q, hot == q)
	for i in ElementBank.COUNT:
		ElementCircle.node(self, E, i, O["spell"][i], O["weapon"][i], Ui.CARD)
	var A := reaction_area()
	if rows.is_empty():
		Words.para(self, Ui.sans(), "Noch keine Reaktion. Dafuer braucht es Zauber mit zwei Elementen.", A.position.x, A.position.y + 20.0, 19, A.size.x, Ui.MUTED)
	for r in rows:
		var b: Rect2 = r["rect"]
		var fs := 20 if b.size.y > 30.0 else 17
		if hot == r["pair"]:
			draw_rect(b.grow_individual(8, 0, 0, 0), Color(Ui.GOLD, 0.12))
		for i in 2:
			Ui.element_gem(self, b.position.x + 10.0 + i * 22.0, b.get_center().y, 8.0, r["pair"][i])
		Ui.text(self, Ui.sans_b(), b.position.x + 52.0, b.get_center().y, String(Reactions.pair(r["pair"][0], r["pair"][1]).get("name", "")), fs, Ui.GOLD_HI if hot == r["pair"] else Ui.TEXT, 0, 0.5)
	Ui.text(self, Ui.sans(), RIGHT.x, 552, RULE, Ui.fit_size(Ui.sans(), RULE, 18, RIGHT.y - RIGHT.x, 14), Ui.MUTED, 0, 0.5)

## The small window at the pointer: a keyword, a rune of the list, an element or a reaction.
func _tips(m: Vector2) -> void:
	var key := Words.hit(_hits, m)
	if key != "":
		Words.tip(self, key, m)
		return
	var stone := rune_at(m)
	if not stone.is_empty() and m.x < LIST.y:
		Words.note(self, m, Runes.NAMES[stone["rune"]], Runes.text_in(stone["f"], stone["rune"]) + " Ziehen: in einen anderen Zauber.")
		return
	var E := element_geo()
	var O := owned()
	for i in ElementBank.COUNT:
		if m.distance_to(element_pos(E, i)) <= 26.0:
			var who: Array = sim.abilities.active.filter(func(f: Form): return f.el == i).map(func(f: Form): return f.title())
			var s: String = ROLE[i]
			if not who.is_empty():
				s += " Bei dir: %s." % ", ".join(who)
			if O["weapon"][i]:
				s += " Auch deine Hiebe tragen es."
			Words.note(self, m, AbilityData.element_name(i), s, [i])
			return
	var q := line_at(E, O, m)
	for r in reaction_rows(O):
		if (r["rect"] as Rect2).has_point(m):
			q = r["pair"]
	if not q.is_empty():
		ChoiceWindow.reaction_tip(self, sim, q, m)

# ---------------------------------------------------------------- Karte

## Karte: left the tasks of this stage, the numbers of the run and what she has found; right the whole stage as she knows
## it (MapLand, the same outline as on Tab).
func _run_page() -> void:
	var x0 := 72.0
	var x1 := 472.0
	Ui.section(self, x0, x1, 162, "Aufgaben")
	var y := 200.0
	var P := sim.places
	if not P.on or P.goals.is_empty():
		Ui.text(self, Ui.sans(), x0, y, "In diesem Lauf gibt es keine.", 19, Ui.MUTED, 0, 0.5)
		y += 36.0
	for goal in P.goals if P.on else []:
		var done: bool = goal["done"]
		var c := Vector2(x0 + 11.0, y)
		Ui.diamond(self, c.x, c.y, 8.0, GOOD if done else Color(0, 0, 0, 0.6), GOOD if done else Color(Ui.TEXT2, 0.7))
		var side := Ui.text(self, Ui.sans_b(), x1, y, "geschafft" if done else "%d / %d" % [int(goal["progress"]), int(goal["target"])], 18, GOOD if done else Ui.TEXT, 2, 0.5)
		var t := String(goal["text"])
		Ui.text(self, Ui.sans(), x0 + 32.0, y, t, Ui.fit_size(Ui.sans(), t, 19, x1 - x0 - 44.0 - side, 13), Ui.MUTED if done else Ui.TEXT, 0, 0.5)
		y += 36.0
	if P.on and not P.goals.is_empty():
		Ui.text(self, Ui.sans(), x0, y, "Je Aufgabe +%d Erfahrung" % int(Places.GOAL_XP), 17, Ui.MUTED, 0, 0.5)
		y += 40.0
	y += 20.0
	Ui.section(self, x0, x1, y, "Dieser Lauf")
	y += 38.0
	for r in [["Zeit", clock(sim.clock())], ["Stufe", str(sim.progress.level)], ["Gegner besiegt", number(sim.kills)], ["Eliten besiegt", str(sim.elite_kills)],
			["Schaden", number(sim.damage_dealt)], ["Getroffen worden", str(sim.hits_taken)], ["Perfekt ausgewichen", str(sim.perfect_dodges)], ["Hiebe", number(sim.weapon_hits)]]:
		Ui.row(self, x0, x1, y, r[0], r[1])
		y += 34.0
	var found := MapOverlay.tally(sim)
	if not found.is_empty():
		y += 20.0
		Ui.section(self, x0, x1, y, "Gefunden")
		y += 40.0
	for i in found.size():                    # two beside each other: her sign, how many of them are done
		var c := Vector2(x0 + 14.0 + (i % 2) * 206.0, y + floorf(i / 2.0) * 42.0)
		var all: bool = found[i][1] == found[i][2]
		MapLand.draw_sign(self, found[i][0] + ("_done" if all else ""), c, 36.0)
		var side := Ui.text(self, Ui.sans_b(), c.x + 166.0, c.y, "%d / %d" % [found[i][1], found[i][2]], 17, GOOD if all else Ui.TEXT, 2, 0.5)
		var t: String = MapLand.NAMES[found[i][0]]
		Ui.text(self, Ui.sans(), c.x + 26.0, c.y, t, Ui.fit_size(Ui.sans(), t, 18, 134.0 - side, 13), Ui.MUTED if all else Ui.TEXT, 0, 0.5)
	Ui.field(self, MAP_AREA)

## The whole stage in the area of the map.
func map_look() -> MapLand.Look:
	var k := minf(MAP_AREA.size.x / U.size, MAP_AREA.size.y / (U.size * MapLand.SQUASH)) * 0.98
	return MapLand.Look.new(MAP_AREA.get_center(), Vector2(U.size, U.size) * 0.5, k)

func _signs() -> void:
	land.draw_signs(signs, map_look(), 46.0, MAP_AREA, MAP_AREA.grow(-10.0), time)

# ---------------------------------------------------------------- Einstellungen

## Einstellungen: the one list of Settings left; right the helpers for trying things out, the new run and the way out.
func _options() -> void:
	var r0 := option_rect(0)
	var c0 := cheat_rect(0)
	Ui.section(self, r0.position.x, r0.end.x, 170, "Bild, Ton und Anzeige")
	Ui.section(self, c0.position.x, c0.end.x, 170, "Testhilfen", "nur fuer diesen Lauf")
	var mouse := Ui.mouse(self)
	var rows := Settings.rows()
	for i in rows.size():
		option_row(self, option_rect(i), rows[i][0], rows[i][1], option_rect(i).has_point(mouse), rows[i][2])
	var cr := cheat_rows()
	for i in cr.size():
		option_row(self, cheat_rect(i), cr[i][0], "Ein" if cr[i][1] else "Aus", cheat_rect(i).has_point(mouse), "", cr[i][1])
	Ui.section(self, c0.position.x, c0.end.x, action_rect(0).position.y - 34.0, "Lauf")
	var A := actions()
	for i in A.size():
		var r := action_rect(i)
		var sure: bool = asked == A[i][1]
		Ui.button(self, r, "Wirklich?" if sure else A[i][0], 1, r.has_point(mouse), sure)
		if sure:
			Ui.text(self, Ui.sans(), r.end.x + 24.0, r.get_center().y, "Dieser Lauf ist dann vorbei.", 18, Ui.TEXT2, 0, 0.5)
	Ui.text(self, Ui.sans(), c0.position.x, action_rect(A.size()).position.y + 14.0, "Verlaesst du das Spiel, geht dieser Lauf beim naechsten Mal weiter.", 18, Ui.MUTED, 0, 0.5)
	key_list(self, c0.position.x, c0.end.x, action_rect(3).position.y + 106.0, 2)

## The keys of a run (user 26.12.2026: no longer in the picture of the fight, only here and in the settings of the title).
const RUN_KEYS := [[["W", "A", "S", "D"], "Laufen"], [["Strg"], "Rolle"], [["Leertaste"], "Sprung"], [["Tab"], "Karte"],
	[["C"], "Held"], [["T"], "Talente"], [["F"], "Eigene Effekte an und aus"], [["Esc"], "Pause"]]
const KEY_ROW := 50.0

static func key_list(ci: CanvasItem, x0: float, x1: float, y: float, cols: int) -> void:
	Ui.section(ci, x0, x1, y, "Tasten", "Laufen geht auch mit der Maus")
	var rows := ceili(float(RUN_KEYS.size()) / cols)
	for i in RUN_KEYS.size():
		@warning_ignore("integer_division")
		var col := i / rows
		Ui.keys(ci, x0 + col * (x1 - x0) / cols, y + 50.0 + (i % rows) * KEY_ROW, [RUN_KEYS[i]])

## A row of the settings: its name, its value, volumes as a bar; a click turns it on (also the title).
static func option_row(ci: CanvasItem, r: Rect2, label: String, value: String, over: bool, key: String = "", lit: bool = false) -> void:
	Ui.field(ci, r, 0.55 if over else 0.0)
	Ui.text(ci, Ui.sans(), r.position.x + 20, r.get_center().y, label, 20, Color.WHITE if over else Ui.TEXT, 0, 0.5)
	if key in ["master", "music", "effects"]:
		var bar := Rect2(r.end.x - 250.0, r.get_center().y - 4.0, 160.0, 8.0)
		ci.draw_rect(bar.grow(1.0), Color(0, 0, 0, 0.7))
		ci.draw_rect(bar, Color(1, 1, 1, 0.1))
		Ui.fade_x(ci, Rect2(bar.position, Vector2(bar.size.x * float(Settings.v[key]), bar.size.y)), Ui.GOLD_LO, Ui.GOLD_HI)
	Ui.text(ci, Ui.sans_b(), r.end.x - 20, r.get_center().y, value, 19, Ui.UP if lit else (Ui.GOLD_HI if over else Ui.TEXT2), 2, 0.5)
