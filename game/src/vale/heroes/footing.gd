class_name Footing
extends RefCounted
## Puts a body that was posed for a flat floor on the ground that is really there. Walks, blows, the guard and the wolf's hands all
## go through here, last thing before the joints are solved, so nothing that is posed has to know of slopes or steps: in a pose, y = 0
## is "on the ground, wherever that is". Every limb keeps its own ground under it; the soles lie on it; the hips go down until the
## lower leg reaches; on four legs the back lies along the slope. On a flat floor it changes nothing at all.

class Print:
	var base: float = 0.0             # the ground this limb goes by, eased over edges while it is in the air
	var at: Vector3                   # where the limb was a tick ago
	var normal: Vector3 = Vector3.UP
	var high: float = 0.0             # how far over its ground the pose has it
	var moved: Vector3                # and off an edge, or onto it
	var drawn: float = 0.0            # how far back under him it is taken from a drop, 0 to 1
	var fresh: bool = false
	var held: float = 1.0             # 1 it belongs to the ground, 0 to the body

const DEEPEST: float = 0.62           # metres below him where the ground still counts: further down is a drop, not a step
const SHARE: float = 0.20             # how much of the way to the lower foot the hips go when both legs would reach anyway
const FOLDS: float = 0.46             # how much of a leg is left between hip and ankle when the knee is as shut as it may be
const CROWDED: float = 0.34           # and at the very least: then the hips go up quickly
const LOWEST: float = -0.42           # and the furthest they may go
const SPRING: Vector2 = Vector2(0.055, 0.46)   # how the hips get there: pull and drag, a little over critical so that they never swing past
const STEEPEST: float = 0.9           # metres up per metre on: more than that in a tick was a step, and the hips take it slowly
const ALONG: Array[float] = [0.10, 0.20, 0.30, 0.40, 0.50]   # metres ahead of him and behind whose ground carries his hips when he goes: stairs are a slope to them
const LEADS: float = 1.8              # ticks
const RISER: float = 0.36             # the highest edge that still counts as part of that
const AHEAD: Array[float] = [3.0, 6.0]         # ticks a foot in the air looks ahead for an edge
const FAR: float = 0.45                        # metres, at most

var ground: Callable                  # (point, ankle to tip of the foot, feet) -> [height, normal, where to move to stand well, how high nothing is touched]; without it the floor is flat
var under: Callable                   # (point) -> height of what carries his middle there, by the rules
var prints: Dictionary = {}           # limb -> Print
var off: float = 0.0                  # metres the whole body stands higher than the rules have it
var lean: float = 0.0                 # on four legs, metres the back rises per metre forward
var long: float = 0.20                # metres from under the ankle to the tip of a foot
var bends: float = 30.0               # degrees an ankle gives, any way
var ride: float = 0.0                 # metres over the rules' floor that his way as a whole is here: between two steps
var _v: float = 0.0
var _way: Vector3 = Vector3.ZERO      # which way he goes, and how much he does
var _room: float = -INF               # how low the hips can go before the higher leg is folded shut
var _here: Vector3 = Vector3.INF
var _held: float = 1.0


