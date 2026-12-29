extends Node3D
## The Vale: a small open region to test exploration and blows thrown by hand (Keanu, 2026-12-26). Next to the Horde Lab,
## which stays as it was. godot --path game res://scenes/vale.tscn
##   -- --fresh             ignores the saved world          -- --tree=hunter|wolf|curse   the whole path, not saved; --embers=500 --page=iron_verdict   the page at a bell
##   -- --bot               plays itself, saves nothing      -- --route=chapel,graves,keep    where the bot goes
##   -- --from=90           skips ahead (seconds, bot plays) -- --at=orchard                  starts at that place, saves nothing
##   -- --hour=night        day, dusk, last_light, night or dawn
##   -- --rush=25           the hours fly by and nobody attacks (for films)
##   -- --careless          the bot dies once, then goes back for what it dropped
##   -- --before=5          seconds left before the next nightfall or dawn
##   -- --arts=all   every art known in full, three worn in each body: keys 1, 2, 3
##   -- --do=60:light,85:third   what he does by himself, and at which tick
##   -- --stand=0,-84,0    where he stands and looks        -- --push=0:1                    the stick held that way
##   -- --colliders (or F3)   shows what is solid            -- --wall-log                    prints whoever stands in stone
##   -- --anatomy (or F4)     shows bones, joints, volumes and what is inside what   -- --anatomy-log=/abs/file.txt   writes that down
##   -- --crowd=husk:5,cur:2   only these, round him, and awake
##   -- --yard=stairs       the test yard: one of every wall, step and gap; names in YardTerrain
##   -- --alone             nobody else in the Vale
##   -- --bench=C:/fluid.txt   measures frames a second in ten cases, writes them there and closes (ValeBench)
##   -- --mask=him|foes     draws only those, on green: for measuring how well they stand out (tools/vale/contrast.py)
##   -- --plain             the motion alone, without effects (for films)
##   -- --life=1            how much of it he has left
##   -- --charged           ultimate ready                   -- --dropped                     a pile waits a few steps ahead
## Everything that changes the world goes through Replay as commands, so --record and --replay work as elsewhere.

const SAVE: String = "user://vale_world.json"
const SEED: int = 5

var _plain: bool = Args.has("plain")
var sim: ValeSim
var view: ValeView
var hud: ValeHud
var cam: ValeEye
var sound: ValeSound
var bot: ValeBot
var walls: WallSight
var bones: AnatomySight = AnatomySight.new()
var _yaw: float = 0.0
var _pitch: float = -16.0
var _hold: int = 0
var _late: Array = []
var _rush: int = int(Args.get_value("rush", "0"))  # films only: extra ticks of the clock per tick
var _taught: Dictionary = {}   # which body's buttons have been told
var turn_far: float = 3.3      # how close the camera comes to see him change
var turn_side: float = 0.62    # and how far round from his face it stands
var _leaves: float = INF       # the tick of the change at which the camera goes back behind him
var _front: float = 0.0        # the side it chose to stand on: kept to the end
var _room: float = 0.0         # and how far off
var _after: Array[Callable] = []   # what is said once the change is over
var _rounds: String = "?"   # ValeBench: who comes again when they are down
var ruled: int = 0          # ValeBench: microseconds the rules have taken
var worked: int = 0         # and all of this node's work: rules, camera, bodies, effects, sound
var heard: int = 0         # of it, starting sounds
var told: Array[String] = []   # and what has happened since it last looked
var _start: Vector3            # where this world began
var _keeps: bool = true   # write the world to disk


