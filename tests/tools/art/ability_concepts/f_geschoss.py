"""Geschoss: one single thing flies at one target."""
import math
from kit import RAMP, C, WHITE, INK, SQ, seg, mid, up, wavy, Scene
from board import form, opt, built

form('geschoss', 1, 'Geschoss', 'Ein einzelnes Ding fliegt auf ein Ziel.')
HERO = (34, 104); HAND = (44, 96)


# ---------------- ohne Element ----------------
@opt('geschoss', 'steel', 'A', 'Wurfklinge', 'Eine schwere Klinge fliegt gerade zum nächsten Gegner und trifft ihn hart. Mit höherem Rang fliegen zwei, dann drei.')
def _(s):
    t = (176, 82); s.hero(*HERO); s.foes([(128, 122), (212, 116), (150, 46), (206, 56)]); s.foe(*t)
    p = s.fly(seg(HAND, up(t), 20), .68, 'steel', 'blade', 4)
    s.arrow(seg(p, up(t), 6)[2:]); s.spark(t[0] - 2, t[1] - 7, 'steel', 3, .6)


@opt('geschoss', 'steel', 'B', 'Spürklinge', 'Die Klinge sucht sich den stärksten Gegner im Bild und fliegt in Kurven an den kleinen vorbei. Für Eliten und Bosse.')
def _(s):
    t = (200, 62); s.hero(*HERO); s.foes([(96, 92), (126, 70), (136, 110), (164, 94)]); s.foe(*t, big=True)
    path = Scene.bez(HAND, (120, 6), (t[0] - 6, t[1] - 10), 26)
    p = s.fly(path, .7, 'steel', 'blade', 4); s.arrow(path[19:]); s.ring(t[0], t[1], 16, WHITE, .5)


@opt('geschoss', 'steel', 'C', 'Kehrklinge', 'Die Klinge fliegt hinaus und kommt im Bogen zu dir zurück. Sie trifft alles auf dem Hinweg und noch einmal auf dem Rückweg.')
def _(s):
    s.hero(*HERO); F = [(98, 84), (140, 72), (186, 76), (150, 116), (104, 122)]; s.foes(F)
    out = Scene.bez(HAND, (120, 50), (212, 84), 20); back = Scene.bez((212, 84), (150, 150), (HERO[0] + 6, HERO[1] + 2), 20)
    s.line(out, RAMP['steel'][3], .7); p = s.fly(back, .45, 'steel', 'blade', 4); s.arrow(back[10:])
    for f in F[:3]: s.spark(f[0], f[1] - 8, 'steel', 3)
    s.num(150, 52, 1); s.num(128, 138, 2)


# ---------------- Feuer (gebaut) ----------------
@built('geschoss', 'fire', 'Feuerball', 'Fliegt schwer in die dichteste Gruppe und platzt dort; die Glut brennt kurz am Boden.')
def _(s):
    s.hero(*HERO); c = (170, 84); s.fire_ground(c[0], c[1] + 4, 20, n=5)
    s.foes([(152, 78), (186, 76), (160, 100), (192, 98)], 'b'); s.burst(c[0], c[1] - 8, 13)
    s.trail(seg(HAND, (150, 78), 16), 'fire', 2, 2)


# ---------------- Eis ----------------
@opt('geschoss', 'ice', 'A', 'Eiszapfen', 'Der Zapfen bleibt im Gegner stecken. Der dritte Zapfen im selben Gegner friert ihn ein; der nächste Treffer lässt ihn zerspringen.')
def _(s):
    a, b = (124, 78), (196, 108); s.hero(*HERO); s.foe(*a, 's', big=True)
    s.dart(a[0] - 9, a[1] - 14, 20, 6); s.dart(a[0] - 10, a[1] - 5, -10, 6)
    p = s.fly(seg(HAND, (a[0] - 12, a[1] - 10), 16), .6, 'ice', 'dart', 3); s.arrow(seg(p, (a[0] - 14, a[1] - 9), 4)[1:])
    s.num(a[0], a[1] - 30, 3)
    s.ice_ground(b[0], b[1], 12, .8); s.foe(*b, 'i')
    for ang in range(0, 360, 40): s.dart(b[0] + math.cos(math.radians(ang)) * 17, b[1] - 6 + math.sin(math.radians(ang)) * 11, ang, 3, 1.2)
    s.foes([(170, 66), (224, 84)])


