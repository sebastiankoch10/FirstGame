"""Beschwoerung: a creature fights for you for a few seconds."""
import math
from kit import (RAMP, C, WHITE, INK, SQ, seg, mid, up, wavy, fan, radial, Scene, BIRD, RAVEN, OWL, BEAR, BEAST, STAG, HORSE, GOLEM, TURTLE, WORM,
                 LION, CRANE, WHALE, TOAD, SPIDER)
from board import form, opt, built

form('beschwoerung', 10, 'Beschwörung', 'Ein Wesen erscheint und kämpft einige Sekunden an deiner Seite, dann vergeht es. Je Element ein anderes Tier mit eigenem Verhalten.')
HERO = (30, 118)
NOTE = 'Bilder der Tiere sind nur Skizzen; die Figuren zeichnet Codex.'


# ---------------- ohne Element ----------------
@opt('beschwoerung', 'steel', 'A', 'Wächterpfahl', 'Wie heute: Ein Pfahl steht am Ziel und schießt einige Sekunden auf den nächsten Gegner. Kein Tier, ein schlichter Wächter.')
def _(s):
    s.hero(*HERO); p = (112, 100); s.ring(p[0], p[1], 78, WHITE, .25, 1, .62)
    F = [(160, 76), (186, 110), (150, 128), (212, 70)]; s.foes(F)
    s.shadow(p[0], p[1], 7); s.line([p, (p[0], p[1] - 30)], RAMP['steel'][3], 1, 5); s.line([(p[0] - 1, p[1]), (p[0] - 1, p[1] - 30)], RAMP['steel'][1], 1); s.orb(p[0], p[1] - 33, 5, 'steel')
    s.fly(seg((p[0], p[1] - 33), up(F[0]), 10), .7, 'steel', 'dart', 3); s.spark(F[0][0] - 4, F[0][1] - 7, 'steel', 3)


@opt('beschwoerung', 'steel', 'B', 'Klingengeist', 'Ein schwebendes Schwert kämpft von selbst an deiner Seite. Es fliegt von Gegner zu Gegner und schlägt jeden, den es erreicht.')
def _(s):
    s.hero(*HERO); F = [(108, 92), (150, 70), (186, 104), (212, 66)]; s.foes(F[1:]); s.foe(*F[0], 'd')
    k = (136, 58); s.line(seg(up(HERO, 14), up(F[0], 12), 6), RAMP['steel'][3], .6); s.trail(seg(up(F[0], 12), k, 8), 'steel', 2, 2)
    s.dark(k[0], k[1] + 22, 6, .45)
    s.poly([(k[0] - 3, k[1] - 16), (k[0] + 3, k[1] - 16), (k[0] + 3, k[1] + 6), (k[0], k[1] + 12), (k[0] - 3, k[1] + 6)], RAMP['steel'][2]); s.line([(k[0] - 1, k[1] - 15), (k[0] - 1, k[1] + 8)], RAMP['steel'][0])
    s.line([(k[0] - 7, k[1] - 16), (k[0] + 7, k[1] - 16)], RAMP['light'][2], 1, 2); s.line([(k[0], k[1] - 17), (k[0], k[1] - 23)], RAMP['earth'][2], 1, 2); s.glow(k[0], k[1], 24, RAMP['steel'][2], .5)
    arc = [(k[0] + 10 + math.cos(math.radians(a)) * 14, k[1] + 8 + math.sin(math.radians(a)) * 14) for a in range(-60, 61, 15)]; s.line(arc, RAMP['steel'][0], .9, 2)
    s.arrow(seg((k[0] + 16, k[1] + 4), up(F[2], 14), 6), WHITE, .7)


@opt('beschwoerung', 'steel', 'C', 'Eisenwächter', 'Eine leere Rüstung stellt sich der Horde in den Weg. Die Gegner greifen sie an statt dich, und sie teilt schwere Hiebe aus.')
def _(s):
    s.hero(*HERO); g = (136, 100); s.ring(g[0], g[1], 44, RAMP['steel'][1], .5, 1, .62)
    F = [(180, 70), (196, 104), (170, 130), (112, 62), (214, 132)]
    for f in F: s.arrow([up(f), mid(up(f), up(g, 10), .45)], WHITE, .6, 3)
    s.foes([f for f in F if f[1] < g[1]]); s.beast(GOLEM, g[0], g[1], 'steel', glow=.3); s.foes([f for f in F if f[1] >= g[1]])
    s.spark(g[0] + 18, g[1] - 14, 'steel', 6)


