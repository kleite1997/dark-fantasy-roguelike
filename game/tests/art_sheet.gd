extends SceneTree
## Art Lab contact sheet: renders an ArtPuppet through every animation (front and back views) into one PNG,
## so poses can be reviewed without playing. Needs a display (or xvfb-run). Usage:
## godot --path game --rendering-method gl_compatibility -s res://tests/art_sheet.gd -- --character=seris --out=/abs/sheet.png [--cols=6] [--anims=idle,run]

const CELL: Vector2i = Vector2i(420, 470)
const SCALE: float = 0.5
const RUN_SPEED_PX: float = 1700.0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var out := Args.get_value("out", "user://art_sheet.png")
	var cols := int(Args.get_value("cols", "6"))
	var puppet := ArtPuppet.new()
	puppet.setup(Args.get_value("character", "seris"))
	var names: Array = Args.get_value("anims", "").split(",", false)
	if names.is_empty():
		names = puppet.anims.keys().filter(func(n: String) -> bool: return not n.begins_with("_"))
	root.size = CELL
	var bg := ColorRect.new()
	bg.color = Color(0.36, 0.34, 0.4)
	bg.size = Vector2(CELL)
	bg.z_index = -1000
	root.add_child(bg)
	var ground := ColorRect.new()
	ground.color = Color(0.25, 0.23, 0.28)
	ground.position = Vector2(0, CELL.y - 40)
	ground.size = Vector2(CELL.x, 40)
	ground.z_index = -999
	root.add_child(ground)
	root.add_child(puppet)
	puppet.position = Vector2(CELL.x * 0.5, CELL.y - 40)
	puppet.scale = Vector2(SCALE, SCALE)
	var label := Label.new()
	label.position = Vector2(8, 4)
	label.add_theme_font_size_override("font_size", 18)
	root.add_child(label)
	var rows := 0
	for view: String in ["front", "back"]:
		for a: String in names:
			rows += 1
	var sheet := Image.create_empty(CELL.x * cols, CELL.y * rows, false, Image.FORMAT_RGBA8)
	var row := 0
	for view: String in ["front", "back"]:
		for a: String in names:
			var length := puppet.animation_length(a)
			puppet.current = ""
			puppet.player.stop()
			puppet.show_pose(a, view, false, 0)
			puppet.player.play(a, 0.0)
			puppet.external_velocity = Vector2(RUN_SPEED_PX, 0) if a == "run" else Vector2.ZERO
			puppet.reset_springs()
			var frames := int(round(length * 60.0))
			var step_frames := maxi(1, frames / (cols - 1))
			var f := 0
			for col: int in cols:
				var target := mini(col * step_frames, frames)
				if col == cols - 1:
					target = frames
				while f < target:
					puppet.step(1.0 / 60.0)
					f += 1
				label.text = "%s %s  %.2fs" % [a, view, f / 60.0]
				await process_frame
				await RenderingServer.frame_post_draw
				var img := root.get_texture().get_image()
				img.convert(Image.FORMAT_RGBA8)
				sheet.blit_rect(img, Rect2i(Vector2i.ZERO, CELL), Vector2i(col * CELL.x, row * CELL.y))
			row += 1
	sheet.save_png(out)
	print("ART_SHEET %s" % out)
	quit()