## `p` is the pose in his own space, `here` where the rules have him. `feet` carry him; `hands` only as far as each is said to
## (limb -> 0 to 1). `leg`: how long it is with the knee just not straight, from the hip joint to `sole` metres over the ground.
## `toes`: degrees each foot points outwards. `four`: 1 when he goes on all of them. Changes `p`, and says how high to put the body.
func settle(here: Transform3D, p: Dictionary, feet: Array, hands: Dictionary, leg: float, hip: Vector3, sole: float, toes: Array, four: float = 0.0) -> float:
	var y := here.origin.y
	if not ground.is_valid():
		return y
	var ways := _along(here.origin)
	var gap := y - ways.y
	var stands := 1.0 - smoothstep(0.08, 0.40, gap)      # in a leap the ground lets go of him
	var fresh := _here.distance_to(here.origin) > 3.0
	if not fresh and (ways.x != 0.0 or ride != 0.0):      # it follows within a few ticks, and looks that much further ahead
		if stands > 0.5:
			ways.x = lerpf(_here.y + ride, y + ways.x, 0.36) - y
		else:
			ways.x = move_toward(ride, 0.0, 0.03)
		if absf(ways.x) < 0.0003:
			ways.x = 0.0
	if fresh:
		prints.clear()
		off = 0.0
		_v = 0.0
		lean = 0.0
	elif minf(stands, _held) > 0.5:
		var rose := y + ways.x - _here.y - ride
		var most := Vector2(here.origin.x - _here.x, here.origin.z - _here.z).length() * STEEPEST + 0.02
		off -= rose - clampf(rose, -most, most)
	ride = ways.x if not fresh else 0.0
	_here = here.origin
	_held = stands
	var flat := {}
	for limb: String in feet + hands.keys():
		var i := feet.find(limb)
		var forward := Vector3.ZERO if i < 0 else here.basis.z.rotated(Vector3.UP, deg_to_rad(float(toes[i]))) * long
		if not prints.has(limb):
			prints[limb] = Print.new()
			prints[limb].at = here * (p[limb] as Vector3)
			prints[limb].fresh = true
		var found := _place(limb, p, here, forward, stands)
		var at := here * (p[limb] as Vector3)
		flat[limb] = at.y - y
		_follow(limb, at, flat[limb], forward, y, stands, found)
		prints[limb].held = float(hands.get(limb, 1.0))
	var goal := _hips(here, p, feet, flat, leg, hip, sole)
	var rises := 0.0
	if four > 0.0:
		var hind: float = (prints[feet[0]].base + prints[feet[1]].base) * 0.5
		var names: Array = hands.keys()
		var fore: float = (prints[names[0]].base + prints[names[1]].base) * 0.5
		var z := Vector2(p[feet[0]].z + p[feet[1]].z, p[names[0]].z + p[names[1]].z) * 0.5
		rises = clampf((fore - hind) / maxf(0.5, z.y - z.x), -0.7, 0.7) * four
		goal = lerpf(goal, hind - rises * z.x - y, four)
	lean += (rises - lean) * 0.12
	goal = goal * stands - ride
	_v += (goal - off) * SPRING.x - _v * SPRING.y
	off = clampf(off + _v, LOWEST - 0.1 - ride, 0.40 - ride)
	if _room > off + ride:
		off = move_toward(off, minf(_room, 0.40) - ride, 0.05)
		_v = maxf(_v, 0.0)
	if absf(off) < 0.0002 and absf(_v) < 0.0002 and goal == 0.0 and ride == 0.0:
		off = 0.0
		_v = 0.0
	if absf(lean) > 0.0005:
		p["hip"] += Vector3(0, lean * (p["hip"] as Vector3).z, 0)
		p["hipr"] -= Vector3(rad_to_deg(atan(lean)), 0, 0)
	var whole := off + ride
	for limb: String in flat:
		var one: Print = prints[limb]
		if one.base != y or whole != 0.0:
			p[limb] += Vector3(0, (one.base - y - whole) * one.held, 0)
	return y + whole


## [how much higher than under him the way he goes is, taken as a whole; the highest that carries him near his middle].
func _along(at: Vector3) -> Vector2:
	var by := (at - _here).slide(Vector3.UP) if _here != Vector3.INF else Vector3.ZERO
	var goes := by.normalized() * smoothstep(0.012, 0.05, by.length()) if by.length() < 0.6 else _way
	_way = _way.lerp(goes, 0.12) if _way.distance_to(goes) > 0.001 else goes
	var mid: float = under.call(at)
	var share := _way.length()
	if share < 0.02:
		return Vector2(0.0, mid)
	var way := _way / share
	var ahead := by * LEADS
	var sum := 0.0
	var high := mid
	for side: float in [-1.0, 1.0]:
		var last := mid
		for d: float in ALONG:
			var on := at + way * d * side + ahead
			on.y = maxf(last, at.y) if side > 0.0 else last + 0.02
			var one: float = under.call(on)
			if absf(one - last) <= RISER:      # from one tread to the next; the top of a wall or the foot of a drop is not his way
				last = one
			sum += last - at.y
			if d < 0.35:
				high = maxf(high, last)
	return Vector2(sum / (2.0 * ALONG.size()) * smoothstep(0.0, 0.6, share), minf(high, maxf(mid, at.y)))


## How a sole lies on the ground it is on or coming to: to be put before the way the foot points.
func tilt(limb: String) -> Basis:
	var one: Print = prints.get(limb)
	if one == null or one.normal.y > 0.9999:
		return Basis.IDENTITY
	return Basis(Quaternion(Vector3.UP, one.normal))


## How far over its ground a limb is meant to be; 0 where nothing is known of the ground.
func high(limb: String) -> float:
	return (prints[limb] as Print).high if prints.has(limb) else 0.0


## How much higher than on a flat floor at `y` its ground was a tick ago.
func rises(limb: String, y: float) -> float:
	return (prints[limb] as Print).base - y if prints.has(limb) else 0.0


