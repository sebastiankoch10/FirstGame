"""Schritt (passive): your dodge roll does something."""
import math
from kit import RAMP, C, WHITE, INK, SQ, RED, seg, mid, up, wavy, radial, Scene, cast, bubble, roll, statue, hit, shot, HERO as HSPR
from board import form, opt, built

form('schritt', 14, 'Schritt (passiv)', 'Deine Ausweichrolle bewirkt etwas. Sie bleibt die Rolle, aber jedes Element macht aus ihr ein anderes Werkzeug.')
A0, B0 = (64, 108), (150, 86)


def ghost(s, p): s.sprite(HSPR, p[0] + 1, p[1], a=.3, tint=WHITE, tk=.5)


# ---------------- ohne Element ----------------
@opt('schritt', 'steel', 'A', 'Klingenrolle', 'Wie heute: Die Strecke, die du rollst, trifft alle Gegner darauf.')
def _(s):
    F = [mid(A0, B0, .36), mid(A0, B0, .66)]; s.glowline(seg(A0, B0, 8), 'steel', 2); s.foes(F + [(204, 60), (192, 126), (40, 60)]); roll(s, A0, B0)
    for f in F: s.spark(f[0], f[1] - 7, 'steel', 4)


@opt('schritt', 'steel', 'B', 'Riposte', 'Rollst du knapp an einem Angriff vorbei, ist dein nächster Schlag viel stärker.')
def _(s):
    f = (84, 98); t = (178, 84); s.foes([f, t, (216, 122), (120, 132)]); hit(s, A0[0] + 4, A0[1] - 9); roll(s, A0, B0)
    s.ring(B0[0], B0[1] - 8, 13, WHITE, .8, 1, 1.1, True); s.glow(B0[0], B0[1] - 8, 18, RAMP['steel'][1], .6)
    arc = [(B0[0] + 10 + math.cos(math.radians(a)) * 14, B0[1] - 8 + math.sin(math.radians(a)) * 16) for a in range(-60, 61, 15)]
    s.line(arc, WHITE, 1, 2); s.spark(t[0] - 4, t[1] - 8, 'steel', 7); s.num(A0[0] - 16, A0[1] - 26, 1); s.num(B0[0] + 2, B0[1] - 34, 2)


@opt('schritt', 'steel', 'C', 'Zweisprung', 'Du kannst zweimal direkt hintereinander rollen, die zweite Rolle in eine neue Richtung.')
def _(s):
    C0 = (192, 118); s.foes([(88, 98), (164, 68), (120, 128), (216, 70)]); hit(s, A0[0] + 4, A0[1] - 9); hit(s, B0[0] + 4, B0[1] - 9)
    roll(s, A0, B0, hero=False); ghost(s, B0); roll(s, B0, C0, ghost=False)
    s.num(mid(A0, B0)[0], mid(A0, B0)[1] - 30, 1); s.num(mid(B0, C0)[0] + 12, mid(B0, C0)[1] - 26, 2)


# ---------------- Feuer ----------------
@opt('schritt', 'fire', 'A', 'Glutsprung', 'Wo die Rolle endet, platzt eine Glutwolke und zündet alle ringsum.')
def _(s):
    F = [(176, 78), (170, 106), (130, 70)]; s.fire_ground(B0[0], B0[1], 22, n=6); s.ring(B0[0], B0[1], 28, RAMP['fire'][0], 1, 2, SQ, True)
    cast(s, [(F, 'b'), ([(40, 70), (216, 132)], '')], None); roll(s, A0, B0)
    for q in radial(B0, 28, 7, 20): s.burst(q[0], q[1] - 3, 5, 'fire', smoke=False)


@opt('schritt', 'fire', 'B', 'Zeitzünder', 'Wo die Rolle beginnt, bleibt ein Glutkern liegen. Er explodiert einen Moment später, mitten unter denen, die dir nachsetzen.')
def _(s):
    F = [(36, 98), (50, 128), (88, 124), (30, 72)]; s.disc(A0[0], A0[1], 26, RAMP['fire'][3], .3, SQ, True); s.dash(Scene.circ(A0[0], A0[1], 26, 28), RAMP['fire'][1], .9)
    s.foes(F)
    for f in F: s.arrow([mid(up(f), up(A0), .3), mid(up(f), up(A0), .62)], WHITE, .5, 3)
    s.orb(A0[0], A0[1] - 3, 5, 'fire'); roll(s, A0, B0, ghost=False); s.foes([(212, 60)])


