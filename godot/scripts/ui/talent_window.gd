class_name TalentWindow
extends Control
## The talent window [T] (K80, docs/Design/Progression & Builds.md "Talentnetz"): in the middle the one net of all
## classes as a star map (wheel: zoom at the pointer, drag or WASD: move, a search field above it), left her class tree
## with the auto-hit stages in their order and her talent points, right what the learned nodes give in sum. A click on
## a node learns it, a far one with the whole way to it at once (way and cost show under the pointer); right click
## gives a node back. In plan mode (or with Shift) a click plans the way instead, "Plan lernen" buys it as far as the
## points reach. Keystones show their drawback in red, nodes with values of the agent are marked as unchecked. The run
## rests meanwhile. Every change goes through Talents (whole or nothing).

const W := 1920.0
const MAP := Rect2(426, 124, 1068, 896)
const LEFT := Rect2(48, 124, 360, 946)
const RIGHT := Rect2(1512, 124, 360, 946)
const BAR_Y := 1030.0
const ZOOM_MIN := 0.28
const ZOOM_MAX := 1.4
const ZOOM_START := 0.62
const STAGE_Y := 104.0
const STAGE_H := 140.0            # a row of the class tree: name, when it comes, the seven stones, its stage
const AREA_COL := {"fight": Color("E8836A"), "magic": Color("86A9F7"), "survive": Color("7FCF8E"), "move": Color("E9C76E"), "": Color("CDB98F")}
const AREA_NAME := {"fight": "KAMPF", "magic": "MAGIE", "survive": "UEBERLEBEN", "move": "BEWEGUNG"}
const AREA_AT := {"fight": 180.0, "magic": 0.0, "survive": 90.0, "move": 270.0}
const KIND_NAME := {"small": "KLEINER KNOTEN", "notable": "BESONDERER KNOTEN", "keystone": "SCHLUESSELKNOTEN", "start": "STARTPUNKT"}
const PLAN_COL := Color("6FC3FF")
const PATH_COL := Color("CFEFFF")
const DOWN_COL := Color("F07272")
const NEW_COL := Color("F2A65A")
const POINT_COL := Color("9CC8FF")    # the talent points: the blue of the account
const NOTE_BAD := Color("FF8A7A")
const TIP_W := 390.0
const PREVIEW_W := 620.0

var sim: Sim
var audio: Sfx
var preview := TalentPreview.new()   # the living picture of an element version beside its text
var cam := Vector2.ZERO           # the net point in the middle of the map
var zoom := ZOOM_START
var hover := ""                   # node under the pointer
var hover_stage := -1             # stage of the class tree under the pointer
var hover_row := -1               # row of the class tree under the pointer
var hover_gem: Array = []         # [row, element] of a stone of the element versions under the pointer
var force_gem: Array = []         # pictures (talent_gem=row:el): this stone counts as under the pointer
var hover_way: Array = []         # the nodes still to buy on the way to the hovered one
var planning := false             # a click plans instead of learning
var search := ""
var searching := false            # the search field takes the keys
var framed := false               # a tab of the pause: its bar names it, the heading gives way
var found: Array = []             # node ids the search finds
var found_i := -1
var drag := {}                    # {x0, y0, cam0, moved, node}
var note := ""                    # the last refusal, shown for a while
var note_t := 0.0
var sure_t := 0.0                 # "Alles zurueck" asks once more for this long
var closing := false              # screens read it once: the window was closed
var hint := "T oder Esc: schliessen  -  Klick: lernen  -  Rechtsklick: zuruecknehmen  -  Shift+Klick: planen  -  der Lauf ruht"
var force_hover := ""             # pictures (talent_hover=): this node counts as under the pointer
var buttons: Array = []           # [{rect, id}] of the picture drawn last
var time := 0.0
var map := Layer.new()            # the star map, clipped to its rectangle
var top := Layer.new()            # tooltips above everything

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
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	visible = false
	add_child(preview)
	visibility_changed.connect(func() -> void:
		if not is_visible_in_tree():
			preview.hide_picture())
	map.position = MAP.position
	map.size = MAP.size
	map.clip_contents = true
	map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	map.fn = _draw_map
	add_child(map)
	top.set_anchors_preset(Control.PRESET_FULL_RECT)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.fn = _draw_top
	add_child(top)

func open_window() -> void:
	visible = true
	drag = {}
	hover = ""
	searching = false
	var st := Talents.node(sim.talents.start_id())
	cam = Vector2(float(st.get("x", 0.0)), float(st.get("y", 0.0))) * 0.55
	zoom = ZOOM_START
	audio.play("ui_click", 0.8)

func close_window(sound: bool = true) -> void:
	visible = false
	drag = {}
	searching = false
	if sound:
		audio.play("ui_back", 0.8)

func _process(dt: float) -> void:
	if not visible:
		return
	time += dt
	if sim.talents.note != "":
		note = sim.talents.note
		sim.talents.note = ""
		note_t = 3.0
	note_t = maxf(0.0, note_t - dt)
	sure_t = maxf(0.0, sure_t - dt)
	var p := Ui.mouse(self)
	hover = force_hover if force_hover != "" else (_node_at(p) if drag.is_empty() or not drag["moved"] else "")
	hover_gem = force_gem if not force_gem.is_empty() else _gem_at(p)
	hover_stage = -1 if not hover_gem.is_empty() else _stage_at(p)
	hover_row = _row_at(p)
	if hover_gem.size() == 2 and hover == "":
		preview.present(sim.talents.klass, String(sim.talents.rows()[hover_gem[0]]["id"]), int(hover_gem[1]))
	else:
		preview.hide_picture()
	hover_way = sim.talents.path_to(hover, sim.talents.plan if planning else []) if hover != "" else []
	queue_redraw()
	map.queue_redraw()
	top.queue_redraw()

# ---------------------------------------------------------------- the view

## Screen point of a net point.
func to_screen(v: Vector2) -> Vector2:
	return MAP.position + MAP.size * 0.5 + (v - cam) * zoom

func to_net(p: Vector2) -> Vector2:
	return cam + (p - MAP.position - MAP.size * 0.5) / zoom

## Radius of a node on the screen: the dots keep a readable size when the map is far away.
func node_r(n: Dictionary) -> float:
	var zs := clampf(zoom * 1.25, 0.5, 1.45)
	match String(n["kind"]):
		"start":
			return 30.0 * zs
		"keystone":
			return maxf(27.0 * zs, 30.0 if zoom >= 0.45 else 20.0)      # large enough for its symbol from the first view on
		"notable":
			return maxf(20.0 * zs, 24.0 if zoom >= 0.45 else 15.0)
	return 9.0 * zs

