class_name LookTest
extends RefCounted
## Four directions for the battlefield, to choose by eye (`-- --look=low|pixel|side|chunky`). Sketches, not finished maps:
## low = the camera comes down to her eye level, pixel = the same view with stone drawn as pixel art in her palette,
## side = a fight seen from the side, on one floor, chunky = simple solid 3D with coarse textures, camera behind her.

const STONE: Shader = preload("res://assets/shaders/pixel_stone.gdshader")
const NAVE: String = "res://assets/looks/nave.png"
const PITCH: Dictionary = {"low": -15.0, "pixel": -30.0, "side": -12.0, "chunky": -24.0}


static func aim(look: String) -> void:
	CameraRig.pitch_deg = PITCH.get(look, CameraRig.ISO_PITCH_DEG)


static func frame(look: String, rig: CameraRig) -> void:
	match look:
		"low":
			rig.raise = 1.7
		"side":
			rig.camera.size = 8.25
			rig.raise = 1.9


static func _stone(turn: float, slab: Vector2, brightness: float = 1.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = STONE
	m.set_shader_parameter("turn", turn)
	m.set_shader_parameter("slab", slab)
	m.set_shader_parameter("brightness", brightness)
	return m


static func dress(look: String, world: CombatWorld, dressing: ArtSet) -> void:
	if look == "chunky":
		_dress_chunky(world, dressing)
		return
	var stone := _stone(0.0, Vector2.ONE)
	var arena := world.arena
	var near := Vector3(1, 0, 1).normalized()
	for m: MeshInstance3D in dressing.find_children("*", "MeshInstance3D", true, false):
		if m.material_override is StandardMaterial3D and ((m.material_override as StandardMaterial3D) in dressing._stone
				or m.material_override == dressing._prop_stone):
			m.material_override = stone
		elif m.material_override is ShaderMaterial:
			m.visible = false  # mist: soft gradients have no place in pixel art
	for e: WorldEnvironment in dressing.find_children("*", "WorldEnvironment", true, false):
		e.environment.background_color = Color("#160b12")
		e.environment.fog_enabled = false
		e.environment.glow_enabled = false
		e.environment.adjustment_enabled = false
		e.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
		e.environment.tonemap_exposure = 1.0
	for f: Dictionary in dressing._flames:
		f["energy"] = float(f["energy"]) * (0.4 if look == "side" else 0.65)
	dressing.moon.light_energy = 0.55
	dressing.moon.light_color = Color(0.85, 0.8, 1.0)
	for c: Node in arena.get_children():
		if not c is StaticBody3D or not String(c.name).begins_with("Cell"):
			continue
		var body := c as StaticBody3D
		var cell := arena.world_to_cell(body.position)
		var in_front := (body.position - arena.center()).dot(near) > -1.0
		for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
			m.material_override = stone
			(m.mesh as BoxMesh).size.x = 1.0
			(m.mesh as BoxMesh).size.z = 1.0
			m.visible = look == "pixel" or (look == "low" and (arena.height_steps(cell) == 0 or not in_front))
	if look == "pixel":
		return
	# a floor under everything, and the nave behind it
	var floor_mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(60, 4, 18.0 if look == "low" else 7.0)
	floor_mesh.mesh = box
	floor_mesh.material_override = _stone(-PI / 4.0, Vector2(1.5, 1.0)) if look == "side" else stone
	world.add_child(floor_mesh)
	floor_mesh.rotation.y = PI / 4.0
	floor_mesh.position = arena.center() + Vector3.DOWN * (2.02 if look == "low" else 2.0) + (near * -0.9 if look == "side" else Vector3.ZERO)
	var back := MeshInstance3D.new()
	var picture := ImageTexture.create_from_image((load(NAVE) as Texture2D).get_image())
	var card := QuadMesh.new()
	var px := 11.0 / 240.0
	card.size = Vector2(picture.get_width(), picture.get_height()) * px
	back.mesh = card
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_texture = picture
	paint.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	back.material_override = paint
	world.add_child(back)
	back.rotation_degrees = Vector3(CameraRig.pitch_deg, 45.0, 0.0)
	var far := 9.0 if look == "low" else 4.4
	back.position = arena.center() - near * far + back.basis.y * (card.size.y * 0.5 - 38.0 * px)
	for p: Node in dressing.get_children():  # what stood on the hidden cells goes with them
		var in_front := p is Node3D and ((p as Node3D).position - arena.center()).dot(near) > 0.5
		if p is Node3D and not p is DirectionalLight3D and (look == "side" and not p is Light3D or look == "low" and in_front):
			(p as Node3D).visible = false


# --- chunky: few faces, coarse textures, strong colours, a camera behind her -----------------------

## Follows from behind and above, always looking the same way, so the recorded fight plays the same.
class ChaseCamera:
	extends Camera3D
	var world: CombatWorld
	var ahead: Vector3 = Vector3(1, 0, -1).normalized().rotated(Vector3.UP, -0.5)
	var _at: Vector3 = Vector3.INF

	func _physics_process(_delta: float) -> void:
		var to := world.controlled().global_position
		to.y = 0.0
		_at = to if _at == Vector3.INF else _at.lerp(to, 0.12)
		global_position = _at - ahead * 4.7 + Vector3.UP * 3.2
		look_at(_at + ahead * 1.6 + Vector3.UP * 0.75)


static func _coarse(tones: Array[Color], seed_value: int, scale: float) -> StandardMaterial3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var img := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(tones[1])
	for k: int in 70:  # blotches a few texels wide, wrapped at the edges
		var c := tones[rng.randi() % tones.size()]
		var x := rng.randi() % 32
		var y := rng.randi() % 32
		for j: int in rng.randi_range(1, 3):
			for i: int in rng.randi_range(1, 5):
				img.set_pixel((x + i) % 32, (y + j) % 32, c)
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * scale
	m.roughness = 1.0
	m.metallic_specular = 0.0
	return m


static func _put(world: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	world.add_child(mi)
	mi.position = pos
	mi.rotation_degrees = rot
	return mi


## Any mesh with hard faces and pushed corners: every block looks hewn, none is a clean box.
static func _hewn(source: PrimitiveMesh, amount: float, seed_value: int) -> ArrayMesh:
	var a := source.get_mesh_arrays()
	var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i: int in a[Mesh.ARRAY_INDEX]:
		var v := verts[i]
		var h := hash(Vector3i((v * 50.0).round()) + Vector3i.ONE * seed_value)
		st.add_vertex(v + Vector3(h % 97, (h / 97) % 97, (h / 9409) % 97) / 97.0 * amount - Vector3.ONE * amount * 0.5)
	st.generate_normals()
	return st.commit()


static func _hill(at: Vector2, mid: Vector2) -> float:
	var out := maxf(0.0, at.distance_to(mid) - 9.5)
	return minf(out * 0.42, 5.0) * (0.55 + 0.45 * sin(at.x * 0.37 + 1.0) * cos(at.y * 0.31)) - 0.02


static func _dress_chunky(world: CombatWorld, dressing: ArtSet) -> void:
	var arena := world.arena
	var mid := arena.center()
	for p: Node in dressing.get_children():
		if p is Node3D and not p is DirectionalLight3D:
			(p as Node3D).visible = false
	for m: MeshInstance3D in arena.find_children("*", "MeshInstance3D", true, false):
		m.visible = false
	var moss := _coarse([Color("#1c4a42"), Color("#256052"), Color("#33785a"), Color("#205248")], 3, 0.5)
	var stone := _coarse([Color("#3f3d58"), Color("#4f4c6a"), Color("#625d7c"), Color("#474462")], 5, 0.6)
	var dark := _coarse([Color("#2b1c33"), Color("#38243f"), Color("#452d4c")], 8, 0.8)
	var blood := _coarse([Color("#7d1f33"), Color("#a02a3c"), Color("#8c2438")], 9, 0.8)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for z: int in range(-14, 14):
		for x: int in range(-14, 14):
			var c: Array[Vector3] = []
			for o: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
				var g := Vector2(mid.x, mid.z) + (Vector2(x, z) + o) * 2.0
				c.append(Vector3(g.x, _hill(g, Vector2(mid.x, mid.z)), g.y))
			for i: int in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(c[i])
	st.generate_normals()
	_put(world, st.commit(), moss, Vector3.ZERO)

	var box := BoxMesh.new()
	for cell_z: int in arena.depth:  # the arena's own walls, as hewn blocks in the same places
		for cell_x: int in arena.width:
			var cell := Vector2i(cell_x, cell_z)
			var h := arena.cell_top(cell)
			if arena.height_steps(cell) > 0:
				box = BoxMesh.new()
				box.size = Vector3(1.04, h + 0.3, 1.04)
				_put(world, _hewn(box, 0.13, cell_x * 7 + cell_z), stone, arena.cell_center(cell) + Vector3.DOWN * (h * 0.5 + 0.12))
			elif (cell_x * 5 + cell_z * 3) % 7 < 2:  # flagstones sunk in the moss
				box = BoxMesh.new()
				box.size = Vector3(0.82, 0.12, 0.72)
				_put(world, _hewn(box, 0.08, cell_x + cell_z * 9), stone, arena.cell_center(cell) + Vector3.DOWN * 0.035, Vector3(0, (cell_x * 37) % 40 - 20, 0))

	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for k: int in 46:  # ring of ruins: dead trees, graves, boulders, broken arches
		var a := TAU * k / 46.0 + rng.randf() * 0.12
		var r := rng.randf_range(8.6, 20.0)
		var g := Vector2(mid.x + cos(a) * r, mid.z + sin(a) * r)
		var at := Vector3(g.x, _hill(g, Vector2(mid.x, mid.z)), g.y)
		var turn := Vector3(rng.randf_range(-6, 6), rng.randf() * 360.0, rng.randf_range(-6, 6))
		match k % 5:
			0, 3:
				_tree(world, dark, blood, at, rng)
			1:
				var rock := SphereMesh.new()
				rock.radial_segments = 6
				rock.rings = 3
				rock.radius = rng.randf_range(0.6, 1.5)
				rock.height = rock.radius * 1.7
				_put(world, _hewn(rock, rock.radius * 0.35, k), stone, at + Vector3.UP * rock.radius * 0.35, turn)
			2:
				box = BoxMesh.new()
				box.size = Vector3(0.75, 1.3, 0.3)
				_put(world, _hewn(box, 0.12, k), stone, at + Vector3.UP * 0.5, turn)
			4:
				var tall := rng.randf_range(2.6, 4.2)
				for side: float in [-1.3, 1.3]:
					box = BoxMesh.new()
					box.size = Vector3(0.8, tall, 0.8)
					var pillar := _put(world, _hewn(box, 0.2, k), stone, at + Vector3.UP * tall * 0.45, Vector3(0, turn.y, 0))
					pillar.position += pillar.basis.x * side
				if r > 12.0:
					box = BoxMesh.new()
					box.size = Vector3(3.9, 0.7, 0.9)
					_put(world, _hewn(box, 0.25, k), stone, at + Vector3.UP * tall * 0.98, Vector3(0, turn.y, 0))

	for e: WorldEnvironment in dressing.find_children("*", "WorldEnvironment", true, false):
		var env := e.environment
		var sky := ProceduralSkyMaterial.new()
		sky.sky_top_color = Color("#2a1746")
		sky.sky_horizon_color = Color("#c2463f")
		sky.sky_curve = 0.22
		sky.ground_horizon_color = Color("#c2463f")
		sky.ground_bottom_color = Color("#2a1746")
		sky.sun_angle_max = 0.0
		env.sky = Sky.new()
		env.sky.sky_material = sky
		env.background_mode = Environment.BG_SKY
		env.ambient_light_color = Color("#7a68b8")
		env.ambient_light_energy = 0.75
		env.fog_enabled = true
		env.fog_height_density = 0.0
		env.fog_density = 0.016
		env.fog_light_color = Color("#6a2f58")
		env.fog_sky_affect = 0.0
		env.glow_enabled = false
		env.adjustment_enabled = false
		env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
		env.tonemap_exposure = 1.0
	dressing.moon.light_color = Color("#ffd9b0")
	dressing.moon.light_energy = 1.0
	dressing.moon.rotation_degrees = Vector3(-40.0, -40.0, 0.0)

	var cam := ChaseCamera.new()
	cam.world = world
	cam.fov = 58.0
	cam.size = 6.3  # what it shows at her distance, for the effects that count in pixels
	world.add_child(cam)
	cam.make_current()


static func _tree(world: Node3D, bark: Material, leaves: Material, at: Vector3, rng: RandomNumberGenerator) -> void:
	var tall := rng.randf_range(2.4, 4.0)
	var trunk := CylinderMesh.new()
	trunk.radial_segments = 5
	trunk.rings = 2
	trunk.bottom_radius = 0.38
	trunk.top_radius = 0.16
	trunk.height = tall
	_put(world, _hewn(trunk, 0.18, int(tall * 100.0)), bark, at + Vector3.UP * tall * 0.45, Vector3(0, rng.randf() * 360.0, 0))
	for k: int in 3:
		var crown := SphereMesh.new()
		crown.radial_segments = 6
		crown.rings = 3
		crown.radius = rng.randf_range(0.7, 1.15)
		crown.height = crown.radius * 1.3
		var off := Vector3(rng.randf_range(-0.8, 0.8), tall * 0.9 + k * 0.45, rng.randf_range(-0.8, 0.8))
		_put(world, _hewn(crown, crown.radius * 0.4, k + int(tall * 90.0)), leaves, at + off)
