class_name Keyed
extends RefCounted
## A move as a few drawn extremes: each key names only the channels it changes. Between keys every channel runs on its own
## smooth curve. A key marked `hard` is a collision: things arrive at full speed and stop dead.

var last: float = 0.0
var _tracks: Dictionary = {}  # channel -> Array of [t, value, hard]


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
	for channel: String in _tracks:
		out[channel] = _sample(_tracks[channel], t)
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
