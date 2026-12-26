class_name Overlay
extends Control
## What lies on the world but under the HUD: damage numbers, the life bars of struck enemies and of elites, the
## small arc that shows when her roll is ready again, the marks of what she can use (hud_cues) and the sign over a
## resting guardian.

const NUMBER_LIFE := 0.7
const NUMBERS_MAX := 70
const NUMBER_JOIN := 0.35         # hits on one target within this time add up in its newest number
# where a number goes when others just appeared beside it: neighbours must not read as one long number
const NUMBER_APART := [Vector2(0, 0), Vector2(46, -22), Vector2(-46, -22), Vector2(0, -44), Vector2(70, 8), Vector2(-70, 8)]
const PACK_BLUE := Color(0.50, 0.72, 1.0)
const NEAR := 170.0               # HC_NEAR: closer than this the name and the action stand under a usable thing
const GUI := 1.5                  # sizes of the marks were set on the 1280 x 720 interface of the template
const PLACE_COL := Color8(0xb8, 0xe0, 0xa0)
const ARENA_COL := Color("f08a5f")
const WAVE_COL := Color("f0d080")
const RING_COL := Color8(198, 226, 240)
const PORTAL_HINT_COL := Color("b48cff")
const GUARD_TOP := 170.0           # the life bar of a guardian: 164 art pixels tall (figur.json standhoehe_px), and a gap
const SIGN_H := 178.0             # the sign floats this many art pixels over the feet of a resting guardian (sign_y)

var sim: Sim
var cam: Camera3D
var numbers: Array = []           # {id, x, y, top, amount, t, age, kind}, the oldest first
var _newest := {}                 # id of an enemy -> its newest number, while hits may still be added to it
var time := 0.0
var show_numbers := true

var hud: Hud                      # where its messages end (a cast bar high on the screen stays below them)

func setup(s: Sim, camera: Camera3D) -> void:
	sim = s
	cam = camera
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func handle(e: Dictionary) -> void:
	if e["t"] != "enemy_hit":
		return
	var id: int = e["id"]
	if Settings.numbers() == 2:
		return
	# Zusammengefasst (the default): hits on one target add up for a moment; Alle: each hit its own number
	var x: float = e["x"]
	var y: float = e["y"]
	var known: Variant = _newest.get(id) if Settings.numbers() == 1 else null
	if known != null and known["age"] < NUMBER_JOIN and not known["gone"]:
		known["amount"] += e["amount"]
		known["t"] = minf(known["t"], 0.12)
		known["x"] = x
		known["y"] = y
		known["kind"] = maxi(known["kind"], e["kind"])
		return
	if numbers.size() >= NUMBERS_MAX:
		numbers.pop_front()["gone"] = true
	var beside := 0
	for k in range(numbers.size() - 1, -1, -1):          # the newest first: behind the first old one all are older
		var m: Dictionary = numbers[k]
		if m["age"] >= 0.45:
			break
		if absf(m["x"] - x) < 40.0 and absf(m["y"] - y) < 40.0:
			beside += 1
	var fresh := {"id": id, "x": x, "y": y, "top": e["top"], "amount": e["amount"], "t": 0.0, "age": 0.0, "kind": e["kind"],
		"off": NUMBER_APART[beside % NUMBER_APART.size()], "gone": false}
	numbers.append(fresh)
	if _newest.size() > 400:
		_newest.clear()
		for m in numbers:
			_newest[m["id"]] = m
	_newest[id] = fresh

func _process(dt: float) -> void:
	time += dt
	var i := numbers.size() - 1
	while i >= 0:
		var m: Dictionary = numbers[i]
		m["t"] += dt
		m["age"] += dt
		if m["t"] >= NUMBER_LIFE:
			m["gone"] = true
			numbers.remove_at(i)
		i -= 1
	queue_redraw()

func _screen(x: float, y: float, h_px: float) -> Vector2:
	return cam.unproject_position(U.fig3(x, y, h_px) + Vector3(0, sim.map.floor_h(x, y) / U.UNITS_PER_M, 0))

## Where she stands on the screen, never far from its middle (the map over the game lies round that point).
func feet() -> Vector2:
	var S := get_viewport_rect().size
	return _screen(sim.hero.x, sim.hero.y, 0.0).clamp(S * 0.3, S * 0.7)

