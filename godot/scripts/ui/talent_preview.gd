class_name TalentPreview
extends Node
## The living preview of an element version in the talent window: a small world of its own (a Sim in the test room
## with the dummy and a few enemies that stand still and never fall) in which she strikes with exactly that version,
## drawn into a viewport the window shows beside the text of the stone. It runs only while the pointer rests on a
## stone. Its world writes the floor picture of the flat lights (global shader values); restore puts the one of the
## run back when the preview ends.

const SIZE := Vector2i(960, 600)
const FOV := 24.0                     # closer than the game's camera: she and the dummy fill the small picture
const MINUTE := 21                    # all three packages of her hits are there: the boss of minute 20 is beaten (Packs.count_at)
const NEAR := {"samurai": 46.0, "mage": 150.0}      # her distance to the dummy
const ENEMIES := 5
const ENDLESS := 1.0e9
# the package whose hits a row of the class tree is about: the preview strikes only those
const PACK := {"core": 0, "flow": 1, "form3": 2}

var restore: Callable                 # WorldView.apply_floor of the run
var vp: SubViewport
var sim: Sim
var world: WorldView
var rig: CameraRig
var fx: Fx
var key := ""                         # "klass:group:element" in the picture, empty: none
var _group := ""
var _rest := 0.0

func _ready() -> void:
	set_process(key != "")

## Shows this version; called again for another stone it changes the version in the same small world.
func present(klass: String, group: String, el: int) -> void:
	var k := "%s:%s:%d" % [klass, group, el]
	if k == key:
		return
	if vp == null or sim.hero.klass != klass:
		_build(klass)
	elif key == "":
		world.apply_floor()
	key = k
	_group = group.substr(2)
	sim.bank.owned = {ElementBank.key(group, el): true}
	sim.bank.active = {group: el}
	sim.refresh_stats()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	set_process(true)

func hide_picture() -> void:
	if key == "":
		return
	key = ""
	set_process(false)
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if restore.is_valid():
		restore.call()

func texture() -> Texture2D:
	return vp.get_texture()

func _build(klass: String) -> void:
	if vp != null:
		vp.queue_free()
	vp = SubViewport.new()
	vp.size = SIZE
	vp.own_world_3d = true
	add_child(vp)
	sim = Sim.new(Campaign.DEFAULT, 7)
	sim.set_class(klass)
	sim.places.on = false
	sim.test_invulnerable = true
	sim.room = TestRoom.new()
	sim.room.setup(sim, MINUTE)
	for k in sim.pickups.last:
		sim.pickups.last[k] = 1.0e12
	sim.talents.preset(sim, 4)
	var post: Vector2 = sim.room.post
	var p: Vector2 = sim.map.resolve(post.x - NEAR[klass], post.y, Hero.BODY_R)
	sim.hero.x = p.x
	sim.hero.y = p.y
	for i in ENEMIES:
		var a := TAU * i / ENEMIES + 0.6
		var q: Vector2 = sim.map.resolve(post.x + cos(a) * 62.0, post.y + sin(a) * 44.0, 12.0)
		sim.horde.summon(-7, q.x, q.y, ENDLESS, 0.0, 0.0, 11.0, ENDLESS, ENEMIES)
	sim.take_events()
	world = WorldView.new()
	vp.add_child(world)
	world.setup(sim)
	rig = CameraRig.new()
	vp.add_child(rig)
	rig.cam.fov = FOV
	rig.snap(_middle())
	var audio := Sfx.new()
	audio.muted = true
	vp.add_child(audio)
	fx = Fx.new()
	vp.add_child(fx)
	fx.setup(sim, world, rig, audio)

## Keeps her hits on the package of the version. The wave and the circles come from last strikes alone: of the
## Arkanistin the discharge that is full, of the Samurai one finale after the other.
static func hold(sim: Sim, group: String) -> void:
	var P := sim.packs
	P.got = Packs.COUNT
	if PACK.has(group):
		P.pack = PACK[group]
	elif sim.hero.klass == "mage":
		sim.arcane.charge = 3
	else:
		P.pack = 2
		P.points = Packs.NEED

## Between her and the dummy.
func _middle() -> Vector3:
	var x: float = (sim.hero.x + sim.room.post.x) * 0.5
	var y: float = (sim.hero.y + sim.room.post.y) * 0.5
	return U.to3(x, y, sim.map.floor_h(x, y)) + Vector3(0.0, 0.5, 0.0)

func _process(dt: float) -> void:
	_rest = minf(_rest + dt, 0.1)
	while _rest >= U.DT:
		_rest -= U.DT
		hold(sim, _group)
		sim.step({})
		for e in sim.take_events():
			fx.handle(e)
			world.handle(e)
	world.update(dt)
	world.atmos.frame(dt, rig)
	rig.follow(_middle(), dt)
	fx.frame(dt)
