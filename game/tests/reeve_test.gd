class_name ReeveTest
extends RefCounted
## Rules of the man with the fork and of the wolf he becomes, and what must stay true of their bodies whatever is asked of them.


static func run(host: Node, check: Callable) -> void:
	_man(check)
	_wolf(check)
	_unstopped(check)
	_vaults(check)
	_split(check)
	_chain(check)
	_blocked(check)
	_lives(check)
	_owned(check)
	_repeat(check)
	_bodies(host, check)
	_left_over(host, check)


static func _at(night: bool) -> ReeveSim:
	var sim := ReeveSim.new(5)
	sim.foes.clear()
	sim.clock = sim._ends()[1] + 60 if night else 60
	sim.become(night)
	return sim


static func _foe(sim: ValeSim, away: float, aside: float = 0.0, kind: String = "husk") -> ValeSim.Dead:
	var side := sim.facing.cross(Vector3.UP)
	var f := sim.spawn(kind, sim.terrain.grounded(sim.pos + sim.facing * away + side * aside)) as ValeSim.Dead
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
	var left := _foe(sim, 1.4, 1.7)
	var right := _foe(sim, 1.4, -1.7)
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


## At a gallop over open ground.
static func _gallop(blocks: Array = []) -> ReeveSim:
	var sim := WallTest._yard(true, blocks) as ReeveSim
	for t: int in 40:
		_runs(sim)
	return sim


static func _runs(sim: ReeveSim, cmds: Array = []) -> void:
	sim.stamina = 100.0
	sim.events.clear()
	sim.step(Vector2(0, 1), cmds)


## What Keanu asked of the leap (2026-12-29): it hunts nobody through the air, answers at once, keeps out of stone.
static func _vaults(check: Callable) -> void:
	var wrong: Array[String] = []      # hit while it gathers itself for someone, it stays where it is
	for fast: bool in [false, true]:
		for at: int in range(1, 7):
			var sim := _gallop() if fast else WallTest._yard(true, []) as ReeveSim
			_foe(sim, 7.0)
			sim.step(Vector2.ZERO, [])
			sim.step(Vector2.ZERO, [{"do": "heavy"}])
			for t: int in at - 1:
				sim.step(Vector2.ZERO, [])
			sim.iframes = 0
			var gathering := sim.vault.s < 1.0
			var hurt := sim._hurt(5.0, sim.pos + sim.facing, "a test")
			var from := sim.pos
			var high := 0.0
			for t: int in 40:
				sim.step(Vector2.ZERO, [])
				high = maxf(high, sim.pos.y - from.y)
			if not hurt or high > 0.1 or sim._flat(sim.pos, from) > 2.0:
				wrong.append("%s %d: hurt %s, gathering %s, %.2f up, %.1f on" % [fast, at, hurt, gathering, high, sim._flat(sim.pos, from)])
	check.call("hit before it leaps at someone, the wolf does not leap %s" % [wrong], wrong.is_empty())

	var turned := 0.0
	var bit := 0
	for side: float in [-1.0, 1.0]:      # they step aside as its feet leave the ground
		var sim := WallTest._yard(true, []) as ReeveSim
		var f := _foe(sim, 7.0)
		sim.step(Vector2.ZERO, [])
		sim.step(Vector2.ZERO, [{"do": "heavy"}])
		var way := Vector3.ZERO
		var last := sim.pos
		for t: int in 40:
			if sim.vault.s >= 1.0:
				f.pos += Vector3(side * 6.0 / 60.0, 0, 0)
			sim.events.clear()
			sim.step(Vector2.ZERO, [])
			var by := (sim.pos - last).slide(Vector3.UP)
			last = sim.pos
			if sim.vault.flies() and by.length() > 0.05:
				way = by if way == Vector3.ZERO else way
				turned = maxf(turned, rad_to_deg(way.angle_to(by)))
			bit += sim.events.filter(func(e: Dictionary) -> bool: return e["e"] == "leapt").size()
	check.call("in the air the wolf follows nobody (%.1f degrees), and who stepped aside is missed" % turned, turned < 2.0 and bit == 0)

	var up := 0
	var sim := _gallop()
	_runs(sim, [{"do": "jump"}])
	while sim.on_ground and up < 30:
		_runs(sim)
		up += 1
	check.call("the wolf is off the ground at once when it is told to jump (%d ticks)" % up, up <= 6)
	var late: Array[String] = []
	for what: String in ["light", "dash"]:
		for at: int in [2, 5, 10, 20]:
			sim = _gallop()
			_runs(sim, [{"do": "jump"}])
			for t: int in at:
				_runs(sim)
			_runs(sim, [{"do": what}])
			if (sim.action != "attack") if what == "light" else (sim.dash_t == 0):
				late.append("%s at %d" % [what, at])
	check.call("and does what it is told in the middle of a jump %s" % [late], late.is_empty())

	var inside := 0
	var over := 0
	for tall: float in [0.5, 1.2, 1.8, 4.0]:
		for before: float in [2.2, 3.0, 4.0]:
			sim = _gallop([[0.0, -13.0, 7.0, 0.25, tall]])
			var wall := WallTest.YARD.z - 13.0
			var told := false
			for t: int in 110:
				var now := not told and sim.pos.z - wall < before
				told = told or now
				_runs(sim, [{"do": "jump"}] if now else [])
				inside += 0 if sim.vale().fits(sim.pos, 0.3, 0.65) else 1
			over += 1 if sim.pos.z < wall else 0
	for tall: float in [0.7, 1.3, 1.8]:      # and at someone behind one
		for off: float in [1.6, 2.5, 3.4]:
			sim = WallTest._yard(true, [[0.0, -off, 5.0, 0.1, tall]])
			_foe(sim, 5.5)
			sim.step(Vector2.ZERO, [])
			for t: int in 60:
				sim.step(Vector2.ZERO, [{"do": "heavy"}] if t == 0 else [])
				inside += 0 if sim.vale().fits(sim.pos, 0.3, 0.65) else 1
	check.call("it jumps over walls of 0.5 to 1.8 m and not over one of 4 (%d of 9), never into them (%d)" % [over, inside], over == 9 and inside == 0)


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
	sim = _at(true)
	_foe(sim, 2.0)
	sim.combo = 2
	sim.combo_t = 60
	_wait(sim, 5, [{"do": "light"}])
	sim.iframes = 0
	sim._hurt(10.0, sim.pos + sim.facing, "test")
	check.call("nor does it forget which blow it was", sim.action == "attack" and sim.combo == 3)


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


