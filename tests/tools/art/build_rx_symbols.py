"""Pixel glyphs for K72 cards. Rasterize shapes independently on both native grids."""
from pathlib import Path
import math
import json
import sys
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'assets'))
from art_paths import UI_REACTIONS

RX = ('dampf ueberladung splitter feuersturm blizzard gewitterwolke magma gletscher erdung '
      'sonnenfeuer prisma richtspruch seelenbrand seelenfrost leerenblitz sandhose '
      'lichtschwingen spuk bergkristall erdgrab finsternis').split()
MORE = ('fusion combo_hit flaeche kette explosion ueber_zeit verlangsamen betaeuben festhalten '
        'zusammenziehen heilen begleiter geschosse seelenbrand_b lightning').split()
RAMP = [24,48,80,112,152,188,224,255]


def glyph(key, n):
    body = Image.new("L",(n,n))
    d = ImageDraw.Draw(body)
    big = n>=28
    mid = (n-1)/2
    unit = (n-4 if big else n-3)/12
    def p(x,y):
        return round(mid+x*unit),round(mid+y*unit)
    def line(v,*pts,w=1):
        d.line([p(*i) for i in pts],RAMP[v],width=max(1,round(w*unit)),joint='curve')
    def shape(v,*pts):
        d.polygon([p(*i) for i in pts],RAMP[v])
    def oval(v,x,y,r,h=None):
        h = r if h is None else h
        d.ellipse([p(x-r,y-h),p(x+r,y+h)],RAMP[v] if v>=0 else 0)
    def star(x,y,r):
        shape(6,(x-r,y),(x-.25*r,y-.25*r),(x,y-r),(x+.25*r,y-.25*r),
              (x+r,y),(x+.25*r,y+.25*r),(x,y+r),(x-.25*r,y+.25*r))
        line(7,(x,y-.5*r),(x,y+.5*r))
    def flame(x,y,r,black=False):
        pts=[(-1,.35),(-.83,-.59),(-.35,-.3),(-.18,-1.34),(.56,-.56),(.65,-.13),
             (.94,-.44),(.92,.47),(.52,1),(-.49,1)]
        shape(2 if black else 5,*[(x+r*i,y+r*j) for i,j in pts])
        shape(6 if black else 7,(x-r*.5,y+r*.48),(x+r*.1,y-r*.56),(x+r*.5,y+r*.49),(x,y+r))
    def bolt(x=0,y=0,r=1):
        pts = [(1,-6),(5,-6),(1,-1),(5,-1),(-3,6),(-1,1),(-5,1)]
        shape(6,*[(x+i*r,y+j*r) for i,j in pts])
        line(7,(x+2*r,y-5*r),(x-2*r,y),(x+2*r,y),(x-r,y+3*r))
    def radial(i,count,r):
        a = i*math.tau/count
        return r*math.cos(a),r*math.sin(a)
    def gem(x,y,r):
        shape(4,(x,y-r),(x+r*.58,y-r*.38),(x+r*.36,y+r),(x-r*.36,y+r),(x-r*.58,y-r*.38))
        shape(7,(x,y-r),(x+r*.58,y-r*.38),(x,y))
        line(6,(x-r*.58,y-r*.38),(x,y),(x,y+r))
    def cloud(y):
        for x,h,r in [(-3.5,0,2.4),(0,-1.1,3.3),(3.5,0,2.4)]:
            oval(5,x,y+h,r)
            line(7,(x-r*.68,y+h-.55*r),(x,y+h-.8*r))
        line(3,(-4,y+2),(4,y+2))
    if key=='lightning':
        bolt()
    elif key=='dampf':
        cloud(1.4)
        for x in (-3,1,4):
            line(7,(x,-3),(x-1,-4),(x,-6))
        line(4,(-4,5),(4,5))
    elif key in ('ueberladung','explosion'):
        count = 8 if key=='ueberladung' else 6
        shape(5,*[radial(i,2*count,6 if i%2==0 else 2.8) for i in range(count*2)])
        if key=='ueberladung':
            oval(1,0,0,2.9)
            bolt(0,0,.53)
        else:
            star(0,0,3.4)
    elif key=='splitter':
        for j in range(6):
            shape(4,radial(j,6,6),radial(j-.48,6,3),radial(j,6,1.8),radial(j+.48,6,3))
            line(7,radial(j,6,5.2),radial(j-.26,6,2.8))
    elif key in ('feuersturm','sandhose'):
        if key=='feuersturm':
            flame(0,-2.3,3)
        else:
            shape(5,(-6,-5),(6,-5),(4,-3),(-3,-2))
            line(7,(-4,-5),(3,-5))
        for i in range(3):
            y = -1+2.6*i
            line(3,(-5+i*2,y+1),(4-i,y),w=2)
            line(7,(-5+i*2,y),(4-i,y-1))
        if key=='sandhose':
            oval(6,-4,4,.9)
            oval(4,5,3,.8)
    elif key=='blizzard':
        for i in range(6):
            line(6,(0,0),radial(i,6,5.5))
            for s in (-1,1):
                line(7,radial(i,6,3),radial(i+s*.41,6,4.2))
        star(0,0,2)
    elif key=='gewitterwolke':
        cloud(-1.6)
        bolt(-1,2.8,.56)
    elif key=='magma':
        shape(3,(-6,4),(-4,-2),(0,-4),(5,-2),(6,4),(1,6))
        line(7,(-5,2),(-2,0),(1,2),(4,-2))
        line(6,(1,2),(0,5))
        for x in (-4,0,4):
            line(6,(x,-4),(x,-5))
    elif key in ('gletscher','bergkristall'):
        if key=='gletscher':
            for j in (-1,1,0):
                shape(5,(j*5,-5+abs(j)*2),(j*3+2,5),(j*3-2,5))
                line(7,(j*5,-5+abs(j)*2),(j*3,3))
        else:
            gem(0,-1,5)
            star(4,-3,2)
            for x in (-4,0,4):
                oval(4,x,4,1.6,1.1)
    elif key in ('erdung','flaeche'):
        oval(5,0,2,6,3)
        oval(-1,0,2,4.6,1.6)
        if key=='erdung':
            bolt(0,-1.6,.72)
        else:
            for x in (-3,0,3):
                line(7,(x,-4+abs(x)*.54),(x,1))
    elif key=='sonnenfeuer':
        for i in range(8):
            line(6,radial(i,8,4.4),radial(i,8,6))
        flame(0,.3,3.3)
    elif key=='prisma':
        shape(4,(0,-5),(-4,4),(3,4))
        line(7,(-6,0),(-1,0),(0,-4))
        for y in (-4,0,4):
            line(6,(1,0),(6,y))
    elif key=='richtspruch':
        for x in (-4,0,4):
            bolt(x,-1,.44)
            line(6,(x,3),(x,5))
        line(4,(-5,-5),(5,-5))
    elif key.startswith('seelenbrand'):
        # Fallen body, leap of fire, standing recipient.
        line(4,(-6,5),(-2,4),(-1,5),w=2)
        oval(6,-5,2,1.2)
        oval(6,4,0,1.3)
        line(5,(4,2),(4,5),w=2)
        if key=='seelenbrand':
            flame(-1,-2,2.8,True)
            line(7,(1,-4),(4,-4),(3,-5))
        else:
            flame(-4,-1,1.8,True)
            flame(3,-3,2,True)
            line(7,(-3,-4),(0,-5),(1,-4))
    elif key in ('spuk','seelenfrost'):
        oval(5,0,-1.5,4.4)
        shape(5,(-4,-1),(4,-1),(4,5),(1,3),(-1,5),(-2,3),(-5,5))
        for s in (-1,1):
            line(0,(s,-1),(s*3,-2),w=1.5)
            if key=='seelenfrost':
                gem(s*4,-3,2.6)
        oval(0,0,1.7,1,1.7)
        if key=='spuk':
            line(7,(-3,-4),(0,-5),(2,-5))
    elif key=='leerenblitz':
        oval(4,0,0,5.4)
        oval(0,0,0,4.1)
        bolt(0,0,.84)
    elif key=='lichtschwingen':
        for s in (-1,1):
            for i in range(3):
                shape(6-i,(s,0),(s*(6-i),-5+3*i),(s*(5-i),-1+3*i),(s,4))
                line(7,(s,2),(s*(6-i),-5+3*i))
        star(0,2,1.6)
    elif key=='erdgrab':
        shape(4,(-6,-2),(-1,-5),(-3,0),(0,1),(-3,5),(-6,3))
        shape(5,(2,-5),(6,-2),(6,3),(0,5),(3,0),(0,0))
        line(7,(-1,-5),(-3,0),(0,1))
    elif key=='finsternis':
        for i in range(8):
            line(6,radial(i,8,4.5),radial(i,8,6))
        oval(7,0,0,4.3)
        oval(0,-.7,.45,3.5)
    elif key in ('fusion','zusammenziehen'):
        for i in range(4 if key=='zusammenziehen' else 2):
            c = 4 if key=='zusammenziehen' else 2
            line(5,radial(i,c,6),radial(i,c,2),w=2)
            line(7,radial(i-.23,c,4.5),radial(i,c,2),radial(i+.23,c,4.5))
        if key=='fusion':
            gem(0,0,5)
    elif key in ('combo_hit','geschosse'):
        for i in range(3):
            x = -5+i*3
            line(5,(x,5-i),(x+4,-3-i),w=2)
            if key=='geschosse':
                oval(7,x+4,-3-i,1.3)
        if key=='combo_hit':
            star(2,0,4)
    elif key=='kette':
        line(4,(-4,3),(0,-4),(4,3),w=2)
        for x,y in [(-4,3),(0,-4),(4,3)]:
            oval(7,x,y,1.8)
    elif key=='ueber_zeit':
        for s in (-1,1):
            shape(5,(-4,s*5),(4,s*5),(0,0))
            line(7,(-5,s*5),(5,s*5))
        line(7,(0,0),(0,4))
    elif key=='verlangsamen':
        for y in (-5,-1,3):
            line(6,(-4,y),(0,y+2),(4,y),w=2)
    elif key=='betaeuben':
        oval(4,0,1,5,2)
        oval(-1,0,1,4,1)
        star(-3,-2,3)
        star(3,-3,2)
        star(1,4,2)
    elif key=='festhalten':
        line(6,(-3,1),(-3,-3),(0,-5),(3,-3),(3,1),w=2)
        shape(5,(-5,0),(5,0),(5,5),(-5,5))
        line(0,(0,2),(0,4))
    elif key=='heilen':
        line(6,(0,-5),(0,5),w=3)
        line(7,(-5,0),(5,0),w=3)
    elif key=='begleiter':
        for x in (-4,0,4):
            oval(6,x,-4+abs(x)*.5,1.7)
        oval(5,0,3,3.7,2.6)
        oval(7,0,2,1.5,1)
    else:
        raise KeyError(key)
    if big:
        # A separate one-pixel bevel on the larger grid. Leave room for the ink outline.
        import numpy as np
        b = np.array(body)
        b[(b>80)&(np.roll(b,1,axis=0)==0)] = 255
        b[(b>80)&(np.roll(b,-1,axis=0)==0)] = 112
        body = Image.fromarray(b)
    mask = body.point(lambda x: 255 if x else 0)
    out = Image.new('RGBA',(n,n))
    out.paste((24,24,24,255),mask=mask.filter(ImageFilter.MaxFilter(3)))
    out.paste(Image.merge('RGB',(body,)*3),mask=mask)
    return out


