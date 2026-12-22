class_name Buffs
extends RefCounted
## What works on the heroine right now (scripts/buffs of the GameMaker version, K78, user 20.12.2026: a row of signs
## top right like in World of Warcraft, version A of the concept pictures): timed and charged buffs in a bronze frame,
## a clock darkens what is gone of a sign, its time under it and stacks or points in its corner; lasting ones of
## abilities, talents and equipment in a grey frame behind them; debuffs in a red frame in a row of their own. The
## status tab of the pause shows the same signs under her card and explains the one under the pointer. Reads the game
## logic, never changes it.
##
## An entry: key, kind (0 timed or charged, 1 lasting, 2 debuff), name, text, src (where it comes from), icon
## (texture), t seconds left (-1 none), d its full time (0: the longest t seen counts), n stacks or points.

const SIZE := 46.0
const GAP := 12.0
const PER_ROW := 8                # signs per row before the next row starts
const GOLD := Color("9A773E")     # frame of a buff
const GREY := Color("5F584C")     # frame of a lasting buff
const RED := Color("D2382E")      # frame of a debuff
const VOID := Color("07060A")
const TIME_COL := Color("F0E4C4")
const TIME_BAD := Color("FFB4A8")
const NAME_BAD := Color("FF9D8E")

static var _seen := {}            # key -> the longest time seen while the sign stands
static var _cache: Array = []
static var _at := -100000
static var _of := 0
static var _nodes: Array = []

static func make(key: String, kind: int, name: String, text: String, src: String, icon: Texture2D, t: float = -1.0, d: float = 0.0, n: int = 0) -> Dictionary:
	return {"key": key, "kind": kind, "name": name, "text": text, "src": src, "icon": icon, "t": t, "d": d, "n": n}

## The nodes of the talent net with a behaviour of their own (buff_mid_talents): the special nodes and the key nodes;
## the small ones are plain values of the status tab.
static func talent_nodes() -> Array:
	if _nodes.is_empty():
		for n in Talents.data()["nodes"]:
			if n["kind"] == "notable" or n["kind"] == "keystone":
				_nodes.append(n)
	return _nodes

## Everything that works on her now, in the order of the bar: timed and charged, lasting, debuffs (buff_list).
static func list(sim) -> Array:
	var out: Array = []
	var hero: Hero = sim.hero
	var now: float = sim.time
	var low := hero.desperate()
	# abilities carried as passives: charged while their shield stands, else lasting
	for f: Form in sim.abilities.passive:
		var pts := 0.0
		if f.key == "schild":
			pts = f.cur
		var nm := f.title()
		if pts >= 1.0:
			out.append(make("p%d" % f.id, 0, nm, "Faengt die naechsten %d Schaden ab." % ceili(pts), "Faehigkeit", Ui.ability_icon(f.key, f.el, f.id), -1.0, 0.0, ceili(pts)))
		else:
			out.append(make("p%d" % f.id, 1, nm, AbilityData.text(f.id), "Faehigkeit", Ui.ability_icon(f.key, f.el, f.id)))
	if sim.reactions.wings_until > now:
		out.append(make("wings", 0, "Lichtschwingen", "Du laeufst 25 % schneller.", "Reaktion aus Wind und Licht", Ui.tex("elem_5"), sim.reactions.wings_until - now))
	if hero.guard_time > 0.0:
		out.append(make("guard", 0, "Unverwundbar", "Kein Treffer schadet dir.", "Ueberlebenswille", Ui.tex("tal_215"), hero.guard_time, 1.5))
	# talents: the nodes with a behaviour; Notwehr counts as active below its line of life, a spent Ueberlebenswille is gone
	for n in talent_nodes():
		var id: String = n["id"]
		if not sim.talents.is_learned(id):
			continue
		if id == "g_last" and hero.last_stand_used:
			continue
		var text := " ".join(PackedStringArray(n["text"]))
		if String(n.get("downside", "")) != "":
			text += " Nachteil: " + String(n["downside"])
		var src := "Schluesselknoten" if n["kind"] == "keystone" else "Talent"
		out.append(make("t" + id, 0 if id == "g_despair" and low else 1, String(n["name"]), text, src, Ui.tex("tal_" + String(n["icon"])) if String(n["icon"]) != "" else null))
	if hero.regen > 0.0:
		out.append(make("regen", 1, "Regeneration", "+%s Leben pro Sekunde." % _num(hero.regen, 2), "Talente und Ausruestung", Ui.tex("tal_215")))
	var heal: float = sim.gear.stat("heal_pct")
	if heal > 0.0:
		out.append(make("eqheal", 1, "Heilkraft", "Heilungen deiner Faehigkeiten wirken %s %% staerker." % _num(heal * 100.0, 1), "Ausruestung", _item_icon(sim, "heal_pct")))
	# debuffs: poison and roots of the bosses
	var boss := "Gegner"
	var lead: Dictionary = sim.bosses.lead()
	if not lead.is_empty():
		boss = String(lead["name"])
	if hero.poison_time > 0.0:
		out.append(make("poison", 2, "Gift", "Du verlierst %s Leben pro Sekunde." % _num(hero.poison_dps, 1), boss, Ui.tex("buff_glyph_0"), hero.poison_time))
	if hero.root_time > 0.0:
		out.append(make("root", 2, "Wurzeln", "Du bewegst dich nur mit einem Viertel deines Tempos.", boss, Ui.tex("buff_glyph_1"), hero.root_time))
	# the full time of a sign that names none: the longest time seen while it stands
	var keep := {}
	for o in out:
		if o["t"] <= 0.0:
			continue
		if o["d"] <= 0.0:
			o["d"] = maxf(_seen.get(o["key"], 0.0), o["t"])
		keep[o["key"]] = o["d"]
	_seen = keep
	# the kinds in the order of the bar, each in the order it was found
	var sorted: Array = []
	for k in 3:
		for o in out:
			if o["kind"] == k:
				sorted.append(o)
	return sorted

