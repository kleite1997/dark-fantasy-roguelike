class_name HeroHuntsman
extends HeroRig
## The Huntsman, the Hound by day. The same muzzle, collar and wrist irons, the same scars: he put them on himself, and
## the key hangs where the beast's hands cannot use it. He hunts what kills here at night. The tracks end at his door.

const HIDE: Color = HeroHound.HIDE
const SCAR: Color = HeroHound.SCAR
const MANE: Color = HeroHound.MANE
const STRAP: Color = HeroHound.STRAP
const COAT: Color = Color(0.25, 0.225, 0.24)
const PELT: Color = Color(0.31, 0.30, 0.335)
const PELT_PALE: Color = Color(0.50, 0.49, 0.52)
const WOOD: Color = Color(0.31, 0.255, 0.225)
const BRASS: Color = Color(0.86, 0.66, 0.30)
const EYE: Color = Color(0.95, 0.62, 0.22, 0.0)

## The spear lies through both hands. `two` 0: only the right holds it, pointing along `way`.
const REST: Dictionary = {
	"hip": Vector3(0, 0.80, 0.0), "hipr": Vector3(8, -32, 0), "chestr": Vector3(12, -12, 0), "headr": Vector3(-6, 40, 0),
	"fl": Vector3(0.16, 0, 0.36), "fr": Vector3(-0.26, 0, -0.34), "hr": Vector3(-0.30, 0.98, -0.12), "hl": Vector3(-0.12, 1.14, 0.44),
	"two": 1.0, "way": Vector3(0.1, 0.2, 1.0)}
const CALM: Dictionary = {
	"hip": Vector3(0, 0.90, 0.0), "hipr": Vector3(2, -10, 0), "chestr": Vector3(8, -6, 0), "headr": Vector3(6, 12, 0),
	"fl": Vector3(0.15, 0, 0.12), "fr": Vector3(-0.17, 0, -0.14), "hr": Vector3(-0.46, 1.16, 0.26), "hl": Vector3(0.36, 0.84, 0.10),
	"two": 0.0, "way": Vector3(-0.05, 1.0, 0.04)}

const THRUST: Array = [
	{"t": 0.0, "all": true},
	{"t": 4.0, "hip": Vector3(0, 0.76, -0.16), "hipr": Vector3(2, -52, 0), "chestr": Vector3(2, -26, 0), "headr": Vector3(2, 74, 0), "hr": Vector3(-0.32, 1.12, -0.46), "hl": Vector3(-0.16, 1.18, 0.12)},
	{"t": 7.0, "hard": true, "hip": Vector3(0, 0.66, 0.34), "hipr": Vector3(16, 8, 0), "chestr": Vector3(24, 24, 0), "headr": Vector3(-26, -26, 0), "hr": Vector3(-0.08, 1.20, 0.72), "hl": Vector3(-0.02, 1.22, 1.00), "fl": Vector3(0.16, 0, 0.84), "fr": Vector3(-0.22, 0.02, -0.46)},
	{"t": 10.0, "hr": Vector3(-0.08, 1.18, 0.66), "hl": Vector3(-0.02, 1.20, 0.96)},
	{"t": 24.0, "all": true}]
const THRUST_HIGH: Array = [
	{"t": 0.0, "all": true},
	{"t": 4.0, "hip": Vector3(0, 0.88, -0.06), "hipr": Vector3(-2, -44, 0), "chestr": Vector3(-14, -24, 0), "headr": Vector3(16, 66, 0), "hr": Vector3(-0.36, 1.86, -0.34), "hl": Vector3(-0.16, 1.76, 0.18)},
	{"t": 7.0, "hard": true, "hip": Vector3(0, 0.62, 0.36), "hipr": Vector3(20, 12, 0), "chestr": Vector3(34, 26, 0), "headr": Vector3(-36, -30, 0), "hr": Vector3(-0.08, 1.46, 0.66), "hl": Vector3(-0.02, 1.28, 0.92), "fr": Vector3(-0.18, 0, 0.74), "fl": Vector3(0.24, 0.02, -0.40)},
	{"t": 10.0, "hr": Vector3(-0.08, 1.40, 0.62), "hl": Vector3(-0.02, 1.22, 0.88)},
	{"t": 24.0, "all": true}]
