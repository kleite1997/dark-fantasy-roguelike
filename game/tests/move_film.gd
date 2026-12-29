extends Node3D
## One body doing what it is told by the real rules and drawn by the real view, seen at once from the front, the side and behind of where
## it set off. The same commands on the same ticks for any version of the game, so two versions can be laid one under the other.
##   xvfb-run -a godot --path game --rendering-method forward_plus --fixed-fps 60 res://tests/move_film.tscn -- --play=run_180 --out=/abs/dir [--bones] [--fx] [--wolf]
##       [--wide=480] [--rows=540] [--every=3] [--from=40] [--to=90]
## Without effects unless `--fx`. One picture a tick; `list.txt` says what he was told.

const OF: Dictionary = {      # ticks, how hard the stick is pushed, degrees to the left of where he set off; then a press
	"rest": [[12, 0.0, 0], [3, 0.35, 45], [34, 0.0, 0], [3, 0.35, -45], [36, 0.0, 0], [3, 0.35, 90], [40, 0.0, 0], [3, 0.35, -90], [44, 0.0, 0]],      # a touch of the stick, no more: he turns where he stands
	"walk": [[40, 0.45, 0], [40, 0.45, 45], [40, 0.45, -45], [45, 0.45, 90], [45, 0.45, -90]],
	"run": [[34, 1.0, 0], [30, 1.0, 45], [30, 1.0, -45], [34, 1.0, 90], [40, 1.0, -90], [30, 1.0, -90]],
	"half_run": [[34, 1.0, 0], [31, 1.0, 180], [37, 1.0, 0], [44, 1.0, 180]],
	"half_walk": [[40, 0.45, 0], [44, 0.45, 180], [57, 0.45, 0]],
	"start_stop": [[14, 0.0, 0], [44, 1.0, 0], [46, 0.0, 0], [44, 0.45, 0], [36, 0.0, 0]],
	"walk_c": [[110, 0.45, 0]],
	"blows": [[8, 0.0, 0], [17, 0.0, 0, "light"], [17, 0.0, 0, "light"], [40, 0.0, 0, "light"], [62, 0.0, 0, "heavy"]],
	"run_blow": [[34, 1.0, 0], [16, 1.0, 0, "light"], [16, 1.0, 0, "light"], [44, 0.0, 0]],
	"art": [[8, 0.0, 0], [110, 0.0, 0, "art1"]],
	"hop": [[44, 1.0, 0], [100, 1.0, 0, "jump"]],      # over nothing, at a gallop, and on
	"leap": [[20, 0.0, 0], [90, 0.0, 0, "heavy"]],
	"leap_run": [[34, 1.0, 0], [33, 1.0, 0, "heavy"], [46, 1.0, 75]]}

var sim: ArtsSim
var view: ArtsView
var wins: Array[SubViewport] = []
var cams: Array[Camera3D] = []
var lines: ImmediateMesh
var husk: MeshInstance3D
const HURDLE := preload("res://tests/hurdle_audit.gd")


