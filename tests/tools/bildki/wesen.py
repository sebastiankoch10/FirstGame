"""Figures that have no old pictures (user's choices of 24.12.2026): every view and movement from the chosen picture.

    python wesen.py stand FIGUR ORDNER [STARTWERT ...]       orders for the standing pictures of the views (stand.json);
                                                             a second call orders the views that start from these
    python wesen.py fix FIGUR ORDNER [STARTWERT ...]         orders that put one thing right in a standing picture (fix.json)
    python wesen.py posen FIGUR ORDNER [NAME ... STARTWERT]  orders for the painted poses, each from the standing
                                                             picture of its view (posen.json; with names posen_STARTWERT.json)
    python wesen.py ausholen FIGUR ORDNER [VIEW ... STARTWERT]  orders for the wind-up: the weapon of the standing
                                                             picture set where the raised arm ends, the arm sketched
    python male.py ORDNER/stand.json ORDNER                  paints them
    python wesen.py rumpf FIGUR ORDNER [STARTWERT ...]       figures on two legs: orders for the body without legs (rumpf.json)
    python wesen.py beine FIGUR ORDNER [VIEW ... STARTWERT]  orders for the legs of the walk, steps on a sheet (beine.json)
    python wesen.py laufbilder FIGUR ORDNER [VIEW ...]       body and painted legs put together (ORDNER/laufen/walk_*.png)
    python wesen.py blatt FIGUR ORDNER                       all pictures of the atlas, cut free, one row per view
    python wesen.py atlas FIGUR ORDNER                       cuts free and writes the atlas for import_assets.py

FIGUR: a key of FIGURES. A picture is painted as NAME_STARTWERT.png; the first one is taken unless ORDNER/gewaehlt.json
names another ({"stand_up": "stand_up_44", "spit_left": "spit_left_33"}). The three right views are the left ones
mirrored by the game (five directions in the atlas). A movement (FIGURES "moves") is a row of painted poses, one picture
that sways, the body over painted legs ("legs") or the standing picture thrown back ("lean:<degrees>", hit and fall):
the model cannot paint eight pictures of one movement alike, what is computed does not flicker.

A figure on two legs ("cut": "plain", "legs"): its standing picture is cut once (standing); the body of every step is
this very picture, only the legs are painted, over sketches (laufen.py). What the model does and does not do is written
at the place that deals with it; in short: it keeps what stays in place and paints anew what moves, it paints what a
text says is not there, and of four figures on a sheet it keeps the look only for small changes.
"""
import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
import art_paths
import freistellen
import laufen

CANVAS, GROUND = 1024, (128, 138, 128)
ZOOM, FEET = 4, 900                                 # canvas pixels per image pixel of the game; its lowest point on the canvas
SHADE = 0.5                                         # FIGURES "shade": how dark the ground may be in a cast shadow (plain)
GLOW = False                                        # FIGURES "glow": the figure carries a grey thing with glowing signs (plain)
VIEWS = ("down", "down_left", "left", "up_left", "up")
ACTIONS = ("idle", "walk", "attack", "hurt", "death")

SEEN = {"down": "seen from the front, its head looks at the viewer",
        "down_left": "seen from the front at an angle, its head points to the lower left",
        "left": "seen from the side, its head points to the left",
        "up_left": "seen from behind at an angle, its head points to the upper left, away from the viewer",
        "up": "seen from behind, its head looks away from the viewer, no face is visible"}
AHEAD = {"down": "toward the viewer", "down_left": "to the lower left", "left": "to the left",
         "up_left": "to the upper left", "up": "away from the viewer"}

TURN = ("The ring of the body on the ground stays exactly as it is: the same flat ellipse seen from the side, the same "
        "size, the same place. Only the raised neck and the head turn: ")
PART = ("The ring of the body on the ground stays exactly as it is: the same flat ellipse, the same size, the same "
        "place. Only the raised neck and the head move: ")
BACK = ("The snake keeps its outline, its size and its place, but now we see it from behind: it has turned its back to "
        "the viewer. ")
BEHIND = ("Turn the {kind} round: we now see him straight from behind, he has turned his back to the viewer and faces "
          "away from us. Same size, same place, same calm stance with the legs apart. We see the back of his head and no "
          "face, his back and his shoulders, his belt and his legs from behind. ")
FRONT = ("The {kind} turns to face the viewer: a front view, we see him straight from the front. His head points "
         "directly at the viewer, we see both eyes, his chest and both shoulders face the viewer squarely, both feet point "
         "toward the viewer. ")
SIDE = ("The {kind} turns to the left: a side view, we see him exactly in profile, he faces the left edge of the picture. "
        "His head points to the left, we see only one eye, his body is seen from the side and is narrow, his feet point to "
        "the left, one a little behind the other. ")
AWAY = ("The {kind} keeps its outline, its size and its place, but now we see it from behind: it has turned its back to "
        "the viewer and faces away from us. ")