# ---------------- Feuer ----------------
@opt('beschwoerung', 'fire', 'A', 'Glutphönix', 'Ein kleiner Phönix stößt im Sturzflug durch die Gegner und zieht eine Feuerspur. Vergeht er, steht er einmal aus seiner Glut wieder auf.')
def _(s):
    s.hero(*HERO); a, b = (70, 60), (210, 104)
    for p in seg(a, mid(a, b, .62), 7): s.fire_ground(p[0], p[1] + 14, 7, n=2, a=.8)
    s.foes([(106, 86), (136, 96)], 'b'); s.foes([(190, 112), (214, 96), (176, 60)])
    k = mid(a, b, .66); s.trail(seg(a, k, 14), 'fire', 3, 3); s.beast(BIRD, k[0] + 4, k[1] + 14, 'fire', air=10); s.arrow(seg(mid(a, b, .8), b, 4), WHITE, .8)
    e = (66, 128); s.fire_ground(e[0], e[1], 8, n=3); s.arrow([(e[0], e[1] - 6), (e[0], e[1] - 18)], RAMP['fire'][1], .9, 3); s.num(e[0] + 16, e[1] - 12, 2); s.num(k[0] + 6, k[1] - 14, 1)


@opt('beschwoerung', 'fire', 'B', 'Lavakröte', 'Eine Kröte aus Lava hockt bei dir und spuckt im hohen Bogen Lavapfützen in die Horde. Jede Pfütze brennt eine Weile weiter.')
def _(s):
    s.hero(*HERO); t = (70, 104); T = [(140, 76), (184, 108), (206, 66)]
    for k, p in enumerate(T):
        lob = Scene.lob((t[0] + 6, t[1] - 8), p, 30, 16); s.dash(lob, RAMP['fire'][2], .7)
        if k < 2: s.fire_ground(p[0], p[1], 14, n=4)
        else: s.orb(lob[9][0], lob[9][1], 4, 'fire'); s.dark(p[0], p[1], 9, .5)
    s.foes([(146, 72), (178, 104)], 'b'); s.foes([(212, 70), (160, 126), (120, 46)]); s.beast(TOAD, t[0], t[1], 'fire')


@opt('beschwoerung', 'fire', 'C', 'Glutwespen', 'Ein Schwarm aus Feuerwespen. Jede Wespe stürzt sich auf einen Gegner und zerplatzt an ihm in einer kleinen Explosion.')
def _(s):
    s.hero(*HERO); F = [(126, 70), (160, 100), (196, 72), (204, 118), (140, 126)]; n = (72, 96)
    for k, f in enumerate(F):
        path = Scene.bez(n, (mid(n, f)[0], mid(n, f)[1] - 18 + k * 6), up(f), 12); s.line(path, RAMP['fire'][3], .5, 1, True)
        if k in (0, 3): s.burst(f[0], f[1] - 7, 8, 'fire', smoke=False)
        else:
            for p in path[5:11:2]: s.px(p[0], p[1], RAMP['fire'][0], 1, 2, True); s.px(p[0] - 2, p[1] - 1, RAMP['fire'][2], 1, 1, True); s.glow(p[0], p[1], 5, RAMP['fire'][2], .7)
    s.foes(F, 'b'); s.spray(n[0], n[1] - 4, 12, 9, 26, 'fire', big=.5); s.glow(n[0], n[1] - 4, 20, RAMP['fire'][2], .5)


