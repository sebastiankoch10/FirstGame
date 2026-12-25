class_name MapGen
extends RefCounted
## The generated map of a run (w3_gen of the GameMaker version, K73, user 17.12.2026: "Karten pro Run aus
## Bausatzteilen", about three times the area of a floor plan, with paths; stages). All numbers are the template's.
## A map is 3 x 3 zones of Z units:
## - The zones form a maze: a random spanning tree from the start zone (bottom row) plus two extra links (loops). Every
##   link is an opening in the wall between two zones, with a frame of the kit.
## - The boss zone (top row) carries the boss place of the floor plan: hall, the piece in front of it and a margin,
##   copied with every placement, wall, gate, light and the ground under them. Its openings meet the gates of the hall.
## - Paths run from every opening to the middle of its zone; clearings off the paths take the places of the run
##   (Places), two arenas, two wave circles and the way down to the next stage (MapEvents).
## - Walls that run north-south are high, those that run east-west stay low (the camera looks north over them).
## The same seed, stage and world give the same map. Pieces a kit lacks are left out.
## build() returns the stage of the level in the form of the stage file of a world (the picture builds it alike) with
## "map" (the floor plan in world units, WorldMap.from_data) and "gen" (paths, events, the way down, places, ground).

const Z := 2304.0
const SIZE := 6912.0
const DOOR := 380.0
const PATH := 170.0
const RIM := 176.0
const ARENA_R := 470.0
const LIGHT_KINDS := ["licht_feuer", "licht_kerze", "licht_laterne", "licht_koralle", "licht_bluete", "licht_pflanze"]

## Look of the generated parts per world (w3g_style): pieces of the walls, openings, clutter, lights, events; channels
## of the ground map (0 red, 1 green, 2 blue). Scales are [min, max]; weights are relative.
const STYLE := {
	"wald": {"wall": "trees", "wall_hi": "wurzelrand_hoch", "wall_lo": "wurzelrand_niedrig", "frame": "wurzelbogen", "frame_s": [1.39, 1, 1.1], "post": "",
		"trees": [["eiche", -114.7, 1], ["eiche_b", -123.8, 1], ["eiche_c", -108, 1], ["ahorn", -110.8, 1], ["ahorn_b", -123.8, 1], ["kiefer_a", -84, 1], ["kiefer_b", -87, .6], ["urbaum", -111, .5], ["urbaum_b", -122.4, .5]],
		"tree_n": 40, "groves": 6,
		"solids": [["fels", 3, .7, 1.2], ["stehender_stein", .6, .8, 1.1], ["saeule_bruch_klein", .6, .8, 1.1], ["saeule_bruch_mittel", .3, .8, 1], ["waechter_gefallen", .06, .9, 1], ["mauer_zerbrochen_a", .15, .8, 1]], "solid_n": 12,
		"plants": [["farn_gross", 4, .6, .9], ["farn", 2, .8, 1.1], ["farn_klein", 2, .8, 1.1], ["krautbueschel", 2, .8, 1.2], ["ufergras", 1, .8, 1.1], ["mondpilze", .4, .8, 1.1], ["mondblueten", .15, .8, 1]], "plant_n": 110,
		"decals": [["laubhaufen_a", 3, .7, 1.1], ["laubhaufen_b", 3, .7, 1.1], ["laubhaufen_c", 2, .7, 1.1], ["moosfeld_a", 3, .8, 1.3], ["moosfeld_b", 2, .8, 1.2], ["erdfleck", 3, .8, 1.3], ["wurzeldecal_a", 2, .8, 1.1], ["wurzeldecal_b", .5, .8, 1], ["pfuetze", 1.5, .8, 1.2]], "decal_n": 80,
		"pathdecals": [["plattenreste_a", 3, .8, 1.1], ["plattenreste_b", 2, .8, 1.1], ["plattenreste_c", 2, .8, 1.1], ["trittsteine", .5, .9, 1.1]],
		"lamp": "laternenpfeiler", "lamp_gap": 820, "fire": "feuerschale", "tiles": [],
		"ring_hi": "wurzelrand_hoch", "ring_lo": "wurzelrand_niedrig", "ring_s": [.85, .65, .96], "closure": "verschluss_a", "closure_s": "verschluss_sued", "door_post": "stehender_stein", "stone": "stehender_stein", "stone_s": 1.1, "portal": "wurzelbogen", "seal": "",
		"path_ch": 2, "patches": [[0, 24, 180, 420, .9], [1, 20, 140, 360, .8]],
		# rolling hills and a ravine with a glowing brook across the map, trunks lie over it as bridges (heights in units)
		"relief": {"kind": "hills", "amp": 66.0, "wave": 1250.0, "ravine_depth": 262.0, "ravine_half": 176.0}, "bridge": "stammbruecke",
		"roles": {"hohler_stamm": "ueberhang", "kronendach_a": "ueberhang", "kronendach_b": "ueberhang", "kronendach_c": "ueberhang", "riesenpilz_a": "ueberhang", "waechter_gefallen": "ueberhang"}},
	# three terraces that rise to the hall in the north; walls under glazed tiles, a cistern under the floor (MapTemple)
	"tempel": {"wall": "tempelmauer_a", "wall_sy": 1.0, "wall_lo": "bruestung", "wall_lo_sy": 1.6, "frame": "tempeltor", "frame_s": [1, 1, 1], "post": "mauerpfeiler", "post_s": [1, 1, 1],
		"terrace": true, "relief": {"kind": "steps", "step": 110.0},
		"trees": [["ahorn_b", -123.8, 1]], "tree_n": 9, "groves": 1,
		"solids": [["saeule_bruch", 3, .8, 1.1], ["statue_bruch", 1, .9, 1.1], ["torwaechter", .6, .9, 1], ["hofmauer_bruch", 1, .9, 1.1], ["glimmbecken", .4, .9, 1], ["saeule_vordergrund", .5, .9, 1]], "solid_n": 13,
		"plants": [["wurzelbruch", 1, .8, 1.1], ["kerzengruppe", .5, .9, 1.1], ["grasbueschel_a", 5, .8, 1.3], ["grasbueschel_b", 5, .8, 1.3]], "plant_n": 52,
		"decals": [["decal_laub", 3, .6, 1], ["decal_moos", 3, .6, 1], ["decal_riss", 3, .6, 1], ["decal_wurzeln", 2, .6, 1], ["truemmer", 3, .5, .9], ["laubhaufen_a", 1, .7, 1], ["laubhaufen_b", 2, .7, 1]], "decal_n": 60,
		"pathdecals": [["decal_riss", 1, .6, .9], ["laubhaufen_a", 1, .6, .9]],
		"lamp": "steinlaterne", "lamp_s": [1, 1, 1], "lamp_gap": 620, "fire": "feuerschale_gross", "tiles": [],
		"ring_hi": "hofmauer", "ring_lo": "bruestung", "ring_s": [1, 1, 1], "closure": "verschluss_a", "closure_s": "verschluss_sued", "door_post": "saeule_ganz", "stone": "saeule_bruch", "stone_s": 1, "portal": "hoftor", "seal": "bodensiegel",
		"path_ch": 0, "patches": [[1, 20, 160, 380, .9], [2, 16, 120, 300, .8]],
		"roles": {"tempeltor": "ueberhang", "wandelgang": "ueberhang", "mauerpfeiler": "ueberhang", "glockenhaus": "ueberhang", "vogelbrunnen": "", "zisternengitter": "", "grasbueschel_a": "", "grasbueschel_b": ""}},
	# a ring of islands round a lagoon, stone causeways between them, the drowned city under clear water (MapIsles)
	"schrein": {"wall": "isles", "wall_gap": 330.0, "wall_lo": "bruestung", "frame": "steg", "frame_s": [1, 1, 1], "post": "",
		"relief": {"kind": "isles"},
		"trees": [], "tree_n": 0, "groves": 0,
		"solids": [["korallenbaum_a", 3, .8, 1.1], ["korallenbaum_b", 3, .8, 1.1], ["fels_gross", 1.5, .6, 1], ["saeule_bruch", 1.5, .8, 1.1], ["saeule_bruch_hoch", 1.2, .8, 1.1], ["saeulen_trommel", 1, .9, 1.2], ["waechterstatue", .3, .9, 1], ["mauer_bruch_a", .8, .9, 1], ["mauer_bruch_b", .8, .9, 1]], "solid_n": 15,
		"solid_r": {"korallenbaum_a": 34.0, "korallenbaum_b": 30.0, "mauer_bruch_a": 90.0, "mauer_bruch_b": 90.0},
		"plants": [["koralle_klein", 2, .8, 1.1], ["koralle_mittel", 1.5, .8, 1.1], ["bluete_klein", 2, .8, 1.1], ["bluete_mittel", 1, .8, 1.1], ["schilfgruppe", 2, .6, .9], ["strandgras", 5, .8, 1.3]], "plant_n": 48,
		"decals": [["decal_algen", 2, .8, 1.2], ["decal_moos", 3, .8, 1.2], ["decal_muscheln", 2, .8, 1.1], ["decal_riss", 1, .8, 1.1], ["geroell", 2, .8, 1.1], ["kiesel", 2, .8, 1.1], ["muscheln", 2, .8, 1.1]], "decal_n": 40,
		"pathdecals": [],
		"lamp": "muschellaterne", "lamp_s": [1, 1, 1], "lamp_gap": 760, "fire": "feuerschale", "tiles": [],
		"ring_hi": "mauer_4", "ring_lo": "bruestung", "ring_s": [1, 1, 1], "closure": "tor_fluegel", "closure_s": "tor_fluegel", "door_post": "saeule", "stone": "saeule_bruch_hoch", "stone_s": 1, "portal": "bogen", "seal": "bodenornament",
		"path_ch": 0, "patches": [[1, 17, 260, 560, 1.7], [2, 12, 140, 320, 1.1]],
		"roles": {"korallenbaum_a": "ueberhang", "korallenbaum_b": "ueberhang", "rundtempel": "ueberhang", "lampenturm": "ueberhang", "grosstempel": "", "steinhand": "", "steg": "", "seerosen": "", "uferplatten": ""}},
	# courts on a ridge over a sea of clouds, three rows one above the other, roofed bridges between them (MapRidge)
	"nebelgrat": {"ridge": true, "relief": {"kind": "ridge"}, "wall": "mauer_4m", "wall_sy": 1.6, "wall_lo": "wehrmauer", "wall_lo_sy": 2.0, "rim": "ringmauer", "frame": "gratbruecke", "arch": "d5_tuerbogen", "frame_s": [1.18, 1, 1], "post": "pfeiler", "post_s": [.9, .9, 1],
		"roles": {"gratbruecke": "ueberhang", "wehrgang": "ueberhang", "rosenfenster": "ueberhang", "koenigsthron": "ueberhang", "leuchtfeuer": "ueberhang", "a1_windbirken": "ueberhang"},
		"trees": [], "tree_n": 0, "groves": 0,
		"solids": [["a1_windbirken", 3, .9, 1.1], ["a3_ziehbrunnen", .3, 1, 1], ["a4_traenke", .4, 1, 1], ["a8_trockengestell", .4, 1, 1], ["a9_regenfaesser", .6, 1, 1], ["b1_speerstaender", .4, 1, 1], ["b2_waffenbank", .4, 1, 1],
			["b3_ruestung", .3, 1, 1], ["b4_uebungspuppe", .5, 1, 1], ["b8_bogenstaender", .3, 1, 1], ["b9_seilwinde", .2, 1, 1], ["d1_karren", .5, 1, 1], ["d2_holzstapel", .6, 1, 1], ["d4_seilrollen", .4, 1, 1], ["a5_feuerkorb", .5, 1, 1]], "solid_n": 14,
		"plants": [["grasbueschel", 1, .9, 1.3]], "plant_n": 70,
		"decals": [["decal_laub", 2, .7, 1], ["decal_moos", 3, .7, 1], ["decal_risse", 3, .7, 1], ["decal_russ", 1, .7, 1], ["decal_splitt", 2, .7, 1], ["decal_stroh", 1.5, .7, 1]], "decal_n": 45,
		"pathdecals": [["decal_splitt", 1, .6, .9]],
		"lamp": "laternenpfahl", "lamp_s": [1, 1, 1], "lamp_gap": 800, "fire": "feuerschale_hof", "tiles": [],
		"ring_hi": "mauer_4m", "ring_lo": "wehrmauer", "ring_s": [1, 1, 1], "closure": "fallgitter", "closure_s": "fallgitter_sued", "door_post": "pfeiler", "stone": "pfeiler", "stone_s": .7, "portal": "d5_tuerbogen", "seal": "",
		"path_ch": 0, "patches": [[1, 16, 160, 380, .8], [2, 10, 140, 320, .7]]},
	# the golden city in the crack of the desert: no walls between the zones but clefts with bridges (_chasm), courts open
	# to the depth, the tip of the pyramid over the middle; houses face the camera and thin out round her
	"goldstadt": {"wall": "chasm", "wall_lo": "bruestung_4m", "frame": "bruecke", "frame_s": [1, 1.1, 1], "post": "",
		"trees": [], "tree_n": 0, "groves": 0,
		"solids": [["haus_klein", 2, 1, 1], ["haus_breit", 1.5, 1, 1], ["haus_hoch", 1, 1, 1], ["haus_kuppel", .8, 1, 1], ["saeule", 1.5, .9, 1.1], ["saeule_bruch", 2, .8, 1.1], ["obelisk", .6, .8, 1],
			["schakalstatue", .5, .9, 1], ["statuenkopf", .5, .8, 1.1], ["marktstand", 1.2, 1, 1], ["kruege", 1.5, .9, 1.2], ["ruinenmauer", 1.2, .9, 1.1], ["saeule_liegend", .6, .9, 1], ["feuerbecken", .5, 1, 1],
			["palme_1", 2.4, .9, 1.1], ["palme_2", 2.4, .9, 1.1]], "solid_n": 26,
		"solid_r": {"palme_1": 46.0, "palme_2": 46.0},
		"plants": [["truemmer", 3, .8, 1.3], ["scherben", 2, .8, 1.2]], "plant_n": 24,
		"decals": [["sandwehe", 5, .8, 1.5], ["bodenriss", 1.2, .7, 1.1], ["zeichen_1", .2, .8, 1], ["zeichen_2", .2, .8, 1], ["zeichen_3", .2, .8, 1], ["zeichen_4", .2, .8, 1]], "decal_n": 40,
		"pathdecals": [["bodenriss", 1, .7, 1.1], ["sandwehe", 1, .7, 1.2]],
		"lamp": "stadtlaterne", "lamp_s": [1, 1, 1], "lamp_gap": 800, "fire": "feuerbecken", "tiles": [],
		"ring_hi": "mauer_4m", "ring_lo": "bruestung_4m", "ring_s": [1, 1, 1], "closure": "torplatte", "closure_s": "torschwelle", "door_post": "pfeiler", "stone": "saeule_bruch", "stone_s": .8,
		"portal": "sonnentor", "portal_s": .62, "seal": "bodensonne",
		"front": ["haus_klein", "haus_breit", "haus_hoch", "haus_kuppel", "marktstand"],
		"roles": {"pyramidenspitze": "ueberhang", "haus_klein": "ueberhang", "haus_breit": "ueberhang", "haus_hoch": "ueberhang", "haus_kuppel": "ueberhang", "obelisk": "ueberhang", "saeule": "ueberhang", "schakalstatue": "ueberhang", "palme_1": "ueberhang", "palme_2": "ueberhang",
			"sonnentor": "ueberhang", "mauer_4m": "ueberhang", "pfeiler": "ueberhang", "statuenkopf": "ueberhang", "schwebesteine": "ueberhang"},
		"path_ch": 1, "rim_ch": 0, "patches": [[0, 14, 160, 420, .9]]},
	# the desert of glass (MapGlass): breakers of glass between the zones, every zone with a subject of its own, holes
	# with molten glass. Its ground map: red sand, green smooth clear glass (the ways), blue thin glass over the ember
	"glaswueste": {"wall": "waves", "wall_th": 128.0, "wall_lo_th": 64.0, "wall_gap": 200.0, "frame": "wellentor", "frame_v": "wellentor_seite", "frame_s": [1, 1, 1], "post": "",
		"trees": [["blitzbaum_a", -91.2, 1.2], ["blitzbaum_b", -91.2, 1], ["blitzbaum_c", -91.2, 1]], "tree_n": 0, "groves": 0,
		"solids": [["stachel_3", 1, .8, 1.1]], "solid_n": 10,
		"solid_r": {"blitzbaum_a_stamm": 26.0, "blitzbaum_b_stamm": 26.0, "blitzbaum_c_stamm": 26.0, "stachel_1": 44.0, "stachel_2": 62.0, "stachel_3": 50.0, "blitzfaenger": 44.0, "blitzfaenger_liegend": 62.0, "duene_glas": 104.0,
			"scholle_1": 70.0, "scholle_2": 70.0},
		"plants": [["splitter_1", 1, .8, 1.3], ["splitter_2", 1, .8, 1.3], ["splitter_3", 1, .8, 1.3]], "plant_n": 60,
		"decals": [["einschlag", 1, .8, 1.2]], "decal_n": 3, "pathdecals": [],
		"lamp": "blitzlaterne", "lamp_s": [1, 1, 1], "lamp_gap": 820, "fire": "glutschale", "tiles": [],
		"ring_hi": "kranz_hoch", "ring_lo": "kranz_flach", "ring_s": [1, 1, .8], "ring_turn": 180.0, "closure": "glaswand", "closure_s": "glasschwelle", "door_post": "torstachel", "stone": "kristalle_1", "stone_s": 1.1,
		"portal": "blitztor", "portal_hw": 126.0, "seal": "",
		"front": ["turm_geschmolzen", "ruine_bogen", "ruine_mauer_1", "ruine_mauer_2"],
		"roles": {"welle_1": "ueberhang", "welle_2": "ueberhang", "welle_3": "ueberhang", "stachelreihe_hoch": "ueberhang", "stachel_1": "ueberhang", "stachel_2": "ueberhang", "wellentor": "ueberhang", "wellentor_seite": "ueberhang", "kranz_hoch": "ueberhang",
			"turm_geschmolzen": "ueberhang", "ruine_bogen": "ueberhang", "saeule_dunkel": "ueberhang", "blitzfaenger": "ueberhang", "blitztor": "ueberhang", "torstachel": "ueberhang", "grosser_blitzbaum_stamm": "ueberhang"},
		"path_ch": 1, "rim_ch": 0, "patches": [[2, 2, 160, 340, .45], [1, 2, 240, 460, 1.0]]},
}
const DEEP := 10000.0              # a placement this far down does not follow the height of the ground: it lies that much less deep under 0
const KEPT := ["chasm", "waves"]   # walls of the worlds with obstacles so close that every one is checked to leave the ways open
const CH := 144.0                 # the golden city: half the width of a cleft (3 m; its bank is the ledge round the boss place)
const VOID_IN := 136.0            # its ground ends this far inside the north, west and east edge of the map
const VOID_OUT := 624.0           # and goes on this far outside it: the other bank of the crack in the desert
const GORGE := 178.0                # the ravine of the forest: half the width that blocks feet
const OPEN_WAY := 165.0           # golden city: from the middle of a way to an opening of the ground
# its windows in the floor: one walks on glass over the depth (piece, weight, half its width and half its depth)
const PANES := [["bodenfenster_rund", 3.0, 149.0, 149.0], ["bodenfenster_lang", 2.0, 101.0, 197.0], ["bodenfenster_lang", 2.0, 197.0, 101.0], ["bodenfenster_stern", 1.5, 101.0, 101.0]]
const PANE_GAP := 560.0           # units of a way between two of them
const OPEN_MAX := 34              # and how many cells of 4 x 4 m of a zone may be open