## A point art pixels over the feet as the figure shader draws it: two screen pixels per art pixel at 1080 lines,
## whatever the depth (U.fig3 leans toward the camera and lands too high on a tall figure).
func _art(x: float, y: float, art_px: float) -> Vector2:
	return _screen(x, y, 0.0) - Vector2(0.0, art_px * 2.0 * get_viewport_rect().size.y / 1080.0)

## The name of the coming mechanic as a bar over the boss (K79, Boss-Design E5): it fills while the attack warns.
func _cast_bars() -> void:
	for b in sim.bosses.list:
		if b["dying"] or String(b["cast"]) == "" or not (b["state"] in ["windup", "enrage"]):
			continue
		var def: BossDef = b["def"]
		var p := _screen(b["x"], b["y"], (def.bar_h if def.bar_h != 0.0 else def.height + 34.0) + float(b["lift"]))
		var q := clampf(float(b["cast_t"]) / maxf(0.05, float(b["cast_len"])), 0.0, 1.0)
		var w := maxf(220.0, Ui.text_w(Ui.hud_b(), b["cast"], 24) + 60.0)
		p.y = maxf(p.y, maxf(190.0, hud.messages_end if hud != null else 0.0))   # under the messages of the HUD
		var r := Rect2(roundf(p.x - w * 0.5), roundf(p.y), w, 6)
		Ui.fade_h(self, Rect2(r.position.x - 30, r.position.y - 34, w + 60, 46), Color(0.03, 0.02, 0.03, 0.62))
		Ui.text(self, Ui.hud_b(), p.x, r.position.y - 14, b["cast"], 24, Color("FFB38A"), 1, 0.9)
		draw_rect(r.grow(1.0), Ui.VOID)
		draw_rect(Rect2(r.position, Vector2(w * q, r.size.y)), Ui.GOLD if b["state"] != "enrage" else Color("FF5A48"))
		Ui.diamond(self, r.position.x - 10, r.position.y + 3, 4.5, Ui.GOLD_HI, Ui.VOID)
		Ui.diamond(self, r.end.x + 10, r.position.y + 3, 4.5, Ui.GOLD_HI, Ui.VOID)

## The boss test (F10, boss_test_draw_gui): the circles that hits measure, of every boss (and its parts) and of her.
var show_bodies := false

func _ring(x: float, y: float, r: float, col: Color, width: float = 2.0, under: Color = Color(0, 0, 0, 0)) -> void:
	var pts := PackedVector2Array()
	for k in 33:
		var a := k * TAU / 32.0
		pts.append(_screen(x + cos(a) * r, y - sin(a) * r, 0.0))
	if under.a > 0.0:
		draw_polyline(pts, under, width + 3.0, true)
	draw_polyline(pts, col, width, true)

func _bodies() -> void:
	for b in sim.bosses.list:
		var def: BossDef = b["def"]
		_ring(b["x"], b["y"], def.radius, Color("FF6F95"))
		for p in b["parts"]:
			_ring(p[0], p[1], p[2], Color("FF6F95", 0.7))
	_ring(sim.hero.x, sim.hero.y, Hero.BODY_R, Color("7AE3DE"))

## While the level closes, an arrow at the edge of the screen shows the way to the open gate of the boss place, or the
## next corner of the way round it (dwp_goal_arrow_draw, hc_goal_arrow): it sits where the line from her to the goal
## leaves the safe part of the screen, the word BOSS a little behind its tip; nothing while the goal is on screen.
func _goal_arrow() -> void:
	var g := sim.course.goal(sim)
	if g != Vector2.INF:
		_edge_arrow(g, Course.ARROW_COL, "BOSS")