static func npos(n: Dictionary) -> Vector2:
	return Vector2(float(n["x"]), float(n["y"]))

func _node_at(p: Vector2) -> String:
	if not MAP.has_point(p):
		return ""
	var best := ""
	var bd := INF
	for n in Talents.data()["nodes"]:
		var d := to_screen(npos(n)).distance_to(p)
		if d <= node_r(n) + 5.0 and d < bd:
			bd = d
			best = n["id"]
	return best

## Row i of the class tree.
func row_rect(i: int) -> Rect2:
	return Rect2(LEFT.position.x + 16.0, LEFT.position.y + STAGE_Y + i * STAGE_H, LEFT.size.x - 32.0, STAGE_H - 10.0)

## The button of stage i (+50 % damage), at the foot of its row.
func stage_rect(i: int) -> Rect2:
	var id: String = sim.talents.stages()[i]["id"]
	var r := row_rect(sim.talents.groups().find(id))
	return Rect2(r.position.x + 8.0, r.end.y - 36.0, r.size.x - 16.0, 28.0)

## The seven stones of the element versions, in every row.
const GEM_R := 11.0
const GEM_GAP := 34.0
func gem_at(row: int, el: int) -> Vector2:
	var r := row_rect(row)
	return Vector2(r.end.x - 24.0 - (ElementBank.COUNT - 1 - el) * GEM_GAP, r.position.y + 76.0)

func _gem_at(p: Vector2) -> Array:
	if not LEFT.has_point(p):
		return []
	for row in sim.talents.rows().size():
		for el in ElementBank.COUNT:
			if gem_at(row, el).distance_to(p) <= GEM_R + 2.0:
				return [row, el]
	return []

## A click on a stone: buy the version, switch to it, or switch it off when it plays (talent_big_buy, _set_active).
func _gem_click(row: int, el: int) -> void:
	var T := sim.talents
	var B := sim.bank
	var g := String(T.rows()[row]["id"])
	if B.is_owned(g, el):
		B.set_active(g, -1 if B.active_of(g) == el else el)
		audio.play("ui_click", 0.8)
	else:
		var why := B.buy_reason(g, el)
		if why != "":
			note = why
			note_t = 3.0
			audio.play("ui_back", 0.6)
			return
		B.buy(sim, g, el)
		audio.play("spell_upgrade", 0.8)
	sim.refresh_stats()

func _stage_at(p: Vector2) -> int:
	for i in sim.talents.stages().size():
		if stage_rect(i).has_point(p):
			return i
	return -1

func _row_at(p: Vector2) -> int:
	for i in sim.talents.rows().size():
		if row_rect(i).has_point(p):
			return i
	return -1

func _search_rect() -> Rect2:
	return Rect2(MAP.position.x + 14.0, MAP.position.y + 14.0, 300.0, 38.0)

## Zooms by factor f with the net point under the screen point p staying in place.
func zoom_at(p: Vector2, f: float) -> void:
	var before := to_net(p)
	zoom = clampf(zoom * f, ZOOM_MIN, ZOOM_MAX)
	cam += before - to_net(p)

func _find() -> void:
	found = []
	found_i = -1
	var q := search.strip_edges().to_lower()
	if q.length() < 2:
		return
	for n in Talents.data()["nodes"]:
		var hay := (String(n["name"]) + " " + " ".join(n.get("text", [])) + " " + String(n.get("downside", ""))).to_lower()
		if hay.contains(q):
			found.append(n["id"])

# ---------------------------------------------------------------- input

func input(ev: InputEvent) -> void:
	var p := Ui.mouse(self)
	if ev is InputEventKey and ev.pressed:
		_key(ev)
	elif ev is InputEventMouseMotion:
		if not drag.is_empty():
			if p.distance_to(Vector2(drag["x0"], drag["y0"])) > 6.0:
				drag["moved"] = true
			if drag["moved"]:
				cam = drag["cam0"] - (p - Vector2(drag["x0"], drag["y0"])) / zoom
	elif ev is InputEventMouseButton and ev.pressed:
		var shift: bool = ev.shift_pressed
		match ev.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if MAP.has_point(p):
					zoom_at(p, 1.15)
			MOUSE_BUTTON_WHEEL_DOWN:
				if MAP.has_point(p):
					zoom_at(p, 1.0 / 1.15)
			MOUSE_BUTTON_LEFT, MOUSE_BUTTON_MIDDLE:
				searching = ev.button_index == MOUSE_BUTTON_LEFT and _search_rect().has_point(p)
				if searching:
					return
				for b in buttons:
					if (b["rect"] as Rect2).has_point(p):
						_press(b["id"])
						return
				var gm := _gem_at(p)
				var st := _stage_at(p)
				if not gm.is_empty() and ev.button_index == MOUSE_BUTTON_LEFT:
					_gem_click(gm[0], gm[1])
				elif st >= 0 and ev.button_index == MOUSE_BUTTON_LEFT:
					_done(sim.talents.learn_stage(sim, st), "spell_upgrade")
				elif MAP.has_point(p):
					drag = {"x0": p.x, "y0": p.y, "cam0": cam, "moved": false, "node": _node_at(p), "shift": shift}
			MOUSE_BUTTON_RIGHT:
				var st := _stage_at(p)
				var id := _node_at(p)
				if not _gem_at(p).is_empty():
					pass
				elif st >= 0:
					_done(sim.talents.unlearn_stage(sim, st), "ui_back")
				elif id != "" and sim.talents.plan.has(id):
					sim.talents.toggle_plan(id)
					audio.play("ui_back", 0.7)
				elif id != "":
					_done(sim.talents.unlearn(sim, id), "ui_back")
	elif ev is InputEventMouseButton and not ev.pressed and (ev.button_index == MOUSE_BUTTON_LEFT or ev.button_index == MOUSE_BUTTON_MIDDLE) and not drag.is_empty():
		var d := drag
		drag = {}
		if not d["moved"] and d["node"] != "" and ev.button_index == MOUSE_BUTTON_LEFT:
			_click(d["node"], d["shift"])

