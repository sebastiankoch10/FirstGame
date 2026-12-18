"""K72: native two-pixel animation strips. Run from the repository root."""
import json
import math as m
import re
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'assets'))
from art_paths import TECHNIQUE_BOOK_2026_12

ROOT = TECHNIQUE_BOOK_2026_12 / 'reaktionen'
GREY = (24, 48, 80, 112, 152, 188, 224, 255)
LAYERS = ('ferne', 'kern', 'naehe')
PAIRS = dict(sandhose=(6, 5), lichtschwingen=(6, 7), spuk=(6, 4),
             bergkristall=(5, 7), erdgrab=(5, 4), finsternis=(7, 4))
sin, cos, TAU = m.sin, m.cos, m.tau


def render(name, n, phase, size):
    im = [Image.new('RGBA', (size, size)) for _ in LAYERS]
    pens = list(map(ImageDraw.Draw, im))
    cx, cy = size // 2, size*3//4
    t = n*TAU/8
    a = (0.18, .46, .84, 1)[n] if phase == 'an' else (1, .71, .35, .1)[n] if phase == 'aus' else 1
    if phase == 'an':
        t -= TAU/2
    def point(p):
        return round(cx+p[0]), round(cy+p[1])

    def ink(i):
        return (GREY[i],)*3+(255,)

    def shape(layer, grey, *pts):
        pens[layer].polygon(list(map(point, pts)), ink(grey))

    def stroke(layer, grey, *pts, width=1):
        pens[layer].line(list(map(point, pts)), ink(grey), width=width)

    def glint(layer, x, y, r, value=7):
        shape(layer, value-2, (x-r, y), (x, y-r*.55), (x+r, y), (x, y+r*.55))
        stroke(layer, value, (x, y-r), (x, y+r))

    def stone(layer, x, y, r, k=2):
        shape(layer, k, (x-r, y), (x-.5*r, y-r), (x+r*.7, y-.67*r), (x+r, y+.4*r), (x, y+r))
        shape(layer, k+2, (x-r, y), (x-.5*r, y-r), (x+r*.7, y-.67*r), (x, y))
        stroke(layer, k+3, (x-.5*r, y-r), (x+r*.6, y-.67*r))

    def strand(layer, col, path, w):
        shape(layer, col, *path, *((x, y+w*sin(m.pi*i/(len(path)-1))) for i, (x, y) in reversed(list(enumerate(path)))))

    if name == 'sandhose':
        # The outer rim coils faster near the narrow foot. Corners break into downwind dust.
        for j in range(13):
            f = (j/13+t/TAU)%1
            x, y = -a*(5+74*f), -a*(6+f*(34+12*sin(j*9)))
            r = (2+7*sin(f*m.pi))*a
            pens[0].ellipse([point((x-r,y-r*.64)),point((x+r,y+r*.64))], ink(1+j%3))
            stroke(0, 4, (x-r,y),(x-r*.5,y-r*.5),(x+r*.5,y-r*.5))
        for j in range(13):
            h = j/12
            path = []
            for i in range(27):
                u = i/26
                z = (h+u*.14)*a
                b = t*2+u*4.9+j*2.7
                path.append((z*14*sin(t+z*4)+(6+36*z)*cos(b)*a, -z*100+sin(b)*(3+z*7)))
            strand(j % 3, 2+j % 4, path, 4+5*h)
            stroke(j % 3, 6 if j % 3 else 4, *path[6:20])
        for i in range(35):
            f = (i*.618+t/TAU) % 1
            r = 9+f*46
            z = t*2+i*2.4
            x, y = a*(cos(z)*r-f*f*28), a*(-99*f+sin(z)*r*.17)
            stone(2 if sin(z) > 0 else 0, x, y, 1+(i % 4)*sin(f*m.pi), 1+i % 3)
    elif name == 'lichtschwingen':
        for s in (-1, 1):
            # Hinge at the shoulder, primary feathers lag, secondaries fold over them.
            for j in range(12):
                h = j/11
                beat = sin(t-h*1.6)
                ox, oy = s*10, -26
                ex = ox+s*a*(39+16*sin(h*m.pi)-12*h+beat*6)
                ey = oy+a*(-37+54*h+beat*12)
                bx = ox+s*17*a
                by = oy+a*(-23+24*h+beat*6)
                l = 0 if j%2 else 1
                shape(l, 3+j%3, (ox, oy), (bx, by-6*a), (ex, ey), (ex-s*9*a, ey+6*a), (bx, by+6*a))
                stroke(l, 7, (ox, oy), (bx, by-3*a), (ex, ey))
                if j%2 == 0:
                    stroke(2, 6, (ox, oy+2), (bx, by+3*a), (ex-s*15*a, ey+4*a))
                    glint(2, ex+s*(3+3*cos(t+j)), ey+6+4*sin(t+j), 1+j%3)
    elif name == 'spuk':
        for j in range(5):
            angle = j*TAU/5+t
            l = 0 if sin(angle)<0 else 2
            def pos(b):
                return (a*137*cos(b), a*54*sin(b)-17-10*sin(3*b+t))
            for q in range(3):
                path = [(x, y+q*4+sin(i*.67+t)*q) for i in range(21)
                        for x, y in [pos(angle-.88+.044*i)]]
                strand(l if q!=1 else 1, (1,4,2)[q], path, 9-q*3)
            x, y = pos(angle)
            shape(l, 1, (x-10,y+3), (x-9,y-9), (x-4,y-15), (x+5,y-14),
                  (x+10,y-8), (x+9,y+3), (x+4,y+11), (x,y+8), (x-4,y+11))
            stroke(l, 5, (x-9,y-7), (x-4,y-14), (x+4,y-13), (x+9,y-7), width=2)
            for s in (-1,1):
                stroke(l, 7, (x+s*7,y-7), (x+s*3,y-5), width=2)
            shape(l, 6, (x-4,y+3), (x,y-2), (x+4,y+3), (x+2,y+7+sin(t)*2), (x,y+4), (x-3,y+8))
    elif name == 'bergkristall':
        for j in range(15):
            b = j*TAU/15
            stone(0 if sin(b)<0 else 2, cos(b)*27*a, sin(b)*10, (4+j%6)*a)
        for j in (-1,1,0):
            x = j*14*a
            y = -8
            w = (14-6*abs(j))*a
            h = (72-32*abs(j))*a
            tip = (x*1.7,y-h)
            shoulder = (x*1.45-w,y-h*.69)
            shape(1, 2, (x-w*.72,y), shoulder, tip, (x*1.45+w,y-h*.66), (x+w*.64,y))
            shape(1, 5, (x-w*.72,y), shoulder, tip, (x*1.23+2,y-h*.59), (x,y))
            shape(1, 7, tip, (x*1.45+w,y-h*.66), (x*1.23+2,y-h*.59))
            stroke(1, 6, shoulder, tip, (x*1.23+2,y-h*.59), (x,y))
            if phase == 'aus':
                stroke(1, 0, shoulder, (x+2,y-h*.5), (x-3,y-h*.39), (x+w,y-h*.2), width=2)
        glint(2, 1,-44*a, 5+3*sin(t))
        for j in range(17):
            f = (j*.618-t/TAU)%1
            b = j*2.4
            r = (20+146*f)*a
            x, y = cos(b)*r, sin(b)*r*.4-8
            if phase == 'aus':
                stone(2, x*(1-a), y*(1-a)-26*sin(n*m.pi/4), 2+j%4, 3)
            else:
                stroke(0, 4, (x*1.04,y*1.04), (x,y))
                glint(0, x, y, 1+2*sin(f*m.pi))
    elif name == 'erdgrab':
        seam = [(i*9*a, (sin(i*1.46)*6+i*.8)*a) for i in range(-10,11)]
        for s in (-1,1):
            edge = [(x, y+s*a*(3+17*sin(i*m.pi/20))*(.85+.14*cos(i+t))) for i,(x,y) in enumerate(seam)]
            shape(1, 0, *seam, *reversed(edge))
            stroke(1, 3, *edge, width=2)
            for j,(x,y) in enumerate(edge[2:-2:2]):
                l = 0 if s<0 else 2
                stone(l, x, y, a*(4+j%4), 1)
                stroke(l, 1, (x,y), (x+8,y+s*8*a), (x+5,y+s*13*a), (x+14,y+s*(18+j%4)*a))
                stroke(l, 5, (x-3,y), (x,y-s*4*a), (x+3,y-s*6*a))
                glint(1, x+4*sin(t+j), y*.5, 1+j%2, 5)
    elif name == 'finsternis':
        for j in range(38):
            b = j*2.4+t
            r = (31+(j*27)%78)*a
            path = [(r*cos(b+i*.047), r*.47*sin(b+i*.047)) for i in range(12)]
            strand(0, 1+j%2, path, 3+j%4)
            if j%3 == 0:
                stroke(0, 5, *path[4:9])
        for j in range(28):
            b = j*TAU/28+t
            r = (22+6*sin(3*b+t))*a
            stroke(1, 5, (cos(b)*15*a,-54+sin(b)*15*a), (cos(b)*r,-54+sin(b)*r))
        r = 17*a
        pens[1].ellipse([point((-r,-54-r)),point((r,-54+r))], ink(7))
        pens[1].ellipse([point((-r+1,-53-r)),point((r-2,-56+r))], ink(0))
        glint(2, r*cos(t),-54+r*sin(t), 5)
        for j in range(14):
            b = t+j*TAU/14
            glint(2, 106*a*cos(b), 49*a*sin(b), 1+j%3, 6)
    elif name == 'sandhose_aufschlag':
        u = (n+1)/8
        for j in range(25):
            b = j*TAU/25
            r = 43*sin(u*1.52)
            x, y = r*cos(b), r*.5*sin(b)
            l = 0 if y<0 else 2
            stone(l, x, y-18*sin(u*m.pi)*(j%3)/2, 1+4*sin(u*m.pi), 1+j%3)
            strand(1, 2+j%3, [(r*cos(b+i*.05),r*.5*sin(b+i*.05)) for i in range(9)], -9*sin(u*m.pi))
    elif name == 'spuk_zeichen':
        shape(1, 1, (-6,-7),(-3,-10),(3,-10),(6,-7),(5,-1),(2,0),(0,2),(-2,0),(-5,-1))
        stroke(0, 5, (-6,-7),(-3,-10),(3,-10),(6,-7))
        for s in (-1,1):
            stroke(2, 7, (s*4,-6),(s*2,-5))
        stroke(2, 6, (0,-3),(0,-2+n%2))
    if phase == 'fusion':
        # The two elements converge on opposite curved paths at impact.
        for j, el in enumerate(PAIRS[name]):
            b = j*m.pi+t
            r = 6+abs(n-2)*11
            x, y = cos(b)*r, -22+sin(b)*r
            strand(0, 4, [((r+i)*cos(b-i*.09),-22+(r+i)*sin(b-i*.09)) for i in range(13)], 3)
            if el == 7:
                glint(2, x, y, 7)
            elif el == 5:
                stone(2, x, y, 6, 3)
            elif el == 6:
                for q in range(3):
                    stroke(2, 6, (x-8,y+q*3-5),(x+3,y+q*3-5),(x+6-q,y+q*3-7))
            else:
                for i,k in ((6,6),(5,0)):
                    pens[2].ellipse([point((x-i,y-i)),point((x+i,y+i))], ink(k))
        glint(2, 0,-22, (1,4,12,4)[n])
    return im


