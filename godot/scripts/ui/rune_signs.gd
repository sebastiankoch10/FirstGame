class_name RuneSigns
extends RefCounted
## How the runes look (Runes, user 26.12.2026): polished stones in a metal setting, each with its colour and a glowing sign
## cut in (pictures of tests/tools/ui/runes.py, large and small); the row of stones an ability carries; the small moving
## picture of an ability with its runes (cards and window).

const COL := {"faecher": Color("F2B63A"), "echo": Color("4FB4FF"), "salve": Color("FF7030"), "rundum": Color("B07BFF"), "splitter": Color("D8D2C2"),
	"spur": Color("5CCB5A"), "sprung": Color("2FD8C4"), "sog": Color("6A78FF"), "zuender": Color("FF4030"), "riese": Color("D08A48"),
	"ausweichen": Color("BFE040"), "vergeltung": Color("FF5AA4"), "blut": Color("D8203F"), "schutz": Color("86B4E6")}
const SMALL := 21.0                # up to this radius the small pictures: a bolder sign in a simple setting
const NO_COL := Color("E3BD72")    # a rune still to be chosen
static func col(r: String) -> Color:
	return COL.get(r, NO_COL)

static func _pic(ci: CanvasItem, c: Vector2, r: float, name: String, mod: Color = Color.WHITE) -> void:
	ci.draw_texture_rect(Ui.tex("rune_" + name + ("_s" if r <= SMALL else "")), Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), false, mod)

## The stone of rune r at c, r with its setting. glow 0..1: its light. An unknown rune ("?") is an empty setting.
static func stone(ci: CanvasItem, c: Vector2, r: float, rune: String, glow: float = 0.0) -> void:
	if glow > 0.0:
		var k := col(rune)
		for i in 4:
			ci.draw_circle(c, r * (1.75 - i * 0.19), Color(k, glow * 0.10))
	_pic(ci, c, r, rune if COL.has(rune) else "empty")
	if not COL.has(rune):
		Ui.text(ci, Ui.serif_b(), c.x, c.y, "?", int(r * 1.1), NO_COL, 1, 0.8)

## An empty socket.
static func socket(ci: CanvasItem, c: Vector2, r: float, mod: Color = Color.WHITE) -> void:
	_pic(ci, c, r, "empty", mod)

## Where stone i of n lies in a row round c.
static func place(c: Vector2, i: int, n: int, r: float) -> Vector2:
	return c + Vector2((i - (n - 1) * 0.5) * r * 2.08, 0.0)

## The stones of an ability in a row round c, on a band of metal: its runes, then its empty sockets; next: the rune that
## would come into the first empty one, blink (0..1): its light.
static func row(ci: CanvasItem, c: Vector2, r: float, runes: Array, sockets: int, next: String = "", blink: float = 0.0) -> void:
	var n := maxi(sockets, runes.size())
	if n > 1:
		var a := place(c, 0, n, r)
		var b := place(c, n - 1, n, r)
		ci.draw_line(a, b, Color(0.01, 0.01, 0.015, 0.95), r * 0.62)
		ci.draw_line(a, b, Color("4A443C"), r * 0.38)
		ci.draw_line(a + Vector2(0, -r * 0.13), b + Vector2(0, -r * 0.13), Color("8D7F69"), maxf(1.0, r * 0.08))
	for i in n:
		var p := place(c, i, n, r)
		if i < runes.size():
			stone(ci, p, r, runes[i])
		elif i == runes.size() and next != "":
			stone(ci, p, r, next, 0.4 + 0.6 * blink)
		else:
			socket(ci, p, r)

# ---------------------------------------------------------------- the moving picture

const LOOP := 3.2                 # seconds of one round
const OFF := 0.12                 # she throws
const FLY := 0.75                 # so long it flies out
const SALVE := 0.24               # between the three of a Salve
const STAY := 1.3                 # so long a track glows

