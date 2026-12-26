extends Node3D
## Horde Lab: a separate experiment next to the Combat Lab (Keanu, 2026-12-26). One night in a dead parish: a camera
## behind Seris, automatic attacks, growing hordes, a choice at every level, an ultimate and a permanent skill tree.
## godot --path game res://scenes/horde_lab.tscn
##   -- --seed=7            the same night every time      -- --tree=reaper|toller|debtor   the whole branch, not saved
##   -- --bot               plays itself (balance, video)  -- --from=120                     skips ahead (seconds, bot plays)
##   -- --charged           with --from: starts with the ultimate ready
## Everything that changes the night goes through Replay as commands, so --record and --replay work as in the other scenes.

const DISTANCE: float = 9.4
const FOV: float = 54.0

var sim: HordeSim
var view: HordeView
var hud: HordeHud
var tree: HordeTree = HordeTree.new()
var cam: Camera3D
var bot: HordeBot
var _yaw: float = 0.0
var _pitch: float = -18.0
var _hold: int = 0
var _late: Array = []          # commands that arrived while the world held its breath
var _paused: bool = false
var _temporary: bool = false   # a tree given on the command line is not written to the save
var _cam_far: float = DISTANCE
var _over_wait: float = 0.0


func _ready() -> void:
	add_to_group("state_dump")
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
	get_viewport().size_changed.connect(_match_pixels)
	_match_pixels()
	CameraRig.pitch_deg = _pitch
	cam = Camera3D.new()
	cam.fov = FOV
	cam.near = 0.2
	cam.far = 220.0
	add_child(cam)
	cam.make_current()
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = HordeHud.new()
	hud.tree = tree
	layer.add_child(hud)
	hud.visible = not Args.has("clean")
	hud.picked.connect(func(n: int) -> void: Replay.push_command({"do": "pick", "n": n}))
	hud.reroll_wanted.connect(func() -> void: Replay.push_command({"do": "reroll"}))
	hud.node_wanted.connect(_buy)
	hud.refund_wanted.connect(_refund)
	hud.begin_wanted.connect(_enter)
	hud.resume_wanted.connect(func() -> void: Replay.push_command({"do": "pause"}))
	if Args.has("tree"):
		_temporary = true
		for b: Dictionary in tree.data["branches"]:
			if b["id"] == Args.get_value("tree"):
				for n: Dictionary in b["nodes"]:
					tree.owned.append(n["id"])
	elif Replay.mode != Replay.Mode.PLAY and not Args.has("bot"):
		tree.load_save()
	var first := int(Args.get_value("seed", str(randi() % 100000 if Replay.mode != Replay.Mode.PLAY else 1)))
	_open(first, tree.owned)
	hud.screen = "tree"
	if Args.has("bot"):
		bot = HordeBot.new()
		bot.boss_after = float(Args.get_value("boss-after", "215"))
		if Args.has("from"):  # a look at a later moment: cannot be recorded, the skipped part is not input
			_skip_ahead(float(Args.get_value("from")))
			if Args.has("charged"):
				sim.gauge = 100.0
			hud.screen = "night"


func _match_pixels() -> void:
	var rows := float(get_viewport().get_visible_rect().size.y)
	var real := float(get_window().size.y) if get_window().size.y > 0 else rows
	get_viewport().scaling_3d_scale = clampf(HordeView.ROWS / real, 0.1, 1.0)


func _open(seed_value: int, owned: Array[String]) -> void:
	if view != null:
		view.queue_free()
	sim = HordeSim.new(seed_value, owned, tree)
	view = HordeView.new()
	add_child(view)
	view.setup(sim)
	hud.sim = sim
	hud.view = view
	_paused = false
	_hold = 0
	_over_wait = 0.0
	var to := sim.terrain.gate
	_yaw = rad_to_deg(atan2(-to.x, -to.z)) + 24.0
	sim.yaw = _yaw


## Bot only: plays the first minutes unseen, to look at a later moment.
func _skip_ahead(seconds: float) -> void:
	while sim.seconds() < seconds and sim.phase in ["run", "choice"]:
		var b := bot.think(sim)
		sim.step(b["stick"], b["cmds"])
		sim.events.clear()


# --- input ----------------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Replay.mode != Replay.Mode.PLAY:
		_yaw = wrapf(_yaw - event.relative.x * 0.16, -180.0, 180.0)
		_pitch = clampf(_pitch - event.relative.y * 0.10, -52.0, -8.0)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		Replay.push_command({"do": "ultimate"})
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match (event as InputEventKey).physical_keycode:
		KEY_SPACE:
			Replay.push_command({"do": "jump"})
		KEY_SHIFT:
			Replay.push_command({"do": "dash"})
		KEY_Q:
			Replay.push_command({"do": "ultimate"})
		KEY_E:
			Replay.push_command({"do": "use"})
		KEY_1, KEY_2, KEY_3:
			Replay.push_command({"do": "pick", "n": (event as InputEventKey).physical_keycode - KEY_1})
		KEY_R:
			Replay.push_command({"do": "reroll"})
		KEY_ESCAPE, KEY_TAB:
			if hud.screen in ["night", "paused"]:
				Replay.push_command({"do": "pause"})
		KEY_ENTER, KEY_KP_ENTER:
			_enter()


