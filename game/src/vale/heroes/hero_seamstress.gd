class_name HeroSeamstress
extends HeroRig
## The Seamstress: she sewed the shrouds of a whole town, and in the end her own face. Two hands to work, two more that
## she made herself, on her back, to hold the thread.

const GOWN: Color = Color(0.24, 0.21, 0.25)
const LINEN: Color = Color(0.50, 0.46, 0.43)
const FACE: Color = Color(0.72, 0.68, 0.64)
const STITCH: Color = Color(0.36, 0.08, 0.10)
const BONE: Color = Color(0.74, 0.69, 0.57)
const THREAD: Color = Color(1.0, 0.13, 0.11, 0.0)

const REST: Dictionary = {
	"hip": Vector3(0, 0.90, 0.0), "hipr": Vector3(2, -10, 0), "chestr": Vector3(8, -6, 0), "headr": Vector3(6, 16, 8),
	"fl": Vector3(0.15, 0, 0.14), "fr": Vector3(-0.16, 0, -0.16), "hr": Vector3(-0.32, 1.12, 0.42), "hl": Vector3(0.24, 1.28, 0.42),
	"br": Vector3(-0.78, 1.92, -0.10), "bl": Vector3(0.80, 1.98, -0.12), "armed": 1.0, "way": Vector3(0.25, 0.55, 0.8)}

const THROW: Array = [
	{"t": 0.0, "all": true},
	{"t": 7.0, "hip": Vector3(0, 0.86, -0.10), "hipr": Vector3(-4, -40, 0), "chestr": Vector3(-14, -34, 0), "headr": Vector3(8, 66, 0), "hr": Vector3(-0.52, 1.72, -0.42), "hl": Vector3(0.22, 1.42, 0.66), "br": Vector3(-0.92, 2.10, -0.30), "bl": Vector3(0.70, 2.16, 0.16), "way": Vector3(0.1, 0.1, 1.0)},
	{"t": 11.0, "hard": true, "hip": Vector3(0, 0.80, 0.16), "hipr": Vector3(8, 26, 0), "chestr": Vector3(22, 34, 0), "headr": Vector3(-16, -44, 0), "hr": Vector3(0.02, 1.40, 0.92), "hl": Vector3(0.52, 1.10, -0.10), "br": Vector3(-0.50, 1.86, 0.50), "bl": Vector3(0.96, 1.80, -0.30), "way": Vector3(0, 0, 1),
		"fr": Vector3(-0.16, 0, 0.34), "fl": Vector3(0.18, 0, -0.28), "armed": 0.0},
	{"t": 16.0, "hr": Vector3(0.12, 1.20, 0.76), "chestr": Vector3(24, 38, 0), "armed": 0.0},
	{"t": 21.0, "hr": Vector3(-0.22, 1.40, 0.20), "armed": 0.0},
	{"t": 22.0, "armed": 1.0},
	{"t": 26.0, "all": true}]

## All four hands on the thread, then her whole back.
const HAUL: Array = [
	{"t": 0.0, "all": true},
	{"t": 10.0, "hip": Vector3(0, 0.82, 0.12), "hipr": Vector3(14, 0, 0), "chestr": Vector3(26, 0, 0), "headr": Vector3(-20, 0, 0), "hr": Vector3(-0.20, 1.20, 0.86), "hl": Vector3(0.20, 1.34, 0.86), "br": Vector3(-0.52, 1.70, 0.94), "bl": Vector3(0.52, 1.74, 0.94), "armed": 0.0},
	{"t": 22.0, "hip": Vector3(0, 0.76, 0.16), "hipr": Vector3(16, 0, 0), "chestr": Vector3(32, 0, 0), "headr": Vector3(-30, 0, 0), "hr": Vector3(-0.24, 1.12, 0.92), "hl": Vector3(0.24, 1.24, 0.92), "br": Vector3(-0.60, 1.62, 1.04), "bl": Vector3(0.60, 1.66, 1.04), "armed": 0.0,
		"fl": Vector3(0.20, 0, 0.44), "fr": Vector3(-0.22, 0, -0.36)},
	{"t": 27.0, "hard": true, "hip": Vector3(0, 0.80, -0.20), "hipr": Vector3(-14, -18, 0), "chestr": Vector3(-24, -20, 0), "headr": Vector3(4, 34, 0), "hr": Vector3(-0.50, 1.10, -0.30), "hl": Vector3(0.10, 1.10, 0.10), "br": Vector3(-1.02, 1.74, -0.40), "bl": Vector3(0.96, 2.06, -0.24), "armed": 0.0},
	{"t": 36.0, "hip": Vector3(0, 0.76, -0.26), "hipr": Vector3(-16, -24, 0), "chestr": Vector3(-28, -26, 0), "headr": Vector3(-6, 44, 0), "hr": Vector3(-0.62, 1.02, -0.46), "hl": Vector3(-0.02, 1.02, -0.04), "br": Vector3(-1.10, 1.60, -0.56), "bl": Vector3(1.04, 2.14, -0.30), "armed": 0.0},
	{"t": 42.0, "hip": Vector3(0, 0.84, -0.06), "chestr": Vector3(4, 0, 0), "headr": Vector3(12, 0, 16), "hr": Vector3(-0.70, 1.30, 0.10), "hl": Vector3(0.70, 1.30, 0.10), "br": Vector3(-1.00, 2.20, 0.00), "bl": Vector3(1.00, 2.20, 0.00), "armed": 0.0},
	{"t": 52.0, "hr": Vector3(-0.60, 1.22, 0.16), "hl": Vector3(0.60, 1.22, 0.16), "armed": 0.0},
	{"t": 60.0, "all": true}]

