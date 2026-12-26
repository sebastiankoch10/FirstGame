class_name MapLand
extends SubViewport
## What the map of a run knows (user 26.12.2026: an outline as in Path of Exile, mist over what she has not seen): the
## edge of the walkable ground as a soft field that map_outline.gdshader draws its line along, the cells she has seen
## with the mist lifting slowly, the openings from square to square with the way to the next stage, and the signs of all
## that lies there. MapOverlay (Tab) and the minimap (Hud) draw from it; both look at the land as the camera does.

const RES := 1024
const SQUASH := 0.788             # the camera looks down at 52 degrees: the depth of the ground, shortened
const SOLID_R := 60.0             # smaller pillars and trunks leave no mark on the outline
const LIFT := 0.7                 # seconds the mist needs to lift from a cell
const HEM := 4                    # cells the drifting mist reaches past what she has seen
const WILD := {"wald": 0.016, "schrein": 0.006, "glaswueste": 0.012}      # how far the edge bends (of the land): woods, shores, dunes
const FIELD := preload("res://shaders/map_field.gdshader")
const OUTLINE := preload("res://shaders/map_outline.gdshader")
const GATE_COL := Color("FFD27A")
const WAY_COL := Color("C48BFF")
const BOSS_COL := Color("FF8A5C")
const NAMES := {"chest": "Truhe", "ruin": "Ruine", "guard": "Elite-Wache", "altar": "Altar", "spring": "Quelle", "shrine": "Schrein", "camp": "Lager",
	"arena": "Arena", "wave": "Wellenkreis"}

var sim: Sim
var plan := SubViewport.new()
var painter := Painter.new()
var soft := ColorRect.new()
var seen_tex: ImageTexture
var cells := Vector2i(1, 1)
var gates: Array = []             # what gates_of last said, for both maps
var _tag := ""
var _known := PackedByteArray()   # the cells as the game last had them
var _shown := PackedFloat32Array()   # two a cell: seen, near something seen; what the picture shows
var _want := PackedFloat32Array()
var _live := {}                   # cells on their way there
var _gate_t := 0.0

## Where a map is drawn: the point of the land at in the middle mid, k picture points a unit.
class Look:
	var mid := Vector2.ZERO
	var at := Vector2.ZERO
	var k := 0.2
	func _init(m: Vector2, a: Vector2, scale: float) -> void:
		mid = m
		at = a
		k = scale
	func pos(x: float, y: float) -> Vector2:
		return mid + Vector2((x - at.x) * k, (y - at.y) * k * SQUASH)
	func land(p: Vector2) -> Vector2:
		return at + Vector2((p.x - mid.x) / k, (p.y - mid.y) / (k * SQUASH))

