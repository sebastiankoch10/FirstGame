class_name WorldView
extends Node3D
## Everything of the world that is not an effect: stage, lights, water, the figures of hero and horde with their
## contact shadows, hostile shots, danger areas on the ground and the particles of experience. Reads the game logic,
## never changes it.

const BLOB := preload("res://shaders/blob.gdshader")
const ORB := preload("res://shaders/fx_orb.gdshader")
const AREA := preload("res://shaders/fx_area.gdshader")
## The horde of each world, by role (Horde.K_WARRIOR, K_SCOUT, K_GUARD), as in the template: skeletons in the forest
## and in the castle, the Laubpavian in all three roles in the temple (level_horde_art); in the Versunkener Tempel the
## Laubpavian is the fighter, scouts and guards are skeletons (the choice of 21.12.2026, open). The forest of the late levels
## also holds fairy, snake and wisp (FOREST_FIGURES). All of them are painted figures at the resolution of the screen, drawn at half size: one
## image pixel is one screen pixel (PAINT_K in GameMaker).
const HORDE_FIGURES := {
	"wald": ["skeleton_warrior", "skeleton_scout", "skeleton_guard"],
	"tempel": ["baboon", "baboon", "baboon"],
	"schrein": ["baboon", "skeleton_scout", "skeleton_guard"],
	"nebelgrat": ["skeleton_warrior", "skeleton_scout", "skeleton_guard"],
	"goldstadt": ["jackal_guard", "temple_scorpion", "crocodile_breaker"],   # Schakalwache fights, Tempelskorpion is the scout, Krokodilbrecher the guard
	"glaswueste": ["glass_scorpion", "storm_lizard", "ember_stoker"],        # Glasskorpion fights, Blitzechse is the scout, Glutschuerer the guard
}
## The light of a world beside the night of the Versunkener Tempel (its coral lights and water carry that picture):
## ambient colour and energy, colour of the sky, fog colour and density, exposure, sun or moon (colour, energy, angles,
## sheen). The forest and the temple keep the night of the template, each bright enough to read the floor as in the
## style probe of its kit (stilprobe/vorschau_1: the temple's stone is lighter than the forest floor, so its light is
## lower); the castle has the cool day of w3_light_profile "nebelgrat".
const LIGHT_PROFILES := {
	# the forest: a clear night of late summer, moonlight like water, teal haze that gathers in the ravine (deep)
	"forest": {"ambient": [Color(0.44, 0.58, 0.72), 0.95], "sky": Color(0.01, 0.022, 0.035), "fog": [Color(0.05, 0.12, 0.16), 0.003],
		"exposure": 1.0, "sun": [Color(0.74, 0.86, 1.0), 1.25, Vector3(-48.0, -40.0, 0.0), 0.15], "deep": [-2.2, 0.05], "sat": 0.96},
	# the clearing in the moor (Zwischenlevel): the forest's night, greener and closer; WorldChange takes it on from there
	"moor": {"ambient": [Color(0.38, 0.56, 0.66), 0.95], "sky": Color(0.006, 0.02, 0.026), "fog": [Color(0.03, 0.12, 0.13), 0.0030],
		"exposure": 1.0, "sun": [Color(0.70, 0.92, 0.92), 1.2, Vector3(-48.0, -40.0, 0.0), 0.15], "deep": [-2.2, 0.05], "sat": 0.98},
	# the temple: an early summer morning after the forest's night, low warm sun over cool shade, mist in the courts
	"temple": {"ambient": [Color(0.56, 0.66, 0.76), 0.82], "sky": Color(0.03, 0.06, 0.07), "fog": [Color(0.40, 0.47, 0.46), 0.0035],
		"exposure": 0.98, "sun": [Color(1.0, 0.86, 0.64), 1.45, Vector3(-36.0, -58.0, 0.0), 0.2], "sat": 1.02},
	# the sunken temple: a clear afternoon by the sea; it goes on to a rose dusk and a night under the moon
	"lagoon": {"ambient": [Color(0.52, 0.66, 0.82), 0.66], "sky": Color(0.10, 0.19, 0.24), "fog": [Color(0.36, 0.54, 0.62), 0.0022],
		"exposure": 0.80, "sun": [Color(1.0, 0.93, 0.80), 1.4, Vector3(-46.0, -42.0, 0.0), 0.3], "sat": 1.0},
	# the castle over the clouds: a cool clear morning; it goes on to a burning evening and a night of northern lights
	"ridge": {"ambient": [Color(0.50, 0.58, 0.74), 0.62], "sky": Color(0.60, 0.69, 0.80), "fog": [Color(0.66, 0.74, 0.84), 0.0030],
		"exposure": 0.92, "sun": [Color(1.0, 0.93, 0.82), 1.45, Vector3(-40.0, 38.0, 0.0), 0.3], "sat": 1.0},
	"day": {"ambient": [Color(0.46, 0.52, 0.66), 0.45], "sky": Color(0.72, 0.77, 0.82), "fog": [Color(0.72, 0.77, 0.82), 0.004],
		"exposure": 0.7, "sun": [Color(1.0, 0.93, 0.82), 1.5, Vector3(-57.0, 48.0, 0.0), 0.3]},
	# the golden city: a low evening sun from the west (long shadows to the east, warm light on stone and gold), a cool
	# violet sky; deep: the haze of the depth, from this height (metres) down everything sinks into it
	"dusk": {"ambient": [Color(0.5, 0.56, 0.82), 0.8], "sky": Color(0.05, 0.065, 0.12), "fog": [Color(0.115, 0.165, 0.36), 0.002],
		"exposure": 0.9, "sun": [Color(1.0, 0.85, 0.68), 1.35, Vector3(-34.0, -72.0, 0.0), 0.25], "deep": [-3.0, 0.085], "sat": 0.92},
	# the desert of glass: a night of thunder, violet light from the clouds, a pale moon behind them; the ember under the
	# glass, the lanterns and the flashes (StormView) carry the picture
	"storm": {"ambient": [Color(0.42, 0.42, 0.72), 0.62], "sky": Color(0.014, 0.013, 0.03), "fog": [Color(0.05, 0.045, 0.1), 0.004],
		"exposure": 1.15, "sun": [Color(0.66, 0.66, 1.0), 0.95, Vector3(-52.0, -38.0, 0.0), 0.35]},
}
## The guardian of the guard places of a run (Horde.K_GUARDIAN, guardian_level_kind): the Wurzelwaechter in the forest,
## the stone guard of the temple in the temples, the castle and the desert of glass, the Goldener Stadtwaechter in the
## golden city; those two are painted (GUARDIAN_PAINTED), statues until they rise.
const GUARDIAN_FIGURE := {"wald": "guardian_wald", "tempel": "guardian_temple", "schrein": "guardian_temple", "nebelgrat": "guardian_temple",
	"goldstadt": "golden_guard", "glaswueste": "guardian_temple"}
const GUARDIAN_PAINTED := ["golden_guard", "guardian_temple"]
const CRUMBLE := 0.85             # seconds the stone guard needs to fall into his stones, he dissolves at the end of it
## whose swing glints: the blade of a skeleton (the Laubpavian strikes in eight pictures), the guardian; of the running world
static var horde_blade: Array = [false, true, true, true]
## The other creatures of the forest (Horde.K_FAIRY ..), painted figures like the skeletons; only the forest has them.
const FOREST_FIGURES := ["forest_fairy", "forest_snake", "forest_wisp", "forest_wisp_great"]
## The soft light of a wisp's flame (figures are cut hard, a glow in their pictures would be a disc): kind -> height of the
## flame above its foot, width of the shine behind the body and of the flame's own before it, in pixels; how strong they are
## in each picture of its cast.
const WISP_LIGHT := {Horde.K_WISP: [72.0, 150.0, 62.0], Horde.K_WISP_GREAT: [128.0, 260.0, 112.0]}
const WISP_CAST := [0.3, 0.16, 0.06, 0.06, 1.3, 1.15, 0.75, 0.45]
const WISP_COL := Color(0.28, 0.86, 0.90)
const WISP_GLOW := preload("res://shaders/wisp_light.gdshader")
const KIND_CAP := [320, 320, 160, 4, 64, 96, 64, 8]
const ACTIONS := ["idle", "walk", "attack", "hurt", "death"]
const WALK_RATE := [10.0, 13.0, 7.5, 6.0, 10.0, 10.0, 8.0, 8.0]
const BLOB_SIZE := [0.55, 0.5, 0.72, 1.25, 0.45, 0.5, 0.5, 0.9]
const HERO_LIGHT_HUE := 0.4         # coloured light tints the heroine less than the world: hit by fire she keeps her own colours
const SHOT_COL := [Color(1.6, 0.85, 2.8), Color(1.1, 2.0, 1.85), Color(1.3, 2.4, 0.45),
	Color(2.7, 1.15, 0.28), Color(0.75, 1.75, 2.7), Color(2.6, 2.2, 2.05), Color(1.6, 0.5, 1.15), Color(1.1, 0.8, 0.32), Color(1.15, 0.34, 0.12),
	Color(1.3, 0.05, 0.17), Color(1, 1, 1)]   # the shots of the bosses; a leaf is a body (FoeCraft): Shots.FAM_DARK, FAM_WIND, FAM_POISON, FAM_FIRE, FAM_ICE, FAM_PEARL, FAM_GLASS, FAM_STAR, FAM_ROSE, FAM_DIRGE, FAM_LEAF
