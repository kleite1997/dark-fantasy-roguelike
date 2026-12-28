extends HeroReeve
## The Hunter as he is, with arms that know where his body is. Nothing of his is replaced: the shoulder is shifted before his
## own reach, the elbow turned after his own bend, the hands moved out before his own grip.

const Room: GDScript = preload("arm_room.gd")
const APPROVED: Array[String] = ["turn", "wake"]      # the transformation is Keanu's as it is: nothing on trial touches it

## What is on trial. Each can be switched off, so that a film or a number is about one thing.
var arms_on: bool = true
var turns_on: bool = false
var ground_on: bool = false

# turning: where each part of him looks, in the world. The head knows first, the hips are told last.
var look_to: float = 0.0             # where he wants to go (yaw), before his body does
var _yaws: Vector3                   # head, chest, hips
var _lean: Vector2
var _heading: Vector3
var _sunk: float = 0.0
var _soles: Array = [Vector3.UP, Vector3.UP]

var arms_room: RefCounted = Room.new()
var plan: RefCounted      # an ArmPlan for the moves that have one
var _known: Dictionary = {}
var _from: Vector3
var _wrist: Vector3


## He is told where to go and his body arrives there in order: eyes, chest, hips, then the feet by their own steps. The game
## turns him whole (0.25 of the way a tick); this only shares that turn out among his parts and adds nothing to where he is.
func _walk(p: Dictionary) -> void:
	super(p)
	if not turns_on:
		return
	var root := global_rotation.y
	if _time <= 2:
		_yaws = Vector3(root, root, root)
		_heading = going
	_yaws.x = lerp_angle(_yaws.x, look_to, 0.60)
	_yaws.y = lerp_angle(_yaws.y, root, 0.22)
	_yaws.z = lerp_angle(_yaws.z, root, 0.13)
	var chest_by := clampf(wrapf(_yaws.y - root, -PI, PI), -0.5, 0.5)
	var hips_by := clampf(wrapf(_yaws.z - root, -PI, PI), chest_by - 0.55, chest_by + 0.55)
	hips_by = clampf(hips_by, -0.8, 0.8)
	var head_by := clampf(wrapf(_yaws.x - root, -PI, PI), chest_by - 0.95, chest_by + 0.95)
	p["hipr"] += Vector3(0, rad_to_deg(hips_by), 0)
	p["chestr"] += Vector3(0, rad_to_deg(chest_by - hips_by), 0)
	p["headr"] += Vector3(0, rad_to_deg(head_by - chest_by), 0)
	# into the bend: what a man at this pace would have to lean, squeezed, for the game asks ten times what legs can give
	var pull := global_basis.inverse() * (going - _heading) * 60.0
	_heading = _heading.lerp(going, 0.5)
	var want := Vector2(pull.x, pull.z) / 9.8
	want = want.normalized() * 13.0 * (1.0 - exp(-want.length() * 0.6)) if want.length() > 0.02 else Vector2.ZERO
	_lean = _lean.lerp(want, 0.16)
	p["hipr"] += Vector3(_lean.y * 0.7, 0, -_lean.x)
	p["headr"] += Vector3(-_lean.y * 0.5, 0, _lean.x * 0.8)
	p["hip"] += Vector3(sin(deg_to_rad(_lean.x)) * 0.5, -0.004 * _lean.length(), sin(deg_to_rad(_lean.y)) * 0.35)


## On trial only until the thread that builds the feet for the game has its own: hips low enough for the lower foot, soles on
## the slope they stand on.
func _legs(p: Dictionary) -> void:
	if not ground_on or not gait.ground.is_valid():
		super(p)
		return
	var here := global_transform
	var low := 0.0
	for one: Array in [["_l", 1.0, "fl", 0], ["_r", -1.0, "fr", 1]]:
		var foot: Gait.Foot = gait.feet[one[3]]
		var ankle := here * (p[one[2]] as Vector3) + Vector3.UP * 0.10
		var from := hips * Vector3(hip_wide * float(one[1]), -0.08, 0)
		var flat := Vector2(ankle.x - from.x, ankle.z - from.z).length()
		var most := (legs.x + legs.y) * 0.985
		if foot.down or foot.air > 0.7:
			low = minf(low, ankle.y + sqrt(maxf(0.0, most * most - flat * flat)) - from.y)
	_sunk = lerpf(_sunk, maxf(low, -0.30), 0.35)
	hips.origin.y += _sunk
	chest.origin.y += _sunk
	head.origin.y += _sunk
	_parts["hips"].global_transform = hips
	_parts["chest"].global_transform = chest
	_parts["head"].global_transform = head
	super(p)
	for i: int in 2:
		var foot: Gait.Foot = gait.feet[i]
		var id := "foot_l" if i == 0 else "foot_r"
		var at: Transform3D = _parts[id].global_transform
		var h := 0.10
		var f := foot.at if foot.down else at.origin
		var up := Vector3(gait.ground.call(f - Vector3(h, 0, 0)) - gait.ground.call(f + Vector3(h, 0, 0)), 2.0 * h, gait.ground.call(f - Vector3(0, 0, h)) - gait.ground.call(f + Vector3(0, 0, h))).normalized()
		if up.y < 0.75:      # the edge of a step is no slope
			up = Vector3.UP
		_soles[i] = (_soles[i] as Vector3).lerp(up, 0.35).normalized()
		var tip := Basis(Quaternion(Vector3.UP, _soles[i]))
		var ankle := at.origin + at.basis.y * 0.10
		_parts[id].global_transform = Transform3D(tip * at.basis, ankle - tip * at.basis.y * 0.10)
		var toes: Node3D = _parts["toes_l" if i == 0 else "toes_r"]
		toes.global_transform = _parts[id].global_transform * (at.affine_inverse() * toes.global_transform)