static func _chain(check: Callable) -> void:
	var sim := _at(false)
	var f := _foe(sim, 6.0)
	var by := _foe(sim, 2.2, 1.0)
	sim.stir = 0.8
	_wait(sim, 2)
	var from := sim.pos
	f.pos = sim.terrain.grounded(sim.pos + sim.facing * 6.0)
	by.pos = sim.terrain.grounded(sim.pos + sim.facing.rotated(Vector3.UP, 1.4) * 2.0)
	var seen := _wait(sim, 90, [{"do": "third"}])
	check.call("the chain hauls a light one onto the fork, and he slams it", "snared" in seen and "gored" in seen and "slammed" in seen)
	check.call("what had stirred bursts out where it lands", "burst" in seen and sim.stir < 0.2 and by.hp < by.max_hp)
	check.call("he stays where he was", sim.pos.distance_to(from) < 1.5)
	check.call("he cannot throw it again at once", sim.chain_wait > 0)
	for awake: bool in [false, true]:
		sim = _at(false)
		sim.stir = 0.9 if awake else 0.0
		var big := _foe(sim, 6.0, 0.0, "bearer")
		_wait(sim, 2)
		from = sim.pos
		seen = _wait(sim, 90, [{"do": "third"}])
		check.call("the chain takes him to a big one", sim.pos.distance_to(from) > 2.0 and big.hp < big.max_hp)
		check.call("who stays on the fork" if awake else "who does not stay on the fork", ("gored" in seen) == awake and ("stabbed" in seen) != awake)
	sim = _at(false)
	sim.stir = 0.5
	_wait(sim, 60)
	check.call("what stirs in him fades when the fight is over", sim.stir < 0.5)
	for kind: String in ["husk", "bearer"]:   # with everything that makes his blows heavier
		sim = ReeveSim.new(5, ["honed_edge", "blood_price", "executioner"] as Array[String])
		sim.foes.clear()
		sim.clock = 60
		sim.stir = 1.0
		sim.rules["player"]["crit"] = 1.0
		var weak := _foe(sim, 5.0, 0.0, kind)
		weak.hp = 12.0
		_wait(sim, 2)
		var alive := true
		_wait(sim, 1, [{"do": "third"}])
		for i: int in 80:
			_wait(sim, 1)
			alive = alive and (sim.stuck == null or not sim.stuck.dead)
		check.call("nobody dies on the fork before he is done with them (%s)" % kind, alive and weak.dead)


