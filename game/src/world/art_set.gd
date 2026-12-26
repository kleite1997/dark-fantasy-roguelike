class_name ArtSet
extends Node3D
## Dark fantasy dressing for an Arena (M1 Art Lab): stone materials, moonlit night environment with fog and
## glow, props from the arena JSON ("props"), firelight, falling ash, ground mist and an abyss below.
## Built from engine primitives and procedural textures so it runs everywhere; real modelled props replace
## the builders one by one. Leaves Arena untouched apart from swapping its cell materials.

const MIST_SHADER: Shader = preload("res://assets/shaders/ground_mist.gdshader")
const BANNER_SHADER: Shader = preload("res://assets/shaders/banner.gdshader")
const FIRE: Color = Color(1.0, 0.55, 0.22)
const SOUL: Color = Color(0.45, 1.0, 0.9)

## A fight needs to be read at a glance: shadows stay see-through and nothing sinks to black.
var for_fight: bool = false

var arena: Arena
var moon: DirectionalLight3D
var _flames: Array[Dictionary] = []
var _frame: int = 0
var _stone: Array[StandardMaterial3D] = []
var _prop_stone: StandardMaterial3D
var _iron: StandardMaterial3D


func setup(p_arena: Arena) -> void:
	arena = p_arena
	_build_materials()
	_restyle_cells()
	_build_environment()
	_build_abyss()
	for p: Dictionary in arena.data.get("props", []):
		_build_prop(p)
	_build_ash()
	_build_mist()


func _physics_process(_delta: float) -> void:
	_frame += 1
	for f: Dictionary in _flames:
		var l: OmniLight3D = f["light"]
		var ph := float(f["phase"])
		var flick := 0.82 + 0.1 * sin(_frame * 0.31 + ph) + 0.08 * sin(_frame * 0.73 + ph * 2.1)
		l.light_energy = float(f["energy"]) * flick


# --- materials ------------------------------------------------------------------------------------

func _noise_tex(freq: float, seamless: bool, normal: bool, ramp: Gradient = null, seed_value: int = 7) -> NoiseTexture2D:
	var n := FastNoiseLite.new()
	n.seed = seed_value
	n.noise_type = FastNoiseLite.TYPE_CELLULAR if not normal else FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	n.fractal_octaves = 4
	var t := NoiseTexture2D.new()
	t.width = 256
	t.height = 256
	t.seamless = seamless
	t.noise = n
	t.as_normal_map = normal
	t.bump_strength = 6.0
	t.color_ramp = ramp
	t.generate_mipmaps = true
	return t


func _stone_mat(base: Color, seed_value: int) -> StandardMaterial3D:
	var g := Gradient.new()
	g.set_color(0, base.darkened(0.35))
	g.set_color(1, base.lightened(0.12))
	var m := StandardMaterial3D.new()
	m.albedo_texture = _noise_tex(0.035, true, false, g, seed_value)
	m.normal_enabled = true
	m.normal_texture = _noise_tex(0.05, true, true, null, seed_value + 11)
	m.normal_scale = 0.8
	m.roughness = 0.92
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(0.9, 0.9, 0.9)
	return m


func _build_materials() -> void:
	for i: int in 4:
		_stone.append(_stone_mat([Color(0.3, 0.3, 0.31), Color(0.34, 0.33, 0.33), Color(0.27, 0.28, 0.3),
				Color(0.36, 0.34, 0.32)][i], 3 + i))
	_prop_stone = _stone_mat(Color(0.42, 0.40, 0.43), 21)
	_iron = StandardMaterial3D.new()
	_iron.albedo_color = Color(0.13, 0.12, 0.14)
	_iron.metallic = 0.8
	_iron.roughness = 0.45


func _restyle_cells() -> void:
	for c: Node in arena.get_children():
		if not (c is StaticBody3D):
			continue
		for m: Node in c.get_children():
			if m is MeshInstance3D:
				var cell := arena.world_to_cell((c as Node3D).position)
				var h := absi(cell.x * 7 + cell.y * 13 + cell.x * cell.y) % _stone.size()
				(m as MeshInstance3D).material_override = _stone[h]


# --- environment ----------------------------------------------------------------------------------