const SWEEP: Array = [
	{"t": 0.0, "all": true},
	{"t": 4.0, "hip": Vector3(-0.04, 0.72, -0.04), "hipr": Vector3(6, -56, 0), "chestr": Vector3(10, -44, 0), "headr": Vector3(-4, 90, 0), "hr": Vector3(-0.16, 1.14, 0.10), "hl": Vector3(-0.60, 1.24, -0.06)},
	{"t": 6.0, "hip": Vector3(0, 0.68, 0.14), "hipr": Vector3(12, -10, 0), "chestr": Vector3(18, -6, 0), "headr": Vector3(-16, 16, 0), "hr": Vector3(-0.24, 1.08, 0.36), "hl": Vector3(-0.18, 1.12, 0.80), "fr": Vector3(-0.24, 0, 0.30)},
	{"t": 8.0, "hard": true, "hip": Vector3(0.06, 0.68, 0.18), "hipr": Vector3(12, 34, 0), "chestr": Vector3(20, 40, 0), "headr": Vector3(-12, -50, 0), "hr": Vector3(0.08, 1.06, 0.50), "hl": Vector3(0.50, 1.12, 0.38), "fr": Vector3(-0.20, 0, 0.60), "fl": Vector3(0.26, 0, -0.24)},
	{"t": 12.0, "chestr": Vector3(18, 54, 0), "hr": Vector3(0.16, 1.06, 0.40), "hl": Vector3(0.52, 1.16, 0.10)},
	{"t": 24.0, "all": true}]

const KNEEL: Dictionary = {"hip": Vector3(0, 0.52, -0.06), "hipr": Vector3(12, -34, 0), "chestr": Vector3(26, -10, 0), "headr": Vector3(-26, 42, 0), "hr": Vector3(-0.28, 0.46, -0.10), "hl": Vector3(-0.12, 0.84, 0.44), "fl": Vector3(0.18, 0, 0.50), "fr": Vector3(-0.30, 0, -0.52)}
const TALL: Dictionary = {"hip": Vector3(0, 0.92, 0.02), "hipr": Vector3(-8, -10, 0), "chestr": Vector3(-20, -6, 0), "headr": Vector3(-24, 10, 0), "hr": Vector3(-0.18, 1.34, 0.12), "hl": Vector3(0.02, 1.84, 0.30), "fl": Vector3(0.20, 0, 0.26), "fr": Vector3(-0.26, 0, -0.30)}
const LOW: Dictionary = {"hip": Vector3(0, 0.50, 0.24), "hipr": Vector3(30, 6, 0), "chestr": Vector3(46, 8, 0), "headr": Vector3(-40, -6, 0), "hr": Vector3(-0.12, 0.96, 0.40), "hl": Vector3(0.02, 0.80, 0.86), "fl": Vector3(0.22, 0, 0.72), "fr": Vector3(-0.28, 0.02, -0.42)}

var ready_k: float = 0.0             # 0 leaning on it, 1 the point is out
var armed: bool = false
var stuck: Variant = null            # world place of whoever is on the point
var snared: Variant = null           # world place the chain runs to
var firm: float = 0.0
var spear: Transform3D
var _links: MultiMesh
var _wound: MeshInstance3D           # the chain on his arm, when it is not out
var _hot: MeshInstance3D


static func _brace() -> Array:
	return [{"t": 0.0, "all": true}, KNEEL.merged({"t": 7.0, "hard": true}), KNEEL.merged({"t": 36.0, "hip": Vector3(0, 0.50, -0.06)}, true), KNEEL.merged({"t": 66.0}), {"t": 76.0, "all": true}]


static func _skewer() -> Array:
	return [KNEEL.merged({"t": 0.0}), KNEEL.merged({"t": 3.0, "hip": Vector3(0, 0.52, -0.20), "chestr": Vector3(10, -16, 0)}, true),
		KNEEL.merged({"t": 7.0, "hip": Vector3(0, 0.60, 0.06), "hr": Vector3(-0.26, 0.86, 0.08), "hl": Vector3(-0.08, 1.06, 0.52)}, true),
		TALL.merged({"t": 17.0}), TALL.merged({"t": 20.0, "chestr": Vector3(-26, -8, 0)}, true),
		LOW.merged({"t": 26.0, "hard": true}), LOW.merged({"t": 32.0, "hip": Vector3(0, 0.54, 0.20)}, true), {"t": 48.0, "all": true}]


