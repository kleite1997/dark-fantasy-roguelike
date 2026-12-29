class_name Anatomy
extends RefCounted
## The two bodies as simple volumes, and what their joints can do. A trunk part is a pile of ovals read off the shapes that are
## drawn (armour points, plates and cloth left out); a limb is a line with a thickness. Nothing here is a collider and nothing
## here moves anything: Clearance uses it to keep limbs outside, the audit to count what is inside, the debug view to show it.
## The man and the wolf have each their own; what is possible for one is not asked of the other.

const GRAZE: float = 0.02          # metres: cloth, padding and flesh give this much; deeper is a fault
const HANDS: float = 0.15          # metres of the pole beside a hand that holds it: there the arm may touch it

## [height, half width, half depth, middle in z] in the part's own space.
const HIPS: Array = [[-0.16, 0.125, 0.105, 0.0], [-0.02, 0.140, 0.112, 0.0], [0.12, 0.122, 0.098, 0.0], [0.20, 0.112, 0.090, 0.0]]
const MAN_CHEST: Array = [[-0.06, 0.122, 0.092, 0.0], [0.04, 0.112, 0.088, 0.0], [0.14, 0.122, 0.095, 0.0], [0.27, 0.158, 0.112, 0.0], [0.37, 0.180, 0.118, 0.0], [0.43, 0.172, 0.108, 0.0], [0.48, 0.110, 0.088, 0.0], [0.54, 0.062, 0.066, 0.0]]
const MAN_HEAD: Array = [[-0.02, 0.055, 0.075, 0.03], [0.10, 0.085, 0.120, 0.01], [0.20, 0.110, 0.120, 0.0], [0.28, 0.050, 0.060, 0.0]]
const WOLF_CHEST: Array = [[-0.10, 0.120, 0.100, 0.0], [0.02, 0.122, 0.104, 0.0], [0.14, 0.150, 0.124, 0.0], [0.27, 0.196, 0.150, -0.012], [0.37, 0.204, 0.150, -0.024], [0.45, 0.140, 0.124, -0.012], [0.52, 0.080, 0.086, 0.0]]
const WOLF_NECK: Array = [[-0.05, 0.120, 0.120, 0.0], [0.05, 0.112, 0.118, 0.0], [0.17, 0.094, 0.102, 0.0], [0.29, 0.078, 0.086, 0.0]]
## Its head lies along z: the same, stood on its muzzle.
const WOLF_HEAD: Array = [[-0.06, 0.070, 0.060, -0.05], [0.08, 0.095, 0.080, -0.05], [0.22, 0.070, 0.060, -0.02], [0.44, 0.040, 0.035, 0.01]]
const NOSE_UP: Basis = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))

## Half how thick a limb is where it begins and where it ends.
const FAT: Dictionary = {"upper": [0.062, 0.050], "fore": [0.050, 0.034], "hand": [0.040, 0.034], "thigh": [0.074, 0.062], "shin": [0.062, 0.046], "hock": [0.042, 0.042], "pole": [0.020, 0.020]}

## What each can do. Degrees; an elbow or a knee: how far it is open, 180 is straight. `collar`: metres a shoulder travels up,
## forward, back and inwards. The man's are what is published for people (elbow bends 145, shoulder goes back 50, wrist 75);
## no such table exists for a wolf that stands up: its own are ours, wide, so that it can be extreme and still be whole.
const MAN: Dictionary = {"elbow": Vector2(35, 178), "back": 50.0, "wrist": 75.0, "knee": Vector2(35, 179), "collar": Vector4(0.048, 0.045, 0.025, 0.018), "hand": 0.10,
	"admits": ["cut_down", "cut_back", "cut_fall", "verdict", "chain", "skewer", "drive", "die_in", "die_out", "turn", "wake", "headsmans_reap", "headsmans_return", "headsmans_sentence", "guard_piercer", "iron_verdict", "guard_block", "guard_parry", "guard_reel", "riposte", "shove",
		"predators_step", "predators_step_left", "judgement", "silent_execution", "dance_of_blades", "dance_thrust", "dance_left", "dance_right", "dance_back", "dance_end", "offensive_metamorphosis", "metamorphosis_man", "taken_back_wolf", "taken_back_man", "echo_claw", "hunters_requiem", "last_sin", "last_sin_a", "last_sin_b", "last_sin_c", "last_sin_d", "last_sin_e", "last_sin_sentence"]}
