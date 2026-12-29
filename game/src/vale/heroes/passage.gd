class_name Passage
extends RefCounted
## From one move into the next as one body does it: what was under way goes on a little and dies out while the new move takes over.
## It keeps how far the new move is from where he was and how fast each channel was going, and gives both away along one curve that
## starts at his own speed and ends at rest in the new move. A plain blend stops everything dead on the tick a button is pressed.

const POINTS: Array[String] = ["way", "aim"]           # directions go round, not through their middle
const ROUND: Array[String] = ["spin"]                  # whole turns are no distance
const FEET: Array[String] = ["fl", "fr"]
const HOLDS: Array[String] = ["gl", "gr"]              # not less than open, not more than shut
const LATER: Dictionary = {"chestr": 1.15, "headr": 1.35, "neckr": 1.2, "look": 1.4}   # the trunk follows the hips, the head comes last

const TURNS: float = 0.45                              # radians a tick: no weapon swings on faster than that by itself
const HANDS: Dictionary = {"hl": 1.0, "hr": -1.0}      # and the side each belongs to
const SAMPLES: int = 5
const CUT: float = -PI * 0.75                          # behind the other shoulder: there no hand goes by

## Where his ribs are in a pose, in his own space. With it hands go round them and come along when they bend; without it each hand goes
## straight to where it is wanted, and the chest may come down on top of it.
var trunk: Callable
## And how deep what he holds is in his body in a pose, in metres. With it the way from one move to the next is looked over when it begins:
## where the pole would swing through him it is taken round.
var inside: Callable
var _out: float                                        # metres his hand on it goes out besides
var _round_by: Vector3                                 # radians, half way there
var left: float = 0.0                                  # ticks until the last channel is there
var takes: float = 1.0
var past: float = 0.0
var base: Dictionary = {}                              # the new move by itself, this tick
var _gap: Dictionary = {}
var _swings: bool = false
var _speed: Dictionary = {}                            # a tick; of a direction, about which axis it turns and how fast; of the feet none: they stand on the ground, not on him


## `last` and `before`: what was shown one and two ticks ago; `now` and `next`: the new move on this tick and the one after.
## `swings`: out of one blow into another, the weapon's way goes on turning as it was; else it only drifts on.
func begin(last: Dictionary, before: Dictionary, now: Dictionary, next: Dictionary, ticks: float, swings: bool = false) -> void:
	_swings = swings
	left = ticks * 1.4
	takes = ticks
	past = 0.0
	var ribs: Array = [last, before if not before.is_empty() else last, now, next].map(func(p: Dictionary) -> Transform3D: return _ribs(p)) if trunk.is_valid() else []
	for key: String in now:
		if not last.has(key):
			_gap.erase(key)
			continue
		if not ribs.is_empty() and HANDS.has(key):
			var s: float = HANDS[key]
			var from := _round(ribs[0], last[key], s)
			var to := _round(ribs[2], now[key], s)
			var goes := _less(from, _round(ribs[1], before.get(key, last[key]), s)) - _less(_round(ribs[3], next.get(key, now[key]), s), to)
			_gap[key] = from - to
			_speed[key] = Vector3(clampf(goes.x, -0.25, 0.25), goes.y, goes.z)
			continue
		var speed: Variant = (last[key] - before.get(key, last[key])) - (next.get(key, now[key]) - now[key])
		var gap: Variant = last[key] - now[key]
		if key in ROUND:
			gap = wrapf(gap, -180.0, 180.0)
		if speed is float:                     # how shut a hand is, how much it holds: nothing with a weight
			speed = 0.0
		if key in FEET:
			speed = Vector3.ZERO
		if key in POINTS:
			if _swings:
				speed = ((last[key] as Vector3).normalized().cross(speed)).limit_length(TURNS)
			gap = Quaternion((now[key] as Vector3).normalized(), (last[key] as Vector3).normalized())
		if trunk.is_valid() and key == "gl" and float(gap) > 0.0:      # a hand that lets go lets go: half on the pole it would be dragged along by it, through him
			gap = 0.0
		_gap[key] = gap
		_speed[key] = speed
	_round_by = Vector3.ZERO
	_out = 0.0


## Looks for a way round. `coming`: the new move by itself so many ticks from now.
func look_over(coming: Callable) -> void:
	if not inside.is_valid() or not _gap.has("way"):
		return
	var poses: Array = []
	for i: int in range(1, SAMPLES + 1):
		var ahead := takes * i / (SAMPLES + 1.0)
		poses.append([coming.call(ahead), ahead])
	var best := _cost(poses, Vector4.ZERO)
	if best < 0.02:
		return
	var straight := best
	var found := Vector4.ZERO
	var mid: Vector3 = (poses[SAMPLES / 2][0]["way"] as Vector3).normalized()
	mid = Quaternion.IDENTITY.slerp(_gap["way"], 0.5) * mid
	var side := mid.cross(Vector3.UP if absf(mid.y) < 0.9 else Vector3.BACK).normalized() * 0.7
	var tries: Array[Vector4] = [Vector4(0, 0, 0, 0.12)]
	for i: int in 8:
		var by := side.rotated(mid, i * TAU / 8.0)
		tries.append(Vector4(by.x, by.y, by.z, 0.0))
	for go: int in 2:
		for one: Vector4 in tries:
			var cost := _cost(poses, one) + 0.012 * Vector3(one.x, one.y, one.z).length() + 0.08 * one.w
			if cost < best:
				best = cost
				found = one
		var by := Vector4(found.x, found.y, found.z, 0.0)
		tries = [by * 0.5, by * 1.5, by + Vector4(0, 0, 0, 0.10), by * 0.5 + Vector4(0, 0, 0, 0.10), by * 1.5 + Vector4(0, 0, 0, 0.10)]
	if best < straight - 0.02:
		_round_by = Vector3(found.x, found.y, found.z)
		_out = found.w