class Painter:
	extends Control
	var sim: Sim
	func _draw() -> void:
		draw_rect(Rect2(0, 0, RES, RES), Color.BLACK)
		if sim == null:
			return
		var M: WorldMap = sim.map
		var k := float(RES) / U.size
		draw_rect(Rect2(M.play.position * k, M.play.size * k), Color(1, 0, 0))
		var G: Dictionary = M.data.get("gen", {})
		for e in G.get("paths", []):
			draw_line(Vector2(e[0], e[1]) * k, Vector2(e[2], e[3]) * k, Color(1, 1, 0), maxf(2.0, float(e[4]) * k * 0.7))
		draw_rect(Rect2(M.hall.position * k, M.hall.size * k), Color(1, 0, 1))
		for b in M.boxes:
			draw_rect(Rect2((b[0] - b[2]) * k, (b[1] - b[3]) * k, maxf(3.0, 2.0 * b[2] * k), maxf(3.0, 2.0 * b[3] * k)), Color.BLACK)
		for i in M.plan_circles:
			var c: Array = M.circles[i]
			if float(c[2]) >= SOLID_R:
				draw_circle(Vector2(c[0], c[1]) * k, float(c[2]) * k, Color.BLACK)
		for e in G.get("events", []):              # the ring of an arena, its door left open (angles run the other way here)
			if e["kind"] == "arena":
				var half := deg_to_rad(float(e["half"]))
				var a := -deg_to_rad(float(e["door"]))
				draw_arc(Vector2(e["x"], e["y"]) * k, float(e["r"]) * k, a + half, a + TAU - half, 64, Color.BLACK, 80.0 * k)
		_shut_out(k)
	## What her feet never reach (behind the rim, the lagoon, between two walls) is no part of the outline.
	func _shut_out(k: float) -> void:
		var N: Nav = sim.nav
		var reach := MapLand.reach(N, sim.map.start)
		var s := Nav.CELL * k
		for r in N.rows:
			var from := -1
			for c in N.cols + 1:
				var dark := c < N.cols and _far(reach, N, c, r)
				if dark and from < 0:
					from = c
				elif not dark and from >= 0:
					draw_rect(Rect2(from * s, r * s, (c - from) * s, s), Color.BLACK)
					from = -1
	static func _far(reach: PackedByteArray, N: Nav, c: int, r: int) -> bool:
		for y in range(maxi(0, r - 1), mini(N.rows, r + 2)):
			for x in range(maxi(0, c - 1), mini(N.cols, c + 2)):
				if reach[y * N.cols + x] == 1:
					return false
		return true

func setup(s: Sim) -> void:
	sim = s
	size = Vector2i(RES, RES)
	disable_3d = true
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	plan.size = size
	plan.disable_3d = true
	plan.render_target_update_mode = SubViewport.UPDATE_DISABLED
	painter.sim = s
	painter.size = Vector2(RES, RES)
	plan.add_child(painter)
	add_child(plan)                    # inside this one: drawn first
	var m := ShaderMaterial.new()
	m.shader = FIELD
	m.set_shader_parameter("plan", plan.get_texture())
	soft.material = m
	soft.size = Vector2(RES, RES)
	add_child(soft)

## The cells of the walking grid her feet reach from the start.
static func reach(N: Nav, from: Vector2) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(N.cols * N.rows)
	var c0 := clampi(int(from.x / Nav.CELL), 0, N.cols - 1)
	var r0 := clampi(int(from.y / Nav.CELL), 0, N.rows - 1)
	var stack := PackedInt32Array([r0 * N.cols + c0])
	out[stack[0]] = 1
	while not stack.is_empty():
		var i := stack[stack.size() - 1]
		stack.remove_at(stack.size() - 1)
		var c := i % N.cols
		for n in [i - 1 if c > 0 else -1, i + 1 if c < N.cols - 1 else -1, i - N.cols, i + N.cols]:
			if n >= 0 and n < out.size() and out[n] == 0 and N.block[n] == 0:
				out[n] = 1
				stack.append(n)
	return out

func _process(dt: float) -> void:
	if sim == null:
		return
	var tag := "%d_%d" % [sim.map.boxes.size(), sim.map.get_instance_id()]   # a new map per stage, a gate that shuts
	if tag != _tag:
		var fresh := _tag.get_slice("_", 1) != tag.get_slice("_", 1)
		_tag = tag
		painter.queue_redraw()
		plan.render_target_update_mode = SubViewport.UPDATE_ONCE
		render_target_update_mode = SubViewport.UPDATE_ONCE
		if fresh:
			_known = PackedByteArray()
	_mist(dt)
	_gate_t -= dt
	if _gate_t <= 0.0:
		_gate_t = 0.25
		gates = gates_of(sim)

# ---------------------------------------------------------------- the mist

## The cells she has seen, each clearing over LIFT seconds; a run without places (the boss test) has no mist. Between
## two stages the places of the new one are not there yet: until then all of it is mist.
var _all := 255

