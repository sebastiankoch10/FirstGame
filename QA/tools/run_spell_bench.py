"""Spell bench: every active ability alone, measured by the bot in the forest (16.12.2026, user: "Fuer Balancing ausreichend
testen mit Botlaeufen. Alle Zauber messen und gucken, dass alle ungefaehr gleich stark sind").

One job = one ability at one rank with one class: the bot plays level 1 at a fixed minute with the real spawner and its
auto hits, without talents, equipment, rewards, level-ups, bosses and guard places (QA/tools/native_mc_harness.gml,
qa_bench_*). Rank 1 is measured at minute 6 with hero level 15, rank 9 at minute 18 with level 40; sid 0 (no ability) is
the baseline of each scene. Abilities with choice ranks run once with change A and once with change B. All abilities of
a scene share one seed, so they meet the same enemies.

Nothing in the project changes: the build is an isolated copy (run_native_mc.build), rows go to
%LOCALAPPDATA%/FirstGame-Tests/bench/<label>-<time>/rows.jsonl; analyze_spell_bench.py evaluates them.

  python QA/tools/run_spell_bench.py --label r1
  python QA/tools/run_spell_bench.py --label r2 --only 601,602 --ranks 9 --reuse <artifact>
"""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor, as_completed
import argparse, json, os, subprocess, sys, threading, time

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets')); import art_paths as AP  # noqa: E402
sys.path.insert(0, str(Path(__file__).resolve().parent))
import run_native_mc as mc

CLASSES = ['Sword', 'Mage', 'Ranger', 'Samurai']
SCENES = {1: (6, 15), 9: (18, 40)}            # rank -> (minute, hero level)
VARIANTS = {101, 103, 104, 113, 114, 118, 119, 123, 302, 303, 304, 305, 306, 307, 308, 310, 311}   # choice ranks (scripts/spell_variants)
LOCK = threading.Lock()


def abilities(kind):
    """Active (type 1) or passive (type 2) abilities a run can hold: the forms of the pool, their Fassungen and own abilities."""
    data = json.loads(AP.SPELL_CATALOG.read_text(encoding='utf-8'))
    t = 1 if kind == 'active' else 2
    return sorted(d['id'] for d in data if d.get('type') == t and (d.get('pool') or d.get('form') or d.get('own')))


