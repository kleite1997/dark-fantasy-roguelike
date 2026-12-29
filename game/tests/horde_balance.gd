extends SceneTree
## Bot nights without drawing: how long they last, what kills her, what does the damage.
## godot --headless --path game -s res://tests/horde_balance.gd -- --nights=6 --first=1 --tree=reaper


func _initialize() -> void:
	var tree := HordeTree.new()
	var owned: Array[String] = []
	var branch := Args.get_value("tree", "")
	for b: Dictionary in tree.data["branches"]:
		if b["id"] == branch:
			for n: Dictionary in b["nodes"]:
				owned.append(n["id"])
	var first := int(Args.get_value("first", "1"))
	for s: int in range(first, first + int(Args.get_value("nights", "4"))):
		var sim := HordeSim.new(s, owned)
		var bot := HordeBot.new()
		var ults := 0
		var most := 0
		var began := Time.get_ticks_usec()
		var worst := 0
		while sim.phase in ["run", "choice"] and sim.t < 60 * 480:
			var b := bot.think(sim)
			var at := Time.get_ticks_usec()
			sim.step(b["stick"], b["cmds"])
			worst = maxi(worst, Time.get_ticks_usec() - at)
			for e: Dictionary in sim.events:
				ults += 1 if e["e"] == "ultimate" else 0
			sim.events.clear()
			most = maxi(most, sim.foes.size())
		print("seed %d: %s at %d:%02d, level %d, kills %d, wardens %d, ultimates %d, most foes %d, boss %s, %.2f ms/tick (worst %.1f)" % [s, sim.phase,
			int(sim.seconds()) / 60, int(sim.seconds()) % 60, sim.level, sim.kills, sim.wardens_slain, ults, most,
			"-" if sim.boss == null else "%d%%" % (100.0 * sim.boss.hp / sim.boss.max_hp), (Time.get_ticks_usec() - began) / 1000.0 / sim.t, worst / 1000.0])
		print("   done %s   taken %s   weapons %s   vows %s" % [_round(sim.damage_done), _round(sim.damage_taken),
			sim.weapons.keys().map(func(w: String) -> String: return "%s %d" % [w, sim.weapons[w]["level"]]), sim.vows])
	quit()


func _round(d: Dictionary) -> Dictionary:
	var out := {}
	for k: String in d:
		out[k] = roundi(d[k])
	return out
