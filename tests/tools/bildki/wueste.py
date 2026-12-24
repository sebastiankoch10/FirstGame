"""Proposals for the two desert levels (user 24.12.2026): "stadt" = the upside down pyramid over the golden city in the
abyss (places C and F in one), "glas" = the desert of glass (place D). Enemies, end bosses, the way through the level.

    python wueste.py auftrag ORDNER [stadt|glas]     writes ORDNER/auftrag.json for male.py, two pictures per idea
    python wueste.py tafeln ORDNER ZIEL              boards; ORDNER/wahl.json names the better seed of a picture
"""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

import vorschlaege as v

SEEDS = (202, 11)
# Beasts and things take the hooded servant as style picture, people the tree stump: the model copies its body.
BEAST, MAN = "diener", "stumpf"
LEGS = "an animal on its natural legs, not upright like a person, turned towards the lower left"
FLY = "flying with spread wings, turned towards the lower left, claws forward"
HOVER = "hovering slightly above the ground, turned towards the lower left"

STADT = dict(
    title="Die Pyramide über der goldenen Stadt",
    wide=("So wirkt der Ort", "a gigantic crack is torn open in the desert, inside it hangs an ancient golden city built into the cliffs on many levels with warm lit windows, stone bridges and broken colossal golden statues, "
          "from the edges of the desert fall wide veils of dry golden sand, it is sand and not water, no splashes, no foam, clouds of golden dust where it lands. Above the city, in the middle of the crack, floats a colossal golden pyramid upside down like a spinning top: its wide flat square base is at the top, "
          "its sides get narrower and narrower downwards, its single sharp glowing turquoise tip points down at the city. Big floating stone blocks with glowing turquoise signs lead like stairs from the roofs of the city up to the pyramid, "
          "streams of golden sand flow upwards into it, evening light, violet and golden sky."),
    way={
        "rand": ("1  Der aufgerissene Rand", "Dünen, umgestürzte Säulen. Der Sand stürzt neben dir in den Abgrund, unten glänzen Dächer.",
                 "ochre sand dunes with fine wind ripples in warm evening light, huge fallen golden sandstone columns half buried at the sides, at the upper edge the ground breaks off into a gigantic crack, over the edge fall thin veils of dry golden sand, it is sand and not water, no splashes, no foam, clouds of golden dust where it lands, "
                 "deep below in the haze the flat golden roofs and domes of an ancient desert city with warm windows, no pointed roofs"),
        "stadt": ("2  Die goldene Stadt", "Plätze und Brücken über der Tiefe, Häuser mit warmem Licht, Sandfälle, hinter denen Räume liegen.",
                  "a wide golden stone square with old round patterns and a wide golden bridge, hanging over a deep dark abyss, at the sides low golden sandstone houses with warm lit windows and flat roofs, from the roofs fall thin veils of dry golden sand, it is sand and not water, no splashes, no foam, clouds of golden dust where it lands, small heaps of sand on the ground, "
                  "the broken golden head of a colossal statue lies at the edge"),
        "bloecke": ("3  Der Aufstieg über schwebende Blöcke", "Sandströme tragen dich von Block zu Block nach oben, die Stadt wird unter dir klein.",
                    "a group of large flat floating golden sandstone platforms with glowing turquoise signs carved into the ground, connected by small floating stones as steps, between them one looks far down on the tiny flat golden roofs and domes of an ancient desert city with warm windows, no pointed roofs, no timber houses, "
                    "streams of golden sand flow upwards between the platforms"),
        "innen": ("4  In der Pyramide steht alles kopf", "Die Welt dreht sich einmal um: Du kämpfst auf der Decke, Leuchter stehen nach oben. Hier wartet der Boss.",
                  "the inside of a golden pyramid turned upside down, a huge round arena, its floor is a painted temple ceiling of dark blue stone with golden stars and a big golden sun in the middle, at the sides chandeliers stand upright on stiff chains, "
                  "upside down broken statues of animal gods, columns of golden sand flow upwards around the arena, turquoise glowing signs"),
    },
    enemies={
        "schakal": ("Schakalwache", "hält den Schild, schlägt mit dem Sichelschwert", MAN, v.ENEMY,
                    "a strong warrior with the head of a black jackal with tall pointed ears, scratched bronze scale armour, a heavy bronze sickle sword in one hand, a tall battered bronze shield with a glowing turquoise sign in the other"),
        "krokodil": ("Krokodilbrecher", "langsam und schwer, sein Schlag wirft um", MAN, v.ENEMY,
                     "a huge heavy warrior with the head of a crocodile and a thick scaly tail, broad shoulders with sandstone plates as armour, he holds a gigantic stone hammer with glowing turquoise signs in both hands"),
        "falke": ("Bronzefalke", "stürzt von oben herab", BEAST, FLY,
                  "a big wild falcon with brown and ochre feathers, bronze armour plates on the head, the breast and the wings, big sharp claws, glowing turquoise eyes"),
        "skorpion": ("Tempelskorpion", "trägt ein Stück Mauer, sticht über den Schild", BEAST, LEGS,
                     "a giant dark brown scorpion with two big pincers and eight legs, carved sandstone blocks of a temple wall grown on its back like armour, the raised tail ends in a glowing turquoise sting"),
        "kaefer": ("Rollkäfer", "rollt eine Steinkugel über die Brücken", BEAST, LEGS,
                   "a giant black and golden scarab beetle that pushes a big round ball of sandstone with glowing turquoise cracks in front of it"),
        "block": ("Blockgolem", "zerfällt und setzt sich neu zusammen", BEAST, HOVER,
                  "a golem made of separate floating blocks of weathered sandstone, wide gaps between the blocks, bright turquoise light in the gaps holds the blocks together, a small block with two glowing eyes as head, two enormous stone fists"),
        "goldmann": ("Goldener Stadtwächter", "die Statuen der Stadt, eine nach der anderen erwacht", MAN, v.ENEMY,
                     "a heavy armoured city guard completely made of cracked dull gold like a living statue, a closed golden helmet with a crest, a broken off left arm, dark cracks all over, a long golden halberd in the right hand"),
        "skarabritter": ("Käferritter", "schnell, mit zwei Klingen", MAN, v.ENEMY,
                         "a slim agile fighter in a shiny dark green armour of beetle shells, a helmet with two long curved horns and glowing turquoise eye slits, half open beetle wings on the back, a short curved blade in each hand"),
        "loewe": ("Steinlöwe", "schläft als Statue, bis du nahe bist", BEAST, LEGS,
                  "a crouching lion of weathered golden sandstone, cracks with turquoise light run through the body, a broad bronze collar, the stone mane is partly broken, bared teeth"),
    },
    bosses={
        "koloss": ("A  Der Lotkoloss", "selbst eine umgedrehte Pyramide, schwebt auf der Spitze, die Fäuste fliegen frei", BEAST,
                   "a gigantic stone colossus whose body is an upside down pyramid of golden sandstone blocks, very broad flat shoulders on top, the body gets narrower down to one sharp glowing tip that floats above the ground, no legs, "
                   "a stern stone face with glowing turquoise eyes in the middle of the body, two enormous separate stone hands float at its sides, turquoise signs glow between the blocks"),
        "sphinx": ("B  Die Sphinx", "springt durch die Arena, die Flügel wirbeln Sand auf", BEAST,
                   "a gigantic living sphinx, a four legged beast: the heavy body of a lion of cracked golden sandstone crouches low on four big paws like a real lion, a long tail, wide wings with bronze feathers on the back, a stern stone face with a striped stone headdress "
                   "and a broken bronze crown, turquoise light glows in the cracks and in the eyes, an animal, not upright, no human body, no human arms"),
        "falkenkoenig": ("C  Der Falkenkönig", "vier Arme, vier Waffen, trägt die Sonne auf dem Rücken", MAN,
                         "a gigantic warrior king with four arms and the big head of a brown falcon with a hooked beak and a golden and blue striped crown hood, the two upper arms are raised and hold two bronze sickle swords, the two lower arms hold a long spear and a round shield, "
                         "four arms are clearly visible, heavy dark bronze and golden scale armour, a big glowing golden sun disc floats behind the head, a fighting pose with bent knees"),
        "sonnenfresser": ("D  Der Sonnenfresser", "ein Riesenkäfer, der die Sonne gestohlen hat und sie nach dir rollt", BEAST,
                          "a gigantic scarab beetle, an insect: a round heavy beetle body with a hard shiny black and dark golden shell, the two hard wing cases are opened to the sides and thin transparent orange insect wings spread under them, six thin jointed insect legs, "
                          "one big forked horn on the head, it holds a blazing small sun as a ball between its two front legs, bright orange light shines on its shell, no bat wings, no human arms, no human legs"),
    })