var key := ""
var seed_value := 1
var stage := 1
var rng := 1
var info := {}                    # the kit: piece -> {size [x, y, z], solid, marks}
var st := {}                      # STYLE of the world
var place: Array = []             # [name, x, y, z (up negative), rot, sx, sy, sz]
var lights: Array = []            # [light kind, x, y, height]
var paint: Array = []             # patches of the ground map: [channel, x, y, r, strength]
var paths: Array = []             # [x0, y0, x1, y1, width, in the boss zone]
var clear: Array = []             # clearings: [x, y, r]
var sites: Array = []             # the spots of the places of the run: [x, y]
var events: Array = []            # {kind arena|wave, x, y, r, door, dx, dy, half}
var portal: Array = []            # [x, y] of the way down, empty if none fits
var circles: Array = []           # [x, y, r, height]: islands that block feet
var boxes: Array = []             # [x0, y0, x1, y1, height, low]
var solids: Array = []            # [x, y, r]: what clutter keeps off
var links := {}
var src := [0.0, 0.0, 0.0, 0.0]   # the boss block in the floor plan
var dx := 0.0                     # and how far it moves
var dy := 0.0
var block := [0.0, 0.0, 0.0, 0.0]
var bc := 0
var sc := 0
var hubs: Array = []
var doors: Array = []
var voids: Array = []             # [x0, y0, x1, y1]: no ground there, the depth of the golden city lies open
var vistas: Array = []
var wonders: Array = []            # the further landmarks of a world: [name, x, y]            # [x, y, r]: where the camera stands back when no fight is on (Vista): landmarks, edges
var panes: Array = []             # the same under the windows of its floor: one walks over them
var pits: Array = []              # [x, y, r]: holes with molten glass in the desert of glass, no ground there either
var themes: Array = []            # per zone the style of its clutter (MapGlass); empty: the style of the world
var foot := PackedByteArray()     # its cells of the way of the horde (Nav.block): 1 where no foot stands; empty in other worlds
var ravines: Array = []            # [x0, y0, x1, y1]: the lines of the ravine of the forest (MapRelief)
var gorge := {}                    # the pieces of the zone lines it runs along: "v<line>_<row>", "h<line>_<column>"
var stairs: Array = []             # [x, y, half width, length]: flights that lead up to the next terrace
var bays: Array = []              # [x, y, r]: water that eats into the islands of the sunken temple (MapIsles)
var isles: Array = []             # and islets in it
var laid: Array = []              # windows and mosaics of its floor as boxes, clutter keeps off them

func _rand() -> float:
	rng = (rng * 48271) % 2147483647
	return float(rng) / 2147483647.0

func _range(a: float, b: float) -> float:
	return a + (b - a) * _rand()

func _pick(a: Array):
	return a[mini(a.size() - 1, int(floorf(_rand() * a.size())))]

## Weighted pick from [[name, weight, scale min, scale max], ...].
func _wpick(a: Array) -> Array:
	var s := 0.0
	for e in a:
		s += float(e[1])
	var r := _rand() * s
	for e in a:
		r -= float(e[1])
		if r <= 0.0:
			return e
	return a[a.size() - 1]

func _link(a: int, b: int) -> void:
	links["%d_%d" % [mini(a, b), maxi(a, b)]] = true

func _linked(a: int, b: int) -> bool:
	return links.has("%d_%d" % [mini(a, b), maxi(a, b)])

## A placement (w3g_add): rotation as in the kit (the x axis of the piece points along rot), scale per axis, origin over
## the floor (up is negative). Its lights come from the markers of the piece. false when the kit has no such piece.
func _add(name: String, x: float, y: float, rot: float = 0.0, sx: float = 1.0, z: float = 0.0, sy = null, sz = null) -> bool:
	if not info.has(name):
		return false
	var fy: float = sx if sy == null else float(sy)
	var fz: float = sx if sz == null else float(sz)
	place.append([name, x, y, z, rot, sx, fy, fz])
	var marks: Array = info[name].get("marks", [])
	if not marks.is_empty():
		var c := cos(deg_to_rad(rot))
		var s := sin(deg_to_rad(rot))
		for m in marks:
			var lx := x + float(m[2]) * sx * c + float(m[3]) * fy * s
			var ly := y - float(m[2]) * sx * s + float(m[3]) * fy * c
			lights.append([int(m[0]), lx, ly, float(m[4]) * fz - z, x, y])   # it hangs on its piece: the height of the ground there
	return true

func _size(name: String) -> Array:
	return info[name]["size"] if info.has(name) else [0.0, 0.0, 0.0]

func _solid_r(name: String) -> float:
	var own: Dictionary = st.get("solid_r", {})      # a palm blocks with its planter, not with its crown
	if own.has(name):
		return float(own[name])
	return float(info[name].get("solid", 0.0)) if info.has(name) else 0.0

func _circle(x: float, y: float, r: float, h: float) -> void:
	if r > 0.0:
		circles.append([x, y, r, h])

static func seg_dist(px: float, py: float, x0: float, y0: float, x1: float, y1: float) -> float:
	var vx := x1 - x0
	var vy := y1 - y0
	var l2 := vx * vx + vy * vy
	var t := 0.0 if l2 <= 0.0 else clampf(((px - x0) * vx + (py - y0) * vy) / l2, 0.0, 1.0)
	return U.pdist(px, py, x0 + vx * t, y0 + vy * t)

## Distance from a point to the nearest path (its middle line).
func pdist(x: float, y: float) -> float:
	var best := 100000.0
	for e in paths:
		best = minf(best, seg_dist(x, y, e[0], e[1], e[2], e[3]))
	return best

## Is a spot of radius r free of clearings, the boss block and the rim (and, with path, of the paths)?
func _spot_ok(x: float, y: float, r: float, path: bool = true) -> bool:
	var m := RIM + r + 20.0
	if x < m or y < m or x > SIZE - m or y > SIZE - m:
		return false
	if x > block[0] - 60.0 - r and x < block[2] + 60.0 + r and y > block[1] - 60.0 - r and y < block[3] + 60.0 + r:
		return false
	for c in clear:
		if U.pdist(x, y, c[0], c[1]) < c[2] + r:
			return false
	if in_ravine(x, y, GORGE + r):
		return false
	if st["wall"] == "isles" and MapIsles.shore(self, x, y) < r * 0.75 + 40.0:
		return false
	if st.has("ridge") and MapRidge.land(self, x, y) < r * 0.75 + 50.0:
		return false
	if not voids.is_empty():                        # the depth of the golden city
		var vm := clampf(r, 60.0, 150.0) + 20.0     # a place of the run may stand near the edge
		for v in voids:
			if x > v[0] - vm and x < v[2] + vm and y > v[1] - vm and y < v[3] + vm:
				return false
	var pm := maxf(r, 40.0)
	for v in laid:
		if x > v[0] - pm and x < v[2] + pm and y > v[1] - pm and y < v[3] + pm:
			return false
	if path and pdist(x, y) < PATH * 0.5 + r + 24.0:
		return false
	return true

