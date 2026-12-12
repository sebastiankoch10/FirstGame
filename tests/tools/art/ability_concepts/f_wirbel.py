"""Wirbel: something turns and hits many times."""
import math
from kit import RAMP, C, WHITE, INK, SQ, seg, mid, up, wavy, fan, radial, Scene
from board import form, opt, built

form('wirbel', 8, 'Wirbel', 'Etwas dreht sich und trifft dabei viele Male.')
HERO = (30, 118); c = (150, 90); Q = .62
RING = [(116, 78), (150, 62), (184, 78), (184, 104), (150, 118), (116, 104)]
def cp(r, ang, o=c): return (o[0] + math.cos(math.radians(ang)) * r, o[1] + math.sin(math.radians(ang)) * r * Q)
def turn(s, o, r, a0=200, span=70, col=WHITE): s.arrow([cp(r, a0 + t, o) for t in range(0, span, 8)], col, .85)


# ---------------- ohne Element ----------------
@opt('wirbel', 'steel', 'A', 'Klingenkreisel', 'Ein Kreisel aus Klingen tanzt einige Sekunden am Ziel und trifft alles, was ihm nahe kommt, viele Male.')
def _(s):
    s.hero(*HERO); s.swirl(c[0], c[1], 30, 'steel', 2, .5, Q); s.ring(c[0], c[1], 30, RAMP['steel'][2], .6, 1, Q)
    for ang in range(0, 360, 60): p = cp(30, ang); s.blade(p[0], p[1] - 5, ang + 90, 6)
    s.foes(RING[::2] + [RING[4]]); turn(s, c, 44)
    for f in RING[::2]: s.spark(f[0], f[1] - 6, 'steel', 3)
    s.foes([(222, 60), (218, 124)])


@opt('wirbel', 'steel', 'B', 'Wanderkreisel', 'Der Kreisel bleibt nicht stehen: Er prallt von Gegner zu Gegner und zieht so seine Bahn quer durch die Horde.')
def _(s):
    s.hero(*HERO); P = [(96, 104), (136, 66), (176, 100), (208, 62)]; s.foes(P)
    path = [up(HERO, 8)] + [up(p) for p in P]; s.line(path[:3], RAMP['steel'][3], .8); k = mid(path[2], path[3], .5)
    s.trail(seg(path[2], k, 8), 'steel', 2, 2); s.swirl(k[0], k[1], 12, 'steel', 1.6, 1, .8)
    for ang in range(0, 360, 90): p = (k[0] + math.cos(math.radians(ang)) * 11, k[1] + math.sin(math.radians(ang)) * 8); s.blade(p[0], p[1], ang + 90, 4)
    s.arrow(seg(mid(path[2], path[3], .7), path[3], 4) + seg(path[3], path[4], 6)[1:]); s.spark(path[1][0], path[1][1], 'steel', 4); s.spark(path[2][0], path[2][1], 'steel', 4)


@opt('wirbel', 'steel', 'C', 'Bola', 'Zwei Eisenkugeln an einer Kette wirbeln umeinander und fliegen dabei geradeaus durch die Horde. Breit, schwer, ein einziger Durchgang.')
def _(s):
    s.hero(*HERO); a, b = (60, 106), (226, 70); s.line([a, b], RAMP['steel'][3], .5)
    for t, ang, al in ((.28, 60, .35), (.6, 150, 1)):
        m = mid(a, b, t); p = (m[0] + math.cos(math.radians(ang)) * 20, m[1] + math.sin(math.radians(ang)) * 14); q = (2 * m[0] - p[0], 2 * m[1] - p[1])
        s.chain(seg(p, q, 6), 'steel', al, 2.5); s.orb(p[0], p[1], 5, 'steel', al); s.orb(q[0], q[1], 5, 'steel', al)
        if al == 1: s.ring(m[0], m[1], 22, RAMP['steel'][2], .5, 1, .7)
    s.foes([(112, 96), (124, 70)], 'd'); s.foes([(176, 62), (188, 96), (210, 84)]); s.arrow(seg(mid(a, b, .76), b, 4))


