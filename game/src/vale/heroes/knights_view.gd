class_name KnightsView
extends PiercedView
## One of the two new knights in the Vale, man by day and wolf by night. Standing, walking, running and the change (BodyChange); their
## blows are not made yet, so in a fight they only stand there.

var who: String
var change: BodyChange
var _shroud: MeshInstance3D       # black fire round him while he changes, and when he means it
var _shroud_mat: ShaderMaterial
var _fire: float = 0.0
var _lean: Vector3


func _init(p_who: String) -> void:
	who = p_who


func _make_rig() -> HeroRig:
	man = HeroBare.new(who == "bare_more") if who.begins_with("bare") else HeroReeve.new() if who == "reeve" else HeroMartyr.new() if who == "martyr" else HeroVigil.new() if who == "vigil" else HeroGleaner.new()
	return man


func _make_hound() -> HeroRig:
	return WolfReeve.new() if who == "reeve" else WolfGleaner.new() if who == "gleaner" else WolfVigil.new()


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	blade = [Color(1.0, 0.90, 0.92), Color(0.74, 0.08, 0.22), Color(0.17, 0.04, 0.17)] if who != "gleaner" else [Color(1.0, 0.95, 0.84), Color(0.80, 0.34, 0.10), Color(0.22, 0.07, 0.05)]
	blood = blade
	var over := func(p: Vector3) -> float: return sim.terrain.height(p.x, p.z)
	change = BodyChange.new(man, hound)
	change.weapon = _carry
	(man as KnightRig).gait.ground = over
	(hound as WolfRig).gait.ground = over
	if who != "reeve":
		return
	_shroud_mat = ShaderMaterial.new()
	_shroud_mat.shader = preload("res://assets/shaders/vale_aura.gdshader")
	_shroud = MeshInstance3D.new()
	_shroud.mesh = HeroMartyr.shell()
	_shroud.material_override = _shroud_mat
	_shroud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shroud.custom_aabb = HeroRig.WIDE
	add_child(_shroud)


## How much of the black fire there is now. In the change it climbs with every limb and is blown out by the howl.
func _burning() -> float:
	if sim.turn_t > 0:
		var at := float(_turn_at())
		return smoothstep(4.0, 40.0, at) * (1.0 - smoothstep(150.0, 185.0, at)) if me().wants_beast() else smoothstep(4.0, 30.0, at) * (1.0 - smoothstep(110.0, 160.0, at))
	return 0.0


func _tick_shroud() -> void:
	if _shroud == null:
		return
	_fire = lerpf(_fire, _burning(), 0.18)
	_shroud.visible = _fire > 0.02
	_lean = _lean.lerp((sim.vel * -0.11).limit_length(1.0), 0.10)
	var low := rig.chest * Vector3(0, 0.4, 0) if rig.chest.origin != Vector3.ZERO else sim.pos
	var wide := 1.12 if rig == hound or _changing() else 1.0
	_shroud.global_transform = Transform3D(Basis.from_scale(Vector3(wide, clampf((low.y - rig.global_position.y) / 1.6, 0.78, 1.1), wide)), Vector3(lerpf(rig.global_position.x, low.x, 0.5), rig.global_position.y - 0.05, lerpf(rig.global_position.z, low.z, 0.5)))
	_shroud_mat.set_shader_parameter("left", _fire)
	_shroud_mat.set_shader_parameter("now", sim.t / 60.0)
	_shroud_mat.set_shader_parameter("k", 0.20 + 0.42 * _fire)
	_shroud_mat.set_shader_parameter("lean", _lean + Vector3(0.10 * sin(sim.t * 0.031), 0, 0.06 * sin(sim.t * 0.043)))


## True while he is neither one nor the other.
func _changing() -> bool:
	return sim.turn_t > 0 and _turn_at() < BodyChange.OVER


func _wear(beast: bool) -> void:
	var next: HeroRig = hound if beast else man
	if _changing():
		rig = next   # both are being drawn; which one leads makes no difference to the picture
		return
	if man.get("bare") or hound.get("bare"):
		change.finish(beast)
		rig = next
		return
	super(beast)


