class_name Tether
extends RefCounted
## Links that hang from one point: a chain with a weight on it, a tail. World space. With a `shape` to come back to it
## holds itself up; without one it only hangs.

var at: PackedVector3Array
var _old: PackedVector3Array
var _long: PackedFloat32Array
var _end: float               # how light the last link is: 0.5 like the others, lower is heavier


func _init(links: Array, end: float = 0.5) -> void:
	for l: float in links:
		_long.append(l)
	_end = end


func tick(root: Vector3, cores: Array, floor_y: float, shape: Array = [], hold: float = 0.0, fat: float = 0.03) -> void:
	var n := _long.size() + 1
	if at.is_empty() or at[0].distance_to(root) > 2.5:
		at.resize(n)
		at[0] = root
		for i: int in range(1, n):
			at[i] = shape[i] if not shape.is_empty() else at[i - 1] + Vector3.DOWN * _long[i - 1]
		_old = at.duplicate()
	for i: int in range(1, n):
		var v := (at[i] - _old[i]) * (0.985 if shape.is_empty() else 0.90)
		_old[i] = at[i]
		at[i] += v + Vector3.DOWN * (14.0 if shape.is_empty() else 5.0) / 3600.0
		if not shape.is_empty():
			at[i] = at[i].lerp(shape[i], hold / (1.0 + 0.35 * i))
	for turn: int in 6:
		at[0] = root
		for i: int in range(1, n):
			var d := at[i] - at[i - 1]
			var fix := d * (1.0 - _long[i - 1] / maxf(0.001, d.length()))
			var give := _end if i == n - 1 else 0.5
			at[i] -= fix * (give if i > 1 else 1.0)
			if i > 1:
				at[i - 1] += fix * (1.0 - give)
		for c: Array in cores:
			var near := Geometry3D.get_closest_point_to_segment(at[n - 1], c[0], c[1])
			if at[n - 1].distance_to(near) < c[2]:
				at[n - 1] = near + (at[n - 1] - near).normalized() * c[2]
		for i: int in range(1, n):
			at[i].y = maxf(at[i].y, floor_y + (fat if i == n - 1 else 0.02))
