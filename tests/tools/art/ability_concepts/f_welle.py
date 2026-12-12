"""Welle: a front moves forward and rolls over everything."""
import math
from kit import RAMP, C, WHITE, INK, SQ, seg, mid, up, wavy, fan, radial, HERO as HERO_ROWS, Scene
from board import form, opt, built

form('welle', 9, 'Welle', 'Eine Front läuft vom Helden weg und überrollt alles auf ihrem Weg.')
HERO = (32, 88); O = (32, 84)
def arc(d, span=84, n=16): return fan(O, 0, span, d, n, .8)
def front(s, d, ramp, span=84, w=2, a=1.): s.glowline(arc(d, span), ramp, w, a)
PACK = [(96, 62), (104, 100), (140, 44), (150, 84), (144, 122), (190, 60), (196, 104), (218, 82)]
def split(d): return [p for p in PACK if math.hypot(p[0] - O[0], (p[1] - O[1]) / .8) < d], [p for p in PACK if math.hypot(p[0] - O[0], (p[1] - O[1]) / .8) >= d]


# ---------------- ohne Element ----------------
@opt('welle', 'steel', 'A', 'Klingenwoge', 'Eine Sichelfront aus Stahl läuft von dir weg durch die Horde und trifft jeden auf ihrem Weg einmal.')
def _(s):
    s.hero(*HERO); hit, rest = split(120); s.foes(hit, 'd'); s.foes(rest); front(s, 120, 'steel', 84, 3)
    for p in arc(120, 84, 9): s.blade(p[0] + 2, p[1], math.degrees(math.atan2(p[1] - O[1], p[0] - O[0])), 4)
    s.arrow([(166, 30), (182, 26), (198, 22)], WHITE, .7); s.arrow([(166, 142), (182, 146), (198, 148)], WHITE, .7)


@opt('welle', 'steel', 'B', 'Doppelwoge', 'Zwei Fronten dicht hintereinander. Was die erste übrig lässt, erwischt die zweite.')
def _(s):
    s.hero(*HERO); hit, rest = split(86); s.foes(hit, 'd'); s.foes(rest); front(s, 136, 'steel', 84, 3); front(s, 86, 'steel', 84, 2, .8)
    s.num(180, 20, 1); s.num(118, 24, 2)


@opt('welle', 'steel', 'C', 'Sichelmond', 'Die Front beginnt schmal und wird mit jedem Schritt breiter. Am Ende ihrer Bahn deckt sie fast das halbe Bild.')
def _(s):
    s.hero(*HERO); s.foes(PACK)
    for d, sp, a in ((44, 34, .35), (88, 66, .6), (140, 104, 1)): front(s, d, 'steel', sp, 3 if a == 1 else 2, a)
    s.dash([O, arc(150, 110, 3)[0]], WHITE, .4); s.dash([O, arc(150, 110, 3)[-1]], WHITE, .4)


# ---------------- Feuer ----------------
@opt('welle', 'fire', 'A', 'Flammenwoge', 'Eine langsame Wand aus Feuer rollt vor. Hinter ihr glimmt der Boden und verbrennt jeden, der nachrückt.')
def _(s):
    s.hero(*HERO); hit, rest = split(112)
    for p in arc(60, 60, 5) + arc(90, 74, 7): s.fire_ground(p[0], p[1], 8, n=2, a=.7)
    s.foes(hit, 'b'); s.foes(rest)
    for p in arc(112, 84, 26): s.flame(p[0], p[1] + 2, 15 + (int(p[1]) % 6), glow=False)
    for p in arc(112, 84, 6): s.glow(p[0], p[1] - 8, 22, RAMP['fire'][2], .35)


@opt('welle', 'fire', 'B', 'Steppenbrand', 'Eine dünne Feuerlinie, die sich von den Gegnern nährt: Mit jedem, den sie entzündet, läuft sie ein Stück weiter. In dichten Horden hört sie kaum auf.')
def _(s):
    s.hero(*HERO); hit, rest = split(150); s.dash(arc(70, 84), WHITE, .45)
    s.foes(hit, 'b'); s.foes(rest); front(s, 150, 'fire', 84, 2)
    for p in arc(150, 84, 20): s.flame(p[0], p[1] + 2, 7, glow=False)
    for f in hit[:4]: s.spark(f[0] + 8, f[1] - 12, 'fire', 3)
    s.num(92, 26, 1); s.num(196, 28, 2)


