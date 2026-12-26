class_name FxLine
extends FxFlight
## What strikes along a line and what springs from enemy to enemy, after its counterpart in Path of Exile (docs/Design/
## Faehigkeiten, VFX & Audio.md "Vorbild Path of Exile").

func event(e: Dictionary, S: Dictionary) -> bool:
	var form: String = e.get("form", "")
	var el := int(e.get("el", -1))
	if (form != "strahl" and form != "kette") or (form == "kette" and el == 2):
		return false
	var x: float = e.get("x", 0.0)
	var y: float = e.get("y", 0.0)
	match e["t"]:
		"ab_pierce":
			hit(S, _up(x, y, 16.0), _way(deg_to_rad(e.get("dir", 0.0))))
			return true
		"ab_burst", "ab_land":
			blow(S, x, y, maxf(0.5, float(e["radius"]) / U.UNITS_PER_M))
			return true
		"ab_strip":
			burning_strip(S, e)
			return true
		"ab_rift":
			rift(S, e)
			return true
		"ab_flare":
			star_sign(S, e)
			return true
		"ab_line":
			match e["style"]:
				"lash":
					lash(S, e)
				"mark":
					spark_lane(S, e)
				"gash":
					bolt_lane(S, e)
				"mirror":
					beam(S, e)
				"scythe":
					scythe(S, e)
				"lance":
					steel_lance(S, e)
				_:
					return false
			return true
	return false

func show(kind: String, S: Dictionary, st: Dictionary, t: Dictionary) -> bool:
	match "%s:%s" % [kind, t.get("look", "shot")]:
		"strahl:1:shot":
			ice_arrow(S, st, t)
		"strahl:3:shot":
			wind_cut(S, st, t)
		"strahl:6:shot":
			soul(S, st, t)
		"kette:0:links":
			fuse_spark(S, st, t)
			return false               # the cord itself is a body of fx_bodies
		"kette:1:links":
			ice_bridge(S, st, t)
		"kette:3:shot":
			gust(S, st, t)
		"kette:4:rock", "kette:4:shot":
			var one := t.duplicate()
			one["r"] = clampf(float(t.get("r", 10.0)) * 1.4, 15.0, 21.0)
			rolling_stone(S, st, one)
		"kette:5:links":
			star_chain(S, st, t)
		"kette:6:links":
			band(S, st, t)
		"kette:-1:shot":
			var p := _up(t["x"], t["y"], t.get("h", 16.0))
			trail(S, st, p, _heading(st, p, t.get("dir", 0.0)))
			if _beat(st, "whirl", 0.06):
				craft.sweep(p, 0.45, 0.62, 0.16, STEEL, 0.8, {"inner": 0.6, "turns": 4.0, "arc": 0.6, "from": fx.time * 28.0, "cover": 0.2})
			return false
		_:
			return false
	return true

func _ends(e: Dictionary, h: float) -> Array:
	return [_up(e["x"], e["y"], h), _up(e["bx"], e["by"], h)]

# ---------------------------------------------------------------- lines

