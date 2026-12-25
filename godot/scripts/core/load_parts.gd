class_name LoadParts
extends RefCounted
## What costs how much in the load test (option load_parts beside load=N; tests/tools/godot/run.py perf --parts): the
## parts of the picture are left out one after the other, each in turn with the full picture (BLOCK pictures with it,
## BLOCK without, REPEAT times). So the two sides of a comparison come from the same seconds of the same run, and a PC
## that is slowed down or busy slows both. Per part one line `PERF_PART {json}`: the medians of the picture time, of the
## work of the renderer on the processor, of the graphics card and of the draw calls, full and without it. Only for
## measuring: nothing here changes the game.

const WARM := 120
const BLOCK := 16                  # pictures of one side in a row
const SKIP := 5                    # the first of them are not counted: the times of the card arrive late
const REPEAT := 3

var world: WorldView
var main: Node
var names: Array = []              # [label, what turns it off (false) and on (true)]
var frames := 0
var last_us := 0
var rows := {}                     # label -> {full: [[ms, cpu, gpu, draws]], out: [...]}
var vp: RID
var done := false
var _now := ""                     # the part left out in this picture

func setup(m: Node, w: WorldView, tree_vp: Viewport, only: String = "1") -> void:
	main = m
	world = w
	vp = tree_vp.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var role := {}
	for p in w.sim.map.data["parts"]:
		role[p["p"]] = String(p["role"])
	var sorts := {"crowns": [], "trunks": [], "small": [], "stage": []}
	var stage: Node = w.stage_root.get_node("Stage")
	for n in stage.get_children():
		if n is MultiMeshInstance3D and n.name != "Flammen":
			var part := String(n.name).rsplit("_", true, 2)[0]
			var r: String = role.get(part, "")
			sorts["stage"].append(n)
			sorts["crowns" if r in StageBuilder.FADE_ROLES else ("trunks" if r == "stamm" else "small")].append(n)
	for k in sorts:
		names.append([k, _shown.bind(sorts[k])])
	names.append(["sun_shadow", func(on: bool) -> void: w.moon.shadow_enabled = on])
	names.append(["fire_shadow", func(on: bool) -> void:
		for l in w.stage_lights:
			if String(l.get_meta("kind")) == "licht_feuer":
				(l as OmniLight3D).shadow_enabled = on])
	names.append(["stage_lights", _shown.bind(w.stage_lights)])
	names.append(["air_lights", _shown.bind([w.atmos])])
	names.append(["mist", func(on: bool) -> void: w.env.volumetric_fog_enabled = on])
	names.append(["ssao", func(on: bool) -> void: w.env.ssao_enabled = on])
	names.append(["glow", func(on: bool) -> void: w.env.glow_enabled = on])
	names.append(["msaa", func(on: bool) -> void: tree_vp.msaa_3d = Viewport.MSAA_2X if on else Viewport.MSAA_DISABLED])
	names.append(["ground", _shown.bind([w.ground])])
	names.append(["deep_water", _shown.bind([w.depth])])
	names.append(["horde", _shown.bind(w.batches)])
	names.append(["effects", _shown.bind([m.fx])])
	names.append(["ui", _shown.bind([m.hud.get_parent()])])
	# main.gd shows the HUD and the overlay again every picture: they go out by their layer
	names.append(["hud", _clear.bind(m.hud)])
	names.append(["overlay", _clear.bind(m.overlay)])
	names.append(["numbers", func(on: bool) -> void: m.overlay.show_numbers = on])
	if only != "1":              # load_parts=ui,hud: only these
		names = names.filter(func(e): return e[0] in only.split(","))
	for n in names:
		rows[n[0]] = {"full": [], "out": []}

static func _shown(on: bool, nodes: Array) -> void:
	for n in nodes:
		if n != null:
			n.visible = on

static func _clear(on: bool, item: CanvasItem) -> void:
	item.visibility_layer = 1 if on else 0          # on no layer: not drawn
	item.set_process(on)

## Every picture, after its predecessor was measured; true when all parts are through.
func frame() -> bool:
	if done:
		return true
	frames += 1
	var now := Time.get_ticks_usec()
	var ms := (now - last_us) / 1000.0
	last_us = now
	var k := frames - WARM
	if k < 0:
		return false
	var per := BLOCK * 2 * REPEAT
	var i := k / per
	if k % BLOCK > SKIP and i < names.size():
		var out := (k / BLOCK) % 2 == 1
		rows[names[i][0]]["out" if out else "full"].append([ms, RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu(),
			RenderingServer.viewport_get_measured_render_time_gpu(vp), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	# what the next picture shows; views that set their own visibility every picture are turned off again each time
	var n := k + 1
	var want := ""
	if n / per < names.size() and (n / BLOCK) % 2 == 1:
		want = names[n / per][0]
	for e in names:
		if e[0] == _now and _now != want:
			e[1].call(true)
	for e in names:
		if e[0] == want:
			e[1].call(false)
	_now = want
	if i >= names.size():
		done = true
		for e in names:
			var r: Dictionary = rows[e[0]]
			print("PERF_PART " + JSON.stringify({"part": e[0], "full": _medians(r["full"]), "out": _medians(r["out"])}))
	return done

static func _medians(list: Array) -> Array:
	var out: Array = []
	for c in 4:
		var s: Array = list.map(func(r): return float(r[c]))
		s.sort()
		out.append(snappedf(s[s.size() / 2], 0.01) if not s.is_empty() else 0.0)
	return out
