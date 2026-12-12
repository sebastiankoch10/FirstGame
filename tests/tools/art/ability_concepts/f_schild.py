"""Schild (passive): a hull takes damage for you and recharges."""
import math
from kit import RAMP, C, WHITE, INK, SQ, RED, seg, mid, up, wavy, radial, Scene, cast, bubble, shieldlet, statue, hit, shot, HERO as HSPR
from board import form, opt, built

form('schild', 12, 'Schild (passiv)', 'Eine Hülle fängt Schaden für dich ab und lädt sich wieder auf. Was sie dabei tut und was geschieht, wenn sie bricht, macht den Unterschied.')
P = (104, 96)


# ---------------- ohne Element ----------------
@opt('schild', 'steel', 'A', 'Eisenhülle', 'Wie heute: Der Schild fängt Schaden ab und lädt sich ohne Treffer wieder auf. Zerbricht er, verletzt er nahe Gegner.')
def _(s):
    F = [(140, 90), (150, 118), (70, 80)]; cast(s, [(F, ''), ([(212, 60), (30, 126)], '')], P)
    bubble(s, P[0], P[1], 15, 'steel'); hit(s, P[0] + 16, P[1] - 10); s.spark(P[0] + 15, P[1] - 10, 'steel', 5)


@opt('schild', 'steel', 'B', 'Parade', 'Der Schild hält nur einen Treffer aus, den aber ganz: Er prallt ab, und der Angreifer wird zurückgeworfen. Nach ein paar Sekunden ist der Schild wieder da.')
def _(s):
    g = (130, 94); f = (192, 80); cast(s, [([(70, 76), (84, 124), (214, 126)], '')], P)
    bubble(s, P[0], P[1], 15, 'steel'); s.ring(P[0], P[1] - 8, 20, WHITE, .8, 1, 1.1, True); s.spark(P[0] + 17, P[1] - 10, 'steel', 6)
    s.foe(*g, 'g'); s.dash(Scene.lob(up(g, 6), up(f, 6), 12, 10), WHITE, .6); s.foe(*f); s.knock(f[0], f[1], -12, 10)


@opt('schild', 'steel', 'C', 'Wächterschilde', 'Drei kleine Schilde kreisen um dich. Jeder fängt einen Treffer aus seiner Richtung ab und schlägt Gegner, die er streift.')
def _(s):
    O = radial((P[0], P[1] - 8), 26, 3, 310, .8); s.dash(Scene.circ(P[0], P[1] - 8, 26, 30, 0, 360, .8), RAMP['steel'][2], .5)
    f = (132, 120); sh = (218, 44); cast(s, [([f], ''), ([sh, (50, 120)], '')], P)
    for o in O: shieldlet(s, o[0], o[1], 'steel')
    s.spark(O[1][0] + 8, O[1][1] + 2, 'steel', 4); q = shot(s, up(sh, 6), (O[0][0] + 5, O[0][1] - 2), 1.); s.spark(q[0], q[1], 'steel', 3)


# ---------------- Feuer ----------------
@opt('schild', 'fire', 'A', 'Flammenschild', 'Wer den Schild trifft, fängt Feuer. Zerbricht er, explodiert er und zündet alle ringsum.')
def _(s):
    F = [(136, 94), (126, 120), (74, 86)]; cast(s, [(F, 'b'), ([(212, 60)], '')], P); bubble(s, P[0], P[1], 15, 'fire')
    for q in radial((P[0], P[1] - 8), 15, 7, 200, 1.1)[:5]: s.flame(q[0], q[1], 7)


@opt('schild', 'fire', 'B', 'Glutpanzer', 'Jeder abgefangene Treffer heizt den Schild auf. Glüht er weiß, schießt er einen Feuerstoß auf den letzten Angreifer und alle hinter ihm.')
def _(s):
    F = [(150, 92), (178, 88), (206, 84)]; o = (P[0] + 12, P[1] - 8)
    s.cone(o[0], o[1], -4, 22, 120, RAMP['fire'][2], .35, True); s.cone(o[0], o[1], -4, 10, 120, RAMP['fire'][1], .4, True)
    cast(s, [(F, 'b'), ([(70, 122), (60, 60)], '')], P); bubble(s, P[0], P[1], 15, 'fire'); s.glow(P[0], P[1] - 8, 22, WHITE, .5)
    for q in seg((P[0] + 24, P[1] - 8), (218, 80), 7): s.flame(q[0], q[1] + 2, 6)


@opt('schild', 'fire', 'C', 'Aschemantel', 'Zerbricht der Schild, hüllt dich eine Aschewolke ein. Die Gegner verlieren dich kurz aus den Augen, und wer in der Wolke steht, brennt.')
def _(s):
    for q in radial((P[0], P[1] - 6), 20, 7, 0, .6) + [(P[0], P[1] - 8)]: s.puff(q[0], q[1], 13, C(70, 66, 66), .55)
    s.spray(P[0], P[1] - 8, 30, 16, 26, 'fire', big=.3); s.hero(*P, a=.55); s.foe(124, 102, 'b')
    for k, f in enumerate([(166, 84), (56, 70), (156, 128)]): s.foe(*f); s.wander(f[0], f[1] - 16, k)


