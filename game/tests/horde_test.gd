class_name HordeTest
extends RefCounted
## Rules of the Horde Lab, without drawing.


static func run(check: Callable) -> void:
	_tree(check)
	_offers(check)
	_movement(check)
	_fighting(check)
	_ultimate(check)
	_places(check)
	_repeat(check)


static func _quiet(owned: Array[String] = []) -> HordeSim:
	var sim := HordeSim.new(5, owned)
	sim.rules["horde"]["rate_start"] = 0.0
	sim.rules["horde"]["rate_per_minute"] = 0.0
	return sim


static func _wait(sim: HordeSim, ticks: int, stick: Vector2 = Vector2.ZERO) -> void:
	for i: int in ticks:
		sim.step(stick, [])


static func _tree(check: Callable) -> void:
	var tree := HordeTree.new()
	check.call("tree: a deeper node waits for the one above", not tree.buy("honed_edge") and tree.buy("long_haft") and tree.buy("honed_edge"))
	check.call("tree: buying costs embers", tree.embers == int(tree.data["start_embers"]) - 2)
	tree.embers = 50
	for id: String in ["third_swing", "executioner", "nine_cuts", "bronze", "quick_tongue", "answered_bell", "deep_chime"]:
		tree.buy(id)
	check.call("tree: only one ultimate can be owned", "nine_cuts" in tree.owned and not tree.buy("endless_toll"))
	var spent := tree.embers
	tree.refund()
	check.call("tree: taking back returns every ember", tree.owned.is_empty() and tree.embers == spent + 16)
	var ids := {}
	var plain := HordeSim.new(1)
	var fine := true
	for b: Dictionary in tree.data["branches"]:
		for n: Dictionary in b["nodes"]:
			ids[n["id"]] = true
			for s: String in n.get("stats", {}):
				fine = fine and plain.stats.has(s)
			if n.get("flag", false):  # a promise in the text must be a rule in the code
				var code := FileAccess.get_file_as_string("res://src/horde/horde_sim.gd")
				fine = fine and code.contains('has("%s")' % n["id"])
	check.call("tree: 15 nodes, each with a real effect", ids.size() == 15 and fine)
	check.call("tree: nodes change the night", HordeSim.new(1, ["long_haft"] as Array[String]).scythe_reach() > plain.scythe_reach()
		and HordeSim.new(1, ["answered_bell"] as Array[String]).weapons.has("toll"))


static func _offers(check: Callable) -> void:
	var sim := _quiet()
	var total := 0.0
	for r: Dictionary in sim.rules["offer"]["rarities"]:
		total += float(r["odds"])
	check.call("offer: shown odds add up to 100%", is_equal_approx(total, 1.0))
	var distinct := true
	var dry := 0
	var longest := 0
	var seen := [0, 0, 0, 0]
	for i: int in 400:
		sim.pending = 1
		sim.phase = "run"
		sim.offer.clear()
		sim._open_offer()
		var names := {}
		var best := 0
		for c: Dictionary in sim.offer:
			names[c["id"]] = true
			best = maxi(best, c["rarity"])
			seen[c["rarity"]] += 1
		distinct = distinct and names.size() == 3
		dry = 0 if best >= 2 else dry + 1
		longest = maxi(longest, dry)
	check.call("offer: three different cards", distinct)
	check.call("offer: an Epic comes when promised", longest <= int(sim.rules["offer"]["pity_after"]))
	check.call("offer: commons are the most common", seen[0] > seen[1] and seen[1] > seen[2] and seen[2] > seen[3])
	sim.phase = "run"
	sim.offer.clear()
	sim.vows.clear()
	sim.pending = 1
	sim.step(Vector2.ZERO, [])
	check.call("offer: the night stops for the choice", sim.phase == "choice")
	var t := sim.t
	sim.step(Vector2.UP, [])
	check.call("offer: nothing moves meanwhile", sim.t == t)
	sim.step(Vector2.ZERO, [{"do": "pick", "n": 1}])
	check.call("offer: a pick is applied and the night goes on", sim.phase == "run" and sim.vows.size() + sim.weapons.size() + int(sim.weapons["scythe"]["level"]) >= 3)


static func _movement(check: Callable) -> void:
	var sim := _quiet()
	var from := sim.pos
	sim.step(Vector2.ZERO, [{"look": [90.0, -20.0]}])
	_wait(sim, 30, Vector2(0, 1))
	check.call("move: the stick follows the camera", sim.pos.x < from.x - 1.5 and absf(sim.pos.z - from.z) < 0.5)
	sim = _quiet()
	sim.step(Vector2.ZERO, [{"do": "jump"}])
	var top := 0.0
	for i: int in 60:
		sim.step(Vector2.ZERO, [])
		top = maxf(top, sim.pos.y - from.y)
	check.call("move: a jump clears a terrace and lands", top > 1.75 and top < 2.4 and sim.on_ground)
	sim = _quiet()
	sim.step(Vector2.ZERO, [{"do": "dash"}])
	_wait(sim, 14)
	check.call("move: a dash covers ground and waits before the next", sim.pos.distance_to(from) > 2.5 and sim.dash_wait > 0)
	var inside := false
	for b: Dictionary in sim.terrain.blocks:
		for r: Dictionary in sim.terrain.reliquaries + sim.terrain.bells:
			inside = inside or absf(r["pos"].x - b["pos"].x) < b["half"].x and absf(r["pos"].z - b["pos"].z) < b["half"].y
	check.call("map: nothing to find is buried in a wall", not inside)
	var bad := false
	for s: int in range(1, 9):  # she can always walk away from where she wakes, and the gate is on the map
		var m := HordeSim.new(s)
		var p := m.terrain.push_out(m.pos, 0.4, 0.55, false)
		bad = bad or p.distance_to(m.pos) > 0.01 or absf(m.terrain.gate.x) > m.terrain.half - 8.0 or absf(m.terrain.gate.z) > m.terrain.half - 8.0
	check.call("map: every night starts free and has a gate", not bad)


