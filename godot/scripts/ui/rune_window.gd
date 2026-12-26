class_name RuneWindow
extends RefCounted
## The cards of the runes in the windows of a run (Screens draws the window, the runes choose: Runes): a rune to take,
## "in which ability?" and "which rune does it write over?". Every card shows the ability with its runes as a small
## moving picture (RuneSigns.scene), as it would be with the new one.

const WIDE := 440.0
const TALL := 620.0
const PIC := Vector2(280, 210)     # the moving picture of an ability as RuneSigns draws it; before and after are smaller
const GAP := 56.0

## Title and line below it of the two windows that ask about sockets.
static func head(sim: Sim) -> Array:
	var P := sim.progress
	var c: Dictionary = P.choice[0]
	if c["type"] == "swap":
		return ["Rune ersetzen", "%s: Welche geht?" % sim.abilities.find(c["id"]).title()]
	return [Runes.stone(c["rune"]), "Welcher Zauber tauscht eine Rune dafuer?" if P.choice.all(func(x): return x["has"] or x["free"] == 0) else "In welchen Zauber?"]

## Is the window one of the two that ask about sockets?
static func asks(sim: Sim) -> bool:
	return String(sim.progress.choice[0].get("type", "")) in ["socket", "swap"]

## The cards of these two windows: [{r, c}].
static func rects(sim: Sim, y: float) -> Array:
	var n := sim.progress.choice.size()
	var w := minf(WIDE, (Screens.W - 80.0 - (n - 1) * GAP) / n)
	var x0 := Screens.W * 0.5 - (n * w + (n - 1) * GAP) * 0.5
	return range(n).map(func(i): return Rect2(roundf(x0 + i * (w + GAP)), y, roundf(w), TALL))

## The values of ability f that change when its runes `before` become `after`: [label, before, after, lost (it has this no
## more)].
static func changes(sim: Sim, f: Form, before: Array, after: Array) -> Array:
	var dmg: float = AbilityData.values(f.id, f.rank, sim.hero.power, f.area_k, f.cdr_k, f.extra)["damage"] if f.active else 0.0
	var A := RuneWork.says(f, before, dmg)
	var B := RuneWork.says(f, after, dmg)
	var plain := RuneWork.says(f, [], dmg)
	return B.keys().filter(func(k): return A[k] != B[k]).map(func(k): return [k, A[k], B[k], B[k] == plain[k]])

## Before and after side by side from the top of r, below them what changes; returns the y under it.
static func compare(ci: Control, sim: Sim, r: Rect2, f: Form, before: Array, after: Array, t: float) -> float:
	var k := (r.size.x - 34.0) * 0.5 / PIC.x
	var size := PIC * k
	var x2 := r.end.x - size.x
	var y := r.position.y
	Ui.text(ci, Ui.cond_b(), r.position.x + size.x * 0.5, y + 8.0, "VORHER", 16, Ui.MUTED, 1, 0.6)
	Ui.text(ci, Ui.cond_b(), x2 + size.x * 0.5, y + 8.0, "NACHHER", 16, Ui.GOLD_HI, 1, 0.6)
	y += 22.0
	for side in 2:
		ci.draw_set_transform(Vector2(r.position.x if side == 0 else x2, y), 0.0, Vector2(k, k))
		RuneSigns.scene(ci, Rect2(Vector2.ZERO, PIC), before if side == 0 else after, t, f.el, not f.active)
	ci.draw_set_transform(Vector2.ZERO)
	ci.draw_rect(Rect2(x2, y, size.x, size.y), Ui.GOLD, false, 1.5)
	_arrow(ci, Vector2(r.get_center().x, y + size.y * 0.5))
	y += size.y + 20.0
	for row in changes(sim, f, before, after):
		var wv := Ui.text(ci, Ui.sans_b(), r.end.x, y, row[2], 17, Ui.ACCENT if row[3] else Ui.UP, 2, 0.5)
		var wo := Ui.text(ci, Ui.sans(), r.end.x - wv - 10.0, y, row[1] + "  >", 16, Ui.MUTED, 2, 0.5)
		Ui.text(ci, Ui.sans(), r.position.x, y, row[0], Ui.fit_size(Ui.sans(), row[0], 16, r.size.x - wv - wo - 22.0, 12), Ui.TEXT2, 0, 0.5)
		y += 25.0
	return y

