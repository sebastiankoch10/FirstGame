"""Strahl: a straight line hits everything on it."""
import math
from kit import RAMP, C, WHITE, INK, SQ, seg, mid, up, wavy, fan, Scene
from board import form, opt, built

form('strahl', 3, 'Strahl', 'Eine gerade Linie trifft alles, was auf ihr steht.')
HERO = (34, 106); HAND = (44, 98); END = (228, 58)
def on(t, dy=0): return (HAND[0] + (END[0] - HAND[0]) * t, HAND[1] + (END[1] - HAND[1]) * t + 7 + dy)
LINE = [on(.3), on(.5), on(.68), on(.88)]
SIDE = [(110, 40), (180, 116), (128, 128), (210, 104)]


# ---------------- ohne Element ----------------
@opt('strahl', 'steel', 'A', 'Stahllanze', 'Eine Lanze aus Stahl stößt in einem Augenblick durch die ganze Linie und trifft jeden darauf.')
def _(s):
    s.hero(*HERO); s.foes(SIDE); s.foes(LINE); s.beam(HAND, END, 2, 'steel')
    for f in LINE: s.spark(f[0], f[1] - 7, 'steel', 4)


@opt('strahl', 'steel', 'B', 'Sägeblatt', 'Ein Sägeblatt läuft die Linie entlang bis ans Ende und wieder zurück. Wer auf der Linie stehen bleibt, wird mehrmals getroffen.')
def _(s):
    s.hero(*HERO); s.foes(SIDE); s.foes(LINE); s.line([HAND, END], RAMP['steel'][3], .8, 2); p = mid(HAND, END, .58)
    s.trail(seg(HAND, p, 16), 'steel', 2, 2); s.saw(p[0], p[1], 8)
    s.arrow(seg((p[0] + 10, p[1] - 12), (END[0] - 4, END[1] - 10), 6), WHITE, .8); s.arrow(seg((END[0] - 8, END[1] + 14), (p[0] + 6, p[1] + 14), 6), C(255, 220, 140), .8)
    for f in LINE[:2]: s.spark(f[0], f[1] - 7, 'steel', 4)
    s.num(190, 44, 1); s.num(196, 92, 2)


@opt('strahl', 'steel', 'C', 'Klingenkreuz', 'Zwei Linien kreuzen sich im Ziel. Der Gegner in der Mitte wird doppelt getroffen, alle auf den beiden Linien einmal.')
def _(s):
    t = (150, 84); s.hero(*HERO); c = up(t, 9)
    s.beam((44, 32), (236, 128), 2, 'steel', .9); s.beam((44, 136), (236, 24), 2, 'steel', .9)
    s.foes([(96, 54), (200, 110), (98, 116), (202, 50)]); s.foe(*t, big=True); s.spark(c[0], c[1], 'steel', 8)
    s.foes([(150, 30), (150, 136)])


# ---------------- Feuer ----------------
@opt('strahl', 'fire', 'A', 'Flammenpeitsche', 'Eine Peitsche aus Feuer schlägt über die Linie. Wo sie den Boden trifft, bleibt ein brennender Streifen liegen.')
def _(s):
    s.hero(*HERO)
    for p in seg((70, 100), (216, 70), 9): s.fire_ground(p[0], p[1], 8, n=2, a=.8)
    whip = Scene.bez(HAND, (120, 10), (222, 66), 26); s.line(whip, RAMP['fire'][3], .8, 3, True); s.line(whip, RAMP['fire'][1], 1, 2); s.line(whip[12:], RAMP['fire'][0], 1)
    s.spark(222, 66, 'fire', 6); s.foes(LINE, 'b'); s.foes(SIDE)


@opt('strahl', 'fire', 'B', 'Schmelzstrahl', 'Ein Dauerstrahl, der langsam weiterschwenkt. Je länger ein Gegner im Strahl steht, desto heißer wird es für ihn.')
def _(s):
    s.hero(*HERO); e0 = (226, 110); s.dash([HAND, e0], RAMP['fire'][3], .8, 3, 3)
    s.arrow(Scene.bez((200, 106), (214, 88), (212, 70), 8), WHITE, .85)
    s.foes([(120, 104), (176, 108)], 'b'); s.beam(HAND, END, 4, 'fire'); s.foes(LINE, 'b'); s.foes([(110, 40), (190, 30)])
    for f in LINE[2:]: s.glow(f[0], f[1] - 6, 14, RAMP['fire'][1], .6)


