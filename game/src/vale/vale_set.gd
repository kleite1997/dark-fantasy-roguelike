class_name ValeSet
extends HordeSet
## Draws the Vale with the stones, trees and fog of HordeSet, and gives each place a shape that can be told from afar.

var _env: Environment
var _over: ShaderMaterial
var _sun: DirectionalLight3D
var _raw: Material  # uncut stone: graves, rocks, pillars, rubble


func land() -> ValeTerrain:
	return terrain as ValeTerrain


## Where fires burn that are big enough to hear.
func hearth() -> Array[Vector3]:
	var at: Array[Vector3] = []
	for f: Dictionary in _flames:
		if f["light"] != null and float(f["energy"]) > 3.0:
			at.append((f["fire"] as Node3D).global_position)
	return at


func _materials() -> void:
	super()
	var ground := ShaderMaterial.new()
	ground.shader = preload("res://assets/shaders/vale_ground.gdshader")
	for part: Array in [["earth", "vale_earth"], ["cobble", "vale_cobble"], ["rock", "vale_raw_stone"]]:
		ground.set_shader_parameter(part[0], _picture(part[1]))
	ground.set_shader_parameter("half_size", terrain.half)
	ground.set_shader_parameter("plan", _plan())
	_ash = ground
	_floor = ground
	_wall = _stone("vale_cut_stone", 4.0, 1.0, 1.0)
	var far := StandardMaterial3D.new()  # towers past the hills: a shade darker than the sky behind them
	far.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	far.albedo_color = Color(0.075, 0.08, 0.105)
	_far = far
	_raw = _stone("vale_raw_stone", 2.7, 1.0, 1.15)


func _picture(file: String) -> ImageTexture:
	var img := (load("res://assets/looks/%s.png" % file) as Texture2D).get_image()
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _stone(file: String, metres: float, moss: float, bright: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://assets/shaders/vale_stone.gdshader")
	m.set_shader_parameter("stone", _picture(file))
	m.set_shader_parameter("metres", metres)
	m.set_shader_parameter("moss", moss)
	m.set_shader_parameter("bright", bright)
	return m


## Where the ground is road (red), paved yard (green) or damp (blue): one dot per metre.
func _plan() -> ImageTexture:
	var n := int(terrain.half * 2.0)
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	var yards: Array = []
	for spec: Array in [["chapel", 14.0], ["keep", 15.5], ["gate", 14.0], ["rest", 6.0], ["tower", 9.0]]:
		yards.append([land().place(spec[0])["at"], spec[1]])
	for z: int in n:
		for x: int in n:
			var at := Vector2(x + 0.5 - terrain.half, z + 0.5 - terrain.half)
			var yard := 0.0
			for y: Array in yards:
				yard = maxf(yard, 1.0 - smoothstep(float(y[1]) * 0.6, float(y[1]) * 1.15, at.distance_to(y[0])))
			var h := terrain.height(at.x, at.y)
			var hollow := clampf((terrain.height(at.x + 5, at.y) + terrain.height(at.x - 5, at.y) + terrain.height(at.x, at.y + 5) + terrain.height(at.x, at.y - 5)) * 0.25 - h, 0.0, 1.0)
			img.set_pixel(x, z, Color(1.0 - smoothstep(1.4, 4.2, land().road_near(at).x), yard, clampf(hollow * 1.4 + smoothstep(-3.0, -5.6, h), 0.0, 1.0)))
	return ImageTexture.create_from_image(img)


func _sky() -> void:
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_over = ShaderMaterial.new()
	_over.shader = preload("res://assets/shaders/vale_sky.gdshader")
	_env.sky = Sky.new()
	_env.sky.sky_material = _over
	_env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	_env.fog_enabled = true  # far things fade into the colour of the sky behind them
	_env.fog_aerial_perspective = 0.25
	_env.fog_sun_scatter = 0.04
	_env.fog_sky_affect = 0.0
	_env.volumetric_fog_enabled = true  # near things: mist that takes the light of the fires
	_env.volumetric_fog_anisotropy = 0.45
	_env.volumetric_fog_length = 56.0
	_env.volumetric_fog_ambient_inject = 0.25
	_env.ssao_enabled = true
	_env.ssao_radius = 1.4
	_env.ssao_intensity = 3.0
	_env.glow_enabled = true
	_env.glow_intensity = 0.55
	_env.glow_bloom = 0.0
	_env.glow_hdr_threshold = 1.0
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.adjustment_enabled = true
	_env.adjustment_contrast = 1.12
	var we := WorldEnvironment.new()
	we.environment = _env
	add_child(we)
	_sun = DirectionalLight3D.new()
	_sun.shadow_enabled = true
	_sun.shadow_normal_bias = 3.0
	_sun.directional_shadow_max_distance = 60.0
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(_sun)
	light_as(ValeHours.EMBER)


## Puts one hour's look on the world.
func light_as(look: Dictionary) -> void:
	_env.ambient_light_color = look["ambient"]
	_env.ambient_light_energy = look["fill"]
	_env.fog_light_color = look["fog"]
	_env.fog_density = look["thick"]
	_env.volumetric_fog_density = look["mist"]
	_env.volumetric_fog_albedo = look["mist_tone"]
	_env.tonemap_exposure = look["open"]
	_env.adjustment_saturation = look["colour"]
	_sun.light_color = look["light"]
	_sun.light_energy = look["power"]
	_sun.light_volumetric_fog_energy = look["beams"]
	_sun.rotation_degrees = Vector3(look["drop"], look["turn"], 0.0)
	var travel := -_sun.global_basis.z if _sun.is_inside_tree() else -_sun.basis.z
	_over.set_shader_parameter("sun_at", -travel)
	for part: String in ["high", "mid", "low", "sun", "bite", "wide", "stars"]:
		_over.set_shader_parameter(part, look[part])
	(_far as StandardMaterial3D).albedo_color = look["far"]
	SpriteQuad.key_light_dir = Vector3(travel.x, 0.0, travel.z).normalized()
	SpriteQuad.key_light_reach = Vector2(travel.x, travel.z).length() / maxf(absf(travel.y), 0.36)


## The same triangles the simulation walks on, lit as one rounded surface instead of facet by facet.
func _ground() -> void:
	var n := terrain.n
	for cz: int in range(0, n - 1, CHUNK):
		for cx: int in range(0, n - 1, CHUNK):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for z: int in range(cz, mini(cz + CHUNK, n - 1)):
				for x: int in range(cx, mini(cx + CHUNK, n - 1)):
					for o: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
						var i := Vector2i(x, z) + o
						var e := _corner(mini(i.x + 1, n - 1), i.y) - _corner(maxi(i.x - 1, 0), i.y)
						var s := _corner(i.x, mini(i.y + 1, n - 1)) - _corner(i.x, maxi(i.y - 1, 0))
						st.set_normal(s.cross(e).normalized())
						st.add_vertex(_corner(i.x, i.y))
			_put(st.commit(), _ash)
	_grass()
	_rubble()


## Tufts of dead grass, thick in the open and thin on the roads, in patches so far ones are not drawn.
func _grass() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in 9:
		var a := i * 2.4
		var foot := Vector3(sin(a), 0, cos(a)) * 0.05 * (i % 4)
		var lean := Vector3(sin(a * 1.3), 0, cos(a * 1.3)) * (0.10 + 0.05 * (i % 3))
		var tall := 0.34 + 0.09 * (i % 4)
		var side := Vector3(cos(a), 0, -sin(a)) * 0.024
		for v: Array in [[foot - side, 0.0], [foot + side, 0.0], [foot + lean + Vector3.UP * tall, 1.0]]:
			st.set_uv(Vector2(0, v[1]))
			st.set_normal(Vector3.UP)
			st.add_vertex(v[0])
	var tuft := st.commit()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/vale_grass.gdshader")
	var patches := FastNoiseLite.new()
	patches.seed = 3
	patches.frequency = 0.05
	var step := 16.0
	var x := -terrain.half
	while x < terrain.half:
		var z := -terrain.half
		while z < terrain.half:
			var mid := Vector3(x + step * 0.5, 0, z + step * 0.5)
			var spots: Array[Transform3D] = []
			for i: int in 150:
				var p := Vector3(x + rng.randf() * step, 0, z + rng.randf() * step)
				var road := land().road_near(Vector2(p.x, p.z)).x
				var lush := patches.get_noise_2d(p.x, p.z) + 0.25 + clampf((road - 3.0) * 0.1, -0.6, 0.25)
				if rng.randf() > lush * 1.5 or _is_paved(p) and rng.randf() < 0.85:
					continue
				p = terrain.grounded(p)
				if p.y < -5.6 or terrain.slope(p.x, p.z).length() > 0.75:
					continue
				spots.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.7)), p - mid))
			if not spots.is_empty():
				var tones: Array = [Color(0.34, 0.28, 0.17), Color(0.26, 0.23, 0.17), Color(0.40, 0.33, 0.20), Color(0.21, 0.21, 0.18)]
				_scattered(tuft, mat, mid, spots, tones, 58.0)
			z += step
		x += step


