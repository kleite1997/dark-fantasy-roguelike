extends Node
## Measures how the body carries each art, tick by tick, as the game shows it (it really walks its steps), and draws sheets of it.
##   godot --headless --path game res://tests/pose_audit.tscn -- [--art=iron_verdict] [--ticks]
##   xvfb-run ... godot --path game --write-movie /abs/x.avi --fixed-fps 60 res://tests/pose_audit.tscn -- --film=side --art=iron_verdict   (a tick a picture)
##   xvfb-run ... godot --path game res://tests/pose_audit.tscn -- --art=iron_verdict --sheet=/abs/out.png [--at=4,12,20] [--black] [--eyes=side,front,game]
## What the columns mean and which limits are ours: .claude/skills/combat-bodies.

const MASS: Dictionary = {"head": 0.08, "chest": 0.30, "hips": 0.17, "upper": 0.028, "fore": 0.022, "thigh": 0.10, "shin": 0.06}
const FLOOR: float = 0.012          # metres: a foot lower than this stands
const CELL: Vector2i = Vector2i(250, 270)
const EYES: Dictionary = {"side": [90.0, -4.0, 4.6], "left": [-90.0, -4.0, 4.6], "front": [0.0, -4.0, 4.6], "back": [180.0, -6.0, 4.6], "game": [156.0, -14.0, 5.4], "wide": [90.0, -4.0, 6.4], "three": [40.0, -8.0, 4.6]}

var sim: ArtsSim
var view: ArtsView
var cam: Camera3D
var _was: Dictionary = {}


func _ready() -> void:
	cam = Camera3D.new()
	cam.fov = 34.0
	add_child(cam)
	sim = ArtsSim.new(5)
	view = ArtsView.new("reeve")
	add_child(view)
	view.setup(sim)
	var only := Args.get_value("art").split(",", false)
	var sheet := Args.get_value("sheet")
	if sheet != "" or Args.get_value("film") != "":
		_stage()
	if Args.get_value("film") != "":
		for id: String in only:
			await _film(StringName(id), Args.get_value("film"))
		get_tree().quit()
		return
	var all: Array = ArtBook.open().arts.values()
	for what: String in GuardPoses.SHOWS:
		all.append(_guard(what))
	for one: Art in all:
		if one.pose == &"" or not only.is_empty() and String(one.id) not in only:
			continue
		if sheet != "":
			await _draw(one, sheet.replace("%s", one.id))
		else:
			_measure(one)
	get_tree().quit()


## He stands in the open, ready, and begins it. What follows from another art is come to through that one.
func _begin(one: Art) -> void:
	var beast := one.form == Art.Form.BEAST
	sim.foes.clear()
	sim.doing.stop()
	sim._start("", 0, 0)
	sim.set_hour("night" if beast else "day")
	sim.become(beast)
	sim._fill()
	sim.foes.clear()
	sim.pos = sim.terrain.grounded(Vector3(62, 0, -42))
	sim.prev = sim.pos
	sim.vel = Vector3.ZERO
	sim.facing = Vector3.FORWARD
	_was = {}
	for i: int in 50:
		(view.man as HeroReeve).sheathed = false
		view._ready_t = 90
		_step()
	var before: Array = ArtPoses.AFTER.get(one.pose, [])
	sim.action_face = sim.facing
	if GuardPoses.SHOWS.has(String(one.voice)):
		_defend(one)
		return
	if not before.is_empty() and GuardPoses.KEYS.has(before[0]):
		var led := Art.new()
		led.voice = StringName(GuardPoses.SHOWS.find_key(String(before[0])))
		_defend(led)
		for i: int in int(before[1]):
			_step()
	elif not before.is_empty():
		var lead: Art = null
		for a: Art in sim.kit.book.arts.values():
			if a.pose == before[0]:
				lead = a
		_begin_again(lead, int(before[1]))
	sim._enter(one, 0)
	sim.blunt.clear()


## What he does with his guard, dressed up as an art so that it is measured and drawn as one. Its `voice` is what the rules call it.
func _guard(what: String) -> Art:
	var one := Art.new()
	one.form = Art.Form.MAN
	one.voice = StringName(what)
	one.pose = StringName(GuardPoses.SHOWS[what])
	one.id = one.pose
	var spec: Dictionary = sim.guard.spec
	one.length = int(spec["recoil"][1]) if what == Guard.BLOCK else int(spec["broken" if what == Guard.REEL else what]["length"])
	if what in Guard.ANSWERS:
		var b := ArtBlow.new()
		b.first = int(spec[what]["hit"])
		b.last = b.first
		one.blows.append(b)
	return one


