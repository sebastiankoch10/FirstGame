extends RefCounted
## Tests of the air of a level (K81 package 5, Teil 6; weather and atmos_fx of the GameMaker version): the weather
## turns through its kinds on its clock and moves the wind, the motes stay around the picture and thin out in a big
## horde, the pools of the shafts lie still on the ground, at most five fireflies carry a light.

var T

func run_all(runner) -> void:
	T = runner
	test_weather()
	test_motes()
	test_shafts()
	test_fireflies()

func test_weather() -> void:
	var a := Atmos.new()
	var kinds: Array = [a.kind]
	var t := 0.0
	var changes: Array = []
	while t < 35.0 + 226.0 + 0.5:
		var n0 := a.transitions
		a.weather_step(0.05)
		t += 0.05
		if a.transitions != n0:
			kinds.append(a.kind)
			changes.append(snappedf(t, 0.05))
	T.check("weather: mist for 35 s, then wind, gust, cloud, light rain, heavy rain, light rain, clearing, mist, clear, wind (weather_step)",
		kinds.slice(0, 11) == ["mist", "wind", "gust", "cloud", "light_rain", "heavy_rain", "light_rain", "clearing", "mist", "clear", "wind"]
		and absf(float(changes[0]) - 35.0) < 0.06 and absf(float(changes[1]) - 63.0) < 0.06 and absf(float(changes[2]) - 71.0) < 0.06, str(changes.slice(0, 4)))
	# the gust: the wind follows its target 1 in about three seconds
	var g := Atmos.new()
	var wind_end := 0.0
	var wind_low := 1.0
	for k in int(71.0 / 0.05):
		g.weather_step(0.05)
		if g.kind == "gust":
			wind_end = g.wind
		if g.kind == "wind" and g.remaining < 1.0:
			wind_low = g.wind
	T.check("weather: the gust drives the wind up to about 0.9, the wind before it stays at 0.1 (profile of the levels)",
		wind_end > 0.88 and absf(wind_low - 0.1) < 0.005, "%.3f / %.3f" % [wind_end, wind_low])
	T.check("weather: no rain and no fog in any level (the profile of the template), only the wind moves",
		g.rain == 0.0 and g.target_fog == 0.0)

func test_motes() -> void:
	var a := Atmos.new()
	var view := Rect2(1000, 2000, 960, 540)
	a.step(0.016, view, 0)
	T.check("atmos: 60 dust, 30 pollen and 12 fireflies around the picture (atmos_profile)", a.count == 102 and a.shown() == 102)
	var inside := true
	var moved := 0
	var x0 := a.mx.duplicate()
	var view2 := Rect2(1300, 1900, 960, 540)
	for k in 120:
		a.step(1.0 / 60.0, view2, 0)
	for i in a.count:
		if a.mx[i] < view2.position.x - Atmos.EDGE - 0.01 or a.mx[i] > view2.end.x + Atmos.EDGE + 0.01:
			inside = false
		if a.my[i] < view2.position.y - Atmos.EDGE - 0.01 or a.my[i] > view2.end.y + Atmos.EDGE + 0.01:
			inside = false
		if absf(a.mx[i] - x0[i]) > 0.5:
			moved += 1
	T.check("atmos: the motes drift and wrap into the picture when the camera moves", inside and moved > 80, "%d moved" % moved)
	a.step(0.016, view2, 80)
	var half := a.shown()
	a.step(0.016, view2, 300)
	T.check("atmos: a big horde thins them out (1.25 - enemies / 160, at least 35 %)",
		absf(a.share - 0.35) < 0.001 and half == ceili(102 * 0.75) and a.shown() == ceili(102 * 0.35), "%d / %d" % [half, a.shown()])
	var s0 := a.strength(0)
	a.step(0.0, view2, 0)
	T.check("atmos: they stand while the game stands", a.strength(0) == s0)

func test_shafts() -> void:
	var a := Atmos.new()
	var A := Rect2(2000, 2000, 1400, 1000)
	var B := Rect2(2100, 2050, 1400, 1000)
	var pa := a.shafts(A)
	var pb := a.shafts(B)
	var same := true
	var both := 0
	for q in pa:
		var p := Vector2(q["x"], q["y"])
		if A.grow(-300).has_point(p) and B.grow(-300).has_point(p):
			both += 1
			var found := false
			for r in pb:
				if Vector2(r["x"], r["y"]).distance_to(p) < 0.01:
					found = true
			same = same and found
	var strong := true
	for q in pa:
		strong = strong and float(q["k"]) > 0.0 and float(q["k"]) <= 0.6 and float(q["r"]) >= 92.0 * 0.7 * 1.9 - 0.01
	T.check("atmos: the pools of the shafts lie still on the ground when the camera moves, strength at most 0.6",
		both > 0 and same and strong and pa.size() >= 3, "%d pools, %d in both" % [pa.size(), both])

func test_fireflies() -> void:
	var a := Atmos.new()
	var most := 0
	var ok := true
	for k in 600:
		a.step(1.0 / 60.0, Rect2(0, 0, 960, 540), 0)
		var fl := a.firefly_lights()
		most = maxi(most, fl.size())
		for f in fl:
			ok = ok and Atmos.GROUPS[a.group[f[0]]]["fly"] and float(f[1]) >= 0.55 * 0.2 - 0.001
	T.check("atmos: at most five fireflies carry a small light, only while they glow", ok and most == 5, str(most))
