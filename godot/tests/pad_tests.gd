extends RefCounted
## The gamepad (pad_input.gd): what the pad does arrives as the keys the game reads.

const PAD := preload("res://scripts/ui/pad_input.gd")

var T

func run_all(runner) -> void:
	T = runner
	test_keys()
	test_run()
	test_menus()
	test_map()

func _held(code: Key) -> bool:
	Input.flush_buffered_events()
	return Input.is_physical_key_pressed(code)

func test_keys() -> void:
	var menu := [false]
	var pad := PAD.new()
	pad.in_menu = func() -> bool: return menu[0]
	pad.button(JOY_BUTTON_A, true)
	T.check("pad: A jumps in the run", _held(KEY_SPACE))
	pad.button(JOY_BUTTON_A, false)
	T.check("pad: and lets go", not _held(KEY_SPACE))
	pad.button(JOY_BUTTON_B, true)
	T.check("pad: B rolls", _held(KEY_CTRL))
	pad.button(JOY_BUTTON_B, false)
	menu[0] = true
	pad.button(JOY_BUTTON_A, true)
	T.check("pad: A confirms in a menu", _held(KEY_ENTER))
	pad.button(JOY_BUTTON_A, false)
	pad.button(JOY_BUTTON_B, true)
	T.check("pad: B goes back in a menu", _held(KEY_ESCAPE))
	pad.button(JOY_BUTTON_B, false)
	pad.axis(JOY_AXIS_RIGHT_X, 1.0)
	pad.step(0.1)
	var at: Vector2 = pad.pointer
	pad.step(0.1)
	T.check("pad: the right stick moves its own pointer", pad.pointing and pad.pointer.x > at.x)
	pad.button(JOY_BUTTON_A, true)
	Input.flush_buffered_events()
	T.check("pad: with the pointer in use A clicks there", Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not _held(KEY_ENTER))
	pad.button(JOY_BUTTON_A, false)
	Input.flush_buffered_events()
	menu[0] = false
	pad.step(0.1)
	T.check("pad: back in the run the pointer is gone", not pad.pointing)
	pad.free()

## The run with the pad: the left stick walks through the ui_ actions, the other buttons arrive as their keys.
func test_run() -> void:
	var pad := PAD.new()
	pad.in_menu = func() -> bool: return false
	for a in [[JOY_AXIS_LEFT_X, -1.0, "ui_left"], [JOY_AXIS_LEFT_X, 1.0, "ui_right"], [JOY_AXIS_LEFT_Y, -1.0, "ui_up"],
			[JOY_AXIS_LEFT_Y, 1.0, "ui_down"]]:
		_stick(a[0], a[1])
		T.check("pad: the left stick walks (%s)" % a[2], Input.is_action_pressed(a[2]))
		_stick(a[0], 0.0)
		T.check("pad: and stands again (%s)" % a[2], not Input.is_action_pressed(a[2]))
	for b in [[JOY_BUTTON_RIGHT_SHOULDER, KEY_CTRL, "RB rolls"], [JOY_BUTTON_X, KEY_E, "X takes the element"],
			[JOY_BUTTON_Y, KEY_T, "Y opens the talents"], [JOY_BUTTON_START, KEY_ESCAPE, "Start pauses"],
			[JOY_BUTTON_BACK, KEY_TAB, "View opens the map"]]:
		pad.button(b[0], true)
		T.check("pad: " + b[2], _held(b[1]))
		pad.button(b[0], false)
		T.check("pad: %s, and lets go" % b[2], not _held(b[1]))
	pad.free()

## The windows with the pad: shoulders, triggers, a held direction that repeats.
func test_menus() -> void:
	var pad := Keys.new()
	pad.in_menu = func() -> bool: return true
	pad.button(JOY_BUTTON_LEFT_SHOULDER, true)
	pad.button(JOY_BUTTON_LEFT_SHOULDER, false)
	pad.button(JOY_BUTTON_RIGHT_SHOULDER, true)
	pad.button(JOY_BUTTON_RIGHT_SHOULDER, false)
	pad.button(JOY_BUTTON_Y, true)
	pad.button(JOY_BUTTON_Y, false)
	T.check("pad: LB and RB switch tabs, Y rolls anew", pad.sent == [KEY_Q, KEY_E, KEY_R], str(pad.sent))
	pad.sent.clear()
	pad.axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	pad.axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	pad.axis(JOY_AXIS_TRIGGER_LEFT, 1.0)
	T.check("pad: the triggers zoom, LT holds Shift", pad.sent == [KEY_EQUAL, KEY_SHIFT, KEY_MINUS] and pad.held.get(KEY_SHIFT, false), str(pad.sent))
	pad.axis(JOY_AXIS_TRIGGER_LEFT, 0.0)
	T.check("pad: and lets Shift go", not pad.held.get(KEY_SHIFT, false))
	pad.sent.clear()
	pad.axis(JOY_AXIS_LEFT_Y, 1.0)
	pad.step(0.016)
	T.check("pad: the stick steps down once", pad.sent == [KEY_DOWN], str(pad.sent))
	for i in 40:
		pad.step(0.016)
	T.check("pad: held, it repeats", pad.sent.size() >= 3, str(pad.sent.size()))
	pad.free()

## The map over the running game: the triggers are the wheel, the right stick points, pressed it is the right click.
func test_map() -> void:
	var pad := Keys.new()
	var on := [false]
	pad.in_menu = func() -> bool: return false
	pad.on_map = func() -> bool: return on[0]
	pad.axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	pad.axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	pad.axis(JOY_AXIS_RIGHT_X, 1.0)
	pad.step(0.016)
	T.check("pad: without the map the triggers and the right stick do nothing", pad.clicks.is_empty() and not pad.pointing)
	on[0] = true
	for a in [JOY_AXIS_TRIGGER_RIGHT, JOY_AXIS_TRIGGER_LEFT]:
		pad.axis(a, 1.0)
		pad.axis(a, 0.0)
	T.check("pad: on the map the triggers are its wheel", pad.clicks == [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN], str(pad.clicks))
	pad.clicks.clear()
	pad.step(0.016)
	pad.button(JOY_BUTTON_RIGHT_STICK, true)
	pad.button(JOY_BUTTON_RIGHT_STICK, false)
	T.check("pad: the right stick points and sets a mark", pad.pointing and pad.pointer.x > 960.0 and pad.clicks == [MOUSE_BUTTON_RIGHT], str(pad.clicks))
	pad.button(JOY_BUTTON_A, true)
	T.check("pad: A still jumps there", pad.sent == [KEY_SPACE], str(pad.sent))
	pad.button(JOY_BUTTON_A, false)
	on[0] = false
	pad.step(0.016)
	T.check("pad: with the map the pointer goes", not pad.pointing)
	pad.free()

func _stick(axis: int, value: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = value
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

## The pad with its keys written down.
class Keys:
	extends "res://scripts/ui/pad_input.gd"
	var sent: Array = []
	var held := {}
	var clicks: Array = []
	func _click(index: MouseButton, pressed: bool) -> void:
		if pressed:
			clicks.append(index)
	func _key(code: Key, pressed: bool) -> void:
		held[code] = pressed
		if pressed:
			sent.append(code)
