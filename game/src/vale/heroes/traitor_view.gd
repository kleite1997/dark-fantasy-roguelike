class_name TraitorView
extends HeroView
## The Traitor's fight, seen.

const RED: Array = [Color(1.0, 0.93, 0.86), Color(0.92, 0.26, 0.16), Color(0.32, 0.07, 0.08)]

var _lines: Array[Dictionary] = []


func _make_rig() -> HeroRig:
	var r := HeroTraitor.new()
	r.sim = sim as TraitorSim
	return r


func _move_now() -> String:
	match sim.action:
		"heavy_attack":
			return "tear"
		"attack":
			return "stab_b" if (sim as TraitorSim).combo == 2 else "stab_a"
	return ""


func _smearing() -> bool:
	return sim.action == "attack" and sim.action_t >= 3 and sim.action_t < 8


func tell(events: Array[Dictionary]) -> int:
	if events.any(func(e: Dictionary) -> bool: return e["e"] == "all_torn"):
		events = events.filter(func(e: Dictionary) -> bool: return e["e"] != "broken")
	var hold := super(events)
	for e: Dictionary in events:
		match e["e"]:
			"left_in":
				_dust(e["pos"], 7, RED[1], 4.0)
				shake = maxf(shake, 0.18)
				hold = maxi(hold, 3)
			"torn":
				_wall_ring(e["pos"], 1.6 + 0.4 * e["n"], 20, RED[0], RED[1], RED[2], 1.2 + 0.15 * e["n"])
				_dust(e["pos"] + Vector3.UP, 5 * e["n"], RED[1], 7.0)
				shake = maxf(shake, minf(1.0, 0.3 + 0.12 * e["n"]))
				hold = maxi(hold, mini(8, 3 + e["n"]))
				if e["n"] >= 4:
					_impact_at(e["pos"] + Vector3.UP)
			"home":
				(rig as HeroTraitor).landed()
				_dust(e["pos"] + Vector3.UP * 1.2, 2, Color(1.0, 0.85, 0.6), 3.0)
				shake = maxf(shake, 0.22)
	return hold
