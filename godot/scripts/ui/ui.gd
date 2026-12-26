class_name Ui
extends RefCounted
## The kit of the interface (K75 of the GameMaker version): colours, fonts and the few shapes HUD and windows are built
## from. Everything is drawn in picture points of a 1920 x 1080 surface; the pieces under assets/ui are stored at
## twice that size and drawn at half.

const ACCENT := Color("F2B84B")
const TEXT := Color("F1F3F6")
const TEXT2 := Color("D0D6DF")
const MUTED := Color("9AA4B4")
const HP := Color("E5484D")
const UP := Color("7EE2A8")
const PANEL := Color("0C0F15")
const CARD := Color("0F1219")
const GOLD := Color("E3BD72")
const GOLD_HI := Color("F6DC9A")
const GOLD_LO := Color("8F6A2C")
const BRONZE := Color("8A6A3A")
const STONE := Color("0F0C11")
const VOID := Color("070506")
const FIRE := Color("FF8A3C")

static var _fonts := {}
static var _tex := {}
static var _el_col := {}
static var _gem_col := {}

## The options after "--" on the command line: name=value, a bare name counts as "1".
static func options() -> Dictionary:
	var opt := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		opt[kv[0]] = kv[1] if kv.size() > 1 else "1"
	return opt

static func font(name: String) -> Font:
	if not _fonts.has(name):
		_fonts[name] = load("res://assets/fonts/%s.ttf" % name)
	return _fonts[name]

static func serif_b() -> Font:
	return font("Cinzel-Bold")

static func sans() -> Font:
	return font("Barlow-Regular")

static func sans_b() -> Font:
	return font("Barlow-SemiBold")

## The writing of the fight (user 26.12.2026: one family everywhere).
static func hud() -> Font:
	return sans()

static func hud_b() -> Font:
	return sans_b()

## The sentences of the story: the italic of a printed book, with real umlauts.
static func book() -> Font:
	return font("Alegreya-Italic")

## Where the pointer of the menus is in a control: the mouse, or the gamepad's own pointer while it is in use.
static var pad_pointer := Vector2.INF

static func mouse(c: CanvasItem) -> Vector2:
	if pad_pointer == Vector2.INF:
		return c.get_local_mouse_position()
	return c.get_global_transform().affine_inverse() * pad_pointer

static func cond() -> Font:
	return font("BarlowCondensed-SemiBold")

static func cond_b() -> Font:
	return font("BarlowCondensed-Bold")