# ---------------- Eis ----------------
@opt('beschwoerung', 'ice', 'A', 'Schneeeule', 'Eine große Eule gleitet lautlos über die Horde. Wer in ihrem Schatten steht, wird langsam; wer darin bleibt, friert ein.')
def _(s):
    s.hero(*HERO); c = (150, 100); s.dark(c[0], c[1], 44, .6); s.disc(c[0], c[1], 44, RAMP['ice'][3], .3, .6, True); s.ring(c[0], c[1], 44, RAMP['ice'][1], .5, 1, .6, True)
    s.foes([(126, 92), (176, 108)], 's'); s.foes([(150, 98), (156, 116)], 'i'); s.foes([(216, 70), (100, 50)])
    o = (150, 44); s.poly([(o[0] - 34, o[1] - 2), (o[0] - 8, o[1] - 10), (o[0] - 6, o[1] + 2)], RAMP['ice'][1], .95); s.poly([(o[0] + 34, o[1] - 2), (o[0] + 8, o[1] - 10), (o[0] + 6, o[1] + 2)], RAMP['ice'][1], .95)
    s.line([(o[0] - 34, o[1] - 2), (o[0] - 8, o[1] - 10)], RAMP['ice'][0]); s.line([(o[0] + 34, o[1] - 2), (o[0] + 8, o[1] - 10)], RAMP['ice'][0])
    s.beast(OWL, o[0], o[1] + 8, 'ice', sh=False); s.arrow([(o[0] + 40, o[1] - 6), (o[0] + 54, o[1] - 8), (o[0] + 68, o[1] - 8)], WHITE, .8)


@opt('beschwoerung', 'ice', 'B', 'Frostbär', 'Ein Bär aus Eis stellt sich vor dich. Sein Prankenhieb friert alles in einem Bogen ein, und an ihm kommt keiner vorbei.')
def _(s):
    s.hero(*HERO); b = (104, 106)
    for r, sp, tone, a in ((84, 80, 3, .35), (62, 66, 2, .3)): s.cone(b[0] + 8, b[1] - 8, -10, sp, r, RAMP['ice'][tone], a, True)
    s.foes([(146, 70), (160, 100), (138, 124)], 'i'); s.foes([(206, 60), (212, 112), (190, 136)])
    arc = [(b[0] + 14 + math.cos(math.radians(a)) * 20, b[1] - 12 + math.sin(math.radians(a)) * 22) for a in range(-70, 71, 14)]
    for off in (0, 4, 8): s.line([(p[0] + off, p[1]) for p in arc], RAMP['ice'][0], .9)
    s.beast(BEAR, b[0], b[1], 'ice')


@opt('beschwoerung', 'ice', 'C', 'Winterwölfe', 'Drei Wölfe aus Frost hetzen gemeinsam einen Gegner, den stärksten zuerst. Sie verbeißen sich in ihm und halten ihn fest, bis er erfriert.')
def _(s):
    s.hero(*HERO); t = (156, 92); s.ice_ground(t[0], t[1], 26, .6); s.foe(*t, 's', big=True)
    s.beast(BEAST, t[0] - 26, t[1] + 2, 'ice'); s.beast(BEAST, t[0] + 26, t[1] - 6, 'ice', flip=True); s.beast(BEAST, t[0] - 4, t[1] + 22, 'ice')
    s.foes([(214, 60), (212, 126), (100, 50)]); s.trail(seg((60, 112), (t[0] - 36, t[1]), 10), 'ice', 2, 3)


# ---------------- Blitz ----------------
@built('beschwoerung', 'bolt', 'Sturmtotem', '', 'Ein Pfahl, der Blitze schießt, kein Tier. Soll er bleiben, oder wird eines der drei Tiere daraus?')
def _(s): pass


@opt('beschwoerung', 'bolt', 'A', 'Donnerluchs', 'Ein Luchs aus Blitz springt in Zacken von Gegner zu Gegner. Jeder Sprung ist ein Blitzschlag, und er ist nie zweimal am selben Ort.')
def _(s):
    s.hero(*HERO); P = [(84, 100), (124, 66), (160, 106), (196, 72)]; pts = [up(HERO, 8)] + [up(p) for p in P]
    for i in range(3): s.bolt(pts[i], pts[i + 1], 'bolt', 6, 1, 0, .8)
    s.foes(P[:2], 'z'); s.foes(P[2:]); k = mid(pts[2], pts[3], .7); s.bolt(pts[2], k, 'bolt', 4, 1, 0)
    s.beast(BEAST, k[0], k[1] + 12, 'bolt', air=8); s.arrow(seg(up(P[2], 16), up(P[3], 14), 6), WHITE, .7)