def build(name, size):
    out = ROOT/name
    out.mkdir(exist_ok=True)
    grid = 1 if name == 'spuk_zeichen' else 2
    data = dict(name=name, cell=size*grid, art_pixel=grid, strict_ramp=True,
                anchor=[.5,.75], hit_column=3, fps=10, neutral_rows=True,
                rank_blocks=False, haki=False, loop=name!='sandhose_aufschlag',
                elements=PAIRS.get(name), sheets=[])
    preview = Image.new('RGB',(size*5,size),(29,27,42))
    for phase in (['an','loop','aus','fusion'] if name in PAIRS else ['loop'] if data['loop'] else ['hit']):
        count = 4 if phase in ('an','aus','fusion') else 8
        strips = [Image.new('RGBA',(count*size,size)) for _ in LAYERS]
        for n in range(count):
            frames = render(name,n,phase,size)
            for strip,frm in zip(strips,frames):
                box = frm.getbbox()
                assert box and min(*box[:2],size-box[2],size-box[3])>=1, (name,phase,n,box)
                strip.paste(frm,(size*n,0))
                sample = {'an':1,'loop':0,'aus':2,'fusion':2,'hit':3}
                if n==sample[phase] or phase=='loop' and n==4:
                    col = 2 if n==4 else dict(an=0,loop=1,aus=4,fusion=3,hit=1)[phase]
                    preview.paste(frm,(col*size,0),frm)
        for layer,strip in zip(LAYERS,strips):
            path = name+('_' if phase in ('loop','hit') else '_'+phase+'_')+layer+'.png'
            assert {col for _,col in strip.getcolors()} <= {(g,g,g,255) for g in GREY}|{(0,0,0,0)}
            strip.resize((count*size*grid,size*grid),Image.Resampling.NEAREST).save(out/path)
            data['sheets'].append(dict(file=path,phase=phase,layer=layer,columns=count,rows=['neutral']))
    (out/'lieferung.json').write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    preview.save(out/'kontakt.png')