static func tex(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = load("res://assets/ui/%s.png" % name)
	return _tex[name]

## The symbol of an ability: every one has its own picture (icon_ab_<id>, tests/tools/godot/icons/build_icons.py), 128
## px with mipmaps: a layer that shows it smaller draws with TEXTURE_FILTER_LINEAR_WITH_MIPMAPS.
static func ability_icon(id: int) -> Texture2D:
	return tex("icon_ab_%d" % id)

## The colour an element is written in (its light colour, lifted a little so it reads on dark stone).
static func element_col(el: int) -> Color:
	if el == 0:
		return FIRE
	if not _el_col.has(el):
		_el_col[el] = (AbilityData.ramp(el)[1] as Color).lerp(Color.WHITE, 0.2)
	return _el_col[el]

## The colour of a stone of an element: the saturated middle of its ramp, more saturated still, so that small stones
## keep ice from lightning and earth from light apart (the light colours of element_col lie too close for that).
static func gem_col(el: int) -> Color:
	if not _gem_col.has(el):
		var c: Color = AbilityData.ramp(el)[2]
		_gem_col[el] = Color.from_hsv(c.h, minf(1.0, c.s * 1.5), maxf(c.v, 0.62))
	return _gem_col[el]

## A small stone in the colour of an element (the element account, the versions of the class tree, a gift):
## `lit` in full colour, else dim.
static func element_gem(ci: CanvasItem, cx: float, cy: float, r: float, el: int, lit: bool = true) -> void:
	var c := gem_col(el)
	var base := c if lit else Color(c.r * 0.32, c.g * 0.32, c.b * 0.32, 1.0)
	ci.draw_circle(Vector2(cx, cy), r + 1.5, Color(0, 0, 0, 0.8))
	ci.draw_circle(Vector2(cx, cy), r, base.darkened(0.4))
	ci.draw_circle(Vector2(cx, cy - r * 0.12), r * 0.76, base)
	ci.draw_circle(Vector2(cx - r * 0.3, cy - r * 0.36), r * 0.26, Color(1, 1, 1, 0.55 if lit else 0.12))
	if r >= 16.0:
		# large enough for the sign of its element
		var sign := tex("elem_%d" % el)
		if sign != null:
			var w := r * 1.1
			ci.draw_texture_rect(sign, Rect2(cx - w * 0.5 + 1.0, cy - w * 0.5 + 1.0, w, w), false, Color(0, 0, 0, 0.6))
			ci.draw_texture_rect(sign, Rect2(cx - w * 0.5, cy - w * 0.5, w, w), false, Color(1, 1, 1, 0.95 if lit else 0.4))

## A line of text ready to be drawn: [TextLine, its width, from its middle line down to its foot, its ascent]. Kept,
## because the engine takes about 20 microseconds to find a text again by itself (Font.draw_string), and each text is
## drawn twice in every picture; the damage numbers of a full fight alone cost more than a millisecond that way.
const LINES_KEPT := 3000
static var _lines := {}            # font -> size -> text -> the line
static var _line_n := 0

static func line(f: Font, s: String, size: int) -> Array:
	var sizes: Variant = _lines.get(f)
	if sizes != null:
		var texts: Variant = sizes.get(size)
		if texts != null:
			var known: Variant = texts.get(s)
			if known != null:
				return known
	if _line_n >= LINES_KEPT:
		_lines.clear()
		_line_n = 0
	var l := TextLine.new()
	l.add_string(Words.de(s), f, size)
	var fresh := [l, l.get_size().x, (f.get_ascent(size) - f.get_descent(size)) * 0.5, l.get_line_ascent()]
	_lines.get_or_add(f, {}).get_or_add(size, {})[s] = fresh
	_line_n += 1
	return fresh

## Text with its middle line at y. align: 0 left of x, 1 centred on x, 2 right of x. shadow: strength of the dark edge.
static func text(ci: CanvasItem, f: Font, x: float, y: float, s: String, size: int, col: Color, align: int = 1, shadow: float = 0.7) -> float:
	var e := line(f, s, size)
	var l: TextLine = e[0]
	var w: float = e[1]
	var px := x - (w * 0.5 if align == 1 else (w if align == 2 else 0.0))
	var py: float = y + e[2]
	var up := Vector2(0.0, e[3])
	var item := ci.get_canvas_item()
	if shadow > 0.0:
		l.draw_outline(item, Vector2(px, py + 1.0) - up, maxi(2, size / 6), Color(0, 0, 0, shadow * col.a))
	l.draw(item, Vector2(px, py) - up, col)
	return w

## The largest size from `size` down to `least` at which s is at most w wide (names of two abilities in one line).
static func fit_size(f: Font, s: String, size: int, w: float, least: int) -> int:
	while size > least and text_w(f, s, size) > w:
		size -= 1
	return size

static func text_w(f: Font, s: String, size: int) -> float:
	return line(f, s, size)[1]

## A piece of the kit at half its stored size, its middle (or, with corner, its upper left corner) at x, y.
static func piece(ci: CanvasItem, name: String, x: float, y: float, corner: bool = false, mod: Color = Color.WHITE) -> void:
	var t := tex(name)
	var size := Vector2(t.get_width(), t.get_height()) * 0.5
	ci.draw_texture_rect(t, Rect2(Vector2(x, y) - (Vector2.ZERO if corner else size * 0.5), size), false, mod)

## A box whose colour runs from the top to the bottom.
static func fade_v(ci: CanvasItem, r: Rect2, top: Color, bottom: Color) -> void:
	if r.size.x < 0.5 or r.size.y < 0.5:
		return
	ci.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([top, top, bottom, bottom]))

