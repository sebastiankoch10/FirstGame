extends BossPicture
## Die Maskenprozession (Boss-Design E6h; Viper Napuatzi of Path of Exile 2): runes of gold drawn into the ground stroke
## by stroke that break out one after the other, and the red grief of the masks: tears that fall, a cry that runs.

const GRIEF := BossMatter.GRIEF
const RUNE := BossMatter.RUNE
const LOOKS := {
	"masks_tear": [GRIEF, "own", {}],
	"masks_gold": [RUNE, "own", {}],
	"masks_cry": [GRIEF, "turn", {"tall": 0.95}],
	"masks_seal": [RUNE, "own", {}],
	"masks_wail": [GRIEF, "burst", {"run": 0.14, "tall": 0.95}],
	"masks_prick": [RUNE, "own", {}],
	"masks_field": [RUNE, "own", {}],
	"masks_rage": [GRIEF, "turn", {}],
}
const MASKS_H := 137.0            # its leading mask over its foot (art pixels; BossView._masks)

func tint() -> Color:
	return Color(1.0, 0.74, 0.66)

func takes(z: Dictionary, mat: int) -> bool:
	return mat == RUNE and z["kind"] in ["ons_blast", "ons_zone"] and z["shape"] == "circle"

func _at(x: float, y: float, h: float = 0.0) -> Vector3:
	return c.ground_at(x, y + Hazards.FEET) + Vector3(0, h, 0)

func _face(b: Dictionary) -> Vector3:
	return U.fig3(b["x"], float(b["y"]) - 3.0, MASKS_H + float(b["court"]["hop"])) + Vector3(0, sim.map.floor_h(b["x"], b["y"]) / M, 0)

func source(z: Dictionary, b: Dictionary) -> Vector3:
	var d := Vector2(float(z["x"]) - float(b["x"]), float(z["y"]) - float(b["y"]) + Hazards.FEET)
	return _face(b) + Vector3(d.x / M, -0.6, 0) if d.length() < 110.0 else Vector3.INF

func frame(b: Dictionary) -> void:
	var q := rising(b)
	var p := _face(b)
	c.lamp(p, BossMatter.LAMP[GRIEF], 0.8 + 1.2 * q, 6.0)
	if c.beat("weeps", 0.13):                            # the masks weep; what they weep glows out on the ground
		var x := c.between(-2.0, 2.0)
		c.craft.streak(p + Vector3(x, -0.3 - 0.35 * absf(x), 0.05), Vector3(0, -0.4, 0), c.ground_at(b["x"], b["y"]).y, c.between(0.04, 0.08), 0.14, 1.4, c.tone(GRIEF, 1.0), 0.7, -5.0, 0.2)
	if c.beat("mourns", 0.17):
		c.matter.puff(c.ground_at(b["x"], b["y"]) + Vector3(c.between(-1.0, 1.0), 0.4, 0), c.between(1.2, 1.9), 1.6, BossMatter.HAZE[GRIEF], Vector3(c.between(-0.3, 0.3), 0.3, 0))
	var keep: Array = []
	for k in _kept:                                      # what broke out glows on for a while
		var u := (c.time - float(k["at"]) - 0.5) / 4.0
		if u < 1.0:
			keep.append(k)
			if u > 0.0:
				sigil(k["p"], k["r"], k["own"], 1.0, 0.7 * (1.0 - u) * (1.0 - u))
	_kept = keep
	if q > 0.0 and c.beat("sings", lerpf(0.10, 0.03, q)):
		var off := c.way(c.between(0.0, TAU), c.between(-0.4, 0.9)) * c.between(1.2, 2.6)
		c.craft.streak(p + off, -off * 2.0, p.y - 6.0, 0.05, 0.12, 0.45, c.tone(RUNE, 1.0), 1.0, 0.0, 0.2)

