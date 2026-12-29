class_name ValeTest
extends RefCounted
## Rules of the Vale, without drawing.


static func run(check: Callable) -> void:
	var stuck: Array[String] = []
	for seed_: int in range(1, 13):
		var world := ArtsSim.new(seed_)
		for f: HordeSim.Foe in world.foes:
			if not world.vale().fits(f.pos, f.radius * 0.8, 0.75):
				stuck.append("%d %s" % [seed_, f.kind])
	check.call("vale: none of the dead stands in stone when the world begins %s" % [stuck], stuck.is_empty())
	_land(check)
	_steel(check)
	_death(check)
	_bells(check)
	_gate(check)
	_lasting(check)
	_tree(check)
	_repeat(check)
	_sound(check)
	_hours(check)


## A Vale with nobody in it.
static func _empty(owned: Array[String] = []) -> ValeSim:
	var sim := ValeSim.new(5, owned)
	sim.foes.clear()
	return sim


static func _wait(sim: ValeSim, ticks: int, cmds: Array = []) -> void:
	for i: int in ticks:
		sim.step(Vector2.ZERO, cmds if i == 0 else [])


static func _foe(sim: ValeSim, kind: String, away: float) -> ValeSim.Dead:
	var f := sim.spawn(kind, sim.terrain.grounded(sim.pos + sim.facing * away)) as ValeSim.Dead
	f.rise = 0
	return f


static func _die(sim: ValeSim) -> void:
	sim.hp = 1.0
	sim.iframes = 0
	sim._hurt(50.0, sim.pos + Vector3.RIGHT, "test")


static func _at(sim: ValeSim, spot: Vector3) -> void:
	sim.pos = sim.terrain.grounded(spot)
	sim.prev = sim.pos
	sim.vel = Vector3.ZERO


static func _land(check: Callable) -> void:
	var sim := ValeSim.new(3)
	var land := sim.vale()
	var linked := {"rest": true}
	var roads: Array = sim.rules["map"]["roads"]
	for i: int in roads.size():
		for r: Array in roads:
			if linked.has(r[0]) or linked.has(r[1]):
				linked[r[0]] = true
				linked[r[1]] = true
	check.call("vale: every place can be reached by road", linked.size() == land.places.size())
	var steepest := 0.0
	for r: Array in roads:
		var a: Vector2 = land.place(r[0])["at"]
		var b: Vector2 = land.place(r[1])["at"]
		for i: int in 60:
			var p := a.lerp(b, i / 60.0)
			if land.road_near(p).x < 1.0:
				steepest = maxf(steepest, land.slope(p.x, p.y).length())
	check.call("vale: roads are never too steep to walk (%.2f)" % steepest, steepest < 1.0)
	check.call("vale: as many relics as reliquaries", (sim.rules["relics"] as Array).size() >= sim.terrain.reliquaries.size() and sim.terrain.reliquaries.size() > 0)
	var guards := sim.foes.filter(func(f: HordeSim.Foe) -> bool: return f.kind == "warden").size()
	check.call("vale: enough Wardens to open the gate", guards >= int(sim.rules["wardens_needed"]))


static func _steel(check: Callable) -> void:
	var sim := _empty()
	var f := _foe(sim, "warden", 2.2)
	var full := f.hp
	_wait(sim, 40, [{"do": "light"}])
	var light := full - f.hp
	check.call("fight: nothing swings on its own, a light blow lands and costs stamina", light > 0.0 and sim.stamina < sim.max_stamina())
	sim = _empty()
	_foe(sim, "warden", 2.2)
	_wait(sim, 60)
	check.call("fight: without a button no blow is struck", (sim.foes[0] as ValeSim.Dead).hp == full)
	sim = _empty()
	f = _foe(sim, "husk", 30.0)
	f.pos = sim.pos + sim.facing * 2.0
	sim._shake(f, 9999.0)
	check.call("fight: poise spent leaves a foe broken", f.state == "broken")
	sim.zones.append({"pos": f.pos, "r": 3.0, "t": 0, "len": 40, "damage": 10.0, "foe": f})
	f.state = "windup"
	f.poise = 1.0
	sim._shake(f, 9999.0)
	check.call("fight: breaking a foe takes its warning off the ground at once", sim.zones.is_empty())
	sim.since_dash = 1
	sim.iframes = 0
	var before := sim.hp
	sim._hurt(40.0, f.pos, "test")
	check.call("fight: a dodge at the last moment costs nothing", sim.hp == before and sim.perfects == 1)
	sim = _empty()
	sim.hp = 30.0
	var phials := sim.flasks
	_wait(sim, 90, [{"do": "heal"}])
	check.call("fight: a phial heals and is spent", sim.hp > 30.0 and sim.flasks == phials - 1)