static func _drive() -> Array:
	var into := {"hip": Vector3(0, 0.64, 0.24), "hipr": Vector3(20, -10, 0), "chestr": Vector3(28, 0, 0), "headr": Vector3(-30, 6, 0), "hr": Vector3(-0.22, 0.94, 0.20), "hl": Vector3(-0.06, 1.16, 0.66), "fl": Vector3(0.20, 0, 0.66), "fr": Vector3(-0.28, 0, -0.56)}
	return [KNEEL.merged({"t": 0.0}), KNEEL.merged({"t": 4.0, "hip": Vector3(0, 0.56, -0.22)}, true), into.merged({"t": 8.0, "hard": true}),
		into.merged({"t": 13.0, "hip": Vector3(0, 0.70, 0.02), "chestr": Vector3(6, -20, 0)}, true), into.merged({"t": 17.0, "hard": true, "hip": Vector3(0, 0.60, 0.32), "chestr": Vector3(34, 14, 10)}, true),
		into.merged({"t": 25.0, "hip": Vector3(0, 0.66, 0.06), "fl": Vector3(0.10, 0.62, 0.92), "chestr": Vector3(2, -10, 0)}, true),  # a boot against it
		{"t": 30.0, "hard": true, "hip": Vector3(0, 0.74, -0.26), "hipr": Vector3(-8, -54, 0), "chestr": Vector3(-14, -30, 0), "headr": Vector3(8, 74, 0), "hr": Vector3(-0.44, 1.24, -0.50), "hl": Vector3(-0.22, 1.36, 0.06), "fl": Vector3(0.18, 0, 0.42), "fr": Vector3(-0.30, 0, -0.60)},
		{"t": 50.0, "all": true}]


const CHAIN: Array = [
	{"t": 0.0, "all": true},
	{"t": 7.0, "hip": Vector3(0, 0.78, -0.10), "hipr": Vector3(-2, 26, 0), "chestr": Vector3(-8, 38, 0), "headr": Vector3(6, -56, 0), "hl": Vector3(0.66, 1.72, -0.40), "hr": Vector3(-0.30, 1.04, 0.24), "two": 0.0, "way": Vector3(0.0, 0.10, 1.0)},
	{"t": 11.0, "hard": true, "hip": Vector3(0, 0.70, 0.22), "hipr": Vector3(16, -30, 0), "chestr": Vector3(22, -32, 0), "headr": Vector3(-24, 56, 0), "hl": Vector3(0.10, 1.36, 0.98), "hr": Vector3(-0.42, 0.92, -0.16), "two": 0.0, "fl": Vector3(0.18, 0, 0.66)},
	{"t": 18.0, "hip": Vector3(0, 0.66, 0.10), "chestr": Vector3(18, -26, 0), "hl": Vector3(0.12, 1.26, 0.86), "two": 0.0},
	{"t": 22.0, "hard": true, "hip": Vector3(0, 0.62, -0.18), "hipr": Vector3(-6, 22, 0), "chestr": Vector3(-10, 34, 0), "headr": Vector3(2, -44, 0), "hl": Vector3(0.52, 1.10, -0.24), "hr": Vector3(-0.22, 0.98, 0.34), "two": 0.0, "way": Vector3(0.04, 0.12, 1.0)},
	{"t": 28.0, "hard": true, "hip": Vector3(0, 0.62, -0.14), "hl": Vector3(0.56, 1.02, -0.30), "hr": Vector3(-0.22, 0.98, 0.40), "two": 0.0},
	{"t": 40.0, "all": true}]


## The bones go one at a time. He is on his knees before the second.
const TURN: Array = [
	{"t": 0.0, "all": true},
	{"t": 8.0, "two": 0.0, "hip": Vector3(0, 0.74, -0.06), "hipr": Vector3(16, -8, 0), "chestr": Vector3(34, 0, 6), "headr": Vector3(24, 0, 10), "hr": Vector3(-0.14, 1.26, 0.34), "hl": Vector3(0.16, 1.30, 0.34), "fl": Vector3(0.20, 0, 0.20), "fr": Vector3(-0.22, 0, -0.16)},
	{"t": 14.0, "hard": true, "two": 0.0, "hip": Vector3(0.02, 0.44, 0.0), "hipr": Vector3(22, 0, 0), "chestr": Vector3(52, 10, 10), "headr": Vector3(34, 0, 0), "hr": Vector3(-0.38, 0.06, 0.58), "hl": Vector3(0.10, 0.84, 0.52), "fl": Vector3(0.18, 0, 0.10), "fr": Vector3(-0.20, 0.06, -0.46)},
	{"t": 20.0, "chestr": Vector3(4, 24, -14), "headr": Vector3(-34, -20, 0), "hip": Vector3(0.0, 0.50, 0.0), "hr": Vector3(-0.72, 1.02, 0.34), "hl": Vector3(0.12, 1.06, 0.40)},
	{"t": 24.0, "hard": true, "chestr": Vector3(58, -12, -8), "headr": Vector3(30, 20, 0), "hip": Vector3(0, 0.42, -0.04), "hr": Vector3(-0.44, 0.06, 0.66), "hl": Vector3(0.36, 0.06, 0.58)},
	{"t": 30.0, "chestr": Vector3(8, -26, 12), "headr": Vector3(-40, 22, 0), "hl": Vector3(0.80, 1.06, 0.30), "hr": Vector3(-0.44, 0.06, 0.64)},
	{"t": 34.0, "hard": true, "chestr": Vector3(60, 10, 8), "headr": Vector3(26, 0, -14), "hip": Vector3(0, 0.44, -0.10), "hl": Vector3(0.46, 0.06, 0.66), "hr": Vector3(-0.44, 0.06, 0.62), "fl": Vector3(0.26, 0, -0.10), "fr": Vector3(-0.26, 0, -0.40)},
	{"t": 42.0, "hard": true, "chestr": Vector3(66, 0, 0), "headr": Vector3(38, 0, 0), "hip": Vector3(0, 0.52, -0.16), "hipr": Vector3(34, 0, 0), "hl": Vector3(0.46, 0.06, 0.60), "hr": Vector3(-0.46, 0.06, 0.60), "two": 0.0},
	{"t": 50.0, "chestr": Vector3(56, 0, 0), "headr": Vector3(10, 0, 0), "two": 0.0},
	{"t": 51.0, "all": true}]
