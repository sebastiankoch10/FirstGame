class_name GearWindow
extends Control
## The character window [C] in the look of K75 (menu_v3 character page, scripts/equipment_ui of GameMaker): left her
## values and the sum of what she wears, in the middle the seven places (three by three, the ring alone in the middle
## of the third row) under the piece in focus, right the backpack of 99 with a scroll bar. Click: backpack -> place,
## place -> backpack; drag and drop; right click: off into the backpack, or thrown away from the backpack; Shift
## compares with the worn piece; a green arrow marks a piece of the backpack that is better than the worn one.
## Every change runs through Gear.tx_* (whole or nothing); while dragging nothing changes. The run rests meanwhile.

const W := 1920.0
const CARD_Y := 190.0
const CARD_H := 770.0
const HERO := Rect2(120, CARD_Y, 420, CARD_H)
const EQ := Rect2(560, CARD_Y, 440, CARD_H)
const BAGR := Rect2(1020, CARD_Y, 780, CARD_H)
const CELL := 104.0               # a place: the picture at twice its 48 pixels
const CELL_GAP := 20.0
const ROW_GAP := 46.0             # room for the name of the place under it
const BAG_CELL := 64.0            # a backpack cell: the picture at its 48 pixels
const BAG_GAP := 8.0
const BAG_COLS := 10
const BAG_TOP := 74.0
const GOOD := Color8(126, 224, 170)
const HINT := Color8(140, 156, 170)

var sim: Sim
var audio: Sfx
var hover := -1                   # 0..6 a place, 100 + i a backpack cell, -1 nothing
var drag := {}                    # {src "bag"/"slot", index, slot, item, x0, y0, moved}
var scroll := 0                   # rows of the backpack scrolled away
var note := ""                    # the last refusal, shown for a while
var note_t := 0.0
var closing := false              # main reads it once: the window was closed
var framed := false               # a tab of the pause: its bar names it, the heading gives way
var hint := "C oder Esc: schliessen  -  der Lauf ruht"
var force_hover := -1             # pictures (gear_hover=): this cell counts as under the pointer
var force_shift := false          # pictures (gear_shift): Shift counts as held
var icons := Layer.new()          # pictures above the cards
var top := Layer.new()            # tooltips and the targets of a drag
var held := Layer.new()           # the piece at the pointer

class Layer:
	extends Control
	var fn: Callable
	func _draw() -> void:
		if fn.is_valid():
			fn.call(self)

func setup(s: Sim, a: Sfx) -> void:
	sim = s
	audio = a
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false
	for l in [icons, top, held]:
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(l)
	icons.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	held.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	top.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icons.fn = _draw_icons
	top.fn = _draw_top
	held.fn = _draw_held

func open_window() -> void:
	visible = true
	drag = {}
	hover = -1
	audio.play("ui_click", 0.8)

func close_window(sound: bool = true) -> void:
	visible = false
	drag = {}
	if sound:
		audio.play("ui_back", 0.8)

func _process(dt: float) -> void:
	if not visible:
		return
	if sim.gear.note != "":
		note = sim.gear.note
		sim.gear.note = ""
		note_t = 3.0
	note_t = maxf(0.0, note_t - dt)
	scroll = clampi(scroll, 0, _max_scroll())
	hover = force_hover if force_hover >= 0 else _hit(Ui.mouse(self))
	queue_redraw()
	for l in [icons, top, held]:
		l.queue_redraw()

# ---------------------------------------------------------------- geometry (equipment_panel_geometry)

func slot_rect(i: int) -> Rect2:
	var x0 := EQ.position.x + (EQ.size.x - (3.0 * CELL + 2.0 * CELL_GAP)) * 0.5
	var col := 1 if i == 6 else i % 3
	@warning_ignore("integer_division")
	var row := i / 3
	return Rect2(x0 + col * (CELL + CELL_GAP), EQ.position.y + 132.0 + row * (CELL + ROW_GAP), CELL, CELL)

func _bag_x0() -> float:
	return BAGR.position.x + (BAGR.size.x - (BAG_COLS * (BAG_CELL + BAG_GAP) - BAG_GAP)) * 0.5 - 8.0

