extends SceneTree
## Fights against 1, 3, 5 and 10, by day and by night, in the open and with walls round them. Counts bodies standing in each other or in stone,
## how long a command waits, and what a tick costs. The bot plays.
##   godot --headless --path game --script res://tests/crowd_audit.gd -- [--arts] [--place=open]     with --arts he knows them all and uses them, guards and answers

const SETS: Dictionary = {1: ["husk"], 3: ["husk", "husk", "cur"], 5: ["husk", "husk", "husk", "cur", "bearer"],
	10: ["husk", "husk", "husk", "husk", "husk", "cur", "cur", "cur", "bearer", "bearer"]}
const WHERE: Dictionary = {"open": Vector3(0, 0, 66), "chapel": Vector3(0, 0, 3), "keep": Vector3(60, 0, -46)}


func _initialize() -> void:
	await process_frame
	print("where   hour  foes | seconds  life left  deaths | foe in foe  foe in him  in stone | waits for a blow (ticks: middle, worst) | us a tick, worst")
	for place: String in WHERE:
		if Args.get_value("place", place) != place:
			continue
		for night: bool in [false, true]:
			for n: int in SETS:
				_fight(place, night, n)
	quit()


func _fight(place: String, night: bool, n: int) -> void:
	var secs := 0.0
	var life := 0.0
	var deaths := 0
	var pairs := 0
	var on_him := 0
	var stone := 0
	var ticks := 0
	var waits: Array[int] = []
	var worst := 0
	var cost := 0
	for s: int in 6:
		var sim := ArtsSim.new(20 + s)
		if Args.has("arts"):
			for one: Art in sim.kit.book.learnt():
				sim.kit.grant(one.id)
		sim.foes.clear()
		sim.set_hour("night" if night else "day")
		sim.become(night)
		sim._woken()
		sim.pos = sim._open_ground(WHERE[place])
		sim.prev = sim.pos
		var bot := ValeBot.new()
		bot.bold = Args.has("arts")
		for i: int in n:
			var a := TAU * i / n + s
			var f := sim.spawn(SETS[n][i], sim._open_ground(sim.pos + Vector3(sin(a), 0, cos(a)) * (6.0 + i % 3))) as ValeSim.Dead
			f.state = "hunt"
			f.wait = 30 + 20 * i
		var asked := -1
		while sim.foes.size() > 0 and sim.t < 3600 and sim.phase == "run":
			var b := bot.think(sim)
			var free := sim.action == "" and sim.dash_t == 0 and sim.heal_t == 0 and sim.stamina > 0.0 and not sim.held_by_turn()
			if asked < 0 and free and (b["cmds"] as Array).any(func(c: Dictionary) -> bool: return c.get("do", "") in ["light", "heavy"]):
				asked = sim.t
			var from := Time.get_ticks_usec()
			sim.step(b["stick"], b["cmds"])
			var took := Time.get_ticks_usec() - from
			cost += took
			worst = maxi(worst, took)
			if asked >= 0 and sim.action != "":
				waits.append(sim.t - asked)
				asked = -1
			elif asked >= 0 and sim.t - asked > 20:
				asked = -1
			sim.events.clear()
			ticks += 1
			for i: int in sim.foes.size():
				var f := sim.foes[i]
				if not sim.vale().fits(f.pos, f.radius * 0.6, 0.75):
					stone += 1
				if sim._flat(f.pos, sim.pos) < f.radius * 0.6 + 0.25 and absf(f.pos.y - sim.pos.y) < 1.0 and sim.dash_t == 0 and sim.action not in ["wheel", "leap", "maul", "skewer", "drive", "chain"]:
					on_him += 1
				for j: int in i:
					if sim._flat(f.pos, sim.foes[j].pos) < (f.radius + sim.foes[j].radius) * 0.6:
						pairs += 1
		secs += sim.seconds()
		life += maxf(0.0, sim.hp)
		deaths += 1 if sim.phase == "dead" else 0
	waits.sort()
	print("%-7s %-5s %3d  | %6.1f %8.0f %8d  | %7.2f%% %9.2f%% %9d | %4d %4d | %5d %6d" % [place, "night" if night else "day", n, secs / 6.0, life / 6.0, deaths, 100.0 * pairs / ticks, 100.0 * on_him / ticks, stone,
		waits[waits.size() / 2] if not waits.is_empty() else -1, waits[-1] if not waits.is_empty() else -1, cost / ticks, worst])