## Morning: he finds his hands again, and looks at them.
const WAKE: Array = [
	{"t": 50.0, "two": 0.0, "hip": Vector3(0, 0.36, -0.10), "hipr": Vector3(24, 0, 0), "chestr": Vector3(58, 0, 0), "headr": Vector3(28, 0, 0), "hr": Vector3(-0.32, 0.06, 0.60), "hl": Vector3(0.32, 0.06, 0.56), "fl": Vector3(0.18, 0, 0.14), "fr": Vector3(-0.20, 0.05, -0.48), "way": Vector3(-0.05, 1.0, 0.04)},
	{"t": 64.0, "chestr": Vector3(50, 0, 0), "headr": Vector3(20, 0, 8), "two": 0.0},
	{"t": 78.0, "hip": Vector3(0, 0.44, -0.06), "chestr": Vector3(22, 10, 0), "headr": Vector3(18, 10, 6), "hl": Vector3(0.14, 1.02, 0.44), "hr": Vector3(-0.44, 0.80, 0.34), "two": 0.0},
	{"t": 96.0, "chestr": Vector3(18, 10, 0), "headr": Vector3(24, 10, 6), "hl": Vector3(0.14, 1.06, 0.42), "hr": Vector3(-0.44, 0.84, 0.34), "two": 0.0},
	{"t": 120.0, "all": true}]
const BONES: Array = [["fist_r", "fore_r", "upper_r"], ["fist_l", "fore_l", "upper_l"], ["foot_l", "foot_r", "shin_l", "shin_r", "thigh_l", "thigh_r"], ["chest", "hips"]]

var fever: float = 0.0               # 0 by day, 1 when it is about to happen
var loose: bool = false              # the spear has left his hands
var _worn: Dictionary = {}           # part -> [his mesh, the beast's]
var _pop: Dictionary = {}            # part -> how much too big it still is


## The part that has just gone is the beast's from here on; `stage` 0 gives him all of his own back.
func break_out(stage: int) -> void:
	if stage == 0:
		for id: String in _worn:
			_parts[id].mesh = _worn[id][0]
		_pop.clear()
		arms = Vector2(0.40, 0.39)
		return
	for id: String in BONES[stage - 1]:
		_parts[id].mesh = _worn[id][1]
		_pop[id] = 0.45
	arms = arms.lerp(Vector2(0.46, 0.45), 0.5 if stage < 3 else 0.0)


