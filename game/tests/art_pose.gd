extends SceneTree
## Renders single ArtPuppet poses to transparent PNGs (turnarounds, concept sheets, key frames).
## godot --path game --rendering-method gl_compatibility -s res://tests/art_pose.gd -- --out=/abs/dir
##   --poses=name=anim@seconds:view:mirrored,... [--scale=1.0] [--character=seris]
## Example: --poses=front=idle@0:front:0,back=idle@0:back:0,reaper=form_shift@0.5:front:0

const SIZE: Vector2i = Vector2i(1100, 1000)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var out := Args.get_value("out", "user://poses")
	DirAccess.make_dir_recursive_absolute(out)
	var s := float(Args.get_value("scale", "1.0"))
	root.size = Vector2i(Vector2(SIZE) * s)
	root.transparent_bg = true
	var puppet := ArtPuppet.new()
	root.add_child(puppet)
	puppet.setup(Args.get_value("character", "seris"))
	puppet.scale = Vector2(s, s)
	puppet.position = Vector2(SIZE.x * 0.5, SIZE.y - 60) * s
	for spec: String in Args.get_value("poses", "front=idle@0:front:0").split(",", false):
		var name_rest := spec.split("=")
		var parts := name_rest[1].split(":")
		var anim_time := parts[0].split("@")
		var anim := anim_time[0]
		var t := float(anim_time[1])
		puppet.current = ""
		puppet.player.stop()
		puppet.reset_springs()
		puppet.show_pose(anim, parts[1], parts[2] == "1", 0)
		puppet.player.play(anim, 0.0)
		var frames := int(round(t * 60.0))
		for f: int in frames:
			puppet.step(1.0 / 60.0)
		await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		var path := "%s/%s.png" % [out, name_rest[0]]
		img.save_png(path)
		print("POSE %s" % path)
	quit()