## Flammenpeitsche: strands of fire that swing out of her hand and crack at the end; the ground catches fire.
func lash(S: Dictionary, e: Dictionary) -> void:
	var ends := _ends(e, 18.0)
	var a: Vector3 = ends[0]
	var b: Vector3 = ends[1]
	var way := (b - a).normalized()
	var far := a.distance_to(b)
	var secs := maxf(0.16, float(e.get("sweep", 0.2)))
	for i in 2:                # the cord itself is thin and dull, the flames along it carry the picture
		craft.wisp(a + way * 0.2, b + Vector3(craft.between(-0.2, 0.2), 0, craft.between(-0.2, 0.2)), 0.22 - 0.05 * i, 0.5 + 0.2 * i, Color(1.0, 0.36, 0.08), 0.30 + 0.05 * i, i * 0.025, 0.7, 0.7)
	var under := _floor(e["x"], e["y"])
	var along := _floor(e["bx"], e["by"])
	var tongues := craft.some(clampi(int(far * 1.6), 3, 8))
	for i in tongues:          # it leaves tongues of fire on the ground where it struck
		var u := (i + craft.between(0.4, 0.9)) / tongues
		var q := under.lerp(along, u) + _way(craft.between(0.0, TAU)) * 0.18
		fx.abilities._after(u * secs, func() -> void:
			if _in_picture(q) and _dry(q):
				fx.matter.blaze_up(q, 0.55 + 0.35 * u, 0.55 + 0.55 * u, craft.between(0.35, 0.6), S["main"]))
	for i in 3:
		craft.stream(a + way * 0.2, (way + Vector3(craft.between(-0.07, 0.07), 0.02, craft.between(-0.07, 0.07))) * far * craft.between(0.85, 1.05), 0.9, S["main"], secs + 0.14, 1.0, 2.0, i * 0.02)
	var many := clampi(int(far * 2.2), 4, 11)
	for i in many:
		var u := (i + 0.6) / many
		var p := a.lerp(b, u)
		craft.streak(p, (way * 2.0 + _way(craft.between(0.0, TAU), 0.5) * 2.0) * craft.between(0.7, 1.6), a.y - 0.4, craft.between(0.04, 0.09), 0.07, craft.between(0.4, 0.8), FIRE_THROWN, 0.9, -9.0, 1.4, u * secs)
	var tip := _px(b)
	fx.abilities._after(secs * 0.8, func() -> void:
		if _in_picture(b):
			blow(S, tip.x, tip.y, 0.55, 0.8))
	fx.flash(a.lerp(b, 0.5), Color(1.0, 0.52, 0.20), 8.0, far * 0.8 + 1.0, 0.25)

func burning_strip(S: Dictionary, e: Dictionary) -> void:
	var far := U.pdist(e["x"], e["y"], e["bx"], e["by"]) / U.UNITS_PER_M
	for i in craft.some(int(2.0 + far * 1.3)):
		var u := craft.between(0.08, 1.0)
		var p := _floor(lerpf(e["x"], e["bx"], u) + craft.between(-9.0, 9.0), lerpf(e["y"], e["by"], u) + craft.between(-6.0, 6.0))
		if _dry(p):
			var high := craft.between(0.55, 1.05)
			fx.matter.blaze_up(p, high * 1.3, high, craft.between(0.55, 0.9), S["main"])
	var q := _px(_up(lerpf(e["x"], e["bx"], craft.between(0.2, 0.9)), lerpf(e["y"], e["by"], 0.5), 0.0))
	if sim.map.is_dry(q.x, q.y):
		fx.mark(q.x, q.y, 1.2, 1.6, 0.4, 0.1, 1.6, S["main"])

## Blitzschneise, the warning: small bolts crawl along the lane.
func spark_lane(_S: Dictionary, e: Dictionary) -> void:
	var far := U.pdist(e["x"], e["y"], e["bx"], e["by"]) / U.UNITS_PER_M
	var wait: float = maxf(0.2, e.get("sweep", 1.0))
	var many := craft.some(clampi(int(far * 3.0), 6, 20))
	for i in many:
		var u := (i + craft.between(0.1, 0.9)) / many
		craft.crawl(_floor(lerpf(e["x"], e["bx"], u), lerpf(e["y"], e["by"], u)), 0.42, 0.35, BOLT_TONE, craft.between(0.0, 0.85) * wait, 0.75)
	var dir := deg_to_rad(U.pdir(e["x"], e["y"], e["bx"], e["by"]))
	for k in 3:                 # the lane itself flickers over the ground, faster and faster
		_torn(_floor(e["x"], e["y"]) + Vector3(0, 0.08, 0), _floor(e["x"], e["y"]) + _way(dir) * far + Vector3(0, 0.08, 0), 1.5, 0.12 + 0.05 * k, 0.12, wait * [0.05, 0.55, 0.85][k], 0, 0, 0.3)

## A long bolt from a to b, broken into pieces (metres): in one piece it would lie there like a ruled line.
func _torn(a: Vector3, b: Vector3, piece: float, wide: float, life: float, delay: float, more: int, forks: int, hot: float = 1.0) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / piece))
	var side := (b - a).normalized().cross(Vector3.UP)
	var from := a
	for i in n:
		var to := b if i == n - 1 else a.lerp(b, (i + craft.between(0.8, 1.2)) / n) + side * craft.between(-0.32, 0.32)
		craft.stroke(from, to, wide, BOLT_TONE, life * craft.between(0.8, 1.2), delay + craft.between(0.0, 0.02), more, forks, hot)
		from = to