## Where the sole goes, near where the pose has it: over a drop it comes back under him until it finds something to stand on,
## and at the edge of a step it is either on it or off it. Says what it stands on there.
func _place(limb: String, p: Dictionary, here: Transform3D, forward: Vector3, stands: float) -> Array:
	var y := here.origin.y
	var one: Print = prints[limb]
	var at: Vector3 = p[limb]
	var under_him := Vector3(at.x * 0.3, at.y, at.z * 0.1)
	var goal := 0.0
	if at.y < 0.05 and stands > 0.5:
		while goal < 1.0 and ground.call(here * at.lerp(under_him, goal), forward, y)[0] < y - DEEPEST:
			goal += 0.125
	one.drawn = goal if one.fresh else move_toward(one.drawn, goal, 0.12)
	at = at.lerp(under_him, one.drawn)
	var found := _floor(here * at, forward, y)
	var by := (here * at - one.at + one.moved).slide(Vector3.UP).length()
	one.moved = found[2] if one.fresh else one.moved.move_toward(found[2], 0.02 + by)
	p[limb] = at + here.basis.inverse() * one.moved
	return found


func _follow(limb: String, at: Vector3, high: float, forward: Vector3, y: float, stands: float, found: Array) -> void:
	var one: Print = prints[limb]
	var normal: Vector3 = found[1]
	var under: float = found[0]
	var over := normal.angle_to(Vector3.UP) - deg_to_rad(bends)
	if over > 0.0 and forward != Vector3.ZERO:      # steeper than his ankle gives: he stands on the edge of the sole, not in the slope
		under += tan(minf(over, 0.7)) * long * 0.45
	if stands < 1.0:
		under = maxf(under if under < y - 0.001 or stands > 0.5 else -INF, lerpf(y - 0.10, under, stands))
	if one.fresh:
		one.base = under
		one.normal = normal
		one.fresh = false
	one.high = high
	var by := (at - one.at).slide(Vector3.UP)
	one.at = at
	var goal := under
	if high > 0.02 and by.length() > 0.02:      # on its way: it comes over an edge before it is there
		for t: float in AHEAD:
			var on := (by * t).limit_length(FAR)
			goal = maxf(goal, lerpf(y, float(_floor(at + on, forward, y)[0]) + normal.dot(on) / normal.y, stands))      # a slope he goes up is no edge
	var steep := normal.angle_to(Vector3.UP)
	one.base = move_toward(one.base, goal, (0.045 if goal > one.base else 0.09) + by.length() * maxf(0.35, 1.1 * tan(steep)))
	one.base = maxf(one.base, (maxf(under, _floor(at, forward, y)[3]) if (high > 0.02 or by.length() > 0.02) and stands > 0.5 else under) - maxf(0.0, high))      # but never through it
	if steep > deg_to_rad(bends):
		normal = Vector3.UP.slerp(normal, deg_to_rad(bends) / steep)
	one.normal = one.normal.lerp(normal.lerp(Vector3.UP, 1.0 - stands), 0.30).normalized()


func _floor(at: Vector3, forward: Vector3, y: float) -> Array:
	var found: Array = ground.call(at, forward, y)
	return found if found[0] > y - DEEPEST else [y, Vector3.UP, Vector3.ZERO, y]


## How much lower the hips have to be.
func _hips(here: Transform3D, p: Dictionary, feet: Array, flat: Dictionary, leg: float, hip: Vector3, sole: float) -> float:
	var y := here.origin.y
	var low := INF
	var mean := 0.0
	var need := 0.0
	_room = -INF
	var crowds := -INF        # how low they may go before the upper leg has no room left
	for i: int in feet.size():
		var high: float = flat[feet[i]]
		var down: float = prints[feet[i]].base - y
		var bears := 1.0 - smoothstep(0.03, 0.22, high)
		low = minf(low, down + (1.0 - bears) * 0.6)
		mean += down / feet.size()
		var joint: Vector3 = (p["hip"] as Vector3) + hip * Vector3(1.0 if i == 0 else -1.0, 1, 1)
		var foot: Vector3 = p[feet[i]]
		var apart := Vector2(joint.x - foot.x, joint.z - foot.z).length_squared()
		var tall := sqrt(maxf(0.04, leg * leg - apart))
		var lacks := joint.y - foot.y - sole - tall      # what it lacks on a flat floor is the pose's own affair
		need = maxf(need, (maxf(0.0, lacks - down) - maxf(0.0, lacks)) * bears)
		if bears > 0.5:
			var room := joint.y - foot.y - sole - sqrt(maxf(0.0, leg * leg * FOLDS * FOLDS - apart))
			crowds = maxf(crowds, down - maxf(0.0, room))
			_room = maxf(_room, down - maxf(0.0, joint.y - foot.y - sole - sqrt(maxf(0.0, leg * leg * CROWDED * CROWDED - apart))))
	return clampf(maxf(minf(minf(low, mean) * SHARE * (1.0 - _way.length()) + ride, -need), minf(crowds, 0.25)), LOWEST, 0.25)