func _ready() -> void:
	var name_ := Args.get_value("play", "run")
	var beast := name_ in ["leap", "leap_run", "hop"] or Args.has("wolf")
	sim = ArtsTest._with(&"abyssal_fury" if beast else &"headsmans_reap")
	sim.set_hour("night" if beast else "day")
	sim.become(beast)
	sim.pos = sim.terrain.grounded(WallTest.YARD)
	sim.prev = sim.pos
	sim.facing = Vector3.FORWARD
	view = ArtsView.new("reeve")
	add_child(view)
	view.setup(sim)
	_light()
	var size := Vector2i(int(Args.get_value("wide", "480")), int(Args.get_value("rows", "540")))
	for i: int in 3:
		var win := SubViewport.new()
		win.size = size
		win.world_3d = get_world_3d()
		win.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(win)
		var cam := Camera3D.new()
		cam.fov = 34.0
		win.add_child(cam)
		cam.make_current()
		wins.append(win)
		cams.append(cam)
	get_viewport().disable_3d = true      # only the three pictures are drawn
	var cam := Camera3D.new()
	add_child(cam)
	var foe: ValeSim.Dead = null
	if name_.begins_with("leap"):
		foe = ArtsTest._dummy(sim, 5.6 if name_ == "leap" else 11.0)
	husk = MeshInstance3D.new()
	var post := CapsuleMesh.new()
	post.radius = 0.24
	post.height = 1.7
	husk.mesh = post
	var clay := StandardMaterial3D.new()
	clay.albedo_color = Color(0.42, 0.44, 0.50)
	husk.material_override = clay
	husk.visible = foe != null and not Args.has("fx")
	add_child(husk)
	if Args.has("stone"):      # --stone=1.2,9.5: a wall of that height, so many metres on from where it starts
		var asks := Args.get_value("stone").split_floats(",")
		var at := sim.pos + Vector3.FORWARD * asks[1]
		var half := asks[2] if asks.size() > 2 else 0.25
		HURDLE._stone(sim.vale(), at + Vector3.FORWARD * half, Vector2(3.0, half), sim.pos.y + asks[0])
		var block := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(6.0, asks[0], half * 2.0)
		block.mesh = box
		block.material_override = clay
		block.position = at + Vector3(0, asks[0] * 0.5, -half)
		add_child(block)
	if Args.has("bones"):
		var drawn := MeshInstance3D.new()
		lines = ImmediateMesh.new()
		drawn.mesh = lines
		var ink := StandardMaterial3D.new()
		ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ink.vertex_color_use_as_albedo = true
		ink.no_depth_test = true
		ink.render_priority = 100
		drawn.material_override = ink
		add_child(drawn)
	var out := Args.get_value("out", "/tmp/move_film")
	DirAccess.make_dir_recursive_absolute(out)
	var list := FileAccess.open(out + "/list.txt", FileAccess.WRITE)
	var heart := sim.pos + Vector3(0, 1.05, 0)
	var n := 0
	for i: int in 50:
		_step(Vector2.ZERO, [], cam, foe)
	for part: Array in OF[name_]:
		for t: int in int(part[0]):
			var a := deg_to_rad(float(part[2]))
			var press: Array = [{"do": part[3]}] if part.size() > 3 and t == 0 else []
			_step(Vector2(-sin(a), cos(a)) * float(part[1]), press, cam, foe)
			heart = heart.lerp(sim.pos * Vector3(1, 0, 1) + Vector3(0, sim.terrain.floor_at(sim.pos, sim.pos.y, 0.6) + (0.95 if beast else 1.05) + 0.55 * maxf(0.0, sim.pos.y - sim.terrain.floor_at(sim.pos, sim.pos.y, 0.6)), 0), 0.35 if beast else 0.22)
			if lines != null:
				_bones()
			for i: int in 3:
				var way: Vector3 = [Vector3(0.12, 0.12, -1), Vector3(1, 0.08, 0.02), Vector3(-0.12, 0.16, 1)][i]
				cams[i].global_position = heart + way.normalized() * float(Args.get_value("far", "7.0" if beast else "5.2"))
				cams[i].look_at(heart)
			if n % int(Args.get_value("every", "1")) != 0 or n < int(Args.get_value("from", "0")) or n > int(Args.get_value("to", "99999")):      # only a look at it
				n += 1
				continue
			await RenderingServer.frame_post_draw
			var sheet := Image.create(size.x * 3, size.y, false, Image.FORMAT_RGB8)
			for i: int in 3:
				var shot := wins[i].get_texture().get_image()
				shot.convert(Image.FORMAT_RGB8)
				sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, size), Vector2i(size.x * i, 0))
			sheet.save_jpg("%s/f_%05d.jpg" % [out, n], 0.93)
			list.store_line("%d %s %s" % [n, part, sim.action])
			n += 1
	list.close()
	get_tree().quit()


func _step(stick: Vector2, press: Array, cam: Camera3D, foe: ValeSim.Dead) -> void:
	sim.stamina = 100.0
	sim.hp = 100.0
	sim.blunt.clear()
	var hour := sim.clock
	if foe != null:
		foe.state = "idle"
		foe.wait = 90
		husk.global_position = foe.pos + Vector3(0, 0.85, 0)
	sim.step(stick, press)
	if sim.turn_t == 0:
		sim.clock = hour
	view.tell(sim.events)
	sim.events.clear()
	view._ready_t = 0
	view.draw(1.0 / 60.0, 1.0, cam)
	if not Args.has("fx"):
		for one: Node in view.get_children():
			if one is Node3D and one != view.rig:
				(one as Node3D).visible = false
		view.rig._smear_mesh.clear_surfaces()


func _bones() -> void:
	lines.clear_surfaces()
	lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var of: Dictionary = view.rig._parts
	var at := func(id: String) -> Vector3: return (of[id] as Node3D).global_position
	var chains: Array = [["hips", "chest", "head"]]
	for s: String in ["_l", "_r"]:
		chains.append(["hips", "thigh" + s, "shin" + s] + (["hock" + s] if of.has("hock" + s) else []) + ["foot" + s])
		chains.append(["chest", "upper" + s, "fore" + s, "fist" + s])
	for i: int in chains.size():
		var tint: Color = Color(1.0, 0.86, 0.35) if i == 0 else Color(0.35, 0.95, 0.85) if i < 3 else Color(1.0, 0.45, 0.40)
		for k: int in chains[i].size() - 1:
			_line(at.call(chains[i][k]), at.call(chains[i][k + 1]), tint)
	lines.surface_end()


func _line(a: Vector3, b: Vector3, tint: Color) -> void:
	for side: Vector3 in [Vector3.RIGHT, Vector3.UP, Vector3.BACK]:
		var w := (b - a).cross(side).normalized() * 0.012
		for v: Vector3 in [a - w, a + w, b + w, a - w, b + w, b - w, a - w, b + w, a + w, a - w, b - w, b + w]:
			lines.surface_set_color(tint)
			lines.surface_add_vertex(v)


func _light() -> void:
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
	for turn: Vector2 in [Vector2(-38, 145), Vector2(-25, -30)]:
		var sun := DirectionalLight3D.new()
		sun.light_energy = 1.4 if turn.y > 0.0 else 0.7
		sun.rotation_degrees = Vector3(turn.x, turn.y, 0)
		sun.shadow_enabled = turn.y > 0.0
		add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(80, 80)
	ground.mesh = plane
	ground.position = WallTest.YARD * Vector3(1, 0, 1) + Vector3(0, sim.pos.y - 0.004, 0)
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