func _scattered(mesh: Mesh, mat: Material, mid: Vector3, spots: Array[Transform3D], tones: Array, far: float) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = spots.size()
	for i: int in spots.size():
		mm.set_instance_transform(i, spots[i])
		mm.set_instance_color(i, tones[i % tones.size()])
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = mat
	node.position = mid
	node.visibility_range_end = far
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


## Fallen stones, thickest at the foot of what they fell from.
func _rubble() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var by_patch := {}
	var drop := func(p: Vector3, size: float) -> void:
		p = terrain.grounded(p)
		var key := Vector2i(floori(p.x / 16.0), floori(p.z / 16.0))
		if not by_patch.has(key):
			by_patch[key] = [] as Array[Transform3D]
		var mid := Vector3(key.x * 16.0 + 8.0, 0, key.y * 16.0 + 8.0)
		(by_patch[key] as Array[Transform3D]).append(Transform3D(Basis.from_euler(Vector3(rng.randf() * 0.9, rng.randf() * TAU, rng.randf() * 0.9)).scaled(Vector3(1.0, 0.7, 0.8) * size), p - mid))
	for b: Dictionary in terrain.blocks:
		var h: Vector2 = b["half"]
		for i: int in int((h.x + h.y) * (3.4 if b["kind"] == "wall" else 1.5)):
			var along := rng.randf_range(-1.0, 1.0)
			var out := 1.0 + absf(rng.randfn(0.0, 0.5))
			var p: Vector3 = b["pos"] + (Vector3(along * h.x, 0, (h.y + out * 0.5) * (1 if rng.randf() < 0.5 else -1)) if rng.randf() < h.x / (h.x + h.y) else Vector3((h.x + out * 0.5) * (1 if rng.randf() < 0.5 else -1), 0, along * h.y))
			drop.call(p, rng.randf_range(0.14, 0.5) / (0.7 + out * 0.3))
	for o: Dictionary in terrain.rounds:
		if o["kind"] in ["pillar", "rock", "grave"]:
			for i: int in {"pillar": 9, "rock": 5, "grave": 2}[o["kind"]]:
				var a := rng.randf() * TAU
				drop.call(o["pos"] + Vector3(cos(a), 0, sin(a)) * (float(o["r"]) + absf(rng.randfn(0.2, 0.7))), rng.randf_range(0.1, 0.34))
	for i: int in 700:
		drop.call(Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)) * (terrain.half - 4.0), rng.randf_range(0.08, 0.3))
	var lp := LowPoly.new()
	lp.box(Vector3.ZERO, Vector3.ONE, Vector3.ZERO, 0.45)
	var mesh := lp.mesh()
	for key: Vector2i in by_patch:
		_scattered(mesh, _raw, Vector3(key.x * 16.0 + 8.0, 0, key.y * 16.0 + 8.0), by_patch[key], [Color.WHITE, Color(0.8, 0.8, 0.86), Color(1.1, 1.02, 0.95)], 62.0)


