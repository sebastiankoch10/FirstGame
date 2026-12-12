"""Nova: a ring spreads out from the hero."""
import math
from kit import RAMP, C, WHITE, INK, SQ, seg, mid, up, wavy, fan, radial, Scene
from board import form, opt, built

form('nova', 5, 'Nova', 'Ein Ring breitet sich vom Helden nach allen Seiten aus.')
H = (120, 84); O = (120, 76); Q = .62
ENC = [(58, 62), (88, 36), (152, 34), (186, 58), (196, 100), (160, 126), (86, 128), (46, 104)]
def rp(r, ang): return (H[0] + math.cos(math.radians(ang)) * r, H[1] + math.sin(math.radians(ang)) * r * Q)


# ---------------- ohne Element ----------------
@opt('nova', 'steel', 'A', 'Klingenkranz', 'Ein Kranz aus Klingen fährt von dir nach außen und trifft jeden Gegner einmal. Schlicht und verlässlich.')
def _(s):
    s.ring(H[0], H[1], 62, RAMP['steel'][3], .9, 2, Q); s.ring(H[0], H[1], 62, RAMP['steel'][1], .8, 1, Q); s.ring(H[0], H[1], 92, WHITE, .3, 1, Q)
    for ang in range(0, 360, 30): p = rp(62, ang); s.blade(p[0], p[1] - 4, ang, 4)
    s.foes(ENC); s.hero(*H)
    for ang in (45, 135, 225, 315): s.arrow([rp(70, ang), rp(80, ang), rp(90, ang)], WHITE, .6, 3)


@opt('nova', 'steel', 'B', 'Doppelschlag', 'Zwei Ringe kurz hintereinander. Der zweite trifft alle noch einmal, die der erste nicht umgeworfen hat.')
def _(s):
    for r, a in ((78, 1), (42, .8)):
        s.ring(H[0], H[1], r, RAMP['steel'][3], .9 * a, 2, Q); s.ring(H[0], H[1], r, RAMP['steel'][0], a, 1, Q)
        for ang in range(15, 375, 30): p = rp(r, ang); s.blade(p[0], p[1] - 4, ang, 3)
    s.foes(ENC); s.hero(*H); s.num(H[0] + 86, H[1] - 30, 1); s.num(H[0] + 40, H[1] - 30, 2)


@opt('nova', 'steel', 'C', 'Echoring', 'Der Ring läuft hinaus und kommt wieder zu dir zurück. Er trifft alle auf dem Hinweg und noch einmal auf dem Rückweg.')
def _(s):
    s.ring(H[0], H[1], 84, WHITE, .35, 1, Q); s.ring(H[0], H[1], 58, RAMP['steel'][3], .9, 2, Q); s.ring(H[0], H[1], 58, RAMP['steel'][1], .9, 1, Q)
    for ang in range(0, 360, 30): p = rp(58, ang); s.blade(p[0], p[1] - 4, ang, 3)
    s.foes(ENC); s.hero(*H)
    for ang in (30, 150, 210, 330): s.arrow([rp(54, ang), rp(42, ang), rp(30, ang)], C(255, 220, 140), .8, 3)
    for f in ENC[::2]: s.spark(f[0], f[1] - 8, 'steel', 3)
    s.num(H[0] + 92, H[1] - 30, 1); s.num(H[0] + 30, H[1] - 34, 2)


# ---------------- Feuer ----------------
@opt('nova', 'fire', 'A', 'Flammenring', 'Ein langsamer Ring aus Feuer wandert nach außen. Der Boden, über den er gelaufen ist, brennt noch einen Moment weiter.')
def _(s):
    for p in radial(H, 34, 8, 10, Q) + radial(H, 16, 4, 40, Q): s.fire_ground(p[0], p[1], 8, n=2, a=.7)
    s.foes(ENC[1::2], 'b'); s.hero(*H)
    for p in radial(H, 62, 30, 0, Q): s.flame(p[0], p[1] + 2, 11 + (int(p[0]) % 5), glow=False)
    s.ring(H[0], H[1], 62, RAMP['fire'][2], .5, 3, Q, True); s.foes(ENC[::2])