## Does the ravine lie within d of the point?
func in_ravine(x: float, y: float, d: float) -> bool:
	for e in ravines:
		if x > e[0] - d and x < e[2] + d and y > e[1] - d and y < e[3] + d:
			return true
	return false

## Near a wall line of the zones (they keep their own pieces)?
static func near_wall(x: float, y: float, d: float) -> bool:
	var fx := fposmod(x, Z)
	var fy := fposmod(y, Z)
	return minf(fx, Z - fx) < d or minf(fy, Z - fy) < d

## The cells of the way of the horde (Nav: 64 units, a foot of 24) that a box [x0, y0, x1, y1] or a circle [x, y, r] closes.
func _foot_cells(e: Array) -> PackedInt32Array:
	var n := int(ceilf(SIZE / Nav.CELL))
	var round := e.size() == 3
	var x0: float = e[0] - e[2] if round else e[0]
	var y0: float = e[1] - e[2] if round else e[1]
	var x1: float = e[0] + e[2] if round else e[2]
	var y1: float = e[1] + e[2] if round else e[3]
	var out := PackedInt32Array()
	for cy in range(maxi(0, int((y0 - 24.0) / Nav.CELL)), mini(n - 1, int((y1 + 24.0) / Nav.CELL)) + 1):
		for cx in range(maxi(0, int((x0 - 24.0) / Nav.CELL)), mini(n - 1, int((x1 + 24.0) / Nav.CELL)) + 1):
			var px := (cx + 0.5) * Nav.CELL
			var py := (cy + 0.5) * Nav.CELL
			var d: float = U.pdist(px, py, e[0], e[1]) - e[2] if round else U.pdist(px, py, clampf(px, x0, x1), clampf(py, y0, y1))
			if d < 24.0:
				out.append(cy * n + cx)
	return out

## Between openings, clefts and houses the golden city has narrow walks: whatever is set there must leave them open. True
## (and the shapes are entered) if the free cells round them still join within a few steps.
func _keeps_ways(shapes: Array) -> bool:
	if not st["wall"] in KEPT:
		return true
	var n := int(ceilf(SIZE / Nav.CELL))
	if foot.is_empty():
		foot.resize(n * n)
		for b in boxes:
			for k in _foot_cells([b[0], b[1], b[2], b[3]]):
				foot[k] = 1
		for c in circles:
			for k in _foot_cells([c[0], c[1], c[2]]):
				foot[k] = 1
	var new := {}
	for e in shapes:
		for k in _foot_cells(e):
			if foot[k] == 0:
				new[k] = true
	if new.is_empty():
		return true
	var edge := {}                                  # the free cells beside them
	var lo := Vector2i(n, n)
	var hi := Vector2i(0, 0)
	for k in new:
		var c := Vector2i(int(k) % n, int(k) / n)
		lo = lo.min(c)
		hi = hi.max(c)
		for d in [1, -1, n, -n]:
			var j: int = k + d
			if j >= 0 and j < n * n and foot[j] == 0 and not new.has(j):
				edge[j] = true
	lo -= Vector2i(5, 5)
	hi += Vector2i(5, 5)
	if not edge.is_empty():
		var q: Array = [edge.keys()[0]]
		var seen := {q[0]: true}
		var i := 0
		while i < q.size():
			var k: int = q[i]
			i += 1
			for d in [1, -1, n, -n]:
				var j: int = k + d
				if j < 0 or j >= n * n or seen.has(j) or foot[j] == 1 or new.has(j):
					continue
				var cx := j % n
				var cy := j / n
				if cx < lo.x or cx > hi.x or cy < lo.y or cy > hi.y:
					continue
				seen[j] = true
				q.append(j)
		for j in edge:
			if not seen.has(j):
				return false
	for k in new:
		foot[k] = 1
	return true

## Ground nobody reaches from the start (a corner behind the ring of an arena) is closed, so no enemy comes in there.
## The desert of glass closes its slots too: ground between two feet that is too narrow for the way of the horde but wide
## enough to stand in (a breaker close to a line of breakers).
func _close_pockets(sx: float, sy: float) -> void:
	var n := int(ceilf(SIZE / Nav.CELL))
	var out := PackedByteArray()                    # 1: the middle of the cell lies outside the ground of the level
	out.resize(n * n)
	for k in n * n:
		var x := (k % n + 0.5) * Nav.CELL
		var y := (k / n + 0.5) * Nav.CELL
		if x < RIM + 24.0 or y < RIM + 24.0 or x > SIZE - RIM - 24.0 or y > SIZE - RIM - 24.0:
			out[k] = 1
	var q: Array = [int(sy / Nav.CELL) * n + int(sx / Nav.CELL)]
	var seen := {q[0]: true}
	var i := 0
	while i < q.size():
		var k: int = q[i]
		i += 1
		for d in [1, -1, n, -n]:
			var j: int = k + d
			if j >= 0 and j < n * n and foot[j] == 0 and out[j] == 0 and not seen.has(j):
				seen[j] = true
				q.append(j)
	for k in n * n:
		var x := (k % n + 0.5) * Nav.CELL
		var y := (k / n + 0.5) * Nav.CELL
		if foot[k] == 0 and out[k] == 0 and not seen.has(k) and not _in_block(x, y, 40.0):
			boxes.append([x - 32.0, y - 32.0, x + 32.0, y + 32.0, 60.0, 1])
	if st["wall"] != "waves":
		return
	const F := 16.0                                 # a fine grid of what stands: a foot of 12 always holds one of its points
	var m := int(ceilf(SIZE / F))
	var full := PackedByteArray()
	full.resize(m * m)
	for b in boxes:
		for cy in range(maxi(0, int(ceilf(b[1] / F - 0.5))), mini(m - 1, int(floorf(b[3] / F - 0.5))) + 1):
			for cx in range(maxi(0, int(ceilf(b[0] / F - 0.5))), mini(m - 1, int(floorf(b[2] / F - 0.5))) + 1):
				full[cy * m + cx] = 1
	for c in circles:
		for cy in range(maxi(0, int((c[1] - c[2]) / F)), mini(m - 1, int((c[1] + c[2]) / F)) + 1):
			for cx in range(maxi(0, int((c[0] - c[2]) / F)), mini(m - 1, int((c[0] + c[2]) / F)) + 1):
				if U.pdist((cx + 0.5) * F, (cy + 0.5) * F, c[0], c[1]) < c[2]:
					full[cy * m + cx] = 1
	var per := int(Nav.CELL / F)
	for k in n * n:
		if foot[k] == 0 or out[k] == 1:
			continue
		var cx := k % n
		var cy := k / n
		var near := false
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				if cx + dx >= 0 and cx + dx < n and cy + dy >= 0 and cy + dy < n and seen.has((cy + dy) * n + cx + dx):
					near = true
		if near or _in_block((cx + 0.5) * Nav.CELL, (cy + 0.5) * Nav.CELL, 40.0):
			continue
		var open := false
		for fy in per:
			for fx in per:
				if full[(cy * per + fy) * m + cx * per + fx] == 0:
					open = true
		if open:
			boxes.append([cx * Nav.CELL, cy * Nav.CELL, (cx + 1) * Nav.CELL, (cy + 1) * Nav.CELL, 60.0, 1])

func _solid_ok(x: float, y: float, r: float) -> bool:
	for e in solids:
		if absf(e[0] - x) < e[2] + r and U.pdist(x, y, e[0], e[1]) < e[2] + r:
			return false
	return true

## The stage of a generated map of the world of base (its stage data and its floor plan, WorldMap).
static func build(base: WorldMap, seed_in: int, stage_in: int) -> Dictionary:
	var g := MapGen.new()
	return g._build(base, seed_in, stage_in)

func _build(base: WorldMap, seed_in: int, stage_in: int) -> Dictionary:
	var bd: Dictionary = base.data
	key = base.world
	seed_value = seed_in
	stage = stage_in
	info = bd.get("kit", {})
	st = STYLE.get(key, STYLE["schrein"])
	rng = maxi(1, (seed_value + stage * 7919 + key.length() * 104729) % 2147483646)
	for i in 3:
		_rand()
	# ---- zones and the maze
	bc = int(floorf(_rand() * 3.0))
	sc = int(floorf(_rand() * 3.0))
	var ring: bool = st["wall"] == "isles"          # no maze: a ring round the lagoon, which is no zone to walk in
	var lake := MapIsles.LAGOON if ring else -1
	var seen: Array[bool] = []
	seen.resize(9)
	seen.fill(false)
	var stack: Array[int] = [6 + sc]
	seen[6 + sc] = true
	if ring:
		MapIsles.links(self)
		stack.clear()
	elif st.has("ridge"):
		MapRidge.links(self)
		stack.clear()
	while not stack.is_empty():
		var z: int = stack[stack.size() - 1]
		var c := z % 3
		var nb: Array = []
		if c > 0 and not seen[z - 1]:
			nb.append(z - 1)
		if c < 2 and not seen[z + 1]:
			nb.append(z + 1)
		if z >= 3 and not seen[z - 3]:
			nb.append(z - 3)
		if z < 6 and not seen[z + 3]:
			nb.append(z + 3)
		if nb.is_empty():
			stack.pop_back()
			continue
		var n: int = _pick(nb)
		seen[n] = true
		_link(z, n)
		stack.append(n)
	var added := 0
	var t := 0
	while t < 60 and added < 2 and not ring and not st.has("ridge"):
		t += 1
		var z := int(floorf(_rand() * 9.0))
		var right := _rand() < 0.5
		var n := ((z + 1) if z % 3 < 2 else -1) if right else ((z + 3) if z < 6 else -1)
		if n < 0 or _linked(z, n):
			continue
		_link(z, n)
		added += 1
	# ---- the boss block: hall, the piece before it and a margin, from the floor plan into the boss zone
	var a := [base.hall.position.x, base.hall.position.y, base.hall.end.x, base.hall.end.y]
	var hf := base.front.size != Vector2.ZERO
	var m := minf(300.0, (Z - 40.0 - (a[2] - a[0])) * 0.5)
	var sx0 := maxf(0.0, a[0] - m)
	var sx1 := minf(4096.0, a[2] + m)
	var sy0 := 0.0 if hf else maxf(0.0, a[1] - m)
	var sy1 := minf(4096.0, a[3] + (240.0 if hf else m))
	dx = float(U.gm_round(bc * Z + Z * 0.5 - (a[0] + a[2]) * 0.5))
	dy = 0.0 if hf else float(U.gm_round(maxf(RIM + 20.0, (Z - (sy1 - sy0)) * 0.5) - sy0))
	src = [sx0, sy0, sx1, sy1]
	block = [sx0 + dx, sy0 + dy, sx1 + dx, sy1 + dy]
	boxes = [[0.0, 0.0, SIZE, RIM, 240.0, 0], [0.0, SIZE - RIM, SIZE, SIZE, 72.0, 1], [0.0, RIM, RIM, SIZE - RIM, 192.0, 0], [SIZE - RIM, RIM, SIZE, SIZE - RIM, 192.0, 0]]
	for e in base.boxes:
		var b0: float = e[0] - e[2]
		var b1: float = e[1] - e[3]
		var b2: float = e[0] + e[2]
		var b3: float = e[1] + e[3]
		if b2 <= sx0 or b0 >= sx1 or b3 <= sy0 or b1 >= sy1:
			continue
		boxes.append([maxf(b0, sx0) + dx, maxf(b1, sy0) + dy, minf(b2, sx1) + dx, minf(b3, sy1) + dy, 192.0, 0])
	for i in base.plan_circles:
		var e: Array = base.circles[i]
		if e[0] >= sx0 and e[0] <= sx1 and e[1] >= sy0 and e[1] <= sy1:
			circles.append([e[0] + dx, e[1] + dy, e[2], 192.0])
	var gw := [] as Array
	var ge := [] as Array
	var gs := [] as Array
	for i in base.gates.size():
		var q := [base.gates[i][0] + dx, base.gates[i][1] + dy]
		match base.gate_side[i]:
			0: gw = q
			1: ge = q
			3: gs = q
	if st.has("bridge"):
		_plan_ravine()
	# ---- openings between the zones and the walls
	hubs.resize(9)
	var opens: Array = []
	for z in 9:
		opens.append([])
		var zc := z % 3
		var zr := z / 3
		var hx := zc * Z + Z * 0.5 + _range(-300.0, 300.0)
		var hy := zr * Z + Z * 0.5 + _range(-280.0, 280.0)
		hubs[z] = [hx, hy]
	var bz := bc
	hubs[bz] = null
	if ring:
		hubs[lake] = null
	for r in 3:
		for c in 3:
			var z := r * 3 + c
			if c < 2:                                    # the line between z and its east neighbour
				var lx := (c + 1) * Z
				var y0 := RIM if r == 0 else r * Z
				var y1 := SIZE - RIM if r == 2 else (r + 1) * Z
				var gaps: Array = []
				if _linked(z, z + 1):
					var oy := 0.0
					if z == bz and not ge.is_empty():
						oy = ge[1]
					elif z + 1 == bz and not gw.is_empty():
						oy = gw[1]
					else:
						oy = r * Z + Z * 0.5 + _range(-480.0, 480.0)
					oy = clampf(oy, y0 + DOOR, y1 - DOOR)
					gaps.append([oy - DOOR * 0.5, oy + DOOR * 0.5])
					opens[z].append([lx, oy, 1, 0])
					opens[z + 1].append([lx, oy, -1, 0])
					doors.append([lx, oy, true])
				_wall(lx, y0, lx, y1, gaps, false)
			if r < 2:                                    # the line between z and its south neighbour
				var ly := (r + 1) * Z
				var x0 := RIM if c == 0 else c * Z
				var x1 := SIZE - RIM if c == 2 else (c + 1) * Z
				var gaps: Array = []
				if _linked(z, z + 3):
					var ox: float = gs[0] if z == bz and not gs.is_empty() else c * Z + Z * 0.5 + _range(-480.0, 480.0)
					ox = clampf(ox, x0 + DOOR, x1 - DOOR)
					gaps.append([ox - DOOR * 0.5, ox + DOOR * 0.5])
					opens[z].append([ox, ly, 0, 1])
					opens[z + 3].append([ox, ly, 0, -1])
					doors.append([ox, ly, false])
				_wall(x0, ly, x1, ly, gaps, false)
	# the rim of the map; the boss block keeps its own north rim
	_wall(0.0, 88.0, SIZE, 88.0, [[block[0] + 30.0, block[2] - 30.0]] if block[1] <= RIM else [], true)
	_wall(0.0, SIZE - 88.0, SIZE, SIZE - 88.0, [], true)
	_wall(88.0, 0.0, 88.0, SIZE, [], true)
	_wall(SIZE - 88.0, 0.0, SIZE - 88.0, SIZE, [], true)
	# ---- paths: from every opening a short way straight out, then to the middle of the zone; in the boss zone to the
	# point before the gate that faces the opening
	for z in 9:
		for o in opens[z]:
			var nx: float = -o[2]
			var ny: float = -o[3]
			var px: float = o[0] + nx * 220.0
			var py: float = o[1] + ny * 220.0
			clear.append([o[0], o[1], 250.0])
			if z == bz:
				var tg: Array = gs if o[3] > 0 else (gw if o[2] < 0 else ge)
				if tg.is_empty():
					continue
				var side := 3 if tg == gs else (0 if tg == gw else 1)
				var tx: float = tg[0] + (-200.0 if side == 0 else (200.0 if side == 1 else 0.0))
				var ty: float = tg[1] + (200.0 if side == 3 else 0.0)
				paths.append([o[0], o[1], tx, ty, PATH, true])
				continue
			var h: Array = hubs[z]
			paths.append([o[0], o[1], px, py, PATH, false])
			var mx: float = (px + h[0]) * 0.5 + _range(-160.0, 160.0)
			var my: float = (py + h[1]) * 0.5 + _range(-160.0, 160.0)
			paths.append([px, py, mx, my, PATH, false])
			paths.append([mx, my, h[0], h[1], PATH, false])
		if z != bz and z != lake:
			clear.append([hubs[z][0], hubs[z][1], 200.0])
	# start: near the south rim of the start zone, a path to its middle
	var sz0 := 6 + sc
	var hs: Array = hubs[sz0]
	var stx := float(U.gm_round(sc * Z + Z * 0.5 + _range(-360.0, 360.0)))
	var sty := SIZE - 470.0
	paths.append([stx, sty, hs[0], hs[1], PATH, false])
	clear.append([stx, sty, 380.0])
	# ---- events, the way down and the places of the run: clearings off the paths
	if ring:
		MapIsles.shores(self)
	elif st.has("ridge"):
		MapRidge.edges(self)
	_places(bz, sz0)
	if ring:
		MapIsles.banks(self)
	elif st["wall"] == "chasm":
		_floor_works(bz)
		_deep_city()
		_desert_rim()
	elif st["wall"] == "waves":
		MapGlass.zones(self, bz, sz0)
	elif st["wall"] == "trees":
		MapForest.roofs(self, bz)
	elif st.has("ridge"):
		MapTemple.walks(self, bz, "wehrgang")
	elif st.has("terrace"):
		MapTemple.walks(self, bz)
		MapTemple.cistern(self, bz)
	# ---- clutter, lights along the paths, floor tiles
	_lamps()
	for z in 9:
		if z != bz and z != lake:
			_scatter(z)
	if st["wall"] in KEPT:
		_close_pockets(stx, sty)
	if ring:
		MapIsles.trim(self)
	_tiles()
	return _stage(base, Vector2(stx, sty))

