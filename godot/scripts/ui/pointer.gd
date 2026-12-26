class_name Pointer
extends RefCounted
## The mouse pointer of the game (user 26.12.2026: the one of the computer is too small): the piece "pointer" of
## tests/tools/ui/ui_kit.py as the pointer of the system, so it never lags behind the hand. Its size is a setting
## (Settings "pointer") and grows with the window, so it looks alike on every screen. The pad's pointer has the same picture.

const SIZES := [38.0, 54.0, 74.0]   # its height on a 1080p screen: Klein, Gross, Sehr gross
const TIP := Vector2(0.06, 0.05)    # where it points, as a share of the picture

static var _made := Vector3.ZERO    # width and height of the picture the system has, and the setting

static func height(window_h: float) -> int:
	return clampi(roundi(SIZES[int(Settings.v["pointer"])] * window_h / 1080.0), 16, 250)

## Gives the system the picture in the size for this window.
static func apply(win: Window) -> void:
	if win == null or Settings.pictures or DisplayServer.get_name() == "headless":
		return
	var h := height(float(win.size.y))
	var pic := Ui.tex("pointer")
	var w := roundi(h * float(pic.get_width()) / pic.get_height())
	var now := Vector3(w, h, float(Settings.v["pointer"]))
	if now == _made:
		return
	_made = now
	var im := pic.get_image()
	if im.is_compressed():
		im.decompress()
	im.clear_mipmaps()
	im.resize(w, h, Image.INTERPOLATE_LANCZOS)
	Input.set_custom_mouse_cursor(ImageTexture.create_from_image(im), Input.CURSOR_ARROW, Vector2(w, h) * TIP)

## Keeps it in size when the window changes.
static func follow(win: Window) -> void:
	if win == null or win.has_meta("pointer"):
		return
	win.set_meta("pointer", true)
	win.size_changed.connect(func() -> void: Pointer.apply(win))
