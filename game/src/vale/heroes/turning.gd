class_name Turning
extends RefCounted
## How a turn goes through a body on two legs. The rules turn him whole and at once, and nothing here changes that; this only shares it out:
## his eyes are there first, then the chest, then the hips, and a foot that stands stays as it was put down until it is lifted.
## All angles are kept against the way the rules have him face, so his parts always come round by the same side as he does.

const EYES: float = 0.60             # how much of what is left each part turns in a tick
const FASTEST: float = 30.0          # degrees a tick his head turns at most
const STARTS: float = 15.0           # and how much faster from one tick to the next
const CHEST: float = 0.26
const HIPS: float = 0.17
const NECK: float = 72.0             # degrees the head may be ahead of the chest
const WAIST: float = 34.0            # the chest of the hips
const BEHIND: float = 62.0           # the hips of where he goes
const HIP_IN: float = 28.0           # a foot that stands may be turned so far in against the hips
const HIP_OUT: float = 45.0          # and so far out; further, he goes round on the ball of it
const KNOCK: float = 4.0              # how far in a knee may point against the hips, wherever the foot does
const WOUND: float = 4.0             # degrees past that in one tick, and standing he takes a step instead
const HEEL: float = 16.0
const SWINGS: float = 0.42           # how much of its way a foot in the air turns in a tick
const EASES: float = 0.6             # degrees a tick a standing foot comes round by itself when he stands
const LEAN: Vector2 = Vector2(6.0, 15.0)      # degrees he may lean into a bend, at a walk and at a full run
const HAULS: float = 13.0             # and forwards setting off, or back when he stops
const G: float = 9.8

var ball: Vector2 = Vector2(0.15, 11.0)      # where in a foot it goes round when it stands: metres ahead of the ankle, and degrees out
var down: float = 0.0                # 1 when the trunk lies along the ground, on four legs
var most: Vector2 = LEAN
var by: float = 0.0                  # degrees he turned this tick
var look: float = NAN                # yaw he wants to face, in the world; whoever moves him sets it each tick, before the body has turned
var swung: float = 0.0               # degrees the chest came round this tick against the way he faces
var glance: float = 0.0              # degrees the head turned against the chest this tick: a glance is quick, and does not wait for the weight of the head
var eyes: float = 0.0                # degrees each part is still short of (or ahead of) the way he faces
var chest: float = 0.0
var hips: float = 0.0
var feet: Vector2 = Vector2.ZERO     # left, right
var lean: Vector2 = Vector2.ZERO     # x to his left, y forwards
var dip: float = 0.0                 # metres his hips go down while he takes up or gives back speed
var ground: float = 0.0              # degrees a foot that stands was turned on the spot this tick, for the tests
var _goes: float = 0.0
var _grinds: Vector2                 # degrees each standing foot was just turned
var _heels: Vector2                  # and how far its heel is up for it
var _root: float = NAN
var _vel: Vector3
var _pull: Vector3
var _at: float = -9.0


## How far each part is behind, this tick. `clock` counts ticks; `yaw` is how the rules have him face, `vel` how he goes.
func turn(clock: float, yaw: float, vel: Vector3) -> void:
	if absf(clock - _at) > 1.5 or is_nan(_root):      # he comes out of a blow, or has just been given this body, whose clock begins anew: all of him faces the same way
		_root = yaw
		eyes = 0.0
		_goes = 0.0
		chest = 0.0
		hips = 0.0
		feet = Vector2.ZERO
		_vel = vel
	_at = clock
	var was := eyes - chest
	var held := chest
	by = rad_to_deg(wrapf(yaw - _root, -PI, PI))
	_root = yaw
	var left := 0.0 if is_nan(look) else rad_to_deg(wrapf(look - yaw, -PI, PI))
	if absf(left) > 150.0 and by != 0.0 and signf(left) != signf(by):
		left += 360.0 * signf(by)
	look = NAN
	_goes = clampf((left - eyes + by) * EYES, maxf(-FASTEST, _goes - STARTS), minf(FASTEST, _goes + STARTS))
	eyes += _goes - by
	chest = lerpf(chest - by, 0.0, CHEST)
	hips = clampf(lerpf(hips - by, 0.0, HIPS), chest - WAIST, chest + WAIST)
	hips = clampf(hips, -BEHIND, BEHIND)
	chest = clampf(chest, hips - WAIST, hips + WAIST)
	eyes = clampf(eyes, chest - NECK, chest + NECK)
	glance = eyes - chest - was
	swung = chest - held


