class_name Screens
extends Control
## The windows of a run in the look of K75: the choice of a level-up (concept C: the game darkened, a mark with the
## level, cards with symbol, name, ranks, text and values before and after), the window of a lost life, the end of the
## run with its numbers, and the pause. The windows only report what the player chose; main hands it to the game logic.

signal restart
signal leave

const W := 1920.0
const H := 1080.0
const CARD_W := 410.0
const CARD_H := 610.0

var sim: Sim
var audio: Sfx
var mode := ""                    # "", "choice", "life", "end", "pause"
var age := 0.0
var sel := 0
var paused := false
var choose := -1                  # the card the player took (main reads it once)
var reroll := false               # "Neu wuerfeln" was pressed (main reads it once)
var confirm := false
var buttons: Array = []           # [{rect, id}] of the picture drawn last
var hover := ""
var time := 0.0
var pix := PixLayer.new()

class PixLayer:
	extends Control
	var items: Array = []         # [texture, rect]
	func _draw() -> void:
		for it in items:
			draw_texture_rect(it[0], it[1], false)

func setup(s: Sim, a: Sfx) -> void:
	sim = s
	audio = a
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	pix.set_anchors_preset(Control.PRESET_FULL_RECT)
	pix.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pix.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(pix)

func take_choose() -> int:
	var k := choose
	choose = -1
	return k

func take_reroll() -> bool:
	var r := reroll
	reroll = false
	return r

func take_confirm() -> bool:
	var c := confirm
	confirm = false
	return c

func open() -> bool:
	return mode != ""

func _process(dt: float) -> void:
	time += dt
	var m := ""
	if sim.over:
		m = "end"
	elif sim.life_lost:
		m = "life"
	elif not sim.progress.choice.is_empty():
		m = "choice"
	elif paused:
		m = "pause"
	if m != mode:
		mode = m
		age = 0.0
		sel = 0
		hover = ""
	age += dt
	queue_redraw()

func _press(id: String) -> void:
	match id:
		"card":
			if age >= 0.35:
				choose = sel
				audio.play("spell_select", 0.9)
		"reroll":
			if age >= 0.35 and sim.progress.can_reroll():
				reroll = true
				age = 0.0
				audio.play("spell_select", 0.7)
		"continue":
			if age >= 0.5:
				confirm = true
				audio.play("ui_click", 0.8)
		"resume":
			paused = false
			audio.play("ui_back", 0.8)
		"restart":
			paused = false
			audio.play("ui_click", 0.8)
			restart.emit()
		"leave":
			leave.emit()

func _input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var key: int = ev.physical_keycode
		if key == KEY_ESCAPE:
			if mode == "":
				paused = true
				audio.play("ui_click", 0.7)
			elif mode == "pause":
				_press("resume")
			elif mode == "end":
				_press("leave")
			get_viewport().set_input_as_handled()
			return
		if mode == "":
			return
		var enter := key == KEY_ENTER or key == KEY_KP_ENTER or key == KEY_SPACE
		match mode:
			"choice":
				var n := sim.progress.choice.size()
				if key == KEY_LEFT or key == KEY_A:
					sel = (sel + n - 1) % n
				elif key == KEY_RIGHT or key == KEY_D:
					sel = (sel + 1) % n
				elif enter:
					_press("card")
				elif key == KEY_R:
					_press("reroll")
				elif key >= KEY_1 and key <= KEY_9 and key - KEY_1 < n:
					sel = key - KEY_1
					_press("card")
			"life":
				if enter:
					_press("continue")
			"end":
				if enter:
					_press("restart")
			"pause":
				if enter:
					_press("resume")
		get_viewport().set_input_as_handled()
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and mode != "":
		var p := get_local_mouse_position()
		for b in buttons:
			if (b["rect"] as Rect2).has_point(p):
				if (b["id"] as String).begins_with("card"):
					sel = int((b["id"] as String).substr(4))
					_press("card")
				else:
					_press(b["id"])
				break
		get_viewport().set_input_as_handled()

