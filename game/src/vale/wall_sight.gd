class_name WallSight
extends MeshInstance3D
## Shows what is solid: walls and posts near him in teal, the room each body takes up in white, red the moment one stands in
## stone. F3 in the game, or --colliders. F3 again (or --colliders=fight) adds what hurts: yellow while a blow is on its way,
## red while it counts, for him and for them; where his middle has been; and over each head what it is doing. Not drawn:
## the leap, the maul and the ultimate. With --wall-log, every tick somebody stands in stone is printed.

const FAR: float = 22.0
const WALL: Color = Color(0.25, 0.95, 0.85)
const BODY: Color = Color(1.0, 1.0, 1.0)
const BAD: Color = Color(1.0, 0.1, 0.1)

const COMING: Color = Color(1.0, 0.85, 0.2)
const PATH: Color = Color(0.55, 0.75, 1.0)

var fight: bool = false
var faults: int = 0
var _path: PackedVector3Array = []
var _seen_t: int = -1
var _words: Array[Label3D] = []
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
	m.render_priority = Material.RENDER_PRIORITY_MAX  # over the impact frames too
	material_override = m


func draw(sim: ValeSim) -> void:
	_mesh.clear_surfaces()
	if not visible:
		_say(sim, false)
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
	if fight:
		_blows(sim)
	_mesh.surface_end()
	_say(sim, fight)


## Next of: nothing, what is solid, and what hurts as well.
func turn_over() -> void:
	fight = visible and not fight
	visible = fight or not visible


func _blows(sim: ValeSim) -> void:
	if _seen_t != sim.t:
		_seen_t = sim.t
		_path.append(sim.pos)
		if _path.size() > 90:
			_path.remove_at(0)
	for i: int in range(1, _path.size()):
		if _path[i].distance_to(_path[i - 1]) < 2.0:
			_line(_path[i - 1] + Vector3.UP * 0.1, _path[i] + Vector3.UP * 0.1, PATH)
	_line(sim.pos + Vector3.UP, sim.pos + Vector3.UP + sim.facing * 1.2, PATH)
	var arts := sim as ArtsSim
	if arts != null and arts.doing.busy():
		var by := arts._reach()
		for b: ArtBlow in arts.doing.art.blows:
			if arts.doing.tick > b.last:
				continue
			var c := BAD if arts.doing.tick >= b.first else COMING
			match b.shape:
				ArtBlow.Shape.SWEEP:
					_arc(sim.pos, sim.action_face, b.reach * by, deg_to_rad(b.from_deg), deg_to_rad(b.to_deg), c)
				ArtBlow.Shape.LINE:
					_lane(sim.pos, sim.action_face, b.reach * by, b.half_width, c)
				_:
					_ring(sim.pos + sim.action_face * b.ahead, b.reach * float(sim.stats["area"]), 0.3, c)
	elif sim.action != "" and sim.action_t <= sim.action_hit + 1:
		_blow(sim as ReeveSim, BAD if sim.action_t >= sim.action_hit else COMING)
	for z: Dictionary in sim.zones:
		_ring(z["pos"], z["r"], 0.3, BAD if z["t"] + 1 >= z["len"] else COMING)
	for o: HordeSim.Foe in sim.foes:
		var f := o as ValeSim.Dead
		if f.state in ["windup", "strike"] and f.blow.has("arc"):
			var half := deg_to_rad(float(f.blow["arc"])) * 0.5
			_arc(f.pos, Vector3(f.face.x, 0, f.face.y), float(f.blow["reach"]) + 0.35, -half, half, BAD if f.state == "strike" else COMING)


## His own blows, as the rules of each count them (_reap, _act and _haul of the sims).
func _blow(sim: ReeveSim, c: Color) -> void:
	if sim == null:
		return
	var spec := sim._blow_spec()
	var reach := float(spec["reach"])
	var arc := float(spec["arc"])
	match sim.action:
		"attack" when not sim.beast:
			arc = 200.0 if sim.combo == 3 else arc
		"attack" when sim.forked:
			reach = ReeveSim.REAVE["reach"] * sim._reach()
			arc = (360.0 if sim.has("third_swing") else 80.0) if sim.combo == 3 else float(ReeveSim.REAVE["arc"])
		"attack", "heavy_attack":
			reach *= sim.stats["area"] * sim.stats["scythe_area"]
		"hew":
			_lane(sim.pos, sim.action_face, ReeveSim.SPLIT.x, ReeveSim.SPLIT.y, c)
			return
		"chain":
			_lane(sim.pos, sim.action_face, WerewolfSim.CHAIN, 0.1, c)
			return
		_:
			return
	_arc(sim.pos, sim.action_face, reach, -deg_to_rad(arc) * 0.5, deg_to_rad(arc) * 0.5, c)


func _lane(foot: Vector3, way: Vector3, far: float, half: float, c: Color) -> void:
	var side := way.cross(Vector3.UP) * half
	var o := foot + Vector3.UP
	_line(o - side, o - side + way * far, c)
	_line(o + side, o + side + way * far, c)
	_line(o - side + way * far, o + side + way * far, c)


## From `a` to `b` radians round `way`, as wide as `r`, at the height of a chest.
func _arc(foot: Vector3, way: Vector3, r: float, a: float, b: float, c: Color) -> void:
	var o := foot + Vector3.UP
	var was := o
	for i: int in 13:
		var at := o + way.rotated(Vector3.UP, lerpf(a, b, i / 12.0)) * r
		_line(was, at, c)
		was = at
	_line(was, o, c)


func _say(sim: ValeSim, on: bool) -> void:
	var said: Array = []
	if on:
		var arts := sim as ArtsSim
		var what := "%s %d" % [arts.doing.art.id, arts.doing.tick] if arts != null and arts.doing.busy() else "%s %d" % [sim.action, sim.action_t] if sim.action != "" else "changing %d" % sim.turn_t if sim.turn_t > 0 else "dodge" if sim.dash_t > 0 else "free"
		said.append([sim.pos + Vector3.UP * 2.3, "%s  %s  %.1f m/s" % ["wolf" if (sim as WerewolfSim).beast else "man", what, Vector2(sim.vel.x, sim.vel.z).length()]])
		for f: HordeSim.Foe in sim.around(sim.pos, 12.0):
			said.append([f.pos + Vector3.UP * (1.6 + f.radius * 1.4), "%s  %d hp" % [(f as ValeSim.Dead).state, f.hp]])
	while _words.size() < said.size():
		var l := Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.render_priority = Material.RENDER_PRIORITY_MAX
		l.outline_render_priority = Material.RENDER_PRIORITY_MAX - 1
		l.font_size = 64
		l.outline_size = 16
		l.pixel_size = 0.004
		add_child(l)
		_words.append(l)
	for i: int in _words.size():
		_words[i].visible = i < said.size()
		if i < said.size():
			_words[i].global_position = said[i][0]
			_words[i].text = said[i][1]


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