## And that laid over the pose `p`, once Gait has said where the feet are.
func lay_on(p: Dictionary, here: Transform3D, vel: Vector3, gait: Gait, homes: Array, full: float) -> void:
	var basis := here.basis
	var yaw := atan2(basis.z.x, basis.z.z)
	_turn_feet(gait, yaw)
	gait.keep_apart(basis * Basis(Vector3.UP, deg_to_rad(hips)), homes)
	for i: int in 2:
		p["fl" if i == 0 else "fr"] = here.affine_inverse() * gait.feet[i].at
		_heels[i] = lerpf(_heels[i], minf(HEEL, _grinds[i] * 1.2) if gait.feet[i].down else 0.0, 0.35)
		var roll := "rl" if i == 0 else "rr"
		p[roll] = maxf(float(p[roll]), _heels[i]) if _heels[i] > 0.5 else p[roll]
	if p.has("twist"):
		p["twist"] += Vector3(0, hips, chest - hips)
		p["neckr"] += Vector3(0, lerpf(chest, eyes, 0.6), 0)
		p["look"] += Vector3(0, eyes, 0)
		p["hip"] = (p["hip"] as Vector3).lerp((p["hip"] as Vector3).rotated(Vector3.UP, deg_to_rad(hips)), down)      # lying along the ground its rump is a good way behind the point it turns about
	else:
		p["hipr"] += Vector3(0, hips, 0)
		p["chestr"] += Vector3(0, chest - hips, 0)
		p["headr"] += Vector3(0, eyes - chest, 0)
	p["yl"] = float(p.get("yl", 0.0)) + feet.x
	p["yr"] = float(p.get("yr", 0.0)) + feet.y
	p["kl"] = maxf(0.0, hips - KNOCK - feet.x)      # his toes may still point in at the other foot; his knees do not knock together
	p["kr"] = minf(0.0, hips + KNOCK - feet.y)
	_lean_in(p, basis, vel, full)


## Going round on a foot that stands he goes round on the ball of it, with the heel a little up: the ball is what stays.
func _turn_feet(gait: Gait, yaw: float) -> void:
	ground = 0.0
	var wound := -1      # the foot that is furthest from where it may be
	var worst := WOUND
	for i: int in 2:
		var out := 1.0 if i == 0 else -1.0
		var foot: Gait.Foot = gait.feet[i]
		var was := feet[i]
		var now := was - by
		_grinds[i] = 0.0
		if foot.down:
			var least := hips - (HIP_IN if out > 0.0 else HIP_OUT)
			var last := hips + (HIP_OUT if out > 0.0 else HIP_IN)
			var held := clampf(now, least, last)
			if not gait.going:
				held = move_toward(held, 0.0, EASES)
			ground = maxf(ground, absf(held - now))
			if absf(held - now) > worst:
				worst = absf(held - now)
				wound = i
			_grinds[i] = absf(held - now)
			foot.at += _ball(yaw, now, out) - _ball(yaw, held, out)
			now = held
		else:
			now = lerpf(now, 0.0, SWINGS)
		feet[i] = now
	if wound >= 0 and not gait.going and gait.feet[1 - wound].down:      # rather than grind round on it he lifts it and puts it down the new way
		var foot: Gait.Foot = gait.feet[wound]
		foot.down = false
		foot.from = foot.at
		foot.aside = 0.0
		foot.air = 0.0
		foot.step = 0.0
		foot.quick = true


func _ball(yaw: float, turned: float, out: float) -> Vector3:
	return Vector3.BACK.rotated(Vector3.UP, yaw + deg_to_rad(turned + ball.y * out)) * ball.x


## Into the bend, and against what he gains or loses. The game asks for about ten times what legs can give, so the lean is squeezed: it
## grows with how hard the turn is and with how fast he goes, and never past LEAN.
func _lean_in(p: Dictionary, basis: Basis, vel: Vector3, full: float) -> void:
	_pull = _pull.lerp((vel - _vel) * 60.0, 0.5)
	_vel = vel
	var pull := basis.inverse() * _pull / G
	var side := lerpf(most.x, most.y, clampf(vel.length() / full, 0.0, 1.0))
	var want := Vector2(pull.x, pull.z)
	var much := 1.0 - exp(-want.length() * 1.1)
	want = want.normalized() * Vector2(side, HAULS * (1.0 - 0.6 * down)) * much if want.length() > 0.02 else Vector2.ZERO
	want = want.limit_length(most.y)
	lean = lean.lerp(want, 0.46 if want.length() > lean.length() else 0.10)
	dip = lerpf(dip, 0.0035 * want.length(), 0.18)
	if p.has("twist"):
		p["twist"] += Vector3(-lean.x, 0, 0)
		p["hipr"] += Vector3(lean.y * 0.75, 0, 0)
	else:
		p["hipr"] += Vector3(lean.y * 0.75, 0, -lean.x)
		p["headr"] += Vector3(-lean.y * 0.8, 0, lean.x * 0.75)
	p["chestr"] += Vector3(lean.y * 0.25, 0, 0)
	p["hip"] += Vector3(sin(deg_to_rad(lean.x)) * 0.6, -dip, sin(deg_to_rad(lean.y)) * 0.25)
