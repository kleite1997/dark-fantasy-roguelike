extends SceneTree
## The same fights against the dead as they were and as they are now, played by the bot: how they share the fight, and what it costs.
##   godot --headless --path game --script res://tests/minds_audit.gd [-- --seeds=6 --arts --bold --tell --who=husk:5,cur:3,bearer:2]

const GROUPS: Array[String] = ["husk:3", "husk:5", "husk:3,cur:2", "husk:5,cur:3,bearer:2", "husk:3,lid:2,mourner:1"]


func _init() -> void:
	_go.call_deferred()


func _go() -> void:
	print("group, minds | cleared, deaths, seconds | life lost a minute | blows a minute, two within 12 ticks, from behind | waiting: heaped, still | nails thrown, hit")
	var seeds := int(Args.get_value("seeds", "6"))
	var groups: Array = [Args.get_value("who")] if Args.has("who") else GROUPS
	for g: String in groups:
		for on: bool in [false, true]:
			if not on and ("lid" in g or "mourner" in g):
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
		var was := {}
		var hp := sim.hp
		for t: int in 5400:
			var b := bot.think(sim)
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
			for o: HordeSim.Foe in sim.foes:
				var f := o as ValeSim.Dead
				var to := f.pos - sim.pos
				if f.state == "strike" and was.get(f.id, "") != "strike":
					blows += 1
					pairs += 1 if t - last < 12 else 0
					last = t
					behind += 1 if to.normalized().dot(sim.facing) < 0.0 else 0
				was[f.id] = f.state
				if f.state == "hunt" and to.length() < 12.0:
					at.append(atan2(to.x, to.z))
					still += 1 if f.pos.distance_to(f.prev) < 0.002 else 0
			waits += at.size()
			for i: int in at.size():
				for k: int in at.size():
					if i != k and absf(wrapf(at[i] - at[k], -PI, PI)) < 0.35:
						heaped += 1
						break
			if sim.foes.is_empty():
				won += 1
				break
	var minutes := ticks / 3600.0
	print("%-26s %-5s %-3s | %d/%d  %d  %5.1f | %5.1f | %5.1f  %4.1f%%  %4.1f%% | %4.1f%%  %4.1f%% | %d %d" % [g, "night" if night else "day", "new" if on else "old", won, seeds, died, ticks / 60.0 / seeds, lost / minutes,
		blows / minutes, 100.0 * pairs / maxi(1, blows), 100.0 * behind / maxi(1, blows), 100.0 * heaped / maxi(1, waits), 100.0 * still / maxi(1, waits), threw, hits])
