class_name ChoiceWindow
extends RefCounted
## The choice of a level-up, a chest or a rune (user 26.12.2026, picture "Gemalt 1"): three painted cards in metal frames,
## beside them her elements in their circle (ElementCircle), below them her own places. The place the marked card would
## come to is lit and shows it already; an arc runs to every ability it reacts with, its name only while the pointer is
## on it. Keywords and reactions explain themselves in a small window at the pointer (Words).
## Screens holds the state (marked card, buttons, age), the runes ask in the windows of RuneWindow.

const W := 1920.0
const CARD_W := 410.0
const CARD_H := 640.0
const CIRCLE_W := 400.0
const GAP := 56.0
const TOP := 118.0
const PIC_H := 268.0              # the painting of a card
const TEXT_Y := 402.0             # the middle of the first line of its sentence
const LOW := CARD_H - 38.0        # down to here text and values reach: the button lies on the lower edge
const PLACE := Vector2(296, 104)
const PLACE_GAP := 36.0
const PLACES_Y := 902.0

# ---------------------------------------------------------------- the window

static func draw(s: Screens, a: float) -> void:
	var sim := s.sim
	var P := sim.progress
	var cards: Array = P.choice
	var level: bool = P.choice_source == "levelup" and not cards[0].get("info", false)
	_head(s, "Truhe" if P.choice_source == "chest" else ("Rune" if P.choice_source == "rune" else "Stufe %d" % P.level))
	if level:
		var r := Rect2(W - 330.0, 38.0, 290.0, 46.0)
		s.quiet_button(r, "Neu wuerfeln   %d" % P.reroll_left, "reroll", P.reroll_left > 0)
		Ui.key(s, r.position.x - 12.0, r.get_center().y, "R", 2)
	var n := cards.size()
	var circle := Screens.shows_circle(cards)
	var x0 := W * 0.5 - (n * CARD_W + (n - 1) * GAP + ((GAP + CIRCLE_W) if circle else 0.0)) * 0.5
	var y0 := TOP + (1.0 - a) * 26.0
	var m := Ui.mouse(s)
	var hits: Array = []
	for i in n:
		if Rect2(x0 + i * (CARD_W + GAP), y0, CARD_W, CARD_H).has_point(m) and s.sel != i:
			s.sel = i
			s.audio.play("ui_hover", 0.35)
	for i in n:
		var r := Rect2(x0 + i * (CARD_W + GAP), y0 - (10.0 if i == s.sel else 0.0), CARD_W, CARD_H)
		hits += card(s, sim, r, cards[i], i == s.sel, i, s.age, m)
		s.buttons.append({"rect": r.merge(Rect2(r.position.x + 95.0, r.end.y - 26.0, 220.0, 52.0)), "id": "card%d" % i})
	if circle:
		hits += ElementCircle.panel(s, Rect2(x0 + n * (CARD_W + GAP), y0, CIRCLE_W, CARD_H), sim.abilities, cards[s.sel], s.time, m)
	hits += places(s, sim, cards[s.sel], s.time, m)
	var back := sim.runes.back_label(sim)
	if back != "":
		s.quiet_button(Rect2(40.0, 38.0, 260.0, 46.0), back, "back")
	tips(s, sim, hits, m)

static func _head(s: Screens, title: String) -> void:
	Ui.text(s, Ui.serif_b(), W * 0.5, 62.0, title, 46, Ui.GOLD_HI, 1, 0.9)

## The small window at the pointer: hits are [Rect2 or PackedVector2Array (a line), a keyword or a pair of elements].
static func tips(s: Control, sim: Sim, hits: Array, m: Vector2) -> void:
	for h in hits:
		var on: bool = (h[0] as Rect2).has_point(m) if h[0] is Rect2 else near(h[0], m, 13.0)
		if not on:
			continue
		if h[1] is String:
			Words.tip(s, h[1], m)
		else:
			reaction_tip(s, sim, h[1], m)
		return

static func near(line: PackedVector2Array, m: Vector2, d: float) -> bool:
	for i in line.size() - 1:
		if Geometry2D.get_closest_point_to_segment(m, line[i], line[i + 1]).distance_to(m) <= d:
			return true
	return false

## What two elements do together: its name, the two signs, a sentence, how often it may strike.
static func reaction_tip(ci: Control, _sim: Sim, q: Array, m: Vector2) -> void:
	var p := Reactions.pair(int(q[0]), int(q[1]))
	Words.note(ci, m, p.get("name", ""), p.get("text", ""), q)

# ---------------------------------------------------------------- a card

