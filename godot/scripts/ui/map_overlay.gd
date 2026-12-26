class_name MapOverlay
extends Control
## The map of a run on Tab (user 26.12.2026, replaces the window "Weltkarte"): the outline of what she has seen lies
## over the running game, she always in its middle, as in Path of Exile and Diablo. The run goes on. The wheel makes it
## larger or smaller, a right click sets one of her marks or takes it away. At the right, where the minimap was, stand
## the level, its tasks and what she has found of each kind; at the left the damage meter of the run.

const W := 1920.0
const H := 1080.0
const ZOOM := 0.24                # picture points a unit: a square of the land fills about a third of the screen
const ZOOM_LO := 0.12
const ZOOM_HI := 0.42
const SIGN := 56.0
const COL_X := 1656.0             # the column at the right, as wide as the frame of the minimap
const COL_W := 236.0
const PLATE := Vector4(570.0, 850.0, 1350.0, 1080.0)      # the plate of the abilities with its two globes
const BOSS := Vector4(510.0, 0.0, 1410.0, 120.0)
const SAYS := Vector2(590.0, 1330.0)      # across: the messages under the time

var sim: Sim
var land: MapLand
var back := MapLand.ground(0.0)
var signs := Control.new()
var column := Control.new()       # main lays it over the numbers and life bars, the rest of the map under them
var meter := MeterPanel.new()     # the damage meter, on the column
var on := false                   # she wants to see it
var free := true                  # nothing lies over the game (main: no window, no pause)
var shown := 0.0
var zoom := ZOOM
var want := ZOOM
var clock := 0.0
var feet := Vector2(W, H) * 0.5   # where she stands on the screen (main): there her sign lies
var said := 0.0                   # how far down the messages of the HUD reach (main)
var _said := 0.0

func setup(s: Sim, l: MapLand) -> void:
	sim = s
	land = l
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	signs.set_anchors_preset(Control.PRESET_FULL_RECT)
	signs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	signs.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	signs.draw.connect(_signs)
	add_child(signs)
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.texture_filter = signs.texture_filter
	column.visible = false
	column.draw.connect(_column)
	meter.setup(s)
	column.add_child(meter)

func look() -> MapLand.Look:
	return MapLand.Look.new(feet, Vector2(sim.hero.x, sim.hero.y), zoom)

func _process(dt: float) -> void:
	shown = move_toward(shown, 1.0 if on and free else 0.0, dt / 0.16)
	visible = shown > 0.0
	column.visible = visible
	if not visible:
		return
	clock += dt
	zoom = lerpf(zoom, want, 1.0 - exp(-dt * 14.0))
	_said = lerpf(_said, said, 1.0 - exp(-dt * 12.0))
	land.lay(back, look(), clock, shown * 0.92)
	var off := PackedVector4Array([PLATE, Vector4(COL_X - 20.0, 0.0, W, _end + 10.0), _top(), _box(meter.rect())])
	(back.material as ShaderMaterial).set_shader_parameter("keep_off", off)
	signs.modulate.a = shown
	signs.queue_redraw()
	column.modulate.a = shown
	column.queue_redraw()
	meter.step(dt)

## The wheel: larger or smaller by one step.
func turn(by: int) -> void:
	want = clampf(want * pow(1.18, by), ZOOM_LO, ZOOM_HI)

## A right click: takes the mark under the pointer away, else sets one there. Returns true when it set one.
func click(p: Vector2) -> bool:
	var L := look()
	var w := L.land(p)
	if sim.markers.remove_near(w.x, w.y, 26.0 / L.k, 16.0 / (L.k * MapLand.SQUASH)):
		return false
	sim.markers.add(w.x, w.y, U.size, Time.get_ticks_msec())
	return true

## What stands at the top in the middle: the bar of a boss, messages.
func _top() -> Vector4:
	if not sim.bosses.lead().is_empty():
		return Vector4(BOSS.x, 0.0, BOSS.z, maxf(BOSS.w, _said - 20.0))
	return Vector4(SAYS.x, 0.0, SAYS.y, _said - 20.0) if _said > 40.0 else Vector4.ZERO

static func _box(r: Rect2) -> Vector4:
	return Vector4(r.position.x, r.position.y, r.end.x, r.end.y)

func _signs() -> void:
	var px := SIGN * clampf(sqrt(zoom / ZOOM), 0.8, 1.25)
	var off: Array[Rect2] = [hole(), Rect2(PLATE.x, PLATE.y, PLATE.z - PLATE.x, PLATE.w - PLATE.y).grow(px * 0.4)]
	var top := _top()
	if top.w > 0.0:
		off.append(Rect2(top.x, top.y, top.z - top.x, top.w).grow(px * 0.4))
	var M := meter.rect()
	var left := 40.0
	if M.has_area():
		off.append(M.grow(px * 0.4))
		left = M.end.x + 24.0
	land.draw_signs(signs, look(), px, Rect2(Vector2.ZERO, size), Rect2(left, 60.0, COL_X - 60.0 - left, PLATE.y - 70.0), clock, off)