# ---------------- Feuer ----------------
@opt('wirbel', 'fire', 'A', 'Flammenstrudel', 'Ein großer, langsamer Strudel aus Feuer dreht sich am Ziel. Wen seine Arme streifen, der brennt.')
def _(s):
    s.hero(*HERO); s.fire_ground(c[0], c[1], 22, n=4)
    for arm in range(3):
        pts = [cp(8 + t * .5, arm * 120 + t * 2.6) for t in range(0, 100, 5)]
        s.line(pts, RAMP['fire'][3], .7, 4, True); s.line(pts, RAMP['fire'][1], .9, 1, True)
        for p in pts[4::2]: s.flame(p[0], p[1] + 2, 9, glow=False)
    s.foes([cp(54, a) for a in (10, 130, 250)], 'b'); s.foes([(224, 60), (96, 40)]); turn(s, c, 66)


@opt('wirbel', 'fire', 'B', 'Feuerteufel', 'Eine schmale Feuersäule wandert von selbst kreuz und quer durch die Horde und zieht eine brennende Spur hinter sich her.')
def _(s):
    s.hero(*HERO); path = Scene.bez((70, 110), (110, 30), (150, 96), 12) + Scene.bez((150, 96), (176, 130), (196, 84), 8)[1:]
    for p in path[::2]: s.fire_ground(p[0], p[1], 7, n=2, a=.8)
    t = path[-1]; s.tornado(t[0], t[1] + 2, 58, 13, 'fire')
    for k in range(7): s.flame(t[0] + (k % 3 - 1) * 5, t[1] - k * 7, 10, glow=False)
    s.foes([(112, 70), (150, 110)], 'b'); s.foes([(220, 70), (208, 120), (176, 46)]); s.arrow([(t[0] + 12, t[1] - 10), (t[0] + 22, t[1] - 18), (t[0] + 26, t[1] - 30)])


@opt('wirbel', 'fire', 'C', 'Glutrad', 'Ein brennendes Rad rollt geradeaus durch die Gegner. Es überrollt jeden auf seiner Bahn und lässt eine Feuerspur zurück.')
def _(s):
    s.hero(*HERO); y = 102; x = 142
    for p in seg((52, y + 2), (x - 14, y + 2), 8): s.fire_ground(p[0], p[1], 7, n=2, a=.8)
    s.foes([(84, y), (112, y - 2)], 'b'); s.foes([(184, y - 2), (212, y + 2)])
    for r, tone in ((19, 3), (17, 2), (14, 1)): s.ring(x, y - 19, r, RAMP['fire'][tone], 1, 2, 1)
    for ang in range(0, 180, 30): s.line([(x - math.cos(math.radians(ang)) * 16, y - 19 - math.sin(math.radians(ang)) * 16), (x + math.cos(math.radians(ang)) * 16, y - 19 + math.sin(math.radians(ang)) * 16)], RAMP['fire'][2], .9)
    for ang in range(0, 360, 30): s.flame(x + math.cos(math.radians(ang)) * 19, y - 17 + math.sin(math.radians(ang)) * 19, 8, glow=False)
    s.glow(x, y - 19, 40, RAMP['fire'][2], .6); s.arrow([(x + 26, y - 20), (x + 42, y - 20), (x + 58, y - 20)])


# ---------------- Eis ----------------
@opt('wirbel', 'ice', 'A', 'Eisstrudel', 'Eissplitter kreisen am Ziel und bremsen alles darin. Je länger ein Gegner im Strudel bleibt, desto sicherer friert er ein.')
def _(s):
    s.hero(*HERO); s.ice_ground(c[0], c[1], 50, .6)
    for r, n, off in ((46, 12, 0), (30, 8, 20), (15, 5, 40)):
        for k in range(n): p = cp(r, off + k * 360 / n); s.dart(p[0], p[1] - 4, off + k * 360 / n + 100, 4, 1.4)
    s.swirl(c[0], c[1], 48, 'ice', 2.5, .5, Q)
    s.foes([cp(44, 30), cp(44, 200)], 's'); s.foes([cp(16, 120), cp(18, 300)], 'i'); turn(s, c, 62); s.num(c[0] + 58, c[1] - 26, 1); s.num(c[0] + 6, c[1] - 30, 2)


@opt('wirbel', 'ice', 'B', 'Splitterrose', 'Eine Kristallrose dreht sich am Ziel und schießt bei jeder Umdrehung Splitter in Spiralarmen hinaus, weit über die Rose hinaus.')
def _(s):
    s.hero(*HERO)
    for arm in range(4):
        for t in range(1, 8):
            ang = arm * 90 + t * 22; p = cp(12 + t * 11, ang); s.dart(p[0], p[1] - 4, ang + 30, 3 + (t < 4), 1.3, 'ice', 1 - t * .06)
    for ang in range(0, 360, 60): p = cp(8, ang); s.shard(p[0], p[1] + 2, 9, 2.5, 'ice', math.cos(math.radians(ang)) * 4)
    s.shard(c[0], c[1] + 2, 15, 3.5); s.glow(c[0], c[1] - 6, 24, RAMP['ice'][2], .5)
    s.foes([(104, 62), (200, 70), (186, 122), (100, 116)], 's'); turn(s, c, 30, 200, 100)