const SHOT_LIGHT := 0.45   # K83: hostile orbs keep their colour and do not burn out
const SHOT_SIZE := [1.05, 0.95, 1.15, 0.97, 0.75, 0.85, 0.6, 0.35, 0.3, 0.8, 0.0]   # the orbs and gusts of a boss are larger (radius 13 in GameMaker, the spit 16, the witches' 12 and 9, the pearls 10); a shard of glass, a star and a rose are painted, their glow smaller
const AREA_COL := {"forest_fairy": Color(0.62, 0.95, 0.3), "forest_wisp": Color(0.45, 0.85, 1.0)}
const HEAVY_COL := Color(1.0, 0.3, 0.12)
const XP_COL := Color(1.9, 1.35, 0.5, 1.0)
const PICKUP_COL := {"heal": Color(1.0, 0.22, 0.3), "bomb": Color(1.0, 0.55, 0.12), "magnet": Color(0.38, 0.94, 0.9), "chest": Color(1.0, 0.8, 0.38)}
## The Arkanistin and her fox: painted at the resolution of the screen like the horde, their pictures on several atlas
## pages (import_assets.py, FigurePages).
const SAMURAI := ["samurai_1", "samurai_2"]
const ARCANIST := ["arcanist_a", "arcanist_b", "arcanist_c", "arcanist_d", "arcanist_e", "arcanist_f"]
const FOX := ["fox_a", "fox_b"]
## The drawn direction of each of the eight facings of a figure of five directions (the right side is mirrored).
const DRAWN5 := ["left", "up_left", "up", "up_left", "left", "down_left", "down", "down_left"]
## Her run and her fox's follow the ground covered (K77, step_sync): one cycle in world units, the picture where a
## new run starts, and per drawn direction the shift (image pixels) that keeps the body of each picture in place.
const ARC_RUN_LEN := 99.15        # 198.29 image pixels at half size
const ARC_RUN_P0 := 0.875
const ARC_RUN_OX := {"down": [-5, -3, 2, 0, 1, -2, 4, 1], "down_left": [-24, -7, -6, 33, -9, -5, -8, 26], "left": [0, -6, 24, -51, 9, -1, 25, -7],
	"up": [-3, 5, 4, -9, -2, 3, 2, 1], "up_left": [-5, -5, 27, -1, -13, -15, 22, -10]}
const FOX_RUN_OX := {"down": [-2, -2, 0, 3, 0, 2, 1, -1], "down_left": [-8, 0, -1, -11, -2, 7, 16, -3], "left": [2, 24, 12, -30, 20, -12, 11, -29],
	"up": [-1, -6, -7, -6, -5, 16, 2, 8], "up_left": [11, 13, 2, -8, 5, -12, -13, 2]}

var sim: Sim
var hero_batch := FigurePages.new()
var dodge := DodgeView.new()            # what a perfect dodge looks like
var hero_ghost := FigurePages.new()      # her figure and a pale line where enemies or walls cover her
var living: LivingHero                   # the life in the Samurai's figure (null for the Arkanistin and with `nolife`)
var life := true                         # false: the Samurai as she was before LivingHero (option nolife: films side by side)
var fox_batch: FigurePages               # the Arkanistin's fox, made only for her
var mage := false                        # she is the Arkanistin
var batches: Array = []           # one per enemy kind
var tables: Array = []            # per kind: pose cells by action and facing
var blobs := MultiMeshInstance3D.new()
var shots := MultiMeshInstance3D.new()
var motes := MultiMeshInstance3D.new()
var wisp_lights: MultiMesh = null  # the light of the wisps, only in the forest
var areas := MultiMeshInstance3D.new()
var boss_view := BossView.new()   # the bosses: figures, the matter of their attacks, cauldrons
const PICKUP_SHAPE := {"heal": "flask", "bomb": "bombshell", "magnet": "horseshoe", "chest": "chest"}
const PICKUP_TONES := {"heal": [Color(0.3, 0.0, 0.04), Color(0.85, 0.08, 0.14), Color(1.0, 0.62, 0.62)],
	"bomb": [Color(0.04, 0.03, 0.05), Color(0.2, 0.17, 0.2), Color(1.0, 0.6, 0.15)],
	"magnet": [Color(0.3, 0.02, 0.05), Color(0.8, 0.12, 0.14), Color(0.8, 0.98, 1.0)],
	"chest": [Color(0.12, 0.06, 0.02), Color(0.5, 0.28, 0.09), Color(1.0, 0.82, 0.3)]}
var pickup_shapes := FxShapes.new()
var _pickup_nodes := {}           # pickup id -> its body
var gear_view := GearView.new()   # the finds of equipment on the ground
var dummy_view: DummyView = null  # the training dummy of the test room (TestRoom)
var atmos := AtmosView.new()      # the air: motes, fireflies, pools of the shafts (weather and atmos_fx)
var storm: StormView = null       # the thunderstorm of the desert of glass
var change := WorldChange.new()   # the change of the world over the run (light, glow, weather)
var rain := RainView.new()         # the shower of the temple
var clouds := CloudView.new()       # the sea of clouds under the castle
var drift := LanternView.new()      # paper lanterns on the water of the sunken temple
var depth := DepthView.new()       # water and creatures in the depth of a generated map
var answer := WorldAnswer.new()   # its answer to the fight (prints, pushes, steps)
var air := AirView.new()          # mist over the ground, light in the air, reflections
var water: Array = []             # the planes of water (StageBuilder.water); rings run through the first
var water_mat: ShaderMaterial     # null in a world without water
var ground: MeshInstance3D
var stage_lights: Array = []
var stage_groups := 0
var moon := DirectionalLight3D.new()
var env := Environment.new()
var _quality_seen := -1           # Settings.stamp the picture of the world was set for
var crumbles := false             # the guardian of this world falls apart (CRUMBLE)
var ghosts: Array = []            # the fallen while they dissolve: {x, y, dir, t, facing, who, scale, elite}
var trail: Array = []             # afterimages of her phase step: {x, y, frame, flip, t}
var time := 0.0
var ripples: Array = []
var ripple_next := 0
var dead_t := 0.0
var land_t := 0.0
var _step_at := 0.0
var _trail_t := 0.0
var _was_air := false
var _run0 := 0.0                  # how far she had walked when her run began
var _was_run := false
var gates := {}                   # gate id -> {wings: [[node, shut transform]], closures: [[node, its place]]} (StageBuilder)
var mist: Array = []              # the sheets of the mist of the closing level (mist.gdshader)
var mist_zone := Vector4(0, 0, 1000, 0)   # centre x, z, radius (m), presence: the edge follows the zone softly (w3 zone)
var gate_t := {}                  # gate -> [seconds since it began to turn, shut]
var sites_built := false          # the pieces of the places of the run stand (once they are placed)
var stage_root: Node3D            # what belongs to the map: built anew on the way down of a generated map
var doors := {}                   # arena (index of its event) -> the closures in its door (mev_door)

## The floor as a small picture for the flat lights on it (shaders/floor_fade.gdshaderinc).
const FLOOR_TEXEL := 12.0          # world units per texel
var _floor_tex: ImageTexture
var _floor_rect := Vector4()

## Puts the floor picture of this world back (another small world wrote its own: TalentPreview).
func apply_floor() -> void:
	RenderingServer.global_shader_parameter_set("floor_map", _floor_tex)
	RenderingServer.global_shader_parameter_set("floor_rect", _floor_rect)
	StageBuilder.relief(sim.map.data)

func _floor_map() -> void:
	var M: WorldMap = sim.map
	var r := M.play.grow(FLOOR_TEXEL * 2.0)
	var w := int(ceilf(r.size.x / FLOOR_TEXEL))
	var h := int(ceilf(r.size.y / FLOOR_TEXEL))
	var data := PackedFloat32Array()
	data.resize(w * h * 2)
	for j in h:
		var y := r.position.y + (j + 0.5) * FLOOR_TEXEL
		for i in w:
			var x := r.position.x + (i + 0.5) * FLOOR_TEXEL
			var k := (j * w + i) * 2
			data[k] = M.floor_h(x, y) / U.UNITS_PER_M
			data[k + 1] = 0.0 if M.blocked_wide(x, y, 1.0) else 1.0
	# the open ground blurred over 5 x 5 texels: light thins out over some 30 units before a wall or a pillar
	for axis in [1, w]:
		var src := data.duplicate()
		for n in w * h:
			var sum := 0.0
			for d in range(-2, 3):
				sum += src[clampi(n + d * axis, 0, w * h - 1) * 2 + 1]
			data[n * 2 + 1] = sum / 5.0
	_floor_tex = ImageTexture.create_from_image(Image.create_from_data(w, h, false, Image.FORMAT_RGF, data.to_byte_array()))
	_floor_rect = Vector4(r.position.x, r.position.y, w * FLOOR_TEXEL, h * FLOOR_TEXEL)
	apply_floor()

