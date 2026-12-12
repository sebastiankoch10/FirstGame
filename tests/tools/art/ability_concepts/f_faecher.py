"""Faecher: many small things spread out in an arc in front of the hero."""
import math
from kit import RAMP, C, WHITE, INK, SQ, seg, mid, up, wavy, fan, Scene
from board import form, opt, built

form('faecher', 2, 'Fächer', 'Viele kleine Dinge breiten sich im Bogen vor dir aus.')
HERO = (36, 86); HAND = (46, 78)
PACK = [(110, 40), (132, 66), (126, 100), (112, 128), (176, 30), (188, 62), (196, 96), (178, 126)]


# ---------------- ohne Element ----------------
@opt('faecher', 'steel', 'A', 'Klingenfächer', 'Du wirfst fünf Messer im Fächer. Jedes trifft den ersten Gegner auf seiner Bahn. Mit höherem Rang werden es mehr.')
def _(s):
    s.hero(*HERO); T = [(118, 34), (134, 58), (140, 80), (130, 106), (112, 128)]; s.foes(T); s.foes([(196, 50), (204, 100)])
    for k, t in enumerate(T):
        p = s.fly(seg(HAND, up(t), 14), .78 if k % 2 else .9, 'steel', 'blade', 3)
    for t in T[::2]: s.spark(t[0] - 3, t[1] - 7, 'steel', 3)


@opt('faecher', 'steel', 'B', 'Splitterbolzen', 'Ein Bolzen fliegt ein Stück geradeaus und zerplatzt dann in einen Fächer aus Splittern. So reicht der Fächer weit in die Horde.')
def _(s):
    s.hero(*HERO); m = (112, 80); s.fly(seg(HAND, m, 10), 1, 'steel', 'blade', 0); s.spark(m[0], m[1], 'steel', 6)
    T = fan(m, 0, 80, 84, 6); s.foes([(170, 34), (196, 60), (204, 92), (184, 122), (150, 60), (152, 104)])
    for t in T: s.fly(seg(m, t, 12), .8, 'steel', 'dart', 2)
    s.num(84, 66, 1); s.num(128, 60, 2)


@opt('faecher', 'steel', 'C', 'Zwillingsfächer', 'Zwei Fächer zugleich: einer nach vorn und einer in deinen Rücken. Gut, wenn dich die Horde umstellt hat.')
def _(s):
    h = (120, 82); s.hero(*h); o = (h[0], h[1] - 8)
    for ang in (0, 180):
        for t in fan(o, ang, 70, 78, 5): s.fly(seg(o, t, 12), .85, 'steel', 'blade', 3)
    s.foes([(196, 44), (206, 78), (192, 112), (44, 50), (34, 84), (50, 116)])


# ---------------- Feuer ----------------
@opt('faecher', 'fire', 'A', 'Glutsaat', 'Glutkörner fliegen im Bogen auseinander. Wo eines landet, keimt eine Flamme und wächst zu einer kleinen Brandstelle.')
def _(s):
    s.hero(*HERO); T = fan(HAND, 4, 86, 96, 6)
    for k, t in enumerate(T):
        lob = Scene.lob(HAND, t, 16, 14); s.dash(lob, RAMP['fire'][2], .55, 2, 3)
        if k in (1, 4): s.orb(lob[9][0], lob[9][1], 2, 'fire')
        else: s.fire_ground(t[0], t[1] + 3, 7 + (k % 3) * 3, n=2 + k % 3)
    s.foes([(124, 46), (150, 104)], 'b'); s.foes([(170, 60), (196, 96), (140, 132), (200, 34)])


