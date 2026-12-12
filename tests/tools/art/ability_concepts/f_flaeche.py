"""Flaeche: a piece of ground becomes the weapon."""
import math
from kit import RAMP, C, WHITE, INK, SQ, seg, mid, up, wavy, fan, radial, Scene
from board import form, opt, built

form('flaeche', 7, 'Fläche', 'Ein Stück Boden wird zur Waffe und trifft alles, was darauf steht.')
HERO = (30, 118); c = (150, 90); R = 52; Q = .62
IN = [(126, 80), (152, 100), (176, 82), (148, 68), (170, 106), (128, 102)]
def cp(r, ang): return (c[0] + math.cos(math.radians(ang)) * r, c[1] + math.sin(math.radians(ang)) * r * Q)


# ---------------- ohne Element ----------------
@opt('flaeche', 'steel', 'A', 'Dornenfeld', 'Stahlspitzen stoßen in einem Kreis immer wieder aus dem Boden. Wer darin steht, wird jede halbe Sekunde getroffen.')
def _(s):
    s.hero(*HERO); s.disc(c[0], c[1], R, INK, .35, Q); s.ring(c[0], c[1], R, RAMP['steel'][2], .8, 1, Q)
    for k, p in enumerate(radial(c, 38, 9, 10, Q) + radial(c, 20, 5, 40, Q) + [c]): s.spike(p[0], p[1] + 2, 9 + (k % 3) * 2, 2.5, 'steel')
    s.foes(IN[:4]); s.foes([(216, 60), (220, 120)])
    for f in IN[:4]: s.spark(f[0] + 3, f[1] - 3, 'steel', 3)


@opt('flaeche', 'steel', 'B', 'Schlagfallen', 'Du legst sechs Fallen aus Stahl aus. Tritt ein Gegner hinein, schnappt sie zu: harter Treffer, und er hängt einen Moment fest.')
def _(s):
    s.hero(*HERO); P = radial(c, 40, 6, 30, Q)
    for k, p in enumerate(P):
        shut = k in (0, 3)
        s.ring(p[0], p[1], 9, RAMP['steel'][3], 1, 2, .6); s.ring(p[0], p[1], 9, RAMP['steel'][1], 1, 1, .6)
        for ang in range(0, 360, 60): q = (p[0] + math.cos(math.radians(ang)) * 9, p[1] + math.sin(math.radians(ang)) * 5.4); s.line([q, (q[0] * .6 + p[0] * .4, q[1] - (5 if shut else 2))], RAMP['steel'][0])
        if shut: s.foe(p[0] + 1, p[1], 'h'); s.spark(p[0], p[1] - 6, 'steel', 5)
    s.foe(214, 70); s.arrow([(206, 68), (198, 70), (190, 74)], WHITE, .6, 3); s.foe(110, 44); s.arrow([(112, 50), (116, 56), (120, 62)], WHITE, .6, 3)


@opt('flaeche', 'steel', 'C', 'Wanderfeld', 'Das Dornenfeld bleibt nicht liegen: Es kriecht langsam hinter dem nächsten Gegner her und nimmt alle mit, die es dabei überfährt.')
def _(s):
    s.hero(*HERO); a = (108, 96); b = (166, 84)
    s.ring(a[0], a[1], 34, WHITE, .3, 1, Q); s.disc(b[0], b[1], 36, INK, .35, Q); s.ring(b[0], b[1], 36, RAMP['steel'][2], .8, 1, Q)
    for k, p in enumerate(radial(b, 24, 7, 10, Q) + [b]): s.spike(p[0], p[1] + 2, 9 + (k % 3) * 2, 2.5, 'steel')
    s.foes([(158, 80), (180, 92)]); s.foe(216, 70); s.arrow([(196, 78), (206, 74), (214, 72)], WHITE, .8); s.arrow([(112, 70), (128, 64), (144, 62)], WHITE, .6)


