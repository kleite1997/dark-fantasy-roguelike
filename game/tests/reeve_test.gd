class_name ReeveTest
extends RefCounted
## Rules of the man with the fork and of the wolf he becomes, and what must stay true of their bodies whatever is asked of them.


static func run(host: Node, check: Callable) -> void:
	_man(check)
	_wolf(check)
	_unstopped(check)
	_split(check)
	_bodies(host, check)


static func _at(night: bool) -> ReeveSim:
	var sim := ReeveSim.new(5)
	sim.foes.clear()
	sim.clock = sim._ends()[1] + 60 if night else 60
	sim.become(night)
	return sim


static func _foe(sim: ValeSim, away: float, aside: float = 0.0) -> ValeSim.Dead:
	var side := sim.facing.cross(Vector3.UP)
	var f := sim.spawn("husk", sim.terrain.grounded(sim.pos + sim.facing * away + side * aside)) as ValeSim.Dead
	f.rise = 0
	f.wait = 400
	return f


static func _wait(sim: ValeSim, ticks: int, cmds: Array = []) -> Array[String]:
	return PiercedTest._wait(sim, ticks, cmds)


static func _man(check: Callable) -> void:
	var far := _at(false)
	var hit := _foe(far, 2.8)
	var before := hit.hp
	var seen := _wait(far, 14, [{"do": "light"}])
	var near := _at(false)
	var shoved := _foe(near, 1.0)
	var seen_near := _wait(near, 14, [{"do": "light"}])
	check.call("the points of the fork bite who stands at their end", "pointed" in seen and before - hit.hp > 1.5 * (shoved.max_hp - shoved.hp))
	check.call("who has come in under them only gets the shaft", "shafted" in seen_near and shoved.hp < shoved.max_hp)


static func _wolf(check: Callable) -> void:
	var sim := _at(true)
	var left := _foe(sim, 1.2, 2.4)
	var right := _foe(sim, 1.2, -2.4)
	var seen := _wait(sim, 14, [{"do": "light"}])
	check.call("up on two legs the wolf swings the fork", "reaved" in seen and "clawed" not in seen)
	check.call("and it takes whoever stands on either side", left.hp < left.max_hp and right.hp < right.max_hp)
	sim = _at(true)
	sim.vel = sim.facing * 7.0
	seen = _wait(sim, 8, [{"do": "light"}])
	check.call("galloping it has only its claws", "clawed" in seen and "reaved" not in seen)
	sim = _at(true)
	_foe(sim, 6.5)
	_wait(sim, 2)      # until it knows who is near
	_wait(sim, 2, [{"do": "heavy"}])
	check.call("it still leaps at who is out of reach", sim.action == "leap")


static func _unstopped(check: Callable) -> void:
	var sim := _at(true)
	_foe(sim, 2.0)
	_wait(sim, 5, [{"do": "light"}])
	var hp := sim.hp
	sim.iframes = 0
	sim._hurt(10.0, sim.pos + sim.facing, "test")
	var seen := _wait(sim, 10)
	check.call("what hits it in the middle of a blow hurts it", sim.hp < hp)
	check.call("and does not stop the blow", "reaved" in seen)


static func _split(check: Callable) -> void:
	var sim := _at(true)
	var here := _foe(sim, 2.2)
	var along := _foe(sim, 5.4)
	var aside := _foe(sim, 3.4, 4.0)
	_wait(sim, 2)
	var seen := _wait(sim, ReeveSim.HEW.y + 6, [{"do": "heavy"}])
	check.call("with someone in reach, the heavy blow is the fork's", "hewn" in seen)
	check.call("the ground splits all along in front of it", here.hp < along.hp and along.hp < along.max_hp)
	check.call("and not to the side", is_equal_approx(aside.hp, aside.max_hp))


static func _bodies(host: Node, check: Callable) -> void:
	var wolf := WolfReeve.new()
	host.add_child(wolf)
	var pace := 0.0
	var steady := true       # nothing in the air ever goes back to where it came from
	var whole := true
	var long := 0.0
	for l: float in WolfReeve.TAIL:
		long += l
	var air: Array[float] = [0.0, 0.0]
	for t: int in 420:
		pace = move_toward(pace, 6.5 if t < 150 else 0.0 if t < 230 else 3.0, 14.0 / 60.0)
		var move: String = "" if t < 300 else ["reave_a", "reave_b", "reave_c", "hew"][(t - 300) / 30]
		wolf.global_basis = Basis(Vector3.UP, 0.12 * t if t > 60 and t < 120 else 0.0)
		wolf.global_position += wolf.global_basis.z * pace / 60.0
		wolf.going = wolf.global_basis.z * pace
		wolf.tick(move, float((t - 300) % 30), pace, 0.0)
		for i: int in 2:
			var foot := wolf.gait.feet[i]
			steady = steady and (foot.down or not wolf.gait.going or foot.air >= air[i] - 0.001)
			air[i] = foot.air if wolf.gait.going and not foot.down else -1.0
		for p: Vector3 in wolf._tail.at:
			whole = whole and p.is_finite() and p.distance_to(wolf._tail.at[0]) < long + 0.05
	check.call("a paw in the air only goes forward, braking included", steady)
	check.call("the tail is never longer than its links, whatever the wolf does", whole)
	wolf.free()