@opt('faecher', 'fire', 'B', 'Glutodem', 'Kein Geschoss: Ein Kegel aus Feuer faucht einen Atemzug lang aus deiner Hand. Was im Kegel steht, brennt lichterloh.')
def _(s):
    s.hero(*HERO)
    for r, sp, tone, a in ((120, 58, 3, .5), (104, 48, 2, .6), (84, 36, 1, .6), (56, 22, 0, .7)): s.cone(HAND[0], HAND[1], 2, sp, r, RAMP['fire'][tone], a, True)
    for k in range(26):
        ang = math.radians(s.rnd.uniform(-26, 30)); r = s.rnd.uniform(30, 118)
        s.flame(HAND[0] + math.cos(ang) * r, HAND[1] + math.sin(ang) * r * SQ + 3, s.rnd.uniform(4, 9), glow=False)
    s.foes([(110, 70), (132, 92), (150, 66), (168, 96), (170, 80)], 'b'); s.foes([(206, 36), (212, 130)])


@opt('faecher', 'fire', 'C', 'Feuerwerk', 'Fünf Raketen fliegen im Fächer und platzen am Ende ihrer Bahn. Jede Explosion trifft alles um sie herum.')
def _(s):
    s.hero(*HERO); T = fan(HAND, 2, 84, 132, 5)
    s.foes([(150, 30), (178, 46), (194, 80), (186, 112), (152, 128), (166, 70)], 'b')
    for k, t in enumerate(T):
        s.trail(seg(HAND, t, 16), 'fire', 2, 1.6)
        s.burst(t[0], t[1], 9 if k % 2 == 0 else 7, 'fire', smoke=False)


# ---------------- Eis ----------------
@opt('faecher', 'ice', 'A', 'Kristallfächer', 'Eine kurze, breite Salve aus Kristallen. Wer nah steht, bekommt mehrere ab und friert sofort ein; weiter hinten werden sie nur langsam.')
def _(s):
    s.hero(*HERO)
    for k, t in enumerate(fan(HAND, 2, 96, 84, 9)): s.fly(seg(HAND, t, 12), .55 + .08 * (k % 3), 'ice', 'dart', 3, 1)
    s.foes([(84, 62), (96, 88), (82, 112)], 'i'); s.foes([(134, 46), (146, 92), (128, 124)], 's'); s.foes([(196, 60), (204, 110)])


@opt('faecher', 'ice', 'B', 'Winteratem', 'Ein Kegel aus Kälte. Gegner darin frieren Stück für Stück ein: vorne sofort, hinten erst nach einem Moment.')
def _(s):
    s.hero(*HERO)
    for r, sp, tone, a in ((122, 60, 3, .35), (100, 52, 2, .3), (72, 40, 1, .3)): s.cone(HAND[0], HAND[1], 2, sp, r, RAMP['ice'][tone], a, True)
    s.spray(HAND[0] + 66, HAND[1] + 2, 56, 26, 70, 'ice', big=.4)
    s.foes([(86, 70), (100, 94)], 'i'); s.foes([(130, 60), (142, 86), (132, 108)], 's'); s.foes([(170, 58), (176, 104)]); s.foes([(210, 30), (214, 132)])
    s.num(92, 50, 1); s.num(140, 40, 2); s.num(178, 40, 3)


@opt('faecher', 'ice', 'C', 'Zackenwall', 'Die Splitter bleiben am Ende ihrer Bahn im Boden stecken und bilden einen Bogen aus Eisstacheln: eine Wand, die die Horde aufhält.')
def _(s):
    s.hero(*HERO); arc = fan(HERO, 2, 100, 86, 12, .9)
    for t in arc[::2]: s.line(seg(HAND, t, 4), RAMP['ice'][3], .4, 1, True)
    for k, t in enumerate(arc):
        s.ice_ground(t[0], t[1] + 2, 6, .6)
    for k, t in enumerate(arc): s.shard(t[0], t[1] + 3, 13 + (k % 2) * 4, 3, 'ice', (k - 5.5) * .5)
    s.foes([(150, 40), (164, 78), (158, 112), (196, 56), (206, 96), (190, 130)])
    for p in ((146, 44), (158, 80), (152, 110)): s.arrow([(p[0] - 4, p[1] - 6), (p[0] - 12, p[1] - 6), (p[0] - 18, p[1] - 6)], WHITE, .6, 3)