@opt('beschwoerung', 'bolt', 'B', 'Sturmaal', 'Ein Aal aus Blitz schwimmt in einer langen Bahn durch die Luft. Alles, an dem er vorbeigleitet, bekommt Schläge ab.')
def _(s):
    s.hero(*HERO); path = wavy((56, 96), (214, 70), 10, 2.5, 40); body = path[14:34]
    s.line(path[:14], RAMP['bolt'][3], .6, 2, True)
    F = [(110, 70), (140, 112), (170, 60), (196, 104)]
    for f in F: q = min(body, key=lambda p: (p[0] - f[0]) ** 2 + (p[1] - f[1]) ** 2); s.bolt(q, up(f, 8), 'bolt', 4, 1, 0, .8)
    s.foes(F, 'z')
    s.line(body, INK, 1, 6); s.line(body, RAMP['bolt'][2], 1, 4); s.line(body, RAMP['bolt'][0], 1, 2); h = body[-1]
    s.disc(h[0] + 2, h[1], 5, RAMP['bolt'][1], 1, 1); s.px(h[0] + 3, h[1] - 2, INK, 1, 1); s.glow(h[0], h[1], 20, RAMP['bolt'][2], .6); s.arrow(path[35:], WHITE, .8)


@opt('beschwoerung', 'bolt', 'C', 'Donnerwidder', 'Ein Widder aus Blitz rennt mit gesenkten Hörnern in die dichteste Gruppe. Sein Aufprall ist ein Donnerschlag, der alle ringsum betäubt.')
def _(s):
    s.hero(*HERO); c = (166, 96); k = (146, 100)
    s.line([(58, 112), (k[0] - 12, k[1] - 4)], RAMP['bolt'][3], .7, 5, True); s.trail(seg((58, 112), (k[0] - 12, k[1] - 4), 12), 'bolt', 3, 3)
    for r, a in ((22, .9), (36, .6), (50, .35)): s.ring(c[0], c[1], r, RAMP['bolt'][1], a, 1, .62, True)
    s.foes([(170, 80), (190, 100), (172, 116), (150, 76)], 'z'); s.foes([(222, 60), (110, 50)])
    s.beast(HORSE, k[0], k[1], 'bolt'); s.ring(k[0] + 9, k[1] - 17, 4, RAMP['bolt'][0], 1, 2, 1); s.spark(k[0] + 16, k[1] - 12, 'bolt', 7)


# ---------------- Wind ----------------
@opt('beschwoerung', 'wind', 'A', 'Windhund', 'Ein Hund aus Wind jagt in gerader Linie durch die Horde und wirft sie zur Seite. Am Ende wendet er und jagt denselben Weg zurück.')
def _(s):
    s.hero(*HERO); a, b = (56, 100), (220, 80); s.glowline([a, b], 'wind', 2, .5); k = mid(a, b, .52)
    for t, sgn in ((.24, -1), (.4, 1)):
        p = mid(a, b, t); q = (p[0] + 6, p[1] + sgn * 30); s.foe(p[0], p[1] + 4, 'g'); s.foe(q[0], q[1] + 4); s.knock(q[0], q[1] + 4, 90 * sgn, 7)
    s.foes([mid(a, b, .72), (mid(a, b, .9)[0], mid(a, b, .9)[1] + 6)]); s.trail(seg(a, k, 14), 'wind', 3, 4); s.beast(BEAST, k[0], k[1] + 6, 'wind')
    s.arrow(Scene.bez((212, 70), (232, 60), (214, 50), 8) + [(196, 54)], WHITE, .8); s.num(k[0], k[1] - 20, 1); s.num(216, 40, 2)


@opt('beschwoerung', 'wind', 'B', 'Sturmfalke', 'Ein Falke kreist hoch über dem Feld. Dann stößt er auf den stärksten Gegner herab, reißt ihn in die Luft und lässt ihn fallen.')
def _(s):
    s.hero(*HERO); o = (130, 30); t = (176, 106)
    s.ring(o[0], o[1], 46, RAMP['wind'][2], .5, 1, .35, True); s.arrow([(o[0] + math.cos(math.radians(a)) * 46, o[1] + math.sin(math.radians(a)) * 16) for a in range(200, 330, 20)], WHITE, .7)
    d0 = (o[0] + 40, o[1] + 8); dive = seg(d0, (t[0] - 4, t[1] - 34), 10); s.glowline(dive, 'wind', 1, .7); s.trail(dive, 'wind', 2, 2)
    s.dark(t[0], t[1], 12, .55); s.foe(t[0], t[1] - 22, big=True); s.beast(BIRD, t[0] - 2, t[1] - 34, 'wind', sh=False); s.knock(t[0], t[1] - 16, -90, 8)
    s.foes([(136, 100), (206, 122), (212, 78), (150, 128)]); s.num(d0[0] + 14, d0[1] + 4, 1); s.num(t[0] + 22, t[1] - 36, 2)


