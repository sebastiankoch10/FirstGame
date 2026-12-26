class_name MeterPanel
extends Control
## The damage meter beside the map of a run (user 26.12.2026: only on the map, no longer in the game, "schoener und
## ausgearbeiteter"; K70 before it): the damage a second of the run in large, its shares as one coloured band, then a row
## for every source with its symbol, name, total and share, a bar in its colour. What healed and what shielded her
## stands below. The rows glide to their place when one overtakes another. The numbers come from RunStats.

const X := 24.0
const W := 372.0
const PAD := 20.0
const HEAD := 128.0
const ROW := 52.0
const ICON := 40.0
const MOST := 8                   # rows of damage at most, the rest is counted
const SECTION := 40.0
const SMALL := 34.0
const SMALL_MOST := 3
const LEAD := 1.05                # a source passes another only when it is this far ahead: near equals do not jump
const TAKT := 0.25                # seconds between two sums (K78: not in every picture)

var sim: Sim
var top := 28.0                   # where it begins: below the lines of the tests (Hud.meter_y)
var stands := true                # nothing else is there (the list of the test room)
var pages: Array = []             # RunStats.rows of damage, healing, shielding
var _t := 0.0
var _order: Array[int] = []       # the sources from the top down
var _row := {}                    # source -> {y, k, dps}: where its row is drawn now

func setup(s: Sim) -> void:
	sim = s
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_preset(Control.PRESET_FULL_RECT)

## Sums anew when it is time; the map calls it while it is up.
func step(dt: float) -> void:
	visible = stands
	if not stands:
		return
	_t -= dt
	if _t <= 0.0 or pages.is_empty():
		_t = TAKT
		pages = [sim.stats.rows(sim, 0), sim.stats.rows(sim, 1), sim.stats.rows(sim, 2)]
		pages[0]["rows"] = _sorted(pages[0]["rows"])
	var R: Array = pages[0]["rows"]
	var most := 1.0
	for r in R:
		most = maxf(most, r["amount"])
	var k := 1.0 - exp(-dt * 16.0)
	for i in R.size():
		var sid: int = R[i]["sid"]
		var share: float = R[i]["amount"] / most
		if not _row.has(sid):
			_row[sid] = {"y": float(i), "k": 0.0, "dps": R[i]["dps"]}
		var q: Dictionary = _row[sid]
		q["y"] = lerpf(q["y"], float(i), k)
		q["k"] = lerpf(q["k"], share, k)
		q["dps"] = lerpf(q["dps"], R[i]["dps"], k)
	queue_redraw()

## The rows in the order they stand in: a new one at its place, then each passes the one above it once it leads by LEAD.
func _sorted(R: Array) -> Array:
	var by := {}
	for r in R:
		by[int(r["sid"])] = r
		if not _order.has(int(r["sid"])):
			var at := 0
			while at < _order.size() and by.has(_order[at]) and by[_order[at]]["amount"] >= r["amount"]:
				at += 1
			_order.insert(at, int(r["sid"]))
	_order = _order.filter(func(sid): return by.has(sid))
	for n in _order.size():
		for i in range(_order.size() - 1, 0, -1):
			if by[_order[i]]["amount"] > by[_order[i - 1]]["amount"] * LEAD:
				var up := _order[i]
				_order[i] = _order[i - 1]
				_order[i - 1] = up
	return _order.map(func(sid): return by[sid])

func _shown_rows() -> int:
	return 0 if pages.is_empty() else mini(MOST, (pages[0]["rows"] as Array).size())

## What it covers of the screen; nothing when it does not stand.
func rect() -> Rect2:
	if not stands or pages.is_empty():
		return Rect2()
	var n := _shown_rows()
	var h := HEAD + (n * ROW if n > 0 else 34.0)
	if (pages[0]["rows"] as Array).size() > n:
		h += 24.0
	for m in [1, 2]:
		var z: int = (pages[m]["rows"] as Array).size()
		if z > 0:
			h += SECTION + mini(z, SMALL_MOST) * SMALL
	return Rect2(X, top, W, h + 14.0)

