extends Node3D
## M1 Art Lab scene: Seris Vaun in the ruined chapel, to judge the art in engine and in motion.
## Run: godot --path game res://scenes/art_lab.tscn   (add `-- --demo` for the scripted showcase).
## Keys: WASD move, J / left click light attack, L / right click heavy (reaper form), Space dodge,
## R Last Rite (special), F weapon form shift, H take a hit, T dark form and back (pixel set), Q/E rotate camera, Z close-up, F3 debug.
## Pixel-art test: `-- --pixel=<dir>` (sheet.json + frames); Z toggles the pixel scale, `--pixel-demo` plays
## every clip in the four facings and `--pixel-demo=special` one clip, without the text on screen
## (`--pixel-demo=dark`: she turns, does every dark move and comes back). The demo is frame-scripted and deterministic, for screenshots and video (`--capture-frames`, Movie Maker).

const ARENA_PATH: String = "res://data/arenas/chapel_ruin.json"
const KEYS: Dictionary = {
	"art_heavy": [KEY_L], "art_special": [KEY_R], "art_form": [KEY_F], "art_hurt": [KEY_H], "art_zoom": [KEY_Z],
	"art_dark": [KEY_T],
}
## [frame, action, arg]; "move" takes a camera-relative [x, y] stick, "stop" releases it.
const DEMO: Array = [
	[40, "move", [0.35, -1.0]], [80, "stop"], [92, "attack"], [116, "attack"], [150, "heavy_attack"],
	[230, "move", [1.0, 0.2]], [270, "move", [-0.2, 1.0]], [300, "move", [-1.0, -0.4]], [330, "dodge"],
	[342, "stop"], [370, "hurt"], [420, "move", [0.6, -1.0]], [440, "stop"], [450, "form_shift"],
	[530, "special"], [650, "zoom", 1], [680, "attack"], [710, "heavy_attack"], [790, "move", [-1.0, -0.2]],
	[815, "stop"], [825, "dodge"], [860, "special"], [990, "zoom", 0],
]
## Pixel-art showcase: every clip facing the camera, then every clip from behind, then the other two sides further away.
const PIXEL_DEMO: Array = [
	[20, "move", [0.7, -0.7]], [44, "stop"], [70, "attack"], [100, "attack"], [140, "heavy_attack"], [210, "dodge"],
	[240, "hurt"], [285, "form_shift"], [365, "special"], [505, "move", [-0.7, 0.7]], [529, "stop"], [545, "attack"],
	[585, "heavy_attack"], [655, "dodge"], [685, "hurt"], [730, "special"], [860, "zoom", 0],
	[865, "move", [-0.7, -0.7]], [889, "heavy_attack"], [890, "stop"], [955, "move", [0.7, 0.7]], [979, "attack"],
	[980, "stop"], [1010, "special"],
]
const DARK_DEMO: Array = [
	[30, "dark_shift"], [185, "attack"], [235, "heavy_attack"], [322, "dodge"], [355, "move", [0.7, -0.7]], [415, "stop"],
	[435, "hurt"], [480, "special"], [640, "dark_shift"],
]
const PIXEL_DEMO_START: Vector3 = Vector3(5.2, 0.05, 5.8)

var arena: Arena
var art_set: ArtSet
var rig: CameraRig
var hero: ArtLabHero
var _demo: bool = false
var _demo_steps: Array = DEMO
var _demo_move: Vector2 = Vector2.ZERO
var _zoomed: bool = false
var _shake: float = 0.0
var _hud: Label
var _pixel: bool = false


func _ready() -> void:
	_register_keys()
	arena = Arena.new()
	arena.name = "Arena"
	add_child(arena)
	arena.load_from_json(ARENA_PATH)
	art_set = ArtSet.new()
	art_set.name = "ArtSet"
	add_child(art_set)
	art_set.setup(arena)
	rig = CameraRig.new()
	rig.name = "CameraRig"
	add_child(rig)
	rig.camera.size = 6.8
	hero = ArtLabHero.new()
	hero.name = "Seris"
	hero.setup(rig, arena)
	var start: Array = arena.data["player_start"]
	hero.position = arena.cell_center(Vector2i(int(start[0]), int(start[1]))) + Vector3(0, 0.05, 0)
	add_child(hero)
	hero.sprite.vfx.shake.connect(func(s: float) -> void: _shake = maxf(_shake, s))
	rig.target = hero
	var i := 0
	for d: Array in arena.data["dummies"]:
		var dummy := TrainingDummy.new()
		dummy.name = "Dummy%d" % i
		dummy.position = arena.cell_center(Vector2i(int(d[0]), int(d[1])))
		add_child(dummy)
		i += 1
	_pixel = Args.has("pixel")
	if Args.has("pixel-demo"):
		_zoomed = true
		hero.position = PIXEL_DEMO_START
		for d: Node in get_tree().get_nodes_in_group("hittable"):
			d.queue_free()  # attacks turn towards dummies; the showcase needs fixed facings
	_demo = Args.has("demo") or Args.has("pixel-demo")
	if Args.has("pixel-demo"):
		var only := Args.get_value("pixel-demo")
		_demo_steps = PIXEL_DEMO if only == "true" else DARK_DEMO if only == "dark" else [[60, only]]
	_build_hud()
	_hud.get_parent().visible = Args.get_value("pixel-demo", "true") == "true"


