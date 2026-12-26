class_name CameraRig
extends Node3D
## Orthographic isometric camera with 4 fixed rotations (Q/E), following a target.

const ISO_PITCH_DEG: float = -35.264
## Fixed before the characters are built: their cards are cut to it.
static var pitch_deg: float = ISO_PITCH_DEG
const DISTANCE: float = 24.0

var target: Node3D
var yaw_index: int = 0
var camera: Camera3D
## Size of one drawn pixel in metres: above 0 the camera moves in whole pixels, so still things do not shimmer.
var pixel_step: float = 0.0
## How far above the target the camera looks, in metres on screen.
var raise: float = 0.0


func _ready() -> void:
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 11.0
	camera.near = 0.1
	camera.far = 100.0
	add_child(camera)
	yaw_index = int(Args.get_value("camera", "0")) % 4  # start angle, for visual checks
	_apply()


func _physics_process(_delta: float) -> void:
	if Replay.just_pressed("cam_left"):
		yaw_index = (yaw_index + 3) % 4
	if Replay.just_pressed("cam_right"):
		yaw_index = (yaw_index + 1) % 4
	_apply()


## Ground-plane basis for camera-relative movement.
func ground_forward() -> Vector3:
	var f := -camera.global_transform.basis.z
	f.y = 0.0
	return f.normalized()


func ground_right() -> Vector3:
	var r := camera.global_transform.basis.x
	r.y = 0.0
	return r.normalized()


func _apply() -> void:
	var focus := target.global_position if target else Vector3.ZERO
	rotation_degrees = Vector3(0.0, 45.0 + 90.0 * yaw_index, 0.0)
	global_position = focus
	camera.rotation_degrees = Vector3(pitch_deg, 0.0, 0.0)
	camera.position = Vector3(0.0, 0.0, DISTANCE).rotated(Vector3.RIGHT, deg_to_rad(pitch_deg))
	camera.position += camera.basis.y * raise
	if pixel_step > 0.0:
		var at := camera.global_position
		for axis: Vector3 in [camera.global_basis.x, camera.global_basis.y]:
			at += axis * (snappedf(at.dot(axis), pixel_step) - at.dot(axis))
		camera.global_position = at
