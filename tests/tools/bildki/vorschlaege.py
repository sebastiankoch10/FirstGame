"""Proposals to choose from: three looks for every open figure, new enemies and level pictures for the places of the story.

    python vorschlaege.py auftrag ORDNER        # writes ORDNER/quelle/*.png, auftrag.json and probe.json (then male.py)
    python vorschlaege.py tafeln ORDNER ZIEL    # one board per figure and level as JPG, one template sheet per new level

A repaints today's figure in the standard, B and C are new designs in the same painting style. Every text follows
docs/Design/Geschichte & Welt.md. A picture that failed gets another start number in SEEDS and is painted again.
"""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
import art_paths

ROOT = Path(__file__).resolve().parents[3]
FIGURES = ROOT / "godot/assets/figures"
STANDARD = art_paths.FIGURE_STANDARD
GROUND = (112, 116, 98)
SEED, SEEDS = 202, {"chor_C": 303}

LOOK = ("Clean hand painted shading with strong contrast of light and dark, thin dark outlines around the figure and between "
        "all parts, muted colours, light from the upper left, no pixel grain. ")
PLAIN = "Plain flat grey green background, no ground, no cast shadow, no text."
AGAIN = ("Repaint this figure of a game as a high resolution illustration in a dark fantasy style. {} " + LOOK +
         "Keep the pose, the viewing direction, the size and the placement in the picture as they are. " + PLAIN)
NEW = ("The reference images show figures of a game. Take from them ONLY the painting style: thin dark brown outlines around the "
       "figure and between all parts, hand painted shading with strong contrast, muted earthy colours, light from the upper left, "
       "three quarter view from slightly above, the same level of detail. Do not copy their bodies, clothes or weapons. "
       "Paint {}: {} One single complete figure, {}, " + PLAIN[0].lower() + PLAIN[1:])
ENEMY, BOSS = "standing, turned towards the lower left", "seen from the front and slightly from above, filling the picture"
# The model copies the body of its style picture (doors on the roots of the tree stump): beasts and things get the hooded
# servant as style, people the tree stump.
THINGS = set("fee schlange irrlicht irrlicht_gross waechter_wald waechter_tempel tuer1 tuer2 tuer3 koenig krebs qualle hund rabe "
             "grabstein kaefer maulwurf mond stuhl leuchter loewe schlammnest egel reiher baer schaukelpferd kasten kloetze".split())
STANDS = {"schlange": "one long unbroken body from the tail to the head, two coils on the ground, out of them the thick neck rises in an S curve up to the head like a cobra, no legs, no feet, no arms",
          "egel": "one thick unbroken body, the rear lies on the ground and the front rises up, no legs, no feet, no arms",
          "irrlicht": "floating in the air, without arms and legs", "irrlicht_gross": "floating in the air, without arms and legs",
          "qualle": "floating in the air, without arms and legs", "mond": "floating in the air, without arms and legs",
          **{n: "an animal on its natural legs, not upright like a person, turned towards the lower left" for n in
             ("hund", "kaefer", "maulwurf", "loewe", "reiher", "schaukelpferd", "krebs", "rabe")},
          "fee": "hovering in the air, turned towards the lower left"}
PLACE = ("The reference image shows the camera and the look of a game world. Keep ONLY these: the high camera looking obliquely down "
         "on the ground, clear large stylised 3D shapes, few small details, soft shadows, warm lamps against cool shade. "
         "Do not copy its castle walls. Show a new place without any people or creatures: {} A wide open floor in the middle for "
         "fights, the objects stand at the sides. No text, no letters.")
KIT = ("The reference image shows the look of a game world: clear large stylised 3D shapes, few small details, soft light. "
       "Show a set of nine separate building pieces of one place in this look, in three rows of three with clear gaps, each seen "
       "obliquely from above: {}. Plain flat grey background, no people, no text, no letters.")

