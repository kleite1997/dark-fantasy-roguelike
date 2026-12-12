class_name DebugOverlay
extends CanvasLayer
## F3 toggles. Shows frame, mode, player state, FPS and frame time. Not part of replays.

var player: PocCharacter
var _label: Label
var _banner: Label
var _frame_ms_avg: float = 0.0


func _ready() -> void:
	_label = Label.new()
	_label.position = Vector2(12, 10)
	_label.add_theme_font_size_override("font_size", 16)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 4)
	add_child(_label)
	_banner = Label.new()
	_banner.text = "TACTICAL MODE  -  click a highlighted cell to order a move  -  Tab to resume"
	_banner.add_theme_font_size_override("font_size", 20)
	_banner.add_theme_color_override("font_color", Color(0.6, 0.9, 1.0))
	_banner.add_theme_color_override("font_outline_color", Color.BLACK)
	_banner.add_theme_constant_override("outline_size", 5)
	_banner.position = Vector2(12, 680)
	_banner.visible = false
	add_child(_banner)
	var help := Label.new()
	help.text = "WASD move   Left click / J attack   Space dodge   Tab tactical   Q/E camera   F3 debug"
	help.add_theme_font_size_override("font_size", 14)
	help.add_theme_color_override("font_outline_color", Color.BLACK)
	help.add_theme_constant_override("outline_size", 4)
	help.position = Vector2(12, 652)
	add_child(help)
	TimeService.tactical_changed.connect(func(a: bool) -> void:
		_banner.visible = a
		help.visible = not a)


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("debug_toggle"):
		_label.visible = not _label.visible
	_frame_ms_avg = lerpf(_frame_ms_avg, delta * 1000.0, 0.05)
	if not _label.visible or player == null:
		return
	_label.text = "frame %d   mode %s   replay %s   seed %d\nplayer %s   facing (%.2f, %.2f)   dodge cd %d\nFPS %d   frame %.1f ms   camera %d" % [
		Replay.frame, "TACTICAL" if TimeService.tactical else "ACTION", Replay.Mode.keys()[Replay.mode], Rng.seed_value,
		PocCharacter.State.keys()[player.state], player.facing.x, player.facing.z, player.dodge_cooldown,
		Engine.get_frames_per_second(), _frame_ms_avg, player.rig.yaw_index
	]
	if Args.has("capture-frames"):  # timing varies between runs; keep captures byte-comparable
		_label.text = _label.text.split("\nFPS")[0] + "\ncamera %d" % player.rig.yaw_index
