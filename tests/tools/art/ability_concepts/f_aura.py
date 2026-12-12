"""Aura (passive): something surrounds you all the time."""
import math
from kit import RAMP, C, WHITE, INK, SQ, seg, mid, up, wavy, radial, Scene, cast
from board import form, opt, built

form('aura', 11, 'Aura (passiv)', 'Etwas umgibt dich ständig und wirkt von selbst auf alle, die dir nahe kommen. Du löst nichts aus.')
P = (120, 92)
FAR = [(22, 40), (222, 44), (218, 136)]
GREEN = C(140, 255, 150)


# ---------------- ohne Element ----------------
@opt('aura', 'steel', 'A', 'Stahlkreis', 'Wie heute: Ein Ring am Boden um dich trifft jede Sekunde alle Gegner darin.')
def _(s):
    s.disc(P[0], P[1], 48, RAMP['steel'][2], .12, SQ, True); s.ring(P[0], P[1], 48, RAMP['steel'][1], .9, 2)
    F = radial(P, 36, 5, 20); cast(s, [(F, ''), (FAR, '')], P)
    for f in F: s.spark(f[0] - 3, f[1] - 8, 'steel', 3)


@opt('aura', 'steel', 'B', 'Herzschlag', 'Der Kreis ist klein. Alle paar Sekunden schlägt er aber einmal weit aus und trifft auch die Gegner, die weiter weg stehen.')
def _(s):
    s.ring(P[0], P[1], 24, RAMP['steel'][1], .9, 2)
    for r, a in ((44, .35), (58, .6), (70, .95)): s.ring(P[0], P[1], r, RAMP['steel'][0], a, 1, SQ, True)
    for ang in range(0, 360, 60): s.arrow([radial(P, 30, 1, ang)[0], radial(P, 50, 1, ang)[0]], WHITE, .5, 3)
    F = radial(P, 64, 6, 30); cast(s, [(F, '')], P)
    for f in F: s.spark(f[0] - 3, f[1] - 8, 'steel', 3)


@opt('aura', 'steel', 'C', 'Schraubstock', 'Ein großer, schwacher Kreis. Je länger ein Gegner darin bleibt, desto härter trifft er ihn.')
def _(s):
    s.disc(P[0], P[1], 66, RAMP['steel'][2], .1, SQ, True); s.ring(P[0], P[1], 66, RAMP['steel'][2], .7, 1)
    F = [(170, 84), (84, 70), (150, 118)]; cast(s, [(F, ''), ([(228, 36)], '')], P)
    for k, f in enumerate(F):
        for j in range(k + 1): s.spark(f[0] - 6 + j * 6, f[1] - 9 - j * 2, 'steel', 2 + k)
        s.num(f[0] + 14, f[1] - 18, k + 1)


# ---------------- Feuer ----------------
@opt('aura', 'fire', 'A', 'Flammenmantel', 'Flammen lecken von dir nach außen und zünden alles, was dir nahe kommt.')
def _(s):
    s.disc(P[0], P[1], 40, RAMP['fire'][3], .25, SQ, True); Q = radial(P, 24, 10, 0)
    for q in Q:
        if q[1] <= P[1]: s.flame(q[0], q[1], 9)
    cast(s, [(radial(P, 40, 6, 10), 'b'), (FAR[:2], '')], P)
    for q in Q:
        if q[1] > P[1]: s.flame(q[0], q[1], 9)
    s.glow(P[0], P[1] - 6, 44, RAMP['fire'][2], .35)


@opt('aura', 'fire', 'B', 'Funkenflug', 'Von dir springen ständig Funken ab. Wo sie landen, brennt der Boden kurz: Du ziehst kleine Brandherde hinter dir her.')
def _(s):
    h = (150, 86); T = [(44, 104), (74, 80), (98, 110), (122, 78)]
    for t in T: s.fire_ground(t[0], t[1], 9, n=3)
    for t in T[1:]: s.dash(Scene.lob(up(h, 10), t, 14, 10), RAMP['fire'][2], .6)
    cast(s, [([(78, 76), (102, 106)], 'b'), ([(30, 70), (20, 120), (214, 50)], '')], h)
    s.spray(h[0], h[1] - 10, 12, 8, 14, 'fire'); s.arrow([(h[0] + 14, h[1] - 6), (h[0] + 40, h[1] - 10)], WHITE, .8)