func _key(ev: InputEventKey) -> void:
	var key := ev.physical_keycode
	if searching:
		if key == KEY_ESCAPE:
			searching = false
		elif key == KEY_BACKSPACE:
			search = search.left(search.length() - 1)
			_find()
		elif key == KEY_ENTER or key == KEY_KP_ENTER:
			_jump()
		elif ev.unicode >= 32 and not ev.echo and search.length() < 24:
			search += String.chr(ev.unicode)
			_find()
		return
	if ev.echo and not key in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
		return
	var step := 90.0 / zoom
	match key:
		KEY_ESCAPE, KEY_T:
			if not drag.is_empty():
				drag = {}
			else:
				closing = true
		KEY_W, KEY_UP:
			cam.y -= step
		KEY_S, KEY_DOWN:
			cam.y += step
		KEY_A, KEY_LEFT:
			cam.x -= step
		KEY_D, KEY_RIGHT:
			cam.x += step
		KEY_EQUAL, KEY_KP_ADD:
			zoom_at(MAP.get_center(), 1.2)
		KEY_MINUS, KEY_KP_SUBTRACT:
			zoom_at(MAP.get_center(), 1.0 / 1.2)
		KEY_F:
			searching = true
		KEY_P:
			_press("plan")
		KEY_ENTER, KEY_KP_ENTER:
			_jump()

## Centres the map on the next node the search finds.
func _jump() -> void:
	if found.is_empty():
		return
	found_i = (found_i + 1) % found.size()
	cam = npos(Talents.node(found[found_i]))
	zoom = maxf(zoom, 0.7)

func _click(id: String, shift: bool) -> void:
	var T := sim.talents
	if planning or shift:
		T.toggle_plan(id)
		audio.play("ui_click", 0.7)
		return
	if T.is_learned(id):
		note = "Schon gelernt - Rechtsklick nimmt den Knoten zurueck" if id != T.start_id() else "Ihr Startpunkt"
		note_t = 2.5
		return
	_done(T.learn_path(sim, id), "spell_select")

func _press(id: String) -> void:
	var T := sim.talents
	match id:
		"plan":
			planning = not planning
			audio.play("ui_click", 0.7)
		"plan_learn":
			_done(T.learn_plan(sim) > 0, "spell_upgrade")
		"plan_clear":
			T.plan = []
			T.changed = true
			audio.play("ui_back", 0.7)
		"home":
			var st := Talents.node(T.start_id())
			cam = npos(st)
			zoom = maxf(zoom, ZOOM_START)
			audio.play("ui_click", 0.6)
		"whole":
			cam = Vector2.ZERO
			zoom = ZOOM_MIN
			audio.play("ui_click", 0.6)
		"respec":
			if sure_t <= 0.0:
				sure_t = 2.5
				audio.play("ui_click", 0.6)
			else:
				sure_t = 0.0
				T.respec(sim)
				audio.play("ui_back", 0.9)
		"test10":
			sim.account.bonus += 10
			sim.talents.rebuild(sim)
			audio.play("spell_upgrade", 0.7)
		"close":
			closing = true

func _done(ok: bool, sound: String) -> void:
	audio.play(sound if ok else "ui_back", 0.8 if ok else 0.6)

# ---------------------------------------------------------------- drawing

func _draw() -> void:
	buttons.clear()
	var T := sim.talents
	draw_rect(Rect2(0, 0, W, 1080.0), Color(0.01, 0.008, 0.02, 0.55))   # over the veil of the screens: the world far back
	if not framed:
		Ui.text(self, Ui.serif_b(), W * 0.5, 46.0, "TALENTE", 42, Ui.GOLD_HI, 1, 0.9)
		Ui.piece(self, "divider", W * 0.5, 80.0)
	Ui.hint_plate(self, Ui.sans(), W * 0.5, 104.0, hint, 18)
	Ui.text(self, Ui.sans(), W * 0.5, 104.0, hint, 18, Ui.MUTED, 1, 0.6)
	# the frame of the map; the map itself draws on its own layer
	draw_rect(MAP.grow(2.0), Color(0.012, 0.014, 0.024, 1.0))
	draw_rect(MAP.grow(2.0), Ui.GOLD_LO, false, 2.0)
	_left()
	_right()
	_bar()
	if note_t > 0.0:
		var a := clampf(note_t, 0.0, 1.0)
		var w := Ui.text_w(Ui.sans_b(), note, 19) + 40.0
		draw_rect(Rect2(MAP.get_center().x - w * 0.5, MAP.end.y - 58.0, w, 36.0), Color(0.05, 0.02, 0.02, 0.9 * a))
		Ui.text(self, Ui.sans_b(), MAP.get_center().x, MAP.end.y - 40.0, note, 19, Color(NOTE_BAD, a), 1, 0.7)
	if T.refunded:
		Ui.text(self, Ui.sans_b(), MAP.get_center().x, MAP.position.y + 72.0, "Das Netz hat sich geaendert: alle Talentpunkte sind zurueck", 18, NEW_COL, 1, 0.7)
	elif T.stages_back:
		Ui.text(self, Ui.sans_b(), MAP.get_center().x, MAP.position.y + 72.0, "Auto-Hits kommen jetzt von selbst: die Punkte aus dem Klassenbaum sind zurueck", 18, NEW_COL, 1, 0.7)

func _button(r: Rect2, label: String, id: String, on: bool = false, active: bool = true) -> void:
	var over := r.has_point(Ui.mouse(self)) and active
	var fill := Color(0.16, 0.12, 0.07, 0.95) if over else (Color(0.1, 0.13, 0.2, 0.95) if on else Color(0.06, 0.05, 0.06, 0.95))
	draw_rect(r, fill)
	draw_rect(r, (PLAN_COL if on else (Ui.GOLD_HI if over else Ui.GOLD_LO)) if active else Color(Ui.GOLD_LO, 0.4), false, 2.0)
	Ui.text(self, Ui.cond_b(), r.get_center().x, r.get_center().y, label, 17, (Ui.GOLD_HI if over else (PLAN_COL if on else Ui.TEXT2)) if active else Color(Ui.MUTED, 0.6), 1, 0.7)
	if active:
		buttons.append({"rect": r, "id": id})

func _bar() -> void:
	var T := sim.talents
	var row: Array = [["PLANEN", "plan", planning, true], ["PLAN LERNEN (%d)" % T.plan.size(), "plan_learn", false, not T.plan.is_empty()],
		["PLAN LEEREN", "plan_clear", false, not T.plan.is_empty()], ["ZUM START", "home", false, true], ["GANZES NETZ", "whole", false, true],
		["WIRKLICH?" if sure_t > 0.0 else "ALLES ZURUECK", "respec", sure_t > 0.0, T.spent() > 0]]
	if sim.account.frozen:
		row.append(["+10 TESTPUNKTE", "test10", false, true])
	row.append(["SCHLIESSEN", "close", false, true])
	var gap := 8.0
	var w := (MAP.size.x - gap * (row.size() - 1)) / row.size()
	for i in row.size():
		_button(Rect2(MAP.position.x + i * (w + gap), BAR_Y, w, 40.0), row[i][0], row[i][1], row[i][2], row[i][3])