func _ready() -> void:
	add_to_group("state_dump")
	if Args.has("salt"):
		ValeBench.salt(int(Args.get_value("salt")))
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
	get_viewport().size_changed.connect(_match_pixels)
	_match_pixels()
	CameraRig.pitch_deg = _pitch
	cam = ValeEye.new()
	add_child(cam)
	cam.make_current()
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = ValeHud.new()
	layer.add_child(hud)
	hud.visible = not Args.has("clean")
	hud.node_wanted.connect(func(id: String) -> void: Replay.push_command({"do": "buy", "id": id}))
	hud.art_wanted.connect(func(c: Dictionary) -> void: Replay.push_command(c))
	hud.refund_wanted.connect(func() -> void: Replay.push_command({"do": "refund"}))
	hud.leave_wanted.connect(func() -> void: Replay.push_command({"do": "leave"}))
	hud.wait_wanted.connect(func() -> void: Replay.push_command({"do": "wait"}))
	hud.travel_wanted.connect(func(n: int) -> void: Replay.push_command({"do": "travel", "bell": n}))
	hud.resume_wanted.connect(func() -> void: hud.screen = "play")
	hud.restart_wanted.connect(_begin_again)
	Comfort.recall()
	sound = ValeSound.new()
	add_child(sound)
	walls = WallSight.new()
	add_child(walls)
	add_child(bones)
	walls.visible = Args.has("colliders")
	walls.fight = Args.get_value("colliders") == "fight"
	hud.sound = sound
	_keeps = Replay.mode == Replay.Mode.LIVE and not ["bot", "bench", "yard", "stand", "crowd", "at", "tree", "do", "before", "life", "capture-frames", "arts", "mask", "embers", "page"].any(func(a: String) -> bool: return Args.has(a))
	_open(_keeps and not Args.has("fresh"))
	if Args.has("bench"):
		var bench := ValeBench.new()
		bench.lab = self
		add_child(bench)


func _match_pixels() -> void:
	var rows := float(get_viewport().get_visible_rect().size.y)
	var real := float(get_window().size.y) if get_window().size.y > 0 else rows
	get_viewport().scaling_3d_scale = clampf(float(Args.get_value("rows", str(HordeView.ROWS))) / real, 0.1, 2.0 if Args.has("rows") else 1.0)


func _open(from_save: bool) -> void:
	if view != null:
		view.queue_free()
	sim = YardSim.new(SEED) if Args.has("yard") else ArtsSim.new(int(Args.get_value("seed", str(SEED))))
	if from_save and FileAccess.file_exists(SAVE):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if d is Dictionary:
			sim.recall(d)
	if Args.has("arts") or Args.has("bench"):   # --arts=all, or --arts=headsmans_reap,guard_piercer: known in full and worn in that order, to try them out
		var kit := (sim as ArtsSim).kit
		var named := Args.get_value("arts", "all").split(",", false)
		for one: Art in kit.book.learnt():
			if named.is_empty() or named[0] == "all":
				kit.grant(one.id)
		for id: String in named:
			kit.grant(StringName(id))
	if Args.has("tree") and sim is ArtsSim:
		for one: Art in ArtBook.open().learnt(ValeBot.PATHS.find(Args.get_value("tree"))):
			(sim as ArtsSim).kit.grant(one.id)
	if Args.has("embers"):   # to try the page at a bell
		sim.tree.embers = int(Args.get_value("embers"))
	if Args.has("at"):
		var p := sim.vale().place(Args.get_value("at"))
		var away := (-(p["at"] as Vector2)).normalized() if (p["at"] as Vector2).length() > 1.0 else Vector2(0, 1)
		var at: Vector2 = p["at"] + away * (float(p["r"]) + 3.0)
		sim.pos = sim.terrain.grounded(Vector3(at.x, 0, at.y))
		sim.prev = sim.pos
		if p["id"] == "keep":  # its door looks south
			sim.pos = sim.terrain.grounded(Vector3(p["at"].x + 1.0, 0, p["at"].y + 27.0))
			sim.prev = sim.pos
			away = Vector2(0, 1)
		sim.yaw = rad_to_deg(atan2(away.x, away.y))
		sim.facing = Vector3(-away.x, 0, -away.y)
	if sim is YardSim:
		var station := Args.get_value("yard")
		(sim as YardSim).stand(station if YardTerrain.STATIONS.has(station) else "thick wall", false)
	if Args.has("stand"):   # x,z,yaw
		var o := Args.get_value("stand").split_floats(",")
		sim.pos = sim.terrain.grounded(Vector3(o[0], 0, o[1]))
		sim.prev = sim.pos
		sim.yaw = o[2]
		sim.facing = Vector3(0, 0, -1).rotated(Vector3.UP, deg_to_rad(o[2]))
	if Args.has("old-minds"):   # to compare
		sim.minds = null
	if Args.has("alone") or Args.has("crowd"):
		sim.foes.clear()
	if Args.has("crowd"):
		_crowd(Args.get_value("crowd"))
	if Args.has("hour"):
		sim.set_hour(Args.get_value("hour"))
	if Args.has("before"):
		sim.clock += int((sim.until_turn() - float(Args.get_value("before"))) * 60.0)
	if _rush > 0:
		sim.foes.clear()
	if Args.has("dropped"):
		var ahead := Vector3(0, 0, -5.5).rotated(Vector3.UP, deg_to_rad(sim.yaw - 14.0))
		sim.pile = {"pos": sim.terrain.grounded(sim.pos + ahead), "embers": 47, "relics": []}
	_start = sim.pos
	if Args.has("bot") or Args.has("bench"):
		bot = ValeBot.new()
		bot.branch = maxi(0, ValeBot.PATHS.find(Args.get_value("tree", "hunter")))
		if Args.has("route"):
			bot.route.assign(Args.get_value("route").split(","))
		bot.careless = Args.has("careless")
		bot.face(sim.yaw)
		while sim.seconds() < float(Args.get_value("from", "0")):
			var b := bot.think(sim)
			sim.step(b["stick"], b["cmds"])
			sim.events.clear()
	if Args.has("life"):
		sim.hp = float(Args.get_value("life"))
	if Args.has("charged"):
		sim.gauge = 100.0
	view = BenchView.new("reeve") if Args.has("bench") else ArtsView.new("reeve")
	add_child(view)
	view.setup(sim)
	sound.open(sim, (view.ground as ValeSet).hearth())
	hud.sim = sim
	hud.view = view
	hud.tree = sim.tree
	if Args.has("at"):
		hud._help_t = 0.0
	hud.screen = "play"
	if hud.page == null and Args.get_value("warm") != "no":
		hud.page = ArtPage.new(hud)
		hud.page.prepare()
	if Args.has("page"):   # --page=iron_verdict: the bell's page, open at that art
		sim.phase = "rest"
		hud.screen = "rest"
		hud.page = ArtPage.new(hud)
		hud.page.chosen = StringName(Args.get_value("page", "headsmans_reap"))
		hud.page._by_keys = true
	_hold = 0
	_late = []
	_yaw = sim.yaw
	if not Args.has("bot") and not Args.has("at") and not Args.has("stand"):
		hud.say(sim.vale().place(sim.here_name)["name"])
		hud.note("Two Wardens must fall before the bell gate opens" if not sim.gate_open() else "The bell gate can be opened", "Go where you like")


