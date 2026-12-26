class_name GearWindow
extends Control
## The page Held of the pause ([C], user 26.12.2026: status and equipment on one page): left what she is worth, with the
## bonus of every element; in the middle herself between her seven places, her weapon large below; right the backpack of
## 99 with its filters, under it the marked piece beside the worn one, value for value. Click marks a piece, a double or
## right click puts it on or takes it off, dragging does too; thrown away is only with the button (or Entf). A green
## arrow marks a piece that is better than the worn one.
## Every change runs through Gear.tx_* (whole or nothing); while dragging nothing changes. The run rests meanwhile.

const W := 1920.0
const L0 := 72.0                  # the values: from, to
const L1 := 412.0
const MID := 800.0
const R0 := 1188.0                # the backpack: from, to
const R1 := 1848.0
const CELL := 118.0               # a place beside her
const PLACES := [Vector2(501, 853), Vector2(498, 290), Vector2(498, 462), Vector2(498, 634), Vector2(984, 634), Vector2(984, 290), Vector2(984, 462)]   # Gear.SLOTS
const WEAPON := 146.0
const BAG_CELL := 78.0
const BAG_GAP := 5.0
const BAG_COLS := 8
const BAG_ROWS := 5
const BAG_TOP := 236.0
const CARD := Rect2(R0, 662, 660, 252)      # the marked piece and the worn one
const GOOD := Color8(126, 224, 170)
const FILTERS := [["Alle", []], ["Waffen", ["weapon"]], ["Ruestung", ["head", "chest", "hands", "feet"]], ["Schmuck", ["trinket", "ring"]]]

var sim: Sim
var audio: Sfx
var hover := -1                   # 0..6 a place, 100 + i a piece i of the backpack, -1 nothing
var sel := 0                      # the marked one, as hover
var filter := 0
var drag := {}                    # {src "bag"/"slot", index, slot, item, x0, y0, moved}
var scroll := 0                   # rows of the backpack scrolled away
var note := ""                    # the last refusal, shown for a while
var note_t := 0.0
var closing := false              # main reads it once: the window was closed
var force_hover := -1             # pictures (gear_hover=): this cell counts as under the pointer
var time := 0.0
var icons := Layer.new()          # pictures above the cards
var top := Layer.new()            # the targets of a drag, the hint of a sign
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
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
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
	if item_at(sel) == null:
		sel = 0
	audio.play("ui_click", 0.8)

func close_window(sound: bool = true) -> void:
	visible = false
	drag = {}
	if sound:
		audio.play("ui_back", 0.8)

func _process(dt: float) -> void:
	if not visible:
		return
	time += dt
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

# ---------------------------------------------------------------- geometry

func slot_rect(i: int) -> Rect2:
	return Rect2(PLACES[i], Vector2.ONE * (WEAPON if i == 0 else CELL))

func filter_rect(i: int) -> Rect2:
	var x := R0
	for k in i:
		x += Ui.text_w(Ui.cond_b(), String(FILTERS[k][0]).to_upper(), 18) + 34.0
	return Rect2(x, 183, Ui.text_w(Ui.cond_b(), String(FILTERS[i][0]).to_upper(), 18) + 28.0, 38)

func sort_rect() -> Rect2:
	return Rect2(R1 - 160.0, 183, 160, 38)

## The pieces of the backpack the filter lets through, as their numbers there.
func view() -> Array:
	var kinds: Array = FILTERS[filter][1]
	return range(sim.gear.bag.size()).filter(func(i): return kinds.is_empty() or kinds.has(sim.gear.bag[i]["slot"]))

func _bag_total() -> int:
	return int(ceilf(float(Gear.BAG if filter == 0 else maxi(view().size(), BAG_COLS * BAG_ROWS)) / BAG_COLS))

func _max_scroll() -> int:
	return maxi(0, _bag_total() - BAG_ROWS)

## Cell i of the backpack (of the view, with a filter) and whether its row is in view.
func bag_rect(i: int) -> Array:
	@warning_ignore("integer_division")
	var row := i / BAG_COLS - scroll
	var col := i % BAG_COLS
	var r := Rect2(R0 + col * (BAG_CELL + BAG_GAP), BAG_TOP + row * (BAG_CELL + BAG_GAP), BAG_CELL, BAG_CELL)
	return [r, row >= 0 and row < BAG_ROWS]

