extends "res://src/vale/vale_lab.gd"
## The three candidate heroes in the Vale. godot --path game res://scenes/hero_demo.tscn -- --hero=grave|traitor|toll|hound|seam|face
## Played by a small bot unless --play is given. Same keys as the Vale; F is the Gravedigger's third button.
##   --way=80   which way he faces when it starts, and where they come from
##   --turn=22 --tilt=-17   camera round him   --near=6   closer camera   --stand   nobody else, he only stands

var who: String = "grave"
var player: HeroBot
var _heard := -1  ## the last tick listened to
var _quiet := 0  ## ticks of silence left


func _open(_from_save: bool) -> void:
	who = Args.get_value("hero", "grave")
	match who:
		"traitor":
			sim = TraitorSim.new(SEED)
			view = TraitorView.new()
		"seam":
			sim = SeamSim.new(SEED)
			view = SeamView.new()
		"man":
			sim = WerewolfSim.new(SEED)
			view = WerewolfView.new()
		"knight":
			sim = WerewolfSim.new(SEED)
			view = KnightView.new()
		"pierced":
			sim = PiercedSim.new(SEED)
			view = PiercedView.new()
		"hound":
			sim = HoundSim.new(SEED)
			view = HoundView.new()
		"toll":
			sim = TollSim.new(SEED)
			view = TollView.new()
		_:
			sim = GraveSim.new(SEED)
			view = GraveView.new()
	var p := sim.vale().place("chapel")
	var spot: Vector2 = p["at"] + Vector2(float(Args.get_value("x", "0")), float(p["r"]) + float(Args.get_value("z", "5")))
	sim.pos = sim.terrain.grounded(Vector3(spot.x, 0, spot.y))
	sim.prev = sim.pos
	var way := deg_to_rad(float(Args.get_value("way", "0")))
	sim.facing = Vector3(0, 0, -1).rotated(Vector3.UP, way)
	sim.yaw = float(Args.get_value("turn", "20"))
	sim.pitch = float(Args.get_value("tilt", "-17"))
	_pitch = sim.pitch
	_yaw = sim.yaw
	if Args.has("hour"):
		sim.set_hour(Args.get_value("hour"))
	if Args.has("before"):  # seconds left before the next nightfall or dawn
		sim.clock += int((sim.until_turn() - float(Args.get_value("before"))) * 60.0)
	player = null if Args.has("play") else HeroBot.new(who)
	if not Args.has("play"):
		sim.foes = sim.foes.filter(func(f: HordeSim.Foe) -> bool: return f.pos.distance_to(sim.pos) > 24.0)
	if not Args.has("stand") and not Args.has("play"):
		for one: Array in HeroBot.CAST[Args.get_value("cast", who)]:
			var f := sim.spawn(one[0], sim.terrain.grounded(sim.pos + (one[1] as Vector3).rotated(Vector3.UP, way))) as ValeSim.Dead
			f.face = Vector2(-sim.facing.x, -sim.facing.z)
			f.wait = one[2]
			if one[2] >= 0:
				f.state = "hunt"
	add_child(view)
	view.setup(sim)
	sound.open(sim, (view.ground as ValeSet).hearth())
	hud.sim = sim
	hud.view = view
	hud.tree = sim.tree
	hud.screen = "play"
	hud._help_t = 0.0


func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if player == null and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).physical_keycode == KEY_F:
		Replay.push_command({"do": "third"})


