class_name RuneHud
extends RefCounted
## The abilities in the bar (user 26.12.2026, "Runen in den Zaubern"): four places for the active ones with the honeycomb
## of their runes over them, a place she does not have yet says when it comes; the one that protects her large in the
## round frame on the right, its runes as stones on the upper half of that frame. Hud hangs these parts in.

const STONE := 14.0
const COMB_Y := 956.0             # the lower row of the stones

static func build(h: Hud) -> void:
	for k in Runes.SPELLS:
		h._part(func(ci): _slot(ci, h, k), func(): return _slot_state(h, k))
		h._part(func(ci): _clock(ci, h, k), func(): return _clock_state(h, k))
		h._part(func(ci): _stones(ci, h, k), func(): return _stones_state(h, k))

## In the round frame, drawn after it.
static func build_guard(h: Hud) -> void:
	h._part(func(ci): _guard(ci, h), func(): return _guard_state(h))

static func _form(h: Hud, k: int) -> Form:
	var A: Array = h.sim.abilities.active
	return A[k] if k < A.size() else null

static func _slot_state(h: Hud, k: int) -> Array:
	var f := _form(h, k)
	return [-1 if f == null else f.id, h.sim.runes.waits(h.sim, k)]

static func _slot(ci: CanvasItem, h: Hud, k: int) -> void:
	var r := Hud.place(0, k)
	var f := _form(h, k)
	var wait := h.sim.runes.waits(h.sim, k)
	var closed := f == null and wait != ""
	ci.draw_texture_rect(Ui.tex("slot"), r.grow(4.0), false, Color(0.55, 0.52, 0.55) if closed else Color.WHITE)
	if f != null:
		var at := Hud._inner(r)
		ci.draw_rect(at, Color("07060a"))
		ci.draw_texture_rect(Ui.ability_icon(f.id), at, false)
	elif closed:
		var c := r.get_center()
		var part := wait.split(" ")
		if part.size() > 1:
			Ui.text(ci, Ui.cond_b(), c.x, c.y - 11.0, part[0], 15, Ui.MUTED, 1, 0.8)
		Ui.text(ci, Ui.cond_b(), c.x, c.y + (9.0 if part.size() > 1 else 0.0), part[part.size() - 1], 20, Ui.TEXT2, 1, 0.8)

static func _clock_state(h: Hud, k: int) -> Array:
	var f := _form(h, k)
	return HudPart.NONE if f == null else [h._wind(f), h.sim.blows.shows(h.sim, f)]

## The wind-up of the hit that throws it, a bright frame round the next one.
static func _clock(ci: CanvasItem, h: Hud, k: int) -> void:
	var f := _form(h, k)
	var r := Hud.place(0, k)
	var at := Hud._inner(r)
	var q := h._wind(f)
	if q < 1.0:
		var up := q * at.size.y
		ci.draw_rect(Rect2(at.position, Vector2(at.size.x, at.size.y - up)), Color(0.02, 0.015, 0.03, 0.66))
		ci.draw_rect(Rect2(at.position + Vector2(0, at.size.y - up - 1.0), Vector2(at.size.x, 2.0)), Ui.GOLD_HI)
	if h.sim.blows.shows(h.sim, f):
		ci.draw_rect(at.grow(1.0), Color(Ui.GOLD_HI, 0.9), false, 2.0)
		ci.draw_rect(at.grow(3.0), Color(Ui.GOLD_HI, 0.25), false, 2.0)

static func _stones_state(h: Hud, k: int) -> Array:
	var f := _form(h, k)
	return HudPart.NONE if f == null else [f.runes.duplicate(), f.rank, f.el]

## Its runes over it, its rank at the corner, the stone of its element.
static func _stones(ci: CanvasItem, h: Hud, k: int) -> void:
	var f := _form(h, k)
	var r := Hud.place(0, k)
	RuneSigns.honeycomb(ci, Vector2(r.get_center().x, COMB_Y), STONE, f.runes, Runes.sockets(f.rank))
	_rank(ci, r.end - Vector2(4, 4), f)

static func _rank(ci: CanvasItem, p: Vector2, f: Form) -> void:
	Ui.piece(ci, "rank", p.x, p.y)
	Ui.text(ci, Ui.serif_b(), p.x, p.y - 1.0, str(f.rank), 15, Ui.GOLD_HI, 1, 0.8)

static func _guard_state(h: Hud) -> Array:
	var P: Array = h.sim.abilities.passive
	if P.is_empty():
		return [-1]
	var f: Form = P[0]
	var own: Array = [f.id, f.rank, f.runes.duplicate(), h.sim.runes.work.shell]
	return own + [f.cur, f.cap, f.flash] if f.key == "schild" else own

## The ability that protects her, round behind the glass; of a shield the part it lost is dark. What the Schutzrune holds
## up is a thin blue ring round it.
static func _guard(ci: CanvasItem, h: Hud) -> void:
	var c := Vector2(Hud.EX, Hud.EY)
	var P: Array = h.sim.abilities.passive
	ci.draw_circle(c, Hud.GUARD_R + 4.0, Color("07060a"))
	if P.is_empty():
		Ui.text(ci, Ui.cond_b(), c.x, c.y - 9.0, "SCHUTZ", 19, Ui.MUTED, 1, 0.8)
		Ui.text(ci, Ui.cond_b(), c.x, c.y + 12.0, "STUFE 3", 16, Ui.MUTED, 1, 0.8)
		Ui.piece(ci, "globe_1", Hud.EX - 130.0, Hud.EY - 130.0, true)
		return
	var f: Form = P[0]
	_round(ci, c, Hud.GUARD_R, Ui.ability_icon(f.id))
	if f.key == "schild":
		var part := clampf(f.cur / maxf(1.0, f.cap), 0.0, 1.0)
		if part < 1.0:
			ci.draw_colored_polygon(_cap(c, Hud.GUARD_R, 1.0 - part), Color(0.02, 0.015, 0.03, 0.74))
		if f.flash > 0.0:
			ci.draw_arc(c, Hud.GUARD_R - 1.0, 0.0, TAU, 48, Color(Ui.element_col(f.el), clampf(f.flash / 0.3, 0.0, 1.0)), 3.0, true)
	Ui.piece(ci, "globe_1", Hud.EX - 130.0, Hud.EY - 130.0, true)
	var shell: float = h.sim.runes.work.shell / maxf(1.0, h.sim.hero.max_hp * RuneWork.SHELL_MAX)
	if shell > 0.0:
		ci.draw_arc(c, Hud.RING_R + 5.0, -PI * 0.5 - PI * minf(1.0, shell), -PI * 0.5 + PI * minf(1.0, shell), 48, Color(RuneSigns.col("schutz"), 0.9), 4.0, true)
	var n := maxi(Runes.sockets(f.rank), f.runes.size())
	for j in n:                       # its runes lie on the frame, the first in the middle of the upper half
		var p := c + Vector2(0, -Hud.RING_R + 7.0).rotated((j - (n - 1) * 0.5) * 0.36)
		if j < f.runes.size():
			RuneSigns.stone(ci, p, STONE + 1.0, f.runes[j])
		else:
			RuneSigns.socket(ci, p, STONE + 1.0)
	_rank(ci, c + Vector2(0, Hud.RING_R - 8.0), f)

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