GLAS = dict(
    title="Die Wüste aus Glas",
    wide=None,
    way={
        "rand": ("1  Wo der Sand zu Glas wird", "Dünen, die in glatten schwarzen Glasboden übergehen. Die ersten Blitze schlagen in der Ferne ein.",
                 "dark ochre sand dunes in stormy violet light that change into a smooth floor of black and turquoise glass, sand drifts over the glass, single sharp glass spikes grow out of the sand at the sides, thin glowing orange cracks deep under the glass"),
        "wellen": ("2  Das erstarrte Meer", "Glaswellen, höher als Häuser. Unter dem Boden schwimmt etwas Leuchtendes mit.",
                   "a floor of smooth transparent black and turquoise glass, at the sides gigantic frozen waves of dark glass with curled sharp crests, glowing orange cracks deep under the ground, the big dark shadow of a creature is visible under the transparent floor, violet storm light"),
        "wald": ("3  Der Blitzwald", "Verästelte Glasbäume, von Blitzen gemacht. Sie leuchten auf, bevor es einschlägt.",
                 "a clearing between big branched trees of glass that were formed by lightning, transparent violet and turquoise glass trunks with glowing white light inside, sharp glass shards on a black glass floor, a bright lightning bolt strikes into one tree, violet light"),
        "krater": ("4  Der Glutkrater", "Ein runder Krater, der Boden dünn und glühend. Hier wartet der Boss.",
                   "a huge round crater arena with a floor of thin dark transparent glass, under it bright orange molten glass glows in rings, the rim of the crater is a crown of long sharp black glass spikes that point outwards, violet lightning at the edge"),
    },
    enemies={
        "ritter": ("Glasritter", "seine Rüstung splittert, die Splitter fliegen", MAN, v.ENEMY,
                   "a heavy knight in armour of thick black glass with sharp edges and turquoise reflections, orange glow shines through the cracks of the armour, a big jagged two handed sword of black glass"),
        "skorpion": ("Glasskorpion", "fast durchsichtig, nur der Stachel leuchtet", BEAST, LEGS,
                     "a giant scorpion of transparent dark turquoise glass with sharp edges, big pincers, eight legs, molten orange glass glows inside the body and in the sting of the raised tail"),
        "wolf": ("Splitterwolf", "jagt im Rudel, springt weit", BEAST, LEGS,
                 "a lean wild wolf with black fur, long sharp turquoise glass shards grow out of its back and neck like a mane, glowing violet eyes, bared teeth"),
        "echse": ("Blitzechse", "lädt sich auf, dann schlägt es rundherum ein", BEAST, LEGS,
                  "a strong low desert lizard with dark violet scales, a row of branched glass spikes on the back in which small bright lightning flashes, open mouth with teeth, thick tail"),
        "spiegel": ("Spiegelträger", "sein Schild wirft Geschosse zurück", MAN, v.ENEMY,
                    "a broad warrior in dark iron armour with a spiked helmet, he holds a gigantic polished round mirror shield of silver glass in front of him and a short iron mace, turquoise light is reflected in the mirror"),
        "geier": ("Gewittergeier", "kreist oben, wirft Blitze", BEAST, FLY,
                  "a big ragged black vulture with a bare violet neck, metal feathers with sharp edges, small bright lightning flashes between the wings, glowing white eyes"),
        "schuerer": ("Glutschürer", "schleudert flüssiges Glas", MAN, v.ENEMY,
                     "a stocky muscular furnace worker monster with a round iron diving helmet mask with a glowing orange window, thick leather apron and gloves, an iron furnace on the back with glowing openings, he holds a long iron pipe with a glowing blob of molten glass at its end"),
        "koloss": ("Glutgolem", "außen kaltes Glas, innen flüssig", BEAST, v.ENEMY,
                   "a massive golem of rough black glass rocks, bright orange molten glass flows in the gaps and drips from the huge fists, small glowing eyes, very broad shoulders"),
        "krabbe": ("Prismenkrebs", "sein Panzer bricht das Licht in Strahlen", BEAST, LEGS,
                   "a big crab with one enormous claw, on its back grows a cluster of tall clear crystals that shine in violet, turquoise and white, dark blue shell"),
    },
    bosses={
        "gewitterroch": ("A  Der Glutwal", "schwimmt unter dem Glas, man sieht ihn kommen, dann bricht er durch", BEAST,
                         "a gigantic whale like monster that breaks up through a floor of black glass, dark skin covered with plates of black glass, glowing orange cracks along the whole body, a huge open mouth with sharp glass teeth, glass shards fly around"),
        "donnervogel": ("B  Der Donnervogel", "jeder Flügelschlag ein Blitz", BEAST,
                        "a gigantic thunderbird, a bird of prey, an animal: the body of a huge eagle covered with black glass feathers with sharp edges, it flies with wide spread wings and dives towards the viewer, "
                        "bright violet lightning runs along the wings, a crown of branched glass spikes on the head, a mighty hooked beak, two bird legs with huge iron claws stretched forward, a fan of long tail feathers, glowing white eyes, "
                        "not upright, no human body, no arms, no hands, no chest muscles"),
        "blitzritter": ("C  Der Blitzfänger", "fängt jeden Blitz mit seinen Lanzen und gibt ihn zurück", MAN,
                        "a gigantic knight in heavy armour of black glass and dark iron, a bundle of tall iron lances stands on his back like lightning rods, bright violet lightning strikes into them, he swings a huge lance of glowing white light, a horned helmet with a violet glow"),
        "glasblaeser": ("D  Der Glasbläser", "bläst sich seine Gegner selbst, der Bauch ist ein Ofen", MAN,
                        "a gigantic fat blacksmith giant with ash grey skin, his belly is an open iron furnace with bright orange fire, an iron mask, thick arms with glowing burn marks, he holds an enormous iron pipe like a club with a big glowing ball of molten glass at its end"),
    })
