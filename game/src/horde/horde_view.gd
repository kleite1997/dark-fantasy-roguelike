class_name HordeView
extends Node3D
## Shows a HordeSim: Seris, the dead, souls, attacks and debris. Reads the simulation, never changes it.

const PIECES: Dictionary = {"husk": 7, "cur": 6, "bearer": 14, "lid": 16, "mourner": 12, "warden": 34, "sexton": 90}  # how many a dead one breaks into

const FOE: Shader = preload("res://assets/shaders/horde_foe.gdshader")
const FX: Shader = preload("res://assets/shaders/horde_fx.gdshader")
const SERIS: String = "res://assets/characters/seris/pixel/seris_64"
const MAX_BITS: int = 420
const ROWS: float = 360.0  # drawn rows of the 3D picture: one row is one of Seris's own pixels
const TEAL: Color = Color(0.36, 0.86, 0.7)

var sim: HordeSim
var ground: HordeSet
var hero: SpriteQuad
var shake: float = 0.0
var shake_way: Vector3      # which way what shook it was going; nothing if it had none
var numbers: Array[Dictionary] = []   # {pos, n, crit, t} read by the HUD
var _hero_right: bool = true
var _hero_back: bool = false
var _mobs: Dictionary = {}            # kind -> MultiMesh
var _foe_mats: Array[ShaderMaterial] = []
var _drawn_at: Dictionary = {}        # foe id -> where its body was drawn, for the parts drawn by themselves
var _gems: MultiMesh
var _wisps: MultiMesh
var _censers: MultiMesh
var _bits: MultiMesh
var _bit_list: Array[Dictionary] = []
var _fx: Array[Dictionary] = []       # {node, mat, t, len, kind, ...}
var _zone_nodes: Dictionary = {}      # zone -> MeshInstance3D
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _time: float = 0.0
var flow: float = 1.0              # how fast time goes for everything but him
var _light: OmniLight3D


func setup(p_sim: HordeSim) -> void:
	sim = p_sim
	_rng.seed = 4
	ground = _make_set()
	add_child(ground)
	ground.setup(sim.terrain)
	hero = SpriteQuad.new()
	hero.pixel_dir = SERIS
	hero.scene_light = true
	add_child(hero)
	hero.setup({}, 1.75)
	hero.use_free_camera()
	_light = OmniLight3D.new()  # her own soul lantern: the ground around her can always be read
	_light.light_color = Color(0.62, 0.95, 0.85)
	_light.light_energy = 0.6
	_light.omni_range = 7.5
	add_child(_light)
	for kind: String in sim.rules["foes"]:
		var mat := ShaderMaterial.new()
		mat.shader = FOE
		_foe_mats.append(mat)
		_mobs[kind] = _many(_foe_mesh(kind), mat, 260 if kind in ["husk", "cur", "bearer"] else 12, true, true)
	var soul := LowPoly.new()
	soul.cone(Vector3.ZERO, 0.17, 0.0, 0.26, 4).cone(Vector3.ZERO, 0.17, 0.0, 0.26, 4, Vector3(PI, 0, 0))
	_gems = _many(soul.mesh(), _flat_colour(), 270)
	var flame := LowPoly.new()
	flame.stone(Vector3.ZERO, Vector3.ONE * 0.15, 0.1).cone(Vector3(0, 0, -0.06), 0.13, 0.0, 0.6, 5, Vector3(-PI / 2, 0, 0))
	_wisps = _many(flame.mesh(), _flat_colour(), 80)
	var censer := LowPoly.new()
	censer.paint = Color(0.36, 0.25, 0.14)
	censer.cone(Vector3(0, -0.3, 0), 0.16, 0.32, 0.24, 6).cone(Vector3(0, 0.12, 0), 0.32, 0.05, 0.3, 6)
	censer.paint = Color(1.0, 0.66, 0.28)
	censer.cone(Vector3(0, -0.06, 0), 0.27, 0.27, 0.18, 6)
	censer.paint = Color(0.36, 0.25, 0.14)
	censer.box(Vector3(0, 0.7, 0), Vector3(0.05, 0.7, 0.05))
	_censers = _many(censer.mesh(), _flat_colour(), 24)
	var chip := LowPoly.new()
	chip.box(Vector3.ZERO, Vector3.ONE, Vector3.ZERO, 0.3)
	_bits = _many(chip.mesh(), _flat_colour(true), MAX_BITS)


