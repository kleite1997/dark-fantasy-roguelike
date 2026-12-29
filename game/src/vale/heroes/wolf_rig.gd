class_name WolfRig
extends HeroRig
## The body the wolves are built on. A spine in three pieces, a neck and a head that keeps level whatever the back does, a jaw,
## hind legs with a hock, and Gait under all of it: on four legs (`four`) or up on two with the arms free.
## The trunk's own y runs along the spine towards the head, its -z is the back.

const TRUNK: Array[String] = ["hips", "chest", "neck", "head", "jaw", "thigh_l", "thigh_r", "shin_l", "shin_r", "hock_l", "hock_r", "foot_l", "foot_r", "upper_l", "upper_r", "fore_l", "fore_r", "fist_l", "fist_r"]
## twist is about the axes of the world, whether it stands or lies along the ground: x tips all of it to its right, y turns the pelvis, z the chest on it.
## hipr turns the pelvis, chestr bends the spine on it. neckr and look are measured from the world, not from the back.
const BASE: Dictionary = {"hip": Vector3(0, 1.2, -0.4), "hipr": Vector3(86, 0, 0), "chestr": Vector3(-4, 0, 0), "neckr": Vector3(48, 0, 0), "look": Vector3(6, 0, 0), "jaw": 6.0,
	"hl": Vector3(0.17, 0, 0.52), "hr": Vector3(-0.17, 0, 0.44), "fl": Vector3(0.17, 0, -0.62), "fr": Vector3(-0.17, 0, -0.50), "rhl": 0.0, "rhr": 0.0, "rl": 0.0, "rr": 0.0, "heat": 1.7, "twist": Vector3.ZERO}

var four: bool = true
var stand: Dictionary = {}
var going: Vector3
var heat: float = 0.0               # how hot the hunt is, 0 to 1
var gait: Gait
var spine: float = 0.24             # pelvis to the root of the chest
var neck_long: float = 0.36
var skull: float = 1.0              # how big the head is made
var pastern: float = 0.17           # wrist to the ground
var hock: float = 0.30              # hock to the ground
var hock_lean: float = 24.0         # degrees back
var tone: Dictionary = {}
var claws_at: float = 0.27             # how far before the middle of the foot its claws end
var splay: float = 0.12             # how far out the knees point
var belly: float = 0.0              # 1: its knees point the way its belly does, wherever that is; stretched out behind it a leg would bend them up otherwise
var tuck: float = 0.0               # how far the hocks close in the air: 1 on four legs
var drapes: Array = []
var bare: bool = false              # somebody else puts the cloth on it this tick (BodyChange)
var throat: Transform3D
var steady: float = 0.0            # how far the neck takes up what the body does, so that the head does not bob
var _calm: Vector3                 # where the head has been on the whole, in its own space
var level: Transform3D              # where the head is and how it looks
var _glow: OmniLight3D
var _spring: Vector2
var _last: Dictionary = {}
var _before: Dictionary = {}
var passage := Passage.new()
var _doing: String = ""
var _doing_t: float = 0.0          # how far into it he was shown last
var _faced: Basis                   # how he was turned a tick ago


func _measure() -> void:
	pass


func _cloak() -> void:
	pass


func _build() -> void:
	_mat.shader = preload("res://assets/shaders/vale_plate.gdshader")
	_measure()
	footing.long = claws_at
	footing.bends = 36.0
	rest = BASE.merged(stand, true)
	if four:
		gait = Gait.new([0.0, 0.5, 0.25, 0.75])
		gait.length = Vector2(1.7, 0.36)
		gait.share = Vector2(0.62, 0.27)
		gait.lift = Vector2(0.13, 0.24)
		gait.reach = 0.78
		gait.near = 0.78
	else:
		gait = Gait.new([0.0, 0.5])
		gait.lift = Vector2(0.14, 0.32)
	_add_parts(TRUNK)
	_glow = OmniLight3D.new()
	_glow.light_color = Color(tone["light"], 1.0)
	_glow.omni_range = 3.0
	_glow.top_level = true
	add_child(_glow)
	_cloak()