## Walls get a foot, buttresses and a broken crown; terraces a worn lip.
func _blocks() -> void:
	super()
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	for b: Dictionary in terrain.blocks:
		if b["kind"] != "wall" or b["top"] - b["base"] < 2.0:
			continue
		var lp := LowPoly.new()
		var h: Vector2 = b["half"]
		var foot: float = b["base"]
		var top: float = b["top"]
		var o := Vector3(b["pos"].x, 0, b["pos"].z)
		var long := maxf(h.x, h.y)
		var wide := minf(h.x, h.y)
		var turn := Basis.IDENTITY if h.x >= h.y else Basis(Vector3.UP, PI / 2.0)
		lp.at = Transform3D(turn, o)
		lp.box(Vector3(0, foot + 0.75, 0), Vector3(long * 2.0 + 0.4, 1.0, wide * 2.0 + 0.4), Vector3.ZERO, 0.08)
		if top - foot > 3.2:
			lp.box(Vector3(0, foot + (top - foot) * 0.72, 0), Vector3(long * 2.0 + 0.16, 0.22, wide * 2.0 + 0.22), Vector3.ZERO, 0.04)
		var x := -long + 0.4
		while x < long - 0.2:  # courses left standing at different heights
			var w := rng.randf_range(0.5, 1.2)
			var up := maxf(0.0, rng.randfn(0.25, 0.55))
			if up > 0.12:
				lp.box(Vector3(x + w * 0.5, top + up * 0.5 - 0.03, rng.randf_range(-0.1, 0.1)), Vector3(w, up, wide * rng.randf_range(1.3, 1.9)), Vector3(0, rng.randf_range(-0.06, 0.06), 0), 0.12)
			x += w
		var n := int(long / 2.2)
		for i: int in n:
			var bx := (i + 0.5) / n * long * 2.0 - long
			var tall := (top - foot) * 0.66
			lp.box(Vector3(bx, foot + tall * 0.5, 0), Vector3(0.75, tall, wide * 2.0 + 1.0), Vector3.ZERO, 0.06)
			lp.box(Vector3(bx, foot + tall + 0.12, 0), Vector3(0.6, 0.5, wide * 2.0 + 0.55), Vector3.ZERO, 0.1)
		_put(lp.mesh(), _wall)


## Trees that died reaching: a bent trunk, roots, and branches that fork three times.
func _round(o: Dictionary) -> void:
	var s: float = o["size"]
	var key := absi(hash(o["pos"]))
	var lp := LowPoly.new()
	match o["kind"]:
		"tree":
			var rng := RandomNumberGenerator.new()
			rng.seed = key
			lp.paint = Color(0.155, 0.125, 0.12)
			for i: int in 5:
				var a := TAU * i / 5.0 + key % 7
				lp.cone(Vector3(sin(a) * 0.1, 0.42 * s, cos(a) * 0.1), 0.17 * s, 0.02, 1.15 * s, 4, Vector3(2.05, a, 0))
			_grow(lp, rng, Vector3(0, -0.2, 0), Vector3(rng.randf_range(-0.16, 0.16), 1.0, rng.randf_range(-0.16, 0.16)), 0.33 * s, 1.5 * s, 0)
			_put(lp.mesh(), _paint, o["pos"], o["turn"]).visibility_range_end = 105.0
		"grave", "rock":
			var before := _wall
			_wall = _raw
			super(o)
			_wall = before
		"pillar":
			var tall := 1.6 + (key % 40) * 0.09
			lp.box(Vector3(0, 0.05, 0), Vector3(1.5, 0.6, 1.5), Vector3.ZERO, 0.08).box(Vector3(0, 0.45, 0), Vector3(1.2, 0.26, 1.2), Vector3.ZERO, 0.04)
			for i: int in 4:  # a bundle of shafts, as in a nave
				var a := PI / 4.0 + i * PI / 2.0
				lp.cone(Vector3(sin(a) * 0.36, 0.5, cos(a) * 0.36), 0.17, 0.16, tall * (0.72 + 0.09 * ((key >> i) % 4)), 6)
			lp.cone(Vector3(0, 0.5, 0), 0.4, 0.37, tall * 0.9, 8)
			if key % 3 == 0:
				lp.cone(Vector3(0, tall * 0.9 + 0.5, 0), 0.42, 0.74, 0.4, 8).box(Vector3(0, tall * 0.9 + 1.0, 0), Vector3(1.5, 0.25, 1.5), Vector3.ZERO, 0.05)
			else:  # its other half lies where it fell
				lp.cone(Vector3(1.0, 0.3, 0.4), 0.42, 0.4, 1.7, 8, Vector3(1.5, key % 6, 0.1))
			_put(lp.mesh(), _raw, o["pos"], o["turn"])
		"lantern":
			lp.paint = Color(0.085, 0.08, 0.09)
			lp.box(Vector3(0, 0.1, 0), Vector3(0.36, 0.5, 0.36), Vector3.ZERO, 0.05).cone(Vector3(0, 0.2, 0), 0.075, 0.05, 2.35, 6, Vector3(0.04, 0, 0.05))
			lp.box(Vector3(0.1, 2.5, 0), Vector3(0.5, 0.06, 0.06), Vector3(0, 0, 0.35)).box(Vector3(0.38, 2.52, 0), Vector3(0.36, 0.055, 0.055), Vector3(0, 0, -0.3)).box(Vector3(0.52, 2.36, 0), Vector3(0.03, 0.2, 0.03))
			lp.cone(Vector3(0.52, 2.1, 0), 0.24, 0.03, 0.22, 6).cone(Vector3(0.52, 1.66, 0), 0.13, 0.17, 0.07, 6)
			for i: int in 6:
				var a := TAU * i / 6.0
				lp.box(Vector3(0.52 + sin(a) * 0.165, 1.92, cos(a) * 0.165), Vector3(0.022, 0.4, 0.022))
			var post := _put(lp.mesh(), _paint, o["pos"], o["turn"])
			_flame(post, Vector3(0.52, 1.72, 0), 0.26, 2.6, 8.0)
		_:
			super(o)