static func _fighting(check: Callable) -> void:
	var sim := _quiet()
	var f := sim.spawn("husk", sim.pos + Vector3(1.5, 0, 0))
	f.rise = 0
	_wait(sim, 200)
	check.call("fight: the scythe swings by itself and the dead leave souls", f.dead and sim.kills == 1 and (sim.xp > 0.0 or not sim.gems.is_empty()))
	sim = _quiet()
	sim.weapons.clear()
	f = sim.spawn("husk", sim.pos + Vector3(0.6, 0, 0))
	f.rise = 0
	_wait(sim, 20)
	var after := sim.hp
	check.call("fight: touch hurts", after < sim.max_hp)
	_wait(sim, 10)
	check.call("fight: not twice at once", is_equal_approx(sim.hp, after))
	for jump: bool in [false, true]:
		sim = _quiet()
		sim.weapons.clear()
		f = sim.spawn("warden", sim.pos + Vector3(30, 0, 0))
		sim.zones.append({"pos": sim.pos, "r": 3.0, "t": 0, "len": 20, "damage": 25.0, "foe": f})
		for i: int in 21:
			sim.step(Vector2.ZERO, [{"do": "jump"}] if jump and i == 6 else [])
		check.call("fight: a marked blow %s" % ("can be jumped" if jump else "hits who stays"), (sim.hp == sim.max_hp) == jump)
	sim = _quiet(["thick_blood", "blood_price", "red_harvest", "last_breath"] as Array[String])
	sim._hurt(900.0, sim.pos + Vector3.RIGHT, "test")
	var lived := sim.hp == 1.0 and sim.phase == "run"
	sim.iframes = 0
	sim._hurt(900.0, sim.pos + Vector3.RIGHT, "test")
	check.call("fight: Last Breath saves her once", lived and sim.phase == "dead")


static func _ultimate(check: Callable) -> void:
	var sim := _quiet()
	sim.step(Vector2.ZERO, [{"do": "ultimate"}])
	check.call("ultimate: not before it is charged", sim.action == "")
	for id: String in ["", "nine_cuts", "endless_toll", "the_pact"]:
		var owned: Array[String] = []
		if id != "":
			owned.append(id)
		sim = _quiet(owned)
		sim.weapons.clear()
		sim.gauge = 100.0
		var close := sim.spawn("sexton", sim.pos + Vector3(4, 0, 0))
		close.rise = 0
		sim.step(Vector2.ZERO, [{"do": "ultimate"}])
		var unhurt := sim.hp
		_wait(sim, 116)
		var by_rite := close.max_hp - close.hp
		check.call("ultimate %s: hits hard and nothing touches her" % id, by_rite > 100.0 and sim.hp >= unhurt)
		if id == "endless_toll":
			_wait(sim, 90)
			check.call("ultimate: the bells answer", close.max_hp - close.hp > by_rite + 100.0)
		if id == "the_pact":
			close.dead = true
			_wait(sim, 3)
			check.call("ultimate: the pact turns her", sim.dark_t > 0)
			var hp := sim.hp
			_wait(sim, 120)
			check.call("ultimate: the pact drinks her life", sim.hp < hp - 3.0)
			sim.hp = 1.5
			_wait(sim, 60)
			check.call("ultimate: the pact lets go before it kills", sim.dark_t == 0 and sim.hp >= 1.0 and sim.phase == "run")


static func _places(check: Callable) -> void:
	var sim := _quiet()
	sim.pos = sim.terrain.bells[0]["pos"] + Vector3(0, 0, 1.2)
	_wait(sim, 200)
	check.call("places: a bell answers those who stay", sim.terrain.bells[0]["done"] and sim.phase == "choice")
	sim = _quiet()
	sim.pos = sim.terrain.reliquaries[0]["pos"]
	sim.hp = 3.0
	sim.step(Vector2.ZERO, [{"do": "use"}])
	var best := 0
	for c: Dictionary in sim.offer:
		best = maxi(best, c["rarity"])
	check.call("places: a reliquary takes blood, never the last drop, and keeps its promise", sim.hp >= 1.0 and sim.hp < 1.2 and best >= 2)
	sim = _quiet()
	sim.pos = sim.terrain.gate
	sim.step(Vector2.ZERO, [{"do": "use"}])
	var called := sim.boss != null
	sim._strike(sim.boss, 99999.0, Vector3.ZERO, "test")
	check.call("places: the gate wakes the Sexton, and his death ends the night", called and sim.phase == "won")


static func _repeat(check: Callable) -> void:
	var ends: Array[String] = []
	for i: int in 2:
		var sim := HordeSim.new(21)
		var bot := HordeBot.new()
		while sim.t < 3000 and sim.phase in ["run", "choice"]:
			var b := bot.think(sim)
			sim.step(b["stick"], b["cmds"])
			sim.events.clear()
		ends.append(sim.state_string())
	check.call("the same seed and input give the same night", ends[0] == ends[1])