## A box whose colour runs from the left to the right.
static func fade_x(ci: CanvasItem, r: Rect2, left: Color, right: Color) -> void:
	ci.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([left, right, right, left]))

## A box that runs out to the left and the right.
static func fade_h(ci: CanvasItem, r: Rect2, col: Color, edge: float = 0.18) -> void:
	if r.size.x < 2.0 or r.size.y < 0.5:
		return
	var a := Color(col.r, col.g, col.b, 0.0)
	var x0 := r.position.x
	var x1 := r.position.x + r.size.x * edge
	var x2 := r.end.x - r.size.x * edge
	var x3 := r.end.x
	var y0 := r.position.y
	var y1 := r.end.y
	ci.draw_polygon(PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)]), PackedColorArray([a, col, col, a]))
	ci.draw_rect(Rect2(x1, y0, x2 - x1, y1 - y0), col)
	ci.draw_polygon(PackedVector2Array([Vector2(x2, y0), Vector2(x3, y0), Vector2(x3, y1), Vector2(x2, y1)]), PackedColorArray([col, a, a, col]))

## A dark panel in a double golden line (windows, cards).
static func panel(ci: CanvasItem, r: Rect2, fill: Color = CARD, line: Color = GOLD_LO, glow: float = 0.0) -> void:
	ci.draw_rect(Rect2(r.position + Vector2(0, 6), r.size), Color(0, 0, 0, 0.35))
	ci.draw_rect(r, fill)
	fade_v(ci, Rect2(r.position, Vector2(r.size.x, minf(r.size.y, 140.0))), Color(1, 0.92, 0.75, 0.05 + glow * 0.06), Color(1, 0.92, 0.75, 0.0))
	ci.draw_rect(r, line, false, 2.0)
	ci.draw_rect(r.grow(-5.0), Color(line.r, line.g, line.b, 0.45), false, 1.0)
	for c in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		diamond(ci, c.x, c.y, 5.0, GOLD_HI if glow > 0.0 else GOLD)

static func diamond(ci: CanvasItem, x: float, y: float, r: float, col: Color, rim: Color = Color(0, 0, 0, 0)) -> void:
	var pts := PackedVector2Array([Vector2(x, y - r), Vector2(x + r, y), Vector2(x, y + r), Vector2(x - r, y)])
	ci.draw_colored_polygon(pts, col)
	if rim.a > 0.0:
		pts.append(pts[0])
		ci.draw_polyline(pts, rim, 1.0, true)

# ---------------------------------------------------------------- the metal look (user 26.12.2026, "1 Gemalt")
# Windows, cards and small boxes in the painted metal frame of the local image AI (tests/tools/ui/metal.py), dark slate
# behind, the calm inside without lines round everything: only what is chosen is lit.

const METAL := {"l": [92, 30.0, 0.46], "m": [72, 23.0, 0.36], "s": [40, 13.0, 0.2]}   # corner, how far it stands out, scale
const LINE := Color(1, 1, 1, 0.09)
static var _metal := {}

## The metal frame round a box. lit 0..1: chosen; glow: the light it throws then.
static func metal(ci: CanvasItem, r: Rect2, size: String = "m", lit: float = 0.0, glow: Color = GOLD, gem_on: bool = true) -> void:
	var m: Array = METAL[size]
	if not _metal.has(size):
		var sb := StyleBoxTexture.new()
		sb.texture = tex("metal_frame_%s" % size)
		sb.set_texture_margin_all(m[0])
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		sb.draw_center = false
		_metal[size] = sb
	var o := r.grow(m[1])
	if lit > 0.0:
		for i in 6:
			ci.draw_rect(r.grow(m[1] * 0.55 + i * 5.0), Color(glow, 0.075 * lit * (1.0 - i / 6.0)), false, 6.0)
	var style: StyleBoxTexture = _metal[size]
	style.modulate_color = Color(1, 1, 1).lerp(Color(1.55, 1.42, 1.2), lit)
	ci.draw_style_box(style, o)
	if gem_on and size != "s":
		var g := tex("metal_gem_%s" % size)
		ci.draw_texture(g, Vector2(roundf(o.get_center().x - g.get_width() * 0.5), o.position.y - 22.0 * m[2]), style.modulate_color)