STADT.update(
    kit="a floating golden sandstone block with glowing turquoise signs, a piece of a golden stone bridge with a low wall, a broken golden column, the broken head of a colossal golden statue, a low golden house with a flat roof and a warm lit window, "
        "a tall bronze fire bowl, a golden obelisk with turquoise signs, a stone gate with a sun disc, a pile of sand with half buried golden jars",
    light="Tiefe Abendsonne von links, die Stadt leuchtet warm aus ihren Fenstern, alles Magische türkis, der Abgrund kühl und dunkelblau",
    colours=[("Abgrund", "#1b2238"), ("Sand", "#c9a05a"), ("Gold", "#d9b04a"), ("Schatten", "#5a4636"), ("Zeichen", "#3fd6c4")],
    special=["Alles hängt über der Tiefe. Unter Brücken und zwischen den Blöcken sieht man die Stadt weiter unten liegen.",
             "Über den Rand fällt man nicht: Kanten sind Wände. Sandströme sind die Abkürzung von Block zu Block.",
             "Zum Bosskampf zieht dich die Pyramide hinein und die Welt dreht sich um: Du kämpfst auf der Decke."],
    plan="Rundherum der Wüstenrand, in der Mitte der Riss mit der Stadt auf Inseln. Dunkelblau ist Abgrund: Dort sieht man hinunter auf die Stadt in der Tiefe.",
    base=(27, 34, 56), ground=(201, 160, 90),
    # the floor as a raster of 26 x 26 cells of 3 m, north on top: s sand of the rim, p paving of the city, w bridge,
    # b floating block, q the base round the pyramid, d the floor inside the pyramid (boss place), # abyss.
    # The same raster is the floor plan of the game (tests/tools/world3d/build_grundriss.py, GOLD_RASTER).
    raster=["ssssssssssssssssssssssssss"] * 2 + ["ss####qqddddddddddqq####ss"] * 3 + ["sswwwwqqddddddddddqqwwwwss"] * 2
           + ["ss####qqddddddddddqq####ss"] * 3 + ["ss##bbqqqqqqqqqqqqqqbb##ss"] * 2 + ["ss#bb#######ww#######bb#ss"] * 2
           + ["ss#ppp##pppppppppp##ppp#ss"] * 2 + ["sswpppwwppppppppppwwpppwss"] * 2 + ["ss#ppp##pppppppppp##ppp#ss"] * 2
           + ["ss##bb######ww######bb##ss"] * 2 + ["ssssssssssssssssssssssssss"] * 4,
    houses=[(-12, -6, 6, 6), (12, -6, 6, 6)],
    names=[("boss", "In der Pyramide", 0, 21), ("place", "Platz der Sonne", 0, -12), ("place", "Basar", -25.5, -12), ("place", "Statuenhof", 25.5, -12),
           ("place", "Wüstenrand", 0, -33), ("place", "Schwebende Blöcke", -25, 4.5), ("place", "Sockel", 0, 6), ("place", "Abgrund", 21, -24)],
    tip=(0, -12, 7))
