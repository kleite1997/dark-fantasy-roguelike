class_name HordeSet
extends Node3D
## Draws a HordeTerrain: an ash valley of graves and broken gothic stone under a dead cathedral, fog, and a few warm
## lights. The mood is the brief (Keanu, 2026-12-26); every shape is our own and made of simple solids.

const CHUNK: int = 8  # terrain cells per piece, so few lights fall on each

var terrain: HordeTerrain
var bell_marks: Array[Dictionary] = []   # {ring: MeshInstance3D, bell: Node3D}
var chests: Array[Node3D] = []
var veil: ShaderMaterial
var _floor: Material
var _wall: Material
var _far: Material
var _ash: Material
var _paint: Material
var _flames: Array[Dictionary] = []


func setup(p_terrain: HordeTerrain) -> void:
	terrain = p_terrain
	_materials()
	_sky()
	_ground()
	_blocks()
	_rounds()
	_places()
	_horizon()
	_mist()


func _materials() -> void:
	_ash = _tex("ash_ground", 0.16)
	_floor = _tex("masonry_floor", 0.42)
	_wall = _tex("masonry_wall", 0.42)
	var far := StandardMaterial3D.new()  # so far off that the air has eaten the light: shapes, a little paler than the hills
	far.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	far.albedo_color = Color(0.275, 0.29, 0.295)
	far.disable_fog = true
	_far = far
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = 1.0
	paint.metallic_specular = 0.1
	_paint = paint
	for m: StandardMaterial3D in [_wall, _paint]:  # what stands between the camera and her thins out
		m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
		m.distance_fade_min_distance = 2.5
		m.distance_fade_max_distance = 7.5


func _tex(file: String, scale_: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var img := (load("res://assets/looks/%s.png" % file) as Texture2D).get_image()
	img.generate_mipmaps()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_triplanar_sharpness = 16.0
	m.uv1_scale = Vector3.ONE * scale_
	m.roughness = 1.0
	m.metallic_specular = 0.1
	return m


func _put(mesh: Mesh, mat: Material, at: Vector3 = Vector3.ZERO, turn: float = 0.0, parent: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	parent.add_child(mi)
	mi.position = at
	mi.rotation.y = turn
	return mi


func _sky() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color(0.11, 0.125, 0.15)
	sky.sky_horizon_color = Color(0.56, 0.54, 0.47)
	sky.sky_curve = 0.22
	sky.ground_horizon_color = Color(0.42, 0.42, 0.38)
	sky.ground_bottom_color = Color(0.1, 0.1, 0.11)
	sky.sun_angle_max = 0.0
	env.sky = Sky.new()
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.56, 0.61, 0.7)
	env.ambient_light_energy = 0.72
	env.fog_enabled = true
	env.fog_light_color = Color(0.31, 0.33, 0.335)
	env.fog_density = 0.019
	env.fog_sky_affect = 0.15
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.1
	env.adjustment_saturation = 0.95
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(0.93, 0.93, 0.9)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 48.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(sun)
	sun.rotation_degrees = Vector3(-34.0, 152.0, 0.0)
	var travel := -sun.global_basis.z
	SpriteQuad.key_light_dir = Vector3(travel.x, 0.0, travel.z).normalized()
	SpriteQuad.key_light_reach = Vector2(travel.x, travel.z).length() / absf(travel.y)


func _ground() -> void:
	var n := terrain.n
	for cz: int in range(0, n - 1, CHUNK):
		for cx: int in range(0, n - 1, CHUNK):
			var earth := LowPoly.new()
			var paved := LowPoly.new()
			var stones := false
			for z: int in range(cz, mini(cz + CHUNK, n - 1)):
				for x: int in range(cx, mini(cx + CHUNK, n - 1)):
					var a := _corner(x, z)
					var b := _corner(x + 1, z)
					var c := _corner(x, z + 1)
					var d := _corner(x + 1, z + 1)
					var mid := (a + d) * 0.5
					var to: LowPoly = paved if _is_paved(mid) else earth
					stones = stones or to == paved
					to.tri(a, d, b)  # the same split the simulation walks on
					to.tri(a, c, d)
			_put(earth.mesh(), _ash)
			if stones:
				_put(paved.mesh(), _floor)


func _corner(x: int, z: int) -> Vector3:
	return Vector3(x * terrain.cell - terrain.half, terrain.heights[z * terrain.n + x], z * terrain.cell - terrain.half)


## The chapel yard, and a broken road from it to the bell gate.
func _is_paved(p: Vector3) -> bool:
	var flat := Vector2(p.x, p.z)
	if flat.length() < 13.0:
		return true
	var to := Vector2(terrain.gate.x, terrain.gate.z)
	var near := Geometry2D.get_closest_point_to_segment(flat, Vector2.ZERO, to)
	return flat.distance_to(near) < 2.6 and hash(Vector2i(flat)) % 7 != 0 or flat.distance_to(to) < 6.0


func _blocks() -> void:
	for b: Dictionary in terrain.blocks:
		var lp := LowPoly.new()
		var tall: float = b["top"] - b["base"]
		var size := Vector3(b["half"].x * 2.0, tall, b["half"].y * 2.0)
		lp.box(Vector3(0, tall * 0.5, 0), size, Vector3.ZERO, 0.1)
		if b["kind"] == "terrace":  # a lip and corner stones, so the edge to jump for is easy to see
			lp.box(Vector3(0, tall - 0.13, 0), Vector3(size.x + 0.3, 0.26, size.z + 0.3), Vector3.ZERO, 0.06)
		_put(lp.mesh(), _wall, Vector3(b["pos"].x, b["base"], b["pos"].z))
	_ruin()


func _ruin() -> void:
	var ruin := LowPoly.new()  # what still stands of the chapel: beyond reach, only to look at
	ruin.at = Transform3D(Basis.IDENTITY, Vector3(-4.2, 3.4, -7.0))
	ruin.box(Vector3(-1.9, 2.0, 0), Vector3(1.3, 4.0, 1.1), Vector3.ZERO, 0.15).cone(Vector3(-1.9, 4.0, 0), 0.8, 0.04, 2.6, 4)
	ruin.box(Vector3(0.4, 0.8, 0), Vector3(1.0, 1.6, 1.0), Vector3.ZERO, 0.3)
	ruin.at = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-6.5, 2.6, 0))
	for i: int in 3:
		ruin.at.origin.z = -4.2 + i * 4.2
		ruin.arch(4.1, 4.4 - i * 0.7, 1.35, 1.0, 0.8, 1.6 * i)
	_put(ruin.mesh(), _wall)


