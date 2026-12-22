class_name MapLand
extends SubViewport
## The land of the level for the world map and the minimap (world_map_surface of the GameMaker version): the floor plan
## of the 3D world drawn once into a picture of RES pixels, again when the world or the number of its walls changes (a
## gate shuts). Water over pale slabs in the sunken temple, paving with its pools where the world has a water map,
## else dry ground; the paths of a generated map; the boss place as its own floor; walls, pillars and closed gates dark.
## The icons of both maps (world_map_icon) are here too. The land is U.size wide: a floor plan or a generated map.

const RES := 1024
const WET_GROUND := Color8(36, 58, 74)
const WET_WALK := Color8(70, 116, 132)
const DRY_GROUND := Color8(44, 44, 50)
const DRY_WALK := Color8(104, 98, 88)
const HALL := Color8(168, 170, 152)
const WALL := Color8(40, 48, 60)
const RIM := Color8(64, 92, 120)
const WET_PATH := Color8(96, 140, 150)
const DRY_PATH := Color8(150, 138, 112)

var sim: Sim
var painter := Painter.new()
var _tag := ""

class Painter:
	extends Control
	var sim: Sim
	func _draw() -> void:
		if sim == null:
			return
		var M: WorldMap = sim.map
		var k := float(MapLand.RES) / U.size
		var pools := not M.wet.is_empty()
		var wet := M.wet_all and not pools
		draw_rect(Rect2(0, 0, MapLand.RES, MapLand.RES), MapLand.WET_GROUND if wet else MapLand.DRY_GROUND)
		draw_rect(_r(M.play, k), MapLand.WET_WALK if wet else MapLand.DRY_WALK)
		if wet:                     # a few lighter patches on the water
			var g := float(MapLand.RES) / 616.0     # the circles were measured on a map of 616 pixels
			for i in 46:
				var p := Vector2(float((i * 7919) % 997) / 997.0, float((i * 104729) % 991) / 991.0) * MapLand.RES
				draw_circle(p, (8.0 + float((i * 31) % 20)) * g, Color8(110, 160, 170, 56))
		if pools:                   # one rectangle per run of wet cells in a row
			var cs := WorldMap.WET_CELL * k
			var n := WorldMap.WET_COLS
			for r in n:
				var c0 := -1
				for q in n + 1:
					var on := q < n and M.wet[r * n + q] > 0
					if on and c0 < 0:
						c0 = q
					elif not on and c0 >= 0:
						draw_rect(Rect2(c0 * cs, r * cs, (q - c0) * cs, cs), MapLand.WET_WALK)
						c0 = -1
		var G: Dictionary = M.data.get("gen", {})
		for e in G.get("paths", []):    # the paths of a generated map
			draw_line(Vector2(e[0], e[1]) * k, Vector2(e[2], e[3]) * k, MapLand.WET_PATH if wet else MapLand.DRY_PATH, maxf(1.5, float(e[4]) * k * 0.8))
		draw_rect(_r(M.hall, k), MapLand.HALL)
		for b in M.boxes:           # walls of the plan and the closed gates
			draw_rect(Rect2((b[0] - b[2]) * k, (b[1] - b[3]) * k, maxf(1.0, 2.0 * b[2] * k), maxf(1.0, 2.0 * b[3] * k)), MapLand.WALL)
		for i in M.plan_circles:
			var c: Array = M.circles[i]
			draw_circle(Vector2(c[0], c[1]) * k, maxf(1.5, c[2] * k), MapLand.WALL)
		draw_rect(Rect2(1, 1, MapLand.RES - 2, MapLand.RES - 2), MapLand.RIM, false, 2.0)
	func _r(r: Rect2, k: float) -> Rect2:
		return Rect2(r.position * k, r.size * k)

func setup(s: Sim) -> void:
	sim = s
	size = Vector2i(RES, RES)
	disable_3d = true
	transparent_bg = false
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	painter.sim = s
	painter.size = Vector2(RES, RES)
	painter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(painter)

## The picture of the land; drawn again when the world or its walls changed.
func tex() -> Texture2D:
	var tag := "%s_%d_%d" % [sim.map.world, sim.map.boxes.size(), sim.map.get_instance_id()]   # a new map per stage
	if tag != _tag:
		_tag = tag
		painter.queue_redraw()
		render_target_update_mode = SubViewport.UPDATE_ONCE
	return get_texture()

