extends Node3D
## Still pictures of three possible Serises in the same dark ruined place. Nothing here moves or plays.
## godot --path prototypes/seris_looks -- --look=a|b|c --view=back|front --out=<png>

const HERE: String = "res://art/"
const HEIGHT_AT_HER: Dictionary = {"back": 4.5, "front": 3.0}  # metres the picture shows at her distance
const ROWS: Dictionary = {"back": {"a": 180, "b": 360, "c": 360}, "front": {"a": 120, "b": 240, "c": 240}}

var look: String = "a"
var view: String = "back"
var out: String = ""
var floor_mat: StandardMaterial3D
var wall_mat: StandardMaterial3D
var far_mat: StandardMaterial3D
var iron: StandardMaterial3D
var cam: Camera3D
var sun: DirectionalLight3D


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--look="):
			look = a.get_slice("=", 1)
		elif a.begins_with("--view="):
			view = a.get_slice("=", 1)
		elif a.begins_with("--out="):
			out = a.get_slice("=", 1)
	var vp := get_viewport()
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
	vp.scaling_3d_scale = float(ROWS[view][look]) / 720.0
	floor_mat = _tex("floor", 0.5)
	wall_mat = _tex("wall", 0.42)
	far_mat = _tex("wall", 0.16)
	iron = _plain(Color(0.07, 0.065, 0.07))
	_sky()
	_ground()
	_arcades()
	_gate()
	_clutter()
	_camera()
	_seris()
	for i: int in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(out)
	get_tree().quit()


func _load(name_: String) -> Texture2D:
	return ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(HERE + name_ + ".png")))