func _grow(lp: LowPoly, rng: RandomNumberGenerator, from: Vector3, way: Vector3, thick: float, long: float, depth: int) -> void:
	var at := from
	var dir := way.normalized()
	var bends := 3 if depth == 0 else 2
	for i: int in bends:
		var end := at + dir * long / bends
		var r1 := thick * (1.0 - 0.36 * (i + 1) / bends)
		_limb(lp, at, end + dir * thick * 0.4, thick * (1.0 - 0.36 * i / bends), r1 if depth < 3 else 0.0, 6 if depth == 0 else 4 if depth < 2 else 3)
		at = end
		dir = (dir + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.25, 0.5), rng.randf_range(-1, 1)) * 0.42).normalized()
	if depth >= 3:
		return
	var forks := 3 if depth < 2 else 2
	var turn := rng.randf() * TAU
	for i: int in forks:
		var a := turn + TAU * i / forks + rng.randf_range(-0.4, 0.4)
		_grow(lp, rng, at, dir * 0.75 + Vector3(sin(a), rng.randf_range(-0.15, 0.45), cos(a)) * 0.95, thick * 0.56, long * rng.randf_range(0.62, 0.86), depth + 1)


func _limb(lp: LowPoly, a: Vector3, b: Vector3, r0: float, r1: float, sides: int) -> void:
	var up := (b - a).normalized()
	var side := up.cross(Vector3.RIGHT if absf(up.x) < 0.8 else Vector3.FORWARD).normalized()
	var keep := lp.at
	lp.at = keep * Transform3D(Basis(side, up, side.cross(up)), a)
	lp.cone(Vector3.ZERO, r0, r1, a.distance_to(b), sides)
	lp.at = keep


## Fire: a bright heart in a darker tongue. Brighter than white, so it glows and lights the mist.
func _flame(parent: Node3D, at: Vector3, size: float, energy: float, reach: float, color: Color = Color(1.0, 0.55, 0.22)) -> void:
	super(parent, at, size, energy * 1.7, reach * 1.15, color)
	var f: Dictionary = _flames[-1]
	var fire: MeshInstance3D = f["fire"]
	var out := LowPoly.new()
	out.paint = Color(color.r, color.g * 0.72, color.b * 0.6)
	out.cone(Vector3(0, size * 0.12, 0), size * 0.26, 0.0, size * 1.05, 5, Vector3(0.06, 0, 0.05)).cone(Vector3(0, size * 0.12, 0), size * 0.26, size * 0.1, -size * 0.14, 5)
	fire.mesh = out.mesh()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color(2.0, 2.0, 2.0)
	mat.disable_fog = true
	fire.material_override = mat
	var heart := LowPoly.new()
	heart.paint = color.lerp(Color(1.0, 0.96, 0.8), 0.75)
	heart.cone(Vector3(0, size * 0.03, 0), size * 0.17, 0.0, size * 0.6, 5)
	var inner := mat.duplicate() as StandardMaterial3D
	inner.no_depth_test = false
	inner.render_priority = 1
	inner.albedo_color = Color(3.0, 3.0, 3.0)
	var core := _put(heart.mesh(), inner, Vector3.ZERO, 0.0, fire)
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	core.scale = Vector3(1.75, 1.0, 1.75)
	if f["light"] != null:
		(f["light"] as OmniLight3D).light_volumetric_fog_energy = 0.8
		(f["light"] as OmniLight3D).omni_attenuation = 1.3