## One wall line (axis-aligned) without the openings gaps ([from, to] along the line). Its feet block as boxes; lines
## that run east-west are low, the others high. The rim is thicker. A frame of the kit stands in every opening.
func _wall(x0: float, y0: float, x1: float, y1: float, gaps: Array, rim: bool) -> void:
	if st["wall"] == "chasm":
		_chasm(x0, y0, x1, y1, gaps, rim)
		return
	if st["wall"] == "isles":
		if not rim:
			MapIsles.channel(self, x0 == x1, x0 if x0 == x1 else y0, y0 if x0 == x1 else x0, y1 if x0 == x1 else x1, gaps)
		return
	var vert := x0 == x1
	if st.has("ridge"):                             # no wall round the castle but the open edge; gorges between the rows
		if rim:
			return
		if not vert:
			MapRidge.gorge(self, y0, x0, x1, gaps)
			return
		y0 = maxf(y0, MapRidge.EDGE) + (MapRidge.G if y0 > Z * 0.5 else 0.0)
		y1 = minf(y1, SIZE - MapRidge.EDGE) - (MapRidge.G if y1 < SIZE - Z * 0.5 else 0.0)
	if not rim and gorge.has(_line_key(vert, x0, y0, x1, y1)):
		_gorge_wall(vert, x0 if vert else y0, y0 if vert else x0, y1 if vert else x1, gaps)
		return
	var a0 := y0 if vert else x0
	var a1 := y1 if vert else x1
	if not rim and not vert and st.has("terrace"):
		MapTemple.terrace(self, y0, a0, a1, gaps)
		return
	var low := not vert and (not rim or y0 > SIZE * 0.5)
	var runs: Array = []
	var from := a0
	for g in gaps:
		if g[0] > from:
			runs.append([from, g[0]])
		from = maxf(from, g[1])
	if a1 > from:
		runs.append([from, a1])
	var th := RIM * 0.5 if rim else float(st.get("wall_lo_th" if low else "wall_th", 70.0))
	for r in runs:
		if r[1] - r[0] < 20.0:
			continue
		if not rim:
			boxes.append([x0 - th, r[0], x0 + th, r[1], 60.0 if low else 192.0, 1 if low else 0] if vert else [r[0], y0 - th, r[1], y0 + th, 60.0 if low else 192.0, 1 if low else 0])
		if st["wall"] == "trees":
			_wall_trees(vert, x0 if vert else y0, r[0], r[1], rim, low)
		elif st["wall"] == "waves":
			if rim:
				MapGlass.rim(self, vert, x0 if vert else y0, r[0], r[1])
			else:
				MapGlass.wall(self, vert, x0 if vert else y0, r[0], r[1], low)
		else:
			_wall_pieces(vert, x0 if vert else y0, r[0], r[1], rim, low)
	if not rim:
		for g in gaps:                                  # the frame of the opening
			var cx: float = x0 if vert else (g[0] + g[1]) * 0.5
			var cy: float = (g[0] + g[1]) * 0.5 if vert else y0
			var f: Array = st["frame_s"]
			if vert and st.has("frame_v"):                  # its own piece where the way runs east and west
				_add(st["frame_v"], cx, cy, 0.0, f[0], 0.0, f[1], f[2])
			else:
				_add(st.get("arch", st["frame"]), cx, cy, 90.0 if vert else 0.0, f[0], 0.0, f[1], f[2])

# ---------------- the forest: a ravine with a brook ----------------

static func _line_key(vert: bool, x0: float, y0: float, x1: float, y1: float) -> String:
	return "v%d_%d" % [U.gm_round(x0 / Z), int((y0 + y1) * 0.5 / Z)] if vert else "h%d_%d" % [U.gm_round(y0 / Z), int((x0 + x1) * 0.5 / Z)]

## Where the ravine runs: from rim to rim along a line between two columns of zones, with an arm that joins it from the
## side; it never touches the zone of the boss.
func _plan_ravine() -> void:
	const OUT := 1000.0
	var line := 2 if bc == 0 else (1 if bc == 2 else (1 if _rand() < 0.5 else 2))
	var side := 0 if line == 1 else 2              # the column on its outer side
	var x := line * Z
	var from := 0 if bc != 1 else 1                # the boss in the middle: the ravine comes from the side below him
	for r in range(from, 3):
		gorge["v%d_%d" % [line, r]] = true
	ravines.append([x, -OUT if from == 0 else Z, x, SIZE + OUT])
	var arm := 2 if from == 0 else 1
	gorge["h%d_%d" % [arm, side]] = true
	ravines.append([-OUT, arm * Z, x, arm * Z] if side == 0 else [x, arm * Z, SIZE + OUT, arm * Z])

## A line between two zones the ravine runs along: its sides block feet, roots hang over its edges, ferns and trees
## stand back from it; where a way crosses, trunks lie over it.
func _gorge_wall(vert: bool, line: float, a0: float, a1: float, gaps: Array) -> void:
	var from := a0
	var runs: Array = []
	for g in gaps:
		runs.append([from, g[0]])
		from = g[1]
	runs.append([from, a1])
	for r in runs:
		if r[1] - r[0] < 20.0:
			continue
		boxes.append([line - GORGE, r[0], line + GORGE, r[1], 60.0, 1] if vert else [r[0], line - GORGE, r[1], line + GORGE, 60.0, 1])
		for side in [-1.0, 1.0]:
			var p: float = r[0] + _range(40.0, 120.0)
			while p < r[1] - 40.0:
				var off: float = line + side * (GORGE - 8.0)
				var turn := (90.0 if side > 0.0 else 270.0) if vert else (0.0 if side > 0.0 else 180.0)
				var px := off if vert else p
				var py := p if vert else off
				if not _in_block(px, py, 60.0) and not _crossing(px, py):
					var w := _rand()
					if w < 0.55:
						_add("wurzelkante", px, py, turn, _range(0.8, 1.15))
					elif w < 0.72:
						_add("riesenpilz_b", px, py, _range(0.0, 360.0), _range(0.5, 0.8))
					elif w < 0.9:
						_add("farn_gross", px, py, _range(0.0, 360.0), _range(0.7, 1.0))
				p += _range(120.0, 230.0)
	for k in int((a1 - a0) / 260.0):                # stones in the brook, deep under the edge
		var p := _range(a0 + 40.0, a1 - 40.0)
		var o := _range(-70.0, 70.0)
		_add("bachfels", line + o if vert else p, p if vert else line + o, _range(0.0, 360.0), _range(0.7, 1.4), DEEP + 236.0)
	for g in gaps:
		var c: float = (g[0] + g[1]) * 0.5
		_add(st["bridge"], line if vert else c, c if vert else line, 90.0 if vert else 0.0)

## Where two arms of the ravine meet there is no edge.
func _crossing(x: float, y: float) -> bool:
	var n := 0
	for e in ravines:
		if x > e[0] - GORGE * 0.85 and x < e[2] + GORGE * 0.85 and y > e[1] - GORGE * 0.85 and y < e[3] + GORGE * 0.85:
			n += 1
	return n > 0

# ---------------- the golden city: clefts instead of walls ----------------

func _in_block(x: float, y: float, pad: float) -> bool:
	return x > block[0] - pad and x < block[2] + pad and y > block[1] - pad and y < block[3] + pad

## A line between two zones of the golden city: no wall but a cleft with the depth under it. Its openings are bridges
## (the frame of the style); the ground stays under them, so the deck of a bridge is the floor of the level.
func _chasm(x0: float, y0: float, x1: float, y1: float, gaps: Array, rim: bool) -> void:
	var vert := x0 == x1
	var line := x0 if vert else y0
	if rim:
		_chasm_rim(vert, line)
		return
	var a0 := y0 if vert else x0
	var a1 := y1 if vert else x1
	var runs: Array = []
	var from := a0
	for g in gaps:
		if g[0] > from:
			runs.append([from, g[0]])
		from = maxf(from, g[1])
	if a1 > from:
		runs.append([from, a1])
	var end := SIZE - RIM + 40.0                    # a cleft that runs south ends in the sand of the desert
	for r in runs:
		if r[1] - r[0] < 20.0:
			continue
		# the depth: through the crossings and out into the crack at the rim
		var v0: float = -VOID_OUT if r[0] <= RIM else r[0]
		var v1: float = (end if vert else SIZE + VOID_OUT) if r[1] >= SIZE - RIM else r[1]
		voids.append([line - CH, v0, line + CH, v1] if vert else [v0, line - CH, v1, line + CH])
		boxes.append([line - CH - 26.0, r[0], line + CH + 26.0, r[1], 192.0, 0] if vert else [r[0], line - CH - 26.0, r[1], line + CH + 26.0, 192.0, 0])
		# its banks: from the crack at the rim on, not where another cleft crosses
		var b0: float = VOID_IN if r[0] <= RIM else (r[0] + CH if is_zero_approx(fposmod(r[0], Z)) else r[0])
		var b1: float = (end if vert else SIZE - VOID_IN) if r[1] >= SIZE - RIM else (r[1] - CH if is_zero_approx(fposmod(r[1], Z)) else r[1])
		if vert:
			_bank(true, line - CH, b0, b1, 90.0, true)      # the ground west of the depth: its face looks east
			_bank(true, line + CH, b0, b1, 270.0, true)
			if r[1] >= SIZE - RIM:
				_bank(false, end, line - CH, line + CH, 180.0, false)
		else:
			_bank(false, line - CH, b0, b1, 0.0, true)      # the ground north of it: its face looks south, at the camera
			_bank(false, line + CH, b0, b1, 180.0, false)   # a face to the north is never seen
	var f: Array = st["frame_s"]
	for g in gaps:                                  # the bridge of the opening
		var cx: float = line if vert else (g[0] + g[1]) * 0.5
		var cy: float = (g[0] + g[1]) * 0.5 if vert else line
		_add(st["frame"], cx, cy, 90.0 if vert else 0.0, f[0], 0.0, f[1], f[2])