func _dress() -> void:
	super()
	rig.set("going", Vector3(sim.vel.x, 0, sim.vel.z))
	if who == "reeve" and rig == man and sim.action == "" and sim.turn_t == 0 and sim.dash_t == 0 and Vector2(sim.vel.x, sim.vel.z).length() > 4.0:  # the points on the stones
		var tip := man.sword * Vector3(_rng.randf_range(-0.12, 0.12), -man.long, 0)
		for i: int in 2:
			_bit(tip, -sim.vel * _rng.randf_range(0.0, 0.3) + Vector3(_rng.randf_range(-1.2, 1.2), _rng.randf_range(0.8, 3.0), _rng.randf_range(-1.2, 1.2)), _rng.randf_range(0.008, 0.022), Color(1.0, 0.72, 0.40) if i else Color(1.0, 0.93, 0.80))
	if not me().beast:
		man.sheathed = not Args.has("ready")   # he has no way of drawing it yet
	if sim.turn_t > 0 and _turn_at() < me().howl and sim.t % 2 == 0:  # it comes out of the ground round him
		var a := _rng.randf() * TAU
		_bit(sim.pos + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(0.2, 1.3) + Vector3.UP * 0.05, Vector3(0, _rng.randf_range(2.0, 5.0), 0), _rng.randf_range(0.015, 0.05), blade[1] if _rng.randf() < 0.4 else SOOT)


func _tick_rig(floor_y: float) -> void:
	_tick_shroud()
	if not _changing():
		if man.get("bare"):
			change.finish(me().beast)
			rig = hound if me().beast else man
		super(floor_y)
		return
	var at := float(_turn_at())
	hound.global_transform = rig.global_transform
	man.global_transform = rig.global_transform
	if at <= 1.0:
		(hound if me().wants_beast() else man)._time = 0
	change.step(at, me().wants_beast(), floor_y)


## The Vigil's sword never leaves the chest it is in; it only stands differently in the other one. The Gleaner's
## fork goes into the arm, and has to come out of it again.
func _carry(at: float, to_wolf: bool) -> void:
	var sword: Node3D = man._parts["sword"]
	if who == "gleaner":
		var t := change.since("arm_r")
		var left := 1.0 - smoothstep(-3.0, 9.0, t) if to_wolf else smoothstep(-6.0, 10.0, t)
		sword.visible = left > 0.03
		var hand: Transform3D = man._parts["fist_r"].global_transform
		sword.global_transform = sword.global_transform.scaled_local(Vector3(1, maxf(0.03, left), 1)) if t < 0.0 == to_wolf else Transform3D(sword.global_basis, hand * HeroPierced.PALM).scaled_local(Vector3(1, maxf(0.03, left), 1))
		return
	(hound._parts["sword"] as Node3D).visible = false
	if who == "reeve":  # it goes on his back before anything breaks, and is the last thing he takes up again
		var on := smoothstep(12.0, 24.0, at) if to_wolf else 1.0 - smoothstep(156.0, 168.0, at)
		var back: Transform3D = hound.call("seated")
		var hand_: Transform3D = sword.global_transform
		sword.visible = true
		sword.global_transform = Transform3D(Basis(hand_.basis.get_rotation_quaternion().slerp(back.basis.get_rotation_quaternion(), on)), hand_.origin.lerp(back.origin, on)).scaled_local(Vector3.ONE * lerpf(1.0, back.basis.get_scale().x, on))
		return
	sword.visible = true
	var k := change._k("trunk", 26.0, 12.0) if to_wolf else change._k("trunk", 14.0, 34.0)
	var there: Transform3D = hound.call("seated")
	var here: Transform3D = sword.global_transform
	sword.global_transform = Transform3D(Basis(here.basis.get_rotation_quaternion().slerp(there.basis.get_rotation_quaternion(), k)), here.origin.lerp(there.origin, k))
