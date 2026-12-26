class_name RuneSigns
extends RefCounted
## How the runes look (Runes, user 26.12.2026): six-sided stones, each with a colour and a cut sign of its own;
## the honeycomb of stones an ability carries; the small moving picture of an ability with its runes (cards and window).

const COL := {"faecher": Color("F2C14E"), "echo": Color("7CC8FF"), "salve": Color("FF7A3C"), "rundum": Color("B98CFF"), "splitter": Color("E9E2D0"),
	"spur": Color("7ED67A"), "sprung": Color("4FE3D1"), "sog": Color("7C86FF"), "zuender": Color("FF5140"), "riese": Color("D9A877"),
	"ausweichen": Color("CDEB5C"), "vergeltung": Color("FF6FB0"), "blut": Color("E23A56"), "schutz": Color("9FC2E8")}
const NO_COL := Color("E3BD72")    # a rune still to be chosen
const DARK := Color("0B090E")
const EMPTY := Color(0.10, 0.085, 0.11, 0.95)

static func col(r: String) -> Color:
	return COL.get(r, NO_COL)

## A six-sided outline with a corner on top.
static func hexagon(c: Vector2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 6:
		out.append(c + Vector2(0, -r).rotated(i * TAU / 6.0))
	return out

static func _rim(ci: CanvasItem, c: Vector2, r: float, color: Color, w: float) -> void:
	var p := hexagon(c, r)
	p.append(p[0])
	ci.draw_polyline(p, color, w, true)

## The stone of rune r at c. glow 0..1: its light.
static func stone(ci: CanvasItem, c: Vector2, r: float, rune: String, glow: float = 0.0) -> void:
	var k := col(rune)
	if glow > 0.0:
		for i in 3:
			ci.draw_circle(c, r * (1.7 - i * 0.22), Color(k, glow * 0.14))
	ci.draw_colored_polygon(hexagon(c, r + maxf(1.0, r * 0.08)), DARK)
	var p := hexagon(c, r)
	var deep := k.lerp(Color.BLACK, 0.72)
	var hi := k.lerp(Color.BLACK, 0.42)
	ci.draw_polygon(p, PackedColorArray([hi, hi, deep, deep, deep, hi]))
	_rim(ci, c, r * 0.96, Color(k, 0.95), maxf(1.2, r * 0.1))
	glyph(ci, c, r / 20.0, rune, k.lerp(Color.WHITE, 0.55))

## An empty socket.
static func socket(ci: CanvasItem, c: Vector2, r: float) -> void:
	ci.draw_colored_polygon(hexagon(c, r), DARK)
	ci.draw_colored_polygon(hexagon(c, r * 0.86), EMPTY)
	_rim(ci, c, r * 0.94, Color(Ui.GOLD, 0.8), maxf(1.3, r * 0.09))

## The sign of rune r at c, k times its size in a stone of 20.
static func glyph(ci: CanvasItem, c: Vector2, k: float, rune: String, color: Color) -> void:
	var w := maxf(1.2, 2.4 * k)
	match rune:
		"faecher":
			for i in 3:
				var d := Vector2(0, -1).rotated((i - 1) * 0.62)
				ci.draw_line(c + Vector2(0, 9) * k, c + (Vector2(0, 9) + d * 19.0) * k, color, w, true)
		"echo":                          # out and back again
			ci.draw_arc(c, 8.5 * k, -PI * 0.75, PI * 0.72, 20, color, w, true)
			var tip := c + Vector2(8.5 * k, 0).rotated(PI * 0.78)
			ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(-5.5, -1.0) * k, tip + Vector2(3.5, -4.5) * k, tip + Vector2(2.0, 5.0) * k]), color)
		"salve":
			for i in 3:
				var y := (8.0 - i * 7.5) * k
				ci.draw_polyline(PackedVector2Array([c + Vector2(-7.0 * k, y), c + Vector2(0, y - 6.5 * k), c + Vector2(7.0 * k, y)]), color, w, true)
		"rundum":
			for i in 6:
				var d := Vector2(0, -1).rotated(i * TAU / 6.0 + TAU / 12.0)
				ci.draw_line(c + d * 4.0 * k, c + d * 12.0 * k, color, w, true)
			ci.draw_circle(c, 2.2 * k, color)
		"splitter":
			for i in 3:
				var a := i * TAU / 3.0
				var o := Vector2(0, -7.0 * k).rotated(a)
				ci.draw_colored_polygon(PackedVector2Array([c + o + Vector2(0, -6.0 * k).rotated(a), c + o + Vector2(4.0 * k, 3.0 * k).rotated(a), c + o + Vector2(-4.0 * k, 3.0 * k).rotated(a)]), color)
		"spur":
			for i in 4:
				var q := c + Vector2(-8.0 + i * 5.4, 8.0 - i * 5.4) * k
				ci.draw_circle(q, (1.7 + i * 0.75) * k, Color(color, 0.55 + i * 0.15))
		"sprung":                        # from one to the next
			var way := PackedVector2Array([Vector2(-10, 6), Vector2(-4, -7), Vector2(3, 6), Vector2(9, -7)])
			for i in 4:
				way[i] = c + way[i] * k
			ci.draw_polyline(way, color, w, true)
			ci.draw_circle(way[3], 3.4 * k, color)
			ci.draw_circle(way[0], 2.4 * k, color)
		"sog":                           # all toward the middle
			for i in 4:
				var a := i * TAU / 4.0 + TAU / 8.0
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -4.5 * k).rotated(a), c + Vector2(-4.2 * k, -11.5 * k).rotated(a), c + Vector2(4.2 * k, -11.5 * k).rotated(a)]), color)
			ci.draw_circle(c, 2.4 * k, color)
		"zuender":                       # a burst
			var star := PackedVector2Array()
			for i in 16:
				star.append(c + Vector2(0, -(12.5 if i % 4 == 0 else (9.0 if i % 2 == 0 else 4.6)) * k).rotated(i * TAU / 16.0))
			ci.draw_colored_polygon(star, color)
			ci.draw_circle(c, 2.6 * k, DARK)
		"riese":                         # small and large
			ci.draw_circle(c + Vector2(0, 2) * k, 4.2 * k, color)
			ci.draw_arc(c, 10.0 * k, 0.0, TAU, 28, color, w * 1.25, true)
			for s in [-1.0, 1.0]:
				ci.draw_line(c + Vector2(s * 3.0, -4.5) * k, c + Vector2(0, -7.5) * k, color, w * 0.8, true)
		"ausweichen":                    # a dash aside
			for i in 3:
				var y := (i - 1) * 5.5 * k
				ci.draw_line(c + Vector2((-11.5 if i == 1 else -8.5) * k, y), c + Vector2(-1.0 * k, y), Color(color, 0.8), w * 0.9, true)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(1.5, -8.0) * k, c + Vector2(11.0, 0) * k, c + Vector2(1.5, 8.0) * k, c + Vector2(4.0, 0) * k]), color)
		"vergeltung":                    # two crossed blades
			for s in [-1.0, 1.0]:
				ci.draw_line(c + Vector2(s * 8.0, 8.5) * k, c + Vector2(-s * 7.5, -9.0) * k, color, w * 1.15, true)
				ci.draw_line(c + Vector2(s * 8.6, 2.6) * k, c + Vector2(s * 2.6, 8.0) * k, color, w * 0.9, true)
		"blut":                          # a drop
			var drop := PackedVector2Array([c + Vector2(0, -12.0) * k])
			for i in 13:
				drop.append(c + Vector2(0, 3.5) * k + Vector2(7.2 * k, 0).rotated(-0.42 + i * (PI + 0.84) / 12.0))
			ci.draw_colored_polygon(drop, color)
			ci.draw_arc(c + Vector2(0, 3.5) * k, 4.2 * k, PI * 0.55, PI * 1.05, 8, Color(1, 1, 1, 0.8), w * 0.6, true)
		"schutz":                        # a shield
			var s0 := PackedVector2Array([Vector2(0, -11.5), Vector2(9.0, -8.0), Vector2(8.4, 1.5), Vector2(0, 11.5), Vector2(-8.4, 1.5), Vector2(-9.0, -8.0)])
			for i in 6:
				s0[i] = c + s0[i] * k
			ci.draw_colored_polygon(s0, Color(color, 0.35))
			s0.append(s0[0])
			ci.draw_polyline(s0, color, w, true)
			ci.draw_line(c + Vector2(0, -7.0) * k, c + Vector2(0, 6.5) * k, color, w * 0.8, true)
		_:
			ci.draw_arc(c + Vector2(0, -3) * k, 4.5 * k, -PI, PI * 0.5, 14, color, w, true)
			ci.draw_line(c + Vector2(0, 1.5) * k, c + Vector2(0, 5.0) * k, color, w, true)
			ci.draw_circle(c + Vector2(0, 9.5) * k, 1.8 * k, color)

## Where stone i of a honeycomb lies: three below, two above them; c: the middle of the lower row.
static func comb(c: Vector2, i: int, r: float) -> Vector2:
	var step := r * 1.82
	return c + (Vector2((i - 1) * step, 0) if i < 3 else Vector2((i - 3.5) * step, -r * 1.58))

## The honeycomb of an ability, its lower row in the middle of c however many there are: its runes, its empty sockets; blink (0..1): the light of the first empty one.
static func honeycomb(ci: CanvasItem, c: Vector2, r: float, runes: Array, sockets: int, next: String = "", blink: float = 0.0) -> void:
	var n := maxi(sockets, runes.size())
	var mid := c + Vector2(maxi(0, 3 - n) * r * 0.91, 0.0)
	for i in n:
		var p := comb(mid, i, r)
		if i < runes.size():
			stone(ci, p, r, runes[i])
		elif i == runes.size() and next != "":
			stone(ci, p, r, next, 0.5 + 0.5 * blink)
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