func setup(s: Sim) -> void:
	sim = s
	_environment(String(sim.map.data.get("light", "night")))
	if String(sim.map.data.get("light", "")) == "storm":
		storm = StormView.new()
		storm.setup(sim, env, moon)
		add_child(storm)
	change.setup(sim, env, moon, storm)
	add_child(change)
	answer.setup(sim)
	add_child(answer)
	add_child(depth)
	add_child(rain)
	add_child(drift)
	add_child(clouds)
	air.setup(env, moon, sim.map.world)
	add_child(air)
	if storm != null:                  # a stroke of the storm runs through the glass round it
		storm.struck.connect(func() -> void: answer.push_m(storm.struck_at.x, storm.struck_at.z, 1.2))
	_build_stage()
	_floor_map()
	mage = sim.hero.klass == "mage"
	if mage:
		hero_batch.setup(ARCANIST, 10, FigureBatch.PAINTED, 0.5)
		fox_batch = FigurePages.new()
		fox_batch.setup(FOX, 1, FigureBatch.PAINTED, 0.5)
		add_child(fox_batch)
	else:
		hero_batch.setup(SAMURAI, 10, LivingHero.FIGURE if life else FigureBatch.PAINTED, 0.5)
	hero_batch.tune("light_hue", HERO_LIGHT_HUE)
	var figures: Array = HORDE_FIGURES.get(sim.map.world, HORDE_FIGURES["schrein"])
	horde_blade = []
	for f in figures:
		horde_blade.append(String(f).begins_with("skeleton") or String(f) == "jackal_guard")
	for k in figures.size():
		var b := FigureBatch.new()
		b.setup(figures[k], KIND_CAP[k], FigureBatch.PAINTED, 0.5)
		batches.append(b)
		tables.append(b.table(ACTIONS))
		add_child(b)
	var gb := FigureBatch.new()                # the guardian: rests and rises facing down (rows 0 and 5)
	var guardian: String = GUARDIAN_FIGURE.get(sim.map.world, "guardian_temple")
	crumbles = guardian == "guardian_temple"
	gb.setup(guardian, KIND_CAP[Horde.K_GUARDIAN], FigureBatch.PAINTED if guardian in GUARDIAN_PAINTED else FigureBatch.SHADER, 0.5)
	batches.append(gb)
	tables.append(gb.table(ACTIONS + ["awaken"]))
	horde_blade.append(true)
	add_child(gb)
	if sim.map.world == "wald" or sim.room != null:
		for k in FOREST_FIGURES.size():
			var fb := FigureBatch.new()
			fb.setup(FOREST_FIGURES[k], KIND_CAP[Horde.K_FAIRY + k], FigureBatch.PAINTED, 0.5)
			batches.append(fb)
			tables.append(fb.table(ACTIONS))
			horde_blade.append(false)
			add_child(fb)
		wisp_lights = _wisp_multimesh(2 * (int(KIND_CAP[Horde.K_WISP]) + int(KIND_CAP[Horde.K_WISP_GREAT])))
	for k in batches.size():                   # the same figures once more, for the time the clock of the run stands
		var who: String = guardian if k == Horde.K_GUARDIAN else (figures[k] if k < figures.size() else FOREST_FIGURES[k - Horde.K_FAIRY])
		var sb := FigureBatch.new()
		sb.setup(who, KIND_CAP[k], FigureBatch.STILL, 0.5)
		stills.append(sb)
		add_child(sb)
	add_child(hero_batch)
	hero_ghost.setup(ARCANIST if mage else SAMURAI, 1, FigureBatch.GHOST if mage or not life else LivingHero.GHOST, 0.5)
	add_child(hero_ghost)
	dodge.setup(sim, ARCANIST if mage else SAMURAI)
	add_child(dodge)
	if not mage and life:
		living = LivingHero.new()
		living.setup(SAMURAI, hero_batch, hero_ghost, self)
	blobs.multimesh = _flat_multimesh(BLOB, 360, -2, false)
	add_child(blobs)
	var area_mat := ShaderMaterial.new()
	area_mat.shader = AREA
	area_mat.set_shader_parameter("noise_tex", load("res://assets/fx/noise.png"))
	areas.multimesh = _flat_multimesh(AREA, 192, -1, true, area_mat)
	add_child(areas)
	shots.multimesh = _orb_multimesh(Shots.CAP + 8, 1.0)
	((shots.multimesh.mesh as QuadMesh).material as ShaderMaterial).set_shader_parameter("pull", 0.05)   # a shot lies at the depth of its ground: behind her it is behind her
	add_child(shots)
	motes.multimesh = _orb_multimesh(900, 0.0)
	((motes.multimesh.mesh as QuadMesh).material as ShaderMaterial).set_shader_parameter("hot", 0.5)   # particles show their element
	add_child(motes)
	boss_view.setup(sim, self)
	add_child(boss_view)
	gear_view.setup(sim)
	add_child(gear_view)
	pickup_shapes.setup(self)
	if sim.room != null:
		dummy_view = DummyView.new()
		dummy_view.setup(sim, self)
		add_child(dummy_view)
	atmos.setup(sim)
	add_child(atmos)
	for n in [blobs, areas, shots, motes]:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 60, 400))

## The map: its kit parts and lights, the mist of the closing level, its ground and water.
func _build_stage() -> void:
	stage_root = Node3D.new()
	stage_root.name = "Level"
	add_child(stage_root)
	var built := StageBuilder.build(stage_root, sim.map.data)
	stage_lights = built["lights"]
	stage_groups = built["groups"]
	gates = built["gates"]
	mist = []
	mist_zone = Vector4(0, 0, 1000, 0)
	gate_t = {}
	_mist_setup()
	ground = StageBuilder.ground(stage_root, sim.map.data)
	if storm != null:
		storm.stage(ground)
	water = StageBuilder.water(stage_root, sim.map.data)
	water_mat = null if water.is_empty() else (water[0] as MeshInstance3D).mesh.surface_get_material(0)
	air.water = water
	air.apply()
	ripples = []
	ripple_next = 0
	for i in 12:
		ripples.append(Vector4(0, 0, -100, 0))
	sites_built = false
	doors = {}
	change.stage()
	answer.stage()
	depth.setup(sim)
	rain.setup(sim)
	drift.setup(sim)
	clouds.setup(sim)

## The portal leads to a new map (stage_next): what stood on the old map goes, the new one stands.
func rebuild_stage() -> void:
	stage_root.queue_free()
	ghosts.clear()
	trail.clear()
	_mote_h.clear()
	_build_stage()

func _flat_multimesh(shader: Shader, cap: int, priority: int, custom: bool, mat: ShaderMaterial = null) -> MultiMesh:
	if mat == null:
		mat = ShaderMaterial.new()
		mat.shader = shader
	mat.render_priority = priority
	var plane := PlaneMesh.new()
	plane.size = Vector2(1, 1)
	if custom:                         # danger areas follow the ground they lie on (relief.gdshaderinc)
		plane.subdivide_width = 10
		plane.subdivide_depth = 10
	plane.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = custom
	mm.mesh = plane
	mm.instance_count = cap
	mm.visible_instance_count = 0
	return mm

func _wisp_multimesh(cap: int) -> MultiMesh:
	var mat := ShaderMaterial.new()
	mat.shader = WISP_GLOW
	mat.set_shader_parameter("noise_tex", load("res://assets/fx/noise.png"))
	var quad := QuadMesh.new()
	quad.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = cap
	mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 400))
	add_child(node)
	return mm

## The two lights of the n-th wisp, of kind k: foot and lift as in FigureBatch.add, act and fr what its body shows, own its
## own number, covers 1 when the heroine stands behind it: then it must not outshine her.
func _wisp_light(n: int, k: int, foot: Vector3, lift: float, size: float, act: int, fr: int, own: int, covers: float) -> void:
	var strong := 0.3 + 0.06 * sin(time * 9.0 + own)
	if act == Horde.A_ATTACK:
		strong = WISP_CAST[mini(fr, 7)]
	elif act == Horde.A_HURT:
		strong = 0.05
	var L: Array = WISP_LIGHT[k]
	strong *= 1.0 - 0.8 * covers
	var c := WISP_COL.srgb_to_linear()
	for near in 2:
		var wide: float = L[1 + near] * size
		wisp_lights.set_instance_transform(n * 2 + near, Transform3D(Basis.from_scale(Vector3(wide, wide * (1.0 + 0.25 * near), wide)), foot))
		wisp_lights.set_instance_color(n * 2 + near, Color(c.r, c.g, c.b, strong * (1.0 + 0.8 * near)))
		wisp_lights.set_instance_custom_data(n * 2 + near, Color(fmod(own * 0.618, 1.0), L[0] * size + lift * 2.0, near, 0))

func _orb_multimesh(cap: int, rim: float) -> MultiMesh:
	var mat := ShaderMaterial.new()
	mat.shader = ORB
	mat.set_shader_parameter("rim", rim)
	if rim > 0.5:                                # K83: a hostile orb keeps its colour, no white-hot middle
		mat.set_shader_parameter("hot", 0.3)
	mat.render_priority = 1
	var quad := QuadMesh.new()
	quad.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = quad
	mm.instance_count = cap
	mm.visible_instance_count = 0
	return mm

## The light of the world: the night of the forest and the temples (little light from the sky, so that fire and effects
## carry the picture), or the cool day of the castle (w3_light_profile "nebelgrat": the sun high in the south-east, so
## the shadows of walls fall to the north-west, away from the camera; a pale sky, the valley of mist beyond the cliffs).
func _environment(light: String) -> void:
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.004, 0.008, 0.016)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.36, 0.46, 0.66)
	env.ambient_light_energy = 0.3
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.tonemap_exposure = 1.15
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_strength = 1.0
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.4
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.ssao_enabled = true
	env.ssao_radius = 0.7
	env.ssao_intensity = 2.0
	env.fog_enabled = true
	env.fog_light_color = Color(0.04, 0.07, 0.12)
	env.fog_density = 0.008
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.14
	env.adjustment_saturation = 1.05
	moon.light_color = Color(0.62, 0.74, 1.0)
	moon.light_energy = 0.9
	moon.rotation_degrees = Vector3(-50.0, -32.0, 0.0)   # from the south-west: shadows fall away from the camera
	moon.light_specular = 0.0
	var P: Dictionary = LIGHT_PROFILES.get(light, {})
	if P.has("ambient"):
		env.ambient_light_color = P["ambient"][0]
		env.ambient_light_energy = P["ambient"][1]
		env.background_color = P["sky"]
		env.fog_light_color = P["fog"][0]
		env.fog_density = P["fog"][1]
		env.tonemap_exposure = P["exposure"]
		moon.light_color = P["sun"][0]
		moon.light_energy = P["sun"][1]
		moon.rotation_degrees = P["sun"][2]
		moon.light_specular = P["sun"][3]
	if P.has("deep"):
		env.fog_height = P["deep"][0]
		env.fog_height_density = P["deep"][1]
	if P.has("sat"):
		env.adjustment_saturation = P["sat"]
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	moon.shadow_enabled = true
	# one shadow map up to 36 m from the camera (K81 package 7, load test): the camera looks down from 22.6 m and the
	# farthest ground of the picture lies about 29 m away; four splits up to 70 m drew every caster about 12 000
	# times a picture (with 150 enemies under 50 pictures a second) and looked the same
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	moon.directional_shadow_max_distance = 36.0
	moon.shadow_blur = 1.5
	add_child(moon)

