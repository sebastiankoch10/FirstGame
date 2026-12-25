class_name PacksStrip
extends Control
## Prototype of the test room (Packs): the three packages above the bar. Every package shows its three hits as the
## symbols of the abilities they throw, the hits that landed as stones below them, and its last strike with the pattern;
## a click on the pattern of package 1 or 2 changes it. The hit that runs fills from below while she winds up.

const ICON := 36.0
const GAP := 4.0
const LAST := 42.0
const BLOCK := 3.0 * ICON + 2.0 * GAP + 8.0 + LAST
const APART := 16.0
const X0 := 932.0 - (3.0 * BLOCK + 2.0 * APART) * 0.5       # left of the middle: the sockets of the right orb stay free
const Y := 856.0
const DARK := Color(0.07, 0.055, 0.07, 0.92)

var sim: Sim
var time := 0.0
var pop := 0.0                    # a charge was just won

func setup(s: Sim) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sim = s
	size = Vector2(1920, 1080)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(dt: float) -> void:
	time += dt
	pop = maxf(0.0, pop - dt)
	visible = sim.heavy.packs != null
	queue_redraw()

static func hit_rect(p: int, i: int) -> Rect2:
	return Rect2(X0 + p * (BLOCK + APART) + i * (ICON + GAP), Y, ICON, ICON)

static func last_rect(p: int) -> Rect2:
	return Rect2(X0 + p * (BLOCK + APART) + BLOCK - LAST, Y - (LAST - ICON) * 0.5, LAST, LAST)

## A click on the pattern of a package: true when it was one.
func click(at: Vector2) -> bool:
	if sim.heavy.packs == null:
		return false
	for p in 2:
		if last_rect(p).grow(6.0).has_point(at):
			sim.heavy.packs.turn(p)
			return true
	return false

func _draw() -> void:
	var P: Packs = sim.heavy.packs
	if P == null:
		return
	var run := P.now
	var cp: int = P.pack if run.is_empty() else run["pack"]
	var ch: int = (Packs.NEED if P.charged() else P.step) if run.is_empty() else run["hit"]
	var q := 0.0
	if not run.is_empty() and sim.heavy.on:
		q = clampf(sim.heavy.clock / maxf(1.0, sim.heavy.strokes[0]["t0"]), 0.0, 1.0)
	for p in 3:
		var on := p == cp
		var a := 1.0 if on else 0.42
		var r0 := hit_rect(p, 0)
		var back := Rect2(r0.position.x - 7.0, Y - 24.0, BLOCK + 14.0, ICON + 40.0)
		draw_rect(back, Color(0.03, 0.025, 0.04, 0.72 if on else 0.45))
		if on:
			draw_rect(back, Color(Ui.GOLD, 0.55), false, 1.0)
		var title: String = "Finale" if p == 2 else Packs.MUSTER_NAMES[P.muster[p]]
		Ui.text(self, Ui.cond_b(), r0.position.x, Y - 12.0, "PAKET %d" % (p + 1), 14, Color(Ui.TEXT2, a), 0, 0.7)
		Ui.text(self, Ui.cond_b(), last_rect(p).end.x, Y - 12.0, title.to_upper(), 14, Color(Ui.GOLD_HI, a), 2, 0.7)
		for i in 3:
			_hit(hit_rect(p, i), P.spell(sim, i), on, on and i == ch, q, a)
			# the hits of this package that landed
			var c := hit_rect(p, i).get_center()
			var won: bool = on and (i < P.points or ch == Packs.NEED)
			Ui.diamond(self, c.x, Y + ICON + 8.0, 4.0 if won else 3.0, Color(1.0, 0.86, 0.5) if won else DARK, Color("6B5431"))
		_last(last_rect(p), P, p, on and ch == Packs.NEED, q, a)

func _hit(r: Rect2, f: Form, on: bool, cur: bool, q: float, a: float) -> void:
	draw_rect(r, DARK)
	if f != null:
		for it in Ui.ability_icons(f, r.grow(-2.0)):
			draw_texture_rect(it[0], it[1], false, Color(1, 1, 1, a))
	if cur:
		# the part of the wind-up still to come is dark: heavy abilities fill slowly
		draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * (1.0 - q))), Color(0.02, 0.015, 0.03, 0.7))
		draw_rect(Rect2(r.position + Vector2(0, r.size.y * (1.0 - q) - 1.0), Vector2(r.size.x, 2.0)), Ui.GOLD_HI)
		draw_rect(r.grow(2.0), Ui.GOLD_HI, false, 2.0)
	else:
		draw_rect(r, Color(Ui.GOLD_LO, 0.8 if on else 0.35), false, 1.0)

func _last(r: Rect2, P: Packs, p: int, cur: bool, q: float, a: float) -> void:
	var c := r.get_center()
	var hot := cur or (P.pack == p and P.charged())
	var col: Color = Ui.GOLD_HI if hot else Color(Ui.GOLD, a)
	Ui.diamond(self, c.x, c.y, LAST * 0.5 + (3.0 + 2.0 * sin(time * 12.0) if hot else 0.0), DARK, col)
	if cur:
		Ui.diamond(self, c.x, c.y, LAST * 0.5 * q, Color(Ui.GOLD, 0.45))
	if p == 2:
		var F := P.last_forms(sim, 2)
		for i in 3:
			var at := c + Vector2(0, -8).rotated(i * TAU / 3.0)
			Ui.gem(self, at, (F[i] as Form).el if i < F.size() else -1, 5.0)
		return
	match P.muster[p]:
		"faecher":
			for i in 3:
				var d := Vector2(0, -1).rotated((i - 1) * 0.6)
				draw_line(c + Vector2(0, 9) + d * 5.0, c + Vector2(0, 9) + d * 20.0, col, 3.0, true)
		"echo":
			for i in 3:
				draw_arc(c + Vector2(-9.0 + i * 6.0, 0), 7.0, -1.0, 1.0, 10, Color(col, col.a * (1.0 - i * 0.28)), 3.0, true)
		_:
			for i in 8:
				var d := Vector2(0, -1).rotated(i * TAU / 8.0)
				draw_line(c + d * 5.0, c + d * 13.0, col, 2.5, true)