## A card "in this ability" or "over this rune"; returns the label of its button ("" for none). Keywords go to hits.
static func ask_card(ci: Control, sim: Sim, r: Rect2, c: Dictionary, on: bool, t: float, hits: Array = [], m: Vector2 = Vector2.INF) -> String:
	var f: Form = sim.abilities.find(c["id"])
	var swap: bool = c["type"] == "swap"
	var had: bool = c.get("has", false)
	var lit := on and not had
	var col := RuneSigns.col(c["rune"])
	ci.draw_rect(r.grow(14.0), Color(0, 0, 0, 0.45))
	Ui.slate(ci, r)
	Ui.fade_v(ci, Rect2(r.position, Vector2(r.size.x, 150.0)), Color(Ui.element_col(f.el), 0.16 if lit else 0.07), Color(Ui.element_col(f.el), 0.0))
	Ui.metal(ci, r, "l", 1.0 if lit else 0.0, col)
	var cx := r.get_center().x
	var y := r.position.y
	var w := r.size.x - 56.0
	var runes: Array = (c["runes"] as Array).duplicate()
	var blink := 0.5 + 0.5 * sin(t * 6.0)
	if swap:
		runes[runes.find(c["out"])] = c["rune"]
	elif not had and c["free"] > 0:
		runes.append(c["rune"])
	if swap:
		Ui.text(ci, Ui.serif_b(), cx, y + 44.0, "%s geht" % c["title"], Ui.fit_size(Ui.serif_b(), "%s geht" % c["title"], 28, w, 18), Color.WHITE if on else Ui.TEXT, 1, 0.9)
		RuneSigns.stone(ci, Vector2(cx - 74.0, y + 112.0), 36.0, c["out"])
		_arrow(ci, Vector2(cx, y + 112.0))
		RuneSigns.stone(ci, Vector2(cx + 74.0, y + 112.0), 36.0, c["rune"], 0.5 + 0.5 * blink)
		compare(ci, sim, Rect2(r.position.x + 24, y + 172.0, r.size.x - 48.0, 0.0), f, c["runes"], runes, t)
		return "Ersetzen"
	var icon := Rect2(r.position + Vector2(26, 26), Vector2(72, 72))
	ci.draw_rect(icon.grow(2.0), Color(0, 0, 0, 0.9))
	ci.draw_texture_rect(Ui.ability_icon(f.id), icon, false)
	ci.draw_rect(icon, Ui.GOLD_LO, false, 1.5)
	var tw := r.end.x - icon.end.x - 40.0
	Ui.text(ci, Ui.serif_b(), icon.end.x + 18.0, icon.position.y + 24.0, c["title"], Ui.fit_size(Ui.serif_b(), c["title"], 28, tw, 17), Color.WHITE if lit else Ui.TEXT, 0, 0.9)
	Ui.text(ci, Ui.sans(), icon.end.x + 18.0, icon.position.y + 54.0, ("Rang %d" if c["active"] else "Rang %d, Schutz") % c["rank"], 18, Ui.MUTED, 0, 0.6)
	RuneSigns.row(ci, Vector2(cx, y + 146.0), 26.0, c["runes"], c["sockets"], "" if had or c["free"] == 0 else c["rune"], blink)
	if had or c["free"] == 0:              # nothing to compare: it has the rune, or she picks the one to go first
		var k := (r.size.x - 48.0) / PIC.x * 0.86
		ci.draw_set_transform(Vector2(cx - PIC.x * k * 0.5, y + 196.0), 0.0, Vector2(k, k))
		RuneSigns.scene(ci, Rect2(Vector2.ZERO, PIC), c["runes"], t, f.el, not f.active)
		ci.draw_set_transform(Vector2.ZERO)
		Ui.text(ci, Ui.sans_b(), cx, y + 196.0 + PIC.y * k + 34.0, c["text"], 19, Ui.MUTED if had else Ui.ACCENT, 1, 0.7)
		if had:                              # not to be picked: the whole card lies in the dark, but for the reason
			ci.draw_rect(r.grow(20.0), Color(0.01, 0.012, 0.02, 0.55))
			Ui.text(ci, Ui.sans_b(), cx, y + 196.0 + PIC.y * k + 34.0, c["text"], 19, Ui.TEXT2, 1, 0.7)
		return "" if had else "Rune waehlen"
	var bottom := compare(ci, sim, Rect2(r.position.x + 24, y + 196.0, r.size.x - 48.0, 0.0), f, c["runes"], runes, t)
	if bottom < r.end.y - 104.0:
		Words.draw(ci, Ui.sans(), Runes.text_in(f, c["rune"]), cx, maxf(bottom + 14.0, r.end.y - 112.0), 19, w, Ui.TEXT2, 1, hits, m)
	return "Einsetzen"

static func _arrow(ci: CanvasItem, c: Vector2) -> void:
	ci.draw_line(c - Vector2(13, 0), c + Vector2(9, 0), Ui.GOLD, 3.0, true)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(15, 0), c + Vector2(5, -7), c + Vector2(5, 7)]), Ui.GOLD)