## A ring through the water at a ground point of the game logic. strength 1 = the impact of a fireball.
func ripple(x: float, y: float, strength: float) -> void:
	if water_mat == null or sim.map.is_dry(x, y):
		return
	var p := U.to3(x, y)
	ripples[ripple_next] = Vector4(p.x, p.z, time, strength)
	ripple_next = (ripple_next + 1) % 12
	water_mat.set_shader_parameter("ripples", ripples)

## At the end of the story they lie down instead of falling (Finale): slowly, without a blow, and they stay for a while.
func lie_down(e: Dictionary) -> void:
	ghosts.append({"x": e["x"], "y": e["y"], "dir": 0.0, "t": 0.0, "facing": e["facing"], "who": e["who"], "scale": e["scale"], "elite": false, "rest": true})

func add_ghost(e: Dictionary) -> void:
	if ghosts.size() < 80:
		ghosts.append({"x": e["x"], "y": e["y"], "dir": e["dir"], "t": 0.0, "facing": e["facing"], "who": e["who"], "scale": e["scale"], "elite": e["elite"]})

## Height of the ground a thing lies on: the floor, or the water's surface where water stands (metres).
func ground_m(x: float, y: float) -> float:
	var fh := sim.map.surface_h(x, y)
	return fh / U.UNITS_PER_M

## Where the crowns of trees and the overhangs thin out (fade_part.gdshader): her middle in the picture of the camera
## (w3_fade_point: 40 units over her feet, 0.46 half heights, strength 0.92).
func clear_round_hero(cam: Camera3D) -> void:
	var vp := cam.get_camera_projection() * Projection(cam.get_camera_transform().affine_inverse())
	var p := U.to3(sim.hero.x, sim.hero.y, sim.map.floor_h(sim.hero.x, sim.hero.y) + 40.0 + sim.hero.jump_height)
	var c := vp * Vector4(p.x, p.y, p.z, 1.0)
	var size := cam.get_viewport().get_visible_rect().size
	RenderingServer.global_shader_parameter_set("clear_vp", vp)
	RenderingServer.global_shader_parameter_set("clear_aspect", size.x / maxf(1.0, size.y))
	RenderingServer.global_shader_parameter_set("hero_clear", Vector4(c.x / c.w, c.y / c.w, 0.46, 0.92) if c.w > 0.0 else Vector4())
	# her own effects give way to her figure (hero_front.gdshaderinc): the middle of her body in the picture and the
	# distance of her sheet, which figure.gdshader pulls half a metre toward the camera
	var foot := U.to3(sim.hero.x, sim.hero.y, sim.map.floor_h(sim.hero.x, sim.hero.y))
	var seen := cam.get_camera_transform().affine_inverse() * foot
	var f := vp * Vector4(foot.x, foot.y, foot.z, 1.0)
	RenderingServer.global_shader_parameter_set("clear_foot", Vector2(foot.y, f.w))
	var on := f.w > 0.0 and seen.length() > 1.0
	var lift := sim.hero.jump_height / 270.0       # art pixels, two screen pixels each, of 540 to half the picture
	RenderingServer.global_shader_parameter_set("hero_front",
		Vector4(f.x / f.w, f.y / f.w + 0.12 + lift, -seen.z * (seen.length() - 0.5) / seen.length(), 1.0) if on else Vector4())