func _build() -> void:
	arms = Vector2(0.40, 0.39)
	rest = REST
	moves = {"thrust": Keyed.new(rest, THRUST), "thrust_high": Keyed.new(rest, THRUST_HIGH), "sweep": Keyed.new(rest, SWEEP), "brace": Keyed.new(rest, _brace()),
		"skewer": Keyed.new(rest, _skewer()), "drive": Keyed.new(rest, _drive()), "chain": Keyed.new(rest, CHAIN), "turn": Keyed.new(rest, TURN), "wake": Keyed.new(rest, WAKE)}
	_add_parts(BODY)
	_add_parts(["spear"])
	var other := HeroHound.new()
	for group: Array in BONES:
		for id: String in group:
			var shape := LowPoly.new()
			other._shape(id, shape)
			_worn[id] = [_parts[id].mesh, shape.mesh()]
	other.free()
	for i: int in 12:  # the coat, open in front
		var a := TAU * (i + 0.5) / 12.0
		var behind := 0.5 - 0.5 * cos(a)
		_cloth.add(6, 0.54 + 0.24 * behind + 0.07 * (i % 3), 0.22, 0.05, COAT if i % 4 else MANE, Vector3(cos(a), 0, -sin(a)), 0.08)
	for i: int in 13:  # the pelt down his back: it was a wolf's, he says
		_cloth.add(5, 0.40 + 0.20 * absf(sin(i * 2.1)), 0.18, 0.02, [MANE, PELT, PELT_PALE][i % 3], Vector3(1, 0, 0.3 * sin(i)), 0.045)
	var m := LowPoly.new()
	m.paint = EYE
	for x: float in [-0.048, 0.048]:
		m.box(Vector3(x, 0.175, 0.150), Vector3(0.036, 0.018, 0.03), Vector3(0, 0, x * 5.0))
	_hot = _node(m.mesh())
	m = LowPoly.new()
	m.paint = IRON
	m.box(Vector3.ZERO, Vector3(0.07, 0.034, 0.12))
	_links = MultiMesh.new()
	_links.transform_format = MultiMesh.TRANSFORM_3D
	_links.mesh = m.mesh()
	_links.instance_count = 160
	var node := MultiMeshInstance3D.new()
	node.multimesh = _links
	node.material_override = _mat
	node.top_level = true
	node.custom_aabb = WIDE
	add_child(node)
	m = LowPoly.new()
	m.paint = IRON
	for i: int in 5:
		m.cone(Vector3(0, -0.10 - i * 0.052, 0), 0.098 - i * 0.004, 0.098 - i * 0.004, 0.03, 6, Vector3(0.16, 0, 0.18 * (1 if i % 2 else -1)))
	_wound = _node(m.mesh())
	_tones(Color(1.0, 0.97, 0.90), Color(0.66, 0.60, 0.55), Color(0.24, 0.20, 0.22))