@opt('schritt', 'fire', 'C', 'Glutrolle', 'Du rollst als Feuerball. Jeder, durch den du rollst, fängt Feuer, und hinter dir bleibt eine kurze Flammenspur.')
def _(s):
    F = [mid(A0, B0, .34), mid(A0, B0, .64)]
    for q in seg(A0, B0, 7)[:-1]: s.fire_ground(q[0], q[1], 6, n=2, a=.9)
    s.foes(F, 'b'); s.foes([(204, 60), (198, 126), (40, 60)]); ghost(s, A0)
    s.trail(seg(up(mid(A0, B0, .5), 6), up(B0, 6), 8), 'fire', 4, 4); s.hero(*B0); s.orb(B0[0], B0[1] - 7, 10, 'fire', .55)
    s.arrow([(B0[0] + 14, B0[1] - 10), (B0[0] + 32, B0[1] - 15)], WHITE, .8)


# ---------------- Eis ----------------
@opt('schritt', 'ice', 'A', 'Eisbahn', 'Die Rolle lässt eine Eisbahn zurück. Gegner, die darauf treten, rutschen und werden langsam.')
def _(s):
    for q in seg(A0, B0, 9): s.ice_ground(q[0], q[1], 9, .8)
    F = [mid(A0, B0, .3), mid(A0, B0, .58)]; s.foes(F, 's'); s.foes([(40, 76), (212, 122)]); roll(s, A0, B0)
    for f in F: s.arrow([(f[0] + 7, f[1] + 6), (f[0] + 18, f[1] + 3)], WHITE, .6, 3)


@opt('schritt', 'ice', 'B', 'Frostbild', 'Wo die Rolle beginnt, bleibt ein Abbild von dir aus Eis stehen. Die Gegner schlagen darauf ein; zerbricht es, friert es alle ringsum ein.')
def _(s):
    F = [(40, 100), (90, 98), (58, 130)]; s.foes(F[:2], 'i'); statue(s, A0[0], A0[1], 'ice'); s.foes(F[2:])
    s.crystals(A0[0] - 10, A0[1] + 3, 3, 6); s.crystals(A0[0] + 11, A0[1] + 2, 2, 5)
    for q, ang in zip(radial(up(A0, 6), 22, 8, 20, .8), range(20, 380, 45)): s.dart(q[0], q[1], ang, 3, 1.2, 'ice')
    s.dash(Scene.lob(up(A0, 6), up(B0, 6), 10, 14), WHITE, .7); s.hero(*B0); s.foes([(216, 60)])


@opt('schritt', 'ice', 'C', 'Eisriegel', 'Am Ende der Rolle wächst hinter dir ein Riegel aus Eiszacken aus dem Boden und versperrt den Verfolgern den Weg.')
def _(s):
    m = mid(A0, B0, .66); F = [(78, 96), (96, 120), (56, 128)]; s.foes(F, 's')
    for k in range(7): q = (m[0] - 12 + k * 4, m[1] - 24 + k * 8); s.shard(q[0], q[1], 12 + (k % 2) * 4, 3)
    roll(s, A0, B0)
    for f in F[:2]: s.arrow([(f[0] + 8, f[1] - 6), (f[0] + 20, f[1] - 9)], WHITE, .5, 3)


# ---------------- Blitz ----------------
@opt('schritt', 'bolt', 'A', 'Kurzschluss', 'Die Rolle wird ein Blitzsprung: Du bist sofort am Ziel, und die Strecke entlädt sich in alle, die an ihr stehen.')
def _(s):
    F = [(96, 82), (118, 118), (138, 68)]; s.foes(F, 'z'); s.foes([(40, 60), (216, 122)]); ghost(s, A0); a, b = up(A0, 8), up(B0, 8); s.bolt(a, b, 'bolt', 6, 2, 0)
    for f in F: s.bolt(mid(a, b, (f[0] - A0[0]) / (B0[0] - A0[0])), up(f), 'bolt', 3, 1, 0, .8)
    s.hero(*B0); s.spark(B0[0], B0[1] - 8, 'bolt', 6)


@opt('schritt', 'bolt', 'B', 'Stolperdraht', 'Zwischen Anfang und Ende der Rolle bleibt ein Faden aus Blitz gespannt. Wer hindurchläuft, wird betäubt.')
def _(s):
    h = (190, 68); F = [mid(A0, B0, .38), mid(A0, B0, .7)]; s.foes(F, 'z'); s.foes([(44, 68), (74, 134), (30, 104)])
    a, b = up(A0, 5), up(B0, 5); s.bolt(a, b, 'bolt', 2, 1, 0); s.orb(a[0], a[1], 3, 'bolt'); s.orb(b[0], b[1], 3, 'bolt')
    s.dash(Scene.lob(up(A0, 6), up(B0, 6), 12, 14), WHITE, .4); s.dash(seg(up(B0, 6), up(h, 6), 6), WHITE, .4); s.hero(*h)