func _hit(p: Vector2) -> int:
	for i in Gear.SLOTS.size():
		if slot_rect(i).has_point(p):
			return i
	var V := view()
	for i in mini(Gear.BAG, _bag_total() * BAG_COLS):
		var b := bag_rect(i)
		if b[1] and (b[0] as Rect2).has_point(p):
			return 100 + (V[i] if i < V.size() else sim.gear.bag.size() + i - V.size())
	return -1

func item_at(h: int):
	if h < 0:
		return null
	if h >= 100:
		return sim.gear.bag[h - 100] if h - 100 < sim.gear.bag.size() else null
	return sim.gear.worn[Gear.SLOTS[h]]

## The piece the card shows: the one under the pointer, else the marked one.
func focus() -> int:
	return hover if hover >= 0 and item_at(hover) != null and drag.is_empty() else sel

## The buttons under the card: [{rect, id, label, kind}] of the marked piece.
func buttons() -> Array:
	if item_at(sel) == null:
		return []
	var out: Array = [{"rect": Rect2(R0, 928, 150, 46), "id": "wear" if sel >= 100 else "off", "label": "Anlegen" if sel >= 100 else "Ablegen", "kind": 0 if sel >= 100 else 1}]
	if sel >= 100:
		out.append({"rect": Rect2(R0 + 164.0, 928, 170, 46), "id": "throw", "label": "Wegwerfen", "kind": 1})
	return out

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
		elif not drag.is_empty():
			pass                      # a piece in the hand is neither thrown away nor put on by a key
		elif key == KEY_DELETE and sel >= 100:
			act("throw")
		elif (key == KEY_ENTER or key == KEY_KP_ENTER) and item_at(sel) != null:
			act("wear" if sel >= 100 else "off")
	elif ev is InputEventMouseMotion:
		if not drag.is_empty() and p.distance_to(Vector2(drag["x0"], drag["y0"])) > 5.0:
			drag["moved"] = true
			# a piece held at the upper or lower edge of the backpack scrolls it
			var bag := _bag_area()
			if bag.has_point(p):
				if p.y < bag.position.y + 10.0:
					scroll = maxi(0, scroll - 1)
				elif p.y > bag.end.y - 10.0:
					scroll = mini(_max_scroll(), scroll + 1)
	elif ev is InputEventMouseButton and ev.pressed:
		match ev.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if _bag_area().has_point(p):
					scroll = maxi(0, scroll - 1)
			MOUSE_BUTTON_WHEEL_DOWN:
				if _bag_area().has_point(p):
					scroll = mini(_max_scroll(), scroll + 1)
			MOUSE_BUTTON_LEFT:
				_press(p, h, ev.double_click)
			MOUSE_BUTTON_RIGHT:
				if not drag.is_empty():
					drag = {}
					audio.play("ui_back", 0.7)
				elif item_at(h) != null:
					sel = h
					act("wear" if h >= 100 else "off")
	elif ev is InputEventMouseButton and not ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and not drag.is_empty():
		var d := drag
		drag = {}
		if d["moved"] and h >= 0:
			_drop(d, h)
		# a plain click only marks; dropped outside every cell nothing changes

func _press(p: Vector2, h: int, twice: bool) -> void:
	for b in buttons():
		if (b["rect"] as Rect2).has_point(p):
			act(b["id"])
			return
	for i in FILTERS.size():
		if filter_rect(i).has_point(p):
			filter = i
			scroll = 0
			audio.play("ui_click", 0.7)
			return
	if sort_rect().has_point(p):
		sim.gear.tx_bag_sort()
		sel = 100 if sel >= 100 else sel
		scroll = 0
		audio.play("ui_click", 0.8)
		return
	if item_at(h) == null:
		return
	if h != sel:
		audio.play("ui_click", 0.6)
	sel = h
	if twice:
		act("wear" if h >= 100 else "off")
		return
	drag = {"src": "bag" if h >= 100 else "slot", "index": h - 100 if h >= 100 else h, "slot": "" if h >= 100 else Gear.SLOTS[h],
		"item": item_at(h), "x0": p.x, "y0": p.y, "moved": false}

