class_name RivalShow
extends Node3D
## Films and pictures of the Erzrivale before his fight exists (option rival_show, main.gd): he stands before her in the
## level and shows his motions one after the other. Picture only, the rules know nothing of him.
## rival_show=1: the film; rival_show=cleave:left+kneel:down: these motions, each looking there.

const WAYS := {"right": 0.0, "up_right": 45.0, "up": 90.0, "up_left": 135.0, "left": 180.0, "down_left": 225.0, "down": 270.0, "down_right": 315.0}
const SPEED := 62.0                     # units per second
## [motion, where he looks, seconds, walks]; "turn": degrees he turns while he walks.
const FILM := [["sleep", "down", 1.8], ["wake", "down", 1.9], ["walk", "down", 9.6, 360.0], ["idle", "down", 0.7],
	["cleave", "down", 2.0], ["sweep", "down_left", 1.8], ["cleave", "left", 2.0], ["sweep", "right", 1.8], ["cleave", "up_left", 2.0], ["sweep", "up", 1.8],
	["plunge", "down", 2.5], ["call", "down_right", 2.9], ["hurt", "down_left", 0.6], ["idle", "down_left", 0.5],
	["kneel", "down", 2.4], ["rise", "down", 2.2], ["idle", "down", 0.5], ["leave", "up_right", 1.0], ["go", "up_right", 3.4, 0.0]]

var world: WorldView
var figure := RivalFigure.new()
var blob := MeshInstance3D.new()
var steps := []
var n := 0
var t := 0.0
var at := Vector2.ZERO
var dir := 270.0

func setup(w: WorldView, here: Vector2, what: String) -> void:
	world = w
	at = here
	steps = FILM.duplicate()
	if what != "1":
		steps.clear()
		for s in what.split("+"):
			var p := s.split(":")
			steps.append([p[0], p[1] if p.size() > 1 else "down", float(p[2]) if p.size() > 2 else RivalFigure.MOVES.get(p[0], {"len": 2.0})["len"]] + ([float(p[3])] if p.size() > 3 else []))
	var plane := PlaneMesh.new()
	plane.size = Vector2(1, 1)
	var m := ShaderMaterial.new()
	m.shader = BossView.BLOB
	m.render_priority = -2
	plane.material = m
	blob.mesh = plane
	add_child(blob)
	add_child(figure)
	dir = WAYS[steps[0][1]]

func _process(dt: float) -> void:
	var s: Array = steps[mini(n, steps.size() - 1)]
	t += dt
	if t > s[2] and n < steps.size() - 1:
		t -= s[2]
		n += 1
		s = steps[n]
		if s.size() < 4 or s[0] == "go":
			dir = WAYS[s[1]]
	var name: String = s[0]
	if s.size() > 3 and t <= s[2]:
		dir = fposmod(dir + float(s[3]) * dt / float(s[2]), 360.0)
		at += Vector2(U.ldx(1.0, dir), U.ldy(1.0, dir)) * SPEED * dt
	if name == "walk":
		name = "idle"
	elif name == "go":
		name = "leave"
	var h := world.ground_m(at.x, at.y) * U.UNITS_PER_M
	figure.show_pose(U.to3(at.x, at.y, h), at, dir, name, t if s[0] != "go" else 9.0, dt)
	blob.transform = Transform3D(Basis.from_scale(Vector3(3.4, 1.0, 1.7)), U.to3(at.x, at.y, h + 1.0))