func _mist(dt: float) -> void:
	var P := sim.places
	var n := P.cols * P.rows
	if not P.placed or n == 0:
		var all := 0 if P.on else 255
		if seen_tex == null or cells != Vector2i(1, 1) or _all != all:
			cells = Vector2i(1, 1)
			_all = all
			_known = PackedByteArray()
			seen_tex = ImageTexture.create_from_image(Image.create_from_data(1, 1, false, Image.FORMAT_RG8, PackedByteArray([all, all])))
		return
	if P.explored != _known:
		var first := _known.size() != n
		if first:
			cells = Vector2i(P.cols, P.rows)
			_known.resize(n)
			_known.fill(0)
			_shown.resize(n * 2)
			_shown.fill(0.0)
			_want.resize(n * 2)
			_want.fill(0.0)
			_live.clear()
			seen_tex = null
		for i in n:
			if P.explored[i] != 0 and _known[i] == 0:
				_open(i)
		_known = P.explored.duplicate()
		if first:                      # the map of a run that goes on, or its first picture: no waiting
			_shown = _want.duplicate()
			_live.clear()
	elif _live.is_empty() and seen_tex != null:
		return
	var step := dt / LIFT
	for i in _live.keys():
		var j: int = i * 2
		_shown[j] = move_toward(_shown[j], _want[j], step)
		_shown[j + 1] = move_toward(_shown[j + 1], _want[j + 1], step)
		if _shown[j] == _want[j] and _shown[j + 1] == _want[j + 1]:
			_live.erase(i)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n * 2:
		data[i] = int(_shown[i] * 255.0)
	var img := Image.create_from_data(cells.x, cells.y, false, Image.FORMAT_RG8, data)
	if seen_tex == null:
		seen_tex = ImageTexture.create_from_image(img)
	else:
		seen_tex.update(img)

func _open(i: int) -> void:
	var c := i % cells.x
	@warning_ignore("integer_division")
	var r := i / cells.x
	_want[i * 2] = 1.0
	for y in range(maxi(0, r - HEM), mini(cells.y, r + HEM + 1)):
		for x in range(maxi(0, c - HEM), mini(cells.x, c + HEM + 1)):
			var j := y * cells.x + x
			var v := clampf(1.0 - (Vector2(x - c, y - r).length() - 0.5) / HEM, 0.0, 1.0)
			if v > _want[j * 2 + 1]:
				_want[j * 2 + 1] = v
				_live[j] = true
	_live[i] = true

# ---------------------------------------------------------------- the squares and their openings

static func square(x: float, y: float) -> int:
	return clampi(int(x / MapGen.Z), 0, 2) + 3 * clampi(int(y / MapGen.Z), 0, 2)

## The squares she has been in: a cell deeper inside than she sees from beyond its border is known only from within.
static func entered(s: Sim) -> Array[bool]:
	var out: Array[bool] = []
	out.resize(9)
	out.fill(false)
	out[square(s.hero.x, s.hero.y)] = true
	var P := s.places
	var deep := Places.REVEAL + 20.0
	for z in 9:
		var x0 := (z % 3) * MapGen.Z + deep
		@warning_ignore("integer_division")
		var y0 := (z / 3) * MapGen.Z + deep
		var w := MapGen.Z - 2.0 * deep
		for r in range(ceili(y0 / Places.CELL), mini(P.rows, floori((y0 + w) / Places.CELL))):
			for c in range(ceili(x0 / Places.CELL), mini(P.cols, floori((x0 + w) / Places.CELL))):
				if P.explored[r * P.cols + c] != 0:
					out[z] = true
	return out

## Where the way leads now: the boss place once the level closes, else the arch to the next stage; INF without one.
static func aim(s: Sim) -> Vector2:
	if s.course.active() and s.map.hall.has_area():
		return s.map.hall.get_center()
	if s.mev.on and not s.mev.portal.is_empty():
		return Vector2(s.mev.portal["x"], s.mev.portal["y"])
	return Vector2.INF