func _rounds() -> void:
	for o: Dictionary in terrain.rounds:
		_round(o)
	for i: int in 5:  # candles left on the altar
		_flame(self, Vector3(-0.8 + i * 0.4, 1.02, -4.9 + 0.2 * (i % 2)), 0.16, 1.4 if i == 2 else 0.0, 7.0)


func _round(o: Dictionary) -> void:
	var bark := Color(0.17, 0.145, 0.135)
	var s: float = o["size"]
	var lp := LowPoly.new()
	var key := hash(o["pos"])
	match o["kind"]:
		"tree":
			lp.paint = bark
			lp.cone(Vector3(0, -0.3, 0), 0.34 * s, 0.2 * s, 2.3 * s, 5, Vector3(0.06, 0, 0.1))
			var fork := Vector3(-0.23, 1.9, 0.13) * s
			for i: int in 5:
				var turn := Vector3(0.55 + 0.12 * (key % 5), TAU * i / 5.0 + key % 6, 0.2)
				lp.cone(fork, 0.15 * s, 0.05 * s, (1.3 + 0.25 * (i % 3)) * s, 4, turn)
				var tip := fork + Basis.from_euler(turn) * Vector3(0, 1.1 * s, 0)
				lp.cone(tip, 0.07 * s, 0.0, 1.2 * s, 3, turn + Vector3(-0.7, 0.5, 0.5))
				lp.cone(tip, 0.06 * s, 0.0, 0.9 * s, 3, turn + Vector3(0.6, -0.4, -0.3))
			_put(lp.mesh(), _paint, o["pos"], o["turn"])
		"grave":
			var lean := Vector3(-0.12 + 0.05 * (key % 6), 0, -0.12 + 0.05 * (key % 5))
			if key % 4 == 0:  # a cross
				lp.box(Vector3(0, 0.7, 0) * s, Vector3(0.24, 1.7, 0.2) * s, lean, 0.05).box(Vector3(0, 1.05, 0) * s, Vector3(0.95, 0.24, 0.2) * s, lean, 0.05)
			else:
				lp.at = Transform3D(Basis.from_euler(lean), Vector3.ZERO)
				var w := 0.42 * s
				lp.slab(PackedVector2Array([Vector2(-w, -0.3), Vector2(w, -0.3), Vector2(w, 0.85 * s), Vector2(w * 0.55, 1.18 * s), Vector2(0, 1.3 * s),
					Vector2(-w * 0.55, 1.18 * s), Vector2(-w, 0.85 * s)]), 0.24 * s)
			_put(lp.mesh(), _wall, o["pos"], o["turn"])
		"rock":
			lp.stone(Vector3(0, 0.25 * s, 0), Vector3(1.05, 0.95, 0.95) * s, 0.35, key)
			_put(lp.mesh(), _wall, o["pos"], o["turn"])
		"pillar":
			var tall := 2.0 + (key % 40) * 0.1
			lp.box(Vector3(0, 0.1, 0), Vector3(1.4, 0.8, 1.4), Vector3.ZERO, 0.08).cone(Vector3(0, 0.4, 0), 0.5, 0.44, tall, 8)
			if key % 3 == 0:
				lp.box(Vector3(0, tall + 0.6, 0), Vector3(1.3, 0.45, 1.3), Vector3.ZERO, 0.08)
			_put(lp.mesh(), _wall, o["pos"], o["turn"])
		"lantern":
			lp.paint = Color(0.09, 0.085, 0.09)
			lp.cone(Vector3(0, -0.2, 0), 0.09, 0.06, 2.5, 5, Vector3(0.05, 0, 0.04)).box(Vector3(0.22, 2.2, 0), Vector3(0.6, 0.07, 0.07))
			lp.cone(Vector3(0.45, 2.02, 0), 0.24, 0.02, 0.2, 4).cone(Vector3(0.45, 1.5, 0), 0.16, 0.18, 0.08, 4)
			var post := _put(lp.mesh(), _paint, o["pos"], o["turn"])
			_flame(post, Vector3(0.45, 1.62, 0), 0.3, 1.9, 7.0)


