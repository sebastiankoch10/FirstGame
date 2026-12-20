"""Lays the same steps of several recordings side by side (rows: recordings, columns: steps).

    python tests/tools/godot/compare.py NAME --steps 406,408,410,414,418,424 --crop x,y,w,h [--scale 0.5]
        [--sets seqA,seqB] [--labels "mit Effekten,ohne Effekte"]

Reads the folders named by --sets as written by `run.py frames`, writes NAME.png beside them.
"""
import sys
from PIL import Image, ImageDraw, ImageFont
from run import OUT, split


def main():
    name = sys.argv[1]
    vals, _ = split(sys.argv[2:], {"steps": "", "crop": "", "scale": "0.5", "sets": "seqA,seqB,seqC", "labels": ""})
    steps = [int(v) for v in vals["steps"].split(",")]
    rows = []
    for folder in vals["sets"].split(","):
        row = []
        for st in steps:
            im = Image.open(OUT / folder / f"f{st:05d}.png").convert("RGB")
            if vals["crop"]:
                x, y, w, h = [int(v) for v in vals["crop"].split(",")]
                im = im.crop((x, y, x + w, y + h))
            k = float(vals["scale"])
            row.append(im.resize((int(im.width * k), int(im.height * k)), Image.LANCZOS))
        rows.append(row)
    w, h = rows[0][0].size
    sheet = Image.new("RGB", (len(steps) * (w + 2) - 2, len(rows) * (h + 2) - 2), (70, 70, 70))
    for r, row in enumerate(rows):
        for c, im in enumerate(row):
            sheet.paste(im, (c * (w + 2), r * (h + 2)))
    if vals["labels"]:
        draw, font = ImageDraw.Draw(sheet), ImageFont.load_default(size=22)
        for r, text in enumerate(vals["labels"].split(",")):
            x, y = 10, r * (h + 2) + 8
            box = draw.textbbox((x, y), text, font=font)
            draw.rectangle((box[0] - 6, box[1] - 4, box[2] + 6, box[3] + 4), fill=(12, 14, 20))
            draw.text((x, y), text, font=font, fill=(240, 232, 214))
    out = OUT / f"{name}.png"
    sheet.save(out)
    print(out, sheet.size)


if __name__ == "__main__":
    main()
