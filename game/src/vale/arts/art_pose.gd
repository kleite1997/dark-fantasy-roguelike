class_name ArtPose
extends Keyed
## The body of one art: drawn extremes, as in Keyed, and what a body needs besides them to have weight. A foot that stands,
## stands: it keeps its place in the world while he goes over it, and only leaves it in a step (`walks`). It may take up where
## another one was left; the pole is drawn in when there is no room for it; the wolf's free hand can be laid on the pole.

const LOWER: float = 0.46           # metres down the pole from the wolf's right hand to its left
const LETS: float = 0.86            # metres from under his hip at which a standing foot is dragged along

var short: float = 0.0              # metres of the pole there is no room for
var walks: Array = []               # [foot, tick it lifts, tick it lands, where in his own space, how high]
var leans: Array = []               # the wolf's hands on the ground: [hand, tick it goes, tick it is down, where, until when]
var heaves: Vector2 = Vector2.ZERO  # from when to when it stands there and gets its breath back
var _down: Dictionary = {}          # hand -> where it is on the ground
var _stood: Dictionary = {}         # foot -> where it is in the world
var _from: Dictionary = {}          # and where it left the ground
var _shown: Dictionary = {}         # the same in his own space, on tick `_now`
var _now: float = -1.0
var _high: float = 0.0              # how high he stood then


## `from`: the pose it begins in, else the one it rests in.
func _init(moved: Keyed, from: Dictionary = {}, steps: Array = []) -> void:
	_tracks = moved._tracks
	last = moved.last
	walks = steps.filter(func(w: Array) -> bool: return w[0] in ["fl", "fr"])
	leans = steps.filter(func(w: Array) -> bool: return w[0] in ["hl", "hr"])
	for channel: String in from:
		if _tracks.has(channel) and _tracks[channel][0][0] <= 0.0:
			_tracks[channel][0] = [0.0, from[channel], false]


## Before the body is drawn on tick `t`: where it is, and where its feet (and hands, if it stands on them) were shown last.
func stand(here: Transform3D, t: float, were: Dictionary) -> void:
	if t <= 1.0 or _stood.is_empty() or t < _now:
		_stood = were.duplicate()
		_from = were.duplicate()
	else:   # the floor goes up and down with him; what is really under each foot is put there later (Footing)
		for limb: String in _stood:
			_stood[limb] += Vector3.UP * (here.origin.y - _high)
			_from[limb] += Vector3.UP * (here.origin.y - _high)
		for id: String in _down:
			_down[id] += Vector3.UP * (here.origin.y - _high)
	_high = here.origin.y
	_now = t
	_shown.clear()
	var back := here.affine_inverse()
	for limb: String in _stood:
		var at: Vector3 = _stood[limb]
		var goes: Array = []
		for w: Array in walks:
			if w[0] == limb and t > w[1] and t <= w[2]:
				goes = w
		if goes.is_empty():
			at.y = move_toward(at.y, here.origin.y, 0.05)
			var hip := here * Vector3(0.12 if limb == "fl" else -0.12, 0, (super.at(t)["hip"] as Vector3).z)
			var off := (at - hip).slide(Vector3.UP)
			if off.length() > LETS:
				at = Vector3(hip.x, at.y, hip.z) + off.limit_length(LETS)
			_from[limb] = at
		else:
			var u := clampf((t - float(goes[1])) / (float(goes[2]) - float(goes[1])), 0.0, 1.0)
			var k := lerpf(u, u * u * (3.0 - 2.0 * u), 0.7)
			at = (_from[limb] as Vector3).lerp(here * (goes[3] as Vector3), k)
			at.y += float(goes[4] if goes.size() > 4 else 0.08) * sin(PI * pow(u, 0.8))
		_stood[limb] = at
		_shown[limb] = back * at
	var keyed := super.at(t)
	for w: Array in leans:   # a hand that carries him keeps its place as a foot does, and comes away softly
		var id: String = "%s%d" % [w[0], w[1]]
		if t <= w[1] or t > float(w[4]) + 6.0:
			_down.erase(id)
			continue
		var there := here * (w[3] as Vector3)
		if t >= w[2] and not _down.has(id):
			_down[id] = there
		var k := smoothstep(float(w[1]), float(w[2]), t) * (1.0 - smoothstep(float(w[4]), float(w[4]) + 6.0, t))
		_shown[w[0]] = (keyed[w[0]] as Vector3).lerp(back * (_down.get(id, there) as Vector3), k)


## How firmly a hand is on the ground on tick `t`, 0 to 1.
func rests(hand: String, t: float) -> float:
	var out := 0.0
	for w: Array in leans:
		if w[0] == hand and t > w[1] and t <= float(w[4]) + 6.0:
			out = maxf(out, smoothstep(float(w[1]), float(w[2]), t) * (1.0 - smoothstep(float(w[4]), float(w[4]) + 6.0, t)))
	return out


func at(t: float) -> Dictionary:
	var p := super(t)
	if t == _now:
		p.merge(_shown, true)
	if t > heaves.x and t < heaves.y:
		var much := smoothstep(heaves.x, heaves.x + 8.0, t) * (1.0 - smoothstep(heaves.y - 12.0, heaves.y, t))
		var b := sin((t - heaves.x) * 0.30)
		p["chestr"] += Vector3(-5.5 * b, 0, 1.5 * b) * much
		p["hip"] += Vector3(0, 0.016 * b, 0) * much
		p["neckr"] += Vector3(4.0 * b, 0, 0) * much
		p["jaw"] += (7.0 + 7.0 * b) * much
	var out := "slip" if p.has("slip") else "out" if p.has("out") else ""
	if short > 0.0 and out != "":
		var gives := minf(short, maxf(0.0, p[out]))   # first it runs back through his hands, then the hands come back
		p[out] -= gives
		p["hr"] += Vector3(0, 0, -minf(0.45, short - gives))
	var both: float = p.get("both", 0.0)
	if both > 0.0:
		p["hl"] = (p["hl"] as Vector3).lerp((p["hr"] as Vector3) - (p["aim"] as Vector3).normalized() * LOWER, both)
	return p