func _physics_process(delta: float) -> void:
	if player != null and _hold == 0 and not Args.has("stand"):
		var b := player.think(sim)
		if Args.has("log") and (sim.t % 20 == 0 or not (b["cmds"] as Array).is_empty()):
			print("F%d L%d step=%d act=%s/%d hp=%.0f st=%.0f foes=%s cmds=%s %s" % [Engine.get_process_frames(), sim.t, player.step, sim.action, sim.action_t, sim.hp, sim.stamina, sim.around(sim.pos, 14.0).map(func(f: HordeSim.Foe) -> String: return "%s %.0f d%.1f" % [f.kind, f.hp, f.pos.distance_to(sim.pos)]), b["cmds"], "tolls=%d hang=%d x=%.2f" % [sim.tolls, sim.hang, sim.across()] if sim is TollSim else "back=%d" % sim.on_back() if sim is TraitorSim else "down=%s" % sim.down if sim is GraveSim else ""])
		var stick: Vector2 = b["stick"]
		Replay.inject({"move": [stick.x, stick.y], "pressed": [], "held": [], "cmds": b["cmds"]})
	if Args.has("do") and _hold == 0:  # --do=60:light,85:light,120:heavy   what he does by himself, and when
		for one: String in Args.get_value("do").split(","):
			if int(one.get_slice(":", 0)) == sim.t:
				Replay.inject({"move": [0.0, 0.0], "pressed": [], "held": [], "cmds": [{"do": one.get_slice(":", 1)}]})
	super(delta)
	if sim.t != _heard:
		_heard = sim.t
		_hear()


## What the heroes add to the Vale's own sounds. Before a judged blow the world goes quiet, so the blow has room.
func _hear() -> void:
	_quiet = maxi(_quiet - 1, 0)
	for e: Dictionary in sim.events:
		match e["e"]:
			"hush":
				_quiet = int(e["ticks"])
			"drew":
				sound.play("swing_heavy", null, 3.0)
				sound.play("rite_cut", null, 1.0)
			"cleft":
				sound.play("swing", null, 5.0)
			"cracked":
				sound.play("hit_heavy", null, 8.0)
				sound.play("broken", null, 14.0)
			"howled":
				_quiet = 0
				sound.play("rite_last", null, 4.0)
				sound.play("slam", null, 4.0)
			"driven":
				_quiet = 0
				sound.play("rite_cut", null, 3.0)
				sound.play("slam", null, 2.0)
			"sawn":
				sound.play("rite_cut", null, 1.0)
			"reeled":
				sound.play("slam", null, 1.0)
			"fell", "verdict":
				_quiet = 0
				sound.play("swing_heavy", null, 5.0)
				sound.play("slam", null, 2.0)
			"burst":
				_quiet = 0
				sound.play("slam", null, 4.0)
				sound.play("rite_last", null, 3.0 * float(e["k"]))
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, move_toward(AudioServer.get_bus_volume_db(bus), -20.0 if _quiet > 0 else 0.0, 2.0 if _quiet > 0 else 20.0))


func _process(delta: float) -> void:
	if Args.has("orbit"):
		sim.yaw += float(Args.get_value("orbit")) * delta
		_yaw = sim.yaw
	super(delta)
	var heart := view.hero_at(Engine.get_physics_interpolation_fraction() if _hold == 0 else 1.0) + Vector3.UP * 1.25
	if Args.has("near"):
		cam.global_position = heart + cam.global_basis.z * float(Args.get_value("near"))
	if sim.turn_t > 0:
		_look_at_the_change(heart)


## While his hands are not his own the camera goes round to his face, on the side the light is, and is back before he runs.
func _look_at_the_change(heart: Vector3) -> void:
	var at := sim.turn_len - sim.turn_t
	var leave: float = ((sim as WerewolfSim).howl if sim is WerewolfSim else 60) + 26.0
	var k := smoothstep(2.0, 20.0, at) * (1.0 - smoothstep(leave, leave + 22.0, at))
	var front := atan2(sim.facing.x, sim.facing.z)
	var light := deg_to_rad(207.0)
	var side := 0.65 if absf(angle_difference(front + 0.65, light)) < absf(angle_difference(front - 0.65, light)) else -0.65
	var from := cam.global_basis.get_euler()
	var far := cam.global_position.distance_to(heart)
	var turn := Basis.from_euler(Vector3(lerpf(from.x, deg_to_rad(-3.0), k), from.y + angle_difference(from.y, front + side) * k, 0))
	cam.global_basis = turn
	cam.global_position = heart + Vector3.DOWN * 0.15 * k + turn.z * lerpf(far, 3.0, k)
	cam.global_position.y = maxf(cam.global_position.y, sim.terrain.height(cam.global_position.x, cam.global_position.z) + 0.35)