# ---------------- Feuer (gebaut) ----------------
@built('flaeche', 'fire', 'Glutspur', 'Die Fläche folgt dir: Wo du gehst, brennt der Boden hinter dir.', 'Wird ersetzt (Wunsch vom 12.12.: etwas anderes als die Glutspur). Darunter der Entwurf dafür.')
def _(s):
    path = Scene.bez((50, 120), (120, 40), (196, 96), 12)
    for p in path[:-1]: s.fire_ground(p[0], p[1], 9, n=2)
    s.hero(path[-1][0] + 8, path[-1][1]); s.foes([(110, 80), (150, 70)], 'b')


@opt('flaeche', 'fire', 'A', 'Flächenbrand', 'Ein Feuer brennt am Ziel. Jeder Gegner, der darin stirbt, lässt ein neues, kleineres Feuer zurück: In einer dichten Horde frisst sich der Brand von selbst immer weiter.')
def _(s):
    s.hero(*HERO); a = (106, 94); kids = [((154, 72), 17), ((152, 118), 15)]; far = [((198, 60), 11), ((196, 112), 11)]
    s.fire_ground(a[0], a[1], 28, n=18)
    for p, r in kids + far: s.fire_ground(p[0], p[1], r)
    for (p, _), (q, _) in zip(kids, far):
        s.arrow(seg(mid(a, p, .52), mid(a, p, .74), 6), RAMP['fire'][0], .9, 3); s.arrow(seg(mid(p, q, .4), mid(p, q, .72), 6), RAMP['fire'][0], .9, 3)
    for p, _ in kids + far: s.foe(p[0], p[1] + 2, 'd')
    s.foes([(96, 88), (118, 102), (110, 80), (166, 80), (164, 124), (206, 66)], 'b'); s.foes([(222, 88), (226, 124), (220, 36), (178, 98)])
    s.num(a[0] - 26, a[1] - 26, 1); s.num(kids[0][0][0] - 4, kids[0][0][1] - 26, 2); s.num(far[0][0][0] + 16, far[0][0][1] - 20, 3)


# ---------------- Eis ----------------
@opt('flaeche', 'ice', 'A', 'Eisspiegel', 'Der Boden wird spiegelglatt. Gegner darauf rutschen geradeaus weiter und können nicht mehr lenken; sie schlittern an dir vorbei.')
def _(s):
    s.hero(*HERO); s.ice_ground(c[0], c[1], R + 10, 1)
    for k, (f, d) in enumerate((((124, 76), (-30, 6)), ((158, 104), (-34, -4)), ((180, 78), (-28, 12)))):
        s.foe(f[0] - d[0], f[1] - d[1], 'g'); s.line([(f[0] - d[0], f[1] - d[1] + 1), (f[0], f[1] + 1)], WHITE, .5); s.foe(f[0], f[1], 's')
        s.arrow([(f[0] + d[0] * .25, f[1] + d[1] * .25 - 6), (f[0] + d[0] * .7, f[1] + d[1] * .7 - 6), (f[0] + d[0] * 1.1, f[1] + d[1] * 1.1 - 6)], WHITE, .8, 3)
    s.foe(224, 60)


@opt('flaeche', 'ice', 'B', 'Kristallgarten', 'Aus der Fläche wachsen nach und nach Eiskristalle. Berührt ein Gegner einen, zerspringt er in Splitter. Je länger der Garten steht, desto dichter.')
def _(s):
    s.hero(*HERO); s.ice_ground(c[0], c[1], R, .7)
    for k, p in enumerate(radial(c, 36, 8, 0, Q) + radial(c, 16, 4, 20, Q)):
        if k == 2: continue
        s.shard(p[0], p[1] + 2, 5 + (k * 5) % 13, 2 + (k % 3) * .6, 'ice', (k % 3 - 1) * 1.5)
    b = radial(c, 36, 8, 0, Q)[2]; s.spray(b[0], b[1] - 4, 12, 8, 26, 'ice', big=.5)
    for ang in range(0, 360, 60): s.dart(b[0] + math.cos(math.radians(ang)) * 12, b[1] - 4 + math.sin(math.radians(ang)) * 8, ang, 3, 1.2)
    s.foe(b[0] + 4, b[1] + 8, 's'); s.foe(216, 64); s.arrow([(208, 64), (198, 68), (188, 72)], WHITE, .6, 3); s.num(c[0] - 56, c[1] - 30, 1); s.num(b[0] + 18, b[1] - 14, 2)


