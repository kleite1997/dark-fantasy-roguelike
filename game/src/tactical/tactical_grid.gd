class_name TacticalGrid
extends RefCounted
## Logical grid over the arena: A* with height rules. A unit can climb or drop at most `max_step` steps.

var arena: Arena
var max_step: int = 1
var _astar: AStar3D = AStar3D.new()


func _init(p_arena: Arena, p_max_step: int = 1) -> void:
	arena = p_arena
	max_step = p_max_step
	_build()


func id_of(cell: Vector2i) -> int:
	return cell.y * arena.width + cell.x


func cell_of(id: int) -> Vector2i:
	return Vector2i(id % arena.width, id / arena.width)


func can_step(a: Vector2i, b: Vector2i) -> bool:
	if not arena.is_walkable(a) or not arena.is_walkable(b):
		return false
	return absi(arena.height_steps(a) - arena.height_steps(b)) <= max_step


func path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not arena.is_walkable(from) or not arena.is_walkable(to):
		return out
	for id: int in _astar.get_id_path(id_of(from), id_of(to)):
		out.append(cell_of(id))
	return out


## Cells reachable within `max_moves` steps (breadth-first, deterministic order).
func reachable(from: Vector2i, max_moves: int) -> Dictionary:
	var dist: Dictionary = {from: 0}
	var frontier: Array[Vector2i] = [from]
	while not frontier.is_empty():
		var c: Vector2i = frontier.pop_front()
		if dist[c] >= max_moves:
			continue
		for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var n := c + d
			if not dist.has(n) and can_step(c, n):
				dist[n] = dist[c] + 1
				frontier.append(n)
	return dist


func _build() -> void:
	for z: int in arena.depth:
		for x: int in arena.width:
			var c := Vector2i(x, z)
			if arena.is_walkable(c):
				_astar.add_point(id_of(c), Vector3(x, arena.height_steps(c), z))
	for z: int in arena.depth:
		for x: int in arena.width:
			var c := Vector2i(x, z)
			for d: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
				var n := c + d
				if arena.in_bounds(n) and can_step(c, n):
					_astar.connect_points(id_of(c), id_of(n))
