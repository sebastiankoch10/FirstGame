"""Small 2D painting kit: flat parts with hard light from the upper left, dark lines between parts and around."""
import math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageChops

SS = 3
LINE = (38, 22, 16)

def smooth(pts, n=10):
    out = []
    L = len(pts)
    for i in range(L):
        p0, p1, p2, p3 = pts[i-1], pts[i], pts[(i+1) % L], pts[(i+2) % L]
        for k in range(n):
            t = k / n
            out.append(tuple(0.5*((2*p1[j]) + (-p0[j]+p2[j])*t + (2*p0[j]-5*p1[j]+4*p2[j]-p3[j])*t*t + (-p0[j]+3*p1[j]-3*p2[j]+p3[j])*t**3) for j in range(2)))
    return out

class Fig:
    def __init__(self, w=300, h=260, seed=1):
        self.w, self.h = w, h
        self.img = Image.new("RGBA", (w*SS, h*SS), (0, 0, 0, 0))
        self.rng = random.Random(seed)
        self.nrng = np.random.default_rng(seed)

    def _mask(self):
        m = Image.new("L", self.img.size, 0)
        return m, ImageDraw.Draw(m)

    def _paint(self, m, col, depth=7, line=True, tex=6, flat=False):
        a = np.array(m) > 127
        if not a.any():
            return
        def moved(dx, dy):
            return np.roll(np.roll(a, dy*SS, 0), dx*SS, 1)
        rgb = np.zeros(a.shape + (3,), np.float32)
        rgb[:] = col
        if not flat:
            d = depth
            shade = a & ~moved(-d, -d)                 # lower right
            deep = a & ~moved(-d//2, -d//2)
            lit = a & ~moved(d*2//3, d*2//3)           # upper left
            rgb[shade] = np.array(col) * 0.64
            rgb[deep] = np.array(col) * 0.46
            rgb[lit] = np.minimum(np.array(col) * 1.3 + 8, 205)
            small = self.nrng.normal(0, tex, (a.shape[0]//(SS*3)+1, a.shape[1]//(SS*3)+1))
            noise = np.kron(small, np.ones((SS*3, SS*3)))[:a.shape[0], :a.shape[1]]
            rgb = np.clip(rgb + noise[..., None], 0, 255)
        layer = np.zeros(a.shape + (4,), np.uint8)
        layer[..., :3] = rgb.astype(np.uint8)
        layer[a, 3] = 255
        if line:
            ring = np.array(m.filter(ImageFilter.MaxFilter(2*SS*2-1))) > 127
            under = np.zeros(a.shape + (4,), np.uint8)
            under[ring] = LINE + (255,)
            self.img.alpha_composite(Image.fromarray(under))
        self.img.alpha_composite(Image.fromarray(layer))

    def poly(self, pts, col, soft=True, **kw):
        m, d = self._mask()
        p = smooth(pts) if soft else pts
        d.polygon([(x*SS, y*SS) for x, y in p], fill=255)
        self._paint(m, col, **kw)

    def oval(self, cx, cy, rx, ry, col, ang=0.0, **kw):
        c, s = math.cos(math.radians(ang)), math.sin(math.radians(ang))
        pts = []
        for i in range(48):
            a = i/48*math.tau
            x, y = math.cos(a)*rx, math.sin(a)*ry
            pts.append((cx + x*c - y*s, cy + x*s + y*c))
        self.poly(pts, col, soft=False, **kw)

    def tube(self, pts, radii, col, **kw):
        """A limb, neck or tail: circles along a path with changing radius."""
        m, d = self._mask()
        for i in range(len(pts)-1):
            (x0, y0), (x1, y1) = pts[i], pts[i+1]
            for k in range(25):
                t = k/24
                x, y = x0+(x1-x0)*t, y0+(y1-y0)*t
                r = radii[i] + (radii[i+1]-radii[i])*t
                d.ellipse([(x-r)*SS, (y-r)*SS, (x+r)*SS, (y+r)*SS], fill=255)
        self._paint(m, col, **kw)

    def line(self, pts, col=LINE, w=2):
        d = ImageDraw.Draw(self.img)
        d.line([(x*SS, y*SS) for x, y in pts], fill=col + (255,), width=w*SS, joint="curve")

    def glow(self, x, y, r, col, core=True):
        halo = Image.new("RGBA", self.img.size, (0, 0, 0, 0))
        ImageDraw.Draw(halo).ellipse([(x-r*2.2)*SS, (y-r*2.2)*SS, (x+r*2.2)*SS, (y+r*2.2)*SS], fill=col + (120,))
        self.img.alpha_composite(halo.filter(ImageFilter.GaussianBlur(r*SS*1.1)))
        d = ImageDraw.Draw(self.img)
        d.ellipse([(x-r)*SS, (y-r)*SS, (x+r)*SS, (y+r)*SS], fill=col + (255,))
        if core:
            hot = tuple(min(255, int(c*0.4+160)) for c in col)
            d.ellipse([(x-r*.5)*SS, (y-r*.6)*SS, (x+r*.4)*SS, (y+r*.3)*SS], fill=hot + (255,))

    def done(self, shadow=(60, 16)):
        small = self.img.resize((self.w, self.h), Image.LANCZOS)
        a = np.array(small.split()[3])
        solid = Image.fromarray(np.where(a > 110, 255, 0).astype(np.uint8))
        ring = solid.filter(ImageFilter.MaxFilter(5))
        out = Image.new("RGBA", small.size, (0, 0, 0, 0))
        rx, ry = shadow
        sh = Image.new("RGBA", small.size, (0, 0, 0, 0))
        cx, by = self.w//2, self.h - 22
        if rx > 0:
            ImageDraw.Draw(sh).ellipse([cx-rx, by-ry, cx+rx, by+ry], fill=(0, 0, 0, 110))
        out.alpha_composite(sh.filter(ImageFilter.GaussianBlur(3)))
        edge = Image.new("RGBA", small.size, LINE + (0,))
        edge.putalpha(ring.filter(ImageFilter.GaussianBlur(0.6)))
        out.alpha_composite(edge)
        out.alpha_composite(small)
        return out
