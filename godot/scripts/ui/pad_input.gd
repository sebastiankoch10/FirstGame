extends CanvasLayer
## Gamepad (GameMaker pad_input, user 30.11. and 02.12.2026): every pad works at the same time as mouse and keyboard,
## without a setting. The node turns what the pad does into the keys and pointer events the game and its windows already
## read, so no window needs a path of its own.
##   Run:   left stick / d-pad move (the ui_ actions of the engine), A jump, B or RB roll, X element, Y talents,
##          Start pause, View map.
##   Menus: d-pad and left stick act as the arrow keys, A confirms, B goes back, LB / RB switch tabs, RT / LT zoom the
##          talent net. The right stick moves the pad's own pointer (the mouse pointer of the system stays where it is);
##          while that pointer is in use A clicks, X is the right click and LT held is Shift (compare equipment).
##   Map:   it lies over the running game, so the run's buttons stay. RT / LT make it larger and smaller, the right stick
##          moves the pointer, pressing that stick sets a mark there or takes it away.

const DEAD := 0.24
const REPEAT_DELAY := 0.38
const REPEAT_RATE := 0.11
const POINTER_SPEED := 1150.0

var in_menu: Callable              # () -> bool: a menu or window is open (the run: screens; the title: always)
var on_map: Callable              # () -> bool: the map lies over the game
var pointing := false              # the pad's pointer is the one in use
var pointer := Vector2.ZERO
var _stick := {}                   # axis -> value
var _nav := -1                     # held direction: 0 right, 1 up, 2 left, 3 down
var _nav_t := 0.0
var _down := {}                    # keys this node holds down: physical keycode -> true
var _mouse_down := {}              # button index -> true
var _arrow := Sprite2D.new()        # the picture of the mouse pointer (Pointer)

func _init() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_arrow.texture = Ui.tex("pointer")
	_arrow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_arrow.centered = false
	_arrow.offset = -Vector2(_arrow.texture.get_size()) * Pointer.TIP
	_arrow.visible = false
	add_child(_arrow)

func menu() -> bool:
	return in_menu.is_valid() and bool(in_menu.call())

func over_map() -> bool:
	return on_map.is_valid() and bool(on_map.call())

func _input(ev: InputEvent) -> void:
	if ev is InputEventJoypadButton:
		button(ev.button_index, ev.pressed)
	elif ev is InputEventJoypadMotion:
		axis(ev.axis, ev.axis_value)
	elif (ev is InputEventMouseMotion or ev is InputEventMouseButton) and ev.device != InputEvent.DEVICE_ID_EMULATION and not ev.has_meta("pad"):
		_leave_pointer()

func button(b: int, pressed: bool) -> void:
	var m := menu()
	match b:
		JOY_BUTTON_A:
			if m and pointing:
				_click(MOUSE_BUTTON_LEFT, pressed)
			else:
				_key(KEY_ENTER if m else KEY_SPACE, pressed)
		JOY_BUTTON_B:
			_key(KEY_ESCAPE if m else KEY_CTRL, pressed)
		JOY_BUTTON_X:
			if m:
				_click(MOUSE_BUTTON_RIGHT, pressed)
			else:
				_key(KEY_E, pressed)
		JOY_BUTTON_Y:
			_key(KEY_R if m else KEY_T, pressed)          # R: "Neu wuerfeln" in the level-up
		JOY_BUTTON_RIGHT_SHOULDER:
			_key(KEY_E if m else KEY_CTRL, pressed)
		JOY_BUTTON_LEFT_SHOULDER:
			if m:
				_key(KEY_Q, pressed)
		JOY_BUTTON_START:
			_key(KEY_ESCAPE, pressed)
		JOY_BUTTON_BACK:
			_key(KEY_TAB, pressed)
		JOY_BUTTON_RIGHT_STICK:
			if not m and pointing:
				_click(MOUSE_BUTTON_RIGHT, pressed)