var _end := 300.0

## The column at the right with its hem: no sign, mark or arrow lies on it.
func hole() -> Rect2:
	return Rect2(COL_X - 44.0, 0.0, W - COL_X + 44.0, _end + 24.0)

## The level and its stage, the tasks with a tick when they are done, and each kind she has found: how many are done.
func _column() -> void:
	var ci := column
	var x := COL_X
	var y := 48.0
	Ui.fade_h(ci, Rect2(x - 60.0, 18.0, COL_W + 120.0, _end - 18.0), Color(0.02, 0.022, 0.035, 0.8), 0.2)
	Ui.text(ci, Ui.serif_b(), x, y, String(sim.level["world_name"]), Ui.fit_size(Ui.serif_b(), String(sim.level["world_name"]), 24, COL_W, 15), Ui.GOLD_HI, 0, 0.9)
	y += 34.0
	if sim.mev.on:
		Ui.text(ci, Ui.hud_b(), x, y, "Etage %d" % sim.stage, 19, Ui.TEXT2, 0, 0.8)
		y += 36.0
	if sim.places.placed and not sim.places.goals.is_empty():
		for g in sim.places.goals:
			var done: bool = g["done"]
			if done:
				ci.draw_polyline(PackedVector2Array([Vector2(x + 1, y), Vector2(x + 7, y + 6), Vector2(x + 17, y - 7)]), Ui.UP, 3.5, true)
			else:
				Ui.diamond(ci, x + 8.0, y, 6.0, Ui.GOLD, Color(0, 0, 0, 0.8))
			var line := String(g["text"]) if done or int(g["target"]) <= 1 else "%s  %d/%d" % [g["text"], g["progress"], g["target"]]
			for part in _wrap(line, Ui.hud(), 18, COL_W - 28.0):
				Ui.text(ci, Ui.hud(), x + 28.0, y, part, 18, Ui.MUTED if done else Ui.TEXT, 0, 0.85)
				y += 22.0
			y += 8.0
		var next := sim.course.next_main(sim) if sim.course.enabled(sim) else -1
		var opened := sim.course.goal() != Vector2.INF
		if opened or (next >= 0 and sim.course.phase == "open"):       # what ends this stage
			MapLand.draw_sign(ci, "way_open" if opened else "way", Vector2(x + 8.0, y + 2.0), 32.0)
			for part in _wrap("Das Portal ist offen" if opened else "Minute %d: Sprung in die Bosshalle" % int(Bosses.SLOTS[next] / 60.0), Ui.hud(), 18, COL_W - 28.0):
				Ui.text(ci, Ui.hud(), x + 28.0, y, part, 18, MapLand.WAY_COL if opened else Ui.MUTED, 0, 0.85)
				y += 22.0
		y += 18.0
	for row in tally(sim):
		var all: bool = row[1] == row[2]
		MapLand.draw_sign(ci, row[0] + ("_done" if all else ""), Vector2(x + 14.0, y), 38.0)
		Ui.text(ci, Ui.hud(), x + 42.0, y, MapLand.NAMES[row[0]], 18, Ui.MUTED if all else Ui.TEXT, 0, 0.85)
		Ui.text(ci, Ui.hud_b(), x + COL_W, y, "%d/%d" % [row[1], row[2]], 18, Ui.UP if all else Ui.GOLD_HI, 2, 0.85)
		y += 32.0
	y += 6.0
	Ui.text(ci, Ui.hud(), x, y, "Rechtsklick: Marker", 16, Ui.TEXT2, 0, 0.8)
	Ui.text(ci, Ui.hud(), x, y + 21.0, "Mausrad: Groesse", 16, Ui.TEXT2, 0, 0.8)
	_end = y + 44.0

## Of each kind she has found so far: [kind, done, found].
static func tally(s: Sim) -> Array:
	var out: Array = []
	for kind in MapLand.NAMES:
		var n := 0
		var d := 0
		for o in (s.mev.list if kind == "arena" or kind == "wave" else s.places.list):
			if o["kind"] == kind and o["found"]:
				n += 1
				d += 1 if MapLand.sign_of(o).ends_with("_done") else 0
		if n > 0:
			out.append([kind, d, n])
	return out

static func _wrap(s: String, f: Font, px: int, w: float) -> Array[String]:
	var out: Array[String] = []
	var line := ""
	for word in s.split(" ", false):
		var t := word if line == "" else line + " " + word
		if line != "" and Ui.text_w(f, t, px) > w:
			out.append(line)
			line = word
		else:
			line = t
	if line != "":
		out.append(line)
	return out