@opt('nova', 'fire', 'B', 'Weißglut', 'Zwei Sekunden lang sammelt sich Glut um dich. Dann eine gewaltige Explosion: je näher der Gegner, desto härter trifft sie.')
def _(s):
    s.ring(H[0], H[1], 96, RAMP['fire'][2], .5, 1, Q, True); s.ring(H[0], H[1], 64, RAMP['fire'][1], .6, 1, Q, True)
    for ang in range(20, 380, 45):
        s.trail(seg(rp(70, ang), rp(26, ang), 8), 'fire', 2, 2); s.arrow([rp(50, ang), rp(40, ang), rp(30, ang)], RAMP['fire'][1], .7, 3)
    s.foes(ENC); s.burst(H[0], H[1] - 8, 20, 'fire', smoke=False, a=.9); s.hero(*H)
    s.num(H[0] - 40, H[1] - 44, 1); s.num(H[0] + 24, H[1] - 36, 2)


@opt('nova', 'fire', 'C', 'Feuerrad', 'Statt eines Rings schießen acht Flammenzungen aus dir heraus und drehen sich wie die Speichen eines Rades einmal um dich.')
def _(s):
    for k, ang in enumerate(range(8, 368, 45)):
        e = rp(88, ang)
        for p in seg(rp(14, ang), e, 9): s.flame(p[0], p[1] + 2, 9, glow=False)
        s.line([rp(12, ang), e], RAMP['fire'][2], .5, 3, True)
    s.foes(ENC, 'b'); s.hero(*H)
    for a0 in (20, 200): s.arrow([rp(98, a0 + t) for t in range(0, 34, 6)], WHITE, .85)


# ---------------- Eis (gebaut) ----------------
@built('nova', 'ice', 'Frostnova', 'Eine Bodenwelle aus Eis läuft nach außen, Kristalle springen auf, normale Gegner frieren kurz ein.')
def _(s):
    s.ice_ground(H[0], H[1], 78, .7)
    for p in radial(H, 70, 16, 0, Q): s.shard(p[0], p[1] + 2, 9, 2.5)
    s.foes(ENC, 'i'); s.hero(*H)


# ---------------- Blitz ----------------
@opt('nova', 'bolt', 'A', 'Donnerschlag', 'Kein Ring, der wandert: Der Schlag ist sofort überall im Kreis. Alle darin sind getroffen und einen Moment betäubt.')
def _(s):
    s.disc(H[0], H[1], 90, RAMP['bolt'][3], .22, Q, True); s.ring(H[0], H[1], 90, RAMP['bolt'][1], .9, 1, Q, True)
    for f in ENC: s.bolt(O, up(f), 'bolt', 5, 1, 0)
    s.foes(ENC, 'z'); s.hero(*H); s.glow(O[0], O[1], 24, RAMP['bolt'][1], .7)


@opt('nova', 'bolt', 'B', 'Blitzkäfig', 'Ein Ring aus Blitzen bleibt drei Sekunden in festem Abstand um dich stehen und wandert mit dir. Wer hindurch will, wird getroffen und betäubt.')
def _(s):
    P = radial(H, 52, 14, 0, Q)
    for i in range(14): s.bolt(up(P[i], 4), up(P[(i + 1) % 14], 4), 'bolt', 3, 1, 0)
    for p in P[::2]: s.line([p, up(p, 8)], RAMP['bolt'][2], .5, 1, True)
    s.foes([(40, 60), (206, 60), (120, 138), (210, 120)]); s.foes([rp(56, 200), rp(56, 20)], 'z'); s.hero(*H)
    s.arrow([(H[0] + 12, H[1] - 4), (H[0] + 24, H[1] - 6), (H[0] + 34, H[1] - 8)], WHITE, .8, 3)


