"""Begleiter (passive): a small companion that is always with you."""
import math
from kit import (RAMP, C, WHITE, INK, SQ, RED, seg, mid, up, wavy, radial, Scene, cast, hit, RAVEN, BEAST, STAG, GOLEM, LIZARD, WEASEL, SNAIL, BEETLE, CAT, IMP)
from board import form, opt, built

form('begleiter', 13, 'Begleiter (passiv)', 'Ein kleiner Gefährte ist immer bei dir und handelt von selbst. Er ist klein, bleibt den ganzen Run und unterstützt dich (die Beschwörung dagegen ist groß und kurz).')
P = (60, 104)
LIFE = C(255, 120, 130)


# ---------------- ohne Element ----------------
@opt('begleiter', 'steel', 'A', 'Wachfunke', 'Wie heute: Ein kleines Licht schwebt neben dir und schießt in Abständen auf den nächsten Gegner.')
def _(s):
    F = [(140, 94), (190, 70), (176, 126), (220, 104)]; o = (P[0] + 16, P[1] - 26); cast(s, [(F, '')], P)
    s.dark(o[0], P[1] + 2, 4, .3); s.orb(o[0], o[1], 4, 'steel'); s.fly(seg(o, up(F[0]), 10), .75, 'steel', 'dart', 3); s.spark(F[0][0] - 4, F[0][1] - 8, 'steel', 3)


@opt('begleiter', 'steel', 'B', 'Stahlfalke', 'Ein kleiner Falke aus Stahl sitzt auf deiner Schulter. Er fliegt zum nächsten Gegner, schlägt zu und kehrt zu dir zurück.')
def _(s):
    F = [(150, 86), (196, 70), (184, 124)]; t = F[0]; cast(s, [(F, '')], P)
    out = Scene.bez((P[0] + 6, P[1] - 18), (100, 40), (t[0] - 8, t[1] - 14), 12); back = Scene.bez((t[0] - 6, t[1] - 2), (104, 128), (P[0] + 10, P[1] - 8), 12)
    s.line(out, RAMP['steel'][3], .6, 1, True); s.trail(out[6:], 'steel', 2, 2); s.dash(back, WHITE, .5); s.arrow(back[-3:], WHITE, .6, 3)
    s.beast(RAVEN, t[0] - 10, t[1] - 8, 'steel', sh=False, glow=.4, z=2); s.spark(t[0] - 1, t[1] - 9, 'steel', 4)


@opt('begleiter', 'steel', 'C', 'Eisenhund', 'Ein eiserner Hund läuft neben dir. Er fällt den Gegner an, der dir am nächsten kommt, und hält ihn fest.')
def _(s):
    t = (104, 100); F = [(170, 80), (190, 118), (214, 60)]; cast(s, [([t], 'h'), (F, '')], P); s.beast(BEAST, t[0] - 15, t[1] + 4, 'steel', glow=.3)
    for f in F: s.arrow([(f[0] - 10, f[1] - 6), (f[0] - 26, f[1] - 4)], WHITE, .5, 3)


# ---------------- Feuer ----------------
@opt('begleiter', 'fire', 'A', 'Glutsalamander', 'Er läuft neben dir her und spuckt Glut. Wo sie landet, brennt der Boden eine Weile.')
def _(s):
    c = (P[0] + 22, P[1] + 8); T = [(130, 98), (176, 86)]
    for t in T: s.fire_ground(t[0], t[1], 12, n=4)
    cast(s, [([(134, 94), (180, 82)], 'b'), ([(216, 122), (150, 132)], '')], P)
    s.beast(LIZARD, c[0], c[1], 'fire', glow=.3); lob = Scene.lob((c[0] + 7, c[1] - 3), (212, 112), 24, 14); s.dash(lob[:9], RAMP['fire'][2], .7); s.orb(lob[8][0], lob[8][1], 3, 'fire')


@opt('begleiter', 'fire', 'B', 'Glutmotte', 'Eine Motte aus Glut setzt sich auf einen Gegner und macht ihn zur Fackel: Er brennt und steckt jeden an, den er berührt.')
def _(s):
    G = [(160, 94), (178, 86), (176, 106), (146, 110), (150, 80)]; t = G[0]; cast(s, [(G, 'b'), ([(220, 132), (110, 50)], '')], P)
    path = wavy((P[0] + 8, P[1] - 18), (t[0], t[1] - 24), 6, 2, 20); s.line(path, RAMP['fire'][3], .7, 1, True); s.moth(t[0], t[1] - 22, 'fire', 6)