## Draws card c in r; returns the hits of its keywords.
static func card(ci: Control, sim: Sim, r: Rect2, c: Dictionary, on: bool, index: int, t: float, m: Vector2) -> Array:
	var rune: bool = c.get("type", "") == "rune"
	var col := RuneSigns.col(c["rune"]) if rune else Ui.element_col(int(c["el"]))
	if c.get("info", false):
		col = Ui.GOLD
	ci.draw_rect(r.grow(14.0), Color(0, 0, 0, 0.45))
	ci.draw_rect(r, Color("0A0B10"))
	var cx := r.get_center().x
	var y := r.position.y
	_picture(ci, sim, r, c, col, on, t)
	Ui.metal(ci, r, "l", 1.0 if on else 0.0, col)
	if not on:
		ci.draw_rect(r, Color(0, 0, 0, 0.16))
	Ui.key(ci, r.end.x - 20.0, y + 34.0, str(index + 1), 2)
	var hits: Array = []
	if c.get("info", false):
		Ui.text(ci, Ui.serif_b(), cx, y + 322.0, c["title"], 34, Ui.GOLD_HI, 1, 0.9)
		Words.draw(ci, Ui.sans(), c["text"], cx, y + 384.0, 21, CARD_W - 70.0, Ui.TEXT, 1)
	elif rune:
		hits = _rune_part(ci, sim, r, c, on, col, m)
	else:
		hits = _spell_part(ci, r, c, on, col, t, m)
	if on:
		Ui.button(ci, Rect2(cx - 105.0, r.end.y - 25.0, 210.0, 50.0), "Weiter" if c.get("info", false) else "Waehlen", 0, Rect2(cx - 105.0, r.end.y - 25.0, 210.0, 50.0).has_point(m))
	return hits

## The painting of the spell, running out into the dark below; a rune shows what it does as a small moving picture.
static func _picture(ci: Control, sim: Sim, r: Rect2, c: Dictionary, col: Color, on: bool, t: float) -> void:
	var box := Rect2(r.position, Vector2(r.size.x, PIC_H))
	if c.get("type", "") == "rune":
		var A: Array = (sim.abilities.active + sim.abilities.passive).filter(func(f: Form): return Runes.may(f, c["rune"]))
		var f: Form = A[0] if not A.is_empty() else null
		RuneSigns.scene(ci, Rect2(box.position + Vector2(8, 8), box.size - Vector2(16, 40)), [c["rune"]], t, -1 if f == null else f.el, f != null and not f.active)
	else:
		var pic := Ui.painting(int(c["id"]))
		if pic != null:
			var s := float(pic.get_width())
			var tall := s * PIC_H / r.size.x
			var pull := 0.05 if on else 0.0       # the marked one comes a little closer
			ci.draw_texture_rect_region(pic, box, Rect2(s * pull, (s - tall) * 0.42 + tall * pull, s * (1.0 - 2.0 * pull), tall * (1.0 - 2.0 * pull)))
		else:
			for i in 7:
				ci.draw_circle(box.get_center(), 150.0 - i * 18.0, Color(col, 0.035))
			if int(c["id"]) > 0:
				ci.draw_texture_rect(Ui.ability_icon(int(c["id"])), Rect2(box.get_center() - Vector2(76, 76), Vector2(152, 152)), false)
	Ui.fade_v(ci, Rect2(r.position + Vector2(0, PIC_H - 128.0), Vector2(r.size.x, 128.5)), Color("0A0B10", 0.0), Color("0A0B10"))
	Ui.fade_v(ci, Rect2(r.position + Vector2(0, PIC_H), Vector2(r.size.x, 180.0)), Color(col, 0.10 if on else 0.05), Color(col, 0.0))

static func _title(ci: Control, cx: float, y: float, over: String, col: Color, title: String, on: bool) -> void:
	Ui.text(ci, Ui.cond_b(), cx, y + 266.0, over.to_upper(), 18, col, 1, 0.9)
	Ui.text(ci, Ui.serif_b(), cx, y + 300.0, title, Ui.fit_size(Ui.serif_b(), title, 33, CARD_W - 50.0, 22), Color.WHITE if on else Ui.TEXT, 1, 0.95)