@opt('strahl', 'fire', 'C', 'Brandschneise', 'Der Strahl reißt eine Schneise in den Boden. Aus ihr schießt eine Flammenwand hoch und bleibt einige Sekunden als Sperre stehen.')
def _(s):
    s.hero(*HERO); a, b = (80, 96), (220, 66)
    s.line([a, b], INK, .9, 3); s.line([a, b], RAMP['fire'][3], 1)
    s.foes([(120, 60), (160, 46), (200, 40)])
    for k, p in enumerate(seg(a, b, 22)): s.flame(p[0], p[1] + 1, 15 + (k * 7) % 9, glow=False)
    for p in seg(a, b, 6): s.glow(p[0], p[1] - 8, 22, RAMP['fire'][2], .35)
    s.foes([(130, 122), (190, 112)]); s.arrow([(128, 62), (132, 70), (136, 78)], WHITE, .7, 3); s.line([(132, 80), (142, 80)], WHITE, .8); s.line([(134, 76), (140, 84)], WHITE, .8)


# ---------------- Eis (gebaut) ----------------
@built('strahl', 'ice', 'Frostlanze', 'Eine Eislanze durchbohrt die Linie. Verlangsamte und Gefrorene nehmen doppelten Schaden.')
def _(s):
    s.hero(*HERO); s.foes(LINE, 's'); s.beam(HAND, END, 3, 'ice')
    for p in seg(HAND, END, 8)[1:]: s.shard(p[0], p[1] + 4, 6, 2)


# ---------------- Blitz ----------------
@opt('strahl', 'bolt', 'A', 'Donnerlanze', 'Ein Blitz in gerader Linie, sofort da. Jeder auf der Linie ist einen Moment betäubt.')
def _(s):
    s.hero(*HERO); s.foes(SIDE); s.foes(LINE, 'z'); s.bolt(HAND, END, 'bolt', 3, 2, 4)


@opt('strahl', 'bolt', 'B', 'Lichtbogen', 'Du setzt einen Pfahl ins Ziel. Zwischen dir und dem Pfahl steht drei Sekunden ein Blitzbogen: Läufst du, fegt er über die Gegner.')
def _(s):
    pole = (196, 60); h0 = (60, 62); h1 = (54, 114)
    s.hero(*h0, a=.35); s.dash([(h0[0] + 8, h0[1] - 8), up(pole, 14)], RAMP['bolt'][3], .8, 3, 3)
    s.arrow([(h0[0] - 8, h0[1] + 4), (h0[0] - 12, h0[1] + 24), (h1[0] - 8, h1[1] - 14)], WHITE, .85)
    s.foes([(110, 76), (140, 86), (168, 78)], 'z'); s.foes([(120, 124), (210, 118)])
    s.bolt((h1[0] + 8, h1[1] - 8), up(pole, 14), 'bolt', 5, 2, 2); s.hero(*h1)
    s.line([pole, up(pole, 16)], RAMP['steel'][3], 1, 3); s.line([pole, up(pole, 16)], RAMP['steel'][1], 1); s.orb(pole[0], pole[1] - 17, 3, 'bolt')


@opt('strahl', 'bolt', 'C', 'Blitzschneise', 'Erst eine dünne Linie über das ganze Bild als Vorwarnung, eine Sekunde später ein gewaltiger Schlag entlang dieser Linie.')
def _(s):
    s.hero(*HERO); a = (HAND[0], HAND[1]); e = (250, 54)
    s.foes([(96, 100), (132, 92), (170, 82), (206, 74)], 'z'); s.foes(SIDE)
    s.line([a, e], RAMP['bolt'][3], .7, 9, True); s.bolt(a, e, 'bolt', 4, 4, 6); s.bolt(a, e, 'bolt', 6, 1, 3)
    for r in (8, 13): s.ring(HERO[0], HERO[1] - 6, r, RAMP['bolt'][1], .7, 1, 1, True)