## One bank of the depth from a to b along it (turn: 0 the ground lies north of the depth, 90 west, 180 south, 270 east):
## slabs that jut out over the edge, here and there a railing; with face the wall of the city under the bank and
## sometimes sand that pours over it. rock: the other bank of the crack, bare cliff of the desert.
func _bank(vert: bool, edge: float, a: float, b: float, turn: float, face: bool, rock: bool = false) -> void:
	var len := b - a
	if len < 60.0:
		return
	var inx := -1.0 if turn == 90.0 else (1.0 if turn == 270.0 else 0.0)     # the way inland
	var iny := -1.0 if turn == 0.0 else (1.0 if turn == 180.0 else 0.0)
	if not rock:
		var n := maxi(1, U.gm_round(len / 192.0))
		var k := len / n / 192.0
		var rail := _rand() < 0.5
		for i in n:
			var p := a + (i + 0.5) * len / n
			var px := edge if vert else p
			var py := p if vert else edge
			_add("kante_4m", px, py, turn, k, 0.0, 1.0, 1.0)
			if _rand() < 0.3:
				rail = not rail
			var qx := px + inx * 17.0
			var qy := py + iny * 17.0
			if rail and not _in_block(qx, qy, 30.0):
				_add("bruestung_4m" if _rand() < 0.25 else "gelaender_4m", qx, qy, turn, k, 0.0, 1.0, 1.0)
	if not face:
		return
	var m := maxi(1, U.gm_round(len / 384.0))
	var w := len / m / 384.0
	for i in m:
		var p := a + (i + 0.5) * len / m
		var px := edge if vert else p
		var py := p if vert else edge
		_add("klippe" if rock else "stadtwand_%d" % (1 + (i + int(edge / 96.0)) % 2), px, py, turn, w, 0.0, 1.0, 1.0)
		if _rand() < (0.55 if rock else (0.3 if turn == 0.0 else 0.0)):
			_add("sandfall", px - inx * 24.0, py - iny * 24.0, turn, _range(0.45, 0.8), 0.0, 1.0, 1.0)
			if not rock:
				_add("sandwehe", px + inx * 70.0, py + iny * 70.0, _range(0.0, 360.0), _range(1.2, 1.6), -0.5)

## The city in the depth: quarters of 18 m that join to one city, their streets 14 to 18.5 m under the floor, wherever
## an opening shows them. The camera looks north and down, so a quarter is seen some metres north of its opening.
func _deep_city() -> void:
	var q := 18.0 * U.UNITS_PER_M
	var n := int(ceilf((SIZE + 2.0 * VOID_OUT) / q))
	var open := voids + panes
	for j in n + 1:
		for i in n:
			var x := -VOID_OUT + (i + 0.5) * q
			var y := -VOID_OUT + (j - 0.5) * q
			var seen := false
			for v in open:
				if x + q * 0.5 > v[0] - 90.0 and x - q * 0.5 < v[2] + 90.0 and y + q * 0.5 > v[1] - 660.0 and y - q * 0.5 < v[3] - 60.0:
					seen = true
					break
			if not seen:
				continue
			var kind := 1 + (i * 3 + j * 5 + int(floorf(_rand() * 2.0))) % 6
			var down: float = [14.0, 16.0, 18.5][int(floorf(_rand() * 3.0))]
			_add("tiefe_stadt_%d" % kind, x, y, floorf(_rand() * 4.0) * 90.0 if kind < 3 else 0.0, 1.0, down * U.UNITS_PER_M)

## The rim of the golden city: in the north, west and east the crack of the desert lies open (the ground ends VOID_IN
## inside the map, the other bank stands VOID_OUT outside it, cliffs with falling sand, the city far below between
## them); the boss block keeps its own north side. In the south the desert goes on.
func _chasm_rim(vert: bool, line: float) -> void:
	var lo := -VOID_OUT
	var hi := SIZE + VOID_OUT
	var south := SIZE - 60.0                        # where the cracks of the west and east side end
	if not vert and line < SIZE * 0.5:              # north
		var parts: Array = [[lo, hi]]
		if block[1] <= RIM:
			parts = [[lo, block[0]], [block[2], hi]]
		for q in parts:
			voids.append([q[0], lo, q[1], VOID_IN])
			_bank(false, lo, q[0], q[1], 0.0, true, true)
		for c in _cut(VOID_IN, SIZE - VOID_IN, [[Z - CH, Z + CH], [2.0 * Z - CH, 2.0 * Z + CH], [block[0] - 20.0, block[2] + 20.0] if block[1] <= RIM else [0.0, 0.0]]):
			_bank(false, VOID_IN, c[0], c[1], 180.0, false)
	elif vert:                                      # west and east
		var west := line < SIZE * 0.5
		var x0 := lo if west else SIZE - VOID_IN
		var x1 := VOID_IN if west else hi
		voids.append([x0, lo, x1, south])
		_bank(true, lo if west else hi, lo, south, 90.0 if west else 270.0, true, true)
		for c in _cut(VOID_IN, south, [[Z - CH, Z + CH], [2.0 * Z - CH, 2.0 * Z + CH]]):
			_bank(true, VOID_IN if west else SIZE - VOID_IN, c[0], c[1], 270.0 if west else 90.0, false)
		_bank(false, south, x0, x1, 180.0, false)
	if voids.size() > 0 and not vert and line > SIZE * 0.5:      # south: once, the ground of the depth
		_add("tiefe", SIZE * 0.5, SIZE * 0.5, 0.0, 1.5, 42.0 * U.UNITS_PER_M, 1.5, 1.0)

## The pieces of [a, b] outside the cuts ([from, to]).
static func _cut(a: float, b: float, cuts: Array) -> Array:
	var out: Array = []
	var from := a
	var sorted := cuts.duplicate()
	sorted.sort_custom(func(p, q): return p[0] < q[0])
	for c in sorted:
		if c[1] <= c[0] or c[1] <= from or c[0] >= b:
			continue
		if c[0] > from:
			out.append([from, c[0]])
		from = maxf(from, c[1])
	if b > from:
		out.append([from, b])
	return out

## The tip of the pyramid hangs over the middle of the map down to the height of her hip, a sun in the floor under it;
## one walks round the point, and where the piece ends one looks into a field of stars. It thins out round her like a
## house. Four thin streams of sand rise round it into the pyramid.
func _landmark() -> void:
	var h: Array = hubs[4]
	_add("pyramidenspitze", h[0], h[1])
	_add("bodensonne", h[0], h[1], 0.0, 0.9, -0.6)
	for k in 4:
		var a := PI * 0.25 + k * PI * 0.5
		_add("sandstrom", h[0] + cos(a) * 176.0, h[1] + sin(a) * 176.0, 45.0 + 90.0 * k, 0.42)
	_circle(h[0], h[1], 52.0, 400.0)
	clear.append([h[0], h[1], 330.0])
	vistas.append([h[0], h[1], 560.0])

## Two more landmarks of the golden city (Weltregel W3: three of them, seen from afar, in different zones), each on a
## clearing off the paths of a zone other than the middle, each a vista of the camera:
## - the sundial: an obelisk of twelve metres on a mosaic of the sun, eight signs round it as its hours; its shadow
##   wanders and grows as the sun of the run sets (WorldChange);
## - the fallen colossus: the head of a statue of eight metres half in the sand, stones floating over it, two fires.
## Each stands alone on its clearing of 330 units, so it can cut no way; the check of the ways (_keeps_ways) begins only
## once the openings exist.
func _wonders(pool: Array) -> void:
	var todo := ["sundial", "colossus"]
	for z in pool:
		if todo.is_empty():
			break
		if z == 4:
			continue
		var s := _site(z, 260.0, 760.0, 330.0)
		if s.is_empty():
			continue
		var x: float = s[0]
		var y: float = s[1]
		var what: String = todo.pop_front()
		if what == "sundial":
			var k := 1.7
			_add("mosaik_sonne", x, y, 0.0, 1.9, -0.6)
			_add("obelisk", x, y, 45.0, k)
			_circle(x, y, _solid_r("obelisk") * k, float(_size("obelisk")[2]) * k)
			solids.append([x, y, _solid_r("obelisk") * k + 30.0])
			for i in 8:
				var a := TAU * i / 8.0
				_add("zeichen_%d" % (1 + i % 4), x + cos(a) * 290.0, y + sin(a) * 290.0, -rad_to_deg(a), 0.8, -0.8)
		else:
			var k := 2.5
			var r := _solid_r("statuenkopf") * k
			_add("statuenkopf", x, y, 14.0, k, 26.0)              # sunk a little, its face to the camera in the south
			_circle(x, y, r, float(_size("statuenkopf")[2]) * k)
			solids.append([x, y, r + 30.0])
			for i in 3:
				var a := TAU * (0.12 + i / 3.0)
				_add("sandhaufen", x + cos(a) * (r + 40.0), y + sin(a) * (r + 30.0), rad_to_deg(a) + 90.0, 1.5)
			_add("schwebesteine", x + 40.0, y - 30.0, 30.0, 1.6, -430.0)
			_add("schwebesteine", x - 150.0, y + 60.0, 190.0, 1.0, -300.0)
			for sgn in [-1.0, 1.0]:
				var fx: float = x + sgn * (r + 90.0)
				var fy: float = y + r + 60.0
				_add("leuchter_kopf", fx, fy, 0.0, 1.0)
				_circle(fx, fy, _solid_r("leuchter_kopf"), float(_size("leuchter_kopf")[2]))
				solids.append([fx, fy, _solid_r("leuchter_kopf") + 26.0])
		clear.append([x, y, 360.0])
		laid.append([x - 330.0, y - 330.0, x + 330.0, y + 330.0])    # no window, basin or mosaic of the floor under it
		vistas.append([x, y, 520.0])
		wonders.append([what, x, y])

## Where no way, clearing or place lies, the ground of a zone is gone (user 24.12.2026: more depth): openings of 8 to
## 24 m on a grid of 4 m, half of them with a second part at an angle, never closer than two cells to each other or to the
## clefts, so the ground between them stays a broad walk and every place can be reached. Slabs and railings round them,
## the walls of the city under their north, west and east bank, now and then a block that floats in the depth.
func _open_ground(z: int) -> void:
	const G := 192.0
	const N := 12
	var x0 := (z % 3) * Z
	var y0 := (z / 3) * Z
	var free: Array[bool] = []
	free.resize(N * N)
	free.fill(false)
	for j in range(2, N - 2):
		for i in range(2, N - 2):
			var ok := true
			for e in [[0.5, 0.5], [0.0, 0.0], [1.0, 0.0], [0.0, 1.0], [1.0, 1.0]]:
				var px: float = x0 + (i + e[0]) * G
				var py: float = y0 + (j + e[1]) * G
				if pdist(px, py) < OPEN_WAY or not _spot_ok(px, py, 30.0, false):
					ok = false
					break
			free[j * N + i] = ok
	var hole: Array[bool] = []
	hole.resize(N * N)
	hole.fill(false)
	var cells := 0
	while cells < OPEN_MAX:
		var r := _open_rect(free, 6, 5, [])
		if r.is_empty():
			break
		var got: Array = [r]
		if _rand() < 0.7:                               # a second part at an angle
			var s := _open_rect(free, 4, 4, r)
			if not s.is_empty():
				got.append(s)
		for e in got:
			cells += e[2] * e[3]
			var a := [x0 + e[0] * G, y0 + e[1] * G, x0 + (e[0] + e[2]) * G, y0 + (e[1] + e[3]) * G]
			voids.append(a)
			boxes.append([a[0] - 26.0, a[1] - 26.0, a[2] + 26.0, a[3] + 26.0, 192.0, 0])
			for j in range(e[1], e[1] + e[3]):
				for i in range(e[0], e[0] + e[2]):
					hole[j * N + i] = true
			if e[2] >= 3 and e[3] >= 3 and _rand() < 0.7:
				var big := _rand() < 0.4
				_add("block_4m" if big else "block_2m", (a[0] + a[2]) * 0.5 + _range(-60.0, 60.0), (a[1] + a[3]) * 0.5 + _range(-40.0, 60.0),
					_range(-25.0, 25.0), 1.0, _range(110.0, 260.0))
				_add("schwebesteine", (a[0] + a[2]) * 0.5 + _range(-150.0, 150.0), (a[1] + a[3]) * 0.5 + _range(-90.0, 90.0), _range(0.0, 360.0), 1.0, _range(40.0, 160.0))
		for j in N:
			for i in N:
				if not free[j * N + i]:
					continue
				for e in got:
					if i >= e[0] - 2 and i < e[0] + e[2] + 2 and j >= e[1] - 2 and j < e[1] + e[3] + 2:
						free[j * N + i] = false
						break
	# the banks along the outline: runs of cells with the hole on one side
	for line in range(1, N):
		for side in 2:                                  # 0: the hole lies after the line, 1: before it
			for vert in [false, true]:
				var from := -1
				for k in range(N + 1):
					var on := false
					if k < N:
						var h1: bool = hole[k * N + line] if vert else hole[line * N + k]
						var h0: bool = hole[k * N + line - 1] if vert else hole[(line - 1) * N + k]
						on = (h1 and not h0) if side == 0 else (h0 and not h1)
					if on and from < 0:
						from = k
					elif not on and from >= 0:
						var o: float = (y0 if vert else x0)
						var edge: float = (x0 if vert else y0) + line * G
						if vert:
							_bank(true, edge, o + from * G, o + k * G, 90.0 if side == 0 else 270.0, true)
						else:
							_bank(false, edge, o + from * G, o + k * G, 0.0 if side == 0 else 180.0, side == 0)
						from = -1

