"""What a painted figure needs to look alive and solid in the game, computed from its finished atlases (nothing is
painted again): the Samurai, user 25.12.2026 ("Alles an der Samurai").

    python tests/tools/godot/build_living.py [--check DIR]      write the files below, then run.py import
                                             --check DIR        also sheets of all pictures with hip, cut and legs

Reads godot/assets/figures/samurai_1 (run) and samurai_2 (blows), written by import_assets.py: run it again after them.
Writes to godot/assets/figures/:
    samurai_1_form.png, samurai_2_form.png   half size, same cells: R, G slope of the surface (relief), B what belongs to
                                             the body above the hip, A how far hair and cape swing (never 0: see pack)
    samurai_legs.png, samurai_legs_form.png  the legs of the forty running pictures, thighs closed where the cape or the
                                             sword hand covered them
    samurai_living.json                      hip of every running and striking picture, in image pixels from the foot
"""
import json
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

sys.path.insert(0, str(Path(__file__).resolve().parent))
from import_assets import _vram_import  # noqa: E402

FIG = Path(__file__).resolve().parents[3] / "godot" / "assets" / "figures"
DIRS = ["down", "down_left", "left", "up_left", "up"]
PAGES = ["samurai_1", "samurai_2"]
LEG_CELL, LEG_ORIGIN, LEG_COLS = (150, 110), (75, 88), 8
# Hips the search gets wrong, read off the check sheets: picture -> (right of, above) the foot in image pixels.
HIPS = {"hit7_up_1": (-2, 43), "hit7_up_2": (-4, 43), "hit7_up_3": (30, 57), "hit7_up_5": (23, 58), "hit7_up_6": (-2, 44),
        "hit8_up_0": (25, 57), "hit8_up_1": (22, 59), "hit8_up_2": (35, 60), "hit8_up_6": (28, 58), "hit9_up_3": (35, 60)}
# Running pictures whose lifted shin has the colour of the cape: from, to (right of, above the foot) and half width, kept
# as leg; and the one where a corner of the cape looks like leg: right of, from, to above the foot, taken away.
SHINS = {"run_left_4": ((8, 50), (33, 44), 15), "run_left_5": ((20, 38), (50, 35), 15)}
CORNERS = {"run_up_left_1": (15, 30, 52)}


def load(name):
    d = json.loads((FIG / f"{name}.json").read_text(encoding="utf-8"))
    return d, np.array(Image.open(FIG / f"{name}.png").convert("RGBA"))


def cells(d, im):
    w, h = d["cell"]
    for key, (first, n) in d["anims"].items():
        for k in range(n):
            c, r = (first + k) % d["cols"], (first + k) // d["cols"]
            yield f"{key}_{k}", first + k, im[r * h:r * h + h, c * w:c * w + w].astype(np.float32)


def largest(mask, least):
    lab, n = nd.label(mask, np.ones((3, 3)))
    if not n:
        return mask
    size = nd.sum(mask, lab, range(1, n + 1))
    return np.isin(lab, 1 + np.flatnonzero(size >= least))


