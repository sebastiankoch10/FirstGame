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
static var _pix := {}
static var _el_col := {}
static var _gem_col := {}

## The options after "--" on the command line: name=value, a bare name counts as "1".
static func options() -> Dictionary:
	var opt := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		opt[kv[0]] = kv[1] if kv.size() > 1 else "1"
	return opt

## The window of the first scene. Pictures in the background (tests/tools/godot/run.py) switch the focus of the window
## off through a short-lived override.cfg. Started without that option the game must be usable: take the focus and
## remove a left-over file. With the option the window lies far below every screen (Godot keeps a start position on a
## screen).
static func prepare_window(win: Window, opt: Dictionary) -> void:
	if not opt.has("background") and ProjectSettings.get_setting("display/window/size/no_focus", false):
		win.unfocusable = false
		win.grab_focus()
		DirAccess.remove_absolute(ProjectSettings.globalize_path("res://override.cfg"))
	if opt.has("background"):
		win.position = Vector2i(0, 20000)

static func font(name: String) -> Font:
	if not _fonts.has(name):
		_fonts[name] = load("res://assets/fonts/%s.ttf" % name)
	return _fonts[name]

static func serif() -> Font:
	return font("Cinzel-Regular")

static func serif_b() -> Font:
	return font("Cinzel-Bold")

static func sans() -> Font:
	return font("Barlow-Regular")

static func sans_b() -> Font:
	return font("Barlow-SemiBold")

## The HUD (B) writes messages, hints and values in Alegreya Sans (K75); names and titles stay in Cinzel.
static func hud() -> Font:
	return font("AlegreyaSans-Medium")

static func hud_b() -> Font:
	return font("AlegreyaSans-Bold")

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

## A pixel picture of assets/ui drawn without blending, whatever the filter of the canvas (signs and marks of the maps).
static func pix(name: String) -> Texture2D:
	if not _pix.has(name):
		var c := CanvasTexture.new()
		c.diffuse_texture = tex(name)
		c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_pix[name] = c
	return _pix[name]

## The symbol of an ability: every one has its own picture (icon_ab_<id>, tests/tools/godot/icons/build_icons.py), 128
## px with mipmaps: a layer that shows it smaller draws with TEXTURE_FILTER_LINEAR_WITH_MIPMAPS.
static func ability_icon(id: int) -> Texture2D:
	return tex("icon_ab_%d" % id)

## The pictures of an ability in a square, [[texture, rect], ...]: its symbol, of a fusion both (user 22.12.2026), the one
## that casts first above on the left, the other below on the right.
static func ability_icons(f: Form, r: Rect2) -> Array:
	if f.fused == 0:
		return [[ability_icon(f.id), r]]
	var o := Reactions.order(f.id, f.fused)
	var s := r.size * 0.58
	return [[ability_icon(o[0]), Rect2(r.position, s)], [ability_icon(o[1]), Rect2(r.end - s, s)]]

## The colour an element is written in (its light colour, lifted a little so it reads on dark stone).
## A socket and its orb (K85), small: the orb as the stone of its element (element_gem), an empty socket as a dark
## hollow with a rim.
static func gem(ci: CanvasItem, p: Vector2, el: int, r: float = 6.0) -> void:
	if el >= 0:
		element_gem(ci, p.x, p.y, r, el)
		return
	ci.draw_circle(p, r + 1.5, Color(0, 0, 0, 0.8))
	ci.draw_circle(p, r, Color(0.13, 0.12, 0.16))
	ci.draw_arc(p, r, 0.0, TAU, 20, Color(GOLD_LO, 0.95), 1.2, true)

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
	l.add_string(s, f, size)
	var fresh := [l, l.get_size().x, (f.get_ascent(size) - f.get_descent(size)) * 0.5, l.get_line_ascent()]
	_lines.get_or_add(f, {}).get_or_add(size, {})[s] = fresh
	_line_n += 1
	return fresh