# ---------------- Eis ----------------
@built('schild', 'ice', 'Splitterschild', 'Zerbricht der Schild, explodiert er in Eissplitter.')
def _(s):
    cast(s, [([(152, 92), (62, 82)], 's')], P); bubble(s, P[0], P[1], 15, 'ice', .6)
    for q, ang in zip(radial((P[0], P[1] - 8), 28, 8, 0, .8), range(0, 360, 45)): s.dart(q[0], q[1], ang, 4, 1.4, 'ice')


# ---------------- Blitz ----------------
@opt('schild', 'bolt', 'A', 'Blitzableiter', 'Jeder abgefangene Treffer springt als Blitz zum Angreifer zurück und von ihm weiter zu den Nächsten.')
def _(s):
    F = [(138, 94), (172, 76), (184, 114)]; cast(s, [(F, 'z'), ([(60, 70), (64, 126)], '')], P); bubble(s, P[0], P[1], 15, 'bolt'); hit(s, P[0] + 16, P[1] - 10)
    s.bolt((P[0] + 15, P[1] - 10), up(F[0]), 'bolt', 3, 1, 0); s.bolt(up(F[0]), up(F[1]), 'bolt', 5, 1, 0); s.bolt(up(F[0]), up(F[2]), 'bolt', 5, 1, 0)


@opt('schild', 'bolt', 'B', 'Ladeschild', 'Der Schild sammelt, was er abfängt. Dein nächster Angriff entlädt alles auf einmal als Donnerschlag um dich.')
def _(s):
    F = radial(P, 46, 6, 20)
    for r, a in ((30, .5), (50, .9)): s.ring(P[0], P[1], r, RAMP['bolt'][1], a, 1, SQ, True)
    cast(s, [(F, 'z')], P)
    for f in F[::2]: s.bolt(up(P, 8), up(f), 'bolt', 5, 1, 0)
    bubble(s, P[0], P[1], 15, 'bolt')
    for q in radial((P[0], P[1] - 8), 15, 3, 250, 1.1): s.orb(q[0], q[1], 2, 'bolt')
    s.num(P[0] - 24, P[1] - 30, 1); s.num(P[0] + 44, P[1] - 36, 2)


@opt('schild', 'bolt', 'C', 'Funkenkleid', 'Der Schild ist ein Netz aus Funken. Geschosse, die hineinfliegen, zerplatzen, und ein Funke fliegt zum Schützen zurück.')
def _(s):
    sh = [(214, 58), (220, 114)]; cast(s, [(sh[:1], 'z'), (sh[1:], ''), ([(52, 76)], '')], P); bubble(s, P[0], P[1], 17, 'bolt')
    s.ring(P[0], P[1] - 8, 17, RAMP['bolt'][2], .8, 1, .4, True); s.ring(P[0], P[1] - 8, 8, RAMP['bolt'][2], .8, 1, 2.3, True)
    c = (P[0] + 17, P[1] - 12); shot(s, up(sh[1], 6), (P[0] + 44, P[1] - 2), 1.); s.dash(seg(up(sh[0], 6), c, 8)[:4], RED, .6, 2, 2)
    s.spark(c[0], c[1], 'bolt', 5); s.bolt(c, up(sh[0]), 'bolt', 6, 1, 0)


# ---------------- Wind ----------------
@opt('schild', 'wind', 'A', 'Wirbelschild', 'Ein Wirbel um dich lenkt Geschosse ab und stößt Gegner weg, die zu nahe kommen.')
def _(s):
    f = (152, 102); sh = (216, 50); cast(s, [([f], ''), ([sh, (56, 70)], '')], P)
    s.swirl(P[0], P[1] - 8, 20, 'wind', 2.2, 1, .9, 50, 1); s.glow(P[0], P[1] - 8, 24, RAMP['wind'][2], .3); s.knock(f[0], f[1], 5, 9)
    path = Scene.bez(up(sh, 6), (P[0] + 26, P[1] - 26), (P[0] + 6, P[1] - 54), 14); s.dash(path, RED, .7, 2, 2); q = path[-1]; s.disc(q[0], q[1], 2.2, RED, 1, 1)
    s.arrow([q, (q[0] - 12, q[1] - 10)], WHITE, .6, 3)


