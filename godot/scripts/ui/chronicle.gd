class_name Chronicle
extends RefCounted
## The chronicle: every sentence of the story a save game has found (Story), a page of the pause and of the title.
## On the left the words of the final bosses, one below the other in the order of the levels, their first letter large
## and gilded; on the right the others by level, then the items, then the rest. Nothing says who speaks, nothing
## explains, nothing counts what is missing (user 23.12.2026). A small mark stands before what is new since the last
## look. The right side scrolls with the wheel and the arrows.

const INK := Color8(226, 214, 186)
const FINAL_H := 92.0             # height of a final boss's sentence at most
const ROW := 36.0
const HEAD := 34.0
const GAP := 26.0
const SPLIT := 0.42               # the left side's share of the width
const PAD := 40.0
const ITEM_W := 176.0
const STEP := 72.0                # a notch of the wheel or a press of an arrow

var scroll := 0.0
var _drawn := 0.0                 # the scroll as drawn, it glides after the other
var _most := 0.0                  # the largest scroll of the picture drawn last

## What the right side shows: [{kind "head"|"line"|"rule", text, item, id}] in its order.
static func rows(found: Array) -> Array:
	var out: Array = []
	for l in Campaign.count():
		var lines: Array = []
		for e in Story.data()["places"]:
			if int(e["level"]) == l and found.has(e["id"]):
				lines.append({"kind": "line", "text": e["text"], "item": "", "id": e["id"]})
		if not lines.is_empty():
			out.append({"kind": "head", "text": Campaign.level(l)["name"], "item": "", "id": ""})
			out.append_array(lines)
	for part in [["items"], ["whisper", "life"]]:
		var lines: Array = []
		for p in part:
			for e in Story.data()[p]:
				if found.has(e["id"]):
					lines.append({"kind": "line", "text": e["text"], "item": String(e.get("item", "")), "id": e["id"]})
		if not lines.is_empty():
			out.append({"kind": "rule", "text": "", "item": "", "id": ""})
			out.append_array(lines)
	return out

## The words of the final bosses found so far, in the order of the levels.
static func finals(found: Array) -> Array:
	return Story.data()["final"].filter(func(e): return found.has(e["id"]))

static func _height(list: Array) -> float:
	var h := 0.0
	for i in list.size():
		var kind: String = list[i]["kind"]
		h += ROW if kind == "line" else ((HEAD if kind == "head" else 14.0) + (GAP if i > 0 else 0.0))
	return h

## The wheel and the arrows; true when it took them.
func input(ev: InputEvent) -> bool:
	var d := 0.0
	if ev is InputEventMouseButton and ev.pressed:
		d = -STEP if ev.button_index == MOUSE_BUTTON_WHEEL_UP else (STEP if ev.button_index == MOUSE_BUTTON_WHEEL_DOWN else 0.0)
	elif ev is InputEventKey and ev.pressed:
		match ev.physical_keycode:
			KEY_UP, KEY_W:
				d = -STEP
			KEY_DOWN, KEY_S:
				d = STEP
			KEY_PAGEUP:
				d = -STEP * 8.0
			KEY_PAGEDOWN:
				d = STEP * 8.0
	if d == 0.0:
		return false
	scroll = clampf(scroll + d, 0.0, _most)
	return true

func draw(ci: CanvasItem, r: Rect2, story: Story) -> void:
	var F := finals(story.found)
	var R := rows(story.found)
	if F.is_empty() and R.is_empty():
		Ui.text(ci, Ui.book(), r.get_center().x, r.get_center().y, "Noch steht hier nichts.", 30, Color(INK, 0.6), 1, 0.5)
		return
	var split := r.position.x + r.size.x * SPLIT
	_finals(ci, Rect2(r.position + Vector2(PAD, PAD), Vector2(r.size.x * SPLIT - PAD * 1.5, r.size.y - 2.0 * PAD)), F, story.fresh)
	if not R.is_empty():
		var x := split
		Ui.fade_v(ci, Rect2(x, r.position.y + PAD, 1, r.size.y * 0.5 - PAD), Color(Ui.GOLD_LO, 0.0), Color(Ui.GOLD_LO, 0.7))
		Ui.fade_v(ci, Rect2(x, r.get_center().y, 1, r.size.y * 0.5 - PAD), Color(Ui.GOLD_LO, 0.7), Color(Ui.GOLD_LO, 0.0))
		_rest(ci, Rect2(split + PAD, r.position.y + PAD * 0.7, r.end.x - split - PAD * 2.0, r.size.y - PAD * 1.4), R, story.fresh)

