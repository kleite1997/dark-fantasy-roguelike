class_name ValeView
extends HordeView
## HordeView, plus what this fight needs to be read: a glint before a blow lands, reeling foes, and her dropped mark.

const BONE_CUT: Array = [Color(1.0, 0.93, 0.82), Color(0.80, 0.30, 0.22), Color(0.30, 0.10, 0.10)]

var _glints: MultiMesh
var _mark: Node3D
var _mark_at: Vector3
var _hour_shown: int = -1


func vale() -> ValeSim:
	return sim as ValeSim


func _make_set() -> HordeSet:
	return ValeSet.new()


func _foe_mesh(kind: String) -> ArrayMesh:
	return ValeFoes.build(kind)


func _remains(kind: String) -> Array:
	return ValeFoes.TONES[kind]


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	ground.veil.set_shader_parameter("shroud", 1.0)
	_light.light_energy = 0.12  # the place has light of its own: hers would wash out her shadow
	for m: ShaderMaterial in _foe_mats:
		m.set_shader_parameter("thin", Vector3(4.5, 8.5, 0.12))
		m.set_shader_parameter("shade", Color(0.66, 0.64, 0.72))
		m.set_shader_parameter("grime", 1.0)
		m.set_shader_parameter("heat", 1.5)
	var star := LowPoly.new()
	for turn: float in [0.0, PI / 2]:
		star.at = Transform3D(Basis(Vector3.FORWARD, turn), Vector3.ZERO)
		star.cone(Vector3.ZERO, 0.12, 0.0, 0.62, 4).cone(Vector3.ZERO, 0.12, 0.0, 0.62, 4, Vector3(PI, 0, 0))
	_glints = _many(star.mesh(), _flat_colour(), 8)


func draw(delta: float, between: float, cam: Camera3D) -> void:
	super(delta, between, cam)
	_draw_hour()
	if not sim.boss_called:
		ground.veil.set_shader_parameter("open", 0.0)
	var pile := vale().pile
	if _mark != null and (pile.is_empty() or pile["pos"] != _mark_at):
		(ground as ValeSet).forget(_mark)
		_mark = null
	if _mark == null and not pile.is_empty():
		_mark = (ground as ValeSet).fallen_mark()
		_mark_at = pile["pos"]
		_mark.position = _mark_at
	_draw_glints(between, cam)


## The light moves in small steps: a few times a second, more often while it is changing hands.
func _draw_hour() -> void:
	var now := vale().clock / (3 if vale().hour() in ["dusk", "dawn"] else 30)
	if now == _hour_shown:
		return
	_hour_shown = now
	var look := ValeHours.at(vale().clock, sim.rules["hours"])
	(ground as ValeSet).light_as(look)
	for m: ShaderMaterial in _foe_mats:
		m.set_shader_parameter("heat", look["eyes"])


func _draw_zones() -> void:
	for key: int in _zone_nodes.keys():
		if not sim.zones.any(func(z: Dictionary) -> bool: return (z["foe"] as HordeSim.Foe).id == key):
			(_zone_nodes[key] as Node).queue_free()
			_zone_nodes.erase(key)
	for z: Dictionary in sim.zones:
		var id: int = (z["foe"] as HordeSim.Foe).id
		if not _zone_nodes.has(id):
			var node := MeshInstance3D.new()
			var mat := ShaderMaterial.new()
			mat.shader = preload("res://assets/shaders/vale_doom.gdshader")
			mat.set_shader_parameter("middle", z["pos"])
			mat.set_shader_parameter("reach", z["r"])
			node.mesh = ground.band(z["pos"], 0.0, z["r"])
			node.material_override = mat
			add_child(node)
			_zone_nodes[id] = node
		((_zone_nodes[id] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("grown", clampf(float(z["t"]) / float(z["len"]), 0.0, 1.0))


## The moment to dodge: a glint swells over whoever is about to strike.
func _draw_glints(between: float, cam: Camera3D) -> void:
	var n := 0
	for o: HordeSim.Foe in sim.foes:
		var f := o as ValeSim.Dead
		if f.state != "windup" or f.windup > 18 or n >= _glints.instance_count:
			continue
		var k := 1.0 - f.windup / 18.0
		var tall: float = {"husk": 1.75, "cur": 1.35, "bearer": 2.3, "warden": 3.2, "sexton": 5.0}[f.kind]
		var at := f.prev.lerp(f.pos, between) + Vector3.UP * tall + cam.global_basis.z * 0.6
		_glints.set_instance_transform(n, Transform3D(cam.global_basis.rotated(cam.global_basis.z, k * 1.6).scaled(Vector3.ONE * (0.4 + 1.1 * sin(k * PI * 0.9)) * (1.0 + tall * 0.12)), at))
		_glints.set_instance_color(n, Color(1.0, 0.92, 0.7) if k < 0.6 else Color(1.0, 0.5, 0.3))
		n += 1
	_glints.visible_instance_count = n


func tell(events: Array[Dictionary]) -> int:
	var hold := super(events)
	for e: Dictionary in events:
		match e["e"]:
			"swipe":
				_slash({"pos": e["pos"] + Vector3.UP * (0.0 if e["kind"] in ["husk", "cur"] else 0.5), "dir": e["dir"], "r": e["r"], "arc": e["arc"], "heavy": false, "tones": BONE_CUT})
			"reap":
				if e["hit"]:
					hold = maxi(hold, 5 if e["heavy"] else 2)
			"stone":
				_dust(e["pos"] + e["dir"] * 0.15, 9, Color(1.0, 0.78, 0.42), 3.0)
				_dust(e["pos"] + e["dir"] * 0.15, 7, Color(0.42, 0.40, 0.42), 1.6)
			"broken":
				_wall_ring(e["pos"], 3.4, 20, Color(1.0, 0.97, 0.82), Color(0.93, 0.7, 0.32), Color(0.42, 0.26, 0.12), 1.4)
				shake = maxf(shake, 0.5)
				hold = maxi(hold, 6)
			"perfect":
				_wall_ring(e["pos"], 4.2, 22, Color.WHITE, TEAL, Color(0.1, 0.38, 0.36), 0.7)
				hold = maxi(hold, 7)
			"healed", "woke", "recovered", "travelled":
				_wall_ring(e["pos"], 2.6, 26, Color.WHITE, TEAL, Color(0.1, 0.38, 0.36), 2.4)
				for i: int in 14:
					_dust(e["pos"], 1, TEAL, 2.0)
			"relic":
				_wall_ring(e["pos"], 3.0, 30, Color(1.0, 0.97, 0.82), Color(0.93, 0.7, 0.32), Color(0.42, 0.26, 0.12), 2.6)
			"dropped":
				_dust(e["pos"], 30, TEAL, 4.0)
				shake = 0.7
	return hold
