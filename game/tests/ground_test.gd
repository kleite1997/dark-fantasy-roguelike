class_name GroundTest
extends RefCounted
## What must stay true of feet on ground that is not flat (Footing), measured on the bodies as they are drawn in the test yard.
## The whole table is in tests/ground_audit.tscn; here is the part that must never break.


static func run(host: Node, check: Callable) -> void:
	_flat(host, check)
	_steps(check)
	_folds(check)
	for beast: bool in [false, true]:
		var who := "the wolf" if beast else "the man"
		var ramp := _go(host, beast, "ramp", Vector2(0, 0.6), "", 70)
		check.call("%s goes up a ramp with his soles on it (deepest %.3f, highest %.3f)" % [who, ramp["deep"], ramp["high"]], ramp["deep"] < 0.05 and ramp["high"] < 0.08)
		check.call("%s puts his feet down as steep as the ramp (%.0f degrees)" % [who, ramp["tilt"]], ramp["tilt"] > 14.0 and ramp["tilt"] < 26.0)
		var stairs := _go(host, beast, "stairs", Vector2.ZERO, "", 40)
		check.call("%s stands on stairs, one foot on each tread or both on one (deepest %.3f, highest %.3f)" % [who, stairs["deep"], stairs["high"]], stairs["deep"] < 0.03 and stairs["high"] < 0.03)
		check.call("%s stands still there (%.4f)" % [who, stairs["shakes"]], stairs["shakes"] < 0.003)
		for rough: String in ["broken stairs", "bent ramp"]:
			for way: float in [0.35, -0.35]:
				var over := _go(host, beast, rough, Vector2(0, way), "", 130)
				check.call("%s walks %s the %s with his soles on it (deepest %.3f)" % [who, "up" if way > 0.0 else "back down", rough, over["deep"]], over["deep"] < 0.05)
		for art: String in ["earthbreaker"] if beast else ["iron_verdict", "headsmans_reap"]:
			var blow := _go(host, beast, "ramp", Vector2.ZERO, art, 80)
			check.call("%s keeps his feet out of a ramp in %s (deepest %.3f)" % [who, art, blow["deep"]], blow["deep"] < 0.06)
			check.call("and they stay where they stand (%.2f)" % blow["slides"], blow["slides"] < 0.40)
		check.call("%s has his knees the right way, open and not shut (%.0f to %.0f)" % [who, ramp["least"], ramp["most"]], ramp["least"] > 33.0 and ramp["most"] < 172.0)
	var up := _go(host, false, "stairs", Vector2(0, 1), "", 60)
	check.call("a step does not throw his hips up at once (%.3f in a tick)" % up["jolt"], up["jolt"] < 0.20)


## Where the ground bends, a sole lies on heel and tip: neither of them is in it, all the way along a slope that changes at once.
static func _folds(check: Callable) -> void:
	var map := YardSim.new(5).terrain as YardTerrain
	var mid: Vector2 = YardTerrain.STATIONS["bent ramp"]
	var deep := 0.0
	for i: int in 200:
		for way: float in [-1.0, 1.0]:
			var p := Vector3(mid.x, 0, mid.y + 2.5 - i * 0.06)
			var forward := Vector3(0, 0, 0.26 * way)
			var found := map.footing(p, forward, 9.0)
			var n: Vector3 = found[1]
			for on: Vector3 in [forward, -forward * ValeTerrain.HEEL]:
				deep = maxf(deep, map.height(p.x, p.z + on.z) - (float(found[0]) - n.dot(on) / n.y))
	check.call("a sole does not go into the fold between two slopes (%.3f)" % deep, deep < 0.02)


static func _open(host: Node) -> Array:
	var sim := YardSim.new(5)
	for one: Art in sim.kit.book.learnt():
		sim.kit.grant(one.id)
	var view := ArtsView.new("reeve")
	host.add_child(view)
	view.setup(sim)
	var cam := Camera3D.new()
	view.add_child(cam)
	return [sim, view, cam]


static func _place(sim: YardSim, view: ArtsView, beast: bool, at: Vector2) -> void:
	sim.stand("ramp", beast)
	sim.pos = Vector3(at.x, 0, at.y)
	sim.pos.y = sim.terrain.floor_at(sim.pos, 50.0, 0.0)
	sim.prev = sim.pos
	view.rig.global_position = sim.pos + Vector3(50, 0, 0)


static func _step(sim: YardSim, view: ArtsView, cam: Camera3D, beast: bool, way: Vector2, asked: Array) -> void:
	sim.stamina = 100.0
	sim.hp = 100.0
	sim.clock = sim._ends()[1] + 200 if beast else 200
	sim.step(way, asked)
	sim.foes.clear()
	sim.events.clear()
	view.draw(1.0 / 60.0, 1.0, cam)