## One of the cases ValeBench measures: a new world each time, so that the same fight can be had twice, with effects and
## without. He is whole, the hour is set, and whoever falls is replaced. With `route` he starts
## where a new world does and takes the roads to those places.
func bench_case(hour: String, who: String, route: PackedStringArray) -> void:
	if _rounds != "?":
		_open(false)
	_rounds = who
	if not route.is_empty():
		bot.route.assign(route)
		sim.pos = _start
		sim.prev = _start
	sim.set_hour(hour)
	if sim is ReeveSim:
		(sim as ReeveSim).become(hour == "night")
	if who != "":
		sim.pos = sim.terrain.grounded(Vector3(0, 0, 66))
		sim.prev = sim.pos
		sim.foes.clear()


## Whoever has fallen is replaced at once, so a fight against ten is one all the way.
func _refill() -> void:
	var missing: Array[String] = []
	for one: String in _rounds.split(",", false):
		var kind := one.get_slice(":", 0)
		var up := sim.foes.filter(func(f: HordeSim.Foe) -> bool: return f.kind == kind and not f.dead).size()
		if up < int(one.get_slice(":", 1)):
			missing.append("%s:%d" % [kind, int(one.get_slice(":", 1)) - up])
	if not missing.is_empty():
		_crowd(",".join(missing))


## Only these stand round him, and they have seen him.
func _crowd(who: String) -> void:
	var kinds: Array[String] = []
	for one: String in who.split(","):
		for i: int in int(one.get_slice(":", 1)):
			kinds.append(one.get_slice(":", 0))
	for i: int in kinds.size():
		var a := TAU * i / kinds.size() + 0.4
		var f := sim.spawn(kinds[i], sim._open_ground(sim.pos + Vector3(sin(a), 0, cos(a)) * (6.0 + i % 3))) as ValeSim.Dead
		f.state = "hunt"
		f.wait = 40 + 25 * i