## An arrow at the edge of the screen toward the goal g with its word a little behind the tip (hc_goal_arrow); true
## while the goal is on screen (no arrow then).
func _edge_arrow(g: Vector2, col: Color, word: String) -> bool:
	var vs := get_viewport_rect().size
	var top := 196.0 if not sim.bosses.lead().is_empty() else 120.0
	var S := Rect2(34.0, top, vs.x - 74.0, vs.y - 200.0 - top)
	var g3 := U.fig3(g.x, g.y, 0.0) + Vector3(0, sim.map.floor_h(g.x, g.y) / U.UNITS_PER_M, 0)
	var behind := cam.is_position_behind(g3)
	var q := cam.unproject_position(g3)
	if not behind and S.has_point(q) and not _hole().has_point(q):
		return true
	if _map_lies():
		return false
	var h := _screen(sim.hero.x, sim.hero.y, 0.0)
	var p := Vector2(clampf(h.x, S.position.x + 1.0, S.end.x - 1.0), clampf(h.y, S.position.y + 1.0, S.end.y - 1.0))
	var d := (q - p).normalized() if not behind else Vector2(g.x - sim.hero.x, g.y - sim.hero.y).normalized()
	if d == Vector2.ZERO:
		return false
	var tip := p + d * _edge(p, d, S, _hole())
	var a := 0.85 + 0.15 * sin(time * 1000.0 / 220.0)
	_arrow(tip, d, col, a)
	var w := tip - d * 64.0
	var ww := Ui.text_w(Ui.serif_b(), word, 20)
	Ui.fade_h(self, Rect2(w.x - ww * 0.5 - 22.0, w.y - 14.0, ww + 44.0, 28.0), Color(0.02, 0.015, 0.03, 0.6 * a), 0.3)
	Ui.text(self, Ui.serif_b(), w.x, w.y, word, 20, Color(col, a), 1, 0.9)
	return false

## The way down while it is open (mev_portal_hint_draw): out of view an arrow in its violet at the edge of the screen
## with ABSTIEG behind it; in view its glow and its name on a plate before the arch, and while she stands in it a ring
## at her feet that fills over the time to the next stage.
func _portal_hint() -> void:
	var M := sim.mev
	if not M.on or not M.portal_open or M.portal.is_empty():
		return
	var P := Vector2(M.portal["x"], M.portal["y"])
	if not _edge_arrow(P, PORTAL_HINT_COL, "ABSTIEG"):
		return
	var g3 := U.to3(P.x, P.y, sim.map.floor_h(P.x, P.y))
	if cam.is_position_behind(g3):
		return
	var q := cam.unproject_position(g3)
	_glow(q, PORTAL_HINT_COL)
	_plate(q, "WEG NACH UNTEN", "hineintreten", PORTAL_HINT_COL, U.pdist(sim.hero.x, sim.hero.y, P.x, P.y) < NEAR)
	var f := clampf(M.portal_t / MapEvents.PORTAL_SECONDS, 0.0, 1.0)
	if f > 0.0:
		var c := _screen(sim.hero.x, sim.hero.y, 0.0)
		draw_arc(c, 24.0 * GUI, 0.0, TAU, 40, Color(0, 0, 0, 0.45), 3.0 * GUI, true)
		draw_arc(c, 24.0 * GUI, -PI * 0.5, -PI * 0.5 + TAU * f, 40, PORTAL_HINT_COL, 3.0 * GUI, true)

## The map over the game shows the ways itself, at its own rim: no second arrow beside it.
func _map_lies() -> bool:
	return hud != null and hud.map_on

## The corner of the minimap, or the column of the map while it lies over the game.
func _hole() -> Rect2:
	return hud.map_hole if hud != null else Hud.MAP_HOLE

## The arrow at the edge of the screen with its tip at tip, pointing along d (spr_uk_way of the K75 kit).
func _arrow(tip: Vector2, d: Vector2, col: Color, a: float) -> void:
	var n := Vector2(-d.y, d.x)
	var shape := PackedVector2Array([tip, tip - d * 34.0 + n * 17.0, tip - d * 24.0, tip - d * 34.0 - n * 17.0])
	var mid := tip - d * 22.0
	var halo := PackedVector2Array()
	for v in shape:
		halo.append(mid + (v - mid) * 1.45)
	draw_colored_polygon(halo, Color(0.02, 0.015, 0.03, 0.55 * a))   # a dark ground, so it reads on bright leaves and stone
	var rim := shape.duplicate()
	rim.append(tip)
	draw_colored_polygon(shape, Color(col, a))
	draw_polyline(rim, Color(0.02, 0.015, 0.03, 0.9 * a), 2.5, true)