static func _spell_part(ci: Control, r: Rect2, c: Dictionary, on: bool, col: Color, t: float, m: Vector2) -> Array:
	var cx := r.get_center().x
	var y := r.position.y
	_title(ci, cx, y, "%s  ·  %s" % [c["element"], "Schutz" if not c["active"] else c["kind"]], col, c["title"], on)
	# nine ranks: those she has, the one this card brings
	var rank: int = c["rank"]
	var bw := 26.0
	for k in AbilityData.MAX_RANK:
		var b := Rect2(cx + (k - 4.5) * (bw + 4.0) + 2.0, y + 332.0, bw, 7.0)
		ci.draw_rect(b.grow(1.0), Color(0, 0, 0, 0.8))
		if k + 1 < rank:
			ci.draw_rect(b, col.darkened(0.15))
		elif k + 1 == rank:
			var beat := 0.5 + 0.5 * sin(t * 5.0)
			ci.draw_rect(b.grow(3.0), Color(col, 0.35 * beat))
			ci.draw_rect(b, col.lerp(Color.WHITE, 0.35 + 0.5 * beat))
		else:
			ci.draw_rect(b, Color(1, 1, 1, 0.13))
	Ui.text(ci, Ui.cond_b(), cx, y + 360.0, "NEU" if c["new"] else "RANG %d  >  %d" % [rank - 1, rank], 20, Ui.GOLD_HI if c["new"] else Ui.TEXT2, 1, 0.8)
	var L := layout(c)
	var hits: Array = []
	var w := r.size.x - 60.0
	var ty := Words.draw(ci, Ui.sans(), c["text"], cx, y + TEXT_Y, L["size"], w, Ui.TEXT, 1, hits, m)
	for g in gifts(c):
		_gift(ci, cx, ty + 9.0, w, g)
		ty += 34.0
	var ry: float = y + float(L["row_y"])
	var x0 := r.position.x + 32.0
	var x1 := r.end.x - 32.0
	var fs := 18 if L["step"] >= 24.0 else 17
	for k in (c["rows"] as Array).size():
		var row: Array = c["rows"][k]
		if k > 0:
			ci.draw_rect(Rect2(x0, ry - L["step"] * 0.5, x1 - x0, 1.0), Ui.LINE)
		Ui.text(ci, Ui.sans(), x0, ry, row[0], fs, Ui.MUTED, 0, 0.5)
		var changed: bool = row[1] != row[2] and not c["new"]
		var wv := Ui.text(ci, Ui.sans_b(), x1, ry, row[2], fs + 1, change_col(row) if changed else Ui.TEXT, 2, 0.5)
		if changed:
			Ui.text(ci, Ui.sans(), x1 - wv - 8.0, ry, "%s  >" % row[1], fs, Ui.MUTED, 2, 0.5)
		ry += L["step"]
	return hits

## The colour of a changed value: green, but gold where the number falls although more would be better (a rank that
## strikes more often, each time for less).
static func change_col(row: Array) -> Color:
	var a := String(row[1]).replace(",", ".").to_float()
	var b := String(row[2]).replace(",", ".").to_float()
	return Ui.ACCENT if b < a and not String(row[0]).contains("Auto-Hit") and LESS_IS_WORSE.any(func(w): return String(row[0]).contains(w)) else Ui.UP

const LESS_IS_WORSE := ["Schaden", "Heilung", "Radius", "Ziele", "Treffer", "Dauer", "Aufschlag", "Brand"]

## What this rank brings besides the values: [text, picture ("socket" or "")].
static func gifts(c: Dictionary) -> Array:
	var out: Array = []
	if c.has("change"):
		out.append([c["change"], ""])
	if c.get("socket", false):
		out.append(["Neuer Runenplatz", "socket"])
	return out

static func _gift(ci: Control, cx: float, y: float, w: float, g: Array) -> void:
	var pic := 28.0 if g[1] == "socket" else 0.0
	var fs := Ui.fit_size(Ui.sans_b(), g[0], 18, w - 30.0 - pic, 14)
	var tw := Ui.text_w(Ui.sans_b(), g[0], fs) + pic
	var b := Rect2(cx - tw * 0.5 - 13.0, y - 15.0, tw + 26.0, 30.0)
	ci.draw_rect(b, Color(Ui.UP, 0.12))
	ci.draw_rect(b, Color(Ui.UP, 0.5), false, 1.0)
	if pic > 0.0:
		RuneSigns.socket(ci, Vector2(b.position.x + 23.0, y), 11.0)
	Ui.text(ci, Ui.sans_b(), b.position.x + 13.0 + pic, y, g[0], fs, Ui.UP, 0, 0.6)