func _make_set() -> HordeSet:
	return HordeSet.new()


func _flat_colour(lit: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL if lit else BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _many(mesh: Mesh, mat: Material, most: int, custom: bool = false, shadows: bool = false) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = custom
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = most
	mm.visible_instance_count = 0
	for i: int in most:
		mm.set_instance_color(i, Color.WHITE)
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = mat
	var wide := sim.terrain.half + 20.0
	node.custom_aabb = AABB(Vector3(-wide, -30, -wide), Vector3(wide * 2.0, 80, wide * 2.0))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return mm


# --- every drawn frame ----------------------------------------------------------------------------

func hero_at(between: float) -> Vector3:
	return sim.prev.lerp(sim.pos, between)


func draw(delta: float, between: float, cam: Camera3D) -> void:
	_time += delta * flow
	shake = maxf(0.0, shake - delta * 2.2)
	_draw_hero(between, cam)
	_draw_foes(between)
	_draw_small(between)
	_draw_zones()
	_step_fx(delta)
	_step_bits(delta * flow)
	ground.refresh(_time)
	if flow > 0.0:   # what hangs in the air does not go with him
		(ground.get_node("Ashes") as Node3D).position = hero_at(between) + Vector3.UP * 3.0
	(ground.get_node("Ashes") as CPUParticles3D).speed_scale = flow
	for n: Dictionary in numbers:
		n["t"] += delta
	numbers = numbers.filter(func(n: Dictionary) -> bool: return n["t"] < 0.6)
	if sim.boss_called:
		ground.veil.set_shader_parameter("open", minf(1.2, float(ground.veil.get_shader_parameter("open") if ground.veil.get_shader_parameter("open") != null else 0.0) + delta))


func _draw_hero(between: float, cam: Camera3D) -> void:
	hero.position = hero_at(between)
	_light.position = hero.position + Vector3.UP * 1.6 + cam.global_basis.z * 0.8
	var look := sim.action_face if sim.action in ["attack", "heavy_attack"] else sim.facing
	if sim.dash_t > 0:
		look = sim.dash_dir
	var right := cam.global_basis.x
	var away := Vector3(-cam.global_basis.z.x, 0, -cam.global_basis.z.z).normalized()
	if absf(look.dot(right)) > 0.2:  # she does not flip while running straight ahead
		_hero_right = look.dot(right) > 0.0
	_hero_back = look.dot(away) > (0.45 if _hero_back else 0.62)
	hero.facing_hint = right * (1.0 if _hero_right else -1.0) + away * (1.0 if _hero_back else -1.0)
	var form := "dark_" if sim.dark_t > 0 else ""
	if sim.action != "":
		var anim := sim.action if sim.busy() else form + sim.action
		if anim == "special" or anim == "dark_shift":
			hero.show_action(anim, sim.action_t, sim.action_hit, sim.action_len)
		else:
			hero.show_action(anim, sim.action_t, maxf(1.0, sim.action_hit), sim.action_len)
	elif sim.dash_t > 0:
		hero.show_action(form + "dodge", 12 - sim.dash_t, 0.0, 12.0)
	elif sim.hurt_t > 0:
		hero.show_action(form + "hurt", 14 - sim.hurt_t, 0.0, 14.0)
	elif Vector2(sim.vel.x, sim.vel.z).length() > 1.0:
		hero.show_frame(form + "run", "front", false, sim.t if sim.on_ground else 4)
	else:
		hero.show_frame(form + "idle", "front", false, sim.t)
	hero.fit_to_camera(cam, ROWS)
	hero.art_px_on_screen = get_viewport().get_visible_rect().size.y / ROWS
	var heart := hero.position + Vector3.UP * 0.9
	var spot := cam.unproject_position(heart) / get_viewport().get_visible_rect().size
	for m: ShaderMaterial in _foe_mats:
		m.set_shader_parameter("her_depth", -(cam.global_transform.affine_inverse() * heart).z - 1.0)
		m.set_shader_parameter("her_spot", spot)
	hero.set_flash(sim.hurt_t > 8)
	hero.visible = sim.iframes == 0 or sim.busy() or sim.dash_t > 0 or sim.phase != "run" or sim.hurt_t > 0 or (sim.t / 3) % 2 == 0


func _lifts(_f: HordeSim.Foe) -> float:
	return 1.0


func _stance(f: HordeSim.Foe) -> Basis:
	return Basis(Vector3.RIGHT, -f.lean)


func _draw_foes(between: float) -> void:
	var used := {}
	for f: HordeSim.Foe in sim.foes:
		var mm: MultiMesh = _mobs[f.kind]
		var i: int = used.get(f.kind, 0)
		if i >= mm.instance_count:
			continue
		used[f.kind] = i + 1
		var wind := 0.0
		if f.windup > 0:
			wind = 1.0 - f.windup / float(f.windup_len)
			wind = sin(minf(wind * 1.25, 1.0) * PI * 0.5) if wind < 0.88 else lerpf(1.0, -0.6, (wind - 0.88) / 0.12)
		var size := 1.0 + (0.12 if f.mass < 5.0 else 0.03) * (f.flash / 6.0)
		var basis := (Basis(Vector3.UP, atan2(f.face.x, f.face.y)) * _stance(f)).scaled(Vector3(size, 2.0 - size, size))
		mm.set_instance_transform(i, Transform3D(basis, f.prev.lerp(f.pos, between)))
		_drawn_at[f.id] = mm.get_instance_transform(i)
		mm.set_instance_custom_data(i, Color(f.walk, f.flash / 6.0 * (1.0 if f.mass < 5.0 else 0.3), f.rise / 30.0, wind + (10.0 if _lifts(f) < 1.0 else 0.0)))   # past 5: an arm that stays down; the shader reads both
	for kind: String in _mobs:
		(_mobs[kind] as MultiMesh).visible_instance_count = used.get(kind, 0)


func _draw_small(between: float) -> void:
	var n := mini(sim.gems.size(), _gems.instance_count)
	for i: int in n:
		var g := sim.gems[i]
		var big := 1.0 if g["v"] < 4 else 1.7 if g["v"] < 25 else 2.8
		var p: Vector3 = (g["prev"] as Vector3).lerp(g["pos"], between) + Vector3.UP * sin(_time * 3.0 + i) * 0.08
		_gems.set_instance_transform(i, Transform3D(Basis(Vector3.UP, _time * 2.0 + i).scaled(Vector3.ONE * big), p))
		_gems.set_instance_color(i, TEAL if big == 1.0 else Color(0.75, 0.95, 1.0) if big < 2.0 else Color(1.0, 0.8, 0.35))
	_gems.visible_instance_count = n
	n = mini(sim.shots.size(), _wisps.instance_count)
	for i: int in n:
		var s := sim.shots[i]
		_wisps.set_instance_transform(i, Transform3D(Basis.looking_at(-(s["dir"] as Vector3), Vector3(0.01, 1, 0)), (s["prev"] as Vector3).lerp(s["pos"], between)))
		_wisps.set_instance_color(i, Color(0.72, 1.0, 0.9) if (sim.t / 4 + i) % 2 == 0 else TEAL)
	_wisps.visible_instance_count = n
	var spots := sim.censer_spots()
	if sim.busy():
		spots.clear()
	n = mini(spots.size(), _censers.instance_count)
	for i: int in n:
		_censers.set_instance_transform(i, Transform3D(Basis(Vector3.UP, _time * 5.0).scaled(Vector3.ONE * 0.8), spots[i] + hero_at(between) - sim.pos))
		_censers.set_instance_color(i, Color.WHITE)
	_censers.visible_instance_count = n


func _draw_zones() -> void:
	for key: int in _zone_nodes.keys():
		if not sim.zones.any(func(z: Dictionary) -> bool: return (z["foe"] as HordeSim.Foe).id == key):
			(_zone_nodes[key]["node"] as Node).queue_free()
			_zone_nodes.erase(key)
	for z: Dictionary in sim.zones:
		var id: int = (z["foe"] as HordeSim.Foe).id
		if not _zone_nodes.has(id):
			var node := MeshInstance3D.new()
			node.material_override = HordeSet.glow(Color(0.86, 0.2, 0.13))
			add_child(node)
			_zone_nodes[id] = {"node": node, "step": -1}
		var step := int(8.0 * z["t"] / z["len"])
		if step != _zone_nodes[id]["step"]:
			_zone_nodes[id]["step"] = step
			var r: float = z["r"]
			var lp := ground.band(z["pos"], r - 0.18, r)
			(_zone_nodes[id]["node"] as MeshInstance3D).mesh = lp if step == 0 else _join(lp, ground.band(z["pos"], 0.0, r * step / 8.0 * 0.92))
			((_zone_nodes[id]["node"] as MeshInstance3D).material_override as StandardMaterial3D).albedo_color = Color(0.86, 0.2, 0.13) if step < 6 else Color(1.0, 0.55, 0.3)


func _join(a: ArrayMesh, b: ArrayMesh) -> ArrayMesh:
	a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b.surface_get_arrays(0))
	return a