if __name__ == '__main__':
    UI_REACTIONS.mkdir(exist_ok=True)
    records, hashes = {}, set()
    sheet = Image.new('RGB',(1050, 12*48))
    d = ImageDraw.Draw(sheet)
    for i, key in enumerate(RX+MORE):
        x,y = i//12*350, i%12*48
        for j,col in enumerate(('#ede0bf','#121c36')):
            d.rectangle((x+175*j,y,x+175*j+174,y+47),fill=col)
            d.text((x+175*j+62,y+16),key,fill='#18213c' if j==0 else '#fff2cd')
        for n in ((16,) if key=='lightning' else (16,28)):
            im = glyph(key,n)
            assert im.tobytes() not in hashes and im.size==(n,n)
            hashes.add(im.tobytes())
            assert {c for _,c in im.getcolors()} <= {(g,g,g,255) for g in RAMP}|{(0,0,0,0)}
            for j in range(2):
                sheet.paste(im,(x+175*j+(5 if n==16 else 28),y+(48-n)//2),im)
            name = f'{key}_{n}.png'
            im.save(UI_REACTIONS/name)
            records[name] = dict(zelle_px=[n,n],bilder=1)
    sheet.save(UI_REACTIONS/'kontakt.png')
    (UI_REACTIONS/'lieferung.json').write_text(json.dumps(dict(grautreppe=RAMP,dateien=records),indent=2)+'\n',encoding='utf-8')
    print('PASS',len(records),'Symbole, Maße, RGBA, Grautreppe, verschiedene Bilder')