@opt('welle', 'fire', 'C', 'Feuerschwingen', 'Zwei Wogen zugleich: Sie breiten sich wie Flügel nach links und rechts von dir aus und fegen beide Flanken frei.')
def _(s):
    h = (120, 96)
    for sgn in (-1, 1):
        for d, a in ((40, .4), (78, 1)):
            pts = [(h[0] + sgn * (d + 14 * math.cos(math.radians(t))), h[1] - 8 + math.sin(math.radians(t)) * (22 + d * .5)) for t in range(-80, 81, 10)]
            s.glowline(pts, 'fire', 2, a)
            if a == 1:
                for p in pts: s.flame(p[0], p[1] + 2, 12, glow=False)
        s.arrow([(h[0] + sgn * 96, h[1] - 44), (h[0] + sgn * 108, h[1] - 44)], WHITE, .8, 3)
    s.foes([(60, 70), (52, 110), (184, 66), (196, 108)], 'b'); s.foes([(22, 86), (222, 90)]); s.hero(*h)


# ---------------- Eis ----------------
@opt('welle', 'ice', 'A', 'Raureif', 'Frost kriecht über den Boden auf die Gegner zu. Wo er sie erreicht, wachsen Kristallkämme um ihre Füße und halten sie fest.')
def _(s):
    s.hero(*HERO)
    for d, sp, n in ((40, 40, 3), (70, 60, 5), (100, 76, 7), (130, 86, 9)):
        for p in arc(d, sp, n): s.ice_ground(p[0], p[1], 9, .6)
    hit, rest = split(134)
    for f in hit: s.shard(f[0] - 6, f[1] + 3, 8, 2.5, 'ice', -2); s.shard(f[0] + 6, f[1] + 3, 9, 2.5, 'ice', 2)
    s.foes(hit, 's'); s.foes(rest)
    for f in hit: s.shard(f[0], f[1] + 5, 6, 2.5)


@opt('welle', 'ice', 'B', 'Eiswalze', 'Eine Wand aus Eis schiebt sich vor und schiebt die Gegner vor sich her. Am Ende bleibt sie als Sperre stehen.')
def _(s):
    s.hero(*HERO); A = arc(110, 80, 8)
    for p in arc(60, 60, 5) + arc(84, 70, 6): s.ice_ground(p[0], p[1], 8, .5)
    for i in range(len(A) - 1): s.wall(A[i], A[i + 1], 22, 'ice', 2)
    F = arc(126, 70, 5)
    for f in F: s.foe(f[0], f[1] + 4); s.knock(f[0], f[1] + 4, 0, 7)
    s.arrow([(150, 20), (166, 18), (182, 18)], WHITE, .8); s.foes([(214, 50), (220, 120)])


@opt('welle', 'ice', 'C', 'Erstarrte Woge', 'Eine Welle bäumt sich auf und gefriert mitten im Sturz. Wer von ihr erfasst wurde, steckt im Eis fest, bis sie zerbricht.')
def _(s):
    s.hero(*HERO); x0, x1 = 96, 196; y = 112
    body = [(x0, y), (x0 + 14, y - 34), (x0 + 44, y - 62), (x1 - 20, y - 70), (x1 + 8, y - 50), (x1 + 2, y - 36), (x1 - 12, y - 46), (x1 - 34, y - 44), (x1 - 40, y - 16), (x1 - 30, y)]
    s.ice_ground(mid((x0, y), (x1, y))[0], y, 60, .7); s.poly(body, RAMP['ice'][2], .8); s.poly([(x0, y), (x0 + 14, y - 34), (x0 + 44, y - 62), (x0 + 40, y - 40), (x0 + 22, y)], RAMP['ice'][1], .85)
    s.line(body + [body[0]], RAMP['ice'][0], .9)
    for k in range(6): s.shard(x1 - 8 - k * 5, y - 40 + (k % 2) * 4, 7, 2, 'ice', 3)
    s.foes([(128, y - 4), (150, y - 2)], 'i'); s.foes([(216, 70), (214, 124)]); s.glow(150, y - 36, 50, RAMP['ice'][2], .3)


# ---------------- Blitz ----------------
@opt('welle', 'bolt', 'A', 'Wetterfront', 'Keine Welle, die läuft: Die Front ist mit einem Schlag durch den ganzen Bogen hindurch. Alle darin sind getroffen und betäubt.')
def _(s):
    s.hero(*HERO); s.cone(O[0], O[1], 0, 84, 150, RAMP['bolt'][3], .3, True)
    for t in arc(150, 80, 7): s.bolt(O, t, 'bolt', 6, 1, 1, .8)
    front(s, 150, 'bolt', 84, 3); hit, rest = split(150); s.foes(hit, 'z'); s.foes(rest)


