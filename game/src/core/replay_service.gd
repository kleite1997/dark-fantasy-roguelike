extends Node
## Records or plays back gameplay input per physics frame.
## Gameplay code reads `current` instead of `Input`, so a replay reproduces a session exactly.
## File format: { "version": 2, "seed": int, "build": "<git sha or dev>", "frames": { "<frame>": {"move": [x, y],
## "pressed": [..], "held": [..], "cmds": [..]} } }. Version 1 files (no "held") still play.

enum Mode { LIVE, RECORD, PLAY }

const EMPTY_FRAME: Dictionary = {"move": [0.0, 0.0], "pressed": [], "held": [], "cmds": []}

var mode: Mode = Mode.LIVE
var frame: int = 0
var current: Dictionary = EMPTY_FRAME
var _frames: Dictionary = {}
var _pending_cmds: Array = []
var _record_path: String = ""


func _ready() -> void:
	process_priority = -100
	process_physics_priority = -100
	InputSetup.register()
	var play_path := Args.get_value("replay")
	var rec_path := Args.get_value("record")
	if play_path != "":
		_load(play_path)
	elif rec_path != "":
		mode = Mode.RECORD
		_record_path = rec_path
		Rng.reset(int(Args.get_value("seed", "1337")))
	else:
		Rng.reset(int(Args.get_value("seed", "1337")))


func _physics_process(_delta: float) -> void:
	frame += 1
	if mode == Mode.PLAY:
		current = _frames.get(str(frame), EMPTY_FRAME)
	else:
		current = _sample_live()
		if mode == Mode.RECORD and not _is_empty(current):
			_frames[str(frame)] = current
	_pending_cmds.clear()


## UI code (e.g. tactical clicks) queues commands here; they apply on the next physics frame.
func push_command(cmd: Dictionary) -> void:
	if mode != Mode.PLAY:
		_pending_cmds.append(cmd)


## A bot plays through the same door as a player: its input for this frame, recorded like any other.
func inject(input: Dictionary) -> void:
	if mode == Mode.PLAY:
		return
	current = input
	if mode == Mode.RECORD and not _is_empty(current):
		_frames[str(frame)] = current


func move_vector() -> Vector2:
	var m: Array = current.get("move", [0.0, 0.0])
	return Vector2(m[0], m[1])


func just_pressed(action: String) -> bool:
	return action in current.get("pressed", [])


func held(action: String) -> bool:
	return action in current.get("held", [])


func commands() -> Array:
	return current.get("cmds", [])


func save() -> void:
	if mode != Mode.RECORD or _record_path == "":
		return
	var f := FileAccess.open(_record_path, FileAccess.WRITE)
	if f == null:
		push_error("Replay: cannot write %s" % _record_path)
		return
	var build := build_id()
	f.store_string(JSON.stringify({"version": 2, "seed": Rng.seed_value, "build": build, "frames": _frames}, "  "))
	print("Replay saved: %s (%d active frames)" % [_record_path, _frames.size()])


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		save()


func _sample_live() -> Dictionary:
	var v := Input.get_vector("move_left", "move_right", "move_back", "move_forward")
	var pressed: Array = []
	for action: String in InputSetup.RECORDED_PRESSES:
		if Input.is_action_just_pressed(action):
			pressed.append(action)
	var held_now: Array = []
	for action: String in InputSetup.RECORDED_HOLDS:
		if Input.is_action_pressed(action):
			held_now.append(action)
	return {"move": [snappedf(v.x, 0.001), snappedf(v.y, 0.001)], "pressed": pressed, "held": held_now,
		"cmds": _pending_cmds.duplicate(true)}


func _is_empty(f: Dictionary) -> bool:
	var m: Array = f["move"]
	return m[0] == 0.0 and m[1] == 0.0 and (f["pressed"] as Array).is_empty() and (f["cmds"] as Array).is_empty() \
		and (f.get("held", []) as Array).is_empty()


func _load(path: String) -> void:
	var text := FileAccess.get_file_as_string(path)
	var data: Variant = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Replay: cannot read %s" % path)
		return
	mode = Mode.PLAY
	_frames = data.get("frames", {})
	Rng.reset(int(data.get("seed", 1337)))
	print("Replay loaded: %s (%d active frames, build %s)" % [path, _frames.size(), data.get("build", "unknown")])


## Git commit of this build, stamped by tools/stamp_build.py into res://data/build.json ("dev" if not stamped).
static func build_id() -> String:
	if not FileAccess.file_exists("res://data/build.json"):
		return "dev"
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/build.json"))
	return str((d as Dictionary).get("commit", "dev")) if d is Dictionary else "dev"
