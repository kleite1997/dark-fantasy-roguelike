class_name FoePath
extends RefCounted
## The way round a wall. Between him and the dead there can be an aisle open only at its far end; feeling along the stone
## (as they did) never finds that. This counts outwards from where he stands over a grid, a few cells a tick, only while
## somebody cannot see him, and each of them then walks downhill in the numbers. What fits is remembered: walls do not move.

const CELL: float = 0.6
const REACH: int = 28          # cells from him, each way: about 17 m
const A_TICK: int = 70         # cells looked at in one tick
const BODY: float = 0.36       # the narrowest of them, as `travel` measures a husk; two cells side by side leave no gap for a wall
const AGAIN: int = 30          # ticks before it is counted anew, if he has moved
const SIDES: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]

var _free: Dictionary = {}     # cell: whether a body fits in it
var _far: Dictionary = {}      # cell: steps to him, the last whole count
var _next: Dictionary = {}     # the count being made
var _edge: Array[Vector2i] = []
var _at: int = 0
var _from: Vector2i = Vector2i.MAX
var _done_from: Vector2i = Vector2i.MAX
var _age: int = 0


func forget() -> void:
	_far = {}
	_next = {}
	_edge.clear()
	_at = 0
	_from = Vector2i.MAX
	_done_from = Vector2i.MAX
	_age = 0


static func cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / CELL), floori(p.z / CELL))


static func middle(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.5)) * CELL


func _fits(sim: ValeSim, c: Vector2i) -> bool:
	if not _free.has(c):
		var m := middle(c)
		_free[c] = sim.vale().fits(sim.terrain.grounded(Vector3(m.x, 0, m.y)), BODY, float(sim.rules["player"]["step_up"]))
	return _free[c]


## Once a tick, while anybody needs it.
func tick(sim: ValeSim) -> void:
	_age += 1
	if _edge.is_empty():
		var here := cell(sim.pos)
		if _age < AGAIN or here == _done_from and not _far.is_empty():
			return
		_from = here
		_age = 0
		_next = {here: 0}
		_edge.append(here)
		_at = 0
	for i: int in A_TICK:
		if _at >= _edge.size():
			_far = _next
			_done_from = _from
			_edge.clear()
			return
		var c := _edge[_at]
		_at += 1
		for s: Vector2i in SIDES:
			var n := c + s
			if _next.has(n) or absi(n.x - _from.x) > REACH or absi(n.y - _from.y) > REACH or not _fits(sim, n):
				continue
			_next[n] = int(_next[c]) + 1
			_edge.append(n)


## Which way to walk from here, or ZERO when no way is known.
func toward(p: Vector3) -> Vector2:
	var c := cell(p)
	var here := Vector2(p.x, p.z)
	if not _far.has(c):   # he stands half in a cell that is too narrow: to the nearest that is not
		var best := Vector2i.MAX
		for x: int in [-1, 0, 1]:
			for y: int in [-1, 0, 1]:
				var n := c + Vector2i(x, y)
				if _far.has(n) and (best == Vector2i.MAX or middle(n).distance_squared_to(here) < middle(best).distance_squared_to(here)):
					best = n
		return Vector2.ZERO if best == Vector2i.MAX else (middle(best) - here).normalized()
	for i: int in 2:   # two cells on, so that they cut a little of the corner and do not walk in stairs
		var low := c
		for s: Vector2i in SIDES:
			if int(_far.get(c + s, 99999)) < int(_far[low]):
				low = c + s
		if i == 1 and low - cell(p) != (c - cell(p)) * 2 and not _far.has(cell(p) + (low - c)):
			break   # that would lead across the corner of a wall
		c = low
	return (middle(c) - here).normalized() if middle(c).distance_squared_to(here) > 0.01 else Vector2.ZERO
