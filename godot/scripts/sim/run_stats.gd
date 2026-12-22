class_name RunStats
extends RefCounted
## What every source did in this run (run_spell_stats of the GameMaker version, K70): damage that reached a life,
## hits, healing that reached hers, damage a shield took for her, and the second of its first damage or healing. A
## source is an ability (its id), the weapon (0: her blade or staff and the extras of its element), the discharges
## (-3) or the reactions (-4); the damage meter (DamageMeter) reads one page of it. Talent heals and pickups belong
## to no source, as in the template.

const WEAPON := 0
const DISCHARGE := -3
const REACTION := -4
const NONE := -9                  # counted nowhere (the totals of the run still take it)
const MODES := ["Schaden", "Heilung", "Schutz"]
const EMPTY := ["Noch kein Schaden in diesem Lauf.", "Noch keine Heilung in diesem Lauf.", "Noch nichts abgewehrt in diesem Lauf."]

var by := {}                      # source -> {damage, healing, blocked, hits, t0}

func reset() -> void:
	by.clear()

func of(src: int) -> Dictionary:
	if not by.has(src):
		by[src] = {"damage": 0.0, "healing": 0.0, "blocked": 0.0, "hits": 0, "t0": -1.0}
	return by[src]

## Damage that reached a life (run_stats_damage); a burn tick is no hit.
func damage(src: int, amount: float, now: float, hit: bool = true) -> void:
	if src == NONE or amount <= 0.0:
		return
	var s := of(src)
	s["damage"] += amount
	if hit:
		s["hits"] += 1
	if s["t0"] < 0.0:
		s["t0"] = now

## Healing that reached her life (run_stats_heal).
func heal(src: int, amount: float, now: float) -> void:
	if src == NONE or amount <= 0.0:
		return
	var s := of(src)
	s["healing"] += amount
	if s["t0"] < 0.0:
		s["t0"] = now

## Damage a shield took for her (.blocked).
func block(src: int, amount: float) -> void:
	if src == NONE or amount <= 0.0:
		return
	of(src)["blocked"] += amount

func amount(src: int, mode: int) -> float:
	if not by.has(src):
		return 0.0
	return float(by[src][["damage", "healing", "blocked"][clampi(mode, 0, 2)]])

## The sum of the sources ids on page mode, with its rate per second since the first of them began (dmeter_row).
func row(mode: int, ids: Array, name: String, icon: int, el: int, now: float) -> Dictionary:
	var amt := 0.0
	var t0 := -1.0
	for id in ids:
		if not by.has(id):
			continue
		amt += amount(id, mode)
		var s: float = by[id]["t0"]
		if s >= 0.0:
			t0 = s if t0 < 0.0 else minf(t0, s)
	return {"name": name, "sid": icon, "el": el, "amount": amt, "dps": amt / maxf(1.0, now - maxf(0.0, t0)), "share": 0.0}

## The rows of page mode, largest first, with the total and the summed rate (dmeter_rows): a fusion is one row of both
## its abilities, named after its reaction; then the weapon, the discharges, the reactions and every other ability.
func rows(sim, mode: int) -> Dictionary:
	var out: Array = []
	var done := {}
	var now: float = sim.time
	var A: Abilities = sim.abilities
	for f: Form in A.active + A.passive:
		if f.fused == 0:
			continue
		var eb := AbilityData.element_of(f.fused)
		var P := Reactions.pair(f.el, eb) if f.el >= 0 and eb >= 0 and f.el != eb else {}
		var nm := ("Fusion: " + String(P["name"])) if not P.is_empty() else (f.title() + " + " + AbilityData.title(f.fused))
		var r := row(mode, [f.id, f.fused], nm, f.id, f.el, now)
		done[f.id] = true
		done[f.fused] = true
		if r["amount"] > 0.0:
			out.append(r)
	for sid: int in by:
		if done.has(sid):
			continue
		var nm := ""
		var el := -1
		match sid:
			WEAPON:
				nm = "Waffe"
			DISCHARGE:
				nm = "Entladungen"
			REACTION:
				nm = "Reaktionen"
			_:
				if sid > 0:
					var f := A.find(sid)
					nm = f.title() if f != null else AbilityData.title(sid)
					el = f.el if f != null else AbilityData.element_of(sid)
		if nm == "":
			continue
		var r := row(mode, [sid], nm, sid, el, now)
		if r["amount"] > 0.0:
			out.append(r)
	out.sort_custom(func(a, b): return a["amount"] > b["amount"])
	var total := 0.0
	var rate := 0.0
	for r in out:
		total += r["amount"]
		rate += r["dps"]
	for r in out:
		r["share"] = r["amount"] / maxf(1.0, total)
	return {"rows": out, "total": total, "dps": rate}

## One ability in this run (the strip "In diesem Lauf" of the spells tab): its damage, healing, casts and hits, a
## fusion with its partner's.
func of_ability(sim, f: Form) -> Dictionary:
	var ids: Array = [f.id] + ([f.fused] if f.fused != 0 else [])
	var out := {"damage": 0.0, "healing": 0.0, "casts": f.casts, "hits": 0}
	for id in ids:
		if by.has(id):
			out["damage"] += by[id]["damage"]
			out["healing"] += by[id]["healing"]
			out["hits"] += by[id]["hits"]
	if f.fused != 0:
		var p: Form = sim.abilities.find(f.fused)
		if p != null and p != f:
			out["casts"] += p.casts
	return out
