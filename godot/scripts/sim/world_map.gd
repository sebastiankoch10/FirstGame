class_name WorldMap
extends RefCounted
## Ground plan of the level: what blocks the way, where the boss place lies, where one may walk, where water stands.
## Read from the generated stage file of its world (tests/tools/godot/import_assets.py); all values here are world units.
## Water: everything outside the raised hall (the Versunkener Tempel), the cells of the world's water map (the brook of
## the forest, the basin of the temple; water_grid.bin of the GameMaker version), or none (the Burg Nebelgrat).

const CELL := 96.0             # cells of the index over the obstacles
const REACH := 44.0            # an obstacle is listed in every cell it may touch a body of up to this radius in
const WET_CELL := 16.0
const WET_COLS := 256

var play := Rect2()            # where hero and horde may be
var hall := Rect2()            # the boss place (bossarena): the dry, raised hall of the sanctuary, the clearing, the court
var hall_h := 0.0              # its floor height (world units)
var water_h := 0.0             # water level over the floor where water stands (world units)
var world := ""                # key of the world (wald, tempel, schrein, nebelgrat)
var wet_all := false           # water everywhere outside the hall
var wet := PackedByteArray()   # else per cell of WET_CELL units: 1 where most of the cell is water (empty: no water)
var start := Vector2()
var boss := Vector2()          # the boss point of the hall (w3_level().boss): where the hydra's pool lies
var miniboss := Vector2()
var circles: Array = []        # [x, y, r]
var plan_circles := 0          # the first ones are those of the floor plan (the maps draw only these)
var boxes: Array = []          # [cx, cy, half_w, half_h]
var gates: Array = []          # [x, y]: the gates of the hall (floor plan "tore")
var gate_side: Array[int] = [] # 0 west, 1 east, 2 north, 3 south (dwp_prepare_fixed)
var gate_w: Array[float] = []  # width of the opening (world units)
var front := Rect2()           # the piece on the north side of the hall that reaches the rim (boss_schaustueck: the
                               # outer gate of the forest, the descent of the temple, the keep of the castle)
var data := {}
var relief := PackedFloat32Array() # height of the ground on a generated map (MapRelief), for the eye alone; empty: flat
var _cols := 0
var _rows := 0
var _cells: Array = []         # per cell: PackedInt32Array of obstacle numbers (circles first, boxes from 10000)

static func load_stage(path: String) -> WorldMap:
	var f := FileAccess.open(path, FileAccess.READ)
	return from_data(JSON.parse_string(f.get_as_text()))

## The level of a stage: a floor plan of the stage file of a world (metres), or a generated map whose floor plan is in
## world units already ("map", MapGen).
static func from_data(d: Dictionary) -> WorldMap:
	var m := WorldMap.new()
	m.data = d
	if d.has("map"):
		m._from_plan(d["map"])
		return m
	U.size = 4096.0
	m.play = _rect(d["play"])
	m.hall = _rect(d["hall"])
	m.hall_h = float(d["hall_height"]) * U.UNITS_PER_M
	m.water_h = float(d["water"]) * U.UNITS_PER_M
	m.world = String(d.get("world", "schrein"))
	var wv = d.get("wet")
	if wv is String:
		m.wet_all = wv == "all"
	elif wv is Dictionary:
		m.wet = Marshalls.base64_to_raw(String(wv["b64"]))
	m.start = U.m_to_u(d["start"][0], d["start"][1])
	var bp: Array = d.get("boss", [0.0, 0.0])
	var mp: Array = d.get("miniboss", [0.0, 0.0])
	m.boss = U.m_to_u(bp[0], bp[1])
	m.miniboss = U.m_to_u(mp[0], mp[1])
	for b in d["blocks"]:
		var c := U.m_to_u(b["mitte"][0], b["mitte"][1])
		if b["form"] == "kreis":
			m.circles.append([c.x, c.y, float(b["radius"]) * U.UNITS_PER_M])
		else:
			var w := float(b["masse"][0]) * U.UNITS_PER_M
			var h := float(b["masse"][1]) * U.UNITS_PER_M
			if absf(fposmod(float(b.get("drehung", 0)), 180.0) - 90.0) < 1.0:
				var t := w
				w = h
				h = t
			m.boxes.append([c.x, c.y, w * 0.5, h * 0.5])
			if b["id"] == "boss_schaustueck":
				m.front = Rect2(c.x - w * 0.5, c.y - h * 0.5, w, h)
	var info: Array = d.get("gate_info", [])
	var gs: Array = d.get("gates", [])
	for i in gs.size():
		var gp := U.m_to_u(gs[i][0], gs[i][1])
		m.gates.append([gp.x, gp.y])
		var gi: Dictionary = info[i] if i < info.size() else {}
		m.gate_side.append({"W": 0, "O": 1, "N": 2, "S": 3}.get(String(gi.get("richtung", "S")), 3))
		m.gate_w.append(float(gi.get("breite", 6.0)) * U.UNITS_PER_M)
	m.plan_circles = m.circles.size()
	m._index()
	return m

