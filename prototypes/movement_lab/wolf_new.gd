extends ArtsWolf
## The wolf as it is, with the same room for its arms. Its shoulder blade travels further than a man's. On four legs the
## fore legs carry it and are left alone.

const Room: GDScript = preload("arm_room.gd")

const APPROVED: Array[String] = ["rise", "fold"]      # the transformation stays as it is

## A leap as an animal makes it. It folds over its hind legs with the back bent, opens from the hind feet to the hands, flies
## stretched, and comes down on its hands, which take it and pull the hind legs through under it. The blow falls on the same tick.
const LEAPT: Array = [
	{"t": 5.0, "hip": Vector3(0, 0.56, -0.34), "hipr": Vector3(58, 0, 0), "chestr": Vector3(38, 0, 0), "neckr": Vector3(74, 0, 0), "look": Vector3(12, 0, 0), "jaw": 10.0, "hr": Vector3(-0.30, 0.16, 0.34), "hl": Vector3(0.30, 0.16, 0.40), "fl": Vector3(0.26, 0, -0.30), "fr": Vector3(-0.26, 0, -0.42)},
	{"t": 8.0, "hip": Vector3(0, 0.86, 0.06), "hipr": Vector3(58, 0, 0), "chestr": Vector3(-6, 0, 0), "neckr": Vector3(60, 0, 0), "look": Vector3(4, 0, 0), "jaw": 26.0, "hr": Vector3(-0.34, 1.10, 0.98), "hl": Vector3(0.34, 1.06, 1.04), "fl": Vector3(0.20, 0.10, -0.86), "fr": Vector3(-0.22, 0.04, -0.98)},
	{"t": 12.0, "hip": Vector3(0, 0.92, 0.04), "hipr": Vector3(74, 0, 0), "chestr": Vector3(-14, 0, 0), "neckr": Vector3(66, 0, 0), "look": Vector3(12, 0, 0), "jaw": 40.0, "hr": Vector3(-0.44, 1.26, 1.22), "hl": Vector3(0.44, 1.26, 1.22), "fl": Vector3(0.22, 0.52, -0.92), "fr": Vector3(-0.24, 0.44, -1.02)},
	{"t": 17.0, "hard": true, "hip": Vector3(0, 0.96, -0.10), "hipr": Vector3(92, 0, 0), "chestr": Vector3(12, 0, 0), "neckr": Vector3(96, 0, 0), "look": Vector3(44, 0, 0), "jaw": 8.0, "hr": Vector3(-0.28, 0.30, 0.98), "hl": Vector3(0.28, 0.30, 0.98), "fl": Vector3(0.24, 0.42, -0.62), "fr": Vector3(-0.26, 0.36, -0.70)},
	{"t": 21.0, "hip": Vector3(0, 0.66, 0.0), "hipr": Vector3(66, 0, 0), "chestr": Vector3(40, 0, 0), "neckr": Vector3(94, 0, 0), "look": Vector3(40, 0, 0), "hr": Vector3(-0.30, 0.18, 0.84), "hl": Vector3(0.30, 0.18, 0.84), "fl": Vector3(0.38, 0.0, 0.26), "fr": Vector3(-0.38, 0.0, 0.10)},
	{"t": 25.0, "hip": Vector3(0, 0.80, -0.04), "hipr": Vector3(36, 0, 0), "chestr": Vector3(26, 6, 0), "neckr": Vector3(66, -10, 0), "look": Vector3(10, -14, 10), "jaw": 34.0, "hr": Vector3(-0.66, 0.62, 0.56), "hl": Vector3(0.66, 0.66, 0.56)},
	{"t": 31.0, "all": true}]

var arms_on: bool = true
var arms_room: RefCounted = _blades()

var plan: RefCounted
var _known: Dictionary = {}


static func _blades() -> RefCounted:
	var one: RefCounted = Room.new()
	one.play = Vector4(0.060, 0.070, 0.045, 0.030)
	return one


func _measure() -> void:
	super()
	moves["leap_low"] = Keyed.new(rest, LEAPT)


func _reach(side: String, s: float, to: Vector3, floor_y: float) -> void:
	super(side, s, to, floor_y)
	var free := 1.0 - (smoothstep(0.35, 1.0, prone) if _doing == "" else 0.0)
	if free <= 0.0 or not arms_on or _doing in APPROVED:
		return
	var began := Time.get_ticks_usec()
	var rest := Vector3(s * shoulders.x, shoulders.y, shoulders.z)
	var from := chest * (rest + (arms_room.shift(side, s, chest, rest, to, arms.x + arms.y) as Vector3) * free)
	var pole := global_basis * Vector3(s * 0.45, 0.05, -1.0)
	var along := (to - from).normalized()
	var way := (pole - along * pole.dot(along)).normalized()
	var got: Vector3 = arms_room.turn(side, from, to, arms.x, arms.y, way, chest.basis, float(_known.get(side, 0.0)))
	arms_room.cost_usec += Time.get_ticks_usec() - began
	var elbow := _elbow(from, to, arms.x, arms.y, way.slerp(got, free))
	var hand := elbow + (to - elbow).normalized() * arms.y
	var front := (global_basis.z - global_basis.x * s * 0.45).normalized()
	var was: Transform3D = _parts["fist" + side].global_transform
	var before := (_parts["fore" + side] as Node3D).global_basis.y
	_parts["upper" + side].global_transform = _hang(from, elbow, front)
	_parts["fore" + side].global_transform = _hang(elbow, hand, front)
	_parts["fist" + side].global_transform = Transform3D(Basis(Quaternion(before.normalized(), (elbow - hand).normalized())) * was.basis, hand)


static func cutting(move: String, t: float) -> bool:
	return FORKED.has(move) and t >= FORKED[move].x and t <= FORKED[move].y


func _put(p: Dictionary, move: String, t: float, floor_y: float) -> void:
	var began := Time.get_ticks_usec()
	_known = plan.at(move, t) if plan != null else {}
	if arms_on and move not in APPROVED and (prone < 0.35 or moves.has(move)):
		arms_room.begin(self)
		arms_room.most = 0.055 if cutting(move, t) else 0.20
		var here := global_transform
		var thick: float = Room.Volumes.FAT["hand"]
		for s: Array in [["hr", "r"], ["hl", "l"]]:
			if (p[s[0]] as Vector3).y < 0.25:      # it stands on this hand
				continue
			arms_room.asked(s[1], p[s[0]])
			var points: Array = [[here * (p[s[0]] as Vector3), thick]]
			if s[1] == "r" and armed > 0.6:
				var out: float = p.get("out", RUNS)
				var way := (here.basis * (p["aim"] as Vector3)).normalized() if FORKED.has(move) else _way
				for i: int in 9:
					points.append([points[0][0] + way * (out + lerpf(0.75, -0.70, i / 8.0)), Room.Volumes.FAT["pole"]])
			var by := here.basis.inverse() * (arms_room.out(s[1], points, here.basis * (_known.get(s[1], Vector3.ZERO) as Vector3)) as Vector3)
			p[s[0]] += by
			if s[1] == "r":      # both on the pole: they go together
				p["hl"] += by * float(p.get("both", 0.0))
	arms_room.cost_usec += Time.get_ticks_usec() - began
	super(p, move, t, floor_y)