func _bag_rows() -> int:
	return int(floorf((BAGR.size.y - BAG_TOP - 64.0 + BAG_GAP) / (BAG_CELL + BAG_GAP)))

func _bag_total() -> int:
	return int(ceilf(float(Gear.BAG) / BAG_COLS))

func _max_scroll() -> int:
	return maxi(0, _bag_total() - _bag_rows())

## Cell i of the backpack and whether its row is in view.
func bag_rect(i: int) -> Array:
	@warning_ignore("integer_division")
	var row := i / BAG_COLS - scroll
	var col := i % BAG_COLS
	var r := Rect2(_bag_x0() + col * (BAG_CELL + BAG_GAP), BAGR.position.y + BAG_TOP + row * (BAG_CELL + BAG_GAP), BAG_CELL, BAG_CELL)
	return [r, row >= 0 and row < _bag_rows()]

func _hit(p: Vector2) -> int:
	for i in Gear.SLOTS.size():
		if slot_rect(i).has_point(p):
			return i
	for i in Gear.BAG:
		var b := bag_rect(i)
		if b[1] and (b[0] as Rect2).has_point(p):
			return 100 + i
	return -1

func item_at(h: int):
	if h < 0:
		return null
	if h >= 100:
		return sim.gear.bag[h - 100] if h - 100 < sim.gear.bag.size() else null
	return sim.gear.worn[Gear.SLOTS[h]]

## Is cell h a place the dragged piece may go (equipment_drop_valid)?
func _drop_ok(h: int) -> bool:
	if h < 0 or drag.is_empty():
		return false
	if h < 100:
		return Gear.SLOTS[h] == drag["item"]["slot"]
	return drag["src"] == "bag" or not sim.gear.bag_full() or (h - 100 < sim.gear.bag.size() and sim.gear.bag[h - 100]["slot"] == drag["slot"])

# ---------------------------------------------------------------- input (equipment_input)

func input(ev: InputEvent) -> void:
	var p := Ui.mouse(self)
	var h := _hit(p)
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var key: int = ev.physical_keycode
		if not drag.is_empty() and key == KEY_ESCAPE:
			drag = {}
			audio.play("ui_back", 0.7)
		elif key == KEY_ESCAPE or key == KEY_C:
			closing = true
	elif ev is InputEventMouseMotion:
		if not drag.is_empty() and p.distance_to(Vector2(drag["x0"], drag["y0"])) > 5.0:
			drag["moved"] = true
			# a piece held at the upper or lower edge of the backpack scrolls it
			if BAGR.has_point(p):
				var top_y := BAGR.position.y + BAG_TOP
				if p.y < top_y + 10.0:
					scroll = maxi(0, scroll - 1)
				elif p.y > top_y + _bag_rows() * (BAG_CELL + BAG_GAP) - 10.0:
					scroll = mini(_max_scroll(), scroll + 1)
	elif ev is InputEventMouseButton and ev.pressed:
		match ev.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if BAGR.has_point(p):
					scroll = maxi(0, scroll - 1)
			MOUSE_BUTTON_WHEEL_DOWN:
				if BAGR.has_point(p):
					scroll = mini(_max_scroll(), scroll + 1)
			MOUSE_BUTTON_LEFT:
				if _close_rect().has_point(p):
					closing = true
				elif item_at(h) != null:
					drag = {"src": "bag" if h >= 100 else "slot", "index": h - 100 if h >= 100 else h, "slot": "" if h >= 100 else Gear.SLOTS[h],
						"item": item_at(h), "x0": p.x, "y0": p.y, "moved": false}
			MOUSE_BUTTON_RIGHT:
				if not drag.is_empty():
					drag = {}
					audio.play("ui_back", 0.7)
				elif h >= 0 and h < 100:
					_done(sim.gear.tx_unequip(sim, Gear.SLOTS[h]), "ui_back")
				elif h >= 100 and sim.gear.tx_discard(h - 100):
					audio.play("ui_back", 0.8)
	elif ev is InputEventMouseButton and not ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and not drag.is_empty():
		var d := drag
		drag = {}
		if not d["moved"]:
			# a plain click: backpack -> its place, place -> backpack
			if d["src"] == "bag":
				_done(sim.gear.tx_equip_from_bag(sim, d["index"], d["item"]["slot"]), "spell_select")
			else:
				_done(sim.gear.tx_unequip(sim, d["slot"]), "ui_back")
		elif h >= 0:
			if d["src"] == "bag" and h < 100:
				_done(sim.gear.tx_equip_from_bag(sim, d["index"], Gear.SLOTS[h]), "spell_select")
			elif d["src"] == "bag":
				_done(sim.gear.tx_bag_move(d["index"], h - 100), "ui_click")
			elif h >= 100:
				_done(sim.gear.tx_slot_to_bag(sim, d["slot"], h - 100), "ui_back")
			elif Gear.SLOTS[h] != d["slot"]:
				sim.gear.note = "Passt nicht in diesen Platz (%s)" % Gear.SLOT_LABEL[d["item"]["slot"]]   # equipment_tx_slot_to_slot
				_done(false, "")
		# dropped outside every cell: nothing changes