func _from_plan(P: Dictionary) -> void:
	U.size = float(P["size"])
	world = String(data.get("world", "schrein"))
	var pr: Array = P["play"]
	play = Rect2(pr[0], pr[1], pr[2] - pr[0], pr[3] - pr[1])
	var h: Array = P["hall"]
	hall = Rect2(h[0], h[1], h[2], h[3])
	var fr: Array = P["front"]
	front = Rect2(fr[0], fr[1], fr[2], fr[3]) if fr.size() == 4 else Rect2()
	hall_h = float(P["hall_h"])
	water_h = float(P["water_h"])
	wet_all = bool(P["wet_all"])
	start = Vector2(P["start"][0], P["start"][1])
	boss = Vector2(P["boss"][0], P["boss"][1])
	miniboss = Vector2(P["miniboss"][0], P["miniboss"][1])
	circles = (P["circles"] as Array).duplicate(true)
	boxes = (P["boxes"] as Array).duplicate(true)
	gates = (P["gates"] as Array).duplicate(true)
	gate_side.assign(P["gate_side"])
	gate_w.assign(P["gate_w"])
	plan_circles = circles.size()
	relief = (P.get("relief", {}) as Dictionary).get("h", PackedFloat32Array())
	_index()

static func _rect(r: Array) -> Rect2:
	var a := U.m_to_u(r[0], r[3])
	var b := U.m_to_u(r[2], r[1])
	return Rect2(a, b - a)

var cols := 0
var busy := PackedByteArray()        # per cell of the index: 1 if something that blocks may touch a body there
var open3 := PackedByteArray()       # 1 if the cell and the eight around it are free

func _index() -> void:
	_cols = int(ceilf(U.size / CELL))
	_rows = _cols
	_cells.resize(_cols * _rows)
	for i in _cells.size():
		_cells[i] = PackedInt32Array()
	for n in circles.size():
		var c: Array = circles[n]
		_list(n, c[0] - c[2], c[1] - c[2], c[0] + c[2], c[1] + c[2])
	for n in boxes.size():
		var b: Array = boxes[n]
		_list(10000 + n, b[0] - b[2], b[1] - b[3], b[0] + b[2], b[1] + b[3])
	_mark_open()

## After the index: which cells hold nothing that blocks (busy 0), and which have only such cells around them (open3 1).
## The horde asks these before it tests walls, so on open ground no test runs.
func _mark_open() -> void:
	cols = _cols
	busy.resize(_cells.size())
	open3.resize(_cells.size())
	for i in _cells.size():
		busy[i] = 0 if _cells[i].is_empty() else 1
	for cy in _rows:
		for cx in _cols:
			var free := 1
			for j in range(maxi(0, cy - 1), mini(_rows, cy + 2)):
				for i in range(maxi(0, cx - 1), mini(_cols, cx + 2)):
					if busy[j * _cols + i] == 1:
						free = 0
			open3[cy * _cols + cx] = free

## A wall added while the level runs (a gate of the boss place shuts, w3_gate_close): it blocks feet and the horde.
func add_box(r: Rect2) -> void:
	var n := boxes.size()
	boxes.append([r.get_center().x, r.get_center().y, r.size.x * 0.5, r.size.y * 0.5])
	_list(10000 + n, r.position.x, r.position.y, r.end.x, r.end.y)
	_mark_open()

## A wall that was added goes again (the gates of the boss place open): the index is built anew.
func remove_box(r: Rect2) -> void:
	for n in range(boxes.size() - 1, -1, -1):
		var b: Array = boxes[n]
		if is_equal_approx(b[0], r.get_center().x) and is_equal_approx(b[1], r.get_center().y) and is_equal_approx(b[2], r.size.x * 0.5) and is_equal_approx(b[3], r.size.y * 0.5):
			boxes.remove_at(n)
			break
	_index()

## Round islands that block feet, added while the level runs (the pieces of the places of a run, w3_block_add).
func add_circles(list: Array) -> void:
	for c in list:
		var n := circles.size()
		circles.append(c)
		_list(n, c[0] - c[2], c[1] - c[2], c[0] + c[2], c[1] + c[2])
	_mark_open()

## Islands added while the level runs go again (the door of an arena opens, MapEvents): the index is built anew.
func remove_circles(list: Array) -> void:
	for c in list:
		for n in range(circles.size() - 1, plan_circles - 1, -1):
			var e: Array = circles[n]
			if is_equal_approx(e[0], c[0]) and is_equal_approx(e[1], c[1]) and is_equal_approx(e[2], c[2]):
				circles.remove_at(n)
				break
	_index()

## Does something that blocks lie within r of the point, or the edge of the play area (w3_blocked with a pad)? Any
## radius, for rare questions (where the places of a run may lie).
func blocked_wide(x: float, y: float, r: float) -> bool:
	if x < play.position.x + r or y < play.position.y + r or x > play.end.x - r or y > play.end.y - r:
		return true
	for cy in range(maxi(0, int(floorf((y - r) / CELL))), mini(_rows - 1, int(floorf((y + r) / CELL))) + 1):
		for cx in range(maxi(0, int(floorf((x - r) / CELL))), mini(_cols - 1, int(floorf((x + r) / CELL))) + 1):
			for n in _cells[cy * _cols + cx]:
				if n < 10000:
					var c: Array = circles[n]
					var rr: float = c[2] + r
					if (x - c[0]) * (x - c[0]) + (y - c[1]) * (y - c[1]) < rr * rr:
						return true
				else:
					var b: Array = boxes[n - 10000]
					var px: float = clampf(x, b[0] - b[2], b[0] + b[2])
					var py: float = clampf(y, b[1] - b[3], b[1] + b[3])
					if (x - px) * (x - px) + (y - py) * (y - py) < r * r:
						return true
	return false