func _drape(sheet: Drape, pins: Callable, cores: Callable) -> void:
	add_child(sheet)
	drapes.append([sheet, pins, cores])


## Turns LowPoly so that what is built upwards runs forwards, its front on top: for skulls and snouts.
static func _forwards(m: LowPoly, at: Vector3 = Vector3.ZERO, pitch: float = 0.0) -> void:
	m.at = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(pitch)) * Basis(Vector3.LEFT, Vector3.BACK, Vector3.UP), at)


## From which tick of a move its blow counts: until then he has time to come into it.
func strikes(move: String) -> float:
	return float((ArtPoses.STROKES[StringName(move)] as Vector2i).x) if ArtPoses.STROKES.has(StringName(move)) else 0.0


func _blow_of(move: String) -> float:
	return strikes(move)


func tick(move: String, t: float, speed: float, floor_y: float) -> void:
	_time += 1
	_clock += 1
	if going == Vector3.ZERO and speed > 0.0:
		going = global_basis.z * speed
	var playing := moves.has(move)
	var p := rest.duplicate()
	var anew := playing and (move != _doing or t < _doing_t - 2.0)   # the same one again is begun like any other
	if anew:
		_take_up(move, t, _doing, _last, _blow_of(move))
	if playing:
		p.merge((moves[move] as Keyed).at(t), true)
	var feet := _walks_on()
	if playing or dashing > 0.0:
		if not _last.is_empty():
			gait.set_down(feet.map(func(f: String) -> Vector3: return global_transform * (_last[f] as Vector3)), global_position.y)
		_run = 0.0
		if not playing:
			_dodge(p, dashing)
	else:
		_idle(p)
		_walk(p)
	var doing := move if playing else "dash" if dashing > 0.0 else _between()
	var spun := global_basis.inverse() * _faced
	_faced = global_basis
	if (doing != _doing or anew or playing and t <= 1.0 and not passage.busy()) and not _last.is_empty():
		for foot: String in Passage.FEET:   # they stand on the ground: he has turned over them since. Hands go with him, a dodge lifts them at once
			_last[foot] = spun * (_last[foot] as Vector3)
		passage.begin(_last, _before, p, (moves[move] as Keyed).at(t + 1.0) if playing else p, clampf(strikes(move) - t - 5.0, 5.0, 9.0) if playing else _takes(doing), playing and (moves[move] as Keyed).taken_up())
		if not playing and dashing <= 0.0:
			passage.leave(_stands_by_itself(doing))
	elif passage.busy() and (playing or dashing > 0.0):
		passage.turned(spun, Passage.FEET)
	_doing = doing
	_doing_t = t if playing else 0.0
	passage.tick(p)
	_before = _last
	_last = p.duplicate()
	going = Vector3.ZERO
	if struck > 0.0:
		p["hip"] += Vector3(0, -0.12, -0.14) * struck
		p["chestr"] += Vector3(-14, 18, 10) * struck
		p["look"] += Vector3(-24, -26, 14) * struck
	if room != null:
		room.fit(self, p)
		_yield_pole(p, move if playing else "", t)
	_settle(p)
	var here := global_transform
	hips = pelvis(p)
	chest = breast(p, hips)
	var roll := asin(clampf((here.basis.inverse() * chest.basis.x).y, -1.0, 1.0))
	throat = Transform3D(here.basis * _turn(p["neckr"]) * Basis(Vector3.UP, 0.0), chest * neck)
	var held := here.affine_inverse() * (throat * Vector3(0, neck_long, 0))
	_calm = held if _time <= 1 else held + (_calm - held).limit_length(0.35) * 0.97      # further than that the neck does not reach, and it comes along
	if steady > 0.0:   # the neck gives way instead, and the head stays where it was
		var towards := (here * _calm - throat.origin).normalized()
		throat.basis = Basis(Quaternion.IDENTITY.slerp(Quaternion(throat.basis.y.normalized(), towards), steady)) * throat.basis
	level = Transform3D(here.basis * Basis(Vector3.BACK, roll * 0.35) * _turn(p["look"]), throat * Vector3(0, neck_long, 0))
	head = level
	_parts["hips"].global_transform = hips
	_parts["chest"].global_transform = chest
	_parts["neck"].global_transform = throat
	level = level.scaled_local(Vector3.ONE * skull)
	_parts["head"].global_transform = level
	_parts["jaw"].global_transform = level * Transform3D(_turn(Vector3(p["jaw"], 0, 0)), _hinge())
	_legs(p)
	_put(p, move, t, floor_y)
	if not bare and hangs:
		dress(floor_y)