var hands: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]   # the two on her back, where the thread is held
var left: Vector3


func _build() -> void:
	arms = Vector2(0.40, 0.40)
	rest = REST
	moves = {"throw": Keyed.new(rest, THROW), "haul": Keyed.new(rest, HAUL)}
	_add_parts(BODY)
	_add_parts(["needle", "far_up_l", "far_up_r", "far_low_l", "far_low_r", "far_hand_l", "far_hand_r"])
	for i: int in 14:  # the gown, long enough to hide that she does not hurry
		var a := TAU * i / 14.0
		_cloth.add(7, 0.90 + 0.07 * (i % 2), 0.25, 0.20 if i % 3 else 0.06, GOWN if i % 4 else LINEN, Vector3(cos(a), 0, -sin(a)), 0.10)
	for i: int in 9:  # the veil
		var a := PI * 0.5 + PI * (i + 0.5) / 9.0
		_cloth.add(6, 0.74 + 0.14 * absf(sin(i * 1.9)), 0.15, 0.03, LINEN if i % 2 else Color(0.36, 0.33, 0.34), Vector3(cos(a), 0, -sin(a)), 0.05)
	_tones(Color(1.0, 0.94, 0.90), Color(0.95, 0.20, 0.17), Color(0.34, 0.05, 0.08))


static func needle(m: LowPoly) -> void:
	m.paint = BONE
	m.cone(Vector3(0, 0, 0), 0.026, 0.0, -0.62, 5)
	_bone(m, Vector3(0, 0, 0), Vector3(-0.035, 0.09, 0), 0.02, 0.012, 4)
	_bone(m, Vector3(0, 0, 0), Vector3(0.035, 0.09, 0), 0.02, 0.012, 4)
	_bone(m, Vector3(-0.035, 0.09, 0), Vector3(0, 0.17, 0), 0.012, 0.014, 4)
	_bone(m, Vector3(0.035, 0.09, 0), Vector3(0, 0.17, 0), 0.012, 0.014, 4)


