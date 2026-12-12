"""Regen: things fall from the sky onto an area."""
import math
from kit import RAMP, C, WHITE, INK, SQ, seg, mid, up, wavy, fan, radial, Scene
from board import form, opt, built

form('regen', 6, 'Regen', 'Dinge fallen vom Himmel auf ein Gebiet.')
HERO = (30, 122); T = (150, 92)
G = [(118, 78), (146, 100), (176, 84), (160, 64), (190, 112), (124, 112)]
def fall(s, x, y, ramp, head='dart', h=46, r=3, lean=10):
    """Something falling to (x, y): streak from above and the head just over the ground."""
    top = (x - lean, y - h); s.line([top, (x - lean * .2, y - 10)], RAMP[ramp][3], .6, 2, True); s.trail(seg(top, (x - lean * .2, y - 10), 8), ramp, 1, 1.5)
    ang = math.degrees(math.atan2(h, lean))
    if head == 'dart': s.dart(x - lean * .15, y - 8, ang, r * 2, 1.6, ramp)
    elif head == 'orb': s.orb(x - lean * .15, y - 8, r, ramp)
    elif head == 'rock': s.rock(x - lean * .15, y - 6, r, ramp, sh=False)
    elif head == 'blade': s.blade(x - lean * .15, y - 9, ang, r * 2, ramp)


# ---------------- ohne Element ----------------
@opt('regen', 'steel', 'A', 'Klingenregen', 'Klingen fallen nacheinander auf die Gegner um das Ziel. Jede trifft einen Gegner; mit höherem Rang fallen mehr.')
def _(s):
    s.hero(*HERO); s.ring(T[0], T[1], 56, WHITE, .3); s.foes(G)
    for k, g in enumerate(G[:4]): fall(s, g[0], g[1] - 4 - k * 6, 'steel', 'blade', 40, 3)
    for g in G[4:]: s.spark(g[0], g[1] - 7, 'steel', 4); s.blade(g[0] - 1, g[1] - 9, 78, 5)


@opt('regen', 'steel', 'B', 'Fallbeil', 'Statt vieler Klingen fällt ein einziges, riesiges Schwert auf den stärksten Gegner. Sein Aufschlag trifft alle, die bei ihm stehen.')
def _(s):
    t = (156, 104); s.hero(*HERO); s.dark(t[0], t[1], 26, .6); s.ring(t[0], t[1], 28, RAMP['steel'][1], .8); s.ring(t[0], t[1], 38, RAMP['steel'][2], .45)
    s.foes([(130, 96), (182, 100), (150, 120)]); s.foe(*t, big=True)
    x = t[0] + 2; s.poly([(x - 7, 0), (x + 7, 0), (x + 7, 58), (x, 72), (x - 7, 58)], RAMP['steel'][2]); s.poly([(x - 7, 0), (x - 2, 0), (x - 2, 64), (x - 7, 58)], RAMP['steel'][0], .9)
    s.line([(x + 7, 0), (x + 7, 58), (x, 72), (x - 7, 58), (x - 7, 0)], INK); s.glow(x, 50, 30, RAMP['steel'][2], .4); s.spark(x, 74, 'steel', 6)


@opt('regen', 'steel', 'C', 'Eisenvorhang', 'Eine ganze Reihe Klingen fällt nebeneinander wie ein Vorhang, und der Vorhang wandert über das Gebiet. Er trifft jeden, über den er zieht.')
def _(s):
    s.hero(*HERO); a, b = (128, 52), (150, 128)
    s.foes([(84, 70), (100, 104)], 'd'); s.foes([(176, 70), (198, 96), (184, 124)])
    for k, p in enumerate(seg(a, b, 9)):
        s.line([(p[0], p[1] - 44), (p[0], p[1] - 8)], RAMP['steel'][3], .6, 2, True); s.blade(p[0], p[1] - 8, 90, 6); s.spark(p[0], p[1], 'steel', 2)
    for p in (mid(a, b, .2), mid(a, b, .8)): s.arrow([(p[0] + 8, p[1] - 4), (p[0] + 22, p[1] - 4), (p[0] + 34, p[1] - 4)], WHITE, .85)