## Puts the marked piece on, takes it off or throws it away. What she took off for it lies in its cell and stays marked,
## to change back at once.
func act(id: String) -> void:
	var it = item_at(sel)
	if it == null:
		return
	match id:
		"wear":
			var slot: String = it["slot"]
			_done(sim.gear.tx_equip_from_bag(sim, sel - 100, slot), "spell_select")
			if item_at(sel) == null or item_at(sel)["slot"] != slot:
				sel = Gear.SLOTS.find(slot)
		"off":
			_done(sim.gear.tx_unequip(sim, Gear.SLOTS[sel]), "ui_back")
			if sim.gear.worn[it["slot"]] == null:
				sel = 100 + sim.gear.bag.size() - 1
		"throw":
			if sel >= 100 and sim.gear.tx_discard(sel - 100):
				audio.play("ui_back", 0.8)
				if item_at(sel) == null:
					sel = 100 + sim.gear.bag.size() - 1 if not sim.gear.bag.is_empty() else 0

func _drop(d: Dictionary, h: int) -> void:
	if d["src"] == "bag" and h < 100:
		_done(sim.gear.tx_equip_from_bag(sim, d["index"], Gear.SLOTS[h]), "spell_select")
	elif d["src"] == "bag":
		_done(sim.gear.tx_bag_move(d["index"], h - 100), "ui_click")
	elif h >= 100:
		_done(sim.gear.tx_slot_to_bag(sim, d["slot"], h - 100), "ui_back")
	elif Gear.SLOTS[h] != d["slot"]:
		sim.gear.note = "Passt nicht in diesen Platz (%s)" % Gear.SLOT_LABEL[d["item"]["slot"]]   # equipment_tx_slot_to_slot
		_done(false, "")

func _done(ok: bool, sound: String) -> void:
	if ok:
		if sound != "":
			audio.play(sound, 0.8)
	else:
		audio.play("ui_back", 0.6)

func _bag_area() -> Rect2:
	return Rect2(R0, BAG_TOP, R1 - R0 + 14.0, BAG_ROWS * (BAG_CELL + BAG_GAP) - BAG_GAP)

# ---------------------------------------------------------------- drawing

func _draw() -> void:
	Ui.window(self, PauseMenu.AREA)
	draw_rect(Rect2(434, 126, 730, 912), Color(0, 0, 0, 0.28))
	for x in [434.0, 1164.0]:
		Ui.fade_v(self, Rect2(x, 150, 1, 430), Color(Ui.GOLD_LO, 0.0), Color(Ui.GOLD_LO, 0.6))
		Ui.fade_v(self, Rect2(x, 580, 1, 430), Color(Ui.GOLD_LO, 0.6), Color(Ui.GOLD_LO, 0.0))
	_values()
	_hero()
	_bag()
	_card()
	if note_t > 0.0:
		Ui.text(self, Ui.sans_b(), R0, 1000.0, note, 18, Color(Gear.NOTE_BAD, clampf(note_t, 0.0, 1.0)), 0, 0.7)
	else:
		Ui.text(self, Ui.sans(), R0, 1000.0, "Doppelklick oder Ziehen: anlegen und ablegen", 17, Ui.MUTED, 0, 0.5)

static func pct(v: float) -> String:
	return "%d %%" % roundi(v * 100.0)

static func plus(v: float) -> String:
	return "%s%d %%" % ["+" if v >= 0.0 else "-", roundi(absf(v) * 100.0)]

## What she is worth: her blows, her elements, what keeps her alive. Numbers of her run, never a rule.
func values() -> Array:
	var h := sim.hero
	var T := sim.talents
	var G := sim.gear
	var blows: Array = [["Kraft", ("%.1f" % h.power).replace(".", ",")], ["Kritische Treffer", pct(h.crit)], ["Ausholzeit", pct(h.spell_cdr)], ["Wirkflaeche", pct(h.spell_area)],
		["Jeder dritte Hieb", plus(sim.finish_factor(true) - 1.0)], ["Zauberschaden", plus(T.stat("spell_pct"))], ["Reaktionen", plus(G.stat("rx_pct") + T.stat("rx_pct"))]]
	var life: Array = [["Leben", "%d / %d" % [int(ceilf(h.hp)), int(h.max_hp)]], ["Ruestung", str(roundi(h.armor))], ["Weniger Schaden", pct(h.dr)],
		["Heilung der Zauber", plus(G.stat("heal_pct"))], ["Tempo", plus(h.move_mult * (1.0 + h.bless_move) - 1.0)]]
	return [blows, life]