## An ability with these runes in r at time t: she (a golden point) throws it at the enemies; guard: it protects her.
static func scene(ci: CanvasItem, r: Rect2, runes: Array, t: float, el: int, guard: bool = false) -> void:
	if guard:
		_guard_scene(ci, r, runes, t, el)
		return
	ci.draw_rect(r, Color(0.03, 0.03, 0.045, 1.0))
	Ui.fade_v(ci, Rect2(r.position + Vector2(0, r.size.y * 0.45), Vector2(r.size.x, r.size.y * 0.55)), Color(0.2, 0.17, 0.12, 0.0), Color(0.2, 0.17, 0.12, 0.35))
	var q := fposmod(t, LOOP)
	var all := runes.has("rundum")
	var burst := runes.has("splitter")
	var me := r.get_center() if all else Vector2(r.get_center().x, r.end.y - 26.0)
	var way := (r.size.y * 0.5 - 20.0 if all else r.size.y - 62.0) * (0.72 if burst else 1.0)
	var dirs: Array = []
	if all:
		for i in 8:
			dirs.append(i * TAU / 8.0)
	if runes.has("faecher"):
		dirs.append_array([-0.22, 0.22] if all else [-0.52, 0.0, 0.52])
	if dirs.is_empty():
		dirs.append(0.0)
	var waits: Array = [0.0, SALVE, SALVE * 2.0] if runes.has("salve") else [0.0]
	var tint := Ui.gem_col(el) if el >= 0 else Ui.GOLD_HI
	var small := 0.72 if all else 1.0
	var big := 1.55 if runes.has("riese") else 1.0
	me = _why(ci, me, runes, q, -1.0)
	# its track burns on where it flew
	if runes.has("spur"):
		for a in dirs:
			for j in 7:
				var u := (j + 0.5) / 7.0
				var since: float = q - OFF - u * FLY
				if since > 0.0 and since < STAY:
					var p := me + Vector2(0, -20.0 - (way - 26.0) * u).rotated(a)
					var g := clampf(minf(since / 0.12, (STAY - since) / 0.5), 0.0, 1.0)
					ci.draw_circle(p, 10.0 * small, Color(tint, 0.22 * g))
					ci.draw_circle(p, 5.0 * small, Color(tint.lightened(0.3), 0.55 * g))
	# what a still shows of it as well: arrows home for Echo, three strokes for Salve
	for a in dirs:
		if runes.has("echo"):
			for u: float in [0.42, 0.56]:
				var p := me + Vector2(0, -way * u).rotated(a)
				ci.draw_polyline(PackedVector2Array([p + Vector2(-6, -4).rotated(a) * small, p + Vector2(0, 3).rotated(a) * small, p + Vector2(6, -4).rotated(a) * small]), Color(col("echo"), 0.75), 2.0, true)
		if runes.has("salve"):
			for j in 3:
				var p := me + Vector2(0, -way * (0.70 + 0.06 * j)).rotated(a)
				ci.draw_line(p + Vector2(-6, 0).rotated(a) * small, p + Vector2(6, 0).rotated(a) * small, Color(col("salve"), 0.75), 2.0, true)
	# the enemies: struck bright, with Splitter they burst into three
	for a in dirs:
		var p := me + Vector2(0, -way - 6.0).rotated(a)
		var struck := false
		ci.draw_line(me + Vector2(0, -20.0).rotated(a), me + Vector2(0, -way + 8.0).rotated(a), Color(Ui.GOLD_HI, 0.16), 2.0, true)     # the way reads in a still too
		for w in waits:
			var since: float = q - OFF - w - FLY
			struck = struck or (since > -0.04 and since < 0.2)
			if burst and since > 0.0 and since < 0.42:
				for j in 3:
					var s := p + Vector2(0, -8.0 - since * 95.0).rotated(a + (j - 1) * 0.75)
					if r.grow(-4.0).has_point(s):
						ci.draw_circle(s, 6.0 * small, Color(tint, 0.3 * (1.0 - since / 0.42)))
						ci.draw_circle(s, 3.2 * small, Color(tint.lightened(0.5), 1.0 - since / 0.42))
		Ui.diamond(ci, p.x, p.y, 9.0 * small, Color.WHITE if struck else FOE, FOE_RIM)
		var hit: float = q - OFF - FLY
		if runes.has("sprung"):              # on to two beside it, one after the other
			var from := p
			for j in 2:
				var o := p + Vector2((40.0 + 26.0 * j) * (1.0 if j == 0 else -1.0), 26.0 + 20.0 * j).rotated(a) * small
				var u := clampf((hit - j * 0.22) / 0.2, 0.0, 1.0)
				ci.draw_line(from, o, Color(col("sprung"), 0.28), 2.0, true)
				if u > 0.0 and u < 1.0:
					ci.draw_circle(from.lerp(o, u) + Vector2(0, -10.0 * sin(u * PI)), 6.0 * small, tint.lightened(0.3))
				Ui.diamond(ci, o.x, o.y, 7.5 * small, Color.WHITE if u >= 1.0 and hit < 0.42 + j * 0.22 else FOE, FOE_RIM)
				from = o
		if runes.has("sog"):                 # three round it slide together
			for j in 3:
				var u := clampf(hit / 0.35, 0.0, 1.0) * clampf((1.5 - hit) / 0.3, 0.0, 1.0)
				var d := Vector2(0, lerpf(34.0, 15.0, u) * small).rotated(j * TAU / 3.0 + 0.5)
				ci.draw_line(p + d * 1.5, p + d * 1.15, Color(col("sog"), 0.8), 2.0, true)
				Ui.diamond(ci, p.x + d.x, p.y + d.y, 6.0 * small, FOE, FOE_RIM)
		if runes.has("zuender"):             # it bursts
			ci.draw_arc(p, 27.0 * small, 0.0, TAU, 30, Color(col("zuender"), 0.35), 1.5, true)
			if hit > 0.0 and hit < 0.5:
				ci.draw_circle(p, (10.0 + 40.0 * hit) * small, Color(col("zuender"), 0.75 * (1.0 - hit / 0.5)))
				ci.draw_arc(p, (12.0 + 52.0 * hit) * small, 0.0, TAU, 30, Color(1, 0.85, 0.6, 1.0 - hit / 0.5), 3.0, true)
	_gain(ci, me, me + Vector2(0, -way).rotated(dirs[0]), runes, q - OFF - FLY)
	var g0 := clampf(q / OFF, 0.0, 1.0) if q < OFF else clampf(1.0 - (q - OFF) / 0.25, 0.0, 1.0)
	ci.draw_circle(me, 12.0 + 12.0 * g0, Color(Ui.GOLD_HI, 0.10 + 0.22 * g0))
	Ui.diamond(ci, me.x, me.y, 11.0, Ui.GOLD_HI, Color.WHITE)
	# what flies: out, with Echo back to her
	for w in waits:
		for a in dirs:
			var k: float = (q - OFF - w) / FLY
			var back := k >= 1.0
			if k <= 0.0 or k >= (2.0 if runes.has("echo") else 1.0):
				continue
			var u := 2.0 - k if back else k
			for j in 4:
				var ub := clampf(u + (0.05 if back else -0.05) * (j + 1), 0.0, 1.0)
				ci.draw_circle(me + Vector2(0, -20.0 - (way - 26.0) * ub).rotated(a), (8.0 - j * 1.6) * small * big, Color(tint, 0.26 - j * 0.05))
			var p := me + Vector2(0, -20.0 - (way - 26.0) * u).rotated(a)
			ci.draw_circle(p, 15.0 * small * big, Color(tint, 0.28))
			ci.draw_circle(p, 7.5 * small * big, tint)
			ci.draw_circle(p, 3.8 * small * big, tint.lightened(0.6))
			if back:
				ci.draw_arc(p, 11.0 * small, 0.0, TAU, 18, col("echo"), 2.0, true)
	ci.draw_rect(r, Color(Ui.GOLD_LO, 0.9), false, 1.0)