## Is there room for a window or a mosaic with these half sides round (x, y)? Ways may run over it; clefts, openings,
## bridges, the boss block, events, the way down, the places of the run and other such works keep their ground.
func _work_ok(x: float, y: float, hx: float, hy: float, gap: float) -> bool:
	var m := RIM + 60.0
	if x - hx < m or y - hy < m or x + hx > SIZE - m or y + hy > SIZE - m or _in_block(x, y, maxf(hx, hy) + 40.0):
		return false
	for v in voids:
		if x + hx > v[0] - 50.0 and x - hx < v[2] + 50.0 and y + hy > v[1] - 50.0 and y - hy < v[3] + 50.0:
			return false
	for v in laid:
		if x + hx > v[0] - gap and x - hx < v[2] + gap and y + hy > v[1] - gap and y - hy < v[3] + gap:
			return false
	for d in doors:
		if _box_dist(x, y, hx, hy, d[0], d[1]) < 230.0:
			return false
	for e in events:
		if _box_dist(x, y, hx, hy, e["x"], e["y"]) < float(e["r"]) + 70.0:
			return false
	for e in sites:
		if _box_dist(x, y, hx, hy, e[0], e[1]) < 190.0:
			return false
	if not portal.is_empty() and _box_dist(x, y, hx, hy, portal[0], portal[1]) < 200.0:
		return false
	return _box_dist(x, y, hx, hy, hubs[4][0], hubs[4][1]) > 300.0 if hubs[4] != null else true

## Room for something that blocks feet: like a work, but a way clears it and the horde passes between it and an edge.
func _green_ok(x: float, y: float, hx: float, hy: float) -> bool:
	if not _work_ok(x, y, hx, hy, 60.0):
		return false
	for v in voids:
		if x + hx > v[0] - 110.0 and x - hx < v[2] + 110.0 and y + hy > v[1] - 110.0 and y - hy < v[3] + 110.0:
			return false
	for e in [[-1.0, -1.0], [0.0, -1.0], [1.0, -1.0], [-1.0, 0.0], [1.0, 0.0], [-1.0, 1.0], [0.0, 1.0], [1.0, 1.0], [0.0, 0.0]]:
		if pdist(x + e[0] * hx, y + e[1] * hy) < PATH * 0.5 + 24.0:
			return false
	return true

func _block_piece(name: String, x: float, y: float, rot: float, hx: float, hy: float) -> void:
	_add(name, x, y, rot)
	boxes.append([x - hx, y - hy, x + hx, y + hy, 60.0, 1])

static func _box_dist(x: float, y: float, hx: float, hy: float, px: float, py: float) -> float:
	return U.pdist(px, py, clampf(px, x - hx, x + hx), clampf(py, y - hy, y + hy))

func _lay_pane(e: Array, x: float, y: float) -> void:
	_add(e[0], x, y, 90.0 if float(e[2]) > float(e[3]) else 0.0)
	var a := [x - float(e[2]) + 4.0, y - float(e[3]) + 4.0, x + float(e[2]) - 4.0, y + float(e[3]) - 4.0]
	panes.append(a)
	laid.append(a)

## The floor of the golden city (user 24.12.2026: more depth, less empty paving): windows of glass and golden bars on
## the ways and on wide paving, one walks over them and sees the city below; round mosaics between them and one in the
## middle of every wave circle.
func _floor_works(bz: int) -> void:
	for e in paths:
		if e[5]:
			continue
		var len := U.pdist(e[0], e[1], e[2], e[3])
		var t := 0.0
		while t <= len:
			var k := t / maxf(1.0, len)
			var x := roundf(lerpf(e[0], e[2], k) / 48.0) * 48.0
			var y := roundf(lerpf(e[1], e[3], k) / 48.0) * 48.0
			var w := _wpick(PANES)
			if _work_ok(x, y, w[2], w[3], PANE_GAP - 200.0):
				_lay_pane(w, x, y)
			t += 96.0
	for z in 9:
		if z == bz:
			continue
		var x0 := (z % 3) * Z
		var y0 := (z / 3) * Z
		var pools := 0
		for t in 200:                                   # water with a palm at each end
			var x := x0 + _range(200.0, Z - 200.0)
			var y := y0 + _range(200.0, Z - 200.0)
			var turned := _rand() < 0.5
			if pools == 2 or not _green_ok(x, y, 84.0 if turned else 230.0, 230.0 if turned else 84.0):
				continue
			var shapes: Array = [[x - 77.0, y - 134.0, x + 77.0, y + 134.0] if turned else [x - 134.0, y - 77.0, x + 134.0, y + 77.0]]
			for k in [-1.0, 1.0]:
				shapes.append([x + (0.0 if turned else k * 190.0), y + (k * 190.0 if turned else 0.0), 46.0])
			if not _keeps_ways(shapes):
				continue
			pools += 1
			_block_piece("wasserbecken", x, y, 90.0 if turned else 0.0, 77.0 if turned else 134.0, 134.0 if turned else 77.0)
			for k in [-1.0, 1.0]:
				var px: float = x + (0.0 if turned else k * 190.0)
				var py: float = y + (k * 190.0 if turned else 0.0)
				_add("palme_1" if _rand() < 0.5 else "palme_2", px, py, _range(0.0, 360.0), _range(0.9, 1.05))
				_circle(px, py, 46.0, 60.0)
			laid.append([x - 90.0, y - 240.0, x + 90.0, y + 240.0] if turned else [x - 240.0, y - 90.0, x + 240.0, y + 90.0])
		for t in 26:                                    # windows on wide paving off the ways
			var x := roundf((x0 + _range(150.0, Z - 150.0)) / 48.0) * 48.0
			var y := roundf((y0 + _range(150.0, Z - 150.0)) / 48.0) * 48.0
			var w := _wpick(PANES)
			if _work_ok(x, y, w[2], w[3], 250.0):
				_lay_pane(w, x, y)
		for t in 40:                                    # mosaics where there is room between them
			var x := roundf((x0 + _range(150.0, Z - 150.0)) / 48.0) * 48.0
			var y := roundf((y0 + _range(150.0, Z - 150.0)) / 48.0) * 48.0
			if _work_ok(x, y, 128.0, 128.0, 110.0):
				_add("mosaik_sonne" if _rand() < 0.5 else "mosaik_nacht", x, y, floorf(_rand() * 4.0) * 90.0, 1.0, -0.4)
				laid.append([x - 120.0, y - 120.0, x + 120.0, y + 120.0])
		var beds := 0
		for t in 60:                                    # and beds of green
			var x := x0 + _range(200.0, Z - 200.0)
			var y := y0 + _range(200.0, Z - 200.0)
			var hx := 98.0 if _rand() < 0.5 else 30.0
			var hy := 128.0 - hx
			if beds < 3 and _green_ok(x, y, hx, hy) and _keeps_ways([[x - hx, y - hy, x + hx, y + hy]]):
				beds += 1
				_block_piece("pflanzbeet", x, y, 0.0 if hx > hy else 90.0, hx, hy)
				laid.append([x - hx, y - hy, x + hx, y + hy])
	for e in events:
		if e["kind"] == "wave":
			_add("mosaik_nacht", e["x"], e["y"], 0.0, 1.7, -0.4)

## The largest free rectangle of cells [i, j, width, height] with some chance in it, at least 2 x 2; with by it shares
## an edge of two cells or more with that one.
func _open_rect(free: Array[bool], wide: int, high: int, by: Array) -> Array:
	const N := 12
	var best: Array = []
	var score := -1.0
	for h in range(2, high + 1):
		for w in range(2, wide + 1):
			for j in range(2, N - 1 - h):
				for i in range(2, N - 1 - w):
					if not by.is_empty():
						if i < by[0] + by[2] and i + w > by[0] and j < by[1] + by[3] and j + h > by[1]:
							continue
						var ox := mini(i + w, by[0] + by[2]) - maxi(i, by[0])
						var oy := mini(j + h, by[1] + by[3]) - maxi(j, by[1])
						if not ((ox >= 2 and oy == 0) or (oy >= 2 and ox == 0)):
							continue
					var ok := true
					for b in range(j, j + h):
						for a in range(i, i + w):
							if not free[b * N + a]:
								ok = false
								break
						if not ok:
							break
					if not ok:
						continue
					var sc := w * h + _rand() * 7.0
					if sc > score:
						score = sc
						best = [i, j, w, h]
	return best

## The south rim: the desert goes on there, low dunes and fallen columns stand in its band (never over a cleft).
func _desert_rim() -> void:
	var x := 140.0 + _range(0.0, 200.0)
	while x < SIZE - 140.0:
		if not near_wall(x, Z * 0.5, CH + 190.0):
			var fallen := _rand() < 0.12
			_add("saeule_liegend" if fallen else "duene", x, SIZE - RIM * 0.5 + _range(-20.0, 24.0), _range(-20.0, 20.0), 1.0 if fallen else 1.2, 0.0, 1.0, 1.0 if fallen else 1.4)
		x += _range(280.0, 420.0)

## A wall of pieces: segments fitted to the run, posts at its ends and every third joint.
func _wall_pieces(vert: bool, line: float, a: float, b: float, rim: bool, low: bool) -> void:
	var nm: String = st["wall_lo"] if low else (st["rim"] if rim and st.has("rim") else st["wall"])
	var sz := _size(nm)
	var len := b - a
	if float(sz[0]) <= 0.0:
		return
	var n := maxi(1, U.gm_round(len / float(sz[0])))
	var k := len / (n * float(sz[0]))
	var sy: float = float(st.get("wall_lo_sy", 1.0)) if low else float(st.get("wall_sy", 1.0))
	if rim:
		sy *= 1.3
	for i in n:
		var p := a + (i + 0.5) * len / n
		if st.has("terrace") and not low:
			nm = MapTemple.wall_piece(self, rim)
		if vert:
			_add(nm, line, p, 90.0, k, 0.0, sy, 1.0)
		else:
			_add(nm, p, line, 0.0, k, 0.0, sy, 1.0)
	if st["post"] != "" and not low:
		var ps: Array = st["post_s"]
		for i in n + 1:
			if i > 0 and i < n and i % 3 != 0:
				continue
			var p := a + i * len / n
			if vert:
				_add(st["post"], line, p, 0.0, ps[0], 0.0, ps[1], ps[2])
			else:
				_add(st["post"], p, line, 0.0, ps[0], 0.0, ps[1], ps[2])

## A wall of the forest: two rows of trees with roots between them and ferns at their feet.
func _wall_trees(vert: bool, line: float, a: float, b: float, rim: bool, low: bool) -> void:
	var p := a + _range(20.0, 60.0)
	var side := 1.0
	while p < b - 30.0:
		var off := side * _range(22.0, 62.0) + ((-30.0 if line < SIZE * 0.5 else 30.0) if rim else 0.0)
		var s := _range(0.78, 1.04)
		var wet := in_ravine(line + off if vert else p, p if vert else line + off, GORGE - 20.0)      # the ravine runs out through the rim
		if not wet:
			_tree(line + off if vert else p, p if vert else line + off, s, false)
		if not wet and _rand() < 0.5:
			var fo := -side * _range(60.0, 95.0)
			var fx := line + fo if vert else p + _range(-30.0, 30.0)
			var fy := p + _range(-30.0, 30.0) if vert else line + fo
			var fr := _range(0.0, 360.0)
			_add("farn_gross", fx, fy, fr, _range(0.6, 0.85))
		p += _range(78.0, 112.0)
		side = -side
	# roots along the line, in the gaps between the trunks
	var nm: String = st["wall_lo"] if low else st["wall_hi"]
	var sz := _size(nm)
	if float(sz[0]) > 0.0:
		var n := maxi(1, U.gm_round((b - a) / (float(sz[0]) * 0.85)))
		var k := (b - a) / (n * float(sz[0]))
		for i in n:
			var q := a + (i + 0.5) * (b - a) / n
			if in_ravine(line if vert else q, q if vert else line, GORGE):
				continue
			if vert:
				_add(nm, line, q, 90.0, k, 0.0, 0.65, 0.96)
			else:
				_add(nm, q, line, 0.0, k, 0.0, 0.65, 0.96)