## Her class tree: a row for everything of her hits that can carry an element, with the boss that brings it (Blows), its
## seven stones and, where one stands there, the stage of +50 % damage; below, her points.
func _left() -> void:
	var T := sim.talents
	Ui.panel(self, LEFT, Ui.CARD, Ui.GOLD_LO)
	var cx := LEFT.get_center().x
	Ui.text(self, Ui.cond_b(), cx, LEFT.position.y + 30.0, "KLASSENBAUM", 16, Ui.ACCENT, 1, 0.5)
	Ui.text(self, Ui.serif_b(), cx, LEFT.position.y + 66.0, "ARKANISTIN" if T.klass == "mage" else "SAMURAI", 28, Ui.GOLD_HI, 1, 0.8)
	var rows := T.rows()
	for i in rows.size():
		_class_row(i, rows[i])
	# her points
	var y := LEFT.position.y + STAGE_Y + rows.size() * STAGE_H + 26.0
	draw_line(Vector2(LEFT.position.x + 24.0, y - 12.0), Vector2(LEFT.end.x - 24.0, y - 12.0), Color(Ui.GOLD_LO, 0.5), 1.0)
	Ui.text(self, Ui.cond_b(), cx, y + 10.0, "TALENTPUNKTE", 16, Ui.ACCENT, 1, 0.5)
	var free := T.points_free(sim)
	Ui.text(self, Ui.serif_b(), cx, y + 54.0, "%d frei" % free, 40, POINT_COL if free > 0 else Ui.TEXT2, 1, 0.8)
	Ui.text(self, Ui.sans(), cx, y + 94.0, "Netz %d  -  Klassenbaum %d  -  gesamt %d" % [T.spent_net(), T.tree, sim.account.points_total()], 16, Ui.MUTED, 1, 0.5)
	var A := sim.account
	var pr := Account.progress_of(A.xp)
	Ui.text(self, Ui.cond_b(), cx, y + 132.0, "KONTOSTUFE %d" % int(pr[0]), 16, Ui.TEXT2, 1, 0.5)
	var bar := Rect2(LEFT.position.x + 34.0, y + 150.0, LEFT.size.x - 68.0, 10.0)
	draw_rect(bar, Color(0.03, 0.03, 0.05, 0.95))
	var q := clampf(float(pr[1]) / maxf(1.0, float(pr[2])), 0.0, 1.0)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * q, bar.size.y)), POINT_COL)
	draw_rect(bar, Color(Ui.GOLD_LO, 0.8), false, 1.0)
	Ui.text(self, Ui.sans(), cx, y + 180.0, "%d / %d Erfahrung zur naechsten Stufe" % [int(pr[1]), int(pr[2])], 15, Ui.MUTED, 1, 0.5)
	if A.bonus > 0:
		Ui.text(self, Ui.sans(), cx, y + 204.0, "davon %d Testpunkte" % A.bonus, 15, NEW_COL, 1, 0.5)

## When row R of the class tree comes in a run.
static func when(R: Dictionary) -> String:
	var p := int(R["row"]) - 1
	return "von Anfang an" if p <= 0 else "nach dem Boss von Minute %d" % Blows.minute_of(p)

static func row_icon(group: String) -> String:
	return "tal_" + group + ("" if group.ends_with("flow") else "_1")

func _class_row(i: int, R: Dictionary) -> void:
	var T := sim.talents
	var B := sim.bank
	var r := row_rect(i)
	var g := String(R["id"])
	var act := B.active_of(g)
	draw_rect(r, Color(0.05, 0.05, 0.07, 0.95))
	draw_rect(r, Color(Ui.GOLD_LO, 0.7), false, 1.0)
	if hover_row == i:
		draw_rect(r.grow(2.0), Color(Ui.GOLD_HI, 0.35), false, 1.0)
	if act >= 0:
		draw_rect(Rect2(r.position.x, r.position.y, 4.0, r.size.y), Ui.element_col(act))
	var icon := Ui.tex(row_icon(g))
	draw_texture_rect(icon, Rect2(r.position.x + 12.0, r.position.y + 8.0, 48.0, 48.0), false)
	var nm := String(R["name"])
	Ui.text(self, Ui.sans_b(), r.position.x + 72.0, r.position.y + 21.0, nm, Ui.fit_size(Ui.sans_b(), nm, 18, r.size.x - 82.0, 13), Ui.GOLD_HI, 0, 0.6)
	Ui.text(self, Ui.sans(), r.position.x + 72.0, r.position.y + 45.0, when(R), 16, Ui.TEXT2, 0, 0.5)
	Ui.text(self, Ui.sans(), r.position.x + 14.0, r.position.y + 76.0, "Element", 15, Ui.MUTED, 0, 0.5)
	for el in ElementBank.COUNT:
		var c := gem_at(i, el)
		var own := B.is_owned(g, el)
		if own:
			Ui.element_gem(self, c.x, c.y, GEM_R, el, act == el)
		else:
			draw_circle(c, GEM_R, Color(0.03, 0.03, 0.04, 0.95))
			draw_arc(c, GEM_R, 0.0, TAU, 20, Color(Ui.element_col(el), 0.95 if B.stock[el] >= ElementBank.COST else 0.35), 1.5, true)
		if act == el:
			draw_arc(c, GEM_R + 3.0, 0.0, TAU, 24, Color(1, 1, 1, 0.85), 1.5, true)
		if hover_gem.size() == 2 and hover_gem[0] == i and hover_gem[1] == el:
			draw_arc(c, GEM_R + 5.0, 0.0, TAU, 24, Ui.GOLD_HI, 1.5, true)
	var st := T.stage_of(g)
	if st < 0:
		var tx := String(R["text"][0])
		Ui.text(self, Ui.sans(), r.position.x + 14.0, r.end.y - 22.0, tx, Ui.fit_size(Ui.sans(), tx, 15, r.size.x - 28.0, 12), Ui.MUTED, 0, 0.5)
		return
	var q := stage_rect(st)
	var learned := st < T.tree
	var why := "" if learned else T.stage_reason(sim, st)
	var ready := not learned and why == ""
	draw_rect(q, Color(0.17, 0.13, 0.06, 0.96) if learned else Color(0.03, 0.03, 0.05, 0.95))
	draw_rect(q, Ui.GOLD_HI if learned else (Color(POINT_COL, 0.6 + 0.4 * sin(time * 5.0)) if ready else Color(Ui.GOLD_LO, 0.6)), false, 2.0 if learned or ready else 1.0)
	if hover_stage == st:
		draw_rect(q.grow(2.0), Color(Ui.GOLD_HI, 0.5), false, 1.0)
	Ui.text(self, Ui.sans_b(), q.position.x + 10.0, q.get_center().y, "+50 % Schaden", 16, Ui.GOLD_HI if learned else Ui.TEXT, 0, 0.6)
	var line := "gelernt" if learned else ("lernbar: Klick" if ready else why)
	if not learned and T.spent_net() < int(T.stages()[st]["need"]):
		line = "ab %d Netzpunkten" % int(T.stages()[st]["need"])
	Ui.text(self, Ui.sans(), q.end.x - 10.0, q.get_center().y, line, Ui.fit_size(Ui.sans(), line, 15, q.size.x - 140.0, 11), Ui.GOLD if learned else (POINT_COL if ready else Ui.MUTED), 2, 0.5)

