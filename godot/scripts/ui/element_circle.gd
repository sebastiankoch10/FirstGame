class_name ElementCircle
extends RefCounted
## The seven elements in a circle with the lines of her reactions (mv3_element_window): the pause (tab Zauber) and the
## choice of a level-up (user 26.12.2026) draw the same one. Lit are the elements of her active abilities only (user
## 22.12.2026), a line in both colours joins every two of them that react.
## In the choice it also shows what the card under the pointer would join: its element with a gold ring, the new lines
## bright and running.

const NODE := 24.0
const CARD_LO := Color("11141B")
const TRACK := Color("2A303C")

## E: {cx, cy, R}.
static func pos(E: Dictionary, i: int) -> Vector2:
	var a := deg_to_rad(90.0 - i * 360.0 / ElementBank.COUNT)
	return Vector2(E["cx"] + cos(a) * E["R"], E["cy"] - sin(a) * E["R"])

## The elements of her active abilities and the pairs of them that react.
static func owned(ab: Abilities) -> Dictionary:
	var spell: Array = []
	spell.resize(ElementBank.COUNT)
	spell.fill(false)
	for f: Form in ab.active:
		if f.el >= 0:
			spell[f.el] = true
	return {"spell": spell, "pairs": Reactions.pairs_of(ab)}

## What ability `id` reacts with in her build, one entry a pair of elements: [{pair [a, b], name, with (titles), fresh
## (the circle has no line there yet)}]. The new ones first.
static func links(ab: Abilities, id: int) -> Array:
	var held := ab.find(id)
	var f: Form = held if held != null else Abilities.make(id)
	var have := Reactions.pairs_of(ab)
	var out: Array = []
	for m in ab.mates(f):
		var q := [mini(f.el, m["el"]), maxi(f.el, m["el"])]
		var at := out.find_custom(func(o): return o["pair"] == q)
		if at >= 0:
			out[at]["with"].append(m["with"])
		else:
			out.append({"pair": q, "name": m["name"], "with": [m["with"]], "fresh": held == null and not have.has(q)})
	var fresh := out.filter(func(o): return o["fresh"])
	return fresh + out.filter(func(o): return not o["fresh"])

static func line(ci: CanvasItem, E: Dictionary, q: Array, hot: bool, dim: float = 1.0) -> void:
	var pa := pos(E, q[0])
	var pb := pos(E, q[1])
	var w := 6.0 if hot else 4.0
	var m := (pa + pb) * 0.5
	ci.draw_line(pa, pb, Color(0.02, 0.02, 0.03), w + 4.0)
	ci.draw_line(pa, m, Color(Ui.element_col(q[0]), dim), w)
	ci.draw_line(m, pb, Color(Ui.element_col(q[1]), dim), w)

## A line the card would bring: wide and bright, with sparks that run along it from the new element.
static func fresh_line(ci: CanvasItem, E: Dictionary, q: Array, from: int, t: float) -> void:
	var a := pos(E, from)
	var to: int = q[1] if q[0] == from else q[0]
	var b := pos(E, to)
	var ca := Ui.element_col(from)
	var cb := Ui.element_col(to)
	var beat := 0.5 + 0.5 * sin(t * 5.0)
	ci.draw_line(a, b, Color(0.02, 0.02, 0.03), 14.0)
	ci.draw_line(a, b, Color(Ui.GOLD_HI, 0.30 + 0.25 * beat), 11.0, true)
	var m := (a + b) * 0.5
	ci.draw_line(a, m, ca, 6.0, true)
	ci.draw_line(m, b, cb, 6.0, true)
	for k in 3:
		var u := fposmod(t * 0.55 + k / 3.0, 1.0)
		var p := a.lerp(b, u)
		ci.draw_circle(p, 7.0, Color(ca.lerp(cb, u), 0.55))
		ci.draw_circle(p, 3.6, Color.WHITE)

## One element. lit: she has it; ring: her weapon carries it; fresh: the card under the pointer would bring it.
static func node(ci: CanvasItem, E: Dictionary, i: int, lit: bool, ring: bool, back: Color, fresh: bool = false, t: float = 0.0) -> void:
	var p := pos(E, i)
	var col := Ui.element_col(i)
	if lit or fresh:
		ci.draw_circle(p, 32.0, Color(col, 0.22 if not fresh else 0.20 + 0.16 * (0.5 + 0.5 * sin(t * 5.0))))
	ci.draw_circle(p, NODE, CARD_LO)
	ci.draw_arc(p, NODE, 0.0, TAU, 40, col if lit or fresh else TRACK, 2.0, true)
	if ring:
		ci.draw_arc(p, 28.5, 0.0, TAU, 44, Ui.ACCENT, 2.5, true)
	if fresh:
		ci.draw_arc(p, 30.0, 0.0, TAU, 44, Ui.GOLD_HI, 3.0, true)
	Ui.element_gem(ci, p.x, p.y, 13.0, i, lit or fresh)
	var nm := AbilityData.element_name(i)
	var nw := Ui.text_w(Ui.cond_b(), nm, 16)
	var ny := p.y + (-43.0 if i in [0, 1, 6] else 43.0)      # the upper three outside too: no line runs through a name
	ci.draw_rect(Rect2(p.x - nw * 0.5 - 4, ny - 11, nw + 8, 22), back)
	Ui.text(ci, Ui.cond_b(), p.x, ny, nm, 16, Ui.GOLD_HI if fresh else (Ui.TEXT if lit else Ui.MUTED), 1, 0.3)