# ---------------- Blitz ----------------
@opt('faecher', 'bolt', 'A', 'Gabelblitz', 'Ein Blitz, der sich verzweigt wie ein Baum: Aus einem werden zwei, aus zwei vier. Sofort da, ohne Flug.')
def _(s):
    s.hero(*HERO); a = (92, 80); b = [(134, 52), (136, 108)]; c = [(186, 28), (194, 62), (196, 96), (184, 128)]
    s.bolt(HAND, a, 'bolt', 5, 2, 0)
    for k, q in enumerate(b):
        s.bolt(a, up(q), 'bolt', 5, 1, 0)
        for r in c[k * 2:k * 2 + 2]: s.bolt(up(q), up(r), 'bolt', 4, 1, 0)
    s.foes(b, 'z'); s.foes(c, 'z')


@opt('faecher', 'bolt', 'B', 'Blitzschere', 'Zwei Blitzstrahlen stehen weit auseinander und klappen dann wie eine Schere zusammen. Alles dazwischen wird erfasst.')
def _(s):
    s.hero(*HERO)
    for ang, a in ((-44, .3), (44, .3)): e = (HAND[0] + math.cos(math.radians(ang)) * 150, HAND[1] + math.sin(math.radians(ang)) * 150 * .8); s.dash([HAND, e], RAMP['bolt'][2], .6, 2, 3)
    for ang in (-20, 20):
        e = (HAND[0] + math.cos(math.radians(ang)) * 160, HAND[1] + math.sin(math.radians(ang)) * 160 * .8); s.bolt(HAND, e, 'bolt', 4, 2, 0)
    s.arrow(fan(HAND, -32, 18, 120, 6)[::1], WHITE, .8); s.arrow(fan(HAND, 32, 18, 120, 6)[::-1], WHITE, .8)
    s.foes([(120, 78), (150, 64), (168, 90), (196, 76)]); s.foes([(126, 52), (140, 104)], 'z')


@opt('faecher', 'bolt', 'C', 'Funkennetz', 'Nadeln aus Blitz stecken in den Getroffenen. Einen Moment später entlädt sich zwischen allen Genadelten ein Netz aus Blitzen.')
def _(s):
    s.hero(*HERO); T = [(122, 40), (146, 70), (140, 108), (188, 54), (196, 100)]
    for i in range(len(T)):
        for j in range(i + 1, len(T)):
            if math.hypot(T[i][0] - T[j][0], T[i][1] - T[j][1]) < 76: s.bolt(up(T[i]), up(T[j]), 'bolt', 4, 1, 0, .9)
    s.foes(T, 'z')
    for t in T: s.dart(t[0] - 6, t[1] - 9, 20, 4, 1.2, 'bolt'); s.line(seg(HAND, (t[0] - 10, t[1] - 10), 3), RAMP['bolt'][3], .35, 1, True)
    s.num(90, 56, 1); s.num(170, 84, 2)


# ---------------- Wind ----------------
@opt('faecher', 'wind', 'A', 'Schwalbenflug', 'Viele schnelle Windschwalben. Sie fliegen durch alle Gegner hindurch und drücken jeden ein Stück zurück.')
def _(s):
    s.hero(*HERO); F = [(104, 52), (124, 84), (108, 116), (166, 40), (176, 76), (168, 110)]
    for k, t in enumerate(fan(HAND, 2, 70, 190, 7)):
        path = seg(HAND, t, 20); n = 9 + (k * 5) % 8; s.glowline(path[:n], 'wind', 1, .5); p = path[n]
        s.crescent(p[0], p[1], 5, math.degrees(math.atan2(t[1] - HAND[1], t[0] - HAND[0])), 'wind', 1, 1, 120)
    s.foes(F)
    for f in F: s.knock(f[0] + 4, f[1], 180, 7)


