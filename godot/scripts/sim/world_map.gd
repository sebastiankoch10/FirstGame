class_name WorldMap
extends RefCounted
## Ground plan of the running piece of world: what blocks the way, where the dry hall lies, where one may walk.
## Read from the generated stage file (tests/tools/godot/import_assets.py); all values here are world units.

var play := Rect2()            # where hero and horde may be
var hall := Rect2()            # the dry, raised hall of the sanctuary
var hall_h := 0.0              # its floor height (world units)
var water_h := 0.0             # water level over the floor outside the hall (world units)
var start := Vector2()
var circles: Array = []        # [x, y, r]
var boxes: Array = []          # [cx, cy, half_w, half_h]
var gates: Array = []          # [x, y]: way points through walls (package 0: the south gate)
var data := {}

static func load_stage(path: String) -> WorldMap:
	var m := WorldMap.new()
	var f := FileAccess.open(path, FileAccess.READ)
	m.data = JSON.parse_string(f.get_as_text())
	var d: Dictionary = m.data
	m.play = _rect(d["play"])
	m.hall = _rect(d["hall"])
	m.hall_h = float(d["hall_height"]) * U.UNITS_PER_M
	m.water_h = float(d["water"]) * U.UNITS_PER_M
	m.start = U.m_to_u(d["start"][0], d["start"][1])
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
	for g in d.get("gates", []):
		var gp := U.m_to_u(g[0], g[1])
		m.gates.append([gp.x, gp.y])
	return m

static func _rect(r: Array) -> Rect2:
	var a := U.m_to_u(r[0], r[3])
	var b := U.m_to_u(r[2], r[1])
	return Rect2(a, b - a)

func is_dry(x: float, y: float) -> bool:
	return hall.has_point(Vector2(x, y))

func floor_h(x: float, y: float) -> float:
	return hall_h if is_dry(x, y) else 0.0

## Pushes a body of radius r out of everything that blocks and keeps it inside the play area.
func resolve(x: float, y: float, r: float) -> Vector2:
	for c in circles:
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
	for b in boxes:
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

## Does something that blocks lie within r of the point? (a shot ends there)
func blocked(x: float, y: float, r: float) -> bool:
	for c in circles:
		var dx: float = x - c[0]
		var dy: float = y - c[1]
		var rr: float = c[2] + r
		if dx * dx + dy * dy < rr * rr:
			return true
	for b in boxes:
		var px: float = clampf(x, b[0] - b[2], b[0] + b[2])
		var py: float = clampf(y, b[1] - b[3], b[1] + b[3])
		if (x - px) * (x - px) + (y - py) * (y - py) < r * r:
			return true
	return false

## Is the straight way between two points free of walls? (boxes only; pillars are walked around by the push)
func line_free(x1: float, y1: float, x2: float, y2: float) -> bool:
	for b in boxes:
		if _seg_box(x1, y1, x2, y2, b):
			return false
	return true

func _seg_box(x1: float, y1: float, x2: float, y2: float, b: Array) -> bool:
	var t0 := 0.0
	var t1 := 1.0
	var d := [x2 - x1, y2 - y1]
	var lo := [b[0] - b[2] - x1, b[1] - b[3] - y1]
	var hi := [b[0] + b[2] - x1, b[1] + b[3] - y1]
	for i in 2:
		if absf(d[i]) < 0.0001:
			if lo[i] > 0.0 or hi[i] < 0.0:
				return false
		else:
			var a: float = lo[i] / d[i]
			var c: float = hi[i] / d[i]
			if a > c:
				var t := a
				a = c
				c = t
			t0 = maxf(t0, a)
			t1 = minf(t1, c)
			if t0 > t1:
				return false
	return true
