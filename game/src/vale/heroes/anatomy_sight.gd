class_name AnatomySight
extends Node3D
## Shows a hero's body as the anatomy system sees it, over the picture, and writes down what goes wrong. F4 in the game, or
## --anatomy; --anatomy-log=/abs/file.txt writes every intersection when it ends: when, in what move, which limbs, how deep, how long.
##   white   bones                     pale rings   the volumes a limb must stay out of
##   green   a joint within what it can do, with the fan it is open by; red when it is beyond that, its limit drawn yellow
##   blue    meant contacts: a sole on the ground with the way the ground looks, a hand on the pole
##   red     what is inside something, an arrow out of it as long as it is deep, and for how many ticks it has been

const BONE: Color = Color(0.85, 0.85, 0.85, 0.9)
const SKIN: Color = Color(0.55, 0.62, 0.85, 0.35)
const WELL: Color = Color(0.35, 1.0, 0.45)
const ILL: Color = Color(1.0, 0.18, 0.12)
const EDGE: Color = Color(1.0, 0.85, 0.2)
const TOUCH: Color = Color(0.3, 0.65, 1.0)

var shows: bool = Args.has("anatomy")
var _mesh: ImmediateMesh = ImmediateMesh.new()
var _tags: Array[Label3D] = []
var _open: Dictionary = {}          # "limb in part" -> [move, tick it began, ticks, deepest, on tick, last seen]
var _told: PackedStringArray = []   # the last ones that ended
var _page: Label = Label.new()
var _file: FileAccess
var _was: int = -1


func _ready() -> void:
	top_level = true
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.no_depth_test = true
	mat.render_priority = 100
	var node := MeshInstance3D.new()
	node.mesh = _mesh
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3.ONE * -5000.0, Vector3.ONE * 10000.0)
	add_child(node)
	var layer := CanvasLayer.new()
	add_child(layer)
	_page.position = Vector2(24, 200)
	_page.add_theme_font_size_override("font_size", 15)
	_page.add_theme_color_override("font_outline_color", Color.BLACK)
	_page.add_theme_constant_override("outline_size", 6)
	layer.add_child(_page)
	if Args.get_value("anatomy-log") != "":
		_file = FileAccess.open(Args.get_value("anatomy-log"), FileAccess.WRITE)
	_seen()


func turn_over() -> void:
	shows = not shows
	_open.clear()
	_seen()


func _seen() -> void:
	visible = shows
	_page.visible = shows


## Once for every tick of the rules, after the body is drawn.
func look(rig: HeroRig, move: String, t: int, clock: int) -> void:
	if not shows and _file == null or clock == _was:
		return
	_was = clock
	var limbs := Anatomy.limbs(rig)
	var trunk := Anatomy.trunk(rig)
	var pole := Anatomy.pole(rig)
	var inside := Anatomy.among(limbs, trunk, pole)
	_note(inside, "%s %s" % ["wolf" if rig is WolfRig else "man", move if move != "" else "no move"], t, clock)
	if shows:
		_draw(rig, limbs, trunk, pole, inside)


func _note(inside: Array, move: String, t: int, clock: int) -> void:
	for one: Array in inside:
		var name_ := "%s in %s" % [one[0], one[1]]
		var open: Array = _open.get_or_add(name_, [move, t, 0, 0.0, t, clock])
		open[2] += 1
		open[5] = clock
		if float(one[2]) > float(open[3]):
			open[3] = one[2]
			open[4] = t
	for name_: String in _open.keys():
		var open: Array = _open[name_]
		if clock - int(open[5]) <= 1:
			continue
		var line := "%-24s from tick %3d  %-20s %3.0f mm on tick %3d, %d ticks" % [open[0], open[1], name_, float(open[3]) * 1000.0, open[4], open[2]]
		_open.erase(name_)
		_told.append(line)
		if _told.size() > 12:
			_told.remove_at(0)
		if _file != null:
			_file.store_line(line)
			_file.flush()
	_page.text = "ANATOMY  inside now: %d\n%s" % [inside.size(), "\n".join(_told)]


