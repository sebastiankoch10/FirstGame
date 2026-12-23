class_name TaleEnd
extends Control
## The picture of the end of the story (Finale): the edges of the picture sink into the dark, then the question with
## nine empty places above her head. She answers by typing; the arrows, the pad or the mouse bring out a small board of
## letters. Enter answers, an empty answer is silence. No window, no sound of a menu, and nothing says what is right.

const W := 1920.0
const H := 1080.0
const ASK_Y := 196.0
const SLOT_Y := 292.0
const SLOT_W := 62.0
const SLOT_GAP := 20.0
const LINE_Y := 236.0
const LETTERS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
const COLS := 14                  # two rows of 13 letters, each with one more cell: take back, answer
const CELL := 62.0
const BOARD_Y := 832.0
const HINT := "Tippen  -  Eingabetaste: antworten  -  Pfeiltasten oder Maus: Buchstaben"

var sim: Sim
var audio: Sfx
var typed := ""
var answer = null                 # what main hands to the game once
var cell := -1                    # the marked cell of the board, -1 while she types
var board := 0.0                  # how far the board has come out, 0..1
var _time := 0.0
var _given := false
var _fade := 0.0                  # the question fades once it is answered
var _script := ""                 # pictures: the letters to type by themselves (play)
var _script_t := -1.0

func setup(s: Sim, a: Sfx) -> void:
	sim = s
	audio = a
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false

func take_answer():
	var out = answer
	answer = null
	return out

func asking() -> bool:
	return sim.story.finale.phase == "ask" and not _given

## Pictures (story_answer=): the letters come by themselves, then the answer.
func play(text: String) -> void:
	if _script_t < 0.0:
		_script = text
		_script_t = 0.0

func _process(dt: float) -> void:
	visible = sim.story.telling()
	if not visible:
		return
	_time += dt
	_fade = move_toward(_fade, 1.0 if asking() else 0.0, dt / (1.4 if asking() else 1.0))
	board = move_toward(board, 1.0 if cell >= 0 and asking() else 0.0, dt / 0.35)
	if _script_t >= 0.0 and asking():
		_script_t += dt
		if _script_t > 1.6 and typed.length() < _script.length() and _script_t > 1.6 + typed.length() * 0.22:
			_letter(_script[typed.length()])
		elif _script_t > 3.2 + _script.length() * 0.22:
			_answer()
	queue_redraw()

func _letter(c: String) -> void:
	if typed.length() < slots():
		typed += c
		audio.play("ui_hover", 0.5)

func _back() -> void:
	if typed != "":
		typed = typed.left(-1)
		audio.play("ui_hover", 0.3)

func _answer() -> void:
	answer = typed
	_given = true

static func slots() -> int:
	return String(Story.data()["name"]).length()

func _pick(c: int) -> void:
	if c == COLS - 1:
		_back()
	elif c == 2 * COLS - 1:
		_answer()
	else:
		_letter(LETTERS[c if c < COLS else c - 1])

func cell_rect(c: int) -> Rect2:
	@warning_ignore("integer_division")
	return Rect2(W * 0.5 - COLS * CELL * 0.5 + (c % COLS) * CELL, BOARD_Y + (c / COLS) * CELL, CELL, CELL).grow(-3.0)

func _cell_at(p: Vector2) -> int:
	for c in 2 * COLS:
		if cell_rect(c).has_point(p):
			return c
	return -1

func input(ev: InputEvent) -> void:
	if not asking():
		return
	if ev is InputEventKey and ev.pressed:
		var key: int = ev.physical_keycode
		if key in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
			if cell < 0:
				cell = 0
			elif key == KEY_LEFT or key == KEY_RIGHT:
				@warning_ignore("integer_division")
				cell = (cell / COLS) * COLS + posmod(cell % COLS + (1 if key == KEY_RIGHT else -1), COLS)
			else:
				cell = (cell + COLS) % (2 * COLS)
		elif key == KEY_BACKSPACE or key == KEY_ESCAPE:
			_back()
		elif ev.echo:
			pass
		elif key == KEY_ENTER or key == KEY_KP_ENTER:
			if cell >= 0:
				_pick(cell)
			else:
				_answer()
		elif ev.unicode > 0:
			var c := char(ev.unicode).to_upper()
			if LETTERS.contains(c):
				cell = -1
				_letter(c)
	elif ev is InputEventMouseMotion:
		var c := _cell_at(Ui.mouse(self))
		if c >= 0 or ev.relative.length() > 6.0:
			cell = maxi(c, 0) if cell < 0 or c >= 0 else cell
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		var c := _cell_at(Ui.mouse(self))
		if c >= 0 and board > 0.5:
			cell = c
			_pick(c)