func _shape(id: String, m: LowPoly) -> void:
	match id.trim_suffix("_l").trim_suffix("_r"):
		"hips":
			m.lift = 0.8
			m.paint = GOWN
			m.cone(Vector3(0, -0.24, 0), 0.25, 0.155, 0.34, 9, Vector3.ZERO, 0.85)
			m.paint = STITCH
			m.cone(Vector3(0, 0.08, 0), 0.165, 0.16, 0.05, 9, Vector3.ZERO, 0.88)
		"chest":
			m.lift = 1.0
			m.paint = GOWN
			_bone(m, Vector3(0, -0.02, 0), Vector3(0, 0.26, 0.01), 0.145, 0.19, 8)
			_bone(m, Vector3(0, 0.25, 0.01), Vector3(0, 0.50, 0.03), 0.20, 0.13, 8)
			m.stone(Vector3(0.27, 0.46, 0.0), Vector3(0.13, 0.12, 0.12), 0.08, 6)
			m.stone(Vector3(-0.27, 0.46, 0.0), Vector3(0.13, 0.12, 0.12), 0.08, 3)
			m.paint = LINEN  # high collar, laced shut
			m.cone(Vector3(0, 0.45, 0.04), 0.125, 0.085, 0.17, 8)
			m.paint = STITCH
			for i: int in 6:
				m.box(Vector3(0, 0.06 + i * 0.072, 0.155 + 0.028 * minf(i, 3)), Vector3(0.10, 0.018, 0.03), Vector3(0, 0, 0.5 if i % 2 else -0.5))
			m.paint = BONE  # needles kept in her own back
			for i: int in 7:
				var a := -1.05 + i * 0.35
				_bone(m, Vector3(sin(a) * 0.08, 0.34, -0.17), Vector3(sin(a) * 0.55, 0.34 + cos(a) * 0.52, -0.33), 0.018, 0.006, 4)
				m.stone(Vector3(sin(a) * 0.56, 0.34 + cos(a) * 0.53, -0.333), Vector3(0.024, 0.03, 0.024), 0.1, i)
		"head":  # a face of linen, sewn over whatever is there
			m.lift = 1.55
			m.paint = FACE
			m.stone(Vector3(0, 0.17, 0.03), Vector3(0.115, 0.165, 0.135), 0.05, 4)
			m.cone(Vector3(0, 0.10, 0.07), 0.085, 0.045, -0.09, 7)
			m.paint = LINEN
			m.stone(Vector3(0, 0.24, -0.03), Vector3(0.145, 0.15, 0.155), 0.08, 9)
			m.paint = VOID
			for x: float in [-0.05, 0.05]:
				m.box(Vector3(x, 0.185, 0.152), Vector3(0.055, 0.032, 0.02), Vector3(0, x * 4.0, -x * 4.0))
			m.paint = STITCH
			m.box(Vector3(0, 0.075, 0.148), Vector3(0.115, 0.012, 0.02))
			for i: int in 5:
				m.box(Vector3((i - 2) * 0.025, 0.075, 0.152), Vector3(0.010, 0.05, 0.02), Vector3(0, 0, 0.2 * (i % 2)))
			for x: float in [-0.05, 0.05]:
				for i: int in 3:
					m.box(Vector3(x + (i - 1) * 0.018, 0.185, 0.166), Vector3(0.008, 0.055, 0.015), Vector3(0, 0, 0.15))
			m.box(Vector3(0.03, 0.255, 0.142), Vector3(0.012, 0.11, 0.02), Vector3(-0.3, 0, 0.3))
			m.paint = THREAD  # a thread runs from each eye
			m.box(Vector3(0.055, 0.12, 0.145), Vector3(0.012, 0.11, 0.02)).box(Vector3(-0.052, 0.13, 0.146), Vector3(0.012, 0.09, 0.02))
		"thigh", "shin":
			m.lift = 0.6
			m.paint = GOWN
			_bone(m, Vector3(0, 0.03, 0), Vector3(0, -THIGH if id.begins_with("thigh") else -SHIN, 0), 0.10, 0.065)
		"foot":
			m.paint = VOID
			m.box(Vector3(0, 0.05, 0.05), Vector3(0.09, 0.08, 0.24), Vector3.ZERO, 0.02)
		"upper":
			m.lift = 1.3
			m.paint = GOWN
			_bone(m, Vector3(0, 0.05, 0), Vector3(0, -0.40, 0), 0.085, 0.065)
		"fore":
			m.lift = 1.1
			m.paint = LINEN
			_bone(m, Vector3(0, 0.03, 0), Vector3(0, -0.40, 0), 0.055, 0.04)
			m.paint = GOWN
			m.cone(Vector3(0, -0.20, 0), 0.10, 0.062, 0.22, 7)
			m.paint = STITCH
			for i: int in 3:
				m.box(Vector3(0, -0.26 - i * 0.05, 0.048), Vector3(0.05, 0.012, 0.02), Vector3(0, 0, 0.3))
		"fist":
			m.lift = 1.0
			m.paint = FACE
			m.stone(Vector3(0, -0.035, 0), Vector3(0.045, 0.055, 0.035), 0.1, 2)
			ValeFoes._claws(m, Vector3(0, -0.05, 0.0), Vector3(0, -1.0, 0.3), 0.19, 0.013)
		"needle":
			m.lift = 1.2
			needle(m)
		"far_up":  # carved from what was left over, jointed with wire
			m.lift = 1.7
			m.paint = BONE
			_bone(m, Vector3(0, 0.02, 0), Vector3(0, -0.60, 0), 0.034, 0.024, 5)
			m.stone(Vector3(0, -0.60, 0), Vector3(0.05, 0.05, 0.05), 0.12, 3)
		"far_low":
			m.lift = 1.7
			m.paint = BONE
			_bone(m, Vector3(0, 0.0, 0), Vector3(0, -0.62, 0), 0.026, 0.016, 5)
		"far_hand":
			m.lift = 1.7
			m.paint = BONE
			ValeFoes._claws(m, Vector3.ZERO, Vector3(0, -1.0, 0.25), 0.34, 0.015)


