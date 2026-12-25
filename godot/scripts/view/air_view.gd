class_name AirView
extends Node3D
## The air of a world (25.12.2026): mist that lies over the ground and drifts, light that shines in it and,
## where the ground is smooth, the reflection of what stands on it. Only on effect quality "Hoch" (Settings); what is
## on in which world stands in AIR. Reads the world, changes nothing in the fight: the banks stay below the knee and
## thin, so every warning reads through them.

const SHADER := preload("res://shaders/ground_mist.gdshader")
const MIRROR := preload("res://shaders/mirror_floor.gdshader")
const SIZE := Vector3(56.0, 9.0, 44.0)      # the box of air round the middle of the picture (metres)
const WATER_MIRROR := 0.4                   # how strongly standing water mirrors
const LENGTH := 46.0                        # as far from the camera as the computed air reaches
## tint of the mist, density of the banks, haze above, height of the banks (metres), light of the sun or moon in it,
## how strongly the ground mirrors (0 not at all; only glass does, on stone it reads as a fault)
const AIR := {
	"wald": [Color(0.62, 0.80, 0.86), 0.24, 0.006, 1.4, 3.2, 0.0],
	"tempel": [Color(0.66, 0.74, 0.84), 0.26, 0.007, 1.2, 2.2, 0.0],
	"schrein": [Color(0.62, 0.78, 0.82), 0.30, 0.007, 1.3, 2.2, 0.0],
	"nebelgrat": [Color(0.86, 0.89, 0.94), 0.13, 0.0012, 1.3, 0.55, 0.0],
	"goldstadt": [Color(0.86, 0.74, 0.78), 0.12, 0.0, 1.3, 1.6, 0.0],
	"glaswueste": [Color(0.62, 0.58, 0.82), 0.12, 0.0025, 0.9, 1.8, 0.62],
}

var env: Environment
var sun: DirectionalLight3D
var box := FogVolume.new()
var mat := ShaderMaterial.new()
var mirror: MeshInstance3D = null
var row: Array = []
var water: Array = []              # the planes of water of the stage (StageBuilder)
var time := 0.0

func setup(environment: Environment, light: DirectionalLight3D, world: String) -> void:
	env = environment
	sun = light
	row = AIR.get(world, AIR["tempel"])
	mat.shader = SHADER
	mat.set_shader_parameter("noise_tex", load("res://assets/fx/noise.png"))
	mat.set_shader_parameter("tint", row[0])
	mat.set_shader_parameter("thick", row[1])
	mat.set_shader_parameter("haze", row[2])
	mat.set_shader_parameter("top", row[3])
	box.size = SIZE
	box.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
	box.material = mat
	add_child(box)
	env.volumetric_fog_density = 0.0           # only the box holds air
	env.volumetric_fog_length = LENGTH
	env.volumetric_fog_detail_spread = 1.0     # the ground lies far from the camera: even slices
	env.volumetric_fog_ambient_inject = 0.35
	env.volumetric_fog_sky_affect = 0.0
	env.volumetric_fog_temporal_reprojection_amount = 0.85
	sun.light_volumetric_fog_energy = row[4]
	if float(row[5]) > 0.0:
		_mirror(row[5])
	apply()

func _mirror(strength: float) -> void:
	var m := ShaderMaterial.new()
	m.shader = MIRROR
	m.set_shader_parameter("noise_tex", load("res://assets/fx/noise.png"))
	m.set_shader_parameter("strength", strength)
	m.render_priority = -100                   # before the shadows, the marks and all effects
	var q := QuadMesh.new()
	q.material = m
	mirror = MeshInstance3D.new()
	mirror.mesh = q
	mirror.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mirror.custom_aabb = AABB(Vector3(-500, -100, -500), Vector3(1000, 200, 1000))
	add_child(mirror)

## Effect quality has changed.
func apply() -> void:
	var high := Settings.quality() >= 2
	box.visible = high
	env.volumetric_fog_enabled = high
	if mirror != null:
		mirror.visible = high
	for w in water:
		((w as MeshInstance3D).mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("mirror", WATER_MIRROR if high else 0.0)

## middle: the point on the ground the camera looks at.
func update(dt: float, middle: Vector3) -> void:
	time += dt
	if not box.visible:
		return
	box.position = middle + Vector3(0.0, SIZE.y * 0.5 - 1.5, 0.0)
	mat.set_shader_parameter("now", time)
	mat.set_shader_parameter("ground", middle.y)