@opt('faecher', 'wind', 'B', 'Sturmfächer', 'Ein einziger Schlag mit einem großen Fächer aus Wind. Er wirft alles im Bogen weit zurück und gegeneinander.')
def _(s):
    s.hero(*HERO)
    for r, a in ((46, 1), (62, .6), (78, .35)): s.crescent(HAND[0] + r - 12, HAND[1], r * .62, 0, 'wind', a, 2 if a == 1 else 1, 130)
    G = [(96, 60), (106, 88), (94, 112)]; F = [(176, 34), (198, 80), (174, 128)]
    for g, f in zip(G, F):
        s.foe(*g, 'g'); s.arrow(seg(up(g), up(f), 8)[2:], WHITE, .7); s.foe(f[0], f[1] - 6); s.knock(f[0], f[1] - 6, math.degrees(math.atan2(f[1] - g[1], f[0] - g[0])), 9)
    s.foe(214, 84, 'd'); s.spark(206, 78, 'wind', 5)


@opt('faecher', 'wind', 'C', 'Federwirbel', 'Federn aus Wind fliegen in weiten Schleifen hinaus, drehen um und kommen von hinten durch die Gegner zu dir zurück.')
def _(s):
    s.hero(*HERO); F = [(126, 46), (150, 84), (130, 120), (186, 62), (184, 108)]; s.foes(F)
    for k, (c1, far, c2) in enumerate((((110, -10), (214, 30), (150, 80)), ((150, 60), (226, 84), (150, 110)), ((110, 170), (214, 138), (150, 90)))):
        out = Scene.bez(HAND, c1, far, 16); back = Scene.bez(far, c2, (HERO[0] + 8, HERO[1] - 4), 16)
        s.line(out, RAMP['wind'][3], .6, 1, True); s.glowline(back[:9], 'wind', 1, .7)
        p, q = back[9], back[8]; s.dart(p[0], p[1], math.degrees(math.atan2(p[1] - q[1], p[0] - q[0])), 5, 1.5, 'wind'); s.arrow(back[10:15], WHITE, .6, 3)
    for f in F[:3]: s.spark(f[0] + 4, f[1] - 7, 'wind', 3)


# ---------------- Erde ----------------
@opt('faecher', 'earth', 'A', 'Geröllwurf', 'Drei schwere Brocken statt vieler kleiner. Sie schlagen auf und rollen dann weiter durch die Horde; wen sie treffen, der taumelt.')
def _(s):
    s.hero(*HERO)
    for k, t in enumerate(fan(HAND, 2, 64, 84, 3)):
        lob = Scene.lob(HAND, t, 18, 14); s.dash(lob, RAMP['earth'][1], .7)
        e = (t[0] + (t[0] - HAND[0]) * .9, t[1] + (t[1] - HAND[1]) * .9); roll = seg(t, e, 10)
        s.spray(mid(t, e, .25)[0], mid(t, e, .25)[1] + 3, 14, 4, 10, 'earth', add=False, tones=(2, 3)); s.rock(roll[5][0], roll[5][1] + 4, 8); s.arrow(roll[7:], WHITE, .7)
    s.foes([(120, 44), (128, 82), (118, 122)], 'z'); s.foes([(196, 26), (212, 84), (198, 136)])


@opt('faecher', 'earth', 'B', 'Dornenfächer', 'Du stampfst auf. Felsdornen brechen im Fächer aus dem Boden, Reihe um Reihe, von nah nach fern, und jede Reihe ist höher.')
def _(s):
    s.hero(*HERO); s.ring(HERO[0], HERO[1], 12, RAMP['earth'][1], .8); s.ring(HERO[0], HERO[1], 18, RAMP['earth'][2], .5)
    for row, (r, n, h) in enumerate(((48, 4, 8), (82, 6, 13), (118, 8, 19))):
        for t in fan(HERO, 2, 76, r, n, .8): s.spike(t[0], t[1] + 2, h, 2.5 + row, 'earth', (t[1] - HERO[1]) * .04)
    s.foes([(112, 58), (126, 100)], 'z'); s.foes([(166, 44), (176, 86), (160, 124)]); s.foes([(214, 60), (216, 112)])
    s.num(84, 44, 1); s.num(124, 30, 2); s.num(170, 18, 3)