## The list for the HUD: built ten times a second, the times run on in between (buff_cached). late: seconds since.
static func cached(sim) -> Array:
	var now := Time.get_ticks_msec()
	if now - _at >= 100 or now < _at or _of != sim.get_instance_id():
		_cache = list(sim)
		_at = now
		_of = sim.get_instance_id()
	return _cache

static func late() -> float:
	return maxf(0.0, (Time.get_ticks_msec() - _at) / 1000.0)

static func time_text(t: float) -> String:
	return str(roundi(t)) if t >= 3.0 else _num(t, 1)

static func _num(v: float, dec: int) -> String:
	var s := ("%." + str(dec) + "f") % v
	if s.contains("."):
		s = s.rstrip("0").rstrip(".")
	return s.replace(".", ",")

## The sign of the first worn item that carries stat key (buff_item_icon).
static func _item_icon(sim, key: String) -> Texture2D:
	for slot in Gear.SLOTS:
		var it = sim.gear.worn.get(slot)
		if it is Dictionary and (it["stats"] as Dictionary).has(key):
			var kind: String = it["slot"]
			if kind == "weapon":
				kind = "weapon_" + sim.gear.klass
			return Ui.tex("eqi_" + kind)
	return Ui.tex("eqi_ring")

# ---------------------------------------------------------------- drawing

## One sign with its frame, clock, number and time (buff_sign). late: seconds since the list was built.
static func draw_sign(ci: CanvasItem, o: Dictionary, x: float, y: float, size: float, lt: float = 0.0, with_time: bool = true) -> void:
	var bad: bool = o["kind"] == 2
	var col := RED if bad else (GREY if o["kind"] == 1 else GOLD)
	var k := size / SIZE
	var rim := (3.0 if bad else 2.0) * k
	if bad:
		ci.draw_rect(Rect2(x - rim - 5.0 * k, y - rim - 5.0 * k, size + (rim + 5.0 * k) * 2.0, size + (rim + 5.0 * k) * 2.0), Color(RED, 0.18))
	ci.draw_rect(Rect2(x - rim - k, y - rim - k, size + (rim + k) * 2.0, size + (rim + k) * 2.0), VOID)
	ci.draw_rect(Rect2(x - rim, y - rim, size + rim * 2.0, size + rim * 2.0), col)
	ci.draw_rect(Rect2(x - k, y - k, size + k * 2.0, size + k * 2.0), VOID)
	var tex: Texture2D = o["icon"]
	if tex != null:
		ci.draw_texture_rect(tex, Rect2(x, y, size, size), false)
	var t: float = maxf(0.0, o["t"] - lt) if o["t"] > 0.0 else -1.0
	if t >= 0.0 and o["d"] > 0.0:
		var gone := 1.0 - clampf(t / o["d"], 0.0, 1.0)
		if gone > 0.0:
			_pie_gone(ci, x + size * 0.5, y + size * 0.5, size * 0.5, gone, Color(VOID, 0.72))   # the part already gone, clockwise from twelve
	if o["n"] > 0:
		Ui.text(ci, Ui.serif_b(), x + size - 3.0 * k, y + size - 9.0 * k, str(o["n"]), int(19.0 * k), Color.WHITE, 2, 0.9)
	if with_time and t >= 0.0:
		Ui.text(ci, Ui.serif_b(), x + size * 0.5, y + size + 14.0 * k, time_text(t), int(17.0 * k), TIME_BAD if bad else TIME_COL, 1, 0.9)

