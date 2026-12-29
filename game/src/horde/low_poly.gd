class_name LowPoly
extends RefCounted
## Builds one hard-edged mesh out of simple solids. Colours sit on the vertices; alpha 0 marks a part that glows.
## `swing`, `pivot` and `lift` say how horde_foe.gdshader moves the parts that follow.

var paint: Color = Color.WHITE
var swing: float = 0.0
var pivot: float = 0.0
var lift: float = 0.0
var high: float = 0.0    # how far above the ground a part drawn by itself hangs, for the dirt that climbs from the feet
var at: Transform3D = Transform3D.IDENTITY
var _st: SurfaceTool = SurfaceTool.new()


func _init() -> void:
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)


func limb(p_swing: float, p_pivot: float, p_lift: float = 0.0) -> LowPoly:
	swing = p_swing
	pivot = p_pivot
	lift = p_lift
	return self


## Corners run counter-clockwise seen from outside.
func tri(a: Vector3, b: Vector3, c: Vector3) -> void:
	a = at * a
	b = at * b
	c = at * c
	var n := (b - a).cross(c - a).normalized()
	for v: Vector3 in [a, c, b]:
		_st.set_normal(n)
		_st.set_color(paint)
		_st.set_uv(Vector2(swing, pivot))
		_st.set_uv2(Vector2(lift, high))
		_st.add_vertex(v)


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	tri(a, b, c)
	tri(a, c, d)


## `rough` pushes the corners about, so nothing looks like a clean box.
func box(center: Vector3, size: Vector3, turn: Vector3 = Vector3.ZERO, rough: float = 0.0) -> LowPoly:
	var basis := Basis.from_euler(turn)
	var p: Array[Vector3] = []
	for i: int in 8:
		var s := Vector3(1 if i & 1 else -1, 1 if i & 2 else -1, 1 if i & 4 else -1) * 0.5
		var c := s * size
		if rough > 0.0:
			var h := hash(Vector3i(((center + c) * 40.0).round()))
			c += (Vector3(h % 97, (h / 97) % 97, (h / 9409) % 97) / 97.0 - Vector3.ONE * 0.5) * rough
		p.append(center + basis * c)
	quad(p[4], p[5], p[7], p[6])
	quad(p[1], p[0], p[2], p[3])
	quad(p[5], p[1], p[3], p[7])
	quad(p[0], p[4], p[6], p[2])
	quad(p[6], p[7], p[3], p[2])
	quad(p[0], p[1], p[5], p[4])
	return self


## A pillar, cone or drum standing on `foot`.
func cone(foot: Vector3, r0: float, r1: float, tall: float, sides: int = 6, turn: Vector3 = Vector3.ZERO, squash: float = 1.0) -> LowPoly:
	var basis := Basis.from_euler(turn)
	var top := foot + basis * Vector3(0, tall, 0)
	for i: int in sides:
		var a := TAU * i / sides
		var b := TAU * (i + 1) / sides
		var da := Vector3(sin(a), 0, cos(a) * squash)
		var db := Vector3(sin(b), 0, cos(b) * squash)
		var p0 := foot + basis * (da * r0)
		var p1 := foot + basis * (db * r0)
		var q0 := top + basis * (da * r1)
		var q1 := top + basis * (db * r1)
		if r0 > 0.001:
			tri(p0, p1, q1 if r1 > 0.001 else top)
			tri(foot, p1, p0)
		if r1 > 0.001:
			tri(p0, q1, q0)
			tri(top, q0, q1)
	return self


## A rough ball of few faces.
func stone(center: Vector3, r: Vector3, rough: float = 0.25, seed_value: int = 1) -> LowPoly:
	var rows := 4
	var cols := 6
	var p := func(i: int, j: int) -> Vector3:
		var up := PI * i / rows
		var a := TAU * (j % cols) / cols
		var h := hash(Vector3i(i, j % cols if i > 0 and i < rows else 0, seed_value)) % 100 / 100.0
		return center + Vector3(sin(up) * sin(a), cos(up), sin(up) * cos(a)) * r * (1.0 - rough * h)
	for i: int in rows:
		for j: int in cols:
			if i > 0:
				tri(p.call(i, j), p.call(i + 1, j + 1), p.call(i, j + 1))
			if i < rows - 1:
				tri(p.call(i, j), p.call(i + 1, j), p.call(i + 1, j + 1))
	return self


## A flat outline with thickness, upright, facing +Z. Points in either direction.
func slab(points: PackedVector2Array, thick: float) -> LowPoly:
	if Geometry2D.is_polygon_clockwise(points):
		points = points.duplicate()
		points.reverse()
	var idx := Geometry2D.triangulate_polygon(points)
	var f := Vector3(0, 0, thick * 0.5)
	for i: int in range(0, idx.size(), 3):
		var a := points[idx[i]]
		var b := points[idx[i + 1]]
		var c := points[idx[i + 2]]
		if (b - a).cross(c - a) < 0.0:
			var x := b
			b = c
			c = x
		tri(Vector3(a.x, a.y, 0) + f, Vector3(b.x, b.y, 0) + f, Vector3(c.x, c.y, 0) + f)
		tri(Vector3(a.x, a.y, 0) - f, Vector3(c.x, c.y, 0) - f, Vector3(b.x, b.y, 0) - f)
	for i: int in points.size():
		var a := Vector3(points[i].x, points[i].y, 0)
		var b := Vector3(points[(i + 1) % points.size()].x, points[(i + 1) % points.size()].y, 0)
		quad(a - f, b - f, b + f, a + f)
	return self


## Wall with a pointed opening; `broken` tears down one side of its top.
func arch(wide: float, top: float, half: float, spring: float, thick: float, broken: float = 0.0) -> LowPoly:
	var pts := PackedVector2Array([Vector2(-wide * 0.5, 0), Vector2(-wide * 0.5, top)])
	if broken > 0.0:
		for i: int in 6:
			pts.append(Vector2(lerpf(-wide * 0.5, wide * 0.5, (i + 0.5) / 6.0), top - broken * (i / 5.0) - 0.4 * float(i % 2)))
	pts.append(Vector2(wide * 0.5, top - broken))
	pts.append(Vector2(wide * 0.5, 0))
	pts.append(Vector2(half, 0))
	var r := half * 2.0
	for i: int in 6:
		var a := PI / 3.0 * i / 5.0
		pts.append(Vector2(-half + r * cos(a), spring + r * sin(a)))
	for i: int in range(4, -1, -1):
		var a := PI / 3.0 * i / 5.0
		pts.append(Vector2(half - r * cos(a), spring + r * sin(a)))
	pts.append(Vector2(-half, 0))
	return slab(pts, thick)


func mesh() -> ArrayMesh:
	return _st.commit()