# --- what just happened ---------------------------------------------------------------------------

## Returns how many ticks the world should hold its breath for this blow.
func tell(events: Array[Dictionary]) -> int:
	var hold := 0
	for e: Dictionary in events:
		match e["e"]:
			"hit":
				if numbers.size() < 46:
					numbers.append({"pos": e["pos"] + Vector3(_rng.randf_range(-0.4, 0.4), 1.5, _rng.randf_range(-0.4, 0.4)), "n": e["n"], "crit": e["crit"], "t": 0.0})
			"slain":
				_shatter(e)
				if e["kind"] in ["warden", "sexton"]:
					shake = 0.9
					hold = maxi(hold, 6)
					_wall_ring(e["pos"], 7.0, 26, Color(1.0, 0.95, 0.8), Color(0.95, 0.66, 0.28), Color(0.4, 0.2, 0.1))
			"reap":
				_slash(e)
				if e["hit"]:
					shake = maxf(shake, 0.45 if e["heavy"] else 0.12)
				if e["heavy"] and e["hit"]:
					hold = maxi(hold, 3)
			"ring":
				_wall_ring(e["pos"], e["r"], 24 if not e["big"] else 34, Color(1.0, 0.97, 0.82), Color(0.93, 0.7, 0.32), Color(0.42, 0.26, 0.12), 0.9 if not e["big"] else 2.0)
				shake = maxf(shake, 0.12 if not e["big"] else 0.5)
			"last_cut":
				_wall_ring(e["pos"], e["r"], 30, Color(0.94, 1.0, 0.95), TEAL, Color(0.1, 0.38, 0.36), 2.4)
				shake = 1.0
				hold = maxi(hold, 5)
			"cut":
				_slash({"pos": e["pos"], "dir": Vector3.FORWARD.rotated(Vector3.UP, _rng.randf() * TAU), "r": 7.0, "arc": 2.6, "heavy": true})
				shake = maxf(shake, 0.3)
			"thorns":
				_thorns(e["pos"], e["r"])
			"slam":
				_wall_ring(e["pos"], e["r"] * 1.15, 22, Color(1.0, 0.9, 0.75), Color(0.75, 0.36, 0.2), Color(0.25, 0.13, 0.1), 1.0)
				_dust(e["pos"], 26, Color(0.34, 0.31, 0.27), 7.0)
				shake = maxf(shake, 0.6)
			"hurt":
				shake = maxf(shake, 0.4)
			"land":
				_dust(e["pos"], 7, Color(0.4, 0.38, 0.33), 2.6)
			"dash":
				_dust(e["pos"], 9, Color(0.4, 0.38, 0.33), 3.0)
			"bell":
				_wall_ring(e["pos"], 12.0, 40, Color(1.0, 0.97, 0.82), Color(0.93, 0.7, 0.32), Color(0.42, 0.26, 0.12), 2.0)
				shake = maxf(shake, 0.4)
			"level", "breath":
				_wall_ring(e["pos"], 2.6, 24, Color(1, 1, 1), TEAL, Color(0.1, 0.38, 0.36), 2.6)
			"boss", "call":
				shake = 0.9
				_dust(e["pos"], 30, Color(0.3, 0.28, 0.25), 8.0)
			"spark":
				_dust(e["pos"], 4, TEAL, 3.0)
	return hold