# name: (title, what the story says, picture of today (atlas, animation, frame) or None, kind, [(short German line, English text) ...])
F = {
    "pavian": ("Laubpavian", "Tempel. Die Affen haben die Priester überdauert und falten die Hände, wenn man hinsieht.", ("baboon", "idle_down_left", 0), ENEMY, [
        ("wie heute, neu gemalt", "A stocky baboon with a mane of rust red autumn leaves, grey brown fur, pale grim face, bronze bracelets."),
        ("trägt die Reste eines Priesters", "a wild hunched baboon leaning on long strong arms with the knuckles on the ground, grey brown fur, a mane of rust red leaves, only a torn dark teal priest stole with a faded gold hem hangs around the neck, a string of wooden prayer beads, no other clothes."),
        ("alt, mit Tempelmaske", "a wild hunched old silver grey baboon leaning on long strong arms with the knuckles on the ground, a cracked bronze temple mask covering the upper face, a mane of dry brown leaves, small clay tablets on a rope around the neck, no clothes.")]),
    "fee": ("Fee", "Wald. Sie flattert um Lichter, die niemand löscht.", ("forest_fairy", "idle_down_left", 0), ENEMY, [
        ("wie heute, neu gemalt", "A thin forest fairy made of twigs and bark with four moth wings, orange eye spots on the wings, small glowing amber eyes."),
        ("Motte mit Holzgesicht", "a hovering moth creature with four big dusty brown moth wings with dark eye spots, a furry collar, a smooth carved wooden mask as face, thin insect legs."),
        ("trockenes Blatt", "a small hovering leaf spirit, its body and four wings are curled dry autumn leaves in brown and dull orange, a face of bark with two small amber eyes, thin twig arms with claws.")]),
    "schlange": ("Schlange", "Wald. Das Unterholz ist wach geblieben.", ("forest_snake", "idle_down_left", 0), ENEMY, [
        ("wie heute, neu gemalt", "A forest snake made of roots and leaves with a wooden dragon like head, amber eyes and a red forked tongue."),
        ("Dornenranke", "a thick snake made of twisted thorny bramble vines, long dark red thorns along the back, a wedge shaped head of dark wood with amber eyes, ready to strike."),
        ("Rinde und Pilze", "a heavy snake with a body of cracked bark plates, moss between the plates, small pale mushrooms on the back, a broad flat head with yellow eyes, ready to strike.")]),
    "irrlicht": ("Irrlicht", "Wald. Lichter, die keiner ausbläst, weil keiner geht.", ("forest_wisp", "idle_down_left", 0), ENEMY, [
        ("wie heute, neu gemalt", "A floating will-o'-the-wisp, a teal flame inside a small cage of roots and leaves."),
        ("Laterne, die von allein schwebt", "an old rusty iron lantern floating in the air, a cold teal flame inside, a torn piece of dark cloth hanging from it like a ghostly tail, a broken chain."),
        ("Grablicht", "a floating thick melted red grave candle with a tall teal flame, wax drips like small arms, two dark hollow eyes in the wax.")]),
    "irrlicht_gross": ("Großes Irrlicht", "Die große Form, gehört zur Wahl beim Irrlicht.", ("forest_wisp_great", "idle_down_left", 0), ENEMY, [
        ("wie heute, neu gemalt", "A large floating will-o'-the-wisp, a bright teal flame inside a big cage of roots and leaves, a long spiral of teal smoke."),
        ("drei Laternen an einem Ast", "a crooked dead branch floating in the air with exactly three old rusty iron lanterns hanging from it in a row, left, middle and right, cold teal flames inside, torn dark cloth trailing below."),
        ("Leuchter aus Grablichtern", "a floating cluster of five thick melted red grave candles grown together, tall teal flames, wax drips like long arms, dark hollow eyes in the wax.")]),
    "waechter_wald": ("Elite-Wächter Wald", "Wald. Er steht, wo er zuletzt stand, und ist verwachsen.", ("guardian_wald", "walk_down_left", 0), ENEMY, [
        ("wie heute, neu gemalt", "A hulking monster of thick twisted roots around dark stones, one glowing amber eye, green leaves and orange blossoms on the back, big root claws."),
        ("Baum in alter Rüstung", "a huge walking tree warrior, a hollow trunk grown into the rusty breastplate and one shoulder plate of a giant soldier, thick root legs, one big wooden fist, amber light inside the hollow, moss."),
        ("Hirsch aus Holz und Stein", "a huge heavy stag beast on four thick legs of roots and stone, a wooden skull like face with amber eyes, wide broken branch antlers with a few orange leaves, moss on the back.")]),
    "waechter_tempel": ("Elite-Wächter Tempel", "Versunkener Tempel. Eine Steinfigur, die weiter Wache hält.", ("guardian_schrein", "walk_down_left", 0), ENEMY, [
        ("wie heute, neu gemalt", "A hulking temple golem of pale sandstone blocks with bronze edges, dark teal cloth, small coral branches on the shoulders, two small glowing eyes in a dark helmet."),
        ("steinerner Wächter mit Schild", "a huge walking temple statue of weathered pale stone, a calm carved face with one half broken away, cracks filled with dark green algae, a stone round shield, barnacles and coral on the shoulders."),
        ("ertrunkener Ritter", "a huge drowned temple knight in heavy green corroded bronze armour, water plants hanging from the closed helmet, a ship anchor on a chain as weapon.")]),
    "tuer1": ("Die erste Tür", "Drei Türen vor einer Kinderstube. Eine Tür, der man Arme gegeben hat.", ("sentinel", "pose", 0), BOSS, [
        ("wie heute, neu gemalt", "A massive forest guardian of mossy stone blocks and roots with small branches as horns, a glowing teal rune in the chest."),
        ("Tür als Körper", "a giant boss monster: the body is a tall heavy oak door with iron bands in a mossy stone frame, thick arms and short legs of stone blocks, green moss, a big keyhole in the middle of the door glowing teal, no head."),
        ("Kinderzimmertür", "a giant boss monster: the body is a tall painted wooden nursery door, faded green paint, a carved moon and stars on the door, a round brass door knob, long wooden arms and legs like a jointed doll, a teal glow from the gap under the door, no head.")]),
    "tuer2": ("Die zweite Tür", "Gehört zur Wahl bei der ersten Tür.", ("warden", "pose", 0), BOSS, [
        ("wie heute, neu gemalt", "A massive guardian of blue grey stone blocks and roots with small bare branches as horns, a glowing violet rune in the chest."),
        ("Tür als Körper", "a giant boss monster: the body is a tall heavy dark blue iron door with rivets in a carved grey stone frame with runes, thick arms and short legs of grey stone blocks, a big keyhole in the middle of the door glowing violet, no head."),
        ("Kinderzimmertür", "a giant boss monster: the body is a tall painted wooden nursery door, faded blue paint, a carved rocking horse on the door, a round brass door knob, long wooden arms and legs like a jointed doll, a violet glow from the gap under the door, no head.")]),
    "tuer3": ("Die dritte Tür", "Gehört zur Wahl bei der ersten Tür.", ("thornkeeper", "pose", 0), BOSS, [
        ("wie heute, neu gemalt", "A massive guardian of dark stone blocks and roots covered with long dark red thorns, a glowing orange rune in the chest."),
        ("Tür als Körper", "a giant boss monster: the body is a tall heavy black wooden door overgrown with thorny vines in a broken stone frame, thick arms and short legs of dark stone wrapped in long red thorns, a big keyhole in the middle of the door glowing orange, no head."),
        ("Kinderzimmertür", "a giant boss monster: the body is a tall painted wooden nursery door, faded red paint, a carved bird on the door, a round brass door knob, long wooden arms and legs like a jointed doll wrapped in thorny vines, an orange glow from the gap under the door, no head.")]),
    "amme": ("Die Amme", "Sie hat genäht und wickelt seither alles ein, damit nichts mehr friert. Sie trägt die Krone des Kindes.", ("silk", "pose", 0), BOSS, [
        ("wie heute, mit zu kleiner Krone", "A pale tall silk queen with a stern face, wrapped in layers of torn pale silk and webs. Replace the big spiked headdress by smooth long pale hair with one tiny plain golden crown that is much too small. Her dress is closed up to the chin, thick grey cloth covers chest and shoulders. Behind her a big round cocoon of cloth."),
        ("strenge Näherin mit vier Armen", "a tall gaunt old nurse with a stern tired face, a white cloth cap with a tiny golden crown on top, a high closed grey dress and a long stained apron, six long thin arms, three on the left side and three on the right side like a spider, the hands hold long needles with red thread and scissors, wrapped cloth bundles hang from her belt."),
        ("Spinne unter dem Rock", "a tall stern nurse with a white veil and a tiny golden crown, a high closed grey dress, the wide skirt of pale sewn blankets is lifted by eight long thin black spider legs, wrapped cloth bundles sewn to the skirt.")]),
    "chor": ("Der Chor", "Sieben Priester. Einer schloss ab, sechs sangen. Sie gingen ins Wasser und wuchsen zusammen.", ("hydra_head", "open", 0), BOSS, [
        ("sieben Hälse aus einem Gewand", "a giant boss monster: one wide heap of wet dark teal priest robes, out of it rise seven long pale necks like snakes, on every neck a bald drowned priest head with a wide open singing mouth and white eyes, gold collars, algae."),
        ("sieben verwachsene Priester", "a giant boss monster: seven drowned priests grown together at their robes into one wide body, exactly seven hooded heads, three in the front row and four behind them a little higher, all with wide open singing mouths, pale wet skin, dark teal robes with faded gold hems, algae and barnacles."),
        ("singende Steinmasken (im Spiel dann sieben)", "a giant boss monster: a low mound of wet dark stone, coral and robes, out of it rise exactly seven long necks of twisted rope and algae, three on the left, three on the right and one in the middle, on every neck a pale stone mask of a priest with a wide open singing mouth, dark inside, gold rims.")]),
    "glas": ("Die Glasheilige", "Sie sah zu und schwieg. Als sie reden wollte, setzte der Chor sie in ein Fenster.", ("glass", "pose", 0), BOSS, [
        ("wie heute, neu gemalt", "A floating saint of stained glass with pale long hair and a small golden crown, a high closed bodice and a long pointed dress of red, violet and white glass pieces with gold edges, open hands."),
        ("Mund mit Blei verschlossen", "A floating holy woman made completely of stained glass pieces held by thick dark lead lines, also her face, hair and hands are glass. A wide strip of dark lead covers her mouth. A round church window as halo behind her head, a high closed bodice, a long pointed dress of red, violet and pale blue glass, open hands."),
        ("zerbrochen, Licht im Innern", "A floating holy woman made of broken stained glass, big shards are missing from her long dress and from half of her face, warm golden light shines out of the hollow inside, dark lead lines, a high closed bodice, sharp glass splinters float around her.")]),
    "masken": ("Die Maskenprozession", "Drei Räte. Sie tragen einen leeren Mantel durch die Höfe und sagen, dem König gehe es gut.", ("masks", "pose", 0), BOSS, [
        ("wie heute, unten fehlt ein Streifen", "An empty floating dark red royal cloak with a golden collar and golden embroidery, nobody inside, torn hems, at the bottom hem one straight strip of cloth is cut out."),
        ("drei Räte tragen den Mantel", "a boss group: three small bent councillors in black robes with pale gold masks, one weeping, one stern, one wailing, together they hold up a huge empty dark red royal cloak with a golden collar on long poles, nobody inside the cloak, one straight strip is cut out of its hem."),
        ("der Mantel steht aufrecht, Masken darum", "a huge empty dark red royal cloak with golden embroidery that hangs upright in the air as if an invisible king wore it, a high golden collar with only black emptiness inside, the wide sleeves hang down empty, under the torn hem there is nothing, no body, no legs, no head; exactly three pale gold masks float around the collar: a weeping mask on the left, a stern mask above the collar, a wailing mask on the right.")]),
    "braut": ("Die Aschebraut", "Der Köder. Sie tanzte bis zuletzt. Wo seine Hand lag, da glüht es noch.", ("ash", "pose", 0), BOSS, [
        ("wie heute, eine Hand wie gehalten", "A dancing bride with dark hair and a wreath of dried roses, a high closed layered lace wedding dress in ash grey and dull rose with glowing burnt hems, a long burnt veil, one hand raised as if somebody held it."),
        ("Asche mit glühender Hand", "a dancing bride made of grey ash and charcoal, fine glowing orange cracks, a high closed wedding dress of grey ash lace, a long veil turning into smoke, one hand raised as if somebody held it, that hand glows bright orange."),
        ("verkohltes Kleid, leeres Gesicht", "a tall bride facing the viewer in a heavy high closed white wedding dress with long sleeves, burnt black from the hem upwards with embers in the folds, a thick grey veil falls over her whole face down to the chest, a wreath of burnt flowers, one raised hand as if somebody held it, a glowing orange hand print on this hand.")]),
    "astronom": ("Der Grabastronom", "Er rechnete aus, wann der Gast kommt, und verschwieg den Rest. Man mauerte ihn ein.", ("grave", "pose", 0), BOSS, [
        ("wie heute, neu gemalt", "A skeletal astronomer in a long dark violet robe with golden star embroidery, a golden disc on the chest, small brass instruments on the belt, one bony hand raised."),
        ("mit den Steinen seiner Mauer", "a very tall gaunt old astronomer with a long grey beard and a dirty cloth tied over the eyes, a wide torn long dark violet robe with golden star embroidery and long hanging sleeves, a piece of a broken brick wall still sticks to his shoulder and arm, a big brass orbit ring stands behind his head with small cratered stone moons on it, one moon has a sleeping child face, one bony hand raised."),
        ("Sternenrohr statt Gesicht", "a tall thin astronomer in a long dark violet robe covered with white chalk numbers, instead of a face a big brass telescope lens in the hood glowing pale, long thin fingers holding a brass compass, small stone moons floating around him, one moon has a sleeping child face.")]),
    "ise": ("Ise", "Zwei Hälften eines Kindes, jede halb erwachsen. Jede hält sich für die Echte.", ("astralice", "fly_down", 0), BOSS, [
        ("wie heute, neu gemalt, im langen Gewand", "A floating ice spirit with a calm pale face, big flowing hair of pale blue ice crystals, a long closed heavy robe of frost and blue cloth, long wide sleeves."),
        ("halb Eis, in der Mitte eine Naht", "a floating robed ice witch in a long closed heavy blue gown with wide sleeves, long white hair frozen into icicles, the left half of the figure is solid clear ice, the right half fades into dark frosty mist, a coarse red thread seam runs down the middle."),
        ("Porzellanpuppe", "a floating porcelain doll witch with a cracked white porcelain face, long frozen pale blue hair, a long closed old fashioned blue winter dress with a high collar and frost patterns, jointed doll hands, a red thread seam on one side.")]),
    "brande": ("Brande", "Die andere Hälfte. Gehört zur Wahl bei Ise.", ("astralfire", "fly_down", 0), BOSS, [
        ("wie heute, neu gemalt, im langen Gewand", "A floating fire spirit with a calm face, big flowing hair of orange and red flames, a long closed heavy robe of dark red cloth with glowing hems, long wide sleeves."),
        ("halb Feuer, in der Mitte eine Naht", "a floating robed fire witch in a long closed heavy dark red gown with wide sleeves, long burning orange hair, the right half of the figure is glowing embers and flame, the left half fades into dark smoke, a coarse red thread seam runs down the middle."),
        ("Porzellanpuppe", "a floating porcelain doll witch with a cracked sooty white porcelain face, long burning orange hair, a long closed old fashioned dark red dress with a high collar and burnt hems, jointed doll hands, a red thread seam on one side.")]),
    "koenig": ("Der König (zweite Gestalt, Level 8)", "Das Sumpfmonster ist der König. In Level 8 richtet er sich auf.", ("behemoth", "idle_down", 0), BOSS, [
        ("der Behemoth, aufgerichtet, mit Siegelring", "a giant swamp creature that has stood up like a tired old king: a massive heavy body of wet dark mud and brown leaves, a broad sad beast face with small yellow eyes and two short tusks, long moss and pink mushrooms hang from the shoulders like a royal cloak, thick arms down to the knees, a golden signet ring on one thick finger, not muscular, no human skin, no clothes, no cloth."),
        ("König unter dem Schlamm", "a giant very old king who is half swamp: a heavy long royal coat soaked with black mud covers the whole body, moss, reeds and roots grow out of the coat, a very long beard of water plants, a sad tired face, hollow pale eyes, bare head without a crown, one arm has become a huge root arm, a golden signet ring on the other hand."),
        ("trägt ein leeres Bett", "a giant bent swamp creature of wet dark mud, roots, reeds and moss with a broad sad beast face and small yellow eyes, it carefully holds a small old wooden baby cradle with curved rockers in both arms, the cradle is empty, a golden signet ring on one finger, not muscular, no human skin, long moss on the back like a cloak.")]),
    "schmied": ("Der Scherenschmied (versteckter Boss)", "Der Rat nahm ihm die Hände und setzte ihm Klingen an, damit er nützlich bleibt.", None, BOSS, [
        ("Koloss mit zwei Scherenblättern", "a giant sooty blacksmith colossus in a scorched leather apron with a rusty iron mask, he has no hands: at both elbows iron clamps and screws hold one enormous straight steel scissor blade each, as long as his legs, the points touch the ground, glowing embers on the shoulders."),
        ("alter, gebeugter Mann (im Spiel dann ohne Hände)", "a bent thin old blacksmith with a grey beard and sad eyes, a long burnt leather apron with many small scissors on the belt. Both his hands were cut off: like a pirate with a hook instead of a hand he wears an iron cuff on each forearm stump, and out of each cuff grows one long rusty curved blade, half of a giant pair of scissors. There are no hands and no fingers in the picture."),
        ("selbst zur Schere geworden", "a giant boss monster: a tall thin iron man shaped like huge open scissors, the two blades are his long legs, big round scissor handles as shoulders, a small sooty head with a welding mask, thin iron arms, rust.")]),
    "glocke": ("Der Glockenträger (versteckter Boss)", "Er durfte die Glocke nicht schlagen lassen. Er hält sie noch.", None, BOSS, [
        ("Riese mit der Glocke auf dem Rücken", "a giant boss: a huge bent giant in torn grey sackcloth carrying an enormous cracked bronze bell on his back with thick ropes, both hands reach back and hold the bell clapper still, tired bearded face, bare feet."),
        ("Mönch, der den Klöppel umarmt", "a giant boss: a huge monk in a dark brown hooded robe who stands inside an enormous cracked bronze bell, only his hooded head, arms and feet are visible, his arms hug the big iron clapper, moss and rope on the bell."),
        ("Glocke als Kopf", "a giant with cracked stone skin in torn grey cloth, he has no head and no face: directly on his shoulders sits an enormous cracked bronze church bell that is as wide as his shoulders, out of the bell hangs the iron clapper in front of his chest, he holds it still with both hands, ropes and chains.")]),
}