# ---------------- Wind ----------------
@opt('strahl', 'wind', 'A', 'Windgasse', 'Der Wind schneidet eine Gasse in die Horde. Alle auf der Linie werden zur Seite gestoßen, und du hast freie Bahn.')
def _(s):
    s.hero(*HERO)
    for off in (-5, 0, 5): s.glowline([(HAND[0], HAND[1] + off), (END[0], END[1] + off)], 'wind', 1, .55)
    for t in (.3, .5, .7, .9):
        p = on(t); u = (p[0] - 8, p[1] - 30); d = (p[0] + 8, p[1] + 26)
        s.foe(p[0], p[1], 'g'); q = u if int(t * 10) % 4 == 3 else d
        s.arrow([up(p), mid(up(p), up(q)), up(q)], WHITE, .7, 3); s.foe(*q); s.knock(q[0], q[1], -90 if q is u else 90, 6)


@opt('strahl', 'wind', 'B', 'Sturmkanal', 'Ein Kanal aus Wind bläst alles, was darin steht, bis an sein Ende. Dort landen die Gegner auf einem Haufen.')
def _(s):
    s.hero(*HERO)
    a0, a1, b0, b1 = (HAND[0], HAND[1] - 10), (END[0] - 20, END[1] - 10), (HAND[0], HAND[1] + 10), (END[0] - 20, END[1] + 10)
    s.poly([a0, a1, b1, b0], RAMP['wind'][3], .18, True); s.glowline([a0, a1], 'wind', 1, .7); s.glowline([b0, b1], 'wind', 1, .7)
    for k in range(7):
        p = on(.12 + k * .1, -7 + (k % 3 - 1) * 5); s.line([p, (p[0] + 14, p[1] - 3)], RAMP['wind'][0], .7, 1, True)
    for t in (.28, .46): p = on(t); s.foe(p[0], p[1], 'g'); s.arrow([(p[0] + 6, p[1] - 8), (p[0] + 20, p[1] - 11), (p[0] + 34, p[1] - 14)], WHITE, .7, 3)
    e = on(.86); s.foes([(e[0] - 6, e[1] - 2), (e[0] + 6, e[1] - 6), (e[0] + 2, e[1] + 6), (e[0] + 14, e[1] + 2)]); s.spark(e[0] + 4, e[1] - 14, 'wind', 5)
    s.foes([(120, 40), (150, 128)])


@opt('strahl', 'wind', 'C', 'Schnittwind', 'Zehn dünne Windschnitte jagen dicht hintereinander über die Linie: viele kleine, schnelle Treffer statt eines großen.')
def _(s):
    s.hero(*HERO); s.foes(SIDE); s.foes(LINE); ang = math.degrees(math.atan2(END[1] - HAND[1], END[0] - HAND[0]))
    s.line([HAND, END], RAMP['wind'][3], .5, 5, True)
    for k in range(10): p = mid(HAND, END, .1 + k * .09); s.crescent(p[0] + 4, p[1], 7, ang, 'wind', 1, 1, 130)
    for f in LINE: s.spark(f[0] - 3, f[1] - 9, 'wind', 3); s.spark(f[0] + 3, f[1] - 5, 'wind', 3)


# ---------------- Erde ----------------
@opt('strahl', 'earth', 'A', 'Felsgrat', 'Ein Grat aus Steinspitzen bricht nacheinander entlang der Linie auf, vom Helden weg. Wer darauf steht, taumelt.')
def _(s):
    s.hero(*HERO); a, b = (62, 104), (224, 70); s.crack(seg(a, b, 12), 'earth', 2)
    P = seg(a, b, 15)
    for k, p in enumerate(P[:11]): s.spike(p[0], p[1] + 2, 9 + min(k, 6) * 2 + (k % 2) * 3, 3.5, 'earth', (k % 3 - 1) * 2)
    for p in P[11:14]: s.spike(p[0], p[1] + 2, 4, 2)
    s.foes([LINE[0], LINE[1]], 'z'); s.foes(LINE[2:]); s.foes(SIDE); s.arrow([(P[11][0], P[11][1] - 14), (P[13][0], P[13][1] - 14), (P[15][0], P[15][1] - 14)], WHITE, .7)