## The dark part of a square from twelve o'clock clockwise to the share gone (uk_pie).
static func _pie_gone(ci: CanvasItem, cx: float, cy: float, half: float, gone: float, col: Color) -> void:
	if gone >= 0.995:
		ci.draw_rect(Rect2(cx - half, cy - half, half * 2.0, half * 2.0), col)
		return
	var c := Vector2(cx, cy)
	var pts := PackedVector2Array([c])
	var a := gone * TAU
	var marks: Array = [0.0]
	for corner in [PI * 0.25, PI * 0.75, PI * 1.25, PI * 1.75]:
		if corner < a:
			marks.append(corner)
	marks.append(a)
	for m in marks:
		var d := Vector2(sin(m), -cos(m))
		pts.append(c + d * (half / maxf(absf(d.x), absf(d.y))))
	ci.draw_colored_polygon(pts, col)

## Where the signs of the HUD stand: from the minimap to the left, buffs in the first rows, debuffs below (buff_hud_draw).
## Returns [entry, rect] for each.
static func hud_layout(L: Array, x1: float, y0: float = 30.0) -> Array:
	var out: Array = []
	var xx := x1
	var yy := y0
	var col := 0
	var rowh := 58.0
	var prev := -1
	for i in L.size():
		var o: Dictionary = L[i]
		if o["kind"] == 2 and prev != 2:
			if i > 0:
				yy += rowh + GAP - 4.0
			xx = x1
			col = 0
			rowh = 58.0
		elif col >= PER_ROW:
			yy += rowh + GAP - 4.0
			xx = x1
			col = 0
			rowh = 58.0
		elif o["kind"] == 1 and prev == 0:
			xx -= 10.0                        # a small gap before the lasting ones
		if o["t"] > 0.0:
			rowh = 84.0                       # a row with times needs room for them
		xx -= SIZE
		out.append([o, Rect2(xx, yy, SIZE, SIZE)])
		xx -= GAP
		col += 1
		prev = o["kind"]
	return out

static func hud_draw(ci: CanvasItem, sim, x1: float) -> void:
	var lt := late()
	for e in hud_layout(cached(sim), x1):
		var r: Rect2 = e[1]
		draw_sign(ci, e[0], r.position.x, r.position.y, SIZE, lt)

## The signs under her card on the status tab (buff_menu_draw): rows of 30 under the ribbon "Wirkt auf dich".
## Returns [entry, rect] for each.
static func menu_layout(L: Array, x: float, y: float, w: float) -> Array:
	var out: Array = []
	var size := 30.0
	var gap := 9.0
	var per := maxi(1, floori((w + gap) / (size + gap)))
	var xx := x
	var yy := y + 44.0
	var col := 0
	var prev := -1
	for i in L.size():
		var o: Dictionary = L[i]
		if (o["kind"] == 2 and prev != 2 and i > 0) or col >= per:
			yy += size + gap + 2.0
			xx = x
			col = 0
		out.append([o, Rect2(xx, yy, size, size)])
		xx += size + gap
		col += 1
		prev = o["kind"]
	return out

## The hint of one sign (buff_tip_draw): name, what it does, where it comes from and how long it still lasts.
static func tip_lines(o: Dictionary) -> Array:
	var src: String = o["src"]
	if o["kind"] == 1:
		src += " | dauerhaft"
	elif o["t"] > 0.0:
		src += " | noch %s s" % time_text(o["t"])
	if o["n"] > 0 and o["kind"] != 0:
		src += " | %d Stapel" % int(o["n"])
	return [String(o["name"]), String(o["text"]), src]

static func tip_draw(ci: CanvasItem, o: Dictionary, at: Vector2, screen: Vector2) -> void:
	var L := tip_lines(o)
	var w := 320.0
	var pad := 14.0
	var f := Ui.sans()
	var th := f.get_multiline_string_size(L[1], HORIZONTAL_ALIGNMENT_LEFT, w - pad * 2.0, 16).y
	var h := pad + 24.0 + th + 10.0 + 18.0 + pad
	var xx := clampf(at.x, 8.0, screen.x - w - 8.0)
	var yy := minf(at.y, screen.y - h - 8.0)
	var r := Rect2(xx, yy, w, h)
	ci.draw_rect(r.grow(1.0), Color(0, 0, 0, 0.6))
	ci.draw_rect(r, Color("11141B"))
	ci.draw_rect(r, Color(Ui.GOLD_LO, 0.8), false, 1.0)
	Ui.text(ci, Ui.sans_b(), xx + pad, yy + pad + 9.0, L[0], 18, NAME_BAD if o["kind"] == 2 else Ui.GOLD_HI, 0, 0.5)
	ci.draw_multiline_string(f, Vector2(xx + pad, yy + pad + 24.0 + f.get_ascent(16)), L[1], HORIZONTAL_ALIGNMENT_LEFT, w - pad * 2.0, 16, -1, Ui.TEXT2)
	Ui.text(ci, Ui.sans(), xx + pad, yy + pad + 24.0 + th + 18.0, L[2], 14, Ui.MUTED, 0, 0.3)
