"""Lays the concept scenes out as one board per form and writes the choice page (user order 12.12.2026)."""
import sys, zlib
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from kit import Scene, RAMP, W, H

ROOT = Path(__file__).resolve().parents[4]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
import art_paths as AP

ELS = [('steel', 'Ohne Element', 'schlicht und zuverlässig, blanker Stahl'),
       ('fire', 'Feuer', 'zündet, breitet sich aus, sprengt'),
       ('ice', 'Eis', 'bremst, friert ein, bleibt stehen, zerspringt'),
       ('bolt', 'Blitz', 'sofort da, springt, betäubt'),
       ('wind', 'Wind', 'schiebt, zieht, trägt, viele schnelle Treffer'),
       ('earth', 'Erde', 'schwer, mit Vorwarnung, bleibt als Hindernis, lässt taumeln'),
       ('light', 'Licht', 'markiert, richtet von oben, heilt'),
       ('dark', 'Dunkelheit', 'verflucht, nimmt Leben, Seelen, Sog')]
EL_NAME = {k: n for k, n, _ in ELS}
LAYOUT = {}  # key -> [(el, y, height)] of the rows in the written board, for page.py
FORMS = {}   # key -> {n, title, idea, rows: {el: {built: (name, text, fn, note), opts: [(letter, name, text, fn)]}}}


def form(key, n, title, idea): FORMS[key] = dict(n=n, title=title, idea=idea, rows={})
def _row(f, el): return FORMS[f]['rows'].setdefault(el, dict(built=None, opts=[]))
def opt(f, el, letter, name, text):
    def deco(fn): _row(f, el)['opts'].append((letter, name, text, fn)); return fn
    return deco
def built(f, el, name, text, note='Gibt es schon. Bleibt, wie sie ist; keine Auswahl nötig.'):
    def deco(fn): _row(f, el)['built'] = (name, text, fn, note); return fn
    return deco


def font(size, bold=False):
    return ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf' if bold else 'C:/Windows/Fonts/segoeui.ttf', size)
F_H1, F_H2, F_ROW, F_NAME, F_TXT, F_NUM, F_LET = font(34, True), font(17), font(18, True), font(20, True), font(15), font(13, True), font(22, True)
BG, CARD, TXT, DIM = (16, 18, 24), (26, 29, 38), (232, 234, 240), (150, 156, 170)
PW, PH, GAP, BW = W * 3, H * 3, 15, 1500


def rgb(c): return tuple(int(v * 255) for v in c)


def wrap(d, text, fnt, width):
    out, line = [], ''
    for word in text.split():
        t = (line + ' ' + word).strip()
        if d.textlength(t, font=fnt) <= width: line = t
        else: out.append(line); line = word
    if line: out.append(line)
    return out


def panel(fn, seed, scale=3):
    s = Scene(seed); fn(s); im = s.image(scale); d = ImageDraw.Draw(im)
    for x, y, t in s.notes:
        X, Y = x * scale * W / 240, y * scale * W / 240
        d.ellipse([X - 10, Y - 10, X + 10, Y + 10], fill=(14, 16, 22), outline=(240, 240, 240), width=2)
        d.text((X, Y - 1), t, font=F_NUM, fill=(255, 255, 255), anchor='mm')
    return im