## The unexplored cells as a picture of one pixel each (dark, see-through where she has been), for both maps.
static func fog_image(P: Places, col: Color) -> Image:
	var img := Image.create(maxi(1, P.cols), maxi(1, P.rows), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for r in P.rows:
		for c in P.cols:
			if P.explored[r * P.cols + c] == 0:
				img.set_pixel(c, r, col)
	return img

## The main goal of the level (world_map_goal): the boss place once the level closes, else the boss that lives.
static func goal(s: Sim) -> Dictionary:
	if s.course.active() and s.map.hall.has_area():
		var c := s.map.hall.get_center()
		return {"x": c.x, "y": c.y, "label": s.course.text("place")}
	var b := s.bosses.lead()
	if not b.is_empty():
		return {"x": b["x"], "y": b["y"], "label": "Boss"}
	return {}

## One icon of the maps at x, y (world_map_icon), s its size; the guardian is the sign of its world.
static func icon(ci: CanvasItem, kind: String, x: float, y: float, s: float, world: String = "schrein") -> void:
	match kind:
		"chest":
			_box(ci, x - 7 * s, y - 5 * s, x + 7 * s, y + 5 * s, Color8(120, 70, 30))
			_box(ci, x - 7 * s, y - 5 * s, x + 7 * s, y - 2 * s, Color8(230, 180, 70))
			_box(ci, x - 1 * s, y - 3 * s, x + 1 * s, y + 1 * s, Color8(230, 180, 70))
		"ruin":
			var g := Color8(120, 124, 130)
			_box(ci, x - 8 * s, y - 6 * s, x - 4 * s, y + 6 * s, g)
			_box(ci, x + 4 * s, y - 6 * s, x + 8 * s, y + 6 * s, g)
			_box(ci, x - 8 * s, y - 8 * s, x + 8 * s, y - 5 * s, g)
			_box(ci, x - 3 * s, y - 4 * s, x + 3 * s, y + 6 * s, Color8(70, 72, 80))
		"guard":
			var big := s >= 0.75
			var t := Ui.pix("guardian_map%d_%s" % [16 if big else 12, "wald" if world == "wald" else "schrein"])
			var n := maxf(1.0, roundf(s))
			var sz := Vector2(t.get_width(), t.get_height()) * n
			ci.draw_texture_rect(t, Rect2((Vector2(x, y) - sz * 0.5).round(), sz), false)
		"altar":
			_box(ci, x - 7 * s, y - 4 * s, x + 7 * s, y + 5 * s, Color8(110, 116, 126))
			_box(ci, x - 2 * s, y - 9 * s, x + 2 * s, y - 5 * s, Color8(170, 220, 255))
		"spring":
			ci.draw_colored_polygon(_ellipse(x, y, 8 * s, 5 * s), Color8(80, 140, 200))
			var e := _ellipse(x, y, 4 * s, 2 * s)
			e.append(e[0])
			ci.draw_polyline(e, Color8(190, 230, 255), maxf(1.0, s), true)
		"shrine":
			_diamond(ci, x, y, 6 * s, 9 * s, Color8(200, 150, 255))
		"camp":
			_box(ci, x - 7 * s, y - 5 * s, x + 7 * s, y + 5 * s, Color8(150, 104, 60))
			_box(ci, x - 2 * s, y - 2 * s, x + 2 * s, y + 2 * s, Color8(255, 170, 80))
		"goal":
			_diamond(ci, x, y, 11 * s, 11 * s, Color8(40, 30, 10))
			_diamond(ci, x, y, 9 * s, 9 * s, Color8(250, 200, 40))
			_box(ci, x - 1 * s, y - 5 * s, x + 1 * s, y + 1 * s, Color.BLACK)
			_box(ci, x - 1 * s, y + 3 * s, x + 1 * s, y + 5 * s, Color.BLACK)
		"player":
			ci.draw_circle(Vector2(x, y), 7 * s, Color8(250, 250, 255))
			ci.draw_circle(Vector2(x, y), 5 * s, Color8(60, 140, 240))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(x - 5 * s, y + 7 * s), Vector2(x + 5 * s, y + 7 * s), Vector2(x, y + 14 * s)]), Color8(60, 140, 240))
		"marker":                       # the small pin of the first colour, its foot under the middle of the row
			marker(ci, {"col": 0, "t0": -100000}, x, y + 11.0, 0, true)
		"fog":
			_box(ci, x - 7 * s, y - 5 * s, x + 7 * s, y + 5 * s, Color("2A303C"))
			ci.draw_rect(Rect2(x - 7 * s, y - 5 * s, 14 * s, 10 * s), Color("4A5366"), false, 1.0)
		# the events of a generated map (K73): arena (ring), wave circle (rings), the way down (arch); grey when done
		"arena", "arena_done":
			var on := kind == "arena"
			ci.draw_circle(Vector2(x, y), 8 * s, Color8(150, 56, 44) if on else Color8(120, 116, 110))
			ci.draw_circle(Vector2(x, y), 4 * s, Color8(250, 206, 140) if on else Color8(190, 186, 176))
		"wave", "wave_done":
			var on := kind == "wave"
			ci.draw_circle(Vector2(x, y), 8 * s, Color8(48, 140, 166) if on else Color8(120, 126, 130))
			var inner := Color8(190, 236, 246) if on else Color8(196, 200, 204)
			ci.draw_arc(Vector2(x, y), 5 * s, 0.0, TAU, 24, inner, maxf(1.0, s), true)
			ci.draw_circle(Vector2(x, y), 2 * s, inner)
		"portal", "portal_open":
			_box(ci, x - 7 * s, y - 9 * s, x + 7 * s, y + 7 * s, Color8(110, 72, 160))
			_box(ci, x - 4 * s, y - 5 * s, x + 4 * s, y + 7 * s, Color8(220, 190, 255) if kind == "portal_open" else Color8(34, 24, 44))