## The openings to show, {x, y, turn, way, here}: every one that leads from a square she knows into one she does not, and
## in each square she knows the one on the way to the exit (way true), so she never has to search for it; here: it is
## that of the square she stands in.
static func gates_of(s: Sim) -> Array:
	var D: Array = (s.map.data.get("gen", {}) as Dictionary).get("doors", [])
	var out: Array = []
	if D.is_empty() or not s.places.placed:
		return out
	var been := entered(s)
	var here := square(s.hero.x, s.hero.y)
	var to := aim(s)
	var next := _next_squares(D, square(to.x, to.y)) if to != Vector2.INF else {}
	for d in D:
		var vert: bool = d[2]
		var a := square(float(d[0]) - (10.0 if vert else 0.0), float(d[1]) - (0.0 if vert else 10.0))
		var b := a + (1 if vert else 3)
		var on: bool = been[a] and next.get(a, -1) == b          # the way leads through it from a to b
		var way: bool = on or (been[b] and next.get(b, -1) == a)
		if not way and been[a] == been[b]:
			continue
		var forth: bool = on if way else been[a]                 # from a to b: east or south
		out.append({"x": float(d[0]), "y": float(d[1]), "way": way, "here": way and here == (a if on else b), "turn": (PI * 0.5 if forth else -PI * 0.5) if vert else (PI if forth else 0.0)})
	return out

## For each square the next one on the shortest way to the square to through the openings; to itself has -1.
static func _next_squares(D: Array, to: int) -> Dictionary:
	var next := {to: -1}
	var q: Array[int] = [to]
	while not q.is_empty():
		var z: int = q.pop_front()
		for d in D:
			var vert: bool = d[2]
			var a := square(float(d[0]) - (10.0 if vert else 0.0), float(d[1]) - (0.0 if vert else 10.0))
			var b := a + (1 if vert else 3)
			var n := b if z == a else (a if z == b else -1)
			if n < 0 or next.has(n):
				continue
			next[n] = z
			q.append(n)
	return next

# ---------------------------------------------------------------- the signs

## The main goal of the level (world_map_goal): the boss place once the level closes, else the boss that lives.
static func goal(s: Sim) -> Dictionary:
	if s.course.active() and s.map.hall.has_area():
		var c := s.map.hall.get_center()
		return {"x": c.x, "y": c.y, "label": s.course.text("place")}
	var b := s.bosses.lead()
	if not b.is_empty():
		return {"x": b["x"], "y": b["y"], "label": "Boss"}
	return {}

## The picture of a place of the run or an event: whole and lit while it waits, another shape with a tick when it is
## done, a lock when it closed for good (from minute 24 no arena and no circle wakes).
static func sign_of(o: Dictionary, now: float = 0.0) -> String:
	var kind: String = o["kind"]
	if o.has("state"):
		if o["state"] == "done":
			return kind + "_done"
		return kind + "_shut" if o["state"] == "sealed" or (o["state"] == "idle" and now >= MapEvents.UNTIL) else kind
	return kind + "_done" if o["done"] else kind

## One sign with its middle at p, px picture points wide.
static func draw_sign(ci: CanvasItem, name: String, p: Vector2, px: float, col: Color = Color.WHITE, turn: float = 0.0) -> void:
	var r := Rect2(-px * 0.5, -px * 0.5, px, px)
	if turn == 0.0:
		r.position = (r.position + p).round()
		ci.draw_texture_rect(Ui.tex("map_" + name), r, false, col)
		return
	ci.draw_set_transform(p, turn)
	ci.draw_texture_rect(Ui.tex("map_" + name), r, false, col)
	ci.draw_set_transform(Vector2.ZERO)