func _foe_mesh(kind: String) -> ArrayMesh:
	return HordeFoes.build(kind)


func _remains(kind: String) -> Array:
	return {"cur": [HordeFoes.BONE, HordeFoes.FLESH], "bearer": [HordeFoes.IRON, HordeFoes.CLOTH, HordeFoes.FLESH],
		"warden": [HordeFoes.IRON, HordeFoes.GOLD]}.get(kind, [HordeFoes.RAG, HordeFoes.CLOTH, HordeFoes.BONE])


func _shatter(e: Dictionary) -> void:
	var tones := _remains(e["kind"])
	var many: int = PIECES[e["kind"]]
	var push: Vector3 = e["push"]
	for i: int in many:
		var size := _rng.randf_range(0.09, 0.22) * (1.5 if many > 10 else 1.0)
		_bit(e["pos"] + Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf_range(0.3, 1.5), _rng.randf_range(-0.3, 0.3)),
			push * _rng.randf_range(0.5, 1.3) + Vector3(_rng.randf_range(-2, 2), _rng.randf_range(2.5, 6.5), _rng.randf_range(-2, 2)), size, tones[i % tones.size()])
	for i: int in 3:
		_bit(e["pos"] + Vector3.UP, Vector3(_rng.randf_range(-1, 1), _rng.randf_range(3, 5), _rng.randf_range(-1, 1)), 0.1, TEAL)


