class_name NightNave
extends Node3D
## A roofless nave at night, to look at characters in: masonry, pointed arches, graves, candles, fog. Built from engine
## primitives and two coarse textures (prototypes/seris_looks/prepare.py). No collision; a place to look, not a map.
## The far gate is towards -Z. Candle lights are in the group "firelight".

const LOOKS: String = "res://assets/looks/night_"

var floor_mat: StandardMaterial3D
var wall_mat: StandardMaterial3D
var far_mat: StandardMaterial3D
var iron: StandardMaterial3D
var sun: DirectionalLight3D


func _ready() -> void:
	floor_mat = _tex("floor", 0.5)
	wall_mat = _tex("wall", 0.42)
	far_mat = _tex("wall", 0.16)
	iron = _plain(Color(0.07, 0.065, 0.07))
	_sky()
	_ground()
	_arcades()
	_gate()
	_clutter()
	var travel := -sun.basis.z
	SpriteQuad.key_light_dir = Vector3(travel.x, 0.0, travel.z).normalized()
	SpriteQuad.key_light_reach = Vector2(travel.x, travel.z).length() / absf(travel.y)


func _tex(name_: String, scale_: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(LOOKS + name_ + ".png") as Texture2D
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_triplanar_sharpness = 20.0
	m.uv1_scale = Vector3.ONE * scale_
	m.roughness = 1.0
	m.metallic_specular = 0.1
	return m


func _plain(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	return m


func _put(mesh: Mesh, mat: Material, at: Vector3, rot: Vector3 = Vector3.ZERO, parent: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	parent.add_child(mi)
	mi.position = at
	mi.rotation_degrees = rot
	return mi


func _box(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b


func _cone(top: float, bottom: float, h: float, sides: int) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = h
	c.radial_segments = sides
	c.rings = 1
	return c


## A flat outline with thickness, standing upright and facing +Z.
func _slab(points: PackedVector2Array, thick: float, mat: Material, at: Vector3, yaw: float = 0.0) -> void:
	var c := CSGPolygon3D.new()
	c.polygon = points
	c.depth = thick
	c.material = mat
	add_child(c)
	c.position = at
	c.rotation_degrees.y = yaw


func _pointed(half: float, spring: float, steps: int = 7) -> PackedVector2Array:
	var pts := PackedVector2Array([Vector2(-half, 0.0)])
	var r := half * 2.0
	for i: int in steps + 1:
		var a := lerpf(0.0, PI / 3.0, float(i) / steps)
		pts.append(Vector2(half - r * cos(a), spring + r * sin(a)))
	for i: int in range(steps - 1, -1, -1):
		var a := lerpf(0.0, PI / 3.0, float(i) / steps)
		pts.append(Vector2(-half + r * cos(a), spring + r * sin(a)))
	pts.append(Vector2(half, 0.0))
	return pts


## A wall with a pointed opening: one outline running round the outside and back along the arch.
func _arch_wall(width: float, top: float, half: float, spring: float, thick: float, mat: Material, at: Vector3, yaw: float,
		broken: float = 0.0) -> void:
	var pts := PackedVector2Array([Vector2(-width * 0.5, 0.0), Vector2(-width * 0.5, top)])
	if broken > 0.0:
		for i: int in 6:
			pts.append(Vector2(lerpf(-width * 0.5, width * 0.5, (i + 0.5) / 6.0), top - broken * (i / 5.0) - 0.45 * float(i % 2)))
		pts.append(Vector2(width * 0.5, top - broken))
	else:
		pts.append(Vector2(width * 0.5, top))
	pts.append(Vector2(width * 0.5, 0.0))
	var arch := _pointed(half, spring)
	arch.reverse()
	pts.append_array(arch)
	_slab(pts, thick, mat, at, yaw)


func _sky() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color(0.09, 0.105, 0.125)
	sky.sky_horizon_color = Color(0.45, 0.45, 0.41)
	sky.sky_curve = 0.3
	sky.ground_horizon_color = Color(0.36, 0.37, 0.35)
	sky.ground_bottom_color = Color(0.1, 0.1, 0.11)
	sky.sun_angle_max = 0.0
	env.sky = Sky.new()
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.56, 0.66)
	env.ambient_light_energy = 0.42
	env.fog_enabled = true
	env.fog_light_color = Color(0.3, 0.315, 0.315)
	env.fog_density = 0.028
	env.fog_sky_affect = 0.25
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 0.95
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.light_color = Color(0.86, 0.9, 0.92)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 45.0
	add_child(sun)
	sun.look_at_from_position(Vector3(9, 13, -16), Vector3.ZERO)


func _ground() -> void:
	var paving := floor_mat.duplicate() as StandardMaterial3D  # laid askew: joints level with the picture flicker
	paving.uv1_world_triplanar = false
	_put(_box(90, 1, 90), paving, Vector3(0, -0.5, -15), Vector3(0, 14, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i: int in 26:  # slabs that have heaved up
		_put(_box(0.95, 0.12, 0.95), floor_mat, Vector3(rng.randi_range(-5, 5) + 0.5, 0.0, rng.randi_range(-18, 5) + 0.5),
				Vector3(rng.randf_range(-5, 5), 0, rng.randf_range(-5, 5)))
	for i: int in 6:  # wide steps up to the gate
		_put(_box(13.0 - i * 0.4, 0.32, 1.0), wall_mat, Vector3(0, 0.16 + i * 0.32, -17.0 - i * 0.8))


func _arcades() -> void:
	for side: float in [-1.0, 1.0]:
		for i: int in 9:
			var z := 9.0 - i * 4.2
			var ruined := (i * 5 + int(side)) % 4 == 1
			_put(_box(1.3, 0.7, 1.3), wall_mat, Vector3(side * 6.2, 0.35, z))
			_put(_cone(0.42, 0.5, 3.2 if ruined else 5.4, 8), wall_mat, Vector3(side * 6.2, 1.6 if ruined else 2.7, z))
			if ruined:
				continue
			_put(_box(1.15, 0.45, 1.15), wall_mat, Vector3(side * 6.2, 5.6, z))
			_arch_wall(4.2, 5.2, 1.5, 0.9, 0.9, wall_mat, Vector3(side * 6.2 - 0.45, 5.8, z - 2.1), 90.0, 1.8 if i % 3 == 2 else 0.0)
		for i: int in 5:  # outer wall and leaning buttresses
			_arch_wall(8.4, 14.0 - (i % 3) * 2.0, 1.6, 5.0, 1.0, wall_mat, Vector3(side * 12.5 - 0.5, 0, 7.0 - i * 8.4), 90.0, 3.0 if i % 2 == 0 else 0.0)


func _gate() -> void:
	var z := -23.0
	_arch_wall(12.0, 16.0, 2.4, 5.5, 2.0, wall_mat, Vector3(0, 1.8, z), 0.0)
	_arch_wall(6.2, 11.2, 2.0, 5.5, 0.6, wall_mat, Vector3(0, 1.8, z + 1.8), 0.0)
	var black := _plain(Color(0.015, 0.015, 0.02))
	_put(_box(5.0, 10.0, 0.4), black, Vector3(0, 6.0, z - 0.4))
	for x: float in [-1.05, 1.05]:  # one leaf stands open
		_put(_box(2.0, 7.2, 0.25), iron, Vector3(x * (1.0 if x > 0 else 1.5), 5.4, z + (1.2 if x > 0 else 2.0)), Vector3(0, 0.0 if x > 0 else 62.0, 0))
	_slab(PackedVector2Array([Vector2(-6, 0), Vector2(0, 8.5), Vector2(6, 0)]), 2.0, wall_mat, Vector3(0, 17.8, z))
	for side: float in [-1.0, 1.0]:
		_put(_box(5.0, 27.0, 5.0), wall_mat, Vector3(side * 8.4, 13.5, z - 1.0))
		_put(_box(5.6, 0.7, 5.6), wall_mat, Vector3(side * 8.4, 19.0, z - 1.0))
		for w: int in 3:
			_put(_box(0.7, 3.2, 0.3), black, Vector3(side * 8.4 + (w - 1) * 1.4, 23.0, z + 1.5))
		_put(_cone(0.05, 3.3, 12.0, 6), wall_mat, Vector3(side * 8.4, 33.0, z - 1.0))
		for c: Vector2 in [Vector2(-2.4, -2.4), Vector2(2.4, -2.4), Vector2(-2.4, 2.4), Vector2(2.4, 2.4)]:
			_put(_cone(0.02, 0.5, 4.5, 5), wall_mat, Vector3(side * 8.4 + c.x, 29.0, z - 1.0 + c.y))
	_put(_box(9.0, 44.0, 9.0), far_mat, Vector3(3.0, 22.0, z - 22.0))  # the keep behind, almost lost in the fog
	_put(_cone(0.1, 6.0, 20.0, 6), far_mat, Vector3(3.0, 54.0, z - 22.0))


func _clutter() -> void:
	for i: int in 3:  # the way she came in
		_arch_wall(7.0, 9.0, 1.9, 3.2, 1.2, wall_mat, Vector3((i - 1) * 7.0, 0, 13.0), 0.0, 1.2 if i != 1 else 0.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for i: int in 60:
		var s := rng.randf_range(0.12, 0.6)
		var side := -1.0 if i % 2 == 0 else 1.0
		_put(_box(s * 1.4, s, s), wall_mat, Vector3(side * rng.randf_range(3.6, 6.4), s * 0.35, rng.randf_range(-17, 7)),
				Vector3(rng.randf_range(-25, 25), rng.randf() * 360.0, rng.randf_range(-25, 25)))
	for i: int in 13:  # graves crowding the way
		var side := -1.0 if i % 2 == 0 else 1.0
		var at := Vector3(side * rng.randf_range(3.0, 5.0), 0.0, 3.5 - i * 1.6)
		var g := Node3D.new()
		add_child(g)
		g.position = at
		g.rotation_degrees = Vector3(rng.randf_range(-12, 6), rng.randf_range(-20, 20), rng.randf_range(-9, 9))
		_put(_box(0.7, 1.0, 0.2), wall_mat, Vector3(0, 0.45, 0), Vector3.ZERO, g)
		_put(_cone(0.35, 0.35, 0.2, 10), wall_mat, Vector3(0, 0.95, 0), Vector3(90, 0, 0), g)
	var wax := _plain(Color(0.6, 0.54, 0.42))
	var flame := StandardMaterial3D.new()
	flame.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame.albedo_color = Color(1.0, 0.72, 0.32)
	flame.disable_fog = true
	for c: Vector3 in [Vector3(-2.7, 0, -1.2), Vector3(3.3, 0, -8.0), Vector3(-3.4, 0, -13.5), Vector3(2.9, 0, 2.6)]:
		for i: int in 9:
			var a := i * 2.4
			var h := 0.1 + 0.09 * ((i * 5) % 4)
			var at := c + Vector3(cos(a), 0, sin(a)) * (0.1 + 0.05 * i)
			_put(_cone(0.035, 0.045, h, 6), wax, at + Vector3.UP * h * 0.5)
			_put(_box(0.03, 0.08, 0.03), flame, at + Vector3.UP * (h + 0.05))
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.62, 0.34)
		l.light_energy = 1.7
		l.omni_range = 4.5
		l.shadow_enabled = false
		add_child(l)
		l.add_to_group("firelight")
		l.position = c + Vector3.UP * 0.7
	# mist lying on the stones, thicker with distance
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0.0))
	g.add_point(0.6, Color(1, 1, 1, 0.75))
	g.set_color(g.get_point_count() - 1, Color(1, 1, 1, 0.95))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	for i: int in 5:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = gt
		m.albedo_color = Color(0.4, 0.42, 0.41, 0.3)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.disable_fog = true
		var q := QuadMesh.new()
		var tall := 1.6 + i * 1.3
		q.size = Vector2(50, tall)
		_put(q, m, Vector3(0, tall * 0.5, -7.0 - i * 3.6))