@opt('welle', 'bolt', 'B', 'Donnerschritt', 'Die Front rückt in vier Sprüngen vor. Bei jedem Sprung schlägt eine Reihe Blitze senkrecht ein, immer ein Stück weiter vorn.')
def _(s):
    s.hero(*HERO)
    for k, d in enumerate((48, 82, 116, 150)):
        al = (.25, .45, .7, 1)[k]
        for p in arc(d, 44 + k * 14, 3 + k): s.bolt((p[0] + 4, p[1] - 46), p, 'bolt', 5, 1, 0, al); s.ring(p[0], p[1], 6, RAMP['bolt'][1], al, 1, add=True)
        s.num(arc(d, 44 + k * 14, 3 + k)[0][0] + 4, 12 + k * 3, k + 1)
    hit, rest = split(150); s.foes(hit, 'z'); s.foes(rest)


@opt('welle', 'bolt', 'C', 'Zangenschlag', 'Zwei Fronten laufen von links und rechts aufeinander zu. Wo sie zusammenprallen, entlädt sich alles in einem großen Schlag.')
def _(s):
    h = (120, 128); s.hero(*h); m = (120, 66)
    for sgn in (-1, 1):
        x = m[0] + sgn * 44
        pts = [(x + sgn * 6 * math.cos(math.radians(t)), m[1] + math.sin(math.radians(t)) * 44) for t in range(-90, 91, 15)]
        s.bolt(pts[0], pts[-1], 'bolt', 5, 2, 0); s.line([(m[0] + sgn * 100, m[1] - 40), (m[0] + sgn * 100, m[1] + 40)], RAMP['bolt'][3], .5, 1, True)
        s.arrow([(x - sgn * 8, m[1] - 34), (x - sgn * 20, m[1] - 34), (x - sgn * 30, m[1] - 34)], WHITE, .85, 3)
    s.ring(m[0], m[1], 20, RAMP['bolt'][1], .8, 1, .8, True); s.ring(m[0], m[1], 30, RAMP['bolt'][2], .5, 1, .8, True)
    s.foes([(104, 56), (132, 74), (118, 92)]); s.foes([(40, 60), (56, 88), (200, 54), (186, 92)], 'z'); s.num(m[0] - 74, m[1] - 50, 1); s.num(m[0] + 30, m[1] - 34, 2)


# ---------------- Wind ----------------
@opt('welle', 'wind', 'A', 'Orkan', 'Die Welle, die Platz schafft: Sie schiebt alles im Bogen weit von dir weg, bis an den Rand des Bildes.')
def _(s):
    s.hero(*HERO)
    for d, a in ((70, .35), (96, .6), (122, 1)): front(s, d, 'wind', 84, 2 if a == 1 else 1, a)
    for g, f in zip(arc(84, 70, 5), arc(190, 62, 5)):
        s.foe(g[0], g[1] + 4, 'g'); s.foe(f[0], f[1] + 4); s.knock(f[0], f[1] + 4, 0, 10)
    s.trail(arc(110, 84, 30), 'wind', 2, 6)


@opt('welle', 'wind', 'B', 'Sichelsturm', 'Fünf dünne Windfronten jagen dicht hintereinander her. Jede trifft nur leicht, aber wer stehen bleibt, bekommt alle fünf ab.')
def _(s):
    s.hero(*HERO); s.foes(PACK)
    for k, d in enumerate((54, 78, 102, 126, 150)): front(s, d, 'wind', 70 + k * 4, 1, .5 + k * .12)
    for f in PACK[:5]: s.spark(f[0] + 4, f[1] - 8, 'wind', 3)


@opt('welle', 'wind', 'C', 'Mitreißer', 'Die Welle hebt die Gegner hoch und trägt sie mit sich fort. Am Ende ihrer Bahn lässt sie alle auf einen Haufen fallen.')
def _(s):
    s.hero(*HERO); A = arc(116, 80, 5); front(s, 116, 'wind', 84, 3); s.trail(arc(110, 84, 30), 'wind', 2, 6)
    for k, p in enumerate(A): s.dark(p[0] + 4, p[1] + 4, 7, .5); s.foe(p[0] + 4, p[1] - 14 - (k % 2) * 6)
    e = (206, 86); s.ring(e[0], e[1], 18, WHITE, .5); s.arrow([(150, 40), (176, 44), (198, 66)], WHITE, .8); s.arrow([(150, 132), (176, 126), (198, 106)], WHITE, .8)
    s.foes([(e[0] - 6, e[1] - 2), (e[0] + 6, e[1] + 4)], 'g')


