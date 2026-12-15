"""Blender 5.3, background mode. Bake the neutral spell kit in GameMaker world axes."""
from pathlib import Path
import struct
import zlib
import bpy
import numpy as np
from math import sin, cos, pi, tau

OUT = Path(__file__).resolve().parents[3] / 'datafiles' / 'skill3d'
OUT.mkdir(parents=True, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)


def body(name, columns, rows, patch, facets=False, count=None):
    """UV islands remain split. Weld normals along parametric seams, retain hard crystal faces."""
    positions, uvs, faces = [], [], []
    for part in range(count or 1):
        for row in range(rows + 1):
            for col in range(columns + 1):
                u, v = col / columns, row / rows
                positions.append(patch(u, v) if count is None else patch(u, v, part))
                uvs.append((u, v))
                if row and col:
                    i = len(positions) - 1
                    faces.append((i-columns-2, i-columns-1, i, i-1))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(positions, [], faces)
    mesh.update()
    assert not mesh.validate(), name
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    uv = mesh.uv_layers.new(name='flow')
    for loop in mesh.loops:
        uv.data[loop.index].uv = uvs[loop.vertex_index]
    mesh.calc_loop_triangles()
    normals = [v.normal.copy() for v in mesh.vertices]
    for j in range((rows+1)*(count or 1)):
        a = j*(columns+1)
        if (mesh.vertices[a].co-mesh.vertices[a+columns].co).length < .0001:
            normals[a] = normals[a+columns] = (normals[a]+normals[a+columns]).normalized()
    with (OUT / (name+'.vbuf')).open('wb') as stream:
        for tri in mesh.loop_triangles:
            for loop_index in tri.loops:
                k = mesh.loops[loop_index].vertex_index
                x, y, z = mesh.vertices[k].co
                nx, ny, nz = tri.normal if facets else normals[k]
                stream.write(struct.pack('<6fI2f', x,y,-z,nx,ny,-nz,0xffffffff,*uv.data[loop_index].uv))
    print(name, len(mesh.loop_triangles)*3)


def polar(a, r, h):
    return cos(tau*a)*r, sin(tau*a)*r, h


def flame(u, v):
    # Slightly asymmetric, back-curling plume with a closed foot.
    t = v*pi
    r = .014 + sin(t)**.72*(1.15-.47*v)
    a = tau*u+v*1.6
    r *= 1+.115*cos(a*3+v*4)+.065*sin(a*5-v)
    return (.63*v*v+.19*sin(4*v)+r*cos(a), .16*v**3+r*sin(a), v+.036*sin(t)*sin(3*a))


def leaf(u, v):
    # Folded single petal. Raised keel, bowed back, thin edge and an upturned tip.
    q = 2*u-1
    w = .014 + sin(pi*v)**.78*(.67+.55*v)
    return v-.075*q*q*w, q*w, v**1.8 + (.32*abs(q)**1.5-.14)*w + .045*cos(3*pi*q)*w


def shard(u, v):
    r = (.024, .79, 1, .013)[round(v*3)]
    h = (0, .13, .57, 1)[round(v*3)]
    x,y,z = polar(u, r, h)
    return x+.32*h, y, z


def bolt(u, v):
    # Long axis X. Radial cross-section with a separate animated centreline in the vertex shader.
    r = (.045 + sin(pi*v)**.5) * (1+.18*sin(9*pi*v))
    return v, r*cos(tau*u), r*sin(tau*u)*.8


body('disc', 32, 2, lambda u,v: polar(u, max(.001,v), 0))
body('flame', 12, 12, flame)
body('shell', 16, 10, lambda u,v: polar(u, max(.002,sin(v*pi)), .5-.5*cos(v*pi)))
body('leaf', 8, 10, leaf, True)
body('shard', 5, 3, shard, True)
body('bolt', 6, 32, bolt, True)
body('strip', 1, 16, lambda u,v: (v,2*u-1,0))
body('crown', 32, 4, lambda u,v: polar(u, .55+.45*v, v*(.68+.21*cos(tau*7*u)+.11*sin(tau*11*u))))

# Small compound meshes. A whole crown, fan or wheel costs one submission.
def parts(name, count, cols, rows, patch, facets=False):
    # Duplicate the UV seam instead of drawing a face from the end of one part to the following one.
    def map_part(u, v, part):
        return patch(part, part*tau/count, u, v)
    body(name, cols, rows, map_part, facets, count)


def curved(i, a, u, v):
    ang = a+(v-.5)*1.78
    w = (.014+sin(pi*v)**.71)*(.55+.45*v)
    r = .8+.19*w*(2*u-1)+.14*v
    return (cos(ang)*r, sin(ang)*r, w*(.22+.48*sin(pi*u))+.2*v)