## What the learned nodes and stages give, summed (talent_stat of every value).
func _right() -> void:
	var T := sim.talents
	Ui.panel(self, RIGHT, Ui.CARD, Ui.GOLD_LO)
	var cx := RIGHT.get_center().x
	Ui.text(self, Ui.cond_b(), cx, RIGHT.position.y + 30.0, "WERTE DER TALENTE", 16, Ui.ACCENT, 1, 0.5)
	Ui.text(self, Ui.sans(), cx, RIGHT.position.y + 56.0, "Summe aller gelernten Knoten", 15, Ui.MUTED, 1, 0.5)
	var keys: Array = []
	for k in T.cache:
		if absf(float(T.cache[k])) > 0.00001:
			keys.append(k)
	keys.sort()
	var y := RIGHT.position.y + 92.0
	var bottom := RIGHT.end.y - 290.0
	if keys.is_empty():
		Ui.text(self, Ui.sans(), cx, y + 10.0, "Noch kein Knoten gelernt", 17, Ui.MUTED, 1, 0.5)
	for k in keys:
		var lines := wrap_text(Ui.sans(), Talents.value_text(k, T.stat(k)), 16, RIGHT.size.x - 56.0)
		if y + lines.size() * 21.0 > bottom:
			Ui.text(self, Ui.sans(), cx, y + 6.0, "...", 16, Ui.MUTED, 1, 0.5)
			break
		draw_circle(Vector2(RIGHT.position.x + 22.0, y + 1.0), 3.0, Ui.GOLD)
		for l in lines:
			Ui.text(self, Ui.sans(), RIGHT.position.x + 34.0, y, l, 16, Ui.TEXT2, 0, 0.5)
			y += 21.0
		y += 7.0
	# the element account: what every element has, for the versions of the class tree
	var B := sim.bank
	var ey := RIGHT.end.y - 262.0
	draw_line(Vector2(RIGHT.position.x + 24.0, ey - 14.0), Vector2(RIGHT.end.x - 24.0, ey - 14.0), Color(Ui.GOLD_LO, 0.5), 1.0)
	Ui.text(self, Ui.cond_b(), cx, ey + 4.0, "ELEMENTARKONTO", 16, Ui.ACCENT, 1, 0.5)
	for el in ElementBank.COUNT:
		var gx := RIGHT.position.x + 34.0 + el * 48.7
		Ui.element_gem(self, gx, ey + 34.0, 10.0, el, B.seen[el] != 0)
		Ui.text(self, Ui.cond_b(), gx, ey + 58.0, _short(B.stock[el]), 15, Ui.TEXT2 if B.stock[el] >= ElementBank.COST else Ui.MUTED, 1, 0.5)
	Ui.text(self, Ui.sans(), cx, ey + 82.0, "Eine Elementversion kostet %d Partikel ihres Elements" % int(ElementBank.COST), 14, Ui.MUTED, 1, 0.5)
	# the legend
	var ly := RIGHT.end.y - 146.0
	draw_line(Vector2(RIGHT.position.x + 24.0, ly - 14.0), Vector2(RIGHT.end.x - 24.0, ly - 14.0), Color(Ui.GOLD_LO, 0.5), 1.0)
	var rows: Array = [[Ui.GOLD_HI, Color(0.55, 0.42, 0.18), "gelernt"], [AREA_COL["survive"], Color(0.05, 0.08, 0.06), "lernbar (Farbe des Bereichs)"],
		[PLAN_COL, Color(0.05, 0.08, 0.12), "geplant"], [PATH_COL, Color(0.1, 0.14, 0.18), "Weg unter dem Zeiger"], [NEW_COL, Color(0.08, 0.06, 0.04), "neu, Werte ungeprueft"]]
	for r in rows:
		draw_circle(Vector2(RIGHT.position.x + 30.0, ly), 8.0, r[1])
		draw_arc(Vector2(RIGHT.position.x + 30.0, ly), 8.0, 0.0, TAU, 24, r[0], 2.0, true)
		Ui.text(self, Ui.sans(), RIGHT.position.x + 48.0, ly, r[2], 15, Ui.TEXT2, 0, 0.5)
		ly += 27.0

## A count in a few signs: 840, 4,2k, 12k.
static func _short(v: float) -> String:
	if v >= 10000.0:
		return "%dk" % int(v / 1000.0)
	if v >= 1000.0:
		return ("%.1fk" % (v / 1000.0)).replace(".", ",")
	return "%d" % int(v)

## Breaks a text into lines no wider than w.
static func wrap_text(f: Font, s: String, size: int, w: float) -> Array:
	var out: Array = []
	var cur := ""
	for word in s.split(" "):
		var t := word if cur == "" else cur + " " + word
		if cur != "" and Ui.text_w(f, t, size) > w:
			out.append(cur)
			cur = word
		else:
			cur = t
	if cur != "":
		out.append(cur)
	return out

# ---------------------------------------------------------------- the star map