static func _death(check: Callable) -> void:
	var sim := _empty()
	_at(sim, Vector3(0, 0, 40))
	sim.tree.embers = 77
	sim.tree.owned.assign(["long_haft"])
	var relic: Dictionary = (sim._bag.pop_back() as Dictionary).duplicate()
	relic.merge({"bound": false, "chest": 0})
	var worn: Dictionary = (sim._bag.pop_back() as Dictionary).duplicate()
	worn.merge({"bound": true, "chest": 1})
	sim.relics.assign([relic, worn])
	sim.terrain.reliquaries[0]["done"] = true
	var spot := sim.pos
	_die(sim)
	check.call("death: embers and unbound relics stay where she fell", not sim.pile.is_empty() and sim.pile["embers"] == 77 and sim.tree.embers == 0
		and (sim.pile["relics"] as Array).size() == 1 and spot.distance_to(sim.pile["pos"]) < 0.5)
	check.call("death: bound relics and the tree are kept", sim.relics.size() == 1 and sim.relics[0]["id"] == worn["id"] and "long_haft" in sim.tree.owned)
	_wait(sim, int(sim.rules["wake_after"]) + 5)
	check.call("death: she wakes at the last bell, whole", sim.phase == "run" and sim.hp == sim.max_hp and sim.pos.distance_to(sim.terrain.bells[sim.last_bell]["pos"]) < 6.0)
	sim.foes.clear()
	_at(sim, sim.pile["pos"])
	_wait(sim, 2)
	check.call("death: reaching the spot gives everything back", sim.pile.is_empty() and sim.tree.embers == 77 and sim.relics.size() == 2)
	_die(sim)
	_wait(sim, int(sim.rules["wake_after"]) + 5)
	sim.foes.clear()
	_at(sim, Vector3(0, 0, 60))
	sim.tree.embers = 5
	_die(sim)
	check.call("death: dying again first loses the older pile", sim.pile["embers"] == 5 and (sim.pile["relics"] as Array).is_empty())
	check.call("death: a lost relic goes back to its reliquary", not sim.terrain.reliquaries[0]["done"] and sim._bag.any(func(r: Dictionary) -> bool: return r["id"] == relic["id"]))


static func _bells(check: Callable) -> void:
	var sim := _empty()
	var relic: Dictionary = (sim._bag.pop_back() as Dictionary).duplicate()
	relic.merge({"bound": false, "chest": 0})
	sim.relics.assign([relic])
	_at(sim, sim.terrain.bells[1]["pos"] + Vector3(0, 0, 2.4))
	sim.hp = 10.0
	_wait(sim, 2, [{"do": "use"}])
	check.call("bell: rest heals, binds what she carries and brings the dead back", sim.phase == "rest" and sim.hp == sim.max_hp and sim.relics[0]["bound"] and not sim.foes.is_empty() and sim.last_bell == 1)
	sim.tree.embers = 500
	_wait(sim, 2, [{"do": "buy", "id": "long_haft"}])
	check.call("bell: the tree is bought with embers", "long_haft" in sim.tree.owned and sim.tree.embers < 500)
	_wait(sim, 2, [{"do": "travel", "bell": 3}])
	check.call("bell: no travel to a bell never rung", sim.phase == "rest")