func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035, 0.035, 0.06)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.32, 0.34, 0.44)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.1
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 1.2
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.fog_enabled = true
	env.fog_light_color = Color(0.07, 0.08, 0.12)
	env.fog_density = 0.02
	env.fog_height = -1.0
	env.fog_height_density = 0.35
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.92
	env.adjustment_contrast = 1.08
	if RenderingServer.get_current_rendering_method() == "forward_plus":
		env.ssao_enabled = true
		env.ssao_intensity = 1.6
		env.volumetric_fog_enabled = true
		env.volumetric_fog_density = 0.018
		env.volumetric_fog_albedo = Color(0.6, 0.62, 0.8)
		env.volumetric_fog_emission = Color(0.01, 0.012, 0.025)
	if for_fight:
		env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		env.ambient_light_energy = 0.8
		env.adjustment_contrast = 1.0
		env.adjustment_saturation = 0.85
		env.glow_bloom = 0.02
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	moon = DirectionalLight3D.new()
	moon.name = "Moon"
	moon.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
	moon.light_color = Color(0.62, 0.7, 1.0)
	moon.light_energy = 0.9
	moon.shadow_enabled = true
	moon.shadow_opacity = 0.7 if for_fight else 1.0
	moon.directional_shadow_max_distance = 40.0
	add_child(moon)
	var travel := -moon.basis.z
	SpriteQuad.key_light_dir = Vector3(travel.x, 0.0, travel.z).normalized()
	SpriteQuad.key_light_reach = Vector2(travel.x, travel.z).length() / absf(travel.y)


func _build_abyss() -> void:
	var floor_mesh := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(120, 120)
	floor_mesh.mesh = pm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.03, 0.03, 0.05)
	m.roughness = 1.0
	floor_mesh.material_override = m
	floor_mesh.position = arena.center() + Vector3(0, -9.0, 0)
	add_child(floor_mesh)
	# rock spires below and around the plateau, swallowed by fog
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	for i: int in 22:
		var a := TAU * i / 22.0 + rng.randf() * 0.2
		var r := rng.randf_range(11.0, 18.0)
		var spire := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = rng.randf_range(0.3, 0.9)
		cm.bottom_radius = cm.top_radius + rng.randf_range(0.8, 1.8)
		cm.height = rng.randf_range(3.0, 7.0)
		cm.radial_segments = 6
		spire.mesh = cm
		spire.material_override = _stone[2]
		spire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spire.position = arena.center() + Vector3(cos(a) * r, -9.0 + cm.height * 0.5, sin(a) * r)
		spire.rotation.y = rng.randf() * TAU
		add_child(spire)
	# the cliff the arena stands on
	var cliff := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(arena.width - 0.4, 8.0, arena.depth - 0.4)
	cliff.mesh = bm
	cliff.material_override = _stone[2]
	cliff.position = arena.center() + Vector3(0, -5.0, 0)
	add_child(cliff)


# --- props ----------------------------------------------------------------------------------------

func _base(cell_arr: Array, offset: Array = [0.5, 0.5]) -> Vector3:
	var cell := Vector2i(int(cell_arr[0]), int(cell_arr[1]))
	return Vector3(cell.x + float(offset[0]), arena.cell_top(cell), cell.y + float(offset[1]))