@opt('geschoss', 'ice', 'B', 'Frostherz', 'Eine große Eiskugel schwebt langsam durch die Horde und schießt dabei Splitter nach allen Seiten. Wen sie streift, der wird langsam.')
def _(s):
    s.hero(*HERO); c = (136, 80)
    s.foes([(104, 52), (170, 54), (186, 96), (150, 122), (100, 116)], 's'); s.foes([(216, 70), (214, 124)])
    s.line(seg(HAND, c, 6), RAMP['ice'][3], .5, 3, True); s.trail(seg(HAND, c, 14), 'ice', 3, 3)
    for ang in range(15, 375, 45): s.dart(c[0] + math.cos(math.radians(ang)) * 22, c[1] + math.sin(math.radians(ang)) * 16, math.degrees(math.atan2(math.sin(math.radians(ang)) * 16, math.cos(math.radians(ang)) * 22)), 4, 1.3)
    s.orb(c[0], c[1], 8, 'ice'); s.ring(c[0], c[1], 12, RAMP['ice'][1], .6, 1, 1, True); s.arrow([(c[0] + 14, c[1]), (c[0] + 30, c[1]), (c[0] + 44, c[1])])


@opt('geschoss', 'ice', 'C', 'Eisblume', 'Das Geschoss schlägt am Ziel ein und wächst dort zu einer Eisblume. Sie bleibt stehen, bremst alle in ihrer Nähe und zerspringt, wenn ein Gegner hineinläuft.')
def _(s):
    s.hero(*HERO); c = (152, 86)
    s.ice_ground(c[0], c[1], 30, .8); s.trail(seg(HAND, (c[0] - 20, c[1] - 6), 12), 'ice', 2, 1.6)
    for k, ang in enumerate(range(0, 360, 60)): s.shard(c[0] + math.cos(math.radians(ang)) * 9, c[1] + 2 + math.sin(math.radians(ang)) * 5, 9, 2.5, 'ice', math.cos(math.radians(ang)) * 5)
    s.shard(c[0], c[1] + 2, 17, 3.5); s.glow(c[0], c[1] - 6, 22, RAMP['ice'][2], .4)
    s.foes([(128, 70), (176, 104), (182, 70)], 's'); s.foe(214, 96); s.arrow([(206, 94), (190, 92), (172, 90)])


# ---------------- Blitz ----------------
@opt('geschoss', 'bolt', 'A', 'Funkenball', 'Eine knisternde Kugel schwebt langsam durch die Gegner. Jeder, der ihr nahe kommt, bekommt immer wieder kleine Blitze ab.')
def _(s):
    s.hero(*HERO); c = (132, 82); near = [(104, 60), (160, 58), (166, 104), (112, 112)]
    s.trail(seg(HAND, c, 14), 'bolt', 2, 2)
    for f in near: s.bolt(c, up(f), 'bolt', 4, forks=0)
    s.foes(near, 'z'); s.foes([(208, 80), (210, 122)])
    s.orb(c[0], c[1], 7, 'bolt'); s.ring(c[0], c[1], 34, RAMP['bolt'][2], .35, 1, .8, True); s.arrow([(c[0] + 12, c[1] + 2), (c[0] + 30, c[1] + 4), (c[0] + 46, c[1] + 6)])


@opt('geschoss', 'bolt', 'B', 'Donnerkeil', 'Kein Flug: Ein einzelner Blitz fährt sofort aus dem Himmel in den stärksten Gegner und betäubt ihn. Ein Schuss, ein harter Treffer.')
def _(s):
    t = (164, 96); s.hero(*HERO); s.foes([(110, 72), (124, 118), (210, 70), (212, 120)])
    s.ring(t[0], t[1], 20, RAMP['bolt'][1], .8, 1, add=True); s.ring(t[0], t[1], 28, RAMP['bolt'][2], .4, 1, add=True)
    s.foe(*t, 'z', big=True); s.bolt((t[0] + 8, -4), (t[0], t[1] - 12), 'bolt', 9, 2, 3); s.glow(t[0], t[1] - 10, 30, RAMP['bolt'][2], .7)
    s.spark(HAND[0], HAND[1], 'bolt', 3)


