class_name AtmosView
extends Node3D
## The air of a level in the picture (Atmos): the motes as one batch of small quads facing the camera
## (atmos_mote.gdshader), the pools of the shafts and the small lights of the fireflies from fixed pools of lights.
## Paused with the game (the template steps its weather and motes with the time of the game).

const MOTE := preload("res://shaders/atmos_mote.gdshader")
const MOTE_UNIT := 2.6            # units of the quad of one world pixel: a soft dot of about one pixel of the template
const POOLS := 12                 # lights for the pools of the shafts in and around the picture
const POOL_H := 92.0              # units over the ground: the light falls softly from above
const POOL_REACH := 1.4           # its reach to the radius of the pool of the template
const POOL_ENERGY := 3.0          # energy for strength 1 (the template's fire bowl, .95 at radius 300, is 7 at 11 m)
const FLY_REACH := 1.6
const FLY_SIZE := 1.5             # the quad of a firefly to its two world pixels: a small core in a soft halo
## By day the lights of the air add little: the template's light map bends softly above .7, so over the bright
## ground of the castle a pool or a firefly hardly shows; Godot adds its lights on top, so they are weaker there.
const DAY_LIGHT := 0.35
const FLY_ENERGY := 1.4

var sim: Sim
var atmos := Atmos.new()
var motes := MultiMeshInstance3D.new()
var pools: Array = []
var flies: Array = []
var light_k := 1.0

func setup(s: Sim) -> void:
	sim = s
	atmos.groups = Atmos.WORLDS.get(String(sim.level.get("world", "")), Atmos.GROUPS)
	var air: Array = Atmos.AIR_LIGHT.get(String(sim.level.get("world", "")), [Atmos.SHAFT_COL, Atmos.FIREFLY_LIGHT_COL])
	light_k = DAY_LIGHT if String(sim.map.data.get("light", "night")) in ["day", "ridge"] else 1.0
	var mat := ShaderMaterial.new()
	mat.shader = MOTE
	mat.render_priority = 1
	var quad := QuadMesh.new()
	quad.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = quad
	var cap := 0
	for g in atmos.groups:
		cap += maxi(2, int(g["n"]))
	mm.instance_count = cap
	mm.visible_instance_count = 0
	motes.multimesh = mm
	motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	motes.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 60, 400))
	add_child(motes)
	for i in POOLS:
		pools.append(_light(air[0], 1.0))
	for i in Atmos.FIREFLY_LIGHTS:
		flies.append(_light(air[1], 1.4))

func _light(col: Color, att: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = 0.0
	l.light_specular = 0.0
	l.shadow_enabled = false
	l.omni_attenuation = att
	l.visible = false
	add_child(l)
	return l

## The ground the camera sees (units): the corners of the picture on the floor under her.
static func view_rect(rig: CameraRig, h: float) -> Rect2:
	var size := rig.cam.get_viewport().get_visible_rect().size
	var r := Rect2(rig.ground_point(Vector2.ZERO, h), Vector2.ZERO)
	for c in [Vector2(size.x, 0.0), Vector2(0.0, size.y), size]:
		r = r.expand(rig.ground_point(c, h))
	return r

## dt 0 while the game stands.
func frame(dt: float, rig: CameraRig) -> void:
	var foot := sim.map.floor_h(sim.hero.x, sim.hero.y)
	var view := view_rect(rig, foot / U.UNITS_PER_M)
	atmos.step(dt, view, sim.horde.count)
	var mm := motes.multimesh
	var n := atmos.shown()
	for i in n:
		var g: Dictionary = atmos.groups[atmos.group[i]]
		var x := atmos.mx[i]
		var y := atmos.my[i]
		var s := float(g["size"]) * MOTE_UNIT / U.UNITS_PER_M * (FLY_SIZE if g["fly"] else 1.0)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(s, s, s)), U.to3(x, y, sim.map.floor_h(x, y) + atmos.mh[i])))
		var c: Color = g["col"]
		mm.set_instance_color(i, Color(c.r, c.g, c.b, atmos.strength(i)))
		var body: Color = g.get("body", Color.BLACK)
		mm.set_instance_custom_data(i, Color(body.r, body.g, body.b, 1.0 if g["fly"] else 0.0))
	mm.visible_instance_count = n
	var area := view.grow(Atmos.SHAFT_WIDTH * 2.4)
	var qs := atmos.shafts(area)
	for i in pools.size():
		var l: OmniLight3D = pools[i]
		l.visible = i < qs.size()
		if l.visible:
			var q: Dictionary = qs[i]
			l.position = U.to3(q["x"], q["y"], sim.map.floor_h(q["x"], q["y"]) + POOL_H)
			l.omni_range = float(q["r"]) * POOL_REACH / U.UNITS_PER_M
			l.light_energy = POOL_ENERGY * float(q["k"]) * light_k
	var fl := atmos.firefly_lights()
	for i in flies.size():
		var l: OmniLight3D = flies[i]
		l.visible = i < fl.size()
		if l.visible:
			var j: int = fl[i][0]
			var x := atmos.mx[j]
			var y := atmos.my[j]
			l.position = U.to3(x, y, sim.map.floor_h(x, y) + atmos.mh[j])
			l.omni_range = Atmos.FIREFLY_LIGHT_R * FLY_REACH / U.UNITS_PER_M
			l.light_energy = FLY_ENERGY * float(fl[i][1]) * light_k