@opt('beschwoerung', 'wind', 'C', 'Wildpferde', 'Eine Herde aus Wind galoppiert einmal quer über das ganze Bild und trampelt nieder, was in ihrem Weg steht.')
def _(s):
    s.hero(*HERO)
    for k, (x, y) in enumerate(((150, 62), (126, 84), (160, 104), (132, 126))):
        s.line([(0, y - 8), (x - 12, y - 8)], RAMP['wind'][3], .6, 5, True); s.trail(seg((40, y - 8), (x - 12, y - 8), 12), 'wind', 2, 4); s.beast(HORSE, x, y, 'wind')
        s.arrow([(x + 14, y - 10), (x + 30, y - 10), (x + 46, y - 10)], WHITE, .6, 3)
    s.foes([(84, 70), (100, 110), (66, 92)], 'd'); s.foes([(204, 60), (214, 96), (200, 128)])


# ---------------- Erde ----------------
@opt('beschwoerung', 'earth', 'A', 'Steingolem', 'Der Golem fällt mit einem Stoß vom Himmel, und alle ringsum taumeln. Dann zieht er die Gegner auf sich und schlägt schwer zu.')
def _(s):
    s.hero(*HERO); g = (142, 104)
    for r, a in ((26, .9), (44, .5)): s.ring(g[0], g[1], r, RAMP['earth'][1], a, 1, .62)
    for ang in range(0, 360, 45): s.crack(seg((g[0] + math.cos(math.radians(ang)) * 12, g[1] + math.sin(math.radians(ang)) * 7), (g[0] + math.cos(math.radians(ang)) * 34, g[1] + math.sin(math.radians(ang)) * 20), 3), 'earth', 1)
    F = [(186, 80), (198, 114), (104, 70), (174, 132)]
    for f in F: s.arrow([up(f), mid(up(f), up(g, 10), .4)], WHITE, .6, 3)
    s.foes([f for f in F if f[1] < g[1]], 'z'); s.beast(GOLEM, g[0], g[1], 'earth', glow=.25); s.foes([f for f in F if f[1] >= g[1]], 'z')
    s.dash([(g[0], 4), (g[0], g[1] - 34)], RAMP['earth'][1], .6); s.num(g[0] + 14, 16, 1); s.num(g[0] - 34, g[1] - 30, 2)


@opt('beschwoerung', 'earth', 'B', 'Felsenschildkröte', 'Eine riesige Schildkröte aus Fels liegt als Hindernis im Weg. Die Horde muss um sie herum, und jeder ihrer Tritte ist ein kleines Beben.')
def _(s):
    s.hero(*HERO); t = (140, 102)
    for r, a in ((46, .8), (62, .45)): s.ring(t[0], t[1], r, RAMP['earth'][1], a, 1, .62)
    s.foes([(196, 56), (104, 56)]); s.beast(TURTLE, t[0], t[1] + 8, 'earth', glow=.2, z=2); s.foes([(198, 118), (172, 136)], 'z')
    s.arrow(Scene.bez((222, 84), (206, 30), (150, 34), 10) + [(112, 44)], WHITE, .7); s.foe(228, 96)