@opt('wirbel', 'ice', 'C', 'Eiskreisel', 'Ein Kreisel aus Eis gleitet über den Boden und prallt von den Gegnern ab. Wo er war, ist der Boden glatt.')
def _(s):
    s.hero(*HERO); P = [(60, 112), (116, 74), (160, 108), (198, 70)]
    for i in range(2):
        for p in seg(P[i], P[i + 1], 5): s.ice_ground(p[0], p[1] + 2, 8, .7)
    k = mid(P[2], P[3], .45)
    for p in seg(P[2], k, 3): s.ice_ground(p[0], p[1] + 2, 8, .7)
    s.foes([(120, 64), (166, 116)], 's'); s.foe(206, 62)
    s.poly([(k[0] - 9, k[1] - 14), (k[0] + 9, k[1] - 14), (k[0], k[1] + 2)], RAMP['ice'][2]); s.poly([(k[0] - 9, k[1] - 14), (k[0], k[1] - 14), (k[0], k[1] + 2)], RAMP['ice'][1])
    s.disc(k[0], k[1] - 14, 9, RAMP['ice'][0], 1, .4); s.ring(k[0], k[1] - 8, 13, RAMP['ice'][1], .8, 1, .4, True, 200, 340); s.glow(k[0], k[1] - 8, 20, RAMP['ice'][2], .5)
    s.arrow(seg(mid(P[2], P[3], .66), P[3], 4), WHITE, .8)


# ---------------- Blitz ----------------
@opt('wirbel', 'bolt', 'A', 'Gewitterkern', 'Ein Kern aus Blitzen schwebt am Ziel und schießt reihum Zacken auf die Gegner in seiner Nähe.')
def _(s):
    s.hero(*HERO); k = (c[0], c[1] - 26); s.dark(c[0], c[1], 12, .5)
    for f in RING[:5]: s.bolt(k, up(f, 8), 'bolt', 5, 1, 0)
    s.foes(RING[:5], 'z'); s.foe(*RING[5])
    for r in (10, 15): s.ring(k[0], k[1], r, RAMP['bolt'][1], .8, 1, .5, True, 20 * r, 20 * r + 240)
    s.orb(k[0], k[1], 7, 'bolt'); s.foes([(224, 60), (96, 40)])


@opt('wirbel', 'bolt', 'B', 'Dynamo', 'Zwei Pole kreisen um dich, und zwischen ihnen steht ein Balken aus Blitz, der mitten durch dich hindurch geht. Er fegt wie ein Propeller über alles in deiner Nähe.')
def _(s):
    h = (120, 88); s.ring(h[0], h[1], 62, RAMP['bolt'][3], .7, 1, Q, True)
    a, b = cp(62, 200, h), cp(62, 20, h)
    for ang, al in ((170, .3), (185, .5)): s.line([up(cp(62, ang, h), 6), up(cp(62, ang + 180, h), 6)], RAMP['bolt'][2], al, 2, True)
    s.bolt(up(a, 6), up(b, 6), 'bolt', 4, 2, 0); s.foes([cp(40, 30, h), cp(46, 196, h)], 'z'); s.foes([cp(50, 100, h), cp(54, 280, h), cp(90, 150, h), cp(92, 330, h)])
    s.hero(*h); s.orb(a[0], a[1] - 6, 5, 'bolt'); s.orb(b[0], b[1] - 6, 5, 'bolt'); turn(s, h, 76, 30, 50); turn(s, h, 76, 210, 50)


@opt('wirbel', 'bolt', 'C', 'Funkenmühle', 'Die Mühle dreht sich schneller und schneller. Bei vollem Tempo entlädt sie sich in einem großen Schlag in alle ringsum und fängt von vorn an.')
def _(s):
    s.hero(*HERO)
    for r, a in ((12, 1), (20, .7), (28, .45)): s.ring(c[0], c[1] - 8, r, RAMP['bolt'][1], a, 1, .6, True, r * 9, r * 9 + 220)
    s.orb(c[0], c[1] - 8, 6, 'bolt'); s.ring(c[0], c[1], 64, RAMP['bolt'][2], .7, 1, Q, True)
    F = [cp(60, a) for a in (15, 85, 160, 230, 300)]
    for f in F: s.bolt((c[0], c[1] - 8), up(f, 8), 'bolt', 5, 1, 0, .8)
    s.foes(F, 'z'); s.num(c[0] - 26, c[1] - 34, 1); s.num(c[0] + 70, c[1] - 30, 2)


