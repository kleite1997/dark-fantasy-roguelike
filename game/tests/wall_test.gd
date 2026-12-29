class_name WallTest
extends RefCounted
## Stone stops everything: him in both bodies, whatever he is doing, the dead, and the blows of both.
## Every wall of the real map, slower: tests/body_audit.gd. What is drawn without a body: tests/wall_audit.gd.

const YARD: Vector3 = Vector3(0, 0, 82)   # flat ground by the first bell


static func run(check: Callable) -> void:
	_shapes(check)
	_blows(check)
	_dead_men(check)
	_pulls(check)
	_climbs(check)
	_change(check)
	_cramped(check)
	_tight(check)
	_lip(check)
	_drawn(check)


## An empty yard with these in it: [x, z, half x, half z, height] from the yard's middle, and him in the middle, looking north.
static func _yard(night: bool, walls: Array, posts: Array = [], own: ReeveSim = null) -> ReeveSim:
	var sim := own if own != null else ReeveSim.new(5)
	sim.foes.clear()
	sim.set_hour("night" if night else "day")
	sim.become(night)
	var land := sim.vale()
	land.blocks.clear()
	land.rounds.clear()
	land.solids.clear()
	land.posts.clear()
	land._buckets.clear()
	for i: int in land.heights.size():
		land.heights[i] = 0.0
	for w: Array in walls:
		land._raised(YARD + Vector3(w[0], 0, w[1]), Vector2(w[2], w[3]), w[4])
	for p: Array in posts:
		land._post(YARD + Vector3(p[0], 0, p[1]), p[2], 6.0)
	land._index()
	sim.pos = land.grounded(YARD)
	sim.prev = sim.pos
	sim.yaw = 0.0
	sim.facing = Vector3.FORWARD
	return sim


## Pushes on for a while; the furthest he got is returned, or INF if he ever stood inside something.
static func _push(sim: ReeveSim, what: String, stick: Vector2 = Vector2(0, 1), ticks: int = 100) -> Vector3:
	for t: int in ticks:
		sim.hp = 100.0
		sim.stamina = 100.0
		sim.step(stick, [{"do": what}] if what != "" and t % 25 == 1 else [])
		sim.events.clear()
		if not sim.vale().fits(sim.pos, 0.3, 0.65):
			return Vector3.INF
	return sim.pos - YARD


static func _shapes(check: Callable) -> void:
	for night: bool in [false, true]:
		var who := "wolf" if night else "man"
		var thin := true
		var corner := true
		var pillar := true
		var tight := true
		for what: String in ["", "dash", "light", "heavy", "third", "jump"]:
			var at := _push(_yard(night, [[0.0, -3.0, 5.0, 0.1, 4.0]]), what)
			thin = thin and at.z > -2.9 and at != Vector3.INF
			at = _push(_yard(night, [[0.0, -3.0, 5.0, 0.4, 4.0], [3.0, 0.0, 0.4, 5.0, 4.0]]), what, Vector2(0.7, 0.7))
			corner = corner and at.z > -2.6 and at.x < 2.6
			at = _push(_yard(night, [], [[0.05, -3.0, 0.6]]), what, Vector2(0, 1), 200)   # long enough for heavy blows one after the other, which hold him
			pillar = pillar and at.z < -4.0 and at != Vector3.INF     # he slides round it instead of sticking to it
			at = _push(_yard(night, [[-0.95, -3.0, 0.3, 3.0, 4.0], [0.95, -3.0, 0.3, 3.0, 4.0]]), what)
			tight = tight and at != Vector3.INF
		check.call("the %s does not pass a wall 20 cm thick, whatever he does" % who, thin)
		check.call("the %s stops in a corner" % who, corner)
		check.call("the %s slides round a pillar" % who, pillar)
		check.call("the %s stands in nothing in a passage 1.3 m wide" % who, tight)
		var door := _push(_yard(night, [[-3.7, -3.0, 2.5, 0.5, 4.0], [3.7, -3.0, 2.5, 0.5, 4.0]]), "")
		check.call("the %s walks through a door 2.4 m wide" % who, door.z < -5.0 and door != Vector3.INF)