## On a flat floor both bodies are drawn exactly as they were before the ground was asked: what was approved there stays.
static func _flat(host: Node, check: Callable) -> void:
	for beast: bool in [false, true]:
		var most := 0.0
		var shown: Array = []
		for asks: bool in [true, false]:
			var all := _open(host)
			var sim: YardSim = all[0]
			var view: ArtsView = all[1]
			if not asks:
				view.man.footing.ground = Callable()
				view.hound.footing.ground = Callable()
			_place(sim, view, beast, Vector2(-42, -48))
			var kept: Array = []
			for t: int in 150:
				_step(sim, view, all[2], beast, Vector2(0, 0.0 if t < 20 or t > 75 else 0.35 if t < 45 else 1.0), [{"do": "light"}] if t == 90 else [{"do": "heavy"}] if t == 115 else [])
				for id: String in ["foot_l", "foot_r", "fist_l", "shin_r", "hips", "head"]:
					kept.append((view.rig._parts[id] as Node3D).global_transform)
			shown.append(kept)
			view.free()
		for i: int in shown[0].size():
			var a: Transform3D = shown[0][i]
			var b: Transform3D = shown[1][i]
			most = maxf(most, maxf(a.origin.distance_to(b.origin), a.basis.z.distance_to(b.basis.z)))
		check.call("on a flat floor %s is drawn as before (%.5f apart)" % ["the wolf" if beast else "the man", most], most < 0.001)


## The rule for a foot at the edge of a step.
static func _steps(check: Callable) -> void:
	var land := YardSim.new(5).vale()
	var mid: Vector2 = YardTerrain.STATIONS["ledge"]      # its near edge is at z = mid.y
	var edge := func(z: float, reach: float) -> Array: return land.footing(Vector3(mid.x, 0, mid.y + z), Vector3(0, 0, -0.2), reach)
	check.call("a foot well before a step stands on the ground", edge.call(0.6, 2.0)[0] < 0.1 and edge.call(0.6, 2.0)[2] == Vector3.ZERO)
	check.call("one that only touches it is moved off", edge.call(0.17, 2.0)[0] < 0.1 and edge.call(0.17, 2.0)[2].z > 0.02)
	check.call("one half on it is on it, and moved on", edge.call(0.10, 2.0)[0] > 1.0 and edge.call(0.12, 2.0)[2].z < 0.0)
	check.call("what is too high to step on is no floor", edge.call(-0.5, 0.6)[0] < 0.1)
	check.call("the slope of a ramp is the way its sole lies", absf(rad_to_deg(acos(land.footing(Vector3(-14, 0, 10), Vector3.FORWARD * 0.2, 9.0)[1].y)) - 19.8) < 1.0)


static func _under(sim: YardSim, p: Vector3) -> float:
	var h := sim.terrain.height(p.x, p.z)
	for b: Dictionary in sim.terrain._near(p, 0):
		if absf(p.x - b["pos"].x) < b["half"].x and absf(p.z - b["pos"].z) < b["half"].y and b["top"] < sim.pos.y + 1.0:
			h = maxf(h, b["top"])
	return h


static func _go(host: Node, beast: bool, station: String, way: Vector2, art: String, long: int) -> Dictionary:
	var all := _open(host)
	var sim: YardSim = all[0]
	var view: ArtsView = all[1]
	var mid: Vector2 = YardTerrain.STATIONS[station]
	_place(sim, view, beast, mid + Vector2(0, -7.5 if way.y < 0.0 else 0.5 if station == "ramp" else 2.0 if way != Vector2.ZERO else -0.2))
	for i: int in 45:
		_step(sim, view, all[2], beast, Vector2.ZERO, [])
	if art != "":
		sim._enter(sim.kit.book.arts[StringName(art)], 0)
	var out := {"deep": 0.0, "high": 0.0, "tilt": 0.0, "slides": 0.0, "least": 180.0, "most": 0.0, "jolt": 0.0, "shakes": 0.0}
	var was := {}
	for i: int in long:
		_step(sim, view, all[2], beast, way, [])
		var rig := view.rig
		for s: String in ["_l", "_r"]:
			var foot: Transform3D = rig._parts["foot" + s].global_transform
			var ball := foot * Vector3(0, 0, 0.13)
			var over := ball.y - _under(sim, ball)
			var moved: float = (ball - (was[s] as Vector3)).slide(Vector3.UP).length() if was.has(s) else 1.0
			was[s] = ball
			if moved < 0.004 and was.get("stood" + s, false):
				out["deep"] = maxf(out["deep"], -over)
				out["high"] = maxf(out["high"], over)
				out["tilt"] = maxf(out["tilt"], rad_to_deg(foot.basis.y.angle_to(Vector3.UP))) if way != Vector2.ZERO and over < 0.01 and foot.origin.y - _under(sim, foot.origin) < 0.012 else out["tilt"]
				out["slides"] += moved
			was["stood" + s] = moved < 0.004
			var knee: Vector3 = rig._parts["shin" + s].global_position
			var ankle: Vector3 = (rig._parts["hock" + s] as Node3D).global_position if rig._parts.has("hock" + s) else foot * Vector3(0, 0.1, 0)
			var bend := rad_to_deg(((rig._parts["thigh" + s] as Node3D).global_position - knee).angle_to(ankle - knee))
			out["least"] = minf(out["least"], bend)
			out["most"] = maxf(out["most"], bend)
		var hip := rig.hips.origin.y
		if was.has("hip"):
			var v: float = hip - float(was["hip"])
			if was.has("v"):
				out["jolt"] = maxf(out["jolt"], v - float(was["v"]))
				out["shakes"] = maxf(out["shakes"], absf(v - float(was["v"])))
			was["v"] = v
		was["hip"] = hip
	view.free()
	return out
