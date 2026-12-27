class_name KnightsView
extends PiercedView
## One of the two new knights in the Vale, man by day and wolf by night. Standing, walking, running and the change (BodyChange); their
## blows are not made yet, so in a fight they only stand there.

var who: String
var change: BodyChange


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
	if not me().beast:
		man.sheathed = not Args.has("ready")   # he has no way of drawing it yet
	if sim.turn_t > 0 and _turn_at() < me().howl and sim.t % 2 == 0:  # it comes out of the ground round him
		var a := _rng.randf() * TAU
		_bit(sim.pos + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(0.2, 1.3) + Vector3.UP * 0.05, Vector3(0, _rng.randf_range(2.0, 5.0), 0), _rng.randf_range(0.015, 0.05), blade[1] if _rng.randf() < 0.4 else SOOT)


func _tick_rig(floor_y: float) -> void:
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
	sword.visible = true
	var k := change._k("trunk", 26.0, 12.0) if to_wolf else change._k("trunk", 14.0, 34.0)
	var there: Transform3D = hound.call("seated")
	var here: Transform3D = sword.global_transform
	sword.global_transform = Transform3D(Basis(here.basis.get_rotation_quaternion().slerp(there.basis.get_rotation_quaternion(), k)), here.origin.lerp(there.origin, k))
