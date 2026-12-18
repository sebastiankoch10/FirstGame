"""K72 64 px spells and fusion atlas. Single pass drawing at native resolution."""
from itertools import combinations
from functools import lru_cache
import math
import sys
import numpy as np
from PIL import Image, ImageDraw

from build_form_icons import ROOT, BASE, ELEMENTS, FORMS, frame_parts, background
from build_rx_symbols import RX, glyph

sys.path.insert(0,str(ROOT/'tests/tools/levels'))
from gm_project import Project

# Rows follow fm_key, columns follow fm_fassung including steel.
MOTIFS = [
    'sword fireball flower thunder gust rock lantern maw',
    'fan breath crystals shears swallows rubble seedlings claws',
    'lance whip spear boltpath slashes fissure mirror scythe',
    'bounce fuse bridge chain throw skip zodiac bond',
    'crown wheel frost cage carousel quake sunlight pull',
    'blades meteor hail storm rain slide shooting moon',
    'thorns blaze snow voltage cyclone quicksand judgment pit',
    'rotor tornado rose dynamo whirl orbit starfall well',
    'tide surge glacier stomp sweep avalanche blessing ride',
    'guard toad wolf lynx falcon worm crane raven',
    'halo sparks breathice plasma chime pillars eye skulls',
    'shield firewall shards ground gustguard fort life twin',
    'dog moth ermine weasel stag golem fairy cat',
    'parry roll image shortcircuit jump ball trinity ghost',
    'retaliate jet hedgehog revenge lift thornwall atone soul'
]
F = frame_parts()
ANGLES = math.tau
PAIRS = [(0,1),(0,2),(1,2),(0,3),(1,3),(2,3),(0,4),(1,4),(2,4),
         (0,5),(1,5),(2,5),(0,6),(1,6),(2,6),(3,4),(3,5),(3,6),(4,5),(4,6),(5,6)]


def rim(im, active):
    data = np.array(im)
    frame, mask = F[active]
    data[mask] = frame[mask]
    return data


