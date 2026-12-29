extends Node3D
## The wolf's leaps of Vault, tick by tick, through the real rules and the real view: whether anything in its body jumps, whether it falls as
## thrown things do, whether standing feet stay put, how far its claws are from who they bite.
## godot --headless --path game res://tests/vault_audit.tscn -- --leap=a [--log=hop:0]

const LEADS: int = 12       # moments of the stride at which the button is pressed

var worst: Dictionary = {}
var sim: ArtsSim
var view: ArtsView


func _ready() -> void:
	_go.call_deferred()


func _go() -> void:
	var cam := Camera3D.new()
	add_child(cam)
	for kind: String in Args.get_value("kinds", "hop,leap,leap_run,hop_stop").split(","):
		for lead: int in LEADS:
			_run(kind, lead * 2, cam)
	var keys := worst.keys()
	keys.sort()
	for k: String in keys:
		print("%-34s %8.2f   %s" % [k, worst[k][0], worst[k][1]])
	get_tree().quit()


func _note(what: String, much: float, where: String) -> void:
	if not worst.has(what) or much > worst[what][0]:
		worst[what] = [much, where]


func _run(kind: String, lead: int, cam: Camera3D) -> void:
	sim = ArtsTest._with(&"abyssal_fury")
	sim.set_hour("night")
	sim.become(true)
	sim.pos = sim.terrain.grounded(WallTest.YARD)
	sim.prev = sim.pos
	sim.facing = Vector3.FORWARD
	view = ArtsView.new("reeve")
	add_child(view)
	view.setup(sim)
	var foe: ValeSim.Dead = ArtsTest._dummy(sim, 5.6 if kind == "leap" else 11.0) if kind.begins_with("leap") else null
	var wide := foe.radius if foe != null else 0.0
	var press := 60 + lead
	var was := {}
	var lay := {}
	var log_ := Args.get_value("log", "") == "%s:%d" % [kind, lead]
	var vy := INF
	var snout := Vector3.ZERO
	for i: int in press + 90:
		var stick := Vector2.ZERO if kind == "leap" or i < 14 or kind == "hop_stop" and i > press + 20 else Vector2(0, 1)
		sim.stamina = 100.0
		sim.hp = 100.0
		var hour := sim.clock
		if foe != null:
			foe.state = "idle"
			foe.wait = 90
		var part := sim.vault.s if sim.vault != null else -1.0
		var from := sim.pos
		sim.step(stick, [{"do": "jump" if kind.begins_with("hop") else "heavy"}] if i == press else [])
		if sim.turn_t == 0:
			sim.clock = hour
		var hit := sim.events.filter(func(e: Dictionary) -> bool: return e["e"] == "leapt")
		view.tell(sim.events)
		sim.events.clear()
		view.draw(1.0 / 60.0, 1.0, cam)
		if i < press - 2:
			continue
		var at := "%s:%d t%d s%.2f" % [kind, lead, i - press, sim.vault.s if sim.vault != null else -1.0]
		var of: Dictionary = view.rig._parts
		if sim.vault != null and sim.vault.s >= 1.0 and sim.vault.s < 2.0 and part >= 1.0 and part < 2.0:
			var v := sim.pos.y - from.y
			if is_finite(vy):
				_note(kind + " fall, off by mm a tick", absf((vy - v) * 3600.0 - float(sim.vault.own["falls"])) / 3.6, at)
			vy = v
		else:
			vy = INF
		if not hit.is_empty():
			var near := (((of["head"] as Node3D).global_transform * snout) - foe.pos).slide(Vector3.UP).length()
			for s: String in ["_l", "_r"]:
				near = minf(near, (((of["fist" + s] as Node3D).global_transform * Vector3(0, -0.34, 0.06)) - foe.pos).slide(Vector3.UP).length())
			_note(kind + " claws or jaws short of the bitten, cm", (near - wide) * 100.0, at)
		if foe != null:
			if snout == Vector3.ZERO:
				snout = _tip(of["head"])
			var nose: Vector3 = (of["head"] as Node3D).global_transform * snout
			_note(kind + " snout inside the bitten, cm", (wide - (nose - foe.pos).slide(Vector3.UP).length()) * 100.0, at)
		for id: String in of:
			var node := of[id] as Node3D
			if node == null or id in ["sword", "fist_r", "fist_l"] and kind == "leap":
				continue
			var q := node.global_basis.orthonormalized().get_rotation_quaternion()
			var o := node.global_position
			if was.has(id):
				_note(kind + " turn " + id.trim_suffix("_l").trim_suffix("_r"), rad_to_deg((was[id][0] as Quaternion).angle_to(q)), at + " " + id)
				var step := o - (was[id][1] as Vector3)
				if was[id].size() > 2:
					_note(kind + " jerk " + id.trim_suffix("_l").trim_suffix("_r") + " cm", (step - (was[id][2] as Vector3)).length() * 100.0, at + " " + id)
				was[id] = [q, o, step]
			else:
				was[id] = [q, o]
		var wolf := view.rig as WolfReeve
		for n: int in 4:
			var foot := wolf.gait.feet[n]
			var sole: Vector3 = of[["foot_l", "foot_r"][n]].global_position if n < 2 else foot.at
			if foot.down and lay.has(n):
				_note(kind + " standing foot slides, cm", (sole - (lay[n] as Vector3)).slide(Vector3.UP).length() * 100.0, at + " " + str(n))
			if foot.down:
				lay[n] = sole
			else:
				lay.erase(n)
		if log_:
			var b := view.rig.global_transform.affine_inverse()
			print("%s y%.2f v%.1f | hip %.2v knee %.2v ankle %.2v | sole %.2v thigh->ankle %.2f | feet %s %s | hand %.2v | %s" % [at, sim.pos.y - sim.terrain.floor_at(sim.pos, sim.pos.y, 0.6), sim.vel.slide(Vector3.UP).length(), b * (of["thigh_l"] as Node3D).global_position, b * of["shin_l"].global_position, b * of["hock_l"].global_position, b * of["foot_l"].global_position, of["thigh_l"].global_position.distance_to(of["hock_l"].global_position), wolf.gait.feet[0].down, wolf.gait.feet[1].down, b * of["fist_l"].global_position, sim.action])
	view.free()


## The point of `part` furthest from where it hangs, in its own space.
static func _tip(part: Node3D) -> Vector3:
	var far := Vector3.ZERO
	for m: Node in part.find_children("*", "MeshInstance3D", true, false):
		var to := part.global_transform.affine_inverse() * (m as MeshInstance3D).global_transform
		for v: Vector3 in (m as MeshInstance3D).mesh.get_faces():
			var q := to * v
			if absf(q.x) < 0.08 and q.length() > far.length():
				far = q
	return far