## ... and the strike: bolt beside bolt comes down on it, one great bolt tears along the ground.
func bolt_lane(S: Dictionary, e: Dictionary) -> void:
	var far := U.pdist(e["x"], e["y"], e["bx"], e["by"]) / U.UNITS_PER_M
	var a := _floor(e["x"], e["y"]) + Vector3(0, 0.12, 0)
	var b := _floor(e["bx"], e["by"]) + Vector3(0, 0.12, 0)
	_torn(a, b, 2.4, 0.72, 0.18, 0.0, 1, 2)
	var many := clampi(int(far * 1.0), 3, 8)
	for i in many:
		var u := (i + 0.5) / many
		var x := lerpf(e["x"], e["bx"], u) + craft.between(-8.0, 8.0)
		var y := lerpf(e["y"], e["by"], u) + craft.between(-8.0, 8.0)
		var foot := _floor(x, y)
		craft.stroke(foot + Vector3(craft.between(-0.9, 0.9), 7.0, craft.between(-0.4, 0.1)), foot, craft.between(0.26, 0.42), BOLT_TONE, 0.16, i * 0.018, 1, 2)
		if i % 2 == 0:
			blow(S, x, y, 0.8, 0.7)
	fx.flash(a.lerp(b, 0.5) + Vector3(0, 1.0, 0), BOLT_TONE, 14.0, far + 1.5, 0.22)

## Spiegelstrahl: a beam with a burning core; where it breaks a star of rays springs up.
func beam(S: Dictionary, e: Dictionary) -> void:
	var ends := _ends(e, 16.0)
	var a: Vector3 = ends[0]
	var b: Vector3 = ends[1]
	var wide: float = clampf(float(e["w"]) / U.UNITS_PER_M * 1.6, 0.3, 0.9)
	craft.shaft(a, b - a, wide, GOLD, 0.42, 0.0, 1.0, 1.0, 0.85)
	craft.shaft(a, b - a, wide * 0.32, HOLY, 0.30, 0.0, 1.0, 1.0, 1.0)
	var far := a.distance_to(b)
	for i in craft.some(int(far * 1.6)):
		craft.streak(a.lerp(b, craft.between(0.0, 1.0)), (b - a).normalized() * craft.between(0.5, 2.5) + _way(craft.between(0.0, TAU), 0.6), a.y - 0.4, craft.between(0.03, 0.055), 0.10, craft.between(0.4, 0.9), GOLD, 1.0, 0.5, 1.4)
	for i in 6:
		craft.shaft(b, _way(i * TAU / 6.0 + craft.between(-0.2, 0.2), craft.between(-0.1, 0.5)) * craft.between(0.6, 1.1), 0.18, GOLD, 0.26, 0.0, 0.25, 0.0, 0.9)
	fx.flash(b, HOLY, 7.0, 3.5, 0.24)
	fx.flash(a.lerp(b, 0.5), GOLD, 5.0, far * 0.6 + 1.0, 0.24)

## Schnitter: a great sickle of shadow runs down the line, threads and smoke stay in its wake.
func scythe(S: Dictionary, e: Dictionary) -> void:
	var dir := deg_to_rad(U.pdir(e["x"], e["y"], e["bx"], e["by"]))
	var way := _way(dir)
	var a := _up(e["x"], e["y"], 17.0)
	var far := U.pdist(e["x"], e["y"], e["bx"], e["by"]) / U.UNITS_PER_M
	var secs := maxf(0.22, float(e.get("sweep", 0.2)))
	var w := maxf(0.95, float(e["w"]) / U.UNITS_PER_M * 2.2)
	for i in 3:
		craft.sweep(a - way * w * 0.4, w * (1.0 - 0.1 * i), w * (1.12 - 0.12 * i), secs + 0.14, SOUL, 1.0 - 0.2 * i, {"inner": 0.52, "turns": 1.0, "arc": 0.40, "from": dir - 0.40 * PI, "cover": 0.85, "v": way * far / secs, "delay": i * 0.025, "stop": secs})
	var many := craft.some(clampi(int(far * 1.6), 3, 9))
	for i in many:
		var u := (i + 0.5) / many
		var p := a + way * far * u
		var side := _way(dir + PI * 0.5) * craft.between(-0.4, 0.4) * w
		craft.wisp(p + side, p + side - way * craft.between(0.6, 1.3), 0.15, 0.25, SOUL, craft.between(0.35, 0.6), u * secs, 0.9, 0.8)
		if i % 2 == 0:
			fx.abilities._after(u * secs, func() -> void: fx.matter.puff(p + side * 0.4 - Vector3(0, 0.15, 0), 1.2, 0.7, GLOOM, way * 0.8 + Vector3(0, 0.3, 0)))
	fx.flash(a + way * far * 0.5, SOUL, 7.0, far * 0.7 + 1.0, 0.3)

