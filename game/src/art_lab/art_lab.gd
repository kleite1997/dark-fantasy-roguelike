extends Node3D
## M1 Art Lab scene: Seris Vaun in the ruined chapel, to judge the art in engine and in motion.
## Run: godot --path game res://scenes/art_lab.tscn   (add `-- --demo` for the scripted showcase).
## Keys: WASD move, J / left click light attack, L / right click heavy (reaper form), Space dodge,
## R Last Rite (special), F weapon form shift, H take a hit, Q/E rotate camera, Z close-up, F3 debug.
## Pixel-art test: `-- --pixel=<dir>` (sheet.json + frames); Z toggles 1x / 2x pixel scale, `--pixel-demo` walks
## the four facings. `--compare` (with --pixel) adds the low-poly 3D Seris beside the sprite, moving in lockstep:
## L swings the scythe, Tab shows both / pixel art / low-poly, Z zooms, `--compare-demo` plays the scripted walk. The demo is frame-scripted and deterministic, for screenshots and video (`--capture-frames`, Movie Maker).

const ARENA_PATH: String = "res://data/arenas/chapel_ruin.json"
const KEYS: Dictionary = {
	"art_heavy": [KEY_L], "art_special": [KEY_R], "art_form": [KEY_F], "art_hurt": [KEY_H], "art_zoom": [KEY_Z], "art_style": [KEY_TAB],
}
## [frame, action, arg]; "move" takes a camera-relative [x, y] stick, "stop" releases it.
const DEMO: Array = [
	[40, "move", [0.35, -1.0]], [80, "stop"], [92, "attack"], [116, "attack"], [150, "heavy_attack"],
	[230, "move", [1.0, 0.2]], [270, "move", [-0.2, 1.0]], [300, "move", [-1.0, -0.4]], [330, "dodge"],
	[342, "stop"], [370, "hurt"], [420, "move", [0.6, -1.0]], [440, "stop"], [450, "form_shift"],
	[530, "special"], [650, "zoom", 1], [680, "attack"], [710, "heavy_attack"], [790, "move", [-1.0, -0.2]],
	[815, "stop"], [825, "dodge"], [860, "special"], [990, "zoom", 0],
]
## Pixel-art test: idle and walk only, every facing, at 2x then 1x pixel scale.
const PIXEL_DEMO: Array = [
	[60, "move", [1.0, 0.0]], [130, "stop"], [190, "move", [0.0, 1.0]], [260, "stop"], [320, "move", [-1.0, 0.0]],
	[390, "stop"], [450, "move", [0.0, -1.0]], [520, "stop"], [560, "zoom", 0], [600, "move", [0.7, 0.7]],
	[700, "move", [-0.7, -0.7]], [800, "stop"],
]

## Style comparison: run and reaper swing in the four drawn facings, then full turns, wide and close. "circle" turns the stick.
const COMPARE_DEMO: Array = [
	[60, "move", [0.7, -0.7]], [96, "heavy_attack"], [97, "stop"], [165, "move", [-0.7, 0.7]], [201, "heavy_attack"],
	[202, "stop"], [270, "move", [-0.7, -0.7]], [306, "heavy_attack"], [307, "stop"], [375, "move", [0.7, 0.7]],
	[411, "heavy_attack"], [412, "stop"], [475, "circle"], [559, "stop"], [580, "zoom", 1], [610, "move", [0.7, -0.7]],
	[640, "heavy_attack"], [641, "stop"], [710, "circle"], [794, "move", [-0.7, -0.7]], [824, "heavy_attack"], [825, "stop"],
	[890, "stop"],
]
const CIRCLE_FRAMES: float = 84.0
const COMPARE_GAP: float = 3.0
const COMPARE_START: Vector3 = Vector3(5.2, 0.05, 5.8)

var arena: Arena
var art_set: ArtSet
var rig: CameraRig
var hero: ArtLabHero
var _demo: bool = false
var _demo_move: Vector2 = Vector2.ZERO
var _zoomed: bool = false
var _shake: float = 0.0
var _hud: Label
var _pixel: bool = false
var _compare: bool = false
var _hero_3d: ArtLabHero
var _pair_focus: Node3D
var _style: int = 0  # 0 both, 1 pixel art, 2 low-poly
var _circle_from: int = -1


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
	_zoomed = _pixel
	_demo = Args.has("demo") or Args.has("pixel-demo") or Args.has("compare-demo")
	if Args.has("compare") or Args.has("compare-demo"):
		_setup_compare()
	_build_hud()