## A tree of the forest: trunk and crown (the crown thins out round the hero), a random species and turn.
func _tree(x: float, y: float, s: float, solid: bool = true) -> bool:
	var T := _wpick_tree()
	var rot := _range(0.0, 360.0)
	if solid and not _keeps_ways([[x, y, _solid_r(T[0] + "_stamm") * s]]):
		return false
	if not _add(T[0] + "_stamm", x, y, rot, s):
		return false
	_add(T[0] + "_krone", x, y, rot, s, float(T[1]) * s)
	if solid:
		var r := _solid_r(T[0] + "_stamm") * s
		_circle(x, y, r, 200.0 * s)
		solids.append([x, y, r + 30.0])
	return true

func _wpick_tree() -> Array:
	var A: Array = st["trees"]
	var s := 0.0
	for e in A:
		s += float(e[2])
	var r := _rand() * s
	for e in A:
		r -= float(e[2])
		if r <= 0.0:
			return e
	return A[0]

## A piece of the clutter: solid ones block feet with the radius of the kit.
func _piece(e: Array, x: float, y: float, solid: bool) -> bool:
	var s := _range(e[2], e[3])
	var rot := _range(0.0, 360.0)
	var front: bool = st.has("front") and e[0] in st["front"]
	if front:                                       # a house: door and windows to the south, where the camera looks from
		rot = 0.0
	if solid and st["wall"] in KEPT:
		var hr := _solid_r(e[0]) * s
		var hw := float(_size(e[0])[0]) * s * 0.46
		if not _keeps_ways([[x - hw, y - hr, x + hw, y + hr] if front else [x, y, hr]]):
			return false
	if not _add(e[0], x, y, rot, s, 0.0):
		return false
	if solid:
		var r := _solid_r(e[0]) * s
		var sz := _size(e[0])
		if front:                                   # its walls block as they stand
			var hx := float(sz[0]) * s * 0.46
			boxes.append([x - hx, y - r, x + hx, y + r, float(sz[2]) * s, 0])
			solids.append([x, y, maxf(hx, r) + 40.0])
		else:
			_circle(x, y, r, float(sz[2]) * s)
			solids.append([x, y, maxf(r, 20.0) + 26.0])
	return true

## Events, the way down and the places of a run on clearings off the paths. The boss zone keeps none; the start zone
## only places of the run. Two arenas and two wave circles in four other zones (as many as fit), the way down in the
## zone farthest from the start.
func _places(bz: int, sz: int) -> void:
	var pool: Array = []
	for z in 9:
		if z != bz and z != sz and hubs[z] != null:
			pool.append(z)
	for k in range(pool.size() - 1, 0, -1):
		var j := int(floorf(_rand() * (k + 1)))
		var tk: int = pool[k]
		pool[k] = pool[j]
		pool[j] = tk
	# the way down: the zone with most links between it and the start (breadth first over the maze)
	var dist: Array[int] = []
	dist.resize(9)
	dist.fill(-1)
	var q: Array[int] = [sz]
	dist[sz] = 0
	var i := 0
	while i < q.size():
		var z := q[i]
		i += 1
		var c := z % 3
		var nb: Array[int] = []
		if c > 0:
			nb.append(z - 1)
		if c < 2:
			nb.append(z + 1)
		if z >= 3:
			nb.append(z - 3)
		if z < 6:
			nb.append(z + 3)
		for n in nb:
			if dist[n] < 0 and _linked(z, n):
				dist[n] = dist[z] + 1
				q.append(n)
	var pz := -1
	var pd := -1
	for z in pool:
		if dist[z] > pd:
			pd = dist[z]
			pz = z
	if st["wall"] == "chasm":
		_landmark()
	elif st["wall"] == "waves":
		MapGlass.landmark(self)
	elif st["wall"] == "trees":
		MapForest.landmarks(self, pool)
	elif st.has("terrace"):
		MapTemple.landmarks(self, pool)
	elif st["wall"] == "isles":
		MapIsles.landmarks(self, pool)
	elif st.has("ridge"):
		MapRidge.landmarks(self, pool)
	if pz >= 0:
		var s := _site(pz, 140.0, 460.0, 220.0)
		if not s.is_empty():
			portal = [s[0], s[1]]
			clear.append([s[0], s[1], 230.0])
			_portal_build(s[0], s[1])
	# two arenas first (they need the most room), then two wave circles; one event a zone. An arena that finds no room
	# in a zone tries a smaller ring there (ARENA_R down to 350).
	var plan := ["arena", "arena", "wave", "wave"]
	var taken: Array[bool] = []
	taken.resize(9)
	taken.fill(false)
	for e in 4:
		for z in pool:
			if taken[z]:
				continue
			var s: Array = []
			var R := ARENA_R
			if plan[e] == "arena":
				while R >= 350.0:
					s = _site(z, R + 170.0, R + 560.0, R + 110.0)
					if not s.is_empty():
						break
					R -= 40.0
			else:
				s = _site(z, 420.0, 780.0, 330.0)
			if s.is_empty():
				continue
			if plan[e] == "arena":
				_arena_build(s[0], s[1], R)
			else:
				_wave_build(s[0], s[1])
			taken[z] = true
			break
	if st["wall"] == "chasm":                       # the depth opens before the places of the run take the ground
		_wonders(pool)
		for z in 9:
			if z != bz:
				_open_ground(z)
	# places of the run: up to three per zone (also the start zone)
	for z in 9:
		if hubs[z] == null:
			continue
		for k in 3:
			var s := _site(z, 170.0, 640.0, 200.0)
			if s.is_empty():
				break
			sites.append([float(U.gm_round(s[0])), float(U.gm_round(s[1]))])
			clear.append([s[0], s[1], 210.0])

## A free spot in zone z between d0 and d1 from the nearest path, clear of every clearing by r; empty if none.
func _site(z: int, d0: float, d1: float, r: float) -> Array:
	var x0 := (z % 3) * Z
	var y0 := (z / 3) * Z
	var m := r + 110.0
	for t in 260:
		var xx := x0 + _range(m, Z - m)
		var yy := y0 + _range(m, Z - m)
		var d := pdist(xx, yy)
		if d < d0 or d > d1 or not _spot_ok(xx, yy, r, false):
			continue
		return [xx, yy]
	return []

## The point of the paths nearest to (x, y).
func path_near(x: float, y: float) -> Array:
	var best := 100000.0
	var bx := x
	var by := y
	for e in paths:
		var vx: float = e[2] - e[0]
		var vy: float = e[3] - e[1]
		var l2 := maxf(1.0, vx * vx + vy * vy)
		var t := clampf(((x - e[0]) * vx + (y - e[1]) * vy) / l2, 0.0, 1.0)
		var qx: float = e[0] + vx * t
		var qy: float = e[1] + vy * t
		var d := U.pdist(x, y, qx, qy)
		if d < best:
			best = d
			bx = qx
			by = qy
	return [bx, by]

## Arena: a ring of wall with one door toward the nearest path; the door closes while its guardian fights (MapEvents).
## The ring blocks feet as a chain of islands; a short path leads from the door to the path.
func _arena_build(x: float, y: float, R: float) -> void:
	var near := path_near(x, y)
	var dd := U.pdir(x, y, near[0], near[1])
	var half := rad_to_deg(165.0 / R)
	# the segments fill the ring from one door post to the other
	var sz := _size(st["ring_hi"])
	var rs: Array = st["ring_s"]
	var slen := maxf(120.0, float(sz[0]) * float(rs[0]))
	var arc := 360.0 - 2.0 * half
	var n := maxi(10, U.gm_round(deg_to_rad(arc) * R / slen))
	var seg := arc / n
	var k := (deg_to_rad(seg) * R) / maxf(1.0, float(sz[0]))
	for i in n:
		var ang := dd + half + (i + 0.5) * seg
		var px := x + U.ldx(R, ang)
		var py := y + U.ldy(R, ang)
		var south := U.ldy(1.0, ang) > 0.25
		_add(st["ring_lo"] if south else st["ring_hi"], px, py, ang + 90.0 + float(st.get("ring_turn", 0.0)), k, 0.0, rs[1], rs[2])
	for a in range(0, 360, 7):                    # islands along the ring, the door left open
		if absf(U.adiff(a, dd)) < half:
			continue
		_circle(x + U.ldx(R, a), y + U.ldy(R, a), 46.0, 60.0 if U.ldy(1.0, a) > 0.25 else 140.0)
	for s in [-1.0, 1.0]:
		var pa: float = dd + s * half
		var px := x + U.ldx(R, pa)
		var py := y + U.ldy(R, pa)
		_add(st["door_post"], px, py, 0.0, 1.0)
		_circle(px, py, 30.0, 150.0)
	if st["seal"] != "":
		_add(st["seal"], x, y, 0.0, 1.0, -0.6)
	var fx := x + U.ldx(R, dd)
	var fy := y + U.ldy(R, dd)
	paths.append([fx, fy, near[0], near[1], PATH * 0.8, false])
	clear.append([x, y, R + 150.0])
	events.append({"kind": "arena", "x": x, "y": y, "r": R, "door": dd, "dx": fx, "dy": fy, "half": half})
	var f: String = st["fire"]
	_add(f, x + U.ldx(R - 90.0, dd + 90.0), y + U.ldy(R - 90.0, dd + 90.0), 0.0, 0.9)
	_add(f, x + U.ldx(R - 90.0, dd - 90.0), y + U.ldy(R - 90.0, dd - 90.0), 0.0, 0.9)

## Wave circle: stones in a ring round a clearing; standing in it calls three waves (MapEvents).
func _wave_build(x: float, y: float) -> void:
	var R := 300.0
	for i in 8:
		var a := i * 45.0 + 22.5
		var px := x + U.ldx(R, a)
		var py := y + U.ldy(R, a)
		_add(st["stone"], px, py, a + 90.0, float(st["stone_s"]))
		_circle(px, py, 24.0, 90.0)
	clear.append([x, y, R + 60.0])
	events.append({"kind": "wave", "x": x, "y": y, "r": R})

## The way down to the next stage: an arch of the kit facing south; it wakes when the tasks of the stage are done.
func _portal_build(x: float, y: float) -> void:
	var ps := float(st.get("portal_s", 1.0))
	var hw := float(st.get("portal_hw", maxf(90.0, float(_size(st["portal"])[0]) * ps * 0.5 - 26.0)))
	_add(st["portal"], x, y, 0.0, ps)
	_circle(x - hw, y, 26.0, 150.0)
	_circle(x + hw, y, 26.0, 150.0)

## Lamps along the paths, at alternating sides; flat pieces along them.
func _lamps() -> void:
	var side := 1.0
	var ls: Array = st.get("lamp_s", [1, 1, 1])
	var acc := _range(100.0, 400.0)
	var pd: Array = st["pathdecals"]
	for e in paths:
		var len := U.pdist(e[0], e[1], e[2], e[3])
		if e[5] or len < 1.0:
			continue
		var ux: float = (e[2] - e[0]) / len
		var uy: float = (e[3] - e[1]) / len
		var t := acc
		while t < len:
			var off := PATH * 0.5 + 34.0
			var lx: float = e[0] + ux * t - uy * off * side
			var ly: float = e[1] + uy * t + ux * off * side
			if _spot_ok(lx, ly, 20.0, false) and not near_wall(lx, ly, 120.0) and pdist(lx, ly) > PATH * 0.5 + 10.0 \
					and _keeps_ways([[lx, ly, maxf(12.0, _solid_r(st["lamp"]) * float(ls[0]))]]):
				_add(st["lamp"], lx, ly, 0.0, ls[0], 0.0, ls[1], ls[2])
				_circle(lx, ly, maxf(12.0, _solid_r(st["lamp"]) * float(ls[0])), 90.0)
				solids.append([lx, ly, 40.0])
				side = -side
			t += float(st["lamp_gap"])
		acc = t - len
		if pd.is_empty():
			continue
		var d := _range(40.0, 160.0)
		while d < len:
			var o := _range(-PATH * 0.45, PATH * 0.45)
			var px: float = e[0] + ux * d - uy * o
			var py: float = e[1] + uy * d + ux * o
			var pe := _wpick(pd)
			if _spot_ok(px, py, 0.0, false):
				var rot := _range(0.0, 360.0)
				_add(pe[0], px, py, rot, _range(pe[2], pe[3]), -0.5)
			d += _range(120.0, 260.0)

