"""Kette: something links several enemies or jumps from one to the next."""
import math
from kit import RAMP, C, WHITE, INK, SQ, seg, mid, up, Scene
from board import form, opt, built

form('kette', 4, 'Kette', 'Etwas verbindet mehrere Gegner oder springt von einem zum nächsten.')
HERO = (34, 110)
E4 = [(90, 100), (128, 60), (172, 88), (206, 122)]
E5 = [(92, 104), (120, 62), (164, 50), (198, 86), (160, 122)]


# ---------------- ohne Element ----------------
@opt('kette', 'steel', 'A', 'Sprungklinge', 'Eine Klinge fliegt zum nächsten Gegner und prallt von Gegner zu Gegner weiter. Mit höherem Rang springt sie öfter.')
def _(s):
    s.hero(*HERO); s.foes(E4)
    P = [(HERO[0] + 8, HERO[1] - 8)] + [up(e) for e in E4]
    s.line(P[:3], RAMP['steel'][3], .7, 1); s.trail(seg(P[2], mid(P[2], P[3], .55), 10), 'steel', 2, 1.5)
    s.arrow(seg(mid(P[2], P[3], .62), P[3], 6) + seg(P[3], P[4], 8)[1:])
    b = mid(P[2], P[3], .55); s.blade(b[0], b[1], 35, 6)
    for i in (1, 2): s.spark(P[i][0], P[i][1], 'steel', 4)
    for i in range(1, 5): s.num(P[i][0] + 9, P[i][1] - 10, i)


@opt('kette', 'steel', 'B', 'Kettensichel', 'Du wirfst eine Sichel an einer Kette. Sie springt durch die Gegner; dann reißt du sie zurück, und sie trifft alle auf dem Rückweg ein zweites Mal.')
def _(s):
    s.hero(*HERO); s.foes(E4)
    P = [(HERO[0] + 8, HERO[1] - 8)] + [up(e) for e in E4]
    s.chain(P, 'steel'); s.crescent(P[4][0] + 3, P[4][1] - 2, 7, 40, 'steel')
    for i in (1, 2, 3, 4): s.spark(P[i][0], P[i][1], 'steel', 3)
    s.arrow([(P[4][0] - 6, P[4][1] - 12), (P[3][0] + 8, P[3][1] - 10), (P[2][0] + 6, P[2][1] - 12)], C(255, 220, 140))
    s.num(P[2][0] - 14, P[2][1] - 8, 1); s.num(P[3][0] + 2, P[3][1] - 22, 2)


@opt('kette', 'steel', 'C', 'Pendelklinge', 'Die Klinge springt nur zwischen den zwei stärksten Gegnern hin und her und trifft beide viele Male. Gut gegen Eliten und Bosse.')
def _(s):
    a, b = (104, 74), (188, 96)
    s.hero(*HERO); s.foes([(84, 118), (150, 128), (214, 52)]); s.foe(*a, big=True); s.foe(*b, big=True)
    A, B = up(a, 8), up(b, 8)
    for k, off in enumerate((-9, -3, 3, 9)):
        s.line(Scene.bez(A, (mid(A, B)[0], mid(A, B)[1] + off * 1.6), B), RAMP['steel'][3 if k != 2 else 1], .8 if k == 2 else .5)
    p = Scene.bez(A, (mid(A, B)[0], mid(A, B)[1] + 4.8), B)[11]; s.blade(p[0], p[1], 15, 6)
    s.spark(A[0], A[1], 'steel', 5); s.spark(B[0], B[1], 'steel', 5)
    s.dash([(HERO[0] + 8, HERO[1] - 8), (A[0] - 8, A[1] + 4)], WHITE, .5)


# ---------------- Feuer ----------------
@opt('kette', 'fire', 'A', 'Lunte', 'Eine Zündschnur kriecht am Boden von Gegner zu Gegner. Ist sie am Ende, gehen alle Verbundenen nacheinander in die Luft.')
def _(s):
    s.hero(*HERO)
    P = [HERO] + E5
    path = []
    for i in range(1, len(P)): path += Scene.bez(P[i - 1], (mid(P[i - 1], P[i])[0] + 6, mid(P[i - 1], P[i])[1] + 8), P[i], 10)
    s.line(path[:34], C(30, 22, 20), .9, 2); s.line(path[:34], RAMP['fire'][3], .8)
    s.dash(path[33:], C(120, 100, 80), .9, 2, 2)
    f = path[33]; s.spark(f[0], f[1], 'fire', 5); s.spray(f[0], f[1] - 2, 5, 4, 14, 'fire')
    s.foes(E5[2:]); s.foe(*E5[1], 'b')
    s.burst(E5[0][0], E5[0][1] - 6, 11)
    s.num(E5[0][0] + 14, E5[0][1] - 18, 1); s.num(E5[1][0] + 10, E5[1][1] - 16, 2); s.num(f[0] + 4, f[1] - 12, 3)