GLAS.update(
    kit="a tall sharp spike of black glass, a frozen wave of dark turquoise glass with a curled crest, a branched tree of clear violet glass with light inside, a cluster of clear crystals, a broken plate of glass with a glowing orange crack, "
        "a sand dune that turns into glass, an old iron lightning rod with chains, the half molten ruin of a sandstone tower, a round pool of glowing orange molten glass",
    light="Gewitternacht, violettes Licht von oben, jeder Blitz macht kurz alles hell, unter dem Boden glüht es orange",
    colours=[("Glas", "#16232b"), ("Türkis", "#2f8f96"), ("Gewitter", "#6a4a9c"), ("Glut", "#f08a2c"), ("Blitz", "#f2ecff")],
    special=["Blitze schlagen sichtbar vorher in eine Glasspitze ein: Die Spitze leuchtet auf, dann trifft es alles in ihrer Nähe.",
             "Dünnes Glas bekommt unter vielen Schritten Risse, bricht ein und wächst wieder zu. Darunter glüht es.",
             "Unter dem Boden schwimmt der Schatten des Bosses mit, lange bevor er kommt."],
    plan="Unten läuft der Sand aus, alles andere ist Glas. Glaswellen und Spitzenreihen trennen die Gebiete, dunkle Kästen sind Ruinen.",
    base=(22, 35, 43), ground=(40, 74, 84),
    ways=[(7, [(0, -39), (0, 8)]), (4, [(-39, -6), (39, -6)]), (4, [(-27, -6), (-27, 22), (-14, 22)]), (4, [(27, -6), (27, 22), (14, 22)])],
    shapes=[("sand", "Wo der Sand zu Glas wird", 0, -34, 78, 10), ("place", "Spiegelsee", 0, -6, 10, 0), ("room", "Blitzwald", -27, -6, 18, 22),
            ("room", "Das erstarrte Meer", 27, -6, 18, 22), ("boss", "Glutkrater", 0, 23, 14, 0), ("wall", "Geschmolzener Turm", -29, 29, 13, 11),
            ("wall", "Alte Blitzfänger", 29, 29, 13, 11)])