# ---------------- Wind (gebaut) ----------------
@built('wirbel', 'wind', 'Klingenwirbel', 'Der Wind trägt den Wirbel mit dir: Klingen kreisen um den Helden, der Kombo-Abschluss schleudert sie hinaus.', 'Gibt es schon. Bleibt, wie sie ist; keine Auswahl nötig. (Kreist um dich statt am Ziel: Das ist ihre Eigenheit.)')
def _(s):
    h = (120, 84); s.ring(h[0], h[1], 46, RAMP['wind'][2], .6, 1, Q, True)
    for ang in range(0, 360, 60): p = cp(46, ang, h); s.crescent(p[0], p[1] - 5, 7, ang + 90, 'wind')
    s.foes([cp(50, 30, h), cp(52, 210, h)]); s.hero(*h)


# ---------------- Erde ----------------
@opt('wirbel', 'earth', 'A', 'Mahlstein', 'Ein Ring aus schweren Steinen mahlt langsam am Ziel. Wenige, harte Treffer; wer hineingerät, taumelt und kommt kaum wieder heraus.')
def _(s):
    s.hero(*HERO); s.disc(c[0], c[1], 44, INK, .3, Q); s.ring(c[0], c[1], 40, RAMP['earth'][3], .9, 3, Q)
    s.spray(c[0], c[1], 44, 26, 40, 'earth', add=False, tones=(1, 2, 3))
    P = [cp(40, a) for a in range(20, 380, 60)]
    for p in sorted(P, key=lambda q: q[1])[:3]: s.rock(p[0], p[1], 9)
    s.foes([(c[0] - 8, c[1] - 4), (c[0] + 12, c[1] + 6)], 'z')
    for p in sorted(P, key=lambda q: q[1])[3:]: s.rock(p[0], p[1], 9)
    turn(s, c, 58); s.foes([(224, 64), (96, 40)])


@opt('wirbel', 'earth', 'B', 'Erdbohrer', 'Ein Bohrer aus Stein gräbt sich am Ziel in den Boden. Zwei Sekunden später bricht der Boden im weiten Umkreis ein.')
def _(s):
    s.hero(*HERO); s.ring(c[0], c[1], 58, RAMP['earth'][1], .8, 1, Q); s.ring(c[0], c[1], 54, RAMP['earth'][2], .5, 1, Q)
    for ang in range(0, 360, 40): s.crack(seg(cp(10, ang), cp(48 + (ang % 3) * 4, ang), 5), 'earth', 1)
    s.poly([(c[0] - 13, c[1] - 34), (c[0] + 13, c[1] - 34), (c[0], c[1] + 4)], RAMP['earth'][2]); s.poly([(c[0] - 13, c[1] - 34), (c[0], c[1] - 34), (c[0], c[1] + 4)], RAMP['earth'][1])
    for k in range(5): y = c[1] - 30 + k * 7; w = 13 - k * 2.6; s.line([(c[0] - w, y), (c[0] + w, y + 3)], INK, .8)
    s.disc(c[0], c[1] - 34, 13, RAMP['earth'][0], .9, .35); s.spray(c[0], c[1] + 2, 16, 6, 20, 'earth', add=False, tones=(1, 2, 3), big=.5)
    s.foes([cp(40, a) for a in (30, 150, 270)]); s.num(c[0] + 22, c[1] - 40, 1); s.num(c[0] + 66, c[1] - 20, 2)


@opt('wirbel', 'earth', 'C', 'Felsenmonde', 'Drei Felsen kreisen nicht um dich, sondern um den stärksten Gegner. Sie hämmern auf ihn ein und zermahlen alles, was in seiner Nähe steht.')
def _(s):
    s.hero(*HERO); s.ring(c[0], c[1], 38, RAMP['earth'][2], .7, 1, Q)
    P = [cp(38, a) for a in (20, 140, 260)]; back = [p for p in P if p[1] < c[1]]; front = [p for p in P if p[1] >= c[1]]
    for p in back: s.rock(p[0], p[1] - 4, 8)
    s.foe(c[0], c[1] + 2, 'z', big=True); s.foes([cp(40, 80), cp(42, 200)], 'd')
    for p in front: s.rock(p[0], p[1] - 4, 8)
    turn(s, c, 54); s.foes([(222, 64), (96, 44)])


