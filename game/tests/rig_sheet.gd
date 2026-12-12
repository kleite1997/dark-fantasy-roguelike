extends SceneTree
## Visual check for the Skeleton2D rig: renders every animation in front and back views into one contact
## sheet PNG. Needs a display (or xvfb-run). Usage:
## godot --path game --rendering-method gl_compatibility -s res://tests/rig_sheet.gd -- --out=/abs/sheet.png

const PALETTE: Dictionary = {
	"id": "hero", "skin": Color(0.96, 0.86, 0.80), "hair": Color(0.86, 0.86, 0.92),
	"cloth": Color(0.16, 0.10, 0.20), "accent": Color(0.85, 0.15, 0.20)
}
const SAMPLES: Dictionary = {"idle": [0, 18, 36, 54], "run": [0, 6, 12, 18], "attack": [0, 6, 10, 21], "dodge": [0, 6, 6, 11]}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var out := Args.get_value("out", "user://rig_sheet.png")
	root.size = Vector2i(RigPuppet.SIZE)
	var bg := ColorRect.new()
	bg.color = Color(0.35, 0.33, 0.4)
	bg.size = Vector2(RigPuppet.SIZE)
	bg.z_index = -20
	root.add_child(bg)
	var puppet := RigPuppet.new()
	root.add_child(puppet)
	puppet.setup(PALETTE)
	var cols := 4
	var rows := SAMPLES.size() * 2
	var sheet := Image.create_empty(RigPuppet.SIZE.x * cols, RigPuppet.SIZE.y * rows, false, Image.FORMAT_RGBA8)
	var row := 0
	for view: String in ["front", "back"]:
		for anim: String in SAMPLES:
			var col := 0
			for f: int in SAMPLES[anim]:
				puppet.current = ""
				puppet.show_pose(anim, view, false, 0)
				puppet.step(f / 60.0)
				await process_frame
				await RenderingServer.frame_post_draw
				var img := root.get_texture().get_image()
				img.convert(Image.FORMAT_RGBA8)
				sheet.blit_rect(img, Rect2i(Vector2i.ZERO, RigPuppet.SIZE), Vector2i(col * RigPuppet.SIZE.x, row * RigPuppet.SIZE.y))
				col += 1
			row += 1
	sheet.save_png(out)
	print("RIG_SHEET %s" % out)
	quit()
