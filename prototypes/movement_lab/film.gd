extends SceneTree
## The same trial on both bodies side by side: left what the game has, right what is on trial. No cloak, no effects, a line on the floor every
## half metre. Rows are ways of looking.
##   xvfb-run -a godot --rendering-method forward_plus --path <game> --script <abs>/film.gd -- --trial=arms [--eyes=side,front] [--bare] --frames=/abs/folder

const EYES: Dictionary = {"side": [90.0, -5.0], "left": [-90.0, -5.0], "front": [0.0, -5.0], "back": [180.0, -8.0], "game": [180.0, -16.0], "three": [40.0, -10.0]}
const CELL: Vector2i = Vector2i(800, 540)
const APART: float = 300.0


func _init() -> void:
	_go.call_deferred()


func _go() -> void:
	var here: String = (get_script() as GDScript).resource_path.get_base_dir()
	var Trials: GDScript = load(here + "/trials.gd")
	var Drive: GDScript = load(here + "/drive.gd")
	var name := Args.get_value("trial", "arms")
	var eyes := Args.get_value("eyes", "side,front").split(",")
	var far := float(Args.get_value("far", "5.0"))
	root.add_child(_light())
	var drives: Array = []
	var cams: Array = []
	var views: Array = []
	var out := Args.get_value("frames")
	for j: int in 2:
		var got: Array = Trials.side(name, j == 1, root, here)
		var spec: Dictionary = got[0]
		var rig: HeroRig = got[1]
		rig.position.x = APART * j
		if spec.has("floor"):
			root.add_child(_hill(spec["floor"], APART * j))
		else:
			root.add_child(_lines(APART * j))
		if spec.has("far"):
			root.add_child(_post(Vector3(APART * j, 0, float(spec["far"]) + 0.4)))
		var d: RefCounted = Drive.new(rig, spec)
		d.ready()
		drives.append(d)
		var row: Array = []
		for e: int in eyes.size():
			var view := SubViewport.new()
			view.size = CELL
			view.own_world_3d = false
			view.msaa_3d = Viewport.MSAA_4X
			view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			var cam := Camera3D.new()
			cam.fov = 34.0
			view.add_child(cam)
			root.add_child(view)
			views.append([view, Vector2i(CELL.x * j, CELL.y * e)])
			row.append(cam)
		cams.append(row)
	var at: Array = [drives[0].rig.global_position, drives[1].rig.global_position]
	for i: int in int(drives[0].spec["ticks"]):
		for j: int in 2:
			var rig: HeroRig = drives[j].rig
			drives[j].step()
			_bare(rig)
			at[j] = (at[j] as Vector3).lerp(rig.global_position, 0.25)
			for e: int in eyes.size():
				var eye: Array = EYES[eyes[e]]
				var turned: float = deg_to_rad(eye[0]) + (drives[j].yaw if eyes[e] == "game" else 0.0)
				var way := Basis.from_euler(Vector3(deg_to_rad(eye[1]), turned, 0))
				(cams[j][e] as Camera3D).global_transform = Transform3D(way, at[j] + Vector3.UP * 1.05 + way.z * far)
		await RenderingServer.frame_post_draw
		var sheet := Image.create(CELL.x * 2, CELL.y * eyes.size(), false, Image.FORMAT_RGB8)
		for v: Array in views:
			var one: Image = (v[0] as SubViewport).get_texture().get_image()
			one.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(one, Rect2i(Vector2i.ZERO, CELL), v[1])
		sheet.save_jpg("%s/%04d.jpg" % [out, i], 0.93)
	quit()


## Cloth, smears and glow away: what is left is the body and what it holds.
func _bare(rig: HeroRig) -> void:
	rig._smear_mesh.clear_surfaces()
	for n: Node in rig.find_children("*", "GPUParticles3D", true, false):
		(n as Node3D).visible = false
	for n: Node in rig.find_children("*", "Light3D", true, false):
		(n as Node3D).visible = false
	if Args.has("bare"):
		for one: Array in rig.get("drapes"):
			if one[0] is Node3D:
				(one[0] as Node3D).visible = false


func _light() -> Node:
	var all := Node3D.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.62, 0.60, 0.58)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 1)
	env.ambient_light_energy = 0.9
	var we := WorldEnvironment.new()
	we.environment = env
	all.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	all.add_child(sun)
	return all


func _box(size: Vector3, at: Vector3, colour: Color) -> MeshInstance3D:
	var one := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	one.mesh = box
	one.position = at
	var m := StandardMaterial3D.new()
	m.albedo_color = colour
	one.material_override = m
	return one


func _lines(x: float) -> Node3D:
	var all := Node3D.new()
	all.add_child(_box(Vector3(44, 0.01, 44), Vector3(x, -0.008, 0), Color(0.50, 0.49, 0.47)))
	for i: int in 81:
		var strong := 0.022 if i % 2 == 0 else 0.010
		all.add_child(_box(Vector3(40, 0.004, strong), Vector3(x, 0, i * 0.5 - 20), Color(0.27, 0.27, 0.27)))
		all.add_child(_box(Vector3(strong, 0.004, 40), Vector3(x + i * 0.5 - 20, 0, 0), Color(0.27, 0.27, 0.27)))
	return all


func _hill(floor_at: Callable, x: float) -> Node3D:
	var all := Node3D.new()
	var z := -4.0
	while z < 14.0:
		var a: float = floor_at.call(Vector3(0, 0, z + 0.0001))
		var b: float = floor_at.call(Vector3(0, 0, z + 0.0999))
		var slab := _box(Vector3(3, 0.3, Vector2(0.1, b - a).length() + 0.002), Vector3(x, (a + b) * 0.5, z + 0.05), Color(0.50, 0.49, 0.47) if roundi(z * 10.0) % 5 != 0 else Color(0.30, 0.30, 0.30))
		slab.rotation.x = -atan2(b - a, 0.1)
		slab.position -= slab.basis.y * 0.15
		all.add_child(slab)
		z += 0.1
	return all


## Who a thrust is for: a post as wide as a man.
func _post(at: Vector3) -> Node3D:
	var one := MeshInstance3D.new()
	var round := CylinderMesh.new()
	round.top_radius = 0.4
	round.bottom_radius = 0.4
	round.height = 1.9
	one.mesh = round
	one.position = at + Vector3.UP * 0.95
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.45, 0.20, 0.18, 0.55)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	one.material_override = m
	return one
