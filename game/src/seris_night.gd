extends Node3D
## Seris in a dark place, seen from behind or from the front, to judge light and drawings (nothing to play).
## `-- --clips=idle,heavy_attack --side=back|front|all`: `all` keeps the camera and plays every clip once in each of
## her four facings, waiting a moment in the first drawing. Quits after the last clip when a movie is being written.

const SET: String = "res://assets/characters/seris/pixel/seris_64"
const ROWS: int = 180  # height of the picture in drawn pixels; she is 60 tall

const AROUND: Array[Vector3] = [Vector3(0.4, 0.0, -1.0), Vector3(0.4, 0.0, 1.0), Vector3(-0.4, 0.0, 1.0), Vector3(-0.4, 0.0, -1.0)]
const WAIT: int = 24  # ticks before each clip when she goes around

var her: SpriteQuad
var clips: PackedStringArray
var _clip: int = 0
var _tick: int = 0
var _around: bool = false
var _way: int = 0


func _ready() -> void:
	clips = Args.get_value("clips", "idle,run,attack,heavy_attack,special").split(",")
	CameraRig.pitch_deg = -14.0
	add_child(NightNave.new())
	_around = Args.get_value("side", "back") == "all"
	var back := Args.get_value("side", "back") != "front"
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
	get_viewport().scaling_3d_scale = ROWS / get_viewport().get_visible_rect().size.y
	her = SpriteQuad.new()
	her.pixel_dir = SET
	her.scene_light = true
	add_child(her)
	her.setup({}, 1.5)
	her.facing_hint = Vector3(0.4, 0.0, -1.0) if back else Vector3(-0.4, 0.0, -1.0)
	var cam := Camera3D.new()
	cam.fov = 45.0
	cam.size = her.pixel_camera_size(1, ROWS)  # metres the picture shows at her distance
	add_child(cam)
	var away := cam.size / (2.0 * tan(deg_to_rad(cam.fov * 0.5)))
	var turn := Basis.from_euler(Vector3(deg_to_rad(CameraRig.pitch_deg), 0.0 if back else PI, 0.0))
	cam.basis = turn
	cam.position = Vector3(0.0, 1.35, 0.0) + turn.z * away
	cam.make_current()


func _physics_process(_delta: float) -> void:
	var clip := clips[_clip]
	var length := 120 if clip in SpriteQuad.PIXEL_LOOPS else maxi(her.pixel_ticks(clip), 1)
	her.show_frame(clip, "front", false, maxi(_tick, 0))
	_tick += 1
	if _tick >= length:
		_tick = -WAIT if _around else 0
		if _around:
			_way = (_way + 1) % AROUND.size()
			her.facing_hint = AROUND[_way]
			if _way != 0:
				return
		_clip += 1
		if _clip == clips.size():
			_clip = 0
			if OS.has_feature("movie"):
				get_tree().quit()