@opt('begleiter', 'fire', 'C', 'Kohlenkobold', 'Ein kleiner Kobold wirft glühende Kohlen im hohen Bogen. Sie bleiben kurz liegen und explodieren dann.')
def _(s):
    c = (P[0] + 20, P[1] + 4); T = [(126, 106), (170, 82), (206, 114)]
    s.burst(T[0][0], T[0][1] - 4, 12, 'fire'); s.dash(Scene.circ(T[1][0], T[1][1], 14, 20), RAMP['fire'][1], .8); s.orb(T[1][0], T[1][1] - 2, 3, 'fire')
    lob = Scene.lob((c[0] + 3, c[1] - 10), T[2], 30, 14); s.dash(lob, RAMP['fire'][2], .6); s.orb(lob[8][0], lob[8][1], 3, 'fire'); s.dark(T[2][0], T[2][1], 6, .4)
    cast(s, [([(134, 100)], 'b'), ([(178, 76), (216, 108), (150, 134)], '')], P); s.beast(IMP, c[0], c[1], 'fire', glow=.3)
    s.num(lob[8][0] + 4, lob[8][1] - 14, 1); s.num(T[1][0] + 2, T[1][1] + 18, 2); s.num(T[0][0] - 20, T[0][1] - 20, 3)


# ---------------- Eis ----------------
@opt('begleiter', 'ice', 'A', 'Schneehermelin', 'Es huscht zu den Gegnern und beißt. Jeder Biss macht langsamer, der dritte friert ein.')
def _(s):
    F = [(112, 98), (152, 78), (190, 102)]; cast(s, [(F[:2], 's'), (F[2:], 'i'), ([(222, 56), (160, 132)], '')], P)
    pts = [(P[0] + 10, P[1] - 4)] + [(f[0] - 8, f[1] - 2) for f in F]
    for i in range(3): s.line(seg(pts[i], pts[i + 1], 5), RAMP['ice'][2], .6, 1, True); s.trail(seg(pts[i], pts[i + 1], 6), 'ice', 1, 2); s.num(F[i][0] + 12, F[i][1] - 20, i + 1)
    s.beast(WEASEL, F[2][0] - 12, F[2][1] + 4, 'ice', glow=.3)


@opt('begleiter', 'ice', 'B', 'Eisvogel', 'Ein Eisvogel wacht über dich. Er stößt auf den Gegner herab, der dir am nächsten ist, und friert ihn auf der Stelle ein.')
def _(s):
    t = (92, 100); F = [(160, 80), (196, 114), (150, 128)]; cast(s, [([t], 'i'), (F, '')], P)
    dive = seg((128, 26), (t[0] + 6, t[1] - 20), 10); s.glowline(dive, 'ice'); s.trail(dive, 'ice', 2, 2)
    s.beast(RAVEN, t[0] + 6, t[1] - 18, 'ice', flip=True, sh=False, z=2)


@opt('begleiter', 'ice', 'C', 'Frostschnecke', 'Sie gleitet dir nach und zieht eine Eisspur. Gegner, die dich verfolgen, werden darauf langsam.')
def _(s):
    h = (166, 84); sn = (120, 98); lane = wavy((20, 126), (sn[0] - 10, sn[1]), 5, 1.5, 16)
    for q in lane[::2]: s.ice_ground(q[0], q[1], 9, .7)
    cast(s, [([(40, 116), (74, 108)], 's'), ([(212, 58), (216, 126)], '')], h)
    s.beast(SNAIL, sn[0], sn[1] + 4, 'ice', glow=.3); s.arrow([(h[0] + 14, h[1] - 6), (h[0] + 38, h[1] - 12)], WHITE, .8)


# ---------------- Blitz ----------------
@opt('begleiter', 'bolt', 'A', 'Funkenkäfer', 'Er schwebt über dir. Seine Funken springen von Gegner zu Gegner.')
def _(s):
    F = [(130, 98), (170, 78), (204, 106)]; o = (P[0] + 8, P[1] - 34); cast(s, [(F, 'z'), ([(160, 132)], '')], P); pts = [o] + [up(f) for f in F]
    for i in range(3): s.bolt(pts[i], pts[i + 1], 'bolt', 5, 1, 0)
    s.beast(BEETLE, o[0], o[1] + 3, 'bolt', sh=False, glow=.3)


@opt('begleiter', 'bolt', 'B', 'Blitzwiesel', 'Man sieht es nicht, bis es zuschlägt: Es erscheint bei dem Gegner, der dich gerade getroffen hat, und betäubt ihn.')
def _(s):
    f = (92, 102); F = [(170, 80), (198, 118)]; cast(s, [([f], 'z'), (F, '')], P); hit(s, P[0] + 9, P[1] - 10)
    s.bolt((P[0] - 4, P[1] - 30), (f[0] + 14, f[1] - 18), 'bolt', 5, 1, 0, .7); s.beast(WEASEL, f[0] + 14, f[1] + 2, 'bolt', flip=True, glow=.3); s.spark(f[0] + 4, f[1] - 10, 'bolt', 5)


@opt('begleiter', 'bolt', 'C', 'Springfunke', 'Ein Funke springt ständig zwischen dir und dem nächsten Gegner hin und her. Alles auf seiner Bahn wird getroffen.')
def _(s):
    t = (212, 82); M = [(112, 98), (162, 90)]; cast(s, [(M + [t], 'z'), ([(150, 132), (120, 50)], '')], P); a, b = (P[0] + 8, P[1] - 10), up(t, 8)
    s.bolt(a, b, 'bolt', 4, 1, 0, .8); q = mid(a, b, .62); s.orb(q[0], q[1], 4, 'bolt')
    s.arrow([up(mid(a, b, .68), 12), up(mid(a, b, .84), 12)], WHITE, .7, 3); s.arrow([up(mid(a, b, .4), 12), up(mid(a, b, .24), 12)], WHITE, .7, 3)