func _done(ok: bool, sound: String) -> void:
	if ok:
		if sound != "":
			audio.play(sound, 0.8)
	else:
		audio.play("ui_back", 0.6)

func _close_rect() -> Rect2:
	return Rect2(W * 0.5 - 130, CARD_Y + CARD_H + 22.0, 260, 46)

# ---------------------------------------------------------------- drawing

func _draw() -> void:
	if not framed:
		Ui.text(self, Ui.serif_b(), W * 0.5, 100.0, "CHARAKTER", 46, Ui.GOLD_HI, 1, 0.9)
		Ui.piece(self, "divider", W * 0.5, 140.0)
	Ui.hint_plate(self, Ui.sans(), W * 0.5, 160.0 if framed else 166.0, hint, 19)
	Ui.text(self, Ui.sans(), W * 0.5, 160.0 if framed else 166.0, hint, 19, Ui.MUTED, 1, 0.6)
	_hero_card()
	_eq_card()
	_bag_card()
	var r := _close_rect()
	var over := r.has_point(Ui.mouse(self))
	draw_rect(r, Color(0.16, 0.12, 0.07, 0.95) if over else Color(0.06, 0.05, 0.06, 0.95))
	draw_rect(r, Ui.GOLD_HI if over else Ui.GOLD_LO, false, 2.0)
	Ui.text(self, Ui.serif_b(), r.get_center().x, r.get_center().y, "SCHLIESSEN", 20, Ui.GOLD_HI if over else Ui.TEXT2, 1, 0.8)
	if note_t > 0.0:
		Ui.text(self, Ui.sans_b(), W * 0.5, CARD_Y - 12.0, note, 19, Color(Gear.NOTE_BAD, clampf(note_t, 0.0, 1.0)), 1, 0.7)

func _hero_card() -> void:
	Ui.panel(self, HERO, Ui.CARD, Ui.GOLD_LO)
	var hero := sim.hero
	var x := HERO.position.x
	var y := HERO.position.y
	Ui.text(self, Ui.serif_b(), HERO.get_center().x, y + 44, "ARKANISTIN" if hero.klass == "mage" else "SAMURAI", 30, Ui.GOLD_HI, 1, 0.8)
	Ui.text(self, Ui.cond_b(), HERO.get_center().x, y + 78, "STUFE %d" % sim.progress.level, 17, Ui.MUTED, 1, 0.6)
	var rows: Array = [["Leben", "%d / %d" % [int(ceilf(hero.hp)), int(hero.max_hp)]], ["Kraft", "%.1f" % hero.power],
		["Wirkflaeche", "%d %%" % int(roundf(hero.spell_area * 100.0))], ["Abklingzeit", "%d %%" % int(roundf(hero.spell_cdr * 100.0))]]
	var yy := y + 120.0
	for row in rows:
		Ui.text(self, Ui.sans(), x + 32, yy, row[0], 19, Ui.MUTED, 0, 0.5)
		Ui.text(self, Ui.sans_b(), HERO.end.x - 32, yy, row[1], 19, Ui.TEXT, 2, 0.5)
		draw_line(Vector2(x + 32, yy + 15), Vector2(HERO.end.x - 32, yy + 15), Color(Ui.GOLD_LO, 0.25), 1.0)
		yy += 34.0
	yy += 20.0
	Ui.text(self, Ui.cond_b(), x + 32, yy, "AUS DER AUSRUESTUNG", 16, Ui.ACCENT, 0, 0.5)
	yy += 34.0
	var any := false
	for k in Gear.STATS:
		var v := sim.gear.stat(k)
		if v <= 0.0:
			continue
		any = true
		Ui.text(self, Ui.sans(), x + 32, yy, Gear.stat_text(k, v), 17, Ui.TEXT2, 0, 0.5)
		yy += 27.0
	if not any:
		Ui.text(self, Ui.sans(), x + 32, yy, "Noch nichts angelegt", 17, Ui.MUTED, 0, 0.5)
	Ui.text(self, Ui.sans(), HERO.get_center().x, HERO.end.y - 32, "Funde in diesem Lauf: %d" % sim.gear.found, 16, Ui.MUTED, 1, 0.5)