## A bell to rest under: worn stone posts, a roof of slates, and candles that pilgrims left.
func _bell(b: Dictionary) -> void:
	var lp := LowPoly.new()
	lp.box(Vector3(0, 0.02, 0), Vector3(4.2, 0.36, 2.6), Vector3.ZERO, 0.1).box(Vector3(0, 0.24, 0), Vector3(3.5, 0.24, 2.0), Vector3.ZERO, 0.08)
	for x: float in [-1.25, 1.25]:
		lp.box(Vector3(x, 0.65, 0), Vector3(0.78, 0.7, 0.86), Vector3.ZERO, 0.06).box(Vector3(x, 1.95, 0), Vector3(0.5, 2.1, 0.56), Vector3.ZERO, 0.05)
		lp.box(Vector3(x, 3.05, 0), Vector3(0.76, 0.24, 0.84), Vector3.ZERO, 0.04)
	lp.at = Transform3D(Basis.IDENTITY, Vector3(0, 3.1, 0))
	lp.arch(3.2, 1.55, 0.62, 0.05, 0.5)
	lp.at = Transform3D.IDENTITY
	_put(lp.mesh(), _raw, b["pos"])
	var roof := LowPoly.new()
	roof.paint = Color(0.12, 0.115, 0.14)
	for side: float in [-1.0, 1.0]:
		for i: int in 3:
			roof.box(Vector3(side * (1.55 - i * 0.52), 4.42 + i * 0.36, 0), Vector3(0.78, 0.1, 1.5 - i * 0.08), Vector3(0, 0, -side * 0.62), 0.05)
	roof.box(Vector3(0, 5.42, 0), Vector3(0.18, 0.5, 0.18)).box(Vector3(0, 5.75, 0), Vector3(0.1, 0.6, 0.1)).box(Vector3(0, 5.8, 0), Vector3(0.44, 0.09, 0.09))
	roof.paint = Color(0.19, 0.135, 0.10)
	roof.box(Vector3(0, 3.35, 0), Vector3(2.3, 0.22, 0.26), Vector3.ZERO, 0.03)
	_put(roof.mesh(), _paint, b["pos"])
	var bronze := LowPoly.new()
	var rings: Array = [[0.0, 0.62], [0.07, 0.64], [0.14, 0.56], [0.34, 0.45], [0.62, 0.38], [0.88, 0.33], [0.99, 0.22], [1.04, 0.05]]
	for i: int in rings.size() - 1:
		bronze.paint = Color(0.50, 0.35, 0.15) if i in [1, 4] else Color(0.34, 0.245, 0.125) if i % 2 == 0 else Color(0.29, 0.22, 0.13)
		bronze.cone(Vector3(0, -1.22 + rings[i][0], 0), rings[i][1], rings[i + 1][1], rings[i + 1][0] - rings[i][0], 12)
	bronze.paint = Color(0.14, 0.11, 0.09)
	bronze.box(Vector3(0, -1.1, 0), Vector3(0.07, 0.5, 0.07)).stone(Vector3(0, -1.38, 0), Vector3.ONE * 0.12, 0.1).box(Vector3(0, -0.08, 0), Vector3(0.12, 0.3, 0.3))
	var shine := StandardMaterial3D.new()
	shine.vertex_color_use_as_albedo = true
	shine.vertex_color_is_srgb = true
	shine.metallic = 0.45
	shine.roughness = 0.42
	var bell := _put(bronze.mesh(), shine, b["pos"] + Vector3.UP * 3.3)
	var hidden := Node3D.new()  # the marked circle belongs to the Horde Lab: here the fire marks the place
	hidden.visible = false
	add_child(hidden)
	var ring := MeshInstance3D.new()
	hidden.add_child(ring)
	bell_marks.append({"ring": ring, "bell": bell, "shown": -1.0})
	var wax := LowPoly.new()
	wax.paint = Color(0.62, 0.55, 0.42)
	for i: int in 11:
		var p := Vector3(-1.7 + (i * 0.618 - floorf(i * 0.618)) * 3.4, 0.2 if i % 3 != 0 else 0.36, 1.08 + 0.16 * (i % 3) - (0.36 if i % 3 == 0 else 0.0))
		wax.cone(p, 0.05, 0.04, 0.1 + 0.05 * (i % 4), 5)
		_flame(self, b["pos"] + p + Vector3.UP * (0.1 + 0.05 * (i % 4)), 0.13, 0.9 if i == 5 else 0.0, 4.5)
	_put(wax.mesh(), _paint, b["pos"])


func _is_paved(p: Vector3) -> bool:
	var flat := Vector2(p.x, p.z)
	for spec: Array in [["chapel", 13.0], ["keep", 14.5], ["gate", 13.0], ["rest", 5.0], ["tower", 9.0]]:
		if flat.distance_to(land().place(spec[0])["at"]) < spec[1]:
			return hash(Vector2i(flat)) % 9 != 0
	return land().road_near(flat).x < 2.6 and hash(Vector2i(flat)) % 6 != 0


