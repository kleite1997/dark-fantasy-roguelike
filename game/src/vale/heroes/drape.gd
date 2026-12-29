class_name Drape
extends MeshInstance3D
## A sheet of cloth: columns that hang from a row of pins and are sewn to each other, so it folds, swings and wraps round
## legs as one piece. Hem and holes are torn by the shader. World space. Pins: see `tick`.

var cols: int
var rows: int
var closed: bool
var pts: PackedVector3Array
var old: PackedVector3Array
var _long: PackedFloat32Array     # per column, one link
var _wide: PackedFloat32Array     # per row, how far apart two columns lie
var _stiff: float
var _im: ImmediateMesh = ImmediateMesh.new()
var _mat: ShaderMaterial = ShaderMaterial.new()


## `long`: how far it hangs, or one length per column. `top`, `hem`: width of the whole sheet at both ends.
func _init(p_cols: int, p_rows: int, long: Variant, top: float, hem: float, tone: Color, torn: float = 0.35, p_closed: bool = false, stiff: float = 0.03) -> void:
	cols = p_cols
	rows = p_rows
	closed = p_closed
	_stiff = stiff
	pts.resize(cols * rows)
	old.resize(cols * rows)
	for c: int in cols:
		_long.append((float(long) if not long is Array else float(long[c])) / (rows - 1))
	for r: int in rows:
		_wide.append(lerpf(top, hem, float(r) / (rows - 1)) / (cols if closed else cols - 1))
	mesh = _im
	_mat.shader = preload("res://assets/shaders/vale_cloth.gdshader")
	_mat.set_shader_parameter("tone", tone)
	_mat.set_shader_parameter("torn", torn)
	_mat.set_shader_parameter("seed", float(hash([cols, rows, tone, top])) / 4294967296.0 * 40.0)
	_mat.set_shader_parameter("span", Vector2((top + hem) * 0.5, _long[cols / 2] * (rows - 1)))
	material_override = _mat
	top_level = true
	custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)


func look(what: String, value: Variant) -> void:
	_mat.set_shader_parameter(what, value)


## `pins`: per column [where it hangs, which way it wants to fall]. `cores`: [foot, head, radius] to stay out of;
## with a fourth, the middle of the body, it is an arm, and the cloth stays between the two.
func tick(pins: Array, cores: Array, floor_y: float, wind: Vector3, first: bool) -> void:
	first = first or pts[0].distance_to(pins[0][0]) > 3.0
	for c: int in cols:
		var root: Vector3 = pins[c][0]
		var way: Vector3 = pins[c][1]
		var link := _long[c]
		if first:
			for r: int in rows:
				pts[c * rows + r] = root + way * link * r
				old[c * rows + r] = pts[c * rows + r]
		pts[c * rows] = root
		for r: int in range(1, rows):
			var i := c * rows + r
			var p := pts[i]
			var v := (p - old[i]) * 0.955
			old[i] = p
			var gust := wind * (0.35 + 0.16 * r) * (1.0 + 0.5 * sin(c * 1.7 + p.y * 5.0))
			pts[i] = (p + v + (Vector3.DOWN * 12.5 + gust) / 3600.0).lerp(root + way * link * r, _stiff / r)
	for pass_n: int in 4:
		for c: int in cols:
			var link := _long[c]
			for r: int in range(1, rows):
				var i := c * rows + r
				var d := pts[i] - pts[i - 1]
				var fix := d * (1.0 - link / maxf(0.0001, d.length()))
				if r == 1:
					pts[i] -= fix
				else:
					pts[i] -= fix * 0.5
					pts[i - 1] += fix * 0.5
			if c == cols - 1 and not closed:
				continue
			var n := ((c + 1) % cols) * rows
			for r: int in range(1, rows):  # sewn to the next: may crease, may not tear apart
				var i := c * rows + r
				var d := pts[n + r] - pts[i]
				var far := d.length()
				var want := _wide[r]
				if far < want * 0.55:
					want *= 0.55
				elif far <= want:
					continue
				var fix := d * (0.5 - 0.5 * want / maxf(0.0001, far))
				pts[i] += fix
				pts[n + r] -= fix
		if pass_n % 2 == 1:
			for i: int in pts.size():
				if i % rows == 0:
					continue
				var p := pts[i]
				for core: Array in cores:
					if core.size() > 3:   # an arm hangs outside the cloth: whatever is under it or in it is pressed in towards the body
						var by := Geometry3D.get_closest_point_to_segment(p, core[0], core[1])
						if absf(by.y - p.y) > core[2]:
							continue
						var out := Vector3(by.x - core[3].x, 0, by.z - core[3].z)
						var far := out.length()
						out /= maxf(far, 0.001)
						var at := Vector3(p.x - core[3].x, 0, p.z - core[3].z)
						var deep := at.dot(out) - maxf(0.05, far - core[2])
						if deep > 0.0 and deep < 0.45 and (at - out * at.dot(out)).length() < core[2] * 1.3:
							p -= out * deep
						continue
					var near := Geometry3D.get_closest_point_to_segment(p, core[0], core[1])
					var off := p - near
					if off.length_squared() < core[2] * core[2]:
						p = near + off.normalized() * core[2]
				p.y = maxf(p.y, floor_y + 0.02)
				pts[i] = p
	_draw_it()


func _at(c: int, r: int) -> Vector3:
	return pts[(c % cols if closed else clampi(c, 0, cols - 1)) * rows + clampi(r, 0, rows - 1)]


func _draw_it() -> void:
	var around := cols + (1 if closed else 0)
	var normals := PackedVector3Array()
	normals.resize(around * rows)
	for c: int in around:
		for r: int in rows:
			normals[c * rows + r] = (_at(c + 1, r) - _at(c - 1 + (cols if closed else 0), r)).cross(_at(c, r + 1) - _at(c, r - 1)).normalized()
	_im.clear_surfaces()
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for c: int in around - 1:
		for r: int in rows - 1:
			for o: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				_im.surface_set_normal(normals[(c + o.x) * rows + r + o.y])
				_im.surface_set_uv(Vector2(float(c + o.x) / (around - 1), float(r + o.y) / (rows - 1)))
				_im.surface_add_vertex(_at(c + o.x, r + o.y))
	_im.surface_end()


## Pins along part of a belt: from angle `a0` to `a1` round `from`, flaring outwards.
static func belt(from: Transform3D, count: int, a0: float, a1: float, y: float, wide: float, deep: float, flare: float) -> Array:
	var out: Array = []
	for i: int in count:
		var a := lerpf(a0, a1, float(i) / (count - 1))
		var o := Vector3(sin(a), 0, cos(a))
		out.append([from * Vector3(o.x * wide, y, o.z * deep), (from.basis * o * flare + Vector3.DOWN).normalized()])
	return out


## Pins in a line from `a` to `b`, all wanting to fall one way.
static func row(from: Transform3D, a: Vector3, b: Vector3, count: int, way: Vector3) -> Array:
	var out: Array = []
	for i: int in count:
		out.append([from * a.lerp(b, float(i) / (count - 1)), (from.basis * way).normalized()])
	return out