func update(dt: float) -> void:
	time += dt
	# the shadows reach as far as the picture while the camera stands back for a vista (camera_rig.wide)
	moon.directional_shadow_max_distance = 36.0 * U.view_k
	if _quality_seen != Settings.stamp:
		_quality_seen = Settings.stamp
		Settings.apply_env(env)
		air.apply()
	if water_mat != null:
		for w in water:
			((w as MeshInstance3D).mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("now", time)
	var gdt := 0.0 if sim.paused() else dt
	if sim.inter != null and not water.is_empty():       # the lake of a Zwischenlevel rises
		(water[0] as MeshInstance3D).position.y = sim.map.water_h / U.UNITS_PER_M
	change.update(gdt)
	depth.update(gdt)
	rain.update(gdt, float(change.now.get("blow", 0.0)))
	drift.update(gdt, change.glow)
	answer.update(gdt)
	# the lamps of the stage: brighter as the world darkens (WorldChange), some as she comes near (WorldAnswer), fire flickers
	var hero3 := U.to3(sim.hero.x, sim.hero.y)
	air.update(gdt, Vector3(hero3.x, ground_m(sim.hero.x, sim.hero.y), hero3.z))
	for l in stage_lights:
		var b: float = float(l.get_meta("base")) * change.lamps * answer.near(l, hero3) * (1.0 + change.pulse * 1.6)
		if l.get_meta("kind") == "licht_feuer":
			b *= 0.9 + 0.1 * sin(time * 11.0 + l.position.x) + 0.06 * sin(time * 23.0 + l.position.z * 3.0)
		l.light_energy = b
	var nb := _hero(dt)
	nb = _horde(dt, nb)
	blobs.multimesh.visible_instance_count = nb
	_shots()
	_motes()
	_areas()
	boss_view.update(dt)
	if storm != null:
		storm.update(dt)
	gear_view.update(dt, ground_m)
	if dummy_view != null:
		dummy_view.update(dt)
	_mist(dt)
	_gates(gdt)
	if not sites_built and sim.places.placed:
		_sites()

# ---------------------------------------------------------------- the mist of the last scene, the gates of the boss place

const MIST_COL := {"night": Color(0.2, 0.14, 0.3), "day": Color(0.44, 0.4, 0.52)}   # w3 mist_col; Nebelgrat: day
const MIST_SHEETS := [[0.3, 1.0], [0.8, 0.85], [1.4, 0.55], [2.2, 0.3]]   # height (m), share: the upper ones thinner, so figures stay readable
const REST_FALL := 1.1            # lie_down: seconds until one lies, how long it stays and how long it takes to fade
const REST_STAY := 8.0
const REST_FADE := 3.0
const MIST_SHARE := 0.5           # with the shares of the sheets and the noise about the strength .62 of the template on the ground

## The sheets of the mist over the whole level, out until the end of the story (Finale).
func _mist_setup() -> void:
	var noise: Texture2D = load("res://assets/fx/noise.png")
	var col: Color = MIST_COL["day" if String(sim.map.data.get("light", "night")) in ["day", "ridge"] else "night"]
	var mid := U.to3(U.size * 0.5, U.size * 0.5)
	for k in MIST_SHEETS.size():
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shaders/mist.gdshader")
		mat.set_shader_parameter("col", col)
		mat.set_shader_parameter("alpha", MIST_SHARE * MIST_SHEETS[k][1])
		mat.set_shader_parameter("layer", float(k))
		mat.set_shader_parameter("noise_tex", noise)
		mat.render_priority = 0          # after the water and the danger areas, before shots and effects (1, 2): they stay readable
		var plane := PlaneMesh.new()
		plane.size = Vector2(1, 1) * (U.size / U.UNITS_PER_M + 16.0)
		plane.material = mat
		var m := MeshInstance3D.new()
		m.mesh = plane
		m.position = Vector3(mid.x, MIST_SHEETS[k][0], mid.z)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.sorting_offset = 50.0 + k      # drawn after the water of the same priority, the lower sheets first
		m.visible = false
		stage_root.add_child(m)
		mist.append(m)

## The mist comes and goes in 1.5 s and its edge follows the zone softly (w3 zone: lerp with 1 - 0.03^dt).
func _mist(dt: float) -> void:
	var C := sim.course
	var on := sim.story.telling()
	if on:
		var cm := U.to3(C.c.x, C.c.y)
		var r := C.zone_r / U.UNITS_PER_M
		mist_zone = Vector4(cm.x, cm.z, r if mist_zone.w <= 0.0 else lerpf(mist_zone.z, r, 1.0 - pow(0.03, dt)), mist_zone.w)
	mist_zone.w = clampf(mist_zone.w + (dt if on else -dt) / 1.5, 0.0, 1.0)
	for m in mist:
		m.visible = mist_zone.w > 0.01
		if m.visible:
			((m as MeshInstance3D).mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("zone", mist_zone)

const GATE_SHUT := 0.62           # seconds a gate takes to shut, and to open
const GATE_OPEN := 1.1
const GATE_RISE := 3.4            # metres a closure (bars, rubble, a portcullis) comes down from

## The gates of the boss place turn: wings swing and slam, closures fall into the opening; opened they go the same way.
func _gates(dt: float) -> void:
	for id: String in gate_t.keys():
		var st: Array = gate_t[id]
		var span := GATE_SHUT if st[1] else GATE_OPEN
		st[0] += dt
		var p := clampf(float(st[0]) / span, 0.0, 1.0)
		var k := p * p * p if st[1] else 1.0 - (1.0 - p) * (1.0 - p) * (1.0 - p)      # it slams, and swings open gently
		var shut := k if st[1] else 1.0 - k
		var G: Dictionary = gates.get(id, {})
		for w in G.get("wings", []):
			(w[0] as Node3D).transform = (w[2] as Transform3D).interpolate_with(w[1], shut)
		for n in G.get("closures", []):
			(n[0] as Node3D).visible = shut > 0.02
			(n[0] as Node3D).position = n[1] + Vector3(0, GATE_RISE * (1.0 - shut), 0)
		if p >= 1.0:
			gate_t.erase(id)

## The pieces of the kit at the places of the run that have one (run_progress_w3_sites): each where its place lies,
## turned as built, with one light at the middle of its markers.
func _sites() -> void:
	sites_built = true
	var S: Dictionary = sim.map.data.get("sites", {})
	for o in sim.places.list:
		if String(o["site"]) == "":
			continue
		var info: Dictionary = S[o["kind"]]
		var mx: float = (float(o["x"]) - U.WORLD_HALF) / U.UNITS_PER_M
		var my: float = (U.WORLD_HALF - float(o["y"])) / U.UNITS_PER_M
		var mz: float = sim.map.floor_h(o["x"], o["y"]) / U.UNITS_PER_M
		StageBuilder.piece(stage_root, sim.map.data, info["p"], {"pos": [mx, my, mz], "rot": 0.0})
		var l = info.get("light")
		if l is Dictionary:
			var lp: Array = l["pos"]
			var o3 := StageBuilder.light({"kind": l["kind"], "pos": [mx + float(lp[0]), my + float(lp[1]), mz + float(lp[2])]})
			stage_root.add_child(o3)
			stage_lights.append(o3)

## The door of an arena shuts or opens (mev_door_close, mev_door_open): while its guardian fights the closure of the
## kit stands in it, 1.12 wide, turned across the door; wings of a gate stand as two, 80 to either side.
func _door(e: Dictionary) -> void:
	var i: int = e["i"]
	for n in doors.get(i, []):
		(n as Node).queue_free()
	doors.erase(i)
	if not e["shut"]:
		return
	var G: Dictionary = sim.map.data.get("gen", {})
	var a: float = e["door"]
	var x: float = e["x"]
	var y: float = e["y"]
	var nm: String = G.get("closure_s" if U.ldy(1.0, a) > 0.25 else "closure", "")
	var pieces := [[nm, x, y, 1.12]]
	if nm == "tor_fluegel":
		pieces = [["tor_fluegel_links", x + U.ldx(80.0, a + 90.0), y + U.ldy(80.0, a + 90.0), 1.0],
			["tor_fluegel_rechts", x + U.ldx(80.0, a - 90.0), y + U.ldy(80.0, a - 90.0), 1.0]]
	var list: Array = []
	for q in pieces:
		var m := MapGen.to_m(q[1], q[2])
		var k: float = q[3]
		var n := StageBuilder.piece(stage_root, sim.map.data, q[0], {"pos": [m[0], m[1], sim.map.floor_h(q[1], q[2]) / U.UNITS_PER_M],
			"rot": a + 90.0, "scale": [k, k, 1.0]})
		if n != null:
			list.append(n)
	doors[i] = list

## A gate of the boss place shuts or opens (Course._gates): _gates turns it.
func handle(e: Dictionary) -> void:
	answer.handle(e)
	dodge.handle(e)
	if e["t"] == "mev_door":
		_door(e)
		return
	if e["t"] == "gate_shut" or e["t"] == "gate_open":
		var info: Array = sim.map.data.get("gate_info", [])
		var i: int = e["gate"]
		if i >= 0 and i < info.size():
			gate_t[String(info[i]["id"])] = [0.0, e["t"] == "gate_shut"]

# ---------------------------------------------------------------- the hero

func _hero(dt: float) -> int:
	var map := sim.map
	var hero := sim.hero
	var H := sim.heavy
	var mm := blobs.multimesh
	hero_batch.begin()
	if sim.course.hidden():
		return _nobody()
	var d8 := U.dir8(hero.facing)
	var c: Array
	var show := "idle"               # what she shows, and facing where
	var show_d := d8
	var frame := 0
	var flip := false
	var step_ox := 0.0
	var running := false
	var air := hero.airborne()
	if _was_air and not air:
		land_t = 0.12
	_was_air = air
	land_t = maxf(0.0, land_t - dt)
	if sim.over and not sim.won:
		dead_t += dt
		show = "death"
		c = hero_batch.cells(show, show_d)
		frame = c[0] + mini(int(c[1]) - 1, int(dead_t / 0.12))
		flip = c[2]
	elif hero.motion == Hero.RISING or hero.motion == Hero.FALLING:
		var p := hero.jump_time / Hero.JUMP_DURATION
		var rising := hero.motion == Hero.RISING
		show = "jump" if rising else "fall"
		show_d = U.dir8(hero.jump_direction)
		c = hero_batch.cells(show, show_d)
		frame = c[0] + clampi(int((p * 2.0 if rising else (p - 0.5) * 2.0) * c[1]), 0, int(c[1]) - 1)
		flip = c[2]
	elif hero.motion == Hero.DIVING:
		show = "dive"
		show_d = U.dir8(hero.dive_direction)
		c = hero_batch.cells(show, show_d)
		frame = c[0] + clampi(int(hero.dive_time * 12.0), 0, int(c[1]) - 1)
		flip = c[2]
	elif hero.dodge_timer > 0.0:
		show = "dodge"
		show_d = U.dir8(hero.dodge_direction)
		c = hero_batch.cells(show, show_d)
		frame = c[0] + clampi(int((1.0 - hero.dodge_timer / Hero.DODGE_DURATION) * c[1]), 0, int(c[1]) - 1)
		flip = c[2]
	elif hero.motion == Hero.SLIDING:
		show = "slide"
		show_d = U.dir8(hero.slide_direction)
		c = hero_batch.cells(show, show_d)
		frame = c[0] + clampi(int(hero.slide_timer / Hero.SLIDE_DURATION * c[1]), 0, int(c[1]) - 1)
		flip = c[2]
	elif hero.hurt_flash > 0.0:
		show = "hurt"
		c = hero_batch.cells(show, show_d)
		frame = c[0]
		flip = c[2]
	elif land_t > 0.0:
		show = "landing"
		c = hero_batch.cells(show, show_d)
		frame = c[0] + clampi(int((1.0 - land_t / 0.12) * c[1]), 0, int(c[1]) - 1)
		flip = c[2]
	elif hero.attack_timer > 0 and (H.on or mage):
		# all nine hits are pictures of her own figure; the held pose of the ninth is its third picture; the
		# Arkanistin raises her staff until the release (Arcane.pose_frame)
		show = "hit%d" % hero.attack_sheet
		show_d = U.dir8(hero.attack_direction)
		c = hero_batch.cells(show, show_d)
		frame = c[0] + clampi(sim.arcane.pose_frame(hero) if mage else H.pose_frame(), 0, int(c[1]) - 1)
		flip = c[2]
	elif hero.moving:
		show = "run"
		c = hero_batch.cells(show, show_d)
		running = true
		if mage:
			if not _was_run:
				_run0 = hero.travel
			var fi := int(fposmod((hero.travel - _run0) / ARC_RUN_LEN + ARC_RUN_P0, 1.0) * int(c[1])) % int(c[1])
			frame = c[0] + fi
			step_ox = float(ARC_RUN_OX[DRAWN5[d8]][fi]) * 0.5 * (-1.0 if c[2] else 1.0)
		elif living != null:
			frame = c[0] + living.run_pose(d8)       # her torso stays one picture, the legs run under it
		else:
			frame = c[0] + int(hero.travel / 14.0) % int(c[1])
		flip = c[2]
	else:
		show = "idle"
		c = hero_batch.cells(show, show_d)
		frame = c[0] + int(time * 4.0) % int(c[1])
		flip = c[2]
	_was_run = running
	var hh := map.floor_h(hero.x, hero.y)
	var pos := U.to3(hero.x + step_ox, hero.y, hh)
	var tint := Color(1, 1, 1, 0)
	if hero.hurt_blink > 0.0 and int(hero.hurt_blink * 12.5) % 2 == 1:
		tint = Color(1.5, 0.78, 0.74, 0)            # the red blink after a hit; her own colours stay, also when a fire hits again and again
	elif hero.guard_time > 0.0:
		tint = Color(1.15, 1.25, 1.6, 0) if int(time * 10.0) % 2 == 0 else Color(1, 1, 1, 0)
	# her phase step leaves pale afterimages
	if hero.dodge_timer > 0.0:
		_trail_t -= dt
		if _trail_t <= 0.0:
			_trail_t = 0.03
			trail.append({"x": hero.x, "y": hero.y, "frame": frame, "flip": flip, "t": 0.0})
	var ti := trail.size() - 1
	while ti >= 0:
		var g: Dictionary = trail[ti]
		g["t"] += dt
		if g["t"] >= 0.2:
			trail.remove_at(ti)
		else:
			var q: float = g["t"] / 0.2
			var th := map.floor_h(g["x"], g["y"])
			hero_batch.add(U.to3(g["x"], g["y"], th), g["frame"], g["flip"], 0.0, 0.0, Color(0.55, 0.75, 1.3, 0), 0.35 + q * 0.6, th <= 0.0 and (living == null or not map.is_dry(g["x"], g["y"])))
		ti -= 1
	var on_legs := false
	if living != null:
		living.step(0.0 if sim.paused() else dt, hero, show, show_d, frame - int(c[0]), moon.global_basis.z)
		on_legs = living.on_legs
		tint.a = living.tilt
		living.cast(pos, frame, flip, hero.jump_height)
	hero_batch.add(pos, frame, flip, 0.0, hero.jump_height, tint, 0.0, hh <= 0.0 and hero.jump_height <= 0.0 and (living == null or not map.is_dry(hero.x, hero.y)), 1.0, false, on_legs)
	# her steps send small rings through the water
	if hero.travel - _step_at > 42.0 and not air:
		_step_at = hero.travel
		ripple(hero.x, hero.y, 0.22)
	hero_batch.end()
	hero_ghost.begin()
	hero_ghost.add(pos, frame, flip, 0.0, hero.jump_height, tint, 0.0, false, 1.0, false, on_legs)
	hero_ghost.end()
	dodge.update(0.0 if sim.paused() else dt, pos, frame, flip, hero.jump_height)
	var shrink := 1.0 - 0.45 * clampf(hero.jump_height / Hero.JUMP_HEIGHT, 0.0, 1.0)
	# as large as the circle that can be hit (hero.gd BODY_R and the edge of a shot), and round on the ground as it is
	var spot := Vector2.ONE * 2.0 * (Hero.BODY_R + Shots.HIT_R) / U.UNITS_PER_M * 1.12 * shrink
	mm.set_instance_transform(0, Transform3D(Basis.from_scale(Vector3(spot.x, 1, spot.y)), U.to3(hero.x, hero.y, hh + 1.2)))
	mm.set_instance_color(0, Color(1, 1, 1, shrink))
	if mage:
		return _fox(1)
	return 1

## She is in a portal (Course.hidden): neither she nor her fox nor their shadows are to be seen.
func _nobody() -> int:
	hero_batch.end()
	hero_ghost.begin()
	hero_ghost.end()
	if living != null:
		living.shadow.begin()
		living.shadow.end()
	if mage:
		fox_batch.begin()
		fox_batch.end()
	trail.clear()
	return 0

## The Arkanistin's fox (Fox): its pose, its run in step with the ground, its leap and its shadow (blob nb).
func _fox(nb: int) -> int:
	var F: Fox = sim.arcane.fox
	var q: Array = F.pose()
	var d8 := U.dir8(F.face)
	var c: Array = fox_batch.cells(q[0], d8)
	var fi := clampi(int(q[1]), 0, int(c[1]) - 1)
	var ox := 0.0
	if q[0] == "run":
		ox = float(FOX_RUN_OX[DRAWN5[d8]][fi % 8]) * 0.5 * (-1.0 if c[2] else 1.0)
	var fh := sim.map.floor_h(F.x, F.y)
	fox_batch.begin()
	fox_batch.add(U.to3(F.x + ox, F.y, fh), int(c[0]) + fi, c[2], 0.0, F.z, Color(1, 1, 1, 0), 0.0, fh <= 0.0 and F.z <= 0.0)
	fox_batch.end()
	var shrink := 1.0 - 0.4 * clampf(F.z / Fox.LEAP_H, 0.0, 1.0)
	var mm := blobs.multimesh
	mm.set_instance_transform(nb, Transform3D(Basis.from_scale(Vector3(0.4 * shrink, 1, 0.18 * shrink)), U.to3(F.x - 2.0, F.y + 2.0, fh + 1.2)))
	mm.set_instance_color(nb, Color(1, 1, 1, 0.8 * shrink))
	return nb + 1

# ---------------------------------------------------------------- the horde

func _horde(dt: float, nb: int) -> int:
	var map := sim.map
	var H := sim.horde
	var mm := blobs.multimesh
	var cap := mm.instance_count
	for b in batches:
		b.begin()
	var view := U.view_rect(sim.hero.x, sim.hero.y, -140.0)
	# every list of the horde is fetched once, not for every figure anew
	var xs := H.x
	var ys := H.y
	var h_flags := H.flags
	var h_kind := H.kind
	var action := H.action
	var facing := H.facing
	var h_ids := H.ids
	var h_clock := H.clock
	var cast_t := H.cast_t
	var attack_time := H.attack_time
	var hitstop := H.hitstop
	var hitstop_x := H.hitstop_x
	var hitstop_y := H.hitstop_y
	var twitch := H.twitch
	var last_dir := H.last_dir
	var frozen := H.frozen
	var rx_el := H.rx_el
	var rx_until := H.rx_until
	var burn_time := H.burn_time
	var slow_time := H.slow_time
	var shock_time := H.shock_time
	var lifts := H.lift
	var flashes := H.flash
	var white := 0.45                              # with runes they are hit so often that they would stay white
	var scales := H.scale
	var packs := H.pack
	var lit := 0
	for i in H.count:
		var ex := xs[i]
		var ey := ys[i]
		if not view.has_point(Vector2(ex, ey)) or h_flags[i] & (Horde.F_BOSS | Horde.F_MINION) != 0:
			continue                               # a boss and its brood are drawn by BossView
		var k := h_kind[i]
		var batch: FigureBatch = batches[k]
		var act := action[i]
		var row := 0
		var fr := 0
		match act:
			Horde.A_WALK:
				row = 1
			Horde.A_ATTACK, Horde.A_HEAVY, Horde.A_FOE:
				row = 2
			Horde.A_HURT:
				row = 3
		var cell: Array = tables[k][row][U.dir8(facing[i])]
		var cnt: int = cell[1]
		if k == Horde.K_GUARDIAN:
			var gp := _guardian_pose(H, i, act)
			cell = gp[0]
			cnt = cell[1]
			fr = gp[1]
			act = -1                               # its picture is chosen
		match act:
			-1:
				pass
			Horde.A_ATTACK when k >= Horde.K_FAIRY and cast_t[i] >= 0.0:
				fr = _cast_frame(cast_t[i], float(Horde.FOREST[k]["warn"]), cnt)
			Horde.A_WALK:
				# every figure starts its walk at its own step, so a troop does not march like copies
				fr = int((h_clock[i] + (h_ids[i] % 16) * 0.13) * WALK_RATE[k] * H.stride(i) * (0.45 if cnt == 2 else 1.0)) % cnt
			Horde.A_ATTACK:
				fr = FigureBatch.strike_frame(attack_time[i]) if cnt >= 8 else (1 if attack_time[i] >= 0.2 else 0)
			Horde.A_HEAVY:
				var S = H.heavies.get(h_ids[i])
				if S == null:
					fr = 0
				elif cnt >= 8:         # the eight pictures of a painted blow: up, the cut, down again (foe_heavy_pose)
					var st: float = S["t"]
					fr = mini(3, int(st / float(S["wind"]) * 4.0)) if S["stage"] == 0 else (4 if S["stage"] == 1 else mini(7, 5 + int(st / Horde.FH_RECOVER * 3.0)))
				else:
					fr = 0 if S["stage"] == 0 else 1
			Horde.A_FOE:
				fr = _foe_frame(h_ids[i], cnt)
			Horde.A_HURT:
				fr = mini(cnt - 1, int(h_clock[i] * 20.0))
			_:
				fr = int(h_clock[i] * (8.0 if cnt >= 8 else 3.0)) % cnt      # a painted idle loops its eight pictures
		# the stop of a hit: the figure stands where it was struck and shakes; a twitch along the blow follows
		if hitstop[i] > 0.0:
			ex = hitstop_x[i] + (2.0 if int(time * 60.0 + h_ids[i]) % 2 == 0 else -2.0)
			ey = hitstop_y[i]
		elif twitch[i] > 0.0:
			var tw := 3.0 * clampf(twitch[i] / 0.1, 0.0, 1.0)
			ex += U.ldx(tw, last_dir[i])
			ey += U.ldy(tw, last_dir[i])
		var eh := map.floor_h(ex, ey)
		var rim := 1 if h_flags[i] & Horde.F_ELITE != 0 else 0
		if rim == 0 and packs[i] != 0:
			rim = 2 if sim.foe_packs.sort_of(packs[i]) == FoePacks.BLUE else 3
		# what an element left on it shows on the figure: ice, fire, frost that clings, the flicker of a shock
		var tint := Color(1, 1, 1, 0)
		if frozen[i] > 0.0:
			tint = Color(0.62, 0.92, 1.4, 0)
		elif rx_el[i] >= 0 and rx_until[i] > sim.time:
			# the state a hit of an ability left: the next element sets its reaction off (rx_status_el); it breathes softly
			var c: Color = _rx_tint(rx_el[i])
			tint = Color(1, 1, 1, 0).lerp(c, 0.75 + 0.25 * sin(time * 5.0 + h_ids[i]))
		elif burn_time[i] > 0.0:
			tint = Color(1.25, 0.9, 0.7, 0)
		elif slow_time[i] > 0.0:
			tint = Color(0.8, 0.96, 1.22, 0)
		elif shock_time[i] > 0.0 and int(time * 30.0 + h_ids[i]) % 3 == 0:
			tint = Color(1.3, 1.22, 0.8, 0)
		if action[i] == Horde.A_FOE:
			tint.a = _foe_lean(h_ids[i])
		var lift := lifts[i]
		batch.add(U.to3(ex, ey, eh), cell[0] + mini(fr, cnt - 1), cell[2], flashes[i] * flashes[i] * white, lift, tint, 0.0, eh <= 0.0 and lift <= 0.0, scales[i], rim)
		if k >= Horde.K_WISP and wisp_lights != null and lit * 2 < wisp_lights.instance_count:
			var half: float = WISP_LIGHT[k][1] * scales[i] / 4.0        # two pixels are one unit of the world
			var before := ey - sim.hero.y
			var covers := (1.0 - smoothstep(half * 0.8, half * 1.4, absf(ex - sim.hero.x))) * smoothstep(-12.0, 0.0, before) * (1.0 - smoothstep(half * 2.0, half * 2.8, before))
			_wisp_light(lit, k, U.to3(ex, ey, eh), lift, scales[i], action[i], fr, h_ids[i], covers)
			lit += 1
		if nb < cap:
			var bs: float = BLOB_SIZE[k] * scales[i] * (1.0 - 0.4 * clampf(lift / 56.0, 0.0, 1.0))
			if crumbles and k == Horde.K_GUARDIAN:
				bs *= 1.45                             # his feet stand far apart
			mm.set_instance_transform(nb, Transform3D(Basis.from_scale(Vector3(bs, 1, bs * 0.5)), U.to3(ex, ey, eh + 1.2)))
			mm.set_instance_color(nb, Color(1, 1, 1, 1))
			nb += 1
	if wisp_lights != null:
		wisp_lights.visible_instance_count = lit * 2
	nb = _halted(dt, nb, view)
	# the fallen are pushed a step in the direction of the blow and dissolve
	var gi := ghosts.size() - 1
	while gi >= 0:
		var g: Dictionary = ghosts[gi]
		g["t"] += dt
		var rest: bool = g.get("rest", false)
		var stone: bool = crumbles and g["who"] == Horde.K_GUARDIAN
		var p: float = g["t"] / (REST_FALL if rest else (CRUMBLE if stone else 0.32))
		if rest and g["t"] < REST_STAY + REST_FADE:
			var rc: Array = tables[g["who"]][4][U.dir8(g["facing"])]
			var rh := map.floor_h(g["x"], g["y"])
			batches[g["who"]].add(U.to3(g["x"], g["y"], rh), rc[0] + clampi(int(p * rc[1]), 0, int(rc[1]) - 1), rc[2], 0.0, 0.0,
				Color(1, 1, 1, 0), clampf((g["t"] - REST_STAY) / REST_FADE, 0.0, 1.0), rh <= 0.0, g["scale"], 0)
			gi -= 1
			continue
		if p >= 1.0:
			ghosts.remove_at(gi)
		else:
			var k2: int = g["who"]
			var gc: Array = tables[k2][4][U.dir8(g["facing"])]
			var push := 14.0 * (1.0 - (1.0 - p) * (1.0 - p))
			var whole := 0.6 if stone else 0.15          # so long nothing of it dissolves
			var gx: float = g["x"] + U.ldx(push, g["dir"])
			var gy: float = g["y"] + U.ldy(push, g["dir"])
			var gh := map.floor_h(gx, gy)
			batches[k2].add(U.to3(gx, gy, gh), gc[0] + mini(int(p * gc[1]), int(gc[1]) - 1), gc[2], maxf(0.0, 0.5 - p * 2.0), 0.0,
				Color(1, 1, 1, 0), clampf((p - whole) / (1.0 - whole), 0.0, 1.0), gh <= 0.0, g["scale"], int(g["elite"]))
		gi -= 1
	for b in batches:
		b.end()
	return nb

const HALT_COL := Color(0.70, 0.60, 0.95, 0.0)      # who stands with the clock: the violet of the standing clock (Hud._time)
const HALT_RING := Color("B9A6DC")
const HALT_PACE := 900.0                            # units a second the pallor runs out from her
var _halt: Array = []                               # of each picture of Horde.still: [place, frame, mirrored, wades, seconds until it is reached]
var _halt_row: Array = []                           # their order, from the front to the back
var _halt_t := 0.0
var stills: Array = []                              # one FigureBatch.STILL per kind

## The horde while the clock of the run stands (Horde.halt): each figure stays in the picture it was in and turns
## pale and see-through when the ring reaches it; the light of a wisp is out.
func _halted(dt: float, nb: int, view: Rect2) -> int:
	var L: Array = sim.horde.still
	if _halt.size() != L.size():
		_halt.clear()
		_halt_t = 0.0
		_halt_row = range(L.size())
		_halt_row.sort_custom(func(a, b): return L[a]["y"] > L[b]["y"])      # the foremost first (figure_still.gdshader)
		for S in L:
			_halt.append(_halt_picture(S))
	for b in stills:
		b.begin()
		b.end()
	if L.is_empty():
		return nb
	_halt_t += dt
	var mm := blobs.multimesh
	for i in _halt_row:
		var S: Dictionary = L[i]
		if not view.has_point(Vector2(S["x"], S["y"])):
			continue
		var P: Array = _halt[i]
		var k: int = S["who"]
		var gone := smoothstep(0.0, 0.3, _halt_t - float(P[4]))
		if gone <= 0.0:
			batches[k].add(P[0], P[1], P[2], 0.0, S["lift"], Color(1, 1, 1, 0), 0.0, P[3], S["scale"])
		else:
			stills[k].add(P[0], P[1], P[2], gone, S["lift"], HALT_COL, 0.0, false, S["scale"])
		if nb < mm.instance_count:
			var bs: float = BLOB_SIZE[k] * float(S["scale"]) * (1.0 - 0.4 * clampf(float(S["lift"]) / 56.0, 0.0, 1.0))
			mm.set_instance_transform(nb, Transform3D(Basis.from_scale(Vector3(bs, 1, bs * 0.5)), Vector3(P[0]) + Vector3(0, 1.2 / U.UNITS_PER_M, 0)))
			mm.set_instance_color(nb, Color(1, 1, 1, 1.0 - 0.6 * gone))
			nb += 1
	for b in stills:
		b.end()
	return nb

func _halt_picture(S: Dictionary) -> Array:
	var k: int = S["who"]
	var row := 0
	match int(S["act"]):
		Horde.A_WALK:
			row = 1
		Horde.A_ATTACK, Horde.A_HEAVY, Horde.A_FOE:
			row = 2
		Horde.A_HURT:
			row = 3
	if k == Horde.K_GUARDIAN and row == 0 and not S["rest"]:
		row = 1                                    # it stands in its first walk picture (_guardian_pose)
	var cell: Array = tables[k][row][6 if k == Horde.K_GUARDIAN and S["rest"] else U.dir8(S["facing"])]
	var cnt: int = cell[1]
	var fr := 0
	if int(S["act"]) == Horde.A_WALK:
		fr = int(float(S["step"]) * WALK_RATE[k] * (0.45 if cnt == 2 else 1.0)) % cnt
	elif row == 2 and cnt >= 8:
		fr = FigureBatch.strike_frame(S["blow"]) if int(S["act"]) == Horde.A_ATTACK and k < Horde.K_FAIRY else 3      # a heavy blow or a cast stays raised
	var h := sim.map.floor_h(S["x"], S["y"])
	return [U.to3(S["x"], S["y"], h), int(cell[0]) + mini(fr, cnt - 1), cell[2], h <= 0.0 and float(S["lift"]) <= 0.0,
		U.pdist(S["x"], S["y"], sim.hero.x, sim.hero.y) / HALT_PACE]

## The picture of the crack of a guardian (FoeAttacks.acts): up while it winds up, the stroke, down again.
func _foe_frame(id: int, cnt: int) -> int:
	var A = sim.foes.acts.get(id)
	if A == null:
		return 0
	var t: float = A["t"]
	if cnt < 8:
		return 0 if A["stage"] == FoeAttacks.READY else mini(1, cnt - 1)
	match int(A["stage"]):
		FoeAttacks.READY:
			return mini(3, int(t / float(A["D"]["wind"]) * 4.0))
		FoeAttacks.STRIKE:
			return 4
	return mini(7, 5 + int(t / float(A["D"]["recover"]) * 3.0))

## How far its body leans (radians, to its right in the picture): back while it winds up, into the stroke, upright again.
func _foe_lean(id: int) -> float:
	var A = sim.foes.acts.get(id)
	if A == null:
		return 0.0
	var side := cos(deg_to_rad(float(A["dir"])))
	var t: float = A["t"]
	match int(A["stage"]):
		FoeAttacks.READY:
			var q := clampf(t / float(A["D"]["wind"]), 0.0, 1.0)
			return -0.15 * side * smoothstep(0.0, 0.7, q) + 0.012 * sin(time * 46.0) * q * q
		FoeAttacks.STRIKE:
			return 0.17 * side * smoothstep(0.0, 0.07, t)
	return 0.17 * side * (1.0 - smoothstep(0.0, 1.0, t / float(A["D"]["recover"])))

## The picture of a forest creature's cast at t: drawing in through the warning, then the burst (Horde.FOREST_POSE). Older
## figures have one picture for each.
func _cast_frame(t: float, warn: float, cnt: int) -> int:
	if cnt < 8:
		return 1 if t >= warn else 0
	return mini(3, int(t / warn * 4.0)) if t < warn else mini(7, 4 + int((t - warn) / Horde.FOREST_POSE * 4.0))

## The picture of the guardian (guardian_dormant_step, guardian_step): resting and rising facing down, walking in its
## eight directions, standing in the first walk picture, its blow over the time of the blow, its heavy strike like a
## painted blow of eight pictures. The Goldener Stadtwaechter has two pictures of its blow, up and down: the statue rises
## by lifting its weapon. Returns [cell, picture].
func _guardian_pose(H: Horde, i: int, act: int) -> Array:
	var T: Array = tables[Horde.K_GUARDIAN]
	var down := 6
	if H.flags[i] & Horde.F_REST != 0:
		if H.wake_t[i] < 0.0:
			var c0: Array = T[0][down]
			return [c0, int(H.clock[i] * 4.0) % int(c0[1])]
		if int(T[2][down][1]) < 8:
			return [T[2][down] if H.wake_t[i] > Horde.GD_AWAKEN * 0.4 else T[0][down], 0]
		var c5: Array = T[5][down]
		return [c5, mini(int(c5[1]) - 1, int(H.wake_t[i] / Horde.GD_AWAKEN * float(c5[1])))]
	var d := U.dir8(H.facing[i])
	match act:
		Horde.A_WALK:
			var cw: Array = T[1][d]
			return [cw, int(H.clock[i] * 6.0) % int(cw[1])]
		Horde.A_ATTACK:
			var ca: Array = T[2][d]
			return [ca, mini(int(ca[1]) - 1, int(H.attack_time[i] / Horde.GD_BLOW_TIME * float(ca[1])))]
		Horde.A_HEAVY:
			var ch: Array = T[2][d]
			var S = H.heavies.get(H.ids[i])
			if S == null:
				return [ch, 0]
			if int(ch[1]) < 8:
				return [ch, 0 if S["stage"] == 0 else 1]
			var st: float = S["t"]
			return [ch, mini(int(ch[1]) - 1, mini(3, int(st / float(S["wind"]) * 4.0)) if S["stage"] == 0 else (4 if S["stage"] == 1 else mini(7, 5 + int(st / Horde.FH_RECOVER * 3.0))))]
		Horde.A_FOE:
			var cf: Array = T[2][d]
			return [cf, _foe_frame(H.ids[i], int(cf[1]))]
		Horde.A_HURT:
			var cu: Array = T[3][d]
			return [cu, mini(int(cu[1]) - 1, int(H.clock[i] * 20.0))]
	return [T[1][d], 0]

var _rx_tints: Array = []

## Tint of the body for the state of element el: its light colour, lifted so the figure keeps its drawing.
func _rx_tint(el: int) -> Color:
	if _rx_tints.is_empty():
		for e in ElementBank.COUNT:
			var c: Color = AbilityData.ramp(e)[1]
			_rx_tints.append(Color(0.7 + 0.65 * c.r, 0.7 + 0.65 * c.g, 0.7 + 0.65 * c.b, 0.0))
	return _rx_tints[clampi(el, 0, ElementBank.COUNT - 1)]

# ---------------------------------------------------------------- shots, experience, danger areas

func _shots() -> void:
	var S := sim.shots
	var mm := shots.multimesh
	var n := mini(S.n, mm.instance_count)
	for i in n:
		var gx := S.x[i]
		var gy := S.ground_y(i)
		var p := U.fig3(gx, gy, S.height(i)) + Vector3(0, sim.map.floor_h(gx, gy) / U.UNITS_PER_M, 0)
		var f: int = S.fam[i] % SHOT_COL.size()
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * float(SHOT_SIZE[f])), p))
		var c: Color = SHOT_COL[f]
		mm.set_instance_color(i, Color(c.r * SHOT_LIGHT, c.g * SHOT_LIGHT, c.b * SHOT_LIGHT, c.a))
	mm.visible_instance_count = n