## Distance from p inside S along d to the edge of S, or to the hole when the ray meets it first (map_marker_edge).
static func _edge(p: Vector2, d: Vector2, S: Rect2, hole: Rect2) -> float:
	var tx := (S.end.x - p.x) / d.x if d.x > 0.0001 else ((S.position.x - p.x) / d.x if d.x < -0.0001 else 99999.0)
	var ty := (S.end.y - p.y) / d.y if d.y > 0.0001 else ((S.position.y - p.y) / d.y if d.y < -0.0001 else 99999.0)
	var t := maxf(0.0, minf(tx, ty))
	var t0 := 0.0                                  # slab test of the ray against the hole
	var t1 := t
	var hit := true
	if absf(d.x) < 0.0001:
		hit = p.x >= hole.position.x and p.x <= hole.end.x
	else:
		var ax := (hole.position.x - p.x) / d.x
		var bx := (hole.end.x - p.x) / d.x
		t0 = maxf(t0, minf(ax, bx))
		t1 = minf(t1, maxf(ax, bx))
	if absf(d.y) < 0.0001:
		hit = hit and p.y >= hole.position.y and p.y <= hole.end.y
	else:
		var ay := (hole.position.y - p.y) / d.y
		var by := (hole.end.y - p.y) / d.y
		t0 = maxf(t0, minf(ay, by))
		t1 = minf(t1, maxf(ay, by))
	if hit and t0 <= t1:
		t = t0
	return t

## Her marks in the run (map_marker_hud_draw): one on screen stands at its place, one off it has an arrow in its colour
## at the edge with its small pin behind; none in the corner of the minimap.
func _markers() -> void:
	var M: Array = sim.markers.list
	if M.is_empty():
		return
	var S := _safe()
	var hole := _hole()
	var h := _screen(sim.hero.x, sim.hero.y, 0.0)
	var p := Vector2(clampf(h.x, S.position.x + 1.0, S.end.x - 1.0), clampf(h.y, S.position.y + 1.0, S.end.y - 1.0))
	var now := Time.get_ticks_msec()
	var a := 0.85 + 0.15 * sin(time * 1000.0 / 220.0)
	for m in M:
		var mx: float = m["x"]
		var my: float = m["y"]
		var g3 := U.to3(mx, my, sim.map.floor_h(mx, my))
		var behind := cam.is_position_behind(g3)
		var q := cam.unproject_position(g3)
		if not behind and S.has_point(q) and not hole.has_point(q):
			MapLand.marker(self, m, q.x, q.y, now, 46.0)
			continue
		if _map_lies():
			continue
		var d := (q - p).normalized() if not behind else Vector2(mx - sim.hero.x, my - sim.hero.y).normalized()
		if d == Vector2.ZERO:
			continue
		var t := _edge(p, d, S, hole)
		_arrow(p + d * t, d, MapMarkers.COLS[int(m["col"])], a)
		var b := p + d * (t - 69.0)                 # which mark: its small pin behind the arrow
		MapLand.marker(self, m, b.x, b.y + 13.0, now, 30.0)

## The safe part of the screen for marks and arrows: under the time or the bar of a boss, above the globes and the
## plate (map_marker_screen).
func _safe() -> Rect2:
	var vs := get_viewport_rect().size
	var top := 196.0 if not sim.bosses.lead().is_empty() else 120.0
	return Rect2(34.0, top, vs.x - 74.0, vs.y - 200.0 - top)