func _begin_again() -> void:
	if FileAccess.file_exists(SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	_open(false)
	_save()


func _save() -> void:
	if not _keeps:
		return
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(sim.keep()))


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and sim != null:
		_save()


# --- input ----------------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if Replay.mode == Replay.Mode.PLAY or bot != null:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and sim.lock == null:
		_yaw = wrapf(_yaw - event.relative.x * 0.16, -180.0, 180.0)
		_pitch = clampf(_pitch - event.relative.y * 0.10, -52.0, 4.0)
	if hud.screen == "play" and event is InputEventMouseButton and event.pressed:
		var what: String = {MOUSE_BUTTON_LEFT: "light", MOUSE_BUTTON_RIGHT: "heavy", MOUSE_BUTTON_MIDDLE: "lock", MOUSE_BUTTON_XBUTTON1: "guard", MOUSE_BUTTON_XBUTTON2: "guard"}.get((event as InputEventMouseButton).button_index, "")
		if what != "":
			Replay.push_command({"do": what})
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var key := (event as InputEventKey).physical_keycode
	if key == KEY_ESCAPE:
		match hud.screen:
			"play":
				hud.screen = "paused"
			"rest":
				Replay.push_command({"do": "leave"})
			_:
				hud.screen = "play"
	elif key == KEY_F3:
		walls.turn_over()
	elif key == KEY_F4:
		bones.turn_over()
	elif key == KEY_M and hud.screen in ["play", "map"]:
		hud.screen = "map" if hud.screen == "play" else "play"
	elif key == KEY_E and hud.screen == "rest":
		Replay.push_command({"do": "leave"})
	elif hud.screen == "play":
		var what: String = {KEY_SPACE: "jump", KEY_SHIFT: "dash", KEY_Q: "ultimate", KEY_E: "use", KEY_F: "third", KEY_R: "heal", KEY_TAB: "lock", KEY_1: "art1", KEY_2: "art2", KEY_3: "art3", KEY_C: "change", KEY_CTRL: "guard"}.get(key, "")
		if what != "":
			Replay.push_command({"do": what})


## What the anatomy system sees of the body that was just drawn (AnatomySight).
func _look_inside() -> void:
	var shown := view as HeroView
	if shown != null and sim.t != 0:
		bones.look(shown.rig, shown._move_now(), int(shown._move_tick()), sim.t)


# --- the world ------------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	if bot != null and _hold == 0:
		var b := bot.think(sim)
		var stick: Vector2 = b["stick"]
		Replay.inject({"move": [stick.x, stick.y], "pressed": [], "held": [], "cmds": b["cmds"]})
	elif bot == null and Replay.mode != Replay.Mode.PLAY and hud.screen in ["play", "rest"]:
		_follow_lock()
		if sim is ArtsSim and not Args.has("do") and (sim as ArtsSim).guard.held != (_guards() and not (sim as ArtsSim).beast):
			Replay.push_command({"do": "unguard"} if (sim as ArtsSim).guard.held else {"do": "guard", "late": true})
		if _yaw != sim.yaw or _pitch != sim.pitch:
			Replay.push_command({"look": [snappedf(_yaw, 0.01), snappedf(_pitch, 0.01)]})
	if (Args.has("do") or Args.has("push")) and _hold == 0:  # --do=60:light,85:light,120:heavy   what he does by himself, and when
		var now: Array = []
		for one: String in Args.get_value("do", "").split(",", false):
			if int(one.get_slice(":", 0)) == sim.t:
				now.append({"do": one.get_slice(":", 1)})
		if not now.is_empty() or Args.has("push"):
			var way := Args.get_value("push", "0:0").split_floats(":")
			Replay.inject({"move": [way[0], way[1]], "pressed": [], "held": [], "cmds": now})
	var cmds := Replay.commands()
	if hud.screen in ["paused", "map"]:
		return
	if _hold > 0:
		_hold -= 1
		_late.append_array(cmds)
		return
	if Args.has("bench"):
		sim.hp = 100.0
		if _rounds != "?":
			_refill()
	for i: int in _rush:
		sim._pass_time()
	var from := Time.get_ticks_usec()
	sim.step(Replay.move_vector(), _late + cmds)
	ruled += Time.get_ticks_usec() - from
	worked += Time.get_ticks_usec() - from
	_late = []
	if Args.has("wall-log"):
		walls.watch(sim)
	from = Time.get_ticks_usec()
	_hold = view.tell(sim.events)
	worked += Time.get_ticks_usec() - from
	from = Time.get_ticks_usec()
	sound.tell(sim.events)
	sound.tell(view.rung)
	view.rung.clear()
	sound.watch()
	worked += Time.get_ticks_usec() - from
	heard += Time.get_ticks_usec() - from
	for e: Dictionary in sim.events:
		_say(e)
		if Args.has("bench"):
			told.append(e["e"])
	sim.events.clear()
	if hud.screen == "rest" and sim.phase != "rest":
		hud.screen = "play"
		_save()


