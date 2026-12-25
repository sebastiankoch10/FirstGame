"""The screens of this PC: where the game window of a picture run opens (user 25.12.2026: on the laptop, never on the
external monitor).

    python tests/tools/godot/screens.py      lists the screens and names the built-in one

The built-in screen is found by its connection (embedded panel), not by its number or place: both change when a
cable is moved. Coordinates are real pixels, counted as Godot does from the upper left corner of all screens.
"""
import ctypes
import sys
from ctypes import wintypes

QDC_ONLY_ACTIVE_PATHS = 2
MODE_INFO_SOURCE = 1
# DISPLAYCONFIG_VIDEO_OUTPUT_TECHNOLOGY: LVDS, DisplayPort embedded, UDI embedded, INTERNAL
BUILT_IN = {6, 11, 13, 0x80000000}


class _Path(ctypes.Structure):
    """DISPLAYCONFIG_PATH_INFO, only the fields read here by name."""
    _fields_ = [("s_adapter", ctypes.c_uint32 * 2), ("s_id", ctypes.c_uint32), ("s_mode", ctypes.c_uint32), ("s_flags", ctypes.c_uint32),
                ("t_adapter", ctypes.c_uint32 * 2), ("t_id", ctypes.c_uint32), ("t_mode", ctypes.c_uint32), ("technology", ctypes.c_uint32),
                ("t_rest", ctypes.c_uint32 * 7), ("flags", ctypes.c_uint32)]


class _Mode(ctypes.Structure):
    """DISPLAYCONFIG_MODE_INFO, read as a source mode (size and place of the screen on the desktop)."""
    _fields_ = [("kind", ctypes.c_uint32), ("id", ctypes.c_uint32), ("adapter", ctypes.c_uint32 * 2),
                ("w", ctypes.c_uint32), ("h", ctypes.c_uint32), ("pixel", ctypes.c_uint32), ("x", ctypes.c_int32), ("y", ctypes.c_int32),
                ("rest", ctypes.c_uint32 * 7)]


def screens():
    """All active screens as (x, y, width, height, built_in); empty when Windows does not tell."""
    if sys.platform != "win32":
        return []
    assert ctypes.sizeof(_Path) == 72 and ctypes.sizeof(_Mode) == 64
    user32 = ctypes.windll.user32
    n_path, n_mode = wintypes.UINT(), wintypes.UINT()
    if user32.GetDisplayConfigBufferSizes(QDC_ONLY_ACTIVE_PATHS, ctypes.byref(n_path), ctypes.byref(n_mode)):
        return []
    paths, modes = (_Path * n_path.value)(), (_Mode * n_mode.value)()
    if user32.QueryDisplayConfig(QDC_ONLY_ACTIVE_PATHS, ctypes.byref(n_path), paths, ctypes.byref(n_mode), modes, None):
        return []
    found = []
    for p in paths[:n_path.value]:
        if p.s_mode < n_mode.value and modes[p.s_mode].kind == MODE_INFO_SOURCE:
            m = modes[p.s_mode]
            found.append((m.x, m.y, m.w, m.h, p.technology in BUILT_IN))
    left, top = min((s[0] for s in found), default=0), min((s[1] for s in found), default=0)
    return [(x - left, y - top, w, h, b) for x, y, w, h, b in found]


def laptop():
    """The built-in screen as (x, y, width, height), or None (lid closed, or a PC without one)."""
    return next((s[:4] for s in screens() if s[4]), None)


if __name__ == "__main__":
    for s in screens():
        print(f"{s[2]} x {s[3]} at {s[0]},{s[1]}", "built-in" if s[4] else "external")
    print("laptop:", laptop())
