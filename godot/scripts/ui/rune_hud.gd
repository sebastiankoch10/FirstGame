class_name RuneHud
extends RefCounted
## The abilities in the bar (user 26.12.2026, "Runen in den Zaubern"): three places for the active ones, their runes as set
## stones in a row below each; the one that protects her large in the ring on the right, its runes on the lower half of
## that ring. Hud hangs these parts in.

const STONE := 14.5
const ROW_Y := 1034.0             # the middle of the stones

static func build(h: Hud) -> void:
	for k in Runes.SPELLS:
		h._part(func(ci): _slot(ci, h, k), func(): return _slot_state(h, k))
		h._part(func(ci): _clock(ci, h, k), func(): return _clock_state(h, k))
		h._part(func(ci): _stones(ci, h, k), func(): return _stones_state(h, k))

static func build_guard(h: Hud) -> void:
	h._part(func(ci): _guard(ci, h), func(): return _guard_state(h))

static func _form(h: Hud, k: int) -> Form:
	var A: Array = h.sim.abilities.active
	return A[k] if k < A.size() else null

static func _slot_state(h: Hud, k: int) -> Array:
	var f := _form(h, k)
	return [-1 if f == null else f.id]

static func _slot(ci: CanvasItem, h: Hud, k: int) -> void:
	var r := Hud.place(0, k)
	var f := _form(h, k)
	ci.draw_rect(r.grow(3.0), Color(0, 0, 0, 0.8))
	ci.draw_rect(r, Color("07060a"))
	if f == null:
		Ui.fade_v(ci, r, Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.045))
		ci.draw_rect(r, Color(Ui.GOLD_LO, 0.35), false, 1.0)
		return
	ci.draw_texture_rect(Ui.ability_icon(f.id), r, false)
	ci.draw_rect(r, Color(Ui.GOLD_LO, 0.9), false, 1.5)

static func _clock_state(h: Hud, k: int) -> Array:
	var f := _form(h, k)
	return HudPart.NONE if f == null else [h._wind(f), h.sim.blows.shows(h.sim, f)]

## The wind-up of the hit that throws it, a bright frame round the next one.
static func _clock(ci: CanvasItem, h: Hud, k: int) -> void:
	var f := _form(h, k)
	var r := Hud.place(0, k)
	var q := h._wind(f)
	if q < 1.0:
		var up := q * r.size.y
		ci.draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y - up)), Color(0.02, 0.015, 0.03, 0.66))
		ci.draw_rect(Rect2(r.position + Vector2(0, r.size.y - up - 1.0), Vector2(r.size.x, 2.0)), Ui.GOLD_HI)
	if h.sim.blows.shows(h.sim, f):
		for i in 4:
			ci.draw_rect(r.grow(2.0 + i * 3.0), Color(Ui.GOLD_HI, 0.26 - i * 0.06), false, 3.0)
		ci.draw_rect(r, Color("FFF6DC"), false, 2.5)

static func _stones_state(h: Hud, k: int) -> Array:
	var f := _form(h, k)
	return HudPart.NONE if f == null else [f.runes.duplicate(), f.rank, f.el]

## Its runes in a row below it, its rank at the corner.
static func _stones(ci: CanvasItem, h: Hud, k: int) -> void:
	var f := _form(h, k)
	var r := Hud.place(0, k)
	RuneSigns.row(ci, Vector2(r.get_center().x, ROW_Y), STONE, f.runes, Runes.sockets(f.rank))
	rank(ci, r.end - Vector2(13, 12), f.rank)

## A rank as a small dark plate round p.
static func rank(ci: CanvasItem, p: Vector2, n: int) -> void:
	var r := Rect2(p - Vector2(13, 12), Vector2(26, 24))
	ci.draw_rect(r.grow(1.0), Color(0, 0, 0, 0.9))
	ci.draw_rect(r, Color("0E1016"))
	ci.draw_rect(r, Ui.GOLD if n >= AbilityData.MAX_RANK else Ui.GOLD_LO, false, 1.5)
	Ui.text(ci, Ui.sans_b(), p.x, p.y, str(n), 17, Ui.GOLD_HI, 1, 0.6)

