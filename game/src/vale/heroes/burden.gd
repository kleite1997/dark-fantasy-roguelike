class_name Burden
extends RefCounted
## What a blow leaves in a body once its pose is over: the trunk that goes on a little when the arms have stopped, the shoulders that
## are drawn after the hands, and the breath it cost. It lies over whatever pose there is and never moves a hand, a foot or the head's
## gaze: those are where the pose has put them.

var gives: float = 0.35           # how much of a jerk of the trunk stays behind in it
var most: float = 5.0             # degrees
var costs: float = 0.004          # breath a tick of fighting takes
var rests: float = 0.0055         # and a tick of peace gives back
var heaves: Vector3 = Vector3(5.0, 0.016, 0.012)      # out of breath: degrees his chest opens, metres his shoulders and his hips rise with it
var slumps: Vector3 = Vector3.ZERO                    # degrees his chest hangs, forwards, round and to the side, when he has none left
var drawn: float = 0.030          # metres a shoulder can be pulled along by its hand

var spent: float = 0.0            # 0 rested, 1 out of breath
var still: float = 0.0            # 1 when he stands and does nothing: only then the breath is seen
var air: float = 0.0              # -1 all out, 1 all in
var shrug: float = 0.0            # metres his shoulders are up for it
var _lets: float = 1.0
var _phase: float = 0.0
var over: Vector3                 # degrees his chest is past where the pose has it
var _by: Vector3
var _was: Variant = null
var _went: Vector3
var _pull: Dictionary = {}        # side -> [where the hand was in the chest's space, how far the shoulder follows]


## Once a tick, over the finished pose. `fights`: he is in a blow. `calm`: 1 where nothing else moves his trunk.
## `free`: false until the blow has landed. To there every hand's breadth is planned (Clearance) and nothing may be added to it.
func lay_on(p: Dictionary, fights: bool, free: bool, calm: float, keeps: Array) -> void:
	_lets = move_toward(_lets, 1.0 if free else 0.0, 0.12 if free else 0.34)
	var trunk: Vector3 = p["chestr"]
	if _was == null:
		_was = trunk
	var went := trunk - (_was as Vector3)
	_was = trunk
	var jerk := (went - _went).limit_length(9.0) if (went - _went).dot(_went) < 0.0 else Vector3.ZERO      # only what is stopped goes on: to set out late would leave the arms where the chest still is
	_went = went
	_by += -jerk * gives * 0.30 - over * 0.10 - _by * 0.30
	over = (over + _by).limit_length(most * _lets)
	p["chestr"] = trunk + over
	spent = clampf(spent + (costs if fights else -rests * (0.35 + 0.65 * spent)), 0.0, 1.0)
	still = move_toward(still, 0.0 if fights else calm, 0.12 if fights else 0.035)
	_phase = fposmod(_phase + lerpf(1.0 / 105.0, 1.0 / 38.0, sqrt(spent)), 1.0)
	air = sin(PI * _phase / 0.42 - PI * 0.5) if _phase < 0.42 else cos(PI * (_phase - 0.42) / 0.58)      # in quickly, out longer
	var much := smoothstep(0.08, 0.85, spent) * still
	var chest := Vector3(-heaves.x * air, 0, 0) * much + slumps * much
	shrug = heaves.y * (air + 0.4) * much
	p["hip"] += Vector3(0, heaves.z * air, 0) * much
	p["chestr"] += chest
	for one: Array in keeps:      # what is above it gives it back, so that he goes on looking where he looked
		p[one[0]] += Vector3(-chest.x - over.x * 0.6, -chest.y, -chest.z) * float(one[1])


## Where a shoulder is drawn to by its hand, in the chest's space.
func girdle(side: String, hand: Vector3) -> Vector3:
	var one: Array = _pull.get(side, [hand, Vector3.ZERO])
	var to := ((hand - (one[0] as Vector3)) * 0.35).limit_length(drawn)
	_pull[side] = [hand, (one[1] as Vector3).lerp(to, 0.30)]
	return (_pull[side][1] as Vector3) * _lets + Vector3.UP * shrug
