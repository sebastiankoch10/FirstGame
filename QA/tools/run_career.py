"""Career simulation: bots play a save game, run after run, with what the earlier runs left behind.

One career = one class, one bot persona, one seed. The bot starts a new game, plays the level until it dies or
the final boss falls, keeps talents and equipment by the chosen rule, and tries again. After the final boss it
moves on to the next level (the same forest with the enemy factors of that level), until the last level is
cleared or one level costs more attempts than allowed.

Nothing in the project changes: the build is an isolated copy (see run_native_mc.build), every factor is a
command-line argument of the test executable. Results: one JSON line per run under
%LOCALAPPDATA%/FirstGame-Tests/career/<label>-<time>/rows.jsonl; summarise them with analyze_career.py.

Examples:
  python QA/tools/run_career.py --label asis --careers 3
  python QA/tools/run_career.py --label asis --reuse <artifact> --classes Sword --personas experienced --keep meta
  python QA/tools/run_career.py --label scale --levels 3 --hpmult 1,1.6,2.4 --dmgmult 1,1.3,1.6 --reuse <artifact>
"""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor, as_completed
import argparse, json, os, subprocess, sys, threading, time

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import run_native_mc as mc

CLASSES = ['Sword', 'Mage', 'Ranger', 'Samurai']
PERSONAS = ['beginner', 'average', 'experienced']
LOCK = threading.Lock()


