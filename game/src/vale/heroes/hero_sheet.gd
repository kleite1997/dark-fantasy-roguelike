extends Node3D
## A figure alone on a dark floor, for judging a design without loading the Vale. Forward+ only, like the game.
##   godot --path game res://scenes/hero_sheet.tscn -- --who=vigil,gleaner --out=/abs/file.png
##   --turns=0,40,180    seen from these sides, one picture each, side by side
##   --go=6.5            running at that many metres a second (--ticks: how far into it)
##   --ready             weapon up      --close   head and shoulders     --rows=360   drawn pixels in height
##   --steps=6          with --go: the pictures are that many ticks apart, all from the first side
##   --film=/abs/dir     each tick its own picture, --steps of them, from the first of --turns; the floor gets slabs to see feet slide on
##   --then=60:1.6,150:8 with --film: the pace from those pictures on
##   --near=fist_l --far=1.6   that part of it, close, the camera going along
##   --play=reave_a:16,reave_b:28   with --film: standing, those moves of its, each for so many ticks
##   --whim=3            standing: begins with that gesture
##   --move=turn --at=40 a move of his, held at that tick

const LOOKS: Dictionary = {"day": [Color(0.96, 0.95, 0.88), 1.5, Color(0.50, 0.53, 0.55), 0.85], "night": [Color(0.70, 0.79, 0.96), 2.1, Color(0.29, 0.35, 0.52), 0.92], "sheet": [Color(1.0, 0.93, 0.90), 0.88, Color(0.54, 0.50, 0.54), 0.58]}


static func make(who: String) -> HeroRig:
	match who:
		"vigil": return HeroVigil.new()
		"gleaner": return HeroGleaner.new()
		"martyr": return HeroMartyr.new()
		"reeve", "reeve_empty":
			var man := HeroReeve.new()
			man.empty = who.ends_with("_empty")
			return man
		"bare", "bare_more": return HeroBare.new(who == "bare_more")
		"reeve_wolf": return ArtsWolf.new()
		"vigil_wolf": return WolfVigil.new()
		"gleaner_wolf": return WolfGleaner.new()
		"pierced":
			var him := HeroPierced.new()
			him.look = "g"
			return him
	return null


func _pace(n: int, now: float) -> float:
	for one: String in Args.get_value("then", "").split(",", false):
		if n >= int(one.get_slice(":", 0)):
			now = float(one.get_slice(":", 1))
	return now