@opt('kette', 'fire', 'B', 'Lauffeuer', 'Ein Gegner fängt Feuer. Jeder, der einen Brennenden berührt, brennt auch: Das Feuer frisst sich von selbst durch die Horde.')
def _(s):
    s.hero(*HERO)
    pack = [(96, 92), (108, 80), (112, 100), (124, 90), (126, 72), (138, 104), (140, 84), (152, 70), (156, 96), (170, 84), (174, 110), (188, 96), (196, 74), (208, 108)]
    c = (114, 90)
    for r, a in ((26, .5), (44, .28)): s.ring(c[0], c[1], r, RAMP['fire'][2], a, 1, .75, True)
    s.glow(c[0], c[1], 40, RAMP['fire'][2], .35)
    for p in sorted(pack, key=lambda q: q[1]):
        d = math.hypot(p[0] - c[0], (p[1] - c[1]) / .75)
        s.foe(p[0], p[1], 'b' if d < 30 else '')
    s.arrow([(142, 84), (160, 78), (178, 76)], RAMP['fire'][1]); s.arrow([(140, 100), (158, 106), (176, 112)], RAMP['fire'][1])
    s.orb(62, 100, 3, 'fire'); s.trail(seg((44, 102), (60, 100), 6), 'fire', 2, 1.2)


@opt('kette', 'fire', 'C', 'Feuerseil', 'Ein brennendes Seil spannt sich zwischen vier Gegnern. Sie schleifen es mit sich herum, und alles, was das Seil berührt, fängt Feuer.')
def _(s):
    s.hero(*HERO)
    L = [(92, 70), (150, 54), (200, 96), (136, 118)]
    others = [(118, 60), (176, 74), (170, 108), (112, 96)]
    ropes = []
    for i in range(4):
        a, b = up(L[i], 3), up(L[(i + 1) % 4], 3); ropes.append(Scene.bez(a, (mid(a, b)[0], mid(a, b)[1] + 7), b, 14))
    for r in ropes:
        s.line(r, RAMP['fire'][3], 1, 2); s.line(r, RAMP['fire'][1], 1)
        for p in r[2::3]: s.flame(p[0], p[1] + 1, 5, glow=False)
        for p in r[::4]: s.glow(p[0], p[1], 8, RAMP['fire'][2], .3)
    s.foes(L, 'b'); s.foes(others, 'b')
    s.arrow([(206, 90), (214, 76), (212, 62)]); s.arrow([(84, 70), (74, 80), (72, 94)])


# ---------------- Eis ----------------
@opt('kette', 'ice', 'A', 'Eisfessel', 'Ketten aus Eis schießen von Gegner zu Gegner und frieren sie am Boden fest. Wer gefesselt ist, kommt nicht mehr voran.')
def _(s):
    s.hero(*HERO)
    P = [(HERO[0] + 8, HERO[1] - 6)] + [up(e, 3) for e in E5]
    s.chain(P[1:], 'ice', step=3)
    for p in P[1:]: s.glow(p[0], p[1], 10, RAMP['ice'][2], .35)
    for e in sorted(E5, key=lambda q: q[1]):
        s.ice_ground(e[0], e[1], 10); s.foe(e[0], e[1], 's'); s.shard(e[0] - 7, e[1] + 2, 6, 2); s.shard(e[0] + 7, e[1] + 2, 5, 2)
    s.orb(62, 102, 3, 'ice'); s.trail(seg((44, 104), (60, 102), 6), 'ice', 2, 1.2)