## The dark stone of the windows, darker to its edges.
static func slate(ci: CanvasItem, r: Rect2, dark: float = 0.3) -> void:
	ci.draw_texture_rect(tex("slate"), r, true)
	if dark > 0.0:
		fade_v(ci, Rect2(r.position, Vector2(r.size.x, r.size.y * 0.35)), Color(0, 0, 0, dark), Color(0, 0, 0, 0))
		fade_v(ci, Rect2(r.position + Vector2(0, r.size.y * 0.55), Vector2(r.size.x, r.size.y * 0.45)), Color(0, 0, 0, 0), Color(0, 0, 0, dark * 1.4))

## A window: slate in the large metal frame.
static func window(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r.grow(16.0), Color(0, 0, 0, 0.45))
	slate(ci, r)
	metal(ci, r, "l")

## A quiet field inside a window: a little darker than the stone, a thin line; lit when it is chosen.
static func field(ci: CanvasItem, r: Rect2, lit: float = 0.0, col: Color = GOLD) -> void:
	ci.draw_rect(r, Color(0.015, 0.018, 0.03, 0.55))
	if lit > 0.0:
		fade_v(ci, r, Color(col, 0.2 * lit), Color(col, 0.05 * lit))
	ci.draw_rect(r, Color(col, 0.35 + 0.6 * lit) if lit > 0.0 else LINE, false, 2.0 if lit > 0.5 else 1.0)

## The box of a small window over everything.
static func tip_box(ci: CanvasItem, r: Rect2, col: Color = GOLD) -> void:
	ci.draw_rect(Rect2(r.position + Vector2(-6, 2), r.size + Vector2(12, 14)), Color(0, 0, 0, 0.35))
	ci.draw_rect(r, Color(0.035, 0.042, 0.062, 0.985))
	fade_v(ci, Rect2(r.position, Vector2(r.size.x, minf(70.0, r.size.y))), Color(col, 0.12), Color(col, 0.0))
	ci.draw_rect(r.grow(2.0), Color(0, 0, 0, 0.9), false, 2.0)
	ci.draw_rect(r, Color(col, 0.85), false, 1.5)

## A heading of a group: its name and a line that runs out.
static func section(ci: CanvasItem, x0: float, x1: float, y: float, title: String, right: String = "") -> void:
	var w := text(ci, cond_b(), x0, y, title.to_upper(), 19, GOLD, 0, 0.6)
	var end := x1 - (text(ci, sans(), x1, y, right, 18, MUTED, 2, 0.5) + 14.0 if right != "" else 0.0)
	if end - x0 - w > 40.0:
		ci.draw_polygon(PackedVector2Array([Vector2(x0 + w + 16, y), Vector2(end, y), Vector2(end, y + 1), Vector2(x0 + w + 16, y + 1)]),
			PackedColorArray([Color(GOLD, 0.5), Color(GOLD, 0.0), Color(GOLD, 0.0), Color(GOLD, 0.5)]))

## A value: its name left, the number right.
static func row(ci: CanvasItem, x0: float, x1: float, y: float, title: String, value: String, size: int = 19, col: Color = TEXT) -> void:
	text(ci, sans(), x0, y, title, size, MUTED, 0, 0.5)
	text(ci, sans_b(), x1, y, value, size, col, 2, 0.5)

