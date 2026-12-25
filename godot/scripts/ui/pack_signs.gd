class_name PackSigns
extends RefCounted
## The signs of the packages of her hits (Packs, user 25.12.2026: the forms must be easy to see and joined to the rest
## of the interface). Hud draws the three of them over the bar: the form in a diamond that fills with the hits that
## landed, its name, three points, and on a package she does not have yet the boss that brings it. The package she is in
## stands bright and larger, and glows when the Ladungshieb is ready. What the Ladungshieb throws in the element of the
## second orb (Packs.second) has the colour of that element. The window of a new package (Screens) shows each form as a
## small moving picture (scene).

const Y := 792.0                  # the middle of the row, over the line of experience
const STEP := 196.0               # from one package to the next
const R := 31.0
const R_NOW := 40.0
const ROW := Rect2(Hud.W * 0.5 - 290.0, Y - 46.0, 720.0, 92.0)     # the plates of the map keep off it (Overlay)
const DARK := Color(0.07, 0.055, 0.07, 0.96)
const LOCKED := Color(0.62, 0.58, 0.52)
const RED := Color("E64646")
const EMPTY := Color(0.17, 0.145, 0.15, 0.95)

## The middle of the diamond of package p.
static func spot(p: int) -> Vector2:
	return Vector2(Hud.W * 0.5 + (p - 1) * STEP - 44.0, Y)

## The package whose sign lies at this point of the screen, -1 without one.
static func at(q: Vector2) -> int:
	for p in Packs.COUNT:
		var c := spot(p)
		if absf(q.x - c.x) + absf(q.y - c.y) <= R_NOW + 4.0:
			return p
	return -1

## The package she is in: that of the strike that runs, else the next one.
static func current(P: Packs) -> int:
	return P.pack if P.now.is_empty() else int(P.now["pack"])

## The form of package p: "finale" for the third.
static func form_of(P: Packs, p: int) -> String:
	return "finale" if p >= P.muster.size() else P.muster[p]

static func name_of(form: String) -> String:
	return "Finale" if form == "finale" else String(Packs.MUSTER_NAMES[form])

## The colours of the orbs in the sign of package p: [of its ability, of the second orb (-1 without one)], for the
## finale one per ability.
static func orbs(sim: Sim, p: int) -> Array:
	var P := sim.packs
	if p >= P.muster.size():
		return sim.abilities.active.map(func(f: Form) -> int: return f.el if P.twin(f) == null else P.twin(f).el)
	var f := P.spell(sim, p)
	if f == null:
		return [-1, -1]
	return [f.el, -1 if P.twin(f) == null else P.twin(f).el]

## Everything the sign of package p shows (HudPart).
static func state(sim: Sim, p: int) -> Array:
	var P := sim.packs
	var here := current(P) == p
	var hot := here and (P.charged() if P.now.is_empty() else int(P.now["hit"]) == Packs.NEED)
	var lost: int = P.broken_n if here and sim.time - P.broken_at < 0.8 else 0      # so many points a hit on her took
	return [p < P.got, form_of(P, p), here, (Packs.NEED if hot else P.points) if here else 0, hot, lost, orbs(sim, p)]

