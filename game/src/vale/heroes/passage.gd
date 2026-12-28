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

var left: float = 0.0                                  # ticks until the last channel is there
var takes: float = 1.0
var past: float = 0.0
var _gap: Dictionary = {}
var _bare: Dictionary = {}                             # the new move on this tick, before anything was laid over it
var _speed: Dictionary = {}                            # of the feet none: they stand on the ground, not on him


## `last` and `before`: what was shown one and two ticks ago; `now` and `next`: the new move on this tick and the one after.
func begin(last: Dictionary, before: Dictionary, now: Dictionary, next: Dictionary, ticks: float) -> void:
	left = ticks * 1.4
	takes = ticks
	past = 0.0
	for key: String in now:
		if not last.has(key):
			_gap.erase(key)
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
			gap = Quaternion((now[key] as Vector3).normalized(), (last[key] as Vector3).normalized())
		_gap[key] = gap
		_speed[key] = speed


## One tick on, laid over `p`.
func tick(p: Dictionary) -> void:
	if left <= 0.0:
		return
	left = maxf(0.0, left - 1.0)
	past += 1.0
	_bare = p.duplicate()
	lay(p, 0.0)


## As it will be `ahead` ticks from now, laid over the new move as it will be then.
func lay(p: Dictionary, ahead: float, only: Array[String] = []) -> void:
	for key: String in _gap:
		if not only.is_empty() and key not in only:
			continue
		var span: float = takes * float(LATER.get(key, 1.0))
		var u := minf(1.0, (past + ahead) / span)
		if u >= 1.0 or not p.has(key):
			continue
		var far := 1.0 - u * u * (3.0 - 2.0 * u)
		var on := span * u * (1.0 - u) * (1.0 - u)
		if key in POINTS:
			p[key] = Quaternion.IDENTITY.slerp(_gap[key], far) * (p[key] as Vector3) + _speed[key] * on
		else:
			p[key] = p[key] + _gap[key] * far + _speed[key] * on
		if key in HOLDS:
			p[key] = clampf(p[key], 0.0, 1.0)


## The same when no move is known to come: the pose of now, less what the passage has added to it, plus what it will add then.
func onward(p: Dictionary, ahead: float, only: Array[String]) -> Dictionary:
	var still := {}
	for key: String in only:
		if _gap.has(key) and p.has(key):
			still[key] = _bare.get(key, p[key])
	lay(still, ahead, only)
	still.merge(p)
	return still


## He turns, and what he holds comes round with him: also what is left of the last move in his hands.
func come_round(key: String, by: Basis) -> void:
	if left <= 0.0 or not _gap.has(key):
		return
	_speed[key] = by * (_speed[key] as Vector3)
	if key in POINTS:
		var turned := by.get_rotation_quaternion()
		_gap[key] = turned * (_gap[key] as Quaternion) * turned.inverse()
	else:
		_gap[key] = by * (_gap[key] as Vector3)


func busy() -> bool:
	return left > 0.0