## A button. kind 0: the one thing to do here (gold); 1: beside it (a thin frame). over: the pointer is on it.
static func button(ci: CanvasItem, r: Rect2, label: String, kind: int = 1, over: bool = false, warn: bool = false) -> void:
	ci.draw_rect(r.grow(2.0), Color(0, 0, 0, 0.8))
	if kind == 0:
		fade_v(ci, r, Color("F6D98F") if over else Color("E9C678"), Color("C4954A") if over else Color("A97B38"))
		ci.draw_rect(Rect2(r.position + Vector2(1, 1), Vector2(r.size.x - 2, 1)), Color(1, 1, 1, 0.45))
		text(ci, cond_b(), r.get_center().x, r.get_center().y, label.to_upper(), 21, Color("17100A"), 1, 0.0)
		return
	var c := HP if warn else GOLD
	ci.draw_rect(r, Color(0.05, 0.055, 0.075, 0.95))
	if over or warn:
		fade_v(ci, r, Color(c, 0.24), Color(c, 0.06))
	ci.draw_rect(r, Color(c, 0.9) if over or warn else Color(1, 1, 1, 0.2), false, 1.5)
	text(ci, cond_b(), r.get_center().x, r.get_center().y, label.to_upper(), 20, GOLD_HI if over else TEXT2, 1, 0.6)

## A key as it lies on the keyboard; returns its width.
static func key(ci: CanvasItem, x: float, y: float, label: String, align: int = 0) -> float:
	var w := maxf(32.0, text_w(cond_b(), label, 17) + 18.0)
	var r := Rect2(x - (w if align == 2 else (w * 0.5 if align == 1 else 0.0)), y - 16.0, w, 32.0)
	ci.draw_rect(Rect2(r.position + Vector2(-1, 0), r.size + Vector2(2, 3)), Color(0, 0, 0, 0.85))
	fade_v(ci, r, Color("3A414E"), Color("1B1F27"))
	ci.draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), Color(1, 1, 1, 0.28))
	text(ci, cond_b(), r.get_center().x, y, label, 17, TEXT, 1, 0.0)
	return w

## Keys and what they do, in a row from x: [[keys], word] each.
static func keys(ci: CanvasItem, x: float, y: float, list: Array) -> float:
	for h in list:
		for k in h[0]:
			x += key(ci, x, y, k) + 7.0
		x += 4.0
		x += text(ci, sans(), x, y, h[1], 19, TEXT2, 0, 0.7) + 32.0
	return x

## The painting of a spell in a box (upper part of the picture first), null without one.
static var _paint := {}
static func painting(id: int) -> Texture2D:
	if not _paint.has(id):
		var p := "res://assets/ui/spell/%d.webp" % id
		_paint[id] = load(p) if ResourceLoader.exists(p) else null
	return _paint[id]

## The part of a disc below a level (the liquid of the life globe). share 0..1 from the bottom.
static func liquid(ci: CanvasItem, cx: float, cy: float, r: float, share: float, top: Color, bottom: Color, wave_t: float, wave: float) -> void:
	share = clampf(share, 0.0, 1.0)
	if share * r < 1.5:
		return
	var level := cy + r - share * 2.0 * r
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var half := sqrt(maxf(0.0, r * r - (level - cy) * (level - cy)))
	var a0 := asin(clampf((level - cy) / r, -1.0, 1.0))
	var full := half < 2.0            # a full globe: the whole disc, no surface
	# the rim of the disc below the level: from the right end of the surface over the bottom to the left end
	var m := 40
	for i in (m if full else m + 1):
		var a := lerpf(a0, PI - a0, float(i) / m)
		var p := Vector2(cx + cos(a) * r, cy + sin(a) * r)
		pts.append(p)
		cols.append(top.lerp(bottom, clampf((p.y - level) / maxf(1.0, cy + r - level), 0.0, 1.0)))
	# the surface back from left to right; its small wave dies out toward the rim and never leaves the disc
	if not full:
		var n := 28
		for i in range(1, n):
			var f := float(i) / n
			var x := cx - half + 2.0 * half * f
			var lim := sqrt(maxf(0.0, r * r - (x - cx) * (x - cx)))
			var y := clampf(level + sin(wave_t + i * 0.9) * wave * sin(PI * f), cy - lim + 0.5, cy + lim - 0.5)
			pts.append(Vector2(x, y))
			cols.append(top)
	ci.draw_polygon(pts, cols)
