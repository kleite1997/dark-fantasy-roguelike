class_name LowpolyModel
extends Node3D
## Low-poly 3D character with a nearest-filtered pixel texture (style test against the pixel-art sprites).
## One skinned mesh and one set of clips serve every camera angle, so it turns smoothly instead of
## snapping between drawn facings. Built by tools/art_pipeline/lowpoly_model.py; the model faces +Z.

const SCENE_PATH: String = "res://assets/characters/seris/lowpoly/seris_lowpoly.glb"
const TURN_SPEED: float = 14.0
const BLEND: float = 0.12
const SHADER: Shader = preload("res://assets/shaders/lowpoly_pixel.gdshader")
## Pixel cards are stretched to undo the camera's downward tilt; match their height on screen.
const SCREEN_MATCH: float = 1.2

const LOOPS: Array[String] = ["idle", "run"]
## Seconds of the swing drawn as a smear. Matches SMEAR in tools/art_pipeline/lowpoly_model.py.
const SMEAR: Dictionary = {"heavy_attack": Vector2(0.36, 0.47)}

var _player: AnimationPlayer
var _skeleton: Skeleton3D
var _smear: BladeSmear


func _ready() -> void:
	process_physics_priority = 100  # after the AnimationPlayer, so the smear ends exactly at the blade
	var model := (load(SCENE_PATH) as PackedScene).instantiate() as Node3D
	add_child(model)
	model.scale = Vector3.ONE * SCREEN_MATCH
	_player = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	for clip: String in LOOPS:
		_player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	for m: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var source := mi.mesh.surface_get_material(0) as BaseMaterial3D
		mat.set_shader_parameter("albedo_tex", source.albedo_texture)
		mat.set_shader_parameter("glow_tex", source.emission_texture)
		mi.material_override = mat
		mi.extra_cull_margin = 1.0
	_skeleton = model.find_child("Skeleton3D", true, false) as Skeleton3D
	_smear = BladeSmear.new()
	add_child(_smear)


func _physics_process(_delta: float) -> void:
	var window: Vector2 = SMEAR.get(_player.current_animation, Vector2(1.0, 0.0))
	var at := _player.current_animation_position if _player.is_playing() else 0.0
	_smear.track(_marker("smear_in"), _marker("smear_out"), at >= window.x and at <= window.y)


func _marker(bone: String) -> Vector3:
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(_skeleton.find_bone(bone)).origin


## Clips the model does not have yet (attacks, dodge, hurt) fall back to idle.
func show_anim(anim: String) -> void:
	var clip := anim if _player.has_animation(anim) else "idle"
	if _player.assigned_animation != clip:
		_player.play(clip, BLEND)


func face(direction: Vector3, delta: float) -> void:
	var yaw := atan2(direction.x, direction.z)
	rotation.y = yaw if delta <= 0.0 else lerp_angle(rotation.y, yaw, 1.0 - exp(-TURN_SPEED * delta))