@opt('schild', 'wind', 'B', 'Federkleid', 'Solange der Schild hält, bist du schneller. Bricht er, trägt dich ein Windstoß ein Stück aus der Gefahr.')
def _(s):
    a = (154, 98); b = (66, 102); cast(s, [([(176, 86), (180, 112), (150, 72), (134, 122)], '')], None)
    s.sprite(HSPR, a[0] + 1, a[1], a=.3, tint=WHITE, tk=.5)
    for k in range(3): s.ring(a[0], a[1] - 8, 13, RAMP['wind'][1], .6, 1, 1.1, True, 40 + k * 120, 110 + k * 120)
    s.trail(seg(up(a, 8), up(b, 8), 14), 'wind', 3, 4); s.glowline(seg((a[0] - 12, a[1] - 8), (b[0] + 12, b[1] - 8), 6), 'wind'); s.hero(*b)
    for q, ang in zip(radial((b[0], b[1] - 8), 14, 4, 30, 1.), (30, 120, 210, 300)): s.dart(q[0], q[1], ang + 90, 3, 1.2, 'wind')


@opt('schild', 'wind', 'C', 'Gegenwind', 'Der Schild steht nur vor dir, als Wand aus Wind. Geschosse von vorn fliegen zum Absender zurück.')
def _(s):
    sh = [(206, 72), (214, 114)]; cast(s, [(sh, ''), ([(46, 60)], '')], P); cy = P[1] - 8
    s.ring(P[0], cy, 24, RAMP['wind'][2], .5, 3, 1.2, True, 305, 415)
    for r in (22, 26): s.ring(P[0], cy, r, RAMP['wind'][1], .9, 1, 1.2, True, 305, 415)
    for k, f in enumerate(sh):
        c = (P[0] + 25, cy + (k * 2 - 1) * 9); s.dash(seg(up(f, 6), c, 8), RED, .5, 2, 2); s.spark(c[0], c[1], 'wind', 3)
        s.arrow(seg((c[0] + 4, c[1] - 4), (f[0] - 10, f[1] - 14), 4), RAMP['wind'][1], .9, 3); s.spark(f[0] - 4, f[1] - 9, 'wind', 3)


# ---------------- Erde, Licht ----------------
@built('schild', 'earth', 'Bollwerk', 'Stehst du still, wird die Hülle zu Fels und du nimmst weniger Schaden.')
def _(s):
    Q = radial(P, 16, 6, 0)
    for q in Q[3:]: s.rock(q[0], q[1], 6)
    cast(s, [([(152, 92), (62, 82)], '')], P)
    for q in Q[:3]: s.rock(q[0], q[1], 6)


@built('schild', 'light', 'Lebensschild', 'Zerbricht der Schild, heilt er dich.')
def _(s):
    cast(s, [([(152, 92), (62, 82)], '')], P); bubble(s, P[0], P[1], 15, 'light', .7); s.heal(P[0], P[1] - 4, 7)


# ---------------- Dunkelheit ----------------
@opt('schild', 'dark', 'A', 'Fluchspiegel', 'Was der Schild abfängt, wird zum Fluch auf den Angreifer: Den Schaden, den er dir zufügen wollte, nimmt er nach und nach selbst.')
def _(s):
    f = (158, 90); cast(s, [([f], 'c'), ([(70, 76), (202, 126), (56, 128)], '')], P); bubble(s, P[0], P[1], 15, 'dark'); hit(s, P[0] + 16, P[1] - 10)
    w = wavy((P[0] + 20, P[1] - 12), up(f, 10), 4, 2, 16); s.glowline(w, 'dark'); s.arrow(w[-3:], RAMP['dark'][1], .9, 3); hit(s, f[0] + 2, f[1] - 9)


@opt('schild', 'dark', 'B', 'Seelenpanzer', 'Der Schild lädt sich nicht von selbst auf. Jede Seele eines Getöteten flickt ihn ein Stück: Wer viel tötet, ist kaum zu verwunden.')
def _(s):
    D = [(162, 82), (178, 118), (58, 72)]; cast(s, [(D, 'd'), ([(214, 60)], '')], P); bubble(s, P[0], P[1], 15, 'dark', 1., 150, 410)
    for d in D:
        path = Scene.bez(up(d, 14), (mid(d, P)[0], mid(d, P)[1] - 36), (P[0], P[1] - 8), 12); s.dash(path[:9], RAMP['dark'][1], .6); q = path[6]; s.soul(q[0], q[1])


@opt('schild', 'dark', 'C', 'Schattenzwilling', 'Zerbricht der Schild, tritt ein Schatten aus dir heraus. Die Gegner greifen ihn an, während du entkommst.')
def _(s):
    a = (152, 96); b = (62, 106); F = [(178, 86), (182, 112), (152, 72), (134, 122)]; cast(s, [(F, '')], None); s.shadow(a[0], a[1], 9); s.sprite(HSPR, a[0] + 1, a[1], a=.95, tint=RAMP['dark'][3], tk=.8); s.glow(a[0], a[1] - 8, 12, RAMP['dark'][2], .3)
    for f in F: s.arrow([mid(up(f), up(a), .3), mid(up(f), up(a), .62)], WHITE, .6, 3)
    s.dash(seg(up(a, 8), up(b, 8), 10), WHITE, .5); s.hero(*b)