## "Feuer [gem] + Eis [gem] = Dampf" (mv3_rx_equation); y the middle of the line.
static func equation(ci: CanvasItem, x: float, y: float, a: int, b: int, name: String, size: int, col: Color = Ui.TEXT) -> void:
	var xx := x + 9.0
	Ui.element_gem(ci, xx, y, 8.0, a)
	xx += 16.0
	xx += Ui.text(ci, Ui.sans_b(), xx, y, "+", size, Ui.TEXT, 0, 0.3) + 12.0
	Ui.element_gem(ci, xx, y, 8.0, b)
	xx += 16.0
	xx += Ui.text(ci, Ui.sans_b(), xx, y, "=", size, Ui.TEXT, 0, 0.3) + 8.0
	Ui.text(ci, Ui.sans_b(), xx, y, name, size, col, 0, 0.3)

# ---------------------------------------------------------------- beside the cards of a level-up

## What the panel says about card c: [heading, colour, line below it].
static func says(ab: Abilities, c: Dictionary) -> Array:
	var L := links(ab, int(c["id"]))
	var n := L.filter(func(o): return o["fresh"]).size()
	if n > 0:
		return ["%s NEUE VERBINDUNG%s" % [n, "EN"] if n > 1 else "NEUE VERBINDUNG", Ui.GOLD_HI, ""]
	if ab.find(int(c["id"])) != null:
		return ["KEINE NEUE VERBINDUNG", Ui.MUTED, ""]
	if not Reactions.strikes(Abilities.make(int(c["id"]))):
		return ["KEINE VERBINDUNG", Ui.MUTED, "Schuetzt nur, trifft niemanden."]
	if not L.is_empty():
		return ["SCHON VERBUNDEN", Ui.MUTED, ""]
	if ab.active.is_empty():
		return ["DEIN ERSTES ELEMENT", Ui.MUTED, "Zwei verschiedene reagieren miteinander."]
	return ["KEINE VERBINDUNG", Ui.MUTED, "Dieses Element hast du schon."]

## The panel of the choice in r: the circle, and below it what card c would join; t runs. Returns its hits: the lines of
## the circle and the reactions below, each with its pair of elements (ChoiceWindow.tips).
static func panel(ci: Control, r: Rect2, ab: Abilities, c: Dictionary, t: float, m: Vector2 = Vector2.INF) -> Array:
	ci.draw_rect(r.grow(10.0), Color(0, 0, 0, 0.45))
	Ui.slate(ci, r)
	Ui.metal(ci, r, "m")
	var cx := r.get_center().x
	Ui.text(ci, Ui.serif_b(), cx, r.position.y + 42.0, "Deine Elemente", 27, Ui.GOLD_HI, 1, 0.8)
	var E := {"cx": cx, "cy": r.position.y + 238.0, "R": 122.0}
	var O := owned(ab)
	var el: int = c["el"]
	var L := links(ab, int(c["id"]))
	var hits: Array = []
	for q in O["pairs"]:
		var hot := L.any(func(o): return o["pair"] == q)
		line(ci, E, q, hot, 1.0 if hot else 0.6)
		hits.append([PackedVector2Array([pos(E, q[0]), pos(E, q[1])]), q])
	for o in L:
		if o["fresh"]:
			fresh_line(ci, E, o["pair"], el, t)
			hits.append([PackedVector2Array([pos(E, o["pair"][0]), pos(E, o["pair"][1])]), o["pair"]])
	for i in ElementBank.COUNT:
		# the other end of a line shown is lit, too: the element of the ability that protects her
		node(ci, E, i, O["spell"][i] or (i != el and L.any(func(o): return i in o["pair"])), false, Color("12161f"), i == el and not O["spell"][i], t)
	var x := r.position.x + 30.0
	var S := says(ab, c)
	var y := r.position.y + 438.0
	Ui.text(ci, Ui.cond_b(), cx, y, S[0], 20, S[1], 1, 0.7)
	y += 32.0
	if S[2] != "":
		y = Words.para(ci, Ui.sans(), S[2], cx, y, 19, r.size.x - 60.0, Ui.TEXT2, 1) + 8.0
	for o in L.slice(0, 3):
		var b := Rect2(x - 6.0, y - 14.0, r.size.x - 48.0, 46.0)
		var on := b.has_point(m)
		if on:
			ci.draw_rect(b, Color(Ui.GOLD, 0.12))
		hits.append([b, o["pair"]])
		equation(ci, x, y, o["pair"][0], o["pair"][1], o["name"], 20, Ui.GOLD_HI if o["fresh"] or on else Ui.TEXT)
		var with := "mit " + ", ".join(o["with"])
		Ui.text(ci, Ui.sans(), x + 2.0, y + 21.0, with, Ui.fit_size(Ui.sans(), with, 16, r.size.x - 64.0, 12), Ui.MUTED, 0, 0.4)
		y += 50.0
	return hits
