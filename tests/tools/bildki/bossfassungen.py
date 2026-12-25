"""Other versions of the bosses the user has already chosen (25.12.2026: "Die Bosse sollen sich nicht aendern. Ich moechte
nur andere Versionen von den schon ausgewaehlten."). The first, friendly set was turned down the same day: everything shall look
more dangerous, darker, more epic and more evil. Version A is the picture chosen before, B to D are painted anew, two seeds each.

    python tests/tools/bildki/bossfassungen.py auftrag        writes C:/BildKI/bilder/bossfassungen/duester/auftrag.json for male.py
    python tests/tools/bildki/bossfassungen.py tafeln ORDNER  puts A to D of every boss on one board (PICK names the better seed)
"""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
import art_paths  # noqa: E402

OUT = Path("C:/BildKI/bilder/bossfassungen/duester")
STYLE = art_paths.FIGURE_CHOICES.parents[1] / "figuren_standard_2026-12" / "diener.png"
LOOK = ("The reference image shows a figure of a game. Take from it ONLY the technique: dark outlines around the figure and between all "
        "parts, hand painted shading, the same level of detail. Do not copy its body, clothes or weapons. The mood is completely "
        "different: grim dark fantasy, terrifying, epic, evil. Very deep black shadows cover half of the figure, hard cold rim light on "
        "the edges, dark desaturated colours with one single burning accent colour. Nothing about it is cute, friendly, round or clean: "
        "no smile, no big round eyes, no toy look. Paint a nightmare end boss that towers over the viewer: ")
PLAIN = (" One single complete figure, seen from the front and slightly from above, filling the picture, plain flat grey green "
         "background, no ground, no cast shadow, no text.")
SEA = (" It is a sea animal with a whale body, side fins and a tail fin, without arms, without hands, without legs.")
SEEDS = (11, 47)
PICK = {"glutwalD": 21, "sphinxB": 47, "sphinxC": 21, "sphinxD": 21, "falkenkoenigB": 58, "falkenkoenigC": 58, "falkenkoenigD": 21,
        "schmiedD": 21, "schakalfuerstB": 47, "schakalfuerstD": 47, "tuer1B": 47, "tuer2B": 47, "tuer3B": 47, "tuer1D": 47, "tuer2D": 47, "tuer3D": 47}

