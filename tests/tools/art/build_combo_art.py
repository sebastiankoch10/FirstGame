"""Articulated pixel poses and neutral sword bands. No room or combat dependencies."""
import json
import math
from pathlib import Path
import sys
from PIL import Image, ImageDraw

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'assets'))
from art_paths import SAMURAI_COMBOS, UI_MARKER

TAU=math.tau
sin,cos=math.sin,math.cos
DIRS='unten unten_links links oben_links oben oben_rechts rechts unten_rechts'.split()
INK='#120f1a'
HAIR=['#20231c','#343b26','#525537','#818051','#af9b65']
SCARF=['#441525','#752531','#aa3741','#d35946','#ffae6a']
PLATE=['#161923','#282c2d','#44473b','#736342','#b2965e']
SKIN=['#66383b','#a55f4b','#d69267','#f5c993','#ffdfb4']
STEEL=['#27232d','#53586b','#8b8e9b','#d8d6bf','#fff4d7']
GREY=(24,48,80,112,152,188,224,255)


def write(p,data):
    p.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')


class Art:
    def __init__(self,n):
        self.im=Image.new('RGBA',(n,n))
        self.d=ImageDraw.Draw(self.im)

    def line(self,col,*points,w=1):
        self.d.line(points,col,width=w,joint='curve')

    def shape(self,col,*points,out=None):
        self.d.polygon(points,col,outline=out)

    def mass(self,p,rx,ry,pal):
        x,y=p
        for offset,scale,k in [(0,1.05,INK),(0,.94,pal[0]),(-.12,.84,pal[1]),(-.26,.59,pal[2]),(-.39,.31,pal[3])]:
            u=x+offset*rx*.56
            v=y+offset*ry
            self.d.ellipse((u-scale*rx,v-scale*ry,u+scale*rx,v+scale*ry),k)

    def link(self,p,q,r,pal):
        x,y=p
        u,v=q
        for j,c in [(2,INK),(0,pal[0]),(-2,pal[1]),(-4,pal[2])]:
            self.line(c,(x+j*.22,y+j*.27),(u+j*.22,v+j*.27),w=max(1,int(r*2+j)))
        self.line(pal[3],(x-r*.43,y-r*.36),(u-r*.46,v-r*.36))


# Angular keys in turns, height of the blade in radians, body compression in pixels.
POSES={
    'wirbel_a':([-.22,-.3,-.36,-.17,.09,.33,.51,.63],[.42,.25,.07,0,-.08,.12,.19,.3],[3,6,9,7,5,4,5,7]),
    'wirbel_b':([.63,.69,.72,.48,.21,.03,-.12,-.2],[.3,.16,-.1,.08,.23,.27,.12,0],[7,6,4,3,7,8,7,6]),
    'wirbel_c':([-.2,-.25,-.32,-.06,.22,.46,.74,.91],[0,.1,.25,-.17,-.28,-.04,.15,.45],[6,9,11,12,10,7,3,0]),
    'blitzhieb':([.25,.31,.34,.15,.02,-.11,-.18,-.21],[.11,.34,.56,.27,-.12,-.32,-.2,.03],[8,11,13,8,6,5,3,2]),
    'kreuzhieb':([-.17,-.26,-.12,.19,.25,-.17,-.21,-.19],[.6,.93,.21,-.55,.91,-.44,-.13,.14],[2,4,8,10,6,9,6,5]),
    'aufladen':([0]*4,[1.52]*4,[4,5,5,4]),
    'mondkreis':([0,-.1,-.28,-.07,.26,.55,.79,.96],[1.52,1.19,.67,.24,-.18,-.32,.08,.35],[4,6,10,13,12,8,4,1]),
    'wirbel_lauf':([0]*8,[0]*8,[3,1,3,5]*2)
}