const WOLF: Dictionary = {"elbow": Vector2(28, 178), "back": 70.0, "wrist": 90.0, "knee": Vector2(35, 179), "collar": Vector4(0.060, 0.070, 0.045, 0.030), "hand": 0.19,
	"admits": ["echo_claw", "soul_devourer", "last_sin", "last_sin_a", "last_sin_b", "last_sin_c", "last_sin_d", "last_sin_e", "sin_backhand", "sin_low", "sin_slant", "sin_rise", "sin_fall", "sin_claw", "sin_rush", "sin_wheel", "sin_back", "last_sin_sentence", "claw_a", "claw_b", "leap", "maul", "wheel", "reave_a", "reave_b", "reave_c", "hew", "die", "rise", "fold", "abyssal_rise", "abyssal_fall", "abyssal_fury", "beast_crouch", "beast_strike", "beast_halt", "earthbreaker", "predators_rend", "rend_bite", "hunt_rake", "bonebreaker", "offensive_metamorphosis", "metamorphosis_man", "taken_back_wolf", "taken_back_man", "human_vestige"]}


static func of(rig: HeroRig) -> Dictionary:
	return WOLF if rig is WolfRig else MAN


## Metres from a point, in the part's own space, to the surface of the pile; below 0 inside.
static func near(q: Vector3, rows: Array) -> float:
	var y := clampf(q.y, rows[0][0], rows[-1][0])
	var i := 0
	while i < rows.size() - 2 and y > rows[i + 1][0]:
		i += 1
	var a: Array = rows[i]
	var b: Array = rows[i + 1]
	var k: float = (y - a[0]) / (b[0] - a[0])
	var w := lerpf(a[1], b[1], k)
	var d := lerpf(a[2], b[2], k)
	var x := q.x
	var z := q.z - lerpf(a[3], b[3], k)
	var r := Vector2(x / w, z / d).length()
	var side := Vector2(x, z).length() * (1.0 - 1.0 / r) if r > 0.001 else -minf(w, d)
	var over := absf(q.y - y)
	return side if over <= 0.0 else Vector2(maxf(side, 0.0), over).length()


## [name, frame, rows] of everything a limb of this body must stay out of.
static func trunk(rig: HeroRig) -> Array:
	if rig is WolfRig:
		var wolf := rig as WolfRig
		return [["chest", rig.chest, WOLF_CHEST], ["hips", rig.hips, HIPS], ["neck", wolf.throat, WOLF_NECK], ["head", wolf.level * Transform3D(NOSE_UP, Vector3.ZERO), WOLF_HEAD]]
	return [["chest", rig.chest, MAN_CHEST], ["hips", rig.hips, HIPS], ["head", rig.head, MAN_HEAD]]


## name -> [from, to] of every limb as it is drawn now.
static func limbs(rig: HeroRig) -> Dictionary:
	var out := {}
	var p := rig._parts
	var wolf := rig is WolfRig
	for s: String in ["_l", "_r"]:
		var elbow: Vector3 = (p["fore" + s] as Node3D).global_position
		var fist: Transform3D = (p["fist" + s] as Node3D).global_transform
		out["upper" + s] = [(p["upper" + s] as Node3D).global_position, elbow]
		out["fore" + s] = [elbow, fist.origin]
		out["hand" + s] = [fist.origin, fist * Vector3(0, -float(of(rig)["hand"]), 0.03 if wolf else 0.0)]
		var knee: Vector3 = (p["shin" + s] as Node3D).global_position
		var foot: Transform3D = (p["foot" + s] as Node3D).global_transform
		var ankle: Vector3 = (p["hock" + s] as Node3D).global_position if wolf else foot * Vector3(0, 0.10, 0)
		out["thigh" + s] = [(p["thigh" + s] as Node3D).global_position, knee]
		out["shin" + s] = [knee, ankle]
		if wolf:
			out["hock" + s] = [ankle, foot.origin]
	return out