func _button(r: Rect2, label: String, id: String, strong: bool = true) -> void:
	var over := r.has_point(get_local_mouse_position())
	if over and hover != id:
		hover = id
		audio.play("ui_hover", 0.4)
	var hi := over or strong
	draw_rect(r, Color(0.16, 0.12, 0.07, 0.95) if hi else Color(0.06, 0.05, 0.06, 0.95))
	if hi:
		Ui.fade_v(self, r, Color(Ui.GOLD_HI, 0.3 if over else 0.16), Color(Ui.GOLD_LO, 0.05))
	draw_rect(r, Ui.GOLD_HI if over else (Ui.GOLD if strong else Ui.GOLD_LO), false, 2.0)
	Ui.text(self, Ui.serif_b(), r.get_center().x, r.get_center().y, label, 20, Ui.GOLD_HI if hi else Ui.TEXT2, 1, 0.8)
	buttons.append({"rect": r, "id": id})

func _draw() -> void:
	buttons.clear()
	pix.items.clear()
	if mode != "":
		var a := clampf(age / 0.18, 0.0, 1.0)
		draw_rect(Rect2(0, 0, W, H), Color(0.01, 0.008, 0.02, 0.62 * a))
		match mode:
			"choice":
				_choice(a)
			"life":
				_life()
			"end":
				_end()
			"pause":
				_pause()
	pix.queue_redraw()

func _title(y: float, text: String, col: Color, sub: String = "") -> void:
	Ui.text(self, Ui.serif_b(), W * 0.5, y, text, 46, col, 1, 0.9)
	Ui.piece(self, "divider", W * 0.5, y + 40.0)
	if sub != "":
		Ui.text(self, Ui.sans(), W * 0.5, y + 70.0, sub, 20, Ui.MUTED, 1, 0.7)

func _choice(a: float) -> void:
	var P := sim.progress
	var cards: Array = P.choice
	var draw_on: bool = P.choice_source == "levelup" and not cards[0].get("info", false)
	_title(140.0, "STUFE %d" % P.level, Ui.GOLD_HI, "Waehle mit Klick, Enter oder Leertaste" + (", R wuerfelt neu" if draw_on and P.reroll_left > 0 else ""))
	var n := cards.size()
	var gap := 36.0
	var x0 := W * 0.5 - (n * CARD_W + (n - 1) * gap) * 0.5
	var y0 := 248.0 + (1.0 - a) * 30.0
	var mouse := get_local_mouse_position()
	for i in n:
		var r := Rect2(x0 + i * (CARD_W + gap), y0, CARD_W, CARD_H)
		if r.has_point(mouse) and sel != i:
			sel = i
		_card(r, cards[i], i == sel, i)
	if draw_on:
		_button(Rect2(W * 0.5 - 150, y0 + CARD_H + 16.0, 300, 42), "NEU WUERFELN  %d" % P.reroll_left, "reroll", false)