func axis(a: int, v: float) -> void:
	var before: float = _stick.get(a, 0.0)
	_stick[a] = v
	if not menu():
		if over_map() and a in [JOY_AXIS_TRIGGER_RIGHT, JOY_AXIS_TRIGGER_LEFT] and before < 0.5 and v >= 0.5:
			var wheel := MOUSE_BUTTON_WHEEL_UP if a == JOY_AXIS_TRIGGER_RIGHT else MOUSE_BUTTON_WHEEL_DOWN
			_click(wheel, true)
			_click(wheel, false)
		return
	if a == JOY_AXIS_TRIGGER_RIGHT and before < 0.5 and v >= 0.5:
		_tap(KEY_EQUAL)
	elif a == JOY_AXIS_TRIGGER_LEFT:
		if before < 0.5 and v >= 0.5:
			_key(KEY_SHIFT, true)
			_tap(KEY_MINUS)
		elif before >= 0.5 and v < 0.5:
			_key(KEY_SHIFT, false)

func _process(dt: float) -> void:
	step(dt)

## The repeat of the directions and the pad's pointer.
func step(dt: float) -> void:
	if not menu():
		_nav = -1
		if over_map():
			_point(dt)
		else:
			_leave_pointer()
		return
	var d := -1
	var l := Vector2(_stick.get(JOY_AXIS_LEFT_X, 0.0), _stick.get(JOY_AXIS_LEFT_Y, 0.0))
	if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_RIGHT) or (l.x > 0.6 and absf(l.x) >= absf(l.y)):
		d = 0
	elif Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_UP) or (l.y < -0.6 and absf(l.y) > absf(l.x)):
		d = 1
	elif Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_LEFT) or (l.x < -0.6 and absf(l.x) >= absf(l.y)):
		d = 2
	elif Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_DOWN) or (l.y > 0.6 and absf(l.y) > absf(l.x)):
		d = 3
	var fire := false
	if d != _nav:
		_nav = d
		_nav_t = 0.0
		fire = d >= 0
	elif d >= 0:
		var was := _nav_t
		_nav_t += dt
		fire = _nav_t >= REPEAT_DELAY and floorf((_nav_t - REPEAT_DELAY) / REPEAT_RATE) != floorf((was - REPEAT_DELAY) / REPEAT_RATE)
	if fire:
		_leave_pointer()
		_tap([KEY_RIGHT, KEY_UP, KEY_LEFT, KEY_DOWN][d])
	_point(dt)

## The right stick moves the pad's pointer.
func _point(dt: float) -> void:
	var r := Vector2(_stick.get(JOY_AXIS_RIGHT_X, 0.0), _stick.get(JOY_AXIS_RIGHT_Y, 0.0))
	var n := r.length()
	if n > DEAD:
		var size := _arrow.get_viewport_rect().size if _arrow.is_inside_tree() else Vector2(1920, 1080)
		if not pointing:
			pointing = true
			pointer = size * 0.5
		var k := minf(1.0, (n - DEAD) / (1.0 - DEAD))
		pointer = (pointer + r / n * POINTER_SPEED * (0.25 + 0.75 * k * k) * dt).clamp(Vector2.ZERO, size - Vector2.ONE)
		show_at(pointer)
		var ev := InputEventMouseMotion.new()
		ev.position = pointer
		ev.global_position = pointer
		_send(ev)

## The pad's pointer stands at p (pointer=x,y puts it there in pictures, as if the mouse were there).
func show_at(p: Vector2) -> void:
	pointing = true
	pointer = p
	_arrow.scale = Vector2.ONE * Pointer.height(1080.0) / _arrow.texture.get_height()
	_arrow.position = p
	_arrow.visible = true
	Ui.pad_pointer = p

func _leave_pointer() -> void:
	pointing = false
	Ui.pad_pointer = Vector2.INF
	_arrow.visible = false

func _send(ev: InputEvent) -> void:
	if ev is InputEventMouse:
		ev.set_meta("pad", true)
		if _arrow.is_inside_tree():      # the event goes to the window in its own pixels, stretched like the real one
			var t := get_viewport().get_screen_transform()
			ev.position = t * ev.position
			ev.global_position = ev.position
	Input.parse_input_event(ev)

func _key(code: Key, pressed: bool) -> void:
	if pressed == _down.get(code, false):
		return
	_down[code] = pressed
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = pressed
	_send(ev)

func _tap(code: Key) -> void:
	_key(code, true)
	_key(code, false)

func _click(index: MouseButton, pressed: bool) -> void:
	if pressed == _mouse_down.get(index, false):
		return
	_mouse_down[index] = pressed
	var ev := InputEventMouseButton.new()
	ev.button_index = index
	ev.pressed = pressed
	ev.position = pointer
	ev.global_position = pointer
	_send(ev)