## Where the pole is, its two ends, or nothing if it is not in a hand. How much of it each hand holds: [from, to].
static func pole(rig: HeroRig) -> Array:
	var at: Node3D = rig._parts.get("sword")
	if at == null or not at.is_visible_in_tree() or not holds(rig):
		return []
	return [at.global_transform * Vector3(0, -0.74, 0), at.global_transform * Vector3(0, 1.24, 0)]


## Whether it is in his hands and not on his back.
static func holds(rig: HeroRig) -> bool:
	if rig is WolfReeve:
		return (rig as WolfReeve).armed > 0.95
	return float(rig._last.get("gr", 1.0)) > 0.95


static func thick(limb: String, k: float) -> float:
	var f: Array = FAT[limb.get_slice("_", 0)]
	return lerpf(f[0], f[1], k)


## Everything that is inside something else now: [limb, in what, metres deep, where, which way is out].
## `from`: deeper than this only.
static func crossings(rig: HeroRig, from: float = GRAZE) -> Array:
	return among(limbs(rig), trunk(rig), pole(rig), from)


## The same for any set of lines, so that what lies between two ticks can be asked as well.
static func among(lines: Dictionary, parts: Array, iron: Array, from: float = GRAZE) -> Array:
	var out: Array = []
	var frames: Array = parts.map(func(one: Array) -> Transform3D: return (one[1] as Transform3D).affine_inverse())
	for limb: String in lines:
		var kind := limb.get_slice("_", 0)
		var arm := kind in ["upper", "fore", "hand"]
		for i: int in parts.size():
			var part: String = parts[i][0]
			if not arm and part == "hips" and kind == "thigh":
				continue      # it grows out of it; the knee is asked below
			# the top of an arm lies on the ribs in anybody, and a thigh on his belly
			_ask(out, limb, lines[limb], 0.45 if kind == "upper" else 0.55 if kind == "thigh" else 0.0, 1.0, part, frames[i], parts[i], from)
		if kind == "thigh":
			for i: int in parts.size():
				if parts[i][0] == "hips":
					_ask(out, limb, lines[limb], 0.8, 1.0, "hips", frames[i], parts[i], from)
	for pair: Array in _pairs(lines):
		_cross(out, pair[0], lines[pair[0]], pair[1], lines[pair[1]], pair[2], pair[3], from)
	if not iron.is_empty():
		for i: int in parts.size():
			_ask(out, "pole", iron, 0.0, 1.0, parts[i][0], frames[i], parts[i], from)
		for limb: String in lines:
			var kind := limb.get_slice("_", 0)
			if kind == "hand":
				continue
			# an arm may touch what its own hand holds, near that hand
			_cross(out, "pole", iron, limb, lines[limb], 0.0, 0.75 if kind == "fore" else 1.0, from)
	return out


static func _pairs(lines: Dictionary) -> Array:
	var out: Array = []      # [one, other, from where on the first, up to where on the second]
	for s: String in ["_l", "_r"]:
		var o := "_r" if s == "_l" else "_l"
		for limb: String in ["fore", "hand"]:
			for leg: String in ["thigh", "shin"]:
				for side: String in ["_l", "_r"]:
					out.append([limb + s, leg + side, 0.0, 1.0])
			out.append([limb + s, "upper" + o, 0.0, 1.0])
		out.append(["shin" + s, "thigh" + o, 0.0, 1.0])
	out.append(["fore_l", "fore_r", 0.0, 0.8])
	out.append(["thigh_l", "thigh_r", 0.4, 1.0])
	out.append(["shin_l", "shin_r", 0.0, 1.0])
	if lines.has("hock_l"):
		out.append_array([["hock_l", "hock_r", 0.0, 1.0], ["hock_l", "shin_r", 0.0, 1.0], ["hock_r", "shin_l", 0.0, 1.0]])
	return out