def row_image(fkey, el):
    F = FORMS[fkey]; R = F['rows'][el]; ramp = RAMP[el]
    probe = ImageDraw.Draw(Image.new('RGB', (10, 10)))
    def head(im, d):
        d.rectangle([GAP, 4, BW - GAP, 36], fill=CARD); d.rectangle([GAP, 4, GAP + 8, 36], fill=rgb(ramp[2]))
        title = F['title'].upper() + (' (ohne Element)' if el == 'steel' else ' + ' + EL_NAME[el].upper())
        d.text((GAP + 20, 20), title, font=F_ROW, fill=rgb(ramp[1]), anchor='lm')
        tw = d.textlength(title, font=F_ROW)
        theme = next(t for k, _, t in ELS if k == el)
        d.text((GAP + 34 + tw, 20), (EL_NAME[el] if el != 'steel' else 'Stahl') + ': ' + theme, font=F_TXT, fill=DIM, anchor='lm')
        if R['built'] and R['opts']: d.text((GAP + 2, 52), 'Heute: ' + R['built'][0] + '. ' + R['built'][3], font=F_TXT, fill=(214, 200, 150), anchor='lm')
    cols = []
    if R['opts']:
        for letter, name, text, fn in R['opts']:
            cols.append((letter, name, wrap(probe, text, F_TXT, PW - 8), fn))
    else:
        name, text, fn, note = R['built']
        cols.append(('', name, wrap(probe, text, F_TXT, PW - 8), fn))
    if not R['opts']:   # built: a small picture beside its text
        name, text, fn, note = R['built']; im = Image.new('RGB', (BW, 40 + 200 + 14), BG); d = ImageDraw.Draw(im); head(im, d)
        im.paste(panel(fn, zlib.crc32(f'{fkey}{el}'.encode()) % 9973 + 1, 2), (GAP, 40)); d.rectangle([GAP, 40, GAP + 319, 239], outline=(52, 56, 70))
        x = GAP + 320 + 24
        d.text((x, 52), name, font=F_NAME, fill=TXT); d.text((x + d.textlength(name, font=F_NAME) + 14, 56), 'gebaut', font=F_TXT, fill=rgb(ramp[1]))
        y = 86
        for t in wrap(d, text, F_TXT, 900): d.text((x, y), t, font=F_TXT, fill=(200, 204, 214)); y += 20
        for t in wrap(d, note, F_TXT, 900): d.text((x, y + 8), t, font=F_TXT, fill=DIM); y += 20
        return im
    lines = max(len(c[2]) for c in cols)
    cap = 34 + lines * 20 + 6
    ex = 26 if R['built'] else 0
    h = 40 + ex + PH + cap + 16
    im = Image.new('RGB', (BW, h), BG); d = ImageDraw.Draw(im); head(im, d)
    for i, (letter, name, tl, fn) in enumerate(cols):
        x = GAP + i * (PW + GAP); y = 40 + ex
        im.paste(panel(fn, zlib.crc32(f'{fkey}{el}{letter}'.encode()) % 9973 + 1), (x, y))
        d.rectangle([x, y, x + PW - 1, y + PH - 1], outline=(52, 56, 70))
        if letter:
            d.rectangle([x, y, x + 34, y + 34], fill=rgb(ramp[1])); d.text((x + 17, y + 16), letter, font=F_LET, fill=(14, 16, 22), anchor='mm')
        d.text((x + 2, y + PH + 6), name, font=F_NAME, fill=TXT)
        for k, t in enumerate(tl): d.text((x + 2, y + PH + 34 + k * 20), t, font=F_TXT, fill=(200, 204, 214))
    return im


def board(fkey):
    F = FORMS[fkey]
    els = [el for el, _, _ in ELS if el in F['rows']]; rows = [row_image(fkey, el) for el in els]
    head = Image.new('RGB', (BW, 104), BG); d = ImageDraw.Draw(head)
    d.text((GAP, 10), f"{F['n']}  {F['title']}", font=F_H1, fill=TXT)
    d.text((GAP, 58), 'Idee der Form: ' + F['idea'], font=F_H2, fill=(200, 204, 214))
    d.text((GAP, 80), 'Je Zeile drei Vorschläge A, B, C: Jedes Element behält sein Thema, macht aus der Idee aber eine ganz andere Fähigkeit.', font=F_TXT, fill=DIM)
    out = Image.new('RGB', (BW, head.height + sum(r.height for r in rows)), BG); out.paste(head, (0, 0)); y = head.height
    LAYOUT[fkey] = []
    for el, r in zip(els, rows): out.paste(r, (0, y)); LAYOUT[fkey].append((el, y, r.height)); y += r.height
    return out


def main(keys=None, out=None):
    out = Path(out) if out else AP.ABILITY_CONCEPTS_2026_12; out.mkdir(parents=True, exist_ok=True)
    for key in keys or list(FORMS):
        F = FORMS[key]; p = out / f"{F['n']:02d}_{key}.png"; board(key).save(p, optimize=True); print('wrote', p.name)
    if len(LAYOUT) == len(FORMS):   # the choice page needs the row positions of every board: full builds only
        import page; print('wrote', page.write(out).name)