func _enter() -> void:
	if hud.screen == "tree":
		Replay.push_command({"do": "begin", "seed": int(Args.get_value("seed", str(randi() % 100000))), "tree": tree.owned.duplicate()})
	elif hud.screen == "over" and _over_wait > 0.6:
		hud.screen = "tree"


func _buy(id: String) -> void:
	if tree.buy(id) and not _temporary:
		tree.save()


func _refund() -> void:
	tree.refund()
	if not _temporary:
		tree.save()


# --- the night ------------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	if bot != null and hud.screen == "tree" and sim.t == 0:
		Replay.inject({"move": [0.0, 0.0], "pressed": [], "held": [], "cmds": [{"do": "begin", "seed": sim.rng.seed, "tree": tree.owned}]})
	elif bot != null and hud.screen == "night" and _hold == 0:
		var b := bot.think(sim)
		var stick: Vector2 = b["stick"]
		if sim.phase == "choice" and hud._open_t < 0.75:  # a moment to read the cards
			b["cmds"] = []
		Replay.inject({"move": [snappedf(stick.x, 0.001), snappedf(stick.y, 0.001)], "pressed": [], "held": [], "cmds": b["cmds"]})
	elif Replay.mode != Replay.Mode.PLAY and bot == null and hud.screen == "night" and (_yaw != sim.yaw or _pitch != sim.pitch):
		Replay.push_command({"look": [snappedf(_yaw, 0.01), snappedf(_pitch, 0.01)]})
	var cmds := Replay.commands()
	for c: Variant in cmds:
		if c is Dictionary and c.get("do", "") == "begin":
			var owned: Array[String] = []
			owned.assign(c["tree"])
			_open(int(c["seed"]), owned)
			hud.screen = "night"
			hud.say("Survive until you find the bell gate")
			return
		if c is Dictionary and c.get("do", "") == "pause" and hud.screen in ["night", "paused"]:
			_paused = not _paused
			hud.screen = "paused" if _paused else "night"
	if hud.screen != "night" or _paused:
		return
	if _hold > 0:
		_hold -= 1
		_late.append_array(cmds)
		return
	var all := _late + cmds
	_late = []
	sim.step(Replay.move_vector(), all)
	_hold = view.tell(sim.events)
	for e: Dictionary in sim.events:
		match e["e"]:
			"warden":
				hud.say("A Warden walks")
			"boss":
				hud.say("The Sexton wakes")
			"breath":
				hud.say("Last Breath")
			"dead", "won":
				_finish()
	sim.events.clear()


func _finish() -> void:
	hud.earned = tree.earned(sim)
	if Replay.mode != Replay.Mode.PLAY and bot == null:
		tree.embers += hud.earned
		tree.nights += 1
		if not _temporary:
			tree.save()
	get_tree().create_timer(1.1).timeout.connect(func() -> void: hud.screen = "over")


func _process(delta: float) -> void:
	var playing := hud.screen == "night" and sim.phase == "run"
	var want := Input.MOUSE_MODE_CAPTURED if playing and bot == null and Replay.mode != Replay.Mode.PLAY and not Args.has("capture-frames") else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != want and DisplayServer.get_name() != "headless":
		Input.mouse_mode = want
	if hud.screen == "over":
		_over_wait += delta
	var between := Engine.get_physics_interpolation_fraction() if playing and _hold == 0 else 1.0
	_aim(delta, between)
	view.draw(delta if hud.screen != "paused" and sim.phase != "choice" else 0.0, between, cam)


func _aim(delta: float, between: float) -> void:
	var yaw := _yaw if bot == null and Replay.mode != Replay.Mode.PLAY else sim.yaw
	var pitch := _pitch if bot == null and Replay.mode != Replay.Mode.PLAY else sim.pitch
	if hud.screen == "tree" and bot == null:
		_yaw = wrapf(_yaw + delta * 2.0, -180.0, 180.0)
	var turn := Basis.from_euler(Vector3(deg_to_rad(pitch), deg_to_rad(yaw), 0))
	var heart := view.hero_at(between) + Vector3.UP * 1.75
	var far := DISTANCE * (0.86 if sim.busy() else 1.12 if sim.boss != null and not sim.boss.dead else 1.0)
	var reach := far
	for i: int in range(1, 13):  # comes closer rather than go through a hill or a wall
		var p := heart + turn.z * far * i / 12.0
		if p.y < sim.terrain.floor_at(p, 99.0, 0.0) + 0.45:
			reach = maxf(2.6, far * (i - 1) / 12.0)
			break
	_cam_far = lerpf(_cam_far, reach, minf(1.0, delta * (14.0 if reach < _cam_far else 3.5)))
	heart.y -= 0.95 * (1.0 - clampf((_cam_far - 2.6) / (DISTANCE * 0.8 - 2.6), 0.0, 1.0))  # up close, look at her and not over her head
	var s := view.shake * view.shake * 0.32
	var ms := Time.get_ticks_msec() * 0.001 if not Args.has("capture-frames") else Replay.frame / 60.0
	cam.global_transform = Transform3D(turn, heart + turn.z * _cam_far + turn.x * sin(ms * 71.0) * s + turn.y * sin(ms * 83.0 + 1.0) * s)


func get_state_string() -> String:
	return sim.state_string()
