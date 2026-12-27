class_name PiercedTest
extends RefCounted
## Rules of the Pierced: the man, the Hound, the sword between them and the change, without drawing.


static func run(check: Callable) -> void:
	_man(check)
	_hound(check)
	_change(check)
	_repeat(check)


static func _at(night: bool) -> PiercedSim:
	var sim := PiercedSim.new(5)
	sim.foes.clear()
	sim.clock = sim._ends()[1] + 60 if night else 60
	sim.become(night)
	return sim


static func _wait(sim: ValeSim, ticks: int, cmds: Array = []) -> Array[String]:
	var seen: Array[String] = []
	for i: int in ticks:
		sim.step(Vector2.ZERO, cmds if i == 0 else [])
		for e: Dictionary in sim.events:
			seen.append(e["e"])
		sim.events.clear()
	return seen


static func _foe(sim: ValeSim, kind: String, away: float) -> ValeSim.Dead:
	var f := sim.spawn(kind, sim.terrain.grounded(sim.pos + sim.facing * away)) as ValeSim.Dead
	f.rise = 0
	return f


static func _man(check: Callable) -> void:
	var sim := _at(false)
	check.call("by day he is the man and the sword is in him", not sim.beast and sim.sheathed)
	var f := _foe(sim, "husk", 2.2)
	var hp := f.hp
	var seen := _wait(sim, 50, [{"do": "light"}])
	check.call("the first blow pulls the sword out", "drew" in seen and not sim.sheathed)
	check.call("and it lands", f.hp < hp)
	check.call("with the sword out, the Hound stirs", sim.stir > 0.0)
	seen = _wait(sim, 30, [{"do": "light"}])
	check.call("the next blow is a cut", "cleft" in seen)
	sim.stir = 1.0
	var near := _foe(sim, "bearer", 2.0)
	hp = near.hp
	seen = _wait(sim, 61, [{"do": "third"}])
	check.call("third puts it back and lets out what had stirred", "burst" in seen and sim.sheathed and sim.stir == 0.0)
	check.call("on whoever is near", near.hp < hp)


static func _hound(check: Callable) -> void:
	var sim := _at(true)
	check.call("by night he is the Hound", sim.beast)
	var row: Array[ValeSim.Dead] = [_foe(sim, "husk", 3.0), _foe(sim, "husk", 6.0)]
	var from := sim.pos
	var seen := _wait(sim, 60, [{"do": "third"}])
	check.call("the wheel cuts everyone in the way", seen.count("sawn") >= 2 and "reeled" in seen)
	check.call("and hurts them all", row.all(func(f: ValeSim.Dead) -> bool: return f.dead or f.hp < f.max_hp))
	check.call("and carries him past them", sim.pos.distance_to(from) > 5.0)


static func _change(check: Callable) -> void:
	var sim := _at(false)
	sim.clock = sim._ends()[1] - 30
	sim.sheathed = false  # the light goes while the sword is out
	var seen := _wait(sim, 330)
	check.call("at nightfall he puts the sword in first", "burst" in seen and seen.find("burst") < seen.find("cracked"))
	check.call("four cracks, then the Hound", seen.count("cracked") == 4 and "howled" in seen and sim.beast)
	check.call("and it ends", sim.turn_t == 0)
	sim.clock = sim._ends()[3] - 5
	seen = _wait(sim, 200)
	check.call("at dawn he is a man again with the sword in him", "driven" in seen and not sim.beast and sim.sheathed)


static func _repeat(check: Callable) -> void:
	var ends: Array = []
	for n: int in 2:
		var sim := PiercedSim.new(9)
		sim.clock = sim._ends()[1] - 400
		for i: int in 1200:
			var cmds: Array = [{"do": ["light", "light", "third", "heavy"][i / 40 % 4]}] if i % 40 == 0 else []
			sim.step(Vector2(sin(i * 0.01), 1.0), cmds)
		ends.append([sim.pos, sim.hp, sim.beast, sim.stir, sim.heat, sim.foes.size()])
	check.call("the same hands give the same night", ends[0] == ends[1])