func _defend(one: Art) -> void:
	sim.guard.press()
	for i: int in 30:
		_step()
	sim.guard.release()
	var before: Array = GuardPoses.AFTER.get(one.pose, [])
	sim.action_face = sim.facing
	if not before.is_empty():
		sim._start(GuardPoses.SHOWS.find_key(String(before[0])), 40, 0)
		for i: int in int(before[1]):
			_step()
	sim._start(String(one.voice), maxi(one.length, 1), 0)


## The tick of it he is on, or -1 if it is over.
func _tick(one: Art) -> int:
	if GuardPoses.SHOWS.has(String(one.voice)):
		return sim.action_t if sim.action == String(one.voice) else -1
	return sim.doing.tick if sim.action == ArtsSim.ART and sim.doing.art == one else -1


func _begin_again(lead: Art, until: int) -> void:
	var first: Array = ArtPoses.AFTER.get(lead.pose, [])
	if not first.is_empty():
		for a: Art in sim.kit.book.arts.values():
			if a.pose == first[0]:
				_begin_again(a, int(first[1]))
	sim._enter(lead, 0)
	for i: int in until:
		_step()


func _step() -> void:
	sim.stamina = 100.0
	sim.hp = 100.0
	sim.step(Vector2.ZERO, [])
	sim.foes.clear()
	sim.events.clear()
	view.draw(1.0 / 60.0, 1.0, cam)


# --- measuring ---------------------------------------------------------------------------------------------