@opt('flaeche', 'ice', 'C', 'Winterkreis', 'Der Frost beginnt am Rand und wandert nach innen. Wer am Ende noch im Kreis steht, ist eingefroren. Die Gegner haben nur kurz Zeit zu fliehen.')
def _(s):
    s.hero(*HERO); s.disc(c[0], c[1], R + 8, RAMP['ice'][3], .5, Q); s.disc(c[0], c[1], R + 8, RAMP['ice'][1], .25, Q); s.ring(c[0], c[1], R + 8, RAMP['ice'][0], .9, 1, Q)
    s.disc(c[0], c[1], 30, C(30, 42, 39), .9, Q); s.ring(c[0], c[1], 30, RAMP['ice'][1], .9, 1, Q)
    for p in radial(c, 46, 14, 0, Q): s.shard(p[0], p[1] + 2, 7, 2)
    s.foes([cp(46, 20), cp(46, 200), cp(48, 110)], 'i'); s.foes([(142, 86), (160, 94)], 's')
    for ang in (45, 135, 225, 315): s.arrow([cp(42, ang), cp(34, ang), cp(26, ang)], WHITE, .8, 3)


# ---------------- Blitz ----------------
@opt('flaeche', 'bolt', 'A', 'Spannungsfeld', 'Der Boden steht unter Strom. Zwischen allen Gegnern im Feld springen Funken hin und her: je mehr darin stehen, desto mehr Treffer für jeden.')
def _(s):
    s.hero(*HERO); s.disc(c[0], c[1], R, RAMP['bolt'][3], .3, Q, True); s.ring(c[0], c[1], R, RAMP['bolt'][1], .8, 1, Q, True)
    F = IN[:5]
    for i in range(len(F)):
        for j in range(i + 1, len(F)):
            if (i + j) % 2 == 1 or j == i + 1: s.bolt(up(F[i]), up(F[j]), 'bolt', 4, 1, 0, .85)
    s.foes(F, 'z'); s.foes([(218, 60), (222, 118)])


@opt('flaeche', 'bolt', 'B', 'Gewittergitter', 'Ein Gitter aus Linien liegt am Boden. An den Kreuzungen schlagen Blitze ein, eine nach der anderen. Wer das Muster liest, weiß, wo der nächste fällt.')
def _(s):
    s.hero(*HERO); xs = (-40, 0, 40); ys = (-24, 0, 24)
    for dx in xs: s.line([(c[0] + dx, c[1] - 34), (c[0] + dx, c[1] + 34)], RAMP['bolt'][2], .6, 1, True)
    for dy in ys: s.line([(c[0] - 56, c[1] + dy), (c[0] + 56, c[1] + dy)], RAMP['bolt'][2], .6, 1, True)
    order = [(0, 0), (1, 1), (2, 0), (0, 2)]
    for k, (i, j) in enumerate(order):
        p = (c[0] + xs[i], c[1] + ys[j])
        if k < 2: s.bolt((p[0] + 5, -4), p, 'bolt', 6, 1 + (k == 0), 1, 1 - k * .35); s.ring(p[0], p[1], 9, RAMP['bolt'][0], .9, 1, add=True)
        else: s.ring(p[0], p[1], 7, RAMP['bolt'][1], .7, 1, add=True)
        s.num(p[0] + 12, p[1] - 12, k + 1)
    s.foes([(c[0] - 38, c[1] - 20), (c[0] + 2, c[1] + 4)], 'z'); s.foes([(c[0] + 26, c[1] - 10), (c[0] - 20, c[1] + 16), (c[0] + 44, c[1] + 28)])