@opt('beschwoerung', 'earth', 'C', 'Sandwurm', 'Ein Wurm bricht unter den Gegnern aus dem Boden. Der Ausbruch trifft alle ringsum schwer und wirft sie zurück; einen normalen Gegner verschlingt er dabei. Dann taucht er ab und bricht woanders wieder hervor.')
def _(s):
    s.hero(*HERO); w = (128, 104); n = (196, 88)
    s.ring(w[0], w[1], 40, RAMP['earth'][1], .8, 2, .6); s.ring(w[0], w[1], 31, RAMP['earth'][2], .5, 1, .6)
    for ang in (15, 80, 140, 205, 265, 325):
        p = (w[0] + math.cos(math.radians(ang)) * 20, w[1] + math.sin(math.radians(ang)) * 12); q = (w[0] + math.cos(math.radians(ang)) * 37, w[1] + math.sin(math.radians(ang)) * 22)
        s.crack([p, mid(p, q, .5 + .1 * (ang % 3)), q], 'earth', 1)
    s.disc(w[0], w[1], 20, RAMP['earth'][3], .9, .6); s.disc(w[0], w[1], 16, RAMP['earth'][2], .9, .6); s.spray(w[0], w[1] - 6, 22, 10, 24, 'earth', add=False, tones=(1, 2, 3), big=.6)
    s.beast(WORM, w[0], w[1] + 2, 'earth', sh=False, glow=.2); s.sunk(w[0], w[1] - 34, 4)
    for f, ang in (((82, 98), 185), ((172, 122), 25), ((170, 80), -25), ((104, 126), 150)):
        s.foe(f[0], f[1], 'z'); s.knock(f[0], f[1], ang); s.spark(f[0] - math.cos(math.radians(ang)) * 6, f[1] - 6, 'earth', 3)
    s.dash(wavy((w[0] + 12, w[1] + 4), (n[0] - 12, n[1] + 2), 4, 2, 20), RAMP['earth'][1], .8)
    s.ring(n[0], n[1], 16, RAMP['earth'][1], .7, 1, .6); s.foes([(n[0] - 4, n[1] - 2), (n[0] + 12, n[1] + 6), (212, 60)]); s.num(w[0] + 20, w[1] - 30, 1); s.num(n[0] + 22, n[1] - 16, 2)


# ---------------- Licht ----------------
@opt('beschwoerung', 'light', 'A', 'Sonnenlöwe', 'Der Löwe brüllt in einem Kegel und markiert alles darin. Während er zum nächsten Brüllen ansetzt, fallen die Lichtschläge.')
def _(s):
    s.hero(*HERO); l = (84, 104); o = (l[0] + 16, l[1] - 14)
    for r, sp, a in ((130, 54, .2), (100, 46, .25), (64, 34, .3)): s.cone(o[0], o[1], -6, sp, r, RAMP['light'][1], a, True)
    for r in (40, 70, 100): s.line(fan(o, -6, 40, r, 8, .8), RAMP['light'][0], .5, 1, True)
    F = [(140, 76), (168, 100), (196, 70), (190, 116)]; s.foes(F, 'm'); s.pillar(F[0][0], F[0][1], 5, 'light', 0, .9); s.pillar(F[2][0], F[2][1], 4, 'light', 0, .5)
    s.beast(LION, l[0], l[1], 'light'); s.foes([(224, 40), (150, 136)])


@opt('beschwoerung', 'light', 'B', 'Lichtkranich', 'Ein Kranich aus Licht tanzt neben dir. Sein Tanz heilt dich in einem Kreis, und seine Federn fliegen zu den Gegnern und markieren sie.')
def _(s):
    h = (74, 104); k = (104, 104); s.disc(mid(h, k)[0], h[1], 46, C(60, 200, 100), .2, .62, True); s.ring(mid(h, k)[0], h[1], 46, C(170, 255, 180), .8, 1, .62, True)
    F = [(170, 66), (196, 100), (174, 128)]
    for f in F: path = Scene.bez((k[0] + 6, k[1] - 16), (mid(k, f)[0], mid(k, f)[1] - 24), up(f), 12); s.line(path, RAMP['light'][3], .5, 1, True); p, q = path[8], path[7]; s.dart(p[0], p[1], math.degrees(math.atan2(p[1] - q[1], p[0] - q[0])), 4, 1.4, 'light')
    s.foes(F, 'm'); s.hero(*h); s.heal(h[0], h[1] - 4, 6); s.beast(CRANE, k[0], k[1], 'light'); s.foes([(224, 60), (130, 44)])