@opt('kette', 'ice', 'B', 'Kältebrücke', 'Der Frost wächst als Kamm aus Kristallen von Gegner zu Gegner. Der Kamm bleibt als Eiswand stehen und sperrt die Horde aus.')
def _(s):
    s.hero(*HERO)
    L = [(96, 58), (124, 84), (150, 110), (182, 124)]
    for i in range(3):
        for p in seg(L[i], L[i + 1], 6)[:-1]: s.ice_ground(p[0], p[1] + 2, 6, .7)
    for i in range(3):
        for k, p in enumerate(seg(L[i], L[i + 1], 5)[1:-1]): s.shard(p[0], p[1] + 2, 12 + (k % 2) * 5, 3, 'ice', 1.5 if k % 2 else -1.5)
    s.foes(L[:3], 'i'); s.foe(*L[3])
    s.arrow([(166, 118), (174, 122), (178, 123)], RAMP['ice'][1])
    s.foes([(170, 62), (196, 82), (212, 56), (220, 104)]); s.arrow([(190, 80), (170, 88), (158, 94)]); s.line([(152, 90), (156, 100)], WHITE, .8); s.line([(150, 96), (160, 94)], WHITE, .8)


@opt('kette', 'ice', 'C', 'Scherbenlauf', 'Der erste Gegner friert ein und zerspringt. Seine Scherben fliegen zum nächsten, der friert und zerspringt ebenso, und so weiter.')
def _(s):
    s.hero(*HERO)
    a, b, c, d = (92, 100), (136, 68), (182, 92), (210, 124)
    s.ice_ground(a[0], a[1], 9, .8); s.spray(a[0], a[1] - 4, 12, 8, 30, 'ice', big=.5)
    for ang in range(0, 360, 45): s.shard(a[0] + math.cos(math.radians(ang)) * 11, a[1] - 4 + math.sin(math.radians(ang)) * 7, 5, 1.5, 'ice', math.cos(math.radians(ang)) * 3)
    fl = seg(up(a), up(b), 8)
    for p in fl[3:8]: s.shard(p[0], p[1] + 3, 5, 1.5, 'ice', 3)
    s.trail(fl, 'ice', 2, 2)
    s.foe(*b, 'i'); s.foe(*c); s.foe(*d)
    s.arrow(seg(up(b, 8), up(c, 8), 6)); s.arrow(seg(up(c, 8), up(d, 8), 6))
    s.num(a[0] - 14, a[1] - 16, 1); s.num(b[0] + 12, b[1] - 16, 2); s.num(c[0] + 12, c[1] - 16, 3)


# ---------------- Blitz (gebaut) ----------------
@built('kette', 'bolt', 'Kettenblitz', 'Der Klassiker: Ein Blitz springt sofort und weit von Gegner zu Gegner, viele Sprünge.')
def _(s):
    s.hero(*HERO); P = [(HERO[0] + 8, HERO[1] - 8)] + [up(e) for e in E5]
    for i in range(len(P) - 1): s.bolt(P[i], P[i + 1], 'bolt', 6)
    s.foes(E5, 'z')


# ---------------- Wind ----------------
@opt('kette', 'wind', 'A', 'Sturmleine', 'Der Wind packt einen Gegner an einer Leine und schleudert ihn im Kreis um dich: Er selbst wird zur Waffe und fegt die anderen um.')
def _(s):
    h = (120, 84); s.foes([(64, 64), (84, 110), (176, 112), (190, 56), (120, 34)])
    orbit = Scene.circ(h[0], h[1] - 4, 62, 40, 150, 395)
    s.line(orbit[:30], RAMP['wind'][3], .55, 3, True); s.line(orbit[8:30], RAMP['wind'][1], .8)
    s.trail(orbit[14:30], 'wind', 2, 3)
    p = orbit[30]
    s.line(seg((h[0], h[1] - 6), (p[0], p[1] - 4), 10), RAMP['wind'][1], .9); s.line(seg((h[0], h[1] - 7), (p[0], p[1] - 5), 10), RAMP['wind'][0], .5, 1, True)
    s.hero(*h); s.foe(p[0], p[1] + 2, '')
    s.arrow(orbit[30:39], WHITE)
    s.spark(176, 104, 'wind', 5); s.knock(190, 118, 60, 10)