@opt('strahl', 'earth', 'B', 'Erdspalte', 'Der Boden reißt entlang der Linie auf. Normale Gegner stürzen hinein; dann schließt sich die Spalte mit einem schweren Schlag.')
def _(s):
    s.hero(*HERO); a, b = (64, 104), (226, 68); P = seg(a, b, 12)
    top = [(p[0], p[1] - 7 - 3 * math.sin(k * 1.3)) for k, p in enumerate(P)]; bot = [(p[0], p[1] + 5 + 3 * math.sin(k * 1.7)) for k, p in enumerate(P)]
    s.poly(top + bot[::-1], INK, 1); s.line(top, RAMP['earth'][1], .9); s.line(bot, RAMP['earth'][3], 1, 2)
    for t in (.34, .6, .82):
        p = mid(a, b, t); s.sprite(__import__('kit').FOE[:6], p[0] + 1, p[1] - 1)
    s.foes(SIDE)
    for p in (P[3], P[9]):
        s.arrow([(p[0], p[1] - 22), (p[0], p[1] - 12)], WHITE, .8, 3); s.arrow([(p[0], p[1] + 22), (p[0], p[1] + 12)], WHITE, .8, 3)


@opt('strahl', 'earth', 'C', 'Fallmauer', 'Eine Mauer wächst entlang der Linie und sperrt die Gegner aus. Nach einigen Sekunden kippt sie um und erschlägt, was davor steht.')
def _(s):
    s.hero(*HERO); a, b = (84, 112), (214, 78)
    s.poly([a, b, (b[0] - 10, b[1] - 34), (a[0] - 10, a[1] - 34)], INK, .35)
    F = [(110, 66), (150, 54), (184, 44)]; s.foes(F); s.wall(a, b, 20, 'earth', 9)
    for f in F: s.arrow([(f[0] + 2, f[1] + 2), (f[0] + 5, f[1] + 10)], WHITE, .6, 3)
    s.arrow(Scene.bez((150, 70), (128, 60), (126, 44), 8), C(255, 220, 140), .9); s.num(182, 98, 1); s.num(118, 36, 2)


# ---------------- Licht ----------------
@opt('strahl', 'light', 'A', 'Sonnenspeer', 'Ein dünner, schneller Lichtspeer. Jeder auf der Linie ist markiert und bekommt kurz darauf seinen Lichtschlag von oben.')
def _(s):
    s.hero(*HERO); s.foes(SIDE); s.foes(LINE, 'm'); s.beam(HAND, END, 1, 'light')
    s.pillar(LINE[0][0], LINE[0][1], 5, 'light', 0, .9); s.pillar(LINE[1][0], LINE[1][1], 4, 'light', 0, .55); s.num(LINE[0][0] + 14, 16, 2); s.num(72, 78, 1)


@opt('strahl', 'light', 'B', 'Himmelsschneise', 'Eine Linie am Boden leuchtet auf. Dann fallen Lichtsäulen der Reihe nach entlang dieser Linie, wie Dominosteine.')
def _(s):
    s.hero(*HERO); a, b = (66, 104), (226, 68); P = seg(a, b, 8)
    s.line([a, b], RAMP['light'][2], .7, 5, True); s.line([a, b], RAMP['light'][0], .8)
    for p in P: s.sigil(p[0], p[1], 7, 'light', .7)
    s.foes([LINE[0], LINE[1]], 'm'); s.foes(LINE[2:]); s.foes(SIDE)
    for k, al in ((1, .35), (2, .6), (3, .95)): s.pillar(P[k][0], P[k][1], 6, 'light', 0, al)
    s.arrow([(P[4][0], P[4][1] - 30), (P[5][0], P[5][1] - 30), (P[6][0], P[6][1] - 30)], WHITE, .8); s.num(P[1][0], 14, 1); s.num(P[2][0], 14, 2); s.num(P[3][0], 14, 3)