# ---------------- Feuer ----------------
@opt('regen', 'fire', 'A', 'Glutregen', 'Wenige große Glutbrocken fallen ins Gebiet. Jeder lässt eine Brandstelle zurück, die noch eine Weile brennt.')
def _(s):
    s.hero(*HERO); s.fire_ground(124, 104, 15, n=4); s.fire_ground(184, 108, 13, n=3)
    s.foes([(118, 98), (190, 104)], 'b'); s.foes([(150, 78), (166, 116), (206, 76)])
    fall(s, 152, 86, 'fire', 'orb', 52, 6, 22); fall(s, 208, 84, 'fire', 'orb', 30, 5, 14); s.dark(152, 88, 10, .5); s.dark(206, 84, 8, .4)


@opt('regen', 'fire', 'B', 'Feuerstern', 'Ein einziger großer Meteor. Sein Schatten wächst lange als Warnung, dann schlägt er ein: eine riesige Explosion, und der Krater brennt.')
def _(s):
    s.hero(*HERO); c = (156, 98); s.dark(c[0], c[1], 44, .65); s.ring(c[0], c[1], 46, RAMP['fire'][2], .8, 1, add=True); s.ring(c[0], c[1], 30, RAMP['fire'][3], .7, 1, add=True)
    s.foes([(132, 90), (158, 108), (182, 92), (150, 78), (176, 116)])
    m = (104, 30); s.line([(40, -16), m], RAMP['fire'][3], .7, 9, True); s.line([(56, -6), m], RAMP['fire'][2], .7, 5, True); s.trail(seg((50, -10), m, 14), 'fire', 4, 5)
    s.orb(m[0], m[1], 12, 'fire'); s.arrow(seg((m[0] + 14, m[1] + 16), (c[0] - 12, c[1] - 14), 6), WHITE, .7); s.num(c[0] + 50, c[1] - 30, 1); s.num(m[0] + 20, m[1] - 10, 2)


@opt('regen', 'fire', 'C', 'Ascheregen', 'Kein einzelner Einschlag: Ein feiner Regen aus Funken fällt lange über ein weites Gebiet. Alles darin fängt nach und nach Feuer.')
def _(s):
    s.hero(*HERO); c = (146, 86); s.disc(c[0], c[1], 88, RAMP['fire'][3], .16, .62, True)
    for _ in range(90):
        x, y = c[0] + s.rnd.uniform(-84, 84), c[1] + s.rnd.uniform(-70, 44); s.line([(x - 2, y - 6), (x, y)], RAMP['fire'][s.rnd.choice((1, 2, 2))], s.rnd.uniform(.4, .9), 1, True)
    F = [(84, 70), (116, 104), (150, 60), (160, 100), (196, 82), (204, 118), (112, 44)]
    for k, f in enumerate(sorted(F, key=lambda q: q[1])): s.foe(f[0], f[1], 'b' if k % 3 != 2 else '')
    for p in ((100, 86), (176, 70), (140, 120)): s.flame(p[0], p[1], 5, glow=False)


# ---------------- Eis ----------------
@opt('regen', 'ice', 'A', 'Hagelschlag', 'Sehr viele kleine Hagelkörner. Wo sie liegen bleiben, wird der Boden glatt: Gegner rutschen und kommen kaum voran.')
def _(s):
    s.hero(*HERO); c = (150, 92); s.ice_ground(c[0], c[1], 66, .8)
    for _ in range(60):
        x, y = c[0] + s.rnd.uniform(-60, 60), c[1] + s.rnd.uniform(-60, 30); s.line([(x - 2, y - 7), (x, y)], RAMP['ice'][1], .6, 1, True); s.px(x, y, WHITE, 1, 2 if s.rnd.random() < .4 else 1)
    F = [(112, 84), (150, 70), (184, 96), (140, 112), (170, 118)]; s.foes(F, 's')
    for f in F[:3]: s.line([(f[0] + 6, f[1] + 1), (f[0] + 18, f[1] + 3)], WHITE, .6); s.line([(f[0] + 6, f[1] - 2), (f[0] + 14, f[1] - 1)], WHITE, .4)