## What it does when it is in no move: "" when it walks.
func _between() -> String:
	return ""


func _takes(_now: String) -> float:
	return 12.0


## Limbs that are put where they belong without any blending.
func _stands_by_itself(_now: String) -> Array:
	return []


## Onto the ground that is there. Whoever moves it has put it at the height of the rules before each tick.
func _settle(p: Dictionary) -> void:
	global_position.y = footing.settle(global_transform, p, ["fl", "fr"], _on_hands(), (legs.x + legs.y) * 0.90 + hock * 0.9, Vector3(hip_wide, -0.04, 0.02), 0.0, [7.0 + float(p.get("yl", 0.0)), -7.0 + float(p.get("yr", 0.0))], _flat_out())


## Which hands are on the ground, and how firmly.
func _on_hands() -> Dictionary:
	return {"hl": 1.0, "hr": 1.0} if four else {}


## 1 when it goes on all four.
func _flat_out() -> float:
	return 1.0 if four else 0.0


func trunk(p: Dictionary) -> Array:
	var hip := pelvis(p)
	var ribs := breast(p, hip)
	var nape := ribs * neck + global_basis * _turn(p["neckr"]) * Vector3(0, neck_long, 0)
	var snout := nape + global_basis * _turn(p["look"]) * Vector3(0, 0.02, 0.46) * skull
	return _knees(p, hip, 0.09) + [[hip.origin, 0.20], [ribs * Vector3(shoulders.x, shoulders.y, 0), 0.13], [ribs * Vector3(-shoulders.x, shoulders.y, 0), 0.13], [nape, 0.15], [snout, 0.10]]


func pelvis(p: Dictionary) -> Transform3D:
	var twist: Vector3 = p["twist"]
	return global_transform * Transform3D(_turn(Vector3(0, twist.y, 0)) * _turn(Vector3(0, 0, twist.x)) * _turn(p["hipr"]), p["hip"])


func breast(p: Dictionary, hip: Transform3D) -> Transform3D:
	var out := hip * Transform3D(_turn(p["chestr"]), Vector3(0, spine, 0))
	out.basis = Basis(global_basis.y.normalized(), deg_to_rad((p["twist"] as Vector3).z)) * out.basis
	return out


func _walks_on() -> Array:
	return ["fl", "fr", "hl", "hr"] if four else ["fl", "fr"]


## Cloth, chains and tail: whatever follows once the limbs are where they are.
func dress(floor_y: float) -> void:
	for d: Array in drapes:
		(d[0] as Drape).tick((d[1] as Callable).call(), (d[2] as Callable).call(), floor_y, _wind(), _time <= 1)


## What hangs from it and is not a part or a cloth.
func extras() -> Array:
	return []


## Where the jaw turns, from the root of the head.
func _hinge() -> Vector3:
	return Vector3(0, -0.02, 0.03)


func _idle(p: Dictionary) -> void:
	var b := sin(_clock * 0.05)
	p["chestr"] += Vector3(1.6 * b, 0, 0)
	p["hip"] += Vector3(0.012 * sin(_clock * 0.021), 0.008 * b, 0)
	p["neckr"] += Vector3(-1.5 * b, 4.0 * sin(_clock * 0.017), 0) * (1.0 - steady)
	p["look"] += Vector3(1.5 * sin(_clock * 0.05 - 0.8), 9.0 * sin(_clock * 0.017), 0) * (1.0 - steady)
	p["jaw"] += 3.0 * maxf(0.0, b)