# ---------------- Wind, Erde, Licht ----------------
@built('begleiter', 'wind', 'Hirschgeist', 'Wandert um dich und stürmt in Abständen durch die Gegner.')
def _(s):
    cast(s, [([(176, 86), (204, 104)], '')], P); s.trail(seg((76, 98), (104, 96), 6), 'wind', 2, 3); s.beast(STAG, 118, 104, 'wind')


@built('begleiter', 'earth', 'Moosgolem', 'Zieht nahe Gegner auf sich. Fällt er, steht er nach einiger Zeit wieder auf.')
def _(s):
    cast(s, [([(164, 86), (170, 116)], '')], P); s.beast(GOLEM, 132, 104, 'earth', glow=.2)


@built('begleiter', 'light', 'Lichtfee', 'Heilt dich in Abständen. Bist du gesund, schießt sie auf Gegner.')
def _(s):
    o = (P[0] + 16, P[1] - 26); cast(s, [([(176, 86), (204, 104)], '')], P); s.orb(o[0], o[1], 3, 'light'); s.heal(P[0], P[1] - 4, 5)


# ---------------- Dunkelheit ----------------
@opt('begleiter', 'dark', 'A', 'Schattenkatze', 'Sie schleicht um dich und springt Gegner an. Jeder Sprung verflucht den Gegner und gibt dir etwas Leben.')
def _(s):
    t = (146, 94); F = [(192, 76), (198, 120)]; cast(s, [([t], 'c'), (F, '')], P)
    jump = Scene.lob((P[0] + 14, P[1] - 4), (t[0] - 18, t[1] - 8), 16, 12); s.dash(jump, RAMP['dark'][1], .7); s.beast(CAT, t[0] - 14, t[1] - 2, 'dark', air=4, glow=.3)
    w = wavy(up(t, 12), (P[0] + 6, P[1] - 14), 4, 2, 16)
    for q in w[2:15:3]: s.px(q[0], q[1], LIFE, 1, 1, True)
    s.heal(P[0], P[1] - 4, 4)


@opt('begleiter', 'dark', 'B', 'Seelenlaterne', 'Eine Laterne schwebt neben dir und sammelt die Seelen der Getöteten. Ist sie voll, lässt sie alle auf einmal als Schwarm los.')
def _(s):
    l = (P[0] + 20, P[1] - 26); D = [(104, 126), (112, 70)]; F = [(178, 78), (204, 106), (182, 130)]; cast(s, [(D, 'd'), (F, 'c')], P)
    for d in D:
        path = Scene.bez(up(d, 14), mid(up(d, 34), l), l, 10); s.dash(path, RAMP['dark'][1], .5); s.soul(path[5][0], path[5][1])
    for f in F:
        path = Scene.bez(l, (mid(l, f)[0], mid(l, f)[1] - 22), up(f, 8), 12); s.line(path, RAMP['dark'][3], .8, 1, True); s.soul(path[8][0], path[8][1])
    s.rect(l[0] - 3, l[1] - 5, l[0] + 3, l[1] + 4, INK, 1); s.rect(l[0] - 2, l[1] - 4, l[0] + 2, l[1] + 3, RAMP['dark'][1], 1); s.line([(l[0] - 4, l[1] - 6), (l[0] + 4, l[1] - 6)], RAMP['steel'][2], 1)
    s.line([(l[0], l[1] - 6), (l[0], l[1] - 10)], RAMP['steel'][2], 1); s.glow(l[0], l[1], 16, RAMP['dark'][2], .8); s.num(D[1][0] - 16, D[1][1] - 24, 1); s.num(mid(l, F[0])[0], mid(l, F[0])[1] - 36, 2)


@opt('begleiter', 'dark', 'C', 'Schattenegel', 'Ein Egel aus Schatten heftet sich an den stärksten Gegner und saugt. Was er saugt, bringt er dir als Leben zurück.')
def _(s):
    t = (172, 94); cast(s, [([(120, 70), (130, 126), (216, 128)], '')], P); s.foe(*t, 'c', big=True)
    leech = wavy((t[0] - 8, t[1] - 24), (t[0] + 8, t[1] - 10), 2, 1.5, 10); s.line(leech, INK, 1, 4); s.line(leech, RAMP['dark'][1], 1, 2)
    w = wavy((t[0] - 12, t[1] - 18), (P[0] + 8, P[1] - 12), 5, 2.5, 24); s.line(w, RAMP['dark'][3], .8, 1, True)
    for q in w[2:23:3]: s.px(q[0], q[1], LIFE, 1, 1, True)
    s.heal(P[0], P[1] - 4, 6)
