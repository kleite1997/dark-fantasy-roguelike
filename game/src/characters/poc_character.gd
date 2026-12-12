class_name PocCharacter
extends CharacterBody3D
## Player-controlled (or scripted) character for the PoC: move, light attack, dodge, tactical move orders.
## Reads input from Replay, never from Input, so sessions replay exactly.

enum State { IDLE, RUN, ATTACK, DODGE, ORDER_MOVE }

const GRAVITY: float = 20.0

var rig: CameraRig
var arena: Arena
var grid: TacticalGrid
var frame_data: Dictionary = {}
var palette: Dictionary = {}
var scripted_circle: Vector3 = Vector3.ZERO  ## perf test: (center x, center z, phase); zero = player-controlled

var state: State = State.IDLE
var state_frame: int = 0
var facing: Vector3 = Vector3(0, 0, 1)
var dodge_cooldown: int = 0
var invulnerable: bool = false
var _order_path: Array[Vector2i] = []
var _hit_this_attack: Array[Node] = []
var _dodge_dir: Vector3 = Vector3.ZERO
var _anim_clock: int = 0
var _spawn: Vector3 = Vector3.ZERO
var _sprite: SpriteQuad
var _slash: MeshInstance3D


func setup(p_rig: CameraRig, p_arena: Arena, p_grid: TacticalGrid, p_frame_data: Dictionary, p_palette: Dictionary) -> void:
	rig = p_rig
	arena = p_arena
	grid = p_grid
	frame_data = p_frame_data
	palette = p_palette


func _ready() -> void:
	add_to_group("state_dump")
	_spawn = position
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.28
	cap.height = 1.4
	shape.shape = cap
	shape.position.y = 0.7
	add_child(shape)
	floor_snap_length = 0.3
	_sprite = SpriteQuad.new()
	add_child(_sprite)
	_sprite.setup(palette)
	_slash = MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(1.4, 0.05, 0.25)
	_slash.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.75, 0.35)
	_slash.material_override = mat
	_slash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_slash.visible = false
	add_child(_slash)
	_update_visual()


func _physics_process(delta: float) -> void:
	_handle_commands()  # orders given in Tactical Mode are stored while time is frozen
	if TimeService.tactical:
		return
	_anim_clock += 1
	if dodge_cooldown > 0:
		dodge_cooldown -= 1
	var move := _read_move()
	match state:
		State.ATTACK:
			_tick_attack()
			velocity.x = 0.0
			velocity.z = 0.0
		State.DODGE:
			_tick_dodge()
		_:
			if _wants_attack():
				_enter(State.ATTACK)
			elif _wants_dodge():
				_dodge_dir = move if move.length() > 0.1 else facing
				_enter(State.DODGE)
			elif move.length() > 0.1:
				_order_path.clear()
				_run(move)
			elif state == State.ORDER_MOVE:
				_follow_order()
			else:
				velocity.x = 0.0
				velocity.z = 0.0
				if state != State.IDLE:
					_enter(State.IDLE)
	_step_up()
	velocity.y = 0.0 if is_on_floor() else velocity.y - GRAVITY * delta
	move_and_slide()
	if global_position.y < -6.0:  # fell into a hole: back to spawn (placeholder for a real fall rule)
		global_position = _spawn
		velocity = Vector3.ZERO
	state_frame += 1
	_update_visual()


func _read_move() -> Vector3:
	if scripted_circle != Vector3.ZERO:
		var t := _anim_clock / 60.0 + scripted_circle.z
		var target := Vector3(scripted_circle.x + cos(t) * 2.5, 0.0, scripted_circle.y + sin(t) * 2.5)
		var d := target - global_position
		d.y = 0.0
		return d.normalized() if d.length() > 0.05 else Vector3.ZERO
	var v := Replay.move_vector()
	var dir := rig.ground_right() * v.x + rig.ground_forward() * v.y
	return dir.limit_length(1.0)


func _handle_commands() -> void:
	if scripted_circle != Vector3.ZERO:
		return
	for cmd: Dictionary in Replay.commands():
		if cmd.get("type") == "move_order":
			var c: Array = cmd["cell"]
			_order_path = grid.path(arena.world_to_cell(global_position), Vector2i(int(c[0]), int(c[1])))
			if not _order_path.is_empty():
				_order_path.pop_front()
				_enter(State.ORDER_MOVE)


func _wants_attack() -> bool:
	return scripted_circle == Vector3.ZERO and Replay.just_pressed("attack")


func _wants_dodge() -> bool:
	return scripted_circle == Vector3.ZERO and Replay.just_pressed("dodge") and dodge_cooldown == 0


