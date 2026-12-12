class_name Arena
extends Node3D
## Builds an isometric battlefield from data: a grid of stone columns with heights.

var cell_size: float = 1.0
var step_height: float = 0.5
var heights: Array = []
var data: Dictionary = {}
var width: int = 0
var depth: int = 0


func load_from_json(path: String) -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string(path))
	cell_size = float(data.get("cell_size", 1.0))
	step_height = float(data.get("step_height", 0.5))
	heights = data["heights"]
	depth = heights.size()
	width = (heights[0] as Array).size()
	_build()


func height_steps(cell: Vector2i) -> int:
	if not in_bounds(cell):
		return -1
	return int(heights[cell.y][cell.x])


func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < width and cell.y < depth


func is_walkable(cell: Vector2i) -> bool:
	return height_steps(cell) >= 0


func cell_top(cell: Vector2i) -> float:
	return height_steps(cell) * step_height


func cell_center(cell: Vector2i) -> Vector3:
	return Vector3((cell.x + 0.5) * cell_size, cell_top(cell), (cell.y + 0.5) * cell_size)


func world_to_cell(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x / cell_size), floori(pos.z / cell_size))


func center() -> Vector3:
	return Vector3(width * cell_size * 0.5, 0.0, depth * cell_size * 0.5)


func _build() -> void:
	var palette: Array[Color] = [
		Color(0.22, 0.21, 0.24), Color(0.30, 0.28, 0.30), Color(0.38, 0.34, 0.33), Color(0.46, 0.40, 0.36)
	]
	var mats: Array[StandardMaterial3D] = []
	for c: Color in palette:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.9
		mats.append(m)
	for z: int in depth:
		for x: int in width:
			var cell := Vector2i(x, z)
			var h := height_steps(cell)
			if h < 0:
				continue
			var top := cell_top(cell)
			var bottom := -1.0
			var body := StaticBody3D.new()
			body.name = "Cell_%d_%d" % [x, z]
			body.position = Vector3((x + 0.5) * cell_size, (top + bottom) * 0.5, (z + 0.5) * cell_size)
			var shape := CollisionShape3D.new()
			var box := BoxShape3D.new()
			box.size = Vector3(cell_size, top - bottom, cell_size)
			shape.shape = box
			body.add_child(shape)
			var mesh := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(cell_size * 0.98, top - bottom, cell_size * 0.98)
			mesh.mesh = bm
			mesh.material_override = mats[mini(h, mats.size() - 1)]
			body.add_child(mesh)
			add_child(body)
	_build_bounds()


## Invisible walls around the arena so nothing walks off the edge.
func _build_bounds() -> void:
	var w := width * cell_size
	var d := depth * cell_size
	var specs: Array = [
		[Vector3(w * 0.5, 2.0, -0.25), Vector3(w + 1.0, 6.0, 0.5)],
		[Vector3(w * 0.5, 2.0, d + 0.25), Vector3(w + 1.0, 6.0, 0.5)],
		[Vector3(-0.25, 2.0, d * 0.5), Vector3(0.5, 6.0, d + 1.0)],
		[Vector3(w + 0.25, 2.0, d * 0.5), Vector3(0.5, 6.0, d + 1.0)],
	]
	for spec: Array in specs:
		var wall := StaticBody3D.new()
		wall.position = spec[0]
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = spec[1]
		shape.shape = box
		wall.add_child(shape)
		add_child(wall)