FIGURES = {
    # the Glasskorpion of the desert of glass (user 24.12.2026, first picture confirmed): the chosen picture is the
    # view to the lower left
    "glasskorpion": {
        "atlas": "glass_scorpion", "choice": "glas_skorpion.png", "mirror": False, "view": "down_left", "height": 185, "zoom": 3, "limbs": True, "feet": 800, "kind": "scorpion",
        "cut": "plain",
        "look": "a giant scorpion made of transparent dark turquoise glass with sharp edges: two big pincers, eight thin "
                "jointed legs, a segmented tail curled high over its back, molten orange glass glows inside the body, along "
                "the inner edges of the pincers and in the sting",
        "one": "Exactly one scorpion with two pincers, eight legs and one tail.",
        "stand": {
            "down": "Turn the scorpion so that it faces the viewer: we see it from the front and a little from above. The "
                    "head with the mouth parts is in the middle, the two pincers reach toward the viewer to the lower left "
                    "and the lower right, four legs spread to each side, the tail rises behind the body and curls forward "
                    "over it, the sting points at the viewer.",
            "left": "Turn the scorpion so that we see it exactly from its side: it faces to the left, both pincers reach "
                    "to the left, the body is low and level, the four legs of the near side stand in a row, the tail "
                    "rises at the right end of the body and curls forward over the back.",
            "up_left": AWAY + "It faces to the upper left: the pincers reach to the upper left and are partly "
                              "hidden by the body, the end of the body with the root of the tail is nearest to us at the "
                              "lower right, the tail rises there and curls away over the back toward the upper left.",
            "up": ("down", AWAY + "It faces straight away: the end of the body with the root of the tail is nearest to us in "
                   "the middle, the tail rises there and curls away over the back, the two pincers reach away to the "
                   "upper left and the upper right, four legs spread to each side, no face is visible."),
        },
        "poses": {}, "moves": {},
    },
    # the Tempelskorpion of the golden city: carries a piece of wall, stings over the shield
    "tempelskorpion": {
        "atlas": "temple_scorpion", "choice": "stadt_skorpion.png", "mirror": False, "view": "down_left", "height": 230, "zoom": 3, "limbs": True, "feet": 800,
        "kind": "scorpion", "cut": "plain",
        "look": "a giant dark brown scorpion with two big pincers and eight jointed legs, carved sandstone blocks of a "
                "temple wall grown on its back like armour, a thick segmented tail raised high over its back that ends in "
                "a glowing turquoise sting",
        "one": "Exactly one scorpion with two pincers, eight legs and one tail.",
        "stand": {
            "down": "Turn the scorpion so that it faces the viewer: we see it from the front and a little from above. The "
                    "head with the mouth parts is in the middle, the two pincers reach toward the viewer to the lower left "
                    "and the lower right, four legs spread to each side, the tail rises behind the body and curls forward "
                    "over it, the glowing sting points at the viewer.",
            "left": "Turn the scorpion so that we see it exactly from its side: it faces to the left, both pincers reach "
                    "to the left, the body with the sandstone blocks is low and level, the four legs of the near side "
                    "stand in a row, the tail rises at the right end of the body and curls forward over the back.",
            "up_left": AWAY + "It faces to the upper left: the pincers reach to the upper left and are partly hidden by "
                              "the body, the end of the body with the root of the tail is nearest to us at the lower "
                              "right, the tail rises there and curls away over the back toward the upper left.",
            "up": ("down", AWAY + "It faces straight away: the end of the body with the root of the tail is nearest to us in "
                   "the middle, the tail rises there and curls away over the back, the two pincers reach away to the "
                   "upper left and the upper right, four legs spread to each side, no face is visible."),
        },
        "poses": {}, "moves": {},
    },
    # the Blitzechse of the glass desert: charges itself, then lightning strikes all around
    "blitzechse": {
        "atlas": "storm_lizard", "choice": "glas_echse.png", "mirror": False, "view": "left", "height": 200, "zoom": 3, "limbs": "beast", "feet": 800,
        "kind": "lizard", "cut": "plain",
        "look": "a strong heavy desert lizard on four short legs with dark violet scales and a pale belly, a row of long "
                "pointed glass spikes on its back in which small bright lightning flashes, an open mouth with teeth, a "
                "thick tail",
        "one": "Exactly one lizard with four legs and one tail.",
        "stand": {
            "down_left": "Turn the lizard toward the viewer at an angle: a three quarter view from the front, its head "
                         "points to the lower left and is nearest to us, we see its face with both eyes and its chest, "
                         "the body with the glass spikes runs back to the upper right, the tail is behind it.",
            "down": "Turn the lizard so that it faces the viewer: a front view, we see it straight from the front. Its "
                    "head with the open mouth is in the middle and points directly at the viewer, we see both eyes, the "
                    "two front legs stand to the left and to the right of the head, the body with the glass spikes is "
                    "foreshortened behind the head.",
            "up_left": AWAY + "It faces to the upper left: its head points away to the upper left, the thick tail is "
                              "nearest to us at the lower right, we see its back with the row of glass spikes from behind.",
            "up": ("down", AWAY + "It faces straight away: the thick tail is nearest to us in the middle and points at the "
                   "viewer, we see its back with the row of glass spikes from behind, the head is hidden behind the body."),
        },
        "poses": {}, "moves": {},
    },
    # the Schakalwache of the golden city (user 24.12.2026): on two legs, so its walk is the body over painted legs
    "schakalwache": {
        "atlas": "jackal_guard", "choice": "stadt_schakal.png", "mirror": False, "view": "down_left", "height": 195, "zoom": 3,
        "kind": "jackal warrior", "cut": "plain",
        "look": "a lean strong warrior, the body of a man with the head of a black jackal with a long snout and two tall "
                "pointed ears, muscular dark brown skin, scratched bronze scale armour on chest, back and shoulders, bronze bracers and "
                "greaves, a brown belt, a torn green loincloth, a heavy sickle sword in one hand and a tall battered bronze "
                "kite shield with a glowing turquoise sign on the other arm",
        "look_behind": "a lean strong warrior, the body of a man with the head of a black jackal with two tall pointed "
                       "ears seen from behind, muscular dark brown skin, scratched bronze scale armour on back and "
                       "shoulders, bronze bracers and greaves, a brown belt, a torn green loincloth, a heavy sickle sword "
                       "in one hand and on the other arm a tall kite shield seen from its plain wooden inner side",
        "one": "Exactly one warrior with one sword and one shield.",
        # the model turns a figure only with some start values (front: 11 of 11 and 202); from behind it keeps the outline
        "stand": {
            "down": "The jackal warrior turns to face the viewer: a front view, we see him straight from the front. His "
                    "snout points directly at the viewer, we see both yellow eyes, both ears stand upright side by side, "
                    "his chest and both shoulders face the viewer squarely, both feet point toward the viewer. He holds "
                    "the sickle sword in his right hand at the left of the picture, the blade down beside his leg, and the "
                    "shield on his left arm at the right of the picture, its front with the turquoise sign toward the viewer.",
            "left": "The jackal warrior turns to the left: a side view, we see him exactly in profile, he faces the left "
                    "edge of the picture. His snout points to the left, we see only one eye, his body is seen from the "
                    "side and is narrow, his feet point to the left, one a little behind the other. The shield on his near "
                    "arm faces the viewer and covers his arm and his side, the sickle sword in his far hand points forward "
                    "to the left.",
            "up_left": BEHIND,
            "up": ("down", BEHIND),
        },
        "fix": {"up_left": "Change only the shield: we see the shield from its inner side, plain dark brown wood with two leather arm straps, the turquoise sign is on the other side and cannot be seen.",
                "up": "Change only the shield: we see the shield from its inner side, plain dark brown wood with two leather arm straps, the turquoise sign is on the other side and cannot be seen."},
        # The legs in words must be the legs of the standing picture, written with that picture open. The first text
        # ("bare knees, bronze greaves on the shins, paws") gave every walk picture another outfit than the stand: a
        # brass greave over a bare ankle and paw instead of one red-brown plate from knee to ankle and a sandal
        # (seen in all five views, 24.12.2026). The sketch colours are taken from the standing pictures.
        "legs": {"parts": "the dark shorts, the thighs, the knee plates, the knees, the lower legs in their plates and the paws",
                 "keep": "the jackal head, the body with the scale armour, both arms, the belt, the armour skirt, the green "
                         "loincloth, the sickle sword and the shield",
                 "hem": "armour skirt and loincloth", "thick": (0.1, 0.092, 0.1),
                 "text": "two strong legs: torn dark cloth shorts down to the knees, a pointed bronze plate on each knee, "
                         "each lower leg from the knee down to the ankle closed in one long plate of dark red brown "
                         "bronze with a raised rim at the ankle, dark brown paws with claws in leather sandals, a strap "
                         "across each paw",
                 "paint": {"thigh": ((66, 64, 72), (40, 38, 46)), "knee": ((150, 104, 82), (90, 62, 50)),
                           "shin": ((136, 96, 76), (84, 58, 46)), "foot": ((102, 78, 68), (60, 44, 38))}},
        # No painted wind-up (24.12.2026, counted on the pictures). Lifted above the head the weapon came back as a
        # sabre or a straight sword in 6 of 6 pictures from the words alone and in 6 of 8 with its cut-out as second
        # picture (one more test had two blades). Drawn back low beside the hip, with the cut-out: 1 of 5 right, 1 with
        # a loose hook in the air, 3 wrong (a polearm, the weapon in two parts). No wording gave all five views, so the
        # wind-up is the standing picture leaned back ("lean:6"): the weapon cannot change, the arm does not move.
        # The strike was right in 5 of 10 pictures, one or more for every view.
        "poses": {
            "strike": "He has struck: the sword arm is stretched out {ahead} and downward, the weapon is low in front of "
                      "his feet. {weapon}He carries the shield on his other arm at his side, his upper body leans far "
                      "{ahead}, one foot is set forward. His legs stay as they are: dark cloth shorts, knee plates, long "
                      "dark red brown plates down to the ankles, paws in sandals.",
        },
        # from behind "stretched out to the upper left and downward" raised the arm (2 of 2 pictures); told where the
        # weapon ends instead, the one picture tried was right
        "poses_behind": {
            "strike": "He has struck: the sword arm hangs stretched down and a little away from his body, the weapon "
                      "is low beside his feet, its blade close to the ground. {weapon}He carries the shield on his other "
                      "arm at his side, his upper body leans forward, away from the viewer, one foot is set forward. "
                      "His legs stay as they are: dark cloth shorts, knee plates, long dark red brown plates down to the "
                      "ankles, paws in sandals.",
        },
        # the weapon alone and large goes along as a second picture: with it a raised weapon was right in 2 of 8
        # pictures instead of 0 of 6. Whether it helps the strike is not known (two strikes were right without it).
        "weapon": {"view": "down_left", "box": (250, 596, 410, 748),
                   "text": "a bronze grip with a ring and one single broad blade that bends round into a hook like a sickle"},
        # the wind-up (ausholen): what is cut out of the standing picture and where it goes, read from the picture with
        # a grid over it. rigid: the weapon with the hand on it, arm: the arm that goes (both as polygons on the canvas),
        # shoulder, wrist: its joints there; elbow_to, wrist_to: where the raised arm has them; turn: degrees the
        # weapon turns clockwise round the wrist. With the weapon in the picture the painter kept it in 2 of 2
        # pictures; from words alone it was another weapon in 6 of 6, with the weapon as second picture in 6 of 8.
        "windup": {
            "arm": "a muscular upper arm of dark brown skin and a forearm closed in a wide bronze bracer with raised rims "
                   "that ends in the hand on the grip of the sword",
            "paint": {"upper": ((104, 68, 52), (58, 38, 32)), "fore": ((150, 104, 82), (86, 58, 46))},
            "views": {
                "down": {"rigid": [(255, 655), (300, 645), (370, 640), (392, 620), (430, 618), (470, 612), (478, 618), (478, 640),
                                   (455, 660), (440, 690), (412, 700), (395, 705), (330, 750), (268, 750), (255, 705)],
                         "arm": [(432, 485), (478, 488), (480, 540), (470, 600), (455, 620), (430, 618), (395, 625), (400, 560), (425, 510)],
                         "shoulder": (455, 498), "wrist": (425, 625), "elbow_to": (398, 472), "wrist_to": (405, 398), "turn": 68},
                "down_left": {"rigid": [(255, 650), (300, 640), (380, 632), (408, 618), (440, 610), (468, 608), (478, 622), (454, 648),
                                        (449, 672), (420, 692), (395, 702), (330, 748), (268, 748), (255, 700)],
                              "arm": [(452, 490), (498, 496), (494, 560), (482, 604), (470, 612), (440, 612), (420, 632), (414, 600),
                                      (428, 548), (442, 508)],
                              "shoulder": (474, 505), "wrist": (434, 630), "elbow_to": (414, 482), "wrist_to": (428, 408), "turn": 68},
                "left": {"rigid": [(255, 650), (300, 640), (380, 632), (408, 618), (440, 610), (468, 608), (478, 622), (454, 648),
                                   (449, 672), (420, 692), (395, 702), (330, 748), (268, 748), (255, 700)],
                         "arm": [(452, 490), (498, 496), (494, 560), (482, 604), (470, 612), (440, 612), (420, 632), (414, 600),
                                 (428, 548), (442, 508)],
                         "shoulder": (474, 505), "wrist": (434, 630), "elbow_to": (414, 482), "wrist_to": (428, 408), "turn": 68},
                "up_left": {"rigid": [(250, 670), (300, 680), (360, 655), (385, 632), (412, 618), (445, 612), (455, 625), (450, 645),
                                      (440, 665), (415, 690), (395, 700), (330, 740), (262, 740), (250, 715)],
                            "arm": [(432, 495), (480, 498), (478, 550), (470, 600), (455, 622), (445, 612), (412, 618), (402, 600),
                                    (415, 555), (428, 520)],
                            "shoulder": (458, 502), "wrist": (425, 628), "elbow_to": (395, 478), "wrist_to": (400, 405), "turn": 68},
                "up": {"rigid": [(298, 708), (325, 700), (365, 680), (380, 662), (384, 644), (402, 642), (412, 650), (424, 640),
                                 (436, 628), (444, 634), (426, 660), (410, 690), (398, 712), (385, 718), (350, 744), (322, 757), (298, 744)],
                       "arm": [(400, 493), (428, 497), (436, 560), (434, 600), (430, 646), (402, 642), (384, 644), (384, 590), (390, 540)],
                       "shoulder": (415, 503), "wrist": (398, 643), "elbow_to": (360, 478), "wrist_to": (368, 405), "turn": 108},
            },
        },
        # a hit and the fall are the standing picture thrown back (computed, see leaned)
        "moves": {"idle": ("stand", 1, 0.0), "walk": "legs", "attack": ["windup", "strike"], "hurt": ["lean:11"],
                  "death": ["lean:28", "lean:58", "lean:84"]},
    },
    # the Krokodilbrecher of the golden city
    "krokodilbrecher": {
        "atlas": "crocodile_breaker", "choice": "stadt_krokodil.png", "mirror": False, "view": "down_left", "height": 235, "zoom": 3,
        "kind": "crocodile warrior", "cut": "plain", "glow": True, "stand_from_choice": True, "shade": 0.88,
        "look": "a huge heavy warrior with the head of a green crocodile with a long toothy snout, a broad muscular sand "
                "coloured body, cracked sandstone plates as armour on the shoulders, the forearms and the knees, a brown "
                "belt with a torn green loincloth, a thick scaly crocodile tail, big clawed feet, he holds a gigantic grey "
                "stone hammer with glowing turquoise signs in both hands",
        "one": "Exactly one warrior with one hammer.",
        "stand": {"down": FRONT + "He holds the stone hammer in both hands in front of his body, its head hangs to the left of the picture.",
                  "left": SIDE + "He holds the stone hammer in both hands in front of him, its head points to the left; the thick tail hangs behind him to the right.",
                  "up_left": BEHIND + "The thick scaly tail hangs down from his back toward the viewer.",
                  "up": ("down", BEHIND + "The thick scaly tail hangs down from his back toward the viewer.")},
        "legs": {"keep": "the crocodile head, the body, both arms, the sandstone plates, the belt, the loincloth, the thick "
                         "scaly tail and the stone hammer",
                 "hem": "loincloth", "thick": (0.16, 0.14, 0.15), "foot": 0.38, "wide": 0.19, "stride": 0.36, "raise": 0.16,
                 "tone": 1.15, "gaps": True, "zone": 85,
                 # canvas boxes and outlines, read from laufen/<view>_rumpf.png of the chosen pictures (stand_down_33,
                 # stand_down_left_0, stand_left_33, stand_up_202): threads of a leg, and the knee cap and the stump of a
                 # thigh the painted body kept, which stood still above a second, painted knee
                 "erase": {"down": [(376, 716, 394, 770), (436, 625, 497, 662),
                                    [(600, 674), (672, 646), (684, 662), (686, 705), (672, 728), (640, 720), (622, 700)]],
                           "down_left": [(446, 628, 488, 662),
                                         [(585, 668), (672, 637), (684, 640), (700, 668), (710, 700), (711, 752), (640, 716),
                                          (596, 700)]],
                           "left": [[(532, 654), (600, 636), (604, 690), (590, 700), (540, 697), (532, 680)]],
                           "up": [(325, 827, 362, 882)]},
                 # found by the picture check (25.12.2026): a hole between thigh and tail, crumbs of the painted hammer
                 # beside ours, a carved sign on the knee in two of eight steps
                 "stray": {"down_left": [[(200, 440), (400, 440), (385, 600), (383, 695), (200, 695)],
                                         [(640, 440), (1000, 440), (1000, 750), (722, 750), (690, 640)]],      # painted tail beside ours
                           "down_left_1": [[(640, 620), (740, 620), (740, 752), (648, 752)]],
                           "down_left_2": [[(618, 620), (740, 620), (740, 752), (650, 752), (632, 700)]],
                           "down_left_3": [[(668, 620), (740, 620), (740, 752), (684, 752)]],
                           "down_left_5": [[(694, 620), (740, 620), (740, 748), (708, 748)]],
                           "down_left_6": [[(618, 620), (740, 620), (740, 752), (650, 752), (632, 700)]],
                           "down_left_7": [[(668, 620), (740, 620), (740, 752), (684, 752)]]},
                 "smooth": {"down_left": {0: [(574, 652, 640, 700)], 4: [(582, 658, 646, 712)], 3: [(576, 640, 626, 670)],
                                          7: [(576, 640, 626, 670)]}},
                 "behind": {"down_left": ([(590, 650), (690, 610), (735, 700), (712, 748), (690, 742), (660, 728), (630, 704)],
                                          (84, 70, 44), (52, 38, 32),
                                          [[(712, 748), (690, 742), (660, 728), (630, 704), (600, 670)],
                                           [(700, 672), (690, 700), (690, 744)], [(672, 650), (662, 684), (661, 728)]])},
                 # second text (24.12.2026): "brown scaly skin ... crocodile feet with long pale claws" gave a net of scales
                 # and white claws, the standing picture has smooth skin with a few wrinkles and dark brass claws. Shin and
                 # foot colours sampled, the knee cap is the light stone of the standing picture.
                 # ("a warm olive brown" came out olive green from the front and from behind: the colour is named as brown)
                 "text": "two thick short muscular legs of smooth bare leathery skin in the same warm brown as his arms, with "
                         "only a few thin dark wrinkle lines: smooth brown thighs, a light sand coloured stone cap with a small "
                         "carved sign on each knee, thick smooth brown shins, huge brown feet with three thick toes that end "
                         "in long dark brass coloured claws",
                 # from behind the painter does not paint these legs: sixteen sheets of four seeds kept the smooth brown
                 # blocks of the sketch (they already were "smooth brown thighs and shins"), and with a text of calves and
                 # heels or a sketch in unpainted grey it painted one leg of two or set the legs elsewhere (24.12.2026)
                 "own": ("up",),
                 "paint": {"thigh": ((125, 97, 74), (78, 58, 48)), "knee": ((186, 156, 112), (100, 78, 56)),
                           "shin": ((125, 97, 74), (78, 58, 48)), "foot": ((138, 114, 84), (84, 64, 50))}},
        "poses": {
            "aim": "He lifts the stone hammer high above his head with both hands for a crushing blow: both arms are raised, "
                   "the grey hammer head with the glowing turquoise signs is above and behind his head, the knees are bent.",
            # "has struck the ground" made a second stone block on the ground in 2 of 4 pictures, and rubble (24.12.2026)
            "strike": "He has swung the stone hammer down with both hands: both arms are stretched out {ahead} and down, both "
                      "hands hold the wooden handle, the grey hammer head with the glowing turquoise signs is low {ahead} of "
                      "his feet and touches the floor, his upper body is bent forward over it, the knees are bent. He holds "
                      "the one hammer he has, the floor around it stays empty and clean.",
        },
        "moves": {"idle": ("stand", 1, 0.0), "walk": "legs", "attack": ["aim", "strike"], "hurt": ["lean:9"],
                  "death": ["lean:28", "lean:58", "lean:84"]},
    },
    # the Goldene Stadtwächter, the elite of the golden city: a statue that wakes
    "stadtwaechter": {
        "atlas": "golden_guard", "choice": "stadt_goldmann.png", "mirror": False, "view": "down_left", "height": 280, "zoom": 2,
        "grade": (1.45, 1.18),                      # his gold sank into the pale sand of the city (user 25.12.2026: darker)
        "kind": "golden guard", "cut": "plain",
        "look": "a heavy armoured city guard completely made of cracked dull gold like a living statue: a closed golden "
                "helmet with a crest and a narrow eye slit, heavy golden plate armour with dark cracks all over, a short "
                "dark red loincloth, a long golden halberd with a spear tip in one hand",
        "one": "Exactly one guard with one halberd.",
        # the halberd is lowered in every view like in the chosen picture (upright it also made the figure smaller: the
        # standing pictures are placed by their whole height)
        "stand": {"down": FRONT + "He holds the long golden halberd in his right hand at the left of the picture, lowered beside "
                                  "him: its shaft slants down, its spear tip points to the lower left corner of the picture.",
                  "left": SIDE + "He holds the long golden halberd in his hand, its tip points forward to the left and down.",
                  # from behind without these words: the halberd over the shoulder, gone, or a visor at the back of the helmet
                  "up_left": BEHIND + "He holds the long golden halberd lowered in his hand at the left of the picture: its shaft "
                                      "slants down, its spear tip points to the lower left corner of the picture. The back of "
                                      "his helmet is a smooth closed golden dome.",
                  "up": ("down", BEHIND + "He holds the long golden halberd lowered in his hand at the left of the picture: its "
                                          "shaft slants down, its spear tip points to the lower left corner of the picture. "
                                          "The back of his helmet is a smooth closed golden dome.")},
        # seen from the front the model paints the eyes of a man into the slit: the guard is a statue
        # ("a narrow slit, the helmet is closed all round" gave another helmet in 2 of 2: only the opening is named)
        "fix": {view: "The eye opening of the golden helmet is filled with flat black shadow, the inside of the helmet is "
                      "black. The helmet keeps exactly its shape and its gold."
                for view in ("down", "left")},
        "legs": {"keep": "the helmet, the body with the golden plate armour, both arms, the belt, the dark red loincloth and "
                         "the long halberd",
                 # the painted body without legs kept both thighs down to the knee: they stood still in the walk like a
                 # stiff skirt (25.12.2026). They are cut out up to the belt, round cloth, hands and shaft, and the legs
                 # begin at the hip: canvas pixels of the chosen pictures (stand_*_903, stand_up_left_205, stand_up_205)
                 "hips": {"down": (580, 612), "down_left": (596, 612), "left": (598, 612), "up_left": (612, 606), "up": (578, 612)},
                 "erase": {"down": [[(516, 600), (536, 607), (544, 645), (549, 678), (562, 693), (566, 790), (488, 790), (494, 680),
                                     (500, 640), (508, 612)],
                                    [(609, 606), (634, 599), (648, 612), (662, 660), (664, 700), (680, 790), (590, 790), (580, 694),
                                     (598, 684), (604, 645)]],
                           "down_left": [[(518, 602), (534, 600), (539, 640), (547, 670), (560, 684), (586, 684), (584, 780), (500, 780),
                                          (510, 690), (513, 640)],
                                         [(602, 604), (640, 591), (652, 596), (668, 640), (674, 690), (690, 780), (610, 780), (588, 690),
                                          (590, 664), (596, 635)]],
                           "left": [[(543, 672), (560, 680), (584, 694), (604, 726), (604, 790), (520, 790), (534, 700)],
                                    [(583, 608), (602, 600), (616, 604), (630, 616), (637, 630), (638, 650), (648, 668), (660, 672),
                                     (664, 720), (690, 790), (606, 790), (594, 700), (584, 662)]],
                           "up_left": [[(545, 594), (561, 594), (556, 640), (557, 688), (596, 688), (580, 790), (500, 790), (518, 700),
                                        (522, 640), (536, 618)],
                                       [(507, 634), (540, 596), (540, 640), (508, 668)],        # the end of the shaft, free in the air without its thigh
                                       [(649, 594), (662, 592), (676, 624), (684, 664), (688, 700), (700, 790), (620, 790), (610, 689),
                                        (653, 689), (653, 640)]],
                           "up": [[(520, 599), (533, 599), (532, 640), (532, 684), (548, 692), (580, 692), (560, 790), (480, 790),
                                   (497, 690), (502, 640), (512, 616)],
                                  [(618, 599), (632, 598), (644, 624), (654, 660), (656, 700), (670, 790), (590, 790), (578, 693),
                                   (621, 689), (621, 650)]]},
                 "trim": {"down": [[(634, 540), (634, 590), (640, 605), (648, 630), (653, 660), (655, 700), (720, 700), (720, 540)],
                                   [(512, 540), (512, 598), (506, 615), (499, 640), (495, 690), (420, 690), (420, 540)]],
                          "down_left": [[(644, 540), (646, 585), (656, 605), (662, 630), (666, 660), (760, 660), (760, 540)]],
                          "up_left": [[(660, 540), (661, 590), (668, 608), (675, 630), (680, 660), (760, 660), (760, 540)]],
                          "up": [[(632, 540), (632, 594), (641, 612), (648, 638), (654, 680), (656, 700), (760, 700), (760, 540)],
                                 [(519, 540), (518, 598), (511, 615), (503, 640), (497, 690), (420, 690), (420, 540)]]},
                 # the painted hand and shaft that lie a little beside ours
                 "stray": {"left": [[(400, 540), (546, 540), (540, 640), (528, 650), (498, 664), (480, 690), (400, 700)],
                                    [(638, 540), (760, 540), (760, 700), (664, 700), (660, 672), (642, 650), (638, 620)]],
                           "up_left": [[(400, 540), (532, 540), (524, 590), (512, 640), (498, 675), (400, 690)]],
                           "up_left_6": [[(400, 655), (498, 655), (500, 692), (400, 705)]],
                           "up": [[(400, 660), (482, 660), (482, 720), (400, 720)]]},
                 # "seen from behind ... the back of the thighs, the calf, the heel" gave a sheet of single legs beside the
                 # figure, and its colours washed out all of it (up, seed 12)
                 "behind_text": "two heavy armoured legs of old cracked gold, made exactly like the back armour: broad golden thigh "
                                "plates with thin dark crack lines, dark purple grey cloth bands round the hollow of each knee and no "
                                "knee caps, golden greaves with dark crack lines, golden plate boots",
                 "step": {"up": "All four walk away from the viewer with the legs close together under the body: one leg stands, the "
                                "foot of the other leg is lifted a little. "},
                 "hem": "belt and the dark red loincloth", "thick": (0.125, 0.09, 0.09), "stride": 0.3, "foot": 0.24, "ankle": 0.09,
                 "wide": 0.15, "raise": 0.15,
                 "text": "two heavy armoured legs of old cracked gold, made exactly like the chest armour: broad golden thigh plates "
                         "with thin dark crack lines, pointed golden knee caps with a raised rim, golden greaves that follow the "
                         "calf with dark crack lines, pointed golden plate boots of overlapping plates",
                 # the text fits the standing picture (checked 24.12.2026); shin and foot colours sampled from it
                 "paint": {"thigh": ((176, 150, 70), (112, 92, 38)), "knee": ((200, 176, 90), (128, 108, 48)),
                           "shin": ((172, 150, 91), (106, 86, 48)), "foot": ((174, 150, 90), (104, 84, 46)),
                           "hollow": ((92, 72, 80), (54, 42, 50))}},
        # both pictures of the attack are put together from the standing picture (swung_arm): the painted ones had another
        # halberd in nine of ten, with the blade at the wrong end or at both (25.12.2026)
        "swing": {
            "butt": 95,
            "views": {
                "down": {"shoulder": (497, 478), "wrist": (456, 624), "shaft": [(405, 706), (434, 676)],
                         "arm": [(462, 494), (488, 497), (505, 480), (509, 500), (508, 530), (502, 560), (494, 580), (478, 624), (434, 624),
                                 (440, 540), (455, 524)],
                         "weapon": [(434, 618), (478, 618), (480, 640), (482, 650), (480, 676), (470, 700),
                                    (440, 790), (400, 800), (320, 870), (295, 870), (295, 820), (400, 690), (430, 650)],
                         "rest": [(476, 612), (514, 572), (515, 592), (506, 612), (498, 650), (478, 650)]},
                # the pauldron hides half of the upper arm here and the chest all of it from the side: the arm of the front view
                "down_left": {"arm_from": "down", "shoulder_to": (532, 482),
                              "clear": [(500, 498), (520, 498), (526, 528), (540, 533), (540, 606), (528, 606), (520, 640), (508, 665),
                                        (480, 690), (460, 780), (420, 800), (300, 870), (270, 860), (270, 800), (420, 670), (460, 600),
                                        (490, 545)]},
                "left": {"arm_from": "down", "shoulder_to": (566, 488),
                         "clear": [(548, 545), (543, 575), (546, 600), (543, 640), (543, 668), (505, 700), (460, 780), (300, 870),
                                   (290, 840), (290, 800), (420, 680), (490, 620), (520, 545)]},
                "up_left": {"shoulder": (520, 478), "wrist": (484, 636), "shaft": [(405, 740), (436, 713)],
                            "arm": [(485, 496), (522, 498), (545, 482), (548, 505), (538, 535), (532, 560), (526, 585), (504, 640),
                                    (464, 636), (468, 560), (482, 524)],
                            "weapon": [(462, 630), (503, 634), (506, 648), (506, 664), (500, 690), (480, 720), (470, 800),
                                       (420, 820), (300, 890), (275, 880), (275, 830), (420, 690), (452, 662)],
                            "rest": [(498, 632), (536, 598), (532, 616), (526, 640), (522, 664), (500, 670)]},
                "up": {"shoulder": (498, 482), "wrist": (463, 641), "shaft": [(400, 736), (430, 704)],
                       "arm": [(464, 502), (500, 506), (515, 488), (516, 512), (512, 535), (503, 560), (497, 588), (480, 644), (444, 643),
                               (446, 555), (460, 533)],
                       "weapon": [(442, 638), (478, 638), (481, 650), (484, 664), (482, 682), (470, 706), (460, 800),
                                  (420, 820), (330, 880), (305, 880), (305, 830), (400, 710), (438, 680)],
                       "rest": [(474, 634), (516, 588), (517, 606), (508, 630), (502, 664), (478, 670)]}},
            "poses": {"aim": {"down": (62, 112, -3), "down_left": (70, 108, -4), "left": (82, 112, -5), "up_left": (72, 118, -3),
                              "up": (66, 116, -2)},
                      "strike": {"down": (22, -72, 2), "down_left": (48, -24, 5), "left": (66, -12, 7), "up_left": (70, 40, 4),
                                 "up": (84, 48, 2)}}},
        "moves": {"idle": ("stand", 1, 0.0), "walk": "legs", "attack": ["aim", "strike"], "hurt": ["lean:8"],
                  "death": ["lean:28", "lean:58", "lean:84"]},
    },
    # the Glutschürer of the glass desert: throws molten glass
    "glutschuerer": {
        "atlas": "ember_stoker", "choice": "glas_schuerer.png", "mirror": False, "view": "down_left", "height": 200, "zoom": 3,
        "kind": "furnace worker", "cut": "plain",
        "look": "a stocky muscular furnace worker with a round iron diving helmet with glowing orange round windows, bare "
                "brown muscular arms, a thick olive brown leather apron with a broad belt, thick leather gloves, bare feet, "
                "an iron furnace tank on his back with glowing orange openings, he holds a long iron pipe with a glowing "
                "orange ball of molten glass at its end",
        "one": "Exactly one furnace worker with one pipe.",
        "stand": {"down": FRONT + "The round helmet window faces the viewer. He holds the long iron pipe in his right hand at the left of the picture, the glowing ball at its lower end; the furnace tank shows behind his shoulders.",
                  "left": SIDE + "The round iron diving helmet is closed all round and hides his whole head down to the shoulders, no face and no chin show. He holds the long iron pipe in front of him, the glowing ball points to the left and down; the iron furnace tank is on his back at the right.",
                  "up_left": BEHIND + "The big iron furnace tank with its glowing orange openings covers his back.",
                  "up": ("down", BEHIND + "The big iron furnace tank with its glowing orange openings covers his back.")},
        # from the side the model paints a face into the open helmet in 4 of 4, from behind the tank beside the back
        "fix": {"left": "His head is completely enclosed in the round iron diving helmet: where his face was, the helmet now has a "
                        "big round window of glowing orange glass in a riveted iron ring at its front, seen from the side at the "
                        "left edge of the helmet. No face, no nose, no mouth, no chin and no neck can be seen.",
                "up_left": "The iron furnace tank with the glowing orange openings now hangs in the middle of his back, strapped on "
                           "like a backpack between both shoulders, it covers his back from the neck down to the belt. Beside him "
                           "there is nothing."},
        # the apron hangs down to the knees: only shins and feet show, the hip lies as far above the hem again
        "legs": {"which": "both legs below the apron", "parts": "the knees, the shins with their cloth wraps and the bare feet",
                 "keep": "the round iron helmet, the body, both arms with the gloves, the leather apron down to its torn "
                         "hem, the belt, the iron furnace tank on his back and the long iron pipe with the glowing ball",
                 "hem": "leather apron", "tone": 1.05, "warm": (15, 0.38), "thick": (0.17, 0.16, 0.15), "foot": 0.34, "wide": 0.21, "stride": 0.34, "raise": 0.16,
                 # counted from the hem the hip lay at the shoulders: the apron hides the whole thigh
                 "hips": {"down": (566, 682), "down_left": (578, 682), "left": (572, 682), "up_left": (606, 682), "up": (606, 682)},
                 # written with the enlarged standing picture open (24.12.2026; the first text had bare pink legs, the
                 # picture has grey brown skin and a cloth wrap on the lower shins). Wrap and foot colours sampled, the
                 # skin of thigh and knee by eye.
                 "text": "two short thick legs with grey brown skin: bare strong knees and calves, a worn brown cloth wrap "
                         "round the lower half of each shin down to the ankle, big bare feet with toes",
                 "paint": {"thigh": ((132, 100, 90), (88, 64, 58)), "knee": ((146, 112, 100), (96, 70, 62)),
                           "shin": ((116, 86, 67), (72, 52, 42)), "foot": ((161, 122, 100), (104, 76, 66)),},
                 "behind_text": "two short thick legs with grey brown skin, a worn brown cloth wrap round the lower half of each shin "
                                "down to the ankle, big bare feet",
                 # straight from behind the painter gave loose legs beside the figure in 4 of 4: the legs of the standing picture
                 "own": ("up",),
                 # behind the apron: edges of the painted sheet's own apron and pipe
                 "stray": {"down": [[(200, 400), (800, 400), (800, 695), (200, 695)]],
                           "down_left": [[(200, 400), (800, 400), (800, 690), (480, 690), (468, 730), (200, 730)]],
                           "left": [[(200, 400), (800, 400), (800, 690), (484, 690), (482, 750), (200, 750)]],
                           "up_left": [[(200, 400), (800, 400), (800, 690), (200, 690)]]}},
        "swing": {
            "butt": 80,
            "views": {
                "down": {"shoulder": (468, 472), "wrist": (414, 645), "shaft": [(352, 723), (382, 687)], "cap": 490,
                         "arm": [(440, 462), (484, 462), (483, 500), (480, 545), (468, 555), (466, 580), (462, 606), (434, 634), (386, 634),
                                 (388, 580), (402, 560), (420, 530), (428, 505)],
                         "weapon": [(384, 630), (436, 630), (442, 668), (434, 690), (410, 704), (350, 760), (345, 850), (240, 850),
                                    (240, 740), (320, 725), (374, 680), (372, 655)],
                         "rest": [(428, 640), (462, 606), (460, 594), (486, 582), (487, 608), (440, 664)]},
                "down_left": {"arm_from": "down", "shoulder_to": (474, 474),
                              "clear": [(450, 492), (473, 492), (473, 520), (481, 535), (480, 556), (483, 580), (483, 622), (455, 640),
                                        (446, 658), (420, 670), (340, 720), (330, 800), (225, 800), (225, 660), (300, 660), (384, 630),
                                        (405, 590), (412, 550), (440, 525)]},
                "left": {"arm_from": "down", "shoulder_to": (496, 478),
                         "clear": [(466, 530), (480, 534), (480, 560), (482, 580), (483, 622), (458, 645), (450, 672), (410, 682),
                                   (340, 725), (330, 800), (225, 800), (225, 670), (395, 640), (425, 590), (435, 550)]},
                "up_left": {"shoulder": (510, 470), "wrist": (446, 642), "shaft": [(362, 678), (420, 652)], "cap": 490,
                            "arm": [(484, 460), (530, 460), (533, 500), (530, 520), (518, 546), (508, 570), (498, 595), (474, 625),
                                    (424, 625), (430, 570), (445, 555), (465, 535), (472, 510)],
                            "weapon": [(420, 622), (474, 622), (478, 645), (470, 662), (440, 674), (428, 668), (350, 704), (335, 770),
                                       (240, 770), (240, 670), (330, 662), (420, 635)],
                            "rest": [(464, 628), (496, 594), (520, 594), (522, 608), (512, 624), (474, 645)]},
                "up": {"arm_from": "up_left", "shoulder_to": (510, 470),
                       "clear": [(478, 490), (518, 490), (518, 540), (514, 560), (500, 592), (518, 592), (518, 614), (478, 645),
                                 (476, 662), (440, 676), (350, 704), (335, 770), (240, 770), (240, 670), (330, 662), (418, 632),
                                 (430, 570), (445, 555), (465, 535), (470, 510)]}},
            "poses": {"aim": {"down": (78, 108, -4), "down_left": (80, 104, -5), "left": (84, 106, -6), "up_left": (80, 112, -4),
                              "up": (76, 110, -3)},
                      "strike": {"down": (28, -60, 3), "down_left": (52, -18, 6), "left": (64, -8, 8), "up_left": (72, 34, 5),
                                 "up": (80, 44, 3)}}},
        "moves": {"idle": ("stand", 1, 0.0), "walk": "legs", "attack": ["aim", "strike"], "hurt": ["lean:9"],
                  "death": ["lean:28", "lean:58", "lean:84"]},
    },
    # the Waldschlange, look C: it spits from afar (Horde.FOREST), so the two pictures of its attack are aim and spit
    "schlange": {
        "atlas": "forest_snake", "choice": "schlange_C.png", "mirror": True, "width": 140, "kind": "snake",
        "look": "a heavy snake with a thick body of cracked brown bark plates, green moss in the cracks between the "
                "plates, a few small pale mushrooms on its back, pale grey belly plates on its underside, a compact "
                "wedge-shaped snake head covered with brown bark plates, yellow eyes",
        "one": "Exactly one snake with one head and one tail.",
        "stand": {
            "down": TURN + "the head now looks straight at the viewer, seen from the front: a compact rounded "
                    "snake head, hardly wider than the neck, with both yellow eyes and the two nostrils, the pale grey "
                    "belly plates of the neck face the viewer.",
            "down_left": TURN + "the head now points toward the viewer and to the left in three quarter view: we see "
                         "its left side and both yellow eyes, the pale grey belly plates of the neck face the viewer.",
            # from behind it has the outline of the view from the front: only what the surface shows changes
            "up_left": ("down_left", BACK + "The head still points to the left, but away from the viewer. Where the "
                        "pale belly plates of the neck were we now see the back of the neck: brown bark plates with "
                        "moss and small mushrooms. We see the head from behind: bark plates, the snout points away "
                        "to the upper left, no mouth, at most the corner of one eye."),
            "up": ("down", BACK + "The head looks straight away from the viewer. Where the face was we now see the "
                   "back of the head: brown bark plates with moss, no eyes, no nostrils, no mouth. Where the pale "
                   "belly plates of the neck were we now see the back of the neck: brown bark plates with moss and "
                   "small mushrooms."),
        },
        "poses": {
            "aim": PART + "the neck is drawn back and high into a tight S, the head is pulled back, the mouth is wide "
                   "open and shows two long fangs and a dark throat.",
            "spit": PART + "neck and head are thrust far forward {ahead}, stretched out long, the mouth is wide open "
                    "with two long fangs. The air in front of the mouth is empty.",
            "hurt": PART + "the neck bends back and to the side, the head is thrown back with the mouth half open, the "
                    "eyes are squeezed shut.",
        },
        # a movement: painted poses in a row, (pose, pictures, how far its head sways in image pixels of the game) or
        # {"sink": (height of the neck, lean in image pixels) per picture}: the neck of the standing picture gives way
        # (the model would not lay it down: it painted a second ring instead)
        "moves": {"idle": ("stand", 8, 3.0), "walk": ("stand", 8, 6.0), "attack": ["aim", "spit"], "hurt": ["hurt"],
                  "death": {"sink": ((0.85, 3), (0.66, 8), (0.5, 13), (0.38, 17))}},
        # from behind the model turns the head round as soon as a pose names mouth or eyes: there the poses are the
        # standing picture bent (how far the head leans ahead and to the side in image pixels, height of the neck);
        # "bent_too": poses of other views that came out like the standing picture
        "behind": ("up", "up_left"),
        "bend": {"aim": (-5, 0, 1.06), "spit": (9, 0, 0.86), "hurt": (-6, 8, 0.94)},
        "bent_too": {"hurt_down"},
    },
}