func signs(z: Dictionary, mat: int, _o: Dictionary, q: float, left: float) -> bool:
	match String(z["kind"]):
		"masks_tear":
			c.ground_of(z, GRIEF, 0.14 + 0.36 * q * q + 0.4 * clampf(1.0 - left / 0.16, 0.0, 1.0), minf(1.0, 0.25 + q), 0.3 * q, fmod(float(z["id"]) * 0.618, 1.0))
			if left < 0.55:
				_tear(z, 1.0 - left / 0.55)
		"masks_gold":
			c.ground_of(z, RUNE, 0.12 + 0.34 * q * q + 0.4 * clampf(1.0 - left / 0.16, 0.0, 1.0), minf(1.0, 0.2 + 1.1 * q), 0.0, fmod(float(z["id"]) * 0.618, 1.0))
			script(z, q)
		"masks_seal", "masks_prick", "ons_blast", "ons_zone":
			c.ground_of(z, RUNE, 0.06 + 0.22 * q * q + 0.4 * clampf(1.0 - left / 0.16, 0.0, 1.0), minf(1.0, 0.25 + q), 0.0, fmod(float(z["id"]) * 0.618, 1.0))
			sigil(_at(z["x"], z["y"]), float(z["r"]) / M * 0.92, float(z["id"]), minf(1.0, q * 1.35), 0.35 + 0.9 * q * q + 1.2 * clampf(1.0 - left / 0.16, 0.0, 1.0))
		"masks_field":                                   # it was shown before: now only a breath of warning
			c.ground_of(z, RUNE, 0.05 + 0.16 * q * q, 1.0, 0.0, fmod(float(z["id"]) * 0.618, 1.0))
			written(z, 1.0, 0.25 + 1.1 * q * q)
		_:
			return false
	return mat >= 0

func shown(s: Dictionary, mat: int, k: float, q: float) -> bool:
	if s["shape"] != "cone":
		return false
	c.ground_of(s, mat, 0.18 * k, minf(1.0, 0.35 + 2.2 * q), 0.0, fmod(float(s["id"]) * 0.618, 1.0))
	written(s, minf(1.0, q * 2.6), 1.15 * k)
	return true

func body(z: Dictionary, _mat: int, _o: Dictionary, since: float, act: float) -> void:
	var up := clampf((act - since) / maxf(0.1, act * 0.6), 0.0, 1.0)
	match String(z["kind"]):
		"masks_gold":
			if z.has("sweep_from") or float(z["active"]) < 0.8 and source(z, _boss(z)) != Vector3.INF:
				c._ray(z, RUNE, {}, since, act)
			else:
				c.stand(z, RUNE, {}, since, act)
		"masks_seal", "masks_prick":
			c.ground_of(z, RUNE, 0.8 * up, 1.0, 0.0, 0.3)
			sigil(_at(z["x"], z["y"]), float(z["r"]) / M * 0.92, float(z["id"]), 1.0, 2.2 * up)
			_shaft(_at(z["x"], z["y"]), float(z["r"]) / M, up, float(z["id"]))
		"masks_tear":
			c.stand(z, GRIEF, {"tall": 0.8, "low": true}, since, act)

func _boss(z: Dictionary) -> Dictionary:
	var b := c.boss_of(z)
	return b if not b.is_empty() else {"x": 1e6, "y": 1e6, "court": {"hop": 0.0}}

func blow(z: Dictionary, _mat: int, _o: Dictionary) -> void:
	var foot := _at(z["x"], z["y"])
	var r := float(z["r"]) / M
	match String(z["kind"]):
		"masks_tear":
			c.impact(z, GRIEF, {})
		"masks_gold":
			if z.has("sweep_from") or float(z["active"]) < 0.8 and source(z, _boss(z)) != Vector3.INF:
				c.sound(RUNE, "cast", 0.8)
				c.fx.rig.add_trauma(0.2)
				c.trace(z, RUNE, 2.4, 0.8)
			else:
				c.blow(z, RUNE, {"run": 0.12, "many": 40.0})
		"masks_seal", "masks_prick", "ons_blast", "ons_zone":
			c.sound(RUNE, "hit")
			c.fx.rig.add_trauma(0.16)
			c.trace(z, RUNE, 3.0, 0.9)
			c.light_falls(foot, r, RUNE)
			for i in c.craft.some(18):
				var a := c.between(0.0, TAU)
				c.craft.streak(foot + c.way(a) * r * c.between(0.2, 0.95), Vector3(c.between(-0.5, 0.5), c.between(2.5, 8.0), 0), foot.y, c.between(0.05, 0.10), 0.12, c.between(0.5, 1.1), c.tone(RUNE, 1.0), 1.0, -5.0, 0.8)
			for i in 5:
				c.craft.slab(foot + c.way(i * 1.26 + c.between(0.0, 0.6)) * r * 0.6, i * 1.26, c.between(0.4, 0.8), c.between(0.3, 0.8), c.between(0.10, 0.3), c.between(0.7, 1.3))
			_kept.append({"p": foot, "r": r * 0.92, "own": float(z["id"]), "at": c.time})
			if _kept.size() > 7:
				_kept.pop_front()
		"masks_field":
			c.blow(z, RUNE, {"run": 0.12, "many": 60.0, "tall": 1.0})