func _eq_card() -> void:
	Ui.panel(self, EQ, Ui.CARD, Ui.GOLD_LO)
	# the piece in focus (hovered, else the weapon)
	var item = item_at(hover)
	if item == null:
		item = sim.gear.worn["weapon"]
	var b := Rect2(EQ.position.x + 18, EQ.position.y + 18, EQ.size.x - 36, 76)
	draw_rect(b, Color(0.03, 0.035, 0.06, 1.0))
	draw_rect(b, Color(Ui.GOLD_LO, 0.8), false, 1.0)
	if item != null:
		Ui.text(self, Ui.serif_b(), b.position.x + 76, b.position.y + 24, item["name"], 20, Gear.RARITY_COL[int(item["rarity"])], 0, 0.7)
		var keys: Array = item["order"]
		if not keys.is_empty():
			Ui.text(self, Ui.sans(), b.position.x + 76, b.position.y + 52, Gear.stat_text(keys[0], float(item["stats"][keys[0]])), 16, Ui.TEXT2, 0, 0.5)
	else:
		Ui.text(self, Ui.sans(), b.position.x + 16, b.get_center().y, "Kein Gegenstand gewaehlt", 17, Ui.MUTED, 0, 0.5)
	for i in Gear.SLOTS.size():
		var r := slot_rect(i)
		_cell(self, r, sim.gear.worn[Gear.SLOTS[i]], hover == i, false)
		Ui.text(self, Ui.cond_b(), r.get_center().x, r.end.y + 16, (Gear.SLOT_LABEL[Gear.SLOTS[i]] as String).to_upper(), 15, Ui.TEXT2, 1, 0.6)

func _bag_card() -> void:
	Ui.panel(self, BAGR, Ui.CARD, Ui.GOLD_LO)
	var x := BAGR.position.x
	Ui.text(self, Ui.cond_b(), x + 34, BAGR.position.y + 38, "INVENTAR", 20, Ui.GOLD_HI, 0, 0.6)
	Ui.text(self, Ui.sans_b(), BAGR.end.x - 34, BAGR.position.y + 38, "%d / %d" % [sim.gear.bag.size(), Gear.BAG], 18, Ui.TEXT2 if not sim.gear.bag_full() else Gear.NOTE_BAD, 2, 0.6)
	for i in Gear.BAG:
		var br := bag_rect(i)
		if not br[1]:
			continue
		var it = sim.gear.bag[i] if i < sim.gear.bag.size() else null
		_cell(self, br[0], it, hover == 100 + i, sim.gear.is_upgrade(it))
	# the scroll bar (equipment_bag_bar_draw)
	var ms := _max_scroll()
	if ms > 0:
		var bx := _bag_x0() + BAG_COLS * (BAG_CELL + BAG_GAP) + 4.0
		var by := BAGR.position.y + BAG_TOP
		var bh := _bag_rows() * (BAG_CELL + BAG_GAP) - BAG_GAP
		var th := maxf(18.0, bh * _bag_rows() / _bag_total())
		draw_rect(Rect2(bx, by, 5, bh), Color(Ui.TEXT2, 0.18))
		draw_rect(Rect2(bx, by + (bh - th) * scroll / ms, 5, th), Color(Ui.GOLD, 0.9))
	Ui.text(self, Ui.sans(), x + 34, BAGR.end.y - 30, "Ziehen oder Klick: anlegen / ablegen     Rechtsklick: ablegen / wegwerfen     Shift: vergleichen", 15, HINT, 0, 0.5)

