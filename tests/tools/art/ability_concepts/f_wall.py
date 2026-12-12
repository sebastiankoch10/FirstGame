"""Wall (passive): whoever touches or hits you regrets it."""
import math
from kit import RAMP, C, WHITE, INK, SQ, RED, seg, mid, up, wavy, radial, Scene, cast, hit, shot, FOE as FSPR
from board import form, opt, built

form('wall', 15, 'Wall (passiv)', 'Wer dich berührt oder trifft, bereut es. Die Form schützt nicht, sie zahlt heim.')
P = (112, 94)
GREEN = C(140, 255, 150); LIFE = C(255, 120, 130)


def spikes(s, ramp, back, r=11, n=8, h=7):
    for q in sorted(radial(P, r, n, 10), key=lambda q: q[1]):
        if (q[1] <= P[1]) == back: s.spike(q[0], q[1] + 2, h, 2, ramp)


# ---------------- ohne Element ----------------
@opt('wall', 'steel', 'A', 'Stachelkranz', 'Wie heute: Stacheln um deine Füße. Wer dich berührt, nimmt Schaden und wird zurückgestoßen.')
def _(s):
    g = (134, 94); f = (174, 84); spikes(s, 'steel', True); cast(s, [([(70, 76), (90, 126), (216, 126)], '')], P); spikes(s, 'steel', False)
    s.foe(*g, 'g'); s.dash(Scene.lob(up(g, 6), up(f, 6), 8, 8), WHITE, .6); s.foe(*f); s.knock(f[0], f[1], -10, 9); s.spark(g[0] - 6, g[1] - 8, 'steel', 4)


@opt('wall', 'steel', 'B', 'Vergeltung', 'Jede Berührung lädt eine Klinge. Nach fünf Berührungen wirbeln alle fünf einmal um dich und treffen jeden in der Nähe.')
def _(s):
    F = radial(P, 42, 6, 0); cast(s, [(F, '')], P)
    for q, ang in zip(radial(up(P, 8), 26, 5, 20, .8), range(20, 380, 72)): s.blade(q[0], q[1], ang + 90, 6)
    s.arrow(Scene.circ(P[0], P[1] - 8, 34, 8, 200, 290, .8), WHITE, .7)
    for f in F[::2]: s.spark(f[0] - 4, f[1] - 8, 'steel', 4)


@opt('wall', 'steel', 'C', 'Rammsporn', 'Läufst du selbst in einen Gegner, rammst du ihn weg. So wird aus dem Schutz eine Waffe: Du pflügst durch die Horde.')
def _(s):
    a, b = (36, 108), (176, 84); h = mid(a, b, .8); s.glowline(seg(a, h, 6), 'steel', 1, .5)
    for t, sg in ((.22, -1), (.4, 1), (.56, -1), (.7, 1)):
        p = mid(a, b, t); q = (p[0] + 8, p[1] + sg * 24); s.foe(p[0], p[1], 'g'); s.foe(*q); s.knock(q[0], q[1], 90 * sg, 7)
    s.foes([(208, 70), (218, 98)]); s.hero(*h); s.arrow([(h[0] + 12, h[1] - 8), (h[0] + 34, h[1] - 12)], WHITE, .8); s.spark(h[0] + 10, h[1] - 6, 'steel', 4)


# ---------------- Feuer ----------------
@opt('wall', 'fire', 'A', 'Feuerhaut', 'Wer dich berührt, brennt lange. Je mehr dich umringen, desto mehr brennen.')
def _(s):
    F = radial(P, 24, 4, 20); cast(s, [(F, 'b'), ([(172, 68), (40, 60), (216, 128)], '')], P)
    for dx, dy in ((-6, -13), (5, -16), (0, -22), (-3, -5), (6, -7)): s.flame(P[0] + dx, P[1] + dy, 6)
    s.glow(P[0], P[1] - 8, 18, RAMP['fire'][2], .5)


