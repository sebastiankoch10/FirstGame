#!/usr/bin/env python3
"""Export fully elemental Form A sprites from Blender's marked Hydra renders."""

import argparse
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "bosses"))
import build_hydra as hydra


STATES = ("closed", "open")
COLS, ROWS, CELL = 8, 4, 250
PHASE_HEADS = ("ice", "lightning", "dark", "ice", "lightning")
SKIN_LEVELS = np.array([0, 0, 1, 1, 2, 0, 0, 0, 0, 1], dtype=np.uint8)
RENDER_KEYS = [*hydra.HEAD_A_SKIN, *hydra.HEAD_A_SEAM]
DETAILS = [*hydra.RAMPS["bone"], *hydra.RAMPS["tooth"], *hydra.RAMPS["throat"], hydra.EYE]
INK = hydra.hex_rgb(hydra.INK)
BACKGROUND = (21, 33, 47)
ENCODED_RGB = np.array([hydra.hex_rgb(c) for c in RENDER_KEYS + DETAILS], dtype=np.int32)


def decode_frame(path):
    with Image.open(path) as source:
        return hydra.reduce_block(np.asarray(source.convert("RGBA")))


def indices_for(frame):
    solid = frame[:, :, 3] != 0
    rgb = frame[solid, :3].astype(np.int32)
    # Rank edge blends against the complete palette, including unpainted surfaces.
    distances = ((rgb[:, None, :] - ENCODED_RGB[None, :, :]) ** 2).sum(axis=2)
    indices = distances.argmin(axis=1)
    assert np.count_nonzero(indices < len(RENDER_KEYS)) > len(indices) * .45
    return solid, indices


def with_outline(frame):
    result = hydra.outline(hydra.drop_specks(frame), INK)
    result[result[:, :, 3] == 0] = 0
    return Image.fromarray(result)