@opt('aura', 'fire', 'C', 'Hitzestau', 'Solange Gegner nahe sind, staut sich Hitze um dich. Ist sie voll, entlädt sie sich in einer Explosion rings um dich.')
def _(s):
    for r, a in ((18, .22), (34, .2), (52, .18)): s.disc(P[0], P[1], r, RAMP['fire'][2], a, SQ, True)
    s.ring(P[0], P[1], 54, RAMP['fire'][0], 1, 2, SQ, True)
    cast(s, [(radial(P, 46, 6, 15), 'b'), (FAR[:1], '')], P)
    for q in radial(P, 52, 8, 0): s.burst(q[0], q[1] - 4, 6, 'fire', smoke=False)


# ---------------- Eis ----------------
@built('aura', 'ice', 'Frosthauch', 'Kälte bremst alle in deinem Kreis; ein Frostpuls stößt sie zurück.')
def _(s):
    s.ice_ground(P[0], P[1], 44, .7); s.ring(P[0], P[1], 44, RAMP['ice'][1], .9, 1, SQ, True); cast(s, [(radial(P, 34, 5, 20), 's')], P)


# ---------------- Blitz ----------------
@opt('aura', 'bolt', 'A', 'Elmsfeuer', 'Um dich knistert es. Immer wieder springt ein Funke auf einen Gegner in deiner Nähe und von dort zum nächsten.')
def _(s):
    F = [(160, 78), (190, 104), (168, 126)]; s.spray(P[0], P[1] - 8, 16, 12, 16, 'bolt')
    cast(s, [(F, 'z'), ([(70, 70), (60, 120), (222, 50)], '')], P); pts = [up(P, 10)] + [up(f) for f in F]
    for i in range(3): s.bolt(pts[i], pts[i + 1], 'bolt', 5, 1, 0)
    s.glow(P[0], P[1] - 8, 20, RAMP['bolt'][2], .5)


@opt('aura', 'bolt', 'B', 'Statik', 'Laufen lädt dich auf. Bleibst du stehen, entlädt sich alles auf einmal in die Gegner um dich.')
def _(s):
    path = wavy((14, 126), (P[0] - 8, P[1] - 2), 6, 2, 24); s.dash(path, RAMP['bolt'][1], .7); s.trail(path[8:], 'bolt', 2, 3)
    F = radial(P, 42, 5, 40); cast(s, [(F, 'z')], P)
    for f in F: s.bolt(up(P, 9), up(f), 'bolt', 5, 1, 0)
    s.glow(P[0], P[1] - 8, 26, RAMP['bolt'][1], .6); s.num(40, 104, 1); s.num(P[0] + 4, P[1] - 32, 2)


@opt('aura', 'bolt', 'C', 'Störfeld', 'Ein Feld um dich lässt die Gegner darin zucken: Reihum wird einer nach dem anderen kurz betäubt und kommt nicht an dich heran.')
def _(s):
    s.disc(P[0], P[1], 52, RAMP['bolt'][3], .22, SQ, True); ring = radial(P, 52, 28, 0)
    for i in range(0, 28, 2): s.bolt(ring[i], ring[(i + 1) % 28], 'bolt', 2, 1, 0, .8)
    F = radial(P, 36, 6, 10); cast(s, [(F[::2], 'z'), (F[1::2], ''), (FAR[:2], '')], P)


# ---------------- Wind ----------------
@opt('aura', 'wind', 'A', 'Windmantel', 'Ein Ring aus Wind drückt jeden, der hineinläuft, wieder hinaus. Nahkämpfer kommen kaum an dich heran.')
def _(s):
    for k in range(3): s.swirl(P[0], P[1], 40, 'wind', 1.1, .8, SQ, 40, 1, k * 2.1)
    s.ring(P[0], P[1], 42, RAMP['wind'][1], .8, 1, SQ, True); F = radial(P, 58, 6, 0); cast(s, [(F, '')], P)
    for k, f in enumerate(F): s.knock(f[0], f[1], k * 60, 8)


@opt('aura', 'wind', 'B', 'Windstille', 'Um dich ist es still. Weiter außen kreist ein Ring aus Sturm, der jeden schneidet, der hindurch will.')
def _(s):
    s.disc(P[0], P[1], 30, RAMP['wind'][3], .12, SQ, True)
    for r in (52, 58, 64): s.ring(P[0], P[1], r, RAMP['wind'][2], .5, 1, SQ, True)
    for q, ang in zip(radial(P, 58, 8, 10), range(100, 460, 45)): s.crescent(q[0], q[1], 7, ang, 'wind')
    F = radial(P, 58, 4, 55); cast(s, [(F, ''), ([(16, 36), (228, 30)], '')], P)
    for f in F: s.spark(f[0] - 3, f[1] - 8, 'wind', 3)
    s.arrow(Scene.circ(P[0], P[1], 44, 8, 200, 260), WHITE, .6)