func _register_keys() -> void:
	for action: String in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: int in KEYS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key as Key
			InputMap.action_add_event(action, ev)
	var rmb := InputEventMouseButton.new()
	rmb.button_index = MOUSE_BUTTON_RIGHT
	InputMap.action_add_event("art_heavy", rmb)


func _physics_process(_delta: float) -> void:
	var stick := Vector2.ZERO
	if _demo:
		for step: Array in _demo_steps:
			if int(step[0]) == Replay.frame:
				_demo_step(step)
		stick = _demo_move
	else:
		stick = Replay.move_vector()
		if Replay.just_pressed("attack"):
			hero.command("attack")
		if Replay.just_pressed("dodge"):
			hero.command("dodge")
		for pair: Array in [["art_heavy", "heavy_attack"], ["art_special", "special"], ["art_form", "form_shift"], ["art_hurt", "hurt"], ["art_dark", "dark_shift"]]:
			if Input.is_action_just_pressed(pair[0]):
				hero.command(pair[1])
		if Input.is_action_just_pressed("art_zoom"):
			_zoomed = not _zoomed
	hero.move_input = (rig.ground_right() * stick.x + rig.ground_forward() * stick.y).limit_length(1.0)
	if _pixel:  # whole-pixel scales only: no lerp, so art pixels never land on fractional screen pixels
		rig.camera.size = hero.sprite.pixel_camera_size(_pixel_scale(), get_viewport().get_visible_rect().size.y)
	else:
		rig.camera.size = lerpf(rig.camera.size, 4.4 if _zoomed else 6.8, 0.12)
	# camera shake: deterministic, decays each tick
	_shake = maxf(_shake - 0.02, 0.0)
	rig.camera.h_offset = sin(Replay.frame * 1.9) * _shake * 0.5
	rig.camera.v_offset = cos(Replay.frame * 2.3) * _shake * 0.4 + (0.3 if not _zoomed else 1.2 if _pixel else 0.55)  # the drawn moves reach far above her
	if _pixel:
		_hud.text = "SERIS VAUN — PIXEL ART (%s)    %s    %dx    %d FPS\nWASD move · J light · L scythe · Space dodge · R Last Rite · F form · H hit · T dark form · Z zoom · Q/E camera" % [
			Args.get_value("pixel").get_file(), hero.anim.to_upper(), _pixel_scale(), Engine.get_frames_per_second()]
		return
	_hud.text = "SERIS VAUN — The Lantern Warden    %s    %d FPS\n%s" % [hero.anim.to_upper(), Engine.get_frames_per_second(),
		"DEMO" if _demo else "WASD move · J/LMB light · L/RMB heavy · Space dodge · R Last Rite · F form · H hit · Q/E camera · Z close-up"]


## Whole-number scale that keeps the character near the same screen height whatever the resolution of the set.
func _pixel_scale() -> int:
	return hero.sprite.pixel_scale_for(324.0 if _zoomed else 216.0)


func _demo_step(step: Array) -> void:
	match step[1]:
		"move":
			_demo_move = Vector2(float(step[2][0]), float(step[2][1]))
		"stop":
			_demo_move = Vector2.ZERO
		"yaw":
			rig.yaw_index = (rig.yaw_index + int(step[2])) % 4
		"zoom":
			_zoomed = int(step[2]) == 1
		_:
			hero.command(step[1])


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.03, 0.05, 0.72)
	sb.border_color = Color(0.62, 0.48, 0.22, 0.9)
	sb.border_width_bottom = 2
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", sb)
	panel.position = Vector2(16, 14)
	layer.add_child(panel)
	_hud = Label.new()
	_hud.add_theme_color_override("font_color", Color(0.9, 0.86, 0.78))
	_hud.add_theme_font_size_override("font_size", 15)
	panel.add_child(_hud)