@opt('regen', 'ice', 'B', 'Gletscherfall', 'Riesige Eiszapfen fallen und bleiben als Säulen im Boden stecken. Sie versperren den Weg und kühlen alle in ihrer Nähe.')
def _(s):
    s.hero(*HERO); P = [(118, 96), (168, 78), (190, 118)]
    for p in P: s.ice_ground(p[0], p[1], 18, .7)
    s.foes([(140, 70), (146, 112), (206, 92)], 's')
    for p in sorted(P, key=lambda q: q[1]): s.shard(p[0], p[1] + 3, 40, 8, 'ice', 2); s.shard(p[0] - 9, p[1] + 3, 12, 3, 'ice', -2); s.shard(p[0] + 9, p[1] + 4, 10, 3, 'ice', 2)
    s.dark(82, 74, 12, .55); s.poly([(70, 2), (86, 2), (80, 40)], RAMP['ice'][2]); s.poly([(70, 2), (77, 2), (80, 40)], RAMP['ice'][0], .8); s.arrow([(80, 44), (81, 56), (82, 66)], WHITE, .8, 3)
    s.foe(218, 60); s.arrow([(210, 58), (200, 62), (190, 68)], WHITE, .6, 3)


@opt('regen', 'ice', 'C', 'Schneetreiben', 'Dichter Schnee fällt über dem Gebiet. Wer darin steht, wird immer langsamer, bis er einfriert, und Gefrorene zerspringen am Ende.')
def _(s):
    s.hero(*HERO); c = (150, 88); s.disc(c[0], c[1], 78, RAMP['ice'][0], .2, .62)
    for _ in range(150): s.px(c[0] + s.rnd.uniform(-76, 76), c[1] + s.rnd.uniform(-66, 44), WHITE, s.rnd.uniform(.5, 1), 2 if s.rnd.random() < .3 else 1)
    s.foes([(92, 86), (204, 70)], 's'); s.foes([(138, 74), (166, 104)], 'i')
    e = (128, 116); s.spray(e[0], e[1] - 5, 14, 9, 30, 'ice', big=.5)
    for ang in range(0, 360, 60): s.dart(e[0] + math.cos(math.radians(ang)) * 13, e[1] - 5 + math.sin(math.radians(ang)) * 8, ang, 3, 1.2)
    s.num(92, 62, 1); s.num(152, 50, 2); s.num(e[0] - 22, e[1] - 10, 3)


# ---------------- Blitz ----------------
@opt('regen', 'bolt', 'A', 'Gewitter', 'Eine Gewitterwolke zieht über dem Ziel auf. Blitze schlagen zufällig in die Gegner darunter ein, und jeder Einschlag betäubt.')
def _(s):
    s.hero(*HERO); F = [(112, 96), (150, 112), (186, 92), (206, 120), (130, 124)]
    s.cloud(118, 18, 46); s.cloud(170, 14, 52); s.cloud(146, 24, 40)
    for f in F[:3]: s.bolt((f[0] + 6, 26), up(f, 9), 'bolt', 6, 1, 1); s.ring(f[0], f[1], 10, RAMP['bolt'][1], .8, 1, add=True)
    s.foes(F[:3], 'z'); s.foes(F[3:])


@opt('regen', 'bolt', 'B', 'Blitzrute', 'Ein Stab fällt vom Himmel und bleibt im Boden stecken. Blitze schlagen in den Stab und springen von dort auf alle Gegner in seiner Nähe.')
def _(s):
    s.hero(*HERO); c = (152, 94); F = radial(c, 44, 6, 20, .7)
    s.bolt((c[0] + 10, -4), (c[0], c[1] - 30), 'bolt', 8, 2, 2)
    for f in F: s.bolt((c[0], c[1] - 26), up(f, 8), 'bolt', 5, 1, 0)
    s.foes(F, 'z'); s.line([c, (c[0], c[1] - 30)], RAMP['steel'][3], 1, 3); s.line([c, (c[0], c[1] - 30)], RAMP['steel'][0], 1); s.orb(c[0], c[1] - 31, 4, 'bolt')
    s.ring(c[0], c[1], 8, RAMP['steel'][2], .7); s.foes([(216, 56), (96, 46)])