## Whether a guard button is down now. Asked every tick, so that letting go while the game is paused is not missed.
func _guards() -> bool:
	return Input.is_physical_key_pressed(KEY_CTRL) or Input.is_mouse_button_pressed(MOUSE_BUTTON_XBUTTON1) or Input.is_mouse_button_pressed(MOUSE_BUTTON_XBUTTON2)


func _follow_lock() -> void:
	if sim.lock == null:
		return
	var d := sim.lock.pos - sim.pos
	var to := rad_to_deg(atan2(-d.x, -d.z))
	_yaw = wrapf(_yaw + wrapf(to - _yaw, -180.0, 180.0) * 0.12, -180.0, 180.0)
	_pitch = lerpf(_pitch, clampf(-14.0 - 10.0 / maxf(1.5, d.length()) * 2.0, -30.0, -12.0), 0.06)


func _say(e: Dictionary) -> void:
	match e["e"]:
		"place":
			hud.say(e["name"])
			if e["first"]:
				hud.note("+%d embers" % int(sim.rules["found_embers"]), "A new place")
		"bell":
			hud.screen = "rest"
			_save()
		"relic":
			hud.note(e["relic"]["name"], "%s.   Ring a bell to bind it: until then it falls with you" % e["relic"]["text"], 5.0)
			_save()
		"warden_down":
			hud.say("A Warden falls")
			hud.note("The bell gate can be opened" if e["left"] <= 0 else "One more, and the bell gate opens")
			_save()
		"sealed":
			hud.note("The gate does not move", "Wardens still to fall: %d" % e["left"])
		"no_rest":
			hud.note("The dead are too close")
		"boss":
			hud.say("The Sexton wakes")
		"won":
			hud.say("The bell falls silent")
			hud.note("The Sexton is in his own grave", "The Vale stays open to you", 7.0)
			_save()
		"dusk":
			hud.note("The light is failing", "Night comes to the Vale", 5.0)
		"nightfall":
			_after.append(func() -> void:
				hud.say("Night")
				hud.note("The dead see further in the dark", "Their embers burn brighter"))
			_save()
		"cramped":
			_after.append(func() -> void: hud.note("No room for the wolf here", "It waits for open ground", 4.0))   # after what nightfall says, or it is never read
		"dawn":
			_after.append(func() -> void: hud.say("A grey morning"))
			_save()
		"howled":
			if not _taught.has("beast"):
				_taught["beast"] = true
				_after.append(func() -> void: hud.note("Hunt, or it eats you", "Left click  the fork, or claws at a run     Right click  split the ground, or leap     F  roll round the fork", 8.0))
		"pointed", "shafted":
			if not _taught.has("man"):
				_taught["man"] = true
				hud.note("The points draw blood, and the blood stirs the Hound", "Keep them at the end of the fork     F  the chain: haul one in, and all that has stirred bursts out", 6.0)
		"breath":
			hud.say("Last Breath")
		"dropped", "woke":
			_save()
		"pile_lost":
			hud.note("What you left behind is gone")
		"recovered":
			var more := "" if e["relics"] == 0 else "  and %d relic%s" % [e["relics"], "" if e["relics"] == 1 else "s"]
			hud.note("Taken back:  %d embers%s" % [e["embers"], more])
			_save()


func _process(delta: float) -> void:
	var from := Time.get_ticks_usec()
	_picture(delta)
	worked += Time.get_ticks_usec() - from