@opt('faecher', 'earth', 'C', 'Sandschleier', 'Eine Wolke aus Sand fegt im Bogen hinaus. Wer darin steht, sieht nichts mehr: Er irrt umher und findet dich einige Sekunden nicht.')
def _(s):
    s.hero(*HERO)
    for r, sp, a in ((126, 70, .28), (100, 56, .3), (70, 40, .3)): s.cone(HAND[0], HAND[1], 2, sp, r, RAMP['earth'][1], a)
    s.spray(HAND[0] + 70, HAND[1] + 4, 60, 30, 110, 'earth', add=False, tones=(0, 1, 1, 2), big=.4)
    F = [(110, 60), (132, 96), (160, 56), (172, 106)]
    for k, f in enumerate(F):
        s.foe(f[0], f[1], '', flip=bool(k % 2)); a0 = 40 + k * 90
        s.arrow([(f[0] + math.cos(math.radians(a0 + t)) * 11, f[1] - 8 + math.sin(math.radians(a0 + t)) * 7) for t in range(0, 260, 40)], WHITE, .75, 3)
    s.foes([(214, 40), (216, 126)])


# ---------------- Licht ----------------
@opt('faecher', 'light', 'A', 'Strahlenfächer', 'Dünne Strahlen markieren alles im Bogen. Dann fällt auf jeden Markierten ein Lichtschlag von oben, einer nach dem anderen.')
def _(s):
    s.hero(*HERO); F = [(126, 40), (150, 64), (158, 92), (140, 118), (196, 76)]
    for t in fan(HAND, 2, 64, 190, 6): s.line([HAND, t], RAMP['light'][2], .5, 1, True); s.line([HAND, t], RAMP['light'][1], .35)
    s.foes(F, 'm'); s.pillar(F[0][0], F[0][1], 5, 'light', 0, .9); s.pillar(F[1][0], F[1][1], 4, 'light', 0, .5)
    s.num(F[0][0] + 16, 18, 1); s.num(F[1][0] + 16, 30, 2); s.num(F[2][0] + 14, F[2][1] - 22, 3)


@opt('faecher', 'light', 'B', 'Glanzschwingen', 'Zwei Schwingen aus Licht breiten sich links und rechts von dir aus und schlagen vor dir zusammen. Für jeden Getroffenen heilst du ein wenig.')
def _(s):
    h = (60, 88); o = (h[0] + 6, h[1] - 8)
    for sgn in (-1, 1):
        tip = (o[0] + 96, o[1] + sgn * 56); 
        s.poly([o, (o[0] + 40, o[1] + sgn * 58), tip, (o[0] + 100, o[1] + sgn * 30), (o[0] + 70, o[1] + sgn * 16)], RAMP['light'][2], .3, True)
        for k in range(5):
            e = (o[0] + 52 + k * 13, o[1] + sgn * (58 - k * 8)); s.line([o, e], RAMP['light'][1], .7, 1, True); s.line([mid(o, e, .5), e], RAMP['light'][0], .8)
        s.arrow([(o[0] + 112, o[1] + sgn * 40), (o[0] + 118, o[1] + sgn * 26), (o[0] + 120, o[1] + sgn * 12)], WHITE, .85)
    s.foes([(150, 66), (168, 84), (150, 100), (190, 76), (196, 100)], 'm'); s.hero(*h); s.heal(h[0], h[1] - 4, 5)


