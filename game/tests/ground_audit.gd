extends Node
## How the feet of both bodies meet ground that is not flat, measured on what is drawn: standing, going and in every blow, up, down and
## across a ramp of 20 degrees, one of 38, one that bends, stairs, narrow uneven ones, and the flat for comparison. Nothing is judged from the pose: a foot is planted when it does not move.
##   godot --headless --path game res://tests/ground_audit.tscn -- [--on=ramp,stairs] [--who=man|wolf] [--act=run] [--ticks]
## Columns: `sinks` deepest a sole is in the ground (metres), planted / in the air; `floats` furthest a planted sole hangs over it; `off` degrees
## between a flat sole and the ground, standing; `slides` metres planted feet slide, worst act; `knee` smallest and largest angle, and the fastest turn in a tick;
## `hips` hardest change of speed up or down in a tick, in millimetres. Exits 1 beyond LIMITS.

const PLACES: Dictionary = {"flat": [Vector2(-42, -48), 0.0], "ramp": [Vector2(-14, 12), 3.2], "steep ramp": [Vector2(0, 12), 2.6], "stairs": [Vector2(14, 12), 1.0], "broken stairs": [Vector2(-14, -34), 1.0], "bent ramp": [Vector2(0, -34), 2.6]}
const ACTS: Array[String] = ["stand", "walk", "run", "light", "heavy", "dash", "guard", "arts", "change"]
const ARTS: Dictionary = {false: ["headsmans_reap", "guard_piercer", "iron_verdict"], true: ["abyssal_fury", "beast_charge", "earthbreaker"]}
const NEWER: Dictionary = {false: ["dance_of_blades", "dance_thrust", "dance_end", "predators_step", "judgement", "silent_execution", "headsmans_return", "headsmans_sentence", "echo_claw", "offensive_metamorphosis", "hunters_requiem", "last_sin"],
	true: ["wild_hunt", "hunt_rake", "bonebreaker", "predators_rend", "rend_bite", "human_vestige", "abyssal_rise", "abyssal_fall", "metamorphosis_man", "soul_devourer"]}   # --act=newer or --art=<id>
const LIMITS: Dictionary = {"sinks": 0.05, "floats": 0.06}

var sim: YardSim
var view: ArtsView
var cam: Camera3D
var _was: Dictionary = {}
var _changes: bool = false           # the hour goes on by itself, and his body with it


func _ready() -> void:
	cam = Camera3D.new()
	add_child(cam)
	sim = YardSim.new(5)
	for one: Art in sim.kit.book.learnt():
		sim.kit.grant(one.id)
	view = ArtsView.new("reeve")
	add_child(view)
	view.setup(sim)
	var places := Args.get_value("on").split(",", false)
	var act := Args.get_value("act")
	var who := Args.get_value("who")
	var bad := false
	for beast: bool in [false, true]:
		if who != "" and (who == "wolf") != beast:
			continue
		for place: String in PLACES:
			if not places.is_empty() and place not in places:
				continue
			for one: String in ACTS + ["newer"]:
				if one == "newer" and act != one:
					continue
				if act != "" and act != one or one == "guard" and beast:
					continue
				var sum := {}
				for turn: float in [0.0, PI, PI * 0.5]:
					for id: String in _ids(one, beast):
						_run(place, beast, turn, one, id, sum)
				print("%-5s %-11s %-6s sinks %.3f / %.3f  floats %.3f  off %4.1f  slides %.2f  knee %3.0f to %3.0f, %4.1f a tick  hips %5.1f   (%s)" % ["wolf" if beast else "man", place, one, sum.get("sinks", 0.0), sum.get("dips", 0.0), sum.get("floats", 0.0),
					sum.get("off", 0.0), sum.get("slides", 0.0), sum.get("least", 0.0), sum.get("most", 0.0), sum.get("snaps", 0.0), sum.get("jolts", 0.0) * 1000.0, sum.get("where", "")])
				bad = bad or sum.get("sinks", 0.0) > LIMITS["sinks"] or sum.get("floats", 0.0) > LIMITS["floats"]
	get_tree().quit(1 if bad else 0)