## A place or a backpack cell (mv3_slot_cell): dark, a tint of the rarity, the frame lit under the pointer, the green
## arrow of a better piece.
func _cell(ci: CanvasItem, r: Rect2, item, on: bool, up: bool) -> void:
	ci.draw_rect(r, Color(0.035, 0.04, 0.06, 1.0))
	if item != null:
		var col: Color = Gear.RARITY_COL[int(item["rarity"])]
		ci.draw_rect(r.grow(-3.0), Color(col, 0.16))
		ci.draw_rect(r, Color(col, 0.75), false, 1.0)
	ci.draw_rect(r, Ui.GOLD_HI if on else Color(Ui.GOLD_LO, 0.7), false, 2.0 if on else 1.0)
	if up:
		var p := Vector2(r.end.x - 12, r.end.y - 7)
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -12), p + Vector2(7, -3), p + Vector2(2.5, -3), p + Vector2(2.5, 3),
			p + Vector2(-2.5, 3), p + Vector2(-2.5, -3), p + Vector2(-7, -3)]), GOOD)

func icon_of(item: Dictionary) -> Texture2D:
	return picture(item["slot"], int(item["rarity"]), sim.gear.klass)

## The symbol of a kind of equipment in the colour of a rarity (tests/tools/godot/icons/build_icons.py); the weapon is
## that of the class.
static func picture(slot: String, rarity: int, klass: String) -> Texture2D:
	return Ui.tex("eqi_%s_%d" % ["weapon_" + klass if slot == "weapon" else slot, clampi(rarity, 0, 3)])

## The symbol of an empty place: that of a common piece, faint.
func _empty_icon(i: int) -> Texture2D:
	return picture(Gear.SLOTS[i], 0, sim.gear.klass)

func _draw_icons(ci: CanvasItem) -> void:
	var lift: bool = drag.get("moved", false)
	for i in Gear.SLOTS.size():
		var r := slot_rect(i)
		var it = sim.gear.worn[Gear.SLOTS[i]]
		var src: bool = lift and drag["src"] == "slot" and drag["index"] == i
		if it != null:
			ci.draw_texture_rect(icon_of(it), Rect2(r.get_center() - Vector2(48, 48), Vector2(96, 96)), false, Color(1, 1, 1, 0.3 if src else 1.0))
		else:
			ci.draw_texture_rect(_empty_icon(i), Rect2(r.get_center() - Vector2(24, 24), Vector2(48, 48)), false, Color(1, 1, 1, 0.4))
	for i in mini(Gear.BAG, sim.gear.bag.size()):
		var br := bag_rect(i)
		if not br[1]:
			continue
		var src: bool = lift and drag["src"] == "bag" and drag["index"] == i
		ci.draw_texture_rect(icon_of(sim.gear.bag[i]), Rect2((br[0] as Rect2).get_center() - Vector2(24, 24), Vector2(48, 48)), false, Color(1, 1, 1, 0.3 if src else 1.0))
	var item = item_at(hover)
	if item == null:
		item = sim.gear.worn["weapon"]
	if item != null:
		ci.draw_texture_rect(icon_of(item), Rect2(EQ.position.x + 32, EQ.position.y + 32, 48, 48), false)