@opt('geschoss', 'bolt', 'C', 'Knisterladung', 'Die Ladung bleibt am ersten Gegner haften. Jeder deiner Treffer auf ihn lädt sie weiter auf; dann entlädt sie sich in alle ringsum.')
def _(s):
    t = (150, 86); s.hero(*HERO); near = [(118, 58), (188, 62), (192, 110), (124, 118)]
    s.foes(near); s.foe(*t, big=True)
    s.trail(seg(HAND, (t[0] - 12, t[1] - 10), 12), 'bolt', 2, 1.6)
    for r, a in ((10, .9), (16, .6), (23, .35)): s.ring(t[0], t[1] - 10, r, RAMP['bolt'][1], a, 1, 1, True)
    s.orb(t[0], t[1] - 10, 4, 'bolt')
    for f in near: s.dash(seg((t[0], t[1] - 10), up(f), 8), RAMP['bolt'][1], .7, 2, 2)
    s.num(t[0] - 20, t[1] - 26, 1); s.num(t[0] + 22, t[1] - 28, 2); s.num(near[1][0] + 12, near[1][1] - 16, 3)


# ---------------- Wind ----------------
@opt('geschoss', 'wind', 'A', 'Rammwind', 'Ein Luftstoß packt den ersten Gegner und schleudert ihn nach hinten durch die Horde. Der Gegner selbst wird zum Geschoss.')
def _(s):
    a = (92, 100); s.hero(*HERO); line = seg(up(a), (214, 62), 20)
    s.foe(*a, 'g'); s.glowline(line[:14], 'wind', 2, .6); s.trail(line[4:14], 'wind', 2, 4)
    s.foes([(128, 110), (150, 70), (176, 96)], 'd')
    for p in ((128, 104), (150, 64), (176, 90)): s.spark(p[0], p[1], 'wind', 4)
    s.foe(line[14][0], line[14][1] + 9); s.arrow(line[15:]); s.foes([(216, 100), (220, 60)])
    s.crescent(66, 98, 8, -8, 'wind'); s.trail(seg(HAND, (62, 98), 5), 'wind', 2, 2)


@opt('geschoss', 'wind', 'B', 'Windfänger', 'Ein kleiner Wirbel fliegt durch die Horde, reißt alle auf seinem Weg mit und setzt sie am Ende auf einem Haufen ab.')
def _(s):
    s.hero(*HERO); path = seg(HAND, (206, 76), 20); c = path[13]
    s.foes([(92, 86), (112, 108), (132, 82)], 'g'); s.glowline(path[:13], 'wind', 2, .5)
    s.tornado(c[0], c[1] + 12, 30, 12)
    for dx, dy in ((-12, -6), (10, -14), (2, 4)): s.foe(c[0] + dx, c[1] + dy + 4)
    s.arrow(path[14:]); s.ring(206, 84, 14, WHITE, .5); s.foes([(184, 120), (220, 112)])


@opt('geschoss', 'wind', 'C', 'Nadelböe', 'Statt eines Geschosses eine ganze Kette kleiner Windnadeln auf dasselbe Ziel: viele schnelle Treffer hintereinander.')
def _(s):
    t = (184, 80); s.hero(*HERO); s.foes([(128, 120), (212, 118), (150, 44)]); s.foe(*t, big=True)
    path = seg(HAND, (t[0] - 10, t[1] - 10), 20); ang = math.degrees(math.atan2(path[-1][1] - path[0][1], path[-1][0] - path[0][0]))
    for k in range(3, 20, 3): s.dart(path[k][0], path[k][1] + (k % 2) * 3 - 1, ang, 4, 1.2, 'wind')
    s.trail(path, 'wind', 1, 3)
    for k in range(4): s.spark(t[0] - 6 + (k % 2) * 6, t[1] - 16 + k * 4, 'wind', 3)


# ---------------- Erde ----------------
@opt('geschoss', 'earth', 'A', 'Findling', 'Ein Fels fliegt im hohen Bogen. Sein Schatten warnt, dann schlägt er schwer ein, lässt alle ringsum taumeln und rollt noch ein Stück weiter.')
def _(s):
    t = (150, 96); s.hero(*HERO); s.dark(t[0], t[1], 22, .6); s.ring(t[0], t[1], 22, RAMP['earth'][1], .7)
    s.foes([(140, 88), (164, 92), (148, 106)]); s.foes([(206, 84), (218, 112)])
    lob = Scene.lob(HAND, (t[0], t[1] - 4), 34, 22); s.dash(lob, RAMP['earth'][1], .8); s.rock(lob[12][0], lob[12][1], 9, sh=False)
    s.arrow([(t[0] + 12, t[1]), (t[0] + 30, t[1] - 2), (t[0] + 46, t[1] - 4)]); s.rock(t[0] + 30, t[1] + 2, 5, sh=False)
    s.num(lob[12][0] + 16, lob[12][1] - 8, 1); s.num(t[0] - 24, t[1] - 16, 2); s.num(t[0] + 44, t[1] - 16, 3)


