class_name LabEnvironment
## Night lighting shared by lab scenes (same setup as the M0 PoC): ambient, moon with shadows, a torch.
## Also tells SpriteQuad where the key light comes from, for the light-facing shadow twin.


static func build(parent: Node) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.045, 0.06)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.32, 0.42)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	parent.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "Moon"
	sun.rotation_degrees = Vector3(-55.0, -30.0, 0.0)
	sun.light_color = Color(0.8, 0.82, 1.0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	parent.add_child(sun)
	var travel := -sun.basis.z
	SpriteQuad.key_light_dir = Vector3(travel.x, 0.0, travel.z).normalized()
	SpriteQuad.key_light_reach = Vector2(travel.x, travel.z).length() / absf(travel.y)
	var torch := OmniLight3D.new()
	torch.name = "Torch"
	torch.position = Vector3(8.5, 2.2, 2.5)
	torch.light_color = Color(1.0, 0.55, 0.25)
	torch.light_energy = 2.5
	torch.omni_range = 5.0
	torch.shadow_enabled = true
	torch.shadow_caster_mask &= ~SpriteQuad.SHADOW_LAYER
	parent.add_child(torch)