@opt('regen', 'bolt', 'C', 'Sturmwolke', 'Die Wolke hängt nicht über dem Gegner, sondern über dir, und zieht mit dir mit. Wer dir zu nahe kommt, bekommt einen Blitz ab.')
def _(s):
    h = (112, 110); s.ring(h[0], h[1], 50, RAMP['bolt'][2], .45, 1, .62, True)
    N = [(82, 86), (148, 92), (126, 136)]
    for f in N: s.bolt((mid(h, f, .35)[0], 44), up(f, 9), 'bolt', 5, 1, 0)
    s.foes(N, 'z'); s.foes([(196, 70), (210, 124), (40, 60)]); s.hero(*h)
    s.cloud(h[0] - 4, 34, 40); s.cloud(h[0] + 18, 30, 34)
    s.arrow([(h[0] + 14, h[1] - 6), (h[0] + 30, h[1] - 10), (h[0] + 44, h[1] - 14)], WHITE, .8); s.arrow([(h[0] + 44, 26), (h[0] + 58, 22), (h[0] + 70, 18)], WHITE, .8)


# ---------------- Wind ----------------
@opt('regen', 'wind', 'A', 'Fallwind', 'Eine Faust aus Luft drückt von oben auf das Gebiet. Sie presst die Gegner zu Boden und schleudert sie nach allen Seiten auseinander.')
def _(s):
    s.hero(*HERO); c = (150, 94)
    for x in (c[0] - 16, c[0], c[0] + 16):
        s.line([(x, 0), (x, c[1] - 16)], RAMP['wind'][3], .7, 5, True); s.line([(x, 0), (x, c[1] - 16)], RAMP['wind'][1], .6, 1, True)
    s.arrow([(c[0], 30), (c[0], 50), (c[0], 70)], WHITE, .9, 5)
    for r, a in ((20, .9), (38, .6), (58, .35)): s.ring(c[0], c[1], r, RAMP['wind'][1], a, 1, .62, True)
    for ang in range(20, 380, 60):
        g = (c[0] + math.cos(math.radians(ang)) * 18, c[1] + math.sin(math.radians(ang)) * 11); f = (c[0] + math.cos(math.radians(ang)) * 66, c[1] + math.sin(math.radians(ang)) * 40)
        s.foe(g[0], g[1], 'g'); s.foe(f[0], f[1]); s.knock(f[0], f[1], math.degrees(math.atan2(f[1] - g[1], f[0] - g[0])), 8)


@opt('regen', 'wind', 'B', 'Himmelsgriff', 'Ein Rüssel aus Wind senkt sich herab, hebt die Gegner hoch in die Luft und lässt sie wieder fallen. Der Sturz ist der Schaden.')
def _(s):
    s.hero(*HERO); c = (140, 104)
    for p in ((126, 100), (150, 108), (140, 92)): s.dark(p[0], p[1], 8, .55)
    s.tornado(c[0], c[1] + 4, 96, 22)
    for p in ((126, 44), (154, 30), (138, 64)): s.foe(*p)
    f = (200, 110); s.foe(f[0], f[1] - 26, 'g'); s.arrow([(f[0], f[1] - 30), (f[0], f[1] - 20), (f[0], f[1] - 10)], WHITE, .9); s.foe(*f, 'd'); s.ring(f[0], f[1], 14, RAMP['wind'][1], .8, 1, add=True)
    s.num(110, 50, 1); s.num(f[0] + 18, f[1] - 30, 2)


@opt('regen', 'wind', 'C', 'Schrägregen', 'Windsicheln segeln schräg vom Himmel, setzen auf und gleiten dann flach weiter durch die Horde. Jede trifft alles auf ihrer Bahn.')
def _(s):
    s.hero(*HERO); F = [(150, 76), (178, 100), (204, 76), (166, 124), (212, 118)]; s.foes(F)
    for k, (x, y) in enumerate(((100, 70), (112, 96), (96, 120))):
        s.glowline([(x - 54, y - 56), (x, y - 4)], 'wind', 1, .6); s.spark(x, y - 2, 'wind', 3)
        run = seg((x, y - 4), (x + 120, y - 4), 12); s.glowline(run[:6 + k], 'wind', 1, .8); p = run[6 + k]; s.crescent(p[0], p[1], 7, 0, 'wind'); s.arrow(run[8 + k:], WHITE, .6, 3)
    s.num(64, 30, 1); s.num(128, 56, 2)