@opt('flaeche', 'bolt', 'C', 'Ladefeld', 'Das Feld lädt sich mit jedem Gegner auf, der hineintritt. Ist es voll, entlädt es sich mit einem einzigen Schlag in alle, die gerade darin stehen.')
def _(s):
    s.hero(*HERO); s.disc(c[0], c[1], R, RAMP['bolt'][3], .22, Q, True)
    for r, a in ((R, .9), (R * .72, .7), (R * .44, .45)): s.ring(c[0], c[1], r, RAMP['bolt'][1], a, 2 if r == R else 1, Q, True)
    s.ring(c[0], c[1], R * .16, RAMP['bolt'][2], .3, 1, Q, True)
    F = IN[:4]; s.foes(F)
    for f in F: s.dash(seg((c[0], c[1] - 40), up(f, 8), 6), RAMP['bolt'][1], .8, 2, 2)
    s.orb(c[0], c[1] - 42, 6, 'bolt'); s.foe(216, 76); s.arrow([(208, 76), (200, 78), (192, 80)], WHITE, .7, 3)
    s.num(c[0] + 62, c[1] - 26, 1); s.num(c[0] + 14, c[1] - 52, 2)


# ---------------- Wind ----------------
@opt('flaeche', 'wind', 'A', 'Böenfeld', 'Im Feld toben Böen aus allen Richtungen. Sie werfen die Gegner hin und her; viele kleine Treffer, und keiner kommt geradeaus hindurch.')
def _(s):
    s.hero(*HERO); s.disc(c[0], c[1], R, RAMP['wind'][3], .2, Q, True); s.ring(c[0], c[1], R, RAMP['wind'][1], .6, 1, Q, True)
    for k, (p, ang) in enumerate((((122, 74), 20), ((170, 76), 160), ((150, 104), 250), ((132, 98), 320))):
        e = (p[0] + math.cos(math.radians(ang)) * 26, p[1] + math.sin(math.radians(ang)) * 14); s.glowline(Scene.bez(p, (mid(p, e)[0], mid(p, e)[1] - 8), e, 8), 'wind', 1, .8); s.arrow([mid(p, e, .7), e], RAMP['wind'][0], .9, 3)
    F = IN[:5]; s.foes(F)
    for k, f in enumerate(F): s.knock(f[0], f[1], k * 77, 6)
    s.foes([(220, 64), (216, 122)])


@opt('flaeche', 'wind', 'B', 'Windkäfig', 'Eine Mauer aus kreisendem Wind umschließt die Fläche. Wer drin ist, kommt nicht mehr heraus; wer draußen ist, kommt nicht hinein.')
def _(s):
    s.hero(*HERO)
    for k in range(5):
        s.ring(c[0], c[1] - k * 4, R, RAMP['wind'][2 if k % 2 else 1], .8 - k * .1, 2, Q, True, a0=k * 70, a1=k * 70 + 250)
    s.trail(Scene.circ(c[0], c[1] - 8, R, 40, 0, 360, Q), 'wind', 2, 4)
    F = [(138, 84), (160, 96), (154, 74)]; s.foes(F)
    for f in F[:2]: s.arrow([up(f), (f[0] + 14, f[1] - 9)], WHITE, .6, 3)
    O = [(224, 80), (96, 40)]; s.foes(O); s.arrow([(216, 80), (210, 82)], WHITE, .6, 3); s.line([(204, 78), (210, 86)], WHITE, .9); s.line([(204, 86), (210, 78)], WHITE, .9)


@opt('flaeche', 'wind', 'C', 'Windstraße', 'Eine Bahn aus Rückenwind. Du bist auf ihr deutlich schneller, Gegner auf ihr laufen gegen den Wind und kommen kaum voran.')
def _(s):
    a0, a1, b0, b1 = (40, 96), (232, 64), (40, 124), (232, 92)
    s.poly([a0, a1, b1, b0], RAMP['wind'][3], .2, True); s.glowline([a0, a1], 'wind', 1, .7); s.glowline([b0, b1], 'wind', 1, .7)
    for k in range(6):
        p = mid(mid(a0, b0), mid(a1, b1), .1 + k * .16)
        s.line([(p[0] - 5, p[1] - 8), (p[0] + 3, p[1]), (p[0] - 5, p[1] + 8)], RAMP['wind'][1], .8, 1, True)
    h = (92, 100); s.hero(*h)
    for off in (-10, -5, 0): s.line([(h[0] - 10, h[1] + off - 2), (h[0] - 26, h[1] + off + 1)], WHITE, .7)
    s.arrow([(h[0] + 10, h[1] - 8), (h[0] + 26, h[1] - 11), (h[0] + 42, h[1] - 14)], WHITE, .9)
    F = [(170, 90), (204, 78)]; s.foes(F)
    for f in F: s.arrow([(f[0] - 6, f[1] - 14), (f[0] + 2, f[1] - 15)], WHITE, .7, 3)
    s.foes([(120, 46), (190, 130)])