@opt('wall', 'fire', 'B', 'Stichflamme', 'Wer dich trifft, bekommt eine Stichflamme zurück. Sie fährt durch ihn hindurch und trifft auch alle, die hinter ihm stehen.')
def _(s):
    F = [(140, 92), (168, 90), (196, 88)]; o = (P[0] + 8, P[1] - 8)
    s.cone(o[0], o[1], -2, 14, 124, RAMP['fire'][2], .45, True); s.cone(o[0], o[1], -2, 6, 124, RAMP['fire'][0], .5, True)
    cast(s, [(F, 'b'), ([(60, 70), (70, 128)], '')], P); hit(s, P[0] + 10, P[1] - 10)


@opt('wall', 'fire', 'C', 'Glühhaut', 'Mit jeder Berührung wird deine Haut heißer. Glüht sie ganz, brennt alles, was dir nahe kommt, schon bevor es dich erreicht.')
def _(s):
    s.disc(P[0], P[1], 36, RAMP['fire'][2], .22, SQ, True); s.ring(P[0], P[1], 36, RAMP['fire'][1], .8, 1, SQ, True)
    IN = radial(P, 30, 4, 30); OUT = [(198, 68), (28, 78), (192, 132)]; cast(s, [(IN, 'b'), (OUT, '')], P); s.glow(P[0], P[1] - 8, 22, RAMP['fire'][0], .5)
    for f in OUT: s.arrow([mid(up(f), up(P), .2), mid(up(f), up(P), .45)], WHITE, .5, 3)


# ---------------- Eis ----------------
@opt('wall', 'ice', 'A', 'Eiskruste', 'Wer dich berührt, wird langsam. Beim dritten Mal friert er ein.')
def _(s):
    F = radial(P, 24, 3, 350); cast(s, [(F[:2], 's'), (F[2:], 'i'), ([(202, 60), (40, 128)], '')], P); s.crystals(P[0] - 8, P[1] + 3, 3, 5); s.crystals(P[0] + 9, P[1] + 3, 2, 5)
    for k, f in enumerate(F): s.num(f[0] + (14 if f[0] > P[0] else -14), f[1] - 20, k + 1)


@opt('wall', 'ice', 'B', 'Eisigel', 'Bei jeder Berührung schießen Eisnadeln von dir nach allen Seiten.')
def _(s):
    F = radial(P, 48, 6, 15); cast(s, [(F, 's')], P)
    for k in range(12):
        ang = 30 * k + 15; q = radial(up(P, 8), 22 + (k % 2) * 10, 1, ang, .8)[0]; s.dart(q[0], q[1], ang, 4, 1.4, 'ice')
    hit(s, P[0] + 9, P[1] - 10)


@opt('wall', 'ice', 'C', 'Glatteis', 'Um dich ist der Boden spiegelglatt. Gegner, die auf dich zustürmen, rutschen an dir vorbei.')
def _(s):
    s.ice_ground(P[0], P[1], 46, .9)
    for a, c, b in (((28, 70), (104, 74), (204, 58)), ((216, 128), (124, 116), (32, 132))):
        path = Scene.bez(a, c, b, 16); s.foe(*a, 'g'); s.dash(path, WHITE, .6); s.arrow(path[-3:], WHITE, .7, 3); q = path[11]; s.foe(q[0], q[1] + 5)
    s.hero(*P)


# ---------------- Blitz ----------------
@opt('wall', 'bolt', 'A', 'Hochspannung', 'Die Berührung entlädt sich in den Gegner und springt von ihm auf seine Nachbarn.')
def _(s):
    F = [(136, 94), (168, 74), (174, 114)]; cast(s, [(F, 'z'), ([(60, 70), (64, 128), (216, 48)], '')], P)
    s.bolt(up(P, 8), up(F[0]), 'bolt', 3, 2, 0); s.bolt(up(F[0]), up(F[1]), 'bolt', 5, 1, 0); s.bolt(up(F[0]), up(F[2]), 'bolt', 5, 1, 0)