def parts(f, oy):
    """Masks of a picture: body, cape (with its outline), blade (with its outline), hand (a disc round the hilt)."""
    r, g, b, a = [f[..., i] for i in range(4)]
    light = f[..., :3].mean(2)
    body = a > 100
    top = np.flatnonzero(body.any(1))[0]
    red = body & (r > 1.5 * g) & (r > 1.3 * b) & (r > 48)
    cape = largest(nd.binary_opening(red), 70)
    dark = light < 52
    cape = cape | (nd.binary_closing(np.pad(cape, 6), iterations=5)[6:-6, 6:-6] & body & (r >= g))      # its dark folds
    cape = cape | (nd.binary_dilation(cape, iterations=3) & (dark | (a < 250)) & (a > 0))
    grey = body & (f[..., :3].max(2) - f[..., :3].min(2) < 26) & (light > 88) & (r - b < 12)
    lab, n = nd.label(nd.binary_dilation(grey, iterations=1), np.ones((3, 3)))
    best, blade, hand = 0, np.zeros_like(body), None
    yy, xx = np.mgrid[0:f.shape[0], 0:f.shape[1]]
    mid = np.array([xx[body].mean(), yy[body].mean()])
    for i in range(1, n + 1):
        p = np.argwhere((lab == i) & grey)[:, ::-1].astype(float)
        if len(p) < 40:
            continue
        c = p.mean(0)
        u, s, vt = np.linalg.svd(p - c, full_matrices=False)
        t = (p - c) @ vt[0]
        if np.ptp(t) > max(best, 28):
            best = np.ptp(t)
            blade = nd.binary_dilation(lab == i, iterations=2) & (a > 0)
            ends = [p[t.argmin()], p[t.argmax()]]
            hand = min(ends, key=lambda e: np.hypot(*(e - mid)))
    disc = np.zeros_like(body) if hand is None else np.hypot(xx - hand[0], yy - hand[1]) < 15
    return body, cape, blade, disc, light, hand


def hip_of(name, f, ox, oy):
    """Hip in cell pixels: its height follows the crown of the hair (a crouch lowers both), its place the trousers."""
    if name in HIPS:
        return ox + HIPS[name][0], oy - HIPS[name][1]
    body, cape, blade, disc, light, hand = parts(f, oy)
    green = body & (f[..., 1] >= f[..., 0]) & (light < 95) & ~blade
    rows = nd.binary_opening(green, np.ones((5, 9))).any(1)
    crown = np.flatnonzero(rows)[0]
    if name.startswith("run"):
        hy = crown + 104.0
    else:
        hy = oy - 62.0 + 0.55 * (crown - (oy - 168.0))
    band = body & ~cape & ~blade & ~disc
    ys = slice(int(hy) + 2, int(hy) + 26)
    xs = np.nonzero(band[ys])[1]
    hx = (np.percentile(xs, 12) + np.percentile(xs, 88)) / 2 if len(xs) > 30 else ox
    return float(hx), float(hy)


def scraps_off(mask, near, r):
    """Fringes and pinholes of a cut away, only where near is true."""
    yy, xx = np.mgrid[-r:r + 1, -r:r + 1]
    disk = np.hypot(xx, yy) <= r + 0.3
    clean = nd.binary_closing(np.pad(nd.binary_opening(mask, disk), 6), disk)[6:-6, 6:-6]
    lab, n = nd.label(~clean)
    if n:
        size = nd.sum(~clean, lab, range(1, n + 1))
        clean |= np.isin(lab, 1 + np.flatnonzero(size < 45))
    return np.where(near, clean, mask)


def upper(f, hip, oy):
    """What moves with the torso: all above the hip with the hem of the coat, cape, blade, sword arm."""
    body, cape, blade, disc, light, hand = parts(f, oy)
    yy, xx = np.mgrid[0:f.shape[0], 0:f.shape[1]]
    hx, hy = hip
    side = np.abs(xx - hx)
    keep = yy < hy + 9 - np.interp(side, [9, 21, 34, 48], [0, 11, 19, 21])       # a round hem, no straight cut
    cloth = (f[..., 1] >= f[..., 0]) & (light < 95) & (yy > hy + 2)               # trousers of the blow: they stay behind
    if hand is not None and hand[1] > hy - 14:       # a low blow: the sword arm reaches below the hip, from the shoulder
        v = np.array([hx, hy - 34.0]) - hand
        t = np.clip(((xx - hand[0]) * v[0] + (yy - hand[1]) * v[1]) / (v @ v), 0, 1)
        far = np.hypot(xx - hand[0] - t * v[0], yy - hand[1] - t * v[1])
        warm = f[..., 0] > f[..., 1] + 4             # straps and skin of the arm; the trousers are green
        arm = nd.binary_dilation(largest(nd.binary_opening(warm & (far < 15)), 12), iterations=3)
        fist = np.hypot(xx - hand[0], yy - hand[1])
        keep |= (far < 15) & arm | (far < 9) & (~cloth | (fist < 24))
        disc = disc & (arm | ~cloth | (fist < 10))
        held = nd.binary_dilation((far < 9) | arm | disc, iterations=2)
    else:
        held = disc
    keep = (keep | cape | blade | disc) & (f[..., 3] > 0)
    keep = scraps_off(keep, (yy > hy - 24) & ~blade & ~cape & ~held, 2) & (f[..., 3] > 0)
    lab, n = nd.label(nd.binary_dilation(keep), np.ones((3, 3)))
    if n > 1:                                        # a corner of the cape that hung on by the trousers alone goes with them
        size = nd.sum(keep, lab, range(1, n + 1))
        keep &= np.isin(lab, [1 + int(size.argmax())] + list(np.unique(lab[blade & keep])))
    return nd.binary_dilation(largest(keep, 160), iterations=2)      # no loose scraps; the soft edge stays


