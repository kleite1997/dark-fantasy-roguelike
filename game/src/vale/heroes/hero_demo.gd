extends "res://src/vale/vale_lab.gd"
## The three candidate heroes in the Vale. godot --path game res://scenes/hero_demo.tscn -- --hero=grave|traitor|toll|hound|seam|face
## Played by a small bot unless --play is given. Same keys as the Vale; F is the Gravedigger's third button.
##   --way=80   which way he faces when it starts, and where they come from
##   --stroll=0:0,40:0.3,200:1   nobody plays: from those ticks on he goes straight ahead that fast (1 is a run)
##   --turn=22 --tilt=-17   camera round him   --near=6   closer camera   --stand   nobody else, he only stands

var who: String = "grave"
var player: HeroBot
var _way: Vector3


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
		"vigil", "gleaner", "martyr", "reeve", "bare", "bare_more":
			sim = ReeveSim.new(SEED) if who == "reeve" else KnightsSim.new(SEED)
			turn_far = 4.3
			turn_side = 0.95
			view = KnightsView.new(who)
			if who == "reeve":
				turn_far = 3.3
				turn_side = 0.62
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
	var way := deg_to_rad(float(Args.get_value("heading", "0")))
	sim.facing = Vector3(0, 0, -1).rotated(Vector3.UP, way)
	_way = sim.facing
	sim.yaw = float(Args.get_value("turn", "20"))
	sim.pitch = float(Args.get_value("tilt", "-17"))
	_pitch = sim.pitch
	_yaw = sim.yaw
	if Args.has("hour"):
		sim.set_hour(Args.get_value("hour"))
	if Args.has("before"):  # seconds left before the next nightfall or dawn
		sim.clock += int((sim.until_turn() - float(Args.get_value("before"))) * 60.0)
	player = null if Args.has("play") or Args.has("stroll") else HeroBot.new(who)
	if not Args.has("play"):
		sim.foes = sim.foes.filter(func(f: HordeSim.Foe) -> bool: return f.pos.distance_to(sim.pos) > 24.0)
	if not Args.has("stand") and not Args.has("play") and not Args.has("stroll"):
		for one: Array in HeroBot.CAST.get(Args.get_value("cast", who), []):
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
	if player == null:
		super(event)


func _physics_process(delta: float) -> void:
	if player != null and _hold == 0 and not Args.has("stand"):
		var b := player.think(sim)
		if Args.has("log") and (sim.t % 20 == 0 or not (b["cmds"] as Array).is_empty()):
			print("F%d L%d step=%d act=%s/%d hp=%.0f st=%.0f foes=%s cmds=%s %s" % [Engine.get_process_frames(), sim.t, player.step, sim.action, sim.action_t, sim.hp, sim.stamina, sim.around(sim.pos, 14.0).map(func(f: HordeSim.Foe) -> String: return "%s %.0f d%.1f" % [f.kind, f.hp, f.pos.distance_to(sim.pos)]), b["cmds"], "tolls=%d hang=%d x=%.2f" % [sim.tolls, sim.hang, sim.across()] if sim is TollSim else "back=%d" % sim.on_back() if sim is TraitorSim else "down=%s" % sim.down if sim is GraveSim else ""])
		var stick: Vector2 = b["stick"]
		Replay.inject({"move": [stick.x, stick.y], "pressed": [], "held": [], "cmds": b["cmds"]})
	if Args.has("stroll") and _hold == 0:
		var pace := 0.0
		for one: String in Args.get_value("stroll").split(","):
			if sim.t >= int(one.get_slice(":", 0)):
				pace = float(one.get_slice(":", 1))
		var way := (_way * pace).rotated(Vector3.UP, -deg_to_rad(sim.yaw))
		Replay.inject({"move": [way.x, way.z], "pressed": [], "held": [], "cmds": []})
	if int(Args.get_value("die", "-1")) == sim.t and sim.phase == "run":  # --die=60: how it ends
		sim.hp = 1.0
		sim.iframes = 0
		sim._hurt(50.0, sim.pos + sim.facing, "demo")
	super(delta)


func _process(delta: float) -> void:
	if Args.has("orbit"):
		sim.yaw += float(Args.get_value("orbit")) * delta
		_yaw = sim.yaw
	super(delta)
	if Args.has("near") and sim.turn_t == 0:
		var heart := view.hero_at(Engine.get_physics_interpolation_fraction() if _hold == 0 else 1.0) + Vector3.UP * 1.25
		cam.global_position = heart + cam.global_basis.z * float(Args.get_value("near"))