# level: (title, story, end boss, ground colours, enemies [(name, German line, text)], looks [(line, text)], building pieces)
OLD = {"kroete": "kroete.png", "diener": "diener.png", "stumpf": "stumpf.png"}      # already painted for the standard board
L = {
    3: ("Versunkener Tempel", "Das Tor wurde mit Absicht verriegelt.", "Der Chor", [
        ("kroete", "Krötenspießer", "schon gemalt (Standardtafel)", ""),
        ("diener", "Tempeldiener", "schon gemalt (Standardtafel)", ""),
        ("ertrunkener", "Ertrunkener Messdiener", "trägt noch das Licht", "a drowned temple servant with pale wet skin and wet dark hair over the face, a long soaked dark teal robe with algae, holding exactly one old oil lamp on a chain"),
        ("krebs", "Säulenkrebs", "wohnt im Tempelstein", "a big hermit crab, on its back it carries a broken carved stone column capital as its shell, only the thick grey blue claws, six legs and two eyes look out under the stone, barnacles"),
        ("qualle", "Qualle", "schwebt wie eine Ampel", "a floating pale violet jellyfish with a bronze ring around its dome, long thin tentacles, a dim cold light inside, small shells"),
        ("muschel", "Muschelwache", "schließt sich hinter dem Schild", "a stout temple guard in green corroded bronze armour and closed helmet, a giant ribbed sea shell as shield, exactly one short trident")], None, None),
    4: ("Burg Nebelgrat", "Der König fehlt, und keiner darf es sagen.", "Die Glasheilige", [
        ("nebelsoldat", "Nebelsoldat", "die Rüstung ist leer", "an empty castle guard armour walking on its own, dark blue grey plates and a torn blue tabard, pale fog flows out of the open helmet and the gaps, exactly one long halberd"),
        ("kanzlist", "Kanzlist", "schreibt weiter Lügen auf", "a thin medieval court clerk in a long black robe with a white ruff collar and ink stains, a flat black cap, a pale tired face, exactly one giant quill pen with a sharp iron tip held like a spear, a satchel full of paper rolls"),
        ("hund", "Burghund", "keiner ruft ihn", "a gaunt big grey hunting hound, a real dog on four legs, with visible muscles, a heavy iron collar with a broken chain, scars, pale eyes, lowered head"),
        ("armbruster", "Armbruster", "steht seit Jahren Wache", "a hunched castle crossbowman in a dark hood and padded blue grey coat, a scarf over the mouth, exactly one heavy wooden crossbow, a quiver"),
        ("rabe", "Schlüsselrabe", "hat alle Schlüssel gestohlen", "a huge ragged black raven standing on the ground, a ring of old iron keys around the neck, a cracked beak, pale eyes, wings half open"),
        ("fahne", "Bannerträger", "trägt die Fahne eines Namenlosen", "a broad castle soldier in rusty chain mail and a closed helmet, exactly one long pole with a torn blue banner whose emblem is scratched out")], None, None),
    5: ("Die Sternwarte über leeren Gräbern", "Man wusste, wann der Gast kommt. Und es blieb etwas übrig.", "Der Grabastronom", [
        ("totengraeber", "Totengräber", "gräbt auf Vorrat", "a stooped gravedigger in a muddy long brown coat and a wide hat, a scarf over the face, exactly one big spade, a small lantern on the belt"),
        ("lehrling", "Rechenlehrling", "zählt immer noch nach", "a thin astronomer apprentice in a dark violet hooded robe with small golden stars, chalk dust, exactly one big brass compass tool held like a dagger, rolled star charts on the back"),
        ("grabstein", "Grabstein", "auf ihm steht kein Name", "a walking weathered tombstone with thick short stone arms and legs, a cracked blank front without letters, moss and earth, two small dark holes as eyes"),
        ("kaefer", "Messingkäfer", "gebaut, um den Himmel zu messen", "a big mechanical beetle of old brass with gear wheels, a round glass lens as eye, engraved star patterns on the shell, six jointed legs"),
        ("maulwurf", "Grabmaulwurf", "kommt aus dem offenen Grab", "a big fat mole with black velvet fur, huge pale digging claws, a small miner lantern strapped to the head, earth on the fur"),
        ("mond", "Kleiner Mond", "ist aus der Bahn gefallen", "a small floating cratered grey stone moon with a grim sleepy face, a broken brass orbit ring around it")], [
        ("Platz unter dem Fernrohr", "a round observatory square at night, a big star map of brass lines set into dark stone floor, a huge brass telescope at the edge, around the square rows of freshly dug empty graves with heaps of earth, spades and lanterns, deep blue night with warm lamps."),
        ("Gräber wie Umlaufbahnen", "a bare hill at night, empty open graves lie in wide rings like the orbits of planets around a low round tower with a broken dome, pale grass, stone paths between the rings, cold moonlight, a few lanterns."),
        ("unter der Kuppel", "the inside of a huge ruined observatory dome, moonlight falls through the broken roof, shelves with books and star globes along the walls, chalk numbers on dark walls, the stone floor is broken open in places with empty coffins below, violet shade and brass.")],
        "a brass telescope, an open empty grave with a heap of earth, a stone star globe, a low cemetery wall, a grave lantern on a pole, a shelf with books, a brass orbit ring instrument, a spade in the ground, a blank tombstone"),
    6: ("Der Festsaal, noch gedeckt", "Die Hochzeit war eine Falle.", "Die Aschebraut", [
        ("gast", "Hochzeitsgast", "sitzt seit jener Nacht", "an elegant wedding guest covered in grey ash, a faded dark green velvet coat, a half burnt party mask, exactly one broken wine glass in the hand, stiff posture"),
        ("kellner", "Tafeldiener", "deckt weiter auf", "a tall thin servant in a black tailcoat with grey ash on the shoulders, a white cloth over the arm, a pale empty face, exactly one long carving knife"),
        ("koch", "Koch", "das Essen wird nie kalt", "a very fat cook with a dirty white apron and a tall crumpled cap, a red burnt face, exactly one big meat cleaver, a ladle on the belt"),
        ("stuhl", "Gedeckter Stuhl", "einer ist zurückgeschoben", "a living high backed dining chair walking on its four carved wooden legs, a torn red cushion like a mouth, a white table cloth hanging over it, burn marks"),
        ("leuchter", "Kerzenleuchter", "brennt ohne Ende", "a walking tall iron candle stand with thin iron arms and legs, many melted white candles with small orange flames, wax everywhere"),
        ("geiger", "Geiger", "spielt den letzten Tanz", "a gaunt fiddler in a burnt dark red coat, long grey hair, an old violin under the chin, the bow is a thin sharp blade, bandaged fingers")], [
        ("lange Tafel, Kerzen brennen", "a huge wedding hall at night, long tables with white cloths, plates and burning candles stand along both sides, everything covered with fine grey ash, a dark red carpet in the middle, one chair is pushed back, warm candle light, dark wooden beams."),
        ("Tanzboden im Hof", "a castle courtyard prepared for a wedding dance at night, a round wooden dance floor in the middle with burnt glowing footprints, tables with white cloths around it, garlands with small lanterns on poles, drifting ash, warm lights against blue night."),
        ("halb verbrannt", "a wedding hall half burnt down, charred black beams, embers glow in the cracks of the wooden floor, white table cloths burnt at the edges, a fallen iron chandelier at the side, open night sky above the broken wall, orange glow and grey ash.")],
        "a long table with a white cloth and plates, a high backed chair, a fallen iron chandelier, a candle stand, a wedding arch with dried flowers, a wine barrel, a carpet roll, a serving cart, a charred wooden pillar"),
    7: ("Der leere Thronhof", "Im Mantel ist niemand.", "Die Maskenprozession", [
        ("hoefling", "Nickender Höfling", "nickt zu allem", "a courtier in a wide faded gold and dark red robe with a big stiff collar, a pale smiling mask on a neck that bends forward, long thin hands, exactly one thin golden dagger"),
        ("garde", "Thronwache", "bewacht einen leeren Stuhl", "a tall royal guard in polished old gold and white plate armour, a closed helmet with a dark red plume, exactly one long glaive"),
        ("herold", "Herold", "ruft Befehle ohne König", "a royal herald in a dark red and gold tabard with a torn emblem, a wide feathered hat, a pale gold mask with an open mouth, exactly one long brass trumpet held like a club"),
        ("loewe", "Thronlöwe", "vom Sockel gestiegen", "a heavy walking lion statue of cracked white marble with gold in the cracks, a grim carved face, one broken paw"),
        ("schreiber", "Siegelträger", "siegelt jede Lüge", "a small fat official in black with a golden chain, a pale gold mask, carrying exactly one huge wax seal stamp like a hammer, red wax stains"),
        ("page", "Mantelpage", "trägt die Schleppe von niemandem", "a hooded page in dark red velvet, the face hidden, carrying a long heap of torn royal cloth in both arms, the cloth moves like tentacles")], [
        ("Marmorhof mit leerem Thron", "a wide open palace court of pale marble with golden lines, wide steps with one big empty golden throne at the upper edge, tall dark red banners with a strip cut out of the hem, low evening sun, long shadows."),
        ("Amtshof voller Papier", "a palace courtyard with arcades, rows of writing desks at the sides, heaps of paper sheets and red wax seals on the ground, pale gold masks hanging on the walls, dark red cloth, dusk with warm lamps."),
        ("Garten der nickenden Figuren", "a formal palace garden court, white marble statues of bowing courtiers in rows, square water basins, cut dark hedges, a pale gravel floor with golden edges, a small empty throne under a canopy, cold morning light with gold.")],
        "an empty golden throne, a tall dark red banner, a marble pillar with golden rings, a writing desk with papers, a statue of a bowing courtier, a square water basin, a cut hedge, a wall piece with pale masks, a golden floor lamp"),
    8: ("Das Moor", "Wer das Sumpfmonster ist.", "Der König", [
        ("stumpf", "Baumstumpf", "schon gemalt (Standardtafel)", ""),
        ("moorleiche", "Moorleiche", "wartet unten auf den Schlaf", "a bog man with dark brown leathery skin and rust red hair, a rope around the neck, a rotten wool cloak, long thin arms with claws, wet mud"),
        ("schlammnest", "Schlammbett", "deckt sich selbst zu", "a wide lump of living dark mud with a patched old blanket over it like a cape, two thick mud arms, two small pale lights as eyes, reeds"),
        ("egel", "Blutegel", "", "a big fat dark olive leech raised up like a snake, a round mouth full of small teeth, wet shiny skin with thin rust red stripes"),
        ("reiher", "Moorreiher", "steht still, bis du vorbeigehst", "a tall gaunt grey heron as big as a man, a very long sharp dark beak, ragged feathers with moss, thin black legs, pale eyes"),
        ("fuhrmann", "Versunkener Fuhrmann", "wollte den König suchen", "a sunken coachman in a rotten dark coat with a tall collar, mud and roots grown over one side of the body, exactly one long whip, a dim lantern on the chest")], [
        ("Bohlenwege und Schlammnester", "a dark foggy moor at night, one very wide firm island of moss and old planks fills the whole middle of the picture, around it black shallow water, smaller islands joined by wooden plank paths, round nests of mud covered with small old blankets, dead birch trees, cold blue light, a few pale lights in the fog."),
        ("das versunkene Dorf", "a sunken village in a moor, roofs, a church roof without a bell and half sunken carriages stick out of black mud, a wide old paved road leads through, crooked fences, reeds, grey green dusk with a few warm windows."),
        ("gefroren", "a frozen moor in winter, grey black ice with white cracks over dark water, frozen reeds, big standing stones, a huge stone statue of a king sunken to the chest, snow on islands of moss, pale cold light.")],
        "a wooden plank path, a round mud nest with a blanket, a dead birch tree, a half sunken carriage, a bundle of reeds, a standing stone with moss, a broken fence, a sunken roof, an old boat"),
    9: ("Die Kinderstube", "Riesig wie aus den Augen eines Kindes. Wer du bist.", "Ise und Brande", [
        ("zinnsoldat", "Zinnsoldat", "bewacht das Bett", "a walking old tin toy soldier with chipped blue and red paint, a tall black hat, stiff joints, a round stand still on one foot, exactly one toy rifle with a bayonet"),
        ("baer", "Stoffbär", "oft geflickt", "a big worn teddy bear with patched brown cloth, one button eye, a coarse red seam across the belly with straw coming out, heavy paws"),
        ("schaukelpferd", "Schaukelpferd", "", "a wooden rocking horse with chipped white paint and a torn grey mane, curved rockers with iron edges like blades, a wild painted eye"),
        ("nussknacker", "Nussknacker", "beißt zu", "a big wooden nutcracker figure with a huge jaw with square teeth, a faded red uniform, white beard, exactly one wooden sabre"),
        ("kasten", "Springteufel", "springt, wenn man vorbeigeht", "an old wooden toy box with faded stars, its lid open, a jester puppet on a long metal spring jumps out, pale painted face, two ragged cloth arms"),
        ("kloetze", "Bauklotzriese", "aus ihrem Turm gebaut", "a clumsy giant built from big worn wooden toy blocks in faded red, blue and yellow, simple carved pictures without letters, a block with two holes as head")], [
        ("Dielen so breit wie Straßen", "a gigantic nursery at night seen by somebody as small as a mouse, wooden floor boards as wide as streets, huge toy blocks like houses, a huge wooden crib like a castle in the back, moonlight from a giant window falls on the floor, dark blue shade and one warm night lamp."),
        ("Landschaft aus Decken", "a gigantic nursery seen by somebody tiny, the ground is a huge patchwork quilt with soft folds like hills, a toy castle, a giant spinning top and tin soldiers at the edges, one side covered with frost, the other side with small embers and burnt cloth, warm and cold light."),
        ("unter dem Bett", "the floor under a gigantic bed seen by somebody tiny, bed legs like towers, hanging blankets like curtains, dust balls, lost buttons, coins and crayons as big as rocks, light falls in through the gap under a giant closed door, dark brown and gold.")],
        "a giant toy block, a giant wooden crib post, a spinning top, a giant button, a toy castle tower, a music box, a night lamp, a rolled up blanket, a giant pencil"),
}