## The bonus of element el on her abilities, from equipment and talents (Sim.ability_factor).
func element_bonus(el: int) -> float:
	return sim.gear.stat(Sim.EL_PCT[el]) + (sim.talents.stat("elem_pct") if el <= 2 else 0.0)

func _values() -> void:
	var V := values()
	Ui.section(self, L0, L1, 162, "Angriff")
	var y := 198.0
	for r in V[0]:
		Ui.row(self, L0, L1, y, r[0], r[1])
		y += 33.0
	y += 14.0
	Ui.section(self, L0, L1, y, "Schaden je Element")
	y += 33.0
	var most := 0.4
	for el in ElementBank.COUNT:
		most = maxf(most, element_bonus(el))
	for el in ElementBank.COUNT:
		var b := element_bonus(el)
		var col := Ui.gem_col(el)
		Ui.element_gem(self, L0 + 11.0, y, 9.0, el, b > 0.0)
		Ui.text(self, Ui.sans(), L0 + 32.0, y, AbilityData.element_name(el), 18, Ui.TEXT2 if b > 0.0 else Ui.MUTED, 0, 0.5)
		draw_rect(Rect2(L0 + 138.0, y - 3.0, 130.0, 6.0), Color(1, 1, 1, 0.08))
		if b > 0.0:
			Ui.fade_x(self, Rect2(L0 + 138.0, y - 3.0, 130.0 * b / most, 6.0), col.darkened(0.55), col.lightened(0.1))
		Ui.text(self, Ui.sans_b(), L1, y, plus(b) if b > 0.0 else "–", 18, Ui.TEXT if b > 0.0 else Ui.MUTED, 2, 0.5)
		y += 28.0
	y += 16.0
	Ui.section(self, L0, L1, y, "Ueberleben")
	y += 34.0
	for r in V[1]:
		Ui.row(self, L0, L1, y, r[0], r[1])
		y += 31.0
	var more: Array = Gear.PJ.filter(func(k): return sim.gear.stat(k) > 0.0)
	if sim.gear.stat("dur_pct") > 0.0:
		more.append("dur_pct")
	if more.is_empty():
		return
	y += 14.0
	Ui.section(self, L0, L1, y, "Besonderes")
	y += 31.0
	for k in more:
		var s := Gear.stat_text(k, sim.gear.stat(k))
		Ui.text(self, Ui.sans(), L0, y, s, Ui.fit_size(Ui.sans(), s, 18, L1 - L0, 15), Ui.TEXT2, 0, 0.5)
		y += 25.0

## The signs of "Wirkt auf dich" between her name and her head ([entry, rect]).
func buff_signs() -> Array:
	var L := Buffs.list(sim)
	var per := 9
	var out: Array = []
	for i in L.size():
		@warning_ignore("integer_division")
		var row := i / per
		var n := mini(per, L.size() - row * per)
		out.append([L[i], Rect2(MID - (n * 39.0 - 9.0) * 0.5 + (i % per) * 39.0, 244.0 + row * 39.0, 30, 30)])
	return out

## The name of a piece under its place: one line, or two when it is too long for it.
static func name_lines(name: String, w: float) -> PackedStringArray:
	var cut := name.rfind(" der ")
	cut = maxi(cut, maxi(name.rfind(" des "), name.rfind(" gegen ")))
	if cut < 0 or Ui.text_w(Ui.sans(), name, 17) <= w:
		return [name]
	return [name.left(cut), name.substr(cut + 1)]

