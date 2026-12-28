extends Node3D
## A body alone, without effects, seen at once from the front, the side and the back, playing one thing after another as the game
## strings them: what limbs and weapon do is judged on this, never on a film with dust and light in it. Forward+ only.
##   xvfb-run -a godot --path game --rendering-method forward_plus --fixed-fps 60 res://tests/body_film.tscn -- --who=man --out=/abs/dir
##       --play=idle:60,walk:80,run:80,cut_down:17,cut_back:17,cut_fall:32,rest:20,dash:20   [--anatomy] [--rows=540] [--wide=640]
## idle, walk, run, rest (weapon up) and dash are ways of being; anything else is a move, for so many ticks from its first
## (`move:62-84` from its 62nd). One picture for each tick; list.txt says what each shows.

const WAYS: Dictionary = {"idle": 0.0, "rest": 0.0, "walk": 1.4, "run": 6.5}


func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.115, 0.118, 0.145)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.54, 0.54, 0.58)
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	for turn: Vector2 in [Vector2(-38, -35), Vector2(-25, 150)]:
		var sun := DirectionalLight3D.new()
		sun.light_energy = 1.4 if turn.y < 0.0 else 0.7
		sun.rotation_degrees = Vector3(turn.x, turn.y, 0)
		sun.shadow_enabled = turn.y < 0.0
		add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(80, 80)
	ground.mesh = plane
	var slabs := Image.create(64, 64, false, Image.FORMAT_RGB8)
	slabs.fill(Color(0.62, 0.62, 0.64))
	slabs.fill_rect(Rect2i(0, 0, 32, 32), Color.WHITE)
	slabs.fill_rect(Rect2i(32, 32, 32, 32), Color.WHITE)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.24, 0.235, 0.24)
	mat.albedo_texture = ImageTexture.create_from_image(slabs)
	mat.uv1_scale = Vector3(80, 80, 80)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.roughness = 1.0
	ground.material_override = mat
	add_child(ground)
	var size := Vector2i(int(Args.get_value("wide", "640")), int(Args.get_value("rows", "540")))
	var wins: Array[SubViewport] = []
	var cams: Array[Camera3D] = []
	for i: int in 3:
		var win := SubViewport.new()
		win.size = size
		win.world_3d = get_world_3d()
		win.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(win)
		var cam := Camera3D.new()
		cam.fov = 32.0
		win.add_child(cam)
		cam.make_current()
		wins.append(win)
		cams.append(cam)
	var who := Args.get_value("who", "man")
	var rig: HeroRig = HeroReeve.new() if who == "man" else ArtsWolf.new()
	add_child(rig)
	ArtPoses.teach(rig)
	var sight: Node3D = null
	if Args.has("anatomy"):
		sight = (load("res://src/vale/heroes/anatomy_sight.gd") as GDScript).new()
		add_child(sight)
	var out := Args.get_value("out", "/tmp/body_film")
	var list := FileAccess.open(out + "/list.txt", FileAccess.WRITE)
	var speed := 0.0
	var n := 0
	var heart := Vector3(0, 1.1, 0)
	var acts: Array = [["idle", 1, 40, false]]
	for one: String in Args.get_value("play").split(",", false):
		var span := one.get_slice(":", 1)
		acts.append([one.get_slice(":", 0), int(span.get_slice("-", 0)) if span.contains("-") else 1, int(span.get_slice("-", 1)) if span.contains("-") else int(span), true])
	for act: Array in acts:
		var id: String = act[0]
		var moves := rig.moves.has(id)
		for t: int in range(act[1], int(act[2]) + 1):
			speed = move_toward(speed, float(WAYS.get(id, 0.0)), 0.22)
			var ready := id not in ["idle", "walk", "run"]
			if rig is HeroReeve:
				(rig as HeroReeve).sheathed = not ready
				(rig as HeroReeve).braced = move_toward((rig as HeroReeve).braced, 1.0 if id == "braced" else 0.0, 0.2)
			else:
				(rig as WolfReeve).wary = 60 if ready else 0
			rig.dashing = clampf(float(t) / 20.0, 0.05, 1.0) if id == "dash" and t < 20 else 0.0
			rig.global_basis = Basis.IDENTITY
			rig.global_position.z += speed / 60.0 + (0.11 if rig.dashing > 0.0 else 0.0)
			rig.set("going", Vector3(0, 0, speed))
			var pose := rig.moves.get(id) as ArtPose
			if pose != null:
				pose.stand(rig.global_transform, float(t), {"fl": rig.get("gait").feet[0].at, "fr": rig.get("gait").feet[1].at})
			rig.tick(id if moves else "", float(t) if moves else 0.0, speed, 0.0)
			rig._smear_mesh.clear_surfaces()
			if sight != null:
				sight.call("look", rig, id, t, n)
			heart = heart.lerp(rig.global_position + Vector3(0, 1.1, 0.1), 0.25)
			if not act[3]:
				continue
			for i: int in 3:      # from the front, from his right, from behind
				var way: Vector3 = [Vector3(0.12, 0.10, 1), Vector3(-1, 0.06, 0.02), Vector3(-0.12, 0.14, -1)][i]
				cams[i].global_position = heart + way.normalized() * 4.7
				cams[i].look_at(heart)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var sheet := Image.create(size.x * 3, size.y, false, Image.FORMAT_RGB8)
			for i: int in 3:
				var shot := wins[i].get_texture().get_image()
				shot.convert(Image.FORMAT_RGB8)
				sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, size), Vector2i(size.x * i, 0))
			sheet.save_jpg("%s/f_%05d.jpg" % [out, n], 0.93)
			list.store_line("%d %s %d" % [n, id, t])
			n += 1
	list.close()
	get_tree().quit()
