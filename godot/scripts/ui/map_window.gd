class_name MapWindow
extends Control
## The world map on Tab (world_map_* of the GameMaker version, concept C of K75): the real level of this run in a dark
## frame, the unexplored part dark with hatching and a few question marks, the places she has found (a tick on the
## explored ones), the main goal with its name, her marks and her pin, a legend and the run statistics. The run rests
## while it is open. A left click on the land sets a marker, a right click on one removes it (scripts/map_markers).
## Numbers of the GameMaker layout (a GUI of 1280 x 720) times 1.5.

const W := 1920.0
const H := 1080.0
const FRAME := Rect2(60, 21, 1800, 1038)
const AREA := Rect2(90, 105, 1740, 924)            # where the land lies, centred
const CLOSE := Rect2(1575, 42, 255, 45)
const LEGEND := Rect2(108, 123, 315, 256)
const STATS := Rect2(1434, 749, 381, 262)
const FOG := Color("1E232D")
const HATCH := Color("2A303C")
const DONE := Color8(126, 224, 170)

var sim: Sim
var audio: Sfx
var land: MapLand
var closing := false              # screens reads it once: the window was closed
var fog_tex: ImageTexture
var icons := Layer.new()          # pixel pictures above the land (signs, markers), drawn without blending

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
	icons.fn = _draw_icons
	add_child(icons)

func open_window() -> void:
	visible = true
	closing = false
	audio.play("ui_click", 0.8)

func close_window() -> void:
	visible = false
	audio.play("ui_back", 0.8)

func _process(_dt: float) -> void:
	if visible:
		queue_redraw()
		icons.queue_redraw()

## Scale and corner of the drawn land (world_map_layout).
func k() -> float:
	return minf(AREA.size.x, AREA.size.y) / U.size

func origin() -> Vector2:
	var d := U.size * k()
	return AREA.position + (AREA.size - Vector2(d, d)) * 0.5

func point(x: float, y: float) -> Vector2:
	return origin() + Vector2(x, y) * k()

## A point of the window lies on the land and under neither card (world_map_on_land).
func on_land(p: Vector2) -> bool:
	var d := U.size * k()
	return Rect2(origin(), Vector2(d, d)).has_point(p) and not legend().has_point(p) and not STATS.has_point(p)

## The card of the legend: three rows more on a generated map (arena, wave circle, the way down).
func legend() -> Rect2:
	return Rect2(LEGEND.position, Vector2(LEGEND.size.x, 351.0 if sim.gen_on else LEGEND.size.y))

func input(ev: InputEvent) -> void:
	var p := get_local_mouse_position()
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.physical_keycode in [KEY_TAB, KEY_ESCAPE]:
			closing = true
	elif ev is InputEventMouseButton and ev.pressed:
		if ev.button_index == MOUSE_BUTTON_LEFT and CLOSE.has_point(p):
			closing = true
		elif ev.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT] and on_land(p):
			var w := (p - origin()) / k()
			if ev.button_index == MOUSE_BUTTON_LEFT:
				sim.markers.add(w.x, w.y, U.size, Time.get_ticks_msec())
				audio.play("ui_click", 0.7)
			elif sim.markers.remove_near(w.x, w.y, 28.0 / k(), 18.0 / k()):   # the middle of the pin, two pixels each
				audio.play("ui_back", 0.7)

# ---------------------------------------------------------------- drawing