STADT["more"] = {
    # the user kept B and C and asked for a third boss (24.12.2026): six more proposals
    "kobra": ("E  Die Königskobra", "richtet sich über dir auf, ihr Schild blendet, sie spuckt Sand", BEAST,
              "a gigantic king cobra, a snake: a long thick coiled snake body with dark bronze and golden scales, the front part of the body rises high, a huge spread hood with a glowing golden sun sign on it, "
              "a golden crown plate on the head, wide open mouth with two long fangs, glowing turquoise eyes, an animal, no arms, no legs"),
    "skorpionkoenig": ("F  Der Skorpionkönig", "halb Krieger, halb Skorpion: zwei Klingen vorn, der Stachel schlägt von oben", BEAST,
                       "a gigantic scorpion king: the lower body is a huge dark bronze scorpion with eight legs, two big pincers and a high raised tail with a glowing turquoise sting, out of its front rises the muscular upper body of an armoured warrior "
                       "with a closed golden helmet with a striped royal headcloth, golden shoulder plates, he holds a curved bronze sword in each hand"),
    "schakalfuerst": ("G  Der Schakalfürst", "wiegt dich auf seiner Waage, dann fällt die Sichelaxt", MAN,
                      "a gigantic lean strong warrior lord with the head of a black jackal with very tall pointed ears and glowing golden eyes, heavy black and golden plate armour with a broad golden collar, bare muscular arms with golden rings, no robe, no dress, "
                      "he swings an enormous two handed poleaxe with a golden crescent blade, a heavy golden scale hangs on chains from his belt, a fighting pose with bent knees"),
    "stier": ("H  Der Sonnenstier", "stürmt quer durch die Arena, zwischen den Hörnern brennt die Sonne", BEAST,
              "a gigantic bull, a four legged animal: a massive muscular black bull with heavy golden armour plates on the head, the neck and the shoulders, two huge curved golden horns, a blazing sun disc burns between the horns, "
              "glowing orange eyes, steam from the nostrils, the head is lowered to charge, thick legs with golden hooves, not upright, no human body"),
    "krokodil": ("I  Das Kriegskrokodil", "taucht im Sand unter und schnappt von unten zu", BEAST,
                 "a gigantic crocodile, a four legged animal that crawls low on the ground: an enormous long heavy body with thick dark green and sand coloured scales, a huge wide open jaw full of teeth, golden armour plates and heavy chains on the back, "
                 "broken spears stick in its back, a long heavy tail with spikes, glowing turquoise eyes, not upright, no human body"),
    "nilpferd": ("J  Der Flusskoloss", "ein gepanzertes Nilpferd mit einer Säule als Keule, der ganze Boden bebt", MAN,
                 "a gigantic enormously fat and strong warrior with the head of a hippopotamus with a huge open mouth and big tusks, thick grey skin, heavy bronze armour plates with golden rivets on the shoulders and the belly, a striped royal headcloth, "
                 "he swings a broken stone column as a club with both hands, a fighting pose with bent knees"),
}
LEVELS = {"stadt": STADT, "glas": GLAS}
FILL = {"boss": (128, 62, 52), "place": (190, 160, 96), "room": (150, 124, 78), "wall": (74, 70, 72), "sand": (201, 160, 90), "block": (176, 148, 92),
        "fall": (226, 196, 128)}