func _look(one: Art) -> Dictionary:
	var rig := view.rig
	var man := rig is HeroReeve
	var here := rig.global_transform
	var back := here.affine_inverse()
	var out := {}
	var whole := Vector3.ZERO
	var sum := 0.0
	var parts := rig._parts
	var ends := {"head": rig.head * Vector3(0, 0.12, 0.02), "chest": rig.chest * Vector3(0, 0.24, 0), "hips": rig.hips.origin}
	for id: String in ends:
		whole += ends[id] * float(MASS[id])
		sum += float(MASS[id])
	for s: String in ["_l", "_r"]:
		var knee: Vector3 = parts["shin" + s].global_position
		var ankle: Vector3 = parts["foot" + s].global_position + Vector3.UP * 0.1 if man else (parts["hock" + s] as Node3D).global_position
		var elbow: Vector3 = parts["fore" + s].global_position
		for b: Array in [["upper", parts["upper" + s].global_position, elbow], ["fore", elbow, parts["fist" + s].global_position], ["thigh", parts["thigh" + s].global_position, knee], ["shin", knee, ankle]]:
			whole += ((b[1] as Vector3) + (b[2] as Vector3)) * 0.5 * float(MASS[b[0]])
			sum += float(MASS[b[0]])
		out["knee" + s] = _angle(parts["thigh" + s].global_position, knee, ankle)
		out["elbow" + s] = _angle(parts["upper" + s].global_position, elbow, parts["fist" + s].global_position)
	var pole: Transform3D = (rig as HeroReeve).sword if man else (rig as WolfReeve).fork
	var forked := man or WolfReeve.FORKED.has(String(one.pose))
	if forked:   # its heavy end is near the points
		whole += (pole.origin - pole.basis.y.normalized() * 0.4) * 0.07
		sum += 0.07
	whole /= sum
	out["mass"] = back * whole
	# the feet: how far the weight is outside what stands
	var stands := PackedVector2Array()
	for s: String in ["_l", "_r"]:
		var foot: Transform3D = parts["foot" + s].global_transform
		var sole := foot * Vector3(0, 0, 0.13)
		var low := minf(foot.origin.y, sole.y) - here.origin.y
		var flat := low < FLOOR + 0.02
		out["foot" + s] = back * foot.origin
		out["stands" + s] = flat
		var at := foot * Vector3(0, 0, 0.12)
		if flat and bool(_was.get("stands" + s, false)):
			var moved: Vector3 = (at - (_was["at" + s] as Vector3)).slide(Vector3.UP)
			out["slides" + s] = moved.length()
		_was["stands" + s] = flat
		_was["at" + s] = at
		if flat:
			for z: float in [-0.08, 0.20]:
				for x: float in [-0.05, 0.05]:
					var c := back * (foot * Vector3(x, 0, z))
					stands.append(Vector2(c.x, c.z))
	if not man:   # and its hands, when it leans on them
		for s: String in ["_l", "_r"]:
			var hand := back * (parts["fist" + s].global_transform as Transform3D * Vector3(0, -0.10, 0.03))
			if hand.y < 0.14:
				stands.append(Vector2(hand.x, hand.z))
	out["over"] = _outside(Vector2(out["mass"].x, out["mass"].z), stands)
	var spine := back.basis * (rig.chest * rig.neck - rig.hips.origin)
	out["lean"] = rad_to_deg(atan2(spine.z, spine.y))
	out["side"] = rad_to_deg(atan2(spine.x, spine.y))
	out["wring"] = rad_to_deg((back.basis * rig.chest.basis.x).slide(Vector3.UP).signed_angle_to((back.basis * rig.hips.basis.x).slide(Vector3.UP), Vector3.UP))
	out["gaze"] = rad_to_deg((back.basis * rig.head.basis.z).slide(Vector3.UP).signed_angle_to(Vector3.BACK, Vector3.UP))
	out["nod"] = rad_to_deg(asin(clampf(-(back.basis * rig.head.basis.z).normalized().y, -1.0, 1.0)))
	out["stance"] = Vector2(out["foot_l"].x - out["foot_r"].x, out["foot_l"].z - out["foot_r"].z).length()
	out["hip"] = (back * rig.hips.origin).y
	# the hands: how far from the pole, and where along it
	if forked:
		var y := pole.basis.y.normalized()
		for s: String in ["_l", "_r"]:
			var palm: Vector3 = parts["fist" + s].global_transform * (HeroPierced.PALM if man else WolfReeve.GRASP)
			var along := (palm - pole.origin).dot(y) + 0.80   # from the points
			var off := palm.distance_to(pole.origin + y * (along - 0.80))
			var holds := off < 0.05
			out["off" + s] = off
			out["grip" + s] = along
			if holds and bool(_was.get("holds" + s, false)):
				out["runs" + s] = absf(along - float(_was["grip" + s]))
			_was["holds" + s] = holds
			_was["grip" + s] = along
		out["tip"] = back * (pole.origin - y * 0.92)
	return out