static func _ask(out: Array, limb: String, line: Array, k0: float, k1: float, part: String, back: Transform3D, shape: Array, from: float) -> void:
	var a := back * (line[0] as Vector3)
	var b := back * (line[1] as Vector3)
	var looks := 25 if limb == "pole" else 6
	var worst := from
	var at := Vector3.ZERO
	for i: int in looks:
		var k := lerpf(k0, k1, float(i) / (looks - 1))
		var q := a.lerp(b, k)
		var deep := thick(limb, k) - near(q, shape[2])
		if deep > worst:
			worst = deep
			at = q
	if worst > from:
		var h := 0.006
		var n := near(at, shape[2])
		var way := Vector3(near(at + Vector3(h, 0, 0), shape[2]) - n, near(at + Vector3(0, h, 0), shape[2]) - n, near(at + Vector3(0, 0, h), shape[2]) - n)
		var frame: Transform3D = shape[1]
		out.append([limb, part, worst, frame * at, (frame.basis * way).normalized()])


static func _cross(out: Array, one: String, a: Array, other: String, b: Array, from_a: float, to_b: float, from: float) -> void:
	var a0: Vector3 = (a[0] as Vector3).lerp(a[1], from_a)
	var b1: Vector3 = (b[0] as Vector3).lerp(b[1], to_b)
	if from_a > 0.0:      # the same part of both
		b = [(b[0] as Vector3).lerp(b[1], from_a), b[1]]
	var near_ := Geometry3D.get_closest_points_between_segments(a0, a[1], b[0], b1)
	var gap := near_[0].distance_to(near_[1])
	var long_a := maxf(0.001, a0.distance_to(a[1]))
	var long_b := maxf(0.001, (b[0] as Vector3).distance_to(b[1]))
	var deep := thick(one, a0.distance_to(near_[0]) / long_a) + thick(other, (b[0] as Vector3).distance_to(near_[1]) / long_b) - gap
	if deep > from:
		out.append([one, other, deep, (near_[0] + near_[1]) * 0.5, (near_[0] - near_[1]).normalized() if gap > 0.0001 else Vector3.UP])


## The joints that are beyond what they can do: [joint, what it does, what it may].
static func strained(rig: HeroRig) -> Array:
	var out: Array = []
	var can := of(rig)
	var on := limbs(rig)
	for s: String in ["_l", "_r"]:
		var upper: Array = on["upper" + s]
		var fore: Array = on["fore" + s]
		var hand: Array = on["hand" + s]
		var arm: Vector3 = ((upper[1] as Vector3) - upper[0]).normalized()
		var low: Vector3 = ((fore[1] as Vector3) - fore[0]).normalized()
		var open := 180.0 - rad_to_deg(arm.angle_to(low))
		if open < can["elbow"].x or open > can["elbow"].y:
			out.append(["elbow" + s, open, can["elbow"].x if open < 90.0 else can["elbow"].y])
		var behind := rad_to_deg(asin(clampf(-arm.dot(rig.chest.basis.orthonormalized().z), -1.0, 1.0)))
		if behind > can["back"]:
			out.append(["shoulder" + s, behind, can["back"]])
		var bent := rad_to_deg(low.angle_to(((hand[1] as Vector3) - hand[0]).normalized()))
		if bent > can["wrist"]:
			out.append(["wrist" + s, bent, can["wrist"]])
		var thigh: Array = on["thigh" + s]
		var shin: Array = on["shin" + s]
		var knee := 180.0 - rad_to_deg(((thigh[1] as Vector3) - thigh[0]).angle_to((shin[1] as Vector3) - shin[0]))
		if knee < can["knee"].x or knee > can["knee"].y:
			out.append(["knee" + s, knee, can["knee"].x if knee < 90.0 else can["knee"].y])
	return out