func _card(r: Rect2, c: Dictionary, on: bool, index: int) -> void:
	Ui.panel(self, r, Ui.CARD, Ui.GOLD if on else Ui.GOLD_LO, 1.0 if on else 0.0)
	var cx := r.get_center().x
	var y := r.position.y
	if c.get("info", false):
		Ui.text(self, Ui.serif_b(), cx, y + 120, c["title"], 30, Ui.GOLD_HI if on else Ui.TEXT, 1, 0.8)
		Ui.text(self, Ui.cond_b(), cx, y + 170, "MAXIMUM", 16, Ui.GOLD_HI, 1, 0.6)
		for k in 9:
			Ui.diamond(self, cx + (k - 4) * 26.0, y + 214, 7.0, Ui.GOLD, Ui.GOLD_LO)
		draw_multiline_string(Ui.sans(), Vector2(r.position.x + 32, y + 270), c["text"], HORIZONTAL_ALIGNMENT_CENTER, CARD_W - 64, 17, 5, Ui.TEXT2)
		_button(Rect2(r.position.x + 32, r.end.y - 62, CARD_W - 64, 42), "WEITER", "card%d" % index, on)
		return
	# symbol in its frame
	draw_rect(Rect2(cx - 70, y + 30, 140, 140), Color(0.02, 0.015, 0.02, 1.0))
	draw_rect(Rect2(cx - 70, y + 30, 140, 140), Ui.GOLD if on else Ui.GOLD_LO, false, 2.0)
	pix.items.append([Ui.ability_icon(c["form"], c["el"]), Rect2(cx - 64, y + 36, 128, 128)])
	Ui.text(self, Ui.serif_b(), cx, y + 204, c["title"], 30, Ui.GOLD_HI if on else Ui.TEXT, 1, 0.8)
	# chips: kind and element
	var chips: Array = [c["kind"], c["element"], "Aktiv" if c["active"] else "Passiv"]
	var cw := 0.0
	for s in chips:
		cw += Ui.text_w(Ui.cond_b(), (s as String).to_upper(), 16) + 28.0
	var chx := cx - (cw + 8.0 * (chips.size() - 1)) * 0.5
	for s in chips:
		var label := (s as String).to_upper()
		var w := Ui.text_w(Ui.cond_b(), label, 16) + 28.0
		draw_rect(Rect2(chx, y + 232, w, 24), Color(0.12, 0.09, 0.06, 0.95))
		draw_rect(Rect2(chx, y + 232, w, 24), Color(Ui.BRONZE, 0.9), false, 1.0)
		Ui.text(self, Ui.cond_b(), chx + w * 0.5, y + 244, label, 16, Ui.element_col(c["el"]) if s == c["element"] else Ui.TEXT2, 1, 0.6)
		chx += w + 8.0
	# nine ranks: the ones held gold, the one this card gives bright
	var rank: int = c["rank"]
	for k in 9:
		var px := cx + (k - 4) * 26.0
		if k + 1 < rank:
			Ui.diamond(self, px, y + 284, 7.0, Ui.GOLD, Ui.GOLD_LO)
		elif k + 1 == rank:
			Ui.diamond(self, px, y + 284, 9.0, Color.WHITE.lerp(Ui.GOLD_HI, 0.5 + 0.5 * sin(time * 5.0)), Ui.GOLD_HI)
		else:
			Ui.diamond(self, px, y + 284, 6.0, Color(0.1, 0.08, 0.09), Ui.GOLD_LO)
	Ui.text(self, Ui.cond_b(), cx, y + 310, ("NEU  -  RANG %d VON 9" if c["new"] else "RANG %d VON 9") % rank, 16, Ui.GOLD_HI if c["new"] else Ui.MUTED, 1, 0.6)
	draw_multiline_string(Ui.sans(), Vector2(r.position.x + 32, y + 350), c["text"], HORIZONTAL_ALIGNMENT_LEFT, CARD_W - 64, 17, 5, Ui.TEXT2)
	# values before and after
	var ry := y + 452.0
	for row in c["rows"]:
		Ui.text(self, Ui.sans(), r.position.x + 32, ry, row[0], 17, Ui.MUTED, 0, 0.5)
		var changed: bool = row[1] != row[2] and not c["new"]
		var wv := Ui.text(self, Ui.sans_b(), r.end.x - 32, ry, row[2], 18, Ui.UP if changed else Ui.TEXT, 2, 0.5)
		if changed:
			Ui.text(self, Ui.sans(), r.end.x - 32 - wv - 10, ry, row[1] + "  >", 17, Ui.MUTED, 2, 0.5)
		ry += 24.0
	_button(Rect2(r.position.x + 32, r.end.y - 62, CARD_W - 64, 42), "WAEHLEN", "card%d" % index, on)

func _life() -> void:
	var r := Rect2(W * 0.5 - 330, 340, 660, 330)
	Ui.panel(self, r, Ui.CARD, Ui.GOLD_LO)
	Ui.text(self, Ui.serif_b(), W * 0.5, r.position.y + 62, "LEBEN VERLOREN", 40, Ui.HP, 1, 0.9)
	Ui.piece(self, "divider", W * 0.5, r.position.y + 100)
	for i in Sim.LIVES:
		Ui.piece(self, "heart_0" if i < sim.lives else "heart_1", W * 0.5 + (i - (Sim.LIVES - 1) * 0.5) * 44.0, r.position.y + 140)
	Ui.text(self, Ui.sans(), W * 0.5, r.position.y + 190, "Noch %d Leben. Du stehst wieder auf, die Gegner um dich weichen." % sim.lives, 19, Ui.TEXT2, 1, 0.6)
	if sim.last_hurt != "":
		Ui.text(self, Ui.sans(), W * 0.5, r.position.y + 220, "Gefallen durch: " + sim.last_hurt, 17, Ui.MUTED, 1, 0.6)
	_button(Rect2(W * 0.5 - 130, r.end.y - 72, 260, 46), "WEITER", "continue")