func _draw() -> void:
	Ui.panel(self, FRAME, Color(0.035, 0.03, 0.045, 0.96))
	draw_rect(Rect2(FRAME.position + Vector2(36, 24), Vector2(36, 4)), Ui.ACCENT)
	Ui.text(self, Ui.serif_b(), FRAME.position.x + 36, FRAME.position.y + 50, "WELTKARTE", 33, Ui.TEXT, 0, 0.8)
	Ui.text(self, Ui.sans(), W * 0.5, FRAME.position.y + 45, "Linksklick: Marker setzen     Rechtsklick: Marker entfernen     der Lauf ruht", 18, Ui.MUTED, 1, 0.6)
	var over := CLOSE.has_point(get_local_mouse_position())
	draw_rect(CLOSE, Color(0.16, 0.12, 0.07, 0.95) if over else Color(0.06, 0.05, 0.06, 0.95))
	draw_rect(CLOSE, Ui.GOLD_HI if over else Ui.GOLD_LO, false, 2.0)
	Ui.text(self, Ui.serif_b(), CLOSE.get_center().x, CLOSE.get_center().y, "TAB / ZURUECK", 19, Ui.GOLD_HI if over else Ui.TEXT2, 1, 0.8)
	draw_rect(AREA, Color(0.06, 0.055, 0.07))
	draw_rect(AREA, Color(Ui.GOLD_LO, 0.6), false, 1.5)
	var kk := k()
	var o := origin()
	var d := U.size * kk
	draw_texture_rect(land.tex(), Rect2(o, Vector2(d, d)), false)
	_fog(o, kk, d)
	var P := sim.places
	if P.placed:
		for pl in P.list:
			if not pl["found"] or pl["kind"] == "guard":
				continue                # the sign of the guard is a pixel picture (icons layer)
			var q := point(pl["x"], pl["y"])
			MapLand.icon(self, pl["kind"], q.x, q.y, 1.65)
			if pl["done"]:
				_tick(q)
		for pl in P.list:
			if pl["found"] and pl["kind"] == "guard" and pl["done"]:
				_tick(point(pl["x"], pl["y"]))
	MapLand.event_icons(self, sim, o.x, o.y, kk, 1.65)
	var g := MapLand.goal(sim)
	if not g.is_empty():
		var q := point(g["x"], g["y"])
		MapLand.icon(self, "goal", q.x, q.y, 1.8)
		var lw := Ui.text_w(Ui.sans_b(), g["label"], 18) + 24.0
		draw_rect(Rect2(q.x - lw * 0.5, q.y + 18.0, lw, 28.0), Color(0.04, 0.06, 0.12, 0.85))   # a dark plate: the name reads on any ground
		Ui.text(self, Ui.sans_b(), q.x, q.y + 32.0, g["label"], 18, Ui.TEXT, 1, 0.6)
	var hq := point(clampf(sim.hero.x, 0.0, U.size), clampf(sim.hero.y, 0.0, U.size))
	MapLand.icon(self, "player", hq.x, hq.y - 9.0, 1.65)
	_legend()
	_stats()
	if not P.on:
		Ui.text(self, Ui.sans(), AREA.get_center().x, AREA.end.y - 39.0, "In diesem Modus gibt es keine Fundorte.", 19, Ui.MUTED, 1, 0.6)

## Dark cells over what she has not seen, a hatching line on every third and a few question marks (world_map_draw).
func _fog(o: Vector2, kk: float, d: float) -> void:
	var P := sim.places
	if not P.placed:
		return
	var cw := Places.CELL * kk
	var marks := 0
	for r in P.rows:
		for c in P.cols:
			if P.explored[r * P.cols + c] != 0:
				continue
			var x0 := o.x + c * cw
			var y0 := o.y + r * cw
			draw_rect(Rect2(x0, y0, minf(cw + 1.0, o.x + d - x0), minf(cw + 1.0, o.y + d - y0)), FOG)
			if (c + r) % 3 == 0 and y0 + cw <= o.y + d and x0 + cw <= o.x + d:
				draw_line(Vector2(x0, y0 + cw), Vector2(x0 + cw, y0), HATCH, 1.5)
	for r in range(1, P.rows - 1, 4):
		for c in range(1, P.cols - 1, 5):
			if P.explored[r * P.cols + c] == 0 and marks < 9:
				marks += 1
				Ui.text(self, Ui.serif_b(), o.x + (c + 0.5) * cw, o.y + (r + 0.6) * cw, "?", 34, Color("B9AE96"), 1, 0.5)