@opt('nova', 'bolt', 'C', 'Funkenecho', 'Der Ring trifft die Gegner, und jeder Getroffene sendet selbst einen kleinen Ring aus. So frisst sich die Entladung durch dichte Gruppen.')
def _(s):
    s.ring(H[0], H[1], 56, RAMP['bolt'][2], .8, 2, Q, True); s.ring(H[0], H[1], 56, RAMP['bolt'][0], .8, 1, Q)
    T = [rp(58, 20), rp(58, 150), rp(58, 270)]; N = [(196, 76), (204, 112), (50, 70), (40, 110), (96, 26), (150, 24)]
    for t in T: s.ring(t[0], t[1], 24, RAMP['bolt'][1], .9, 1, Q, True); s.ring(t[0], t[1], 15, RAMP['bolt'][2], .6, 1, Q, True)
    s.foes(N, 'z'); s.foes(T, 'z'); s.hero(*H); s.num(H[0] + 24, H[1] - 36, 1); s.num(T[0][0] + 22, T[0][1] - 22, 2)


# ---------------- Wind ----------------
@opt('nova', 'wind', 'A', 'Sturmstoß', 'Der Befreiungsschlag: Ein Windstoß wirft alles um dich herum weit weg. Wenig Schaden, viel Platz.')
def _(s):
    for r, a in ((36, 1), (54, .6), (72, .35)): s.ring(H[0], H[1], r, RAMP['wind'][2], a * .7, 2, Q, True); s.ring(H[0], H[1], r, RAMP['wind'][0], a * .7, 1, Q)
    for k, ang in enumerate(range(10, 370, 45)):
        g, f = rp(34, ang), rp(96, ang); s.foe(g[0], g[1], 'g'); s.foe(f[0], f[1]); s.knock(f[0], f[1], math.degrees(math.atan2(f[1] - g[1], f[0] - g[0])), 9)
    s.hero(*H)


@opt('nova', 'wind', 'B', 'Atemzug', 'Erst saugt der Wind alle Gegner dicht an dich heran, dann stößt er sie mit einem Schlag hinaus. Sie prallen dabei gegeneinander.')
def _(s):
    s.ring(H[0], H[1], 88, RAMP['wind'][3], .6, 1, Q, True)
    for ang in range(10, 370, 45):
        far, near = rp(92, ang), rp(34, ang); s.foe(far[0], far[1], 'g'); s.arrow([up(rp(84, ang)), up(rp(64, ang)), up(rp(46, ang))], RAMP['wind'][1], .8, 3); s.foe(near[0], near[1])
    s.ring(H[0], H[1], 22, RAMP['wind'][1], .9, 2, Q, True); s.hero(*H)
    for ang in (55, 145, 235, 325): s.arrow([rp(42, ang), rp(52, ang), rp(62, ang)], WHITE, .9, 3)
    s.num(H[0] - 84, H[1] - 44, 1); s.num(H[0] + 20, H[1] - 36, 2)


@opt('nova', 'wind', 'C', 'Karussell', 'Ein Ring aus Wind packt die Gegner und trägt sie im Kreis um dich herum. Am Ende fliegen sie in alle Richtungen davon.')
def _(s):
    for ang in range(0, 360, 60):
        arc = [rp(62, ang - t) for t in range(44, -1, -4)]; s.glowline(arc, 'wind', 2, .6); s.trail(arc, 'wind', 1, 3)
        p = rp(62, ang); s.foe(p[0], p[1])
    s.hero(*H)
    for a0 in (20, 200): s.arrow([rp(84, a0 + t) for t in range(0, 40, 6)], WHITE, .85)


# ---------------- Erde ----------------
@opt('nova', 'earth', 'A', 'Erdstoß', 'Du stampfst auf. Der Boden bricht in einem Ring um dich auf, Brocken fliegen hoch, und alle Gegner im Ring taumeln.')
def _(s):
    P = radial(H, 60, 22, 0, Q); s.crack(P + [P[0]], 'earth', 2)
    for k, p in enumerate(P): s.spike(p[0], p[1] + 2, 7 + (k % 3) * 3, 3, 'earth', (p[0] - H[0]) * .05)
    for ang in range(0, 360, 60): s.crack(seg(rp(10, ang), rp(56, ang), 4), 'earth', 1)
    s.spray(H[0], H[1] - 4, 70, 36, 30, 'earth', add=False, tones=(1, 2, 3), big=.5)
    s.foes([rp(62, a) for a in (30, 110, 200, 290)], 'z'); s.foes([(34, 50), (212, 124)]); s.hero(*H)


