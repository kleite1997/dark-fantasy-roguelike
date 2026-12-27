class_name HeroView
extends ValeView
## The Vale with one of the candidate heroes in it instead of Seris.

var rig: HeroRig
var _was: int = -1
var _yaw: float = 0.0
var _behind: float = 0.0      # ticks the body is still behind the game while it catches up
var _flash: ColorRect
var _flash_t: int = 0
var _flash_at: Vector3


func _make_rig() -> HeroRig:
	return null


## The move the rig should show now.
func _move_now() -> String:
	return ""


func _move_tick() -> float:
	return sim.action_t


func _dress() -> void:
	pass


func _smearing() -> bool:
	return sim.action != ""


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	hero.visible = false
	rig = _make_rig()
	add_child(rig)
	var layer := CanvasLayer.new()
	layer.layer = 0
	add_child(layer)
	_flash = ColorRect.new()
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/vale_impact.gdshader")
	_flash.material = mat
	_flash.visible = false
	layer.add_child(_flash)
	_yaw = atan2(sim.facing.x, sim.facing.z)
	if Args.has("near"):  # a closer camera must not thin out everyone
		for m: ShaderMaterial in _foe_mats:
			m.set_shader_parameter("thin", Vector3(1.6, 3.0, 0.12))
			m.set_shader_parameter("her_ring", Vector2(0.05, 0.15))


func _draw_hero(between: float, cam: Camera3D) -> void:
	super(between, cam)
	hero.visible = false
	var now := hero_at(between)
	_impact(cam)
	if sim.t != _was:   # the body lives in ticks, not in drawn frames: one for each the game has gone, however many fit in a frame
		var ticked := clampi(sim.t - _was, 1, 6) if _was >= 0 else 1
		_was = sim.t
		var ticks := float(sim.rules["player"]["dash"]["ticks"])
		rig.dashing = clampf(1.0 - (sim.dash_t - 1) / ticks, 0.05, 1.0) if sim.dash_t > 0 else 0.0
		rig.struck = pow(sim.hurt_t / 14.0, 1.5)
		var look := sim.dash_dir if sim.dash_t > 0 else sim.action_face if sim.action != "" else sim.facing
		var from := rig.global_position if rig.global_position.distance_to(now) < 3.0 else now
		for i: int in ticked:
			_yaw = lerp_angle(_yaw, atan2(look.x, look.z), 0.5 if sim.dash_t > 0 else 0.25)
			rig.global_position = from.lerp(now, float(i + 1) / ticked)
			rig.global_basis = Basis(Vector3.UP, _yaw)
			_behind = float(ticked - 1 - i)
			rig.hangs = _behind < 2.0   # down to 30 frames a second the cloth misses nothing
			_dress()
			_tick_rig(sim.terrain.height(rig.global_position.x, rig.global_position.z))
	rig.fade(_smearing())


func _tick_rig(floor_y: float) -> void:
	rig.tick(_move_now(), maxf(0.0, _move_tick() - _behind), Vector2(sim.vel.x, sim.vel.z).length(), floor_y)


## Two drawn frames in two tones where the worst of it lands. `--no-flash` leaves them out.
func _impact(cam: Camera3D) -> void:
	_flash.visible = _flash_t > 0 and not Args.has("no-flash")
	if _flash_t <= 0:
		return
	var mat := _flash.material as ShaderMaterial
	mat.set_shader_parameter("turned", _flash_t <= 2)
	mat.set_shader_parameter("rows", ROWS)
	mat.set_shader_parameter("middle", cam.unproject_position(_flash_at) / get_viewport().get_visible_rect().size)
	_flash_t -= 1


func _impact_at(at: Vector3) -> void:
	_flash_at = at
	_flash_t = 4


func _slabs(at: Vector3, many: int = 16) -> void:
	for i: int in many:
		var a := TAU * i / many
		var out := Vector3(sin(a), 0, cos(a))
		_bit(at + out * 0.6 + Vector3.UP * 0.1, out * _rng.randf_range(2.0, 5.0) + Vector3.UP * _rng.randf_range(4.0, 8.5), _rng.randf_range(0.10, 0.25), Color(0.20, 0.19, 0.21) * _rng.randf_range(0.8, 1.15))


func _draw_glints(between: float, cam: Camera3D) -> void:
	super(between, cam)
	if Args.has("near"):
		for i: int in _glints.visible_instance_count:
			var t := _glints.get_instance_transform(i)
			_glints.set_instance_transform(i, Transform3D(t.basis * 0.5, t.origin))


func tell(events: Array[Dictionary]) -> int:
	if Args.has("log"):
		for e: Dictionary in events:
			if e["e"] in ["grave_set", "taken", "grave_home", "grave_down", "grave_shut", "lid_stops", "all_torn", "toll", "seventh", "lost_count", "leapt", "mauled", "fed", "sewn", "hauled", "worn", "shed", "stone", "gored", "slammed", "snared", "wrenched", "cracked", "changed", "howled"]:
				print("EV F%d L%d %s %s" % [Engine.get_process_frames(), sim.t, e["e"], str((e["falls"] as Array).size() if e.has("falls") else e.get("n", e.get("hit", "")))])
	return super(events)