func _end() -> void:
	var r := Rect2(W * 0.5 - 400, 180, 800, 690)
	Ui.panel(self, r, Ui.CARD, Ui.GOLD if sim.won else Ui.GOLD_LO, 1.0 if sim.won else 0.0)
	Ui.text(self, Ui.serif_b(), W * 0.5, r.position.y + 70, "SIEG" if sim.won else "GEFALLEN", 52, Ui.GOLD_HI if sim.won else Ui.HP, 1, 0.9)
	Ui.piece(self, "divider", W * 0.5, r.position.y + 114)
	Ui.text(self, Ui.sans(), W * 0.5, r.position.y + 146, "Versunkener Tempel - 30 Minuten ueberstanden" if sim.won else "Versunkener Tempel", 20, Ui.MUTED, 1, 0.6)
	var t := int(sim.time)
	@warning_ignore("integer_division")
	var rows: Array = [["Zeit", "%02d:%02d" % [t / 60, t % 60]], ["Stufe", str(sim.progress.level)], ["Aktiv", _build_line(sim.abilities.active)], ["Passiv", _build_line(sim.abilities.passive)],
		["Besiegte Gegner", str(sim.kills)], ["Besiegte Eliten", str(sim.elite_kills)], ["Schaden", str(int(sim.damage_dealt))],
		["Erlittene Treffer", str(sim.hits_taken)], ["Perfekt ausgewichen", str(sim.perfect_dodges)], ["Geschosse zerschnitten", str(sim.shots_cut)]]
	if not sim.won and sim.last_hurt != "":
		rows.append(["Gefallen durch", sim.last_hurt])
	var y := r.position.y + 200.0
	for row in rows:
		Ui.text(self, Ui.sans(), r.position.x + 150, y, row[0], 20, Ui.MUTED, 0, 0.5)
		Ui.text(self, Ui.serif_b(), r.end.x - 150, y, row[1], 20, Ui.TEXT, 2, 0.5)
		draw_line(Vector2(r.position.x + 150, y + 15), Vector2(r.end.x - 150, y + 15), Color(Ui.GOLD_LO, 0.25), 1.0)
		y += 31.0
	_button(Rect2(W * 0.5 - 270, r.end.y - 76, 250, 48), "NEUER LAUF", "restart")
	_button(Rect2(W * 0.5 + 20, r.end.y - 76, 250, 48), "BEENDEN", "leave", false)

## A half of the build in one line: every ability with its rank.
func _build_line(list: Array) -> String:
	var parts: Array = []
	for f in list:
		parts.append("%s %d" % [f.title(), f.rank])
	return "keine" if parts.is_empty() else ", ".join(parts)

func _pause() -> void:
	var r := Rect2(W * 0.5 - 300, 260, 600, 540)
	Ui.panel(self, r, Ui.CARD, Ui.GOLD_LO)
	Ui.text(self, Ui.serif_b(), W * 0.5, r.position.y + 62, "PAUSE", 44, Ui.GOLD_HI, 1, 0.9)
	Ui.piece(self, "divider", W * 0.5, r.position.y + 102)
	var y := r.position.y + 146.0
	for line in ["WASD, Pfeile oder gedrueckte Maustaste: laufen", "Strg: Rolle (schuetzt, Konter nach einem schweren Hieb)", "Leertaste: Sprung, nochmal: Sturzflug und Rutschen",
			"Die Klinge schlaegt von selbst und zerschneidet Geschosse", "Faehigkeiten wirken von selbst: drei aktive, drei passive"]:
		Ui.text(self, Ui.sans(), W * 0.5, y, line, 18, Ui.TEXT2, 1, 0.5)
		y += 28.0
	_button(Rect2(W * 0.5 - 150, r.end.y - 210, 300, 46), "WEITER", "resume")
	_button(Rect2(W * 0.5 - 150, r.end.y - 150, 300, 46), "NEUER LAUF", "restart", false)
	_button(Rect2(W * 0.5 - 150, r.end.y - 90, 300, 46), "BEENDEN", "leave", false)