## How the sentence, what a rank brings and the values of a card fit into it: {size (of the sentence), step (of the
## values), row_y (middle of the first value), fits}.
static func layout(c: Dictionary) -> Dictionary:
	var n: int = (c["rows"] as Array).size()
	var g := gifts(c).size() * 34.0
	for o in [[20, 27.0], [19, 25.0], [18, 24.0], [18, 22.0], [17, 21.0], [16, 20.0]]:
		var size: int = o[0]
		var step: float = o[1]
		var lines := Words.lines(Ui.sans(), c["text"], size, CARD_W - 60.0).size()
		var end := TEXT_Y + lines * roundf(size * 1.36) - size * 0.55 + g
		var row_y := LOW - (n - 0.5) * step
		if n == 0 or end <= row_y - step * 0.5 + 1.0:
			return {"size": size, "step": step, "row_y": row_y, "fits": true}
	return {"size": 16, "step": 19.0, "row_y": LOW - (n - 0.5) * 19.0, "fits": false}

static func _rune_part(ci: Control, sim: Sim, r: Rect2, c: Dictionary, on: bool, col: Color, m: Vector2) -> Array:
	var cx := r.get_center().x
	var y := r.position.y
	RuneSigns.stone(ci, Vector2(cx, y + 262.0), 48.0, c["rune"], 1.0 if on else 0.35)
	Ui.text(ci, Ui.serif_b(), cx, y + 340.0, c["title"], 33, Color.WHITE if on else Ui.TEXT, 1, 0.95)
	Ui.text(ci, Ui.cond_b(), cx, y + 374.0, "FUER JEDEN ZAUBER" if c["guard"] else "NUR FUER ANGRIFFE", 18, col, 1, 0.8)
	var hits: Array = []
	Words.draw(ci, Ui.sans(), c["text"], cx, y + 420.0, 22, CARD_W - 70.0, Ui.TEXT, 1, hits, m)
	if (sim.abilities.active + sim.abilities.passive).filter(func(f: Form): return Runes.may(f, c["rune"]) and Runes.empty_in(f) > 0).is_empty():
		Ui.text(ci, Ui.sans_b(), cx, r.end.y - 62.0, "Kein Platz frei, sie ersetzt eine andere", 17, Ui.ACCENT, 1, 0.7)
	return hits

# ---------------------------------------------------------------- her places below the cards

static func place(i: int) -> Rect2:
	var x0 := W * 0.5 - (4.0 * PLACE.x + 3.0 * PLACE_GAP + 24.0) * 0.5
	return Rect2(Vector2(x0 + i * (PLACE.x + PLACE_GAP) + (24.0 if i == Runes.SPELLS else 0.0), PLACES_Y), PLACE)

## The place card c would come to, -1 for none (a rune, the information card).
static func target(sim: Sim, c: Dictionary) -> int:
	if c.has("type") or c.get("info", false):
		return -1
	var A: Array = sim.abilities.active if c["active"] else sim.abilities.passive
	var at := A.find_custom(func(f: Form): return f.id == int(c["id"]))
	if at < 0:
		at = A.size()
		if at >= (Runes.SPELLS if c["active"] else Runes.GUARDS):
			return -1                        # no room (only in tests: then no such card is drawn)
	return at if c["active"] else Runes.SPELLS

## Her four places; returns the hits of the arcs.
static func places(ci: Control, sim: Sim, c: Dictionary, t: float, m: Vector2) -> Array:
	var to := target(sim, c)
	var beat := 0.5 + 0.5 * sin(t * 4.5)
	var stone: String = c.get("rune", "") if c.get("type", "") == "rune" else ""
	for i in Runes.SPELLS + 1:
		var list: Array = sim.abilities.passive if i == Runes.SPELLS else sim.abilities.active
		var k := 0 if i == Runes.SPELLS else i
		var f: Form = list[k] if k < list.size() else null
		_place(ci, place(i), f, c if i == to else {}, beat, stone, i == Runes.SPELLS)
	return [] if to < 0 else _arcs(ci, sim, c, to, t, m)