def legs(name, f, hip, ox, oy):
    """The legs alone, cut at the hip; what cape and sword hand hide of the thighs is filled with their cloth."""
    body, cape, blade, disc, light, hand = parts(f, oy)
    yy, xx = np.mgrid[0:f.shape[0], 0:f.shape[1]]
    hx, hy = hip
    sleeve = (light > 86) & (f[..., 0] > f[..., 2]) & (yy < hy + 26)
    own = (f[..., 3] > 0) & (yy > hy - 4) & ~cape & ~blade & ~disc & ~nd.binary_dilation(sleeve, iterations=2)
    own &= np.abs(xx - hx) < 19 + np.clip(yy - hy - 3, 0, 60)
    strap = body & (f[..., 0] > f[..., 2] + 6) & (f[..., 0] < 1.9 * f[..., 1]) & (light > 34) & (yy > hy + 24)
    strap = nd.binary_closing(largest(nd.binary_dilation(nd.binary_opening(strap), iterations=2), 60), iterations=3)      # bands round shin and ankle
    wine = (f[..., 0] > 1.3 * f[..., 1]) & (f[..., 2] > f[..., 1] - 2) & (light < 70)     # rests of the cape in its shade; straps are brown
    own &= ~(nd.binary_dilation(wine, iterations=1) & (yy < hy + 24) & (np.abs(xx - hx) > 13)) | strap
    red = nd.binary_opening((f[..., 0] > 2.0 * f[..., 1]) & (f[..., 2] > 1.05 * f[..., 1]) & (f[..., 0] > 34), np.ones((2, 2)))
    red = nd.binary_dilation(largest(red, 12), iterations=3) & (yy < hy + 46) & (np.abs(xx - hx) > 13)      # a corner of the cape
    own &= ~(red & ~strap)
    own &= yy > hy - 4 + np.clip((np.clip(np.abs(xx - hx) - 11, 0, None) ** 2) * 0.09, 0, 11)      # round shoulders, hidden by the coat
    own = scraps_off(own, (yy < hy + 44) & ~nd.binary_dilation(strap, iterations=3), 3)
    own = nd.binary_opening(own, np.ones((5, 5))) | (own & (strap | (yy > hy + 50)))      # no thread that ends in a crumb
    if name in SHINS:
        (x0, y0), (x1, y1), r = SHINS[name]
        u = np.clip(((xx - ox - x0) * (x1 - x0) + (oy - yy - y0) * (y1 - y0)) / ((x1 - x0) ** 2 + (y1 - y0) ** 2), 0, 1)
        own |= (np.hypot(xx - ox - x0 - u * (x1 - x0), oy - yy - y0 - u * (y1 - y0)) < r) & (f[..., 3] > 0) & ~cape
    if name in CORNERS:
        x0, y0, y1 = CORNERS[name]
        own &= ~((xx - ox > x0) & (oy - yy > y0) & (oy - yy < y1))
    own = largest(own & (f[..., 3] > 30), 60) | (own & (f[..., 3] <= 30))
    # the thighs from the hip down to where the legs show
    solid = own & (f[..., 3] > 200)
    low = solid & (yy > hy + 14)
    half = 17.0 - np.clip(yy - hy, 0, 40) * 0.12
    cx = hx
    if low.any():
        y0 = min(hy + 34, yy[low].max())
        near = low & (np.abs(yy - y0) < 6)
        if near.any():
            cx = hx + (np.clip(xx[near].mean(), hx - 14, hx + 14) - hx) * np.clip((yy - hy) / max(1.0, y0 - hy), 0, 1)
    plug = (yy > hy - 4) & (yy < hy + 30) & (np.abs(xx - cx) < half)
    cloth = solid & (f[..., 1] >= f[..., 0] - 2) & (light > 26) & (light < 90)
    out = f.copy()
    out[..., 3] *= own
    need = plug & (out[..., 3] < 250)
    if cloth.sum() > 40:
        at = nd.distance_transform_edt(~cloth, return_distances=False, return_indices=True)
        fill = nd.gaussian_filter(f[..., :3][at[0], at[1]], (2.5, 2.5, 0))
        mid = np.median(f[..., :3][cloth & (light > 36)], 0) if (cloth & (light > 36)).any() else fill.mean((0, 1))
        fill = 0.35 * fill + 0.65 * mid * np.clip(1.08 - np.abs(xx - hx) / 60, 0.7, 1)[..., None]       # rounded like a thigh
    else:
        fill = np.broadcast_to(np.array([30.0, 42.0, 36.0], np.float32), f[..., :3].shape)
    k = out[..., 3:] / 255.0
    out[..., :3] = np.where(need[..., None], out[..., :3] * k + fill * (1 - k), out[..., :3])
    out[..., 3] = np.where(need, 255.0, out[..., 3])
    # along the cut a soft edge and the dark line the painter would have drawn
    shape = out[..., 3] > 100
    gone = (f[..., 3] > 100) & ~shape
    cut = nd.binary_dilation(gone, iterations=4) & (yy > hy)
    soft = np.clip(nd.gaussian_filter(shape.astype(np.float32), 1.0) * 2 - 0.5, 0, 1) * 255
    out[..., 3] = np.where(cut, np.minimum(np.where(shape, 255, 0), soft), out[..., 3])
    ink = np.clip(1.6 - nd.distance_transform_edt(shape) / 2.2, 0, 1) * cut
    out[..., :3] *= (1 - 0.75 * ink)[..., None]
    return out


