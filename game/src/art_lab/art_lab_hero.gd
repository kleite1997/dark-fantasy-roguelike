class_name ArtLabHero
extends CharacterBody3D
## Minimal controllable character for judging the art in motion (M1 Art Lab). Not the combat prototype:
## Combat Lab owns real combat. Plays every clip of the ArtPuppet (move, light, heavy, dodge, hurt, special,
## weapon form shift) and lands placeholder hits on training dummies at the animation's hit event.

signal acted(action: String)

const GRAVITY: float = 20.0
const MOVES_PATH: String = "res://data/combat/art_lab_moves.json"
const ONE_SHOTS: Array[String] = ["attack", "heavy_attack", "dodge", "hurt", "special", "form_shift", "dark_shift"]

## Tick of "dark_shift" where the dark form lands (tools/art_pipeline/transform.py, after its impact frames).
const DARK_LANDS: int = 73

var rig: CameraRig
var arena: Arena
var moves: Dictionary = {}
var facing: Vector3 = Vector3(1, 0, 0)
var anim: String = "idle"
var anim_frame: int = 0
var move_input: Vector3 = Vector3.ZERO
var sprite: SpriteQuad
var _anim_frames: int = 0
var _dodge_dir: Vector3 = Vector3.ZERO
var _lunge: float = 0.0


func setup(p_rig: CameraRig, p_arena: Arena) -> void:
	rig = p_rig
	arena = p_arena
	moves = JSON.parse_string(FileAccess.get_file_as_string(MOVES_PATH))


func _ready() -> void:
	add_to_group("state_dump")
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.28
	cap.height = 1.4
	shape.shape = cap
	shape.position.y = 0.7
	add_child(shape)
	floor_snap_length = 0.3
	sprite = SpriteQuad.new()
	sprite.force_art = true
	add_child(sprite)
	sprite.setup({"id": "seris"}, 1.75)
	sprite.anim_event.connect(_on_anim_event)
	_update_visual(true)


## Starts a one-shot action if the character is free (or the action can cancel what is playing).
func command(action: String) -> void:
	if anim in ONE_SHOTS and not (action == "dodge" and anim != "dodge") and not (action == "hurt"):
		return
	if action == "dodge":
		_dodge_dir = move_input.normalized() if move_input.length() > 0.1 else facing
		facing = _dodge_dir
	if action == "dark_shift":  # drawn from the front right only, so far
		facing = (rig.ground_right() - rig.ground_forward()).normalized()
		if sprite.pixel_ticks(action) == 0:
			return
	_soft_lock(action)
	_play(action)
	acted.emit(action)


func _physics_process(delta: float) -> void:
	if TimeService.tactical:
		return
	anim_frame += 1
	var speed := float(moves["move_speed"])
	if anim in ONE_SHOTS:
		velocity.x = 0.0
		velocity.z = 0.0
		if anim == "dodge":
			velocity.x = _dodge_dir.x * float(moves["dodge_speed"])
			velocity.z = _dodge_dir.z * float(moves["dodge_speed"])
		elif _lunge > 0.0 and anim_frame < 18:
			velocity.x = facing.x * _lunge
			velocity.z = facing.z * _lunge
		if anim == "dark_shift" and anim_frame == DARK_LANDS:
			sprite.vfx.shake.emit(0.45)
		if anim_frame >= _anim_frames:
			_play("dark_idle" if anim == "dark_shift" else "idle")
	elif move_input.length() > 0.1:
		facing = move_input.normalized()
		velocity.x = facing.x * speed
		velocity.z = facing.z * speed
		if anim != "run":
			_play("run")
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		if anim not in ["idle", "dark_idle"]:  # no dark moves drawn yet: anything she does brings her back
			_play("idle")
	_step_up()
	velocity.y = 0.0 if is_on_floor() else velocity.y - GRAVITY * delta
	move_and_slide()
	if global_position.y < -6.0:
		global_position = arena.cell_center(Vector2i(arena.data["player_start"][0], arena.data["player_start"][1]))
		velocity = Vector3.ZERO
	_update_visual(false)


func _play(a: String) -> void:
	anim = a
	anim_frame = 0
	_anim_frames = sprite.pixel_ticks(a) if a == "dark_shift" else int(round(sprite.art.animation_length(a) * 60.0))
	_lunge = float((moves["moves"] as Dictionary).get(a, {}).get("lunge", 0.0))
	_update_visual(true)


func _update_visual(restart: bool) -> void:
	if rig == null:
		return
	var view := "back" if facing.dot(rig.ground_forward()) > 0.0 else "front"
	var mirrored := facing.dot(rig.ground_right()) < 0.0
	if view == "back":
		mirrored = not mirrored
	sprite.facing_hint = facing
	sprite.show_frame(anim, view, mirrored, 0 if restart else anim_frame)


func _on_anim_event(event_name: String) -> void:
	for move_name: String in moves["moves"]:
		var m: Dictionary = moves["moves"][move_name]
		if m["event"] != event_name:
			continue
		for n: Node in get_tree().get_nodes_in_group("hittable"):
			var to := (n as Node3D).global_position - global_position
			to.y = 0.0
			if to.length() <= float(m["range"]) and rad_to_deg(facing.angle_to(to.normalized())) <= float(m["arc_degrees"]) * 0.5:
				n.call("take_hit", int(m["damage"]))
				sprite.vfx.hit_spark((n as Node3D).global_position + Vector3.UP * 1.0, move_name != "attack")


func _soft_lock(action: String) -> void:
	if not (moves["moves"] as Dictionary).has(action):
		return
	var best: Node3D = null
	var best_d := float(moves["moves"][action]["range"]) * 1.5
	for n: Node in get_tree().get_nodes_in_group("hittable"):
		var to := (n as Node3D).global_position - global_position
		to.y = 0.0
		if to.length() < best_d:
			best_d = to.length()
			best = n as Node3D
	if best:
		var d := best.global_position - global_position
		d.y = 0.0
		facing = d.normalized()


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


func get_state_string() -> String:
	var p := global_position
	return "%s pos=(%.3f,%.3f,%.3f) anim=%s f=%d" % [name, p.x, p.y, p.z, anim, anim_frame]