func _draw(rig: HeroRig, limbs: Dictionary, trunk: Array, pole: Array, inside: Array) -> void:
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	for part: Array in trunk:
		var frame: Transform3D = part[1]
		var rows: Array = part[2]
		for r: Array in rows:
			_ring(frame * Vector3(0, r[0], r[3]), frame.basis.x * r[1], frame.basis.z * r[2], SKIN, 20)
		for i: int in rows.size() - 1:
			var a: Array = rows[i]
			var b: Array = rows[i + 1]
			for way: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
				_line(frame * Vector3(way.x * a[1], a[0], a[3] + way.y * a[2]), frame * Vector3(way.x * b[1], b[0], b[3] + way.y * b[2]), SKIN)
		_line(frame * Vector3(0, rows[0][0], 0), frame * Vector3(0, rows[-1][0], 0), BONE)
	for limb: String in limbs:
		var ends: Array = limbs[limb]
		_line(ends[0], ends[1], BONE)
		var along: Vector3 = ((ends[1] as Vector3) - ends[0]).normalized()
		var x: Vector3 = along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.RIGHT).normalized()
		for k: float in [0.15, 0.5, 0.85]:
			var fat := Anatomy.thick(limb, k)
			_ring((ends[0] as Vector3).lerp(ends[1], k), x * fat, along.cross(x) * fat, SKIN, 10)
	if not pole.is_empty():
		_line(pole[0], pole[1], TOUCH)
	var strained := {}
	for one: Array in Anatomy.strained(rig):
		strained[one[0]] = true
	var can := Anatomy.of(rig)
	for s: String in ["_l", "_r"]:
		_fan(limbs["upper" + s], limbs["fore" + s], can["elbow"], strained.has("elbow" + s))
		_fan(limbs["thigh" + s], limbs["shin" + s], can["knee"], strained.has("knee" + s))
		_star((limbs["upper" + s] as Array)[0], 0.03, ILL if strained.has("shoulder" + s) else WELL)
		_star((limbs["fore" + s] as Array)[1], 0.03, ILL if strained.has("wrist" + s) else WELL)
		var foot: Transform3D = (rig._parts["foot" + s] as Node3D).global_transform
		var prints: Footing.Print = rig.footing.prints.get("f" + s[1])
		if prints != null:
			var up := rig.footing.tilt("f" + s[1]).y
			var sole := foot.origin
			_ring(sole, foot.basis.x.normalized() * 0.07, foot.basis.z.normalized() * 0.13, TOUCH, 14)
			_line(sole, sole + up * 0.14, TOUCH)
		if not pole.is_empty():
			var palm: Vector3 = ((limbs["hand" + s] as Array)[0] as Vector3).lerp((limbs["hand" + s] as Array)[1], 0.6)
			var on := Geometry3D.get_closest_point_to_segment(palm, pole[0], pole[1])
			if on.distance_to(palm) < 0.07:
				_star(on, 0.05, TOUCH)
	for one: Array in inside:
		_star(one[3], 0.05, ILL)
		_line(one[3], (one[3] as Vector3) + (one[4] as Vector3) * float(one[2]), ILL)
	_mesh.surface_end()
	for i: int in maxi(inside.size(), _tags.size()):
		if i >= _tags.size():
			var tag := Label3D.new()
			tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			tag.no_depth_test = true
			tag.fixed_size = true
			tag.pixel_size = 0.0009
			tag.modulate = ILL.lightened(0.45)
			tag.render_priority = 101
			add_child(tag)
			_tags.append(tag)
		_tags[i].visible = i < inside.size()
		if i < inside.size():
			var open: Array = _open["%s in %s" % [inside[i][0], inside[i][1]]]
			_tags[i].text = "%s in %s  %.0f mm  %d t" % [inside[i][0], inside[i][1], float(inside[i][2]) * 1000.0, open[2]]
			_tags[i].global_position = (inside[i][3] as Vector3) + Vector3.UP * (0.08 + 0.07 * i)


## How far a joint is open, and the least it may be.
func _fan(upper: Array, lower: Array, may: Vector2, ill: bool) -> void:
	var at: Vector3 = lower[0]
	var a: Vector3 = ((upper[0] as Vector3) - at).normalized()
	var b: Vector3 = ((lower[1] as Vector3) - at).normalized()
	var axis := a.cross(b)
	if axis.length() < 0.01:
		return
	axis = axis.normalized()
	var open := a.angle_to(b)
	var last := at + a * 0.11
	for i: int in 9:
		var next := at + a.rotated(axis, open * i / 8.0) * 0.11
		_line(last, next, ILL if ill else WELL)
		last = next
	_line(at, at + a.rotated(axis, deg_to_rad(may.x)) * 0.13, EDGE)


func _line(a: Vector3, b: Vector3, color: Color) -> void:
	_mesh.surface_set_color(color)
	_mesh.surface_add_vertex(a)
	_mesh.surface_set_color(color)
	_mesh.surface_add_vertex(b)


func _ring(at: Vector3, x: Vector3, z: Vector3, color: Color, n: int) -> void:
	for i: int in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		_line(at + x * cos(a) + z * sin(a), at + x * cos(b) + z * sin(b), color)


func _star(at: Vector3, r: float, color: Color) -> void:
	for way: Vector3 in [Vector3.RIGHT, Vector3.UP, Vector3.BACK]:
		_line(at - way * r, at + way * r, color)