func _dust(at: Vector3, many: int, tone: Color, speed: float) -> void:
	for i: int in many:
		var a := _rng.randf() * TAU
		_bit(at + Vector3.UP * 0.15, Vector3(cos(a), 0, sin(a)) * speed * _rng.randf_range(0.4, 1.0) + Vector3.UP * _rng.randf_range(1.0, 3.5), _rng.randf_range(0.08, 0.2), tone * _rng.randf_range(0.8, 1.2))


func _bit(at: Vector3, v: Vector3, size: float, tone: Color) -> void:
	if _bit_list.size() >= MAX_BITS:
		_bit_list.pop_front()
	_bit_list.append({"p": at, "v": v, "s": size, "c": Color(tone.r, tone.g, tone.b), "t": _rng.randf_range(0.7, 1.3), "r": Vector3(_rng.randf(), _rng.randf(), _rng.randf()) * 6.0})


func _step_bits(delta: float) -> void:
	for b: Dictionary in _bit_list:
		b["t"] -= delta
		b["v"].y -= 20.0 * delta
		b["p"] += b["v"] * delta
		var h: float = sim.terrain.height(b["p"].x, b["p"].z) + b["s"] * 0.4
		if b["p"].y < h:
			b["p"].y = h
			b["v"] = Vector3(b["v"].x * 0.45, absf(b["v"].y) * 0.32, b["v"].z * 0.45)
			b["r"] *= 0.6
	_bit_list = _bit_list.filter(func(b: Dictionary) -> bool: return b["t"] > 0.0)
	for i: int in _bit_list.size():
		var b := _bit_list[i]
		var s: float = b["s"] * minf(1.0, b["t"] * 4.0)
		_bits.set_instance_transform(i, Transform3D(Basis.from_euler((b["r"] as Vector3) * (1.5 - b["t"])).scaled(Vector3.ONE * s), b["p"]))
		_bits.set_instance_color(i, b["c"])
	_bits.visible_instance_count = _bit_list.size()


func _fx_node(mesh: Mesh, core: Color, body: Color, tail: Color) -> Dictionary:
	var mat := ShaderMaterial.new()
	mat.shader = FX
	mat.set_shader_parameter("core", core)
	mat.set_shader_parameter("body", body)
	mat.set_shader_parameter("tail", tail)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return {"node": node, "mat": mat, "t": 0.0}