# name: (title, chosen picture, [(line under the picture, text)])
BOSSES = {
    "glutwal": ("Der Glutwal", "glas_glutwal.png", [
        ("gejagt: Speere, Ketten, Lava im Maul", None),
        ("Tiefseejäger: Rachen voller Glasnadeln",
         "a colossal deep sea predator whale that shoots steeply up toward the viewer, an animal: the gigantic jaw is torn wide open and "
         "fills half of the picture, several rows of long crooked needle teeth of black glass, a white hot furnace glow deep in the "
         "throat, a hard bony brow with many small burning orange eyes in two rows, a scarred black body with sharp edges, long ragged "
         "fins like scythes." + SEA),
        ("Leviathan mit Hörnern und Klingenkamm",
         "a colossal horned leviathan, a long whale like a sea dragon with a snake like curved body: a narrow armoured head with a long "
         "jaw full of fangs, two huge crooked black horns that sweep back, a high crest of broken black glass blades with burning edges "
         "along the whole back, black cracked rock skin with rivers of lava between the plates, wide torn fins like dragon wings." + SEA)]),
    "sphinx": ("Die Sphinx", "stadt_sphinx.png", [
        ("Totenmaske, unter der etwas lauert",
         "a colossal evil sphinx, a four legged beast: a gaunt huge lion body of black cracked stone prowls low with long claws, a broken "
         "golden pharaoh death mask covers its head and has split open, under the mask gapes a black mouth full of fangs, cold turquoise "
         "fire burns in the eye holes, huge ragged black wings, not upright, no human body, no human arms."),
        ("verwest: Löwengerippe mit Mumienbinden",
         "a colossal undead sphinx, a four legged beast: a rotten lion body with bare ribs and torn old bandages, a snarling lion skull "
         "under a tall broken striped headdress of stone, turquoise fire burns inside the ribcage and in the eye sockets, skeleton wings "
         "with a few torn feathers, giant claws, crouched to jump, not upright, no human body, no human arms."),
        ("schwarze Löwin, Schwingen aus Klingen",
         "a colossal black demon lioness sphinx, a four legged beast: a powerful muscular black body with scars, a snarling mouth with "
         "long fangs, a tall spiked dark golden crown and heavy dark golden armour on neck and shoulders, enormous raised wings made of "
         "sword blades, narrow burning turquoise eyes, about to pounce, not upright, no human body, no human arms.")]),
    "falkenkoenig": ("Der Falkenkönig", "stadt_falkenkoenig.png", [
        ("schwarze Sonne, gezackte Sichelschwerter",
         "a gigantic evil warrior king with four arms and the head of a black falcon with a sharp hooked beak and narrow burning eyes, a "
         "black eclipsed sun with a burning golden rim hangs behind his head, heavy jagged black and dark golden armour with spikes, a "
         "torn black cloak, all four arms are clearly visible and each hand holds a long jagged sickle sword, a threatening pose."),
        ("untoter König: Vogelschädel im Goldhelm",
         "a gigantic undead king with four arms, his head is a bare huge bird of prey skull with a hooked beak under a tall broken "
         "golden crown, golden fire burns in the eye sockets, his body is wrapped in old dark bandages under heavy broken dark bronze "
         "armour, torn feathers on the shoulders, the four thin strong arms hold a long spear, a cracked round shield and two sickles."),
        ("geflügelter Henker: Flügel statt zwei Armen",
         "a gigantic demon falcon warrior with four muscular arms and two enormous spread black wings with ragged feathers, a cruel "
         "falcon head with a blood red glow in the eyes, dark bronze plate armour with sharp edges, chains with skulls on the belt, giant "
         "talons as feet, the upper arms lift one enormous curved executioner blade, the lower arms spread their long claws.")]),
    "schakalfuerst": ("Der Schakalfürst", "stadt_schakalfuerst.png", [
        ("Henker der Toten mit Riesenaxt",
         "a gigantic evil jackal warlord, a tall lean muscular man with the head of a snarling black jackal with very tall ragged ears, "
         "bared fangs and burning golden eyes, jagged black armour with dark golden edges and spikes, chains with skulls on the belt, a "
         "torn black cape, he drags an enormous notched crescent axe, black smoke rises from the shoulders."),
        ("Mumie, die Binden reißen auf",
         "a gigantic undead jackal lord: a gaunt body wrapped in rotten dark bandages that tear open, cold blue fire burns under them, "
         "the head is half a black jackal and half a bare jackal skull with long fangs, a broken heavy golden collar, black armour "
         "plates on the shoulders and legs, two giant hooked sickles on chains in his clawed hands, a crouched lurking pose."),
        ("Bestie: halb Mann, halb Schakal, auf dem Sprung",
         "a gigantic werewolf like jackal beast in broken black and dark golden armour, hunched forward on strong bent animal legs, very "
         "long arms with giant claws, a long snout with bared teeth, very tall torn ears, narrow burning golden eyes, black mane, a "
         "broken chain on the neck, golden light glows out of scars in the hide.")]),
    "schmied": ("Der Scherenschmied", "schmied_C.png", [
        ("Schlächter: Arme aus Scherenblättern",
         "a gigantic evil blacksmith executioner of black iron, hunched and broad, an old iron mask without a mouth and with burning "
         "orange slits, a torn scorched leather apron with dark stains, his arms end in enormous notched rusty scissor blades that are "
         "longer than his legs, hooks and chains on the back, embers glow in the joints."),
        ("Scherenspinne auf Klingenbeinen",
         "a gigantic nightmare machine like a spider: a gaunt iron torso of a man with a screaming iron mask hangs between six long bent "
         "legs, every leg is a sharp rusty scissor blade, two thin arms with giant open shears, orange fire glows behind the ribs of "
         "iron, broken scissor handles stand up like a crown."),
        ("dürrer Eisenmann, der ganze Leib eine Schere",
         "a gigantic very tall gaunt iron man who is one giant pair of open shears: his two long legs are huge sharp notched blades, a "
         "big rusty screw is his hip, two iron rings rise like horns behind the narrow skull like iron mask with burning orange eyes, "
         "long thin arms with knife fingers, dark rust, a threatening lurking pose.")]),
    "glocke": ("Der Glockenträger", "glocke_C.png", [
        ("Glocke mit aufgerissenem Maul",
         "a gigantic grim giant without a normal head: on his shoulders sits an enormous black cracked church bell, the crack is torn open "
         "into a jagged mouth with bronze teeth and burns with orange light inside, a massive grey scarred body in torn black sackcloth, "
         "heavy chains around the arms, he swings the huge iron bell clapper on a chain like a flail."),
        ("ausgezehrter Riese, unter der Glocke ein Schädel",
         "a gigantic gaunt undead giant, bent under an enormous cracked black bronze bell that is chained over his head like a helmet, "
         "from the dark under the rim stares half of a skull with one burning pale green eye, ribs show under grey skin, torn grey rags "
         "around the body, very long thin arms, one hand drags a huge iron bell clapper as a club."),
        ("Totenglocke, aus der Arme brechen",
         "a gigantic cursed bell monster: an enormous black iron bell with carved screaming faces is its body, out of the dark under the "
         "rim crawl four huge grey clawed arms on which it walks, a wide vertical crack in the bell glows pale green like an eye, broken "
         "chains and torn ropes hang down.")]),
}
FRAME = {"tuer1": ("mossy broken stone", "rotten black oak wood with rusty iron bands", "teal", "dead roots grow through it"),
         "tuer2": ("dark blue grey stone", "blackened iron with rivets and carved runes", "violet", "heavy broken chains hang from it"),
         "tuer3": ("burnt black stone", "charred black wood", "orange", "long blood red thorns are wrapped around it")}