def samurai(key,facing,frame,running=False):
    a=Art(160)
    angles,pitch,dips=POSES[key]
    base=facing*TAU/8
    b=base+angles[frame]*TAU
    swing=key.startswith('wirbel_') or key=='mondkreis'
    body=b-.43 if swing else base+angles[frame]*2.2
    if key=='wirbel_lauf':
        body=base
    dip=dips[frame]
    spread=13 if key=='aufladen' else 10+dip*.36
    lead=8*sin(frame*math.pi/7) if key=='blitzhieb' else 2*sin(body)
    x,y=80-sin(base)*lead,109+dip
    def pos(t,r,z,h=.43):
        return x-sin(t)*r,y+cos(t)*r*h-z
    for s in (-1,1):
        step=sin(frame*TAU/8)*s if key=='wirbel_lauf' or running else 0
        foot=(80+s*spread*cos(base)-step*(10*sin(base)+5*cos(base)),141-max(0,s*sin(base)*9)-max(0,step)*6)
        knee=(x+s*spread*.8*cos(base)-(7+dip*.49+step*9)*sin(base),123+dip*.46+s*sin(base)*4)
        a.link((x+s*5,y),knee,5,PLATE)
        a.link(knee,foot,4,PLATE)
        a.mass(knee,5,5,PLATE)
        a.mass(foot,6,3,PLATE)
        a.line(PLATE[4],(foot[0]-3,foot[1]-6),(foot[0]+3,foot[1]-6))
    if key=='wirbel_lauf':
        return a.im,None
    # Delayed fabric tails follow the previous shoulder, not the current blade angle.
    lag=base+angles[max(0,frame-1)]*TAU-.75
    if key=='aufladen':
        lag=base+sin(frame*TAU/4)*.21
    for s in (-1,1):
        tail=pos(lag+math.pi+s*.51,32+dip, -8+s*3)
        elbow=pos(body+math.pi+s*.58,23,10)
        a.shape(SCARF[1],(x-8,y-22),elbow,tail,(tail[0]+s*4,tail[1]-10),(x+9,y-14),out=INK)
        a.line(SCARF[3],(x,y-19),elbow,tail,w=2)
    a.mass((x,y-8),12,16,PLATE)
    for j in range(5):
        yy=y-11+4*j
        a.shape(PLATE[1],(x-10,yy),(x+10,yy),(x+13,yy+4),(x,yy+6),(x-13,yy+4),out=INK)
        a.line(PLATE[3],(x-10,yy+3),(x,yy+5),(x+10,yy+3))
        a.line(PLATE[4],(x-6,yy+3),(x-4,yy+3))
    a.line(SCARF[2],(x-11,y-1),(x+11,y-1),w=3)
    a.mass((x,y-1),3,3,PLATE)
    hx,hy=x-sin(body)*3,y-31
    knot=(hx+sin(lag)*9,hy-13)
    for j in range(7):
        tail=(knot[0]+sin(lag+j*.14)*(18+j),hy-5+j*3+sin(frame*1.57+j*.7)*2)
        a.link(knot,tail,3,HAIR)
    a.mass(knot,5,4,HAIR)
    a.line(SCARF[3],(hx-5,hy-11),(hx+5,hy-12),w=2)
    a.mass((hx,hy),14,14,HAIR)
    for j in range(-4,5):
        a.line(HAIR[1],(hx+j*1.6,hy-12),(hx+3*j,hy-2),(hx+j*2.7,hy+10-abs(j)),w=2)
        a.line(HAIR[3],(hx+j*1.6,hy-10),(hx+2.6*j,hy-5))
    if cos(body)>-.52:
        fx=hx-sin(body)*6
        a.mass((fx,hy+4),9,9,SKIN)
        for s in (-1,1):
            ex=fx+s*4
            if abs(ex-hx)<11:
                a.line(INK,(ex-2,hy+3),(ex+2,hy+3))
                a.line(HAIR[0],(ex,hy+4),(ex,hy+7),w=3)
                a.line('#ffeac8',(ex,hy+4),(ex,hy+4))
        for j in range(-3,4):
            q=fx+j*3
            a.shape(HAIR[1],(q-3,hy-7),(q+2,hy-7),(q+1,hy+(j%3)*2))
            a.line(HAIR[3],(q-2,hy-8),(q,hy-3))
    for j in range(3):
        a.line(SCARF[3-j],(x-12,y-22+j*2),(x,y-18+j*2),(x+12,y-22+j*2),w=3)
    grip=pos(b,16,16+sin(pitch[frame])*8)
    if key=='aufladen':
        grip=(80-12*cos(base),89)
    tip=(grip[0]-sin(b)*47*cos(pitch[frame]),grip[1]+cos(b)*18*cos(pitch[frame])-47*sin(pitch[frame]))
    for s in (-1,1):
        shoulder=pos(body+s*1.57,10,16)
        elbow=pos(body+s*1.1,15,7)
        a.link(shoulder,elbow,4,PLATE)
        a.link(elbow,grip,3,PLATE)
        a.mass(shoulder,6,5,PLATE)
    a.mass(grip,4,4,SKIN)
    u,v=grip
    tx,ty=tip
    a.line(INK,grip,tip,w=5)
    a.line(STEEL[2],grip,tip,w=3)
    a.line(STEEL[4],(u-1,v),(tx-1,ty),w=1)
    angle=math.atan2(ty-v,tx-u)
    a.line(PLATE[4],(u-6*sin(angle),v+6*cos(angle)),(u+6*sin(angle),v-6*cos(angle)),w=3)
    return a.im,(grip,tip)