@opt('aura', 'wind', 'C', 'Windspiel', 'Drei kleine Wirbel kreisen um dich. Wer in einen gerät, wird ein Stück im Kreis mitgetragen und woanders fallen gelassen.')
def _(s):
    s.dash(Scene.circ(P[0], P[1], 44, 36), RAMP['wind'][2], .5); T = radial(P, 44, 3, 20)
    cast(s, [([(70, 60), (206, 70), (166, 134)], '')], P)
    for t in T: s.tornado(t[0], t[1] + 4, 22, 8)
    t = T[0]; s.foe(t[0], t[1] - 12); s.arrow(Scene.circ(P[0], P[1], 54, 6, 30, 84), WHITE, .7)


# ---------------- Erde ----------------
@opt('aura', 'earth', 'A', 'Erdpuls', 'Alle paar Sekunden kommt ein schwerer Stoß aus dem Boden. Der Kreis zeigt vorher, wo; alle darin taumeln.')
def _(s):
    s.dash(Scene.circ(P[0], P[1], 48, 40), RAMP['earth'][1], .9, 3, 2)
    for ang in range(0, 360, 45): s.crack(seg(radial(P, 14, 1, ang)[0], radial(P, 44, 1, ang)[0], 3), 'earth', 1)
    Q = radial(P, 30, 6, 0)
    for q in Q:
        if q[1] <= P[1]: s.spike(q[0], q[1], 8, 2)
    cast(s, [(radial(P, 38, 5, 30), 'z'), (FAR[:2], '')], P)
    for q in Q:
        if q[1] > P[1]: s.spike(q[0], q[1], 8, 2)


@opt('aura', 'earth', 'B', 'Erdenschwere', 'In deinem Kreis wird der Boden schwer. Gegner waten wie durch Schlamm: je näher bei dir, desto langsamer.')
def _(s):
    s.disc(P[0], P[1], 62, RAMP['earth'][3], .35, SQ); s.disc(P[0], P[1], 36, RAMP['earth'][3], .45, SQ); s.ring(P[0], P[1], 62, RAMP['earth'][2], .6)
    a, b, c = (214, 60), (178, 100), (148, 86)
    s.foe(*a); s.arrow([(a[0] - 10, a[1] - 4), (a[0] - 34, a[1] + 6)], WHITE, .8)
    s.sunk(c[0], c[1] - 4, 6); s.arrow([(c[0] - 9, c[1] - 8), (c[0] - 14, c[1] - 8)], WHITE, .8, 2); s.sunk(86, 96, 6)
    s.hero(*P); s.foe(*b, 's'); s.arrow([(b[0] - 10, b[1] - 6), (b[0] - 22, b[1] - 8)], WHITE, .8, 3); s.foe(60, 124, 's')


@opt('aura', 'earth', 'C', 'Grenzsteine', 'Vier Steine stehen im Kreis um dich und wandern mit dir. Sie versperren den Weg, und wer gegen sie gedrückt wird, taumelt.')
def _(s):
    R4 = radial(P, 38, 4, 45); s.dash(Scene.circ(P[0], P[1], 38, 32), RAMP['earth'][2], .5)
    for q in R4[2:]: s.rock(q[0], q[1], 8)
    cast(s, [([(178, 114)], 'z'), ([(60, 58), (188, 58), (56, 122)], '')], P)
    for q in R4[:2]: s.rock(q[0], q[1], 8)


# ---------------- Licht ----------------
@opt('aura', 'light', 'A', 'Heiligenschein', 'Alles in deinem Kreis wird markiert. Auf Markierte fällt kurz darauf ein Lichtschlag, und jeder Schlag heilt dich ein wenig.')
def _(s):
    s.disc(P[0], P[1], 48, RAMP['light'][2], .14, SQ, True); s.ring(P[0], P[1], 48, RAMP['light'][1], .9, 1, SQ, True)
    F = radial(P, 36, 5, 25); cast(s, [(F, 'm'), (FAR[:2], '')], P)
    s.pillar(F[0][0], F[0][1], 4, 'light', 0, .9); s.ring(P[0], P[1] - 24, 7, RAMP['light'][0], 1, 1, .4, True); s.heal(P[0], P[1] - 4, 5)