DOORS = [("Tor als Maul voller Zähne",
          "a gigantic living evil gate monster: a heavy arched double door of {1} in a frame of {0}, the door is torn open like a giant "
          "mouth with long splintered teeth, {2} fire burns deep in the dark throat, two narrow {2} eyes in the arch above, massive clawed "
          "stone arms that touch the ground, short strong legs, {3}."),
         ("Türspalt: etwas greift heraus",
          "a gigantic living evil door monster: a tall heavy door of {1} in a frame of {0} on strong stone legs, the door stands a little "
          "open, out of the black gap reach several long thin black arms with claws and grip the frame, one single huge {2} eye stares out "
          "of the dark, massive stone fists at the sides, {3}."),
         ("Kerkermeister: Ritter mit Tür als Brust",
          "a gigantic evil dungeon knight, broad and hunched, his chest is a small heavy arched door of {1} with a {2} burning keyhole, "
          "jagged armour of {0}, a horned helmet with a narrow {2} glowing slit, he carries an enormous jagged iron key like an axe, {3}.")]
for _name, _words in FRAME.items():
    BOSSES[_name] = (f"Die drei Türen: Tür {_name[-1]}", f"{_name}_B.png", [(line, text.format(*_words)) for line, text in DOORS])


# Looks that lost the boss when painted from the text alone (two arms, upright, no scissors): painted over the chosen picture.
AGAIN = ("Repaint the boss monster of the reference image as a much darker, more dangerous, more epic and more evil version of the same "
         "character. Keep its kind, its body plan and the number of its limbs. Grim dark fantasy, deep black shadows, hard cold rim "
         "light, scars, jagged shapes, narrow burning eyes, nothing cute or friendly, dark outlines, hand painted shading, a new "
         "threatening pose. ")
OVER = {
    "sphinx_C": "Now it is undead: a rotten four legged stone lion on all four paws with bare black ribs, turquoise fire burns inside the "
                "ribcage and in the eye sockets, the stone face is broken and shows a lion skull with fangs, torn bandages, ragged wings.",
    "sphinx_D": "Now it is a black demon lioness on all four paws, crouched to pounce, snarling with long fangs, a spiked dark golden "
                "crown, dark golden armour on neck and shoulders, the raised wings are made of long sword blades.",
    "falkenkoenig_B": "All four arms stay clearly visible, two raised and two lowered, each hand holds a long jagged sickle sword. A black "
                      "eclipsed sun with a burning rim hangs behind the black falcon head, jagged black and dark golden armour with spikes.",
    "falkenkoenig_C": "All four arms stay clearly visible. He is undead: the head is a bare bird of prey skull with a hooked beak and "
                      "golden fire in the eye sockets under a broken golden crown, dark bandages under broken bronze armour, the four "
                      "hands hold a spear, a cracked round shield and two sickles.",
    "falkenkoenig_D": "All four arms stay clearly visible, two raised and two lowered with long claws. Two enormous spread black ragged "
                      "wings grow from his back, a cruel falcon head with blood red eyes, dark bronze armour, chains with skulls, giant talons.",
    "schmied_D": "He stays one giant pair of open scissors: the two long legs are huge sharp notched rusty blades that end in points, a big "
                 "screw is his hip, the iron rings rise like horns behind a skull like iron mask, long thin arms with knife fingers.",
}