func _cost(poses: Array, by: Vector4) -> float:
	_round_by = Vector3(by.x, by.y, by.z)
	_out = by.w
	var deep := 0.0
	for one: Array in poses:
		var p: Dictionary = (one[0] as Dictionary).duplicate()
		lay(p, float(one[1]) - past)
		deep += maxf(0.0, inside.call(p))
	_round_by = Vector3.ZERO
	_out = 0.0
	return deep


## These have their own way there.
func leave(keys: Array) -> void:
	for key: String in keys:
		_gap.erase(key)


## One tick on, laid over `p`.
func tick(p: Dictionary) -> void:
	if left <= 0.0:
		return
	left = maxf(0.0, left - 1.0)
	past += 1.0
	base = p.duplicate()
	lay(p, 0.0)


## As it will be `ahead` ticks from now, laid over the new move as it will be then.
func lay(p: Dictionary, ahead: float, only: Array[String] = []) -> void:
	var was := _ribs(p) if trunk.is_valid() else Transform3D.IDENTITY
	for key: String in _gap:
		if not only.is_empty() and key not in only or trunk.is_valid() and HANDS.has(key):
			continue
		var span: float = takes * float(LATER.get(key, 1.0))
		var u := minf(1.0, (past + ahead) / span)
		if u >= 1.0 or not p.has(key):
			continue
		var far := 1.0 - u * u * (3.0 - 2.0 * u)
		var on := span * u * (1.0 - u) * (1.0 - u)
		if key in POINTS:
			var spin: Vector3 = _speed[key] * on
			p[key] = Quaternion.IDENTITY.slerp(_gap[key], far) * (p[key] as Vector3)
			if not _swings:
				p[key] += spin
			elif spin.length() > 0.0001:
				p[key] = (p[key] as Vector3).rotated(spin.normalized(), spin.length())
			if _round_by != Vector3.ZERO and key == "way":
				p[key] = (p[key] as Vector3).rotated(_round_by.normalized(), _round_by.length() * 16.0 * u * u * (1.0 - u) * (1.0 - u))
		else:
			p[key] = p[key] + _gap[key] * far + _speed[key] * on
		if key in HOLDS:
			p[key] = clampf(p[key], 0.0, 1.0)
	if not trunk.is_valid():
		return
	var ribs := _ribs(p)
	for key: String in HANDS:
		var u := minf(1.0, (past + ahead) / takes)
		if not _gap.has(key) or not p.has(key) or not only.is_empty() and key not in only:
			continue
		var far := 1.0 - u * u * (3.0 - 2.0 * u)
		var at: Vector3 = _round(was, p[key], HANDS[key]) + _gap[key] * far + _speed[key] * takes * u * (1.0 - u) * (1.0 - u)
		if key == "hr" and _out > 0.0:
			at.y += _out * 16.0 * u * u * (1.0 - u) * (1.0 - u)
		p[key] = (ribs * Vector3(sin(at.x) * at.y * float(HANDS[key]), at.z, cos(at.x) * at.y)).lerp(p[key], smoothstep(0.7, 1.0, u))


func _ribs(p: Dictionary) -> Transform3D:
	return trunk.call(p)


## A hand seen from his ribs: [how far round them, from the breastbone to its own side; how far out; how high].
static func _round(ribs: Transform3D, hand: Vector3, side: float) -> Vector3:
	var q := ribs.affine_inverse() * hand
	return Vector3(wrapf(atan2(q.x * side, q.z), CUT, CUT + TAU), Vector2(q.x, q.z).length(), q.y)


static func _less(a: Vector3, b: Vector3) -> Vector3:
	return Vector3(wrapf(a.x - b.x, -PI, PI), a.y - b.y, a.z - b.z)


## He has turned under it: what is left over is his, and turns with him.
func turned(by: Basis, keys: Array) -> void:
	for key: String in keys:
		if _gap.has(key) and not (trunk.is_valid() and HANDS.has(key)):      # those are his ribs' and turn with them
			if _gap[key] is Quaternion:
				var q := by.get_rotation_quaternion()
				_gap[key] = q * (_gap[key] as Quaternion) * q.inverse()
			else:
				_gap[key] = by * (_gap[key] as Vector3)
			_speed[key] = by * (_speed[key] as Vector3)


func busy() -> bool:
	return left > 0.0