@opt('faecher', 'light', 'C', 'Sternensaat', 'Lichtkörner fallen im Bogen zu Boden und bleiben als kleine Sterne liegen. Tritt ein Gegner auf einen, fährt eine Lichtsäule aus ihm hoch.')
def _(s):
    s.hero(*HERO); T = fan(HERO, 2, 80, 98, 6, .85) + fan(HERO, 2, 60, 150, 4, .85)
    for k, t in enumerate(T):
        if k in (1, 7): continue
        s.sigil(t[0], t[1], 6, 'light', .8); s.spark(t[0], t[1] - 1, 'light', 3)
    for k in (1, 7): s.pillar(T[k][0], T[k][1], 5, 'light', 0, .9); s.foe(T[k][0] + 1, T[k][1] + 1, 'm')
    s.foe(208, 56); s.arrow([(200, 54), (190, 56), (180, 60)], WHITE, .7, 3); s.foe(214, 118); s.arrow([(206, 116), (196, 114), (184, 110)], WHITE, .7, 3)


# ---------------- Dunkelheit ----------------
@opt('faecher', 'dark', 'A', 'Nachtkrallen', 'Drei Schattenkrallen reißen dicht vor dir durch die Gegner. Jeder Riss nimmt ihnen Leben und gibt es dir.')
def _(s):
    h = (70, 90); s.hero(*h); s.heal(h[0], h[1] - 4, 5)
    for k, (ox, oy) in enumerate(((44, -34), (58, -4), (44, 26))):
        for j in (-5, 0, 5):
            pts = Scene.bez((h[0] + ox - 16, h[1] + oy - 16 + j), (h[0] + ox + 12, h[1] + oy - 6 + j), (h[0] + ox + 18, h[1] + oy + 14 + j), 10)
            s.line(pts, RAMP['dark'][3], .9, 3, True); s.line(pts, RAMP['dark'][1], .95); s.px(pts[-1][0], pts[-1][1], WHITE)
    s.foes([(112, 60), (128, 90), (112, 120)], 'c'); s.foes([(184, 50), (198, 104)])
    for p in ((104, 66), (116, 92), (104, 116)): s.px(p[0], p[1] - 6, C(255, 110, 120), 1, 2, True); s.glow(p[0], p[1] - 6, 5, C(255, 80, 100), .6)


@opt('faecher', 'dark', 'B', 'Fledermausschwarm', 'Ein Schwarm Fledermäuse fliegt im Fächer aus, beißt die Gegner und kehrt zu dir zurück. Was sie getrunken haben, bringen sie dir als Leben mit.')
def _(s):
    s.hero(*HERO); F = [(126, 40), (150, 66), (154, 98), (134, 124), (192, 80)]; s.foes(F, 'c')
    for k, f in enumerate(F):
        out = seg(HAND, up(f), 10); s.line(out, RAMP['dark'][3], .5, 1, True)
        for p in out[3:9:2]: s.bat(p[0], p[1] + (k % 2) * 3)
        back = Scene.bez(up(f), (mid(f, HERO)[0], mid(f, HERO)[1] + 26), (HERO[0] + 6, HERO[1]), 12)
        if k % 2 == 0:
            s.bat(back[6][0], back[6][1]); s.px(back[6][0] + 2, back[6][1] + 2, C(255, 110, 120), 1, 2, True); s.arrow(back[7:11], C(255, 150, 160), .7, 3)
    s.heal(HERO[0], HERO[1] - 4, 5)


@opt('faecher', 'dark', 'C', 'Totengriff', 'Schattenhände greifen im Bogen aus dem Boden und halten die Gegner fest. Wer gepackt ist, kann sich nicht rühren und ist verflucht.')
def _(s):
    s.hero(*HERO); T = fan(HERO, 2, 84, 96, 5, .85) + fan(HERO, 2, 56, 150, 3, .85)
    for k, t in enumerate(T):
        s.disc(t[0], t[1] + 1, 9, INK, .7); s.disc(t[0], t[1] + 1, 7, RAMP['dark'][3], .6)
        if k in (0, 2, 3, 6): s.foe(t[0] + 1, t[1], 'c'); s.hand(t[0] - 6, t[1] + 3, 'dark', 9); s.hand(t[0] + 7, t[1] + 3, 'dark', 8)
        else: s.hand(t[0], t[1] + 2, 'dark', 12)
    s.foes([(214, 44), (216, 124)])