@opt('kette', 'wind', 'B', 'Böenwurf', 'Eine Böe wirft den ersten Gegner gegen den zweiten, der fliegt gegen den dritten: Die Gegner treffen sich gegenseitig wie Kegel.')
def _(s):
    s.hero(*HERO)
    a, b, c, d = (86, 102), (130, 76), (172, 96), (206, 64)
    s.foe(*a, 'g'); s.foe(*b, 'g')
    f1 = seg(up(a), up(b), 10); f2 = seg(up(b), up(c), 10)
    s.line(f1, RAMP['wind'][3], .5, 4, True); s.trail(f1, 'wind', 2, 3); s.line(f2[:8], RAMP['wind'][3], .5, 4, True); s.trail(f2[:8], 'wind', 2, 3)
    s.foe(b[0] - 4, b[1] + 1, 'd'); s.foe(f2[7][0], f2[7][1] + 5); s.foe(*c); s.foe(*d)
    s.spark(b[0], b[1] - 6, 'wind', 5); s.arrow(seg(up(c, 9), up(d, 9), 8))
    s.swirl(62, 100, 9, 'wind', 1.4, sq=.8); s.arrow([(46, 102), (58, 100), (72, 100)], RAMP['wind'][1])
    s.num(a[0], a[1] - 22, 1); s.num(b[0] + 6, b[1] - 22, 2); s.num(c[0] + 12, c[1] - 18, 3)


@opt('kette', 'wind', 'C', 'Windknoten', 'Schnüre aus Wind binden fünf Gegner zusammen und ziehen sie auf einen Haufen. Dort trifft alles andere sie auf einmal.')
def _(s):
    s.hero(*HERO)
    c = (150, 88); far = [(98, 60), (206, 54), (212, 118), (104, 124), (156, 36)]
    for p in far:
        s.foe(p[0], p[1], 'g')
        path = Scene.bez(up(p), (mid(p, c)[0] + (p[1] - c[1]) * .25, mid(p, c)[1] - (p[0] - c[0]) * .25), up(c), 14)
        s.line(path, RAMP['wind'][3], .5, 2, True); s.line(path, RAMP['wind'][1], .75); s.arrow(path[8:13], WHITE, .9)
    s.swirl(c[0], c[1] - 2, 22, 'wind', 2.2, a=.45)
    s.foes([(c[0] - 9, c[1] - 2), (c[0] + 8, c[1] - 4), (c[0] - 2, c[1] + 6), (c[0] + 10, c[1] + 5), (c[0] - 1, c[1] - 9)])


# ---------------- Erde ----------------
@opt('kette', 'earth', 'A', 'Prellstein', 'Ein Fels prallt schwer von Gegner zu Gegner und wird mit jedem Aufprall größer. Der letzte Einschlag erschüttert alles ringsum.')
def _(s):
    s.hero(*HERO); s.foe(*E4[0], 'd'); s.foe(*E4[1], 'd'); s.foe(*E4[2]); s.foe(*E4[3]); s.foes([(190, 132), (222, 108), (224, 134)])
    P = [(HERO[0] + 8, HERO[1] - 8)] + [up(e) for e in E4]
    for i in range(3): s.dash(Scene.lob(P[i], P[i + 1], 14), RAMP['earth'][1], .8)
    s.rock(mid(P[0], P[1])[0], mid(P[0], P[1])[1] - 12, 5, sh=False); s.rock(mid(P[1], P[2])[0], mid(P[1], P[2])[1] - 14, 8, sh=False)
    s.rock(mid(P[2], P[3])[0] + 3, mid(P[2], P[3])[1] - 12, 11, sh=False)
    s.dash(Scene.lob(P[3], P[4], 14), WHITE, .7); s.ring(E4[3][0], E4[3][1], 22, RAMP['earth'][1], .9, 1); s.ring(E4[3][0], E4[3][1], 15, RAMP['earth'][2], .7, 1)
    s.dark(E4[3][0], E4[3][1], 12, .5)
    for e in E4[:2]: s.spray(e[0], e[1], 8, 4, 10, 'earth', add=False, tones=(1, 2, 3))