## Everything she can use glows with a soft ring on the ground; near her its name and what to do stand on a dark plate
## (hc_marks_draw): a chest, a place of the run she has found and not yet explored (with the ring of her standing in
## it), an element orb, a find of equipment.
func _marks() -> void:
	var L: Array = []               # [x, y, colour, name, action, progress 0..1 or -1]
	for p in sim.pickups.list:
		if p["kind"] == "chest":
			L.append([p["x"], p["y"], Ui.GOLD_HI, "TRUHE", "beruehren zum Oeffnen", -1.0])
		elif p["kind"] == "rune":
			L.append([p["x"], p["y"], RuneSigns.col(p["rune"]), "RUNE" if p["rune"] == "" else Runes.stone(p["rune"]).to_upper(), "aufnehmen", -1.0])
	for o in sim.places.list:
		if o["found"] and not o["done"] and sim.places.explore_kind(o["kind"]):
			L.append([o["x"], o["y"], PLACE_COL, Places.NAMES[o["kind"]], "stehen bleiben: erkunden", float(o["t"]) / Places.RUIN_SECONDS])
			if o["t"] > 0.0:
				_ring(o["x"], o["y"], Places.RUIN_RADIUS * float(o["t"]) / Places.RUIN_SECONDS, Color(RING_COL, 0.8), 3.0, Color(0, 0, 0, 0.35))
	for e in sim.mev.list:                  # an arena or a wave circle that still waits
		if e["state"] != "idle" or sim.time >= MapEvents.UNTIL:
			continue
		if e["kind"] == "arena":
			L.append([e["dx"], e["dy"], ARENA_COL, "ARENA", "hineintreten: der Waechter erwacht", -1.0])
		else:
			L.append([e["x"], e["y"], WAVE_COL, "WELLENKREIS", "hineintreten: drei Wellen", -1.0])
	for d in sim.gear.drops:
		L.append([d["x"], d["y"], Gear.RARITY_COL[int(d["item"]["rarity"])], String(d["item"]["name"]).to_upper(), "aufnehmen", -1.0])
	if L.is_empty():
		return
	var S := _safe()
	var hero := sim.hero
	var plate: Array = []                  # only the nearest thing shows its plate: several on a heap would cover each other
	var plate_d := NEAR
	for m in L:
		var g3 := U.to3(m[0], m[1], sim.map.floor_h(m[0], m[1]))
		if cam.is_position_behind(g3):
			continue
		var q := cam.unproject_position(g3)
		if not S.has_point(q):
			continue
		var col: Color = m[2]
		_glow(q, col)
		var c := q + Vector2(0, -3)
		var prog: float = m[5]
		if prog > 0.0:
			draw_arc(c, 15.0 * GUI, 0.0, TAU, 40, Color(0, 0, 0, 0.45), 3.0 * GUI, true)
			draw_arc(c, 15.0 * GUI, -PI * 0.5, -PI * 0.5 + TAU * clampf(prog, 0.0, 1.0), 40, col, 3.0 * GUI, true)
		var dist := U.pdist(hero.x, hero.y, m[0], m[1])
		if dist < plate_d:
			plate_d = dist
			plate = [q, m[3], m[4], col]
	if not plate.is_empty():
		_plate(plate[0], plate[1], plate[2], plate[3], true)

## The soft ring of a usable thing at q (hc_glow): two rings breathing in its colour.
func _glow(q: Vector2, col: Color) -> void:
	var pu := 0.5 + 0.5 * sin(time * 1000.0 / 260.0 + q.x * 0.01)
	var c := q + Vector2(0, -3)
	draw_arc(c, (15.0 + 3.0 * pu) * GUI, 0.0, TAU, 40, Color(col, 0.35 + 0.35 * pu), 3.0 * GUI, true)
	draw_arc(c, (24.0 + 5.0 * pu) * GUI, 0.0, TAU, 48, Color(col, 0.12 + 0.12 * pu), 2.0 * GUI, true)

## Its name and what to do on a dark plate under q, and under her feet when she is near it (hc_plate).
func _plate(q: Vector2, nm: String, act: String, col: Color, near: bool) -> void:
	var hero := sim.hero
	var w := maxf(Ui.text_w(Ui.serif_b(), nm, 20), Ui.text_w(Ui.hud(), act, 16)) + 42.0
	var top := q.y + 18.0
	var hf := U.to3(hero.x, hero.y, sim.map.floor_h(hero.x, hero.y))
	if near and not cam.is_position_behind(hf):
		top = maxf(top, cam.unproject_position(hf).y + 30.0)
	var r := Rect2(roundf(q.x - w * 0.5), roundf(top), w, 63.0)
	if r.intersects(Hud.SIGNS):              # never on the row of her hits: then over it
		r.position.y = Hud.SIGNS.position.y - r.size.y - 4.0
	draw_rect(r, Color(Color8(0x10, 0x0c, 0x16), 0.82))
	draw_rect(r, Color(col, 0.55), false, 1.5)
	Ui.text(self, Ui.serif_b(), q.x, r.position.y + 20.0, nm, 20, col, 1, 0.8)
	Ui.text(self, Ui.hud(), q.x, r.position.y + 45.0, act, 16, Color8(0xe9, 0xdc, 0xc0), 1, 0.8)

