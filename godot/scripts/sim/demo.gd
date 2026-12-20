class_name Demo
## She plays by herself, the same way every run: for recordings, measurements and the load test.
## A fixed round through the water court, up to the gate, into the dry hall and back.

const ROUTE := [[0.0, -22.0], [6.0, -19.0], [2.0, -15.5], [0.0, -9.0], [-4.0, -8.5], [3.0, -8.5], [0.0, -9.5], [0.0, -15.0], [-7.0, -18.0], [-6.0, -22.0]]
const STAY := 150      # steps she holds each place and fights

static func input(sim: Sim) -> Dictionary:
	var leg := (sim.tick / (STAY + 90)) % ROUTE.size()
	var phase := sim.tick % (STAY + 90)
	var goal := U.m_to_u(ROUTE[leg][0], ROUTE[leg][1])
	var d := U.pdist(sim.hero.x, sim.hero.y, goal.x, goal.y)
	if phase < 90 and d > 8.0:
		return {"mx": goal.x - sim.hero.x, "my": goal.y - sim.hero.y, "dodge": phase == 20 and d > 120.0}
	return {}
