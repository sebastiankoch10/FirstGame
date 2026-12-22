class_name MapMarkers
extends RefCounted
## Her marks on the map (map_markers of the GameMaker version, play tests 22 and 23): a left click on the world map or on
## the minimap sets one, a right click on one removes it; up to five, each in its own colour, and with five the oldest
## gives way. They belong to the run and its level (a new run starts a new Sim).

const MAX := 5
const SET_MS := 70                  # one picture of the setting (MAP_MARKER_SET_MS); four of them, then the still one
## red, amber, green, teal, violet (map_marker_colors): none is the gold of the goal or the blue of her pin
const COLS: Array[Color] = [Color8(232, 76, 72), Color8(248, 148, 56), Color8(96, 208, 112), Color8(64, 200, 208), Color8(176, 112, 248)]

var list: Array = []                # {x, y, col, t0}: t0 the clock of the interface when it was set (ms)

## Sets a marker at a world point in the first free colour (map_marker_add); with five the oldest gives way.
func add(x: float, y: float, land: float, t0: int) -> Dictionary:
	if list.size() >= MAX:
		list.remove_at(0)
	var used: Array[int] = []
	for m in list:
		used.append(int(m["col"]))
	var col := 0
	while col < MAX - 1 and col in used:
		col += 1
	var m := {"x": clampf(x, 0.0, land), "y": clampf(y, 0.0, land), "col": col, "t0": t0}
	list.append(m)
	return m

## Removes the marker nearest to a world point within r (map_marker_remove_near); lift: how far above its foot the
## middle of the drawn pin stands, so a click on the pin itself counts. True when one went.
func remove_near(x: float, y: float, r: float, lift: float = 0.0) -> bool:
	var best := -1
	var bd := r
	for i in list.size():
		var d := Vector2(x, y).distance_to(Vector2(float(list[i]["x"]), float(list[i]["y"]) - lift))
		if d <= bd:
			bd = d
			best = i
	if best < 0:
		return false
	list.remove_at(best)
	return true