## All signs of the map in look L, px the size of a place, inside box and off the boxes off; what matters most (the way
## to the exit, a boss, her marks) never leaves the box rim: from beyond it stands at its edge. t the clock.
func draw_signs(ci: CanvasItem, L: Look, px: float, box: Rect2, rim: Rect2, t: float, off: Array[Rect2] = []) -> void:
	var pulse := 0.5 + 0.5 * sin(t * 4.2)
	var far := box.grow(-px * 0.4)
	var near := rim.grow(-px * 0.4)
	_off = off
	for g in gates:
		var p := _to_rim(L.pos(g["x"], g["y"]), near, L.mid) if g["here"] else L.pos(g["x"], g["y"])
		if not _clear(p, far):
			continue
		var c := (BOSS_COL if sim.course.active() else WAY_COL) if g["way"] else GATE_COL
		draw_glow(ci, p, px * (1.0 + 0.25 * pulse), Color(c, 0.55 if g["way"] else 0.3))
		draw_sign(ci, "gate", p, px * (1.0 if g["here"] else 0.78), Color(c, 0.75 + 0.25 * pulse), g["turn"])
	var P := sim.places
	if P.placed:
		for done in [true, false]:               # what still waits lies on top
			for o in P.list:
				if o["found"] and bool(o["done"]) == done:
					_put(ci, sign_of(o), L.pos(o["x"], o["y"]), px * (0.86 if done else 1.0), far)
	if sim.mev.on:
		for e in sim.mev.list:
			if e["found"]:
				_put(ci, sign_of(e, sim.time), L.pos(e["x"], e["y"]), px * 1.12, far)
		var W: Dictionary = sim.mev.portal
		if way_known(sim) and not sim.course.active():
			_way(ci, _to_rim(L.pos(W["x"], W["y"]), near, L.mid), W, px, pulse)
	if P.placed and sim.course.enabled(sim) and sim.map.hall.has_area() and goal(sim).is_empty():      # the boss place, once she has seen it
		var h := sim.map.hall.get_center()
		if _seen(h):
			_put(ci, "boss", L.pos(h.x, h.y), px, far, Color(0.62, 0.62, 0.7, 0.85))
	for d in sim.gear.drops:
		_put(ci, "dot", L.pos(d["x"], d["y"]), px * 0.55, far, Gear.RARITY_COL[int(d["item"]["rarity"])])
	var g := goal(sim)
	if not g.is_empty():
		var p := _to_rim(L.pos(g["x"], g["y"]), near, L.mid)
		draw_glow(ci, p, px * (1.5 + 0.4 * pulse), Color(BOSS_COL, 0.55))
		draw_sign(ci, "boss", p, px * 1.2)
	for m in sim.markers.list:
		var p := _to_rim(L.pos(m["x"], m["y"]), near, L.mid)
		marker(ci, m, p.x, p.y, Time.get_ticks_msec(), px * 0.9)
	var hp := L.pos(sim.hero.x, sim.hero.y)
	var f := deg_to_rad(sim.hero.facing)
	draw_sign(ci, "hero", hp, px * 0.86, Color.WHITE, Vector2(cos(f), -sin(f) * SQUASH).angle() + PI * 0.5)

## The arch to the next stage stands on the map only once she has found it (user 26.12.2026: "weniger verraten"); until
## then the openings lead to its square.
static func way_known(s: Sim) -> bool:
	return s.mev.on and not s.mev.portal.is_empty() and bool(s.mev.portal["found"])

## Its light and its sign; it burns when it is open.
func _way(ci: CanvasItem, p: Vector2, W: Dictionary, px: float, pulse: float) -> void:
	var opened := sim.mev.portal_open
	draw_glow(ci, p, px * (3.0 if opened else 2.3) * (1.0 + 0.12 * pulse), Color(WAY_COL, 0.75 if opened else 0.5))
	draw_sign(ci, "way_open" if opened else "way", p, px * (1.3 if opened else 1.2), Color.WHITE)

func _put(ci: CanvasItem, name: String, p: Vector2, px: float, far: Rect2, col: Color = Color.WHITE) -> void:
	if _clear(p, far):
		draw_sign(ci, name, p, px, col)

var _off: Array[Rect2] = []

func _clear(p: Vector2, far: Rect2) -> bool:
	for r in _off:
		if r.has_point(p):
			return false
	return far.has_point(p)