const FOE := Color("7A2A2A")
const FOE_RIM := Color("E08A6A")

## Why it goes off (Ausweichen, Vergeltung): a red stroke comes at her, she slides out of its way or is struck by it;
## `side` where from. Returns where she stands.
static func _why(ci: CanvasItem, me: Vector2, runes: Array, q: float, side: float) -> Vector2:
	if not (runes.has("ausweichen") or runes.has("vergeltung")):
		return me
	var q0 := fposmod(q + 0.5, LOOP)                     # half a second before she throws
	var u := clampf(q0 / 0.4, 0.0, 1.0)
	var from := me + Vector2(74.0 * side, -10.0)
	var dodge := runes.has("ausweichen")
	var home := me
	if dodge:
		me += Vector2(-26.0 * side, 0) * (smoothstep(0.15, 0.4, q0) - smoothstep(1.6, 2.2, q0))
		for j in 3:
			ci.draw_circle(home.lerp(me, j / 3.0), 9.0, Color(col("ausweichen"), 0.10 + 0.08 * j if q0 < 1.6 else 0.05))
	if u < 1.0:
		var to := home + (Vector2(-46.0 * side, 6.0) if dodge else Vector2.ZERO)
		ci.draw_line(from.lerp(to, maxf(0.0, u - 0.35)), from.lerp(to, u), Color("FF4A3A"), 3.5, true)
	elif not dodge and q0 < 0.75:
		ci.draw_circle(me, 24.0, Color(1.0, 0.25, 0.2, 0.5 * (1.0 - (q0 - 0.4) / 0.35)))
	if not dodge:
		for s in [-1.0, 1.0]:                            # the still says it too: a thorn on each side
			ci.draw_line(me + Vector2(s * 16.0, -7.0), me + Vector2(s * 16.0, 7.0), Color(col("vergeltung"), 0.85), 2.5, true)
	return me