func _measure(one: Art) -> void:
	_begin(one)
	_was = {}
	var first := one.blows[0].first if not one.blows.is_empty() else one.length
	var last := one.blows[0].last if not one.blows.is_empty() else one.length
	var sum := {"lean_min": 999.0, "lean_max": -999.0, "slide": 0.0, "slide_max": 0.0, "over": 0.0, "over_n": 0, "run_blow": 0.0, "run_most": 0.0, "off": 0.0, "straight": 0.0, "stance": 0.0, "wring": 0.0, "hip_min": 9.0, "hip_max": 0.0, "nod_jerk": 0.0}
	var said: Array[String] = []
	var at_hit := {}
	var nod := INF
	for i: int in one.length - 1:
		_step()
		var t := _tick(one)
		if t < 0:
			break
		var m := _look(one)
		var slid := maxf(m.get("slides_l", 0.0), m.get("slides_r", 0.0))
		sum["lean_min"] = minf(sum["lean_min"], m["lean"])
		sum["lean_max"] = maxf(sum["lean_max"], m["lean"])
		sum["slide"] += float(m.get("slides_l", 0.0)) + float(m.get("slides_r", 0.0))
		sum["slide_max"] = maxf(sum["slide_max"], slid)
		if m["over"] > 0.25:
			sum["over_n"] += 1
		sum["over"] = maxf(sum["over"], m["over"])
		sum["straight"] = maxf(sum["straight"], maxf(m["knee_l"], m["knee_r"]))
		sum["stance"] = maxf(sum["stance"], m["stance"])
		sum["wring"] = maxf(sum["wring"], absf(m["wring"]))
		sum["hip_min"] = minf(sum["hip_min"], m["hip"])
		sum["hip_max"] = maxf(sum["hip_max"], m["hip"])
		if nod < INF:
			sum["nod_jerk"] = maxf(sum["nod_jerk"], absf(float(m["nod"]) - nod))
		nod = m["nod"]
		for s: String in ["_l", "_r"]:
			var ran: float = m.get("runs" + s, 0.0)
			sum["run_most"] = maxf(sum["run_most"], ran)
			if t >= first - 3 and t <= last:
				sum["run_blow"] += ran
				if one.form == Art.Form.MAN:
					sum["off"] = maxf(sum["off"], m["off" + s])
		if t == first:
			at_hit = m
		if Args.has("ticks"):
			said.append("  %s%2d  lean %4.0f side %4.0f wring %4.0f  hip %.2f  out %5.2f  knees %3.0f %3.0f  elbows %3.0f %3.0f  stance %.2f  slide %.3f %.3f  grip %.2f %.2f off %.2f %.2f  nod %3.0f gaze %4.0f  tip %s" % ["*" if t >= first and t <= last else " ", t, m["lean"], m["side"], m["wring"], m["hip"], m["over"], m["knee_l"], m["knee_r"], m["elbow_l"], m["elbow_r"], m["stance"],
				m.get("slides_l", -0.0), m.get("slides_r", -0.0), m.get("grip_l", 0.0), m.get("grip_r", 0.0), m.get("off_l", 0.0), m.get("off_r", 0.0), m["nod"], m["gaze"], (m["tip"] as Vector3).snappedf(0.01) if m.has("tip") else "-"])
	print("%-20s lean %4.0f to %3.0f  wring %3.0f  hips %.2f to %.2f  stance %.2f  straightest knee %3.0f | weight outside the feet %.2f m, %d ticks | feet slide %.2f m, %.3f in one tick | hands run %.2f m through the blow, off the pole %.2f | head %.0f deg a tick" % [one.id, sum["lean_min"], sum["lean_max"], sum["wring"], sum["hip_min"], sum["hip_max"], sum["stance"], sum["straight"], sum["over"], sum["over_n"], sum["slide"], sum["slide_max"], sum["run_blow"], sum["off"], sum["nod_jerk"]])
	for line: String in said:
		print(line)


static func _angle(a: Vector3, b: Vector3, c: Vector3) -> float:
	return rad_to_deg((a - b).angle_to(c - b))


## How far `at` is outside the shape these make; 0 inside. With nothing on the ground there is nothing to be outside of.
static func _outside(at: Vector2, them: PackedVector2Array) -> float:
	if them.size() < 3:
		return 0.0
	var hull := Geometry2D.convex_hull(them)
	if Geometry2D.is_point_in_polygon(at, hull):
		return 0.0
	var least := INF
	for i: int in hull.size() - 1:
		least = minf(least, at.distance_to(Geometry2D.get_closest_point_to_segment(at, hull[i], hull[i + 1])))
	return least


# --- drawing -----------------------------------------------------------------------------------------------

func _stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.62, 0.60, 0.58)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 1)
	env.ambient_light_energy = 0.9
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	add_child(sun)


## Rows: the ways it is looked at. Columns: the ticks. A line on the floor every half metre, so a sliding foot is seen.
func _draw(one: Art, to: String) -> void:
	var eyes := Args.get_value("eyes", "side,front,game").split(",")
	var ticks: Array = Array(Args.get_value("at", "").split(",", false)).map(func(s: String) -> int: return int(s))
	if ticks.is_empty():
		for i: int in 12:
			ticks.append(roundi(2 + (one.length - 6) * i / 11.0))
	var out := Image.create(CELL.x * ticks.size(), CELL.y * eyes.size(), false, Image.FORMAT_RGB8)
	_begin(one)
	for m: Node in view.get_children():
		if m is Node3D and m != view.man and m != view.hound:
			(m as Node3D).visible = false
	var floor_ := _lines()
	var from := sim.pos
	floor_.global_position = from
	for n: int in one.length:
		_step()
		if _tick(one) not in ticks:
			continue
		view.rig._smear_mesh.clear_surfaces()
		view._shroud.visible = false
		view.rig.find_children("*", "GPUParticles3D", true, false).map(func(n: Node) -> void: (n as Node3D).visible = false)
		if Args.has("black"):
			for p: Node in view.rig.find_children("*", "MeshInstance3D", true, false):
				(p as MeshInstance3D).material_override = _ink()
		for row: int in eyes.size():
			var eye: Array = EYES[eyes[row]]
			var way := Basis.from_euler(Vector3(deg_to_rad(eye[1]), atan2(sim.action_face.x, sim.action_face.z) + deg_to_rad(eye[0]), 0))
			cam.global_transform = Transform3D(way, sim.pos + Vector3.UP * 1.05 + way.z * float(eye[2]))
			cam.make_current()
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var shot := get_viewport().get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			var side := mini(shot.get_width(), shot.get_height() * CELL.x / CELL.y)
			var cut := shot.get_region(Rect2i((shot.get_width() - side) / 2, 0, side, shot.get_height()))
			cut.resize(CELL.x, CELL.y, Image.INTERPOLATE_BILINEAR)
			out.blit_rect(cut, Rect2i(Vector2i.ZERO, CELL), Vector2i(CELL.x * ticks.find(_tick(one)), CELL.y * row))
	out.save_png(to)
	floor_.queue_free()
	print("%s: ticks %s -> %s" % [one.id, ticks, to])