def slope(f):
    """Slope of the surface from the picture: the whole figure and every part between its dark lines is rounded."""
    a = f[..., 3] > 127
    light = f[..., :3].mean(2)
    r, g, b = f[..., 0], f[..., 1], f[..., 2]

    def dome(mask, size):
        d = np.clip(nd.distance_transform_edt(mask) / size, 0, 1)
        return np.sqrt(1 - (1 - d) ** 2) * size

    line = (light < nd.gaussian_filter(light, 3) - 7) & (light < 45)
    h = nd.gaussian_filter(dome(a, 30), 3.0) * 0.8 + nd.gaussian_filter(dome(a & ~line, 9), 1.3) * 0.9
    h += nd.gaussian_filter(light * a, 1.0) * 0.03
    gy, gx = np.gradient(h)
    n = np.stack([-gx, gy, np.full_like(gx, 0.9)], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    # a face stays nearly flat: relief on eyes and nose turns into blotches
    skin = a & (r > 140) & (g > 100) & (r > b * 1.05)
    skin = nd.binary_closing(largest(nd.binary_opening(skin), 90), iterations=5)
    k = np.clip(nd.gaussian_filter(skin.astype(np.float32), 2.0) * 1.3, 0, 1)[..., None] * 0.9
    n = n * (1 - k) + np.array([0.0, 0.17, 0.98]) * k
    return n / np.linalg.norm(n, axis=-1, keepdims=True)


def swing(f, hip, oy):
    """How far hair and cape swing: 0 at their root, 1 at their tips; soft, also a little beyond the painted edge."""
    body, cape, blade, disc, light, hand = parts(f, oy)
    yy, xx = np.mgrid[0:f.shape[0], 0:f.shape[1]]
    hx, hy = hip
    hair = body & (f[..., 1] >= f[..., 0]) & (light < 100) & ~blade & (yy < hy - 26)
    crown = np.flatnonzero(body.any(1))[0]
    head = np.array([hx, hy - 66.0])
    skull = np.hypot(xx - head[0], (yy - head[1]) * 0.9)
    w = np.where(hair, np.clip((skull - 34) / 46, 0, 1), 0.0)
    neck = np.hypot(xx - hx, yy - (hy - 42))
    w = np.where(cape, np.clip((neck - 26) / 52, 0, 1), w)
    known = (hair | cape)
    at = nd.distance_transform_edt(~known, return_indices=True)
    near = np.clip(1 - at[0] / 12, 0, 1) * ~body
    w = np.where(known, w, w[at[1][0], at[1][1]] * near)
    return np.clip(nd.gaussian_filter(w.astype(np.float32), 3.0), 0, 1)


def pack(n, up, w):
    """One picture of the form atlas. Alpha is never 0: Godot repaints the colours of empty pixels on import."""
    return np.stack([n[..., 0] * 127 + 128, n[..., 1] * 127 + 128, up * 255.0, 60 + w * 195], -1).clip(0, 255)


def work(job):
    name, i, f, ox, oy = job
    kind = name.split("_")[0]
    out = {"name": name, "i": i}
    if kind == "run" or kind.startswith("hit"):
        hip = hip_of(name, f, ox, oy)
        out["hip"] = (hip[0] - ox, oy - hip[1])
    else:
        hip = (ox, oy - 62.0)
    n = slope(f)
    up = upper(f, hip, oy) if kind.startswith("hit") else np.ones(f.shape[:2], bool)
    out["form"] = np.array(Image.fromarray(pack(n, up, swing(f, hip, oy)).astype(np.uint8)).resize(
        (f.shape[1] // 2, f.shape[0] // 2), Image.BOX))
    if kind == "run":
        L = legs(name, f, hip, ox, oy)
        pad = np.zeros((LEG_CELL[1], LEG_CELL[0], 4), np.float32)
        pn = np.dstack([np.zeros(pad.shape[:2]), np.zeros(pad.shape[:2]), np.ones(pad.shape[:2])])
        x0, y0 = ox - LEG_ORIGIN[0], oy - LEG_ORIGIN[1]
        ys, xs = slice(max(0, y0), min(f.shape[0], y0 + LEG_CELL[1])), slice(max(0, x0), min(f.shape[1], x0 + LEG_CELL[0]))
        to = (slice(ys.start - y0, ys.stop - y0), slice(xs.start - x0, xs.stop - x0))
        pad[to] = L[ys, xs]
        pn[to] = slope(L)[ys, xs]
        out["legs"], out["legs_form"] = pad, pack(pn, np.zeros(pad.shape[:2]), np.zeros(pad.shape[:2]))
    return out


def over(under, top):
    k = top[..., 3:] / 255
    out = under * (1 - k) + top * k
    out[..., 3] = np.maximum(under[..., 3], top[..., 3])
    return out


def check(folder, sheets, done, frames):
    """One sheet per blow: every picture on running legs, a cross on the hip; and one of the legs alone."""
    folder.mkdir(parents=True, exist_ok=True)
    w, h = 270, 250
    for kind in sheets:
        im = Image.new("RGB", (8 * w, 5 * h), (125, 135, 145))
        g = ImageDraw.Draw(im)
        for r, d in enumerate(DIRS):
            for k in range(8):
                name = f"{kind}_{d}_{k}"
                L = done[f"run_{d}_{k}"]
                base = np.zeros((h, w, 4), np.float32)
                x0, y0 = w // 2 - LEG_ORIGIN[0], 225 - LEG_ORIGIN[1]
                ch = min(LEG_CELL[1], h - y0)
                base[y0:y0 + ch, x0:x0 + LEG_CELL[0]] = L["legs"][:ch]
                f, ox, oy = frames[name]
                q, hip = done[name], L["hip"]
                if kind != "run":
                    m = np.array(Image.fromarray(q["form"][..., 2]).resize((f.shape[1], f.shape[0]), Image.BILINEAR)) / 255.0
                    f = f.copy()
                    f[..., 3] *= np.clip((m - 0.25) * 2, 0, 1)
                    dx, dy = round(hip[0] - q["hip"][0]), round(q["hip"][1] - hip[1])
                    top = Image.new("RGBA", (w, h))
                    top.paste(Image.fromarray(f.astype(np.uint8)), (w // 2 - ox + dx, 225 - oy + dy))
                    base = over(base, np.array(top).astype(np.float32))
                t = Image.fromarray(base.clip(0, 255).astype(np.uint8))
                im.paste(t, (k * w, r * h), t)
                x, y = k * w + w // 2 + hip[0], r * h + 225 - hip[1]
                g.line((x - 5, y, x + 5, y), fill="yellow")
                g.line((x, y - 5, x, y + 5), fill="yellow")
            g.text((4, r * h + 3), f"{kind}_{d}", fill="yellow")
        im.resize((8 * w * 3 // 4, 5 * h * 3 // 4), Image.LANCZOS).save(folder / f"{kind}.png")


def main():
    jobs, frames, metas = [], {}, {}
    for p in PAGES:
        d, im = load(p)
        metas[p] = d
        ox, oy = d["origin"]
        for name, i, f in cells(d, im):
            jobs.append((name, i, f, ox, oy))
            frames[name] = (f, ox, oy)
    with ProcessPoolExecutor(4) as pool:
        done = {q["name"]: q for q in pool.map(work, jobs, chunksize=12)}
    for p in PAGES:
        d = metas[p]
        w, h = d["cell"][0] / 2, d["cell"][1] / 2
        sheet = np.zeros((round(d["rows"] * h), round(d["cols"] * w), 4), np.uint8)
        sheet[...] = (128, 128, 0, 60)
        for key, (first, n) in d["anims"].items():
            for k in range(n):
                q = done[f"{key}_{k}"]
                x, y = round(q["i"] % d["cols"] * w), round(q["i"] // d["cols"] * h)
                t = q["form"][:sheet.shape[0] - y, :sheet.shape[1] - x]
                sheet[y:y + t.shape[0], x:x + t.shape[1]] = t
        Image.fromarray(sheet).save(FIG / f"{p}_form.png")
        _vram_import(FIG / f"{p}_form.png")
    lw, lh = LEG_CELL
    for key, out in (("legs", "samurai_legs"), ("legs_form", "samurai_legs_form")):
        sheet = np.zeros((lh * 5, lw * LEG_COLS, 4), np.uint8)
        for r, d in enumerate(DIRS):
            for k in range(8):
                sheet[r * lh:r * lh + lh, k * lw:k * lw + lw] = done[f"run_{d}_{k}"][key].clip(0, 255)
        Image.fromarray(sheet).save(FIG / f"{out}.png")
    hips = {}
    for name, q in done.items():
        if "hip" in q:
            hips.setdefault(name.rsplit("_", 1)[0], []).append([round(q["hip"][0], 1), round(q["hip"][1], 1)])
    (FIG / "samurai_living.json").write_text(json.dumps({"legs": {"cell": LEG_CELL, "origin": LEG_ORIGIN, "cols": LEG_COLS,
        "rows": 5, "dirs": DIRS}, "hips": hips}), encoding="utf-8")
    if "--check" in sys.argv:
        kinds = ["run"] + sorted({n.split("_")[0] for n in done if n.startswith("hit")})
        check(Path(sys.argv[sys.argv.index("--check") + 1]), kinds, done, frames)
    print(f"{len(done)} pictures, {sum(map(len, hips.values()))} hips")


if __name__ == "__main__":
    main()