# ---------------- Licht ----------------
@opt('wirbel', 'light', 'A', 'Sonnenrad', 'Ein Rad aus Licht dreht sich am Ziel und markiert alle, die es berührt. Dann zerbricht es, und alle Markierten bekommen zugleich den Schlag von oben.')
def _(s):
    s.hero(*HERO); s.disc(c[0], c[1], 44, RAMP['light'][2], .2, Q, True)
    for r in (44, 30): s.ring(c[0], c[1], r, RAMP['light'][1], .9, 1, Q, True)
    for ang in range(10, 370, 45): s.line([cp(8, ang), cp(44, ang)], RAMP['light'][1], .8, 1, True)
    F = [cp(36, a) for a in (30, 150, 270)] + [cp(20, 200)]; s.foes(F, 'm'); s.pillar(F[0][0], F[0][1], 4, 'light', 0, .7); s.pillar(F[2][0], F[2][1], 4, 'light', 0, .7)
    turn(s, c, 58); s.num(c[0] - 62, c[1] - 26, 1); s.num(F[2][0] + 14, 16, 2)


@opt('wirbel', 'light', 'B', 'Sternenreigen', 'Fünf Sterne kreisen hoch über der Gruppe. Einer nach dem anderen löst sich aus dem Reigen und stößt auf einen Gegner hinab.')
def _(s):
    s.hero(*HERO); o = (c[0], 34); F = [(120, 96), (150, 110), (182, 92), (160, 80)]
    s.ring(o[0], o[1], 44, RAMP['light'][2], .5, 1, .4, True)
    for k, ang in enumerate((200, 272, 344, 56)): p = (o[0] + math.cos(math.radians(ang)) * 44, o[1] + math.sin(math.radians(ang)) * 18); s.spark(p[0], p[1], 'light', 5)
    d0 = (o[0] + math.cos(math.radians(128)) * 44, o[1] + math.sin(math.radians(128)) * 18)
    s.glowline([d0, up(F[0], 8)], 'light', 1, .8); s.spark(F[0][0], F[0][1] - 8, 'light', 7)
    s.dash([(o[0] + 44 * math.cos(math.radians(56)), o[1] + 18 * math.sin(math.radians(56))), up(F[2], 10)], RAMP['light'][1], .7)
    s.foes(F[1:]); s.foe(*F[0], 'm'); s.arrow([(o[0] + 52, o[1] - 12), (o[0] + 60, o[1]), (o[0] + 54, o[1] + 12)], WHITE, .8); s.num(F[0][0] - 16, F[0][1] - 20, 1); s.num(F[2][0] + 14, F[2][1] - 22, 2)


@opt('wirbel', 'light', 'C', 'Gnadenspirale', 'Eine Spirale aus Licht läuft von weit außen nach innen auf dich zu. Von jedem Gegner, den sie streift, bringt sie dir etwas Heilung mit.')
def _(s):
    h = (120, 86); pts = []
    for i in range(61):
        t = i / 60; ang = 30 + t * 760; r = 96 * (1 - t) + 6; pts.append((h[0] + math.cos(math.radians(ang)) * r, h[1] - 6 + math.sin(math.radians(ang)) * r * Q))
    s.line(pts[:40], RAMP['light'][3], .7, 3, True); s.line(pts[:40], RAMP['light'][1], .9); s.dash(pts[40:], C(140, 255, 150), .8)
    F = [pts[6], pts[16], pts[25], pts[33]]
    for f in F: s.foe(f[0], f[1] + 8, 'm')
    p = pts[40]; s.orb(p[0], p[1], 4, 'light'); s.hero(*h); s.heal(h[0], h[1] - 4, 6); s.arrow(pts[42:50], C(140, 255, 150), .8, 3)


# ---------------- Dunkelheit (gebaut) ----------------
@built('wirbel', 'dark', 'Gravitationsbrunnen', 'Ein Sog zieht die Gegner am Ziel zusammen; am Ende eine Druckwelle.')
def _(s):
    s.hero(*HERO); s.glow(c[0], c[1], 60, RAMP['dark'][3], .9, Q); s.swirl(c[0], c[1], 44, 'dark', 2.5, .9, Q); s.disc(c[0], c[1], 10, INK, 1, Q)
    F = [cp(34, a) for a in range(20, 380, 72)]; s.foes(F, 'c')