func _ready() -> void:
	var look: Array = LOOKS[Args.get_value("light", "day")]
	var plain := Args.get_value("light", "day") == "sheet"   # as a model sheet is lit
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.085, 0.088, 0.115) if not plain else Color(0.205, 0.190, 0.210)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = look[2]
	env.ambient_light_energy = look[3]
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = look[0]
	sun.light_energy = look[1]
	sun.rotation_degrees = Vector3(-38, float(Args.get_value("sun", "-35")), 0)
	sun.shadow_enabled = true
	add_child(sun)
	var floor_ := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	floor_.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.17, 0.165, 0.17)
	mat.roughness = 1.0
	if plain:
		mat.albedo_color = Color(0.150, 0.140, 0.156)
	var turns := Args.get_value("turns", "0,40,90,180").split(",")
	var film := Args.get_value("film", "")
	if film != "":   # slabs half a metre wide
		var slabs := Image.create(64, 64, false, Image.FORMAT_RGB8)
		slabs.fill(Color(0.62, 0.62, 0.64))
		slabs.fill_rect(Rect2i(0, 0, 32, 32), Color.WHITE)
		slabs.fill_rect(Rect2i(32, 32, 32, 32), Color.WHITE)
		mat.albedo_texture = ImageTexture.create_from_image(slabs)
		mat.uv1_scale = Vector3(60, 60, 60)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.albedo_color *= 1.35
		turns.resize(int(Args.get_value("steps", "60")))
	floor_.material_override = mat
	add_child(floor_)
	var names := Args.get_value("who", "vigil").split(",")
	var rows := int(Args.get_value("rows", "360"))
	var win := SubViewport.new()
	win.size = Vector2i(int(rows * float(Args.get_value("wide", "0.72"))), rows)
	win.world_3d = get_world_3d()
	win.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(win)
	var cam := Camera3D.new()
	cam.fov = 30.0
	win.add_child(cam)
	cam.make_current()
	var sheet: Image = null
	var pace := float(Args.get_value("go", "0"))
	var played: Array = []
	for one: String in Args.get_value("play", "").split(",", false):
		for t: int in int(one.get_slice(":", 1)):
			played.append([one.get_slice(":", 0), t])
	for who: String in names:
		var rig := make(who)
		add_child(rig)
		ArtPoses.teach(rig)
		if rig is HeroPierced:
			(rig as HeroPierced).sheathed = not Args.has("ready")
		var move := Args.get_value("move", "")
		var ticks := int(Args.get_value("ticks", "150"))
		for t: int in ticks:
			rig.global_position += Vector3(0, 0, pace / 60.0)
			if rig is KnightRig or rig is WolfRig:
				rig.set("going", Vector3(0, 0, pace))
			rig.tick("", 0.0, pace, 0.0)
		if Args.has("whim"):   # one of the gestures it makes standing still, now
			(rig.get("whim") as Whim).begin(int(Args.get_value("whim", "0")))
		if move != "":
			for t: int in int(Args.get_value("at", "0")) + 1:
				rig.global_basis = Basis.IDENTITY   # the view does this, and a move may turn him
				rig.tick(move, float(t), 0.0, 0.0)
		for n: int in turns.size():
			for t: int in (1 if film != "" else int(Args.get_value("steps", "0"))) if n > 0 else 0:
				pace = move_toward(pace, _pace(n, pace), 0.22)
				rig.global_position += Vector3(0, 0, pace / 60.0)
				rig.set("going", Vector3(0, 0, pace))
				if n <= played.size():
					rig.global_basis = Basis.IDENTITY
					rig.tick(played[n - 1][0], played[n - 1][1], 0.0, 0.0)
					var strokes: Dictionary = WolfReeve.FORKED if rig is WolfReeve else HeroReeve.STROKES if rig is HeroReeve else {}
					var stroke: Vector2 = strokes.get(played[n - 1][0], Vector2(-2, -1))
					rig.fade(played[n - 1][1] >= stroke.x and played[n - 1][1] <= stroke.y)
				else:
					rig.tick("", 0.0, pace, 0.0)
			var a := deg_to_rad(float(turns[n] if not Args.has("steps") else turns[0]))
			var middle := rig.global_position + Vector3(0, float(Args.get_value("high", "1.25")), 0)
			var far := float(Args.get_value("far", "5.6"))
			if Args.has("close"):
				middle = rig.head * Vector3(0, 0.05, 0.12 if rig is WolfRig else 0.0)
				far = 2.0
			if Args.has("near"):   # a part of it, followed
				middle = (rig._parts[Args.get_value("near", "fist_l")] as Node3D).global_transform * Vector3(0, -0.10, 0)
			cam.global_position = middle + Vector3(sin(a), float(Args.get_value("rise", "0.10")), cos(a)).normalized() * far
			cam.look_at(middle)
			for i: int in 3:
				await RenderingServer.frame_post_draw
			var shot := win.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			if film != "":
				shot.save_png("%s/%s_%04d.png" % [film, who, n])
				continue
			var wide := shot.get_width()
			if sheet == null:
				sheet = Image.create(wide * turns.size(), rows * names.size(), false, Image.FORMAT_RGB8)
			sheet.blit_rect(shot, Rect2i(0, 0, wide, rows), Vector2i(wide * n, rows * names.find(who)))
		remove_child(rig)
		rig.queue_free()
	if film != "":
		get_tree().quit()
		return
	sheet.resize(sheet.get_width() * 2, sheet.get_height() * 2, Image.INTERPOLATE_NEAREST)
	sheet.save_png(Args.get_value("out", "user://sheet.png"))
	print("Captured ", Args.get_value("out"))
	get_tree().quit()