def run_chunk(exe, out_dir, rows_path, n, jobs, args):
    tag = 'p%d' % n
    log_path = out_dir / (tag + '.log')
    spec = ';'.join('%d:%d:%s:%s:%d:%d:%d' % (j['sid'], j['rank'], j['variant'], j['class_name'], j['minute'], j['level'], j['seed']) for j in jobs)
    command = [str(exe), '-output', str(out_dir / (tag + '-runner.log')), '-qa_mode=bench', '-qa_phase=after', '-qa_jobs=' + spec,
               '-qa_path=' + args.path, '-qa_radius=' + str(args.radius), '-qa_roll=' + str(args.roll), '-qa_warm=' + str(args.warm), '-qa_span=' + str(args.span), '-qa_batch=' + str(args.batch)]
    startup = subprocess.STARTUPINFO()
    startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
    startup.wShowWindow = 4
    started, position, pending, rows = time.time(), 0, b'', 0

    def drain(final=False):
        nonlocal position, pending, rows
        with log_path.open('rb') as source:
            source.seek(position); pending += source.read(); position = source.tell()
        lines = pending.split(b'\n')
        pending = b'' if final else lines.pop()
        for raw in lines:
            line = raw.decode('utf-8', errors='replace')
            if 'QA_MC_ROW ' not in line: continue
            try: row = json.loads(line.split('QA_MC_ROW ', 1)[1])
            except json.JSONDecodeError: continue
            row['label'] = args.label
            a, b = row.get('a') or {}, row.get('b') or {}
            sec = max(1e-6, (b.get('seconds', 0) - a.get('seconds', 0)))
            own = 0
            for k, v in (b.get('sources') or {}).items():
                if not k.startswith('weapon_'): own += v.get('damage', 0) - ((a.get('sources') or {}).get(k) or {}).get('damage', 0)
            with LOCK:
                with rows_path.open('a', encoding='utf-8') as output:
                    output.write(json.dumps(row, separators=(',', ':')) + '\n')
                print('  %s %4d r%d%s %-6s %7.1f dmg/s  %5.1f kills/min  in %6.1f/min  %4.0f s' % (
                    tag, row['sid'], row['rank'], row['variant'] if row['variant'] != '-' else ' ', row['class_name'], own / sec,
                    (b.get('kills', 0) - a.get('kills', 0)) * 60 / sec, (b.get('damage_in', 0) - a.get('damage_in', 0)) * 60 / sec,
                    row.get('wall_seconds', 0)), flush=True)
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
    done = any('QA_MC_DONE ' in x for x in content.splitlines())
    return {'chunk': tag, 'jobs': len(jobs), 'rows': rows, 'exit_code': code, 'done': done, 'errors': errors[:3], 'wall_seconds': round(time.time() - started)}


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--label', required=True)
    ap.add_argument('--reuse', type=Path, help='artifact folder of an earlier build (bench/<...>/artifact)')
    ap.add_argument('--only', default='', help='comma list of ability ids (default: all abilities of --kind)')
    ap.add_argument('--kind', choices=['active', 'passive'], default='active')
    ap.add_argument('--ranks', default='1,9')
    ap.add_argument('--classes', default='Sword,Mage')
    ap.add_argument('--seeds', type=int, default=1, help='seeds per scene (each ability meets the same enemies per seed)')
    ap.add_argument('--seedstart', type=int, default=516000)
    ap.add_argument('--no-baseline', action='store_true')
    ap.add_argument('--path', choices=['circle', 'stand'], default='circle', help='the hero walks a fixed circle or stands')
    ap.add_argument('--radius', type=int, default=150)
    ap.add_argument('--roll', type=float, default=0, help='a roll every N seconds (passive abilities of the roll); 0 = none')
    ap.add_argument('--warm', type=int, default=20, help='seconds before the measurement')
    ap.add_argument('--span', type=int, default=100, help='seconds measured')
    ap.add_argument('--workers', type=int, default=3, help='game processes at once (PC restarts under heavy test load, 13.12.2026)')
    ap.add_argument('--batch', type=int, default=600, help='game ticks per drawn frame (speed only)')
    ap.add_argument('--timeout', type=int, default=8 * 3600)
    ap.add_argument('--build-only', action='store_true')
    args = ap.parse_args()
    out_dir = Path(os.environ['LOCALAPPDATA']) / 'FirstGame-Tests' / 'bench' / (args.label + '-' + time.strftime('%Y%m%d-%H%M%S'))
    out_dir.mkdir(parents=True)
    work = args.reuse.resolve() if args.reuse else out_dir / 'artifact'
    exe = work / 'build/FirstGameNativeMC.exe' if args.reuse else mc.build(work, 'after')
    if not exe.is_file(): raise RuntimeError('Missing executable: ' + str(exe))
    print('ARTIFACT ' + str(work), flush=True)
    if args.build_only: return
    sids = [int(x) for x in args.only.split(',') if x] or abilities(args.kind)
    jobs = []
    for cls in args.classes.split(','):
        if cls not in CLASSES: ap.error('class ' + cls)
        for rank in [int(r) for r in args.ranks.split(',')]:
            minute, level = SCENES[rank]
            for n in range(args.seeds):
                seed = args.seedstart + 100000 * n + 1000 * CLASSES.index(cls) + minute
                base = dict(rank=rank, class_name=cls, minute=minute, level=level, seed=seed)
                if not args.no_baseline: jobs.append(dict(base, sid=0, variant='-'))
                for sid in sids:
                    for v in (('a', 'b') if sid in VARIANTS and rank >= 3 else ('-',)):
                        jobs.append(dict(base, sid=sid, variant=v))
    chunks = [jobs[i::args.workers] for i in range(args.workers)]
    rows_path = out_dir / 'rows.jsonl'
    print('Jobs: %d, processes: %d, %d s each, output: %s' % (len(jobs), args.workers, args.warm + args.span, out_dir), flush=True)
    started, results = time.time(), []
    with ThreadPoolExecutor(max_workers=args.workers) as pool:
        futures = [pool.submit(run_chunk, exe, out_dir, rows_path, n, c, args) for n, c in enumerate(chunks) if c]
        for f in as_completed(futures):
            r = f.result(); results.append(r)
            print('DONE %s %d/%d rows, exit %s, %d s%s' % (r['chunk'], r['rows'], r['jobs'], r['exit_code'], r['wall_seconds'],
                                                     ' ERRORS ' + ' | '.join(r['errors']) if r['errors'] else ''), flush=True)
    summary = {'label': args.label, 'artifact': str(work), 'arguments': vars(args) | {'reuse': str(args.reuse) if args.reuse else None},
               'chunks': results, 'jobs': len(jobs), 'wall_seconds': round(time.time() - started),
               'incomplete': [r['chunk'] for r in results if r['rows'] < r['jobs'] or r['errors']]}
    (out_dir / 'summary.json').write_text(json.dumps(summary, indent=2), encoding='utf-8')
    print('Finished in %d s. Rows: %s' % (summary['wall_seconds'], rows_path), flush=True)
    if summary['incomplete']:
        print('INCOMPLETE: ' + ', '.join(summary['incomplete']), file=sys.stderr, flush=True)
        raise SystemExit(1)


if __name__ == '__main__':
    main()