## Clutter of one zone: groves and single trees, solid pieces, plants and flat pieces, off the paths and clearings;
## patches of the ground map.
func _scatter(z: int) -> void:
	var x0 := (z % 3) * Z
	var y0 := (z / 3) * Z
	var mg := 110.0
	var T: Dictionary = st if themes.is_empty() else themes[z]      # the desert of glass: every zone has its own subject
	var gap := float(st.get("wall_gap", 140.0))
	for g in int(T["groves"]):                    # groves: a few trees round a centre
		var cx := x0 + _range(mg, Z - mg)
		var cy := y0 + _range(mg, Z - mg)
		var n := 3 + int(floorf(_rand() * 5.0))
		for i in n:
			var tx := cx + _range(-230.0, 230.0)
			var ty := cy + _range(-180.0, 180.0)
			var s := _range(0.78, 1.04)
			if _spot_ok(tx, ty, 70.0) and not near_wall(tx, ty, 150.0) and _solid_ok(tx, ty, 60.0):
				_tree(tx, ty, s)
	var i := 0
	var t := 0
	while i < int(T["tree_n"]) and t < int(T["tree_n"]) * 6:
		t += 1
		var tx := x0 + _range(mg, Z - mg)
		var ty := y0 + _range(mg, Z - mg)
		var s := _range(0.76, 1.04)
		if _spot_ok(tx, ty, 70.0) and not near_wall(tx, ty, 150.0) and _solid_ok(tx, ty, 60.0):
			_tree(tx, ty, s)
			i += 1
	i = 0
	t = 0
	while i < int(T["solid_n"]) and t < int(T["solid_n"]) * 8:
		t += 1
		var e := _wpick(T["solids"])
		var r := maxf(24.0, _solid_r(e[0]) * float(e[3]))
		if st.has("front") and e[0] in st["front"]:             # it stands as wide as it is
			r = maxf(r, float(_size(e[0])[0]) * float(e[3]) * 0.46)
		var px := x0 + _range(mg, Z - mg)
		var py := y0 + _range(mg, Z - mg)
		if _spot_ok(px, py, r + 20.0) and not near_wall(px, py, gap) and _solid_ok(px, py, r):
			if _piece(e, px, py, true) or not st["wall"] in KEPT:
				i += 1
	i = 0
	t = 0
	while i < int(T["plant_n"]) and t < int(T["plant_n"]) * 4:
		t += 1
		var e := _wpick(T["plants"])
		var px := x0 + _range(60.0, Z - 60.0)
		var py := y0 + _range(60.0, Z - 60.0)
		if _spot_ok(px, py, 20.0):
			_piece(e, px, py, false)
			i += 1
	i = 0
	t = 0
	while i < int(T["decal_n"]) and t < int(T["decal_n"]) * 3:
		t += 1
		var e := _wpick(T["decals"])
		var px := x0 + _range(60.0, Z - 60.0)
		var py := y0 + _range(60.0, Z - 60.0)
		if _spot_ok(px, py, 0.0, false):
			var rot := _range(0.0, 360.0)
			_add(e[0], px, py, rot, _range(e[2], e[3]), -0.5)
			i += 1
	for p in T["patches"]:                        # [channel, count per zone, radius min, max, strength]
		for k in int(p[1]):
			var px := x0 + _range(0.0, Z)
			var py := y0 + _range(0.0, Z)
			paint.append([int(p[0]), px, py, _range(p[2], p[3]), float(p[4])])

## Floor tiles of the sunken temple over the whole map except the boss block (its own tiles are copied).
func _tiles() -> void:
	var T: Array = st["tiles"]
	if T.is_empty():
		return
	var c := 96.0
	var n := int(ceilf(SIZE / c))
	var tot := 0.0
	for e in T:
		tot += float(e[1])
	for r in n:
		for q in n:
			var xx := q * c + c * 0.5
			var yy := r * c + c * 0.5
			if xx > block[0] - c * 0.5 and xx < block[2] + c * 0.5 and yy > block[1] - c * 0.5 and yy < block[3] + c * 0.5:
				continue
			var w := _rand() * tot
			var nm: String = T[0][0]
			for e in T:
				w -= float(e[1])
				if w <= 0.0:
					nm = e[0]
					break
			var rot := floorf(_rand() * 4.0) * 90.0
			if info.has(nm):
				place.append([nm, xx, yy, 5.8, rot, 1.0, 1.0, 1.0])

# ---------------- the stage of the picture and the floor plan of the game ----------------

## Metres of Blender (x east, y north) of a point in world units: the frame of the stage files.
static func to_m(x: float, y: float) -> Array:
	return [(x - U.WORLD_HALF) / U.UNITS_PER_M, (U.WORLD_HALF - y) / U.UNITS_PER_M]

static func _in_hall_m(p: Array, hall: Array) -> bool:
	return p[0] > hall[0] and p[0] < hall[2] and p[1] > hall[1] and p[1] < hall[3]

func _in_src(mx: float, my: float) -> bool:
	var gx := U.WORLD_HALF + mx * U.UNITS_PER_M
	var gy := U.WORLD_HALF - my * U.UNITS_PER_M
	return gx >= src[0] and gx <= src[2] and gy >= src[1] and gy <= src[3]

func _shift_m(p: Array) -> Array:
	var out := p.duplicate()
	out[0] = float(p[0]) + dx / U.UNITS_PER_M
	out[1] = float(p[1]) - dy / U.UNITS_PER_M
	return out

## A box in metres [west, south, east, north] of the floor plan moved with the block, or empty if outside it.
func _shift_rect_m(r: Array) -> Array:
	var gx0 := U.WORLD_HALF + float(r[0]) * U.UNITS_PER_M
	var gx1 := U.WORLD_HALF + float(r[2]) * U.UNITS_PER_M
	var gy0 := U.WORLD_HALF - float(r[3]) * U.UNITS_PER_M
	var gy1 := U.WORLD_HALF - float(r[1]) * U.UNITS_PER_M
	if not (gx1 > src[0] and gx0 < src[2] and gy1 > src[1] and gy0 < src[3]):
		return []
	var mdx := dx / U.UNITS_PER_M
	var mdy := dy / U.UNITS_PER_M
	var out := r.duplicate()
	out[0] = float(r[0]) + mdx
	out[2] = float(r[2]) + mdx
	out[1] = float(r[1]) - mdy
	out[3] = float(r[3]) - mdy
	return out

func _stage(base: WorldMap, start: Vector2) -> Dictionary:
	var bd: Dictionary = base.data
	var d := {}
	for k in ["world", "title", "light", "alpha", "kit", "sites", "ground", "water", "hall_height"]:
		if bd.has(k):
			d[k] = bd[k]
	var lo := to_m(0.0, SIZE)
	var hi := to_m(SIZE, 0.0)
	d["rect"] = [lo[0], lo[1], hi[0], hi[1]]
	d["size"] = SIZE
	# the boss place in metres as in a stage file, moved with the block: bot, sparks on the floors, gates of the view
	d["hall"] = _shift_rect_m(bd["hall"])
	var gm: Array = []
	for g in bd.get("gates", []):
		gm.append(_shift_m(g))
	d["gates"] = gm
	var gi: Array = []
	for g in bd.get("gate_info", []):
		var q: Dictionary = (g as Dictionary).duplicate()
		q["mitte"] = _shift_m(g["mitte"])
		gi.append(q)
	d["gate_info"] = gi
	for k in ["boss", "miniboss"]:
		if bd.has(k):
			d[k] = _shift_m(bd[k])
	d["start"] = to_m(start.x, start.y)
	d["play"] = [to_m(RIM, SIZE - RIM)[0], to_m(RIM, SIZE - RIM)[1], to_m(SIZE - RIM, RIM)[0], to_m(SIZE - RIM, RIM)[1]]
	# the parts: those of the boss block moved into the boss zone, then the generated ones (w3g_kit_place); the role of
	# a generated piece is the one it has in the floor plan, else a crown thins out and a flat piece casts no shadow
	var parts: Array = []
	var roles := {}
	for p in bd["parts"]:
		if not roles.has(p["p"]):
			roles[p["p"]] = p["role"]
		if not _in_src(p["pos"][0], p["pos"][1]):
			continue
		if st["wall"] == "isles" and String(p["p"]).begins_with("bodenplatte") and not _in_hall_m(p["pos"], bd["hall"]):
			continue                                   # outside the hall sand lies over the old paving
		var q: Dictionary = p.duplicate()
		q["pos"] = _shift_m(p["pos"])
		if p.has("shut"):
			var sh: Dictionary = (p["shut"] as Dictionary).duplicate()
			sh["pos"] = _shift_m(sh["pos"])
			q["shut"] = sh
		parts.append(q)
	var rel := MapRelief.build(self)
	var hh: PackedFloat32Array = rel.get("h", PackedFloat32Array())
	var own: Dictionary = st.get("roles", {})       # what thins out round her on a generated map (houses of the golden city)
	for e in place:
		var nm: String = e[0]
		var role: String = own.get(nm, roles.get(nm, "krone" if nm.contains("_krone") else ("flachdekor" if float(_size(nm)[2]) < 3.0 else "")))
		var mp := to_m(e[1], e[2])
		var up := -float(e[3])
		if up < -DEEP * 0.5:
			up += DEEP
		elif not hh.is_empty():
			up += MapRelief.at(hh, e[1], e[2])
		var q := {"p": nm, "pos": [mp[0], mp[1], up / U.UNITS_PER_M], "rot": e[4], "scale": [e[5], e[6], e[7]], "role": role}
		if not hh.is_empty() and role in ["flachdekor", "boden"]:       # what lies flat leans with the ground
			var sl := MapRelief.slope(hh, e[1], e[2])
			q["lean"] = [sl.x, sl.y]
		parts.append(q)
	d["parts"] = parts
	var ls: Array = []
	for l in bd["lights"]:
		if _in_src(l["pos"][0], l["pos"][1]):
			var q: Dictionary = l.duplicate()
			q["pos"] = _shift_m(l["pos"])
			ls.append(q)
	for l in lights:
		var mp := to_m(l[1], l[2])
		var lh := float(l[3])
		if lh < -DEEP * 0.5:
			lh += DEEP
		elif not hh.is_empty():
			lh += MapRelief.at(hh, l[4], l[5]) if l.size() > 5 else MapRelief.at(hh, l[1], l[2])
		ls.append({"kind": LIGHT_KINDS[clampi(l[0], 0, LIGHT_KINDS.size() - 1)], "pos": [mp[0], mp[1], lh / U.UNITS_PER_M]})
	d["lights"] = ls
	var cl: Array = []
	for c in bd.get("closures", []):
		var q: Dictionary = c.duplicate()
		q["pos"] = _shift_m(c["pos"])
		cl.append(q)
	d["closures"] = cl
	var holes: Array = []
	for h in bd.get("holes", []):
		var r := _shift_rect_m(h)
		if not r.is_empty():
			holes.append(r)
	d["holes"] = holes
	var deep: Array = bd.get("deep", [])
	if deep.size() == 5:
		var r := _shift_rect_m(deep.slice(0, 4))
		if not r.is_empty():
			d["deep"] = r + [deep[4]]
	var rooms: Array = []
	for r in bd.get("rooms", []):
		var q := _shift_rect_m(r)
		if not q.is_empty():
			rooms.append(q)
	d["rooms"] = rooms
	# water: the sunken temple stands in it everywhere as on its floor plan; the pools of a water map are not on a
	# generated map (w3_gen: "Pfuetzen der Wasserkarte gibt es auf erzeugten Karten nicht")
	if bd.get("wet") is String:
		d["wet"] = bd["wet"]
	# the floor plan of the game, in world units (WorldMap.from_data)
	var bx: Array = []
	for b in boxes:
		bx.append([(b[0] + b[2]) * 0.5, (b[1] + b[3]) * 0.5, (b[2] - b[0]) * 0.5, (b[3] - b[1]) * 0.5])
	var ci: Array = []
	for c in circles:
		ci.append([c[0], c[1], c[2]])
	var gates: Array = []
	for g in base.gates:
		gates.append([g[0] + dx, g[1] + dy])
	d["map"] = {"size": SIZE, "play": [RIM, RIM, SIZE - RIM, SIZE - RIM], "hall": [base.hall.position.x + dx, base.hall.position.y + dy, base.hall.size.x, base.hall.size.y],
		"front": [base.front.position.x + dx, base.front.position.y + dy, base.front.size.x, base.front.size.y] if base.front.size != Vector2.ZERO else [],
		"boxes": bx, "circles": ci, "gates": gates, "gate_side": base.gate_side.duplicate(), "gate_w": base.gate_w.duplicate(),
		"boss": [base.boss.x + dx, base.boss.y + dy], "miniboss": [base.miniboss.x + dx, base.miniboss.y + dy], "start": [start.x, start.y],
		"hall_h": base.hall_h, "water_h": base.water_h, "wet_all": base.wet_all}
	# what the game and the picture need of the plan: paths, events, the way down, the places, the ground map
	var patches: Array = []
	for e in paint:                                # patches over the boss block are left out (w3g_ground)
		if e[1] + e[3] > block[0] and e[1] - e[3] < block[2] and e[2] + e[3] > block[1] and e[2] - e[3] < block[3]:
			continue
		patches.append(e)
	d["gen"] = {"key": key, "seed": seed_value, "stage": stage, "paths": paths, "events": events, "portal": portal, "sites": sites,
		"patches": patches, "path_ch": int(st["path_ch"]), "block": block, "src": src, "dx": dx, "dy": dy, "doors": doors,
		"bc": bc, "sc": sc, "closure": st["closure"], "closure_s": st["closure_s"], "fire": st["fire"]}
	if st["wall"] == "waves":
		d["gen"]["pits"] = pits
		d["gen"]["rim_ch"] = int(st["rim_ch"])
		d["gen"]["rim_all"] = false
	d["gen"]["vistas"] = vistas
	d["gen"]["ravines"] = ravines
	if st["wall"] == "isles":
		d["gen"]["isles"] = isles
	if not rel.is_empty():
		d["map"]["relief"] = rel
	d["gen"]["wonders"] = wonders
	if not voids.is_empty() or not panes.is_empty():
		d["gen"]["voids"] = voids
		d["gen"]["panes"] = panes
		d["gen"]["rim_ch"] = int(st.get("rim_ch", -1))
	return d