func _walk(p: Dictionary) -> void:
	var here := global_transform
	var back := here.affine_inverse()
	var speed := Vector3(going.x, 0, going.z).length()
	var run := gait.running(speed)
	if four:  # from a walk, one foot after the other, to a gallop: both hind feet, then both fore feet
		gait.beats = [lerpf(0.0, 0.10, run), lerpf(0.5, 1.0, run), lerpf(0.25, 0.60, run), lerpf(0.75, 0.48, run)]
	var names: Array = ["fl", "fr", "hl", "hr"] if four else ["fl", "fr"]
	gait.tick(here, going, names.map(func(f: String) -> Vector3: return p[f]), _time <= 1)
	for i: int in names.size():
		p[names[i]] = back * gait.feet[i].at
		p[["rl", "rr", "rhl", "rhr"][i]] = gait.feet[i].roll
	if gait.landed > 0.99:
		_spring.y -= lerpf(0.003, 0.010, run)
	_spring.y += -_spring.x * 0.045 - _spring.y * 0.16
	_spring.x += _spring.y
	_run = smoothstep(0.3, 1.8, speed)
	if four:
		_on_four(p, _run, run)
	else:
		_on_two(p, _run, run)


## The back opens as the hind legs push and closes as they come through under him; the head hardly moves.
func _on_four(p: Dictionary, k: float, run: float) -> void:
	var open := cos((gait.phase - 0.36) * TAU)
	var rock := cos((gait.phase - 0.20) * TAU)
	var a := gait.phase * TAU
	p["hip"] += Vector3(0.03 * sin(a) * (1.0 - run), _spring.x + run * (0.075 * sin((gait.phase - 0.10) * TAU) - 0.10), 0.06 * run * open) * k
	p["hipr"] += Vector3(run * (-9.0 + 11.0 * open - 7.0 * rock), (1.0 - run) * 5.0 * cos(a), (1.0 - run) * 4.0 * sin(a)) * k
	p["chestr"] += Vector3(run * (15.0 - 17.0 * open), -(1.0 - run) * 7.0 * cos(a), -(1.0 - run) * 4.0 * sin(a)) * k
	p["neckr"] = (p["neckr"] as Vector3).lerp(Vector3(lerpf(58.0, 74.0, run) + 6.0 * run * open, 0, 0), k)
	p["look"] = (p["look"] as Vector3).lerp(Vector3(lerpf(8.0, 5.0, run) - 4.0 * run * rock, 0, 0), k)
	p["jaw"] += (10.0 + 6.0 * open) * run * k


func _on_two(p: Dictionary, k: float, run: float) -> void:
	var a := gait.phase * TAU
	var mid := a - PI * gait.duty
	var drive := -cos(2.0 * mid)
	p["hip"] += Vector3(lerpf(0.06, 0.03, run) * cos(mid), _spring.x + lerpf(-0.02, 0.06, run) * drive - 0.10 * run, 0) * k
	p["hipr"] += Vector3(16.0 * run + 3.0 * drive, -lerpf(9.0, 15.0, run) * cos(a), 5.0 * cos(mid)) * k
	p["chestr"] += Vector3(6.0 * run - 80.0 * _spring.x, lerpf(16.0, 28.0, run) * cos(a), -6.0 * cos(mid)) * k
	p["neckr"] += Vector3(10.0 * run, 0, 0) * k
	p["look"] += Vector3(60.0 * _spring.x, 0, 0) * k
	p["jaw"] += 10.0 * run * k
	for side: Array in [["hl", 1.0], ["hr", -1.0]]:
		var swing: float = -side[1] * cos(a - 0.4)
		p[side[0]] += Vector3(0, 0.10 * absf(swing) * run + 0.10 * run, lerpf(0.24, 0.46, run) * swing - 0.10 * run) * k


func _dodge(p: Dictionary, k: float) -> void:
	var deep := sin(minf(1.0, k * 1.4) * PI * 0.5) * (1.0 - smoothstep(0.7, 1.0, k))
	p["hip"] += Vector3(0, -0.34, 0.10) * deep
	p["chestr"] += Vector3(10, 0, 0) * deep
	p["fl"] += Vector3(0.06, 0.04, 0.30) * deep
	p["fr"] += Vector3(-0.06, 0.08, -0.24) * deep
	p["hl"] += Vector3(0.05, 0.0 if four else -0.2, 0.34) * deep
	p["hr"] += Vector3(-0.05, 0.0 if four else -0.2, 0.18) * deep