## She glides: the gown moves, the head does not.
func _walk(p: Dictionary) -> void:
	if _run < 0.02:
		return
	var k := _run
	p["hip"] += Vector3(0, -0.03 + 0.012 * absf(cos(_stride)), 0.04) * k
	p["hipr"] += Vector3(5, 4 * sin(_stride), 0) * k
	p["chestr"] += Vector3(6, -4 * sin(_stride), 0) * k
	p["headr"] += Vector3(-9, 0, 0) * k
	for s: Array in [["fl", 0.0, 0.11], ["fr", PI, -0.11]]:
		var a: float = _stride * 1.4 + s[1]
		p[s[0]] = (p[s[0]] as Vector3).lerp(Vector3(s[2], maxf(0.0, cos(a)) * 0.10, sin(a) * 0.32), k)


## The other two hands are never still.
func _idle(p: Dictionary) -> void:
	p["br"] += Vector3(0.10 * sin(_clock * 0.05), 0.12 * sin(_clock * 0.037), 0.10 * sin(_clock * 0.061))
	p["bl"] += Vector3(0.10 * sin(_clock * 0.043 + 2.0), 0.12 * sin(_clock * 0.052 + 1.0), 0.10 * sin(_clock * 0.033))
	p["headr"] += Vector3(0, 0, 9.0 * sin(_clock * 0.018))


func _put(p: Dictionary, move: String, t: float, floor_y: float) -> void:
	var here := global_transform
	var right := _arm(-1.0, here * (p["hr"] as Vector3))
	left = _arm(1.0, here * (p["hl"] as Vector3))
	for i: int in 2:
		var s := "_r" if i == 0 else "_l"
		var side := -1.0 if i == 0 else 1.0
		var root := chest * Vector3(side * 0.10, 0.40, -0.17)
		var to: Vector3 = here * (p["br" if i == 0 else "bl"] as Vector3)
		var elbow := _elbow(root, to, 0.60, 0.62, chest.basis * Vector3(side * 0.7, 0.8, -0.6))
		var hand := elbow + (to - elbow).normalized() * 0.62
		_parts["far_up" + s].global_transform = _hang(root, elbow, here.basis.z)
		_parts["far_low" + s].global_transform = _hang(elbow, hand, here.basis.z)
		_parts["far_hand" + s].global_transform = _hang(hand, hand + (hand - elbow).lerp(here.basis.z * 0.5, 0.5), here.basis.z)
		hands[i] = hand
	var way := (here.basis * (p["way"] as Vector3)).normalized()
	_parts["needle"].visible = p["armed"] >= 0.5
	_parts["needle"].global_transform = Transform3D(_hang(Vector3.ZERO, way, here.basis.x).basis, right + way * 0.16)
	var roots := _ring(hips, 14, Vector3(0, -0.06, 0), 0.20, 0.17, 0.42)
	for i: int in 9:
		var a := PI * 0.5 + PI * (i + 0.5) / 9.0
		var out := Vector3(sin(a), 0, cos(a))
		roots.append([head * Vector3(out.x * 0.135, 0.30, out.z * 0.13 - 0.02), (head.basis * out * 0.25 + Vector3.DOWN).normalized(), head.basis])
	_cloth.tick(roots, _shins() + [[hips.origin, chest * Vector3(0, 0.45, 0), 0.21]], floor_y, _wind(), _time <= 1)
	_cloth.draw(roots)
	if move == "throw" and t >= 7.0 and t <= 12.0:
		_stroke(right + way * 0.5, Vector3.UP * 0.05, right, 5)