## Stahllanze: the spear thrusts through, the air bursts away from it in rings.
func steel_lance(S: Dictionary, e: Dictionary) -> void:
	var dir: float = U.pdir(e["x"], e["y"], e["bx"], e["by"])
	var way := _way(deg_to_rad(dir))
	var a := _up(float(e["x"]) + U.ldx(26.0, dir), float(e["y"]) + U.ldy(26.0, dir), 18.0)
	var far := maxf(1.0, U.pdist(e["x"], e["y"], e["bx"], e["by"]) / U.UNITS_PER_M - 0.5)
	var size := maxf(1.6, far * 0.45)
	fx.abilities.bodies.sh.bit("lance", FxShapes.tones(S), a, Basis(Vector3.UP, deg_to_rad(dir)), Vector3(size, size * 0.8, size * 0.9), 0.30, {"v": way * (far - size * 0.5) / 0.30, "out": 0.12})
	for i in 5:                # the air it tears stays behind it in shreds
		var u := i / 5.0
		var off := _way(craft.between(0.0, TAU), craft.between(-0.4, 0.4)) * craft.between(0.08, 0.28)
		craft.wisp(a + way * far * u * 0.8 + off, a + way * far * minf(1.0, u * 0.8 + craft.between(0.35, 0.5)) + off * 0.3, craft.between(0.20, 0.36), 0.10, STEEL, craft.between(0.22, 0.36), u * 0.10, 0.8, 0.85)
	var under := _floor(float(e["x"]), float(e["y"]))
	for i in craft.some(clampi(int(far), 2, 6)):
		fx.matter.puff(under + way * far * craft.between(0.15, 0.95) + Vector3(0, 0.15, 0), craft.between(0.8, 1.2), 0.5, _dust(0.32), way * 1.6 + Vector3(0, 0.4, 0))
	for i in 4:
		var u := (i + 0.6) / 4.0
		craft.sweep(a + way * far * u, 0.12, 0.62 - 0.06 * i, 0.26, STEEL, 0.7, {"inner": 0.62, "turns": 2.0, "cover": 0.2, "delay": u * 0.12, "tilt": _lay(way)})
	for i in craft.some(int(6.0 + far * 3.0)):
		var u := craft.between(0.1, 1.0)
		craft.streak(a + way * far * u, (way * craft.between(1.5, 4.0) + _way(craft.between(0.0, TAU), 0.5) * 2.0), a.y - 0.4, craft.between(0.03, 0.055), 0.05, craft.between(0.25, 0.55), STEEL_SPARK, 1.0, -13.0, 1.4, u * 0.1)