func _legs(p: Dictionary) -> void:
	var here := global_transform
	for s: Array in [["_l", 1.0, "fl", "rl"], ["_r", -1.0, "fr", "rr"]]:
		var from := hips * Vector3(s[1] * hip_wide, -0.04, 0.02)
		var sole := here * (p[s[2]] as Vector3)
		if absf((p["twist"] as Vector3).y) > 2.0:      # turning, a paw may go by right under the hip: it is carried lower there, for folded up altogether the leg could only jump past
			var under := 1.0 - smoothstep(0.10, 0.45, Vector2(from.x - sole.x, from.z - sole.z).length())
			sole.y -= clampf(hock + 0.42 - from.y + sole.y, 0.0, maxf(0.0, (p[s[2]] as Vector3).y)) * under * smoothstep(2.0, 8.0, absf((p["twist"] as Vector3).y))
		var turned := footing.tilt(s[2]) * here.basis * _turn(Vector3(0, s[1] * 7.0 + float(p.get("y" + s[0][1], 0.0)), 0))
		var foot: Gait.Foot = gait.feet[0 if s[1] > 0.0 else 1]
		var tilt: float = minf(0.0, p[s[3]]) + maxf(0.0, p[s[3]]) * lerpf(0.10, 0.90, smoothstep(0.0, 0.45, foot.air if not foot.down else 0.0))
		var tip := Vector3(0, 0, claws_at)   # the points of its toes stay where they are; the rest of the foot turns up over them
		if tilt > 0.0:
			sole += (turned * tip - turned * _turn(Vector3(tilt, 0, 0)) * tip) * (1.0 - smoothstep(0.25, 0.60, foot.air))
		var heel := turned * _turn(Vector3(p[s[3]] * 0.8, 0, 0))   # it already stands on its toes; the hock rolls forward over them
		var fold := 18.0 * sin(PI * gait.feet[0 if s[1] > 0.0 else 1].air) * tuck   # carried forward, the hock closes and stays under the hip
		var ankle := sole + heel * _turn(Vector3(float(p.get("hock", 0.0)) - hock_lean - fold, 0, 0)) * Vector3(0, hock, 0)
		var gives := smoothstep(0.55, 1.0, foot.spent) if foot.down else 1.0 - smoothstep(0.30, 0.80, foot.air)
		var most := (legs.x + legs.y) * lerpf(0.985, 0.935, gives)   # pushing off, the knee never locks: it could only snap out of that
		var least := sqrt(legs.x * legs.x + legs.y * legs.y - 2.0 * legs.x * legs.y * cos(deg_to_rad(42.0)))
		if from.distance_to(ankle) < least:   # nor does it fold up altogether: the hock opens instead
			for i: int in 6:
				ankle = sole + (from + (ankle - from).normalized() * least - sole).normalized() * hock
		if from.distance_to(ankle) > most:   # the hock gives first; what it cannot give, the foot comes along for
			for i: int in 6:
				ankle = sole + (from + (ankle - from).limit_length(most) - sole).normalized() * hock
			ankle = from + (ankle - from).limit_length(most)
			sole = ankle + (sole - ankle).normalized() * hock
		var bends := turned * _turn(Vector3(0, float(p.get("k" + s[0][1], 0.0)), 0)) * Vector3(s[1] * splay, 0.25, 1.0)
		bends = bends.lerp(hips.basis * Vector3(s[1] * splay, 1.0, 0.4), belly)
		var knee := _elbow(from, ankle, legs.x, legs.y, bends)
		var axis := bends.cross(ankle - from).normalized()
		_parts["thigh" + s[0]].global_transform = _hinged(from, knee, axis)
		_parts["shin" + s[0]].global_transform = _hinged(knee, ankle, axis)
		_parts["hock" + s[0]].global_transform = _hinged(ankle, sole + heel.y * 0.04, turned.x)
		_parts["foot" + s[0]].global_transform = Transform3D(turned * _turn(Vector3(tilt, 0, 0)), sole)