func _tick(q: Vector2) -> void:
	draw_polyline(PackedVector2Array([q + Vector2(9, 9), q + Vector2(13.5, 15), q + Vector2(22.5, 3)]), DONE, 3.0, true)

func _legend() -> void:
	Ui.panel(self, legend())
	var rows := [["player", "Spieler"], ["goal", "Ziel"], ["chest", "Truhe"], ["ruin", "Ruine (optional)"], ["guard", "Waechter (optional)"],
		["marker", "Marker"], ["fog", "Unerkundetes Gebiet"]]
	if sim.gen_on:
		rows += [["arena", "Arena"], ["wave", "Wellenkreis"], ["portal_open", "Weg zur naechsten Etage"]]
	for i in rows.size():
		var y := LEGEND.position.y + 33.0 + i * 31.5
		if rows[i][0] != "guard" and rows[i][0] != "marker":
			MapLand.icon(self, rows[i][0], LEGEND.position.x + 36.0, y, 1.2)
		Ui.text(self, Ui.sans(), LEGEND.position.x + 63.0, y, rows[i][1], 18, Ui.TEXT, 0, 0.5)

## The run statistics, bottom right (world_map_draw): without the count of spell casts, as there since 06.12.2026.
func _stats() -> void:
	Ui.panel(self, STATS)
	Ui.fade_h(self, Rect2(STATS.position.x + 15, STATS.position.y + 15, STATS.size.x - 30, 33), Color(Ui.GOLD_LO, 0.35), 0.1)
	Ui.text(self, Ui.serif_b(), STATS.get_center().x, STATS.position.y + 31.5, "Laufstatistik", 21, Ui.GOLD_HI, 1, 0.7)
	var rows := [["Gesamtschaden", sim.damage_dealt, 0], ["Zauberschaden", sim.damage_dealt - sim.weapon_dealt, 1], ["Autoschaden", sim.weapon_dealt, 1],
		["Monster besiegt", sim.kills, 0], ["Auto-Hits", sim.weapon_hits, 0], ["Heilung", sim.healed, 0]]
	for i in rows.size():
		var y := STATS.position.y + 73.0 + i * 31.5
		var sub: int = rows[i][2]
		Ui.text(self, Ui.sans(), STATS.position.x + 24.0 + sub * 21.0, y, ("- " if sub > 0 else "") + String(rows[i][0]), 18, Color("8EC5FF") if i == 0 else Ui.TEXT, 0, 0.5)
		Ui.text(self, Ui.sans_b(), STATS.end.x - 24.0, y, _num(float(rows[i][1])), 18, Ui.TEXT, 2, 0.5)

## Whole numbers with points between the thousands (mv3_number).
static func _num(v: float) -> String:
	var s := str(int(roundf(v)))
	var out := ""
	var n := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		n += 1
		if n % 3 == 0 and i > 0 and s[i - 1] != "-":
			out = "." + out
	return out

## The pixel pictures: the signs of found guards, her marks, the marks of the legend.
func _draw_icons(ci: CanvasItem) -> void:
	var P := sim.places
	if P.placed:
		for pl in P.list:
			if pl["found"] and pl["kind"] == "guard":
				var q := point(pl["x"], pl["y"])
				MapLand.icon(ci, "guard", q.x, q.y, 2.0, sim.map.world)
	var now := Time.get_ticks_msec()
	for m in sim.markers.list:
		var q := point(m["x"], m["y"])
		MapLand.marker(ci, m, q.x, q.y, now)
	MapLand.icon(ci, "guard", LEGEND.position.x + 36.0, LEGEND.position.y + 33.0 + 4 * 31.5, 2.0, sim.map.world)
	MapLand.icon(ci, "marker", LEGEND.position.x + 36.0, LEGEND.position.y + 33.0 + 5 * 31.5, 1.0)