static func _blocked(check: Callable) -> void:
	var sim := _at(false)
	for b: Dictionary in sim.terrain.blocks:
		if float(b["top"]) - sim.terrain.height(b["pos"].x, b["pos"].z) < 2.4 or maxf(b["half"].x, b["half"].y) < 2.5 or minf(b["half"].x, b["half"].y) > 1.5:
			continue
		var thin := Vector3(1, 0, 0) if b["half"].x < b["half"].y else Vector3(0, 0, 1)
		var near: float = minf(b["half"].x, b["half"].y)
		for kind: String in ["husk", "bearer"]:
			sim = _at(false)
			sim.pos = sim.terrain.grounded(b["pos"] + thin * (near + 2.0))
			sim.prev = sim.pos
			sim.facing = -thin
			var f := _foe(sim, 2.0 + near * 2.0 + 2.0, 0.0, kind)
			_wait(sim, 2)
			var seen := _wait(sim, 60, [{"do": "third"}])
			check.call("the chain does not reach a %s through a wall" % kind, "snared" not in seen and (sim.pos - b["pos"]).dot(thin) > near and (f.pos - b["pos"]).dot(thin) < 0.0)
		break
	sim = _at(false)
	var up := _foe(sim, 5.0)
	up.pos.y += 6.0
	sim._index_foes()
	sim._throw()
	check.call("nor up to another floor", sim.snared == null)


## Nightfall, dawn, death, rest and saving.
static func _lives(check: Callable) -> void:
	var sim := _at(false)
	sim.clock = sim._ends()[1] - 5
	var seen := _wait(sim, 260)
	check.call("at nightfall he turns, and has no sword to put away", seen.count("cracked") == 4 and "howled" in seen and "driven" not in seen and "burst" not in seen and sim.beast and sim.turn_t == 0)
	sim.clock = sim._ends()[3] - 5
	seen = _wait(sim, 260)
	check.call("at dawn he is a man again", not sim.beast and sim.turn_t == 0 and "driven" not in seen)
	for night: bool in [false, true]:
		sim = _at(night)
		sim.chain_wait = 150
		sim.combo = 2
		sim.forked = night
		sim.stir = 0.0 if night else 0.7
		sim.stuck = _foe(sim, 2.0)
		sim.iframes = 0
		sim.action = ""
		sim._hurt(9999.0, sim.pos + Vector3.RIGHT, "test")
		_wait(sim, int(sim.rules["wake_after"]) + 1)
		check.call("he wakes in the body of the hour with nothing left of the fight", sim.phase == "run" and sim.beast == night and sim.chain_wait == 0 and sim.combo == 0 and sim.stuck == null and not sim.forked and sim.stir == 0.0)
	sim = _at(false)
	sim._stand_at(0)
	_wait(sim, 2, [{"do": "use"}])
	_wait(sim, 1, [{"do": "wait"}])
	check.call("waiting for night at a bell he rises as the wolf", sim.phase == "rest" and sim.beast)
	var again := ReeveSim.new(5)
	again.recall(JSON.parse_string(JSON.stringify(sim.keep())))
	_wait(again, 3)
	check.call("a world saved at night opens on the wolf", again.beast and again.turn_t == 0)