func _tex(name_: String, scale_: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _load(name_)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	(m.albedo_texture as ImageTexture).get_image().generate_mipmaps()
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
	sun.light_energy = 1.15 if view == "back" else 0.6
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 45.0
	add_child(sun)
	sun.look_at_from_position(Vector3(9, 13, -16), Vector3.ZERO)


func _ground() -> void:
	_put(_box(60, 1, 90), floor_mat, Vector3(0, -0.5, -15))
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
		_put(q, m, Vector3(0, tall * 0.5, (-6.0 - i * 4.0) if view == "back" else (-4.0 + i * -0.1 + i * 3.0 if i < 1 else 7.0 + i * 2.0)))


func _camera() -> void:
	cam = Camera3D.new()
	cam.fov = 45.0
	add_child(cam)
	var d := float(HEIGHT_AT_HER[view]) / (2.0 * tan(deg_to_rad(22.5)))
	if view == "back":
		cam.position = Vector3(-0.9, 0.9, 0) + Vector3(0.05, 0.27, 1.0).normalized() * d
		cam.look_at(Vector3(-0.55, 1.75, -4))
	else:
		cam.position = Vector3(0.0, 0.95, 0) + Vector3(-0.25, 0.1, -1.0).normalized() * d
		cam.look_at(Vector3(0.0, 1.2, 0))
	cam.make_current()


func _seris() -> void:
	if look == "c":
		_model()
	else:
		_drawing()


## A card parallel to the picture, one drawn pixel per picture pixel, feet on the stones.
func _drawing() -> void:
	var tex := _load("%s_%s" % [look, view])
	var img := tex.get_image()
	var used := img.get_used_rect()
	var depth := -(cam.global_transform.affine_inverse() * Vector3.ZERO).z
	var px := 2.0 * depth * tan(deg_to_rad(cam.fov * 0.5)) / float(ROWS[view][look])
	var q := QuadMesh.new()
	q.size = Vector2(img.get_width(), img.get_height()) * px
	var local := cam.global_transform.affine_inverse() * Vector3.ZERO
	# feet: the middle of the lowest rows of her body, not of the haft
	var feet_x := {"a_back": 45.0, "a_front": 58.0, "b_back": 104.0, "b_front": 106.0}["%s_%s" % [look, view]] as float
	local.x += (img.get_width() * 0.5 - feet_x) * px
	local.y += (used.end.y - img.get_height() * 0.5 - 1.0) * px
	var odd := Vector2(img.get_width() % 2, img.get_height() % 2) * 0.5
	local.x = (roundf(local.x / px) + odd.x + (0.0 if int(ROWS[view][look] * 16.0 / 9.0) % 2 == 0 else 0.5)) * px
	local.y = (roundf(local.y / px) + odd.y) * px
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = tex
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.no_depth_test = true
	m.disable_fog = true
	m.render_priority = 10
	var card := _put(q, m, Vector3.ZERO)
	card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	card.global_transform = cam.global_transform * Transform3D(Basis.IDENTITY, local)
	var sm := m.duplicate() as StandardMaterial3D
	sm.no_depth_test = false
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	var twin := _put(q, sm, Vector3.ZERO)
	twin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	var toward := Vector3(sun.global_basis.z.x, 0, sun.global_basis.z.z).normalized()
	if view == "front":
		toward = -toward
	twin.look_at_from_position(Vector3.UP * (used.end.y - img.get_height() * 0.5) * px, Vector3.UP * (used.end.y - img.get_height() * 0.5) * px + (toward if view == "front" else toward), Vector3.UP)


## The 3D model he saw on 2026-12-14, cut down to few faces with a coarse texture, lit by the place itself.
func _model() -> void:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	doc.append_from_file(ProjectSettings.globalize_path(HERE + "seris_trellis1_v1.glb"), state)
	var root := doc.generate_scene(state)
	var src: Mesh
	for n: Node in root.find_children("*", "", true, false):
		if n is MeshInstance3D:
			src = (n as MeshInstance3D).mesh
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, src.surface_get_arrays(0))
	im.generate_lods(60.0, 25.0, [])
	var idx: PackedInt32Array = im.get_surface_arrays(0)[Mesh.ARRAY_INDEX]
	for l: int in im.get_surface_lod_count(0):
		var got := im.get_surface_lod_indices(0, l)
		print("lod ", l, " faces ", got.size() / 3)
		if got.size() / 3 > 3200:
			idx = got
	print("faces used ", idx.size() / 3)
	var arrays := im.get_surface_arrays(0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in idx:
		st.set_uv((arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array)[i])
		st.add_vertex((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)[i])
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	var tex := (src.surface_get_material(0) as BaseMaterial3D).albedo_texture.get_image()
	tex.decompress()
	tex.convert(Image.FORMAT_RGB8)
	tex.resize(256, 256, Image.INTERPOLATE_LANCZOS)
	for y: int in 256:
		for x: int in 256:
			var c := tex.get_pixel(x, y)
			var v := c.get_luminance()
			c = Color(v, v, v).lerp(c, 0.72) * (1.35 if view == "back" else 0.95)
			tex.set_pixel(x, y, Color(roundf(c.r * 20) / 20, roundf(c.g * 20) / 20, roundf(c.b * 20) / 20))
	mat.albedo_texture = ImageTexture.create_from_image(tex)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.roughness = 0.85
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var her := Node3D.new()
	add_child(her)
	her.rotation_degrees.y = 180.0 - 20.0 if view == "back" else 180.0 + 5.0
	var body := _put(st.commit(), mat, Vector3(0, 0.875, 0), Vector3.ZERO, her)
	body.scale = Vector3.ONE * 1.75
	root.free()
	# scythe in her right hand
	var s := Node3D.new()
	her.add_child(s)
	s.position = Vector3(-0.47, 0, 0.05)
	s.rotation_degrees = Vector3(0, 0, 3)
	var wood := _plain(Color(0.2, 0.12, 0.1))
	_put(_cone(0.017, 0.02, 2.2, 6), wood, Vector3(0, 1.1, 0), Vector3.ZERO, s)
	_put(_box(0.09, 0.15, 0.07), _plain(Color(0.5, 0.36, 0.17)), Vector3(0, 2.15, 0), Vector3.ZERO, s)
	var steel := _plain(Color(0.62, 0.65, 0.66))
	steel.metallic = 0.3
	var pts := PackedVector2Array()
	for i: int in 13:
		var t := i / 12.0
		pts.append(Vector2(-t * 0.62, 0.05 + 0.12 * sin(t * PI * 0.55) - 0.44 * pow(t, 2.4)))
	for i: int in range(12, -1, -1):
		var t := i / 12.0
		pts.append(Vector2(-t * 0.6, -0.07 + 0.12 * sin(t * PI * 0.55) - 0.44 * pow(t, 2.4) + 0.115 * t))
	var blade := CSGPolygon3D.new()
	blade.polygon = pts
	blade.depth = 0.02
	blade.material = steel
	s.add_child(blade)
	blade.position = Vector3(0, 2.13, 0.01)