func _draw() -> void:
	var F: Finale = sim.story.finale
	var dark := 1.0
	if F.phase == "fog":
		dark = clampf(F.t / Finale.FOG, 0.0, 1.0)
	elif F.phase == "bell":
		dark = 1.0 - 0.55 * clampf((F.t - 1.0) / 5.0, 0.0, 1.0)
	_edges(dark)
	if _fade > 0.0:
		_question(_fade)
	for L in F.lines:
		var a := Finale.line_alpha(L)
		if a <= 0.0:
			continue
		var size := 46
		var w := Ui.text_w(Ui.book(), L["text"], size) + 320.0
		_shade(W * 0.5, LINE_Y, w * 0.55, 38.0, a)
		Ui.text(self, Ui.book(), W * 0.5, LINE_Y, L["text"], size, Color(Chronicle.INK if L["who"] == 1 else Color("F6E6B4"), a), 1, 0.85)

## The dark comes in from above and below, she stands in what is left.
func _edges(k: float) -> void:
	var top := Color(0.008, 0.006, 0.016, 0.86 * k)
	var none := Color(top, 0.0)
	Ui.fade_v(self, Rect2(0, 0, W, 400), top, none)
	Ui.fade_v(self, Rect2(0, H - 330, W, 330), none, top)

## A soft dark place behind writing: bands of growing height, each running out to the sides.
func _shade(cx: float, cy: float, half_w: float, half_h: float, a: float) -> void:
	for k in 9:
		var h := half_h * (0.72 + 0.09 * k)
		var w := half_w * (0.84 + 0.04 * k)
		Ui.fade_h(self, Rect2(cx - w, cy - h, w * 2.0, h * 2.0), Color(0.012, 0.008, 0.02, 0.15 * a), 0.42)

func _question(a: float) -> void:
	_shade(W * 0.5, ASK_Y + 50.0, 640.0, 104.0, a)
	Ui.text(self, Ui.book(), W * 0.5, ASK_Y, Story.data()["ask"], 58, Color(Chronicle.INK, a), 1, 0.85)
	var n := slots()
	var x0 := W * 0.5 - (n * SLOT_W + (n - 1) * SLOT_GAP) * 0.5
	for i in n:
		var x := x0 + i * (SLOT_W + SLOT_GAP)
		var here := i == typed.length() and asking()
		var glow := (0.55 + 0.45 * sin(_time * 3.4)) if here else (0.5 if i < typed.length() else 0.32)
		draw_rect(Rect2(x, SLOT_Y + 36.0, SLOT_W, 2.0), Color(Ui.GOLD_HI if here else Ui.GOLD, a * glow))
		if i < typed.length():
			Ui.text(self, Ui.serif_b(), x + SLOT_W * 0.5, SLOT_Y, typed[i], 50, Color(Ui.GOLD_HI, a), 1, 0.9)
	Ui.text(self, Ui.sans(), W * 0.5, H - 40.0, HINT, 20, Color(Ui.TEXT2, a * 0.9), 1, 0.85)
	if board <= 0.0:
		return
	var b := board * a
	for c in 2 * COLS:
		var r := cell_rect(c)
		var on := c == cell
		draw_rect(r, Color(0.03, 0.025, 0.045, 0.72 * b))
		draw_rect(r, Color(Ui.GOLD_HI if on else Ui.GOLD_LO, (0.95 if on else 0.35) * b), false, 2.0 if on else 1.0)
		var m := r.get_center()
		var col := Color(Ui.GOLD_HI if on else Chronicle.INK, (1.0 if on else 0.75) * b)
		if c == COLS - 1:                                # take the last letter back
			draw_polyline(PackedVector2Array([m + Vector2(4, -9), m + Vector2(-7, 0), m + Vector2(4, 9)]), col, 2.5, true)
		elif c == 2 * COLS - 1:                          # answer
			Ui.diamond(self, m.x, m.y, 9.0, col)
		else:
			Ui.text(self, Ui.serif_b(), m.x, m.y, LETTERS[c if c < COLS else c - 1], 28, col, 1, 0.7)