# ---------------- Erde ----------------
@built('welle', 'earth', 'Bebenschritt', '', 'Sie bricht den Boden auf der Rollstrecke auf und gehört damit eher zur Rolle; unten drei Vorschläge für eine echte Erdwelle.')
def _(s): pass


@opt('welle', 'earth', 'A', 'Erdwoge', 'Der Boden wirft sich auf wie ein Teppich, der ausgeschüttelt wird. Die Bodenwelle läuft vor, wirft Brocken hoch, und alle auf ihr taumeln.')
def _(s):
    s.hero(*HERO); hit, rest = split(118)
    for d in (50, 84): s.crack(arc(d, 60 + d * .2, 8), 'earth', 1)
    A = arc(118, 84, 14); s.crack(A, 'earth', 2)
    for k, p in enumerate(A): s.poly([(p[0] - 7, p[1] + 3), (p[0], p[1] - 8 - (k % 2) * 3), (p[0] + 7, p[1] + 3)], RAMP['earth'][2]); s.poly([(p[0] - 7, p[1] + 3), (p[0], p[1] - 8 - (k % 2) * 3), (p[0], p[1] + 3)], RAMP['earth'][1])
    s.spray(124, 86, 20, 60, 34, 'earth', add=False, tones=(1, 2, 3), big=.6)
    s.foes(hit, 'z'); s.foes(rest)


@opt('welle', 'earth', 'B', 'Lawine', 'Eine Front aus rollenden Felsen. Sie wird breiter, je weiter sie rollt, und walzt alles nieder; die Felsen bleiben am Ende liegen.')
def _(s):
    s.hero(*HERO); hit, rest = split(112); s.foes(hit, 'd')
    for p in arc(70, 60, 5): s.spray(p[0], p[1] + 2, 12, 4, 8, 'earth', add=False, tones=(2, 3))
    for k, p in enumerate(sorted(arc(118, 86, 8), key=lambda q: q[1])): s.rock(p[0], p[1] + 4, 8 + (k % 3) * 2)
    s.foes(rest); s.arrow([(150, 22), (168, 18), (186, 16)], WHITE, .8); s.arrow([(150, 146), (168, 148), (186, 148)], WHITE, .8)


@opt('welle', 'earth', 'C', 'Wanderdüne', 'Eine Düne aus Sand wandert vor und begräbt die Gegner unter sich. Wer verschüttet ist, braucht einige Sekunden, um sich freizugraben.')
def _(s):
    s.hero(*HERO); A = arc(120, 86, 12); B = arc(84, 76, 12)
    s.poly(A + B[::-1], RAMP['earth'][2]); s.poly(A + arc(108, 84, 12)[::-1], RAMP['earth'][1]); s.line(A, RAMP['earth'][0], .9); s.line(B, RAMP['earth'][3], .9)
    for p in arc(100, 70, 4): s.sunk(p[0], p[1] + 1, 4)
    for p in arc(60, 50, 3): s.disc(p[0], p[1] + 2, 9, RAMP['earth'][2], .8, .5); s.sunk(p[0], p[1], 5)
    _, rest = split(128); s.foes(rest); s.arrow([(150, 20), (168, 18), (186, 18)], WHITE, .8)


# ---------------- Licht ----------------
@opt('welle', 'light', 'A', 'Morgenröte', 'Ein Band aus Licht zieht über die Horde und markiert alles, worüber es läuft. Die Lichtschläge fallen ihm hinterher.')
def _(s):
    s.hero(*HERO); hit, rest = split(128); A = arc(128, 84)
    s.poly(A + arc(112, 84)[::-1], RAMP['light'][2], .35, True); front(s, 128, 'light', 84, 2)
    s.foes(hit, 'm'); s.foes(rest)
    for f, al in zip(hit[:3], (.95, .6, .35)): s.pillar(f[0], f[1], 5, 'light', 0, al)


@opt('welle', 'light', 'B', 'Gnadenwoge', 'Die Welle läuft als Schaden hinaus und kommt als Heilung zurück. Je mehr Gegner sie getroffen hat, desto mehr bringt sie dir mit.')
def _(s):
    s.hero(*HERO); s.foes(PACK, 'm'); front(s, 150, 'light', 84, 2, .5)
    A = arc(92, 76); s.line(A, C(60, 200, 100), .6, 4, True); s.line(A, C(170, 255, 180), .95, 2)
    for p in arc(92, 70, 4): s.arrow([(p[0] - 8, p[1]), (p[0] - 20, p[1] + (O[1] - p[1]) * .2), (p[0] - 32, p[1] + (O[1] - p[1]) * .4)], C(140, 255, 150), .8, 3)
    s.heal(HERO[0], HERO[1] - 4, 6); s.num(196, 22, 1); s.num(112, 30, 2)