# ---------------- Erde ----------------
@opt('flaeche', 'earth', 'A', 'Treibsand', 'Der Boden wird zu Treibsand. Gegner sinken ein und kommen kaum voran; am Ende schließt sich der Sand mit einem schweren Schlag.')
def _(s):
    s.hero(*HERO); s.disc(c[0], c[1], R, RAMP['earth'][3], .9, Q); s.disc(c[0], c[1], R - 3, RAMP['earth'][2], .9, Q); s.disc(c[0], c[1], R * .6, RAMP['earth'][1], .5, Q)
    s.swirl(c[0], c[1], R - 6, 'earth', 2.2, .7, Q)
    for k, f in enumerate(IN[:5]): s.disc(f[0], f[1] - 1, 8, RAMP['earth'][3], .7, .5); s.sunk(f[0], f[1] - 2, 6 - k % 2)
    for ang in (45, 135, 225, 315): s.arrow([cp(R + 16, ang), cp(R + 8, ang), cp(R, ang)], WHITE, .8, 3)
    s.foe(222, 70)


@opt('flaeche', 'earth', 'B', 'Stachelacker', 'Felsstacheln wachsen in Wellen von der Mitte nach außen und bleiben stehen. Die Fläche wird ein Hindernis, das die Horde umlaufen muss.')
def _(s):
    s.hero(*HERO); s.disc(c[0], c[1], R, INK, .3, Q)
    for row, (r, n, h) in enumerate(((0, 1, 26), (18, 6, 19), (36, 10, 12), (52, 14, 5))):
        for p in sorted(radial(c, r, n, row * 17, Q), key=lambda q: q[1]): s.spike(p[0], p[1] + 2, h, 2 + h * .16, 'earth', (p[0] - c[0]) * .06)
    s.foes([(118, 60), (190, 108)], 'z'); s.foe(224, 70); s.arrow([(216, 72), (210, 86), (206, 100)], WHITE, .6)
    s.num(c[0] + 8, c[1] - 34, 1); s.num(c[0] + 34, c[1] - 28, 2); s.num(c[0] + 62, c[1] - 20, 3)


@opt('flaeche', 'earth', 'C', 'Schollenbruch', 'Der Boden bricht in Platten, die sich im Takt heben und senken. Wer auf einer Platte steht, wird immer wieder hochgeworfen.')
def _(s):
    s.hero(*HERO)
    tiles = [((112, 74), 0), ((146, 70), 9), ((180, 76), 0), ((124, 98), 8), ((160, 96), 0), ((190, 102), 10), ((140, 118), 0)]
    for (x, y), h in sorted(tiles, key=lambda t: t[0][1]):
        top = [(x - 17, y - h), (x, y - 9 - h), (x + 17, y - h), (x, y + 9 - h)]
        if h: s.poly([(x - 17, y - h), (x, y + 9 - h), (x, y + 9), (x - 17, y)], RAMP['earth'][3]); s.poly([(x, y + 9 - h), (x + 17, y - h), (x + 17, y), (x, y + 9)], C(50, 38, 26))
        s.poly(top, RAMP['earth'][1] if h else RAMP['earth'][2]); s.line(top + [top[0]], INK, .9)
        if h: s.foe(x + 1, y - h - 12); s.knock(x + 1, y - h - 6, -90, 6)
        elif (x + y) % 3 == 0: s.foe(x + 1, y + 1)
    s.foe(222, 60)