@opt('strahl', 'light', 'C', 'Spiegelstrahl', 'Der Strahl wird am Bildrand gespiegelt und kommt in neuem Winkel zurück, zweimal. So zieht er im Zickzack durch die ganze Horde.')
def _(s):
    s.hero(*HERO); P = [HAND, (236, 62), (130, 2), (20, 60)]
    P = [HAND, (238, 70), (150, 6), (60, 148)]
    for i in range(3): s.beam(P[i], P[i + 1], 2 if i == 0 else 1, 'light', 1 - i * .22)
    for p in P[1:3]: s.spark(p[0], p[1], 'light', 7)
    s.foes([on(.4), on(.72), (196, 46), (170, 28), (120, 60), (94, 104)], 'm'); s.num(232, 50, 1); s.num(160, 18, 2)


# ---------------- Dunkelheit ----------------
@opt('strahl', 'dark', 'A', 'Seelenfaden', 'Ein Faden bindet sich an einen Gegner und saugt ihm Leben ab, bis er stirbt. Dann springt der Faden zum nächsten.')
def _(s):
    t = (176, 78); n = (214, 112); s.hero(*HERO); s.heal(HERO[0], HERO[1] - 4, 4)
    w = wavy(HAND, up(t, 9), 4, 3, 30); s.line(w, RAMP['dark'][3], .9, 3, True); s.line(w, RAMP['dark'][1], .9)
    for p in w[4:28:5]: s.px(p[0] - 1, p[1] - 1, C(255, 120, 130), 1, 2, True); s.glow(p[0], p[1], 5, C(255, 80, 100), .5)
    s.foe(*t, 'c', big=True); s.foe(*n); s.foes([(120, 124), (110, 46), (214, 46)])
    s.arrow(Scene.bez(up(t, 14), (204, 70), up(n, 10), 10), RAMP['dark'][1], .8); s.arrow([(120, 80), (100, 84), (82, 88)], C(255, 150, 160), .8, 3)


@opt('strahl', 'dark', 'B', 'Nachtriss', 'Ein Riss in der Welt bleibt als schwarze Linie stehen. Wer ihn überquert, ist verflucht. Am Ende zieht er sich zu und saugt alle Nahen heran.')
def _(s):
    s.hero(*HERO); a, b = (70, 100), (224, 66); P = seg(a, b, 14)
    top = [(p[0], p[1] - 3 - (k % 2) * 3) for k, p in enumerate(P)]; bot = [(p[0], p[1] + 3 + ((k + 1) % 2) * 3) for k, p in enumerate(P)]
    for p in P[::2]: s.glow(p[0], p[1], 16, RAMP['dark'][3], .9)
    s.poly(top + bot[::-1], INK, 1); s.line(top + bot[::-1] + [top[0]], RAMP['dark'][1], .9)
    F = [(104, 56), (150, 44), (196, 36), (120, 128), (168, 118), (212, 104)]
    for f in F:
        q = min(P, key=lambda p: (p[0] - f[0]) ** 2 + (p[1] - f[1]) ** 2); s.foe(*f); s.arrow([up(f), mid(up(f), q, .5), mid(up(f), q, .8)], RAMP['dark'][1], .8, 3)
    s.foes([on(.42, -2), on(.74, 2)], 'c')


@opt('strahl', 'dark', 'C', 'Schnitter', 'Eine Sense fährt über die Linie. Schwache normale Gegner sterben sofort, die anderen sind verflucht. Jede Seele heilt dich.')
def _(s):
    s.hero(*HERO); s.heal(HERO[0], HERO[1] - 4, 5); s.foes(SIDE)
    s.line([HAND, END], RAMP['dark'][3], .9, 5, True); s.line([HAND, END], RAMP['dark'][1], .8)
    c = on(.96, -8); arc = [(c[0] + math.cos(math.radians(a)) * 16 - 10, c[1] + math.sin(math.radians(a)) * 20) for a in range(-70, 71, 14)]
    s.line(arc, INK, 1, 4); s.line(arc, RAMP['dark'][0], 1, 2)
    s.foes([LINE[0], LINE[2]], 'd'); s.foe(LINE[1][0], LINE[1][1], 'c', big=True); s.foe(LINE[3][0] - 8, LINE[3][1] + 4, 'd')
    for f in (LINE[0], LINE[2]):
        back = Scene.bez(up(f, 16), (mid(f, HERO)[0], mid(f, HERO)[1] - 30), up(HERO, 10), 12); s.soul(f[0], f[1] - 18); s.arrow(back[3:9], RAMP['dark'][1], .7, 3)
