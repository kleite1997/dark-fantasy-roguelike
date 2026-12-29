extends SceneTree
## The wolf leaps at a husk from everywhere on the real map: how often something stops it, and whether it ends in stone.
## godot --headless --path game --script res://tests/leap_audit.gd -- --each=300

const REACH: Vector2 = Vector2(4.6, 8.8)


func _init() -> void:
	var each := 300
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--each="):
			each = int(a.get_slice("=", 1))
	var land := ReeveTest._at(true).vale()
	var dice := RandomNumberGenerator.new()
	dice.seed = 41
	print("%-12s%8s%10s%10s%12s%14s" % ["place", "leaps", "bitten", "stopped", "in stone", "steepest m"])
	for p: Dictionary in land.places + [{"id": "between", "at": Vector2.ZERO, "r": 150.0}]:
		var leaps := 0
		var bitten := 0
		var stopped := 0
		var stone := 0
		var steep := 0.0
		for tries: int in each * 6:
			if leaps == each:
				break
			var off := Vector2.from_angle(dice.randf() * TAU) * sqrt(dice.randf()) * float(p["r"])
			var from := land.grounded(Vector3(p["at"].x + off.x, 0, p["at"].y + off.y))
			var way := Vector3.FORWARD.rotated(Vector3.UP, dice.randf() * TAU)
			var to := land.grounded(from + way * dice.randf_range(REACH.x, REACH.y))
			if not land.fits(from, 0.45, 0.6) or not land.fits(to, 0.45, 0.6):
				continue
			var sim := ReeveTest._at(true)   # a new one each time: nights end, and kills bring rewards that hold the game
			sim.pos = from
			sim.prev = from
			sim.vel = Vector3.ZERO
			sim.facing = way
			var f := sim.spawn("husk", to) as ValeSim.Dead
			f.rise = 0
			f.wait = 400
			ReeveTest._wait(sim, 2)
			if sim._flat(sim.pos, from) > 0.5 or f.pos.distance_to(to) > 1.0:      # past the border of the map: they were put back inside, or hang
				continue
			sim.facing = way
			var seen := ReeveTest._wait(sim, 1, [{"do": "heavy"}])
			if sim.action != "leap":
				continue
			leaps += 1
			var in_ := false
			for t: int in 40 if sim.vault == null else 75:
				seen.append_array(ReeveTest._wait(sim, 1))
				in_ = in_ or not land.fits(sim.pos, 0.3, 0.65)
			if "leapt" in seen:
				bitten += 1
			else:
				stopped += 1
				steep = maxf(steep, absf(to.y - from.y))
			stone += 1 if in_ else 0
		print("%-12s%8d%10d%10d%12d%14.2f" % [p["id"], leaps, bitten, stopped, stone, steep])
	quit()