def card(i, e):
    """The object, its direction and its secondary motif are chosen independently."""
    key = MOTIFS[i].split()[e]
    active = i<10
    R = BASE[ELEMENTS[e]]
    im = Image.fromarray(background('A',active,F).astype('uint8'))
    d = ImageDraw.Draw(im)
    def point(a,r,x=32,y=32,depth=1):
        return round(x+r*math.cos(a)),round(y+r*depth*math.sin(a))
    def path(t,*pts,w=1):
        d.line(pts, R[t], width=w, joint='curve')
    def poly(t,*pts):
        d.polygon(pts,R[t])
    def orb(t,x,y,r):
        d.ellipse((x-r,y-r,x+r,y+r),R[t])
    def spark(x,y,r):
        poly(1,(x-r,y),(x-1,y-1),(x,y-r),(x+1,y-1),(x+r,y),(x+1,y+1),(x,y+r),(x-1,y+1))
        path(0,(x-1,y),(x+1,y))
    def edge(a,b,w):
        x,y=a
        u,v=b
        t=math.atan2(v-y,u-x)
        l=point(t+1.57,w,x,y)
        r=point(t-1.57,w,x,y)
        poly(2,l,r,b)
        poly(1,r,a,b)
        path(0,r,b)
        path(3,l,a)
    def curve(x,y,r,lo,hi,w=2,h=1):
        p=[point(lo+(hi-lo)*j/28,r,x,y,h) for j in range(29)]
        path(3,*p,w=w+2)
        path(1,*p[2:],w=w)
        path(0,*p[16:],w=1)
    def stone(x,y,r):
        p=[point(j*.9,r*(.96 if j%2 else 1.08),x,y) for j in range(7)]
        poly(3,*p)
        poly(2,p[2],p[3],p[4],p[5],(x,y))
        poly(1,p[4],p[5],p[6],(x,y))
        path(0,p[4],p[5],p[6])
    def sign(name,x=32,y=32,n=34):
        g=np.array(glyph(name,n))
        q=g[:,:,0].astype(int)
        for j,lo,hi in [(3,24,80),(2,81,151),(1,152,223),(0,224,255)]:
            g[(q>=lo)&(q<=hi),:3]=R[j]
        im.alpha_composite(Image.fromarray(g),(x-n//2,y-n//2))
    def slash(x,y,a,r):
        curve(x,y,r,a-2.7,a,3)
        edge(point(a-.32,r,x,y),point(a+.38,r+2,x,y),3)
    def fire(x,y,r):
        for j in (-1,1,0):
            u=x+j*r*.52
            poly(2,(u-r*.46,y),(u-r*.56,y-r*.6),(u+r*.34,y-r*(1.9-abs(j)*.47)),
                 (u+r*.21,y-r*.8),(u+r*.52,y),(u,y+r*.7))
        orb(1,x,y,int(r*.72))
        edge((x,y+3),(x+2,y-r*1.1),int(.39*r))
        orb(0,x,y,round(r*.34))
    def mask(t):
        # Silhouettes: ears, antlers, muzzle, brow, tusks or beak.
        if t in ('crane','raven','falcon','moth','fairy','swallows'):
            for s in (-1,1):
                for j in range(4):
                    edge((32+s*4,32+j*2),(32+s*(23-j*3),10+8*j+(5 if t=='moth' else 0)),5)
                if t=='moth':
                    orb(1,32+s*14,28,5)
                    orb(3,32+s*14,28,3)
                    path(1,(32,24),(32+s*7,12))
                if t=='raven':
                    edge((32,36),(32+s*8,54),4)
            if t=='crane':
                path(0,(31,39),(28,29),(35,18),(33,11),(39,10),w=3)
                edge((37,10),(50,15),2)
                path(2,(31,39),(24,53))
            elif t=='fairy':
                spark(32,33,12)
                orb(0,32,22,4)
            else:
                edge((32,27),(32,51 if t!='swallows' else 42),6)
                orb(1,32,27,5)
                if t=='falcon':
                    edge((35,27),(42,32),3)
                if t=='swallows':
                    edge((17,40),(10,32),2)
                    edge((17,40),(27,37),2)
            return
        if t in ('guard','golem'):
            for s in (-1,1):
                stone(32+s*14,34,8)
                edge((32+s*12,36),(32+s*19,50),5)
            if t=='guard':
                edge((15,47),(15,10),4)
            stone(32,24,12)
            poly(3,(22,22),(42,22),(38,34),(26,34))
            path(0,(25,26),(39,26),w=2)
            return
        if t in ('toad','worm','maw'):
            orb(3,32,32,18)
            for s in (-1,1):
                if t=='toad':
                    orb(2,32+12*s,20,7)
                    orb(0,32+12*s,20,3)
                    edge((32+s*12,41),(32+s*23,47),5)
                if t=='worm':
                    curve(32,34,21,.2,3,3)
                for j in range(5 if t!='toad' else 2):
                    a=j*.78+.42
                    edge(point(s*a,16),point(s*a,8 if t!='worm' else 6),3)
            return
        for s in (-1,1):
            if t=='stag':
                path(1,(32+s*5,25),(32+s*17,17),(32+s*20,8),w=3)
                for j in range(2):
                    path(1,(32+s*(10+j*5),22-j*3),(32+s*(8+j*4),10-j*2),w=2)
            if t in ('dog','ermine','weasel'):
                orb(2,32+s*14,26,6 if t=='dog' else 4)
                orb(3,32+s*14,26,3)
            else:
                edge((32+s*11,29),(32+s*(20 if t=='wolf' else 16),10 if t!='stag' else 22),8)
            if t=='lynx':
                edge((32+s*12,37),(32+s*22,42),6)
                path(0,(32+s*16,15),(32+s*21,8))
            chin=51 if t in ('wolf','stag','weasel') else 45
            poly(2,(32,19),(32+s*14,24),(32+s*16,36),(32,chin))
            poly(1,(32,22),(32+s*5,32),(32,chin-2))
            path(3,(32+s*13,29),(32+s*4,33),w=4)
            path(0,(32+s*12,29),(32+s*5,32),w=2)
            if t in ('cat','ermine'):
                for j in range(3):
                    path(1,(32+s*5,38),(32+s*22,36+4*j))
        poly(3,(28,39),(36,39),(32,42))
    # Material flecks orbit the object, kept out of the gold corners.
    for j in range(15):
        a=j*2.399+i*.6+e
        x,y=point(a,20+(j*7)%6)
        orb(3 if j%3 else 1,x,y,1 if j%4 else 0)
    if i in (9,12) or key in ('maw','swallows'):
        mask(key)
    elif key in ('sword','lance','spear','parry','retaliate'):
        if key in ('parry','retaliate'):
            slash(32,32,4 if key=='parry' else 1,20)
        edge((21,43),(52,11),5 if key!='spear' else 3)
        path(1,(14,36),(28,50),w=3)
        path(2,(12,52),(21,43),w=4)
        if key in ('lance','spear'):
            edge((34,30),(44,10),3)
            edge((34,30),(54,22),3)
        elif key=='retaliate':
            edge((42,43),(15,13),4)
    elif key in ('fireball','rock','ball','lantern','meteor','shooting','moon'):
        x,y=(26,39) if i==5 else (38,27)
        for j in range(3):
            edge((x+j*5-5,y+j*4-4),(10+j*4,54-j*2) if i!=5 else (44+j*4,9+j*4),3)
        if key in ('rock','ball'):
            stone(x,y,13)
            if key=='ball':
                slash(32,32,2.95,21)
                slash(32,32,6,21)
        else:
            orb(3,x,y,15)
            orb(2,x,y,12)
            orb(1,x-1,y-1,9)
            if key=='moon':
                orb(3,x+4,y-4,9)
            elif key in ('lantern','shooting'):
                spark(x,y,15)
                if key=='lantern':
                    curve(x,y,18,0,6.28,1)
            else:
                orb(0,x-3,y-3,5)
                curve(x,y,13,.4,3.8,2)
    elif key in ('fan','breath','crystals','shears','rubble','seedlings','claws'):
        for j in range(-2,3):
            x,y=point(-1.57+j*.51,35,32,49)
            if key=='rubble':
                stone(x,y,6)
            elif key=='seedlings':
                spark(x,y,6)
                path(2,(32,47),(x,y))
            elif key=='breath':
                fire(x,y+5,6)
                edge((x,y+3),(32,49),4)
            elif key=='claws':
                if abs(j)<2:
                    slash(22+j*6,33,1.3,18)
            elif key=='shears':
                if abs(j)==1:
                    path(1,(x,y),(32+j*3,26),(32+j*12,25),(32,48),w=4)
            else:
                edge((32+j*3,47),(x,y),4 if key=='crystals' else 2)
        spark(32,48,5)
    elif key in ('whip','boltpath','slashes','fissure','mirror','scythe'):
        if key=='scythe':
            path(2,(17,53),(37,12),w=4)
            slash(34,34,5.97,19)
        elif key=='mirror':
            sign('prisma',n=45)
        elif key=='slashes':
            for j in range(3):
                slash(22+j*8,33,5.78,19)
        else:
            pts=[(11,51),(18,33),(29,36),(30,19),(42,24),(53,10)]
            path(3,*pts,w=7)
            path(0,*pts,w=2)
            for x,y in pts[1:-1]:
                if key=='fissure':
                    stone(x+4,y,4)
                elif key=='whip':
                    fire(x,y,4)
                else:
                    path(1,(x,y),(x-7,y+3),(x-8,y-4))
    elif i==3:
        pts=[(13,40),(22,18),(39,39),(51,19)]
        for j,(x,y) in enumerate(pts):
            if j:
                p=pts[j-1]
                if key in ('chain','throw'):
                    path(1,p,(x-7,y-4),(x-3,y+3),(x,y),w=2)
                else:
                    path(2,p,(x,y),w=3)
            if key=='fuse':
                fire(x,y,5)
            elif key=='skip':
                stone(x,y,6)
            elif key=='bounce':
                edge((x-6,y+5),(x+6,y-6),4)
            elif key=='bridge':
                edge((x,y+8),(x,y-8),6)
            else:
                spark(x,y,7 if key=='zodiac' else 4)
                if key=='bond':
                    curve(x,y,6,0,6.2)
                if key=='throw':
                    curve(x,y,7,-2,1.5)
    elif i==5:
        if key=='storm':
            sign('gewitterwolke',n=48)
        else:
            for j in range(-2,3):
                x,y=32+j*8,29+(j%2)*11
                if key=='slide':
                    stone(x,y,7)
                else:
                    edge((x+(8 if key=='rain' else 0),y-17),(x,y+9),3 if key!='hail' else 5)
                if key=='hail':
                    spark(x,y-14,4)
                if key=='blades':
                    path(1,(x-3,y-10),(x+3,y-10))
    elif i==8:
        for j in range(-2,3):
            x=32+j*9
            y=21+j*j*2
            if key=='surge':
                fire(x,y+7,6)
            elif key=='avalanche':
                stone(x,y,6)
            elif key=='glacier':
                edge((x,40),(x,y-8),6)
            elif key=='blessing':
                spark(x,y,7)
            elif key=='ride':
                sign('spuk',x,y,14)
            elif key=='stomp':
                path(0,(x,y-7),(x-3,y+2),(x+2,y),(x,42),w=2)
        if key=='tide':
            for j in range(-2,3):
                edge((32+8*j,32+j*j),(32+10*j,13+j*j*2),3)
        curve(32,44,22,-3.04,-.1,3,.54)
        curve(32,51,19,-3.04,-.1,2,.48)
        if key=='sweep':
            slash(32,31,5.95,21)
    elif i==11:
        poly(3,(32,9),(51,16),(47,39),(32,54),(17,39),(13,16))
        path(1,(32,10),(50,17),(46,38),(32,52),(18,38),(14,17),(32,10),w=2)
        if key=='fort':
            for j in (-1,0,1):
                stone(32+j*7,32,5)
        elif key=='firewall':
            fire(32,34,10)
        elif key=='shards':
            sign('splitter')
        elif key=='ground':
            sign('lightning')
        elif key=='life':
            sign('heilen')
        elif key=='twin':
            sign('spuk',26,30,19)
            sign('spuk',39,30,19)
        elif key=='gustguard':
            for j in range(3):
                curve(32,24+j*5,11,0,3.14)
        else:
            edge((32,18),(32,48),10)
    elif i==13:
        for j in range(3):
            edge((36,22+8*j),(10+j*3,33+j*7),3)
        if key=='roll':
            fire(37,34,11)
        elif key=='jump':
            sign('lichtschwingen',37,29)
        elif key=='trinity':
            for j in range(3):
                spark(*point(j*2.09,12,35,30),7)
        else:
            sign(dict(image='blizzard',shortcircuit='lightning',ghost='spuk')[key],37,30,34)
    else:
        if key=='gust':
            for j in range(3):
                curve(26+j*5,22+j*9,13,-2.8,1,2,.56)
            return rim(im,active)
        if i in (6,10,14):
            curve(32,41,22,0,6.28,2,.44)
        if i==7:
            for j in range(3):
                slash(32,32,2.1*j,20-3*j)
        if i==4:
            for j in range(8):
                edge(point(j*.785,12),point(j*.785,23),3)
        signs={'thunder':'lightning','frost':'blizzard','pull':'leerenblitz','sunlight':'sonnenfeuer',
               'snow':'gletscher','voltage':'erdung','quicksand':'sandhose','judgment':'richtspruch',
               'pit':'erdgrab','tornado':'feuersturm','well':'finsternis','breathice':'dampf',
               'plasma':'ueberladung','pillars':'bergkristall','eye':'finsternis','skulls':'spuk',
               'revenge':'lightning','lift':'lichtschwingen','atone':'heilen','soul':'seelenbrand'}
        if key in signs:
            sign(signs[key],32,30,33 if i in (4,7) else 39)
        else:
            count = dict(flower=6,rose=8,dynamo=3,quake=3,chime=3,sparks=7,starfall=5,
                         whirl=3,orbit=3,halo=4,jet=1,carousel=4).get(key,8)
            for j in range(count):
                a=j*ANGLES/count
                x,y=point(a,13,32,32)
                if key in ('orbit','quake'):
                    stone(x,y,6)
                elif key in ('wheel','blaze','sparks','jet'):
                    fire(x,y,5 if key!='jet' else 11)
                elif key in ('flower','rose'):
                    edge((32,32),point(a,20),6)
                elif key=='hedgehog':
                    edge((32,42),point(3.35+j*.39,23,32,42),4)
                elif key in ('thornwall','thorns'):
                    edge((x,43),(x+int(4*math.cos(a)),y-6),4)
                    if key=='thornwall':
                        path(2,(x,39),(x-4,33),(x+3,28))
                elif key=='cage':
                    path(1,(x,y),point(a+2.35,13),w=2)
                elif key in ('cyclone','whirl','rotor','carousel'):
                    edge((x,y),point(a+1.4,22),3)
                elif key in ('chime','dynamo','starfall','halo'):
                    spark(x,y,6)
                    if key=='chime':
                        path(2,(x,y),(x,12),w=2)
                else:
                    edge((x,y),point(a+.25,22),5)
            spark(32,32,7)
    return rim(im,active)

@lru_cache(None)
def fusion_core(a,b):
    arr=np.array(glyph(RX[PAIRS.index((a,b))],34))
    yy,xx=np.mgrid[:34,:34]
    choice=(np.sin(np.arctan2(yy-16,xx-16)*2+.07*np.hypot(xx-16,yy-16))>0)
    colors=np.array([BASE[ELEMENTS[a+1]],BASE[ELEMENTS[b+1]]])
    arr[:,:,:3]=colors[choice.astype(int),np.clip(3-arr[:,:,0]//64,0,3)]
    return Image.fromarray(arr)


def fusion(a,b,i,j):
    im=Image.fromarray(background('A',True,F).astype('uint8'))
    d=ImageDraw.Draw(im)
    # The two orbiting forms spiral into the shared reaction emblem.
    for side,(el,kind) in enumerate(((a,i),(b,j))):
        R=BASE[ELEMENTS[el+1]]
        def pt(x,y):
            return (63-x,63-y) if side else (x,y)
        def line(*pts,w=2,t=1):
            d.line([pt(x,y) for x,y in pts],R[t],width=w)
        def dot(x,y,r):
            u,v=pt(x,y)
            d.ellipse((u-r,v-r,u+r,v+r),R[1],outline=R[0])
        for r in (21,24):
            line(*[(32+int(math.cos(u*.08)*r),32+int(math.sin(u*.08)*r))
                   for u in range(35,66)],w=2 if r==21 else 1,t=3)
        if kind==0:
            line((10,26),(19,15),(31,10),w=3)
            dot(30,11,4)
        elif kind==1:
            for k in range(3):
                line((13,23),(15+k*7,8+k))
        elif kind==2:
            line((9,25),(31,8),w=4)
            line((9,25),(31,8),t=0,w=1)
        elif kind==3:
            line((11,24),(18,13),(29,10))
            for x,y in ((11,24),(18,13),(29,10)):
                dot(x,y,2)
        elif kind==4:
            for k in range(5):
                line((19,19),(11+k*5,10+(k-2)**2*2))
        elif kind==5:
            for k in range(4):
                line((13+k*5,8),(10+k*5,21-k*2))
        elif kind==6:
            line((9,21),(15,12),(30,10),(24,17),(9,21))
        elif kind==7:
            line(*[(20+round(u*.3*math.cos(u*.41)),16+round(u*.3*math.sin(u*.41))) for u in range(28)])
        elif kind==8:
            for k in range(2):
                line((9+k*4,24),(13+k*4,14),(24+k*4,8))
        else:
            for x,y in ((12,15),(17,11),(23,10)):
                dot(x,y,2)
            dot(20,18,4)
    im.alpha_composite(fusion_core(a,b),(15,15))
    return rim(im,True)


def build():
    project=Project()
    seen=set()
    board=Image.new('RGB',(8*66,15*66),(18,22,32))
    for i,(name,_,_) in enumerate(FORMS):
        frames=[card(i,e) for e in range(8)]
        for e,frame in enumerate(frames):
            seen.add(frame.tobytes())
            board.paste(Image.fromarray(frame),(e*66,i*66))
        assert len(seen)==8*(i+1), (name,'duplicate')
        project.sprite('icon_form_'+name,frames,(0,0))
    atlas=[]
    for page,(a,b) in enumerate(combinations(range(7),2)):
        assert page==a*(13-a)//2+b-a-1
        sheet=np.zeros((640,640,4),dtype=np.uint8)
        for i in range(10):
            for j in range(10):
                if i==j:
                    continue
                frame=fusion(a,b,i,j)
                seen.add(frame.tobytes())
                sheet[64*i:64*i+64,64*j:64*j+64]=frame
        atlas.append(sheet)
    assert len(seen)==2010, len(seen)
    project.sprite('icon_fusion',atlas,(0,0))
    if '--preview' in sys.argv:
        from art_paths import UI_REACTIONS
        board.save(UI_REACTIONS.parent/'faehigkeiten_120.png')
        Image.fromarray(atlas[0]).save(UI_REACTIONS.parent/'fusionen_dampf.png')
    print('PASS 120 Einzelbilder und 1890 verschiedene Fusionen in 21 Bogen')


if __name__=='__main__':
    build()