def same(f, view=""):
    """What stays in every pose. Seen from behind a figure may look different (FIGURES "look_behind": a shield shows
    its inner side; what the text names is painted, also where it could not be seen)."""
    look = f.get("look_behind", f["look"]) if view.startswith("up") else f["look"]
    return (f" It is exactly the same {f['kind']} with the same design: {look}. Same size in the picture, same thin "
            "dark outlines and hand painted shading with strong contrast, muted colours, light from the upper left. The "
            f"whole {f['kind']} is inside the picture with free space around it. {f['one']} Plain flat grey green "
            "background, no ground, no cast shadow, no text.")


def placed(fig, width, height=None, ground=True):
    """A free figure on the flat canvas: as wide as width (or as tall as height) image pixels of the game, its lowest
    point at FEET, in the middle."""
    fig = fig.crop(fig.getchannel("A").point(lambda v: 255 if v > 60 else 0).getbbox())
    k = height * ZOOM / fig.height if height else width * ZOOM / fig.width
    fig = fig.convert("RGBa").resize((round(fig.width * k), round(fig.height * k)), Image.LANCZOS).convert("RGBA")
    page = Image.new("RGBA", (CANVAS, CANVAS), GROUND + (255,) if ground else (0, 0, 0, 0))
    page.alpha_composite(fig, ((CANVAS - fig.width) // 2, FEET - fig.height))
    return page.convert("RGB") if ground else page


def standing(f, folder, view):
    """The standing picture of a view free on the canvas, cut once from the painted picture. Never cut the placed
    picture again: a second cut takes what is coloured like the ground and has lost its outline (an olive cloth that
    hangs free, the tip of a steel blade; 24.12.2026)."""
    path = taken(folder, f"stand_{view}")
    if f.get("stand_from_choice") and path.stem == f"stand_{view}_0":
        # the chosen picture itself: its copy among the standing pictures is already cut and placed, a second cut ate
        # the light side of the stone hammer of the Krokodilbrecher (its outline was gone)
        fig = cut_of(f, art_paths.FIGURE_CHOICES / f["choice"])
        return np.asarray(placed(ImageOps.mirror(fig) if f["mirror"] else fig, f.get("width"), f.get("height"), ground=False))
    return np.asarray(placed(cut_of(f, path), f.get("width"), f.get("height"), ground=False))


def order(folder, name, jobs):
    (folder / name).write_text(json.dumps({"size": CANVAS, "jobs": jobs}, indent=1), encoding="utf-8")
    print(folder / name, len(jobs))


def painted(folder, name):
    """The painted files of a picture, the first start value first (stand_down is not stand_down_left)."""
    found = [p for p in folder.glob(name + "_*.png") if p.stem.rsplit("_", 1)[0] == name]
    return sorted(found, key=lambda p: int(p.stem.rsplit("_", 1)[1]))


def taken(folder, name):
    """The painted file of a picture: the one named in gewaehlt.json, else the first start value."""
    picks = json.loads((folder / "gewaehlt.json").read_text()) if (folder / "gewaehlt.json").exists() else {}
    if name in picks:
        return folder / (picks[name] + ".png")
    if not painted(folder, name):
        raise SystemExit(f"{name}: noch nicht gemalt")
    return painted(folder, name)[0]


def stand(figure, folder, seeds):
    """The views in two steps: those from the front come from the chosen picture, those from behind from these (a text
    is then a pair: the view it starts from, the text)."""
    f, refs = FIGURES[figure], folder / "vorlagen"
    refs.mkdir(parents=True, exist_ok=True)
    choice = cut_of(f, art_paths.FIGURE_CHOICES / f["choice"])
    placed(ImageOps.mirror(choice) if f["mirror"] else choice, f.get("width"), f.get("height")).save(refs / "wahl.png")
    Image.open(refs / "wahl.png").save(folder / f"stand_{f.get('view', 'left')}_0.png")    # the chosen picture is one of the views
    jobs = []
    for view, text in f["stand"].items():
        source = refs / "wahl.png"
        if not isinstance(text, str):
            if not painted(folder, f"stand_{text[0]}"):
                print(view, "wartet auf", text[0])
                continue
            source = refs / f"stand_{text[0]}.png"
            placed(cut_of(f, taken(folder, f"stand_{text[0]}")), f.get("width"), f.get("height")).save(source)
            text = text[1]
        jobs += [{"name": f"stand_{view}_{seed}", "seed": seed, "refs": [str(source)],
                  "prompt": "Edit this picture. " + text.replace("{kind}", f["kind"]) + same(f)} for seed in seeds]
    order(folder, "stand.json", jobs)


def fix(figure, folder, seeds):
    """Orders that put one thing right in a standing picture (FIGURES "fix": view -> text): the model turns a figure
    round but leaves the front of what it carries. The result is stand_<view>_<900 + start value>; name it in
    gewaehlt.json."""
    f, refs, jobs = FIGURES[figure], folder / "vorlagen", []
    for view, text in f.get("fix", {}).items():
        source = taken(folder, f"stand_{view}")         # the painted picture itself: a cut-out loses thin outlines
        jobs += [{"name": f"stand_{view}_{900 + seed}", "seed": seed, "refs": [str(source)],
                  "prompt": "Edit this picture. " + text + " Everything else stays exactly as it is: the same figure, the same "
                            "pose, the same size, the same place, the same flat background."} for seed in seeds]
    order(folder, "fix.json", jobs)


def posen(figure, folder, only, seed):
    f, refs = FIGURES[figure], folder / "vorlagen"
    for view in views_of(f):                        # every view starts at the same size and place
        k = f.get("sizes", {}).get(view, 1.0)
        placed(cut_of(f, taken(folder, f"stand_{view}")), f.get("width", 0) * k, f.get("height", 0) * k).save(refs / f"stand_{view}.png")
    held, more = "", []
    if "weapon" in f:                               # what the figure holds, alone and large, as a second picture
        raw = Image.open(taken(folder, f"stand_{f['weapon']['view']}")).convert("RGB")
        part = raw.crop(f["weapon"]["box"])
        k = 0.75 * CANVAS / max(part.size)
        part = part.resize((round(part.width * k), round(part.height * k)), Image.LANCZOS)
        alone = Image.new("RGB", (CANVAS, CANVAS), raw.getpixel((5, 5)))
        alone.paste(part, ((CANVAS - part.width) // 2, (CANVAS - part.height) // 2))
        alone.save(refs / "waffe.png")
        more = [str(refs / "waffe.png")]
        held = f"His weapon is the one that the second picture shows alone and large, in exactly this shape: {f['weapon']['text']}. "
    jobs = [{"name": f"{pose}_{view}_{seed}", "seed": seed, "refs": [str(refs / f"stand_{view}.png")] + more,
             "prompt": f"Edit {'the first' if more else 'this'} picture. The {f['kind']} is {SEEN[view]}: it keeps this viewing direction, its size "
                       f"and its place in the picture. {text.format(ahead=AHEAD[view], weapon=held)}" + same(f, view)}
            for pose, first in f["poses"].items() for view in views_of(f) if not computed(f, pose, view)
            for text in [f.get("poses_behind", {}).get(pose, first) if view.startswith("up") else first]]
    jobs = [j for j in jobs if not only or j["name"].rsplit("_", 1)[0] in only]
    order(folder, f"posen_{seed}.json" if only else "posen.json", jobs)


def windup_parts(f, folder, view):
    """The standing picture of a view taken apart for its wind-up (FIGURES "windup"): the body without sword arm and
    weapon, and the weapon with the hand on it, turned and moved to where the raised arm ends. Both on the canvas."""
    s, a = f["windup"]["views"][view], standing(f, folder, view)

    def inside(points):
        m = Image.new("L", (CANVAS, CANVAS), 0)
        ImageDraw.Draw(m).polygon([tuple(p) for p in points], fill=255)
        return np.asarray(m) > 0
    rigid, arm = inside(s["rigid"]), inside(s["arm"])
    piece, body = a.copy(), a.copy()
    piece[~rigid] = 0
    body[rigid | arm] = 0
    whole = body[..., 3] > 60                       # bits of the arm beside the polygons would be painted into something
    whole = Image.fromarray(grown(whole, whole).astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(5))
    body[np.asarray(whole) == 0] = 0
    (x, y), (to_x, to_y) = s["wrist"], s["wrist_to"]
    piece = Image.fromarray(piece, "RGBA").convert("RGBa").rotate(-s["turn"], resample=Image.BICUBIC, center=(x, y),
                                                                   translate=(to_x - x, to_y - y)).convert("RGBA")
    return Image.fromarray(body, "RGBA"), piece


def ausholen(figure, folder, views, seed):
    """Orders for the wind-up of a figure that swings a weapon. The model paints another weapon into a raised hand
    (Schakalwache: a sabre instead of the sickle sword, from words in 6 of 6 pictures, with the weapon as second picture
    in 6 of 8), but it keeps what stays in place: so the weapon is put into the picture, cut from the standing picture
    with the hand on it and turned to where the raised arm ends, the old arm is taken out and the new one sketched, like
    the legs of the walk. The painter only finishes the arm (2 of 2 right, 24.12.2026); wound() lays the weapon over
    the painted picture again."""
    f, refs = FIGURES[figure], folder / "vorlagen"
    refs.mkdir(exist_ok=True)
    w, jobs = f["windup"], []
    for view in views or views_of(f):
        s = w["views"][view]
        body, piece = windup_parts(f, folder, view)
        sketch = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
        d = ImageDraw.Draw(sketch)
        for (p, q), wide, (fill, edge) in (((s["shoulder"], s["elbow_to"]), 46, w["paint"]["upper"]),
                                           ((s["elbow_to"], s["wrist_to"]), 42, w["paint"]["fore"])):
            for grow, colour in ((3, edge), (0, fill)):         # a limb: a thick line with round ends, in its outline
                d.line([tuple(p), tuple(q)], fill=colour, width=wide + 2 * grow)
                for x, y in (p, q):
                    d.ellipse([x - wide // 2 - grow, y - wide // 2 - grow, x + wide // 2 + grow, y + wide // 2 + grow], fill=colour)
        page = Image.new("RGBA", (CANVAS, CANVAS), GROUND + (255,))
        for layer in (sketch, body, piece):                     # the body lies over the shoulder, the hand over the arm
            page.alpha_composite(layer)
        page.convert("RGB").save(refs / f"ausholen_{view}.png")
        jobs.append({"name": f"windup_{view}_{seed}", "seed": seed, "refs": [str(refs / f"ausholen_{view}.png")],
                     "prompt": f"This picture shows a {f['kind']} who has raised the arm with his weapon high to strike. The raised "
                               f"arm is only a rough sketch. Paint it finished: {w['arm']}. The arm gets the same hand painted "
                               "shading, the same thin dark outlines and the same light from the upper left as the rest of the "
                               "figure. Keep the position, the bend and the length of the arm exactly as in its sketch. Change "
                               "nothing else: the weapon, the hand on its grip, the head, the body, the shield and the legs stay "
                               "exactly as they are, same place, same size, same flat background, no ground, no cast shadow."})
    order(folder, f"ausholen_{seed}.json", jobs)


def wound(f, folder, view):
    """The wind-up of a view on the canvas: the body of the standing picture itself, of the painting only the arm, and
    over it the weapon of the standing picture, so body and weapon are the same to the pixel (the painter gives a blade
    another metal, and a second cut eats the olive cloth). Nothing is fitted: the sketch stood at the place and the size
    of the standing picture. Round the wrist the painting stays, there the painted arm goes over into the hand."""
    s = f["windup"]["views"][view]
    a = plain(taken(folder, f"windup_{view}")).copy()
    body, piece = windup_parts(f, folder, view)
    zone = Image.new("L", (CANVAS, CANVAS), 0)      # where the painting counts: the sketched arm, where the old arm hung, the weapon
    d = ImageDraw.Draw(zone)
    d.line([tuple(s["shoulder"]), tuple(s["elbow_to"]), tuple(s["wrist_to"])], fill=255, width=70)
    d.polygon([tuple(q) for q in s["arm"]], fill=255)
    zone = np.maximum(np.asarray(zone), np.asarray(piece.getchannel("A")))
    zone = Image.fromarray(zone).resize((256, 256)).filter(ImageFilter.MaxFilter(9)).resize((CANVAS, CANVAS)).filter(ImageFilter.GaussianBlur(3))
    a[..., 3] = np.minimum(a[..., 3], np.asarray(zone))
    tone = plate_tone(standing(f, folder, view))
    if tone:                                        # the painted arm takes the bronze of the standing picture: its bracer comes out golden
        a = np.asarray(laufen.toned(Image.fromarray(a, "RGBA"), tone[0], None)[0]).copy()
    out = Image.fromarray(a, "RGBA")
    out.alpha_composite(body)
    a = np.asarray(out).copy()
    p = np.asarray(piece).astype(float)
    x, y = s["wrist_to"]
    yy, xx = np.mgrid[:CANVAS, :CANVAS]
    far = np.clip((np.hypot(xx - x, yy - y) - 30) / 10, 0, 1)
    over = p[..., 3:] / 255 * far[..., None]
    a[..., :3] = (a[..., :3] * (1 - over) + p[..., :3] * over).round().astype(np.uint8)
    a[..., 3] = np.maximum(a[..., 3], (p[..., 3] * far).astype(np.uint8))
    return a


def swung_arm(f, folder, view, pose):
    """A pose of a figure whose weapon arm hangs free, put together from its standing picture without any painting
    (FIGURES "swing"): the arm turned at the shoulder, hand and weapon turned at the wrist, both under the body, so the
    shoulder plate covers the joint. The weapon stays the same to the pixel (Goldener Stadtwaechter 25.12.2026: painted
    poses changed the halberd in 9 of 10). Angles in degrees: the arm away from hanging, the weapon as the direction of
    its tip (0 left, 90 up, minus 90 down), the whole figure tipped over its feet (plus is to the left)."""
    s = f["swing"]["views"][view]
    raised, tip, lean = f["swing"]["poses"][pose][view]
    own, part = standing(f, folder, view), s | (f["swing"]["views"][s["arm_from"]] if "arm_from" in s else {})
    source = standing(f, folder, s["arm_from"]) if "arm_from" in s else own

    def inside(points):
        m = Image.new("L", (CANVAS, CANVAS), 0)
        ImageDraw.Draw(m).polygon([tuple(q) for q in points], fill=255)
        return np.asarray(m) > 0

    def piece(points):
        a = source.copy()
        a[~inside(points)] = 0
        rgb = a[..., :3].astype(int)            # scraps of the grey green ground between hand, cuff and shaft
        scrap, edge = (rgb[..., 1] >= rgb[..., 0]) & (rgb.max(2) > 70) & (a[..., 3] > 0), a[..., 3] == 0
        for _ in range(24):                     # only from the outside in: the shine of the cuff has the same colour
            edge |= scrap & (np.asarray(Image.fromarray(edge.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(3))) > 0)
        a[scrap & edge] = 0
        from scipy import ndimage
        parts, _ = ndimage.label(a[..., 3] > 0, np.ones((3, 3)))
        a[np.bincount(parts.ravel())[parts] < 60] = 0       # loose bits of outline
        return a
    gone = inside(s["clear"]) if "clear" in s else inside(s["arm"]) | inside(s["weapon"])
    if "cap" in s:                                  # a bare shoulder stays on the body down to this row and covers the joint
        gone[:s["cap"]] = False
    gone |= inside(s["rest"]) if "rest" in s else False                     # the end of the shaft that shows beside the hip
    body = own.copy()
    body[gone] = 0
    whole = body[..., 3] > 60
    whole = Image.fromarray(grown(whole, whole).astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(5))
    body[np.asarray(whole) == 0] = 0
    near = np.asarray(Image.fromarray(gone.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(5))) > 0
    body[..., :3] = np.where((near & (body[..., 3] > 0))[..., None], (body[..., :3] * 0.25).astype(np.uint8), body[..., :3])   # the cut gets an outline
    weapon = Image.fromarray(piece(part["weapon"]), "RGBA")
    (px, py), (qx, qy) = part["shaft"]              # a free stretch of the shaft, from the tip toward the hand: it goes on behind the hand
    length = math.hypot(qx - px, qy - py)
    ux, uy = (qx - px) / length, (qy - py) / length
    yy, xx = np.mgrid[:CANVAS, :CANVAS]
    along, off = (xx - px) * ux + (yy - py) * uy, np.abs((yy - py) * ux - (xx - px) * uy)
    bit = np.asarray(weapon).copy()
    bit[(along < 0) | (along > length) | (off > 13)] = 0
    bit = Image.fromarray(bit, "RGBA").convert("RGBa")
    wx, wy = part["wrist"]
    start, butt = (wx - px) * ux + (wy - py) * uy, Image.new("RGBA", (CANVAS, CANVAS))
    for n in range(1, 12):
        if n * length > start + f["swing"]["butt"]:
            break
        if n * length > start - length:
            butt.alpha_composite(bit.transform(bit.size, Image.AFFINE, (1, 0, -n * length * ux, 0, 1, -n * length * uy), Image.BICUBIC).convert("RGBA"))
    butt.alpha_composite(weapon)
    held = math.degrees(math.atan2(uy, ux))         # where the tip points on the standing picture, over the left horizon
    sx, sy = part["shoulder"]
    to_x, to_y = s.get("shoulder_to", (sx, sy))
    c, d = math.cos(math.radians(raised)), math.sin(math.radians(raised))   # clockwise on the screen: hanging, left, up
    hand = (to_x + (wx - sx) * c - (wy - sy) * d, to_y + (wx - sx) * d + (wy - sy) * c)

    def turned(im, by, centre, to):
        return im.convert("RGBa").rotate(-by, resample=Image.BICUBIC, center=centre, translate=(to[0] - centre[0], to[1] - centre[1])).convert("RGBA")
    out = Image.new("RGBA", (CANVAS, CANVAS))
    out.alpha_composite(turned(butt, tip - held, (wx, wy), hand))
    out.alpha_composite(turned(Image.fromarray(piece(part["arm"]), "RGBA"), raised, (sx, sy), (to_x, to_y)))
    out.alpha_composite(Image.fromarray(body, "RGBA"))
    rows, cols = np.nonzero((own[..., 3] > 60).any(1))[0], np.nonzero(own[int(np.nonzero((own[..., 3] > 60).any(1))[0][-1]) - 20, :, 3] > 60)[0]
    return np.asarray(turned(out, -lean, (feet := ((int(cols[0]) + int(cols[-1])) / 2, int(rows[-1]))), feet)).copy()


def filled(cell, box):
    """A field of a painted sheet back on the canvas, where its window was; the rest is its ground."""
    ground = tuple(int(v) for v in np.median(np.concatenate([np.asarray(cell)[:6].reshape(-1, 3), np.asarray(cell)[-6:].reshape(-1, 3)]), 0))
    whole = Image.new("RGB", (CANVAS, CANVAS), ground)
    whole.paste(cell.resize((box[2] - box[0], box[3] - box[1]), Image.LANCZOS), box[:2])
    return whole


def room(fig, grow, shape=(1, 1)):
    """A window of the canvas round the figure of a placed picture, grow times as large as the figure needs and in
    the shape (width, height) of a field: left, top, right, bottom."""
    box = Image.fromarray(plain_alpha(fig)).getbbox()
    w, h = (box[2] - box[0]) * grow, (box[3] - box[1]) * grow
    k = max(w / shape[0], h / shape[1])
    w, h = min(CANVAS, round(k * shape[0])), min(CANVAS, round(k * shape[1]))
    x = min(max((box[0] + box[2] - w) // 2, 0), CANVAS - w)
    y = min(max(box[3] + round(h * 0.06) - h, 0), CANVAS - h)
    return x, y, x + w, y + h


def plain_alpha(fig):
    a = np.asarray(fig.convert("RGB"), float)
    bg = np.median(np.concatenate([a[:8].reshape(-1, 3), a[-8:].reshape(-1, 3)]), 0)
    return (np.abs(a - bg).max(2) > 14).astype(np.uint8) * 255


def leaned(a, view, degrees):
    """A standing figure thrown back by a hit or falling, computed ("lean:<degrees>" in FIGURES "moves", 90 lies): it
    tips back and gets shorter (seen from the front or from behind it tips less and shrinks more: it falls away from
    us or toward us), then it is set back on its ground, a little further back. The model paints a hit or lying
    figure with other things in its hands, with limbs too many or standing (24.12.2026); the fallen dissolve within a
    third of a second anyway."""
    pic, front = Image.fromarray(a, "RGBA").convert("RGBa"), view in STRAIGHT
    rows, cols = np.nonzero((a[..., 3] > 60).any(1))[0], np.nonzero((a[..., 3] > 60).any(0))[0]
    top, low, middle = int(rows[0]), int(rows[-1]), (int(cols[0]) + int(cols[-1])) // 2
    part = pic.crop((0, top, a.shape[1], low + 1))
    part = part.resize((a.shape[1], round(part.height * (1 - degrees / (180 if front else 240)))), Image.LANCZOS)
    air = 400                                       # room to turn in: what tips below the ground is lifted back onto it
    flat = Image.new("RGBa", (pic.width + 2 * air, pic.height + 2 * air))
    flat.paste(part, (air, air + low + 1 - part.height))
    flat = flat.rotate(-degrees * (0.55 if front else 0.8), Image.BICUBIC, center=(air + middle, air + low))
    there = np.asarray(flat)[..., 3] > 60
    rows, cols = np.nonzero(there.any(1))[0], np.nonzero(there.any(0))[0]
    out = Image.new("RGBa", pic.size)
    out.paste(flat, (middle + round(degrees / 90 * 0.22 * (low - top)) - (int(cols[0]) + int(cols[-1])) // 2, low - int(rows[-1])))
    return np.asarray(out.convert("RGBA"))


def head_size(a, stand):
    """How many times bigger the figure of a painted pose is than its standing picture. The model does not keep the size
    of a figure it moves, but it keeps its head: the head of the standing picture is looked for in the pose at every
    size, the size at which it fits best is the answer. A head that turned with the blow fits nowhere well (below
    0.85, a dark head then fits any dark patch): there the area of the whole figure is compared. That is a rough
    measure: it read 2 to 4 percent large on upright poses and left figures that lean into a blow up to 12 percent
    too big (measured on a sign they carry, 24.12.2026). Where it matters, measure a rigid mark of the figure and give
    the size in gewaehlt.json ("size_<pose>_<view>")."""
    def grey(pic, k):
        im = Image.new("RGB", (pic.shape[1], pic.shape[0]), GROUND)
        im.paste(Image.fromarray(pic, "RGBA"), mask=Image.fromarray(pic[..., 3]))
        return np.asarray(im.convert("L").resize((round(im.width * k), round(im.height * k)), Image.LANCZOS), float)

    rows = np.nonzero((stand[..., 3] > 60).any(1))[0]
    top, low = int(rows[0]), int(rows[0] + (rows[-1] - rows[0]) * 0.24)
    cols = np.nonzero((stand[top:low, :, 3] > 60).any(0))[0]
    head = grey(stand, 0.5)[top // 2:low // 2, int(cols[0]) // 2:int(cols[-1]) // 2 + 1]
    head = head - head.mean()
    h, w = head.shape
    best = (0.0, 1.0)
    for k in np.arange(0.6, 1.6, 0.02):
        im = grey(a, 0.5 / k)
        if im.shape[0] <= h or im.shape[1] <= w:
            continue
        hit = np.fft.irfft2(np.fft.rfft2(im) * np.conj(np.fft.rfft2(head, im.shape)), im.shape)[:im.shape[0] - h + 1, :im.shape[1] - w + 1]
        sums = [np.pad(q, ((1, 0), (1, 0))).cumsum(0).cumsum(1) for q in (im, im ** 2)]
        one, two = (q[h:, w:] - q[:-h, w:] - q[h:, :-w] + q[:-h, :-w] for q in sums)
        fit = float((hit / np.sqrt(np.maximum(two - one ** 2 / (h * w), 40.0 * h * w) * (head ** 2).sum())).max())
        best = max(best, (fit, float(k)))
    if best[0] < 0.85:
        return float(np.sqrt((a[..., 3] > 60).sum() / (stand[..., 3] > 60).sum())), best[0]
    return best[1], best[0]


def fitted(a, stand, size=None, shift=0):
    """A painted pose at the size of its standing picture, on the same ground, its feet where those stand. What lies
    on the ground beside the feet counts as a foot (a hammer after the blow: the figure then stands beside its place);
    shift moves it back, in canvas pixels to the right ("shift_<pose>_<view>" in gewaehlt.json)."""
    k = size or head_size(a, stand)[0]
    pic = Image.fromarray(a, "RGBA").convert("RGBa")
    pic = pic.resize((round(pic.width / k), round(pic.height / k)), Image.LANCZOS)
    there, ground = np.asarray(pic)[..., 3] > 60, stand[..., 3] > 60

    def feet(mask):                                 # the lowest row and the middle of the lowest tenth of the figure
        rows = np.nonzero(mask.any(1))[0]
        cols = np.nonzero(mask[int(rows[-1] - (rows[-1] - rows[0]) * 0.1):].any(0))[0]
        return (int(cols[0]) + int(cols[-1])) // 2, int(rows[-1])
    (x, y), (sx, sy) = feet(there), feet(ground)
    out = Image.new("RGBa", (a.shape[1], a.shape[0]))
    out.paste(pic, (sx - x + shift, sy - y))
    return np.asarray(out.convert("RGBA"))


def computed(f, pose, view):
    return pose in f.get("bend", {}) and (view in f.get("behind", ()) or f"{pose}_{view}" in f.get("bent_too", ()))


# ---- figures on two legs: the walk after laufen.py (one body picture per view, only the legs are painted) ----------
# in parts of the length of the leg (hip to sole); "hip": how far the hip lies above where the legs come out of the cloth
STRAIGHT = ("down", "up")                           # views straight from the front or from behind
LEGS = {"stride": 0.42, "stance": 0.5, "raise": 0.2, "ankle": 0.11, "foot": 0.3, "wide": 0.14, "thick": (0.085, 0.07, 0.085),
        "bob": 0.022, "sway": 0.016, "swing": 0.04, "flutter": 0.0, "hip": 0.3}


def views_of(f):
    return f.get("views", VIEWS)


def opened(mask, size):
    m = Image.fromarray(mask.astype(np.uint8) * 255).filter(ImageFilter.MinFilter(size)).filter(ImageFilter.MaxFilter(size))
    return np.asarray(m) > 0


def grown(seed, within):
    """Everything of within that hangs together with the topmost point of seed. Within touches no border: a thread
    from the upper border down to that point makes it the only thing the flood from the border reaches."""
    ys, xs = np.nonzero(seed & within)
    if not len(ys):
        return within
    y, x = int(ys[0]), int(xs[0])
    thread = within.copy()
    thread[:y + 1, x] = True
    return freistellen.flooded(thread) & within


def plain(path, crop=False):
    """A painted figure cut free on its canvas. The ground is a flat grey with a little green in it, lighter in a ray of
    light and darker in a cast shadow; steel is as grey but has no green, so a blade stays whole (the general cut
    floods through every cool grey and eats it)."""
    im = Image.open(path).convert("RGB")
    a = np.asarray(im, float)
    soft = np.asarray(im.filter(ImageFilter.GaussianBlur(1)), float)
    bg = np.median(np.concatenate([a[:8].reshape(-1, 3), a[-8:].reshape(-1, 3), a[:, :8].reshape(-1, 3), a[:, -8:].reshape(-1, 3)]), 0)
    share = soft.mean(2) / bg.mean()                # how light the ground is here
    green, green_bg = soft[..., 1] - (soft[..., 0] + soft[..., 2]) / 2, bg[1] - (bg[0] + bg[2]) / 2
    tinted = green > 0.45 * share * green_bg if green_bg > 3 else np.ones(green.shape, bool)
    ground = (np.sqrt(((soft - share[..., None] * bg) ** 2).sum(2)) < 11) & (share > SHADE) & (share < 1.3) & tinted
    box = None
    if GLOW:                                        # a grey stone thing with glowing signs: where the signs are
        glow = (a[..., 1] > 150) & (a[..., 2] > 140) & (a[..., 0] < 0.6 * a[..., 1])
        glow = np.asarray(Image.fromarray(glow.astype(np.uint8) * 255).filter(ImageFilter.MedianFilter(3))) > 0
        if glow.sum() > 40:
            ys, xs = np.nonzero(glow)
            box = (int(ys.min()), int(ys.max()) + 1, int(xs.min()), int(xs.max()) + 1)
            # its light sides are the ground in a ray of light for this cut (the raised hammer of the Krokodilbrecher lost
            # its upper sides): round the signs only what is as light as the ground itself is ground
            zone = np.zeros(ground.shape, bool)
            zone[max(box[0] - 70, 0):box[1] + 70, max(box[2] - 70, 0):box[3] + 70] = True
            ground &= ~zone | (np.abs(share - 1) < 0.07)
    gone = freistellen.flooded(ground)
    hole = (np.abs(a - bg).max(2) < 11) & tinted    # closed in between arm and body: only whole areas, no specks
    hole = Image.fromarray(hole.astype(np.uint8) * 255).filter(ImageFilter.MedianFilter(5)).filter(ImageFilter.MinFilter(7)).filter(ImageFilter.MaxFilter(9))
    hole = np.asarray(hole) > 0
    if box:                                         # grey stone is coloured like the ground in places: no holes where its signs glow
        hole[max(box[0] - 12, 0):box[1] + 12, max(box[2] - 12, 0):box[3] + 12] = False
    gone |= hole & ground
    gone |= freistellen.flooded(~gone)              # a ray of light in a corner is no figure: the figure touches no border
    middle = np.zeros(gone.shape, bool)             # nor is what does not hang together with the thick middle of the picture
    middle[gone.shape[0] // 4:gone.shape[0] * 17 // 20, gone.shape[1] // 4:gone.shape[1] * 3 // 4] = True
    gone |= ~grown(opened(~gone, 15) & middle, ~gone)
    alpha = Image.fromarray(np.where(gone, 0, 255).astype(np.uint8)).filter(ImageFilter.MinFilter(3))
    out = im.convert("RGBA")
    out.putalpha(alpha)
    return out.crop(alpha.getbbox()) if crop else np.asarray(out)


def cut_of(f, path):
    """The figure of a painted picture, cut free and cropped."""
    return plain(path, crop=True) if f.get("cut") == "plain" else freistellen.cut(path)


def rumpf(figure, folder, seeds):
    """The order for the bodies without legs: all views on one sheet. Only where the legs were is read from it (legs_of),
    so a small picture of every view is enough."""
    f, refs = FIGURES[figure], folder / "vorlagen"
    views = [v for v in views_of(f) if painted(folder, f"stand_{v}")]
    cols = 3 if len(views) > 2 else len(views)
    rows = (len(views) - 1) // cols + 1
    w, h = CANVAS // cols, CANVAS // rows
    page, boxes = Image.new("RGB", (CANVAS, CANVAS), GROUND), {}
    for i, view in enumerate(views):
        fig = placed(cut_of(f, taken(folder, f"stand_{view}")), f.get("width"), f.get("height"))
        fig.save(refs / f"stand_{view}.png")
        boxes[view] = room(fig, 1.12, (w, h))
        page.paste(fig.crop(boxes[view]).resize((w, h), Image.LANCZOS), (i % cols * w, i // cols * h))
    page.save(refs / "rumpf_blatt.png")
    (refs / "rumpf_blatt.json").write_text(json.dumps({"cols": cols, "cell": [w, h], "views": boxes}))
    order(folder, "rumpf.json", [{
        "name": f"rumpf_{seed}", "seed": seed, "refs": [str(refs / "rumpf_blatt.png")],
        "prompt": f"This sheet shows the same {f['kind']} {len(views)} times, seen from {len(views)} sides. Edit the sheet: remove "
                  f"{f['legs'].get('which', 'both legs')} of every {f['kind']} completely: "
                  f"{f['legs'].get('parts', 'the thighs, the knees, the shins and the feet')} are gone, nothing of them is left, where "
                  "they were is only the plain flat background. Everything else stays exactly as it is, at the same place and "
                  f"the same size: {f['legs']['keep']}. Every {f['kind']} hangs in the air"
                  + (f" and ends below its {f['legs']['hem']}" if "hem" in f["legs"] else "") +
                  ". Plain flat grey green background, no ground, no cast shadow, no text."} for seed in seeds])


def erased(f, view):
    """The shapes cut out of the body of a view by hand (FIGURES "legs" "erase": boxes left, top, right, bottom, or
    outlines, in canvas pixels) as one mask, None without any."""
    shapes = f["legs"].get("erase", {}).get(view, ())
    mask = Image.new("L", (CANVAS, CANVAS), 0)
    for points in shapes:
        if len(points) == 4 and not isinstance(points[0], (tuple, list)):
            points = [(points[0], points[1]), (points[2], points[1]), (points[2], points[3]), (points[0], points[3])]
        ImageDraw.Draw(mask).polygon([tuple(q) for q in points], fill=255)
    return mask if shapes else None


def legs_of(f, folder, view):
    """Where the legs of a standing picture are: what the painted body without legs lacks and what reaches down to the
    soles. Returns the body without legs (the standing picture itself, so nothing of it is painted twice), the middle
    of the hips and the row of the soles."""
    refs = folder / "vorlagen"
    stand = standing(f, folder, view).copy()
    sheet = json.loads((refs / "rumpf_blatt.json").read_text())
    i, (w, h) = list(sheet["views"]).index(view), sheet["cell"]
    x, y = i % sheet["cols"] * w, i // sheet["cols"] * h
    picks = json.loads((folder / "gewaehlt.json").read_text()) if (folder / "gewaehlt.json").exists() else {}
    page = folder / (picks[f"rumpf_{view}"] + ".png") if f"rumpf_{view}" in picks else taken(folder, "rumpf")   # a sheet for one view only
    filled(Image.open(page).convert("RGB").crop((x, y, x + w, y + h)), sheet["views"][view]).save(refs / f"rumpf_{view}.png")
    body = plain(refs / f"rumpf_{view}.png")
    soft = [np.asarray(Image.open(path).convert("RGB").filter(ImageFilter.GaussianBlur(2)), float)
            for path in (refs / f"stand_{view}.png", refs / f"rumpf_{view}.png")]
    changed = np.abs(soft[0] - soft[1]).max(2) > 34        # a cloth the cut took for ground is still painted there
    gone = opened((stand[..., 3] > 200) & (body[..., 3] < 60) & changed, 11)
    rows = np.nonzero(gone.sum(1) > 8)[0]
    low = int(rows[-1])
    reach = gone[:low - (low - int(rows[0])) * 2 // 5 + 1]           # only what reaches down to the shins is a leg
    legs = np.zeros_like(gone)
    legs[:len(reach)] = freistellen.flooded(reach)                  # the figure touches no other border of the canvas
    legs[len(reach):] = gone[len(reach):]
    if "crawl" in f["legs"]:                        # legs on both sides of a low body: the far ones do not reach down
        legs = gone
    rows = np.nonzero(legs.sum(1) > 8)[0]
    top, low = int(rows[0]), int(rows[-1])
    xs = np.nonzero(legs if "crawl" in f["legs"] else legs[top + (low - top) // 4:top + (low - top) * 11 // 20])[1]
    wide = np.asarray(Image.fromarray(legs.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(9))) > 0
    stand[..., 3] = np.where(wide, 0, stand[..., 3])
    there = stand[..., 3] > 60                      # crumbs of the legs that are left hang together with nothing
    whole = Image.fromarray((grown(there, there)).astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(5))
    stand[..., 3] = np.where(np.asarray(whole) > 0, stand[..., 3], 0)
    mask = erased(f, view)                          # what the painted body kept of a leg: a thread, a knee cap
    if mask:
        soft = np.asarray(mask.filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.GaussianBlur(3)), float) / 255
        stand[..., 3] = (stand[..., 3] * (1 - soft)).astype(np.uint8)       # a soft rim: a sharp box shows as a block in the walk
    return stand, ((int(xs.min()) + int(xs.max())) / 2, top), low


def crawl_legs(w, view, n):
    """The sketch of legs that sprawl (scorpion, lizard): pairs along the body, each from the body out to a knee and
    down to a foot on the ground; neighbours step in turn, so half of the feet always stand. Measures in canvas pixels
    (FIGURES "legs" "crawl"): pairs (where along the body, ahead of its middle), wide (half the body), reach (of a
    foot beyond the body), high (of the root above the ground), knee (above the root), stride, lift, thick, fan (how
    much further apart the feet stand than the roots)."""
    c, paint = w["crawl"], w["paint"]
    fx, fy = laufen.FORWARD[view]
    lx, ly = -fy, fx
    hx, hy = w["hips"][view]                        # the middle of the body on the ground
    mx, my, _ = laufen.body_shift(w, view, n)

    def at(ahead, side, up):
        return hx + mx * 0.6 + ahead * fx + side * lx, hy + (ahead * fy + side * ly) * laufen.FLAT - up
    legs, duty = [], c.get("duty", 0.6)
    for i, along in enumerate(c["pairs"]):
        for side in (-1, 1):
            p = (n / laufen.STEPS + (0.5 if (i + (side > 0)) % 2 else 0.0)) % 1.0
            if p < duty:
                step, up = c["stride"] * (0.5 - p / duty), 0.0
            else:
                t = (p - duty) / (1 - duty)
                step, up = c["stride"] * (laufen.smooth(t) - 0.5), c["lift"] * np.sin(np.pi * t)
            root = (along, side * c["wide"], c["high"])
            foot = (along * c.get("fan", 1.3) + step, side * (c["wide"] + c["reach"]), up)
            knee = ((root[0] + foot[0]) / 2, side * (c["wide"] + c["reach"] * 0.5), c["high"] + c["knee"])
            legs.append((root[0] * fy + root[1] * ly, at(*root), at(*knee), at(*foot)))
    sk = laufen.Sketch()
    upper, lower = c["thick"]
    for _, root, knee, foot in sorted(legs, key=lambda q: q[0]):
        sk.limb(root, knee, upper, upper * 0.85, *paint["upper"])
        sk.limb(knee, foot, lower, lower * 0.5, *paint["lower"])
        sk.limb(knee, (knee[0] + 1, knee[1] + 1), upper * 0.95, upper * 0.95, *paint["upper"])
    return sk.done()


def crawl_of(figure, folder):
    """The measures of the walk of a figure that crawls: the middle of its body on the ground of every view is where
    its feet stand round in the standing picture."""
    f = FIGURES[figure]
    c, out = f["legs"]["crawl"], folder / "laufen"
    out.mkdir(exist_ok=True)
    hips = {}
    for view in views_of(f):
        body, (x, top), low = legs_of(f, folder, view)
        Image.fromarray(body, "RGBA").save(out / f"{view}_rumpf.png")
        fx, fy = laufen.FORWARD[view]
        far = max(abs(a * c.get("fan", 1.3) * fy) + (c["wide"] + c["reach"]) * abs(fx) for a in c["pairs"]) * laufen.FLAT
        hips[view] = f["legs"].get("hips", {}).get(view, (round(x), round(low - far)))
    laufen.GROUND = FEET
    w = {"hips": hips, "lift": {}, "tuck": {}, "seeds": {}, "skin": "paint", "paint": f["legs"]["paint"], "legs": f["legs"]["text"],
         "crawl": c, "draw": crawl_legs, "bob": c.get("bob", 3), "sway": c.get("sway", 2), "swing": 0, "flutter": 0, "stride": c["stride"]}
    laufen.WALKS[figure] = w
    return w, out


def plate_tone(a):
    """The colour of the lower legs of a standing picture (the fifth above the feet) for laufen.toned, and the band of
    rows it was taken from, counted up from the sole. None for legs without warm browns."""
    rows = np.nonzero((a[..., 3] > 60).any(1))[0]
    above = (int((rows[-1] - rows[0]) * 0.21), int((rows[-1] - rows[0]) * 0.09))
    tone = laufen.tone_of(a, above)
    return (tone, above) if tone else None


def walk_of(figure, folder):
    """The measures of the walk for laufen.py, taken from the pictures; a figure may set its own (FIGURES "legs")."""
    f = FIGURES[figure]
    if "crawl" in f["legs"]:
        return crawl_of(figure, folder)
    own, out = LEGS | {k: v for k, v in f["legs"].items() if k in LEGS}, folder / "laufen"
    out.mkdir(exist_ok=True)
    hips, lengths, starts = {}, [], {}
    for view in views_of(f):
        body, (x, top), low = legs_of(f, folder, view)
        Image.fromarray(body, "RGBA").save(out / f"{view}_rumpf.png")
        length = (low - top) * (1 + own["hip"])
        starts[view] = top - 40                     # legs show from where they come out of the cloth, never beside the belt
        hips[view] = f["legs"].get("hips", {}).get(view, (round(x), round(low - length)))
        lengths.append(low - hips[view][1])
    leg = float(np.mean(lengths))
    laufen.GROUND = FEET
    w = {"hips": hips, "lift": {}, "tuck": {}, "seeds": {}, "skin": "paint", "paint": f["legs"]["paint"], "legs": f["legs"]["text"],
         # where the standing picture stands: the painter sets feet that point at the viewer far lower (42 canvas pixels
         # on the Schakalwache), together() moves the legs up under the hem by what the walk came out too long
         "ground": {view: laufen.sole(Image.fromarray(standing(f, folder, view), "RGBA")) for view in views_of(f)},
         # the colour of the standing legs: painted legs that came out redder, yellower or darker are drawn to it (toned)
         # "tone": False for none, a number for how much lighter the legs may get at most (laufen.toned)
         "tone": {view: plate_tone(standing(f, folder, view)) for view in views_of(f)} if f["legs"].get("tone", True) else {},
         "warm": f["legs"].get("warm"),             # (hue, saturation) for skin that came out grey (laufen.warmed)
         "tone_most": None if isinstance(f["legs"].get("tone", True), bool) else f["legs"]["tone"],
         "gaps": f["legs"].get("gaps", False),      # ground closed in between leg and tail goes too (laufen.without_gaps)
         "from": starts if f["legs"].get("gaps") else {},
         "stray": f["legs"].get("stray", {}), "trim": f["legs"].get("trim", {}), "smooth": f["legs"].get("smooth", {}), "behind": f["legs"].get("behind", {}),   # laufen.mended
         "zone": f["legs"].get("zone", 55),         # how far round the sketch painted legs show (laufen.shown_legs)
         "cut": {view: np.asarray(erased(f, view).filter(ImageFilter.MaxFilter(31))) > 0 for view in views_of(f) if erased(f, view)},
         "ankle": own["ankle"] * leg, "foot": own["foot"] * leg, "wide": own["wide"] * leg, "stride": own["stride"] * leg,
         "stance": own["stance"], "raise_": own["raise"] * leg, "bob": own["bob"] * leg, "sway": own["sway"] * leg,
         "swing": own["swing"] * leg, "flutter": own["flutter"] * leg, "thick": tuple(t * leg for t in own["thick"])}
    w["thigh"] = w["shin"] = (leg - w["ankle"]) / 2 * 1.03
    laufen.WALKS[figure] = w
    return w, out


def window(out, view, pictures=None):
    """The square part of the canvas a sheet of steps shows of a view: the figure in all its steps with some air, so it
    is painted as large as the sheet allows. Written when the sketches are drawn, read when the sheets are cut."""
    path = out / "skizzen" / f"fenster_{view}.json"
    if pictures is None:
        return json.loads(path.read_text())
    there = np.zeros((CANVAS, CANVAS), bool)
    for im in pictures:
        there |= np.asarray(im.getchannel("A")) > 20
    ys, xs = np.nonzero(there)
    side = min(CANVAS, max(xs.max() - xs.min(), ys.max() - ys.min()) + 72)
    x = int(min(max((xs.min() + xs.max() - side) // 2, 0), CANVAS - side))
    y = int(min(max(ys.max() + 36 - side, 0), CANVAS - side))
    path.write_text(json.dumps([x, y, int(side)]))
    return x, y, int(side)


def per(view):
    """Steps of the walk on one sheet. Straight from the front and from behind only the upper row of a sheet comes out
    (four sheets of five had a broken lower row: fur bodies, a third leg, a foot kicked aside), so such a sheet shows two
    steps, each twice. Never four steps mirrored instead: what the shield hid of a leg is not painted (24.12.2026)."""
    return 2 if view in STRAIGHT else 4


STEPPING = {    # seen from the front the painter sets both feet wide apart on the ground
    "down": "All four walk toward the viewer with the legs close together under the body, never spread wide: one leg stands, "
            "the other leg is lifted with its knee toward the viewer, its foot hangs in the air below its knee, much higher "
            "in the picture than the standing foot. Both feet point toward the viewer and look short. ",
    "up": "All four walk away from the viewer with the legs close together under the body, never spread wide: one leg stands, "
          "the other leg is lifted, its foot hangs in the air and shows its sole. Every standing leg ends in a paw seen "
          "from behind: its heel is on the ground under the shin, the toes point away from the viewer. ",
}


def beine(figure, folder, views, seed):
    """Orders for the legs: steps of a view on one sheet (per), each the body over a sketch of its legs."""
    f = FIGURES[figure]
    w, out = walk_of(figure, folder)
    (out / "skizzen").mkdir(exist_ok=True)
    jobs, half = [], CANVAS // 2
    for view in views or [v for v in views_of(f) if v not in f["legs"].get("own", ())]:
        top = laufen.body(out, view)
        steps = []
        for n in range(laufen.STEPS):
            img = laufen.draw_legs(w, view, n)
            img.alpha_composite(laufen.moved(top, w, view, n))
            steps.append(img)
        x, y, side = window(out, view, steps)
        for sheet in range(laufen.STEPS // per(view)):
            page = Image.new("RGB", (CANVAS, CANVAS), laufen.BACKGROUND)
            for i in range(4):
                img = Image.new("RGBA", (CANVAS, CANVAS), laufen.BACKGROUND + (255,))
                img.alpha_composite(steps[sheet * per(view) + i % per(view)])
                page.paste(img.convert("RGB").crop((x, y, x + side, y + side)).resize((half, half), Image.LANCZOS), (i % 2 * half, i // 2 * half))
            page.save(out / "skizzen" / f"bogen_{view}_{sheet}.png")
            jobs.append({"name": f"beine_{view}_{sheet}_{seed}", "seed": seed, "match": True, "refs": [str(out / "skizzen" / f"bogen_{view}_{sheet}.png")],
                         "prompt": f"This sheet shows the same {f['kind']} four times, in four steps of its walk. The legs of all "
                                   f"four are only rough sketches. Paint them finished: {f['legs'].get('behind_text', w['legs']) if view.startswith('up') else w['legs']}. All four have these same legs. "
                                   f"{f['legs'].get('step', STEPPING).get(view, STEPPING.get(view, ''))}The legs get the same hand "
                                   "painted shading, the same thin dark outlines and the same light from the upper left as the "
                                   "rest of the figure. Keep the position, the bend, the length and the direction of each leg and "
                                   f"each foot exactly as in its sketch. Every figure has exactly {f['legs'].get('count', 'two')} legs. Change nothing else: the "
                                   "bodies above, the cloth, the arms, the weapons stay exactly as they are, same place, same size, "
                                   "same flat background, no ground, no cast shadow."})
    order(folder, "beine.json" if not views else f"beine_{seed}.json", jobs)


def own_steps(f, w, out, folder, view):
    """The walk of a view from the legs of its standing picture (FIGURES "legs" "own": views whose legs the painter does
    not paint). Each leg is one piece of the standing picture. The foot that stands lowest stays where the standing
    picture has it; the other one is ahead or in the air and its leg slides up under the body by that much, which is how
    a lifted leg looks from behind. The body goes over the legs and moves as in every other view."""
    stand = standing(f, folder, view)
    top = laufen.body(out, view)
    legs = stand.copy()
    legs[..., 3] = np.where(np.asarray(top.getchannel("A")) > 60, 0, stand[..., 3])
    inside = Image.fromarray(((stand[..., 3] > 60) * 255).astype(np.uint8))
    parts, rest = [], legs[..., 3] > 60
    while rest.any():                               # what hangs together, largest first: the two legs, then crumbs
        parts.append(grown(rest, rest))
        rest &= ~parts[-1]
    parts.sort(key=lambda m: -int(m.sum()))
    middle = [float(np.nonzero(m)[1].mean()) for m in parts[:2]]
    if len(parts) < 2 or parts[1].sum() < 400:
        sys.exit(f"{view}: die Beine des Standbilds haengen zusammen, kein eigener Gang moeglich")
    pieces = []
    for side in (-1, 1):                             # as laufen.draw_legs: seen from behind the right leg is at the right
        part = legs.copy()
        part[..., 3] = np.where(parts[middle.index(min(middle) if side < 0 else max(middle))], part[..., 3], 0)
        piece = Image.fromarray(part, "RGBA")
        under = Image.new("RGBA", piece.size)        # the leg goes on upward under the body, shown only inside the figure:
        for up in (24, 16, 8):                       # nothing opens between leg and cloth when the body rises
            under.alpha_composite(ImageChops.offset(piece, 0, -up))
        under.putalpha(ImageChops.darker(under.getchannel("A"), inside))
        under.alpha_composite(piece)
        pieces.append((side, under))
    still = legs.copy()                             # crumbs at the edge of the body belong to neither leg and stay
    still[..., 3] = np.where(parts[0] | parts[1], 0, still[..., 3])
    still = Image.fromarray(still, "RGBA")
    span = w["ground"][view] - w["hips"][view][1]   # from the hip to the sole
    for n in range(laufen.STEPS):
        rise = {}
        for side, _ in pieces:
            p = (n / laufen.STEPS + (0.5 if side > 0 else 0.0)) % 1.0
            _, _, ankle, _ = laufen.leg(w, p, span)
            rise[side] = (ankle[1] - w["ankle"]) * 0.8 + ankle[0] / w["stride"] * 0.07 * span
        low = min(rise.values())
        img = still.copy()
        for side, piece in sorted(pieces, key=lambda q: -rise[q[0]]):      # the leg ahead is behind the other one
            img.alpha_composite(ImageChops.offset(piece, 0, -round(rise[side] - low)))
        img.alpha_composite(laufen.moved(laufen.swung(top, w, view, n), w, view, n))
        img.save(out / f"walk_{view}_{n}.png")


def laufbilder(figure, folder, views):
    """The painted sheets cut into their steps, then body and legs put together (laufen.py): laufen/walk_<view>_<n>.png."""
    f = FIGURES[figure]
    w, out = walk_of(figure, folder)
    views, half = views or views_of(f), CANVAS // 2
    for view in [v for v in views if v in f["legs"].get("own", ())]:
        own_steps(f, w, out, folder, view)
    views = [v for v in views if v not in f["legs"].get("own", ())]
    for view in views:
        x, y, side = window(out, view)
        picks = json.loads((folder / "gewaehlt.json").read_text()) if (folder / "gewaehlt.json").exists() else {}
        for sheet in range(laufen.STEPS // per(view)):
            for i in range(per(view)):              # a step may come from another sheet: "<sheet>.<place>": "<file>:<place there>"
                name, _, at = picks.get(f"beine_{view}_{sheet}.{i}", "").partition(":")
                at = int(at or i)
                page = Image.open(folder / (name + ".png") if name else taken(folder, f"beine_{view}_{sheet}")).convert("RGB")
                whole = filled(page.crop((at % 2 * half, at // 2 * half, at % 2 * half + half, at // 2 * half + half)), (x, y, x + side, y + side))
                whole.save(out / f"{view}_{sheet * per(view) + i}_beine.png")
    if views:
        laufen.together(figure, out, views)


def free(path):
    """A painted picture cut free on its canvas. Two things the cut for figures on legs gets wrong here are put right:
    ground closed in by the body (the floor inside a ring, in the open or in the shadow) goes, and specks it took out
    of pale plates because they are grey like the background come back."""
    raw = np.asarray(Image.open(path).convert("RGB"), float)
    a = np.asarray(freistellen.cut(path, crop=False)).copy()
    bg = np.median(np.concatenate([raw[:8].reshape(-1, 3), raw[-8:].reshape(-1, 3)]), 0)
    gone = a[..., 3] == 0
    inside = ~freistellen.flooded(gone)
    share = raw.mean(2) / bg.mean()                                         # how dark the ground is here
    green, green_bg = raw[..., 1] - (raw[..., 0] + raw[..., 2]) / 2, bg[1] - (bg[0] + bg[2]) / 2
    ground = (np.sqrt(((raw - share[..., None] * bg) ** 2).sum(2)) < 9) & (share > 0.45) & (share < 1.1) & (green > 0.4 * share * green_bg)
    ground = Image.fromarray((inside & (gone | ground)).astype(np.uint8) * 255)
    wide = ground.filter(ImageFilter.MinFilter(15)).filter(ImageFilter.MaxFilter(21))   # only areas, no specks
    hole = (np.asarray(wide) > 0) & (np.asarray(ground) > 0)
    hole = np.asarray(Image.fromarray(hole.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(3))) > 0
    a[..., 3] = np.where(hole, 0, np.where(inside, 255, a[..., 3]))
    return a


def base_of(a):
    """The row where the part that sways begins: the upper edge of what lies broad on the ground."""
    solid = a[..., 3] > 60
    rows = np.nonzero(solid.any(1))[0]
    wide = np.array([np.ptp(np.nonzero(solid[y])[0]) for y in rows])
    return int(rows[np.argmax(wide > 0.6 * wide.max())]), int(rows[0])


def swayed(a, base, top, dx):
    """The picture with everything above base leaning dx canvas pixels at its top: every row is pushed a little
    further than the one below it, so the foot of the neck stays where it is."""
    out = a.copy()
    for y in range(top, base):
        out[y] = np.roll(a[y], round(dx * ((base - y) / (base - top)) ** 1.5), 0)
    return out


AHEAD_X = {"down": 0.0, "down_left": -0.7, "left": -1.0, "up_left": -1.0, "up": 0.0}    # where ahead is in the picture


def bent(a, base, view, ahead, side, height):
    """The standing picture with its neck higher or lower and leaning: a pose of a view that shows no face."""
    top = int(np.nonzero((a[..., 3] > 60).any(1))[0][0])
    part = Image.fromarray(a[top:base], "RGBA").convert("RGBa")
    part = np.asarray(part.resize((part.width, round((base - top) * height)), Image.LANCZOS).convert("RGBA"))
    out = a.copy()
    out[:base] = 0
    out[base - len(part):base] = part
    return swayed(out, base, base - len(part), (ahead * AHEAD_X[view] + side) * ZOOM)


HEAD = 0.3      # share of the raised part that is the head and keeps its height when the neck gives way


def sunk(a, base, height, side):
    """The standing picture with its neck given way: the head keeps its size and comes down onto the ring, leaning
    side pixels of the game to the right. Turning the neck over instead tears it off the ring it stands in."""
    top = int(np.nonzero((a[..., 3] > 60).any(1))[0][0])
    head = round((base - top) * HEAD)
    neck = Image.fromarray(a[top + head:base], "RGBA").convert("RGBa")
    neck = np.asarray(neck.resize((neck.width, max(round((base - top) * height) - head, 8)), Image.LANCZOS).convert("RGBA"))
    out = a.copy()
    out[:base] = 0
    out[base - len(neck):base] = neck
    out[base - len(neck) - head:base - len(neck)] = a[top:top + head]
    return swayed(out, base, base - len(neck) - head, side * ZOOM)


def small(a, light=None):
    """At the size of the game; its foot is at (CANVAS / 2, FEET) / ZOOM. light: the mean brightness it is brought to,
    so no picture of a movement is darker than the next."""
    pic = Image.fromarray(a, "RGBA").convert("RGBa").resize((CANVAS // ZOOM, CANVAS // ZOOM), Image.LANCZOS).convert("RGBA")
    if light:
        s = np.asarray(pic).astype(float)
        mean = (s[..., :3][s[..., 3] > 200] @ (0.299, 0.587, 0.114)).mean()
        s[..., :3] = (s[..., :3] * min(max(light / mean, 0.85), 1.18)).clip(0, 255)
        pic = Image.fromarray(s.round().astype(np.uint8), "RGBA")
    return pic


def cut_all(figure, folder):
    """Every picture of the atlas in its order: (key of the row, number, picture at the size of the game)."""
    if FIGURES[figure].get("limbs"):                # its limbs are moved out of the standing pictures (glieder.py)
        import glieder
        import vierbeiner
        return (vierbeiner if FIGURES[figure]["limbs"] == "beast" else glieder).cut_all(figure, folder)
    f, refs, out = FIGURES[figure], folder / "vorlagen", []
    views, cut = views_of(f), plain if f.get("cut") == "plain" else free
    stand = {view: standing(f, folder, view) if f.get("cut") == "plain" else cut(refs / f"stand_{view}.png") for view in views}
    side = stand["left" if "left" in stand else views[0]]
    light = (side[..., :3][side[..., 3] > 200] @ (0.299, 0.587, 0.114)).mean()
    sizes = json.loads((folder / "gewaehlt.json").read_text()) if (folder / "gewaehlt.json").exists() else {}

    def pose_of(pose, view):
        base, _ = base_of(stand[view])
        if pose == "stand":
            return stand[view]
        if computed(f, pose, view):
            return bent(stand[view], base, view, *f["bend"][pose])
        if pose.startswith("lean:"):
            return leaned(stand[view], view, float(pose[5:]))
        if pose == "windup":
            return wound(f, folder, view)
        if pose in f.get("swing", {}).get("poses", {}):
            return swung_arm(f, folder, view, pose)
        a = cut(taken(folder, f"{pose}_{view}"))
        if f.get("cut") != "plain":
            return a
        return fitted(a, stand[view], sizes.get(f"size_{pose}_{view}"), sizes.get(f"shift_{pose}_{view}", 0))

    for action in ACTIONS:
        move = f["moves"][action]
        for view in views:
            base, _ = base_of(stand[view])
            if move == "legs":                      # the body over painted legs (laufbilder)
                out += [(f"{action}_{view}", n, small(np.asarray(Image.open(folder / "laufen" / f"walk_{view}_{n}.png").convert("RGBA")), light))
                        for n in range(laufen.STEPS)]
            elif isinstance(move, dict):
                out += [(f"{action}_{view}", n, small(sunk(stand[view], base, *step), light)) for n, step in enumerate(move["sink"])]
            elif isinstance(move, tuple):
                pose, count, far = move
                a = pose_of(pose, view)
                top = int(np.nonzero((a[..., 3] > 60).any(1))[0][0])
                out += [(f"{action}_{view}", n, small(swayed(a, base, top, far * ZOOM * np.sin(2 * np.pi * n / count)), light))
                        for n in range(count)]
            else:
                out += [(f"{action}_{view}", n, small(pose_of(pose, view), light)) for n, pose in enumerate(move)]
    return out


def blatt(figure, folder):
    pics, side, views = cut_all(figure, folder), CANVAS // ZOOM, views_of(FIGURES[figure])
    per_view = len(pics) // len(views)
    sheet = Image.new("RGB", (per_view * side, len(views) * side), GROUND)
    draw, column = ImageDraw.Draw(sheet), {}
    for key, n, pic in pics:
        view = next(v for v in sorted(views, key=len, reverse=True) if key.endswith("_" + v))
        x, y = column.get(view, 0) * side, views.index(view) * side
        column[view] = column.get(view, 0) + 1
        sheet.paste(pic, (x, y), pic)
        draw.line((x + side // 2 - 5, y + FEET // ZOOM, x + side // 2 + 5, y + FEET // ZOOM), fill=(255, 60, 60))
        draw.text((x + 3, y + 3), f"{key} {n}", fill="white")
    sheet.save(folder / "blatt.png")
    print(folder / "blatt.png", sheet.size)


def graded(pic, power, rich):
    """A finished picture deeper in colour (FIGURES "grade"): its value to a power (over 1 is darker, outlines and lights
    stay where they are), its saturation times rich."""
    a = np.asarray(pic.convert("RGBA")).astype(float)
    value = a[..., :3].max(2, keepdims=True)
    deep = 255 * (value / 255) ** power
    a[..., :3] = np.clip(deep - (value - a[..., :3]) * deep / np.maximum(value, 1) * rich, 0, 255)
    return Image.fromarray(a.round().astype(np.uint8), "RGBA")


def atlas(figure, folder):
    f, pics = FIGURES[figure], cut_all(figure, folder)
    if "grade" in f:
        pics = [(key, n, graded(p, *f["grade"])) for key, n, p in pics]
    anims = {}
    for i, (key, n, _) in enumerate(pics):
        anims.setdefault(key, [i, 0])[1] += 1
    boxes = [p.getchannel("A").point(lambda v: 255 if v > 6 else 0).getbbox() for _, _, p in pics]
    ox, oy, edge = CANVAS // 2 // ZOOM, FEET // ZOOM, 2
    box = (min(ox - 1, *(b[0] for b in boxes)) - edge, min(b[1] for b in boxes) - edge,
           max(ox + 1, *(b[2] for b in boxes)) + edge, max(oy, *(b[3] for b in boxes)) + edge)
    box = (max(box[0], 0), max(box[1], 0), min(box[2], CANVAS // ZOOM), min(box[3], CANVAS // ZOOM))
    w, h = box[2] - box[0], box[3] - box[1]
    cols = min(len(pics), 4096 // w)
    whole = Image.new("RGBA", (cols * w, ((len(pics) - 1) // cols + 1) * h))
    for i, (_, _, p) in enumerate(pics):
        whole.paste(p.crop(box), (i % cols * w, i // cols * h))
    home = art_paths.ENEMIES_PAINTED
    whole.save(home / f"{f['atlas']}.png")
    meta = {"cell": [w, h], "origin": [ox - box[0], oy - box[1]], "cols": cols, "rows": (len(pics) - 1) // cols + 1, "anims": anims}
    (home / f"{f['atlas']}.json").write_text(json.dumps(meta), encoding="utf-8")
    print(f["atlas"], len(pics), "Bilder zu", w, "x", h, "Atlas", whole.size)


def main():
    global ZOOM, GLOW, SHADE, FEET
    todo, figure, folder = sys.argv[1], sys.argv[2], Path(sys.argv[3])
    ZOOM = FIGURES[figure].get("zoom", ZOOM)        # a big figure is painted at fewer canvas pixels per image pixel
    FEET = FIGURES[figure].get("feet", FEET)
    GLOW = FIGURES[figure].get("glow", False)
    SHADE = FIGURES[figure].get("shade", SHADE)
    folder.mkdir(parents=True, exist_ok=True)
    rest = sys.argv[4:]
    if todo == "stand":
        stand(figure, folder, [int(s) for s in rest] or [11, 22])
    elif todo == "fix":
        fix(figure, folder, [int(s) for s in rest] or [1])
    elif todo == "rumpf":
        rumpf(figure, folder, [int(s) for s in rest] or [11])
    elif todo == "beine":
        beine(figure, folder, rest[:-1], int(rest[-1]) if rest else 11)
    elif todo == "laufbilder":
        laufbilder(figure, folder, rest)
    elif todo == "posen":
        posen(figure, folder, rest[:-1], int(rest[-1]) if rest else 11)
    elif todo == "ausholen":
        ausholen(figure, folder, rest[:-1], int(rest[-1]) if rest else 11)
    elif todo == "blatt":
        blatt(figure, folder)
    elif todo == "atlas":
        atlas(figure, folder)


if __name__ == "__main__":
    sys.modules["wesen"] = sys.modules["__main__"]     # glieder.py uses this module as it is set up here
    main()
