class_name ArtMirror
extends SubViewport
## The move itself, small, while its page is open: the game's own bodies going through the game's own poses, alone in the dark.
## It shows how he moves and nothing else: no rules run here. Made the first time a page is opened, asleep when none is.

const SIZE: Vector2i = Vector2i(326, 188)
const RESTS: int = 34               # ticks he stands before he does it again
const EYE: Vector3 = Vector3(52, -8, 4.7)   # degrees round and down, metres

var _bodies: Array[HeroRig] = []     # the man, the wolf
var _cam: Camera3D = Camera3D.new()
var _floor: MeshInstance3D = MeshInstance3D.new()
var _shows: Array = []              # one after the other: [pose, the wolf?, the art it is of]
var _at: int = 0
var _t: int = 0
var _still: int = 0
var _pos: Vector3
var _look: Vector3
var _short: float = 0.0


func _init() -> void:
	size = SIZE
	own_world_3d = true
	transparent_bg = false
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST


func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.075, 0.062, 0.062)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.70, 0.66, 0.66)
	env.ambient_light_energy = 0.55
	var sky := WorldEnvironment.new()
	sky.environment = env
	add_child(sky)
	for spec: Array in [[Vector3(-38, 70, 0), Color(1.0, 0.90, 0.76), 1.5], [Vector3(-20, -130, 0), Color(0.80, 0.42, 0.38), 0.55]]:
		var lamp := DirectionalLight3D.new()
		lamp.rotation_degrees = spec[0]
		lamp.light_color = spec[1]
		lamp.light_energy = spec[2]
		lamp.shadow_enabled = spec[2] > 1.0
		add_child(lamp)
	var disc := CylinderMesh.new()
	disc.top_radius = 2.6
	disc.bottom_radius = 2.6
	disc.height = 0.04
	disc.radial_segments = 40
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.15, 0.125, 0.12)
	stone.roughness = 1.0
	_floor.mesh = disc
	_floor.material_override = stone
	add_child(_floor)
	for one: HeroRig in [HeroReeve.new(), ArtsWolf.new()]:
		add_child(one)
		ArtPoses.teach(one)
		one.visible = false
		_bodies.append(one)
	add_child(_cam)
	_cam.fov = 38
	_cam.make_current()


## `shows`: pose after pose, as the page says them (data/vale/tree_page.json). A pose is known by the art that has it.
func show_moves(poses: Array) -> void:
	_shows.clear()
	for p: Array in poses:
		for one: Art in ArtBook.open().arts.values():
			if String(one.pose) == p[0] and one.fits(p[1] == "wolf"):
				_shows.append([p[0], p[1] == "wolf", one])
				break
	_at = 0
	_t = 0
	_still = RESTS
	_pos = Vector3.ZERO
	_look = Vector3.ZERO


## Both bodies in the picture at once, only to have them ready.
func both(on: bool) -> void:
	for one: HeroRig in _bodies:
		one.visible = on
	_cam.position = Vector3(0, 1.2, 5.0)
	render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED


func sleep() -> void:
	render_target_update_mode = SubViewport.UPDATE_DISABLED


## As much time as went by, in the game's own ticks.
func play(delta: float) -> void:
	if _shows.is_empty():
		return
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_short = minf(_short + delta * 60.0, 6.0)
	while _short >= 1.0:
		_short -= 1.0
		_tick()


func _tick() -> void:
	var now: Array = _shows[_at]
	var one: Art = now[2]
	if _still > 0:
		_still -= 1
	else:
		_t += 1
		for s: ArtStep in one.steps:
			if _t >= s.first and _t <= s.last:
				_pos += Vector3.BACK * minf(s.metres, 2.2) / float(s.last - s.first + 1)
		var more := _at < _shows.size() - 1
		if _t >= (mini(one.frees, one.length) if more else one.length):
			_t = 0
			_at = _at + 1 if more else 0
			_still = 0 if more else RESTS
			now = _shows[_at]
			one = now[2]
	var wolf: bool = now[1]
	if one.becomes > 0 and _t >= one.becomes:
		wolf = not wolf
	var body := _bodies[1 if wolf else 0]
	var other := _bodies[0 if wolf else 1]
	var move: String = now[0] if _still == 0 else ""
	if body.visible == false:
		for i: int in 2:
			body.get("gait").feet[i].at = other.get("gait").feet[i].at if other.visible else _pos + Vector3(0.15 if i == 0 else -0.15, 0, 0)
	body.visible = true
	other.visible = false
	body.global_transform = Transform3D(Basis(), _pos)
	if body is HeroReeve:
		(body as HeroReeve).sheathed = false
	else:
		(body as WolfReeve).wary = 60
	var pose := body.moves.get(move) as ArtPose
	if pose != null:
		pose.stand(body.global_transform, _t, {"fl": body.get("gait").feet[0].at, "fr": body.get("gait").feet[1].at})
	body.tick(move, float(_t), 0.0, 0.0)
	_look = _look.lerp(_pos + Vector3(0, 0.98, 0.25), 0.10)
	_floor.position = Vector3(_look.x, -0.02, _look.z)
	var way := Basis.from_euler(Vector3(deg_to_rad(EYE.y), deg_to_rad(EYE.x), 0))
	_cam.global_transform = Transform3D(way, _look + way.z * EYE.z)