## The sign over a resting guardian (guardian_sign_draw): six pictures in a slow beat, it floats while it rests and
## fades while it rises.
func _signs() -> void:
	var H := sim.horde
	var kind := "wald" if sim.map.world == "wald" else "schrein"
	var k := 2.0 * get_viewport_rect().size.y / 1080.0           # screen pixels of an art pixel, as on the figure
	var ms := int(time * 1000.0)
	for i in H.count:
		if H.flags[i] & Horde.F_GUARDIAN == 0 or H.flags[i] & Horde.F_REST == 0 or H.hp[i] <= 0.0:
			continue
		var a := 1.0 if H.wake_t[i] < 0.0 else 1.0 - clampf(H.wake_t[i] / Horde.GD_AWAKEN, 0.0, 1.0)
		var tex := Ui.tex("guardian_sign_%s_%d" % [kind, (ms / 125) % 6])
		if tex == null:
			return
		var p := _art(H.x[i], H.y[i], SIGN_H + float((ms / 600) % 2))
		var sz := 48.0 * k
		draw_texture_rect(tex, Rect2(roundf(p.x - sz * 0.5), roundf(p.y - sz * 47.0 / 48.0), sz, sz), false, Color(1, 1, 1, a))

## The whisper of the story over the head of its skeleton (Story): small and without a frame.
func _whisper(bar_rise: float) -> void:
	var a := sim.story.whisper_alpha()
	if a <= 0.0:
		return
	var Q: Dictionary = sim.story.whisper
	var p := _screen(Q["x"], Q["y"], 0.0) - Vector2(0.0, float(Q["top"]) * bar_rise + 34.0)
	var w := Ui.text_w(Ui.book(), Q["text"], 30)
	Ui.fade_h(self, Rect2(p.x - w * 0.5 - 34.0, p.y - 19.0, w + 68.0, 38.0), Color(0.02, 0.015, 0.03, 0.72 * a), 0.35)
	Ui.text(self, Ui.book(), p.x, p.y, Q["text"], 30, Color(Chronicle.INK, a), 1, 0.85)

## The abilities of a pack in its colour, small and without a frame.
func _pack_name(abils: Array, x: float, y: float, size: int, col: Color) -> void:
	var line := " + ".join(abils.map(func(a): return String(FoePacks.POOL[a]["name"]).to_upper()))
	if line == "":
		return
	var tw := Ui.text_w(Ui.hud_b(), line, size)
	x = clampf(x, tw * 0.5 + 14.0, maxf(tw * 0.5 + 14.0, get_rect().size.x - tw * 0.5 - 14.0))       # never cut off at the edge
	y = maxf(y, 20.0)
	Ui.fade_h(self, Rect2(x - tw * 0.5 - 20.0, y - 13.0, tw + 40.0, 26.0), Color(0.02, 0.015, 0.03, 0.72), 0.3)
	Ui.text(self, Ui.hud_b(), x, y, line, size, col, 1, 0.9)

## One of a blue pack carries the name of what they all can do.
func _blue_names(view: Rect2, bar_rise: float) -> void:
	var H := sim.horde
	for P in sim.foe_packs.packs.values():
		if P["sort"] != FoePacks.BLUE:
			continue
		var i := H.index_of(P["sign"])
		if i < 0 or H.hp[i] <= 0.0 or not view.has_point(Vector2(H.x[i], H.y[i])):
			continue
		var top := maxf(45.0, 40.0 * H.scale[i] * Horde.BASE_TOP[H.kind[i]] + 6.0) + H.lift[i]
		var p := _screen(H.x[i], H.y[i], 0.0) - Vector2(0.0, top * bar_rise)
		_pack_name(P["abils"], p.x, p.y - 24.0, 20, PACK_BLUE)

