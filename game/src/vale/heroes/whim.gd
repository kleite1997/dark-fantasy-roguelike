class_name Whim
extends RefCounted
## What somebody does while nothing happens: his weight goes from one leg to the other, and once in a while, never evenly, he
## makes one of his gestures. Everything here is added to the pose he stands in, and is gone in a few ticks when he moves.

const LEAVES: float = 1.0 / 9.0       # how fast it goes when he moves
const SHIFTS: float = 0.022           # how fast his weight follows

var on: float = 0.0                   # 0 none of it, 1 all of it
var doing: int = -1                   # which gesture
var _all: Array[Keyed] = []
var _zero: Dictionary
var _t: float = 0.0
var _wait: int
var _gap: Vector2                     # ticks between two gestures, least and most
var _lean: float = 0.0                # -1 on the right leg, 1 on the left
var _to: float = 0.6
var _hold: int = 150
var _dice := RandomNumberGenerator.new()


## `zero`: every channel a gesture may touch, at nothing. A gesture is keys as in Keyed, of what is added.
func _init(zero: Dictionary, gestures: Array, gap: Vector2) -> void:
	_zero = zero
	_gap = gap
	_dice.seed = 7
	for one: Array in gestures:
		_all.append(Keyed.new(zero, one))
	_wait = int(gap.x * 0.6)


## `free`: standing still. `calm`: with nobody near, so that he may think of other things.
func tick(free: bool, calm: bool) -> void:
	on = move_toward(on, 1.0 if free else 0.0, LEAVES if not free else 1.0 / 40.0)
	_hold -= 1
	if _hold <= 0:
		_hold = _dice.randi_range(170, 420)
		_to = -signf(_to) * _dice.randf_range(0.45, 1.0)
	_lean += (_to - _lean) * SHIFTS
	if doing >= 0:
		_t += 1.0
		if on <= 0.0 or _t >= _all[doing].last:
			doing = -1
			_wait = _dice.randi_range(int(_gap.x), int(_gap.y))
	elif free and calm:
		_wait -= 1
		if _wait <= 0:
			begin(_dice.randi_range(0, _all.size() - 1))


func begin(which: int) -> void:
	doing = which
	_t = 0.0


## How much of a gesture there is now.
func busy() -> float:
	if doing < 0:
		return 0.0
	return on * smoothstep(0.0, 20.0, _t) * (1.0 - smoothstep(_all[doing].last - 20.0, _all[doing].last, _t))


func lay_on(p: Dictionary) -> void:
	if on <= 0.0:
		return
	p["hip"] += Vector3(0.034 * _lean, -0.012 * absf(_lean), 0) * on
	p["hipr"] += Vector3(0, 2.0 * _lean, 2.6 * _lean) * on
	p["chestr"] += Vector3(0, -2.5 * _lean, -3.0 * _lean) * on
	if doing >= 0:
		var now := _all[doing].at(_t)
		for channel: String in _zero:
			p[channel] += now[channel] * on