static func _blows(check: Callable) -> void:
	for night: bool in [false, true]:
		var who := "wolf" if night else "man"
		for what: String in ["light", "heavy", "third"]:
			var hurt: Array[bool] = []
			for wall: bool in [true, false]:
				var sim := _yard(night, [[0.0, -1.1, 5.0, 0.1, 4.0]] if wall else [])
				var f := ReeveTest._foe(sim, 2.0)
				for t: int in 70:
					sim.step(Vector2.ZERO, [{"do": what}] if t == 1 else [])
				hurt.append(f.hp < f.max_hp)
			check.call("the %s's %s hurts nobody behind a wall, and does without it" % [who, what], hurt == [false, true])
	var low := _yard(false, [[0.0, -1.1, 5.0, 0.1, 0.9]])
	var over := ReeveTest._foe(low, 2.2)
	for t: int in 30:
		low.step(Vector2.ZERO, [{"do": "light"}] if t == 1 else [])
	check.call("over a wall no higher than a hip he does reach them", over.hp < over.max_hp)


static func _dead_men(check: Callable) -> void:
	var sim := _yard(false, [[0.0, -1.2, 5.0, 0.1, 4.0]])
	var f := ReeveTest._foe(sim, 2.2, 0.0, "warden")
	f.wait = 0
	f.state = "hunt"
	var land := sim.vale()
	var inside := 0
	for t: int in 240:
		sim.step(Vector2.ZERO, [])
		inside += 0 if land.fits(f.pos, 0.5, 0.75) else 1
		if f.pos.z > YARD.z - 1.1 and absf(f.pos.x) < 5.0:
			break
	check.call("a Warden on the other side of a wall cannot hit him through it", sim.hp == sim.max_hp)
	check.call("and it goes along the wall to get to him", absf(f.pos.x) > 2.0 and inside == 0)
	sim = _yard(false, [[0.0, -4.0, 5.0, 0.1, 4.0]])
	f = ReeveTest._foe(sim, 2.0)
	f.push = Vector3.FORWARD * 90.0
	for t: int in 40:
		sim.step(Vector2.ZERO, [])
	check.call("whoever is thrown at a wall stays on this side of it", f.pos.z > YARD.z - 3.9)


static func _pulls(check: Callable) -> void:
	var sim := _yard(false, [], [[0.9, -3.0, 0.6]])
	var f := ReeveTest._foe(sim, 6.0)
	var inside := 0
	for t: int in 90:
		sim.step(Vector2.ZERO, [{"do": "third"}] if t == 1 else [])
		if not f.dead and not sim.vale().fits(f.pos, 0.3, 0.75):
			inside += 1
	check.call("whoever the chain hauls goes round what stands in the way", inside == 0)
	sim = _yard(false, [[0.0, -2.2, 5.0, 0.1, 4.0]])
	f = ReeveTest._foe(sim, 1.2)
	sim._gore(f)
	for t: int in 60:
		sim.step(Vector2.ZERO, [])
		if f.pos.z < YARD.z - 2.1:
			inside += 1
	check.call("and whoever is slammed against a wall is not put through it", inside == 0)
	sim = _yard(true, [[0.0, -3.0, 5.0, 0.1, 1.5]])
	f = ReeveTest._foe(sim, 5.5)
	for t: int in 60:
		sim.step(Vector2.ZERO, [{"do": "heavy"}] if t == 1 else [])
	check.call("the wolf leaps no wall it cannot clear", sim.vale().fits(sim.pos, 0.3, 0.65))
	var bitten: Array[bool] = []
	for tall: float in [0.7, 1.3]:      # it goes at them: a low wall it clears, one to its chest it does not, from so near
		sim = _yard(true, [[0.0, -2.5, 5.0, 0.1, tall]])
		f = ReeveTest._foe(sim, 5.0)
		sim.step(Vector2.ZERO, [])
		bitten.append("leapt" in ReeveTest._wait(sim, 60, [{"do": "heavy"}]))
	check.call("the low leap clears a wall of 0.7 m and is stopped by one of 1.3", bitten[0] and not bitten[1])
	sim = _yard(true, [])
	f = ReeveTest._foe(sim, 0.9)
	var left := sim.pos
	sim.prey = f
	sim._from = left
	sim.action = "leap"
	var back := (f.pos - left).normalized().dot(f.pos - (f.pos - left).normalized() * (f.radius + sim._short()) - left)
	check.call("and leaping at someone who stands close it does not land behind where it left", back > -0.01)
	sim = _yard(true, [])
	f = ReeveTest._foe(sim, 5.0)
	sim.step(Vector2.ZERO, [])
	ReeveTest._wait(sim, 10, [{"do": "heavy"}])
	sim.pos += sim.action_face * -2.0      # as if a corner had held it until now
	var most := 0.0
	for t: int in 8:
		var was := sim.pos
		sim.step(Vector2.ZERO, [])
		most = maxf(most, Vector2(sim.pos.x - was.x, sim.pos.z - was.z).length())
	check.call("held back by a corner in the air, it does not catch up in one tick", sim.action in ["leap", "maul"] and most > 0.3 and most < 0.9)
	var turning := Turning.new()
	turning.turn(500.0, 0.0, Vector3.ZERO)
	turning.turn(501.0, 1.2, Vector3.ZERO)
	turning.turn(3.0, -1.0, Vector3.ZERO)
	check.call("a body put on again, whose clock begins anew, keeps no turn from the last time", turning.eyes == 0.0 and turning.chest == 0.0 and turning.hips == 0.0)