func _mesh(mesh: Mesh, mat: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	(parent if parent != null else self).add_child(mi)
	mi.position = pos
	mi.rotation_degrees = rot
	return mi


func _cyl(r_top: float, r_bot: float, h: float, seg: int = 10) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r_top
	c.bottom_radius = r_bot
	c.height = h
	c.radial_segments = seg
	return c


func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


func _build_prop(p: Dictionary) -> void:
	var at := _base(p["cell"], p.get("offset", [0.5, 0.5]))
	match p["type"]:
		"pillar":
			var h := float(p.get("height", 3.0))
			_mesh(_box(Vector3(0.9, 0.25, 0.9)), _prop_stone, at + Vector3(0, 0.125, 0))
			_mesh(_cyl(0.3, 0.33, h, 12), _prop_stone, at + Vector3(0, 0.25 + h * 0.5, 0))
			_mesh(_cyl(0.24, 0.31, 0.35, 7), _prop_stone, at + Vector3(0.05, 0.3 + h, 0.02), Vector3(14, 30, -9))
			if h > 2.8:
				_mesh(_box(Vector3(0.85, 0.22, 0.85)), _prop_stone, at + Vector3(0, 0.36 + h, 0), Vector3(6, 15, -4))
		"wall":
			var length := int(p.get("length", 1))
			var h := float(p.get("height", 2.0))
			var along := Vector3(1, 0, 0) if p.get("axis", "x") == "x" else Vector3(0, 0, 1)
			for k: int in length * 3:
				var hh := h * (0.55 + 0.45 * absf(sin(k * 1.7 + 0.4)))
				var pos := at + along * (k / 3.0 - 0.33) + Vector3(0, hh * 0.5, 0)
				var size := Vector3(0.36, hh, 0.5) if along.x > 0.0 else Vector3(0.5, hh, 0.36)
				_mesh(_box(size), _stone[k % 4], pos)
		"brazier":
			var root := Node3D.new()
			add_child(root)
			root.position = at
			for k: int in 3:
				var a := TAU * k / 3.0
				_mesh(_cyl(0.025, 0.035, 0.9), _iron, Vector3(cos(a) * 0.18, 0.42, sin(a) * 0.18), Vector3(sin(a) * 12, 0, -cos(a) * 12), root)
			_mesh(_cyl(0.34, 0.18, 0.24, 12), _iron, Vector3(0, 0.92, 0), Vector3.ZERO, root)
			_fire(at + Vector3(0, 1.05, 0), 1.0, 3.2, 6.0, true)
		"candles":
			var wax := StandardMaterial3D.new()
			wax.albedo_color = Color(0.85, 0.8, 0.68)
			wax.roughness = 0.6
			for k: int in 5:
				var a := k * 2.4
				var r := 0.1 + 0.08 * (k % 3)
				var h := 0.12 + 0.07 * ((k * 7) % 4)
				var pos := at + Vector3(cos(a) * r, h * 0.5, sin(a) * r)
				_mesh(_cyl(0.03, 0.034, h, 8), wax, pos)
				var flame := _mesh(_sphere(0.022), _emissive(FIRE, 6.0), pos + Vector3(0, h * 0.5 + 0.03, 0))
				flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_fire(at + Vector3(0, 0.35, 0), 0.0, 1.0, 2.6, false)
		"statue":
			var stone := _prop_stone
			_mesh(_box(Vector3(1.4, 0.5, 1.2)), stone, at + Vector3(0, 0.25, 0))
			_mesh(_cyl(0.28, 0.62, 2.2, 9), stone, at + Vector3(0, 1.6, 0))
			_mesh(_sphere(0.32), stone, at + Vector3(0, 2.85, 0.06))
			_mesh(_cyl(0.05, 0.34, 0.5, 9), stone, at + Vector3(0, 3.05, -0.04), Vector3(-12, 0, 0))
			_mesh(_box(Vector3(0.18, 0.9, 0.2)), stone, at + Vector3(-0.42, 2.0, 0.32), Vector3(-50, 0, 18))
			_mesh(_box(Vector3(0.18, 0.9, 0.2)), stone, at + Vector3(0.42, 2.0, 0.32), Vector3(-50, 0, -18))
			# the lantern the statue holds: the warden's soul-light
			var lantern_pos := at + Vector3(0, 1.95, 0.72)
			_mesh(_box(Vector3(0.26, 0.34, 0.26)), _emissive(SOUL, 3.0), lantern_pos)
			_fire(lantern_pos, 0.0, 2.2, 5.5, true, SOUL)
		"banner":
			_mesh(_cyl(0.035, 0.035, 3.6), _iron, at + Vector3(0, 1.8, -0.3))
			_mesh(_cyl(0.025, 0.025, 1.1), _iron, at + Vector3(0, 3.5, -0.3), Vector3(0, 0, 90))
			var cloth := MeshInstance3D.new()
			var q := PlaneMesh.new()
			q.size = Vector2(1.0, 2.2)
			q.orientation = PlaneMesh.FACE_Z
			q.subdivide_depth = 12
			q.subdivide_width = 4
			cloth.mesh = q
			var bm := ShaderMaterial.new()
			bm.shader = BANNER_SHADER
			cloth.material_override = bm
			add_child(cloth)
			cloth.position = at + Vector3(0, 2.4, -0.26)
		"grave":
			var stone := _stone[3]
			var g := Node3D.new()
			add_child(g)
			g.position = at
			g.rotation_degrees = Vector3(float(p.get("tilt", 0.0)), float(p.get("tilt", 0.0)) * 3.0, float(p.get("tilt", 0.0)) * 0.5)
			_mesh(_box(Vector3(0.55, 0.65, 0.14)), stone, Vector3(0, 0.32, 0), Vector3.ZERO, g)
			_mesh(_cyl(0.275, 0.275, 0.14, 14), stone, Vector3(0, 0.65, 0), Vector3(90, 0, 0), g)
			# Iron mourning bell on a hook (the order's own symbol; no real-world religious marks).
			_mesh(_box(Vector3(0.03, 0.08, 0.03)), _iron, Vector3(0, 0.66, 0.1), Vector3.ZERO, g)
			_mesh(_cyl(0.035, 0.09, 0.15, 12), _iron, Vector3(0, 0.55, 0.1), Vector3.ZERO, g)
		"tree":
			var bark := StandardMaterial3D.new()
			bark.albedo_color = Color(0.09, 0.075, 0.08)
			bark.roughness = 1.0
			_branch(at, Vector3(0, 0, 0), 0.16, 2.4, 0, bark)
		"rubble":
			var rng := RandomNumberGenerator.new()
			rng.seed = int(p["cell"][0]) * 31 + int(p["cell"][1])
			for k: int in 6:
				var s := rng.randf_range(0.12, 0.32)
				_mesh(_box(Vector3(s, s * 0.7, s * 1.2)), _stone[k % 4],
						at + Vector3(rng.randf_range(-0.4, 0.4), s * 0.3, rng.randf_range(-0.4, 0.4)),
						Vector3(rng.randf_range(-20, 20), rng.randf_range(0, 360), rng.randf_range(-20, 20)))


func _branch(pos: Vector3, rot: Vector3, radius: float, length: float, depth: int, mat: Material) -> void:
	var b := Basis.from_euler(rot * PI / 180.0)
	var up := b * Vector3.UP
	_mesh(_cyl(radius * 0.6, radius, length, 6), mat, pos + up * length * 0.5, rot)
	if depth >= 3:
		return
	var end := pos + up * length
	for k: int in 2:
		var side := -1.0 if k == 0 else 1.0
		_branch(end, rot + Vector3(side * (22.0 + depth * 6.0), 70.0 * side + depth * 40.0, side * 18.0), radius * 0.6, length * 0.62, depth + 1, mat)


func _sphere(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 10
	s.rings = 6
	return s


func _emissive(c: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c * energy
	return m


## A flickering light, optionally with flame and ember particles.
func _fire(pos: Vector3, size: float, energy: float, light_range: float, shadows: bool, color: Color = FIRE) -> void:
	var l := OmniLight3D.new()
	l.light_color = color
	l.light_energy = energy
	l.omni_range = light_range
	l.omni_attenuation = 1.4
	l.shadow_enabled = shadows
	l.shadow_caster_mask &= ~SpriteQuad.SHADOW_LAYER
	add_child(l)
	l.add_to_group("firelight")
	l.position = pos + Vector3(0, 0.25, 0)
	_flames.append({"light": l, "energy": energy, "phase": float(_flames.size()) * 1.37})
	if size <= 0.0:
		return
	for layer: int in 2:
		var p := CPUParticles3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.22, 0.22) * size if layer == 0 else Vector2(0.035, 0.035)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo = true
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		if layer == 0:
			m.albedo_texture = _soft_dot()
		q.material = m
		p.mesh = q
		p.use_fixed_seed = true
		p.seed = 17 + _flames.size() * 5 + layer
		p.amount = 28 if layer == 0 else 14
		p.lifetime = 0.7 if layer == 0 else 1.8
		p.preprocess = 2.0
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		p.emission_sphere_radius = 0.12 * size
		p.direction = Vector3.UP
		p.spread = 12.0 if layer == 0 else 30.0
		p.gravity = Vector3(0, 1.2, 0) if layer == 0 else Vector3(0.3, 0.6, 0.1)
		p.initial_velocity_min = 0.3 if layer == 0 else 0.6
		p.initial_velocity_max = 0.8 if layer == 0 else 1.4
		p.scale_amount_min = 0.6
		p.scale_amount_max = 1.2
		var g := Gradient.new()
		if layer == 0:
			g.set_color(0, Color(1.0, 0.85, 0.5, 0.9) * Color(color, 1.0) * 2.0)
			g.add_point(0.4, Color(1.0, 0.45, 0.15, 0.7) * Color(color, 1.0) * 1.6)
			g.set_color(g.get_point_count() - 1, Color(0.3, 0.05, 0.02, 0.0))
		else:
			g.set_color(0, Color(1.0, 0.7, 0.3, 1.0) * 3.0)
			g.set_color(1, Color(1.0, 0.3, 0.1, 0.0))
		p.color_ramp = g
		add_child(p)
		p.position = pos
		p.emitting = true


static var _dot: Texture2D


static func _soft_dot() -> Texture2D:
	if _dot == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 64
		t.height = 64
		_dot = t
	return _dot


func _build_ash() -> void:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.04, 0.04)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	q.material = m
	p.mesh = q
	p.use_fixed_seed = true
	p.seed = 5
	p.amount = 260
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(arena.width * 0.7, 0.5, arena.depth * 0.7)
	p.direction = Vector3(0.3, -1, 0.1)
	p.spread = 25.0
	p.gravity = Vector3(0.15, -0.25, 0.05)
	p.initial_velocity_min = 0.2
	p.initial_velocity_max = 0.5
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.5
	p.color = Color(0.7, 0.68, 0.72, 0.7)
	add_child(p)
	p.position = arena.center() + Vector3(0, 7.5, 0)
	p.emitting = true


func _build_mist() -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(arena.width + 10.0, arena.depth + 10.0)
	mi.mesh = pm
	var m := ShaderMaterial.new()
	m.shader = MIST_SHADER
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.position = arena.center() + Vector3(0, 0.12, 0)
	var low := mi.duplicate() as MeshInstance3D
	add_child(low)
	low.position = arena.center() + Vector3(0, -1.6, 0)
	low.scale = Vector3(1.8, 1.0, 1.8)
