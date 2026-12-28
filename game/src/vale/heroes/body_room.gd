class_name BodyRoom
extends RefCounted
## What a body does where there is not enough room for it. The rules keep his middle out of stone; a head, a knee or a pole
## reaches further than that. Before the joints are solved, the pose is changed as somebody would change it who feels the wall:
## the trunk gives, the head comes back, feet and hands stay on this side, the pole runs back through his hands.
## Only the picture. It knows no move by name, so every move there is or will be has it. While a blow cuts, the iron only gets
## shorter: when it passes whom, and at which angle, stays as the rules count it.

const BOWS: float = 34.0             # degrees he straightens up when his head is still in it
const QUICK: float = 0.10            # metres a tick any of it comes
const SLOW: float = 0.035            # and goes again
const NEAREST: float = 0.32          # metres of the pole that must stay before his hand, and behind it
const SPARES: float = 0.35           # of its other end he lets go into stone rather than give up the points altogether
const SKIN: float = 0.06
const CLIMBS: float = 0.65           # what is lower than this beside a foot is a step, not a wall
const AHEAD: int = 3                 # ticks ahead that he sees the stone his iron is about to meet
const TILTS: Array[float] = [0.0, 0.35, -0.35, 0.7, -0.7, 1.05, 1.4]           # radians up or down
const TURNS: Array[float] = [0.0, 0.3, -0.3, 0.65, -0.65, 1.1, -1.1, 1.7, -1.7]   # and to a side

var map: ValeTerrain
var cuts: bool = false               # the iron is on its way through somebody: no turning it aside
var aside: Vector3 = Vector3.ZERO    # what the trunk gives now, in the world
var _bow: float = 0.0
var _limbs: Dictionary = {}          # channel -> metres it is held off, in the world
var _runs: float = 0.0               # metres the pole has run back (or on) through his hands
var _pulls: float = 0.0              # metres the hands come back with it
var _way: Vector3 = Vector3.ZERO     # where the pole points instead, in the world, or nowhere
var _bent: float = 0.0               # and how far it is there


func _init(p_map: ValeTerrain) -> void:
	map = p_map


## Changes `p`, which is about to be drawn by `rig`.
func fit(rig: HeroRig, p: Dictionary) -> void:
	var here := rig.global_transform
	var back := here.basis.inverse()
	var mid := here.origin
	_trunk(rig, p, mid)
	var by := back * aside
	p["hip"] += by
	p["chestr"] -= Vector3(_bow, 0, 0)
	for hand: String in ["hl", "hr"]:
		if (p[hand] as Vector3).y > 0.25:   # one that stands on the ground stays there
			p[hand] += by
	for limb: String in ["fl", "fr", "hl", "hr"]:
		var at := here * (p[limb] as Vector3)
		var foot := limb.begins_with("f")
		var r := 0.13 if foot else rig.fists
		var off := _off(at + (here.basis.z * rig.toes if foot else Vector3.ZERO), r, mid, CLIMBS if foot else 0.0)
		_limbs[limb] = _to(_limbs.get(limb, Vector3.ZERO), off, 0.30 if foot else 0.40)
		p[limb] += back * (_limbs[limb] as Vector3)
		var roll := "r" + limb[1]
		if foot and p.has(roll):   # nor does a foot held off a wall roll on over its toes into it
			p[roll] = float(p[roll]) * (1.0 - smoothstep(0.0, 0.2, (_limbs[limb] as Vector3).length()))