static func _climbs(check: Callable) -> void:
	for night: bool in [false, true]:
		var stairs: Array = []
		for i: int in 6:
			stairs.append([0.0, -2.0 - i, 2.0, 0.5, 0.4 * (i + 1)])
		stairs.append([0.0, -10.0, 2.0, 2.5, 2.4])
		var at := _push(_yard(night, stairs), "", Vector2(0, 1), 75)
		check.call("steps of 40 cm carry the %s up" % ("wolf" if night else "man"), at.y > 2.0 and at != Vector3.INF)
		var sim := _yard(night, [[0.0, -9.0, 6.0, 0.1, 9.0]])
		var land := sim.vale()
		for z: int in land.n:
			for x: int in land.n:
				land.heights[z * land.n + x] = maxf(0.0, (YARD.z - (z * land.cell - land.half)) * 0.4)
		sim.pos = land.grounded(YARD)
		at = _push(sim, "dash", Vector2(0, 1), 140)
		check.call("on a slope a wall stops the %s all the same" % ("wolf" if night else "man"), at.z > -8.9 and at.z < -7.0)


static func _change(check: Callable) -> void:
	var sim := _yard(false, [[0.0, -0.75, 5.0, 0.25, 4.0], [1.0, 0.0, 0.25, 5.0, 4.0]])
	sim.clock = sim._ends()[1] - 2
	var most := 0.0
	var free := true
	for t: int in 230:
		sim.step(Vector2.ZERO, [])
		most = maxf(most, sim.pos.distance_to(sim.prev))
		free = free and sim.vale().fits(sim.pos, 0.35, 0.6)
	var nose := sim.pos + sim.facing * ReeveSim.UPRIGHT[0].x
	check.call("changing in a corner, he makes room for the wolf first", sim.beast and free and sim.vale().fits(nose, 0.3, 0.6))
	check.call("and nobody sees him jump there", most < 0.05)


## Two walls with a man's width between them. Night falls on him there.
static func _cramped(check: Callable) -> void:
	var sim := _yard(false, [[-0.75, 0.0, 0.3, 4.0, 4.0], [0.75, 0.0, 0.3, 4.0, 4.0]])
	sim.clock = sim._ends()[1] - 2
	sim.gauge = 60.0
	sim.stir = 0.5
	var told := 0
	var turning := false
	var stood := true
	var began := sim.pos
	var stamina := sim.stamina
	var hour := sim.clock
	for t: int in 300:
		sim.events.clear()
		sim.step(Vector2.ZERO, [])
		for e: Dictionary in sim.events:
			told += 1 if e["e"] == "cramped" else 0
			turning = turning or e["e"] in ["turning", "cracked", "changed"]
		stood = stood and sim.vale().fits(sim.pos, 0.35, 0.6)
	check.call("night finds him between two walls: he stays a man, whole, and it is told once", not sim.beast and sim.cramped and not turning and told == 1 and stood)
	check.call("it costs him nothing and does not move him", sim.pos.distance_to(began) < 0.01 and sim.gauge >= 60.0 and sim.stamina >= stamina and sim.clock == hour + 300)
	sim.step(Vector2.ZERO, [{"do": "light"}])
	check.call("his hands are his own there", sim.action == "attack")
	var most := 0.0
	var through := false
	for t: int in 420:
		sim.step(Vector2(0, 1) if not sim.beast else Vector2.ZERO, [])
		most = maxf(most, sim.pos.distance_to(sim.prev))
		through = through or absf(sim.pos.x - YARD.x) > 0.5 and absf(sim.pos.z - YARD.z) < 3.9 or not sim.vale().fits(sim.pos, 0.3, 0.6)
	check.call("he walks out, and out there it takes him by itself", sim.beast and not sim.cramped and not through and most < 0.3)
	sim = _yard(false, [[-0.75, 0.0, 0.3, 4.0, 4.0], [0.75, 0.0, 0.3, 4.0, 4.0]])
	sim.clock = sim._ends()[1] - 2
	for t: int in 60:
		sim.step(Vector2.ZERO, [])
	sim.clock = 0
	for t: int in 60:
		sim.step(Vector2.ZERO, [])
	check.call("if morning comes first, nothing has happened", not sim.beast and not sim.cramped and sim.turn_t == 0)
	sim = _yard(false, [])
	sim.hp = 20.0
	sim.clock = sim._ends()[1] - 12
	sim.step(Vector2.ZERO, [{"do": "heal"}])
	var had := sim.flasks
	for t: int in 200:
		sim.step(Vector2.ZERO, [])
	check.call("nightfall waits for the phial at his lips", sim.beast and sim.hp > 20.0 and had - sim.flasks <= 1)


