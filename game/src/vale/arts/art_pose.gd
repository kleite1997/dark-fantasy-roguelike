class_name ArtPose
extends Keyed
## The body of one art: drawn extremes, as in Keyed, and what a body needs besides them to have weight. A foot that stands,
## stands: it keeps its place in the world while he goes over it, and only leaves it in a step (`walks`). It may take up where
## another one was left; the wolf's free hand can be laid on the pole.

const LOWER: float = 0.46           # metres down the pole from the wolf's right hand to its left
const BALL: Vector3 = Vector3(0, 0, 0.13)   # from the ankle
const REACHES: float = 0.17         # metres a tick: no faster does a hand go down to the ground out of another blow
const LETS: float = 0.86            # metres from under his hip at which a standing foot is dragged along

var walks: Array = []               # [foot, tick it lifts, tick it lands, where in his own space, how high]
var leans: Array = []               # the wolf's hands on the ground: [hand, tick it goes, tick it is down, where, until when]
var heaves: Vector2 = Vector2.ZERO  # from when to when it stands there and gets its breath back
var shakes: Vector4 = Vector4.ZERO   # from when it shakes, when at its worst, when it begins to hold still, when it does
var _taken: Array = []              # out of another blow: [on which tick, how he stood]
var _down: Dictionary = {}          # hand -> where it is on the ground
var _stood: Dictionary = {}         # foot -> where it is in the world
var _from: Dictionary = {}          # and where it left the ground
var _lifted: Dictionary = {}        # and where that was in his own space, for one who turns round
var _shown: Dictionary = {}         # the same in his own space, on tick `_now`
var _now: float = -1.0
var _round: Basis = Basis()          # how he faced then, if he turns round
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


func take_up(t: float, pose: Dictionary, by: Array, blow: float) -> void:
	super(t, pose, by, blow)
	_taken = [t, pose]


func begin_fresh() -> void:
	super()
	_taken = []


## From when to when a hand is on its way to the ground: longer, if it was far from there when he began.
func _goes(w: Array) -> Vector2:
	if _taken.is_empty() or float(w[1]) > float(_taken[0]) + 4.0 or not (_taken[1] as Dictionary).has(w[0]):
		return Vector2(w[1], w[2])
	var far := (_taken[1][w[0]] as Vector3).distance_to(w[3])
	var from: float = _taken[0]
	return Vector2(from, clampf(from + far / REACHES, w[2], maxf(w[2], float(w[4]) - 1.0)))


