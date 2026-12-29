class_name ValeEye
extends ChaseEye
## The camera of the Vale. It feels for stone with a wide hand, so it comes in before a wall reaches it and not when it does;
## it goes out again late and slowly; and blows shake it less the more of them there are.

const NEAREST: float = 2.2       # with his back to a wall: over his shoulder. The wall itself is not drawn this close
const THIN: float = 2.6          # metres: what is narrower than this (posts, buttresses) thins out in front of it instead
const SKIN: float = 0.35         # kept between it and stone
const WIDE: Array[Vector2] = [Vector2(-0.30, 0), Vector2(0.30, 0), Vector2(-0.14, 0), Vector2(0.14, 0), Vector2(0, 0.14), Vector2(0, -0.10)]
const WAITS: float = 0.45        # seconds of free sight before it goes back out
const SWAY: float = 0.30         # metres at full strength
const TIRES: float = 0.55        # how much each new shake takes off the ones after it
const RESTS: float = 0.9         # a second: how fast that is forgotten

var _heart: Vector3 = Vector3.INF
var _want: float = DISTANCE
var _free: float = 0.0
var _was: float = 0.0
var _peak: float = 0.0           # of the shake now running, as the camera takes it
var _tired: float = 0.0
var _way: Vector3
var _side: float = 0.0           # over which shoulder, when it is close
var _nip: float = 0.0            # how much a post has pushed it in


## How far back it can stand from there along `way` before stone or a hill: metres.
static func room(land: ValeTerrain, heart: Vector3, way: Vector3, want: float) -> float:
	var far := land.stopped_at(heart, heart + way * want, 0.0, THIN) * want
	var steps := ceili(want / 0.7)
	for i: int in range(1, steps + 1):
		var at := want * i / steps
		if at > far:
			break
		var p := heart + way * at
		if p.y < land.height(p.x, p.z) + 0.4:
			far = maxf(0.0, want * (i - 1) / steps)
			break
	return maxf(0.0, far - SKIN) if far < want else want


func see(delta: float, feet: Vector3, yaw: float, pitch: float, want: float, land: ValeTerrain, shake: float, way: Vector3) -> void:
	if _heart == Vector3.INF or _heart.distance_to(feet) > 6.0:   # begun, or put somewhere else
		_heart = feet
		_far = want
		_want = want
	# steps and roots do not jolt it: it follows his height a little late, and not when he falls far
	_heart = Vector3(feet.x, clampf(lerpf(_heart.y, feet.y, 1.0 - exp(-11.0 * delta)), feet.y - 1.2, feet.y + 1.2), feet.z)
	_want = lerpf(_want, want, 1.0 - exp(-2.2 * delta))
	var turn := Basis.from_euler(Vector3(deg_to_rad(pitch), deg_to_rad(yaw), 0))
	var heart := _heart + Vector3.UP * 1.75
	var hard := room(land, heart, turn.z, _want)
	var soft := hard
	for w: Vector2 in WIDE:   # what is coming in from the sides counts too, the less the further out it is
		var side := room(land, heart, (turn * Basis.from_euler(Vector3(w.y, w.x, 0))).z, _want)
		if side < hard:
			soft = minf(soft, lerpf(side, hard, absf(w.x) * 2.2 + absf(w.y) * 2.0 + 0.1))
	soft = maxf(NEAREST, soft)
	if soft < _far - 0.05:
		_free = 0.0
		_far = lerpf(_far, soft, 1.0 - exp(-7.0 * delta))
	else:
		_free += delta
		if _free > WAITS:
			_far = move_toward(_far, soft, minf(absf(soft - _far) * 2.4, 5.0) * delta)
	if _far > maxf(NEAREST, hard):   # a wall has come between: in, fast, but not in a single frame. Stone this close is not drawn
		_far = move_toward(_far, maxf(NEAREST, hard), 45.0 * delta)
	var close := 1.0 - clampf((_far - NEAREST) / 1.9, 0.0, 1.0)
	heart.y -= 0.95 * (1.0 - clampf((_far - 2.6) / (DISTANCE * 0.8 - 2.6), 0.0, 1.0)) * (1.0 - close)
	fov = lerpf(54.0, 64.0, close)   # close in a corner, it sees wider, and past him instead of into his back
	_side = lerpf(_side, 0.62 * close if room(land, heart, turn.x, 1.2) >= 1.2 else -0.62 * close, 1.0 - exp(-8.0 * delta))
	heart += turn.x * _side
	var at := _far
	while at > NEAREST and land.inside(heart + turn.z * at, 0.15):   # nor inside a post
		at -= 0.15
	_nip = move_toward(_nip, _far - at, 9.0 * delta) if _far - at < _nip else _far - at
	global_transform = Transform3D(turn, heart + turn.z * (_far - _nip) + _jolt(delta, turn, shake, way))


## One blow kicks it the way it went, then it trembles out. Many blows do not add up: each takes a little off the next.
func _jolt(delta: float, turn: Basis, shake: float, way: Vector3) -> Vector3:
	_tired = maxf(0.0, _tired - RESTS * delta)
	if shake > _was + 0.02:
		_peak = 1.0 / (1.0 + _tired * TIRES * 2.0)
		_tired = minf(2.0, _tired + shake)
		_way = way.normalized()
	_was = shake
	var much := shake * shake * SWAY * _peak * Comfort.shake
	if much < 0.0005:
		return Vector3.ZERO
	_time += delta
	var across := turn.x * sin(_time * 71.0) + turn.y * sin(_time * 83.0 + 1.0)
	if _way == Vector3.ZERO:
		return across * much
	var along := turn.x * _way.dot(turn.x) + turn.y * _way.dot(turn.y)
	return (along * cos(_time * 62.0) * 1.2 + across * 0.45) * much