func _draw() -> void:
	if sim == null:
		return
	if show_bodies:
		_bodies()
	var H := sim.horde
	var hero := sim.hero
	var view := U.view_rect(hero.x, hero.y, -40.0)
	# life bars: struck enemies, and every elite with the names of its abilities. Straight over the feet, as high as a point
	# at that height shows in the middle of the picture: U.fig3 leans tall ones up and, at the sides, outward
	var bar_rise := (_screen(hero.x, hero.y, 0.0).y - _screen(hero.x, hero.y, 100.0).y) / 100.0
	var plates: Array = []
	for i in H.count:
		var elite := H.flags[i] & Horde.F_ELITE != 0
		if H.hp[i] <= 0.0 or (not elite and H.hp_trail[i] >= H.max_hp[i]) or not view.has_point(Vector2(H.x[i], H.y[i])) or H.flags[i] & Horde.F_BOSS != 0:
			continue                                     # a boss has its bar in the HUD
		var top := maxf(45.0, 40.0 * H.scale[i] * Horde.BASE_TOP[H.kind[i]] + 6.0) + H.lift[i]
		var p := _screen(H.x[i], H.y[i], 0.0) - Vector2(0.0, top * bar_rise)
		if H.kind[i] == Horde.K_GUARDIAN:              # that tall, U.fig3 leans up and out: by its art pixels instead
			p = _art(H.x[i], H.y[i], GUARD_TOP + H.lift[i])
		var w := 116.0 if elite else 34.0
		var h := 10.0 if elite else 4.0
		var r := Rect2(roundf(p.x - w * 0.5), roundf(p.y - h), w, h)
		draw_rect(r.grow(1.0), Color(0.02, 0.015, 0.03, 0.85))
		var part := clampf(H.hp[i] / H.max_hp[i], 0.0, 1.0)
		var tr := clampf(H.hp_trail[i] / H.max_hp[i], 0.0, 1.0)
		if tr > part:
			draw_rect(Rect2(r.position, Vector2(w * tr, h)), Ui.GOLD)
		draw_rect(Rect2(r.position, Vector2(w * part, h)), Color("FF7A3C") if elite else Ui.HP)
		if elite:
			var E: Dictionary = H.elites[H.ids[i]]
			draw_rect(r.grow(1.0), Ui.GOLD_LO, false, 1.0)
			plates.append([E["traits"], p.x, r.position.y - 20.0])
		if H.shield[i] > 0.0:
			draw_rect(Rect2(r.position + Vector2(0, -5 if elite else -3), Vector2(w * H.shield[i] / H.shield_max[i], 3 if elite else 2)), Color(0.62, 0.86, 1.0))
	_whisper(bar_rise)
	_cast_bars()
	# the roll: an arc at her feet fills while it is not ready
	if hero.dodge_cooldown > 0.0 and not sim.over:
		var f := _screen(hero.x, hero.y, -8.0)
		var q := 1.0 - hero.dodge_cooldown / Hero.DODGE_COOLDOWN
		draw_arc(f, 26.0, PI * 0.15, PI * 0.85, 20, Color(0, 0, 0, 0.45), 4.0, true)
		draw_arc(f, 26.0, PI * 0.85 - PI * 0.7 * q, PI * 0.85, 20, Color(0.8, 0.9, 1.0, 0.85), 2.5, true)
	if not sim.over:
		_marks()
		_signs()
		_markers()
		_goal_arrow()
		_portal_hint()
	if show_numbers:
		_numbers()
	for n: Array in plates:                              # over the numbers: they rise from the same heads
		_pack_name(n[0], n[1], n[2], 22, Ui.GOLD_HI)
	_blue_names(view, bar_rise)

func _numbers() -> void:
	for m in numbers:
		var t: float = m["t"]
		var rise := 26.0 * (1.0 - (1.0 - t / NUMBER_LIFE) * (1.0 - t / NUMBER_LIFE))
		var p2: Vector2 = _screen(m["x"], m["y"], float(m["top"]) + 8.0) - Vector2(0, rise) + m["off"]
		var amount := int(roundf(m["amount"]))
		var size := clampi(22 + int(sqrt(float(amount)) * 0.45), 22, 44)
		var pop := 1.0 + 0.4 * clampf(1.0 - t / 0.09, 0.0, 1.0)
		var a := clampf((NUMBER_LIFE - t) / 0.2, 0.0, 1.0)
		var col := Color(1.0, 0.98, 0.94) if int(m["kind"]) <= 0 else (Color(1.0, 0.72, 0.36) if int(m["kind"]) == 1 else Ui.element_col(int(m["kind"]) - 1))
		Ui.text(self, Ui.cond_b(), p2.x, p2.y, str(amount), int(size * pop), Color(col, a), 1, 0.9)