func _draw_map(ci: Control) -> void:
	var T := sim.talents
	var D := Talents.data()
	var off := -MAP.position              # the layer draws in its own coordinates
	# faint names of the four areas far out, and the rings of the net
	for a in AREA_NAME:
		var at := to_screen(Vector2(cos(deg_to_rad(AREA_AT[a])), sin(deg_to_rad(AREA_AT[a]))) * Vector2(1640.0, 1540.0)) + off
		Ui.text(ci, Ui.serif_b(), at.x, at.y, AREA_NAME[a], int(clampf(64.0 * zoom, 18.0, 64.0)), Color(AREA_COL[a], 0.4), 1, 0.0)
	var c0 := to_screen(Vector2.ZERO) + off
	for rr in [560.0, 1090.0]:
		ci.draw_arc(c0, rr * zoom, 0.0, TAU, 160, Color(0.6, 0.55, 0.45, 0.06), 1.0, true)
	var way := {}
	for id in hover_way:
		way[id] = true
	var lw := clampf(zoom * 4.0, 1.5, 4.0)
	# links: learned gold, toward a learnable node light, planned blue, on the way under the pointer pale blue
	for l in D["links"]:
		var a: String = l[0]
		var b: String = l[1]
		var la := T.is_learned(a)
		var lb := T.is_learned(b)
		var pa := to_screen(npos(Talents.node(a))) + off
		var pb := to_screen(npos(Talents.node(b))) + off
		if not Rect2(Vector2.ZERO, MAP.size).grow(40.0).intersects(Rect2(pa, Vector2.ZERO).expand(pb)):
			continue
		var col := Color(0.42, 0.4, 0.38, 0.32)
		var w := lw * 0.6
		if la and lb:
			col = Ui.GOLD
			w = lw
		elif (way.has(a) or la) and (way.has(b) or lb) and (way.has(a) or way.has(b)):
			col = PATH_COL
			w = lw
		elif (T.plan.has(a) or la) and (T.plan.has(b) or lb):
			col = PLAN_COL
			w = lw * 0.85
		elif la or lb:
			col = Color(0.85, 0.78, 0.6, 0.55)
		ci.draw_line(pa, pb, col, w, true)
	# nodes
	var view := Rect2(Vector2.ZERO, MAP.size).grow(40.0)
	for n in D["nodes"]:
		var id: String = n["id"]
		var p := to_screen(npos(n)) + off
		if not view.has_point(p):
			continue
		_node(ci, n, p, T, way.has(id))
	# the names of the starts last, on a dark plate, so no link or node runs through them
	for id in ["start_samurai", "start_mage"]:
		var n := Talents.node(id)
		var p := to_screen(npos(n)) + off
		if not view.has_point(p):
			continue
		var own: bool = id == T.start_id()
		var label := String(n["name"]).to_upper()
		var fs := int(clampf(20.0 * zoom * 1.3, 13.0, 22.0))
		var tw := Ui.text_w(Ui.serif_b(), label, fs)
		var ly := p.y + node_r(n) + 16.0
		# the name stays whole inside the map and never lies under the search field
		var lx := clampf(p.x, tw * 0.5 + 12.0, MAP.size.x - tw * 0.5 - 12.0)
		var plate := Rect2(lx - tw * 0.5 - 8.0, ly - fs * 0.62, tw + 16.0, fs * 1.24)
		var field := _search_rect()
		field.position -= MAP.position
		if plate.intersects(field):
			continue
		ci.draw_rect(plate, Color(0.012, 0.014, 0.024, 0.85))
		Ui.text(ci, Ui.serif_b(), lx, ly, label, fs, Ui.GOLD_HI if own else Ui.MUTED, 1, 0.8)
	# what the search finds
	for id in found:
		var p := to_screen(npos(Talents.node(id))) + off
		ci.draw_arc(p, node_r(Talents.node(id)) + (3.0 if found.size() > 8 else 7.0 + 2.0 * sin(time * 6.0)), 0.0, TAU, 32,
			Color(1.0, 0.95, 0.6, 0.5 if found.size() > 8 else 0.9), 1.5 if found.size() > 8 else 2.5, true)      # many hits: thin rings, no knot
	# the search field
	var sr := _search_rect()
	sr.position += off
	ci.draw_rect(sr, Color(0.02, 0.025, 0.04, 0.92))
	ci.draw_rect(sr, Ui.GOLD_HI if searching else Ui.GOLD_LO, false, 2.0 if searching else 1.0)
	var shown := search + ("|" if searching and fmod(time, 1.0) < 0.55 else "")
	Ui.text(ci, Ui.sans(), sr.position.x + 12.0, sr.get_center().y, shown if search != "" or searching else "Suchen (F)", 17,
		Ui.TEXT if search != "" else Ui.MUTED, 0, 0.5)
	if search.strip_edges().length() >= 2:
		Ui.text(ci, Ui.sans(), sr.end.x + 12.0, sr.get_center().y, "%d Treffer%s" % [found.size(), "  -  Enter: naechster" if found.size() > 0 else ""], 16, Ui.MUTED, 0, 0.6)
	if planning:
		Ui.text(ci, Ui.cond_b(), MAP.size.x - 16.0, 32.0, "PLANEN: Klick plant den Weg", 17, PLAN_COL, 2, 0.7)
	var hint := "Mausrad: zoomen  -  Ziehen oder WASD: verschieben"
	var hw := Ui.text_w(Ui.sans(), hint, 15)
	ci.draw_rect(Rect2(MAP.size.x - hw - 26.0, MAP.size.y - 30.0, hw + 26.0, 30.0), Color(0.012, 0.014, 0.024, 0.9))
	Ui.text(ci, Ui.sans(), MAP.size.x - 14.0, MAP.size.y - 16.0, hint, 15, Color(Ui.MUTED, 0.8), 2, 0.6)