def jobs(only):
    out, world = [], str(v.ROOT / "godot/assets/ui/lv_nebelgrat.png")

    def add(name, prompt, refs):
        out.extend({"name": f"{name}_{seed}", "seed": seed, "refs": refs, "prompt": prompt} for seed in SEEDS)

    style = {k: [str(v.STANDARD / f"{k}.png")] for k in (BEAST, MAN)}
    for key in only:
        level = LEVELS[key]
        if level["wide"]:
            add(f"{key}_weit", v.WIDE.format(level["wide"][1]), [])
        for name, (_, _, text) in level["way"].items():
            add(f"{key}_weg_{name}", v.CAMERA.format(text + "."), [world])
        add(f"{key}_bausatz", v.KIT.format(level["kit"]), [world])
        for name, (_, _, ref, text) in list(level["bosses"].items()) + list(level.get("more", {}).items()):
            add(f"{key}_boss_{name}", v.NEW.format("a new end boss", text + ".", v.BOSS), style[ref])
        for name, (_, _, ref, stand, text) in level["enemies"].items():
            add(f"{key}_gegner_{name}", v.NEW.format("a new enemy", text + ".", stand), style[ref])
    return out


def auftrag(folder, only):
    """Only what is not painted yet: a picture that shall be painted again is moved away first."""
    out = [j for j in jobs(only) if not (folder / (j["name"] + ".png")).exists()]
    (folder / "auftrag.json").write_text(json.dumps({"refs": [], "jobs": out}, indent=1, ensure_ascii=False), encoding="utf-8")
    print(len(out), "Bilder")


