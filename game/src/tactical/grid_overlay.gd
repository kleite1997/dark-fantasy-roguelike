class_name GridOverlay
extends Node3D
## Shows the tactical grid on the terrain only while Tactical Mode is active.
## Left click on a reachable cell queues a move order (recorded in replays).

const MOVE_RANGE: int = 5

var arena: Arena
var grid: TacticalGrid
var unit: Node3D
var camera: Camera3D
var _reachable: Dictionary = {}
var _tiles: Array[MeshInstance3D] = []
var _mat_reach: StandardMaterial3D
var _mat_far: StandardMaterial3D
var _mat_hover: StandardMaterial3D


func setup(p_arena: Arena, p_grid: TacticalGrid, p_unit: Node3D, p_camera: Camera3D) -> void:
	arena = p_arena
	grid = p_grid
	unit = p_unit
	camera = p_camera
	_mat_reach = _make_mat(Color(0.35, 0.85, 1.0, 0.45))
	_mat_far = _make_mat(Color(1.0, 1.0, 1.0, 0.08))
	_mat_hover = _make_mat(Color(1.0, 0.85, 0.3, 0.7))
	TimeService.tactical_changed.connect(_on_tactical_changed)
	visible = false


func _on_tactical_changed(active: bool) -> void:
	visible = active
	if active:
		_rebuild()


func _rebuild() -> void:
	for t: MeshInstance3D in _tiles:
		t.queue_free()
	_tiles.clear()
	var from: Vector2i = arena.world_to_cell(unit.global_position)
	_reachable = grid.reachable(from, MOVE_RANGE)
	for z: int in arena.depth:
		for x: int in arena.width:
			var c := Vector2i(x, z)
			if not arena.is_walkable(c):
				continue
			var tile := MeshInstance3D.new()
			var q := PlaneMesh.new()
			q.size = Vector2(arena.cell_size * 0.9, arena.cell_size * 0.9)
			tile.mesh = q
			tile.position = arena.cell_center(c) + Vector3(0.0, 0.02, 0.0)
			tile.material_override = _mat_reach if _reachable.has(c) else _mat_far
			tile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			tile.set_meta("cell", c)
			add_child(tile)
			_tiles.append(tile)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseMotion:
		_highlight(_cell_under_mouse((event as InputEventMouseMotion).position))
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed \
			and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var c := _cell_under_mouse((event as InputEventMouseButton).position)
		if _reachable.has(c):
			Replay.push_command({"type": "move_order", "cell": [c.x, c.y]})


func _highlight(cell: Vector2i) -> void:
	for t: MeshInstance3D in _tiles:
		var c: Vector2i = t.get_meta("cell")
		if c == cell and _reachable.has(c):
			t.material_override = _mat_hover
		else:
			t.material_override = _mat_reach if _reachable.has(c) else _mat_far


func _cell_under_mouse(screen_pos: Vector2) -> Vector2i:
	var from := camera.project_ray_origin(screen_pos)
	var to := from + camera.project_ray_normal(screen_pos) * 200.0
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to))
	if hit.is_empty():
		return Vector2i(-1, -1)
	return arena.world_to_cell((hit["position"] as Vector3) - (hit["normal"] as Vector3) * 0.01)


func _make_mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m