static func _gate(check: Callable) -> void:
	var sim := _empty()
	_at(sim, sim.terrain.gate + Vector3(0, 0, 2))
	_wait(sim, 2, [{"do": "use"}])
	check.call("gate: closed until the Wardens fall", not sim.boss_called)
	sim.wardens_slain = int(sim.rules["wardens_needed"])
	_wait(sim, 2, [{"do": "use"}])
	check.call("gate: then the Sexton comes, in open ground", sim.boss != null and sim.boss.pos.distance_to(sim.terrain.gate) > 8.0)
	_die(sim)
	_wait(sim, int(sim.rules["wake_after"]) + 5)
	check.call("gate: after a death he can be called again", not sim.boss_called and not sim.boss_slain and sim.gate_open())
	_at(sim, sim.terrain.gate + Vector3(0, 0, 2))
	_wait(sim, 2, [{"do": "use"}])
	sim._strike(sim.boss, 99999.0, Vector3.ZERO, "test")
	check.call("gate: once slain he stays slain", sim.boss_slain)


static func _lasting(check: Callable) -> void:
	var sim := _empty()
	_at(sim, Vector3(0, 0, 40))
	sim.tree.embers = 31
	sim.tree.owned.assign(["long_haft"])
	sim.terrain.bells[2]["done"] = true
	sim.last_bell = 2
	sim.boss_slain = true
	var relic: Dictionary = (sim._bag.pop_back() as Dictionary).duplicate()
	relic.merge({"bound": false, "chest": 0})
	sim.relics.assign([relic])
	_die(sim)
	var kept := JSON.stringify(sim.keep())
	var again := ValeSim.new(5)
	again.recall(JSON.parse_string(kept))
	check.call("save: the world comes back as it was left", JSON.stringify(JSON.parse_string(JSON.stringify(again.keep()))) == JSON.stringify(JSON.parse_string(kept)))
	check.call("save: a relic lying in the world is not found twice", not again._bag.any(func(r: Dictionary) -> bool: return r["id"] == relic["id"]))
	check.call("save: she returns at her last bell", again.pos.distance_to(again.terrain.bells[2]["pos"]) < 6.0)
	again.foes.clear()
	_at(again, again.pile["pos"])
	_wait(again, 2)
	check.call("save: the pile can still be recovered", again.tree.embers == 31 and again.relics.size() == 1)


static func _tree(check: Callable) -> void:
	var plain := ValeSim.new(1)
	var code := FileAccess.get_file_as_string("res://src/vale/vale_sim.gd") + FileAccess.get_file_as_string("res://src/horde/horde_sim.gd")
	var broken: Array[String] = []
	for b: Dictionary in plain.tree.data["branches"]:
		for n: Dictionary in b["nodes"]:
			for s: String in n.get("stats", {}):
				if not plain.stats.has(s):
					broken.append(n["id"])
			if n.get("flag", false) and not code.contains('has("%s")' % n["id"]):
				broken.append(n["id"])
	check.call("vale tree: every node does what it says %s" % str(broken), broken.is_empty())
	for r: Dictionary in plain.rules["relics"]:
		for s: String in r["stats"]:
			if not plain.stats.has(s):
				broken.append(r["id"])
	check.call("vale relics: every relic does what it says %s" % str(broken), broken.is_empty())


static func _repeat(check: Callable) -> void:
	var ends: Array[String] = []
	for i: int in 2:
		var sim := ValeSim.new(9)
		var bot := ValeBot.new()
		bot.careless = true
		for t: int in 1800:
			var b := bot.think(sim)
			sim.step(b["stick"], b["cmds"])
			sim.events.clear()
		ends.append(sim.state_string())
	check.call("vale: the same seed and input give the same world", ends[0] == ends[1])


