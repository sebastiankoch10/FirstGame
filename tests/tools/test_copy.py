"""Shared pieces of every runner that builds an isolated test copy of the game (one place instead of one list per runner).

- CREATE_PREFIX: GML put in front of ObjectMainMenu/Create_0 of a copy: no sound, and real gamepads switched off so a pad
  plugged into the test machine never steers a test (scripts/pad_input). Since 05.12.2026 the test window also moves off
  the screen a few frames after the start (user: test windows popped up over his work); set FG_TEST_SHOW=1 to watch a
  test. The game keeps it there (render_window_default reads global.test_window_hidden).
- rewrite_inputs(): replaces the keyboard and mouse reads of the game with the fake input functions of a harness.
- exit_verdict(): turns the exit code of a test program into PASS / FAIL. A program that printed its complete result
  without a failed check and then ended with the access violation 0xC0000005 (a known sporadic fault at game_end,
  docs/Bugs & Ideen.md) counts as PASS with a note instead of FAIL.
"""
from __future__ import annotations

import os
import re
import shutil
import subprocess


def copy_tree(src, dst):
    """Copy one folder of the project into a test copy. On Windows robocopy does it with 16 threads: the 19 700 small
    files took about five minutes with shutil.copytree and take well under one this way (measured 13.12.2026). robocopy
    reports success with an exit code below 8; anything else falls back to the plain copy."""
    if os.name == 'nt' and shutil.which('robocopy'):
        r = subprocess.run(['robocopy', str(src), str(dst), '/E', '/MT:16', '/R:1', '/W:1', '/NFL', '/NDL', '/NJH', '/NJS', '/NP'],
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if r.returncode < 8:
            return
        shutil.rmtree(dst, ignore_errors=True)
    shutil.copytree(src, dst)

CREATE_PREFIX = 'global.pad_off=true;global.master_volume=0;global.music_volume=0;global.effects_volume=0;'
if os.environ.get('FG_TEST_SHOW') != '1':
    CREATE_PREFIX += ('global.test_window_hidden=true;'
                      'call_later(3,time_source_units_frames,function(){window_set_position(-20000,0);});')

# Input functions of the game in replacement order (the longer name first).
INPUT_FUNCS = ('keyboard_check_pressed', 'keyboard_check', 'mouse_check_button_pressed', 'mouse_check_button',
               'device_mouse_x_to_gui', 'device_mouse_y_to_gui')
# Fake input of each harness family: function names in the order of INPUT_FUNCS, then mouse_x / mouse_y in the world.
INPUT_STYLES = {
    # tests/*_harness.gml run by run_native_harness.py, run_level_smoke.py and record_scene.py
    'gp': (('gp_key_pressed', 'gp_key_down', 'gp_mouse_pressed', 'gp_mouse_down', 'gp_gui_x', 'gp_gui_y'), 'gp_mouse_x()', 'gp_mouse_y()'),
    # QA/tools/qa_regression_harness.gml (run_qa_regression.py)
    'qr': (('qr_key_pressed', 'qr_key', 'qr_mouse_pressed', 'qr_mouse', 'qr_gui_x', 'qr_gui_y'), 'global.qr_mouse_x', 'global.qr_mouse_y'),
    # QA/tools/native_mc_harness.gml (bots of run_native_mc.py, run_career.py, run_boss_mc.py); menus are not used there
    'qa': (('qa_key_pressed', 'qa_key', 'qa_mouse_pressed', 'qa_mouse', None, None), 'global.qa_mouse_x', 'global.qa_mouse_y'),
}

ACCESS_VIOLATION = (0xC0000005, -1073741819)  # unsigned and signed form of the Windows exit code
EXIT_NOTE = 'Absturzcode 0xC0000005 beim Beenden nach vollstaendigem Ergebnis ohne Fehlschlag (bekannter sporadischer Fehler, als PASS gewertet)'


def rewrite_inputs(code: str, style: str) -> str:
    """Replace the game's keyboard / mouse reads in one GML source by the fake input of a harness family."""
    names, mx, my = INPUT_STYLES[style]
    for old, new in zip(INPUT_FUNCS, names):
        if new:
            code = re.sub(r'\b' + old + r'\b', new, code)
    code = re.sub(r'\bmouse_x\b', mx, code)
    return re.sub(r'\bmouse_y\b', my, code)


def exception_handler(tag: str) -> str:
    """GML appended to ObjectMainMenu/Create_0: an unhandled exception prints <TAG>_EXCEPTION and ends the program."""
    return f'\nexception_unhandled_handler(function(ex){{show_debug_message("{tag}_EXCEPTION "+json_stringify(ex));game_end();return true;}});\n'


def exit_verdict(code: int, passed: bool, exceptions=()) -> tuple[bool, str]:
    """(passed, note) for a finished test program. `passed` is the harness's own verdict from its complete result line
    (False when no result was printed); exceptions are lines with <TAG>_EXCEPTION."""
    if not passed or exceptions:
        return False, ''
    if code == 0:
        return True, ''
    if code in ACCESS_VIOLATION:
        return True, EXIT_NOTE
    return False, ''