def run_one(exe, out_dir, rows_path, job, args):
    tag = '{class_name}-{persona}-{keep}-g{gear}-s{seed}'.format(**job)
    log_path = out_dir / (tag + '.log')
    command = [str(exe), '-output', str(out_dir / (tag + '-runner.log')), '-qa_mode=career', '-qa_phase=after',
               '-qa_class=' + job['class_name'], '-qa_persona=' + job['persona'], '-qa_keep=' + job['keep'],
               '-qa_gear=' + str(job['gear']), '-qa_levels=' + str(args.levels), '-qa_attempts=' + str(args.attempts),
               '-qa_hpmult=' + args.hpmult, '-qa_dmgmult=' + args.dmgmult, '-qa_seed=' + str(job['seed']),
               '-qa_batch=' + str(args.batch), '-qa_label=' + args.label, '-qa_god=' + ('1' if args.god else '0'), '-qa_xp=' + str(args.xp),
               '-qa_checkpoint=qa-career-' + tag + '-' + str(os.getpid()) + '.jsonl']
    startup = subprocess.STARTUPINFO()
    startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
    startup.wShowWindow = 4
    started, position, pending, rows = time.time(), 0, b'', 0

    def drain(final=False):
        nonlocal position, pending, rows
        with log_path.open('rb') as source:
            source.seek(position)
            pending += source.read()
            position = source.tell()
        lines = pending.split(b'\n')
        pending = b'' if final else lines.pop()
        for raw in lines:
            line = raw.decode('utf-8', errors='replace')
            if 'QA_MC_ROW ' not in line: continue
            try: row = json.loads(line.split('QA_MC_ROW ', 1)[1])
            except json.JSONDecodeError: continue
            row['career_id'] = tag
            c = row.get('career') or {}
            with LOCK:
                with rows_path.open('a', encoding='utf-8') as output:
                    output.write(json.dumps(row, separators=(',', ':')) + '\n')
                print('  %-34s level %d attempt %2d: %-14s %5.1f min, stufe %2d, bosse %d, talente %2d, %4.0f s' % (
                    tag, c.get('level', 0) + 1, c.get('attempt', 0) + 1, row.get('end_reason'), row.get('seconds', 0) / 60,
                    row.get('level', 0), row.get('bosses_defeated', 0), row.get('talent_spent', 0), row.get('wall_seconds', 0)), flush=True)
            rows += 1

    with log_path.open('w', encoding='utf-8') as log:
        process = subprocess.Popen(command, cwd=exe.parent, stdout=log, stderr=subprocess.STDOUT, startupinfo=startup)
        deadline = time.monotonic() + args.timeout
        while process.poll() is None:
            drain()
            if time.monotonic() >= deadline:
                process.kill(); process.wait(); break
            time.sleep(2)
        code = process.returncode
        if time.monotonic() >= deadline: code = -99
    drain(final=True)
    content = log_path.read_text(encoding='utf-8', errors='replace')
    errors = [x for x in content.splitlines() if 'QA_MC_EXCEPTION' in x]
    done = [x for x in content.splitlines() if 'QA_MC_DONE ' in x]
    outcome = json.loads(done[-1].split('QA_MC_DONE ', 1)[1]).get('outcome', '') if done else ''
    return {'career': tag, 'rows': rows, 'exit_code': code, 'outcome': outcome, 'errors': errors[:3], 'wall_seconds': round(time.time() - started)}


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--label', required=True)
    ap.add_argument('--reuse', type=Path, help='artifact folder of an earlier build (native-mc-after/<time> or career/<...>/artifact)')
    ap.add_argument('--classes', default=','.join(CLASSES))
    ap.add_argument('--personas', default='average,experienced')
    ap.add_argument('--keep', default='all', help='comma list of all|meta|none: talent points that survive a run')
    ap.add_argument('--gear', default='1', help='comma list of 1|0: equipment survives a run')
    ap.add_argument('--careers', type=int, default=1, help='careers per class, persona and rule (different seeds)')
    ap.add_argument('--levels', type=int, default=1)
    ap.add_argument('--attempts', type=int, default=12, help='most attempts per level before the career counts as stuck')
    ap.add_argument('--hpmult', default='1', help='enemy and boss life factor per level, comma list')
    ap.add_argument('--dmgmult', default='1', help='enemy and boss damage factor per level, comma list')
    ap.add_argument('--seedstart', type=int, default=910000)
    ap.add_argument('--workers', type=int, default=8)
    ap.add_argument('--batch', type=int, default=600, help='game ticks per drawn frame (speed only)')
    ap.add_argument('--timeout', type=int, default=6 * 3600, help='seconds per career')
    ap.add_argument('--god', action='store_true', help='bot takes no damage (pace measurements; a long boss fight does not stall it)')
    ap.add_argument('--xp', type=int, default=0, help='account experience at the start of every career (advanced save game; 0 = new)')
    args = ap.parse_args()
    for name, allowed in (('classes', CLASSES), ('personas', PERSONAS), ('keep', ['all', 'meta', 'none']), ('gear', ['0', '1'])):
        for v in getattr(args, name).split(','):
            if v not in allowed: ap.error('%s: %s is not one of %s' % (name, v, allowed))
    out_dir = Path(os.environ['LOCALAPPDATA']) / 'FirstGame-Tests' / 'career' / (args.label + '-' + time.strftime('%Y%m%d-%H%M%S'))
    out_dir.mkdir(parents=True)
    work = args.reuse.resolve() if args.reuse else out_dir / 'artifact'
    exe = work / 'build/FirstGameNativeMC.exe' if args.reuse else mc.build(work, 'after')
    if not exe.is_file(): raise RuntimeError('Missing executable: ' + str(exe))
    jobs, seed = [], args.seedstart
    for cls in args.classes.split(','):
        for persona in args.personas.split(','):
            for keep in args.keep.split(','):
                for gear in args.gear.split(','):
                    for n in range(args.careers):
                        # the same seeds for every rule, so rules are compared on the same luck
                        jobs.append({'class_name': cls, 'persona': persona, 'keep': keep, 'gear': int(gear),
                                     'seed': args.seedstart + 1000 * n + 100000 * CLASSES.index(cls) + 10000 * PERSONAS.index(persona)})
    rows_path = out_dir / 'rows.jsonl'
    print('Careers: %d, workers: %d, output: %s' % (len(jobs), args.workers, out_dir), flush=True)
    started, results = time.time(), []
    with ThreadPoolExecutor(max_workers=args.workers) as pool:
        futures = [pool.submit(run_one, exe, out_dir, rows_path, job, args) for job in jobs]
        for f in as_completed(futures):
            r = f.result(); results.append(r)
            print('DONE %-34s %s, %d runs, exit %s, %d s%s' % (r['career'], r['outcome'] or 'NO RESULT', r['rows'], r['exit_code'], r['wall_seconds'],
                                                          ' ERRORS ' + ' | '.join(r['errors']) if r['errors'] else ''), flush=True)
    summary = {'label': args.label, 'artifact': str(work), 'arguments': vars(args) | {'reuse': str(args.reuse) if args.reuse else None},
               'careers': results, 'wall_seconds': round(time.time() - started),
               'incomplete': [r['career'] for r in results if not r['outcome'] or r['errors']]}
    (out_dir / 'summary.json').write_text(json.dumps(summary, indent=2), encoding='utf-8')
    print('Finished in %d s. Rows: %s' % (summary['wall_seconds'], rows_path), flush=True)
    print('ARTIFACT ' + str(work), flush=True)
    if summary['incomplete']:
        print('INCOMPLETE: ' + ', '.join(summary['incomplete']), file=sys.stderr, flush=True)
        raise SystemExit(1)


if __name__ == '__main__':
    main()