func _draw() -> void:
	var r := rect()
	if not r.has_area():
		return
	Ui.panel(self, r, Color(0.028, 0.03, 0.045, 0.86), Color(Ui.GOLD_LO, 0.9))
	var x0 := r.position.x + PAD
	var x1 := r.end.x - PAD
	var y := r.position.y
	var D: Dictionary = pages[0]
	Ui.text(self, Ui.serif_b(), x0, y + 26.0, "SCHADEN", 19, Ui.GOLD_HI, 0, 0.6)
	Ui.text(self, Ui.hud(), x1, y + 26.0, "gesamt " + DamageMeter.short(D["total"]), 17, Ui.TEXT2, 2, 0.6)
	var big := DamageMeter.short(D["dps"])
	var digits := big.rstrip("kM")
	var w := Ui.text(self, Ui.serif_b(), x0, y + 62.0, digits, 38, Color("FFF3D6"), 0, 0.7)
	if big != digits:                          # the serif has no small letters: its k would stand as a K
		w += 3.0 + Ui.text(self, Ui.hud_b(), x0 + w + 3.0, y + 64.0, big.substr(digits.length()), 30, Color("FFF3D6"), 0, 0.7)
	Ui.text(self, Ui.hud(), x0 + w + 10.0, y + 69.0, "pro Sekunde", 17, Ui.TEXT2, 0, 0.6)
	_band(Rect2(x0, y + 92.0, x1 - x0, 12.0), D)
	y += HEAD
	var R: Array = D["rows"]
	if R.is_empty():
		Ui.text(self, Ui.hud(), x0, y + 6.0, RunStats.EMPTY[0], 17, Ui.MUTED, 0, 0.5)
		y += 34.0
	var n := _shown_rows()
	for i in range(n - 1, -1, -1):             # the strongest last: it passes over the others
		_source(R[i], i, x0, x1, y)
	y += n * ROW
	if R.size() > n:
		Ui.text(self, Ui.hud(), x1, y + 8.0, "+%d weitere" % (R.size() - n), 15, Ui.MUTED, 2, 0.5)
		y += 24.0
	y = _section(1, "HEILUNG", DamageMeter.HEAL, x0, x1, y)
	_section(2, "SCHUTZ", DamageMeter.SHIELD, x0, x1, y)

## The colour of a source; of several of one element the later ones stand darker, so the band keeps them apart.
func _hue(row: Dictionary) -> Color:
	var c := DamageMeter.color(row)
	var before := 0
	for o in pages[0]["rows"]:
		if int(o["sid"]) < int(row["sid"]) and DamageMeter.color(o).is_equal_approx(c):
			before += 1
	return c.darkened(minf(0.28 * before, 0.56))

## A share in words: what did any damage at all never reads as nothing.
static func percent(share: float) -> String:
	return "< 1 %" if share > 0.0 and share < 0.01 else "%d %%" % roundi(share * 100.0)

## All sources as one band, each as long as its share.
func _band(r: Rect2, D: Dictionary) -> void:
	draw_rect(r.grow(2.0), Color(0, 0, 0, 0.7))
	draw_rect(r, Color(1, 1, 1, 0.05))
	var x := r.position.x
	for row in D["rows"]:
		var w: float = r.size.x * row["share"]
		var c := _hue(row)
		Ui.fade_v(self, Rect2(x, r.position.y, maxf(1.0, w - 2.0), r.size.y), c.lightened(0.12), c.darkened(0.42))
		x += w
	draw_rect(Rect2(r.position, Vector2(r.size.x, 1.0)), Color(1, 1, 1, 0.16))
	draw_rect(r.grow(2.0), Color(Ui.GOLD_LO, 0.75), false, 1.0)