static func _owned(check: Callable) -> void:
	for night: bool in [false, true]:
		var behind: Array[bool] = []
		for owned: Array[String] in [[] as Array[String], ["third_swing"] as Array[String]]:
			var sim := ReeveSim.new(5, owned)
			sim.foes.clear()
			sim.clock = sim._ends()[1] + 60 if night else 60
			sim.become(night)
			var f := _foe(sim, -2.4)
			sim.combo = 3
			sim.forked = night
			sim.action_face = sim.facing
			sim._index_foes()
			sim._reap(false)
			behind.append(f.hp < f.max_hp)
		check.call("Third Swing cuts all round by %s" % ("night" if night else "day"), behind == [false, true])
		var sim := _at(night)
		sim.gauge = 100.0
		var f := _foe(sim, 3.0)
		var seen := _wait(sim, 130, [{"do": "ultimate"}])
		check.call("the ultimate works by %s with the fork" % ("night" if night else "day"), seen.count("cut") == 6 and "last_cut" in seen and f.dead and sim.action == "" and sim.beast == night)


static func _repeat(check: Callable) -> void:
	var ends: Array = []
	for n: int in 2:
		var sim := ReeveSim.new(9)
		sim.clock = sim._ends()[1] - 700
		for i: int in 1600:
			sim.step(Vector2(sin(i * 0.01), 1.0), [{"do": ["light", "light", "third", "heavy"][i / 40 % 4]}] if i % 40 == 0 else [])
			sim.events.clear()
		ends.append([sim.pos, sim.hp, sim.beast, sim.stir, sim.heat, sim.foes.size(), sim.rng.state])
	check.call("the same hands give the same day and night with the fork", ends[0] == ends[1])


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


## What a blow leaves in the body: out of breath the wolf heaves and its head stays still, the Hunter hardly shows it; it goes away by
## itself; and nothing of it is there while a blow is still on its way.
static func _left_over(host: Node, check: Callable) -> void:
	var seen := {}
	for wolf: bool in [false, true]:
		var rig: HeroRig = ArtsWolf.new() if wolf else HeroReeve.new()
		host.add_child(rig)
		var burden: Burden = (rig as WolfReeve).burden if wolf else (rig as HeroReeve).burden
		var early := 0.0
		var after := 0.0
		for i: int in 40:
			rig.tick("", i, 0.0, 0.0)
		var rested := burden.spent
		for go: int in 3:
			for t: int in range(1, 31):
				rig.tick("reave_a" if wolf else "cut_down", t, 0.0, 0.0)
				if t > 4 and t <= (WolfReeve.FORKED["reave_a"].y if wolf else 9):
					early = maxf(early, burden.over.length())
				elif t > 16:
					after = maxf(after, burden.over.length())
		var spent := burden.spent
		var chest := Vector2(INF, -INF)
		var head := Vector2(INF, -INF)
		for i: int in 160:
			rig.tick("", i, 0.0, 0.0)
			if i >= 60:
				var up := (rig._parts["chest"] as Node3D).global_basis.y
				chest = Vector2(minf(chest.x, up.z), maxf(chest.y, up.z))
				var y := (rig._parts["head"] as Node3D).global_position.y
				head = Vector2(minf(head.x, y), maxf(head.y, y))
		for i: int in 900:
			rig.tick("", i, 0.0, 0.0)
		seen[wolf] = [rested, spent, rad_to_deg(asin(clampf(chest.y - chest.x, 0.0, 1.0))), head.y - head.x, burden.spent, early, after]
		rig.free()
	check.call("blows cost breath, the wolf more than the man %s" % seen, seen[true][0] == 0.0 and seen[true][1] > 0.5 and seen[false][1] < seen[true][1] * 0.6)
	check.call("the wolf heaves for it, much more than he does", seen[true][2] > 9.0 and seen[false][2] < seen[true][2] * 0.6)
	check.call("and its head stays where it was", seen[true][3] < 0.05)
	check.call("standing they get it back", seen[true][4] < 0.1 and seen[false][4] < 0.1)
	check.call("the trunk goes on after a blow and not before it", seen[true][5] < 0.5 and seen[false][5] < 0.5 and seen[true][6] > 1.0)
