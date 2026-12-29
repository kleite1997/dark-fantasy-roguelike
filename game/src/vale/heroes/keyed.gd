class_name Keyed
extends RefCounted
## A move as a few drawn extremes: each key names only the channels it changes. Between keys every channel runs on its own
## smooth curve. A key marked `hard` is a collision: things arrive at full speed and stop dead.

const SOONEST: float = 5.0    # ticks in which a body can get from one drawn extreme to another
const HASTE: float = 0.115          # metres a tick a hand goes at most, on the whole, to be there in time

var last: float = 0.0
var _tracks: Dictionary = {}  # channel -> Array of [t, value, hard]
var _joined: Dictionary = {}     # the same, when it was begun in the middle of something else: see `take_up`


func _init(rest: Dictionary, keys: Array) -> void:
	for channel: String in rest:
		_tracks[channel] = []
	for k: Dictionary in keys:
		last = maxf(last, k["t"])
		for channel: String in k:
			if channel not in ["t", "hard", "all"]:
				(_tracks[channel] as Array).append([float(k["t"]), k[channel], k.get("hard", false)])
		if k.has("all"):  # back to the rest pose
			for channel: String in rest:
				if not k.has(channel):
					(_tracks[channel] as Array).append([float(k["t"]), rest[channel], false])
	for channel: String in rest:  # what no key names at the start begins at rest
		if _tracks[channel].is_empty() or _tracks[channel][0][0] > 0.0:
			(_tracks[channel] as Array).push_front([0.0, rest[channel], false])


## The same move led by the other hand.
static func mirrored(keys: Array) -> Array:
	var out: Array = []
	for k: Dictionary in keys:
		var m := {}
		for channel: String in k:
			var v: Variant = k[channel]
			var to: String = {"hl": "hr", "hr": "hl", "fl": "fr", "fr": "fl"}.get(channel, channel)
			if v is Vector3:
				v = Vector3(v.x, -v.y, -v.z) if channel in ["hipr", "chestr", "headr", "neckr", "look"] else Vector3(-v.x, v.y, v.z)
			m[to] = v
		out.append(m)
	return out


func at(t: float) -> Dictionary:
	var out := {}
	var tracks := _tracks if _joined.is_empty() else _joined
	for channel: String in tracks:
		out[channel] = _sample(tracks[channel], t)
	return out


## Begun on tick `t` by one who comes out of another blow: he goes from where he is straight to its first extreme he can still
## reach, not by way of the guard its wind-up is drawn from. `by`: poses in between, for a weapon that has to go round and not
## back ({"t": tick, channels}); what is drawn before the last of them is left out. Holds until the next `begin_fresh`.
func take_up(t: float, pose: Dictionary, by: Array, blow: float) -> void:
	_joined = {}
	var free := t + SOONEST
	if blow > 0.0:
		for hand: String in ["hr", "hl"]:   # far from there, he goes to a later one: no hand is thrown across him to be in time
			if _tracks.has("way") and pose.has(hand):   # the wolf throws itself: only the man takes the time
				free = maxf(free, t + minf(16.0, ((_sample(_tracks[hand], free) as Vector3).distance_to(pose[hand])) / HASTE))
		free = minf(free, maxf(t + 1.0, blow - 1.0))   # nothing of the blow itself is ever left out
	for channel: String in _tracks:
		if not pose.has(channel) or channel in Passage.FEET:   # feet stand on the ground
			_joined[channel] = _tracks[channel]
			continue
		var row: Array = [[t, pose[channel], false]]
		var from := free
		for k: Dictionary in by:
			if float(k["t"]) > t + 2.0:
				if k.has(channel):
					row.append([float(k["t"]), k[channel], false])
				from = maxf(from, float(k["t"]) + 2.0)
		for k: Array in _tracks[channel]:
			if k[0] >= from:
				row.append(k)
		if row.size() == 1:
			row.append(_tracks[channel][-1])
			row[1] = [maxf(row[1][0], t + SOONEST), row[1][1], false]
		if channel in Passage.ROUND:
			row[0][1] = row[1][1] + wrapf(float(row[0][1]) - float(row[1][1]), -180.0, 180.0)
		if channel in Passage.POINTS:
			row = _going_round(row)
		_joined[channel] = row


func taken_up() -> bool:
	return not _joined.is_empty()


func begin_fresh() -> void:
	_joined = {}


## A direction that has far to go goes round, not through its middle.
func _going_round(row: Array) -> Array:
	var out: Array = [row[0]]
	for i: int in range(1, row.size()):
		var a: Vector3 = row[i - 1][1]
		var b: Vector3 = row[i][1]
		var angle := a.angle_to(b)
		if angle > 0.8 and row[i][0] <= row[0][0] + 16.0:
			var axis := a.cross(b)
			axis = axis.normalized() if axis.length() > 0.01 else Vector3.UP
			var n := ceili(angle / 0.6)
			for j: int in range(1, n):
				var u := float(j) / n
				out.append([lerpf(row[i - 1][0], row[i][0], u), a.normalized().rotated(axis, angle * u) * lerpf(a.length(), b.length(), u), false])
		out.append(row[i])
	return out


func _sample(track: Array, t: float) -> Variant:
	if t <= track[0][0]:
		return track[0][1]
	for i: int in track.size() - 1:
		var a: Array = track[i]
		var b: Array = track[i + 1]
		if t > b[0]:
			continue
		var span: float = b[0] - a[0]
		var u: float = (t - a[0]) / span
		var slope: Variant = (b[1] - a[1])
		var m0: Variant = slope * 0.0 if a[2] or i == 0 else _tangent(track, i) * span
		var m1: Variant = slope * 2.0 if b[2] else (slope * 0.0 if i + 2 >= track.size() else _tangent(track, i + 1) * span)
		var u2 := u * u
		var u3 := u2 * u
		return a[1] * (2.0 * u3 - 3.0 * u2 + 1.0) + m0 * (u3 - 2.0 * u2 + u) + b[1] * (3.0 * u2 - 2.0 * u3) + m1 * (u3 - u2)
	return track[-1][1]


## Flat at a turning point, so nothing overshoots an extreme that was drawn on purpose.
func _tangent(track: Array, i: int) -> Variant:
	var before: Variant = (track[i][1] - track[i - 1][1]) / (track[i][0] - track[i - 1][0])
	var after: Variant = (track[i + 1][1] - track[i][1]) / (track[i + 1][0] - track[i][0])
	if before is Vector3:
		return Vector3(_soft(before.x, after.x), _soft(before.y, after.y), _soft(before.z, after.z))
	return _soft(before, after)


func _soft(a: float, b: float) -> float:
	return 0.0 if a * b <= 0.0 else 2.0 * a * b / (a + b)
