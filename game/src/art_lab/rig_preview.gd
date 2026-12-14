extends Node2D
## Flat 2D preview of an ArtPuppet for rig checks (no 3D scene, no lighting).
## godot --path game res://scenes/rig_preview.tscn -- --character=seris_r5 [--anim=rig_test] [--out=/dir --frames=0,30,60]
## Without --out it plays the clip on screen. With --out it saves the listed physics frames as PNGs and quits.

var puppet: ArtPuppet
var _frames: PackedInt32Array = []
var _out := ""
var _tick := 0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.47, 0.47, 0.47))
	puppet = ArtPuppet.new()
	add_child(puppet)
	puppet.setup(Args.get_value("character", "seris_r5"))
	var vp := get_viewport_rect().size
	var s := (vp.y - 60.0) / puppet.height_px
	puppet.scale = Vector2(s, s)
	puppet.position = Vector2(vp.x * 0.5, vp.y - 30.0)
	puppet.show_pose(Args.get_value("anim", "rig_test"), "front", false, 0)
	_out = Args.get_value("out")
	for f: String in Args.get_value("frames", "0").split(","):
		_frames.append(int(f))


func _physics_process(delta: float) -> void:
	puppet.step(delta)
	if _out != "" and _tick in _frames:
		_capture(_tick)
	_tick += 1


func _capture(tick: int) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/rig_%03d.png" % [_out, tick])
	if tick >= _frames[_frames.size() - 1]:
		get_tree().quit()
