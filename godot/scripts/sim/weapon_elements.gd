class_name WeaponElements
extends RefCounted
## The element versions on her weapon (scripts/weapon_elements and fm_el_hit of the GameMaker version, numbers
## unchanged): the version of the stage that owns a hit changes how it plays, not only its colour.
##   fire       Glutkern: +50 % damage, -22 % pace; hits ignite (3 s, 12 % of the hit a second), every fourth hit
##              explodes (radius 72, 60 %), at most every 0.35 s
##   ice        Frostkern: -10 % damage; hits chill (2.5 s, pace 60 %, bosses 85 %), the third freezes for 1.2 s
##              (then 3.5 s no new freeze), a hit on a frozen one shatters it with the damage once more; bosses never
##              freeze
##   lightning  Sturmkern: +8 % pace, -20 % damage; shock 1.5 s, a hit jumps on to up to two more within 150 (55 % and
##              35 %), at most one chain every 0.12 s
##   wind, earth, light, dark play the archetypes of the forms (fm_el_hit): a push of 140, a stagger of 0.3 s, a heal
##   of 4 % of the hit (at most 2 a second), a soul that jumps to the nearest other enemy within 220 when it dies (60 %).
## The guard `proc` keeps explosions, arcs and shatters from setting themselves off again.

const DEFS := {
	0: {"title": "Glutkern", "haste": -0.22, "dmg": 0.5, "burn_s": 3.0, "burn_part": 0.12, "blast_every": 4, "blast_r": 72.0, "blast_part": 0.6, "blast_gap": 0.35},
	1: {"title": "Frostkern", "haste": 0.0, "dmg": -0.1, "chill_s": 2.5, "chill": 0.6, "chill_boss": 0.85, "freeze_hits": 3, "freeze_s": 1.2, "freeze_lock": 3.5, "shatter_part": 1.0},
	2: {"title": "Sturmkern", "haste": 0.08, "dmg": -0.2, "arcs": 2, "arc_range": 150.0, "arc_parts": [0.55, 0.35], "shock_s": 1.5, "arc_gap": 0.12},
}
const ARCH := {"push": 140.0, "stagger": 0.3, "light_part": 0.04, "light_cap": 2.0, "soul_s": 3.0, "soul_part": 0.6, "soul_range": 220.0}
const SOULS_MAX := 24
const SOUL_SPEED := 380.0

## What a version does on her hits, for the talent window (weapon_element_text, fm_el_text(_, true)).
const TEXT := [
	"Glutkern: schwer und langsam, +50 % Schaden, -22 % Angriffstempo. Treffer entzuenden den Gegner, jeder vierte Treffer explodiert.",
	"Frostkern: Kontrolle, -10 % Schaden. Treffer unterkuehlen, der dritte friert den Gegner ein. Ein Treffer auf Gefrorene zersplittert sie mit doppeltem Schaden. Bosse werden nur leicht verlangsamt.",
	"Sturmkern: Ketten, +8 % Angriffstempo, -20 % Schaden. Jeder Treffer springt auf bis zu zwei weitere Gegner ueber (55 % und 35 % Schaden).",
	"Treffer stossen normale Gegner zurueck.",
	"Treffer lassen normale Gegner taumeln.",
	"Treffer heilen dich ein wenig.",
	"Getroffene tragen eine Seele: Stirbt der Gegner, springt sie auf den naechsten ueber.",
]

var hit_count := 0
var blast_next := -10.0
var arc_next := -10.0
var light_t := -10.0
var light_sum := 0.0
var proc := false
var souls: Array = []             # dark: {x, y, t (enemy id), dmg, age}

static func haste(el: int) -> float:
	return float(DEFS[el]["haste"]) if DEFS.has(el) else 0.0

static func dmg_factor(el: int) -> float:
	return 1.0 + float(DEFS[el]["dmg"]) if DEFS.has(el) else 1.0