## The events of a generated map she has found, and the way down (mev_map_icons): at ox + x * k, oy + y * k.
static func event_icons(ci: CanvasItem, s: Sim, ox: float, oy: float, k: float, sz: float) -> void:
	var M := s.mev
	if not M.on:
		return
	for e in M.list:
		if e["found"]:
			var done: bool = e["state"] == "done" or e["state"] == "sealed"
			var kind: String = ("arena_done" if done else "arena") if e["kind"] == "arena" else ("wave_done" if e["state"] == "done" else "wave")
			icon(ci, kind, ox + float(e["x"]) * k, oy + float(e["y"]) * k, sz)
	var P: Dictionary = M.portal
	if not P.is_empty() and P.get("found", false):
		icon(ci, "portal_open" if M.portal_open else "portal", ox + float(P["x"]) * k, oy + float(P["y"]) * k, sz)

## A marker with its foot at x, y (map_marker_draw): the setting in its first pictures, then the still pin; mini the
## small one of the minimap. Pixel pictures at two screen pixels each.
static func marker(ci: CanvasItem, m: Dictionary, x: float, y: float, now_ms: int, mini: bool = false) -> void:
	var col := int(m["col"])
	var t: Texture2D
	var o := Vector2(5, 11) if mini else Vector2(11, 21)
	if mini:
		t = Ui.pix("marker_mini_%d" % col)
	else:
		var f := int((now_ms - int(m["t0"])) / MapMarkers.SET_MS)
		t = Ui.pix("marker_set_%d" % (col * 4 + f)) if f >= 0 and f < 4 else Ui.pix("marker_%d" % col)
	var sz := Vector2(t.get_width(), t.get_height()) * 2.0
	ci.draw_texture_rect(t, Rect2((Vector2(x, y) - o * 2.0).round(), sz), false)

static func _box(ci: CanvasItem, x0: float, y0: float, x1: float, y1: float, col: Color) -> void:
	ci.draw_rect(Rect2(x0, y0, x1 - x0, y1 - y0), col)

static func _diamond(ci: CanvasItem, x: float, y: float, hw: float, hh: float, col: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array([Vector2(x, y - hh), Vector2(x + hw, y), Vector2(x, y + hh), Vector2(x - hw, y)]), col)

static func _ellipse(x: float, y: float, rx: float, ry: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 24:
		var a := i * TAU / 24.0
		p.append(Vector2(x + cos(a) * rx, y + sin(a) * ry))
	return p
