extends RefCounted
## The gamepad (pad_input.gd): what the pad does arrives as the keys the game reads.

const PAD := preload("res://scripts/ui/pad_input.gd")

var T

func run_all(runner) -> void:
	T = runner
	test_keys()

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