CELL = {"s": (201, 160, 90), "p": (214, 184, 118), "w": (190, 160, 100), "b": (150, 190, 170), "q": (176, 150, 104), "d": (128, 62, 52)}


def grundriss(level, size):
    """The ground plan of a level as a picture; north is up, the base colour is what lies between the places."""
    k, im = size / 85.4, Image.new("RGB", (size, size), (34, 37, 34))
    draw = ImageDraw.Draw(im)
    at = lambda x, y: ((x + 42.7) * k, (42.7 - y) * k)
    draw.rectangle((*at(-39, 39), *at(39, -39)), fill=level["base"])
    names = []
    if "raster" in level:
        for r, row in enumerate(level["raster"]):
            for c, ch in enumerate(row):
                if ch != "#":
                    draw.rectangle((*at(-39 + 3 * c, 39 - 3 * r), *at(-36 + 3 * c, 36 - 3 * r)), fill=CELL[ch])
        for x, y, w, h in level["houses"]:
            draw.rectangle((*at(x - w / 2, y + h / 2), *at(x + w / 2, y - h / 2)), fill=(112, 84, 54), outline=(24, 22, 20), width=2)
        x, y, r = level["tip"]
        draw.polygon([at(x - r, y), at(x, y + r), at(x + r, y), at(x, y - r)], outline=(63, 214, 196), width=4)
        draw.text(at(x, y - r - 2.2), "darüber hängt die Spitze der Pyramide", font=v.font(17), fill=(63, 214, 196), anchor="mm", stroke_width=3, stroke_fill=(24, 22, 20))
        names = [(name, *at(x, y), 150, kind) for kind, name, x, y in level["names"]]
    else:
        for width, points in level["ways"]:
            draw.line([at(*q) for q in points], fill=(176, 148, 92), width=round(width * k), joint="curve")
        for kind, name, x, y, w, h in level["shapes"]:
            box = (*at(x - w, y + w), *at(x + w, y - w)) if not h else (*at(x - w / 2, y + h / 2), *at(x + w / 2, y - h / 2))
            (draw.rectangle if h else draw.ellipse)(box, fill=FILL[kind], outline=(24, 22, 20), width=3)
            names.append((name, *at(x, y), (w * (1 if h else 2)) * k, kind))
    for name, x, y, width, kind in names:
        face = v.font(23 if kind == "boss" else 18, kind == "boss")
        rows = v.lines(draw, name, face, max(width - 8, 90))
        for i, row in enumerate(rows):
            draw.text((x, y + (i - (len(rows) - 1) / 2) * 23), row, font=face, fill="white", anchor="mm", stroke_width=3, stroke_fill=(24, 22, 20))
    draw.text(at(0, -40.9), "Start", font=v.font(20, True), fill=(240, 226, 190), anchor="mm")
    return im


