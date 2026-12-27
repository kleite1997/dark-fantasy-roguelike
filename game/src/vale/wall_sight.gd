class_name WallSight
extends MeshInstance3D
## Shows what is solid: walls and posts near him in teal, the room each body takes up in white, red the moment one stands in
## stone. F3 in the game, or --colliders. With --wall-log, every tick somebody stands in stone is printed.

const FAR: float = 22.0
const WALL: Color = Color(0.25, 0.95, 0.85)
const BODY: Color = Color(1.0, 1.0, 1.0)
const BAD: Color = Color(1.0, 0.1, 0.1)

var faults: int = 0
var _mesh: ImmediateMesh = ImmediateMesh.new()


func _init() -> void:
	mesh = _mesh
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.no_depth_test = true
	m.disable_fog = true
	material_override = m


func draw(sim: ValeSim) -> void:
	_mesh.clear_surfaces()
	if not visible:
		return
	var land := sim.vale()
	_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	for b: Dictionary in land.blocks + land.solids:
		var o: Vector3 = b["pos"]
		if Vector2(o.x - sim.pos.x, o.z - sim.pos.z).length() > FAR + maxf(b["half"].x, b["half"].y):
			continue
		var h: Vector2 = b["half"]
		var corners: Array[Vector2] = [Vector2(-h.x, -h.y), Vector2(h.x, -h.y), h, Vector2(-h.x, h.y)]
		for i: int in 4:
			var a := corners[i]
			var c := corners[(i + 1) % 4]
			for y: float in [maxf(b["base"], land.height(o.x, o.z) + 0.05), minf(b["top"], sim.pos.y + 6.0)]:
				_line(Vector3(o.x + a.x, y, o.z + a.y), Vector3(o.x + c.x, y, o.z + c.y), WALL)
			_line(Vector3(o.x + a.x, b["base"], o.z + a.y), Vector3(o.x + a.x, minf(b["top"], sim.pos.y + 6.0), o.z + a.y), WALL)
	for o: Dictionary in land.rounds + land.posts:
		if sim.pos.distance_to(o["pos"]) < FAR:
			_ring(o["pos"], o["r"], minf(float(o.get("tall", 3.0)), 5.0), WALL)
	_ring(sim.pos, float(sim.rules["player"]["radius"]), 1.7, BODY if land.fits(sim.pos, 0.3, 0.65) else BAD)
	for part: Vector2 in sim._length():
		_ring(sim.pos + sim.facing * part.x, part.y, 1.0, BODY)
	for f: HordeSim.Foe in sim.foes:
		if f.pos.distance_to(sim.pos) < FAR:
			_ring(f.pos, f.radius * 0.8, 1.7, BODY if land.fits(f.pos, f.radius * 0.6, 0.75) else BAD)
	_mesh.surface_end()


## Called every tick, drawn or not.
func watch(sim: ValeSim) -> void:
	var land := sim.vale()
	if not land.fits(sim.pos, 0.3, 0.65):
		faults += 1
		print("WALL t=%d he stands %.2f m in stone at %s, doing '%s'" % [sim.t, land._worst(sim.pos, 0.4, 0.65)["deep"], sim.pos, sim.action])
	for f: HordeSim.Foe in sim.foes:
		if not f.dead and f.pos.distance_to(sim.pos) < FAR and not land.fits(f.pos, f.radius * 0.6, 0.75):
			faults += 1
			print("WALL t=%d %s %d stands in stone at %s, %s" % [sim.t, f.kind, f.id, f.pos, (f as ValeSim.Dead).state])


func _line(a: Vector3, b: Vector3, c: Color) -> void:
	_mesh.surface_set_color(c)
	_mesh.surface_add_vertex(a)
	_mesh.surface_set_color(c)
	_mesh.surface_add_vertex(b)


func _ring(foot: Vector3, r: float, tall: float, c: Color) -> void:
	for i: int in 12:
		var a := Vector3(sin(TAU * i / 12.0), 0, cos(TAU * i / 12.0)) * r
		var b := Vector3(sin(TAU * (i + 1) / 12.0), 0, cos(TAU * (i + 1) / 12.0)) * r
		_line(foot + a + Vector3.UP * 0.05, foot + b + Vector3.UP * 0.05, c)
		_line(foot + a + Vector3.UP * tall, foot + b + Vector3.UP * tall, c)
		if i % 4 == 0:
			_line(foot + a, foot + a + Vector3.UP * tall, c)