## Draws package p: `pop` 0..1 swells it for a moment (a charge, a new package).
static func draw(ci: CanvasItem, sim: Sim, p: int, pop: float, beat: float) -> void:
	var S := state(sim, p)
	var c := spot(p)
	var here: bool = S[2] and S[0]
	var r := (R_NOW if here else R) * (1.0 + 0.16 * pop)
	Ui.fade_h(ci, Rect2(c.x - 54.0, Y - 34.0, 186.0, 68.0), Color(0.02, 0.015, 0.025, 0.84 if here else 0.74), 0.2)     # dark enough for the numbers of the fight behind it
	var tx := c.x + R_NOW + 8.0
	if not S[0]:
		Ui.diamond(ci, c.x, c.y, r, Color(DARK, 0.85), Color(LOCKED, 0.55))
		mark(ci, c, r / 38.0, S[1], Color(LOCKED, 0.55), [])
		Ui.text(ci, Ui.cond_b(), tx, Y - 12.0, "PAKET %d" % (p + 1), 18, Color(Ui.TEXT2, 0.9), 0, 0.9)
		Ui.text(ci, Ui.cond_b(), tx, Y + 11.0, "Boss %d:00" % Packs.minute_of(p), 21, Color(Ui.TEXT2, 0.95), 0, 0.9)
		return
	var hot: bool = S[4]
	var lost: int = S[5]
	if hot:
		Ui.diamond(ci, c.x, c.y, r + 6.0 + 4.0 * beat, Color(Ui.GOLD_HI, 0.26))
	Ui.diamond(ci, c.x, c.y, r, DARK, RED if lost > 0 else (Ui.GOLD_HI if here else Ui.GOLD))
	var part: float = S[3] / float(Packs.NEED)
	if part > 0.0:
		ci.draw_colored_polygon(_filled(c, r - 2.0, part), Color(Ui.GOLD, 0.8 if hot else 0.55))
	mark(ci, c, r / 38.0, S[1], Color.WHITE if hot else (Ui.GOLD_HI if here else Color(Ui.GOLD_HI, 0.8)), S[6])
	Ui.text(ci, Ui.cond_b(), tx, Y - 13.0, name_of(S[1]).to_upper(), 25 if here else 20, Color.WHITE if hot else (Ui.GOLD_HI if here else Ui.TEXT2), 0, 0.9)
	for i in Packs.NEED:
		var on: bool = i < int(S[3])
		point(ci, Vector2(tx + 9.0 + i * 23.0, Y + 13.0), 9.0 if on else 7.5, Ui.GOLD_HI if on else EMPTY, Ui.GOLD if here else Ui.GOLD_LO.lightened(0.15), not on and i < lost)

## A point of a charge; `broken`: a hit on her just took it, its two halves lie apart, red and hollow.
static func point(ci: CanvasItem, c: Vector2, r: float, col: Color, rim: Color, broken: bool) -> void:
	if not broken:
		Ui.diamond(ci, c.x, c.y, r, col, rim)
		return
	for side in [-1.0, 1.0]:
		var o := c + Vector2(side * 2.5, -side * 1.5)
		ci.draw_polyline(PackedVector2Array([o + Vector2(0, -r), o + Vector2(side * r, 0), o + Vector2(0, r)]), RED, 2.0, true)

## The sign of a form at c, k times its size in a diamond of 38. `els`: orbs(); the second orb takes its turns.
static func mark(ci: CanvasItem, c: Vector2, k: float, form: String, col: Color, els: Array) -> void:
	var second: int = els[1] if els.size() == 2 and form != "finale" else -1
	var mixed := col if second < 0 else Ui.gem_col(second).lightened(0.25)
	match form:
		"finale":
			for i in 3:
				Ui.gem(ci, c + Vector2(0, -13.0 * k).rotated(i * TAU / 3.0), int(els[i]) if i < els.size() else -1, 8.0 * k)
		"faecher":
			for i in 3:
				var d := Vector2(0, -1).rotated((i - 1) * 0.6)
				ci.draw_line(c + (Vector2(0, 17) + d * 8.0) * k, c + (Vector2(0, 17) + d * 36.0) * k, mixed if i == 1 else col, 4.0 * k, true)
		"echo":
			for i in 3:
				ci.draw_arc(c + Vector2(-16.0 + i * 11.0, 0) * k, 13.0 * k, -1.0, 1.0, 10, mixed if i == 1 and second >= 0 else Color(col, col.a * (1.0 - i * 0.28)), 4.0 * k, true)
		_:
			for i in 8:
				var d := Vector2(0, -1).rotated(i * TAU / 8.0)
				ci.draw_line(c + d * 8.0 * k, c + d * 23.0 * k, mixed if i % 2 == 1 else col, 3.5 * k, true)

## The lower `part` (0..1) of the diamond with half height r round c.
static func _filled(c: Vector2, r: float, part: float) -> PackedVector2Array:
	var y := r - 2.0 * r * clampf(part, 0.02, 1.0)      # the level, seen from the middle
	var w := r - absf(y)
	var out := PackedVector2Array([c + Vector2(-w, y), c + Vector2(w, y)])
	if y < 0.0:
		out.append(c + Vector2(r, 0))
	out.append(c + Vector2(0, r))
	if y < 0.0:
		out.append(c + Vector2(-r, 0))
	return out

# ---------------------------------------------------------------- the moving picture of a form

const LOOP := 2.3                 # seconds of one round: she gathers, the Ladungshieb goes off, it strikes
const OFF := 0.4                  # it goes off
const FLY := 0.95                 # so long a spell flies