func _shape(id: String, m: LowPoly) -> void:
	match id.trim_suffix("_l").trim_suffix("_r"):
		"hips":
			m.lift = 0.6
			m.paint = COAT
			m.cone(Vector3(0, -0.18, 0), 0.205, 0.165, 0.28, 8, Vector3.ZERO, 0.85)
			m.paint = STRAP
			m.cone(Vector3(0, 0.05, 0), 0.19, 0.185, 0.07, 8, Vector3.ZERO, 0.88)
			m.box(Vector3(0.19, -0.08, 0.04), Vector3(0.09, 0.15, 0.13), Vector3(0, 0, 0.1), 0.02)
			m.paint = IRON
			m.box(Vector3(0, 0.085, 0.165), Vector3(0.08, 0.07, 0.03))
		"chest":
			m.lift = 0.9
			m.paint = COAT
			_bone(m, Vector3(0, -0.02, 0), Vector3(0, 0.26, 0), 0.165, 0.225, 7)
			_bone(m, Vector3(0, 0.24, 0), Vector3(0, 0.50, 0.03), 0.24, 0.16, 7)
			m.paint = HIDE  # open at the breast, ribs already showing
			m.box(Vector3(0, 0.29, 0.205), Vector3(0.13, 0.32, 0.03), Vector3(-0.05, 0, 0))
			m.paint = SCAR
			m.box(Vector3(0.0, 0.34, 0.224), Vector3(0.025, 0.24, 0.015), Vector3(-0.05, 0, 0.5)).box(Vector3(0.03, 0.27, 0.224), Vector3(0.02, 0.18, 0.015), Vector3(-0.05, 0, 0.45))
			m.paint = STRAP
			m.box(Vector3(0, 0.24, 0.0), Vector3(0.46, 0.06, 0.46), Vector3(0, 0, 0.6))
			m.paint = PELT  # the wolf over his shoulders, forepaws knotted in front
			m.stone(Vector3(0.27, 0.46, -0.01), Vector3(0.19, 0.13, 0.20), 0.20, 6)
			m.stone(Vector3(-0.27, 0.46, -0.01), Vector3(0.19, 0.13, 0.20), 0.20, 3)
			m.stone(Vector3(0, 0.46, -0.14), Vector3(0.30, 0.16, 0.14), 0.18, 7)
			m.paint = PELT_PALE
			for x: float in [-1.0, 1.0]:
				_bone(m, Vector3(x * 0.24, 0.43, 0.13), Vector3(x * 0.07, 0.24, 0.245), 0.065, 0.045, 5)
				ValeFoes._claws(m, Vector3(x * 0.07, 0.23, 0.245), Vector3(0, -1.0, 0.1), 0.10, 0.012)
				for i: int in 3:
					m.cone(Vector3(x * (0.30 + 0.05 * i), 0.52 - 0.07 * i, -0.06 + 0.07 * i), 0.055, 0.0, 0.17, 4, Vector3(-0.5, 0, -x * (1.3 + 0.3 * i)))
			m.paint = IRON  # the same collar
			m.cone(Vector3(0, 0.51, 0.05), 0.15, 0.135, 0.10, 9, Vector3(0.25, 0, 0))
			for i: int in 6:
				var a := TAU * i / 6.0
				m.cone(Vector3(sin(a) * 0.14, 0.56, 0.06 + cos(a) * 0.14), 0.024, 0.0, 0.10, 4, Vector3(PI / 2 * cos(a), 0, -PI / 2 * sin(a)))
			m.paint = BRASS  # the key
			m.box(Vector3(0.0, 0.40, 0.250), Vector3(0.05, 0.05, 0.02)).box(Vector3(0.0, 0.33, 0.250), Vector3(0.018, 0.11, 0.02)).box(Vector3(0.022, 0.29, 0.250), Vector3(0.04, 0.03, 0.02))
		"head":  # the wolf's scalp for a hood, his own face behind iron
			m.lift = 1.25
			m.paint = HIDE
			m.stone(Vector3(0, 0.15, 0.03), Vector3(0.118, 0.155, 0.135), 0.06, 4)
			m.paint = VOID
			m.box(Vector3(0, 0.18, 0.140), Vector3(0.17, 0.05, 0.03))
			m.paint = PELT
			m.stone(Vector3(0, 0.24, -0.04), Vector3(0.165, 0.145, 0.185), 0.16, 8)
			_bone(m, Vector3(0, 0.315, 0.02), Vector3(0, 0.275, 0.225), 0.12, 0.066, 6)  # its snout, over his brow
			for x: float in [-1.0, 1.0]:
				m.cone(Vector3(x * 0.105, 0.34, -0.07), 0.065, 0.0, 0.17, 4, Vector3(-0.55, 0, -x * 0.5))
				m.stone(Vector3(x * 0.13, 0.10, -0.02), Vector3(0.05, 0.16, 0.11), 0.2, 5)
			m.paint = VOID
			for x: float in [-0.055, 0.055]:
				m.box(Vector3(x, 0.335, 0.125), Vector3(0.035, 0.02, 0.05), Vector3(0.2, 0, -x * 6.0))
			m.paint = PALE  # upper teeth
			for i: int in 4:
				m.cone(Vector3((i - 1.5) * 0.034, 0.245, 0.215 - 0.01 * absf(i - 1.5)), 0.014, 0.0, 0.065, 3, Vector3(PI, 0, 0))
			m.paint = IRON  # the muzzle, made for him before he needed it
			m.box(Vector3(0, 0.125, 0.150), Vector3(0.235, 0.032, 0.05))
			m.box(Vector3(0, 0.03, 0.245), Vector3(0.13, 0.12, 0.025))
			m.paint = EDGE
			for i: int in 5:
				var a := -1.5 + i * 0.75
				_bone(m, Vector3(sin(a) * 0.115, 0.06 + cos(a) * 0.055, 0.10), Vector3(sin(a) * 0.07, 0.03 + cos(a) * 0.055, 0.25), 0.014, 0.014, 4)
			for i: int in 5:
				m.cone(Vector3((i - 2) * 0.026, 0.045, 0.26), 0.012, 0.0, 0.055, 3, Vector3(PI * (0.9 if i % 2 else 0.1), 0, 0))
		"thigh":
			m.lift = 0.6
			m.paint = MANE
			_bone(m, Vector3(0, 0.04, 0), Vector3(0, -THIGH, 0), 0.12, 0.085)
		"shin":
			m.lift = 0.35
			m.paint = MANE
			_bone(m, Vector3(0, 0.02, 0), Vector3(0, -SHIN, 0), 0.085, 0.06)
			m.paint = STRAP
			for i: int in 3:
				m.cone(Vector3(0, -0.14 - i * 0.10, 0), 0.088 - i * 0.008, 0.083 - i * 0.008, 0.055, 6, Vector3(0.1 * (i - 1), 0, 0.12))
		"foot":
			m.paint = STRAP
			m.box(Vector3(0, 0.05, 0.06), Vector3(0.13, 0.10, 0.29), Vector3.ZERO, 0.03).box(Vector3(0, 0.12, -0.01), Vector3(0.13, 0.10, 0.15), Vector3.ZERO, 0.02)
		"upper":  # the right sleeve is gone: that is the arm that goes first
			m.lift = 1.0
			if id.ends_with("_r"):
				m.paint = HIDE
				_bone(m, Vector3(0, 0.05, 0), Vector3(0, -0.40, 0), 0.10, 0.072)
				m.paint = SCAR
				m.box(Vector3(0.0, -0.20, 0.08), Vector3(0.10, 0.03, 0.03), Vector3(0, 0, 0.4)).box(Vector3(0.0, -0.27, 0.075), Vector3(0.10, 0.03, 0.03), Vector3(0, 0, 0.3))
			else:
				m.paint = COAT
				_bone(m, Vector3(0, 0.05, 0), Vector3(0, -0.40, 0), 0.115, 0.09)
		"fore":
			m.lift = 0.8
			m.paint = HIDE if id.ends_with("_r") else COAT
			_bone(m, Vector3(0, 0.03, 0), Vector3(0, -0.39, 0), 0.082, 0.056)
			m.paint = IRON
			m.cone(Vector3(0, -0.36, 0), 0.08, 0.085, 0.10, 7)
			if id.ends_with("_r"):
				m.box(Vector3(0, -0.25, 0.09), Vector3(0.03, 0.10, 0.03))
				m.box(Vector3(0, -0.18, 0.09), Vector3(0.08, 0.03, 0.03))
		"fist":
			m.lift = 0.6
			m.paint = HIDE
			m.stone(Vector3(0, -0.04, 0.01), Vector3(0.068, 0.07, 0.072), 0.10, 2)
			for i: int in 4:
				m.box(Vector3((i - 1.5) * 0.032, -0.062, 0.058), Vector3(0.028, 0.07, 0.04), Vector3(0.3, 0, 0))
		"spear":  # held at the origin, the point down -Y
			m.lift = 0.9
			m.paint = WOOD
			_bone(m, Vector3(0, 0.62, 0), Vector3(0, -1.30, 0), 0.026, 0.030, 5)
			m.paint = STRAP
			for y: float in [0.05, -0.10, -0.48, -0.62]:
				_bone(m, Vector3(0, y, 0), Vector3(0, y - 0.10, 0), 0.036, 0.036, 5)
			m.paint = IRON
			m.cone(Vector3(0, 0.60, 0), 0.034, 0.0, 0.16, 5)
			_bone(m, Vector3(0, -1.22, 0), Vector3(0, -1.46, 0), 0.044, 0.050, 6)
			for x: float in [-1.0, 1.0]:  # the bar that keeps what is on it from climbing up to him
				_bone(m, Vector3(0, -1.36, 0), Vector3(x * 0.20, -1.42, 0), 0.026, 0.020, 4)
				_bone(m, Vector3(x * 0.20, -1.42, 0), Vector3(x * 0.235, -1.54, 0), 0.022, 0.0, 4)
			m.slab(PackedVector2Array([Vector2(-0.045, -1.44), Vector2(0.045, -1.44), Vector2(0.105, -1.60), Vector2(0.07, -1.84), Vector2(0.0, -2.06), Vector2(-0.07, -1.84), Vector2(-0.105, -1.60)]), 0.035)
			m.paint = EDGE
			m.slab(PackedVector2Array([Vector2(0.105, -1.60), Vector2(0.07, -1.84), Vector2(0.0, -2.06), Vector2(-0.07, -1.84), Vector2(-0.105, -1.60), Vector2(-0.04, -1.80), Vector2(0.0, -1.94), Vector2(0.04, -1.80)]), 0.05)


