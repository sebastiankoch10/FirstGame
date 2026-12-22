class_name Nav
extends RefCounted
## The way of the horde round walls (w3_nav of the GameMaker version): the hall of the temple has long walls with
## gates, so an enemy that walks straight at the hero would hang at the wall. The level keeps a field of steps toward
## the hero: breadth first from her cell over the free cells of a grid of 64 units, inside a window around her, spread
## over a few steps and only rebuilt when she enters another cell. An enemy still walks straight at her; only while
## the ground ahead is blocked it follows the field for a moment.

const CELL := 64.0
const REACH := 22              # cells around the hero that the field covers (enemies further away walk straight)
const BUDGET := 260            # cells per step while the field is rebuilt

var map: WorldMap
var cols := 0
var rows := 0
var block := PackedByteArray()
var dist := PackedInt32Array()
var work := PackedInt32Array()
var q := PackedInt32Array()
var qi := 0
var qn := 0
var busy := false
var pc := -1
var pr := -1
var oc := -1
var orow := -1
var dc := -1                   # the cell the finished field leads to
var dr := -1
var c0 := 0
var c1 := 0
var r0 := 0
var r1 := 0
var builds := 0

func _init(m: WorldMap) -> void:
	map = m
	cols = int(ceilf(U.WORLD_HALF * 2.0 / CELL))
	rows = cols
	block.resize(cols * rows)
	dist.resize(cols * rows)
	dist.fill(-1)
	q.resize(cols * rows)
	# a cell is closed when a foot with its margin cannot stand in its middle (walls are thinner than a cell: the
	# margin makes sure a wall always closes a row of cells)
	for r in rows:
		for c in cols:
			block[r * cols + c] = 1 if map.blocked((c + 0.5) * CELL, (r + 0.5) * CELL, 24.0) else 0

## A wall came in (a gate shut): its cells close, and the field is built anew.
func refresh(r: Rect2) -> void:
	for row in range(maxi(0, int(floorf((r.position.y - 24.0) / CELL))), mini(rows - 1, int(floorf((r.end.y + 24.0) / CELL))) + 1):
		for col in range(maxi(0, int(floorf((r.position.x - 24.0) / CELL))), mini(cols - 1, int(floorf((r.end.x + 24.0) / CELL))) + 1):
			block[row * cols + col] = 1 if map.blocked((col + 0.5) * CELL, (row + 0.5) * CELL, 24.0) else 0
	pc = -1
	pr = -1

func step(hx: float, hy: float) -> void:
	if not busy:
		var c := clampi(int(hx / CELL), 0, cols - 1)
		var r := clampi(int((hy - 6.0) / CELL), 0, rows - 1)
		if c == pc and r == pr:
			return
		pc = c
		pr = r
		oc = c
		orow = r
		c0 = maxi(0, c - REACH)
		c1 = mini(cols - 1, c + REACH)
		r0 = maxi(0, r - REACH)
		r1 = mini(rows - 1, r + REACH)
		work = PackedInt32Array()
		work.resize(cols * rows)
		work.fill(-1)
		work[r * cols + c] = 0
		q[0] = r * cols + c
		qi = 0
		qn = 1
		busy = true
	var left := BUDGET
	while qi < qn and left > 0:
		var k := q[qi]
		var c := k % cols
		@warning_ignore("integer_division")
		var r := k / cols
		var d := work[k] + 1
		qi += 1
		left -= 1
		if c > c0 and work[k - 1] < 0 and block[k - 1] == 0:
			work[k - 1] = d
			q[qn] = k - 1
			qn += 1
		if c < c1 and work[k + 1] < 0 and block[k + 1] == 0:
			work[k + 1] = d
			q[qn] = k + 1
			qn += 1
		if r > r0 and work[k - cols] < 0 and block[k - cols] == 0:
			work[k - cols] = d
			q[qn] = k - cols
			qn += 1
		if r < r1 and work[k + cols] < 0 and block[k + cols] == 0:
			work[k + cols] = d
			q[qn] = k + cols
			qn += 1
	if qi >= qn:
		dist = work
		dc = oc
		dr = orow
		busy = false
		builds += 1

## The direction an enemy at (ex, ey) takes toward the hero at (hx, hy). straight is the direct one; on says whether
## it followed the field at its last test. Returns the direction along the field, or -1 for "straight".
## Straight while no detour is needed (the field counts as many steps as there are cells between them) and the
## ground ahead is free. Once on the field an enemy stays on it until the line to the hero is free over the cells,
## so it never turns back into the wall it is walking round.
func dir(ex: float, ey: float, hx: float, hy: float, straight: float, on: bool) -> float:
	var c := clampi(int(ex / CELL), 0, cols - 1)
	var r := clampi(int((ey - 6.0) / CELL), 0, rows - 1)
	var own := dist[r * cols + c]
	if own == 0:
		return -1.0            # in the cell of the hero
	var direct := own < 0 or own <= absi(c - dc) + absi(r - dr)
	if direct and on and own > 0:
		var ay := ey - 6.0
		var by := hy - 6.0
		var n := int(ceilf(U.pdist(ex, ay, hx, by) / 32.0))
		var lc := c
		var lr := r
		for i in range(1, n):
			var t := float(i) / n
			var kc := clampi(int(lerpf(ex, hx, t) / CELL), 0, cols - 1)
			var kr := clampi(int(lerpf(ay, by, t) / CELL), 0, rows - 1)
			if kc == lc and kr == lr:
				continue
			# never across a corner
			if (block[kr * cols + kc] == 1 and dist[kr * cols + kc] != 0) or (kc != lc and kr != lr and (block[lr * cols + kc] == 1 or block[kr * cols + lc] == 1)):
				direct = false
				break
			lc = kc
			lr = kr
	if direct:
		# open ground all around: nothing can stand in the next two steps of the way
		if map.open3[clampi(int(ey / WorldMap.CELL), 0, map.cols - 1) * map.cols + clampi(int(ex / WorldMap.CELL), 0, map.cols - 1)] == 1:
			return -1.0
		var ax := ex + U.ldx(52.0, straight)
		var ay2 := ey - 6.0 + U.ldy(52.0, straight)
		if not map.blocked(ax, ay2, 12.0) and not map.blocked(ax + U.ldx(52.0, straight), ay2 + U.ldy(52.0, straight), 12.0):
			return -1.0
	var best := -1
	var bd := 1000000.0
	for j in range(-1, 2):
		for i in range(-1, 2):
			if i == 0 and j == 0:
				continue
			var cc := c + i
			var rr := r + j
			if cc < 0 or rr < 0 or cc >= cols or rr >= rows:
				continue
			var nn := rr * cols + cc
			var d := float(dist[nn])
			if d < 0.0:
				continue
			if i != 0 and j != 0:
				if block[r * cols + cc] == 1 or block[rr * cols + c] == 1:
					continue       # never across a corner
				d += 0.4
			if d < bd:
				bd = d
				best = nn
	if best < 0:
		return -1.0            # outside the field or walled in: straight on as before
	@warning_ignore("integer_division")
	return U.pdir(ex, ey - 6.0, (best % cols + 0.5) * CELL, (best / cols + 0.5) * CELL)