## What a form does, as a small moving picture in r (time t): she stands below (all around: in the middle), the spells
## fly to the enemies. `icon` is the symbol of the ability it throws (null: a plain orb), el and el2 its two orbs.
static func scene(ci: CanvasItem, r: Rect2, form: String, t: float, icon: Texture2D, el: int, el2: int) -> void:
	ci.draw_rect(r, Color(0.03, 0.03, 0.045, 1.0))
	Ui.fade_v(ci, Rect2(r.position + Vector2(0, r.size.y * 0.45), Vector2(r.size.x, r.size.y * 0.55)), Color(0.2, 0.17, 0.12, 0.0), Color(0.2, 0.17, 0.12, 0.35))
	var q := fposmod(t, LOOP)
	var round_her := form == "rundum"
	var me := r.get_center() if round_her else Vector2(r.get_center().x, r.end.y - 34.0)
	var way := r.size.y * 0.5 - 26.0 if round_her else r.size.y - 78.0
	var shots: Array = []                 # [direction, delay]
	match form:
		"faecher":
			shots = [[0.0, 0.0], [-0.5, 0.0], [0.5, 0.0]]
		"echo":
			shots = [[0.0, 0.0], [0.0, 0.3], [0.0, 0.6]]
		_:
			for i in 8:
				shots.append([i * TAU / 8.0, 0.0])
	# the enemies: one where every shot ends, struck bright
	var foes := {}
	for s in shots:
		var hit: bool = q > OFF + s[1] + FLY - 0.05 and q < OFF + s[1] + FLY + 0.22
		foes[s[0]] = foes.get(s[0], false) or hit
	for a in foes:
		var p := me + Vector2(0, -way - 12.0).rotated(a)
		ci.draw_line(me + Vector2(0, -24.0).rotated(a), me + Vector2(0, -way + 4.0).rotated(a), Color(Ui.GOLD_HI, 0.22), 2.0, true)     # the way it flies: the form reads in a still too
		Ui.diamond(ci, p.x, p.y, 11.0, Color.WHITE if foes[a] else Color("7A2A2A"), Color("E08A6A"))
	# where they fly, faint: the form reads in a still too (the Echo: three on one way)
	for i in shots.size():
		var g0 := me + Vector2(0, -20.0 - (way - 26.0) * (0.25 + 0.27 * i if form == "echo" else 0.55)).rotated(shots[i][0])
		ci.draw_circle(g0, 12.0, Color(Ui.GOLD_HI, 0.10))
		ci.draw_arc(g0, 12.0, 0.0, TAU, 24, Color(Ui.GOLD_HI, 0.34), 1.5, true)
	# she: a golden point, her light grows until it goes off
	var g := clampf(q / OFF, 0.0, 1.0) if q < OFF else clampf(1.0 - (q - OFF) / 0.25, 0.0, 1.0)
	ci.draw_circle(me, 15.0 + 15.0 * g, Color(Ui.GOLD_HI, 0.10 + 0.22 * g))
	Ui.diamond(ci, me.x, me.y, 13.0, Ui.GOLD_HI, Color.WHITE)
	for i in shots.size():
		var k: float = (q - OFF - shots[i][1]) / FLY
		if k <= 0.0 or k >= 1.0:
			continue
		var two := el2 >= 0 and el2 != el and Packs.second(i, form == "faecher")
		var col := Ui.gem_col(el2 if two else el) if (el2 if two else el) >= 0 else Ui.GOLD_HI
		var p := me + Vector2(0, -20.0 - (way - 26.0) * k).rotated(shots[i][0])
		for j in 4:                       # its wake
			var b := me + Vector2(0, -20.0 - (way - 26.0) * maxf(0.0, k - 0.05 * (j + 1))).rotated(shots[i][0])
			ci.draw_circle(b, 10.0 - j * 2.0, Color(col, 0.26 - j * 0.05))
		ci.draw_circle(p, 19.0, Color(col, 0.28))
		if icon != null and not two:
			ci.draw_texture_rect(icon, Rect2(p - Vector2(17, 17), Vector2(34, 34)), false)
		else:
			ci.draw_circle(p, 10.0, col)
			ci.draw_circle(p, 5.0, col.lightened(0.6))
	ci.draw_rect(r, Color(Ui.GOLD_LO, 0.9), false, 1.0)