@opt('beschwoerung', 'light', 'C', 'Himmelswal', 'Ein großer Wal aus Licht zieht langsam hoch über das Feld. Unter ihm fällt ein breites Band aus Licht auf den Boden und trifft alles, über das er schwimmt.')
def _(s):
    s.hero(*HERO); w = (150, 40)
    band = [(40, 84), (196, 70), (204, 112), (48, 126)]; s.poly(band, RAMP['light'][2], .32, True); s.poly([(80, 88), (190, 78), (196, 104), (86, 114)], RAMP['light'][1], .2, True)
    for x in range(100, 196, 12): s.line([(x + 6, 52), (x, 76 + (x % 24))], RAMP['light'][1], .35, 1, True)
    s.foes([(96, 100), (130, 92), (160, 104), (184, 88)], 'm'); s.foes([(222, 124), (220, 50)])
    s.beast(WHALE, w[0] - 10, w[1] + 16, 'light', sh=False, glow=.45, z=2); s.arrow([(w[0] + 34, w[1] - 4), (w[0] + 50, w[1] - 6), (w[0] + 66, w[1] - 6)], WHITE, .8)


# ---------------- Dunkelheit ----------------
@built('beschwoerung', 'dark', 'Seelenernte', '', 'Seelen jagen das stärkste Ziel, kein Tier. Soll sie bleiben, oder wird eines der drei Tiere daraus?')
def _(s): pass


@opt('beschwoerung', 'dark', 'A', 'Nachtraben', 'Ein Schwarm Raben jagt die Gegner, verflucht sie und nimmt ihnen Leben. Jeder verflucht Getötete wird selbst ein Rabe mehr im Schwarm.')
def _(s):
    s.hero(*HERO); F = [(130, 80), (166, 106), (196, 72)]; d = (104, 110)
    s.foes(F, 'c'); s.foe(*d, 'd'); s.arrow([(d[0], d[1] - 12), (d[0] + 4, d[1] - 24), (d[0] + 12, d[1] - 34)], RAMP['dark'][1], .9, 3)
    for k, (x, y) in enumerate(((122, 62), (144, 70), (156, 90), (180, 94), (184, 60), (206, 64), (120, 76))):
        s.beast(RAVEN, x, y, 'dark', flip=bool(k % 2), sh=False, glow=.6)
    s.beast(RAVEN, d[0] + 16, d[1] - 38, 'dark', sh=False, glow=.9); s.num(d[0] + 30, d[1] - 42, '+1'); s.foes([(220, 120), (150, 134)])


@opt('beschwoerung', 'dark', 'B', 'Schattenpanther', 'Ein Panther aus Schatten schleicht ungesehen durch die Horde. Er springt immer den schwächsten Gegner an und reißt ihn mit einem Biss.')
def _(s):
    s.hero(*HERO); F = [(110, 70), (150, 60), (196, 76), (206, 116), (130, 126)]; s.foes(F)
    a = (96, 104); t = (168, 104); s.beast(BEAST, a[0], a[1], 'dark', a=.3, glow=.2)
    jump = Scene.lob(up(a, 6), up(t, 6), 16, 14); s.dash(jump, RAMP['dark'][1], .8); s.foe(*t, 'd'); s.soul(t[0] + 2, t[1] - 18)
    s.beast(BEAST, t[0] - 14, t[1] + 2, 'dark', glow=.7); s.ring(t[0], t[1], 12, WHITE, .5); s.num(a[0], a[1] - 22, 1); s.num(t[0] + 16, t[1] - 22, 2)


@opt('beschwoerung', 'dark', 'C', 'Grabspinne', 'Eine Spinne spannt Fäden aus Schatten zwischen den Gegnern. Wer im Netz hängt, kann sich nicht rühren, und die Spinne saugt ihn aus.')
def _(s):
    s.hero(*HERO); c = (156, 92); F = [(120, 66), (196, 62), (206, 110), (160, 132), (112, 112)]
    for i in range(5):
        s.line([up(F[i], 6), up(F[(i + 1) % 5], 6)], RAMP['dark'][2], .6, 1, True); s.line([up(F[i], 6), (c[0], c[1] - 6)], RAMP['dark'][1], .7, 1, True)
    for r in (16, 30): s.line([mid((c[0], c[1] - 6), up(f, 6), r / 46) for f in F] + [mid((c[0], c[1] - 6), up(F[0], 6), r / 46)], RAMP['dark'][2], .5, 1, True)
    s.foes(F, 'c')
    for f in F[:2]: p = mid(up(f, 6), (c[0], c[1] - 6), .5); s.px(p[0] - 1, p[1] - 1, C(255, 120, 130), 1, 2, True)
    s.beast(SPIDER, c[0], c[1], 'dark', glow=.6)