def order():
    OUT.mkdir(parents=True, exist_ok=True)
    # seed by seed, so that every boss has a full board early; a look without a text is already painted
    jobs = [{"name": f"{name}_{letter}_{seed}", "seed": seed, "refs": [str(STYLE)], "prompt": LOOK + text + PLAIN}
            for seed in SEEDS for name, (_, _, looks) in BOSSES.items() for letter, (_, text) in zip("BCD", looks) if text]
    over = [{"name": f"{name}_{seed}", "seed": seed, "refs": [str(art_paths.FIGURE_CHOICES / BOSSES[name[:-2]][1])], "prompt": AGAIN + text + PLAIN}
            for seed in (21, 58) for name, text in OVER.items()]
    (OUT / "auftrag_wahl.json").write_text(json.dumps({"size": 1024, "jobs": over}, indent=1), encoding="utf-8")
    (OUT / "auftrag.json").write_text(json.dumps({"size": 1024, "jobs": jobs}, indent=1), encoding="utf-8")
    print(OUT / "auftrag.json", len(jobs))


def boards(target):
    def font(n, bold=True):
        return ImageFont.truetype(f"C:/Windows/Fonts/{'segoeuib' if bold else 'segoeui'}.ttf", n)
    target.mkdir(parents=True, exist_ok=True)
    for name, (title, chosen, looks) in BOSSES.items():
        im = Image.new("RGB", (1500, 1790), (30, 34, 40))
        d = ImageDraw.Draw(im)
        d.text((24, 18), title, font=font(48), fill="white")
        cells = [("A", "bisher gewählt", art_paths.FIGURE_CHOICES / chosen)] + [(c, line, OUT / f"{name}_{c}_{PICK.get(name + c, SEEDS[0])}.png") for c, (line, _) in zip("BCD", looks)]
        for i, (letter, line, path) in enumerate(cells):
            x, y = 20 + i % 2 * 740, 100 + i // 2 * 840
            if path.exists():
                im.paste(Image.open(path).convert("RGB").resize((720, 720), Image.LANCZOS), (x, y))
            d.text((x + 6, y + 726), letter, font=font(44), fill=(255, 214, 120))
            d.text((x + 56, y + 736), line, font=font(31, False), fill="white")
        im.save(target / f"fassungen_{name}.jpg", quality=90)
    # the three doors belong together: one board, a row for each door
    im = Image.new("RGB", (1960, 1640), (30, 34, 40))
    d = ImageDraw.Draw(im)
    d.text((24, 14), "Die drei Türen", font=font(48), fill="white")
    for col, (letter, line) in enumerate(zip("ABCD", ["bisher gewählt"] + [look[0] for look in DOORS])):
        d.text((24 + col * 484, 88), letter, font=font(40), fill=(255, 214, 120))
        d.text((62 + col * 484, 98), line, font=font(23, False), fill="white")
        for row, name in enumerate(FRAME):
            path = art_paths.FIGURE_CHOICES / f"{name}_B.png" if letter == "A" else OUT / f"{name}_{letter}_{PICK.get(name + letter, SEEDS[0])}.png"
            im.paste(Image.open(path).convert("RGB").resize((474, 474), Image.LANCZOS), (20 + col * 484, 146 + row * 490))
    im.save(target / "fassungen_tueren.jpg", quality=90)


if __name__ == "__main__":
    order() if sys.argv[1] == "auftrag" else boards(Path(sys.argv[2]))