func _seen(p: Vector2) -> bool:
	var P := sim.places
	var i := int(p.y / Places.CELL) * P.cols + int(p.x / Places.CELL)
	return i >= 0 and i < P.explored.size() and P.explored[i] != 0

## p itself, or where the line from her to p leaves the box; beside whatever covers the map there.
func _to_rim(p: Vector2, box: Rect2, from: Vector2) -> Vector2:
	if not box.has_point(p):
		var c := from.clamp(box.position + Vector2.ONE, box.end - Vector2.ONE)
		var d := p - c
		var far := Vector2(box.end.x if d.x > 0.0 else box.position.x, box.end.y if d.y > 0.0 else box.position.y) - c
		p = c + d * minf(far.x / d.x if d.x != 0.0 else INF, far.y / d.y if d.y != 0.0 else INF)
	for r in _off:
		if not r.has_point(p):
			continue
		var best := p
		var near := INF
		for q: Vector2 in [Vector2(r.position.x - 1.0, p.y), Vector2(r.end.x + 1.0, p.y), Vector2(p.x, r.position.y - 1.0), Vector2(p.x, r.end.y + 1.0)]:
			if box.grow(2.0).has_point(q) and q.distance_to(p) < near:
				near = q.distance_to(p)
				best = q
		p = best
	return p

static var _glow: GradientTexture2D

## A soft light round p, r its radius.
static func draw_glow(ci: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	if _glow == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.34), Color(1, 1, 1, 0.0)])
		_glow = GradientTexture2D.new()
		_glow.gradient = g
		_glow.fill = GradientTexture2D.FILL_RADIAL
		_glow.fill_from = Vector2(0.5, 0.5)
		_glow.fill_to = Vector2(1.0, 0.5)
		_glow.width = 128
		_glow.height = 128
	ci.draw_texture_rect(_glow, Rect2(p.x - r, p.y - r, r * 2.0, r * 2.0), false, col)

## A marker with its foot at x, y, px high: it drops in and settles when it is set.
static func marker(ci: CanvasItem, m: Dictionary, x: float, y: float, now_ms: int, px: float = 40.0) -> void:
	var t := clampf(float(now_ms - int(m["t0"])) / MapMarkers.SET_MS, 0.0, 1.0)
	var up := (1.0 - t) * (1.0 - t) * px * 0.9
	var s := px * (1.0 + 0.35 * sin(t * PI))
	draw_sign(ci, "pin", Vector2(x, y - s * 0.41 - up), s, Color(MapMarkers.COLS[int(m["col"])], clampf(t * 3.0, 0.0, 1.0)))

## The ground of a map: a rectangle with the outline and the mist, veil 1 for the minimap.
static func ground(veil: float) -> ColorRect:
	var r := ColorRect.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = OUTLINE
	m.set_shader_parameter("noise_tex", load("res://assets/fx/noise.png"))
	m.set_shader_parameter("veil", veil)
	m.set_shader_parameter("keep_off", PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]))
	r.material = m
	return r

## Tells a ground what to show: size in picture points, the look, the clock.
func lay(r: ColorRect, L: Look, t: float, strength: float = 1.0) -> void:
	var m: ShaderMaterial = r.material
	m.set_shader_parameter("field", get_texture())
	m.set_shader_parameter("seen", seen_tex)
	m.set_shader_parameter("seen_cells", Vector2(cells))
	m.set_shader_parameter("seen_span", Vector2.ONE if cells.x <= 1 else Vector2(U.size, U.size) / (Vector2(cells) * Places.CELL))
	m.set_shader_parameter("wild", float(WILD.get(sim.map.world, 0.0015)))
	m.set_shader_parameter("size_px", r.size)
	m.set_shader_parameter("middle", L.land(r.position + r.size * 0.5) / U.size)
	m.set_shader_parameter("per_px", Vector2(1.0 / (L.k * U.size), 1.0 / (L.k * SQUASH * U.size)))
	m.set_shader_parameter("clock", t)
	m.set_shader_parameter("strength", strength)