func _put(p: Dictionary, _move: String, _t: float, floor_y: float) -> void:
	_mat.set_shader_parameter("heat", p["heat"] * (1.0 + 0.5 * heat + 0.10 * sin(_clock * 0.11)))
	_glow.global_position = level * Vector3(0, 0.10, 0.45)
	_glow.light_energy = 0.35 + 0.5 * heat
	for s: Array in [["_l", 1.0, "hl", "rhl"], ["_r", -1.0, "hr", "rhr"]]:
		if four:
			_foreleg(s[0], s[1], global_transform * (p[s[2]] as Vector3), p[s[3]])
		else:
			_reach(s[0], s[1], global_transform * (p[s[2]] as Vector3), floor_y)


func _foreleg(side: String, s: float, sole: Vector3, roll: float) -> void:
	var here := global_transform
	var from := chest * Vector3(s * shoulders.x, shoulders.y, shoulders.z)
	var turned := here.basis * _turn(Vector3(0, s * 5.0, 0))
	var pad := turned * _turn(Vector3(roll, 0, 0))
	var wrist := sole + pad * Vector3(0, pastern, -0.045)
	var most := arms.x + arms.y - 0.004
	if from.distance_to(wrist) > most:
		wrist = from + (wrist - from).normalized() * most
	var elbow := _elbow(from, wrist, arms.x, arms.y, turned * Vector3(s * 0.16, -0.2, -1.0))
	_parts["upper" + side].global_transform = _hang(from, elbow, turned.z)
	_parts["fore" + side].global_transform = _hang(elbow, wrist, turned.z)
	_parts["fist" + side].global_transform = _hang(wrist, sole, pad.z)


func _reach(side: String, s: float, to: Vector3, _floor_y: float) -> void:
	var from := chest * Vector3(s * shoulders.x, shoulders.y, shoulders.z)
	var elbow := _elbow(from, to, arms.x, arms.y, global_basis * Vector3(s * 0.75, 0.05, -0.8))
	var hand := elbow + (to - elbow).normalized() * arms.y
	var front := (global_basis.z - global_basis.x * s * 0.5).normalized()
	_parts["upper" + side].global_transform = _hang(from, elbow, front)
	_parts["fore" + side].global_transform = _hang(elbow, hand, front)
	_parts["fist" + side].global_transform = _hang(hand, hand + (hand - elbow).lerp(global_basis.z * 0.2 + Vector3.DOWN * 0.3, 0.5), front)


func _leg_cores(fat: float) -> Array:
	var out: Array = []
	for s: String in ["_l", "_r"]:
		out.append([_parts["thigh" + s].global_position, _parts["shin" + s].global_position, fat])
		out.append([_parts["shin" + s].global_position, _parts["hock" + s].global_position, fat * 0.8])
	return out


# --- what every wolf is made of ------------------------------------------------------------------------

func _fangs(m: LowPoly, rows: Array, up: bool) -> void:  # rows: [half width, height, along, length]
	m.paint = tone["bone"]
	for r: Array in rows:
		for x: float in [-1.0, 1.0]:
			_bone(m, Vector3(x * r[0], r[1], r[2]), Vector3(x * r[0] * 0.94, r[1] + (r[3] if up else -r[3]), r[2] + r[3] * 0.18), 0.0085 + r[3] * 0.07, 0.0, 4)


func _pad(m: LowPoly, size: float, claw: float) -> void:
	m.paint = tone["pelt"] * 1.15
	m.box(Vector3(0, 0.035, 0.0) * size, Vector3(0.105, 0.070, 0.13) * size, Vector3.ZERO, 0.02)
	for i: int in 4:
		var x := (i - 1.5) * 0.034
		var z := 0.085 - 0.018 * absf(i - 1.5)
		m.paint = tone["pelt"] * (1.15 if i % 2 else 1.35)
		_bone(m, Vector3(x, 0.040, z - 0.05) * size, Vector3(x * 1.15, 0.026, z + 0.022) * size, 0.024 * size, 0.019 * size, 5)
		m.paint = tone["bone"] * 0.72
		_bone(m, Vector3(x * 1.15, 0.030, z + 0.022) * size, Vector3(x * 1.3, 0.004, (z + 0.03) * size + claw) / Vector3(1, 1, 1), 0.012 * size, 0.0, 4)