@opt('geschoss', 'earth', 'B', 'Wühldorn', 'Nichts fliegt: Eine Wölbung läuft unter der Erde zum Ziel. Dort bricht ein Felsdorn aus dem Boden und wirft den Gegner in die Luft.')
def _(s):
    t = (172, 88); s.hero(*HERO); path = wavy((HERO[0] + 10, HERO[1] + 2), (t[0] - 8, t[1] + 2), 3, 2, 26)
    for k, p in enumerate(path):
        s.disc(p[0], p[1], 4, RAMP['earth'][3], .9); s.disc(p[0], p[1] - 1, 3, RAMP['earth'][2], .9)
        if k % 3 == 0: s.px(p[0], p[1] - 2, RAMP['earth'][1])
    s.spike(t[0], t[1] + 4, 26, 7); s.spike(t[0] - 9, t[1] + 4, 13, 4, 'earth', -3); s.spike(t[0] + 9, t[1] + 5, 12, 4, 'earth', 3)
    s.spray(t[0], t[1], 16, 6, 16, 'earth', add=False, tones=(1, 2, 3), big=.6)
    s.foe(t[0] + 2, t[1] - 30); s.knock(t[0] + 2, t[1] - 22, 90, 8); s.foes([(206, 110), (140, 56), (214, 66)])


@opt('geschoss', 'earth', 'C', 'Walzstein', 'Eine Steinkugel rollt langsam geradeaus und walzt alles nieder, was im Weg steht. Am Ende bleibt sie als Fels liegen.')
def _(s):
    s.hero(*HERO); y = 92; c = (140, y)
    s.rect(46, y - 3, c[0], y + 7, C(18, 20, 18), .45); s.foes([(84, y + 2), (112, y - 2)], 'd')
    s.spray(100, y + 4, 34, 5, 20, 'earth', add=False, tones=(2, 3))
    s.foes([(176, y - 4), (204, y + 4)]); s.rock(c[0], c[1] + 6, 15); s.ring(c[0], c[1] - 3, 9, RAMP['earth'][0], .5, 1, 1, a0=200, a1=320)
    s.arrow([(c[0] + 20, y - 2), (c[0] + 40, y - 2), (c[0] + 62, y - 2)]); s.foes([(150, 40), (190, 132)])


# ---------------- Licht ----------------
@opt('geschoss', 'light', 'A', 'Sternschnuppe', 'Die Sternschnuppe trifft und markiert ihr Ziel. Einen Moment später fährt ein Lichtstrahl von oben in den Markierten und alle, die bei ihm stehen.')
def _(s):
    t = (166, 92); s.hero(*HERO); s.trail(seg(HAND, up(t), 18), 'light', 2, 2); s.spark(t[0] - 6, t[1] - 8, 'light', 5)
    s.sigil(t[0], t[1], 20, 'light', .9); s.foes([(150, 84), (184, 98)]); s.foe(*t, 'm'); s.pillar(t[0] + 1, t[1], 7, 'light', 0, .8)
    s.foes([(214, 62), (122, 128)]); s.num(104, 84, 1); s.num(t[0] + 18, 20, 2)


@opt('geschoss', 'light', 'B', 'Pilgerlicht', 'Das Licht fliegt zum Gegner, trifft ihn und kehrt als heilender Funke zu dir zurück.')
def _(s):
    t = (182, 76); s.hero(*HERO); s.foes([(140, 122), (214, 112)]); s.foe(*t)
    s.glowline(seg(HAND, up(t), 8), 'light', 1, .5); s.spark(t[0] - 2, t[1] - 8, 'light', 5)
    back = Scene.bez(up(t), (120, 140), (HERO[0] + 6, HERO[1] - 4), 22); s.fly(back, .55, 'light', 'orb', 4)
    s.arrow(back[14:], C(140, 255, 150)); s.heal(HERO[0], HERO[1] - 4, 5); s.num(112, 78, 1); s.num(128, 126, 2)