## Every sound the game can ask for exists, and blows are announced in time to dodge.
static func _sound(check: Callable) -> void:
	var names: Array[String] = ["swing", "swing_heavy", "step", "glint", "warn_ground", "hit", "hit_iron", "hit_heavy", "swipe", "swipe_big", "slam", "broken", "call", "relic", "boss",
		"hurt", "jump", "land", "perfect", "dropped", "recovered", "sealed", "won", "dodge", "drink", "death", "wake", "bell_rest", "ember", "rite", "rite_cut", "rite_last", "place", "bought", "tap",
		"dusk", "nightfall", "dawn", "loop_night", "loop_wind", "loop_fire", "music_walk", "music_fight", "music_sexton"]
	for kind: String in ValeSim.new(1).rules["foes"]:
		names.append_array(["warn_" + ValeSound.voice(kind), "wake_" + ValeSound.voice(kind), "fall_" + ValeSound.voice(kind)])
	var missing: Array[String] = []
	for n: String in names:
		for i: int in int(ValeSound.TAKES.get(n, 1)):
			var file := n if not ValeSound.TAKES.has(n) else "%s_%d" % [n, i + 1]
			if not ResourceLoader.exists(ValeSound.PATH % file):
				missing.append(file)
	check.call("sound: every sound has its file %s" % str(missing), missing.is_empty())
	var sound := ValeSound.new()
	var sim := _empty()
	var none: Array[Vector3] = []
	sound.open(sim, none)
	var f := _foe(sim, "husk", 2.0)
	sim._begin(f, sim.rules["foes"]["husk"]["blows"][0])
	var warned := -1
	var rung := -1
	for i: int in 60:
		if f.state == "windup" and f.windup > 0:
			sound.watch()
			if warned < 0 and sound.played.has("warn_husk"):
				warned = f.windup
			if rung < 0 and sound.played.has("glint"):
				rung = f.windup
		sim.step(Vector2.ZERO, [])
	check.call("sound: a blow is announced as it begins, and the bell to dodge rings 0.3 s before it lands", warned == f.windup_len and rung == 18)
	sound.free()


static func _hours(check: Callable) -> void:
	var sim := _empty()
	var spec: Dictionary = sim.rules["hours"]
	var length := int((float(spec["day"]) + float(spec["dusk"]) + float(spec["night"]) + float(spec["dawn"])) * 60.0)
	var order: Array[String] = []
	var right := true
	for i: int in length:
		sim.events.clear()
		sim._pass_time()
		for e: Dictionary in sim.events:
			order.append(e["e"])
			right = right and sim.is_night() == (e["e"] == "nightfall")
	check.call("hours: one cycle warns, brings night, then dawn, once each %s" % str(order), order == (["dusk", "nightfall", "dawn"] as Array[String]) and right)
	sim.set_hour("dusk")
	sim.clock = sim._ends()[0]
	check.call("hours: dusk warns %d s ahead of night" % int(spec["dusk"]), is_equal_approx(sim.until_turn(), float(spec["dusk"])))
	sim.clock = sim._ends()[1] - 1
	sim.gauge = 100.0
	sim.foes.clear()
	_wait(sim, 3, [{"do": "ultimate"}])
	var held := sim.busy() and not sim.is_night()
	_wait(sim, 600)
	check.call("hours: night waits for the ultimate to end", held and sim.is_night())
	var again := ValeSim.new(5)
	again.recall(JSON.parse_string(JSON.stringify(sim.keep())))
	check.call("hours: the hour is saved", again.clock == sim.clock and again.is_night())
	sim.foes.clear()
	sim.phase = "rest"
	sim.step(Vector2.ZERO, [{"do": "wait"}])
	check.call("hours: a bell can be waited at until morning, and until night", not sim.is_night())
	sim.step(Vector2.ZERO, [{"do": "wait"}])
	check.call("hours: and back", sim.is_night())
	sim.phase = "run"
	sim.iframes = 0
	sim.since_dash = 999
	var at := sim.pos
	sim.begin_turn(90)
	var hp := sim.hp
	for i: int in 58:
		sim.step(Vector2(0, 1), [{"do": "light"}])
		sim._hurt(30.0, sim.pos + Vector3.RIGHT, "test")
	var still := Vector2(sim.pos.x - at.x, sim.pos.z - at.z).length() < 0.2 and sim.action == ""
	for i: int in 25:
		sim.step(Vector2(0, 1), [])
	check.call("turning: held and unharmed, then free to walk in the last third", still and sim.hp == hp and sim.pos.distance_to(at) > 0.5)
	var smooth := true
	var before := ValeHours.at(0.0, spec)
	for i: int in length / 6:
		var now := ValeHours.at(i * 6.0, spec)
		if float(before["power"]) > 0.15 and absf(float(now["turn"]) - float(before["turn"])) > 1.0:
			smooth = false
		before = now
	check.call("hours: the light never jumps while it casts a shadow", smooth)