@opt('schritt', 'bolt', 'C', 'Ladungsdieb', 'Rollst du durch Gegner, nimmst du von jedem eine Ladung mit. Dein nächster Angriff entlädt sie alle als Blitz.')
def _(s):
    F = [mid(A0, B0, t) for t in (.28, .5, .72)]; t = (204, 76); s.foes(F); s.foes([t], 'z'); s.foes([(40, 60), (192, 128)]); roll(s, A0, B0)
    for f in F: s.spark(f[0], f[1] - 13, 'bolt', 2); s.line(seg(up(f, 13), up(B0, 16), 5), RAMP['bolt'][3], .7, 1, True)
    for q in radial(up(B0, 8), 13, 3, 30, 1.): s.orb(q[0], q[1], 2, 'bolt')
    s.bolt((B0[0] + 14, B0[1] - 8), up(t), 'bolt', 5, 2, 0); s.num(mid(A0, B0)[0] - 8, mid(A0, B0)[1] - 34, 1); s.num(mid(B0, t)[0], mid(B0, t)[1] - 24, 2)


# ---------------- Wind ----------------
@opt('schritt', 'wind', 'A', 'Fahrtwind', 'Nach der Rolle bist du kurz viel schneller, und der Luftzug der Rolle schiebt die Gegner an der Strecke auseinander.')
def _(s):
    s.glowline(seg(A0, B0, 8), 'wind', 2, .7)
    for t, sg in ((.3, -1), (.5, 1), (.72, -1)):
        p = mid(A0, B0, t); q = (p[0] + 4, p[1] + sg * 24); s.foe(p[0], p[1], 'g'); s.foe(*q); s.knock(q[0], q[1], 90 * sg, 7)
    roll(s, A0, B0); s.knock(B0[0], B0[1] - 4, -14, 14, RAMP['wind'][1]); s.arrow([(B0[0] + 12, B0[1] - 10), (B0[0] + 44, B0[1] - 19)], WHITE, .8)


@opt('schritt', 'wind', 'B', 'Luftsprung', 'Die Rolle wird ein hoher Sprung über die Gegner hinweg. Wo du landest, fegt ein Windstoß alle weg.')
def _(s):
    M = [(98, 102), (118, 96)]; F = radial(B0, 32, 5, 10); s.foes(M)
    s.ring(B0[0], B0[1], 26, RAMP['wind'][1], .9, 1, SQ, True); s.ring(B0[0], B0[1], 38, RAMP['wind'][2], .5, 1, SQ, True); cast(s, [(F, '')], None)
    for k, f in enumerate(F): s.knock(f[0], f[1], 10 + 72 * k, 7)
    roll(s, A0, B0, 44)


@opt('schritt', 'wind', 'C', 'Windschleppe', 'Die Rolle zieht die Gegner hinter dir her und reiht sie in einer Linie auf, fertig für den nächsten Angriff.')
def _(s):
    h = (198, 74); G = [(56, 68), (96, 134), (116, 58), (160, 128)]; L = [mid(A0, h, t) for t in (.14, .34, .54, .74)]
    for g, l in zip(G, L): s.foe(*g, 'g'); s.arrow([mid(up(g), up(l), .25), mid(up(g), up(l), .75)], RAMP['wind'][1], .7, 3)
    s.trail(seg(up(A0, 6), up(h, 6), 16), 'wind', 3, 4); s.foes(L); s.dash(Scene.lob(up(A0, 6), up(h, 6), 12, 14), WHITE, .5); s.hero(*h)


# ---------------- Erde ----------------
@built('schritt', 'earth', 'Bebenschritt', '', 'Heute bei der Welle einsortiert: Der Boden bricht auf der Rollstrecke auf, alle darauf taumeln. Soll er hierher umziehen, oder wird es einer der drei?')
def _(s): pass


@opt('schritt', 'earth', 'A', 'Erdtaucher', 'Du tauchst in den Boden und kommst am Ziel wieder heraus. Unter der Erde trifft dich nichts; beim Auftauchen fliegen Brocken.')
def _(s):
    s.disc(A0[0], A0[1], 9, INK, .8, SQ); s.ring(A0[0], A0[1], 10, RAMP['earth'][2], .9); s.dash(wavy(A0, B0, 3, 3, 20), RAMP['earth'][1], .7)
    F = [(178, 78), (128, 72), (172, 108)]; s.disc(B0[0], B0[1], 12, RAMP['earth'][3], .9, SQ)
    cast(s, [(F, 'z'), ([(98, 100), (40, 70)], '')], B0); s.spray(B0[0], B0[1] - 10, 24, 14, 22, 'earth', add=False, tones=(1, 2, 3), big=.6)
    for q in radial(B0, 22, 5, 200): s.rock(q[0], q[1] - 10, 3, 'earth', sh=False)