## Alone he leans on the spear. When something is hunting him the point comes down.
func _idle(p: Dictionary) -> void:
	ready_k = move_toward(ready_k, 1.0 if armed else 0.0, 0.07)
	var k := smoothstep(0.0, 1.0, ready_k)
	for key: String in CALM:
		if CALM[key] is float:
			p[key] = lerpf(CALM[key], p[key], k)
		else:
			p[key] = (CALM[key] as Vector3) + ((p[key] as Vector3) - (CALM[key] as Vector3)) * k
	if fever > 0.05:  # it is not his own breath any more
		var beat := maxf(0.0, sin(_clock * 0.13)) * maxf(0.0, sin(_clock * 0.047))
		p["chestr"] += Vector3(16.0 * beat, 7.0 * sin(_clock * 0.9) * beat, 0) * fever
		p["headr"] += Vector3(12.0 * beat, 0, 16.0 * beat) * fever
	if not armed:
		p["chestr"] += Vector3(2.4 * sin(_clock * 0.05), 0, 0)
		p["headr"] += Vector3(0, 18.0 * sin(_clock * 0.021), 0)


func _walk(p: Dictionary) -> void:
	super(p)
	if _run > 0.02:  # carried low across him, both hands on it
		p["hr"] = (p["hr"] as Vector3).lerp(Vector3(-0.36, 0.86 + 0.02 * sin(_stride * 2.0), -0.04), _run)
		p["hl"] = (p["hl"] as Vector3).lerp(Vector3(-0.02, 1.04 + 0.02 * sin(_stride * 2.0), 0.44), _run)
		p["two"] = lerpf(p["two"], 1.0, _run)