## While dragging: the places it may go light up; otherwise the tooltip of the piece under the pointer.
func _draw_top(ci: CanvasItem) -> void:
	if drag.get("moved", false):
		var t := Time.get_ticks_msec() / 1000.0
		for i in Gear.SLOTS.size():
			if _drop_ok(i):
				var r := slot_rect(i)
				ci.draw_rect(r.grow(-1.0), Color(GOOD, 0.14 + 0.06 * sin(t * 6.0)))
				ci.draw_rect(r, Color(GOOD, 0.8), false, 2.0)
		if drag["src"] == "slot" and not sim.gear.bag_full():
			var c := bag_rect(sim.gear.bag.size())
			if c[1]:
				ci.draw_rect(c[0], Color(GOOD, 0.6), false, 2.0)
		return
	var item = item_at(hover)
	if item == null:
		return
	var shift := force_shift or Input.is_key_pressed(KEY_SHIFT)
	var cur = sim.gear.worn[item["slot"]] if hover >= 100 and shift else null
	var L := Gear.tooltip(item, cur, "IM RUCKSACK" if hover >= 100 else "ANGELEGT")
	if hover >= 100:
		L.append(["" if shift else "Shift: mit angelegtem Gegenstand vergleichen", HINT, 14])
		if shift and cur == null:
			L[L.size() - 1] = ["Kein Gegenstand in diesem Platz angelegt", HINT, 14]
	L.append(["Ziehen oder Klick: anlegen  |  Rechtsklick: wegwerfen" if hover >= 100 else "Ziehen oder Klick: in den Rucksack  |  Rechtsklick: ablegen", HINT, 14])
	var m := Ui.mouse(self)
	if force_hover >= 0:
		m = (slot_rect(hover) if hover < 100 else bag_rect(hover - 100)[0] as Rect2).get_center()
	var w := _tip_w(L)
	var h := _tip_h(L)
	var x := clampf(m.x + 22.0, 8.0, W - w - 8.0)
	var y := clampf(m.y - 20.0, 8.0, 1080.0 - h - 8.0)
	if cur != null:
		var C := Gear.tooltip(cur, null, "ANGELEGT (zum Vergleich)")
		var wc := _tip_w(C)
		var x2 := x + w + 10.0
		if x2 + wc > W - 8.0:
			x2 = maxf(8.0, x - wc - 10.0)
		_tip(ci, C, x2, clampf(y, 8.0, 1080.0 - _tip_h(C) - 8.0), wc, Gear.RARITY_COL[int(cur["rarity"])])
	_tip(ci, L, x, y, w, Gear.RARITY_COL[int(item["rarity"])])

static func _tip_font(l: Array) -> Font:
	return Ui.book() if l.size() > 3 else (Ui.sans_b() if int(l[2]) >= 20 else Ui.sans())

func _tip_w(L: Array) -> float:
	var w := 300.0
	for l in L:
		w = maxf(w, Ui.text_w(_tip_font(l), l[0], l[2]) + 32.0)
	return w

func _tip_h(L: Array) -> float:
	var h := 18.0
	for l in L:
		h += float(l[2]) + 9.0
	return h

func _tip(ci: CanvasItem, L: Array, x: float, y: float, w: float, col: Color) -> void:
	var r := Rect2(x, y, w, _tip_h(L))
	ci.draw_rect(Rect2(r.position + Vector2(0, 5), r.size), Color(0, 0, 0, 0.4))
	ci.draw_rect(r, Color(0.03, 0.035, 0.06, 0.97))
	ci.draw_rect(r, Color(Ui.GOLD_LO, 0.8), false, 1.0)
	ci.draw_rect(r.grow(-3.0), Color(col, 0.85), false, 1.0)
	var yy := y + 10.0
	for l in L:
		var s := int(l[2])
		Ui.text(ci, _tip_font(l), x + 16, yy + s * 0.5 + 2.0, l[0], s, l[1], 0, 0.5)
		yy += s + 9.0

func _draw_held(ci: CanvasItem) -> void:
	if not drag.get("moved", false):
		return
	var m := Ui.mouse(self)
	var col: Color = Gear.RARITY_COL[int(drag["item"]["rarity"])]
	ci.draw_rect(Rect2(m - Vector2(28, 28), Vector2(56, 56)), Color(0.03, 0.035, 0.06, 0.8))
	ci.draw_rect(Rect2(m - Vector2(28, 28), Vector2(56, 56)), col, false, 2.0)
	ci.draw_texture_rect(icon_of(drag["item"]), Rect2(m - Vector2(24, 24), Vector2(48, 48)), false, Color(1, 1, 1, 0.92))
