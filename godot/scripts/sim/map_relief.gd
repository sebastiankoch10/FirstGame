class_name MapRelief
extends RefCounted
## The height of the ground of a generated map, for the eye alone (Weltregel WR1): the fight goes on reckoning on a flat
## plan, but figures, pieces, lights and what lies on the floor stand on this field (WorldMap.floor_h). A second field,
## the bed, is what the ground is drawn with: it follows the first and falls away where a ravine runs, so that a bridge
## keeps its height while the ground sinks under it.
## Both are grids over the map and its edge, read bilinearly. Heights are world units; the boss block stays flat.

const N := 257                 # nodes a side
const CELL := 36.0             # units between two nodes
const ORIGIN := -1152.0        # the first node lies this far outside the map: the drawn ground goes on past its rim
const FLAT_IN := 260.0         # round the boss block the field is flat this far
const FLAT_OUT := 760.0        # and has its full height from here on
const BLOCK_RISE := 120.0      # level zones: round the boss block they rise from 0 to their height within this
const RAMP_SIDE := 150.0       # beside an opening a ramp runs out into the bank this far

## h: PackedFloat32Array of what one walks on; bed: of the drawn ground. Empty for a world without a "relief" style.
static func build(g: MapGen) -> Dictionary:
	var R: Dictionary = g.st.get("relief", {})
	if R.is_empty():
		return {}
	var h := PackedFloat32Array()
	h.resize(N * N)
	match String(R["kind"]):
		"zones": _zones(g, R, h)
		"steps": _steps(g, R, h)
		"ridge":
			var rock := PackedFloat32Array()
			rock.resize(N * N)
			var both := MapRidge.relief(g, h, rock)
			return {"h": both[0], "bed": both[1]}
		"isles":
			var ground := PackedFloat32Array()
			ground.resize(N * N)
			var fields := MapIsles.relief(g, h, ground)
			return {"h": fields[0], "bed": fields[1]}
	var bed := h.duplicate()
	for e in g.ravines:
		_ravine(bed, e, float(R["ravine_depth"]), float(R["ravine_half"]))
	return {"h": h, "bed": bed}

static func at(h: PackedFloat32Array, x: float, y: float) -> float:
	var u := clampf((x - ORIGIN) / CELL, 0.0, N - 1.001)
	var v := clampf((y - ORIGIN) / CELL, 0.0, N - 1.001)
	var i := int(u)
	var j := int(v)
	var fx := u - i
	var fy := v - j
	var k := j * N + i
	return lerpf(lerpf(h[k], h[k + 1], fx), lerpf(h[k + N], h[k + N + 1], fx), fy)

## Slope of the field at a point (rise per unit to the east and to the south): what lies flat leans with it.
static func slope(h: PackedFloat32Array, x: float, y: float) -> Vector2:
	const D := 40.0
	return Vector2(at(h, x + D, y) - at(h, x - D, y), at(h, x, y + D) - at(h, x, y - D)) / (2.0 * D)

## Level zones on two heights (user 25.12.2026: no ground that rolls all the time): each of the nine squares is flat. Where
## a higher one meets a lower one the ground falls in a bank `bank` units to both sides of their line, under the row of
## trees where no foot stands; the way through an opening leads over a ramp, `ramp` units to both sides (beside the zone
## of the boss all of it on the other side). The zone of the boss lies on 0, the two ends of a bridge on one height.
static func _zones(g: MapGen, R: Dictionary, h: PackedFloat32Array) -> void:
	var step := float(R["step"])
	var bank := float(R["bank"])
	var ramp := float(R["ramp"])
	var tops := _tops(g)
	var to := PackedFloat32Array()             # where a node lies among the three zones of an axis: 0, 1, 2, between them on a bank
	for i in N:
		var p := ORIGIN + i * CELL
		to.append(smoothstep(MapGen.Z - bank, MapGen.Z + bank, p) + smoothstep(2.0 * MapGen.Z - bank, 2.0 * MapGen.Z + bank, p))
	for j in N:
		var r := mini(int(to[j]), 1)
		for i in N:
			var c := mini(int(to[i]), 1)
			var k := r * 3 + c
			h[j * N + i] = step * lerpf(lerpf(tops[k], tops[k + 1], to[i] - c), lerpf(tops[k + 3], tops[k + 4], to[i] - c), to[j] - r)
	for d in g.doors:
		var vert: bool = d[2]
		var line: float = d[0] if vert else d[1]
		var mid: float = d[1] if vert else d[0]
		var n := U.gm_round(line / MapGen.Z)
		var za := int(mid / MapGen.Z) * 3 + n - 1 if vert else (n - 1) * 3 + int(mid / MapGen.Z)
		var zb := za + 1 if vert else za + 3
		if tops[za] == tops[zb]:
			continue
		var from := line - ramp * (0.0 if za == g.bc else (2.0 if zb == g.bc else 1.0))
		var side := MapGen.DOOR * 0.5 + RAMP_SIDE
		var first := int((minf(from, line - bank) - ORIGIN) / CELL)     # the bank it takes the place of may begin before it
		var last := int((maxf(from + 2.0 * ramp, line + bank) - ORIGIN) / CELL) + 1
		for k in range(first, last + 1):
			var t := smoothstep(from, from + 2.0 * ramp, ORIGIN + k * CELL)
			for q in range(int((mid - side - ORIGIN) / CELL), int((mid + side - ORIGIN) / CELL) + 2):
				var w := 1.0 - smoothstep(MapGen.DOOR * 0.5, side, absf(ORIGIN + q * CELL - mid))
				var at_node := q * N + k if vert else k * N + q
				h[at_node] = lerpf(h[at_node], step * lerpf(tops[za], tops[zb], t), w)
	for j in N:                                # nothing of a bank reaches into the block of the boss
		var y := ORIGIN + j * CELL
		var by := maxf(maxf(g.block[1] - y, y - g.block[3]), 0.0)
		if by >= BLOCK_RISE:
			continue
		for i in N:
			var x := ORIGIN + i * CELL
			var bx := maxf(maxf(g.block[0] - x, x - g.block[2]), 0.0)
			if bx < BLOCK_RISE:
				h[j * N + i] *= smoothstep(0.0, BLOCK_RISE, sqrt(bx * bx + by * by))

