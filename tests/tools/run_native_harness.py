"""Generic isolated native GameMaker harness runner (Windows VM build of a project copy with injected test GML).
Builds and runs outside the project folder in %LOCALAPPDATA%/FirstGame-Tests/<name>/<stamp>; the copy is deleted afterwards.

  python tests/tools/run_native_harness.py feature   -> tests/feature_harness.gml  (prefix ft)
  python tests/tools/run_native_harness.py boss      -> tests/boss_harness.gml     (prefix bh)
  python tests/tools/run_native_harness.py visual    -> tests/visual_harness.gml   (prefix vh): player figures, captures
  python tests/tools/run_native_harness.py world     -> tests/world_harness.gml    (prefix wp): forest world progression

The harness must define <prefix>_menu_tick, <prefix>_controller_tick, <prefix>_gui_capture_begin/_end, <prefix>_world_capture,
<prefix>_show_error and print "<TAG>_RESULT {json}" (TAG = FEATURE / BOSSMECH).
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path.home() / 'AppData/Local/pipx/pipx/venvs/gms-mcp/Lib/site-packages'))
from gms_helpers.gamemaker_machine_lock import gamemaker_machine_operation  # noqa: E402
from gms_helpers.gm_json import dumps, loads  # noqa: E402
from gms_helpers.runner import GameMakerRunner  # noqa: E402
sys.path.insert(0, str(Path(__file__).resolve().parent))
from test_copy import CREATE_PREFIX, copy_tree, exception_handler, exit_verdict, rewrite_inputs  # noqa: E402

SUITES = {
    'feature': ('tests/feature_harness.gml', 'ft', 'FEATURE', 'FirstGameFeatureSmoke', 900),
    'boss': ('tests/boss_harness.gml', 'bh', 'BOSSMECH', 'FirstGameBossMech', 3000),
    'visual': ('tests/visual_harness.gml', 'vh', 'VISUAL', 'FirstGameVisual', 900),
    # load measurement (real frame time; run without parallel load): frame time, fps_real, counters per scenario
    'perf': ('tests/perf_harness.gml', 'pf', 'PERF', 'FirstGamePerf', 900),
    # forest world progression (scripts/world_progression): open phase, closing forest, thorns, temple court, final boss
    'world': ('tests/world_harness.gml', 'wp', 'WORLD', 'FirstGameWorld', 900),
    # capture tool, not a test (03.12.2026): the talent tab of all classes in four states; pictures stay in the work folder
    'uishot': ('tests/ui_shot_harness.gml', 'us', 'UISHOT', 'FirstGameUiShot', 600),
    # capture tool of the new interface (K75, 18.12.2026): every screen in 1920 x 1080
    'uik75': ('tests/ui_k75_harness.gml', 'uq', 'UIK75', 'FirstGameUiK75', 600),
}
CAPTURE_TOOLS = {'uishot', 'uik75'}   # no report file, and the pictures are kept (python tests/tools/clean_test_artifacts.py removes them)
# Code put at the start of the title menu's Draw GUI event (captures of the title screens).
MENU_HOOKS = {'uik75': 'uq_menu_capture();'}
# Extra (regex, replacement) pairs applied to every GML file of the copy; used by record_scene.py for a fixed frame time.
EXTRA_REPLACEMENTS: list[tuple[str, str]] = []
# Files of the copy replaced by another file (relative path -> source): shader variants for concept pictures (record_scene.py --swap).
EXTRA_FILES: dict[str, str] = {}
# Suites whose checks compare boss and hazard timing with a bot that steps 1/60 s run on a fixed 60 Hz frame time, so
# frame-rate jitter of the test machine cannot move the results (twins repositioning metric drifted 10/9/8 of 17).
FIXED_DT_SUITES = {'boss', 'feature', 'world'}   # feature since 26.11.: 16 frame-count checks


# Library of GameMaker's prefabs: the SDF shaders of the interface fonts live there (font_enable_sdf, scripts/ui_kit).
PREFABS_ARG = '/pf=' + str(Path(os.environ.get('PROGRAMDATA', r'C:\ProgramData')) / 'GameMakerStudio2' / 'Prefabs')
# FG_BUILD_CACHE=1 (work on pictures, many builds in a row): one fixed work folder per suite whose build cache stays,
# so unchanged texture pages are not packed again.
KEEP_CACHE = os.environ.get('FG_BUILD_CACHE') == '1'


def write(p, s):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(s, encoding='utf-8')


def prepare_copy(suite, harness, px, tag, name, extra, work=None, menu_draw_suffix=''):
    """Copy the project to work/project with the harness injected; returns (work, project)."""
    work = work or Path(os.environ['LOCALAPPDATA']) / 'FirstGame-Tests' / suite / time.strftime('%Y%m%d-%H%M%S')
    project = work / 'project'
    project.mkdir(parents=True)
    for d in ('objects', 'scripts', 'sprites', 'sounds', 'tilesets', 'rooms', 'options', 'shaders', 'fonts', 'datafiles'):  # datafiles: models of the 3D level; fonts: type of the menus (07.12.2026)
        if (ROOT / d).exists():
            copy_tree(ROOT / d, project / d)
    yyp = loads((ROOT / 'FirstGame.yyp').read_text(encoding='utf-8'))
    yyp['name'] = yyp['%Name'] = name
    write(project / f'{name}.yyp', dumps(yyp))
    p = project / 'options/main/options_main.yy'; d = loads(p.read_text(encoding='utf-8')); d['option_gameguid'] = '7a2d1f63-5b9c-4e1f-8d52-8b2a6c3e0f44'; write(p, dumps(d))
    helper = project / 'scripts/gameplay/gameplay.gml'
    write(helper, helper.read_text(encoding='utf-8-sig') + '\n' + (ROOT / harness).read_text(encoding='utf-8-sig'))
    p = project / 'objects/ObjectMainMenu/Create_0.gml'
    write(p, CREATE_PREFIX + '\n' + p.read_text(encoding='utf-8-sig') + exception_handler(tag))
    for rel, prefix in (('objects/ObjectMainMenu/Step_0.gml', f'{px}_menu_tick();\n'), ('objects/ObjectController/Step_0.gml', f'{px}_controller_tick();\n')):
        p = project / rel; write(p, prefix + p.read_text(encoding='utf-8-sig'))
    p = project / 'objects/ObjectController/Draw_64.gml'
    write(p, f'{px}_world_capture();{px}_gui_capture_begin();\n' + p.read_text(encoding='utf-8-sig') + f'\n{px}_gui_capture_end();\n')
    if menu_draw_suffix:
        p = project / 'objects/ObjectMainMenu/Draw_64.gml'
        # Draw_64 exits early in sub-menus, so the hook goes first and only arms a capture taken in the next frame's end.
        write(p, p.read_text(encoding='utf-8-sig').replace('var gw = display_get_gui_width();', 'var gw = display_get_gui_width();' + menu_draw_suffix, 1))
    for path in project.rglob('*.gml'):
        code = path.read_text(encoding='utf-8-sig')
        code = rewrite_inputs(code, 'gp')
        code = code.replace('show_error(', f'{px}_show_error(')
        for pattern, repl in extra:
            code = re.sub(pattern, repl, code)
        write(path, code)
    for rel, src in EXTRA_FILES.items():
        shutil.copyfile(src, project / rel)
    return work, project


def build_copy(suite, work, project, name):
    """Igor Windows build of the prepared copy; returns the exe path (raises on failure, copy removed)."""
    runner = GameMakerRunner(project, runtime_version='2024.14.4.268')
    igor = runner.find_gamemaker_runtime(); lic = runner.find_license_file()
    for n in ('build', 'cache', 'temp'):
        if n == 'cache' and KEEP_CACHE:   # FG_BUILD_CACHE=1: texture pages of the last build are reused
            (work / n).mkdir(exist_ok=True)
            continue
        shutil.rmtree(work / n, ignore_errors=True)
        (work / n).mkdir()
    cmd = [str(igor), f'/lf={lic}', f'/uf={lic.parent}', f'/rp={runner.runtime_path}', PREFABS_ARG, f'/project={project / (name + ".yyp")}', f'/cache={work / "cache"}',
           f'/temp={work / "temp"}', f'/of={work / "build" / name}', f'--tf={work / "build" / (name + ".zip")}', '--', 'Windows', 'PackageZip']
    print(f'Building isolated {suite} copy...', flush=True)
    with gamemaker_machine_operation(f'{suite}-harness-build', project):
        with (work / 'build.log').open('w', encoding='utf-8') as log:
            # FG_IGOR_TIMEOUT: longer limit while simulations load the machine (texture packing took > 15 min beside 10 bots)
            subprocess.run(cmd, stdout=log, stderr=subprocess.STDOUT, cwd=project, timeout=int(os.environ.get('FG_IGOR_TIMEOUT', '900')))
    exe = work / 'build' / f'{name}.exe'
    blog = (work / 'build.log').read_text(encoding='utf-8', errors='replace')
    if 'Final Compile finished.' not in blog or not exe.is_file():
        errs = [l for l in blog.splitlines() if 'error' in l.lower()][:30]
        print('\n'.join(errs))
        if not KEEP_CACHE:
            cleanup(work)
        raise RuntimeError(f'Build failed: {work / "build.log"}')
    return exe


def run_exe(work, exe, tag, timeout, log_name='runtime'):
    """Run the built game once; returns (exit_code, log_texts, started)."""
    print('Running native harness...', flush=True)
    started = time.time()
    si = subprocess.STARTUPINFO(); si.dwFlags |= subprocess.STARTF_USESHOWWINDOW; si.wShowWindow = 4
    with (work / f'{log_name}.log').open('w', encoding='utf-8') as log:
        proc = subprocess.Popen([str(exe), '-output', str(work / f'{log_name}-runner.log')], cwd=exe.parent, stdout=log, stderr=subprocess.STDOUT, startupinfo=si)
        try:
            code = proc.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            proc.kill(); proc.wait(); code = -1
    texts = [p.read_text(encoding='utf-8', errors='replace') for p in (work / f'{log_name}.log', work / f'{log_name}-runner.log') if p.exists()]
    return code, texts, started


def parse_result(texts, tag):
    result = None
    for text in texts:
        m = re.search(tag + r'_RESULT (\{[^\r\n]+\})', text)
        if m:
            result = json.loads(m.group(1)); break
    exc = [line for text in texts for line in text.splitlines() if f'{tag}_EXCEPTION' in line]
    fails = [line for text in texts for line in text.splitlines() if f'{tag} FAIL' in line]
    return result, exc, fails


# FG_TEST_COPY=2: a second working copy of the project (git worktree) runs its suites beside the first. Its test game
# gets its own name, so its own save folder, and each side collects only its own pictures (13.12.2026).
COPY_SUFFIX = ('_copy' + os.environ['FG_TEST_COPY']) if os.environ.get('FG_TEST_COPY') else ''


def collect_captures(work, px, started):
    for save in Path(os.environ['LOCALAPPDATA']).glob('FirstGame*'):
        if (not save.name.endswith(COPY_SUFFIX)) if COPY_SUFFIX else bool(re.search(r'_copy\w+$', save.name)):
            continue
        if save.name in ('FirstGame-Worktree', 'FirstGame-Tests'):  # Source trees and test builds never hold the runner's save files.
            continue
        if save.is_dir() and save != work:
            for base, _dirs, names in os.walk(save):  # os.walk skips folders another run removes meanwhile
                for n in names:
                    if not (n.startswith(f'{px}capture-') and n.endswith('.png')):
                        continue
                    try:
                        if (Path(base) / n).stat().st_mtime >= started:
                            shutil.move(Path(base) / n, work / n.removeprefix(f'{px}capture-'))  # move: no copies pile up in the save folder
                    except OSError:
                        pass  # gone meanwhile


def cleanup(work):
    for n in ('project', 'build', 'cache', 'temp'):
        shutil.rmtree(work / n, ignore_errors=True)


def main():
    suite = sys.argv[1] if len(sys.argv) > 1 else 'feature'
    harness, px, tag, name, timeout = SUITES[suite]
    name += COPY_SUFFIX
    extra = list(EXTRA_REPLACEMENTS) + ([(r'\bdelta_time\b', '16667')] if suite in FIXED_DT_SUITES else [])
    fixed = None
    if KEEP_CACHE:
        fixed = Path(os.environ['LOCALAPPDATA']) / 'FirstGame-Tests' / suite / 'cached'
        shutil.rmtree(fixed / 'project', ignore_errors=True)
        for old in fixed.glob('*.png'):
            old.unlink()
    work, project = prepare_copy(suite, harness, px, tag, name, extra, work=fixed, menu_draw_suffix=MENU_HOOKS.get(suite, ''))
    exe = build_copy(suite, work, project, name)
    code, texts, started = run_exe(work, exe, tag, timeout)
    result, exc, fails = parse_result(texts, tag)
    collect_captures(work, px, started)
    if result is None:
        result = {'passed': False, 'checks': 0, 'failures': fails, 'error': f'no {tag}_RESULT'}
    result.update(exit_code=code, logs=str(work), exceptions=exc[:5], captures=sorted(p.name for p in work.glob('*.png')),
                  test_type='native Windows VM, injected input; not manual play')
    result['passed'], note = exit_verdict(code, bool(result.get('passed')), exc)
    if note:
        result['exit_note'] = note
    if suite not in CAPTURE_TOOLS:
        write(ROOT / f'tests/reports/{suite}-harness-result.json', json.dumps(result, indent=2) + '\n')
    if KEEP_CACHE:
        shutil.rmtree(work / 'project', ignore_errors=True); shutil.rmtree(work / 'temp', ignore_errors=True)
    else:
        cleanup(work)
    print(json.dumps({k: result.get(k) for k in ('passed', 'checks', 'failures', 'exceptions', 'metrics', 'captures', 'logs')}, indent=2), flush=True)
    if not result['passed']:
        raise SystemExit(1)


if __name__ == '__main__':
    main()