@opt('wall', 'bolt', 'B', 'Schrecksekunde', 'Die erste Berührung betäubt gleich alle Gegner um dich für einen Moment. Danach braucht sie einige Sekunden, bis sie wieder bereit ist.')
def _(s):
    for r, a in ((22, .5), (36, .8), (52, 1.)): s.ring(P[0], P[1], r, RAMP['bolt'][1], a, 1, SQ, True)
    cast(s, [(radial(P, 42, 7, 0), 'z')], P); s.glow(P[0], P[1] - 8, 30, RAMP['bolt'][1], .5)


@opt('wall', 'bolt', 'C', 'Racheblitz', 'Wer dich trifft, wird sofort von einem Blitz aus dem Himmel getroffen, egal wie weit weg er steht. Das trifft auch Schützen.')
def _(s):
    sh = (208, 68); cast(s, [([sh], 'z'), ([(60, 76), (150, 130), (216, 128)], '')], P)
    s.dash(seg(up(sh, 6), (P[0] + 8, P[1] - 10), 10), RED, .6, 2, 2); hit(s, P[0] + 8, P[1] - 10)
    s.bolt((sh[0] - 14, 0), up(sh, 8), 'bolt', 6, 2, 1); s.ring(sh[0], sh[1], 12, RAMP['bolt'][1], .9, 1, SQ, True); s.glow(sh[0], sh[1] - 8, 20, RAMP['bolt'][1], .6)


# ---------------- Wind ----------------
@opt('wall', 'wind', 'A', 'Sturmwand', 'Wer dich berührt, wird weit weggeschleudert.')
def _(s):
    g = (134, 94); f = (214, 70); cast(s, [([(70, 76), (90, 128), (160, 128)], '')], P)
    s.foe(*g, 'g'); path = Scene.lob(up(g, 6), up(f, 6), 22, 14); s.dash(path, WHITE, .6); s.trail(path[4:], 'wind', 2, 3); s.foe(*f); s.knock(f[0], f[1], -14, 14)
    for k in range(2): s.ring(P[0], P[1] - 8, 14 + k * 5, RAMP['wind'][1], .8 - k * .3, 1, 1.1, True, 300, 420)


@opt('wall', 'wind', 'B', 'Windschleuder', 'Wer dich berührt, wird einmal um dich herumgewirbelt und in die anderen Gegner geworfen.')
def _(s):
    G = [(192, 102), (206, 86), (210, 114)]; arc = Scene.circ(P[0], P[1] - 4, 26, 16, 190, 370); cast(s, [([(56, 58), (66, 132)], '')], P)
    s.foe(P[0] - 26, P[1] - 2, 'g'); s.glowline(arc, 'wind'); e = arc[-1]; path = seg(up(e, 4), up(G[0], 6), 8); s.dash(path, WHITE, .6); s.arrow(path[-3:], WHITE, .7, 3)
    m = mid(e, G[0], .5); s.foe(m[0], m[1] + 2); s.foes(G, 'z'); s.spark(G[0][0] - 8, G[0][1] - 8, 'wind', 5)


@opt('wall', 'wind', 'C', 'Hebewind', 'Wer dich berührt, wird hochgehoben und hängt einige Sekunden hilflos in der Luft.')
def _(s):
    L = [(138, 98), (86, 86)]; cast(s, [([(194, 70), (58, 130), (204, 128)], '')], P)
    for l in L:
        s.dark(l[0], l[1], 8, .45); s.tornado(l[0], l[1], 20, 7); s.sprite(FSPR, l[0] + 1, l[1] - 22); s.arrow([(l[0] + 13, l[1] - 12), (l[0] + 13, l[1] - 32)], WHITE, .7, 3)


# ---------------- Erde ----------------
@built('wall', 'earth', 'Dornenwall', 'Dornen verletzen jeden, der dich berührt, und stoßen ihn zurück.')
def _(s):
    spikes(s, 'earth', True, 13, 8, 9); cast(s, [([(156, 92), (62, 86)], '')], P); spikes(s, 'earth', False, 13, 8, 9); s.knock(156, 92, 0, 8)


