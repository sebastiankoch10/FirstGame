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

## h: PackedFloat32Array of what one walks on; bed: of the drawn ground. Empty for a world without a "relief" style.
static func build(g: MapGen) -> Dictionary:
	var R: Dictionary = g.st.get("relief", {})
	if R.is_empty():
		return {}
	var h := PackedFloat32Array()
	h.resize(N * N)
	match String(R["kind"]):
		"hills": _hills(g, R, h)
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

## Rolling hills: three crossed waves, flat round the boss block and at every opening between two zones.
static func _hills(g: MapGen, R: Dictionary, h: PackedFloat32Array) -> void:
	var amp := float(R["amp"])
	var w := TAU / float(R["wave"])
	var p: Array[float] = []
	for i in 6:
		p.append(g._range(0.0, TAU))
	var flat: Array = []                       # [x, y, inner, outer]
	for d in g.doors:
		flat.append([d[0], d[1], 230.0, 560.0])
	for e in g.wonders:
		flat.append([e[1], e[2], 200.0, 520.0])
	var s1 := PackedFloat32Array()             # the waves along a row, once for all rows
	var s2 := PackedFloat32Array()
	var c2 := PackedFloat32Array()
	var s3 := PackedFloat32Array()
	var c3 := PackedFloat32Array()
	var bx2 := PackedFloat32Array()
	for i in N:
		var x := ORIGIN + i * CELL
		s1.append(sin(x * w + p[0]))
		s2.append(0.55 * sin(x * w * 0.71 + p[2]))
		c2.append(0.55 * cos(x * w * 0.71 + p[2]))
		s3.append(0.35 * sin(x * w * 1.37 + p[3]))
		c3.append(0.35 * cos(x * w * 1.37 + p[3]))
		var bx := maxf(maxf(g.block[0] - x, x - g.block[2]), 0.0)
		bx2.append(bx * bx)
	var far := FLAT_OUT * FLAT_OUT
	for j in N:
		var y := ORIGIN + j * CELL
		var cy1 := cos(y * w * 0.86 + p[1])
		var sy2 := sin(y * w * 0.71)
		var cy2 := cos(y * w * 0.71)
		var sy3 := sin(y * w * 1.37)
		var cy3 := cos(y * w * 1.37)
		var by := maxf(maxf(g.block[1] - y, y - g.block[3]), 0.0)
		by *= by
		var row := j * N
		for i in N:
			var v := amp * (s1[i] * cy1 + s2[i] * cy2 + c2[i] * sy2 + s3[i] * cy3 - c3[i] * sy3)
			var d2 := bx2[i] + by
			h[row + i] = v if d2 >= far else v * smoothstep(FLAT_IN, FLAT_OUT, sqrt(d2))
	for e in flat:
		var r: float = e[3]
		for j in range(maxi(0, int((e[1] - r - ORIGIN) / CELL)), mini(N, int((e[1] + r - ORIGIN) / CELL) + 2)):
			for i in range(maxi(0, int((e[0] - r - ORIGIN) / CELL)), mini(N, int((e[0] + r - ORIGIN) / CELL) + 2)):
				var d := U.pdist(ORIGIN + i * CELL, ORIGIN + j * CELL, e[0], e[1])
				h[j * N + i] *= smoothstep(e[2], r, d)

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