def feather(i, a, u, v):
    w = 2*u-1
    t = v*pi
    side = (-1,1)[i%2]
    reach = 1-.17*(i//2)
    return (.72*v*v+(.21-.42*(i//2))*v+sin(t)*w*.17,
            side*(v*reach+.085*sin(t)*w), .22+.66*v**1.4-.18*abs(w)*sin(t))


def spire(i, a, u, v):
    x,y,z = shard(u,v)
    r = .71+.17*v
    return (r*cos(a)+.11*x, r*sin(a)+.11*y, z*(.62+.35*cos(i*3.1)))


def star(i, a, u, v):
    w = (.012+.08*sin(pi*v)**.53)*(2*u-1)
    r = (.01+v)*(.76+.23*cos(i*pi))
    return (r*cos(a)-w*sin(a), r*sin(a)+w*cos(a), .1+.44*(1-v)+.3*sin(pi*u)*sin(v*pi))


def helix(i, a, u, v):
    theta = a+v*1.48*tau
    r = .18+.66*v+.16*u
    return (cos(theta)*r, sin(theta)*r, v+.17*sin(pi*v)*(u-.5))


def veil(i, a, u, v):
    theta = a+(u-.5)*.81
    r = .94+.055*sin(pi*v)
    return (cos(theta)*r, sin(theta)*r, v*(1-.46*abs(2*u-1)**1.5))


def slit(i, a, u, v):
    # Longitudinal geode. The line of the fissure runs from x=0 to x=1.
    s = (-1,1)[i%2]
    k = i//2
    x,y,z = shard(u,v)
    return ((k+.5+.59*x+.13*s*v)/10, s*(.33+.21*sin(k*2.7)+.4*v)+y*.22,
            z*(.51+.45*sin(i*7.26)))


def turbine(i, a, u, v):
    ang = a+v*1.15
    r = .14+.84*v
    w = (.015+.14*sin(pi*v)**.7)*(u-.5)
    return (r*cos(ang)-w*sin(ang), r*sin(ang)+w*cos(ang), .07+.51*v+.29*sin(pi*u)*sin(pi*v))


def fang(i, a, u, v):
    x,y,z = shard(u,v)
    q = (i//2-2)*.34
    s = (-1,1)[i%2]
    return (q+.105*x+.3*z, s*(.41+.38*sin(pi*(q+.8)/1.6)+.14*y-.32*v*v), .07+.86*z)


def rock(u, v):
    a=tau*u
    k=.88+.09*cos(5*a+v*3)+.032*sin(9*a-v*4)
    return polar(u, max(.002,sin(v*pi)**.66)*k, .5-.49*cos(v*pi))


def mantle(i,a,u,v):
    theta=a+v*2.3
    r=.49+.46*v
    return (cos(theta)*r, sin(theta)*r, (.5+.42*cos(v*pi))+.26*(u-.5)*sin(v*pi))


def spike(u,v):
    r=(.012,.49,.92,1,.005)[round(v*4)]
    d=(0,.06,.22,.38,1)[round(v*4)]
    return (d, cos(tau*u)*r, .48+.48*sin(tau*u)*r)


def bow(u,v):
    t=(v-.5)*pi*100/180
    r=.92+.075*(2*u-1)*sin(v*pi)
    return (r*cos(t),r*sin(t),(.02+sin(pi*u))*(.15+.81*sin(pi*v)))


def coil(u,v):
    t=tau*v
    r=.92+.078*cos(tau*u)
    return (r*cos(t),r*sin(t),.5+.45*sin(tau*u)+.05*cos(t*5))


def wake(u,v):
    return (v, (u*2-1)*(.06+.94*v), (.055+.76*sin(pi*u)**.7+.17*sin(u*7*pi))*v**.86)


def billow(i,a,u,v):
    s=.55+.19*cos(i*2.28)
    x,y,z=polar(u,max(.003,sin(pi*v)),.5-.5*cos(v*pi))
    return (.5*cos(a)+.67*s*x, .45*sin(a)+.7*s*y, z*s+.11*cos(i*3))


parts('arc', 1, 5, 16, curved)
parts('wing', 6, 4, 8, feather)
parts('spires', 11, 5, 3, spire, True)
parts('sun', 10, 4, 6, star)
parts('vortex', 3, 3, 24, helix)
parts('veil', 7, 6, 4, veil, True)
parts('fault', 20, 5, 3, slit, True)
parts('rotor', 7, 4, 9, turbine)
parts('fangs', 10, 5, 3, fang, True)
parts('wisp', 3, 3, 12, mantle)
parts('cloud', 7, 9, 6, billow)
body('rock', 9, 6, rock, True)
body('blade', 6, 4, spike, True)
body('bow', 5, 24, bow)
body('hoop', 6, 44, coil)
body('wake', 16, 8, wake)

# Periodic noise, stretched filaments and micro-fractures packed as three linear masks.
rng = np.random.default_rng(21605)
yy, xx = np.mgrid[0:256,0:256]/256


def tile(nx, ny):
    lattice = rng.random((ny,nx))
    x, y = xx*nx, yy*ny
    i,j = np.floor(x).astype(int), np.floor(y).astype(int)
    a,b = x-i,y-j
    a,b = a*a*(3-2*a),b*b*(3-2*b)
    lo = lattice[j,i]*(1-a)+lattice[j,(i+1)%nx]*a
    hi = lattice[(j+1)%ny,i]*(1-a)+lattice[(j+1)%ny,(i+1)%nx]*a
    return lo*(1-b)+hi*b


noise = .54*tile(7,7)+.27*tile(14,14)+.13*tile(28,28)+.06*tile(56,56)
flow = .52*tile(21,4)+.28*tile(42,8)+.20*tile(84,16)
cracks = np.exp(-abs(tile(9,9)+.15*tile(32,32)-.575)*30)
pix = (np.stack([noise, flow, cracks],axis=-1)*255).astype('uint8')


def chunk(tag, data):
    return struct.pack('>I',len(data))+tag+data+struct.pack('>I',zlib.crc32(tag+data))


raw = b''.join(b'\x00'+row.tobytes() for row in pix)
(OUT/'flow.png').write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>2I5B',256,256,8,2,0,0,0))
                             +chunk(b'IDAT',zlib.compress(raw,9))+chunk(b'IEND',b''))