## The light of a particle: the colour of its element, every fourth small one white (K67: every fourth point of a
## cloud white like experience; white, not the gold of XP_COL, which light and earth would be mistaken for); a large
## one fully in its element.
const MOTE_WHITE := Color(1.45, 1.4, 1.3, 1.0)
var _mote_cols: Array[Color] = []
var _mote_big: Array[Color] = []
var _mote_h := {}                  # id of a particle -> where it lay and the height of the ground there
func _mote_colours() -> void:
	for e in ElementBank.COUNT:
		# the saturated tone of its element, kept low enough that the glow does not wash it to white
		var c: Color = AbilityData.ramp(e)[2]
		var hs := Color.from_hsv(c.h, minf(1.0, c.s * 1.6), c.v)
		var m := Color(hs.r * 0.8, hs.g * 0.8, hs.b * 0.8, 1.0)
		_mote_cols.append(m)
		_mote_big.append(Color(m.r * 1.25, m.g * 1.25, m.b * 1.25, m.a))

func _motes() -> void:
	var P := sim.progress
	var mm := motes.multimesh
	var view := U.view_rect(sim.hero.x, sim.hero.y, -60.0)
	var n := 0
	var cap := mm.instance_count
	if _mote_h.size() > P.n * 2 + 400:
		_mote_h.clear()
	# hundreds lie there in a full fight: the lists are fetched once and the short sums stand here instead of in calls
	var px := P.px
	var py := P.py
	var pid := P.pid
	var pb := P.pb
	var pv := P.pv
	var pe := P.pe
	var bt := P.bt
	var low := view.position
	var high := view.end
	var beat3 := time * 3.0
	var last_el := ElementBank.COUNT - 1
	if _mote_cols.is_empty():
		_mote_colours()
	for i in P.n:
		if n >= cap:
			break
		var x := px[i]
		var y := py[i]
		var flies := bt[i] < 0.0
		if flies:
			var q := P.at(i)
			x = q.x
			y = q.y
		if x < low.x or y < low.y or x >= high.x or y >= high.y:
			continue
		var id := pid[i]
		# most lie still: the height of the ground is asked again only for one that has moved
		var known: Vector3 = _mote_h.get(id, Vector3.INF)
		if known.x != x or known.y != y:
			known = Vector3(x, y, ground_m(x, y))
			_mote_h[id] = known
		var big := pb[i] == 1
		var s := 0.34 if big else 0.2 + 0.03 * minf(4.0, pv[i] - 1.0)
		var lift := 9.0 + sin(beat3 + id * 1.7) * 2.0 + (18.0 * sin(clampf(1.0 + bt[i] / maxf(0.01, P.bd[i]), 0.0, 1.0) * PI) if flies else 0.0)
		mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(s, s, s)),
			Vector3((x - U.WORLD_HALF) / U.UNITS_PER_M, known.z + lift / U.UNITS_PER_M, (y - U.WORLD_HALF) / U.UNITS_PER_M)))
		mm.set_instance_color(n, _mote_big[mini(pe[i], last_el)] if big else (MOTE_WHITE if id % 4 == 0 else _mote_cols[mini(pe[i], last_el)]))
		n += 1
	# what the fallen left: a red potion, an orange bomb, a pale blue magnet, a golden chest, a rune in the light of its
	# colour (larger); each a light that breathes
	var there := {}
	for p in sim.pickups.list:
		if n + 1 >= cap:
			break
		var qx: float = p["x"]
		var qy: float = p["y"]
		if not view.has_point(Vector2(qx, qy)):
			continue
		var kind: String = p["kind"]
		var col: Color = RuneSigns.col(p["rune"]) if kind == "rune" else PICKUP_COL[kind]
		var big := 1.7 if kind == "rune" else (1.5 if kind == "chest" else 1.0)
		var beat := 0.5 + 0.5 * sin(time * 4.0 + int(p["id"]) * 2.1)
		var at := U.to3(qx, qy, 0.0) + Vector3(0, ground_m(qx, qy) + (14.0 * big + beat * 3.0) / U.UNITS_PER_M, 0)
		if kind != "rune":     # a thing with its own body; the light under it only marks the place
			var id := int(p["id"])
			there[id] = true
			if not _pickup_nodes.has(id):
				_pickup_nodes[id] = pickup_shapes.take(PICKUP_SHAPE[kind], PICKUP_TONES[kind])
			var body: Node3D = _pickup_nodes[id]
			var size := 0.75 if kind == "chest" else 0.62
			body.transform = Transform3D(Basis(Vector3.UP, sin(time * 1.4 + id) * 0.45) * Basis.from_scale(Vector3.ONE * size),
				U.to3(qx, qy, 0.0) + Vector3(0, ground_m(qx, qy) + (4.0 + beat * 4.0) / U.UNITS_PER_M, 0))
			mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * 0.9), U.to3(qx, qy, 0.0) + Vector3(0, ground_m(qx, qy) + 0.02, 0.05)))
			mm.set_instance_color(n, Color(col.r, col.g, col.b, 0.14))
			n += 1
			continue
		mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * (1.25 + 0.2 * beat) * big), at))
		mm.set_instance_color(n, Color(col.r, col.g, col.b, 0.35))
		n += 1
		mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * 0.5 * big), at))
		mm.set_instance_color(n, Color(col.r * 1.6, col.g * 1.6, col.b * 1.6, 1.0))
		n += 1
	for id in _pickup_nodes.keys():
		if not there.has(id):
			pickup_shapes.drop(_pickup_nodes[id])
			_pickup_nodes.erase(id)
	mm.visible_instance_count = n

