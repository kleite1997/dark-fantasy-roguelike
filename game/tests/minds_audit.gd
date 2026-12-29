extends SceneTree
## The same fights against the dead as they were and as they are now, played by the bot: how they share the fight, and what it costs.
##   godot --headless --path game --script res://tests/minds_audit.gd [-- --endless (nobody dies, a minute each) --calm (he only walks slowly about and looks at the nearest) --map (where they stand, ten times a second) --seeds=6 --arts --bold --tell --who=husk:5,cur:3,bearer:2]

const GROUPS: Array[String] = ["husk:3", "husk:5", "husk:3,cur:2", "husk:5,cur:3,bearer:2", "husk:3,lid:2,mourner:1"]


func _init() -> void:
	_go.call_deferred()


func _go() -> void:
	print("group, minds | cleared, deaths, seconds | life lost a minute | blows a minute, two within 12 ticks, from behind | waiting: heaped, still | nails thrown, hit")
	var seeds := int(Args.get_value("seeds", "6"))
	var groups: Array = [Args.get_value("who")] if Args.has("who") else GROUPS
	for g: String in groups:
		for on: bool in [false, true]:
			if not on and (Args.has("map") or "lid" in g or "mourner" in g):
				continue
			for night: bool in [false, true]:
				_one(g, on, night, seeds)
	quit()


func _one(g: String, on: bool, night: bool, seeds: int) -> void:
	var won := 0
	var died := 0
	var ticks := 0
	var lost := 0.0
	var blows := 0
	var pairs := 0
	var behind := 0
	var waits := 0
	var heaped := 0
	var still := 0
	var threw := 0
	var hits := 0
	var gaps: Array[float] = []     # ticks between the beginnings of two blows
	var wide := 0.0                 # how differently far off they stand: spread of their distances
	var wides := 0
	for s: int in seeds:
		var sim := ArtsSim.new(s + 1)
		if not on:
			sim.minds = null
		sim.foes.clear()
		sim.pos = sim.terrain.grounded(Vector3(0, 0, 40))
		sim.prev = sim.pos
		sim.set_hour("night" if night else "day")
		sim.become(night)
		if Args.has("arts"):
			for one: Art in sim.kit.book.learnt():
				sim.kit.grant(one.id)
		var kinds: Array[String] = []
		for one: String in g.split(","):
			for i: int in int(one.get_slice(":", 1)):
				kinds.append(one.get_slice(":", 0))
		for i: int in kinds.size():
			var a := TAU * i / kinds.size() + 0.4
			var f := sim.spawn(kinds[i], sim._open_ground(sim.pos + Vector3(sin(a), 0, cos(a)) * (6.0 + i % 3))) as ValeSim.Dead
			f.state = "hunt"
			f.wait = 40 + 25 * i
		var bot := ValeBot.new()
		bot.face(sim.yaw)
		bot.bold = Args.has("bold")
		var last := -99
		var begun := -1
		var was := {}
		var hp := sim.hp
		var endless := Args.has("endless")
		for t: int in 3600 if endless else 5400:
			if endless:
				sim.hp = sim.max_hp
				hp = sim.hp
				sim.gauge = 0.0
				for f: HordeSim.Foe in sim.foes:
					f.hp = f.max_hp
			var b := bot.think(sim)
			if Args.has("calm"):
				b = {"stick": Vector2(0.0, 0.3).rotated(t / 150 % 4 * PI / 2.0) if t / 75 % 2 == 0 else Vector2.ZERO, "cmds": [{"do": "lock"}] if sim.lock == null and t % 60 == 5 else []}
			if Args.has("map") and t % 6 == 0:
				print("MAP %d %d %.2f %.2f %.2f %s" % [s, t, sim.pos.x, sim.pos.z, atan2(sim.facing.x, sim.facing.z), " ".join(sim.foes.map(func(o: HordeSim.Foe) -> String: return "%s:%d:%.2f:%.2f:%s" % [o.kind, o.id, o.pos.x, o.pos.z, (o as ValeSim.Dead).state]))])
			sim.step(b["stick"], b["cmds"])
			ticks += 1
			lost += maxf(0.0, hp - sim.hp)
			hp = sim.hp
			for e: Dictionary in sim.events:
				if Args.has("tell") and e["e"] in ["threw", "nail_ends", "blocked", "parried", "shielded", "broken", "slain", "hurt"]:
					print("%d %s %s" % [t, e["e"], e.get("kind", e.get("category", ""))])
				if e["e"] == "threw":
					threw += 1
			sim.events.clear()
			if sim.damage_taken.keys().any(func(from: String) -> bool: return "nail" in from):
				hits += 1
				for from: String in sim.damage_taken.keys():
					if "nail" in from:
						sim.damage_taken.erase(from)
			if sim.phase == "dead":
				died += 1
				break
			var at: Array[float] = []
			var off: Array[float] = []
			var stood: Array[Vector3] = []
			for o: HordeSim.Foe in sim.foes:
				var f := o as ValeSim.Dead
				var to := f.pos - sim.pos
				if f.state == "windup" and was.get(f.id, "") != "windup" and not f.blow.has("throw"):
					if begun >= 0:
						gaps.append(t - begun)
					begun = t
				if f.state == "strike" and was.get(f.id, "") != "strike":
					blows += 1
					pairs += 1 if t - last < 12 else 0
					last = t
					behind += 1 if to.normalized().dot(sim.facing) < 0.0 else 0
				was[f.id] = f.state
				if f.state == "hunt" and to.length() < 12.0:
					at.append(atan2(to.x, to.z))
					stood.append(f.pos)
					off.append(Vector2(to.x, to.z).length())
					still += 1 if f.pos.distance_to(f.prev) < 0.002 else 0
			waits += at.size()
			if off.size() > 1:
				wide += _spread(off)
				wides += 1
			for i: int in at.size():
				for k: int in at.size():
					if i != k and stood[i].distance_to(stood[k]) < 1.9:
						heaped += 1
						break
			if sim.foes.is_empty():
				won += 1
				break
	var minutes := ticks / 3600.0
	print("%-26s %-5s %-3s | %d/%d  %d  %5.1f | %5.1f | %5.1f  %4.1f%%  %4.1f%% | %4.1f%%  %4.1f%% | %d %d" % [g, "night" if night else "day", "new" if on else "old", won, seeds, died, ticks / 60.0 / seeds, lost / minutes,
		blows / minutes, 100.0 * pairs / maxi(1, blows), 100.0 * behind / maxi(1, blows), 100.0 * heaped / maxi(1, waits), 100.0 * still / maxi(1, waits), threw, hits]
		+ "  | beat %.0f ticks, uneven %.2f, distances +-%.1f m" % [_mean(gaps), _spread(gaps) / maxf(1.0, _mean(gaps)), wide / maxi(1, wides)])


func _mean(of: Array[float]) -> float:
	return 0.0 if of.is_empty() else of.reduce(func(a: float, b: float) -> float: return a + b) / of.size()


func _spread(of: Array[float]) -> float:
	var m := _mean(of)
	return sqrt(_mean(Array(of.map(func(x: float) -> float: return (x - m) * (x - m)), TYPE_FLOAT, "", null)))