## What she gets from a hit (Blutrune, Schutzrune), `since` seconds after it.
static func _gain(ci: CanvasItem, me: Vector2, from: Vector2, runes: Array, since: float) -> void:
	if runes.has("blut"):
		for j in 3:
			var u := clampf((since - 0.05 - j * 0.12) / 0.5, 0.0, 1.0)
			if u > 0.0 and u < 1.0:
				ci.draw_circle(from.lerp(me, u) + Vector2((j - 1) * 14.0 * sin(u * PI), 0), 4.5, col("blut"))
		var a := clampf(1.0 - absf(since - 0.95) / 0.45, 0.25, 1.0)
		for d in [Vector2(5, 0), Vector2(0, 5)]:
			ci.draw_line(me + Vector2(26, -14) - d, me + Vector2(26, -14) + d, Color(Ui.UP, a), 3.0, true)
	if runes.has("schutz"):
		var a := clampf(since / 0.15, 0.0, 1.0) * clampf((1.9 - since) / 0.4, 0.0, 1.0)
		ci.draw_circle(me, 22.0, Color(col("schutz"), 0.16 * a))
		ci.draw_arc(me, 22.0, 0.0, TAU, 36, Color(col("schutz"), 0.25 + 0.7 * a), 2.5, true)

## The ability that protects her: a shine round her that swells, enemies around.
static func _guard_scene(ci: CanvasItem, r: Rect2, runes: Array, t: float, el: int) -> void:
	ci.draw_rect(r, Color(0.03, 0.03, 0.045, 1.0))
	Ui.fade_v(ci, Rect2(r.position + Vector2(0, r.size.y * 0.45), Vector2(r.size.x, r.size.y * 0.55)), Color(0.2, 0.17, 0.12, 0.0), Color(0.2, 0.17, 0.12, 0.35))
	var q := fposmod(t, LOOP)
	var tint := Ui.gem_col(el) if el >= 0 else Ui.GOLD_HI
	var me := _why(ci, r.get_center(), runes, q, -1.0)
	var wide := 46.0 * (1.35 if runes.has("riese") else 1.0)
	for w: float in ([0.0, 0.6] if runes.has("echo") else [0.0]):
		var since := q - OFF - w
		var g := clampf(since / 0.3, 0.0, 1.0) * clampf((1.5 - since) / 0.6, 0.0, 1.0)
		var c := tint if w == 0.0 else col("echo")
		ci.draw_circle(me, wide * (0.75 + 0.25 * g), Color(c, 0.05 + 0.16 * g))
		ci.draw_arc(me, wide * (0.75 + 0.25 * g) - w * 14.0, 0.0, TAU, 48, Color(c, 0.3 + 0.65 * g), 3.0, true)
	var near := q - OFF - 0.35
	for j in 5:
		var pull := clampf(near / 0.4, 0.0, 1.0) * clampf((1.9 - near) / 0.3, 0.0, 1.0) if runes.has("sog") else 0.0
		var p := me + Vector2(0, -lerpf(wide + 34.0, wide + 12.0, pull)).rotated(j * TAU / 5.0 + 0.3)
		if not r.grow(-8.0).has_point(p):
			continue
		if runes.has("sog"):
			ci.draw_line(p + (p - me).normalized() * 18.0, p + (p - me).normalized() * 10.0, Color(col("sog"), 0.8), 2.0, true)
		if runes.has("zuender") and j == 0:
			ci.draw_arc(p, 24.0, 0.0, TAU, 28, Color(col("zuender"), 0.35), 1.5, true)
			if near > 0.0 and near < 0.5:
				ci.draw_circle(p, 10.0 + 36.0 * near, Color(col("zuender"), 0.75 * (1.0 - near / 0.5)))
				ci.draw_arc(p, 12.0 + 46.0 * near, 0.0, TAU, 28, Color(1, 0.85, 0.6, 1.0 - near / 0.5), 3.0, true)
		Ui.diamond(ci, p.x, p.y, 8.0, FOE, FOE_RIM)
	_gain(ci, me, me + Vector2(0, -wide - 20.0).rotated(0.3), runes, near)
	Ui.diamond(ci, me.x, me.y, 11.0, Ui.GOLD_HI, Color.WHITE)
	ci.draw_rect(r, Color(Ui.GOLD_LO, 0.9), false, 1.0)