def overview():
    """Animate the original paths in preview colours. No separate game assets."""
    src=(Path(__file__).resolve().parents[3]/'scripts/style_colors/style_colors.gml').read_text('utf-8')
    palettes={}
    for el in (4,5,6,7,'void'):
        start='void:[' if el=='void' else f'case {el}:return ['
        row=src.split(start,1)[1].split(']',1)[0]
        tones=[tuple(map(int,c.split(','))) for c in re.findall(r'make_color_rgb\((.*?)\)',row)][::-1]
        assert len(tones)==4
        tones.insert(0,tuple(x*.3 for x in tones[0]))
        cuts=[0,.22,.5,.8,1]
        ramp=[0]*768
        for g in GREY:
            p=g/255
            i=next(i for i in range(4) if p<=cuts[i+1])
            w=(p-cuts[i])/(cuts[i+1]-cuts[i])
            ramp[3*g:3*g+3]=[round(a+(b-a)*w) for a,b in zip(tones[i],tones[i+1])]
        palettes[el]=ramp
    schemes=[(5,5,6),(6,7,7),('void',4,6),(5,7,7),('void',5,4),('void','void',7)]
    font=ImageFont.load_default(size=17)
    small=ImageFont.load_default(size=14)
    base=Image.new('RGB',(1088,534),'#10141e')
    pen=ImageDraw.Draw(base)
    pen.text((20,16),'ELEMENTREAKTIONEN',font=font,fill='#f2e7cb')
    for j,key in enumerate(PAIRS):
        x,y=12+j%3*356,52+j//3*237
        pen.rounded_rectangle((x,y,x+351,y+231),radius=8,fill='#202836',outline='#344153')
        pen.text((x+175,y+10),key.capitalize(),font=font,fill='#f2e7cb',anchor='mt')
    frames=[]
    for start in ('an','fusion'):
        for phase in (start,'loop','loop','aus'):
            for n in range(8 if phase=='loop' else 4):
                frame=base.copy()
                label='Reaktion' if start=='an' else 'Fusion'
                step={'an':'Auftakt','fusion':'Auftakt','loop':'Wirkung','aus':'Ausklang'}[phase]
                ImageDraw.Draw(frame).text((1066,18),label+'   /   '+step,font=small,fill='#a5dccc',anchor='rt')
                for j,key in enumerate(PAIRS):
                    size=384 if key in ('spuk','bergkristall') else 256
                    x,y=187+j%3*356,52+j//3*237+(163 if j==0 else 146)
                    for layer,element in zip(render(key,n,phase,size),schemes[j]):
                        tone=layer.getchannel('R')
                        tone.putpalette(palettes[element])
                        frame.paste(tone.convert('RGB'),(x-size//2,y-size*3//4),layer.getchannel('A'))
                frames.append(frame)
    frames[0].save(ROOT/'k72_vorschau.gif',save_all=True,append_images=frames[1:],loop=0,duration=100,disposal=1)


if __name__ == '__main__':
    for key in PAIRS:
        build(key,384 if key in ('spuk','bergkristall') else 256)
    build('sandhose_aufschlag',128)
    build('spuk_zeichen',16)
    overview()
    print('PASS 6 Reaktionen, 6 Fusionen, Staubaufschlag und Kopfzeichen')