func _run(dir: Vector3) -> void:
	var speed: float = frame_data["move_speed"]
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	facing = dir.normalized()
	if state != State.RUN:
		_enter(State.RUN)


func _follow_order() -> void:
	if _order_path.is_empty():
		_enter(State.IDLE)
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var target := arena.cell_center(_order_path[0])
	var d := target - global_position
	d.y = 0.0
	if d.length() < 0.12:
		_order_path.pop_front()
		return
	var speed: float = frame_data["move_speed"]
	velocity.x = d.normalized().x * speed
	velocity.z = d.normalized().z * speed
	facing = d.normalized()


func _tick_attack() -> void:
	var a: Dictionary = frame_data["light_attack"]
	var startup: int = a["startup"]
	var active: int = a["active"]
	var total: int = startup + active + int(a["recovery"])
	var is_active := state_frame >= startup and state_frame < startup + active
	_slash.visible = is_active
	if is_active:
		_slash.position = facing * 0.8 + Vector3(0.0, 0.8, 0.0)
		_slash.rotation.y = atan2(facing.x, facing.z)  # long axis across facing
		for n: Node in get_tree().get_nodes_in_group("hittable"):
			if n in _hit_this_attack:
				continue
			var to := (n as Node3D).global_position - global_position
			to.y = 0.0
			var in_arc := to.length() <= float(a["range"]) and rad_to_deg(facing.angle_to(to.normalized())) <= float(a["arc_degrees"]) * 0.5
			if in_arc:
				n.call("take_hit", int(a["damage"]))
				_hit_this_attack.append(n)
	if state_frame >= total - 1:
		_slash.visible = false
		_enter(State.IDLE)


func _tick_dodge() -> void:
	var d: Dictionary = frame_data["dodge"]
	invulnerable = state_frame < int(d["invulnerable"])
	velocity.x = _dodge_dir.x * float(d["speed"])
	velocity.z = _dodge_dir.z * float(d["speed"])
	if state_frame >= int(d["duration"]) - 1:
		invulnerable = false
		dodge_cooldown = int(d["cooldown"])
		_enter(State.IDLE)


## Climb onto a neighbouring cell up to one step high (columns are boxes, so slide alone can't climb).
func _step_up() -> void:
	var horiz := Vector3(velocity.x, 0.0, velocity.z)
	if horiz.length() < 0.01 or not is_on_floor():
		return
	var ahead := arena.world_to_cell(global_position + horiz.normalized() * 0.4)
	var here := arena.world_to_cell(global_position)
	if ahead == here or not arena.is_walkable(ahead):
		return
	var rise := arena.cell_top(ahead) - global_position.y
	if rise > 0.05 and rise <= arena.step_height + 0.01:
		global_position.y = arena.cell_top(ahead) + 0.01


func _enter(s: State) -> void:
	state = s
	state_frame = 0
	if s == State.ATTACK:
		_hit_this_attack.clear()
		_soft_lock()


## PoC aim assist: turn toward the nearest target within 1.5x attack range when an attack starts.
func _soft_lock() -> void:
	var best: Node3D = null
	var best_d: float = float(frame_data["light_attack"]["range"]) * 1.5
	for n: Node in get_tree().get_nodes_in_group("hittable"):
		var to := (n as Node3D).global_position - global_position
		to.y = 0.0
		if to.length() < best_d:
			best_d = to.length()
			best = n as Node3D
	if best:
		var dir := best.global_position - global_position
		dir.y = 0.0
		facing = dir.normalized()


func _update_visual() -> void:
	var view_dir := facing
	var cam_fwd := rig.ground_forward()
	var cam_right := rig.ground_right()
	var view := "back" if view_dir.dot(cam_fwd) > 0.0 else "front"
	var mirrored := view_dir.dot(cam_right) < 0.0
	if view == "back":
		mirrored = not mirrored
	var anim := "idle"
	var index := (_anim_clock / 20) % 2
	match state:
		State.RUN, State.ORDER_MOVE:
			anim = "run"
			index = (_anim_clock / 6) % 4
		State.ATTACK:
			anim = "attack"
			index = mini(state_frame / 6, 2)
		State.DODGE:
			anim = "dodge"
			index = 0
	_sprite.show_frame(anim, view, mirrored, index)


func get_state_string() -> String:
	var p := global_position
	return "%s pos=(%.3f,%.3f,%.3f) state=%s facing=(%.3f,%.3f)" % [
		name, p.x, p.y, p.z, State.keys()[state], facing.x, facing.z
	]