func _node(ci: Control, n: Dictionary, p: Vector2, T: Talents, on_way: bool) -> void:
	var id: String = n["id"]
	var kind: String = n["kind"]
	var r := node_r(n)
	var learned := T.is_learned(id)
	var reach := false
	if not learned:
		for m in Talents.neighbours(id):
			if T.is_learned(m):
				reach = true
				break
	var tint: Color = AREA_COL.get(String(n.get("area", "")), AREA_COL[""])
	var planned := T.plan.has(id)
	var fill := Color(0.05, 0.055, 0.08, 0.98)
	var rim := Color(tint, 0.38)
	var rim_w := 1.5
	if learned:
		fill = Color(0.55, 0.42, 0.18).lerp(tint, 0.25)
		rim = Ui.GOLD_HI
		rim_w = 2.5
	elif on_way:
		fill = Color(0.1, 0.14, 0.18)
		rim = PATH_COL
		rim_w = 2.5
	elif planned:
		fill = Color(0.05, 0.08, 0.12)
		rim = PLAN_COL
		rim_w = 2.5
	elif reach:
		rim = Color(tint, 0.75 + 0.25 * sin(time * 4.0))
		rim_w = 2.0
	if kind == "start":
		var own := id == T.start_id()
		ci.draw_circle(p, r, Color(0.1, 0.08, 0.05, 0.98) if own else Color(0.05, 0.05, 0.07, 0.9))
		ci.draw_arc(p, r, 0.0, TAU, 48, Ui.GOLD_HI if own else Color(Ui.GOLD_LO, 0.7), 3.0, true)
		ci.draw_arc(p, r * 0.72, 0.0, TAU, 40, Color(Ui.GOLD, 0.7 if own else 0.3), 1.5, true)
		return
	if kind == "keystone":
		# a keystone: an eight-sided stone with a second rim
		var pts := PackedVector2Array()
		for k in 8:
			var a := TAU * (k + 0.5) / 8.0
			pts.append(p + Vector2(cos(a), sin(a)) * r)
		ci.draw_colored_polygon(pts, fill)
		pts.append(pts[0])
		ci.draw_polyline(pts, rim, rim_w + 0.5, true)
		var inner := PackedVector2Array()
		for k in 9:
			var a := TAU * (k + 0.5) / 8.0
			inner.append(p + Vector2(cos(a), sin(a)) * (r + 5.0))
		ci.draw_polyline(inner, Color(DOWN_COL, 0.55 if not learned else 0.8), 1.5, true)
	else:
		ci.draw_circle(p, r, fill)
		ci.draw_arc(p, r, 0.0, TAU, 32 if kind == "small" else 48, rim, rim_w, true)
		if kind == "notable":
			ci.draw_arc(p, r + 4.0, 0.0, TAU, 48, Color(rim, 0.35), 1.0, true)
	if kind == "notable" or kind == "keystone":
		var t := Ui.tex("tal_" + id)
		if t != null:
			ci.draw_circle(p, r * 0.86, Color("0A090E"))      # a dark disc under the glowing lines; the gold of a learned one stays as its rim
			var s := r * (1.56 if kind == "keystone" else 1.66)
			ci.draw_texture_rect(t, Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color.WHITE if learned else Color(0.62, 0.62, 0.68, 0.9))
	if n.get("new", false) and kind != "small" and zoom >= 0.45:
		ci.draw_circle(p + Vector2(r * 0.75, -r * 0.75), 3.5, NEW_COL)
	if hover == id:
		ci.draw_arc(p, r + 6.0, 0.0, TAU, 40, Color(1, 1, 1, 0.8), 2.0, true)
	if kind != "small" and zoom >= 0.5:
		# the name stays whole inside the map and never lies under the search field
		var fs := int(clampf(15.0 * zoom * 1.25, 12.0, 17.0))
		var tw := Ui.text_w(Ui.cond_b(), String(n["name"]), fs)
		var lx := clampf(p.x, tw * 0.5 + 8.0, MAP.size.x - tw * 0.5 - 8.0)
		var field := _search_rect()
		field.position -= MAP.position
		if not Rect2(lx - tw * 0.5, p.y + r + 14.0 - fs * 0.6, tw, fs * 1.2).intersects(field):
			Ui.text(ci, Ui.cond_b(), lx, p.y + r + 14.0, String(n["name"]), fs, Color(Ui.TEXT2, 0.9) if learned or reach else Color(Ui.MUTED, 0.75), 1, 0.8)

# ---------------------------------------------------------------- the tooltip

func _draw_top(ci: Control) -> void:
	if hover != "":
		_tip_node(ci, Talents.node(hover))
	elif hover_gem.size() == 2:
		_tip_gem(ci, hover_gem[0], hover_gem[1])
	elif hover_stage >= 0:
		_tip_stage(ci, hover_stage)
	elif hover_row >= 0:
		_tip_row(ci, hover_row)

## A card near the pointer: [[font, size, text, colour], ...] lines, wrapped.
func _card(ci: Control, rows: Array, anchor: Vector2) -> Rect2:
	var lines: Array = []
	for row in rows:
		var f: Font = row[0]
		for l in wrap_text(f, String(row[2]), int(row[1]), TIP_W - 32.0):
			lines.append([f, row[1], l, row[3]])
	var h := 24.0
	for l in lines:
		h += float(l[1]) + 8.0
	var x := anchor.x + 26.0
	var y := anchor.y + 22.0
	if x + TIP_W > W - 12.0:
		x = anchor.x - TIP_W - 26.0
	if y + h > 1068.0:
		y = maxf(12.0, 1068.0 - h)
	var r := Rect2(x, y, TIP_W, h)
	Ui.panel(ci, r, Color(0.035, 0.035, 0.05, 0.97), Ui.GOLD_LO)
	var yy := y + 14.0
	for l in lines:
		var sz := float(l[1])
		Ui.text(ci, l[0], x + 16.0, yy + sz * 0.5, l[2], int(sz), l[3], 0, 0.6)
		yy += sz + 8.0
	return r

func _tip_node(ci: Control, n: Dictionary) -> void:
	if n.is_empty():
		return
	var T := sim.talents
	var id: String = n["id"]
	var kind: String = n["kind"]
	var rows: Array = [[Ui.serif_b(), 22, String(n["name"]), Ui.GOLD_HI]]
	var sub: String = KIND_NAME.get(kind, "")
	if AREA_NAME.has(n.get("area", "")):
		sub += "  -  " + String(AREA_NAME[n["area"]])
	rows.append([Ui.cond_b(), 15, sub, Ui.MUTED])
	for l in n.get("text", []):
		if String(l) != String(n.get("downside", "")):      # the drawback stands once, in red
			rows.append([Ui.sans(), 17, String(l), Ui.TEXT2])
	if String(n.get("downside", "")) != "":
		rows.append([Ui.sans_b(), 17, "Nachteil: " + String(n["downside"]), DOWN_COL])
	var k: String = n.get("klass", "")
	if k != "" and k != T.klass:
		rows.append([Ui.sans(), 16, "Wirkt nur fuer die %s" % ("Arkanistin" if k == "mage" else "Samurai"), NEW_COL])
	if n.get("new", false):
		rows.append([Ui.sans(), 15, "Neu im Netz: Werte vom Agenten, ungeprueft", NEW_COL])
	if kind == "start":
		rows.append([Ui.sans(), 16, "Ihr Startpunkt" if id == T.start_id() else "Startpunkt einer anderen Klasse", Ui.MUTED])
	elif T.is_learned(id):
		var why := T.unlearn_reason(id)
		rows.append([Ui.sans_b(), 16, "Gelernt  -  Rechtsklick: zuruecknehmen" if why == "" else "Gelernt  -  " + why, Ui.UP if why == "" else Ui.MUTED])
	elif T.plan.has(id):
		rows.append([Ui.sans_b(), 16, "Geplant  -  Rechtsklick: aus dem Plan", PLAN_COL])
	elif hover_way.is_empty():
		rows.append([Ui.sans_b(), 16, "Kein Weg dorthin", NOTE_BAD])
	else:
		var cost := hover_way.size()
		var free := T.points_free(sim)
		var unit := "Talentpunkt" if cost == 1 else "Talentpunkte"
		if planning:
			rows.append([Ui.sans_b(), 16, "Klick: Weg planen (%d %s)" % [cost, unit], PLAN_COL])
		elif cost <= free:
			rows.append([Ui.sans_b(), 16, ("Klick: lernen (1 Talentpunkt)" if cost == 1 else "Klick: den Weg lernen (%d Talentpunkte)" % cost), Ui.UP])
		else:
			rows.append([Ui.sans_b(), 16, "Der Weg kostet %d %s, frei sind %d  -  Shift+Klick: planen" % [cost, unit, free], NOTE_BAD])
	_card(ci, rows, to_screen(npos(n)) if force_hover != "" else Ui.mouse(self))