## A dim plate behind a free line of hint text, so it reads over any ground.
static func hint_plate(ci: CanvasItem, f: Font, x: float, y: float, s: String, size: int) -> void:
	var w := text_w(f, s, size)
	ci.draw_rect(Rect2(x - w * 0.5 - 14.0, y - size * 0.75, w + 28.0, size * 1.5), Color(0.012, 0.014, 0.024, 0.82))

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

## A slanted bar (the hits of the combo): colour from top to bottom, a dark or coloured rim.
static func slant(ci: CanvasItem, x: float, y: float, w: float, h: float, k: float, hi: Color, lo: Color, rim: Color) -> void:
	if w < 0.5 or h < 0.5:
		return
	var d := h * k
	var pts := PackedVector2Array([Vector2(x + d, y), Vector2(x + w + d, y), Vector2(x + w, y + h), Vector2(x, y + h)])
	ci.draw_polygon(pts, PackedColorArray([hi, hi, lo, lo]))
	pts.append(pts[0])
	ci.draw_polyline(pts, rim, 1.0, true)

## A dark panel in a double golden line (windows, cards).
## A class at rest for the menus (title, pause): the atlas of her figure and its scale.
const FIGURES := {"samurai": ["samurai_1", 2.0], "mage": ["arcanist_a", 2.0]}
static var _figures := {}

## Her figure standing (idle_down) with its shadow; foot: where she stands, k: on top of the scale of FIGURES.
static func figure(ci: CanvasItem, klass: String, x: float, foot: float, t: float, k: float = 1.0) -> void:
	if not FIGURES.has(klass):
		return
	if not _figures.has(klass):
		var f: Array = FIGURES[klass]
		var data = JSON.parse_string(FileAccess.get_file_as_string("res://assets/figures/%s.json" % f[0]))
		var tex := CanvasTexture.new()
		tex.diffuse_texture = load("res://assets/figures/%s.png" % f[0])
		tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_figures[klass] = {"tex": tex, "data": data, "scale": f[1]}
	var g: Dictionary = _figures[klass]
	var d: Dictionary = g["data"]
	var cell := Vector2(d["cell"][0], d["cell"][1])
	var origin := Vector2(d["origin"][0], d["origin"][1])
	var anim: Array = d["anims"]["idle_down"]
	var frame := int(anim[0]) + int(t * 6.0) % int(anim[1])
	var cols := int(d["cols"])
	@warning_ignore("integer_division")
	var src := Rect2(Vector2(frame % cols, frame / cols) * cell, cell)
	var s: float = g["scale"] * k
	var shadow := Rect2(x - 70 * k, foot - 9 * k, 140 * k, 18 * k)
	ci.draw_set_transform(shadow.get_center(), 0.0, Vector2(1.0, 0.13))
	ci.draw_circle(Vector2.ZERO, 70.0 * k, Color(0, 0, 0, 0.45))
	ci.draw_set_transform(Vector2.ZERO)
	ci.draw_texture_rect_region(g["tex"], Rect2(Vector2(x, foot) - origin * s, cell * s), src)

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

## The part of a square that a clock hand has still to pass: from share `from` (0..1 of the turn, clockwise from the
## top) to the full turn. For cooldowns: the dark part opens clockwise.
static func pie(ci: CanvasItem, cx: float, cy: float, half: float, from: float, col: Color) -> void:
	from = clampf(from, 0.0, 1.0)
	if from >= 0.995:
		return
	if from <= 0.005:
		ci.draw_rect(Rect2(cx - half, cy - half, half * 2.0, half * 2.0), col)
		return
	var pts := PackedVector2Array([Vector2(cx, cy)])
	var a := from * TAU
	var marks := [a]
	for corner in [PI * 0.25, PI * 0.75, PI * 1.25, PI * 1.75]:
		if corner > a:
			marks.append(corner)
	marks.append(TAU)
	for m in marks:
		var d := Vector2(sin(m), -cos(m))
		pts.append(Vector2(cx, cy) + d * (half / maxf(absf(d.x), absf(d.y))))
	if pts.size() >= 3:
		ci.draw_colored_polygon(pts, col)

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