func _put(p: Dictionary, move: String, t: float, floor_y: float) -> void:
	var here := global_transform
	var two: float = clampf(p["two"], 0.0, 1.0)
	var right := _arm(-1.0, here * (p["hr"] as Vector3))
	var hold := here * (p["hl"] as Vector3)
	var one := (here.basis * (p["way"] as Vector3)).normalized()
	var way := one if two < 0.01 else one.slerp((hold - right).normalized(), two).normalized()
	if stuck != null:
		way = way.slerp(((stuck as Vector3) - right).normalized(), 0.95)
	spear = Transform3D(_hang(Vector3.ZERO, way, here.basis.x).basis, right)
	_parts["spear"].global_transform = spear
	_parts["spear"].visible = not loose
	var left := _arm(1.0, hold.lerp(right + way * maxf(0.30, (hold - right).dot(way)), two))
	_hot.global_transform = head
	_wound.global_transform = _parts["fore_l"].global_transform
	_wound.visible = snared == null
	for id: String in _pop.keys():
		_parts[id].global_transform = _parts[id].global_transform.scaled_local(Vector3.ONE * (1.0 + _pop[id]))
		_pop[id] *= 0.78
		if _pop[id] < 0.02:
			_pop.erase(id)
	_chain(left, floor_y)
	var roots := _ring(hips, 12, Vector3(0, -0.02, 0), 0.19, 0.17, 0.35)
	for i: int in 13:
		var row := i / 5
		var x := (i % 5 - 2) * 0.115
		var from := [Vector3(x, 0.52, -0.20), Vector3(x * 1.4, 0.44, -0.24), Vector3(x * 1.0, 0.34, -0.23)][row] as Vector3
		roots.append([chest * from, (chest.basis * Vector3(x * 1.6, -0.75, -0.45)).normalized(), chest.basis])
	_cloth.tick(roots, _shins() + [[hips.origin, chest * Vector3(0, 0.40, 0), 0.20]], floor_y, _wind(), _time <= 1)
	_cloth.draw(roots)
	if move.begins_with("thrust") and t >= 4.0 and t <= 8.0:
		_stroke(spear * Vector3(0, -2.05, 0), Vector3.UP * 0.07, spear * Vector3(0, -1.2, 0), 5)
	elif move == "sweep" and t >= 4.0 and t <= 9.0 or move == "skewer" and t >= 19.0 and t <= 27.0 or move == "drive" and t >= 27.0 and t <= 31.0:
		_stroke(spear * Vector3(0, -2.05, 0), Vector3.UP * 0.05 if move == "sweep" else here.basis.x * 0.06, spear * Vector3(0, -1.2, 0), 7)


func _chain(left: Vector3, floor_y: float) -> void:
	var n := 0
	if snared != null:
		var to: Vector3 = snared
		var many := mini(120, int(left.distance_to(to) / 0.105))
		var along := (to - left).normalized()
		for i: int in many:
			var at := left.lerp(to, (i + 0.5) / many)
			_links.set_instance_transform(n, Transform3D(Basis.looking_at(along).rotated(along, PI / 2 * (i % 2)), at))
			n += 1
		for i: int in 22:  # two turns round whoever it has
			var a := i * 0.62
			var at := to + Vector3(cos(a) * 0.36, 0.22 - 0.022 * i, sin(a) * 0.36)
			_links.set_instance_transform(n, Transform3D(Basis(Vector3.UP, -a).rotated(Vector3.RIGHT, 0.2), at))
			n += 1
	else:  # the end that hangs
		for i: int in 5:
			var at := left + Vector3(0.02 * sin(_time * 0.09 + i), -0.10 - 0.105 * i, 0.03 * sin(_time * 0.07 + i * 0.5))
			_links.set_instance_transform(n, Transform3D(Basis.looking_at(Vector3.DOWN, Vector3.RIGHT).rotated(Vector3.UP, PI / 2 * (i % 2)), at))
			n += 1
	_links.visible_instance_count = n