func _areas() -> void:
	var mm := areas.multimesh
	var cap := mm.instance_count
	var n := 0
	for z in sim.hazards.list:
		if n >= cap - 1:
			break
		var age: float = z["age"]
		var warn: float = z["warning"]
		var act: float = z["active"]
		if z.has("foe"):
			continue                               # what packs, guardians and the forest do is matter (PackCraft, FoeCraft)
		if age < warn and (z["quiet"] or (z["lead"] >= 0.0 and warn - age > z["lead"])):
			continue                               # no warning of its own, or not yet (show_lead)
		if int(z["owner"]) != 0:
			continue                               # a boss attack shows itself as matter (BossCraft), no mark on the ground
		var prog := clampf(age / maxf(0.001, warn), 0.0, 1.0)
		var lit := 0.0
		var strength := 1.0
		if age >= warn:
			var q := (age - warn) / maxf(0.001, act)
			# a single hit flashes and is gone; a lasting area keeps a low glow
			lit = clampf(1.0 - q * 3.0, 0.0, 1.0) if z["hit_once"] else 0.07 + 0.03 * sin(time * 9.0)
			if not z["hit_once"]:
				strength = 0.6
			if age > warn + act:
				strength = clampf(1.0 - (age - warn - act) / Hazards.LINGER, 0.0, 1.0)
		var col: Color = z.get("col", AREA_COL.get(z["kind"], HEAVY_COL if int(z["el"]) < 0 else (AbilityData.ramp(int(z["el"]))[2] as Color)))
		n = _hazard_area(mm, n, z, col, Color(prog, lit, PI, strength))
	n = _heavy_fans(mm, n, cap)
	mm.visible_instance_count = n

