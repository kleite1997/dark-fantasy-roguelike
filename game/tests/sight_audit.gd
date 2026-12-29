extends Node
## How much of him can really be seen, counted in the picture: he is painted one flat colour and drawn twice, once with the
## world round him and once alone. What stone, hills or the dead cover, dithered or not, is missing from the first.
## Needs a picture, so not --headless:
##   godot --path game res://tests/sight_audit.tscn --rendering-method forward_plus --resolution 640x360 --fixed-fps 60 -- --clean --capture-frames=99999999 --part=fights   (that number: or the game fights for the mouse, 0.1 s a tick)
##   the same with --yard --part=yard, or --yard --part=change; --only=gap,closet; --shots=DIR keeps the pictures where little of him shows
## Prints for each case: the share seen (middle, and the worst tenth), how often under a third of him shows, how tall he
## is in the picture.

const TIGHT: Array[String] = ["thick wall", "inner corner", "passage", "narrow passage", "door", "row of pillars", "closet", "post by a wall", "wedge", "gap"]
const FIGHTS: Array[Array] = [["chapel", Vector3(2, 0, 3)], ["keep", Vector3(62, 0, -52)], ["graves", Vector3(30, 0, 18)]]
const CROWDS: Array[String] = ["husk:1", "husk:2,cur:1", "husk:3,cur:1,warden:1", "husk:6,cur:3,bearer:1"]

var lab: Node
var shots: String = Args.get_value("shots", "")
var _flat: StandardMaterial3D
var _way: Vector2
var _asks: Array = []
var _bot: ValeBot
var _alone: Environment
var _sums: Dictionary = {}
var _only: PackedStringArray = Args.get_value("only", "").split(",", false)   # these stations, or crowds of this many


func _ready() -> void:
	RenderingServer.render_loop_enabled = false   # needs --fixed-fps; only the pictures that are counted are drawn
	process_physics_priority = -10
	_flat = StandardMaterial3D.new()
	_flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flat.albedo_color = Color(1, 0, 1)
	_flat.disable_fog = true
	_alone = Environment.new()
	_alone.background_mode = Environment.BG_COLOR
	_alone.background_color = Color.BLACK
	lab = load("res://scenes/vale.tscn").instantiate()
	add_child(lab)
	_run()


func _physics_process(_delta: float) -> void:
	if _bot != null:
		var b := _bot.think(lab.sim)
		var stick: Vector2 = b["stick"]
		Replay.inject({"move": [stick.x, stick.y], "pressed": [], "held": [], "cmds": b["cmds"]})
	else:
		Replay.inject({"move": [_way.x, _way.y], "pressed": [], "held": [], "cmds": _asks})
	_asks = []


func _run() -> void:
	for i: int in 5:
		await get_tree().process_frame
	lab.set_process(false)
	var part := Args.get_value("part", "")
	if part == "yard":
		await _yard()
	if part == "change":
		await _changes()
	if part == "fights":
		await _fights()
	_tell()
	get_tree().quit()


func _yard() -> void:
	var sim: YardSim = lab.sim
	for move: String in ["run", "charge"]:
		for station: String in TIGHT if _only.is_empty() else Array(_only):
			for night: bool in [false, true]:
				for turn: float in [0.0, PI * 0.5, PI]:
					_put(sim, station, night, turn)
					_way = Vector2(0, 1)
					for t: int in 96:
						sim.hp = 100.0
						sim.stamina = 100.0
						var hour := sim.clock
						if move == "charge" and t in [24, 60]:
							_asks = [{"do": "third" if night else "heavy"}]
						await _tick(t)
						sim.clock = hour
						if t in [35, 65, 95]:
							_look("%s: %s" % [move, station], "%s_%s_%s_%d_%d" % [move, station, "wolf" if night else "man", roundi(turn * 10), t])


func _changes() -> void:
	var sim: YardSim = lab.sim
	for station: String in TIGHT if _only.is_empty() else Array(_only):
		for turn: float in [0.0, PI * 0.5, PI]:
			_put(sim, station, false, turn)
			_way = Vector2(0, 1)
			for t: int in 40:
				await get_tree().physics_frame
			_way = Vector2.ZERO
			sim.clock = sim._ends()[1] - 2
			for t: int in 150:
				await _tick(t)
				if t % 24 == 23:
					_look("change: " + station, "change_%s_%d_%d" % [station, roundi(turn * 10), t])