def save_sheet(out,name,n,frames,rows,fn):
    out.mkdir(parents=True,exist_ok=True)
    sheet=Image.new('RGBA',(frames*n,rows*n))
    for row in range(rows):
        for frame in range(frames):
            im=fn(row,frame)
            box=im.getbbox()
            assert box and min(*box[:2],n-box[2],n-box[3])>0,(name,row,frame,box)
            sheet.paste(im,(frame*n,row*n))
    sheet.save(out/(name+'.png'))
    return sheet


def poses():
    out=SAMURAI_COMBOS/'posen'
    contact=Image.new('RGB',(1280,8*160),'#293443')
    meta={}
    for i,(name,track) in enumerate(POSES.items()):
        count=len(track[0])
        im=save_sheet(out,name,160,count,8,lambda row,frame:samurai(name,row,frame)[0])
        row=im.crop((0,0,count*160,160))
        contact.paste(row,(0,160*i),row)
        meta[name]=dict(spalten=count,schleife=name in ('aufladen','wirbel_lauf'))
    contact.save(out/'kontakt.png')
    write(out/'lieferung.json',dict(zelle_px=[160,160],ursprung_px=[80,145],richtungen=DIRS,folgen=meta))

def ink(i):
    return (GREY[i],)*3+(255,)


def effects():
    out=SAMURAI_COMBOS/'effekte'
    out.mkdir(exist_ok=True,parents=True)
    layers=('fern','kern','nah')
    board=Image.new('RGB',(960,160*5),'#243346')
    def glow(row,n):
        grip,tip=samurai('aufladen',row,0)[1]
        a=Art(160)
        w=(4,1,1)[l]+level
        if l!=2:
            a.line(ink((level if l==0 else 4+level)),grip,tip,w=w)
            if l==1:
                a.line(ink(7),grip,tip)
        for k in range(level+1):
            t=(n/6+k*.32)%1
            x=grip[0]+t*(tip[0]-grip[0])
            y=grip[1]+t*(tip[1]-grip[1])
            off=sin(k*3+n*TAU/6)*(3+level)
            a.line(ink(4+level),(x+off-1,y),(x+off+1,y))
            a.line(ink(7),(x+off,y-1),(x+off,y+1))
        return a.im
    for level in range(1,4):
        for l,layer in enumerate(layers):
            im=save_sheet(out,'klinge_leuchten_'+str(level)+'_'+layer,160,6,8,glow)
            row=im.crop((0,0,960,160))
            board.paste(row,(0,160*(level-1)),row)
    for k,name in enumerate(('druckkamm_rundum','mondkreis','schwertkreis')):
        for l,layer in enumerate(layers):
            for axis,w in [('profil',32),('verlauf',64)]:
                im=Image.new('RGBA',(w,6))
                for n,energy in enumerate((.33,.68,1,.84,.55,.24)):
                    for x in range(w):
                        u=x/w
                        if axis=='profil':
                            center=(.38,.13,.48)[l]
                            width=(.42,.09,.19)[l]*(1.36 if k==1 else 1)
                            v=max(0,1-abs(u-center)/width)
                            if l==2:
                                v*=1 if (x+n*3)%7<3 else .07
                        else:
                            v=(1-u*.68) if k!=2 else (1-(x%8)/10)*(.65+.35*sin(math.pi*u))
                            if l==2 and (x+n)%5>1:
                                v=0
                        q=v*energy
                        if q>.03:
                            im.putpixel((x,n),ink(min(7,round(q*(4,7,6)[l])+1)))
                im.save(out/f'{name}_{layer}_{axis}.png')
    # Frost, fire and electric mantles use independent moving strokes on the blade edge.
    def strip(row,n):
        a=Art(96)
        for j in range(7):
            x=10+j*12
            y=54+int(4*sin(n*TAU/6+j*2))
            r=7+int(7*(1+sin(n*TAU/6+j*3)))+l*2
            color=ink(2+l*2)
            if kind=='reif':
                a.shape(color,(x-6,y),(x+2,y-r),(x+6,y),(x,y+3))
                a.line(ink(7),(x+2,y-r),(x,y))
            elif kind=='feuer':
                a.shape(color,(x-5,y),(x-4,y-r*.4),(x+3,y-r),(x+1,y-r*.4),(x+4,y))
                a.line(ink(7),(x,y),(x-1,y-r*.42))
            else:
                a.line(color,(x-6,52),(x,y-r*.5),(x-1,y+1),(x+6,52),w=3-l)
        return a.im
    for index,kind in enumerate(('reif','feuer','blitz')):
        for l,layer in enumerate(layers):
            im=save_sheet(out,'mantel_'+kind+'_'+layer,96,6,1,strip)
            board.paste(im,(64,477+index*94),im)
    point=Image.new('RGBA',(36,12))
    d=ImageDraw.Draw(point)
    for j in range(3):
        x=j*12
        d.polygon([(x+5,1),(x+10,5),(x+6,10),(x+1,6)],ink(1),ink(5))
        if j:
            d.polygon([(x+5,3),(x+8,5),(x+6,8),(x+3,6)],ink(7))
        if j==2:
            d.line([(x,1),(x,4),(x+3,1)],ink(7))
            d.line([(x+11,7),(x+11,10),(x+8,10)],ink(7))
    (out/'ladepunkt').mkdir(exist_ok=True)
    point.save(out/'ladepunkt/ladepunkt.png')
    board.paste(point,(700,524),point)
    board.save(out/'kontakt.png')
    write(out/'lieferung.json',dict(grautreppe=GREY,lagen=layers,richtungen=DIRS,
        klinge_leuchten=dict(zelle=160,spalten=6,zeilen=8,staerken=[1,2,3],anker=[80,145]),
        baender=dict(namen=['druckkamm_rundum','mondkreis','schwertkreis'],profil=[32,6],verlauf=[64,6]),
        mantel=dict(namen=['feuer','reif','blitz'],zelle=96,spalten=6,anker=[48,52]),
        ladepunkt=dict(zelle=12,spalten=['leer','voll','bereit'])))
    arrow=Art(24)
    arrow.shape(ink(0),(1,3),(22,11),(22,12),(1,21),(5,12))
    arrow.shape(ink(4),(3,5),(20,12),(3,19),(7,12))
    arrow.shape(ink(7),(3,5),(20,12),(8,11))
    arrow.line(ink(6),(6,17),(14,13))
    arrow.im.save(UI_MARKER/'wegweiser_24.png')


if __name__=='__main__':
    poses()
    effects()
    print('PASS Posen, Profile und Wegweiser')
