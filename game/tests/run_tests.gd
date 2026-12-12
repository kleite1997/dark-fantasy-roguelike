extends SceneTree
## Minimal dependency-free test runner (GdUnit4 not yet verified on 4.7.2; see docs/tech/tool-verification.md).
## Run: godot --headless --path game -s res://tests/run_tests.gd

var _failures: int = 0
var _passed: int = 0


func _initialize() -> void:
	var arena := Arena.new()
	root.add_child(arena)
	arena.load_from_json("res://data/arenas/poc_arena.json")
	var grid := TacticalGrid.new(arena)

	_check("arena size", arena.width == 12 and arena.depth == 12)
	_check("hole is not walkable", not arena.is_walkable(Vector2i(5, 5)))
	_check("cell top uses step height", is_equal_approx(arena.cell_top(Vector2i(8, 2)), 1.0))
	_check("world_to_cell round trip", arena.world_to_cell(arena.cell_center(Vector2i(3, 7))) == Vector2i(3, 7))
	_check("can step one level", grid.can_step(Vector2i(7, 1), Vector2i(8, 1)))
	_check("cannot climb two levels at once", not grid.can_step(Vector2i(4, 4), Vector2i(3, 4)))
	_check("cannot climb 0 -> 3 cliff", not grid.can_step(Vector2i(8, 7), Vector2i(9, 7)))

	var p := grid.path(Vector2i(1, 1), Vector2i(8, 2))
	_check("path to hilltop exists", not p.is_empty() and p[-1] == Vector2i(8, 2))
	var ok_steps := true
	for i: int in range(1, p.size()):
		ok_steps = ok_steps and grid.can_step(p[i - 1], p[i]) and (p[i] - p[i - 1]).length_squared() == 1
	_check("path only uses legal 4-neighbour steps", ok_steps)
	_check("no path onto the 3-high plateau", grid.path(Vector2i(0, 0), Vector2i(9, 7)).is_empty())
	_check("path avoids holes", not grid.path(Vector2i(4, 5), Vector2i(7, 5)).has(Vector2i(5, 5)))

	var r := grid.reachable(Vector2i(1, 1), 5)
	_check("reachable includes start at distance 0", r.get(Vector2i(1, 1), -1) == 0)
	_check("reachable respects range", r.values().max() <= 5)
	_check("reachable excludes holes", not r.has(Vector2i(5, 5)))

	ArtPuppetTest.run(root, _check)

	print("\n%d passed, %d failed" % [_passed, _failures])
	arena.queue_free()
	quit(1 if _failures > 0 else 0)


func _check(name: String, cond: bool) -> void:
	if cond:
		_passed += 1
		print("PASS  " + name)
	else:
		_failures += 1
		print("FAIL  " + name)