## One source: its symbol in a frame, its name over its bar, its rate large at the right, total and share below.
func _source(row: Dictionary, i: int, x0: float, x1: float, y0: float) -> void:
	var q: Dictionary = _row.get(row["sid"], {"y": float(i), "k": 0.0, "dps": row["dps"]})
	var y: float = y0 + q["y"] * ROW
	var c := _hue(row)
	if absf(q["y"] - i) > 0.02:                # on its way: it hides what it passes
		draw_rect(Rect2(x0 - 10.0, y - 1.0, x1 - x0 + 20.0, ROW - 4.0), Color(0.05, 0.052, 0.07, 0.97))
	if i == 0:
		Ui.fade_h(self, Rect2(x0 - 14.0, y - 3.0, x1 - x0 + 28.0, ROW - 2.0), Color(c, 0.13), 0.25)
	symbol(Rect2(x0, y + 2.0, ICON, ICON), int(row["sid"]), c)
	var tx := x0 + ICON + 12.0
	var v := DamageMeter.short(q["dps"])
	var u := Ui.text(self, Ui.hud(), x1, y + 14.0, "/s", 15, Ui.MUTED, 2, 0.6)
	var vw := Ui.text(self, Ui.hud_b(), x1 - u - 2.0, y + 12.0, v, 21, Color("FFF3D6"), 2, 0.7)
	var room := x1 - u - vw - 12.0 - tx
	var size := Ui.fit_size(Ui.hud_b(), String(row["name"]), 18, room, 15)
	Ui.text(self, Ui.hud_b(), tx, y + 12.0, DamageMeter.fit(Ui.hud_b(), String(row["name"]), room, size), size, Ui.TEXT, 0, 0.7)
	var b := Rect2(tx, y + 25.0, x1 - tx, 6.0)
	draw_rect(b.grow(1.0), Color(0, 0, 0, 0.65))
	draw_rect(b, Color(1, 1, 1, 0.06))
	var f := Rect2(b.position, Vector2(maxf(3.0, b.size.x * q["k"]), b.size.y))
	var dark := c.darkened(0.55)
	draw_polygon(PackedVector2Array([f.position, Vector2(f.end.x, f.position.y), f.end, Vector2(f.position.x, f.end.y)]), PackedColorArray([dark, c, c, dark]))
	draw_rect(Rect2(f.position, Vector2(f.size.x, 1.0)), Color(1, 1, 1, 0.22))
	draw_rect(Rect2(f.end.x - 2.0, f.position.y - 1.0, 2.0, f.size.y + 2.0), c.lightened(0.5))      # its bright tip
	Ui.text(self, Ui.hud(), tx, y + 40.0, percent(row["share"]), 15, c.lightened(0.4), 0, 0.6)
	Ui.text(self, Ui.hud(), x1, y + 40.0, DamageMeter.short(row["amount"]), 15, Ui.TEXT2, 2, 0.6)

## What healed her or shielded her: a line across, its sum, its strongest sources small.
func _section(m: int, word: String, col: Color, x0: float, x1: float, y: float) -> float:
	var D: Dictionary = pages[m]
	var R: Array = D["rows"]
	if R.is_empty():
		return y
	Ui.fade_h(self, Rect2(x0, y + 6.0, x1 - x0, 1.0), Color(Ui.GOLD, 0.5), 0.3)
	Ui.text(self, Ui.serif_b(), x0, y + 24.0, word, 15, col.lightened(0.3), 0, 0.6)
	Ui.text(self, Ui.hud(), x1, y + 24.0, "gesamt " + DamageMeter.short(D["total"]), 16, col.lightened(0.45), 2, 0.6)
	y += SECTION
	for i in mini(R.size(), SMALL_MOST):
		var row: Dictionary = R[i]
		symbol(Rect2(x0 + 2.0, y, 24.0, 24.0), int(row["sid"]), DamageMeter.color(row, m))
		var v := Ui.text(self, Ui.hud_b(), x1, y + 12.0, DamageMeter.short(row["amount"]), 16, Ui.TEXT2, 2, 0.6)
		Ui.text(self, Ui.hud(), x0 + 36.0, y + 12.0, DamageMeter.fit(Ui.hud(), String(row["name"]), x1 - v - 48.0 - x0, 16), 16, Ui.TEXT2, 0, 0.6)
		y += SMALL
	return y

## The picture of a source: her weapon, the ability, a stone for the discharges and the reactions.
func symbol(r: Rect2, sid: int, c: Color) -> void:
	draw_rect(r.grow(2.0), Color(0, 0, 0, 0.75))
	Ui.fade_v(self, r, c.darkened(0.72), Color(0.02, 0.02, 0.03))
	if sid > 0 and sim.abilities.find(sid) != null:
		draw_texture_rect(Ui.ability_icon(sid), r, false)
	elif sid == RunStats.WEAPON:
		draw_texture_rect(Ui.tex("eqi_weapon_%s_0" % sim.hero.klass), r.grow(-r.size.x * 0.06), false)
	else:
		var m := r.get_center()
		var s := r.size.x
		Ui.diamond(self, m.x, m.y, s * 0.33, c.darkened(0.35), c.lightened(0.3))
		Ui.diamond(self, m.x, m.y - s * 0.03, s * 0.17, c.lightened(0.45))
	draw_rect(r.grow(1.0), Color(c.lerp(Ui.GOLD_LO, 0.45), 0.95), false, 1.5)
