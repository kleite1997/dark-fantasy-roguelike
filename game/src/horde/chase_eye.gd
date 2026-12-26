class_name ChaseEye
extends Camera3D
## The camera behind Seris, shared by the Horde Lab and the Vale: comes closer rather than go through a hill or a wall.

const DISTANCE: float = 9.4

var _far: float = DISTANCE


func _init() -> void:
	fov = 54.0
	near = 0.2
	far = 220.0


func follow(delta: float, feet: Vector3, yaw: float, pitch: float, want: float, terrain: HordeTerrain, shake: float) -> void:
	var turn := Basis.from_euler(Vector3(deg_to_rad(pitch), deg_to_rad(yaw), 0))
	var heart := feet + Vector3.UP * 1.75
	var reach := want
	for i: int in range(1, 13):
		var p := heart + turn.z * want * i / 12.0
		if p.y < terrain.floor_at(p, 99.0, 0.0) + 0.45:
			reach = maxf(2.6, want * (i - 1) / 12.0)
			break
	_far = lerpf(_far, reach, minf(1.0, delta * (14.0 if reach < _far else 3.5)))
	heart.y -= 0.95 * (1.0 - clampf((_far - 2.6) / (DISTANCE * 0.8 - 2.6), 0.0, 1.0))  # up close, look at her and not over her head
	var s := shake * shake * 0.32
	var ms := Time.get_ticks_msec() * 0.001 if not Args.has("capture-frames") else Replay.frame / 60.0
	global_transform = Transform3D(turn, heart + turn.z * _far + turn.x * sin(ms * 71.0) * s + turn.y * sin(ms * 83.0 + 1.0) * s)
