class_name LookTest
extends RefCounted
## Three directions for the battlefield, to choose by eye (`-- --look=low|pixel|side`). Sketches, not finished maps:
## low = the camera comes down to her eye level, pixel = the same view with stone drawn as pixel art in her palette,
## side = a fight seen from the side, on one floor.

const STONE: Shader = preload("res://assets/shaders/pixel_stone.gdshader")
const NAVE: String = "res://assets/looks/nave.png"
const PITCH: Dictionary = {"low": -15.0, "pixel": -30.0, "side": -12.0}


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