## The whole of an art as it is played, every link of it, alone on the lines and with nothing but the body and the iron.
const PRESSES: Dictionary = {&"headsmans_reap": [6, 45, 79], &"abyssal_fury": [6, 32, 54]}
const LASTS: Dictionary = {&"headsmans_reap": 108, &"guard_piercer": 72, &"iron_verdict": 100, &"abyssal_fury": 124, &"beast_charge": 142, &"earthbreaker": 112}


func _film(id: StringName, from: String) -> void:
	var one := sim.kit.book.art(id)
	for a: Art in sim.kit.book.learnt():
		sim.kit.grant(a.id)
	_begin(one)
	sim.doing.stop()
	sim._start("", 0, 0)
	sim.doing.chain.clear()
	sim.kit.wear(id, sim.beast, 0)
	for m: Node in view.get_children():
		if m is Node3D and m != view.man and m != view.hound:
			(m as Node3D).visible = false
	var ground := _lines()
	var grey := StandardMaterial3D.new()
	grey.albedo_color = Color(0.50, 0.49, 0.47)
	(ground.get_child(-1) as MeshInstance3D).material_override = grey
	var at := sim.pos
	var eye: Array = EYES[from]
	var way := Basis.from_euler(Vector3(deg_to_rad(eye[1]), atan2(sim.facing.x, sim.facing.z) + deg_to_rad(eye[0]), 0))
	for n: int in int(LASTS[id]):
		sim.blunt.clear()
		if n in PRESSES.get(id, [6]):
			sim.step(Vector2.ZERO, [{"do": "art1"}])
			sim.foes.clear()
			sim.events.clear()
			sim.stamina = 100.0
			view.draw(1.0 / 60.0, 1.0, cam)
		else:
			_step()
		view.rig._smear_mesh.clear_surfaces()
		view._shroud.visible = false
		view.rig.find_children("*", "GPUParticles3D", true, false).map(func(p: Node) -> void: (p as Node3D).visible = false)
		at = at.lerp(sim.pos + sim.facing * 0.3, 0.5)
		ground.global_position = Vector3(snappedf(sim.pos.x, 0.5), sim.pos.y, snappedf(sim.pos.z, 0.5))
		cam.global_transform = Transform3D(way, at + Vector3.UP * 1.2 + way.z * float(eye[2]) * 1.7)
		cam.make_current()
		await get_tree().process_frame
	ground.queue_free()


func _ink() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.BLACK
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _lines() -> Node3D:
	var root := Node3D.new()
	add_child(root)
	for i: int in 25:
		for across: bool in [true, false]:
			var bar := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(12, 0.004, 0.012) if across else Vector3(0.012, 0.004, 12)
			bar.mesh = box
			bar.position = Vector3(0, 0, i * 0.5 - 6) if across else Vector3(i * 0.5 - 6, 0, 0)
			var m := StandardMaterial3D.new()
			m.albedo_color = Color(0.25, 0.25, 0.25)
			bar.material_override = m
			root.add_child(bar)
	var slab := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(12, 12)
	slab.mesh = plane
	slab.position.y = -0.003
	root.add_child(slab)
	return root
