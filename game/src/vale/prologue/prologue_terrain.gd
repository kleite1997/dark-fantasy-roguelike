class_name PrologueTerrain
extends ValeTerrain
## The Vale with what the prologue needs behind the great door of the Hollow Chapel: the room of Iria's bell in the tower that still
## stands, a half-fallen stair, and the loft it leads to. Nothing that was there has moved: the road north goes through the room.

const HALL: Rect2 = Rect2(-5.6, -23.0, 11.2, 11.8)      # inside its walls: x, z, wide, deep
const TALL: float = 11.5
const BELL: Vector3 = Vector3(0.8, 0.0, -16.9)
const BELL_R: float = 2.05
const DOOR: Vector3 = Vector3(0, 0, -9.95)              # the great door, 3.7 wide
const BACK: Vector3 = Vector3(0, 0, -23.3)              # the way out to the north
const STEP: Vector2 = Vector2(0.42, 0.90)               # of the stair: up and along
const GONE: int = 5                                     # the step that has fallen
const LOFT_Y: float = 3.78
const LOFT: Rect2 = Rect2(-10.4, -23.2, 4.2, 4.4)
const BRICKS: Vector3 = Vector3(-5.9, 3.78, -21.9)      # the arch somebody closed
const SEAT: Vector3 = Vector3(-0.42, 1.0, -4.52)        # where Vester sits, on the upper step
const HEARTH: Vector3 = Vector3(2.35, 0.0, -3.35)       # where the Wolf sits, on the side of the fire
const SLAB: Vector3 = Vector3(2.5, 0.0, 2.3)            # the largest slab of the nave
const SWEPT: float = 0.9                                # north of this line the floor is clean
const HAND_ON: Vector3 = Vector3(4.6, 0.0, 47.0)        # the leaning stone by the road
const CHAINS: Array[Vector2] = [Vector2(-24.2, 9.5), Vector2(23.6, 11.1), Vector2(0.0, -27.5)]   # across the other three roads

var door: Array[Dictionary] = []       # solid while shut
var back: Array[Dictionary] = []
var bricks: Array[Dictionary] = []


func _rise(at: Vector2, noise: FastNoiseLite) -> float:
	var h := super(at, noise)
	var out := maxf(maxf(-14.0 - at.x, at.x - 12.0), maxf(-28.0 - at.y, at.y + 8.0))
	return lerpf(0.0, h, smoothstep(0.0, 9.0, out))


func _lay_out(map: Dictionary, rng: RandomNumberGenerator) -> void:
	super(map, rng)
	var off := func(o: Dictionary) -> bool: return not Rect2(-12.5, -28.0, 20.5, 16.6).has_point(Vector2(o["pos"].x, o["pos"].z))
	blocks.assign(blocks.filter(off))
	rounds.assign(rounds.filter(off))
	posts.assign(posts.filter(off))
	rounds.append({"pos": grounded(HAND_ON), "r": 0.4, "kind": "grave", "turn": 0.5, "size": 1.35})
	_hall()
	_stair()
	_loft()
	door = [_shut(DOOR, Vector2(1.95, 0.25), 0.0, 6.4)]
	back = [_shut(BACK, Vector2(1.7, 0.2), 0.0, 3.4)]
	bricks = [_shut(BRICKS, Vector2(0.3, 0.7), LOFT_Y, LOFT_Y + 2.3)]
	posts.append({"pos": BELL, "r": BELL_R, "tall": 6.2, "kind": "post"})


func _box(x0: float, x1: float, z0: float, z1: float, base: float, top: float) -> void:
	_solid(Vector3((x0 + x1) * 0.5, 0, (z0 + z1) * 0.5), Vector2((x1 - x0) * 0.5, (z1 - z0) * 0.5), base, top)


func _shut(at: Vector3, half_size: Vector2, base: float, top: float) -> Dictionary:
	_solid(at, half_size, base, top)
	var one := solids[-1]
	one["shut"] = Vector2(base, top)
	return one


## A door is a stone that is there or is not.
static func swing(leaves: Array[Dictionary], open: bool) -> void:
	for one: Dictionary in leaves:
		one["base"] = -900.0 if open else (one["shut"] as Vector2).x
		one["top"] = -899.0 if open else (one["shut"] as Vector2).y


func _hall() -> void:
	var l := HALL.position.x
	var r := HALL.end.x
	var n := HALL.position.y
	var s := HALL.end.y
	_box(r, r + 0.6, n - 0.6, s, -1.0, TALL)
	_box(l - 0.6, l, BRICKS.z + 0.7, s, -1.0, TALL)          # the west wall, with an arch high up in it
	_box(l - 0.6, l, n - 0.6, BRICKS.z - 0.7, -1.0, TALL)
	_box(l - 0.6, l, BRICKS.z - 0.7, BRICKS.z + 0.7, -1.0, LOFT_Y)
	_box(l - 0.6, l, BRICKS.z - 0.7, BRICKS.z + 0.7, LOFT_Y + 2.3, TALL)
	_box(l, -1.7, n - 0.6, n, -1.0, TALL)
	_box(1.7, r, n - 0.6, n, -1.0, TALL)
	_box(-1.7, 1.7, n - 0.6, n, 3.4, TALL)
	for side: float in [-1.0, 1.0]:                          # between the great door and the towers
		_box(minf(side * 1.95, side * 5.9), maxf(side * 1.95, side * 5.9), s, s + 0.5, -1.0, TALL)


## The tops of the steps that are left, [middle, half along].
static func steps() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for i: int in 9:
		if i != GONE:
			out.append(Vector3(HALL.position.x + 0.7, STEP.x * (i + 1), -12.9 - STEP.y * i))
	return out


func _stair() -> void:
	for p: Vector3 in steps():
		_solid(p, Vector2(0.7, STEP.y * 0.5), -1.0, p.y)
	_box(HALL.position.x, HALL.position.x + 1.6, HALL.position.y, -20.37, -1.0, LOFT_Y)


func _loft() -> void:
	var a := LOFT.position
	var b := LOFT.end
	_box(a.x, b.x, a.y, b.y, -1.0, LOFT_Y)
	_box(a.x - 0.4, a.x, a.y, b.y, LOFT_Y - 5.0, LOFT_Y + 2.7)
	_box(a.x, b.x, a.y - 0.4, a.y, LOFT_Y - 5.0, LOFT_Y + 2.7)
	_box(a.x, b.x, b.y, b.y + 0.4, LOFT_Y - 5.0, LOFT_Y + 2.7)
	_box(a.x - 0.4, b.x, a.y - 0.4, b.y + 0.4, LOFT_Y + 2.7, LOFT_Y + 3.0)


func in_hall(p: Vector3) -> bool:
	return HALL.has_point(Vector2(p.x, p.z))


func in_loft(p: Vector3) -> bool:
	return p.y > LOFT_Y - 0.5 and LOFT.has_point(Vector2(p.x, p.z))


## The prologue's ground: the road from Pilgrim's Rest, the chapel, and as far round it as the chains. Pulls a place back into it.
static func kept(p: Vector3) -> Vector3:
	var flat := Vector2(p.x, p.z)
	var on := Geometry2D.get_closest_point_to_segment(flat, Vector2.ZERO, Vector2(0, 82))
	if flat.length() <= 25.0 or flat.distance_to(on) <= 17.0 and flat.y > 0.0:
		return p
	var near := flat.limit_length(25.0)
	var road := on + (flat - on).limit_length(17.0)
	if flat.y > 0.0 and road.distance_to(flat) < near.distance_to(flat):
		near = road
	return Vector3(near.x, p.y, near.y)