# ---------------- Erde ----------------
@opt('regen', 'earth', 'A', 'Steinschlag', 'Wenige schwere Felsen. Ihre Schatten warnen, dann schlagen sie ein, und alle im Einschlag taumeln.')
def _(s):
    s.hero(*HERO); P = [(120, 92), (164, 108), (196, 82)]
    for p in P: s.dark(p[0], p[1], 18, .6); s.ring(p[0], p[1], 18, RAMP['earth'][1], .7)
    s.foes([(116, 88), (170, 104), (192, 78), (146, 76)])
    fall(s, P[0][0], P[0][1] - 22, 'earth', 'rock', 44, 9, 8); fall(s, P[2][0], P[2][1] - 40, 'earth', 'rock', 30, 8, 6)
    s.rock(P[1][0], P[1][1] + 2, 10); s.spray(P[1][0], P[1][1], 20, 8, 22, 'earth', add=False, tones=(1, 2, 3), big=.6); s.foe(P[1][0] + 16, P[1][1] + 6, 'z')


@opt('regen', 'earth', 'B', 'Menhir', 'Ein einzelner Fels fällt und bleibt als Hindernis stehen. Solange er steht, geht von ihm jede Sekunde ein Beben aus, das alle ringsum taumeln lässt.')
def _(s):
    s.hero(*HERO); c = (152, 104)
    for r, a in ((24, .9), (40, .6), (58, .35)): s.ring(c[0], c[1], r, RAMP['earth'][1], a, 1, .62)
    for ang in range(0, 360, 45): s.crack(seg((c[0] + math.cos(math.radians(ang)) * 12, c[1] + math.sin(math.radians(ang)) * 7), (c[0] + math.cos(math.radians(ang)) * 30, c[1] + math.sin(math.radians(ang)) * 18), 3), 'earth', 1)
    s.foes([(116, 86), (190, 96)], 'z')
    s.shadow(c[0], c[1], 18); s.poly([(c[0] - 12, c[1] + 4), (c[0] - 10, c[1] - 40), (c[0] - 2, c[1] - 52), (c[0] + 9, c[1] - 44), (c[0] + 13, c[1] + 4)], RAMP['earth'][2])
    s.poly([(c[0] - 12, c[1] + 4), (c[0] - 10, c[1] - 40), (c[0] - 2, c[1] - 52), (c[0] - 1, c[1] + 4)], RAMP['earth'][1]); s.line([(c[0] - 12, c[1] + 4), (c[0] - 10, c[1] - 40), (c[0] - 2, c[1] - 52), (c[0] + 9, c[1] - 44), (c[0] + 13, c[1] + 4)], INK)
    s.foes([(140, 126), (176, 124)], 'z'); s.foe(214, 70)


@opt('regen', 'earth', 'C', 'Geröllhalde', 'Die Felsen fallen an einem Rand des Gebiets und rollen dann als Lawine quer hindurch. Wer im Weg steht, wird überrollt.')
def _(s):
    s.hero(*HERO)
    for k, y in enumerate((64, 86, 108, 128)):
        fall(s, 92 + k * 3, y - 14, 'earth', 'rock', 26, 5, 6) if k % 2 == 0 else None
        x = 120 + (k * 17) % 30; s.spray(x - 16, y + 3, 16, 3, 10, 'earth', add=False, tones=(2, 3)); s.rock(x, y + 3, 7 + k % 2 * 2)
        s.arrow([(x + 12, y - 2), (x + 26, y - 2), (x + 40, y - 2)], WHITE, .7, 3)
    s.foes([(104, 100), (112, 74)], 'd'); s.foes([(180, 70), (196, 96), (184, 122), (214, 112)])
    s.num(84, 34, 1); s.num(160, 46, 2)


