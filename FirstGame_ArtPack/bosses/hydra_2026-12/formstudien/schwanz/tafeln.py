"""Export the tail loop at the existing Hydra's art-pixel scale."""

import argparse
from pathlib import Path
from shutil import copyfile

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont


COUNT = 24
WIDTH, HEIGHT = 160, 128
BACKGROUND = (21, 33, 47)
WATER = (31, 57, 72)
INK = (10, 12, 24)


def pixel_frame(path):
    with Image.open(path) as source:
        image = source.convert("RGBA")
    assert image.size == (WIDTH * 2, HEIGHT * 2), path
    small = image.resize((WIDTH, HEIGHT), Image.Resampling.BOX)
    alpha = small.getchannel("A").point(lambda value: 255 if value >= 128 else 0)
    assert alpha.getbbox() is not None, path
    small.putalpha(alpha)
    edge = alpha.filter(ImageFilter.MaxFilter(3))
    stroke = Image.new("RGBA", small.size)
    stroke.paste((*INK, 255), (0, 0, WIDTH, HEIGHT), edge)
    stroke.alpha_composite(small)
    return stroke


def preview(frame, scale, water):
    image = Image.new("RGBA", frame.size, WATER if water else BACKGROUND)
    if water:
        draw = ImageDraw.Draw(image)
        for i in range(13, WIDTH, 19):
            y = 20 + i * 19 % 89
            draw.line((i, y, min(i + 13, WIDTH), y), fill=(37, 65, 81), width=1)
    image.alpha_composite(frame)
    return image.convert("RGB").resize((WIDTH * scale, HEIGHT * scale), Image.Resampling.NEAREST)


def sheet(frames, numbers, columns, path, title, water):
    cell_width, cell_height = WIDTH * 2, HEIGHT * 2 + 26
    margin, top = 14, 52
    rows = (len(frames) + columns - 1) // columns
    sheet = Image.new("RGB", (columns * cell_width + margin * 2, top + rows * cell_height + margin), BACKGROUND)
    draw = ImageDraw.Draw(sheet)
    large = ImageFont.load_default(size=24)
    small = ImageFont.load_default(size=17)
    draw.text((margin, margin), title, font=large, fill=(226, 232, 234))
    for i, (frame, number) in enumerate(zip(frames, numbers)):
        x = margin + i % columns * cell_width
        y = top + i // columns * cell_height
        sheet.paste(preview(frame, 2, water), (x, y))
        draw.rectangle((x, y, x + cell_width - 2, y + cell_height - 2), outline=(62, 83, 95))
        draw.text((x + 9, y + cell_height - 24), f"{number + 1:02d}", font=small, fill=(226, 232, 234))
    sheet.save(path)


def main(source, output):
    output.mkdir(parents=True, exist_ok=True)
    samples = [pixel_frame(source / f"sichtbar_{i:02}.png") for i in range(COUNT)]
    curve_steps = range(0, COUNT, 4)
    curves = [pixel_frame(source / f"kurve_{i:02}.png") for i in curve_steps]
    assert len({frame.tobytes() for frame in samples}) == COUNT
    for frame in samples:
        left, top, right, bottom = frame.getchannel("A").getbbox()
        assert 0 < left < right < WIDTH and 0 < top < bottom < HEIGHT
    for i, full in zip(curve_steps, curves):
        above = samples[i]
        assert ImageChops.subtract(full.getchannel("A"), above.getchannel("A")).getbbox() is not None
    atlas = Image.new("RGBA", (WIDTH * 6, HEIGHT * 4))
    for i, frame in enumerate(samples):
        atlas.paste(frame, (i % 6 * WIDTH, i // 6 * HEIGHT))
    atlas.save(output / "atlas_24.png")
    sheet(curves, curve_steps, 3, output / "tafel_1_koerperkurve.png", "Schwanz · Gesamte Bewegung", False)
    sheet(samples[::2], range(0, COUNT, 2), 4, output / "tafel_2_wasserlinie.png", "Schwanz · Oberhalb der Wasserlinie", True)
    animation = [preview(frame, 3, True) for frame in samples]
    durations = [round((i + 1) * 1000 / 12) - round(i * 1000 / 12) for i in range(COUNT)]
    animation[0].save(
        output / "schwimmen.webp", save_all=True, append_images=animation[1:],
        duration=durations, loop=0, lossless=True,
    )
    with Image.open(output / "schwimmen.webp") as check:
        assert check.n_frames == COUNT and check.info["loop"] == 0
    copyfile(source / "schwanz.blend", output / "schwanz.blend")
    print(f"PASS {COUNT} different frames, waterline clipping, two sheets and a {sum(durations)} ms WebP loop")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    main(args.source, args.output)
