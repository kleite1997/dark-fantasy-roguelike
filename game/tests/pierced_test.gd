class_name PiercedTest
extends RefCounted
## Rules of the Pierced: the man, the Hound, the sword between them and the change, without drawing.


static func run(check: Callable) -> void:
	_hold(check)
	_man(check)
	_hound(check)
	_change(check)
	_repeat(check)
	_in_the_vale(check)
	_tree(check)
	_rite(check)
	_walls(check)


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


## Dying, waking, resting, waiting and saving, in both bodies.
static func _in_the_vale(check: Callable) -> void:
	var sim := _at(false)
	sim.sheathed = false
	sim.stir = 0.8
	sim.iframes = 0
	sim._hurt(999.0, sim.pos + Vector3.RIGHT, "test")
	check.call("he can die", sim.phase == "dead")
	_wait(sim, int(sim.rules["wake_after"]) + 1)
	check.call("he wakes with the sword in him and nothing stirring", sim.phase == "run" and sim.sheathed and sim.stir == 0.0 and not sim.beast)
	sim = _at(true)
	sim.iframes = 0
	sim._hurt(999.0, sim.pos + Vector3.RIGHT, "test")
	_wait(sim, int(sim.rules["wake_after"]) + 1)
	check.call("killed as the Hound he wakes as the Hound while it is night", sim.phase == "run" and sim.beast and sim.turn_t == 0)
	sim = _at(false)
	sim._stand_at(0)
	_wait(sim, 2, [{"do": "use"}])
	check.call("he rests at a bell", sim.phase == "rest")
	_wait(sim, 1, [{"do": "wait"}])
	check.call("waiting for night he rises as the Hound", sim.is_night() and sim.beast)
	var kept: Variant = JSON.parse_string(JSON.stringify(sim.keep()))
	var again := PiercedSim.new(5)
	again.recall(kept)
	check.call("a world saved at night opens on the Hound", again.is_night() and again.beast)
	_wait(again, 3)
	check.call("without the change starting over", again.turn_t == 0 and again.beast)
	_wait(sim, 1, [{"do": "wait"}])
	check.call("waiting for morning he rises as the man", not sim.beast and sim.sheathed)
	sim = _at(false)
	sim.clock = sim._ends()[1] - 5
	_wait(sim, 40)
	var hp := sim.hp
	sim.iframes = 0
	check.call("nothing hurts him while he changes", sim.turn_t > 0 and not sim._hurt(50.0, sim.pos, "test") and sim.hp == hp)


static func _tree(check: Callable) -> void:
	for night: bool in [false, true]:
		var who := "the Hound" if night else "the man"
		var dealt: Array[float] = []
		for owned: Array[String] in [[] as Array[String], ["long_haft", "honed_edge"] as Array[String]]:
			var sim := PiercedSim.new(5, owned)
			sim.foes.clear()
			sim.clock = sim._ends()[1] + 60 if night else 60
			sim.become(night)
			sim.rules["player"]["crit"] = 0.0
			var f := _foe(sim, "bearer", 1.8)
			_wait(sim, 30, [{"do": "light"}])
			dealt.append(f.max_hp - f.hp)
			check.call("blows of %s fill the ultimate" % who, sim.gauge > 0.0)
		check.call("the tree makes %s hit harder" % who, dealt[0] > 0.0 and is_equal_approx(dealt[1], dealt[0] * 1.2))
		var far: Array[bool] = []
		for owned: Array[String] in [[] as Array[String], ["long_haft"] as Array[String]]:
			var sim := PiercedSim.new(5, owned)
			sim.foes.clear()
			sim.become(night)
			sim.combo = 1
			sim.action_face = sim.facing
			var reach := float(sim.rules["player"]["light"]["reach"])
			var f := _foe(sim, "husk", 1.0)
			f.pos = sim.pos + sim.facing * (reach + f.radius + 0.2)
			sim._index_foes()
			sim._reap(false)
			far.append(f.hp < f.max_hp)
		check.call("and reach further", far == [false, true])


static func _rite(check: Callable) -> void:
	for night: bool in [false, true]:
		var sim := _at(night)
		sim.gauge = 100.0
		var f := _foe(sim, "husk", 3.0)
		var seen := _wait(sim, 130, [{"do": "ultimate"}])
		check.call("the ultimate works by %s" % ("night" if night else "day"), seen.count("cut") == 6 and "last_cut" in seen and f.dead and sim.action == "")
		check.call("and leaves him the body he had", sim.beast == night and (night or not sim.sheathed))
	var sim := _at(false)
	sim.gauge = 100.0
	sim.clock = sim._ends()[1] - 20
	var seen := _wait(sim, 400, [{"do": "ultimate"}])
	check.call("nightfall waits for the ultimate to end", seen.find("last_cut") < seen.find("turning") and sim.beast)


## The moves that carry him stop at walls.
static func _walls(check: Callable) -> void:
	var sim := _at(true)
	var wall: Dictionary = {}
	for b: Dictionary in sim.terrain.blocks:
		if float(b["top"]) - sim.terrain.height(b["pos"].x, b["pos"].z) > 2.4 and maxf(b["half"].x, b["half"].y) > 2.5:
			wall = b
			break
	var thin := Vector3(1, 0, 0) if wall["half"].x < wall["half"].y else Vector3(0, 0, 1)
	var near: float = minf(wall["half"].x, wall["half"].y)
	for side: float in [-1.0, 1.0]:
		sim = _at(true)
		sim.pos = sim.terrain.grounded(wall["pos"] + thin * side * (near + 2.5))
		sim.prev = sim.pos
		sim.facing = -thin * side
		_wait(sim, 60, [{"do": "third"}])
		check.call("the wheel does not go through a wall", (sim.pos - wall["pos"]).dot(thin) * side > near)
		sim.pos = sim.terrain.grounded(wall["pos"] + thin * side * (near + 2.5))
		sim.facing = -thin * side
		sim.stamina = 100.0
		var f := _foe(sim, "husk", 1.0)
		f.pos = sim.terrain.grounded(wall["pos"] - thin * side * (near + 1.5))
		_wait(sim, 30, [{"do": "heavy"}])
		check.call("nor does the leap", (sim.pos - wall["pos"]).dot(thin) * side > near)


## Holding on to a big one has to be earned with the claws.
static func _hold(check: Callable) -> void:
	for claws: int in [0, HoundSim.GRIP]:
		var sim := _at(true)
		var f := _foe(sim, "bearer", 4.0)
		sim.scent[f.id] = claws
		_wait(sim, 1)
		var bites := _wait(sim, 60, [{"do": "heavy"}]).count("mauled")
		if claws == 0:
			check.call("a big one he has not opened throws him off", bites == 1)
		else:
			check.call("one he has opened he tears three times", bites == 3)
			check.call("and has to open again", not sim.scent.has(f.id))
	var night := _at(true)
	_foe(night, "bearer", 9.0)
	var hp := night.hp
	_wait(night, 60)
	check.call("the night does not start by eating him", night.hp == hp)