func _hero() -> void:
	var k := sim.hero.klass
	Ui.text(self, Ui.serif_b(), MID, 174, "Arkanistin" if k == "mage" else "Samurai", 44, Ui.GOLD_HI, 1, 0.9)
	Ui.text(self, Ui.cond_b(), MID, 216, "STUFE %d" % sim.progress.level, 19, Ui.TEXT2, 1, 0.6)
	for i in 10:
		draw_circle(Vector2(MID, 560), 330.0 - i * 28.0, Color(1.0, 0.72, 0.36, 0.011))
	var t := Ui.tex("hero_" + k)
	var s := minf(470.0 / t.get_height(), 366.0 / t.get_width())
	draw_set_transform(Vector2(MID, 818), 0.0, Vector2(1.0, 0.16))
	for i in 6:
		draw_circle(Vector2.ZERO, 190.0 - i * 24.0, Color(0, 0, 0, 0.13))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(t, Rect2(MID - t.get_width() * s * 0.5, 822.0 - t.get_height() * s, t.get_width() * s, t.get_height() * s), false)
	for e in buff_signs():
		var r: Rect2 = e[1]
		Buffs.draw_sign(self, e[0], r.position.x, r.position.y, r.size.x, 0.0, false)
	for i in Gear.SLOTS.size():
		var r := slot_rect(i)
		var it = sim.gear.worn[Gear.SLOTS[i]]
		_cell(self, r, it, hover == i, sel == i and it != null, false)
		if i == 0:
			continue
		var name: String = it["name"] if it != null else Gear.SLOT_LABEL[Gear.SLOTS[i]]
		var parts := name_lines(name, 168.0)
		for j in parts.size():
			Ui.text(self, Ui.sans(), r.get_center().x, r.end.y + 17 + j * 20, parts[j], Ui.fit_size(Ui.sans(), parts[j], 17, 168.0, 15), Gear.RARITY_COL[int(it["rarity"])] if it != null else Ui.MUTED, 1, 0.7)
	var w = sim.gear.worn["weapon"]
	var x := slot_rect(0).end.x + 26.0
	Ui.text(self, Ui.cond_b(), x, 866, "WAFFE", 17, Ui.MUTED, 0, 0.6)
	if w == null:
		Ui.text(self, Ui.sans(), x, 896, "Noch keine gefunden", 19, Ui.MUTED, 0, 0.5)
		return
	Ui.text(self, Ui.serif_b(), x, 895, w["name"], Ui.fit_size(Ui.serif_b(), w["name"], 26, 1148.0 - x, 17), Gear.RARITY_COL[int(w["rarity"])], 0, 0.8)
	var y := 927.0
	for key in w["order"]:
		Ui.text(self, Ui.sans(), x, y, Gear.stat_text(key, float(w["stats"][key])), 18, Ui.TEXT2, 0, 0.5)
		y += 24.0

func _bag() -> void:
	var m := Ui.mouse(self)
	Ui.section(self, R0, R1, 162, "Rucksack", "%d / %d" % [sim.gear.bag.size(), Gear.BAG])
	for i in FILTERS.size():
		var r := filter_rect(i)
		var on := i == filter
		if on:
			Ui.fade_v(self, r, Color("E9C678"), Color("B0823C"))
		else:
			draw_rect(r, Color(1, 1, 1, 0.09 if r.has_point(m) else 0.045))
		Ui.text(self, Ui.cond_b(), r.get_center().x, r.get_center().y, String(FILTERS[i][0]).to_upper(), 18, Color("17100A") if on else Ui.TEXT2, 1, 0.0)
	var q := sort_rect()
	Ui.text(self, Ui.cond_b(), q.end.x, q.get_center().y, "BESTE ZUERST", 18, Ui.GOLD_HI if q.has_point(m) else Ui.TEXT2, 2, 0.5)
	var V := view()
	for i in mini(Gear.BAG, _bag_total() * BAG_COLS):
		var br := bag_rect(i)
		if not br[1]:
			continue
		var n: int = V[i] if i < V.size() else -1
		var it = sim.gear.bag[n] if n >= 0 else null
		_cell(self, br[0], it, n >= 0 and hover == 100 + n, n >= 0 and sel == 100 + n, sim.gear.is_upgrade(it))
	var ms := _max_scroll()
	if ms > 0:
		var a := _bag_area()
		var bar := Rect2(a.end.x - 6.0, a.position.y, 4.0, a.size.y)
		var th := maxf(18.0, bar.size.y * BAG_ROWS / _bag_total())
		draw_rect(bar, Color(1, 1, 1, 0.07))
		draw_rect(Rect2(bar.position.x, bar.position.y + (bar.size.y - th) * scroll / ms, 4.0, th), Color(Ui.GOLD, 0.8))