@opt('nova', 'earth', 'B', 'Steinkreis', 'Ein Kreis aus Felsen bricht um dich aus dem Boden und bleibt als Schutzwall stehen. Die Horde kommt nicht durch; am Ende bersten die Felsen nach außen.')
def _(s):
    back = [rp(48, a) for a in range(190, 360, 28)]; front = [rp(48, a) for a in range(10, 180, 28)]
    for p in back: s.spike(p[0], p[1] + 2, 20, 6, 'earth', 0)
    s.hero(*H)
    for p in front: s.spike(p[0], p[1] + 2, 20, 6, 'earth', 0)
    F = [rp(84, a) for a in (20, 100, 160, 230, 320)]; s.foes(F)
    for f in F: s.arrow([up(f), mid(up(f), O, .25), mid(up(f), O, .4)], WHITE, .6, 3)


@opt('nova', 'earth', 'C', 'Dreibeben', 'Drei Ringe nacheinander, jeder weiter außen und schwerer als der davor. Der Boden zeigt vorher, wo der nächste aufbricht.')
def _(s):
    for r, w, a in ((30, 1, .9), (56, 2, .9)):
        P = radial(H, r, 20, r, Q); s.crack(P + [P[0]], 'earth', w)
        for k, p in enumerate(P[::2]): s.spike(p[0], p[1] + 2, 5 + w * 4, 2 + w, 'earth')
    s.ring(H[0], H[1], 88, RAMP['earth'][1], .8, 1, Q); s.ring(H[0], H[1], 84, RAMP['earth'][2], .5, 1, Q)
    s.foes([rp(56, a) for a in (40, 160, 280)], 'z'); s.foes([rp(88, a) for a in (0, 100, 200, 310)]); s.hero(*H)
    s.num(H[0] + 30, H[1] - 30, 1); s.num(H[0] + 60, H[1] - 40, 2); s.num(H[0] + 96, H[1] - 44, 3)


# ---------------- Licht ----------------
@opt('nova', 'light', 'A', 'Strahlenkranz', 'Ein Lichtring markiert alles, was er überläuft. Dann fallen die Lichtschläge reihum im Kreis, einer nach dem anderen.')
def _(s):
    s.ring(H[0], H[1], 76, RAMP['light'][2], .7, 2, Q, True); s.ring(H[0], H[1], 76, RAMP['light'][0], .7, 1, Q)
    F = [rp(64, a) for a in range(20, 380, 45)]; s.foes(F, 'm'); s.hero(*H)
    for k, al in ((5, .95), (6, .6), (7, .3)): s.pillar(F[k][0], F[k][1], 5, 'light', 0, al)
    s.arrow([rp(96, 270 + t) for t in range(0, 50, 8)], WHITE, .8); s.num(F[5][0] - 14, 14, 1); s.num(F[6][0] + 14, 14, 2); s.num(F[7][0] + 16, 30, 3)


@opt('nova', 'light', 'B', 'Blendung', 'Ein greller Blitz aus Licht. Die Gegner sind geblendet und irren einige Sekunden umher. Für jeden Geblendeten heilst du ein wenig.')
def _(s):
    for r, a in ((96, .18), (70, .22), (44, .3)): s.disc(H[0], H[1], r, RAMP['light'][1], a, Q, True)
    for ang in range(0, 360, 20): s.line([rp(16, ang), rp(92, ang)], RAMP['light'][1], .28, 1, True)
    for k, f in enumerate(ENC[::2] + [ENC[3]]): s.foe(f[0], f[1], '', flip=bool(k % 2)); s.wander(f[0], f[1], k)
    s.hero(*H); s.heal(H[0], H[1] - 4, 6); s.glow(O[0], O[1], 30, WHITE, .8)