@opt('schritt', 'earth', 'B', 'Prellbock', 'Wo die Rolle beginnt, wächst ein Fels aus dem Boden. Er bleibt stehen und hält Verfolger und Geschosse auf.')
def _(s):
    F = [(34, 106), (44, 128)]; sh = (18, 58); s.foes(F[:1]); s.foe(*sh); s.spike(A0[0] - 9, A0[1] + 1, 13, 3); s.rock(A0[0], A0[1] + 3, 12); s.spike(A0[0] + 10, A0[1] + 4, 10, 3); s.foes(F[1:])
    for f in F: s.spark(f[0] + 11, f[1] - 6, 'earth', 3)
    q = shot(s, up(sh, 6), (A0[0] - 6, A0[1] - 14), 1.); s.spark(q[0], q[1], 'earth', 3)
    s.dash(Scene.lob((A0[0] + 12, A0[1] - 6), up(B0, 6), 10, 14), WHITE, .7); s.hero(*B0); s.foes([(214, 60)])


@opt('schritt', 'earth', 'C', 'Felskugel', 'Du rollst als schwere Felskugel. Wen du triffst, der wird umgeworfen und taumelt.')
def _(s):
    s.crack(seg(A0, B0, 6), 'earth', 1); ghost(s, A0)
    for t, sg in ((.36, -1), (.62, 1)):
        p = mid(A0, B0, t); q = (p[0] + 6, p[1] + sg * 22); s.foe(p[0], p[1], 'g'); s.foe(q[0], q[1], 'z'); s.knock(q[0], q[1], 90 * sg, 6)
    s.foes([(208, 60), (204, 128)]); s.puff(B0[0] - 16, B0[1], 5, C(120, 100, 80), .5); s.puff(B0[0] - 25, B0[1] + 3, 4, C(120, 100, 80), .4)
    s.rock(B0[0], B0[1] + 3, 11); s.arrow([(B0[0] + 15, B0[1] - 6), (B0[0] + 36, B0[1] - 12)], WHITE, .8)


# ---------------- Licht ----------------
@opt('schritt', 'light', 'A', 'Lichtecho', 'Wo die Rolle beginnt, bleibt ein Nachbild aus Licht stehen. Wer es berührt, wird markiert, und du heilst ein wenig.')
def _(s):
    F = [(44, 102), (86, 102)]; s.foes(F, 'm'); statue(s, A0[0], A0[1], 'light', .7); s.foes([(40, 60), (212, 126)])
    s.dash(Scene.lob(up(A0, 6), up(B0, 6), 10, 14), WHITE, .7); s.hero(*B0); s.heal(B0[0], B0[1] - 4, 5)


@opt('schritt', 'light', 'B', 'Dreigestirn', 'Jede Rolle hinterlässt einen Stern am Boden. Drei Sterne verbinden sich zu einem Dreieck, und alles darin wird von oben getroffen.')
def _(s):
    T = [(66, 114), (166, 122), (126, 60)]; s.poly(T, RAMP['light'][2], .2, True)
    for i in range(3): s.glowline(seg(T[i], T[(i + 1) % 3], 6), 'light'); s.sigil(T[i][0], T[i][1], 7, 'light'); s.num(T[i][0] - 14, T[i][1] - 14, i + 1)
    F = [(110, 98), (136, 106), (122, 84)]; s.foes(F, 'm'); s.pillar(F[0][0], F[0][1], 4, 'light', 0, .9); s.pillar(F[1][0], F[1][1], 4, 'light', 0, .6)
    s.foes([(210, 58), (28, 60)]); s.hero(T[2][0] + 12, T[2][1] + 2)


@opt('schritt', 'light', 'C', 'Schutzengel', 'Nach der Rolle umgibt dich einen Moment lang Licht. Der erste Treffer in dieser Zeit schadet dir nicht, sondern heilt dich.')
def _(s):
    f = (176, 86); s.foes([f, (204, 112), (40, 70)]); roll(s, A0, B0); bubble(s, B0[0], B0[1], 14, 'light')
    for sg in (-1, 1): s.poly([(B0[0] + sg * 10, B0[1] - 14), (B0[0] + sg * 26, B0[1] - 26), (B0[0] + sg * 22, B0[1] - 8)], RAMP['light'][1], .5, True)
    hit(s, B0[0] + 15, B0[1] - 10); s.heal(B0[0], B0[1] - 6, 6)


# ---------------- Dunkelheit ----------------
@built('schritt', 'dark', 'Geisterschritt', 'Rollst du durch einen Treffer, ist die Rolle sofort wieder bereit und du heilst.')
def _(s):
    s.foes([(104, 102)]); hit(s, 106, 92); s.trail(seg(up(A0, 6), up(B0, 6), 12), 'dark', 3, 3); roll(s, A0, B0); s.heal(B0[0], B0[1] - 4, 4)
