class_name TollView
extends HeroView
## The Bell-ringer's fight, seen.

const BRASS: Array = [Color(1.0, 0.97, 0.82), Color(0.93, 0.7, 0.32), Color(0.42, 0.26, 0.12)]

var _marks: MultiMesh
var _great: Array[Dictionary] = []
var _great_mesh: ArrayMesh


func _make_rig() -> HeroRig:
	var r := HeroRinger.new()
	r.sim = sim as TollSim
	return r


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	var m := LowPoly.new()
	m.paint = Color(1.0, 0.74, 0.28)
	HeroRinger.bell(m, 0.9)
	_marks = _many(m.mesh(), _flat_colour(), 24)
	var g := LowPoly.new()
	g.paint = Color(0.40, 0.62, 0.52)
	HeroRinger.bell(g, 9.0)
	g.paint = Color(1.0, 0.72, 0.26, 0.0)
	g.cone(Vector3(0, 0.0, 0), 2.32, 2.30, 0.16, 9).cone(Vector3(0, 0.95, 0), 1.76, 1.74, 0.10, 9).cone(Vector3(0, 2.35, 0), 1.41, 1.39, 0.10, 9)
	_great_mesh = g.mesh()


func _move_now() -> String:
	return "seventh" if sim.action == "seventh" else ""


func _smearing() -> bool:
	return sim.action == "attack" and absi(sim.action_t - sim.action_hit) < 5 or sim.action == "seventh" and sim.action_t >= 27 and sim.action_t < 35


func draw(delta: float, between: float, cam: Camera3D) -> void:
	super(delta, between, cam)
	var n := 0
	for f: HordeSim.Foe in sim.foes:
		if f.id in (sim as TollSim).marked and n < 24:
			var tall := 2.05 if f.kind != "bearer" else 2.9
			_marks.set_instance_transform(n, Transform3D(Basis(Vector3.BACK, 0.5 * sin(_time * 7.0 + f.id)).scaled(Vector3.ONE * 0.65), f.prev.lerp(f.pos, between) + Vector3.UP * tall))
			_marks.set_instance_color(n, Color.WHITE)
			n += 1
	_marks.visible_instance_count = n
	for g: Dictionary in _great:
		g["t"] += delta * 60.0
		var k: float = g["t"]
		var node: Node3D = g["node"]
		node.position = g["pos"] + Vector3.UP * (maxf(0.0, 1.0 - pow(k / 9.0, 2.0)) * 11.0 + (0.35 * absf(sin((k - 9.0) * 0.35)) * exp(-(k - 9.0) * 0.12) if k > 9.0 else 0.0))
		node.scale = Vector3.ONE * float(g["size"]) * (1.0 if k < 46.0 else maxf(0.01, 1.0 - (k - 46.0) / 10.0))
		if k >= 9.0 and not g["rang"]:
			g["rang"] = true
			_wall_ring(g["pos"], 6.5, 34, BRASS[0], BRASS[1], BRASS[2], 2.2)
			_slabs(g["pos"], 14)
			_dust(g["pos"], 24, Color(0.42, 0.38, 0.33), 7.0)
			shake = 1.0
			_impact_at(g["pos"] + Vector3.UP * 1.5)
		if k > 56.0:
			node.queue_free()
	_great = _great.filter(func(g: Dictionary) -> bool: return g["t"] <= 56.0)


func tell(events: Array[Dictionary]) -> int:
	var hold := super(events)
	for e: Dictionary in events:
		match e["e"]:
			"toll":
				(rig as HeroRinger).rung()
				if e["n"] > 0:
					_wall_ring(e["pos"], 2.6 + 0.55 * e["n"], 20 + e["n"], BRASS[0], BRASS[1], BRASS[2], 0.45 + 0.09 * e["n"])
					shake = maxf(shake, 0.15 + 0.07 * e["n"])
				if e["hit"]:
					hold = maxi(hold, 2 + e["n"] / 2)
			"seventh":
				_wall_ring(e["pos"], 9.0, 40, BRASS[0], BRASS[1], BRASS[2], 1.4)
				_slabs(e["pos"], 10)
				shake = 0.9
				hold = maxi(hold, 6)
				var made := 0
				for at: Vector3 in e["falls"]:
					if made >= 4:
						break
					made += 1
					var node := MeshInstance3D.new()
					node.mesh = _great_mesh
					var mat := ShaderMaterial.new()
					mat.shader = preload("res://assets/shaders/vale_hero.gdshader")
					node.material_override = mat
					node.position = at + Vector3.UP * 11.0
					add_child(node)
					_great.append({"node": node, "pos": at, "t": 0.0, "rang": false, "size": 0.62 if made > 1 else 0.8})
	return hold
