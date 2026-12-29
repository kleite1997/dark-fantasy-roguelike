extends SceneTree
## Bot journeys through the Vale without drawing: godot --headless --path game -s res://tests/vale_balance.gd -- --runs=3 --first=1 --tree=hunter|wolf|curse --who=arts|reeve


func _init() -> void:
	var args := {}
	for a: String in OS.get_cmdline_user_args():
		args[a.trim_prefix("--").get_slice("=", 0)] = a.get_slice("=", 1)
	for i: int in int(args.get("runs", "3")):
		var seed_value := int(args.get("first", "1")) + i
		var sim: ValeSim = ArtsSim.new(seed_value) if args.get("who", "") == "arts" else ReeveSim.new(seed_value) if args.get("who", "") == "reeve" else ValeSim.new(seed_value)   # with the three paths, or with the old tree
		var bot := ValeBot.new()
		bot.branch = maxi(0, ValeBot.PATHS.find(args.get("tree", "hunter")))
		if args.has("route"):
			bot.route.assign((args["route"] as String).split(","))
		var began := Time.get_ticks_usec()
		var notes: Array[String] = []
		while sim.t < 60 * 60 * int(args.get("minutes", "12")) and not sim.boss_slain and sim.deaths < 8:
			var b := bot.think(sim)
			sim.step(b["stick"], b["cmds"])
			for e: Dictionary in sim.events:
				if e["e"] in ["place", "relic", "warden_down", "boss", "won", "dead", "bell", "recovered", "pile_lost"]:
					notes.append("%d:%s%s" % [int(sim.seconds()), e["e"], ":" + str(e["name"]) if e.has("name") else ""])
			sim.events.clear()
		print("seed %d  %s  %.0f s  deaths %d  kills %d  relics %d  embers %d  nodes %d  perfect %d  %.2f ms/tick" % [seed_value, "WON" if sim.boss_slain else "-", sim.seconds(),
			sim.deaths, sim.kills, sim.relics.size(), sim.tree.embers, sim.nodes.size(), sim.perfects, (Time.get_ticks_usec() - began) / 1000.0 / maxi(1, sim.t)])
		if sim is ArtsSim:
			print("   learnt ", (sim as ArtsSim).kit.known)
		print("   taken ", sim.damage_taken)
		print("   ", " ".join(notes), "  at ", sim.pos.round())
	quit()