# ---------------- Licht (gebaut) ----------------
@built('flaeche', 'light', 'Sonnenurteil', 'Nach kurzer Ladung schlägt eine Lichtsäule ein und brennt als Fläche nach. Wer darin steht, ist markiert.')
def _(s):
    s.hero(*HERO); s.disc(c[0], c[1], 44, RAMP['light'][2], .3, Q, True); s.sigil(c[0], c[1], 44, 'light', .9, 8)
    s.foes(IN[:4], 'm'); s.pillar(c[0], c[1], 12, 'light')


# ---------------- Dunkelheit ----------------
@opt('flaeche', 'dark', 'A', 'Schattenpfuhl', 'Ein Pfuhl aus Schatten. Wer darin steht, ist verflucht, und sein Leben fließt als roter Faden zu dir.')
def _(s):
    s.hero(*HERO); s.heal(HERO[0], HERO[1] - 4, 5)
    s.glow(c[0], c[1], R * 1.5, RAMP['dark'][3], .8, Q); s.disc(c[0], c[1], R, RAMP['dark'][3], 1, Q); s.disc(c[0], c[1], R - 3, INK, 1, Q); s.ring(c[0], c[1], R * .6, RAMP['dark'][3], .7, 1, Q)
    for p in radial(c, 30, 7, 15, Q): s.disc(p[0], p[1], 3, RAMP['dark'][2], .5, .6)
    F = IN[:4]
    for f in F:
        pts = Scene.bez(up(f, 8), (mid(f, HERO)[0], mid(f, HERO)[1] - 30), up(HERO, 8), 14); s.line(pts, C(200, 60, 80), .5, 1, True)
        for p in pts[3:12:4]: s.px(p[0] - 1, p[1] - 1, C(255, 120, 130), 1, 2, True)
    s.foes(F, 'c'); s.foes([(220, 60), (218, 122)])


@opt('flaeche', 'dark', 'B', 'Schattenteich', 'Aus dem Teich steigen die Schatten der Gegner, die darin stehen, und greifen ihre eigenen Herren an.')
def _(s):
    s.hero(*HERO); s.glow(c[0], c[1], R * 1.4, RAMP['dark'][3], .7, Q); s.disc(c[0], c[1], R, RAMP['dark'][3], 1, Q); s.disc(c[0], c[1], R - 3, INK, 1, Q)
    for f in ((124, 84), (158, 104), (178, 78)):
        d = (f[0] + 16, f[1] + 2); s.foe(*f); s.foe(d[0], d[1], 'x', flip=True); s.spark(f[0] + 8, f[1] - 8, 'dark', 4)
    s.foes([(222, 64), (216, 124)])


@opt('flaeche', 'dark', 'C', 'Abgrund', 'Ein Loch im Boden verschlingt schwache normale Gegner. Mit jedem, den es schluckt, wird es größer.')
def _(s):
    s.hero(*HERO)
    for r, a in ((24, .5), (36, .5)): s.ring(c[0], c[1], r, RAMP['dark'][2], a, 1, Q)
    s.glow(c[0], c[1], 80, RAMP['dark'][3], .9, Q); s.disc(c[0], c[1], 48, RAMP['dark'][2], 1, Q); s.disc(c[0], c[1], 46, RAMP['dark'][3], 1, Q); s.disc(c[0], c[1], 42, INK, 1, Q)
    s.disc(c[0], c[1] + 4, 30, C(4, 4, 8), 1, Q)
    for k, ang in enumerate((200, 330, 80)):
        p = cp(40, ang); s.sunk(p[0], p[1], 5, 'c'); 
    for ang in (30, 150, 260):
        f = cp(70, ang); s.foe(f[0], f[1]); s.arrow([up(f), mid(up(f), c, .3), mid(up(f), c, .5)], RAMP['dark'][1], .8, 3)
    s.arrow([cp(50, 300), cp(58, 300), cp(66, 300)], WHITE, .8, 3); s.arrow([cp(50, 120), cp(58, 120), cp(66, 120)], WHITE, .8, 3)
