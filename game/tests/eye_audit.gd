extends SceneTree
## How the camera behaves while the bot plays the region: how often it stands in stone, how often stone hides him, how fast it
## comes in and goes out, and how much it trembles.
##   godot --headless --path game --script res://tests/eye_audit.gd -- [--old] [--tell] [--seconds=200]

func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var secs := 200
	for a: String in args:
		if a.begins_with("--seconds="):
			secs = int(a.get_slice("=", 1))
	for s: int in [1, 2]:
		var sim := ReeveSim.new(s)
		var bot := ValeBot.new()
		var eye: ChaseEye = ChaseEye.new() if args.has("--old") else ValeEye.new()
		root.add_child(eye)
		var land := sim.vale()
		var far := -1.0
		var pace := 0.0
		var stone := 0
		var hidden := 0
		var quick := 0
		var turns := 0
		var out := 0.0
		var ticks := 0
		while sim.seconds() < secs and not sim.boss_slain:
			var b := bot.think(sim)
			sim.step(b["stick"], b["cmds"])
			sim.events.clear()
			var want := ChaseEye.DISTANCE * (0.86 if sim.busy() else 1.0)
			if eye is ValeEye:
				(eye as ValeEye).see(1.0 / 60.0, sim.pos, sim.yaw, sim.pitch, want, land, 0.0, Vector3.ZERO)
			else:
				eye.follow(1.0 / 60.0, sim.pos, sim.yaw, sim.pitch, want, land, 0.0)
			ticks += 1
			var at := eye.global_position
			var chest := sim.pos + Vector3.UP * 1.3
			if land.inside(at):
				stone += 1
				if args.has("--tell") and stone % 20 == 1:
					print("  %5d  he %s  eye %s  yaw %.2f  %s" % [ticks, sim.pos.snapped(Vector3.ONE * 0.1), at.snapped(Vector3.ONE * 0.1), sim.yaw, land.under(at) if land.has_method("under") else ""])
			if land.stopped_at(chest, at, 0.0, ValeEye.THIN) < 1.0:
				hidden += 1
			if far >= 0.0:
				var now := (eye._far - far) * 60.0   # the old one measured before its height, the new before posts
				if absf(now) > 12.0:
					quick += 1
				if signf(now) != signf(pace) and absf(now) > 0.5:
					turns += 1
				if absf(now) > 0.5:
					pace = now
				out = maxf(out, absf(now))
			far = eye._far
		print("seed %d, %d ticks: in stone %.2f%%, a wall between them %.2f%%, faster than 12 m/s %d ticks, fastest %.0f m/s, in-and-out %d times" % [s, ticks, 100.0 * stone / ticks, 100.0 * hidden / ticks, quick, out, turns])
		eye.queue_free()
	quit()