## What still stands of the chapel: a front with three doors and a broken rose, one spire of two, the nave's ribs.
func _ruin() -> void:
	var lp := LowPoly.new()
	lp.at = Transform3D(Basis.IDENTITY, Vector3(0, -0.4, -10.4))
	lp.arch(8.6, 9.2, 1.9, 3.4, 1.6)
	for i: int in 4:  # the great door steps inwards
		lp.at.origin.z = -9.5 + 0.0 - i * 0.28 + 0.55
		lp.arch(5.6 - i * 0.55, 6.9 - i * 0.35, 2.35 - i * 0.16, 3.45 - i * 0.05, 0.3)
	lp.at.origin = Vector3(0, 0, -10.4)
	for i: int in 14:  # the rose window, a third of it gone
		if i in [2, 3, 4]:
			continue
		var a := TAU * i / 14.0
		lp.box(Vector3(sin(a) * 2.5, 11.4 + cos(a) * 2.5, 0), Vector3(1.24, 0.62, 1.5), Vector3(0, 0, -a), 0.05)
		if i % 2 == 0:
			lp.box(Vector3(sin(a) * 1.35, 11.4 + cos(a) * 1.35, 0), Vector3(0.17, 1.9, 0.3), Vector3(0, 0, -a), 0.02)
	lp.cone(Vector3(0, 11.4, -0.2), 0.5, 0.5, 0.4, 8, Vector3(PI / 2, 0, 0))
	lp.box(Vector3(-3.6, 11.2, 0), Vector3(1.6, 4.6, 1.4), Vector3.ZERO, 0.2).box(Vector3(3.6, 10.0, 0), Vector3(1.6, 2.4, 1.4), Vector3.ZERO, 0.3)
	for x: float in [-6.4, 6.4]:
		var tall := 20.0 if x < 0.0 else 11.5
		var y := 0.0
		var w := 3.7
		while y < tall:  # the towers narrow as they climb, each storey with its blind window
			var storey := minf(5.4, tall - y)
			lp.box(Vector3(x, y + storey * 0.5, 0), Vector3(w, storey, w), Vector3.ZERO, 0.12)
			lp.box(Vector3(x, y + storey, 0), Vector3(w + 0.4, 0.3, w + 0.4), Vector3.ZERO, 0.06)
			for sx: float in [-1.0, 1.0]:
				lp.box(Vector3(x + sx * w * 0.5, y + storey * 0.45, w * 0.5), Vector3(0.7, storey * 0.9, 0.7), Vector3(0, PI / 4, 0), 0.05)
			y += storey
			w -= 0.38
		if x < 0.0:
			lp.cone(Vector3(x, tall, 0), 1.75, 0.03, 10.5, 8)
			for i: int in 4:
				lp.cone(Vector3(x + (1.25 if i % 2 == 0 else -1.25), tall, 1.25 if i < 2 else -1.25), 0.36, 0.0, 2.8, 5)
		else:
			for i: int in 5:
				lp.box(Vector3(x - 1.3 + i * 0.65, tall + 0.3 + 0.35 * (i * 3 % 4), 0.2 * (i % 2)), Vector3(0.7, 0.9 + 0.5 * (i % 3), 2.4 - 0.3 * i), Vector3(0, 0.1 * i, 0), 0.25)
	for side: float in [-1.0, 1.0]:  # ribs of the nave on both sides, the roof long gone
		for i: int in 3:
			if side > 0.0 and i == 2:
				continue
			lp.at = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(side * 6.5, 2.2, -4.2 + i * 4.2))
			lp.arch(4.2, 5.0 - i * 0.8, 1.4, 1.2, 0.75, 1.5 * i)
		lp.at = Transform3D.IDENTITY
		for i: int in 2:
			for k: int in 4:  # a rib still reaching for the other side
				var up := 0.34 * k
				lp.box(Vector3(side * (6.4 - 1.0 * k), 7.2 - i * 0.4 + sin(up + 0.4) * 2.2, -6.3 + i * 4.2), Vector3(1.3, 0.42, 0.42), Vector3(0, 0, -side * (0.95 - up * 0.7)), 0.05)
	_put(lp.mesh(), _wall)
	var glass := LowPoly.new()  # what is left in the rose
	for i: int in 5:
		var a := PI + i * 0.45
		glass.paint = [Color(0.42, 0.08, 0.10), Color(0.12, 0.16, 0.34), Color(0.45, 0.30, 0.08)][i % 3]
		glass.box(Vector3(sin(a) * 1.5, 11.4 + cos(a) * 1.5, -10.4), Vector3(0.52, 1.3, 0.05), Vector3(0, 0, -a))
	_put(glass.mesh(), _paint)


func _places() -> void:
	super()
	for b: Dictionary in terrain.bells:  # a fire at every bell: rest is something seen from the road
		var lp := LowPoly.new()
		lp.paint = Color(0.13, 0.12, 0.13)
		lp.cone(Vector3(0, 0, 0), 0.12, 0.1, 0.8, 5).cone(Vector3(0, 0.75, 0), 0.22, 0.5, 0.35, 7)
		var stand := _put(lp.mesh(), _paint, terrain.grounded(b["pos"] + Vector3(2.4, 0, 1.4)))
		_flame(stand, Vector3(0, 1.0, 0), 0.85, 2.6, 11.0)
	_chapel_fires()
	_keep_look()
	_tower_look()
	_orchard_look()
	_graves_look()
	_rest_look()


func _spot(id: String, x: float = 0.0, z: float = 0.0) -> Vector3:
	var at: Vector2 = land().place(id)["at"]
	return terrain.grounded(Vector3(at.x + x, 0, at.y + z))


## Someone still keeps the chapel lit: fire baskets at the great door, candles up its steps, a red glow far inside.
func _chapel_fires() -> void:
	var o := _spot("chapel")
	for side: float in [-1.0, 1.0]:
		var iron := LowPoly.new()
		iron.paint = Color(0.10, 0.09, 0.10)
		iron.cone(Vector3.ZERO, 0.24, 0.08, 1.5, 5).cone(Vector3(0, 1.4, 0), 0.2, 0.5, 0.42, 7)
		_flame(_put(iron.mesh(), _paint, terrain.grounded(o + Vector3(side * 4.4 - 0.6, 0, -5.6))), Vector3(0, 1.75, 0), 1.15, 3.4, 13.0)
	var wax := LowPoly.new()
	wax.paint = Color(0.62, 0.55, 0.42)
	for i: int in 16:
		var p := terrain.grounded(o + Vector3((1 if i % 2 == 0 else -1) * (2.0 + 0.13 * (i * 5 % 7)), 0, -6.6 - i * 0.22))
		var tall := 0.14 + 0.07 * (i * 3 % 5)
		wax.cone(p, 0.07, 0.055, tall, 5)
		_flame(self, p + Vector3.UP * tall, 0.17, 0.0, 1.0)
	_put(wax.mesh(), _paint)
	var glow := OmniLight3D.new()
	glow.position = o + Vector3(0, 3.0, -9.6)
	glow.light_color = Color(1.0, 0.36, 0.16)
	glow.light_energy = 7.0
	glow.omni_range = 9.0
	glow.light_volumetric_fog_energy = 1.4
	add_child(glow)


