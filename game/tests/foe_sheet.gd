extends Node3D
## The dead one beside the other, front, side and back, in the Vale's own light: xvfb-run ... godot --path game res://tests/foe_sheet.tscn
##   --rendering-method forward_plus -- --out=/abs/sheet.png [--who=husk,lid,mourner]

func _ready() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.16, 0.17, 0.19)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.55, 0.6, 0.7)
	env.environment.ambient_light_energy = 0.7
	add_child(env)
	for spec: Array in [[Vector3(-40, 35, 0), 1.6, Color(1.0, 0.92, 0.8)], [Vector3(-20, 200, 0), 1.0, Color(0.6, 0.75, 1.0)]]:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = spec[0]
		sun.light_energy = spec[1]
		sun.light_color = spec[2]
		add_child(sun)
	var who := Args.get_value("who", "husk,lid,mourner,bearer").split(",")
	for i: int in who.size():
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://assets/shaders/horde_foe.gdshader")
		mat.set_shader_parameter("heat", 1.5)
		mat.set_shader_parameter("grime", 1.0)
		mat.set_shader_parameter("her_depth", 0.0)
		for k: int in 3:
			var one := MeshInstance3D.new()
			one.mesh = ValeFoes.build(who[i])
			one.material_override = mat
			one.position = Vector3((i * 3 + k) * 1.9, 0, 0)
			one.rotation.y = [0.35, PI / 2.0, PI + 0.3][k]
			add_child(one)
	var cam := Camera3D.new()
	add_child(cam)
	var wide := who.size() * 3 * 1.9
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.size = wide + 0.6
	cam.position = Vector3((wide - 1.9) * 0.5, 1.9, 12)
	cam.rotation_degrees.x = -4
	cam.make_current()
	for i: int in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(Args.get_value("out"))
	get_tree().quit()