# The template of a new level: ground plan in metres (x east, y north; every level is 78 x 78 m, the start in the south, the
# court of the end boss in the north with five entrances, as in the four levels that exist), light, colours, what is special.
# shapes: (kind, name, x, y, width or radius, height); kinds: boss, place, room, water, wall. ways: (width, points).
P = {
    5: dict(boss="Der Grabastronom", bosspic="astronom", light="Tiefe Nacht, kaltes Mondlicht, warme Grablaternen an den Wegen",
            colours=[("Nacht", "#1d2438"), ("Stein", "#565b66"), ("Erde", "#4a3a2c"), ("Messing", "#a9853f"), ("Laterne", "#e6b566")],
            special=["Offene Gräber sind Löcher: Man läuft um sie herum.", "Messingbahnen im Boden führen zum Bossplatz.",
                     "In der vermauerten Kammer findet man, warum man ihn einmauerte."],
            ways=[(6, [(0, -39), (0, 8)]), (4, [(-39, -8), (39, -8)]), (4, [(-26, 0), (-26, 20), (-14, 20)]), (4, [(26, 0), (26, 20), (14, 20)])],
            shapes=[("boss", "Sternwarte", 0, 21, 14, 0), ("place", "Platz der Umlaufbahnen", 0, -8, 10, 0), ("place", "Vorplatz", 0, -31, 5, 0),
                    ("room", "Neue Gräber", -27, -8, 20, 20), ("room", "Gräber ohne Namen", 27, -8, 20, 20),
                    ("wall", "Rechenstube", -28, 27, 15, 13), ("wall", "Vermauerte Kammer", 28, 27, 15, 13)]),
    6: dict(boss="Die Aschebraut", bosspic="braut", light="Nacht, Kerzen und Glut von unten, dazwischen dunkle Ecken",
            colours=[("Ruß", "#26211f"), ("Asche", "#8b8680"), ("Tischtuch", "#cfc5b2"), ("Weinrot", "#6d2329"), ("Glut", "#e07a2c")],
            special=["Lange Tafeln sind Wände: Sie teilen den Saal in Gassen.", "Auf dem Tanzboden glühen die Schritte der Braut.",
                     "Nur ein Stuhl ist zurückgeschoben: der des Gastes."],
            ways=[(7, [(0, -39), (0, 8)]), (4, [(-39, -10), (39, -10)]), (4, [(-30, -10), (-30, 20), (-13, 20)]), (4, [(30, -10), (30, 20), (13, 20)])],
            shapes=[("boss", "Tanzboden", 0, 21, 14, 0), ("place", "Hochzeitsbogen", 0, -31, 5, 0), ("place", "Saal der Gäste", 0, -10, 9, 0),
                    ("wall", "Tafel", -17, 0, 5, 12), ("wall", "Tafel", 17, 0, 5, 12), ("wall", "Tafel", -17, -20, 5, 12), ("wall", "Tafel", 17, -20, 5, 12), ("wall", "Küche", -30, 30, 14, 11),
                    ("wall", "Brautkammer", 30, 30, 14, 11), ("room", "Weinkeller", -30, -28, 14, 12), ("room", "Geschenktische", 30, -28, 14, 12)]),
    7: dict(boss="Die Maskenprozession", bosspic="masken", light="Tiefe Abendsonne, lange Schatten, Gold glänzt nur an Kanten",
            colours=[("Marmor", "#b9b1a2"), ("Schatten", "#4b4a55"), ("Gold", "#b98f3d"), ("Mantelrot", "#6b1f2c"), ("Siegel", "#a83a2e")],
            special=["Der Thron steht leer im Bossplatz und bleibt den ganzen Kampf leer.", "Verbeugte Figuren säumen den Weg und zeigen zum Thron.",
                     "An jedem Banner fehlt unten ein Streifen."],
            ways=[(8, [(0, -39), (0, 10)]), (5, [(-39, -9), (39, -9)]), (4, [(-28, -9), (-28, 21), (-17, 21)]), (4, [(28, -9), (28, 21), (17, 21)])],
            shapes=[("boss", "Thronhof", 0, 21, 34, 24), ("place", "Hof der Verbeugten", 0, -9, 11, 0), ("place", "Vorhof", 0, -31, 6, 0),
                    ("wall", "Amtsstuben", -28, -27, 18, 14), ("wall", "Maskengalerie", 28, -27, 18, 14), ("water", "Becken", -21, -9, 7, 9),
                    ("water", "Becken", 21, -9, 7, 9), ("wall", "Wachstube", -30, 31, 13, 10), ("wall", "Kleiderkammer", 30, 31, 13, 10)]),
    8: dict(boss="Der König (über seiner Leiste steht kein Name)", bosspic="koenig", light="Nebel, kaltes Blau, wenige fahle Lichter im Wasser",
            colours=[("Moorwasser", "#171d1f"), ("Moos", "#4d5a36"), ("Schlamm", "#43372b"), ("Nebel", "#8a979b"), ("Irrlicht", "#6fc2b0")],
            special=["Trocken ist nur, was hell ist: Inseln und Bohlenwege, Wasser ist flach und begehbar.", "Überall leere Betten aus Schlamm, jedes zugedeckt.",
                     "Am Steg liegt der Siegelring."],
            ways=[(4, [(0, -39), (-4, -22), (3, -8), (0, 8)]), (3, [(3, -8), (26, -12)]), (3, [(3, -8), (-25, -10)]), (3, [(-25, -10), (-28, 14), (-13, 20)]),
                  (3, [(26, -12), (29, 12), (13, 20)]), (3, [(-29, 27), (-12, 24)]), (3, [(30, 27), (12, 24)])], base="water",
            shapes=[("boss", "Das große Nest", 0, 21, 15, 0), ("place", "Bohlenkreuz", 3, -8, 8, 0), ("place", "Ufer", 0, -32, 8, 0),
                    ("place", "Versunkenes Dorf", -26, -12, 12, 0), ("place", "Schlammbetten", 27, -13, 11, 0), ("place", "Birkenbruch", -29, 27, 9, 0),
                    ("place", "Steg des Rings", 30, 27, 8, 0)]),
    9: dict(boss="Ise und Brande", bosspic="ise", light="Mondlicht vom Riesenfenster links, ein warmes Nachtlicht rechts",
            colours=[("Diele", "#5a4330"), ("Nachtblau", "#222b45"), ("Decke", "#8a6f5c"), ("Frost", "#9cc3d8"), ("Glut", "#d9742f")],
            special=["Alles ist riesig: Dielen wie Straßen, Bauklötze wie Häuser.", "Eine Hälfte des Zimmers trägt Frost, die andere Glut.",
                     "Die Tür im Süden bleibt zu. Dort klopft es am Ende."],
            ways=[(7, [(0, -39), (0, 8)]), (5, [(-39, -8), (39, -8)]), (4, [(-27, -8), (-27, 20), (-15, 20)]), (4, [(27, -8), (27, 20), (15, 20)])],
            shapes=[("boss", "Teppich vor dem Bett", 0, 21, 15, 0), ("wall", "Das Bett", 0, 38, 30, 4), ("place", "Fensterlicht", 0, -8, 10, 0),
                    ("place", "Die Tür", 0, -32, 6, 0), ("wall", "Bauklotzstadt", -27, -26, 18, 16), ("wall", "Spielzeugburg", 27, -26, 18, 16),
                    ("room", "Schaukelpferd (Frost)", -30, 29, 14, 12), ("room", "Nähkorb der Amme (Glut)", 30, 29, 14, 12)]),
}