## One tick of the rules; the picture's side is moved every third, in one longer step (bodies made anew without being drawn
## pile up and cost 0.1 s each). Whoever looks does it at t % 3 == 2.
func _tick(t: int) -> void:
	await get_tree().physics_frame
	if t % 3 == 2:
		lab._process(0.05)


func _put(sim: YardSim, station: String, night: bool, turn: float) -> void:
	sim.foes.clear()
	sim.stand(station, night, turn)
	if turn != 0.0:   # from the other sides too: he starts in the middle of it
		sim.pos = sim._open_ground(sim.pos + Vector3(0, 0, -(YardTerrain.START if station != "closet" else 0.9)))
		sim.prev = sim.pos
	lab.cam._heart = Vector3.INF
	lab._yaw = sim.yaw


func _fights() -> void:
	var sim: ArtsSim = lab.sim
	for who: String in CROWDS if _only.is_empty() else [CROWDS[int(_only[0])]]:
		for spot: Array in FIGHTS:
			for hour: String in ["day", "night"]:
				sim.foes.clear()
				sim._fill()
				sim.set_hour(hour)
				sim.become(hour == "night")
				sim.pos = sim.terrain.grounded(spot[1])
				sim.prev = sim.pos
				lab.cam._heart = Vector3.INF
				lab._crowd(who)
				_bot = ValeBot.new()
				for t: int in 420:
					sim.hp = 100.0
					await _tick(t)
					if t % 21 == 20:
						_look("fight " + who, "fight_%s_%s_%s_%d" % [spot[0], who.replace(":", ""), hour, t])
				_bot = null


func _look(what: String, name_: String) -> void:
	for node: Node in lab.view.find_children("*", "GeometryInstance3D", true, false):
		var g := node as GeometryInstance3D
		var mat := g.material_override as ShaderMaterial
		if mat != null and mat.shader != null and mat.shader.resource_path.get_file().get_basename() in ["vale_hero", "vale_plate", "vale_cloth"]:
			g.material_override = _flat
			g.layers |= 1 << 11
	var cam: Camera3D = lab.cam
	RenderingServer.force_draw(false)
	var whole := get_viewport().get_texture().get_image()
	var mask := cam.cull_mask
	var air := cam.environment
	cam.cull_mask = 1 << 11
	cam.environment = _alone
	RenderingServer.force_draw(false)
	var him := get_viewport().get_texture().get_image()
	cam.cull_mask = mask
	cam.environment = air
	whole.convert(Image.FORMAT_RGB8)
	him.convert(Image.FORMAT_RGB8)
	var a := whole.get_data()
	var b := him.get_data()
	var wide := him.get_width()
	var all := 0
	var seen := 0
	var top := 9999
	var low := -1
	for y: int in range(0, him.get_height(), 3):   # an odd step: the pattern stone opens in repeats every even number of pixels
		for i: int in range(y * wide * 3, (y + 1) * wide * 3 - 2, 9):
			if b[i] > 90 and b[i] > b[i + 1] + 50:
				all += 1
				top = mini(top, y)
				low = maxi(low, y)
				if a[i] > a[i + 1] + 50 and a[i + 2] > a[i + 1] + 50:
					seen += 1
	var share := float(seen) / all if all > 0 else 0.0
	if not _sums.has(what):
		_sums[what] = []
	(_sums[what] as Array).append([share, float(low - top) / him.get_height() if all > 0 else 0.0])
	if shots != "" and share < 0.5:
		whole.save_png("%s/%s_%d.png" % [shots, name_.replace(" ", "-"), roundi(share * 100)])


func _tell() -> void:
	for what: String in _sums:
		var got: Array = (_sums[what] as Array).map(func(a: Array) -> float: return a[0])
		var tall: Array = (_sums[what] as Array).map(func(a: Array) -> float: return a[1])
		got.sort()
		tall.sort()
		print("%-24s seen %3.0f%%, worst tenth %3.0f%%, under a third in %2.0f%% of %d   tall %2.0f%% of the picture, least %2.0f%%" % [what, got[got.size() / 2] * 100.0, got[got.size() / 10] * 100.0,
			100.0 * got.filter(func(s: float) -> bool: return s < 0.34).size() / got.size(), got.size(), tall[tall.size() / 2] * 100.0, tall[0] * 100.0])