func _keep_look() -> void:
	var lp := LowPoly.new()
	var o := _spot("keep")
	for c: Array in [[-14, 14, 9.5], [14, 14, 12.0], [14, -14, 17.0], [-14, -14, 8.0]]:
		var p := _spot("keep", c[0], c[1])
		lp.cone(p + Vector3.DOWN * 1.5, 2.9, 2.5, c[2] + 1.5, 8)
		for i: int in 6:  # battlements, some fallen
			if (i + int(c[0])) % 4 != 0:
				var a := TAU * i / 6.0
				lp.box(p + Vector3(sin(a) * 2.3, c[2] + 0.5, cos(a) * 2.3), Vector3(1.1, 1.2, 0.8), Vector3(0, a, 0), 0.1)
	for i: int in 7:
		if i not in [2, 5]:
			lp.box(Vector3(o.x - 11.0 + i * 3.6, o.y + 7.0, o.z - 14.0), Vector3(1.6, 1.2, 1.4), Vector3.ZERO, 0.15)
	lp.at = Transform3D(Basis.IDENTITY, _spot("keep", 0, 14) + Vector3.DOWN * 0.5)
	lp.arch(8.2, 8.0, 2.4, 3.2, 1.6)
	_put(lp.mesh(), _wall)
	var cloth := LowPoly.new()
	cloth.paint = Color(0.42, 0.10, 0.10)
	for x: float in [-7.0, 7.0]:
		cloth.at = Transform3D(Basis.IDENTITY, Vector3(o.x + x, o.y + 1.4, o.z + 15.0))
		cloth.slab(PackedVector2Array([Vector2(-0.8, 3.6), Vector2(0.8, 3.6), Vector2(0.8, 0.6), Vector2(0.3, 0.9), Vector2(0.0, 0.0), Vector2(-0.4, 0.8), Vector2(-0.8, 0.4)]), 0.08)
	_put(cloth.mesh(), _paint)
	for x: float in [-3.6, 3.6]:
		_flame(self, Vector3(o.x + x, o.y + 2.6, o.z + 15.3), 0.6, 2.2, 9.0)


func _tower_look() -> void:
	var lp := LowPoly.new()  # above the climb it goes on, out of reach
	var top := _spot("tower", 0, -5)
	lp.at = Transform3D(Basis.IDENTITY, top)
	for x: float in [-2.6, 2.6]:
		for z: float in [-2.6, 2.6]:
			lp.box(Vector3(x, 14.6, z), Vector3(1.0, 4.4, 1.0), Vector3.ZERO, 0.1)
	lp.box(Vector3(0, 17.2, 0), Vector3(7.4, 0.8, 7.4), Vector3.ZERO, 0.2).cone(Vector3(0, 17.6, 0), 4.6, 0.05, 12.0, 6)
	_put(lp.mesh(), _wall)
	var tongues := LowPoly.new()  # bell clappers hung from the beams
	tongues.paint = Color(0.45, 0.33, 0.16)
	for i: int in 9:
		var p := top + Vector3(-2.4 + (i % 3) * 2.4, 16.6, -2.4 + (i / 3) * 2.4)
		var long := 1.0 + (i * 7 % 5) * 0.3
		tongues.box(p + Vector3.DOWN * long * 0.5, Vector3(0.08, long, 0.08)).cone(p + Vector3.DOWN * (long + 0.4), 0.2, 0.1, 0.45, 5)
	_put(tongues.mesh(), _paint)
	_flame(self, top + Vector3(1.4, 12.75, 1.4), 0.7, 2.6, 12.0)


func _orchard_look() -> void:
	var wood := LowPoly.new()
	for i: int in 9:
		var a := i * 2.4
		var p := _spot("orchard", sin(a) * (5.0 + i * 1.6), cos(a) * (5.0 + i * 1.6))
		wood.at = Transform3D(Basis(Vector3.UP, a * 1.7), p)
		wood.paint = Color(0.2, 0.16, 0.13)
		wood.box(Vector3(0, 2.6, 0), Vector3(0.32, 5.6, 0.32), Vector3(0.03, 0, 0.04), 0.05).box(Vector3(1.0, 5.1, 0), Vector3(2.6, 0.28, 0.28), Vector3.ZERO, 0.04)
		wood.box(Vector3(0.6, 4.5, 0), Vector3(0.16, 1.5, 0.16), Vector3(0, 0, -0.8))
		wood.paint = Color(0.45, 0.4, 0.33)
		wood.box(Vector3(2.0, 4.4, 0), Vector3(0.07, 1.4, 0.07))
		if i % 3 != 1:  # a sack, or an empty bell
			wood.paint = Color(0.36, 0.3, 0.26) if i % 2 == 0 else Color(0.45, 0.33, 0.16)
			wood.cone(Vector3(2.0, 2.3, 0), 0.34, 0.12, 1.4, 6)
	_put(wood.mesh(), _paint)