# ---------------- Licht (gebaut) ----------------
@built('regen', 'light', 'Sternenfall', 'Lichtsäulen zeigen, wo es einschlägt; dann fallen die Sterne auf die Gegner um das Ziel.')
def _(s):
    s.hero(*HERO)
    for g in G[:4]: s.pillar(g[0], g[1], 3, 'light', 0, .5)
    s.foes(G, 'm'); fall(s, G[1][0], G[1][1] - 16, 'light', 'orb', 40, 4, 12); fall(s, G[3][0], G[3][1] - 30, 'light', 'orb', 26, 4, 10)


# ---------------- Dunkelheit ----------------
@opt('regen', 'dark', 'A', 'Schwarzer Regen', 'Schwarze Tropfen verfluchen alle unter der Wolke. Stirbt ein Verfluchter, zieht die Wolke von selbst zum nächsten Gegner weiter.')
def _(s):
    s.hero(*HERO); c = (128, 96); F = [(112, 92), (140, 104), (128, 118)]
    s.cloud(110, 22, 44); s.cloud(146, 18, 46)
    for _ in range(40):
        x, y = c[0] + s.rnd.uniform(-34, 34), s.rnd.uniform(34, 112); s.line([(x, y - 6), (x, y)], RAMP['dark'][2], s.rnd.uniform(.5, 1), 1, True)
    s.disc(c[0], c[1] + 6, 40, RAMP['dark'][3], .25, .6, True)
    s.foes(F[:2], 'c'); s.foe(*F[2], 'd'); s.soul(F[2][0], F[2][1] - 16)
    s.foes([(198, 84), (212, 108), (190, 118)]); s.arrow([(172, 18), (186, 20), (200, 24)], WHITE, .85)


@opt('regen', 'dark', 'B', 'Schattennägel', 'Dunkle Nägel fallen und nageln die Schatten der Gegner am Boden fest. Wessen Schatten festgenagelt ist, der kann nicht mehr weg.')
def _(s):
    s.hero(*HERO); F = [(112, 84), (150, 104), (186, 82), (170, 124)]
    for f in F:
        sh = (f[0] + 14, f[1] + 3); s.disc(sh[0] - 4, sh[1], 13, INK, .75, .35)
        s.line([(sh[0] + 2, sh[1] - 16), (sh[0], sh[1])], RAMP['dark'][3], 1, 3); s.line([(sh[0] + 2, sh[1] - 16), (sh[0], sh[1])], RAMP['dark'][1], 1); s.line([(sh[0] - 2, sh[1] - 16), (sh[0] + 5, sh[1] - 16)], RAMP['dark'][0])
        s.glow(sh[0], sh[1] - 6, 10, RAMP['dark'][3], .9)
    s.foes(F, 'c'); fall(s, 216, 70, 'dark', 'dart', 44, 4, 6); s.foe(206, 72)


@opt('regen', 'dark', 'C', 'Neumond', 'Ein schwarzer Mond senkt sich langsam über das Gebiet. Je tiefer er sinkt, desto stärker zieht er die Gegner unter sich; dann schlägt er auf.')
def _(s):
    s.hero(*HERO); c = (150, 104); m = (150, 44)
    s.dark(c[0], c[1], 40, .75); s.ring(c[0], c[1], 44, RAMP['dark'][2], .6, 1, .62, True)
    for ang in range(15, 375, 60):
        far = (c[0] + math.cos(math.radians(ang)) * 68, c[1] + math.sin(math.radians(ang)) * 36); near = (c[0] + math.cos(math.radians(ang)) * 28, c[1] + math.sin(math.radians(ang)) * 15)
        s.foe(far[0], far[1], 'g'); s.arrow([up(far), mid(up(far), up(near), .6)], RAMP['dark'][1], .8, 3); s.foe(near[0], near[1], 'c')
    s.glow(m[0], m[1], 44, RAMP['dark'][3], 1); s.disc(m[0], m[1], 21, RAMP['dark'][1], 1, 1); s.disc(m[0], m[1], 19, INK, 1, 1); s.disc(m[0] - 5, m[1] - 5, 9, RAMP['dark'][3], .35, 1)
    s.arrow([(m[0] + 30, m[1] - 4), (m[0] + 30, m[1] + 12), (m[0] + 30, m[1] + 28)], WHITE, .85)