func _picture(delta: float) -> void:
	var playing := hud.screen == "play"
	var want := Input.MOUSE_MODE_CAPTURED if playing and bot == null and Replay.mode != Replay.Mode.PLAY and not Args.has("capture-frames") else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != want and DisplayServer.get_name() != "headless":
		Input.mouse_mode = want
	var between := Engine.get_physics_interpolation_fraction() if playing and _hold == 0 and sim.phase == "run" else 1.0
	var by_hand := bot == null and Replay.mode != Replay.Mode.PLAY
	var far := ChaseEye.DISTANCE * ((view as ArtsView).leans_in() if view is ArtsView else 1.0) * (0.74 if sim.busy() else 1.3 if sim.boss != null and not sim.boss.dead else _crowded())
	cam.see(delta, (view as ArtsView).looks_at(between) if view is ArtsView else view.hero_at(between), _yaw if by_hand else sim.yaw, _pitch if by_hand else sim.pitch, far, sim.vale(), view.shake, view.shake_way)
	if sim.turn_t == 0:
		_leaves = INF
		_front = 0.0
		_room = 0.0
		if sim.phase == "run":
			for said: Callable in _after:
				said.call()
			_after.clear()
	else:
		_look_at_the_change(view.hero_at(between) + Vector3.UP * 1.25)
	sound.follow(delta, view.hero_at(between), cam, hud.screen in ["paused", "rest", "map"])
	walls.draw(sim)
	view.draw(delta if playing or hud.screen == "rest" else 0.0, between, cam)
	if _plain:
		(view as ArtsView).motion_only()
	_look_inside()
	if Args.has("mask"):
		view.only_bodies(cam, Args.get_value("mask") == "him")


## Close behind him when he is alone or against one or two; a step back for every one of them past the second.
func _crowded() -> float:
	var many := 0
	for f: HordeSim.Foe in sim.around(sim.pos, 9.0):
		if (f as ValeSim.Dead).state not in ["idle", "home"]:
			many += 1
	return 0.84 + 0.31 * clampf((many - 2) / 7.0, 0.0, 1.0)


## While his hands are not his own the camera goes round to his face, on the side the light is, and is back before he runs.
func _look_at_the_change(heart: Vector3) -> void:
	var at := sim.turn_len - sim.turn_t
	var late: bool = BodyChange.refined and (sim as WerewolfSim).wants_beast()   # that one ends with the wolf lifting its head
	var leave: float = (sim as WerewolfSim).howl + (48.0 if late else 26.0)
	if late and Replay.move_vector().length() > 0.2:   # he wants to go: the camera does not keep him
		_leaves = minf(_leaves, maxf(at, (sim as WerewolfSim).howl + 26.0))
	leave = minf(leave, _leaves)
	var k := smoothstep(2.0, 20.0, at) * (1.0 - smoothstep(leave, minf(leave + (24.0 if late else 22.0), sim.turn_len - 1.0), at))
	var front := atan2(sim.facing.x, sim.facing.z)
	var light := deg_to_rad(207.0)
	if _front == 0.0:   # chosen once: the side the light is on, else wherever there is room to stand
		var near := turn_side if absf(angle_difference(front + turn_side, light)) < absf(angle_difference(front - turn_side, light)) else -turn_side
		for side: float in [near, -near, near * 0.3, -near * 0.3, near * 2.0, -near * 2.0]:
			var room := ValeEye.room(sim.vale(), heart, Vector3(sin(front + side), 0, cos(front + side)), turn_far)
			if room > _room + 0.05:
				_front = side
				_room = room
			if room >= turn_far:
				break
	if _room < 1.7:
		return
	var from := cam.global_basis.get_euler()
	var far := cam.global_position.distance_to(heart)
	var turn := Basis.from_euler(Vector3(lerpf(from.x, deg_to_rad(-3.0), k), from.y + angle_difference(from.y, front + _front) * k, 0))
	cam.global_basis = turn
	cam.global_position = heart + Vector3.DOWN * 0.15 * k + turn.z * lerpf(far, minf(turn_far, _room), k)
	cam.global_position.y = maxf(cam.global_position.y, sim.terrain.height(cam.global_position.x, cam.global_position.z) + 0.35)


func get_state_string() -> String:
	return sim.state_string()