# ---------------------------------------------------------------- runes

var _kept: Array = []             # runes that glow out: p, r, own, at

## The light of a rune that has broken out stands over it.
func _shaft(foot: Vector3, r: float, up: float, own: float) -> void:
	if up > 0.0 and c.beat("shaft%d" % int(own), 0.05):
		for i in 5:
			var a := i * 2.39996 + own
			var p := foot + c.way(a) * r * 0.75 * sqrt((i + 0.5) / 5.0)
			c.craft.strand(p, p + Vector3(0, c.between(1.8, 3.4) * up, 0), 0.24 * r * up, 0.0, BossMatter.LAMP[RUNE], 0.10, 0.0, 0.6, 0.6, 0.5)
	c.lamp(foot + Vector3(0, 1.2, 0), BossMatter.LAMP[RUNE], 2.4 * up, 7.0)

# ---------------------------------------------------------------- a tear

func _tear(z: Dictionary, u: float) -> void:
	var foot := _at(z["x"], z["y"])
	var p := foot + Vector3(0.3, 9.0, -2.0) * (1.0 - u * u)
	c.comet(p, Vector3(0.1, 1.0, -0.2).normalized(), 0.75, GRIEF, 1.4)

# ---------------------------------------------------------------- Totenmesse

## The mass for the dead: a great rune is drawn round her, circle inside circle; one after the other they light up from
## the outside in, the last lies under her feet.
func final(b: Dictionary, q: float, ebb: float) -> void:
	var foot := c.ground_at(sim.hero.x, sim.hero.y)
	c.closing(GRIEF, q, ebb, lerpf(12.5, 3.0, q), 0.85, 0.6)
	for i in 5:
		var r: float = [8.4, 6.4, 4.6, 3.0, 1.6][i]
		var at := 0.06 + 0.16 * i
		var d := clampf((q - at) / 0.16, 0.0, 1.0)
		if d > 0.0:
			sigil(foot, r, 30.0 + i * 5.0, d, (0.35 + 1.0 * q * q + 1.6 * clampf((q - 0.92) / 0.08, 0.0, 1.0)) * ebb, i in [0, 3])
	if c.beat("mass", 0.05) and q > 0.1 and ebb >= 1.0:
		var a := c.between(0.0, TAU)
		var far := c.between(1.6, 8.4)
		var p := foot + c.way(a) * far
		c.craft.strand(p, p + Vector3(0, c.between(1.0, 3.5) * (0.4 + q), 0), 0.12 + 0.2 * q, 0.0, BossMatter.LAMP[RUNE], 0.3, 0.0, 0.6 * q, 0.6, 0.6)
	var h := _face(b)
	c.lamp(h, BossMatter.LAMP[GRIEF], (1.5 + 3.0 * q) * ebb, 12.0)
	c.lamp(foot + Vector3(0, 1.5, 0), BossMatter.LAMP[RUNE], 3.5 * q * ebb, 12.0)

func doom(_b: Dictionary) -> void:
	c.end_of_all([RUNE, GRIEF])
	c.light_falls(c.ground_at(sim.hero.x, sim.hero.y), 4.0, RUNE)