@opt('kette', 'earth', 'B', 'Erdader', 'Ein Riss läuft im Boden von Gegner zu Gegner. Dann bricht der ganze Riss auf einmal auf und trifft auch alles, was dazwischen steht.')
def _(s):
    s.hero(*HERO)
    P = [(HERO[0] + 6, HERO[1])] + E5
    for i in range(len(P) - 1):
        pts = seg(P[i], P[i + 1], 6)
        s.crack(pts, 'earth', 2)
        if i < 3:
            for k, p in enumerate(pts[1:-1]): s.spike(p[0], p[1] + 1, 9 + (k % 2) * 4, 3, 'earth', (k % 3 - 1) * 2)
            s.spray(mid(P[i], P[i + 1])[0], mid(P[i], P[i + 1])[1] - 8, 12, 8, 10, 'earth', add=False, tones=(1, 2, 3), big=.6); s.glow(mid(P[i], P[i + 1])[0], mid(P[i], P[i + 1])[1] - 4, 16, RAMP['earth'][1], .3)
    s.foes(E5[:3], 'z'); s.foes(E5[3:]); s.foes([(108, 84), (146, 58)], 'z')
    s.num(E5[1][0] - 12, E5[1][1] - 18, 1); s.num(E5[4][0] + 12, E5[4][1] - 16, 2)


@opt('kette', 'earth', 'C', 'Klotzkette', 'Jeder Getroffene bekommt einen Felsklotz ans Bein gekettet. Er schleppt sich nur noch langsam voran, und der Klotz rammt seine Nachbarn.')
def _(s):
    s.hero(*HERO)
    L = [(100, 70), (150, 100), (196, 66)]
    for e in L:
        r = (e[0] + 22, e[1] + 8)
        s.line([(r[0] + 8, r[1] + 2), (r[0] + 22, r[1] + 3)], INK, .5, 2)
        s.chain(seg((e[0] + 4, e[1] - 1), (r[0] - 6, r[1] - 2), 4), 'steel', step=2.5); s.rock(r[0], r[1] + 2, 9)
    s.foes(L, 's'); s.foes([(74, 84), (128, 122), (176, 46)])
    for e in L: s.arrow([(e[0] - 8, e[1] - 6), (e[0] - 16, e[1] - 5), (e[0] - 22, e[1] - 4)], WHITE, .7, 3)
    s.rock(64, 96, 4, sh=False); s.trail(seg((44, 102), (60, 97), 5), 'earth', 2, 1.5, add=False)


# ---------------- Licht ----------------
@opt('kette', 'light', 'A', 'Sternzeichen', 'Lichtlinien verbinden die Getroffenen zu einem Sternzeichen. Dann leuchtet die ganze Fläche zwischen ihnen auf und trifft alles darin.')
def _(s):
    s.hero(*HERO)
    L = [(94, 96), (124, 52), (182, 46), (210, 98), (150, 126)]
    s.poly(L, RAMP['light'][2], .22, True); s.poly(L, RAMP['light'][1], .1, True)
    for i in range(5):
        s.line([L[i], L[(i + 1) % 5]], RAMP['light'][2], .7, 3, True); s.line([L[i], L[(i + 1) % 5]], RAMP['light'][0], .9)
    inner = [(132, 84), (160, 70), (172, 100), (146, 104)]
    for p in inner: s.pillar(p[0], p[1], 3, 'light', 0, .55)
    s.foes(inner); s.foes(L, 'm')
    for p in L: s.spark(p[0], p[1] - 4, 'light', 4)


@opt('kette', 'light', 'B', 'Gnadenkette', 'Ein Lichtfunke springt von Gegner zu Gegner und kehrt am Ende zu dir zurück. Für jeden, den er getroffen hat, heilt er dich.')
def _(s):
    s.hero(*HERO); s.foes(E4, 'm')
    P = [(HERO[0] + 8, HERO[1] - 8)] + [up(e) for e in E4]
    for i in range(4): s.line(seg(P[i], P[i + 1], 4), RAMP['light'][2], .5, 2, True); s.line(seg(P[i], P[i + 1], 4), RAMP['light'][1], .7)
    back = Scene.bez(P[4], (130, 150), (HERO[0] + 4, HERO[1] - 2), 20)
    s.line(back[:13], RAMP['light'][2], .45, 2, True); s.trail(back[4:13], 'light', 2, 2)
    s.orb(back[13][0], back[13][1], 4, 'light'); s.arrow(back[14:], C(140, 255, 150))
    s.heal(HERO[0], HERO[1] - 4, 5)