@opt('welle', 'light', 'C', 'Lichtvorhang', 'Ein Vorhang aus Licht zieht über das Feld und bleibt am Ende stehen. Er trifft, was er überläuft, und löscht danach jedes feindliche Geschoss, das ihn berührt.')
def _(s):
    s.hero(*HERO); A = arc(112, 84, 22)
    for p in A: s.rect(p[0] - 2, p[1] - 40, p[0] + 2, p[1], RAMP['light'][2], .3, True); s.rect(p[0] - 1, p[1] - 28, p[0] + 1, p[1], RAMP['light'][1], .3, True)
    front(s, 112, 'light', 84, 2); hit, rest = split(112); s.foes(hit, 'm'); s.foes(rest)
    for b, y in ((178, 50), (186, 92), (176, 124)):
        s.trail(seg((b + 30, y - 4), (b, y), 6), [C(255, 200, 230), C(255, 120, 190), C(255, 46, 154), C(120, 20, 80)], 2, 1.5); e = min(A, key=lambda p: abs(p[1] - y))
        s.spark(e[0] + 2, y - 2, 'light', 5)


# ---------------- Dunkelheit ----------------
@opt('welle', 'dark', 'A', 'Schattenflut', 'Die Flut läuft hinaus und zieht sich wieder zurück. Auf dem Rückweg reißt sie die Gegner ein Stück mit zu dir.')
def _(s):
    s.hero(*HERO); A = arc(110, 84); s.dash(arc(150, 84), RAMP['dark'][1], .5)
    s.poly(A + arc(84, 84)[::-1], RAMP['dark'][3], .7, True); front(s, 110, 'dark', 84, 2)
    for g, f in zip(arc(150, 70, 4), arc(104, 70, 4)):
        s.foe(g[0], g[1] + 4, 'g'); s.arrow([up((g[0] - 6, g[1] + 4)), up((mid(g, f)[0], mid(g, f)[1] + 4))], RAMP['dark'][1], .8, 3); s.foe(f[0], f[1] + 4, 'c')
    s.num(190, 20, 1); s.num(120, 26, 2)


@opt('welle', 'dark', 'B', 'Geisterritt', 'Eine Reihe von Schattenkriegern stürmt als Front voran. Jeder rennt, bis er einen Gegner trifft, schlägt zu und vergeht.')
def _(s):
    s.hero(*HERO); T = [(190, 40), (150, 66), (204, 92), (160, 116), (212, 138)]
    for k, p in enumerate(arc(96, 84, 5)):
        s.line([(p[0] - 30, p[1]), (p[0] - 6, p[1])], RAMP['dark'][3], .9, 3, True); s.glow(p[0], p[1] - 6, 14, RAMP['dark'][3], .6)
        s.sprite(HERO_ROWS, p[0] + 1, p[1] + 3, tint=RAMP['dark'][2], tk=.8, a=.95)
        s.arrow([(p[0] + 10, p[1] - 6), (mid(p, T[k], .6)[0], mid(p, T[k], .6)[1] - 6)], RAMP['dark'][1], .7, 3)
    s.foes(T[1::2], 'c'); s.foes(T[::2])
    s.spark(T[1][0] - 6, T[1][1] - 8, 'dark', 5)


@opt('welle', 'dark', 'C', 'Nachtschleier', 'Wo die Welle war, bleibt Dunkelheit liegen. Gegner darin sind verflucht, und solange du in ihr stehst, nimmst du weniger Schaden.')
def _(s):
    h = (84, 90); A = arc(140, 96)
    s.poly([O] + A, INK, .55); s.poly([O] + A, RAMP['dark'][3], .45, True)
    for p in arc(60, 70, 5) + arc(100, 84, 8): s.disc(p[0], p[1], 12, RAMP['dark'][3], .3, .6, True)
    front(s, 140, 'dark', 96, 2); hit, rest = split(140); s.foes([p for p in hit if p[0] > 100], 'c'); s.foes(rest)
    s.hero(*h); s.ring(h[0], h[1] - 6, 14, RAMP['dark'][1], .9, 1, 1, True); s.ring(h[0], h[1] - 6, 11, RAMP['dark'][2], .5, 1, 1, True)