func _flame(parent: Node3D, at: Vector3, size: float, energy: float, reach: float, color: Color = Color(1.0, 0.62, 0.3)) -> void:
	var lp := LowPoly.new()
	lp.cone(Vector3.ZERO, size * 0.36, 0.0, size, 4)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color.lerp(Color(1, 0.95, 0.7), 0.35)
	mat.disable_fog = true
	var fire := _put(lp.mesh(), mat, at, 0.0, parent)
	fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light: OmniLight3D = null
	if energy > 0.0:
		light = OmniLight3D.new()
		light.light_color = color
		light.light_energy = energy
		light.omni_range = reach
		light.distance_fade_enabled = true
		light.distance_fade_begin = 32.0
		light.distance_fade_length = 8.0
		parent.add_child(light)
		light.position = at + Vector3.UP * 0.2
		light.add_to_group("firelight")
	_flames.append({"fire": fire, "light": light, "energy": energy, "k": _flames.size() * 1.7})


func _places() -> void:
	for b: Dictionary in terrain.bells:
		_bell(b)
	for r: Dictionary in terrain.reliquaries:
		var chest := Node3D.new()
		add_child(chest)
		chest.position = r["pos"]
		chest.rotation.y = hash(r["pos"]) % 60 * 0.1
		var lp := LowPoly.new()
		lp.box(Vector3(0, 0.12, 0), Vector3(1.7, 0.5, 1.2), Vector3.ZERO, 0.08)
		_put(lp.mesh(), _wall, Vector3.ZERO, 0.0, chest)
		_close(chest)
		chests.append(chest)
	_gate()


func _bell(b: Dictionary) -> void:
	var lp := LowPoly.new()
	lp.box(Vector3(-1.2, 1.5, 0), Vector3(0.5, 3.4, 0.5), Vector3.ZERO, 0.1).box(Vector3(1.2, 1.5, 0), Vector3(0.5, 3.4, 0.5), Vector3.ZERO, 0.1)
	lp.box(Vector3(0, 3.35, 0), Vector3(3.4, 0.45, 0.6), Vector3.ZERO, 0.12)
	_put(lp.mesh(), _wall, b["pos"])
	var bronze := LowPoly.new()
	bronze.paint = Color(0.52, 0.38, 0.17)
	bronze.cone(Vector3(0, -1.0, 0), 0.62, 0.44, 0.35, 8).cone(Vector3(0, -0.65, 0), 0.44, 0.3, 0.5, 8).cone(Vector3(0, -0.15, 0), 0.3, 0.08, 0.2, 8)
	bronze.paint = Color(0.2, 0.15, 0.1)
	bronze.box(Vector3(0, -1.1, 0), Vector3(0.16, 0.3, 0.16))
	var bell := _put(bronze.mesh(), _paint, b["pos"] + Vector3.UP * 3.1)
	var ring := MeshInstance3D.new()
	add_child(ring)
	ring.material_override = glow(Color(0.95, 0.75, 0.35))
	bell_marks.append({"ring": ring, "bell": bell, "shown": -1.0})