## Where there is hardly room for him: a few throws at the worst places of the yard. All of them: tests/yard_audit.gd.
static func _tight(check: Callable) -> void:
	var sim := YardSim.new(5)
	for one: Art in sim.kit.book.learnt():
		sim.kit.grant(one.id)
	for station: String in ["inner corner", "closet", "gap", "slot", "wedge"]:
		var free := true
		for night: bool in [false, true]:
			for move: String in ["run", "jump", "heavy", "art1", "art2", "art3"]:
				sim.stand(station, night)
				free = free and _push(sim, move, Vector2(0, 1), 90) != Vector3.INF
		check.call("%s: nothing he does puts him in stone" % station, free)


## Coming down over a gap too narrow for him he slides off its lip a little each tick. He is never put somewhere else in one.
static func _lip(check: Callable) -> void:
	var most := 0.0
	var free := true
	for night: bool in [false, true]:
		for turned: float in [-0.1, 0.0, 0.1]:
			var sim := YardSim.new(5)
			sim.stand("slot", night)
			for t: int in 130:
				var fast := Vector2(sim.vel.x, sim.vel.z).length()
				sim.step(Vector2(turned, 1), [{"do": "jump"}] if t % 40 == 2 else [])
				sim.events.clear()
				most = maxf(most, Vector2(sim.pos.x - sim.prev.x, sim.pos.z - sim.prev.z).length() - maxf(fast, Vector2(sim.vel.x, sim.vel.z).length()) / 60.0)
			var from := sim.pos
			for t: int in 120:   # and he can walk off from wherever that left him
				sim.step(Vector2(0, -1), [])
				sim.events.clear()
			free = free and from.distance_to(sim.pos) > 1.0
	check.call("a gap too narrow for him: never moved more than %.2f m in a tick beyond his own speed, and he walks off" % most, most < 0.15 and free)


## The gate, the chapel front and the bells are drawn by hand: they must have bodies too.
static func _drawn(check: Callable) -> void:
	var land := ReeveSim.new(5).vale()
	var solid := true
	for p: Vector3 in [land.gate + Vector3(5.8, 0, -3), land.gate + Vector3(-3.4, 0, -3), Vector3(6.4, 0, -10.4), Vector3(-3.1, 0, -10.4), Vector3(48, 0, -32)]:
		solid = solid and not land.fits(land.grounded(p), 0.3, 0.6)
	for b: Dictionary in land.bells:
		solid = solid and not land.fits(b["pos"] + Vector3(1.25, 0.2, 0), 0.3, 0.6)
	check.call("gate, chapel front, keep towers and bell posts are solid", solid)
	var ways := true
	for way: Array in [[Vector3(0, 0, -8), Vector3(0, 0, -13)], [land.gate, land.gate + Vector3(0, 0, -5)], [Vector3(62, 0, -28), Vector3(62, 0, -36)]]:
		ways = ways and land.clear(land.grounded(way[0]), land.grounded(way[1])) and land.fits(land.grounded((way[0] + way[1]) * 0.5), 0.9, 0.6)
	check.call("and their doors are open", ways)
