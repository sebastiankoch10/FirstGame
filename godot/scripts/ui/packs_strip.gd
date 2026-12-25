class_name PacksStrip
extends Control
## Prototype of the test room (Packs), drawn over the bar (user 25.12.2026: the three abilities stand there once, only
## the sign of the form changes): the place of the hit that runs opens from below while she winds up, and one sign in
## the gap behind the three places shows the form of the package she is in - Faecher, Echo, Rundum or the finale. It
## fills with the hits that landed and glows when the Ladungshieb is ready. What the Ladungshieb throws in the element
## of the second orb (Packs.second) has the colour of that element in it. A click on it changes the form.

const AT := Vector2(960.0, Hud.SLOT_Y + Hud.SIZE * 0.5)
const R := 24.0
const NAME_TIME := 1.8            # seconds the name of the form stands after it changed
const DARK := Color(0.07, 0.055, 0.07, 0.96)

var sim: Sim
var time := 0.0
var form := ""                    # the form shown last
var name_t := 0.0

func setup(s: Sim) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sim = s
	size = Vector2(1920, 1080)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## The package she is in: that of the strike that runs, else the next one.
static func current(P: Packs) -> int:
	return P.pack if P.now.is_empty() else int(P.now["pack"])

## The form of that package: "finale" for the third.
static func form_of(P: Packs) -> String:
	var p := current(P)
	return "finale" if p >= P.muster.size() else P.muster[p]

func _process(dt: float) -> void:
	time += dt
	name_t = maxf(0.0, name_t - dt)
	visible = sim.heavy.packs != null
	if visible and form_of(sim.heavy.packs) != form:
		form = form_of(sim.heavy.packs)
		name_t = NAME_TIME
	queue_redraw()

## A click on the sign: the next form for this package; true when it was one.
func click(at: Vector2) -> bool:
	if sim.heavy.packs == null or absf(at.x - AT.x) + absf(at.y - AT.y) > R + 6.0:
		return false
	sim.heavy.packs.turn(current(sim.heavy.packs))
	return true

func _draw() -> void:
	var P: Packs = sim.heavy.packs
	if P == null:
		return
	var run := P.now
	var last: bool = P.charged() if run.is_empty() else run["hit"] == Packs.NEED
	if not run.is_empty() and sim.heavy.on:
		# the part of the wind-up still to come is dark: heavy abilities open slowly
		var q := clampf(sim.heavy.clock / maxf(1.0, sim.heavy.strokes[0]["t0"]), 0.0, 1.0)
		for i in mini(3, sim.abilities.active.size()):
			if q < 1.0 and (run["forms"] as Array).has(sim.abilities.active[i]):
				var r := Rect2(Hud.ACTIVE_X + i * Hud.PITCH + 4.0, Hud.SLOT_Y + 4.0, Hud.ICON, Hud.ICON)
				var h := r.size.y * (1.0 - q)
				draw_rect(Rect2(r.position, Vector2(r.size.x, h)), Color(0.02, 0.015, 0.03, 0.66))
				draw_rect(Rect2(r.position + Vector2(0, h - 1.0), Vector2(r.size.x, 2.0)), Ui.GOLD_HI)
	_sign(1.0 if last else P.points / float(Packs.NEED), last)
	if name_t > 0.0:
		var t: String = "Finale" if form == "finale" else Packs.MUSTER_NAMES[form]
		Ui.text(self, Ui.cond_b(), AT.x, Hud.PLATE_Y - 52.0, t.to_upper(), 20, Color(Ui.GOLD_HI, minf(1.0, name_t / 0.5)), 1, 0.9)

func _sign(part: float, hot: bool) -> void:
	var beat := 0.5 + 0.5 * sin(time * 12.0)
	if hot:
		Ui.diamond(self, AT.x, AT.y, R + 5.0 + 3.0 * beat, Color(Ui.GOLD_HI, 0.28))
	Ui.diamond(self, AT.x, AT.y, R, DARK, Ui.GOLD_HI if hot else Ui.GOLD)
	if part > 0.0:
		draw_colored_polygon(_filled(R - 2.0, part), Color(Ui.GOLD, 0.75 if hot else 0.5))
	var col: Color = Color.WHITE if hot else Ui.GOLD_HI
	var P: Packs = sim.heavy.packs
	var mine: Form = P.spell(sim, current(P))
	var t: Form = P.twin(mine) if mine != null else null
	var mixed: Color = col if t == null else Ui.gem_col(t.el).lightened(0.25)
	match form:
		"finale":
			for i in 3:
				var f: Form = sim.abilities.active[i] if i < sim.abilities.active.size() else null
				Ui.gem(self, AT + Vector2(0, -8).rotated(i * TAU / 3.0), -1 if f == null else (f.el if P.twin(f) == null else P.twin(f).el), 5.0)
		"faecher":
			for i in 3:
				var d := Vector2(0, -1).rotated((i - 1) * 0.6)
				draw_line(AT + Vector2(0, 11) + d * 5.0, AT + Vector2(0, 11) + d * 23.0, mixed if i == 1 else col, 3.0, true)
		"echo":
			for i in 3:
				draw_arc(AT + Vector2(-10.0 + i * 7.0, 0), 8.0, -1.0, 1.0, 10, mixed if i == 1 and t != null else Color(col, 1.0 - i * 0.28), 3.0, true)
		_:
			for i in 8:
				var d := Vector2(0, -1).rotated(i * TAU / 8.0)
				draw_line(AT + d * 5.0, AT + d * 14.0, mixed if i % 2 == 1 else col, 2.5, true)

## The lower `part` (0..1) of the diamond with half height r.
static func _filled(r: float, part: float) -> PackedVector2Array:
	var y := r - 2.0 * r * clampf(part, 0.02, 1.0)      # the level, seen from the middle
	var w := r - absf(y)
	var out := PackedVector2Array([AT + Vector2(-w, y), AT + Vector2(w, y)])
	if y < 0.0:
		out.append(AT + Vector2(r, 0))
	out.append(AT + Vector2(0, r))
	if y < 0.0:
		out.append(AT + Vector2(-r, 0))
	return out