static func _guard_state(h: Hud) -> Array:
	var P: Array = h.sim.abilities.passive
	if P.is_empty():
		return [-1]
	var f: Form = P[0]
	var own: Array = [f.id, f.rank, f.runes.duplicate(), h.sim.runes.work.shell]
	return own + [ceilf(f.cur), f.cap, f.flash] if f.key == "schild" else own

## The ability that protects her, round in its ring; of a shield the part it lost is dark and what is left stands below.
## What the Schutzrune holds up is a thin blue ring round it.
static func _guard(ci: CanvasItem, h: Hud) -> void:
	var c := Vector2(Hud.EX, Hud.EY)
	var P: Array = h.sim.abilities.passive
	ci.draw_circle(c, Hud.GUARD_R + 2.0, Color("07060a"))
	if P.is_empty():
		ci.draw_circle(c, Hud.GUARD_R, Color(1, 1, 1, 0.02))
		Hud.ring(ci, c, true)
		return
	var f: Form = P[0]
	_round(ci, c, Hud.GUARD_R, Ui.ability_icon(f.id))
	if f.key == "schild":
		var part := clampf(f.cur / maxf(1.0, f.cap), 0.0, 1.0)
		if part < 1.0:
			ci.draw_colored_polygon(_cap(c, Hud.GUARD_R, 1.0 - part), Color(0.02, 0.015, 0.03, 0.74))
		if f.flash > 0.0:
			ci.draw_arc(c, Hud.GUARD_R - 1.0, 0.0, TAU, 48, Color(Ui.element_col(f.el), clampf(f.flash / 0.3, 0.0, 1.0)), 3.0, true)
	Hud.ring(ci, c, true)
	var shell: float = h.sim.runes.work.shell / maxf(1.0, h.sim.hero.max_hp * RuneWork.SHELL_MAX)
	if shell > 0.0:
		ci.draw_arc(c, Hud.RING_R + 14.0, -PI * 0.5 - PI * minf(1.0, shell), -PI * 0.5 + PI * minf(1.0, shell), 48, Color(RuneSigns.col("schutz"), 0.9), 4.0, true)
	var n := maxi(Runes.sockets(f.rank), f.runes.size())
	for j in n:                       # its runes lie on the ring, the row in the middle of the lower half
		var p := c + Vector2(0, Hud.RING_R).rotated(((n - 1) * 0.5 - j) * 0.33)
		if j < f.runes.size():
			RuneSigns.stone(ci, p, STONE, f.runes[j])
		else:
			RuneSigns.socket(ci, p, STONE)
	if f.key == "schild" and f.cur >= 1.0:
		Ui.text(ci, Ui.sans_b(), c.x, c.y + 56.0, str(ceili(f.cur)), 20, Color.WHITE, 1, 1.0)
	rank(ci, c + Vector2(64, -64), f.rank)

## A picture cut to a circle.
static func _round(ci: CanvasItem, c: Vector2, r: float, tex: Texture2D) -> void:
	var p := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 48:
		var d := Vector2.RIGHT.rotated(i * TAU / 48.0)
		p.append(c + d * r)
		uv.append(Vector2(0.5, 0.5) + d * 0.5)
	ci.draw_polygon(p, PackedColorArray([Color.WHITE]), uv, tex)

## The upper `part` (0..1) of a circle.
static func _cap(c: Vector2, r: float, part: float) -> PackedVector2Array:
	var half := acos(clampf(1.0 - 2.0 * part, -0.999, 0.999))
	var out := PackedVector2Array()
	for i in 33:
		out.append(c + Vector2(0, -r).rotated(lerpf(-half, half, i / 32.0)))
	return out
