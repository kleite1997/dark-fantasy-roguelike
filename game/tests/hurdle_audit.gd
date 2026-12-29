extends Node3D
## The wolf jumps at a gallop at things that lie across its way, up onto higher ground and down off it, from every distance and stride: how
## often it gets over, how high it had to go, and how deep a hand or foot went into the stone. The game's own leap, or `--leap=old|a|c`.
##   godot --headless --path game res://tests/hurdle_audit.tscn [-- --each=12 --only=wall]

const WHAT: Array = [["nothing", 0.0, 0.0], ["wall 0.5", 0.5, 0.2], ["wall 0.9", 0.9, 0.2], ["wall 1.2", 1.2, 0.2], ["wall 1.5", 1.5, 0.2], ["wall 1.8", 1.8, 0.2], ["wall 3.0", 3.0, 0.3],
	["block 0.9", 0.9, 1.2], ["up 0.5", 0.5, 30.0], ["up 0.9", 0.9, 30.0], ["up 1.2", 1.2, 30.0], ["down 1.2", -1.2, 0.0], ["down 2.4", -2.4, 0.0]]


func _ready() -> void:
	var cam := Camera3D.new()
	add_child(cam)
	var each := int(Args.get_value("each", "12"))
	print("%-12s%8s%8s%10s%12s%14s%14s" % ["what", "jumps", "over", "high m", "back m/s", "limb in cm", "in stone"])
	for one: Array in WHAT:
		if not (one[0] as String).begins_with(Args.get_value("only", "")):
			continue
		var over := 0
		var high := 0.0
		var slow := INF
		var deep := 0.0
		var at := ""
		var stone := 0
		for n: int in each:
			var got := _run(one[1], one[2], n, each, cam)
			over += 1 if got["over"] else 0
			high = maxf(high, got["high"])
			slow = minf(slow, got["slow"])
			stone += int(got["stone"])
			if got["deep"] > deep:
				deep = got["deep"]
				at = got["at"]
			await get_tree().process_frame
		print("%-12s%8d%8d%10.2f%12.1f%14.1f%14d  %s" % [one[0], each, over, high, slow, deep * 100.0, stone, at])
	get_tree().quit()


func _run(tall: float, half: float, n: int, each: int, cam: Camera3D) -> Dictionary:
	var sim := ArtsTest._with(&"abyssal_fury")
	sim.set_hour("night")
	sim.become(true)
	var from := sim.terrain.grounded(WallTest.YARD)
	var land := sim.vale()
	var middle := from + Vector3.FORWARD * 14.0
	if tall > 0.0:
		_stone(land, middle + Vector3.FORWARD * half, Vector2(8.0, half), from.y + tall)
	elif tall < 0.0:      # it runs on something and jumps off its end
		_stone(land, from + Vector3.FORWARD * 4.0, Vector2(8.0, 10.0), from.y - tall)
		from.y -= tall
	sim.pos = from
	sim.prev = from
	sim.facing = Vector3.FORWARD
	var view := ArtsView.new("reeve")
	add_child(view)
	view.setup(sim)
	var before := 2.0 + 3.2 * n / each      # metres before it, when he presses
	var out := {"over": false, "high": 0.0, "slow": INF, "deep": 0.0, "at": "", "stone": 0}
	var pressed := false
	var since := 0
	for i: int in 190:
		var on := from.z - sim.pos.z
		var press := not pressed and on > 14.0 - before
		pressed = pressed or press
		since += 1 if pressed else 0
		sim.stamina = 100.0
		var hour := sim.clock
		sim.step(Vector2(0, 1), [{"do": "jump"}] if press else [])
		if sim.turn_t == 0:
			sim.clock = hour
		view.tell(sim.events)
		sim.events.clear()
		view.draw(1.0 / 60.0, 1.0, cam)
		if not pressed:
			continue
		out["stone"] += 0 if land.fits(sim.pos, 0.3, 0.65) else 1
		out["high"] = maxf(out["high"], sim.pos.y - from.y)
		if since > 8 and since < 50:
			out["slow"] = minf(out["slow"], sim.vel.slide(Vector3.UP).length())
		if tall != 0.0:
			for id: String in ["foot_l", "foot_r", "hock_l", "hock_r", "fist_l", "fist_r", "shin_l", "shin_r"]:
				var p: Vector3 = (view.rig._parts[id] as Node3D).global_position
				for b: Dictionary in land.blocks.slice(-1):
					var d := Vector2(absf(p.x - b["pos"].x) - b["half"].x, absf(p.z - b["pos"].z) - b["half"].y)
					var inside := minf(minf(-d.x, -d.y), b["top"] - p.y)
					if inside > out["deep"]:
						out["deep"] = inside
						out["at"] = "%s, %.1f m before, tick %d s%.2f y%.2f" % [id, before, since, sim.vault.s if sim.vault != null else -1.0, sim.pos.y - from.y]
		if from.z - sim.pos.z > 14.0 + half * 2.0 + 1.0 and half < 5.0 or half >= 5.0 and sim.pos.y > from.y + tall - 0.1 and on > 15.0:
			out["over"] = true
	view.queue_free()
	return out


static func _stone(land: ValeTerrain, at: Vector3, half: Vector2, top: float) -> void:
	land.blocks.append({"pos": Vector3(at.x, 0, at.z), "half": half, "top": top, "base": top - 6.0, "kind": "terrace"})
	land._index()