## Schnittwind: one thin sickle of air of many.
func wind_cut(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var own := float(t.get("id", 0))
	var p := _up(t["x"], t["y"], t.get("h", 14.0))
	var dir := deg_to_rad(float(t.get("aim", t.get("dir", 0.0))))
	var f := _way(dir)
	var r := clampf(float(t.get("w", 12.0)) / U.UNITS_PER_M * 2.4, 0.6, 1.2)
	var lean := (fmod(own * 0.37, 1.0) - 0.5) * 0.9
	craft.swirl(p - f * r * 0.7, r, 0.70, 0.0, 0.0, GALE, 1.0, own, 0.35, 0.34, dir - 0.34 * PI, Basis(f, lean))
	if _beat(st, "ember", 0.03):
		var side := _way(dir + PI * 0.5)
		craft.streak(p + side * craft.between(-0.5, 0.5) * r, f * craft.between(2.0, 6.0), p.y - 0.3, 0.03, 0.10, 0.3, GALE, 0.6, 0.0, 3.0, 0.0, 0.7)

## A soul on its way to her.
func soul(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var s: float = clampf(float(t.get("s", 0.5)), 0.35, 1.0)
	var p := _up(t["x"], t["y"], t.get("h", 22.0))
	var f := _heading(st, p, t.get("dir", 90.0))
	craft.jet(p + f * 0.2 * s, -f * 1.3 * s, 0.7 * s, SOUL_FIRE, float(t.get("id", 0)) * 5.0, 0.9, 1.3)
	trail(S, st, p, f, s)

## Erdspalte: the ground tears open; its plates stand up on both sides, embers glow in the depth. Then it slams shut.
func rift(S: Dictionary, e: Dictionary) -> void:
	var dir := deg_to_rad(U.pdir(e["x"], e["y"], e["bx"], e["by"]))
	var far := U.pdist(e["x"], e["y"], e["bx"], e["by"]) / U.UNITS_PER_M
	var w := maxf(0.42, float(e["w"]) / U.UNITS_PER_M)
	if e["close"]:
		var blows := clampi(int(far / 1.1), 2, 6)
		for i in blows:
			var u := (i + 0.5) / blows
			blow(S, lerpf(e["x"], e["bx"], u), lerpf(e["y"], e["by"], u), w * 1.5, 0.8)
		for i in craft.some(int(far * 3.0)):
			var u := craft.between(0.0, 1.0)
			craft.streak(_floor(lerpf(e["x"], e["bx"], u), lerpf(e["y"], e["by"], u)) + Vector3(0, 0.1, 0), _way(craft.between(0.0, TAU), 1.1) * craft.between(2.0, 6.0), 0.0, craft.between(0.04, 0.09), 0.08, craft.between(0.4, 0.9), FIRE_THROWN, 0.7, -13.0, 1.2)
		return
	var sweep: float = e.get("sweep", 0.2)
	var life: float = float(e.get("hold", 1.2)) + 0.45
	var steps := clampi(int(far / 0.36), 5, 22)
	for i in steps:
		var u := (i + 0.5) / steps
		var jag := sin(i * 2.3) * 0.12 + sin(i * 0.9) * 0.08
		var mid := _floor(lerpf(e["x"], e["bx"], u), lerpf(e["y"], e["by"], u)) + _way(dir + PI * 0.5) * jag
		if not _dry(mid):
			continue
		var half := w * (0.35 + 0.3 * sin(u * PI))
		var q := _px(mid)
		if i % 2 == 0:
			fx.abilities._after(u * sweep, func() -> void: fx.mark(q.x, q.y, w * 2.6, 2.2, 0.95, life, 0.6, Color(1.0, 0.38, 0.10), "cracks", 0.9))
		for side in [-1.0, 1.0]:
			var out: float = dir + PI * 0.5 * side
			craft.slab(mid + _way(out) * half + Vector3(0, 0.02, 0), out, craft.between(0.38, 0.66) * (0.75 + w * 0.5), craft.between(0.55, 1.0), craft.between(0.08, 0.2), life + craft.between(-0.15, 0.15), u * sweep)
		if i % 3 == 0:
			fx.abilities._after(u * sweep, func() -> void:
				fx.matter.puff(mid + Vector3(0, 0.2, 0), 1.2, 0.8, _dust(0.45), Vector3(0, 0.9, 0))
				_rubble(S, mid, w * 0.6, 3))

# ---------------------------------------------------------------- chains

## Lunte: sparks spray from the burning end of the fuse.
func fuse_spark(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var p := _up(t["x"], t["y"], 5.0)
	if int(t.get("st", 0)) == 9 or not _beat(st, "spray", 0.03):
		return
	for i in 2:
		craft.streak(p, _way(craft.between(0.0, TAU), craft.between(0.4, 1.4)) * craft.between(1.5, 3.8), p.y - 0.1, craft.between(0.03, 0.06), 0.06, craft.between(0.25, 0.55), FIRE_THROWN, 1.0, -11.0, 1.4)
	if _beat(st, "puff", 0.09):
		fx.matter.blast(p + Vector3(0, 0.1, 0), 0.75, 0.4, S["main"], Fx.SOOT, 1.0, Vector3(0, 0.8, 0), 0.7)
	_lamp(st, p + Vector3(0, 0.6, 0), Color(1.0, 0.6, 0.25), 0.8, 2.4)

## Kaeltebruecke: a ridge of splinters from enemy to enemy.
func ice_bridge(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var walls: Array = t.get("walls", [])
	var list: Array = []
	for w in walls:
		list.append([Vector2(w[0], w[1]), Vector2(w[2], w[3])])
	if list.is_empty():
		var P: Array = t.get("show", [])
		for i in maxi(0, P.size() - 1):
			list.append([P[i], P[i + 1]])
	var fade: float = clampf(float(t.get("fade", 1.0)), 0.0, 1.0)
	var own := float(t.get("id", 0)) * 17.0
	var body: Color = S["body"]
	for i in mini(list.size(), 10):
		var a: Vector2 = list[i][0]
		var b: Vector2 = list[i][1]
		var span := a.distance_to(b)
		if span < 4.0 or fade <= 0.02:
			continue
		var born := "w%d" % i
		if not st.has(born):
			st[born] = fx.time
			var c := (a + b) * 0.5
			fx.flash(_up(c.x, c.y, 16.0), Color(0.55, 0.82, 1.0), 7.0, span / U.UNITS_PER_M + 1.0, 0.25)
			for j in 3:
				var m := a.lerp(b, (j + 0.5) / 3.0)
				fx.matter.puff(_floor(m.x, m.y) + Vector3(0, 0.25, 0), 1.3, 0.9, FROST_MIST, Vector3(craft.between(-0.4, 0.4), 0.2, 0.3))
			if sim.map.is_dry(c.x, c.y):
				fx.mark(c.x, c.y, minf(span / U.UNITS_PER_M * 1.1, 3.0), 0.0, 0.0, 3.6, 1.2, (S["light"] as Color).darkened(0.35), "rime", 1.6)
		var age: float = fx.time - float(st[born])
		var number := own + i * 41.0
		if walls.is_empty():                  # from enemy to enemy: it goes along with them
			_ridge(a, b, number, fade, age, body)
		else:                                 # a wall of its own stays where it is
			craft.keep(st, _floor(a.x, a.y), fade, func() -> void: _ridge(a, b, number, 1.0, age, body), "wall%d" % i, [a, b])
		if _beat(st, "m%d" % i, 0.5):
			var m := a.lerp(b, craft.between(0.1, 0.9))
			fx.matter.puff(_floor(m.x, m.y) + Vector3(0, 0.2, 0), 1.0, 1.0, FROST_MIST, _way(craft.between(0.0, TAU)) * 0.3)
	for i in range(mini(walls.size(), 10), 10):      # a wall that is gone takes its mesh along
		if st["own"].has("wall%d" % i):
			(st["own"]["wall%d" % i] as Node3D).visible = false

func _ridge(a: Vector2, b: Vector2, own: float, tall: float, age: float, body: Color) -> void:
	var dir := deg_to_rad(U.pdir(a.x, a.y, b.x, b.y))
	var n := clampi(int(a.distance_to(b) / 8.0), 3, 14)
	for j in n:
		var one := own + j
		var u := (j + 0.5 + (_chance(one) - 0.5) * 0.7) / n
		var q := a.lerp(b, u)
		var sway := (_chance(one + 0.3) - 0.5) * 2.0
		var high := (0.55 + 0.75 * _chance(one + 0.6)) * (0.65 + 0.45 * sin(u * PI)) * tall
		craft.hold(_floor(q.x, q.y) + _way(dir + PI * 0.5) * sway * 0.13 - Vector3(0, 0.08, 0), (_way(dir + PI * 0.5) * sway * 0.45 + _way(dir) * (_chance(one + 0.8) - 0.5) * 0.5 + Vector3.UP).normalized() * high, high * 0.24,
			body.lerp(ICE_PALE, 0.4 * _chance(one + 0.9)), one, age - u * 0.12, 10.0, 1.0)

## Boeenwurf: a small whirlwind that picks up whom it reaches.
func gust(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var own := float(t.get("id", 0))
	var p := _up(t["x"], t["y"], 2.0)
	var f := _heading(st, p, t.get("dir", 0.0))
	craft.swirl(p, 0.62, 0.16, 1.25, 4.5, GALE, 0.72, own, 0.3, 0.55, fx.time * 12.0)              # torn open, never a ring
	craft.swirl(p + Vector3(0, 0.3, 0), 0.46, 0.12, 1.1, 5.5, GALE, 0.6, own + 4.0, 0.3, 0.45, fx.time * 12.0 + 3.4)
	craft.swirl(p + Vector3(0, 0.05, 0), 0.80, 0.24, 0.0, 2.5, GALE, 0.36, own + 2.0, 0.2, 0.30, fx.time * 8.0 + 1.5)
	trail(S, st, p + Vector3(0, 0.4, 0), f, 0.9)

## Sternzeichen: a star at every point, a thread of gold from one to the next.
func star_chain(_S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var P: Array = t.get("show", [])
	if P.is_empty() or not _beat(st, "sky", 0.09):
		return
	for i in mini(P.size(), 14):
		var q: Vector2 = P[i]
		var p := _up(q.x, q.y, 24.0)
		var a := i * 1.3 + fx.time * 0.8
		for j in 4:
			craft.shaft(p, (Vector3(cos(a + j * PI * 0.5), 0, 0) + Vector3.UP * sin(a + j * PI * 0.5)) * (0.42 if j % 2 else 0.6), 0.11, GOLD, 0.2, 0.0, 0.2, 0.0, 0.85)
		if i + 1 < P.size():
			var n: Vector2 = P[i + 1]
			craft.wisp(p, _up(n.x, n.y, 24.0), 0.14, 0.05, GOLD, 0.24, 0.0, 0.8, 1.0)

## ... and all of it flares at once.
func star_sign(S: Dictionary, e: Dictionary) -> void:
	var P: Array = e.get("points", [])
	for i in P.size():
		var a := P[i] as Vector2
		var b := P[(i + 1) % P.size()] as Vector2
		if P.size() > 1:
			craft.shaft(_up(a.x, a.y, 14.0), _up(b.x, b.y, 14.0) - _up(a.x, a.y, 14.0), 0.4, GOLD, 0.4, 0.0, 0.9, 0.9, 0.6)
		if i < 8:             # rays over the ground, no pillars: they would stand like a cage
			for j in 6:
				craft.shaft(_up(a.x, a.y, 12.0), _way(j * TAU / 6.0 + i, 0.05) * craft.between(0.6, 1.0), 0.18, GOLD, 0.30, 0.0, 0.25, 0.0, 0.85)
			hit(S, _up(a.x, a.y, 14.0), Vector3(0, 0.6, 0))
	if P.size() < 2:
		blow(S, e["x"], e["y"], clampf(float(e["radius"]) / U.UNITS_PER_M, 0.6, 2.5))

## Schicksalsband: threads of shadow that bind them; they tighten and writhe.
func band(_S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var P: Array = t.get("show", [])
	var h: float = t.get("lh", 22.0)
	if P.is_empty() or not _beat(st, "tie", 0.10):
		return
	for i in mini(P.size(), 9):
		var a: Vector2 = P[i]
		var p := _up(a.x, a.y, h)
		if i + 1 < P.size():
			var b: Vector2 = P[i + 1]
			var q := _up(b.x, b.y, h)
			craft.wisp(p, q, 0.24, 0.16, SOUL, 0.30, 0.0, 1.0, 0.95)
			craft.wisp(p, q, 0.12, 0.34, SOUL, 0.34, 0.03, 0.8, 0.95)
		if fmod(fx.time * 3.0 + i, 3.0) < 0.35:
			fx.matter.puff(p - Vector3(0, 0.3, 0), 0.9, 0.7, GLOOM, Vector3(0, 0.4, 0))
			craft.sweep(p - Vector3(0, 0.15, 0), 0.5, 0.36, 0.4, SOUL, 0.8, {"inner": 0.7, "turns": 1.6, "arc": 0.7, "from": craft.between(0.0, TAU), "cover": 0.5, "sweep": 2.5})