@opt('aura', 'light', 'B', 'Himmelsauge', 'Ein Auge aus Licht schwebt über dir und blickt auf den stärksten Gegner in der Nähe. Sein Blick brennt, solange der Gegner in deinem Kreis bleibt.')
def _(s):
    s.ring(P[0], P[1], 62, RAMP['light'][2], .5, 1, SQ, True); e = (P[0], P[1] - 46); t = (178, 98)
    cast(s, [([(70, 70), (84, 120), (150, 126)], '')], P); s.foe(*t, 'm', big=True); s.beam(e, up(t, 8), 2, 'light')
    s.disc(e[0], e[1], 10, RAMP['light'][2], .5, .5, True); s.ring(e[0], e[1], 10, RAMP['light'][1], 1, 1, .5, True)
    s.disc(e[0] + 3, e[1] + 1, 3, RAMP['light'][0], 1, 1); s.px(e[0] + 3, e[1] + 1, INK, 1, 1); s.glow(e[0], e[1], 18, RAMP['light'][2], .5)


@opt('aura', 'light', 'C', 'Gnadenkreis', 'Solange Gegner in deinem Kreis stehen, heilst du langsam. Je mehr Gegner, desto mehr Heilung.')
def _(s):
    s.disc(P[0], P[1], 48, C(60, 200, 100), .16, SQ, True); s.ring(P[0], P[1], 48, C(170, 255, 180), .9, 1, SQ, True); F = radial(P, 36, 6, 0)
    for f in F: s.line(seg(up(f, 6), up(P, 8), 6), GREEN, .5, 1, True)
    cast(s, [(F, ''), (FAR[:1], '')], P); s.heal(P[0], P[1] - 2, 9)


# ---------------- Dunkelheit ----------------
@opt('aura', 'dark', 'A', 'Seelenzehrer', 'Der Kreis zehrt an allen, die darin stehen, und gibt dir ihr Leben.')
def _(s):
    s.disc(P[0], P[1], 48, RAMP['dark'][3], .4, SQ); s.ring(P[0], P[1], 48, RAMP['dark'][2], .8, 1, SQ, True); F = radial(P, 36, 5, 15)
    for f in F:
        w = wavy(up(f, 6), up(P, 8), 3, 1.5, 12); s.line(w, RAMP['dark'][2], .7, 1, True)
        for q in w[3:10:3]: s.px(q[0], q[1], C(255, 120, 130), 1, 1, True)
    cast(s, [(F, 'c'), (FAR[:2], '')], P); s.heal(P[0], P[1] - 4, 4)


@opt('aura', 'dark', 'B', 'Totenkranz', 'Wer in deinem Kreis stirbt, lässt seine Seele bei dir. Die Seelen kreisen um dich, und jede macht den Kreis stärker.')
def _(s):
    s.disc(P[0], P[1], 46, RAMP['dark'][3], .25, SQ); s.ring(P[0], P[1], 46, RAMP['dark'][2], .8, 1, SQ, True); d = (164, 106)
    cast(s, [([d], 'd'), ([(80, 76), (150, 66), (214, 60)], '')], P); s.dash(Scene.circ(P[0], P[1] - 8, 22, 24, 0, 360, .7), RAMP['dark'][1], .4)
    for q in radial((P[0], P[1] - 8), 22, 5, 40, .7): s.soul(q[0], q[1])
    s.soul(d[0] - 8, d[1] - 18); s.arrow([(d[0] - 12, d[1] - 20), (P[0] + 28, P[1] - 12)], RAMP['dark'][1], .8, 3); s.num(d[0] + 12, d[1] - 26, '+1')


@opt('aura', 'dark', 'C', 'Grauen', 'Schwache Gegner, die dir zu nahe kommen, packt die Angst: Sie drehen um und fliehen ein Stück. Fliehende nehmen mehr Schaden.')
def _(s):
    s.disc(P[0], P[1], 44, RAMP['dark'][3], .4, SQ); s.ring(P[0], P[1], 44, RAMP['dark'][1], .7, 1, SQ, True); F = radial(P, 52, 4, 20); b = (200, 56)
    cast(s, [(F, 'c')], P); s.foe(*b, big=True); s.arrow([(b[0] - 14, b[1] - 4), (b[0] - 30, b[1] + 4)], WHITE, .6, 3)
    for k, f in enumerate(F):
        ang = math.radians(20 + 90 * k); s.arrow([(f[0] + math.cos(ang) * 10, f[1] - 6 + math.sin(ang) * 6), (f[0] + math.cos(ang) * 26, f[1] - 6 + math.sin(ang) * 15)], WHITE, .8, 3)