func _finals(ci: CanvasItem, r: Rect2, F: Array, fresh: Array) -> void:
	var h := minf(FINAL_H, r.size.y / 9.0)
	var s := h * 0.78
	for i in F.size():
		var y := r.position.y + i * h
		var box := Rect2(r.position.x, y, s, s)
		# the initial of a book: a dark field in a double golden line with a leaf at its corners
		Ui.fade_v(ci, box, Color("2A1F12"), Color("14100C"))
		ci.draw_rect(box, Ui.GOLD_LO, false, 1.5)
		ci.draw_rect(box.grow(-4.0), Color(Ui.GOLD, 0.45), false, 1.0)
		for c in [box.position, box.end]:
			Ui.diamond(ci, c.x, c.y, 4.0, Ui.GOLD)
		var text: String = F[i]["text"]
		var m := box.get_center()
		Ui.text(ci, Ui.serif_b(), m.x, m.y + s * 0.02, text.left(1), int(s * 0.72), Ui.GOLD_HI, 1, 0.8)
		var w := r.size.x - s - 20.0
		var size := Ui.fit_size(Ui.book(), text.substr(1), 31, w, 20)
		Ui.text(ci, Ui.book(), box.end.x + 12.0, m.y + s * 0.06, text.substr(1), size, INK, 0, 0.5)
		if fresh.has(F[i]["id"]):
			Ui.diamond(ci, box.position.x - 16.0, m.y, 4.5, Ui.GOLD_HI)

func _rest(ci: CanvasItem, r: Rect2, R: Array, fresh: Array) -> void:
	_most = maxf(0.0, _height(R) - r.size.y)
	scroll = clampf(scroll, 0.0, _most)
	_drawn = lerpf(_drawn, scroll, 0.35) if absf(_drawn - scroll) > 0.5 else scroll
	var y := r.position.y - _drawn
	for i in R.size():
		var e: Dictionary = R[i]
		var h := ROW
		if e["kind"] != "line":
			y += GAP if i > 0 else 0.0
			h = HEAD if e["kind"] == "head" else 14.0
		var a := clampf((y - r.position.y + 24.0) / 24.0, 0.0, 1.0) * clampf((r.end.y - y - h + 24.0) / 24.0, 0.0, 1.0)   # they fade in and out at the edges
		var cy := y + h * 0.5
		y += h
		if a <= 0.0:
			continue
		match e["kind"]:
			"head":
				Ui.text(ci, Ui.cond_b(), r.position.x, cy, String(e["text"]).to_upper(), 15, Color(Ui.MUTED, 0.75 * a), 0, 0.0)
				ci.draw_rect(Rect2(r.position.x, cy + 13.0, r.size.x, 1), Color(1, 1, 1, 0.07 * a))
			"rule":
				ci.draw_rect(Rect2(r.position.x, cy, r.size.x, 1), Color(1, 1, 1, 0.09 * a))
			_:
				var x := r.position.x
				if e["item"] != "":
					Ui.text(ci, Ui.sans(), x, cy, e["item"], 17, Color(Ui.MUTED, a), 0, 0.0)
					x += ITEM_W
				var size := Ui.fit_size(Ui.book(), e["text"], 25, r.end.x - x, 18)
				Ui.text(ci, Ui.book(), x, cy, e["text"], size, Color(INK, a), 0, 0.4)
				if fresh.has(e["id"]):
					Ui.diamond(ci, r.position.x - 15.0, cy, 4.0, Color(Ui.GOLD_HI, a))
	if _most > 0.0:
		var bar := Rect2(r.end.x + 18.0, r.position.y, 3.0, r.size.y)
		ci.draw_rect(bar, Color(1, 1, 1, 0.06))
		var k := r.size.y / (r.size.y + _most)
		ci.draw_rect(Rect2(bar.position.x, bar.position.y + (bar.size.y * (1.0 - k)) * _drawn / _most, 3.0, bar.size.y * k), Color(Ui.GOLD_LO, 0.9))