static func _place(ci: Control, r: Rect2, f: Form, c: Dictionary, beat: float, stone: String, guard: bool) -> void:
	var aimed := not c.is_empty()
	var takes := stone != "" and f != null and Runes.may(f, stone)
	var col := Ui.GOLD
	if aimed:
		col = Ui.element_col(int(c["el"]))
	elif takes:
		col = RuneSigns.col(stone)
	ci.draw_rect(r.grow(8.0), Color(0, 0, 0, 0.5))
	Ui.slate(ci, r, 0.35)
	if aimed or takes:
		Ui.fade_v(ci, r, Color(col, 0.16 + 0.16 * beat), Color(col, 0.05))
	Ui.metal(ci, r, "s", (0.65 + 0.35 * beat) if aimed or takes else 0.0, col)
	var icon := Rect2(r.position + Vector2(14, 14), Vector2(76, 76))
	var x := icon.end.x + 16.0
	var w := r.end.x - x - 12.0
	ci.draw_rect(icon.grow(2.0), Color(0, 0, 0, 0.9))
	if f == null and not aimed:
		ci.draw_rect(icon, Color(1, 1, 1, 0.03))
		ci.draw_rect(icon, Color(1, 1, 1, 0.14), false, 1.0)
		Ui.text(ci, Ui.sans(), x, r.get_center().y, "Schutz, frei" if guard else "frei", 20, Color(Ui.MUTED, 0.75), 0, 0.5)
		return
	ci.draw_texture_rect(Ui.ability_icon(f.id if f != null else int(c["id"])), icon, false, Color(1, 1, 1, 1.0 if f != null else 0.55 + 0.45 * beat))
	ci.draw_rect(icon, Color(col, 0.95) if aimed else Color(Ui.GOLD_LO, 0.9), false, 2.0 if aimed else 1.0)
	var name: String = f.title() if f != null else c["title"]
	Ui.text(ci, Ui.sans_b(), x, r.position.y + 27.0, name, Ui.fit_size(Ui.sans_b(), name, 21, w, 14), Ui.TEXT, 0, 0.7)
	if aimed:
		Ui.text(ci, Ui.cond_b(), x, r.position.y + 51.0, "KOMMT HIERHER" if f == null else "RANG %d  >  %d" % [f.rank, f.rank + 1], 18, col.lerp(Color.WHITE, 0.35), 0, 0.8)
	else:
		Ui.text(ci, Ui.sans(), x, r.position.y + 51.0, "Rang %d" % f.rank, 17, Ui.MUTED, 0, 0.5)
	var have: Array = f.runes if f != null else []
	var room := Runes.sockets(f.rank if f != null else 1)
	var after := Runes.sockets(f.rank + 1) if aimed and f != null else room
	for j in maxi(after, have.size()):
		var p := Vector2(x + 12.0 + j * 29.0, r.position.y + 79.0)
		if j < have.size():
			RuneSigns.stone(ci, p, 13.0, have[j])
		else:
			if j >= room or (takes and j == have.size()):       # the new socket, or where the marked rune would go
				ci.draw_circle(p, 17.0, Color(Ui.UP if j >= room else col, 0.25 + 0.3 * beat))
			RuneSigns.socket(ci, p, 13.0)

## The arcs from the lit place to the abilities the card reacts with, in both colours; new ones run bright.
static func _arcs(ci: Control, sim: Sim, c: Dictionary, to: int, t: float, m: Vector2) -> Array:
	var out: Array = []
	var A: Abilities = sim.abilities
	var held := A.find(int(c["id"]))
	var f: Form = held if held != null else Abilities.make(int(c["id"]))
	if not Reactions.strikes(f):
		return out
	for i in Runes.SPELLS + 1:
		var list: Array = A.passive if i == Runes.SPELLS else A.active
		var k := 0 if i == Runes.SPELLS else i
		if i == to or k >= list.size() or not Reactions.strikes(list[k]) or Reactions.pair(f.el, list[k].el).is_empty():
			continue
		var a := Vector2(place(to).get_center().x + signf(i - to) * 40.0, PLACES_Y - 14.0)
		var b := Vector2(place(i).get_center().x, PLACES_Y - 14.0)
		var up := 20.0 + 13.0 * absf(i - to)
		var line := PackedVector2Array()
		for j in 25:
			var u := j / 24.0
			line.append(a.lerp(b, u) - Vector2(0, up * 4.0 * u * (1.0 - u)))
		var on := near(line, m, 13.0)
		var ca := Ui.element_col(f.el)
		var cb := Ui.element_col(list[k].el)
		ci.draw_polyline(line, Color(0, 0, 0, 0.8), 9.0, true)
		for j in 24:
			ci.draw_line(line[j], line[j + 1], ca.lerp(cb, j / 23.0).lerp(Color.WHITE, 0.4 if on else 0.0), 5.0 if on else 3.5, true)
		if held == null:
			var p := line[int(fposmod(t * 0.6 + i * 0.3, 1.0) * 24.0)]
			ci.draw_circle(p, 7.0, Color(ca, 0.5))
			ci.draw_circle(p, 3.4, Color.WHITE)
		for e in [[a, ca], [b, cb]]:
			ci.draw_circle(e[0], 6.0, Color(0, 0, 0, 0.9))
			ci.draw_circle(e[0], 4.0, e[1])
		out.append([line, [mini(f.el, list[k].el), maxi(f.el, list[k].el)]])
	return out