## A hit of her weapon with element `el` landed on enemy i with `dealt` damage (weapon_element_hit).
func on_hit(sim, i: int, dealt: float, el: int) -> void:
	if el < 0 or proc or dealt <= 0.0:
		return
	var H: Horde = sim.horde
	var boss := Form.boss(H, i)
	var now: float = sim.time
	proc = true
	match el:
		0:
			var d: Dictionary = DEFS[0]
			H.burn_max(i, float(d["burn_s"]) * 60.0, dealt * float(d["burn_part"]), RunStats.WEAPON)
			hit_count += 1
			if hit_count >= int(d["blast_every"]) and (now >= blast_next or now < blast_next - float(d["blast_gap"])):
				hit_count = 0
				blast_next = now + float(d["blast_gap"])
				var bx := H.x[i]
				var by := H.y[i] - 10.0
				for v in H.in_radius(bx, by, float(d["blast_r"])):
					if H.hp[v] > 0.0:
						H.damage(sim, v, dealt * float(d["blast_part"]), 0, U.pdir(bx, by, H.x[v], H.y[v] - 10.0))
				sim.emit({"t": "wel_blast", "x": bx, "y": by + 10.0, "r": d["blast_r"]})
		1:
			var d: Dictionary = DEFS[1]
			Form.slow(H, i, float(d["chill_s"]) * 60.0, float(d["chill_boss"]) if boss else float(d["chill"]))
			if not boss:
				if H.frozen[i] > 0.0:
					# shatter: the frozen body breaks under the hit
					H.frozen[i] = 0.0
					H.hit_stun[i] = minf(H.hit_stun[i], 0.1)
					sim.emit({"t": "wel_shatter", "x": H.x[i], "y": H.y[i]})
					H.damage(sim, i, dealt * float(d["shatter_part"]), 0, 0.0)
				elif H.freeze_lock[i] <= now:
					if H.frost_until[i] < now:
						H.frost_n[i] = 0
					H.frost_n[i] += 1
					H.frost_until[i] = now + float(d["chill_s"])
					if H.frost_n[i] >= int(d["freeze_hits"]):
						H.frost_n[i] = 0
						H.freeze_lock[i] = now + float(d["freeze_lock"])
						Form.freeze(H, i, float(d["freeze_s"]))
						H.vx[i] = 0.0
						H.vy[i] = 0.0
						sim.emit({"t": "wel_freeze", "x": H.x[i], "y": H.y[i]})
		2:
			var d: Dictionary = DEFS[2]
			Form.shock(H, i, float(d["shock_s"]) * 60.0)
			if not (now < arc_next and now >= arc_next - float(d["arc_gap"])):
				arc_next = now + float(d["arc_gap"])
				var fx0 := H.x[i]
				var fy0 := H.y[i]
				var taken := {H.ids[i]: true}
				var parts: Array = d["arc_parts"]
				for nn in int(d["arcs"]):
					var best := -1
					var bd := float(d["arc_range"])
					for c in H.in_radius(fx0, fy0, bd):
						if H.hp[c] <= 0.0 or taken.has(H.ids[c]):
							continue
						var dd := U.pdist(fx0, fy0, H.x[c], H.y[c])
						if dd < bd:
							bd = dd
							best = c
					if best < 0:
						break
					taken[H.ids[best]] = true
					sim.emit({"t": "wel_arc", "x0": fx0, "y0": fy0, "x1": H.x[best], "y1": H.y[best]})
					Form.shock(H, best, float(d["shock_s"]) * 60.0)
					H.damage(sim, best, dealt * float(parts[mini(nn, parts.size() - 1)]), 0, U.pdir(fx0, fy0, H.x[best], H.y[best]))
					fx0 = H.x[best]
					fy0 = H.y[best]
		3:
			if not boss:
				var a := U.pdir(sim.hero.x, sim.hero.y, H.x[i], H.y[i])
				H.knock_vx[i] = U.ldx(ARCH["push"], a)
				H.knock_vy[i] = U.ldy(ARCH["push"], a)
		4:
			if not boss:
				H.hit_stun[i] = maxf(H.hit_stun[i], ARCH["stagger"])
		5:
			if now > light_t + 1.0:
				light_t = now
				light_sum = 0.0
			var hero: Hero = sim.hero
			var h := minf(dealt * float(ARCH["light_part"]), float(ARCH["light_cap"]) - light_sum)
			if h > 0.0 and hero.hp < hero.max_hp:
				var b := hero.hp
				hero.hp = minf(hero.max_hp, hero.hp + h)
				light_sum += hero.hp - b
				sim.healed += hero.hp - b
				sim.stats.heal(RunStats.WEAPON, hero.hp - b, sim.time)
		6:
			H.wsoul_until[i] = now + float(ARCH["soul_s"])
			H.wsoul_dmg[i] = dealt
	proc = false

## Every step: the souls of the fallen (dark) fly to their next enemy and strike it (fm_on_death, the souls of fm_step).
func step(sim) -> void:
	var H: Horde = sim.horde
	for w in H.wsouls:
		if souls.size() >= SOULS_MAX:
			break
		var best := -1
		var bd := float(ARCH["soul_range"])
		for c in H.in_radius(w["x"], w["y"], bd):
			if H.hp[c] <= 0.0:
				continue
			var dd := U.pdist(w["x"], w["y"], H.x[c], H.y[c])
			if dd < bd:
				bd = dd
				best = c
		if best >= 0:
			souls.append({"x": w["x"], "y": w["y"] - 10.0, "t": H.ids[best], "dmg": float(w["dmg"]) * float(ARCH["soul_part"]), "age": 0.0})
	var k := souls.size() - 1
	while k >= 0:
		var s: Dictionary = souls[k]
		s["age"] += U.DT
		var t := H.index_of(int(s["t"]))
		if t < 0 or H.hp[t] <= 0.0 or s["age"] > 3.0:
			souls.remove_at(k)
			k -= 1
			continue
		var dx: float = H.x[t] - s["x"]
		var dy: float = H.y[t] - 10.0 - s["y"]
		var d := sqrt(dx * dx + dy * dy)
		var mv := SOUL_SPEED * U.DT
		if d <= mv + 6.0:
			souls.remove_at(k)
			var dealt := H.damage(sim, t, s["dmg"], 0, U.pdir(s["x"], s["y"], H.x[t], H.y[t]))
			sim.emit({"t": "wel_soul_hit", "x": H.x[t], "y": H.y[t]})
			on_hit(sim, t, dealt, 6)
		else:
			s["x"] += dx / d * mv
			s["y"] += dy / d * mv
		k -= 1

func clear() -> void:
	souls.clear()
	hit_count = 0