@opt('kette', 'light', 'C', 'Strahlenbaum', 'Der Strahl teilt sich bei jedem Treffer in zwei: aus einem werden zwei, dann vier. Alle Getroffenen sind markiert und bekommen den Schlag von oben.')
def _(s):
    s.hero(*HERO)
    a = (88, 98); b = [(130, 64), (132, 124)]; c = [(176, 40), (184, 76), (180, 108), (176, 138)]
    o = (HERO[0] + 8, HERO[1] - 8)
    def ray(p, q, w): s.line([p, q], RAMP['light'][2], .6, w + 2, True); s.line([p, q], RAMP['light'][0], .95, w)
    ray(o, up(a), 2)
    for k, q in enumerate(b):
        ray(up(a), up(q), 1)
        for r in c[k * 2:k * 2 + 2]: ray(up(q), up(r), 1)
    s.foe(*a, 'm'); s.foes(b, 'm'); s.foes(c, 'm')
    s.pillar(a[0], a[1], 3, 'light', 0, .7); s.num(a[0] - 12, a[1] - 20, 1); s.num(b[0][0], b[0][1] - 22, 2); s.num(c[1][0] + 14, c[1][1] - 12, 3)


# ---------------- Dunkelheit ----------------
@opt('kette', 'dark', 'A', 'Schicksalsband', 'Ein dunkles Band verbindet die Seelen von fünf Gegnern. Was einen von ihnen trifft, trifft die anderen mit.')
def _(s):
    s.hero(*HERO)
    L = E5
    for i in range(len(L)):
        for j in range(i + 1, len(L)):
            a, b = up(L[i], 6), up(L[j], 6); pts = Scene.bez(a, (mid(a, b)[0], mid(a, b)[1] + 5), b, 10)
            s.line(pts, RAMP['dark'][3], .6, 2, True); s.line(pts, RAMP['dark'][2], .45)
    s.foes(L, 'c')
    s.line([(HERO[0] + 10, HERO[1] - 8), (L[0][0] - 8, L[0][1] - 6)], RAMP['steel'][1], .9, 2); s.spark(L[0][0] - 4, L[0][1] - 6, 'steel', 5)
    for e in L[1:]: s.spark(e[0] - 3, e[1] - 6, 'dark', 4)
    s.num(L[0][0] - 2, L[0][1] - 24, 1); s.num(L[3][0] + 12, L[3][1] - 18, 2)


@opt('kette', 'dark', 'B', 'Seuche', 'Ein Fluch befällt einen Gegner. Stirbt er, springt die Seuche auf zwei weitere über; sterben die, auf vier.')
def _(s):
    s.hero(*HERO)
    a = (88, 100); b = [(132, 70), (130, 124)]; c = [(180, 46), (188, 82), (184, 112), (178, 138)]
    s.foe(*a, 'd'); s.soul(a[0], a[1] - 16)
    for q in b:
        pts = Scene.bez(up(a, 12), (mid(a, q)[0], mid(a, q)[1] - 16), up(q, 8), 12)
        s.line(pts, RAMP['dark'][3], .7, 2, True); s.trail(pts, 'dark', 2, 2)
    s.foes(b, 'c')
    for k, q in enumerate(b):
        for r in c[k * 2:k * 2 + 2]: s.arrow(Scene.bez(up(q, 10), (mid(q, r)[0], mid(q, r)[1] - 12), up(r, 10), 10), RAMP['dark'][1], .8)
    s.foes(c)
    s.num(a[0] - 12, a[1] - 22, 1); s.num(b[0][0] - 14, b[0][1] - 14, 2); s.num(c[1][0] + 14, c[1][1] - 12, 3)


@opt('kette', 'dark', 'C', 'Aderlass', 'Dunkle Fäden binden fünf Gegner an dich und saugen ihnen einige Sekunden lang Leben ab. Das Leben fließt zu dir.')
def _(s):
    h = (54, 86); L = [(120, 40), (176, 58), (204, 96), (168, 128), (112, 124)]
    for e in L:
        pts = Scene.bez(up(e, 6), (mid(e, h)[0], mid(e, h)[1] - 14), up(h, 6), 16)
        s.line(pts, RAMP['dark'][3], .8, 2, True); s.line(pts, RAMP['dark'][2], .7)
        for p in pts[3:14:4]: s.px(p[0] - 1, p[1] - 1, C(255, 120, 130), 1, 2, True); s.glow(p[0], p[1], 4, C(255, 80, 100), .5)
    s.foes(L, 'c'); s.hero(*h); s.heal(h[0], h[1] - 4, 5)
    s.arrow([(104, 70), (90, 72), (76, 76)], C(255, 150, 160))
