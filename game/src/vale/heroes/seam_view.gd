class_name SeamView
extends HeroView
## The Seamstress's fight, seen: the thread is one red line through all of them, slack until she pulls.

const RED: Array = [Color(1.0, 0.94, 0.90), Color(0.95, 0.20, 0.17), Color(0.34, 0.05, 0.08)]

var _pins: MultiMesh
var _line: ImmediateMesh = ImmediateMesh.new()
var _hum: float = 0.0          # how hard the thread shakes


func _make_rig() -> HeroRig:
	return HeroSeamstress.new()


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	var m := LowPoly.new()
	HeroSeamstress.needle(m)
	_pins = _many(m.mesh(), _flat_colour(), 16)
	var node := MeshInstance3D.new()
	node.mesh = _line
	node.material_override = _flat_colour()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = HeroRig.WIDE
	add_child(node)


func _move_now() -> String:
	return {"attack": "throw", "heavy_attack": "haul"}.get(sim.action, "")


func _smearing() -> bool:
	return sim.action == "attack" and sim.action_t >= 7 and sim.action_t < 13


func _heart(f: HordeSim.Foe, between: float) -> Vector3:
	return f.prev.lerp(f.pos, between) + Vector3.UP * (1.15 if f.kind != "cur" else 0.8) * (1.35 if f.kind == "bearer" else 1.0)


func draw(delta: float, between: float, cam: Camera3D) -> void:
	super(delta, between, cam)
	var s := sim as SeamSim
	var r := rig as HeroSeamstress
	_hum = maxf(0.0, _hum - delta * 2.2)
	var pulling := s.action == "heavy_attack"
	var tight := smoothstep(10.0, 24.0, s.action_t) if pulling else 0.0
	_line.clear_surfaces()
	_line.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_thread(r.hands[0], r.left, 0.10, cam)
	_thread(r.left, r.hands[1], 0.16, cam)
	var n := 0
	var last := r.hands[0]
	for f: ValeSim.Dead in s.seam:
		var at := _heart(f, between)
		_thread(last, at, (1.0 - tight) * minf(1.1, last.distance_to(at) * 0.13), cam)
		last = at
		var way := Vector3(sin(f.id * 1.7), -0.5, cos(f.id * 1.7)).normalized()
		_pins.set_instance_transform(n, Transform3D(HeroRig._hang(Vector3.ZERO, way, Vector3.RIGHT).basis, at - way * 0.30))
		_pins.set_instance_color(n, Color.WHITE)
		n += 1
	if pulling and not s.seam.is_empty():
		_thread(last, r.hands[1], 0.0, cam)
	for d: Dictionary in s.needles:
		var at: Vector3 = d["prev"].lerp(d["pos"], between)
		_thread(last, at, 0.05, cam)
		_pins.set_instance_transform(n, Transform3D(HeroRig._hang(Vector3.ZERO, d["dir"], Vector3.UP).basis * 1.25, at))
		_pins.set_instance_color(n, Color.WHITE)
		n += 1
	_line.surface_end()
	_pins.visible_instance_count = n


func _thread(a: Vector3, b: Vector3, slack: float, cam: Camera3D) -> void:
	var steps := 12
	var was := a
	for i: int in range(1, steps + 1):
		var k := float(i) / steps
		var bow := sin(k * PI)
		var at := a.lerp(b, k) + Vector3.DOWN * slack * bow + cam.global_basis.y * sin(_time * 90.0 + k * 9.0) * 0.09 * _hum * bow
		var side := (at - was).cross(cam.global_basis.z).normalized() * 0.021
		for v: Vector3 in [was - side, was + side, at + side, was - side, at + side, at - side]:
			_line.surface_set_color(Color(1.0, 0.13, 0.11))
			_line.surface_add_vertex(v)
		was = at


func tell(events: Array[Dictionary]) -> int:
	if events.any(func(e: Dictionary) -> bool: return e["e"] in ["hauled", "taut"]):
		events = events.filter(func(e: Dictionary) -> bool: return e["e"] != "broken")
	var hold := super(events)
	for e: Dictionary in events:
		match e["e"]:
			"sewn":
				_dust(e["pos"], 7, RED[1], 4.5)
				shake = maxf(shake, 0.2)
				hold = maxi(hold, 3)
				_hum = 1.0
			"shared":
				for i: int in 3:
					_bit((e["from"] as Vector3).lerp(e["pos"], 0.3 * (i + 1)) + Vector3.UP * 1.1, Vector3.UP * 1.5, 0.07, RED[1])
				_dust(e["pos"] + Vector3.UP * 0.9, 3, RED[1], 3.0)
			"taut":
				_hum = 1.6
				shake = maxf(shake, 0.35)
				hold = maxi(hold, 5)
			"hauled":
				_wall_ring(e["pos"], 3.0 + 0.9 * e["n"], 30, RED[0], RED[1], RED[2], 1.2 + 0.25 * e["n"])
				_dust(e["pos"] + Vector3.UP, 10 * e["n"], RED[1], 8.0)
				_slabs(e["pos"], 14)
				shake = 1.0
				hold = maxi(hold, 9)
				_impact_at(e["pos"] + Vector3.UP * 1.2)
	return hold
