"""Pack additional K66 artwork. Run with the actor name. No GameMaker import."""
import argparse
import json
from pathlib import Path
import subprocess

from PIL import Image
import numpy as np
from scipy import ndimage

import temple_delivery as t


def regions(src, columns, rows, threshold=100, minimum=360):
    alpha = np.asarray(Image.open(t.ROOT/src).convert("RGBA"))[:, :, 3]
    labels, _ = ndimage.label(alpha >= threshold, np.ones((3, 3)))
    mass = np.bincount(labels.ravel())
    boxes = [(x.start, y.start, x.stop, y.stop)
             for i, (y, x) in enumerate(ndimage.find_objects(labels), 1) if mass[i] >= minimum]
    if len(boxes) != columns*rows:
        raise ValueError(f"{src} · {len(boxes)} Motive")
    boxes.sort(key=lambda b: b[1]+b[3])
    return [sorted(boxes[i:i+columns]) for i in range(0, len(boxes), columns)]


def frame(actor, action, direction, i, src, crop, dst, anchors):
    return dict(direction=direction, index=i, file=f"frames/{actor}/{action}/{direction}/{i:02}.png",
                source_file=src, source_rect=crop, anchors=anchors, pack=[[src, *crop, *dst]])


def baboon(d):
    actor = "laubpavian"
    d["concepts"].update(selected="02", selected_name="Laubpavian")
    origin = [104, 166]
    t.register(d, actor, "Laubpavian", [208, 184], origin, "Unterkante der tragenden Knöchel im vorderen Standbild")
    d["actors"][actor].update(mirror=t.MIRROR, scale_source=112/156)
    # The five atlases share the same scale. Register the supporting feet, including the offset of the rear foot in profile.
    for action, delay in zip(t.MOTIONS, [145, 95, 105, 88, 125]):
        src = f"quellen/{actor}_{action}.png"
        cells = []
        job = dict(actor=actor, id=actor+"/"+action, action=action, frames=8, directions=t.DIRS,
                   frame_ms=delay, loop=action in ("idle", "walk"), frames_data=cells)
        if action == "attack":
            job.update(windup=0, contact=4, recovery=6, contact_checked=True)
        for r, row in enumerate(regions(src, 8, 5)):
            for i, (x0, y0, x1, y1) in enumerate(row):
                px = x0+round((x1-x0)*[.5, .58, .68, .60, .5][r])
                crop = [x0-2, y0-2, x1-x0+4, y1-y0+4]
                scale = 112/156
                dst = [origin[0]-round((px-crop[0])*scale), origin[1]-round((y1-crop[1])*scale),
                       round(crop[2]*scale), round(crop[3]*scale)]
                def point(x, y):
                    return [round(dst[0]+(x-crop[0])*scale), round(dst[1]+(y-crop[1])*scale)]
                anchors = dict(ground=origin, core=point(px, y0+.53*(y1-y0)))
                if action == "attack" and i == job["contact"]:
                    anchors["contact"] = point(*[(850,187),(837,383),(821,578),(822,777),(833,961)][r])
                f = frame(actor, action, t.DIRS[r], i, src, crop, dst, anchors)
                f["source_pivot"] = [px, y1]
                cells.append(f)
        d["jobs"].append(job)


def prepare(key):
    step = t.ORDER.index(key)+2
    previous = t.MANIFEST.read_bytes()
    d = json.loads(previous)
    if d["step"] < step-1:
        raise ValueError("Fehlende frühere Teillieferung")
    d["step"] = max(step, d["step"])
    d["jobs"] = [j for j in d["jobs"] if not j["actor"].startswith(key)]
    if key == "laubpavian":
        baboon(d)
    else:
        import temple_court
        temple_court.create(d,key,frame)
    try:
        t.save(d)
        t.pack()
        for job in d["jobs"]:
            for f in job["frames_data"]:
                if f.pop("pack", None):
                    f["ink"] = t.ink(t.ROOT/f["file"])
        for actor, info in d["actors"].items():
            if actor.startswith(key):
                still = next(j for j in d["jobs"] if j["actor"] == actor)["frames_data"][0]
                info["origin_evidence"] = dict(file=still["file"], ink=still["ink"])
        if key!="laubpavian":
            temple_court.measure(d,key)
        t.save(d)
        t.build_preview(d)
    except BaseException:
        t.MANIFEST.write_bytes(previous)
        raise
    subprocess.run(["pwsh", "-NoProfile", "-File", str(Path(__file__).with_name("temple_sequence.ps1")),
                    "-Base", str(t.ROOT), "-Actor", key], check=True)
    if not t.check(d):
        raise SystemExit(1)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("actor", choices=t.ORDER)
    prepare(parser.parse_args().actor)