def today(source):
    """Today's figure as painting source: 1024 x 1024, on the flat ground of the standard pictures."""
    atlas, anim, n = source
    meta = json.loads((FIGURES / f"{atlas}.json").read_text())
    i, (w, h), cols = meta["anims"][anim][0] + n, meta["cell"], meta["cols"]
    im = Image.open(FIGURES / f"{atlas}.png").convert("RGBA").crop((i % cols * w, i // cols * h, i % cols * w + w, i // cols * h + h))
    im = im.crop(im.getbbox())
    k = min(860 / im.width, 900 / im.height)
    im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    out = Image.new("RGBA", (1024, 1024), GROUND + (255,))
    out.alpha_composite(im, ((1024 - im.width) // 2, (1024 - im.height) // 2))
    return out.convert("RGB")


def jobs(folder):
    source = folder / "quelle"
    source.mkdir(parents=True, exist_ok=True)
    world = str(ROOT / "godot/assets/ui/lv_nebelgrat.png")
    out = []

    def look(name):
        return [str(STANDARD / ("diener.png" if name in THINGS else "stumpf.png"))]

    def add(name, text, refs):
        out.append({"name": name, "seed": SEEDS.get(name, SEED), "refs": refs, "prompt": text})

    # the forge giant has no figure in the game, but a picture from December in which he already has blades for arms
    concept = art_paths.BOSS_SELECTION / "exec-f31e7d47-d33a-4035-acd5-f1d042fb1452.png"
    add("schmied_A", "Paint only the giant blacksmith of this picture as one single figure of a game in a clean high resolution dark fantasy "
        "style: a huge bent sooty blacksmith, his head with a rusty iron mask is clearly visible between the shoulders, a scorched torn leather apron, his forearms are two enormous steel "
        "blades, the two halves of one giant pair of scissors, no hands, a round iron screw at the elbow. " + LOOK + PLAIN, [str(concept)])
    for name, (_, _, old, stand, looks) in F.items():
        if old:
            today(old).save(source / f"{name}.png")
        what = "a new enemy" if stand == ENEMY else "a new end boss"
        for letter, (_, text) in zip("ABC", looks):
            if f"{name}_{letter}" == "schmied_A":
                continue
            if text[0].isupper():               # over the picture of today
                add(f"{name}_{letter}", AGAIN.format(text), [str(source / f"{name}.png")])
            else:
                add(f"{name}_{letter}", NEW.format(what, text, STANDS.get(name, stand)), look(name))
    for n, (_, _, _, enemies, looks, kit) in L.items():
        for name, _, _, text in enemies:
            if name not in OLD:
                add(f"level{n}_{name}", NEW.format("a new enemy", text + ".", STANDS.get(name, ENEMY)), look(name))
        for letter, (_, text) in zip("ABC", looks or []):
            add(f"level{n}_{letter}", PLACE.format(text), [world])
        if kit:
            add(f"level{n}_bausatz", KIT.format(kit), [world])
    return out


PROBE = ("pavian_A pavian_B tuer1_B tuer1_C amme_A amme_B chor_A glas_B masken_B ise_A level5_A level9_A level9_bausatz "
         "level9_zinnsoldat level6_koch").split()


def main():
    what, folder = sys.argv[1], Path(sys.argv[2])
    if what == "auftrag":
        every = jobs(folder)
        for file, chosen in (("auftrag.json", every), ("probe.json", [j for j in every if j["name"] in PROBE])):
            (folder / file).write_text(json.dumps({"refs": [], "size": 1024, "jobs": chosen}, ensure_ascii=False, indent=1), encoding="utf-8")
        print(len(every), "Bilder, Probe", len(PROBE))
    else:
        boards(folder, Path(sys.argv[3]))


def font(size, bold=False):
    return ImageFont.truetype(f"C:/Windows/Fonts/segoeui{'b' if bold else ''}.ttf", size)


def lines(draw, text, face, width):
    out = [""]
    for word in text.split():
        longer = (out[-1] + " " + word).strip()
        if draw.textlength(longer, font=face) > width and out[-1]:
            out.append(word)
        else:
            out[-1] = longer
    return out


# figures chosen together, one row each on the board of the first
TOGETHER = {"irrlicht": ("irrlicht_gross",), "tuer1": ("tuer2", "tuer3"), "ise": ("brande",)}
TITLES = {"irrlicht": "Irrlicht und großes Irrlicht", "tuer1": "Die drei Türen", "ise": "Ise und Brande"}


def board(title, story, cells, target, cols, size=470):
    """cells: [(heading, line, picture)]"""
    gap, rows = 14, -(-len(cells) // cols)
    width = cols * (size + gap) + gap
    im = Image.new("RGB", (width, 120 + rows * (size + 96)), (34, 37, 34))
    draw = ImageDraw.Draw(im)
    draw.text((gap + 4, 14), title, font=font(40, True), fill=(240, 226, 190))
    draw.text((gap + 4, 68), story, font=font(25), fill=(205, 208, 196))
    for i, (head, line, path) in enumerate(cells):
        x, y = gap + i % cols * (size + gap), 116 + i // cols * (size + 96)
        if Path(path).exists():
            im.paste(Image.open(path).convert("RGB").resize((size, size), Image.LANCZOS), (x, y))
        draw.text((x + 4, y + size + 6), head, font=font(28, True), fill="white")
        for k, part in enumerate(lines(draw, line, font(22), size - 8)[:2]):
            draw.text((x + 4, y + size + 40 + 25 * k), part, font=font(22), fill=(200, 203, 192))
    im.save(target, quality=90)


def boards(folder, target):
    target.mkdir(parents=True, exist_ok=True)
    later = {n for group in TOGETHER.values() for n in group}
    for name, (title, story, _, _, _) in F.items():
        if name in later:
            continue
        cells, rows = [], (name, *TOGETHER.get(name, ()))
        for row in rows:
            own, _, old, _, looks = F[row]
            cells += [("heute" if len(rows) == 1 else own, "" if len(rows) == 1 else "heute", folder / "quelle" / f"{row}.png")] if old else []
            cells += [(letter, line, folder / f"{row}_{letter}.png") for letter, (line, _) in zip("ABC", looks)]
        board(TITLES.get(name, title), story, cells, target / f"figur_{name}.jpg", len(cells) // len(rows))
    for n, (title, story, boss, enemies, looks, kit) in L.items():
        cells = [(f"{i + 1}  {head}", line, STANDARD / OLD[name] if name in OLD else folder / f"level{n}_{name}.png")
                 for i, (name, head, line, _) in enumerate(enemies)]
        board(f"Level {n}: {title}, neue Gegner", f"Endboss: {boss}. {story}", cells, target / f"level{n}_gegner.jpg", 3)
        if looks:
            cells = [(letter, line, folder / f"level{n}_{letter}.png") for letter, (line, _) in zip("ABC", looks)]
            board(f"Level {n}: {title}", f"Endboss: {boss}. {story}", cells, target / f"level{n}_ort.jpg", 3, 620)
            sheet(n, folder, target / f"level{n}_vorlage.jpg")


def plan(p, size):
    """The ground plan of a level as a picture; north is up."""
    k, im = size / 85.4, Image.new("RGB", (size, size), (52, 50, 46))
    draw = ImageDraw.Draw(im)
    at = lambda x, y: ((x + 42.7) * k, (42.7 - y) * k)
    fill = {"boss": (128, 62, 52), "place": (134, 124, 98), "room": (98, 92, 76), "water": (56, 82, 96), "wall": (74, 70, 72)}
    draw.rectangle((*at(-39, 39), *at(39, -39)), fill=(50, 66, 72) if p.get("base") == "water" else (84, 82, 72))
    for width, points in p["ways"]:
        draw.line([at(*q) for q in points], fill=(134, 124, 98), width=round(width * k), joint="curve")
    names = []
    for kind, name, x, y, w, h in p["shapes"]:
        box = (*at(x - w, y + w), *at(x + w, y - w)) if not h else (*at(x - w / 2, y + h / 2), *at(x + w / 2, y - h / 2))
        (draw.rectangle if h else draw.ellipse)(box, fill=fill[kind], outline=(24, 22, 20), width=3)
        names.append((name, *at(x, y), (w * (1 if h else 2)) * k, kind))
    for name, x, y, width, kind in names:
        face = font(23 if kind == "boss" else 18, kind == "boss")
        rows = lines(draw, name, face, max(width - 8, 90))
        for i, row in enumerate(rows):
            draw.text((x, y + (i - (len(rows) - 1) / 2) * 23), row, font=face, fill="white", anchor="mm", stroke_width=3, stroke_fill=(24, 22, 20))
    draw.text(at(0, -40.9), "Start", font=font(20, True), fill=(240, 226, 190), anchor="mm")
    return im


def sheet(n, folder, target):
    """The template of one level: three pictures to choose from, ground plan, building pieces, light, colours, enemies, end boss."""
    (title, story, _, enemies, looks, _), p, width, gap = L[n], P[n], 1500, 16
    im = Image.new("RGB", (width, 2420), (34, 37, 34))
    draw = ImageDraw.Draw(im)
    gold, soft = (240, 226, 190), (205, 208, 196)

    def picture(path, x, y, size):
        if Path(path).exists():
            im.paste(Image.open(path).convert("RGB").resize((size, size), Image.LANCZOS), (x, y))
        else:
            draw.rectangle((x, y, x + size, y + size), outline=(90, 94, 88))

    def text(x, y, words, size, colour, wide, bold=False):
        for row in lines(draw, words, font(size, bold), wide):
            draw.text((x, y), row, font=font(size, bold), fill=colour)
            y += round(size * 1.3)
        return y

    draw.text((gap, 12), f"Level {n}: {title}", font=font(46, True), fill=gold)
    draw.text((gap, 74), "Was man dort begreift: " + story, font=font(26), fill=soft)
    size = (width - 4 * gap) // 3
    for i, (letter, (line, _)) in enumerate(zip("ABC", looks)):
        x = gap + i * (size + gap)
        picture(folder / f"level{n}_{letter}.png", x, 122, size)
        text(x, 126 + size, f"{letter}: {line}", 25, "white", size, True)
    y, half = 210 + size, (width - 3 * gap) // 2
    draw.text((gap, y), "Grundriss (78 x 78 m, wie die heutigen Level)", font=font(28, True), fill=gold)
    draw.text((2 * gap + half, y), "Bausteine", font=font(28, True), fill=gold)
    im.paste(plan(p, half), (gap, y + 42))
    picture(folder / f"level{n}_bausatz.png", 2 * gap + half, y + 42, half)
    y += 58 + half
    down = text(gap, y, "Licht: " + p["light"], 24, "white", half)
    for i, (name, colour) in enumerate(p["colours"]):
        x = gap + i * (half // 5)
        draw.rectangle((x, down + 8, x + half // 5 - 8, down + 62), fill=colour)
        draw.text((x, down + 66), name, font=font(20), fill=soft)
    other = y
    for row in p["special"]:
        other = text(2 * gap + half, other, "• " + row, 24, "white", half)
    y = max(down + 106, other + 14)
    draw.text((gap, y), "Gegner zur Wahl", font=font(28, True), fill=gold)
    draw.text((gap + 6 * 205, y), "Endboss", font=font(28, True), fill=gold)
    for i, (name, head, _, _) in enumerate(enemies):
        picture(STANDARD / OLD[name] if name in OLD else folder / f"level{n}_{name}.png", gap + i * 205, y + 42, 195)
        text(gap + i * 205, y + 242, f"{i + 1} {head}", 20, "white", 195)
    picture(folder / f"{p['bosspic']}_A.png", gap + 6 * 205, y + 42, 238)
    end = text(gap + 6 * 205, y + 284, p["boss"], 20, "white", 238)
    im.crop((0, 0, width, end + 14)).save(target, quality=90)


if __name__ == "__main__":
    main()