## The pole: `aim` and `out` name its two channels in `p`; `tip` and `end` are what there is of it before and behind his hand.
## `next` is the pose a few ticks on, or empty.
func hold(rig: HeroRig, p: Dictionary, next: Dictionary, aim: String, out: String, tip: float, end: float) -> void:
	var here := rig.global_transform
	var long := tip + end
	var front: float = tip + float(p[out])
	var free := _rooms(here, p, aim, long)
	if not next.is_empty():
		free = free.min(_rooms(here, next, aim, long))
	var way := (here.basis * (p[aim] as Vector3)).normalized()
	# first it runs through his hands, away from the end that has no room; if neither has, the points stay out
	var want := minf(maxf(front, long - free.y), free.x)
	if free.x + free.y < long:
		want = maxf(want, long - free.y - SPARES)
	want = clampf(want, NEAREST, long - NEAREST) - front
	_runs = move_toward(_runs, want, QUICK * 1.6 if absf(want) > absf(_runs) else SLOW * 1.8)
	var left := maxf(0.0, front + _runs - free.x)
	_pulls = move_toward(_pulls, minf(0.40, left), QUICK * 1.4 if left > _pulls else SLOW)
	p[out] += _runs
	p["hr"] -= (here.basis.inverse() * way) * _pulls
	# and then it is turned to where there is room; while it cuts, only up or down, so that it passes everybody when it should
	var short := maxf(left - _pulls, long - front - _runs - free.y)
	if short > 0.08 and (not cuts or absf(way.y) < 0.4):
		_way = turned(here * (p["hr"] as Vector3), way, front + _runs, long - front - _runs, cuts)
		_bent = move_toward(_bent, 1.0, 0.25 if cuts else 0.14)
	else:
		_bent = move_toward(_bent, 0.0, 0.25 if cuts else 0.07)
	if _bent > 0.0 and _way != Vector3.ZERO and way.dot(_way) > -0.98:
		p[aim] = here.basis.inverse() * way.slerp(_way, smoothstep(0.0, 1.0, _bent))


## The nearest way to `way` in which a pole held there has room before and behind; of those that have none, the one with most.
func turned(hand: Vector3, way: Vector3, front: float, behind: float, level: bool = false) -> Vector3:
	var best := way
	var least := INF
	var side := way.cross(Vector3.UP)
	side = side.normalized() if side.length() > 0.1 else Vector3.RIGHT
	for tilt: float in TILTS:
		if level and absf(tilt) > 0.8:
			continue
		for turn: float in ([0.0] if level else TURNS):
			var one := way.rotated(side, tilt).rotated(Vector3.UP, turn)
			var bad := front - _free(hand, one, front) + behind - _free(hand, -one, behind)
			var cost := 4.0 * bad + 0.35 * (absf(tilt) + absf(turn)) + (0.25 * one.distance_to(_way) if _bent > 0.0 else 0.0)
			if cost < least:
				least = cost
				best = one
	return best


func _trunk(rig: HeroRig, p: Dictionary, mid: Vector3) -> void:
	var spots := rig.trunk(p)
	var by := Vector3.ZERO
	for i: int in 3:
		var most := Vector3.ZERO
		for s: Array in spots:
			var off := _off((s[0] as Vector3) + by, s[1], mid)
			if off.length() > most.length():
				most = off
		if most.length() < 0.004:
			break
		by = (by + most).limit_length(rig.gives)
	aside = _to(aside, by)
	var top: Array = spots[-1]   # the head, which hangs furthest out
	var still := _off((top[0] as Vector3) + aside, top[1], mid)
	var bow := clampf(rad_to_deg(maxf(0.0, -still.dot(rig.global_basis.z)) / 0.75), 0.0, BOWS)
	_bow = move_toward(_bow, bow, 5.0 if bow > _bow else 1.5)


func _to(was: Vector3, want: Vector3, quick: float = QUICK) -> Vector3:
	return was.move_toward(want, quick if want.length() > was.length() else SLOW)


## Metres of room before his hand and behind it, along the pole, as far as `long`.
func _rooms(here: Transform3D, p: Dictionary, aim: String, long: float) -> Vector2:
	var hand := here * (p["hr"] as Vector3)
	var way := (here.basis * (p[aim] as Vector3)).normalized()
	return Vector2(_free(hand, way, long + SKIN) - SKIN, _free(hand, -way, long + SKIN) - SKIN)


## Metres from there to the first stone that way, `far` at most.
func _free(from: Vector3, way: Vector3, far: float) -> float:
	return map.stopped_at(from, from + way * far, 0.0) * far


## How far a ball of radius `r` at `at` must go to be out of stone, on the side where his middle is. Only sideways.
func _off(at: Vector3, r: float, mid: Vector3, step: float = 0.0) -> Vector3:
	var out := Vector3.ZERO
	var from := Vector3(mid.x, maxf(at.y, mid.y + step + 0.02), mid.z)
	var to := Vector3(at.x, from.y, at.z)
	var gets := map.stopped_at(from, to, 0.0)
	if gets < 1.0:   # out on the other side of something thin is no better than in it
		out = (to - from) * (gets - 1.0)
	for i: int in 2:   # a corner has two walls
		out += map.off_stone(at + out, r, mid, step)
	return out