func _ids(act: String, beast: bool) -> Array:
	var only := Args.get_value("art").split(",", false)
	return ARTS[beast] if act == "arts" else [""] if act != "newer" else NEWER[beast].filter(func(id: String) -> bool: return only.is_empty() or id in only)


func _run(place: String, beast: bool, turn: float, act: String, id: String, sum: Dictionary) -> void:
	var at: Vector2 = PLACES[place][0]
	var on: float = PLACES[place][1]
	sim.doing.stop()
	sim._start("", 0, 0)
	sim.stand("ramp", beast, turn)
	# he begins low when he goes up, high when he goes down, in the middle across; what stays in place always in the middle
	var goes := act in ["walk", "run"]
	var z := (2.5 if goes else 0.4 - on * 0.5) if turn == 0.0 else (-on * 2.0 if goes else -on * 0.5) if turn == PI else -on * 0.6
	sim.pos = Vector3(at.x + (-3.0 if goes and turn != 0.0 and turn != PI else 0.0), 0, at.y + z)
	sim.pos.y = sim.terrain.floor_at(sim.pos, 50.0, 0.0)
	sim.prev = sim.pos
	sim.vel = Vector3.ZERO
	sim.events.clear()
	_was = {}
	view._was = -1
	view.rig.global_position = sim.pos + Vector3(50, 0, 0)
	for i: int in 40:
		_step(Vector2.ZERO, [], beast)
	if id != "":
		sim._enter(sim.kit.book.arts[StringName(id)], 0)
	var long: int = {"stand": 40, "walk": 130, "run": 60, "arts": 110, "dash": 40}.get(act, 130)
	var slid := 0.0
	_changes = act == "change"
	if id != "":
		long = maxi(long, sim.doing.art.length + 20)
		_changes = false
	for i: int in long:
		var asked: Array = []
		if act in ["light", "heavy"] and i % 26 == 0 or act in ["dash", "guard"] and i == 0:
			asked = [{"do": act}]
		if act == "change" and i == 1:      # out of this body into the other
			sim.clock = sim._ends()[2 if beast else 1] - 2
		_step(Vector2(0, {"walk": 0.35, "run": 1.0, "guard": 0.6}.get(act, 0.0)), asked, beast)
		if absf(sim.pos.x - at.x) > 4.5:      # walked off this place, into the next
			break
		slid += _look(sum, "%s %s tick %d turned %.1f" % [act, id, i, turn], act == "stand")
	_changes = false
	sum["slides"] = maxf(sum.get("slides", 0.0), slid)
	if act == "guard":
		_step(Vector2.ZERO, [{"do": "unguard"}], beast)


func _step(way: Vector2, asked: Array, beast: bool) -> void:
	sim.stamina = 100.0
	sim.hp = 100.0
	if not _changes:
		sim.clock = sim._ends()[1] + 200 if beast else 200
	sim.step(way, asked)
	sim.foes.clear()
	sim.events.clear()
	view.draw(1.0 / 60.0, 1.0, cam)


## The real surface: not a hand wider than it is, as the rules have it.
func _under(p: Vector3) -> float:
	var h := sim.terrain.height(p.x, p.z)
	for b: Dictionary in sim.terrain._near(p, 0):
		if absf(p.x - b["pos"].x) < b["half"].x and absf(p.z - b["pos"].z) < b["half"].y and b["top"] < sim.pos.y + 1.0:
			h = maxf(h, b["top"])
	return h


## How deep a point is in what it is in: by the nearest way out, so a toe 3 cm into the front of a step is 3 cm in it, not its height.
func _in(p: Vector3) -> float:
	var deep := sim.terrain.height(p.x, p.z) - p.y
	for b: Dictionary in sim.terrain._near(p, 0):
		if p.y > b["base"] and b["top"] < sim.pos.y + 1.0:
			deep = maxf(deep, minf(b["top"] - p.y, minf(b["half"].x - absf(p.x - b["pos"].x), b["half"].y - absf(p.z - b["pos"].z))))
	return deep