func _close(chest: Node3D) -> void:
	var iron := LowPoly.new()
	iron.paint = Color(0.23, 0.12, 0.1)
	iron.box(Vector3(0, 0.62, 0), Vector3(1.05, 0.5, 0.66))
	iron.paint = Color(0.62, 0.46, 0.2)
	for x: float in [-0.36, 0.36]:
		iron.box(Vector3(x, 0.64, 0), Vector3(0.12, 0.58, 0.74))
	iron.paint = Color(0.23, 0.12, 0.1)
	iron.at = Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(0, 0.85, 0))
	iron.slab(PackedVector2Array([Vector2(-0.36, 0), Vector2(0.36, 0), Vector2(0, 0.34)]), 1.1)
	_put(iron.mesh(), _paint, Vector3.ZERO, 0.0, chest)
	_flame(chest, Vector3(0, 1.3, 0), 0.34, 1.3, 5.0, Color(1.0, 0.3, 0.2))


func _gate() -> void:
	var root := Node3D.new()
	add_child(root)
	root.position = terrain.gate
	root.rotation.y = atan2(-terrain.gate.x, -terrain.gate.z)
	var lp := LowPoly.new()
	lp.at = Transform3D(Basis.IDENTITY, Vector3(0, -0.5, -3.0))
	lp.arch(9.0, 11.0, 2.2, 4.4, 1.8)
	lp.at.origin.z = -2.0
	lp.arch(6.4, 9.0, 2.0, 4.4, 0.6)
	lp.at.origin = Vector3(0, 10.5, -3.0)
	lp.slab(PackedVector2Array([Vector2(-4.5, 0), Vector2(4.5, 0), Vector2(0, 6.0)]), 1.8)
	lp.at.origin = Vector3(0, -0.5, -3.0)
	for x: float in [-5.8, 5.8]:
		lp.box(Vector3(x, 8.0, 0), Vector3(3.0, 16.0, 3.0), Vector3.ZERO, 0.2).cone(Vector3(x, 16.0, 0), 2.0, 0.05, 8.0, 6)
	_put(lp.mesh(), _wall, Vector3.ZERO, 0.0, root)
	veil = ShaderMaterial.new()
	veil.shader = preload("res://assets/shaders/horde_veil.gdshader")
	var q := QuadMesh.new()
	q.size = Vector2(4.4, 8.0)
	var v := _put(q, veil, Vector3(0, 3.6, -3.0), 0.0, root)
	v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x: float in [-3.4, 3.4]:
		_flame(root, Vector3(x, 1.3, -1.2), 0.6, 2.4, 9.0)


