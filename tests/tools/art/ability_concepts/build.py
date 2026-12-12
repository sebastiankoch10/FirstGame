"""python tests/tools/art/ability_concepts/build.py [form ...] [--out DIR]  writes the concept boards."""
import sys, importlib
import board
MODS = ['f_geschoss', 'f_faecher', 'f_strahl', 'f_kette', 'f_nova', 'f_regen', 'f_flaeche', 'f_wirbel', 'f_welle', 'f_beschwoerung',
        'f_aura', 'f_schild', 'f_begleiter', 'f_schritt', 'f_wall']
if __name__ == '__main__':
    args = sys.argv[1:]; out = None
    if '--out' in args: i = args.index('--out'); out = args[i + 1]; del args[i:i + 2]
    for m in MODS:
        try: importlib.import_module(m)
        except ModuleNotFoundError as e:
            if e.name != m: raise
    board.main([a for a in args if not a.startswith('-')] or None, out)