@opt('nova', 'light', 'C', 'Sonnenzeiger', 'Statt eines Rings läuft ein Zeiger aus Licht einmal rund um dich, wie der Zeiger einer Uhr. Wen er überstreicht, der ist markiert.')
def _(s):
    for ang, a in ((300, .18), (320, .3), (340, .45)): e = rp(100, ang); s.line([O, up(e, 6)], RAMP['light'][2], a, 3, True)
    e = rp(104, 2); s.beam(O, up(e, 6), 3, 'light')
    s.foes([rp(70, a) for a in (250, 300, 340)], 'm'); s.foes([rp(70, a) for a in (40, 90, 150, 200)]); s.hero(*H)
    s.arrow([rp(84, 10 + t) for t in range(0, 50, 8)], WHITE, .85)


# ---------------- Dunkelheit ----------------
@opt('nova', 'dark', 'A', 'Schwarze Sonne', 'Der Ring läuft verkehrt herum: von außen nach innen. Er zieht alle Gegner zu dir heran und verflucht sie.')
def _(s):
    s.ring(H[0], H[1], 92, RAMP['dark'][3], .6, 1, Q, True)
    s.ring(H[0], H[1], 62, RAMP['dark'][3], 1, 4, Q, True); s.ring(H[0], H[1], 62, RAMP['dark'][1], .9, 1, Q)
    for ang in range(10, 370, 45):
        far, near = rp(96, ang), rp(46, ang); s.foe(far[0], far[1], 'g'); s.arrow([up(rp(88, ang)), up(rp(74, ang)), up(rp(60, ang))], RAMP['dark'][1], .8, 3); s.foe(near[0], near[1], 'c')
    s.hero(*H); s.disc(H[0], H[1] - 30, 9, INK, 1, 1); s.ring(H[0], H[1] - 30, 9, RAMP['dark'][1], 1, 1, 1); s.glow(H[0], H[1] - 30, 22, RAMP['dark'][3], 1)


@opt('nova', 'dark', 'B', 'Geisterruf', 'Ein dunkler Ring. Wer durch ihn stirbt, steht als Schatten wieder auf und kämpft einige Sekunden an deiner Seite.')
def _(s):
    s.ring(H[0], H[1], 70, RAMP['dark'][3], 1, 3, Q, True); s.ring(H[0], H[1], 70, RAMP['dark'][1], .8, 1, Q)
    D = [rp(60, a) for a in (30, 150, 270)]; L = [rp(98, a) for a in (10, 60, 130, 180, 250, 300)]
    for k, d in enumerate(D):
        s.foe(d[0], d[1] + 3, 'd'); sh = (d[0] + (L[k * 2][0] - d[0]) * .45, d[1] + (L[k * 2][1] - d[1]) * .45)
        s.glow(sh[0], sh[1] - 6, 14, RAMP['dark'][3], .4); s.foe(sh[0], sh[1], 'x'); s.arrow([up(sh), mid(up(sh), up(L[k * 2]), .6)], RAMP['dark'][1], .9, 3)
    s.foes(L); s.hero(*H); s.num(D[0][0] - 4, D[0][1] + 16, 1); s.num(D[0][0] + 22, D[0][1] - 22, 2)


@opt('nova', 'dark', 'C', 'Seelensog', 'Der Ring nimmt jedem Gegner ein Stück Leben. Als kleine Seelenlichter fliegt es zu dir zurück und heilt dich.')
def _(s):
    s.ring(H[0], H[1], 80, RAMP['dark'][3], 1, 3, Q, True); s.ring(H[0], H[1], 80, RAMP['dark'][1], .8, 1, Q)
    F = [rp(72, a) for a in range(20, 380, 45)]; s.foes(F, 'c')
    for f in F:
        p = mid(up(f), O, .5); s.line(seg(up(f), p, 4), RAMP['dark'][3], .8, 1, True); s.soul(p[0], p[1]); s.px(p[0] - 1, p[1] - 1, C(255, 120, 130), 1, 2, True)
    s.hero(*H); s.heal(H[0], H[1] - 4, 6)