## Beyond the valley walls: the cathedral, and towers half lost in the fog. The skyline says where you are.
func _horizon() -> void:
	var lp := LowPoly.new()
	var h := terrain.half
	lp.at = Transform3D(Basis(Vector3.UP, atan2(terrain.gate.x, terrain.gate.z) + 0.16), Vector3.ZERO)
	var z := h + 26.0
	lp.box(Vector3(0, 22, z + 14), Vector3(26, 44, 40), Vector3.ZERO, 0.5)
	lp.at = lp.at.translated_local(Vector3(0, 44, z + 14))
	lp.at = lp.at.rotated_local(Vector3.UP, 0.0)
	lp.slab(PackedVector2Array([Vector2(-13, 0), Vector2(13, 0), Vector2(0, 17)]), 40.0)
	lp.at = lp.at.translated_local(Vector3(0, -44, -z - 14))
	for x: float in [-19.0, 19.0]:
		lp.box(Vector3(x, 33, z - 6), Vector3(11, 66, 11), Vector3.ZERO, 0.4).cone(Vector3(x, 66, z - 6), 7.4, 0.1, 30.0, 6)
		for sx: float in [-4.6, 4.6]:
			for sz: float in [-4.6, 4.6]:
				lp.cone(Vector3(x + sx, 64, z - 6 + sz), 1.1, 0.0, 11.0, 5)
		for i: int in 4:  # flying buttresses
			lp.box(Vector3(x * 0.95, 26, z + 6 + i * 9), Vector3(12, 1.8, 1.8), Vector3(0, 0, signf(x) * -0.7))
	for i: int in 13:
		var a := TAU * i / 13.0 + 0.3
		var r := h * 1.42 + (i * 7) % 5 * 5.0
		var tall := 20.0 + (i * 11) % 7 * 5.0
		var p := Vector3(sin(a) * r, -4, cos(a) * r)
		lp.box(p + Vector3.UP * tall * 0.5, Vector3(6, tall, 6), Vector3(0, a, 0), 0.6)
		if i % 3 != 0:
			lp.cone(p + Vector3.UP * tall, 4.0, 0.1, 13.0, 5)
		else:
			lp.box(p + Vector3(1.4, tall + 2.0, 0), Vector3(2.6, 5, 5), Vector3(0, a, 0.1), 1.2)
	var m := _put(lp.mesh(), _far)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _mist() -> void:
	var ashes := CPUParticles3D.new()  # ash in the air, close to the camera
	ashes.amount = 90
	ashes.lifetime = 6.0
	ashes.preprocess = 6.0
	ashes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	ashes.emission_box_extents = Vector3(16, 5, 16)
	ashes.gravity = Vector3(0.25, -0.22, 0.1)
	ashes.initial_velocity_max = 0.4
	ashes.use_fixed_seed = true
	var q := QuadMesh.new()
	q.size = Vector2(0.045, 0.045)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color = Color(0.72, 0.7, 0.64)
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER   # a flake on the lens is a white square
	m.distance_fade_min_distance = 1.6
	m.distance_fade_max_distance = 3.2
	q.material = m
	ashes.mesh = q
	ashes.name = "Ashes"
	add_child(ashes)


static func glow(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## A band lying on the ground, whatever the slope. `full` 0 to 1 closes the circle.
func band(at: Vector3, r0: float, r1: float, full: float = 1.0) -> ArrayMesh:
	var lp := LowPoly.new()
	var steps := maxi(1, int(40 * full))
	for i: int in steps:
		var a := TAU * i / 40.0
		var b := TAU * (i + 1) / 40.0
		var p: Array[Vector3] = []
		for c: Vector2 in [Vector2(a, r0), Vector2(a, r1), Vector2(b, r1), Vector2(b, r0)]:
			var q := at + Vector3(sin(c.x), 0, cos(c.x)) * c.y
			q.y = terrain.height(q.x, q.z) + 0.07
			p.append(q)
		lp.quad(p[0], p[1], p[2], p[3])
	return lp.mesh()


func refresh(time: float) -> void:
	for f: Dictionary in _flames:
		var w := sin(time * 11.0 + f["k"]) * 0.5 + sin(time * 17.3 + f["k"] * 2.0) * 0.5
		(f["fire"] as Node3D).scale = Vector3(1.0 - w * 0.1, 1.0 + w * 0.22, 1.0 - w * 0.1)
		if f["light"] != null:
			(f["light"] as OmniLight3D).light_energy = float(f["energy"]) * (1.0 + w * 0.12)
	for i: int in terrain.bells.size():
		var b: Dictionary = terrain.bells[i]
		var mark := bell_marks[i]
		var full: float = 1.0 if b["done"] else snappedf(b["charge"], 0.025)
		if full != mark["shown"]:
			mark["shown"] = full
			(mark["ring"] as MeshInstance3D).mesh = band(b["pos"], 2.75, 3.0) if full <= 0.0 else band(b["pos"], 2.5, 3.0, full)
			(mark["ring"] as MeshInstance3D).visible = not b["done"]
		(mark["bell"] as Node3D).rotation.x = sin(time * 5.0) * (0.35 * b["charge"] if not b["done"] else 0.0)
	for i: int in chests.size():
		if not terrain.reliquaries[i]["done"] and chests[i].get_child_count() == 2:  # what was taken from it came back
			chests[i].get_child(1).free()
			_close(chests[i])
		if terrain.reliquaries[i]["done"] and chests[i].get_child_count() > 2:
			for k: int in range(chests[i].get_child_count() - 1, 1, -1):
				var c := chests[i].get_child(k)
				_flames = _flames.filter(func(f: Dictionary) -> bool: return f["fire"] != c and f["light"] != c)
				c.free()
			(chests[i].get_child(1) as Node3D).scale = Vector3(1, 0.55, 1)