## What an element version does on a stage, for the stone under the pointer (weapon_element_text and the discharges).
func version_text(group: String, el: int) -> Array:
	var out: Array = []
	var fam := group.substr(2)
	var mage := sim.talents.klass == "mage"
	if fam == "form2":
		if mage:
			out.append(["Die Arkane Welle hinterlaesst 3 s brennenden Boden.", "Die Arkane Welle laesst normale Getroffene 1,5 s taumeln.",
				"Nach der Arkanen Welle kreist 3 s ein Kugelblitz um dich.", "Die Arkane Welle bleibt, wie sie ist: dieses Element hat keine eigene Form."][mini(el, 3)])
		else:
			out.append("Die Schwertkreise deines neunten Hiebs tragen dieses Element; ihre Treffer wirken wie die Waffe:")
			out.append(WeaponElements.TEXT[el])
		return out
	var hits := "1 bis 3" if fam == "core" else ("4 bis 6" if fam == "flow" else "7 bis 9")
	out.append("Auto-Hits %s: " % hits + WeaponElements.TEXT[el])
	if fam == "form3":
		if mage:
			out.append(["Makellos wird der Drachenatem: ein breiter Feuerstrahl, 10 s, er schwenkt durch die dichteste Gruppe und entzuendet.",
				"Makellos wird die Frostsphaere: alles nahe steht 3 s im Eis, dann zerspringt es mit vierfachem Schaden.",
				"Makellos wird die Gewitterkrone: 8 s lang trifft ein Blitz nacheinander alles im Bild.",
				"Makellos bleibt der Sternenstrahl."][mini(el, 3)])
		else:
			out.append("Ohne eigenes Element tragen auch die Schwertkreise dieses.")
	return out

func _tip_gem(ci: Control, row: int, el: int) -> void:
	var T := sim.talents
	var B := sim.bank
	var R: Dictionary = T.rows()[row]
	var g := String(R["id"])
	var rows: Array = [[Ui.serif_b(), 22, "%s: %s" % [R["name"], ElementBank.NAMES[el]], Ui.element_col(el)], [Ui.cond_b(), 15, "ELEMENTVERSION  -  " + when(R).to_upper(), Ui.MUTED]]
	for l in version_text(g, el):
		rows.append([Ui.sans(), 17, String(l), Ui.TEXT2])
	if B.is_owned(g, el):
		rows.append([Ui.sans_b(), 16, "Aktiv  -  Klick schaltet aus" if B.active_of(g) == el else "Erworben  -  Klick aktiviert", Ui.UP])
	else:
		var why := B.buy_reason(g, el)
		rows.append([Ui.sans_b(), 16, ("Klick: kaufen fuer %d %s-Partikel (vorhanden %d)" % [int(ElementBank.COST), ElementBank.NAMES[el], int(B.stock[el])]) if why == "" else why,
			Ui.UP if why == "" else NOTE_BAD])
		rows.append([Ui.sans(), 15, "Gekauft bleibt sie fuer immer; wechseln kostet nichts.", Ui.MUTED])
	# right of the column beside its row, so that it hides no other stones of the class tree
	var r := _card(ci, rows, Vector2(LEFT.end.x + 12.0 - 26.0, row_rect(row).position.y - 22.0))
	_picture(ci, r)

## The preview under the card of the stone (above it when the screen ends there).
func _picture(ci: Control, card: Rect2) -> void:
	if preview.key == "":
		return
	var size := Vector2(PREVIEW_W, PREVIEW_W * TalentPreview.SIZE.y / TalentPreview.SIZE.x)
	var at := Vector2(card.position.x, card.end.y + 8.0)
	if at.y + size.y > 1068.0:
		at = Vector2(card.end.x + 8.0, card.position.y)
	ci.draw_rect(Rect2(at, size).grow(2.0), Ui.GOLD_LO)
	ci.draw_texture_rect(preview.texture(), Rect2(at, size), false)

func _tip_row(ci: Control, i: int) -> void:
	var R: Dictionary = sim.talents.rows()[i]
	var rows: Array = [[Ui.serif_b(), 22, String(R["name"]), Ui.GOLD_HI], [Ui.cond_b(), 15, when(R).to_upper(), Ui.MUTED]]
	for l in R["text"]:
		rows.append([Ui.sans(), 17, String(l), Ui.TEXT2])
	rows.append([Ui.sans(), 16, "Kommt in jedem Lauf von selbst und kostet keinen Talentpunkt. Die sieben Steine geben ihr ein Element.", Ui.MUTED])
	_card(ci, rows, Ui.mouse(self))

func _tip_stage(ci: Control, i: int) -> void:
	var T := sim.talents
	var st: Dictionary = T.stages()[i]
	var rows: Array = [[Ui.serif_b(), 22, String(st["name"]), Ui.GOLD_HI], [Ui.cond_b(), 15, "STUFE %d DES KLASSENBAUMS" % (i + 1), Ui.MUTED]]
	for l in st.get("text", []):
		rows.append([Ui.sans(), 17, String(l), Ui.TEXT2])
	rows.append([Ui.sans(), 16, "Braucht %d Talentpunkte im Netz und kostet einen Punkt; die Stufen kommen nur in ihrer Reihenfolge." % int(st["need"]), Ui.MUTED])
	if i < T.tree:
		rows.append([Ui.sans_b(), 16, "Gelernt" + ("  -  Rechtsklick: zuruecknehmen" if i == T.tree - 1 else ""), Ui.UP])
	else:
		var why := T.stage_reason(sim, i)
		rows.append([Ui.sans_b(), 16, "Klick: lernen" if why == "" else why, Ui.UP if why == "" else NOTE_BAD])
	_card(ci, rows, Ui.mouse(self))