## 0 or 1 for each of the nine zones: drawn, but alike for zones a bridge joins and 0 where the boss is.
static func _tops(g: MapGen) -> PackedFloat32Array:
	var one := range(9)                        # the lowest zone each is joined to by bridges
	for n in 9:
		for z in 9:
			if z % 3 < 2 and g._linked(z, z + 1) and g.gorge.has("v%d_%d" % [z % 3 + 1, z / 3]):
				one[z] = mini(one[z], one[z + 1])
				one[z + 1] = one[z]
			if z < 6 and g._linked(z, z + 3) and g.gorge.has("h%d_%d" % [z / 3 + 1, z % 3]):
				one[z] = mini(one[z], one[z + 3])
				one[z + 3] = one[z]
	var up := PackedFloat32Array()
	for z in 9:
		up.append(1.0 if g._rand() < 0.5 else 0.0)
	up[one[g.bc]] = 0.0
	var out := PackedFloat32Array()
	for z in 9:
		out.append(up[one[z]])
	return out

## Terraces: every row of zones lies one step below the one north of it; stairs lead up in the openings (g.stairs:
## [x, y of the line, half width, length to the south]).
static func _steps(g: MapGen, R: Dictionary, h: PackedFloat32Array) -> void:
	var step := float(R["step"])
	for j in N:
		var y := ORIGIN + j * CELL
		var level := 0.0
		for k in [1, 2]:
			level -= step * clampf((y - (k * MapGen.Z - CELL * 0.5)) / CELL, 0.0, 1.0)
		for i in N:
			h[j * N + i] = level
	for e in g.stairs:
		var top := -step * (roundf(e[1] / MapGen.Z) - 1.0)
		for j in range(int((e[1] - 60.0 - ORIGIN) / CELL), int((e[1] + e[3] - ORIGIN) / CELL) + 2):
			var t := clampf((ORIGIN + j * CELL - e[1]) / float(e[3]), 0.0, 1.0)
			for i in range(int(ceilf((e[0] - e[2] - 10.0 - ORIGIN) / CELL)), int((e[0] + e[2] + 10.0 - ORIGIN) / CELL) + 1):   # its cheeks hide the edge
				h[j * N + i] = top - step * t

## A ravine [x0, y0, x1, y1] (axis-aligned): steep sides, a bed that winds a little.
static func _ravine(bed: PackedFloat32Array, e: Array, depth: float, half: float) -> void:
	var vert: bool = e[0] == e[2]
	var line: float = e[0] if vert else e[1]
	var a: float = minf(e[1], e[3]) if vert else minf(e[0], e[2])
	var b: float = maxf(e[1], e[3]) if vert else maxf(e[0], e[2])
	var k0 := maxi(0, int((a - half - ORIGIN) / CELL))
	var k1 := mini(N - 1, int((b + half - ORIGIN) / CELL) + 1)
	var c0 := maxi(0, int((line - half * 1.5 - ORIGIN) / CELL))
	var c1 := mini(N - 1, int((line + half * 1.5 - ORIGIN) / CELL) + 1)
	for k in range(k0, k1 + 1):
		var along := ORIGIN + k * CELL
		var end := maxf(maxf(a - along, along - b), 0.0)
		var mid := line + 14.0 * sin(along * 0.0061) + 9.0 * sin(along * 0.0173)
		for c in range(c0, c1 + 1):
			var d := sqrt(pow(ORIGIN + c * CELL - mid, 2.0) + end * end)
			var n := (k * N + c) if vert else (c * N + k)
			var fall := depth * (1.0 - smoothstep(half * 0.42, half, d)) + depth * 0.12 * (1.0 - smoothstep(0.0, half * 0.42, d))
			bed[n] = minf(bed[n], lerpf(bed[n], 0.0, clampf(fall / depth, 0.0, 1.0)) - fall)