def ort(key, level, pic, target):
    """Two boards of the place: how it looks, its ground plan and the way through it; then building pieces, light,
    colours and what is special."""
    width, gap, gold, soft = 1560, 16, (240, 226, 190), (205, 208, 196)
    half = (width - 3 * gap) // 2

    def sheet(rows):
        im = Image.new("RGB", (width, 84 + rows * (half + 140)), (34, 37, 34))
        return im, ImageDraw.Draw(im)

    def picture(im, draw, path, x, y, size):
        if Path(path).exists():
            im.paste(Image.open(path).convert("RGB").resize((size, size), Image.LANCZOS), (x, y))
        else:
            draw.rectangle((x, y, x + size, y + size), outline=(90, 94, 88))

    def text(draw, x, y, words, size, colour, wide, bold=False):
        for row in v.lines(draw, words, v.font(size, bold), wide):
            draw.text((x, y), row, font=v.font(size, bold), fill=colour)
            y += round(size * 1.3)
        return y

    im, draw = sheet(3)
    draw.text((gap, 12), level["title"], font=v.font(46, True), fill=gold)
    cells = [("So wirkt der Ort", "Im Spiel schaut die Kamera steil von oben; die vier Bilder unten zeigen etwa das.", pic(f"{key}_weit")),
             ("Aufbau im Prinzip", level["plan"] + " Im Spiel wird die Karte je Lauf neu zusammengesetzt, nur der Platz des Bosses steht fest.", None)]
    cells += [(head, line, pic(f"{key}_weg_{name}")) for name, (head, line, _) in level["way"].items()]
    for i, (head, line, path) in enumerate(cells):
        x, top = gap + i % 2 * (half + gap), 84 + i // 2 * (half + 140)
        if path is None:
            im.paste(grundriss(level, half), (x, top))
        else:
            picture(im, draw, path, x, top, half)
        text(draw, x, text(draw, x, top + half + 6, head, 28, "white", half, True), line, 22, soft, half)
    im.save(target, quality=88)

    im, draw = sheet(1)
    draw.text((gap, 12), level["title"] + ": Bausteine, Licht, Farben", font=v.font(46, True), fill=gold)
    picture(im, draw, pic(f"{key}_bausatz"), gap, 84, half)
    x, y = 2 * gap + half, 84
    y = text(draw, x, y, "Licht", 28, gold, half, True)
    y = text(draw, x, y, level["light"], 24, "white", half) + 14
    for i, (name, colour) in enumerate(level["colours"]):
        cx = x + i * (half // 5)
        draw.rectangle((cx, y, cx + half // 5 - 8, y + 60), fill=colour)
        draw.text((cx, y + 64), name, font=v.font(20), fill=soft)
    y += 112
    y = text(draw, x, y, "Besonderes", 28, gold, half, True)
    for row in level["special"]:
        y = text(draw, x, y, "• " + row, 24, "white", half) + 6
    text(draw, gap, 84 + half + 8, "Bausteine als Stimmungsbild. Die echten Teile baue ich in 3D.", 22, soft, half)
    im.crop((0, 0, width, 84 + half + 44)).save(Path(str(target).replace("_ort.jpg", "_bausteine.jpg")), quality=88)


def tafeln(folder, target):
    best = json.loads((folder / "wahl.json").read_text()) if (folder / "wahl.json").exists() else {}

    def pic(name):
        return folder / f"{name}_{best.get(name, SEEDS[0])}.png"

    for key, level in LEVELS.items():
        v.board(level["title"] + ": Gegner", "Neun Vorschläge. Du wählst, welche bleiben (etwa sechs).",
                [(f"{i + 1}  {head}", line, pic(f"{key}_gegner_{n}")) for i, (n, (head, line, *_)) in enumerate(level["enemies"].items())],
                target / f"wueste_{key}_gegner.jpg", 3)
        v.board(level["title"] + ": Endboss", "Vier Vorschläge, du wählst einen.",
                [(head, line, pic(f"{key}_boss_{n}")) for n, (head, line, *_) in level["bosses"].items()], target / f"wueste_{key}_boss.jpg", 2, 720)
        if level.get("more") and all(pic(f"{key}_boss_{n}").exists() for n in level["more"]):
            v.board(level["title"] + ": dritter Boss", "Sphinx und Falkenkönig bleiben. Sechs Vorschläge für den dritten, du wählst einen.",
                    [(head, line, pic(f"{key}_boss_{n}")) for n, (head, line, *_) in level["more"].items()], target / f"wueste_{key}_boss_neu.jpg", 3)
        ort(key, level, pic, target / f"wueste_{key}_ort.jpg")


if __name__ == "__main__":
    if sys.argv[1] == "auftrag":
        auftrag(Path(sys.argv[2]), sys.argv[3:] or list(LEVELS))
    else:
        tafeln(Path(sys.argv[2]), Path(sys.argv[3]))