## Second hero with the 3D model, one gap to the right on screen; the camera follows the middle of the pair.
func _setup_compare() -> void:
	_compare = true
	_zoomed = false
	var side := rig.ground_right() * COMPARE_GAP * 0.5
	hero.position = COMPARE_START - side
	_hero_3d = ArtLabHero.new()
	_hero_3d.name = "Seris3D"
	_hero_3d.use_model = true
	_hero_3d.setup(rig, arena)
	_hero_3d.position = COMPARE_START + side
	add_child(_hero_3d)
	hero.add_collision_exception_with(_hero_3d)
	for d: Node in get_tree().get_nodes_in_group("hittable"):
		d.queue_free()  # nothing in front of the two characters
	_pair_focus = Node3D.new()
	add_child(_pair_focus)
	rig.target = _pair_focus
	_label(hero, "PIXEL ART")
	_label(_hero_3d, "LOW-POLY 3D")


func _label(owner_node: Node3D, text: String) -> void:
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position.y = 2.35
	l.pixel_size = 0.005
	l.font_size = 40
	l.outline_size = 12
	l.no_depth_test = true
	owner_node.add_child(l)


func _step_compare() -> void:
	if not _demo and Input.is_action_just_pressed("art_style"):
		_style = (_style + 1) % 3
		hero.visible = _style != 2
		_hero_3d.visible = _style != 1
	_hero_3d.move_input = hero.move_input
	_pair_focus.global_position = [(hero.global_position + _hero_3d.global_position) * 0.5,
			hero.global_position, _hero_3d.global_position][_style]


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
		for step: Array in (COMPARE_DEMO if _compare else PIXEL_DEMO if Args.has("pixel-demo") else DEMO):
			if int(step[0]) == Replay.frame:
				_demo_step(step)
		if _circle_from >= 0:
			_demo_move = Vector2.from_angle((Replay.frame - _circle_from) / CIRCLE_FRAMES * TAU)
		stick = _demo_move
	else:
		stick = Replay.move_vector()
		if Replay.just_pressed("attack"):
			_command("attack")
		if Replay.just_pressed("dodge"):
			_command("dodge")
		for pair: Array in [["art_heavy", "heavy_attack"], ["art_special", "special"], ["art_form", "form_shift"], ["art_hurt", "hurt"]]:
			if Input.is_action_just_pressed(pair[0]):
				_command(pair[1])
		if Input.is_action_just_pressed("art_zoom"):
			_zoomed = not _zoomed
	hero.move_input = (rig.ground_right() * stick.x + rig.ground_forward() * stick.y).limit_length(1.0)
	if _compare:
		_step_compare()
	if _pixel:  # whole-pixel scales only: no lerp, so art pixels never land on fractional screen pixels
		rig.camera.size = hero.sprite.pixel_camera_size(_pixel_scale(), get_viewport().get_visible_rect().size.y)
	else:
		rig.camera.size = lerpf(rig.camera.size, 4.4 if _zoomed else 6.8, 0.12)
	# camera shake: deterministic, decays each tick
	_shake = maxf(_shake - 0.02, 0.0)
	rig.camera.h_offset = sin(Replay.frame * 1.9) * _shake * 0.5
	rig.camera.v_offset = cos(Replay.frame * 2.3) * _shake * 0.4 + (0.55 if _zoomed else 0.3)
	if _compare:
		_hud.text = "SERIS VAUN: STYLE TEST    %s    %d FPS\nWASD move · L scythe · Tab both / pixel / low-poly · Z zoom · Q/E camera" % [
			hero.anim.to_upper(), Engine.get_frames_per_second()]
		return
	if _pixel:
		_hud.text = "SERIS VAUN — PIXEL TEST (%s)    %s    %dx    %d FPS\nWASD move · Z 1x/2x · Q/E camera" % [
			Args.get_value("pixel").get_file(), hero.anim.to_upper(), _pixel_scale(), Engine.get_frames_per_second()]
		return
	_hud.text = "SERIS VAUN — The Lantern Warden    %s    %d FPS\n%s" % [hero.anim.to_upper(), Engine.get_frames_per_second(),
		"DEMO" if _demo else "WASD move · J/LMB light · L/RMB heavy · Space dodge · R Last Rite · F form · H hit · Q/E camera · Z close-up"]


func _command(action: String) -> void:
	hero.command(action)
	if _compare:
		_hero_3d.command(action)


func _pixel_scale() -> int:
	if _compare:
		return hero.sprite.pixel_scale_for(324.0 if _zoomed else 216.0)
	return 2 if _zoomed else 1


func _demo_step(step: Array) -> void:
	_circle_from = -1
	match step[1]:
		"circle":
			_circle_from = Replay.frame
		"move":
			_demo_move = Vector2(float(step[2][0]), float(step[2][1]))
		"stop":
			_demo_move = Vector2.ZERO
		"yaw":
			rig.yaw_index = (rig.yaw_index + int(step[2])) % 4
		"zoom":
			_zoomed = int(step[2]) == 1
		_:
			_command(step[1])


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