@opt('geschoss', 'light', 'C', 'Lichtsplitter', 'Der Stern platzt im Ziel und schickt Strahlen nach allen Seiten. Alles in der Nähe des Ziels wird mitgetroffen.')
def _(s):
    t = (148, 84); s.hero(*HERO); s.trail(seg(HAND, up(t), 14), 'light', 2, 2)
    for ang in range(10, 370, 45):
        e = (t[0] + math.cos(math.radians(ang)) * 52, t[1] - 7 + math.sin(math.radians(ang)) * 36); s.beam((t[0], t[1] - 7), e, 1, 'light', .9)
    s.foes([(110, 56), (188, 56), (200, 96), (176, 122), (108, 114)], 'm'); s.foe(*t, 'm'); s.spark(t[0], t[1] - 7, 'light', 8)


# ---------------- Dunkelheit ----------------
@opt('geschoss', 'dark', 'A', 'Nachtfalter', 'Der Falter flattert langsam und findet sein Ziel immer. Stirbt es verflucht, fliegt er zum nächsten Gegner weiter, bis seine Zeit um ist.')
def _(s):
    a, b = (120, 98), (190, 66); s.hero(*HERO); s.foe(*a, 'd'); s.soul(a[0], a[1] - 18); s.foe(*b); s.foes([(160, 124), (214, 112)])
    w1 = wavy(HAND, up(a), 5, 2, 20); s.line(w1, RAMP['dark'][3], .7, 1, True); s.trail(w1, 'dark', 1, 2)
    w2 = wavy(up(a, 10), up(b, 10), 6, 2, 24); s.line(w2[:14], RAMP['dark'][3], .7, 1, True); s.trail(w2[:14], 'dark', 2, 2)
    s.moth(w2[14][0], w2[14][1], 'dark', 6); s.arrow(w2[17:]); s.num(a[0] - 14, a[1] - 22, 1); s.num(b[0] + 14, b[1] - 18, 2)


@opt('geschoss', 'dark', 'B', 'Seelenfresser', 'Ein Schattenmaul frisst sich durch eine Reihe von Gegnern. Mit jedem Gefressenen wird es größer, und du bekommst etwas Leben.')
def _(s):
    s.hero(*HERO); y = 88; s.heal(HERO[0], HERO[1] - 4, 4)
    for x, r in ((82, 5), (116, 8)):
        s.foe(x, y + 2, 'g'); s.disc(x + 8, y - 6, r, RAMP['dark'][3], .35, 1)
    s.glowline(seg(HAND, (140, y - 6), 8), 'dark', 2, .6)
    c = (150, y - 7); r = 13
    s.glow(c[0], c[1], 30, RAMP['dark'][3], 1); s.disc(c[0], c[1], r, INK, 1, 1); s.disc(c[0], c[1], r - 2, RAMP['dark'][3], 1, 1)
    s.poly([(c[0] + 2, c[1]), (c[0] + r + 2, c[1] - 8), (c[0] + r + 2, c[1] + 8)], INK)
    for k in range(4): s.px(c[0] + 4 + k * 3, c[1] - 3 - k * 1.2, WHITE, 1, 1); s.px(c[0] + 4 + k * 3, c[1] + 3 + k * 1.2, WHITE, 1, 1)
    s.px(c[0] - 3, c[1] - 6, RAMP['dark'][0], 1, 2)
    s.foes([(182, y + 2), (212, y + 2)]); s.arrow([(c[0] + 18, c[1]), (c[0] + 30, c[1]), (c[0] + 40, c[1])]); s.foes([(160, 40), (186, 130)])


@opt('geschoss', 'dark', 'C', 'Schattenhaken', 'Der Haken packt den fernsten Gegner und reißt ihn quer durch die Horde zu dir. Alles, was er auf dem Weg streift, wird verflucht.')
def _(s):
    far = (214, 62); s.hero(*HERO); path = seg(HAND, up(far), 24)
    s.foe(*far, 'g'); s.chain(path[:15], 'dark', step=3)
    for p in path[:15:3]: s.glow(p[0], p[1], 6, RAMP['dark'][3], .8)
    s.foes([(170, 92), (198, 86), (184, 60)], 'c'); s.foe(path[15][0], path[15][1] + 9, big=True)
    s.arrow([(path[13][0], path[13][1] - 12), (path[10][0], path[10][1] - 12), (path[7][0], path[7][1] - 12)], RAMP['dark'][1]); s.foes([(110, 124), (96, 56)])