## The marked piece and what she wears in its place, value for value.
func _card() -> void:
	var h := focus()
	var it = item_at(h)
	Ui.field(self, CARD)
	var x0 := CARD.position.x + 20.0
	if it == null:
		Ui.text(self, Ui.sans(), x0, CARD.position.y + 32.0, "Nichts ausgewaehlt", 19, Ui.MUTED, 0, 0.5)
		return
	var half := CARD.size.x * 0.5
	var worn = sim.gear.worn[it["slot"]] if h >= 100 else null
	if h >= 100:
		draw_rect(Rect2(CARD.position.x + half, CARD.position.y + 14.0, 1, CARD.size.y - 28.0), Ui.LINE)
		_piece(x0, x0 + half - 40.0, it, worn, "Ausgewaehlt" if h == sel else "Im Rucksack", true)
		if worn != null:
			_piece(x0 + half, x0 + CARD.size.x - 40.0, worn, it, "Getragen", false)
		else:
			Ui.text(self, Ui.sans(), x0 + half, CARD.position.y + 24.0, "Getragen", 16, Ui.MUTED, 0, 0.5)
			Ui.text(self, Ui.sans(), x0 + half, CARD.position.y + 54.0, "Nichts an diesem Platz", 19, Ui.MUTED, 0, 0.5)
	else:
		_piece(x0, x0 + half - 40.0, it, null, "Getragen", false)
	if h != sel:                      # the buttons belong to the marked piece, not to the one under the pointer
		return
	for b in buttons():
		var r: Rect2 = b["rect"]
		Ui.button(self, r, b["label"], b["kind"], r.has_point(Ui.mouse(self)))

## A piece with its values; other: the one to compare with. better: its values say what they add, else what is lost.
func _piece(x0: float, x1: float, it: Dictionary, other, title: String, better: bool) -> void:
	var y := CARD.position.y + 24.0
	Ui.text(self, Ui.sans(), x0, y, title, 16, Ui.MUTED, 0, 0.5)
	Ui.text(self, Ui.sans(), x1, y, "%s  ·  Stufe %d" % [Gear.SLOT_LABEL[it["slot"]], int(it["ilvl"])], 16, Ui.MUTED, 2, 0.5)
	Ui.text(self, Ui.serif_b(), x0, y + 29.0, it["name"], Ui.fit_size(Ui.serif_b(), it["name"], 23, x1 - x0, 15), Gear.RARITY_COL[int(it["rarity"])], 0, 0.8)
	y += 62.0
	for key in it["order"]:
		var v := float(it["stats"][key])
		var side := 0.0
		if other != null:
			var had: bool = (other["stats"] as Dictionary).has(key)
			var by := v - (float(other["stats"][key]) if had else 0.0)
			var s := ""
			if better and absf(by) > 0.0001:
				s = Gear.stat_delta(key, by)
			elif not better and not had:
				s = "entfaellt"
			if s != "":
				side = Ui.text(self, Ui.sans_b(), x1, y, s, 17, Ui.UP if better and by > 0.0 else Gear.NOTE_BAD, 2, 0.5) + 8.0
		var vw := Ui.text(self, Ui.sans_b(), x1 - side, y, Gear.stat_value(key, v), 18, Ui.TEXT, 2, 0.5)
		var label: String = Gear.STATS[key][0]
		Ui.text(self, Ui.sans(), x0, y, label, Ui.fit_size(Ui.sans(), label, 18, x1 - x0 - side - vw - 10.0, 15), Ui.MUTED, 0, 0.5)
		y += 27.0
	var tale := Story.item_entry(it["name"])        # eleven pieces carry a line of the story
	if not tale.is_empty():
		Words.para(self, Ui.book(), tale["text"], x0, y + 8.0, 20, x1 - x0, Gear.TALE_COL)