func _list(n: int, x0: float, y0: float, x1: float, y1: float) -> void:
	for cy in range(maxi(0, int(floorf((y0 - REACH) / CELL))), mini(_rows - 1, int(floorf((y1 + REACH) / CELL))) + 1):
		for cx in range(maxi(0, int(floorf((x0 - REACH) / CELL))), mini(_cols - 1, int(floorf((x1 + REACH) / CELL))) + 1):
			_cells[cy * _cols + cx].append(n)

func _near(x: float, y: float) -> PackedInt32Array:
	var cx := clampi(int(x / CELL), 0, _cols - 1)
	var cy := clampi(int(y / CELL), 0, _rows - 1)
	return _cells[cy * _cols + cx]

func is_dry(x: float, y: float) -> bool:
	if wet_all:                                      # the backs of its islands rise out of the water
		return hall.has_point(Vector2(x, y)) or (not relief.is_empty() and MapRelief.at(relief, x, y) > water_h)
	if wet.is_empty():
		return true
	var cx := clampi(int(x / WET_CELL), 0, WET_COLS - 1)
	var cy := clampi(int(y / WET_CELL), 0, WET_COLS - 1)
	return wet[cy * WET_COLS + cx] == 0

func floor_h(x: float, y: float) -> float:
	if hall.has_point(Vector2(x, y)):
		return hall_h
	return 0.0 if relief.is_empty() else MapRelief.at(relief, x, y)

## Height of what a thing lies on (world units): the water's surface where water stands, else the floor.
func surface_h(x: float, y: float) -> float:
	if is_dry(x, y):
		return floor_h(x, y)
	return water_h if wet_all else floor_h(x, y) + water_h

## Pushes a body of radius r (at most REACH) out of everything that blocks and keeps it inside the play area.
func resolve(x: float, y: float, r: float) -> Vector2:
	for n in _near(x, y):
		if n < 10000:
			var c: Array = circles[n]
			var dx: float = x - c[0]
			var dy: float = y - c[1]
			var rr: float = c[2] + r
			var d2 := dx * dx + dy * dy
			if d2 < rr * rr:
				var d := sqrt(d2)
				if d < 0.001:
					dx = 1.0
					dy = 0.0
					d = 1.0
				x = c[0] + dx / d * rr
				y = c[1] + dy / d * rr
		else:
			var b: Array = boxes[n - 10000]
			var px: float = clampf(x, b[0] - b[2], b[0] + b[2])
			var py: float = clampf(y, b[1] - b[3], b[1] + b[3])
			var dx2 := x - px
			var dy2 := y - py
			var d2b := dx2 * dx2 + dy2 * dy2
			if d2b < r * r:
				if d2b > 0.0001:
					var d3 := sqrt(d2b)
					x = px + dx2 / d3 * r
					y = py + dy2 / d3 * r
				else:
					# inside the box: out through the nearest side
					var left: float = x - (b[0] - b[2])
					var right: float = (b[0] + b[2]) - x
					var top: float = y - (b[1] - b[3])
					var bottom: float = (b[1] + b[3]) - y
					var mn: float = minf(minf(left, right), minf(top, bottom))
					if mn == left:
						x = b[0] - b[2] - r
					elif mn == right:
						x = b[0] + b[2] + r
					elif mn == top:
						y = b[1] - b[3] - r
					else:
						y = b[1] + b[3] + r
	x = clampf(x, play.position.x + r, play.end.x - r)
	y = clampf(y, play.position.y + r, play.end.y - r)
	return Vector2(x, y)

## Does something that blocks lie within r (at most REACH) of the point? (a shot ends there, nobody spawns there)
func blocked(x: float, y: float, r: float) -> bool:
	for n in _near(x, y):
		if n < 10000:
			var c: Array = circles[n]
			var dx: float = x - c[0]
			var dy: float = y - c[1]
			var rr: float = c[2] + r
			if dx * dx + dy * dy < rr * rr:
				return true
		else:
			var b: Array = boxes[n - 10000]
			var px: float = clampf(x, b[0] - b[2], b[0] + b[2])
			var py: float = clampf(y, b[1] - b[3], b[1] + b[3])
			if (x - px) * (x - px) + (y - py) * (y - py) < r * r:
				return true
	return false

## A place where an enemy may appear: inside the play area and free of obstacles (horde_point_ok).
func spawn_ok(x: float, y: float) -> bool:
	return x > play.position.x + 24.0 and y > play.position.y + 24.0 and x < play.end.x - 24.0 and y < play.end.y - 24.0 \
		and not blocked(x, y - 6.0, 12.0)