func _look(sum: Dictionary, when: String, still: bool) -> float:
	var rig: HeroRig = view.rig if sim.turn_t <= 0 else view.hound if view.change.is_wolf("trunk") else view.man
	var slid := 0.0
	if _was.get("rig", rig) != rig:      # the other body: nothing it did before counts
		_was = {}
	_was["rig"] = rig
	if sim.pos.y - sim.terrain.floor_at(sim.pos, sim.pos.y, 0.05) > 0.05:   # leaping, or falling off an edge: nothing is said of his feet until he has landed
		_was["fell"] = 12
	_was["fell"] = int(_was.get("fell", 0)) - 1
	var air: bool = _was["fell"] > 0
	for s: String in ["_l", "_r"]:
		var foot: Transform3D = rig._parts["foot" + s].global_transform
		var front: Transform3D = rig._parts["toes" + s].global_transform if rig._parts.has("toes" + s) else foot
		var ahead := 0.06 if rig._parts.has("toes" + s) else 0.20
		var deep := -9.0
		var low := 9.0
		for x: float in [-0.04, 0.04]:
			for one: Vector3 in [foot * Vector3(x, 0, -0.06), front * Vector3(x, 0, ahead)]:
				var over := one.y - _under(one)
				deep = maxf(deep, _in(one))
				low = minf(low, over)
		var ball := foot * Vector3(0, 0, 0.13)
		var moved: float = (ball - (_was["ball" + s] as Vector3)).slide(Vector3.UP).length() if _was.has("ball" + s) else 1.0
		var planted := moved < 0.006 and low < 0.35 and not air
		if not air:
			var key := "sinks" if planted and _was.get("stood" + s, false) else "dips"
			if deep > sum.get(key, 0.0):
				sum[key] = deep
				if key == "sinks":
					sum["where"] = when + s
			if planted and _was.get("stood" + s, false) and low > sum.get("floats", 0.0):
				sum["floats"] = low
				sum["hangs"] = when + s
		if planted:
			slid += moved
		_was["stood" + s] = planted
		_was["ball" + s] = ball
		if still:
			var n := Vector3(-_under(ball + Vector3(0.05, 0, 0)) + _under(ball - Vector3(0.05, 0, 0)), 0.1, -_under(ball + Vector3(0, 0, 0.05)) + _under(ball - Vector3(0, 0, 0.05))).normalized()
			if n.y > 0.6:
				sum["off"] = maxf(sum.get("off", 0.0), rad_to_deg(foot.basis.y.angle_to(n)))
		var knee: Vector3 = rig._parts["shin" + s].global_position
		var ankle: Vector3 = (rig._parts["hock" + s] as Node3D).global_position if rig._parts.has("hock" + s) else foot * Vector3(0, 0.1, 0)
		var bend := rad_to_deg(((rig._parts["thigh" + s] as Node3D).global_position - knee).angle_to(ankle - knee))
		sum["least"] = minf(sum.get("least", 180.0), bend)
		sum["most"] = maxf(sum.get("most", 0.0), bend)
		if _was.has("bend" + s):
			sum["snaps"] = maxf(sum.get("snaps", 0.0), absf(bend - float(_was["bend" + s])))
		_was["bend" + s] = bend
		if Args.has("ticks"):
			print("  %s%s %s low %.3f deep %.3f moved %.3f knee %.0f hip %.3f" % [when, s, "stands" if planted else "      ", low, deep, moved, bend, rig.hips.origin.y])
	var hip := rig.hips.origin.y
	if _was.has("hip"):
		var v: float = hip - float(_was["hip"])
		if _was.has("v"):
			sum["jolts"] = maxf(sum.get("jolts", 0.0), absf(v - float(_was["v"])))
		_was["v"] = v
	_was["hip"] = hip
	return slid