## A crescent at waist height, as wide as the scythe really reaches.
func _slash(e: Dictionary) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dir: Vector3 = e["dir"]
	var mid := atan2(dir.x, dir.z)
	var arc: float = e["arc"]
	var r: float = e["r"]
	var steps := 18
	for i: int in steps:
		for c: Array in [[i, 0], [i, 1], [i + 1, 1], [i, 0], [i + 1, 1], [i + 1, 0]]:
			var k := float(c[0]) / steps
			var a := mid + (k - 0.5) * arc
			var thick := sin(k * PI) * r * 0.27 + 0.05
			st.set_uv(Vector2(k, float(c[1])))
			st.add_vertex(Vector3(sin(a), 0, cos(a)) * (r - (thick if c[1] == 1 else 0.0)) + Vector3.UP * (0.55 + 0.35 * (k - 0.5)))
	var tones: Array = e.get("tones", [Color(0.94, 1.0, 0.95), TEAL, Color(0.1, 0.38, 0.36)])
	var fx := _fx_node(st.commit(), tones[0], tones[1], tones[2])
	fx.merge({"len": 13.0 if e["heavy"] else 10.0, "kind": "slash"})
	(fx["node"] as Node3D).position = e["pos"]
	_fx.append(fx)


## A low wall of light rolling outwards: reads on slopes, where a flat ring would sink in.
func _wall_ring(at: Vector3, r: float, ticks: int, core: Color, body: Color, tail: Color, tall: float = 1.2) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in 36:
		for c: Array in [[i, 0], [i, 1], [i + 1, 1], [i, 0], [i + 1, 1], [i + 1, 0]]:
			var a: float = TAU * c[0] / 36.0
			st.set_uv(Vector2(c[0] / 12.0, float(c[1])))
			st.add_vertex(Vector3(sin(a), 0, cos(a)) * (1.0 - 0.10 * c[1]) + Vector3.UP * c[1])
	var fx := _fx_node(st.commit(), core, body, tail)
	fx.merge({"len": float(ticks), "kind": "ring", "r": r, "tall": tall})
	(fx["node"] as Node3D).position = at
	(fx["node"] as Node3D).scale = Vector3(0.1, tall, 0.1)
	_fx.append(fx)


func _thorns(at: Vector3, r: float) -> void:
	var lp := LowPoly.new()
	for i: int in 9:
		var a := i * 2.4
		var d := r * sqrt((i + 0.3) / 9.0) * 0.9
		var foot := Vector3(sin(a) * d, -0.2, cos(a) * d)
		lp.paint = HordeFoes.BONE if i % 3 != 0 else Color(0.5, 0.9, 0.78)
		lp.cone(foot, 0.2, 0.0, _rng.randf_range(1.2, 2.2) * (1.2 - 0.4 * d / r), 4, Vector3(cos(a), 0, -sin(a)) * 0.35)
	var node := MeshInstance3D.new()
	node.mesh = lp.mesh()
	node.material_override = _flat_colour(true)
	add_child(node)
	node.position = at
	_fx.append({"node": node, "mat": null, "t": 0.0, "len": 34.0, "kind": "thorns"})
	_dust(at, 6, Color(0.36, 0.33, 0.28), 3.0)


func _step_fx(delta: float) -> void:
	for f: Dictionary in _fx:
		f["t"] += delta * 60.0
		var k: float = f["t"] / f["len"]
		var node: Node3D = f["node"]
		match f["kind"]:
			"ring":
				var out := 1.0 - pow(1.0 - minf(k, 1.0), 2.4)
				node.scale = Vector3(maxf(0.05, f["r"] * out), f["tall"], maxf(0.05, f["r"] * out))
				(f["mat"] as ShaderMaterial).set_shader_parameter("age", k)
			"slash":
				(f["mat"] as ShaderMaterial).set_shader_parameter("age", k)
			"thorns":
				var up := minf(1.0, k * 7.0) if k < 0.6 else maxf(0.02, 1.0 - (k - 0.6) / 0.4)
				node.scale = Vector3(1, up * (1.0 + 0.25 * maxf(0.0, 1.0 - k * 9.0)), 1)
		if k >= 1.0:
			node.queue_free()
	_fx = _fx.filter(func(f: Dictionary) -> bool: return f["t"] < f["len"])