def atlas(frames):
    output = Image.new("RGBA", (CELL * COLS, CELL * ROWS))
    for i, frame in enumerate(frames):
        assert frame.size == (CELL, CELL)
        output.paste(frame, (i % COLS * CELL, i // COLS * CELL))
    return output


def colour_lut(palette):
    shades = np.array([hydra.hex_rgb(c) for c in palette["schuppen"]], dtype=np.uint8)
    assert len(shades) == 3
    return np.concatenate((
        shades[SKIN_LEVELS], np.array([hydra.hex_rgb(c) for c in DETAILS], dtype=np.uint8),
    ))


def preview_sheet(previews, palettes, elements, columns, file, title):
    width, height = 306, 224
    top, margin = 52, 16
    rows = (len(elements) + columns - 1) // columns
    image = Image.new("RGB", (columns * width + margin * 2, top + rows * height + margin), BACKGROUND)
    draw = ImageDraw.Draw(image)
    big, normal = ImageFont.load_default(size=24), ImageFont.load_default(size=20)
    draw.text((margin, margin), title, font=big, fill=(225, 233, 239))
    for i, element in enumerate(elements):
        x = margin + i % columns * width
        y = top + i // columns * height
        sprite = previews[element]
        image.paste(sprite, (x + (width - sprite.width) // 2, y + 7), sprite)
        draw.rectangle((x, y, x + width - 3, y + height - 3), outline=(59, 78, 93))
        draw.text((x + 14, y + height - 31), palettes[element]["name"], font=normal, fill=(223, 231, 236))
        for index, tone in enumerate(palettes[element]["schuppen"]):
            dx = x + width - 71 + index * 19
            draw.rectangle((dx, y + height - 31, dx + 13, y + height - 17), fill=tone)
    image.save(HERE / file)


def export(source, palettes):
    meta = json.loads((source / "renders.json").read_text(encoding="utf-8"))
    assert set(meta["head"]) == set(STATES) and "body" not in meta
    previews = {}
    preview_step = 27
    luts = {key: colour_lut(palette) for key, palette in palettes.items()}
    for state in STATES:
        heads = {element: [] for element in palettes}
        masks = []
        for i in range(hydra.HEAD_STEPS):
            frame = decode_frame(source / f"head_{state}_{i:02}.png")
            solid, indices = indices_for(frame)
            for element, lut in luts.items():
                variant = frame.copy()
                variant[solid, :3] = lut[indices]
                heads[element].append(with_outline(variant))
            glow = hydra.drop_specks(decode_frame(source / f"glow_{state}_{i:02}.png"))
            op = glow[:, :, 3] > 0
            glow[op, :3] = 255
            glow[~op] = 0
            masks.append(Image.fromarray(glow))
        for element, frames in heads.items():
            folder = HERE / element
            folder.mkdir(exist_ok=True)
            atlas(frames).save(folder / f"{state}.png")
            if state == "closed":
                head = frames[preview_step].copy()
                colour = hydra.hex_rgb(palettes[element]["leuchten"])
                glow_tint = Image.new("RGBA", head.size, (*colour, 255))
                glow_tint.putalpha(masks[preview_step].getchannel("A"))
                head.alpha_composite(glow_tint)
                crop = head.crop(head.getbbox())
                crop.thumbnail((142, 91), Image.Resampling.NEAREST)
                previews[element] = crop.resize((crop.width * 2, crop.height * 2), Image.Resampling.NEAREST)
        atlas(masks).save(HERE / f"glow_{state}.png")
    meta["sheet"] = {"cols": COLS, "rows": ROWS, "cell": [CELL, CELL], "indices": "row-major"}
    meta["phase_heads"] = PHASE_HEADS
    (HERE / "koepfe.json").write_text(json.dumps(meta, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    preview_sheet(previews, palettes, PHASE_HEADS[:3], 3, "startkoepfe.png", "Hydra A · Eis, Blitz und Dunkelheit")
    preview_sheet(
        previews, palettes, (*PHASE_HEADS[:3], "fire", "wind", "earth", "light"),
        4, "alle_elemente.png", "Hydra A · Alle sieben Elemente",
    )


def verify(palettes):
    active = json.loads((HERE / "koepfe.json").read_text(encoding="utf-8"))
    original = json.loads((hydra.PIXEL / "hydra.json").read_text(encoding="utf-8"))
    assert active["head"] == original["head"]
    assert active["neck_radius_px"] == original["neck_radius_px"]
    allowed_detail = {hydra.hex_rgb(c) for c in DETAILS} | {INK, (0, 0, 0)}
    for state in STATES:
        base_alpha = None
        for element, palette in palettes.items():
            with Image.open(HERE / element / f"{state}.png") as file:
                sheet = np.asarray(file)
            assert sheet.shape == (CELL * ROWS, CELL * COLS, 4)
            alpha = sheet[:, :, 3]
            assert set(np.unique(alpha)) == {0, 255} and not np.any(sheet[alpha == 0, :3])
            rgb = sheet[alpha != 0, :3].astype(np.uint32)
            keys = np.unique((rgb[:, 0] << 16) | (rgb[:, 1] << 8) | rgb[:, 2])
            colours = {(int(key) >> 16, (int(key) >> 8) & 255, int(key) & 255) for key in keys}
            skin = {hydra.hex_rgb(c) for c in palette["schuppen"]}
            assert skin <= colours <= allowed_detail | skin, (state, element, colours - (allowed_detail | skin))
            if base_alpha is None:
                base_alpha = alpha
            assert np.array_equal(alpha, base_alpha)
            for i in range(hydra.HEAD_STEPS):
                x, y = CELL * (i % COLS), CELL * (i // COLS)
                assert alpha[y:y + CELL, x:x + CELL].any()
        with Image.open(HERE / f"glow_{state}.png") as file:
            mask = np.asarray(file)
        lit = mask[:, :, 3] > 0
        assert mask.shape == (CELL * ROWS, CELL * COLS, 4) and np.all(mask[lit, :3] == 255)
        assert not np.any(mask[~lit, :3])
    print("PASS seven element palettes, 32 directions open and closed, shared glow and original attachment points")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    palettes = json.loads((HERE / "paletten.json").read_text(encoding="utf-8"))
    if not args.check:
        if args.source is None:
            parser.error("--source is required when exporting")
        export(args.source, palettes)
    verify(palettes)