func _reach(s: float, to: Vector3, on: Transform3D, k: float, pole: Vector3, lift: float) -> Vector3:
	if not arms_on or _doing in APPROVED:
		return super(s, to, on, k, pole, lift)
	var side := "_l" if s > 0.0 else "_r"
	var rest := shoulders
	var x := rest * Vector3(s, 1, 1)
	_wrist = to.lerp(on.origin, k)
	var by: Vector3 = arms_room.shift(side, s, chest, x, _wrist, arms.x + arms.y) * (1.0 - clampf(lift, 0.0, 1.0))   # a move that lifts the shoulder itself has said where it is
	shoulders += by * Vector3(s, 1, 1)
	_from = chest * (Vector3(s * shoulders.x, shoulders.y, shoulders.z) + Vector3(s * 0.03, 0.10, -0.08) * lift)
	var grip := super(s, to, on, k, pole, lift)
	shoulders = rest
	return grip


func _bend(side: String, along: Vector3, pole: Vector3) -> Vector3:
	if not arms_on or _doing in APPROVED:
		return super(side, along, pole)
	var began := Time.get_ticks_usec()
	var got: Vector3 = arms_room.turn(side, _from, _wrist, arms.x, arms.y, super(side, along, pole), chest.basis, float(_known.get(side, 0.0)))
	arms_room.cost_usec += Time.get_ticks_usec() - began
	return got


func _put(p: Dictionary, move: String, t: float, floor_y: float) -> void:
	if not arms_on or move in APPROVED:
		super(p, move, t, floor_y)
		return
	var began := Time.get_ticks_usec()
	arms_room.begin(self)
	var here := global_transform
	_known = plan.at(move, t) if plan != null else {}
	arms_room.most = 0.055 if sweeping(move, t) else 0.20
	arms_room.asked("r", p["hr"])
	arms_room.asked("l", (p["hl"] as Vector3).lerp(p["hr"] + (p["way"] as Vector3).normalized() * held, p["gl"]))
	var thick: float = Room.Volumes.FAT["hand"]
	var hold: float = p["gr"]
	var points: Array = [[here * (p["hr"] as Vector3), thick]]
	if not _elbows.is_empty():      # the wrist lies a hand's breadth back from the grip, where it was a tick ago
		points.append([points[0][0] + (_parts["fist_r"] as Node3D).global_position - grip, Room.Volumes.FAT["fore"]])
	var ties: Array = []
	var most := arms.x + arms.y - 0.01
	if not _elbows.is_empty():
		ties.append([points[1][0], chest * (shoulders * Vector3(-1, 1, 1)), most])
	if hold > 0.5:      # the pole goes where this hand goes, so the pole counts too: 8 looks from the points to the end
		var way := (here.basis * (p["way"] as Vector3)).normalized()
		for i: int in 9:
			points.append([points[0][0] + way * lerpf(0.75, -0.70, i / 8.0), Room.Volumes.FAT["pole"] * hold])
		if p["gl"] > 0.5 and not _elbows.is_empty():      # and the other hand sits on that pole
			var other: Vector3 = points[0][0] + way * -minf(p.get("gap", 0.76), END - float(p.get("slip", 0.0)) - 0.05)
			points.append([other, thick])
			points.append([other + (_parts["fist_l"] as Node3D).global_position - (_parts["fist_l"] as Node3D).global_transform * PALM, Room.Volumes.FAT["fore"]])
			ties.append([points[-1][0], chest * shoulders, most])
	p["hr"] += here.basis.inverse() * (arms_room.out("r", points, here.basis * (_known.get("r", Vector3.ZERO) as Vector3), ties) as Vector3)
	var free: float = 1.0 - p["gl"]
	if free > 0.0:
		p["hl"] += here.basis.inverse() * (arms_room.out("l", [[here * (p["hl"] as Vector3), thick]], here.basis * (_known.get("l", Vector3.ZERO) as Vector3)) as Vector3) * free
	arms_room.cost_usec += Time.get_ticks_usec() - began
	super(p, move, t, floor_y)