func _graves_look() -> void:
	var at := _spot("graves")
	var water := PlaneMesh.new()
	water.size = Vector2(62, 62)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.045, 0.06, 0.06)
	m.roughness = 0.12
	m.metallic_specular = 0.7
	var pool := _put(water, m, Vector3(at.x, -5.75, at.z))
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lp := LowPoly.new()  # a drowned nave: arches standing in the water
	for i: int in 4:
		lp.at = Transform3D(Basis(Vector3.UP, 0.5), _spot("graves", -9.0 + i * 5.2, -10.0 - i * 2.8) + Vector3.DOWN * 0.8)
		lp.arch(5.2, 9.0 - i, 1.8, 2.6, 1.0, 1.2 * i)
	_put(lp.mesh(), _wall)
	for i: int in 6:  # corpse candles over the water
		var a := i * 1.9 + 0.4
		_flame(self, Vector3(at.x + sin(a) * 13.0, -5.2, at.z + cos(a) * 13.0), 0.4, 1.7, 8.0, Color(0.42, 0.95, 0.78))


func _rest_look() -> void:
	var lp := LowPoly.new()  # the way in is shut behind her
	lp.at = Transform3D(Basis.IDENTITY, _spot("rest", 0, 14) + Vector3.DOWN)
	lp.arch(9.0, 9.0, 2.2, 4.0, 1.8, 1.0).box(Vector3(0, 2.0, -0.6), Vector3(4.4, 5.0, 1.8), Vector3(0.1, 0, 0), 1.0)
	_put(lp.mesh(), _wall)


## What she dropped: her own mark, planted where she fell, and a thread of light to find it by.
func fallen_mark() -> Node3D:
	var root := Node3D.new()
	var lp := LowPoly.new()
	var lean := Basis.from_euler(Vector3(0.10, 0.5, 0.20))
	lp.at = Transform3D(lean, Vector3(0, -0.1, 0))
	lp.paint = Color(0.21, 0.12, 0.10)
	lp.cone(Vector3.ZERO, 0.045, 0.04, 2.35, 5)
	lp.paint = Color(0.52, 0.37, 0.16)
	for y: float in [0.9, 1.0, 1.95]:
		lp.cone(Vector3(0, y, 0), 0.065, 0.065, 0.05, 6)
	lp.cone(Vector3(0, 2.12, 0), 0.10, 0.06, 0.2, 6)
	lp.paint = Color(0.50, 0.55, 0.60)
	lp.at = lp.at * Transform3D(Basis.IDENTITY, Vector3(0, 2.2, 0))
	lp.slab(PackedVector2Array([Vector2(-0.12, 0.12), Vector2(0.32, 0.20), Vector2(0.74, 0.10), Vector2(1.10, -0.18), Vector2(1.34, -0.62), Vector2(1.40, -0.95), Vector2(1.12, -0.52), Vector2(0.78, -0.24), Vector2(0.36, -0.10), Vector2(-0.12, -0.08)]), 0.045)
	lp.paint = Color(0.90, 0.95, 0.95)  # the edge still catches light
	lp.slab(PackedVector2Array([Vector2(0.36, -0.10), Vector2(0.78, -0.24), Vector2(1.12, -0.52), Vector2(1.40, -0.95), Vector2(1.08, -0.60), Vector2(0.76, -0.33), Vector2(0.36, -0.17)]), 0.03)
	lp.at = Transform3D(lean, Vector3(0, -0.1, 0))
	lp.paint = Color(0.50, 0.08, 0.13)  # her ribbon, tied to the haft
	lp.slab(PackedVector2Array([Vector2(0.03, 1.72), Vector2(-0.2, 1.62), Vector2(-0.42, 1.36), Vector2(-0.52, 1.0), Vector2(-0.4, 1.22), Vector2(-0.24, 1.46), Vector2(0.03, 1.6)]), 0.03)
	lp.slab(PackedVector2Array([Vector2(0.03, 1.70), Vector2(-0.10, 1.44), Vector2(-0.14, 1.12), Vector2(-0.06, 1.18), Vector2(-0.02, 1.46), Vector2(0.03, 1.58)]), 0.03)
	_put(lp.mesh(), _paint, Vector3.ZERO, 0.0, root)
	var cairn := LowPoly.new()
	for i: int in 9:
		var a := TAU * i / 9.0 + 0.3 * (i % 2)
		cairn.stone(Vector3(sin(a) * (0.42 + 0.1 * (i % 3)), 0.05, cos(a) * (0.42 + 0.1 * (i % 2))), Vector3(0.21, 0.15, 0.18), 0.3, i)
	_put(cairn.mesh(), _raw, Vector3.ZERO, 0.0, root)
	for i: int in 5:  # soul fire among the stones
		var a := i * 2.2
		_flame(root, Vector3(sin(a) * 0.2, 0.06, cos(a) * 0.2), 0.5 - 0.06 * i, 2.0 if i == 0 else 0.0, 8.0, Color(0.30, 0.92, 0.74))
	var ray := LowPoly.new()
	ray.cone(Vector3(0, 0.6, 0), 0.12, 0.05, 24.0, 5)
	var soul := ShaderMaterial.new()
	soul.shader = preload("res://assets/shaders/vale_soul.gdshader")
	var beam := _put(ray.mesh(), soul, Vector3.ZERO, 0.0, root)
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(root)
	return root


func forget(node: Node3D) -> void:
	_flames = _flames.filter(func(f: Dictionary) -> bool: return not node.is_ancestor_of(f["fire"]))
	node.queue_free()