## A place an enemy of the horde is about to strike: a disc. Returns the next free instance.
func _hazard_area(mm: MultiMesh, n: int, z: Dictionary, col: Color, par: Color) -> int:
	var y: float = float(z["y"]) + Hazards.FEET
	var r: float = float(z["r"]) / U.UNITS_PER_M
	var at := U.to3(z["x"], y, 0.0) + Vector3(0, ground_m(z["x"], y) + 0.04, 0)
	mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(r * 2.0, 1, r * 2.0)), at))
	mm.set_instance_color(n, col)
	mm.set_instance_custom_data(n, par)
	return n + 1

## The fan of an enemy's heavy strike.
func _heavy_fans(mm: MultiMesh, n: int, cap: int) -> int:
	var H := sim.horde
	for id in H.heavies:
		if n >= cap:
			break
		var S: Dictionary = H.heavies[id]
		var t: float = S["t"]
		var prog2 := 1.0
		var lit2 := 0.0
		var strength2 := 1.0
		match int(S["stage"]):
			0:
				prog2 = clampf(t / float(S["wind"]), 0.0, 1.0)
			1:
				lit2 = 1.0
			_:
				lit2 = clampf(1.0 - t / 0.15, 0.0, 1.0)
				strength2 = clampf(1.0 - t / 0.25, 0.0, 1.0)
		var r2: float = (float(S["r"]) + Hero.BODY_R) / U.UNITS_PER_M
		var x2: float = S["x"]
		var y2: float = S["y"]
		var basis := Basis(Vector3.UP, deg_to_rad(S["dir"])) * Basis.from_scale(Vector3(r2 * 2.0, 1, r2 * 2.0))
		mm.set_instance_transform(n, Transform3D(basis, U.to3(x2, y2, 0.0) + Vector3(0, ground_m(x2, y2) + 0.05, 0)))
		mm.set_instance_color(n, HEAVY_COL)
		mm.set_instance_custom_data(n, Color(prog2, lit2, deg_to_rad(S["span"]), strength2))
		n += 1
	return n