## A place or a cell of the backpack: dark, a glow of the rarity from below, its frame; the marked one is lit; the green
## arrow of a better piece.
func _cell(ci: CanvasItem, r: Rect2, item, over: bool, on: bool, up: bool) -> void:
	var col: Color = Gear.RARITY_COL[int(item["rarity"])] if item != null else Color(1, 1, 1)
	if on:
		for i in 4:
			ci.draw_rect(r.grow(2.0 + i * 3.0), Color(Ui.GOLD, 0.11 * (1.0 - i / 4.0)), false, 4.0)
	ci.draw_rect(r, Color(0.02, 0.022, 0.034, 0.92))
	if item != null:
		Ui.fade_v(ci, r, Color(col, 0.05), Color(col, 0.26))
	ci.draw_rect(r, Ui.GOLD_HI if on else (Color(col, 0.75) if item != null else Color(1, 1, 1, 0.09)), false, 2.0 if on or over else 1.0)
	if over and not on:
		ci.draw_rect(r, Color(1, 1, 1, 0.07))
	if up:
		var p := Vector2(r.end.x - 14, r.position.y + 15)
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -8), p + Vector2(8, 6), p + Vector2(-8, 6)]), GOOD)

func icon_of(item: Dictionary) -> Texture2D:
	return picture(item["slot"], int(item["rarity"]), sim.gear.klass)

## The symbol of a kind of equipment in the colour of a rarity (tests/tools/godot/icons/build_icons.py); the weapon is
## that of the class.
static func picture(slot: String, rarity: int, klass: String) -> Texture2D:
	return Ui.tex("eqi_%s_%d" % ["weapon_" + klass if slot == "weapon" else slot, clampi(rarity, 0, 3)])

func _draw_icons(ci: CanvasItem) -> void:
	var lift: bool = drag.get("moved", false)
	for i in Gear.SLOTS.size():
		var r := slot_rect(i)
		var it = sim.gear.worn[Gear.SLOTS[i]]
		var src: bool = lift and drag["src"] == "slot" and drag["index"] == i
		if it != null:
			ci.draw_texture_rect(icon_of(it), r.grow(-r.size.x * 0.1), false, Color(1, 1, 1, 0.3 if src else 1.0))
		else:                                     # an empty place: the symbol of a common piece, faint
			ci.draw_texture_rect(picture(Gear.SLOTS[i], 0, sim.gear.klass), r.grow(-r.size.x * 0.25), false, Color(1, 1, 1, 0.22))
	var V := view()
	for i in V.size():
		var br := bag_rect(i)
		if not br[1]:
			continue
		var src: bool = lift and drag["src"] == "bag" and drag["index"] == V[i]
		ci.draw_texture_rect(icon_of(sim.gear.bag[V[i]]), (br[0] as Rect2).grow(-9.0), false, Color(1, 1, 1, 0.3 if src else 1.0))

## While dragging the places it may go light up; otherwise the hint of the sign under the pointer.
func _draw_top(ci: CanvasItem) -> void:
	if drag.get("moved", false):
		for i in Gear.SLOTS.size():
			if _drop_ok(i):
				var r := slot_rect(i)
				ci.draw_rect(r, Color(GOOD, 0.14 + 0.06 * sin(time * 6.0)))
				ci.draw_rect(r, Color(GOOD, 0.9), false, 2.0)
		if drag["src"] == "slot" and not sim.gear.bag_full():
			var c := bag_rect(view().size())
			if c[1]:
				ci.draw_rect(c[0], Color(GOOD, 0.6), false, 2.0)
		return
	for e in buff_signs():
		var r: Rect2 = e[1]
		if r.grow(3.0).has_point(Ui.mouse(self)):
			Buffs.tip_draw(ci, e[0], Vector2(r.position.x, r.end.y + 10.0), Vector2(W, 1080.0))
			return

func _draw_held(ci: CanvasItem) -> void:
	if not drag.get("moved", false):
		return
	var r := Rect2(Ui.mouse(self) - Vector2(39, 39), Vector2(78, 78))
	var col: Color = Gear.RARITY_COL[int(drag["item"]["rarity"])]
	ci.draw_rect(r.grow(5.0), Color(0, 0, 0, 0.35))
	ci.draw_rect(r, Color(0.03, 0.035, 0.06, 0.9))
	ci.draw_rect(r, col, false, 2.0)
	ci.draw_texture_rect(icon_of(drag["item"]), r.grow(-9.0), false)
