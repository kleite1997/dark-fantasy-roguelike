class_name HoundView
extends HeroView
## The Hound's fight, seen.

const RED: Array = [Color(1.0, 0.93, 0.86), Color(0.92, 0.24, 0.14), Color(0.32, 0.06, 0.08)]

var blood: Array = RED   # the colours of its blows
var _marks: MultiMesh


func _make_rig() -> HeroRig:
	return HeroHound.new()


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	var m := LowPoly.new()  # one claw mark; more of them the better he smells it
	m.paint = Color(1.0, 0.20, 0.10)
	m.slab(PackedVector2Array([Vector2(-0.02, -0.17), Vector2(0.045, 0.02), Vector2(0.05, 0.17), Vector2(-0.015, 0.0)]), 0.03)
	_marks = _many(m.mesh(), _flat_colour(), 64)


func _move_now() -> String:
	return ("claw_b" if (sim as HoundSim).combo == 2 else "claw_a") if sim.action == "attack" else sim.action


func _smearing() -> bool:
	var t := sim.action_t
	return sim.action == "attack" and t >= 2 and t < 7 or sim.action == "leap" and t >= 20 and t < 24 or sim.action == "maul" and t >= 20 and t < 41 and (t - 20) % 8 < 5


func _dress() -> void:
	var s := sim as HoundSim
	rig.set("heat", s.heat)
	if s.action in ["leap", "maul"] and s.action_t > HoundSim.AIR.x and s.action_t < HoundSim.AIR.y:
		_bit(s.pos + Vector3(_rng.randf_range(-0.3, 0.3), 0.6, _rng.randf_range(-0.3, 0.3)), Vector3.UP * 0.6, 0.07, RED[1])
	elif s.heat > 0.5 and s.t % 5 == 0 and s.vel.length() > 3.0:
		_dust(s.pos, 1, Color(0.42, 0.36, 0.32), 1.6)


func draw(delta: float, between: float, cam: Camera3D) -> void:
	super(delta, between, cam)
	var n := 0
	for f: HordeSim.Foe in sim.foes:
		var many: int = (sim as HoundSim).scent.get(f.id, 0)
		var at := f.prev.lerp(f.pos, between) + Vector3.UP * (2.25 if f.kind != "bearer" else 3.0)
		for i: int in many:
			if n < _marks.instance_count:
				_marks.set_instance_transform(n, Transform3D(cam.global_basis, at + cam.global_basis.x * (i - (many - 1) * 0.5) * 0.15))
				_marks.set_instance_color(n, Color.WHITE)
				n += 1
	_marks.visible_instance_count = n


func tell(events: Array[Dictionary]) -> int:
	if events.any(func(e: Dictionary) -> bool: return e["e"] in ["leapt", "mauled"]):
		events = events.filter(func(e: Dictionary) -> bool: return e["e"] != "broken")
	var hold := super(events)
	for e: Dictionary in events:
		match e["e"]:
			"clawed":
				if e["hit"]:
					_dust(e["pos"] + e["dir"] * 1.1 + Vector3.UP * 0.9, 5, RED[1], 4.5)
					hold = maxi(hold, _landed(HitImpact.LIGHT, e, events, e["pos"] + e["dir"] * 1.2 + Vector3.UP * 1.0))
			"leapt":
				_wall_ring(e["pos"], 2.6, 18, blood[0], blood[1], blood[2], 0.9)
				_dust(e["pos"], 14, Color(0.42, 0.36, 0.32), 5.0)
				hold = maxi(hold, _landed(HitImpact.HEAVY, e, events, e["pos"] + Vector3.UP))
			"mauled":
				_dust(e["pos"] + Vector3.UP * 1.7, 12, RED[1], 6.0)
				hold = maxi(hold, _landed(HitImpact.LAST if e["n"] == 3 else HitImpact.LIGHT, e, events, e["pos"] + Vector3.UP * 1.5) + e["n"] - 1)
				if e["n"] == 3:
					_wall_ring(e["pos"], 4.2, 24, blood[0], blood[1], blood[2], 1.2)
			"fed":
				_dust(e["pos"] + Vector3.UP, 16, RED[1], 7.0)
				if e["jaws"]:
					_impact_at(e["pos"] + Vector3.UP)
				hold = maxi(hold, 6 if e["jaws"] else 4)
	return hold