## Before the body is drawn on tick `t`: where it is, and where its feet (and hands, if it stands on them) were shown last.
func stand(here: Transform3D, t: float, were: Dictionary) -> void:
	if t <= 1.0 or _stood.is_empty() or t < _now:
		_stood = were.duplicate()
		_from = were.duplicate()
		_lifted.clear()
		_round = Basis()
	else:   # the floor goes up and down with him; what is really under each foot is put there later (Footing)
		for limb: String in _stood:
			_stood[limb] += Vector3.UP * (here.origin.y - _high)
			_from[limb] += Vector3.UP * (here.origin.y - _high)
		for id: String in _down:
			_down[id] += Vector3.UP * (here.origin.y - _high)
	_high = here.origin.y
	_now = t
	_shown.clear()
	var turns := _tracks.has("spin")
	var round := here * Transform3D(Basis(Vector3.UP, deg_to_rad(float(super.at(t)["spin"])))) if turns else here   # as the body really faces
	var back := round.affine_inverse()
	for limb: String in _stood:
		var at: Vector3 = _stood[limb]
		var goes: Array = []
		for w: Array in walks:
			if w[0] == limb and t > w[1] and t <= w[2]:
				goes = w
		if goes.is_empty():
			if turns and _round != Basis():   # he turns on the ball of the foot, not on the heel
				at += _round * BALL - round.basis * BALL
			at.y = move_toward(at.y, here.origin.y, 0.05)
			var hip := here * Vector3(0.12 if limb == "fl" else -0.12, 0, (super.at(t)["hip"] as Vector3).z)
			var off := (at - hip).slide(Vector3.UP)
			if off.length() > LETS:
				at = Vector3(hip.x, at.y, hip.z) + off.limit_length(LETS)
			_from[limb] = at
			_lifted.erase(limb)
		else:
			var u := clampf((t - float(goes[1])) / (float(goes[2]) - float(goes[1])), 0.0, 1.0)
			var k := lerpf(u, u * u * (3.0 - 2.0 * u), 0.7)
			if turns:   # a foot in the air goes round with him, not across under him
				if not _lifted.has(limb):
					_lifted[limb] = back * (_from[limb] as Vector3)
				at = round * (_lifted[limb] as Vector3).lerp(goes[3], k)
			else:
				at = (_from[limb] as Vector3).lerp(here * (goes[3] as Vector3), k)
			at.y += float(goes[4] if goes.size() > 4 else 0.08) * sin(PI * pow(u, 0.8))
		_stood[limb] = at
		_shown[limb] = back * at
	_round = round.basis
	var keyed := super.at(t)
	for w: Array in leans:   # a hand that carries him keeps its place as a foot does, and comes away softly
		var id: String = "%s%d" % [w[0], w[1]]
		var goes := _goes(w)
		if t <= goes.x or t > float(w[4]) + 6.0:
			_down.erase(id)
			continue
		var there := here * (w[3] as Vector3)
		if t >= goes.y and not _down.has(id):
			_down[id] = there
		var k := smoothstep(goes.x, goes.y, t) * (1.0 - smoothstep(float(w[4]), float(w[4]) + 6.0, t))
		_shown[w[0]] = (keyed[w[0]] as Vector3).lerp(back * (_down.get(id, there) as Vector3), k)


## How firmly a hand is on the ground on tick `t`, 0 to 1.
func rests(hand: String, t: float) -> float:
	var out := 0.0
	for w: Array in leans:
		var goes := _goes(w)
		if w[0] == hand and t > goes.x and t <= float(w[4]) + 6.0:
			out = maxf(out, smoothstep(goes.x, goes.y, t) * (1.0 - smoothstep(float(w[4]), float(w[4]) + 6.0, t)))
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
	if t > shakes.x and t < shakes.w:
		_tremble(p, t, lerpf(0.35, 1.0, smoothstep(shakes.x, shakes.y, t)) * smoothstep(shakes.x, shakes.x + 6.0, t) * (1.0 - smoothstep(shakes.z, shakes.w, t)))
	var both: float = p.get("both", 0.0)
	if both > 0.0:
		p["hl"] = (p["hl"] as Vector3).lerp((p["hr"] as Vector3) - (p["aim"] as Vector3).normalized() * LOWER, both)
	return p


## Too much strength with nowhere to go: the hands tremble all the time, the trunk is gripped now and then, the breath tears at it. The
## head is not in it. The same on the same tick, always.
func _tremble(p: Dictionary, t: float, much: float) -> void:
	var grips := pow(maxf(0.0, sin(t * 0.19 + 0.8 * sin(t * 0.071))), 3.0)   # a spasm, and then not
	var fine := sin(t * 2.3) * 0.6 + sin(t * 3.7 + 1.0) * 0.4
	var other := sin(t * 2.9 + 2.0) * 0.6 + sin(t * 1.9) * 0.4
	var breath := sin(t * 0.42)
	p["chestr"] += Vector3(-6.0 * breath + 5.0 * grips, 5.0 * grips * other, 3.0 * grips * fine) * much
	p["hipr"] += Vector3(2.0 * breath, 0, 2.2 * grips * other) * much
	p["hip"] += Vector3(0.010 * grips * fine, 0.020 * breath - 0.03 * grips, 0) * much
	p["hr"] += Vector3(0.016 * fine, 0.014 * other + 0.05 * grips, 0.012 * fine) * much
	p["neckr"] += Vector3(6.0 * breath - 5.0 * grips, -5.0 * grips * other, 0) * much   # what the back does, the neck takes up
	p["jaw"] += (9.0 + 9.0 * breath) * much
