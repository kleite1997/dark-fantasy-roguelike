extends Node3D
## M1 Combat Lab scene: one test fight, five switchable combat variants (A-E) and the Omen layer (F).
## `-- --mode=A|B|C|D|E` picks the starting variant, `-- --omen` starts with Omen on.
## F5..F9 restart the fight in variant A..E, F2 restarts the same one, O toggles Omen.

var rig: CameraRig
var world: CombatWorld
var overlay: OrderOverlay
var hud: LabHud
var mode_code: String = "A"
var omen: bool = false
var fights: int = 0


func _ready() -> void:
	LookTest.aim(Args.get_value("look", ""))
	rig = CameraRig.new()
	rig.name = "CameraRig"
	add_child(rig)
	LookTest.frame(Args.get_value("look", ""), rig)
	hud = LabHud.new()
	add_child(hud)
	hud.visible = not Args.has("clean")  # pictures without text
	mode_code = Args.get_value("mode", "A").to_upper()
	omen = Args.has("omen")
	_start_fight()


static func make_mode(c: String) -> LabMode:
	match c:
		"B":
			return ModeDilation.new()
		"C":
			return ModeExecution.new()
		"D":
			return ModeLive.new()
		"E":
			return ModeAnchors.new()
	return ModePause.new()


func _start_fight() -> void:
	if world != null:
		world.queue_free()
		remove_child(world)
	if overlay != null:
		remove_child(overlay)
		overlay.queue_free()
	world = CombatWorld.new()
	world.name = "World%d" % fights
	add_child(world)
	world.add_to_group("state_dump")
	world.setup(rig, make_mode(mode_code), omen)
	var dressing := ArtSet.new()
	dressing.name = "ArtSet"
	dressing.for_fight = true
	world.add_child(dressing)
	dressing.setup(world.arena)
	if Args.has("look"):
		LookTest.dress(Args.get_value("look"), world, dressing)
	_match_pixels()
	rig.target = world.controlled()
	overlay = OrderOverlay.new()
	add_child(overlay)
	overlay.setup(world, rig.camera)
	hud.bind(world)
	fights += 1


## The world is drawn at the size of the character's art pixels, so she and the stones are made of the same squares.
func _match_pixels() -> void:
	var px := world.party[0].art_pixel_on_screen(rig.camera.size)
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
	get_viewport().scaling_3d_scale = 1.0 / px
	rig.pixel_step = rig.camera.size * px / get_viewport().get_visible_rect().size.y


func _physics_process(_delta: float) -> void:
	var codes := {"mode_a": "A", "mode_b": "B", "mode_c": "C", "mode_d": "D", "mode_e": "E"}
	for action: String in codes:
		if Replay.just_pressed(action):
			mode_code = codes[action]
			_start_fight()
			return
	if Replay.just_pressed("restart"):
		_start_fight()
		return
	if Replay.just_pressed("omen_toggle"):
		omen = not omen
		world.omen = omen
	world.mode.pre_step()
	var dt := world.mode.sim_scale()
	TimeService.set_sim_scale(dt)
	world.step(dt)
	world.mode.post_step(dt if world.result == "" else 0.0)