# ---------------- Licht ----------------
@opt('wall', 'light', 'A', 'Blendlicht', 'Wer dich berührt, wird geblendet und markiert. Auf Markierte fällt kurz darauf ein Lichtschlag.')
def _(s):
    F = radial(P, 26, 3, 340); cast(s, [(F, 'm'), ([(202, 60), (40, 128)], '')], P); s.spark(P[0], P[1] - 10, 'light', 9); s.pillar(F[0][0], F[0][1], 4, 'light', 0, .9)


@opt('wall', 'light', 'B', 'Sühne', 'Wer dich trifft, trägt ein Mal. Stirbt er, bekommst du das Leben zurück, das er dir genommen hat.')
def _(s):
    a = (142, 92); d = (180, 112); cast(s, [([a], 'm'), ([d], 'd'), ([(60, 70), (70, 130), (216, 60)], '')], P); hit(s, P[0] + 9, P[1] - 10)
    path = Scene.bez(up(d, 10), (mid(d, P)[0], mid(d, P)[1] - 34), up(P, 10), 14); s.line(path, GREEN, .7, 1, True)
    for q in path[2:13:2]: s.px(q[0], q[1], GREEN, 1, 2, True)
    s.heal(P[0], P[1] - 4, 6); s.num(a[0] + 14, a[1] - 24, 1); s.num(d[0] + 14, d[1] - 18, 2)


@opt('wall', 'light', 'C', 'Gleißen', 'Je mehr Gegner dich umringen, desto heller leuchtest du. Ab einer Handvoll blendet das Licht sie alle: Sie taumeln und schlagen daneben.')
def _(s):
    F = radial(P, 38, 7, 0)
    for ang in range(0, 360, 20): s.line([radial(up(P, 8), 12, 1, ang, .8)[0], radial(up(P, 8), 58, 1, ang, .8)[0]], RAMP['light'][1], .3, 1, True)
    cast(s, [(F, '')], P); s.glow(P[0], P[1] - 8, 44, RAMP['light'][1], .55)
    for k, f in enumerate(F[::2]): s.wander(f[0], f[1] - 16, k)


# ---------------- Dunkelheit ----------------
@opt('wall', 'dark', 'A', 'Schattendornen', 'Dornen aus Schatten verfluchen jeden, der dich berührt, und geben dir etwas von seinem Leben.')
def _(s):
    F = radial(P, 26, 3, 340); spikes(s, 'dark', True); cast(s, [(F, 'c'), ([(202, 60), (40, 128)], '')], P); spikes(s, 'dark', False)
    for f in F:
        for q in seg(up(f, 8), up(P, 10), 5)[1:5]: s.px(q[0], q[1], LIFE, 1, 1, True)
    s.heal(P[0], P[1] - 4, 4)


@opt('wall', 'dark', 'B', 'Geteiltes Leid', 'Den Schaden, den du nimmst, trägst du nicht allein: Ein Teil geht auf den Angreifer über.')
def _(s):
    f = (168, 86); cast(s, [([f], 'c'), ([(60, 70), (80, 130), (212, 128)], '')], P)
    w = wavy(up(P, 10), up(f, 10), 4, 2.5, 20); s.glowline(w, 'dark', 2); hit(s, P[0] + 6, P[1] - 10); hit(s, f[0] - 2, f[1] - 9)


@opt('wall', 'dark', 'C', 'Seelenpfand', 'Wer dich berührt, verliert ein Stück seiner Seele an dich. Sie kreist um dich und fängt den nächsten Treffer ab.')
def _(s):
    f = (138, 98); sh = (214, 58); cast(s, [([f], 'c'), ([sh, (60, 76), (70, 130)], '')], P); O = radial(up(P, 8), 18, 3, 300, .8)
    s.dash(Scene.circ(P[0], P[1] - 8, 18, 24, 0, 360, .8), RAMP['dark'][1], .4)
    for o in O: s.soul(o[0], o[1])
    a, b = up(f, 12), (P[0] + 16, P[1] - 4); s.dash(seg(a, b, 5), RAMP['dark'][1], .7); s.soul(mid(a, b)[0], mid(a, b)[1])
    q = shot(s, up(sh, 6), (O[0][0] + 3, O[0][1] - 2), 1.); s.spark(q[0], q[1], 'dark', 4)
