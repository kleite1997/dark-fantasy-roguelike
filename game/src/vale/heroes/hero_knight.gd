class_name HeroKnight
extends HeroRig
## The man the Hound is by day: a knight who had his own sword chained to his wrist, so that he would always know which hand did it.
## Long legs, small head, everything he wears hanging in strips. The left arm is the one that goes first; it already has.

const LEATHER: Color = Color(0.16, 0.115, 0.10)
const BRASS: Color = Color(0.58, 0.42, 0.20)
const FLESH: Color = Color(0.315, 0.285, 0.305)      # of the arm that is not his
const FUR: Color = Color(0.20, 0.18, 0.21)
const COAL: Color = Color(1.0, 0.22, 0.05, 0.0)
## Three ways he could look. a: burnt from inside. b: blind, nailed shut. c: a hood with nothing in it.
const LOOKS: Dictionary = {
	"a": {"steel": Color(0.304, 0.286, 0.304), "black": Color(0.166, 0.158, 0.175), "worn": Color(0.408, 0.388, 0.388), "rust": Color(0.378, 0.181, 0.121), "mail": Color(0.228, 0.219, 0.245),
		"cloth": [Color(0.184, 0.158, 0.175), Color(0.123, 0.105, 0.123), Color(0.263, 0.201, 0.201), Color(0.149, 0.131, 0.149)], "lining": Color(0.392, 0.102, 0.0725)},
	"b": {"steel": Color(0.365, 0.35, 0.365), "black": Color(0.21, 0.201, 0.228), "worn": Color(0.424, 0.408, 0.403), "rust": Color(0.419, 0.203, 0.127), "mail": Color(0.28, 0.263, 0.289),
		"cloth": [Color(0.21, 0.175, 0.21), Color(0.14, 0.123, 0.149), Color(0.175, 0.158, 0.193), Color(0.28, 0.21, 0.228)], "lining": Color(0.425, 0.0649, 0.0767)},
	"c": {"steel": Color(0.291, 0.307, 0.347), "black": Color(0.175, 0.184, 0.219), "worn": Color(0.382, 0.392, 0.424), "rust": Color(0.37, 0.231, 0.185), "mail": Color(0.21, 0.219, 0.254),
		"cloth": [Color(0.228, 0.228, 0.263), Color(0.149, 0.149, 0.184), Color(0.304, 0.296, 0.321), Color(0.175, 0.175, 0.21)], "lining": Color(0.175, 0.175, 0.21)}}
const EYE: Color = Color(1.0, 0.42, 0.10, 0.0)
const HIS: Vector2 = Vector2(0.43, 0.42)
const ITS: Vector2 = Vector2(0.52, 0.56)

## `way`: where the blade points from the right hand. `flat`: which way its flat is turned.
const REST: Dictionary = {
	"hip": Vector3(0, 0.86, -0.02), "hipr": Vector3(14, -30, -4), "chestr": Vector3(26, -18, -8), "headr": Vector3(-20, 46, 6),
	"fl": Vector3(0.30, 0, 0.62), "fr": Vector3(-0.38, 0, -0.58), "hr": Vector3(-0.72, 0.98, -0.20), "hl": Vector3(0.66, 0.30, 0.62),
	"way": Vector3(-1.0, -0.36, -0.36), "flat": Vector3(0.2, 1.0, 0.0)}
const CALM: Dictionary = {
	"hip": Vector3(0.03, 1.13, 0.0), "hipr": Vector3(8, -8, -5), "chestr": Vector3(30, 4, -13), "headr": Vector3(2, 6, 12),
	"fl": Vector3(0.24, 0, 0.22), "fr": Vector3(-0.22, 0, -0.18), "hr": Vector3(-0.56, 0.94, 0.06), "hl": Vector3(0.58, 0.46, 0.34),
	"way": Vector3(-0.62, -0.45, -0.60), "flat": Vector3(0.6, 0.6, 0.5)}

var look: String = "a"
var STEEL: Color
var BLACK: Color
var WORN: Color
var RUST: Color
var MAIL: Color
var armed: bool = false
var sword: Transform3D
var _ready_k: float = 0.0
var _links: MultiMesh
var _hot: MeshInstance3D


func _build() -> void:
	_catch_light()
	var tones: Dictionary = LOOKS[look]
	STEEL = tones["steel"]
	BLACK = tones["black"]
	WORN = tones["worn"]
	RUST = tones["rust"]
	MAIL = tones["mail"]
	var cloth: Array = tones["cloth"]
	arms = HIS
	legs = Vector2(0.57, 0.56)
	shoulders = Vector3(0.30, 0.47, 0.0)
	rest = REST
	_add_parts(BODY)
	_add_parts(["sword", "tasset_l", "tasset_r"])
	for i: int in 11:  # the cloak: long, wide strips, none the same length
		var tone: Color = cloth[i % 4] if i % 5 != 2 else tones["lining"]
		_cloth.add(10, (1.24 if look != "c" else 1.40) + 0.34 * absf(sin(i * 2.3)), 0.21, 0.035, tone, Vector3(1, 0, 0.35 * sin(i * 1.7)), 0.035)
	for i: int in 9:  # a second, shorter layer over the shoulders
		_cloth.add(6, 0.42 + 0.24 * absf(sin(i * 1.9)), 0.20, 0.04, cloth[i % 4], Vector3(1, 0, 0.3 * sin(i)), 0.07)
	for i: int in 14:  # the skirt, all the way round, open over the front leg
		var a := TAU * (i + 0.5) / 14.0
		var behind := 0.5 - 0.5 * cos(a)
		_cloth.add(8, 0.66 + 0.30 * behind + 0.16 * absf(sin(i * 2.7)), 0.19, 0.03, cloth[(i + 1) % 4], Vector3(cos(a), 0, -sin(a)), 0.05)
	var m := LowPoly.new()
	m.paint = EYE
	match look:
		"a":
			m.box(Vector3(0.042, 0.168, 0.105), Vector3(0.050, 0.030, 0.03), Vector3(0, 0.25, -0.25))
		"b":  # it leaks out along the seam
			m.box(Vector3(0.006, 0.150, 0.128), Vector3(0.010, 0.13, 0.02), Vector3(0.06, 0, 0.04))
			m.box(Vector3(0.022, 0.095, 0.124), Vector3(0.008, 0.07, 0.02), Vector3(0.1, 0, 0.5))
		_:
			m.box(Vector3(-0.040, 0.150, 0.172), Vector3(0.056, 0.026, 0.02), Vector3(0, -0.2, 0.3))
	_hot = _node(m.mesh())
	m = LowPoly.new()
	m.paint = BLACK
	m.box(Vector3.ZERO, Vector3(0.075, 0.034, 0.125))
	_links = MultiMesh.new()
	_links.transform_format = MultiMesh.TRANSFORM_3D
	_links.mesh = m.mesh()
	_links.instance_count = 90
	var node := MultiMeshInstance3D.new()
	node.multimesh = _links
	node.material_override = _mat
	node.top_level = true
	node.custom_aabb = WIDE
	add_child(node)
	_tones(Color(1.0, 0.97, 0.92), Color(0.66, 0.60, 0.58), Color(0.30, 0.12, 0.13))


## Black on black: his edges have to hold the light, by day and at night.
func _catch_light() -> void:
	_mat.set_shader_parameter("own", 0.62)
	_mat.set_shader_parameter("edge", 1.7)


## A plate: a short shell with a bright, worn lower edge.
func _lame(m: LowPoly, at: Vector3, r0: float, r1: float, tall: float, tone: Color, tip: Vector3 = Vector3.ZERO, squash: float = 1.0, sides: int = 7) -> void:
	m.paint = tone
	m.cone(at, r0, r1, tall, sides, tip, squash)
	m.paint = WORN
	m.cone(at, r0 * 1.035, r0 * 1.02, 0.014, sides, tip, squash)


func _shape(id: String, m: LowPoly) -> void:
	var left := id.ends_with("_l")
	match id.trim_suffix("_l").trim_suffix("_r"):
		"hips":
			m.lift = 0.9
			m.paint = MAIL
			m.cone(Vector3(0, -0.20, 0), 0.20, 0.135, 0.30, 9, Vector3.ZERO, 0.82)
			m.paint = LEATHER  # two belts, one of them slipping
			m.cone(Vector3(0, 0.05, 0), 0.158, 0.155, 0.055, 9, Vector3.ZERO, 0.86)
			m.cone(Vector3(0, -0.055, 0), 0.188, 0.182, 0.05, 9, Vector3(0.06, 0, 0.20), 0.86)
			m.paint = BRASS
			m.box(Vector3(0.02, 0.078, 0.145), Vector3(0.07, 0.065, 0.025))
			m.paint = LEATHER
			m.box(Vector3(0.05, -0.17, 0.175), Vector3(0.045, 0.24, 0.02), Vector3(-0.10, 0, 0.06))
		"tasset":  # hip plates in three lames
			m.lift = 0.9
			for i: int in 3:
				_lame(m, Vector3(0, -0.12 - i * 0.095, 0.005 * i), 0.155 + 0.018 * i, 0.125 + 0.018 * i, 0.12, STEEL if i % 2 == 0 else BLACK, Vector3(0, 0, 0.0), 0.62, 7)
			m.paint = RUST
			m.box(Vector3(0.03, -0.20, 0.105), Vector3(0.05, 0.10, 0.01), Vector3(0, 0, 0.3))
		"chest":  # narrow waist, high breast, plates that no longer meet
			m.lift = 1.2
			m.paint = MAIL
			_bone(m, Vector3(0, -0.02, 0), Vector3(0, 0.24, 0), 0.130, 0.165, 8)
			for i: int in 3:
				_lame(m, Vector3(0, 0.03 + i * 0.065, 0), 0.150 + i * 0.013, 0.142 + i * 0.013, 0.07, BLACK if i % 2 else STEEL, Vector3.ZERO, 0.88, 8)
			m.paint = STEEL
			_bone(m, Vector3(0, 0.22, 0.01), Vector3(0, 0.38, 0.02), 0.180, 0.225, 8)
			_bone(m, Vector3(0, 0.38, 0.02), Vector3(0, 0.53, 0.02), 0.225, 0.125, 8)
			m.paint = WORN  # the keel of the breastplate
			m.box(Vector3(0, 0.34, 0.218), Vector3(0.022, 0.25, 0.03), Vector3(-0.13, 0, 0))
			m.paint = COAL if look == "a" else VOID  # four cuts from the inside
			for i: int in 4:
				m.box(Vector3(0.085 + 0.032 * i, 0.345 - 0.012 * i, 0.200 - 0.018 * i), Vector3(0.012, 0.20 - 0.02 * i, 0.03), Vector3(-0.1, 0.35, 0.35))
			m.paint = LEATHER
			m.box(Vector3(0, 0.30, 0.0), Vector3(0.42, 0.05, 0.42), Vector3(0, 0, -0.62))
			m.paint = LOOKS[look]["cloth"][0]  # the cloth is wound round his neck and shoulders, and falls behind
			m.cone(Vector3(0, 0.42, 0.0), 0.285, 0.165, 0.13, 9, Vector3(0.18, 0, 0.05), 0.86)
			m.paint = LOOKS[look]["cloth"][1]
			m.cone(Vector3(0, 0.49, 0.015), 0.215, 0.135, 0.11, 9, Vector3(0.24, 0, -0.10), 0.92)
			m.paint = LOOKS[look]["cloth"][2]
			m.box(Vector3(-0.09, 0.43, 0.205), Vector3(0.24, 0.045, 0.03), Vector3(0.3, -0.2, 0.42))
			m.box(Vector3(0.10, 0.46, 0.185), Vector3(0.20, 0.035, 0.03), Vector3(0.3, 0.3, -0.35))
			m.paint = BLACK  # the collar was closed hot, over the cloth
			m.cone(Vector3(0, 0.55, 0.045), 0.128, 0.118, 0.075, 9, Vector3(0.25, 0, 0))
			for i: int in 7:
				var a := TAU * i / 7.0
				m.cone(Vector3(sin(a) * 0.12, 0.585, 0.05 + cos(a) * 0.12), 0.020, 0.0, 0.085, 4, Vector3(PI / 2 * cos(a), 0, -PI / 2 * sin(a)))
			if look == "a":  # the breastplate has burst along the ribs
				m.paint = COAL
				for i: int in 5:
					m.box(Vector3(-0.02 - 0.030 * i, 0.39 - 0.055 * i + 0.02 * (i % 2), 0.212 - 0.012 * i), Vector3(0.060, 0.010, 0.03), Vector3(-0.1, -0.2, 0.9 if i % 2 else -0.5))
			for i: int in (5 if look == "a" else 0):  # broken plate stands up off his back
				m.paint = STEEL if i % 2 else BLACK
				m.cone(Vector3(-0.20 + i * 0.085, 0.44, -0.13), 0.060, 0.0, 0.22 + 0.10 * (i * 2 % 3), 3, Vector3(-0.75, 0, 0.45 - i * 0.2))
			m.paint = BRASS  # the key, on a cord
			m.box(Vector3(0.0, 0.385, 0.262), Vector3(0.046, 0.046, 0.016)).box(Vector3(0.0, 0.325, 0.262), Vector3(0.016, 0.095, 0.016)).box(Vector3(0.018, 0.29, 0.262), Vector3(0.034, 0.024, 0.016))
		"head":
			m.lift = 1.6
			match look:
				"a":  # half the helm is gone; what is under it is still burning
					m.paint = VOID
					m.stone(Vector3(0, 0.155, 0.005), Vector3(0.094, 0.150, 0.100), 0.06, 4)
					m.paint = STEEL
					m.box(Vector3(-0.066, 0.215, 0.066), Vector3(0.105, 0.15, 0.024), Vector3(-0.28, -0.70, 0.12))
					m.box(Vector3(-0.092, 0.095, 0.030), Vector3(0.026, 0.17, 0.13), Vector3(0, -0.15, -0.08))
					m.box(Vector3(0, 0.16, -0.095), Vector3(0.18, 0.24, 0.03), Vector3(0.12, 0, 0))
					m.box(Vector3(0.090, 0.075, -0.020), Vector3(0.026, 0.12, 0.13), Vector3(0, 0.15, 0.10))
					m.paint = BLACK  # the face plate hangs by one side
					_bone(m, Vector3(-0.030, 0.140, 0.085), Vector3(-0.010, -0.045, 0.095), 0.060, 0.012, 5)
					for i: int in 8:  # the rim it tore along
						var a := -2.6 + i * 0.62
						m.cone(Vector3(sin(a) * 0.088, 0.225 + 0.03 * sin(i * 2.2), cos(a) * 0.082 - 0.01), 0.034, 0.0, 0.13 + 0.10 * absf(sin(i * 1.7)), 3, Vector3(0.30 * cos(a), 0, -0.45 * sin(a)))
					m.paint = COAL
					for i: int in 4:
						m.box(Vector3(0.030 + 0.012 * i, 0.215 - 0.045 * i, 0.094 - 0.004 * absf(i - 1.5)), Vector3(0.007, 0.055, 0.02), Vector3(-0.1, 0.3, 0.6 if i % 2 else -0.5))
				"b":  # no slit. A smooth thing drawn down to a point, and somebody has nailed it on
					m.paint = STEEL
					_bone(m, Vector3(0, 0.13, 0.0), Vector3(0, 0.30, -0.030), 0.105, 0.085, 7)
					_bone(m, Vector3(0, 0.295, -0.030), Vector3(0, 0.375, -0.060), 0.085, 0.030, 7)
					_bone(m, Vector3(0, 0.180, 0.030), Vector3(0, -0.075, 0.095), 0.098, 0.012, 6)
					m.paint = VOID
					m.box(Vector3(0, 0.150, 0.118), Vector3(0.020, 0.21, 0.02), Vector3(0.06, 0, 0.03))
					m.paint = RUST
					m.box(Vector3(0.030, 0.045, 0.108), Vector3(0.020, 0.12, 0.02), Vector3(0.2, 0.2, 0.1)).box(Vector3(-0.045, 0.20, 0.098), Vector3(0.030, 0.10, 0.02), Vector3(0, -0.4, 0))
					for i: int in 11:  # the nails
						var a := TAU * i / 11.0
						var out := Vector3(sin(a), 0.42 + 0.30 * (i % 2), cos(a)).normalized()
						var at := Vector3(sin(a) * 0.085, 0.235 + 0.035 * (i % 2), cos(a) * 0.080 - 0.015)
						m.paint = WORN if i % 3 == 0 else BLACK
						_bone(m, at, at + out * (0.17 + 0.09 * absf(sin(i * 2.3))), 0.015, 0.006, 4)
						m.box(at + out * (0.17 + 0.09 * absf(sin(i * 2.3))), Vector3(0.034, 0.034, 0.012), Vector3(PI / 2 - 0.5, a, 0))
				_:  # a hood, one eye, and the iron ring they crowned him with, broken
					m.paint = LOOKS[look]["cloth"][0]
					m.stone(Vector3(0, 0.185, -0.020), Vector3(0.155, 0.205, 0.165), 0.10, 4)
					m.cone(Vector3(0, 0.300, -0.07), 0.105, 0.0, 0.20, 5, Vector3(-0.95, 0, 0.12))
					m.cone(Vector3(0, 0.135, 0.075), 0.150, 0.112, 0.085, 7, Vector3(PI / 2 + 0.15, 0, 0), 1.35)
					m.paint = VOID
					m.cone(Vector3(0, 0.130, 0.135), 0.112, 0.096, 0.030, 7, Vector3(PI / 2 + 0.15, 0, 0), 1.35)
					m.paint = LOOKS[look]["cloth"][2]
					for i: int in 5:
						m.box(Vector3((i - 2) * 0.052, 0.005 - 0.03 * (i % 2), 0.120), Vector3(0.040, 0.16 + 0.05 * (i % 2), 0.016), Vector3(-0.1, 0, 0.06 * (i - 2)))
					var ring := Transform3D(Basis.from_euler(Vector3(-0.25, 0.0, 0.18)), Vector3(0.0, 0.215, -0.13))
					for i: int in 13:
						var a := -2.55 + i * 0.335
						m.paint = STEEL if i % 3 else WORN
						var p0 := ring * Vector3(sin(a) * 0.33, cos(a) * 0.33, 0)
						var p1 := ring * Vector3(sin(a + 0.335) * 0.33, cos(a + 0.335) * 0.33, 0)
						_bone(m, p0, p1, 0.020, 0.020, 4)
						if i % 2 == 0:
							_bone(m, p0, ring * (Vector3(sin(a), cos(a), 0) * (0.43 + 0.13 * (i % 4) / 2.0)), 0.018, 0.0, 4)
		"thigh":
			m.lift = 0.7
			m.paint = MAIL
			_bone(m, Vector3(0, 0.04, 0), Vector3(0, -0.57, 0), 0.105, 0.070, 6)
			_lame(m, Vector3(0, -0.44, 0.012), 0.092, 0.112, 0.27, STEEL)
			m.paint = LEATHER
			m.cone(Vector3(0, -0.30, 0.0), 0.112, 0.112, 0.03, 7)
		"shin":
			m.lift = 0.4
			_lame(m, Vector3(0, -0.52, 0.0), 0.060, 0.086, 0.42, STEEL)
			m.paint = WORN  # a ridge down the front, a point at the knee
			m.box(Vector3(0, -0.27, 0.078), Vector3(0.016, 0.36, 0.02), Vector3(0.05, 0, 0))
			m.paint = BLACK
			m.stone(Vector3(0, 0.0, 0.03), Vector3(0.082, 0.085, 0.080), 0.04, 5)
			m.cone(Vector3(0, 0.0, 0.085), 0.045, 0.0, 0.10, 4, Vector3(PI / 2 - 0.4, 0, 0))
			m.paint = LOOKS[look]["cloth"][1]
			m.cone(Vector3(0, -0.15, 0), 0.094, 0.090, 0.035, 7, Vector3(0.1, 0, 0.14))
		"foot":  # long, pointed, jointed
			m.lift = 0.1
			m.paint = STEEL
			m.box(Vector3(0, 0.075, -0.01), Vector3(0.105, 0.12, 0.15), Vector3.ZERO, 0.02)
			m.paint = BLACK
			m.box(Vector3(0, 0.045, 0.10), Vector3(0.10, 0.075, 0.12), Vector3(0.12, 0, 0), 0.02)
			m.paint = STEEL
			m.cone(Vector3(0, 0.035, 0.15), 0.048, 0.0, 0.20, 5, Vector3(PI / 2, 0, 0))
		"upper":
			m.lift = 1.4
			m.paint = MAIL
			_bone(m, Vector3(0, 0.05, 0), Vector3(0, -0.43, 0), 0.082, 0.060)
			if left:  # it has burst the shoulder open
				m.paint = FLESH
				_bone(m, Vector3(0, 0.08, 0), Vector3(0, -0.52, 0), 0.100, 0.080, 6)
				m.stone(Vector3(0.03, 0.0, 0.01), Vector3(0.165, 0.150, 0.165), 0.14, 6)
				m.stone(Vector3(0.04, -0.22, 0.045), Vector3(0.090, 0.165, 0.085), 0.12, 2)
				m.stone(Vector3(-0.02, -0.25, -0.055), Vector3(0.095, 0.180, 0.080), 0.12, 9)
				m.paint = FUR
				for i: int in 9:
					m.cone(Vector3(0.07 * (i % 3 - 1), 0.10 - 0.05 * i, -0.09), 0.075, 0.0, 0.26, 4, Vector3(-2.3, 0, 0.4 * (i % 3 - 1)))
				for i: int in 4:
					m.paint = STEEL if i % 2 else BLACK
					m.cone(Vector3(0.10 * cos(i * 1.4), 0.06, 0.12 * sin(i * 1.4)), 0.085, 0.0, 0.24, 3, Vector3(0.6 * sin(i * 1.4), 0, -0.7 * cos(i * 1.4)))
				m.paint = LEATHER
				m.cone(Vector3(0, -0.22, 0), 0.148, 0.146, 0.035, 8, Vector3(0.1, 0, 0.12)).cone(Vector3(0, -0.36, 0), 0.128, 0.126, 0.035, 8, Vector3(-0.1, 0, -0.1))
				return
			for i: int in 3:  # the right shoulder in lames, cracked
				_lame(m, Vector3(0, -0.02 - i * 0.070, 0), 0.158 - 0.015 * i, 0.122 - 0.010 * i, 0.105, STEEL if i % 2 == 0 else BLACK, Vector3(0, 0, -0.20))
			m.paint = BLACK
			for i: int in 3:
				m.cone(Vector3(-0.09, 0.04 - 0.05 * i, 0.06 - 0.06 * i), 0.042, 0.0, 0.17 + 0.04 * i, 4, Vector3(-0.2 + 0.2 * i, 0, 0.95 + 0.2 * i))
			_lame(m, Vector3(0, -0.36, 0), 0.082, 0.078, 0.10, BLACK)
		"fore":
			m.lift = 1.0
			if left:  # no plate was ever made for this
				m.paint = FLESH
				_bone(m, Vector3(0, 0.05, 0), Vector3(0, -0.56, 0), 0.090, 0.075, 6)
				m.stone(Vector3(0.045, -0.15, 0.02), Vector3(0.100, 0.200, 0.115), 0.14, 3)
				m.stone(Vector3(-0.055, -0.20, 0.0), Vector3(0.085, 0.185, 0.105), 0.14, 7)
				m.stone(Vector3(0.0, -0.44, 0.02), Vector3(0.080, 0.130, 0.085), 0.12, 5)
				m.paint = FUR
				for i: int in 12:
					var a := 0.9 + i * 0.41
					m.cone(Vector3(sin(a) * 0.115, -0.03 - 0.075 * (i % 5), cos(a) * 0.105), 0.050, 0.0, 0.19, 4, Vector3(2.75 * cos(a), 0, -2.75 * sin(a)))
				m.paint = FUR
				for i: int in 11:
					m.cone(Vector3(0.055 * (i % 3 - 1), 0.02 - 0.045 * i, -0.09), 0.062, 0.0, 0.22 + 0.06 * (i % 2), 4, Vector3(-2.55, 0, 0.35 * (i % 3 - 1)))
				m.paint = HeroHound.SCAR
				for i: int in 3:
					m.box(Vector3(0.05, -0.12 - 0.085 * i, 0.125 - 0.008 * i), Vector3(0.13, 0.020, 0.03), Vector3(0, 0, 0.45))
				m.paint = STEEL  # what is left of the cage they shut it in
				for i: int in 5:
					var a := -1.7 + i * 0.85
					var w := 0.175
					_bone(m, Vector3(sin(a) * w * 0.75, -0.02, cos(a) * w * 0.75), Vector3(sin(a) * w, -0.24, cos(a) * w), 0.014, 0.014, 4)
					if i != 1:
						_bone(m, Vector3(sin(a) * w, -0.24, cos(a) * w), Vector3(sin(a) * w * 0.80, -0.50, cos(a) * w * 0.80), 0.014, 0.012, 4)
				m.paint = BLACK
				m.cone(Vector3(0, -0.27, 0), 0.182, 0.182, 0.035, 9).cone(Vector3(0, -0.52, 0), 0.135, 0.140, 0.05, 9).cone(Vector3(0, -0.04, 0), 0.138, 0.138, 0.035, 9)
				m.paint = BRASS
				m.box(Vector3(0.0, -0.25, 0.195), Vector3(0.060, 0.075, 0.04))
				if look == "a":
					m.paint = COAL
					for i: int in 5:
						m.box(Vector3(0.05 * sin(i * 2.0), -0.06 - 0.09 * i, 0.135 + 0.010 * sin(i)), Vector3(0.012, 0.085, 0.02), Vector3(0, 0, 0.6 if i % 2 else -0.5))
			else:
				_lame(m, Vector3(0, -0.38, 0), 0.060, 0.086, 0.34, STEEL)
				m.paint = LEATHER
				m.cone(Vector3(0, -0.20, 0), 0.082, 0.080, 0.03, 7).cone(Vector3(0, -0.32, 0), 0.074, 0.072, 0.03, 7)
				m.paint = BLACK
				m.cone(Vector3(0, -0.01, -0.055), 0.045, 0.0, 0.11, 4, Vector3(-PI / 2 - 0.4, 0, 0))
				m.cone(Vector3(0, -0.41, 0), 0.078, 0.080, 0.06, 7)
		"fist":
			m.lift = 0.9
			if left:
				m.paint = FLESH
				m.stone(Vector3(0, -0.06, 0.0), Vector3(0.115, 0.115, 0.075), 0.16, 2)
				m.paint = FUR
				for i: int in 4:
					m.cone(Vector3((i - 1.5) * 0.055, -0.02, -0.05), 0.045, 0.0, 0.16, 4, Vector3(-2.3, 0, 0.2 * (i - 1.5)))
				m.paint = Color(0.40, 0.355, 0.30)
				ValeFoes._claws(m, Vector3(0, -0.13, 0.02), Vector3(0, -1.0, 0.45), 0.34, 0.040)
			else:
				m.paint = STEEL
				m.stone(Vector3(0, -0.04, 0.0), Vector3(0.062, 0.070, 0.066), 0.08, 2)
				m.paint = BLACK
				for i: int in 4:
					m.box(Vector3((i - 1.5) * 0.030, -0.060, 0.054), Vector3(0.027, 0.070, 0.045), Vector3(0.3, 0, 0))
		"sword":  # held at the origin, the blade down -Y. As long as he is, and no point: something bit it off
			m.lift = 1.4
			m.paint = LEATHER
			_bone(m, Vector3(0, 0.22, 0), Vector3(0, -0.13, 0), 0.024, 0.027, 6)
			m.paint = BLACK
			m.stone(Vector3(0, 0.25, 0), Vector3(0.045, 0.045, 0.045), 0.08, 4)
			m.cone(Vector3(0, 0.27, 0), 0.035, 0.0, 0.07, 5)
			for x: float in [-1.0, 1.0]:  # a guard bent towards the blade
				_bone(m, Vector3(0, -0.15, 0), Vector3(x * 0.17, -0.18, 0), 0.034, 0.026, 5)
				_bone(m, Vector3(x * 0.17, -0.18, 0), Vector3(x * 0.235, -0.27, 0), 0.026, 0.0, 5)
			m.box(Vector3(0, -0.155, 0), Vector3(0.09, 0.075, 0.075))
			_blade(m)


func _blade(m: LowPoly) -> void:
	match look:
		"a":  # burnt through; the crack down the middle has not gone out
			m.paint = BLACK
			m.slab(PackedVector2Array([Vector2(-0.075, -0.20), Vector2(0.075, -0.20), Vector2(0.120, -0.55), Vector2(0.112, -1.55), Vector2(0.125, -1.90), Vector2(0.040, -1.70), Vector2(0.015, -2.05), Vector2(-0.045, -1.62), Vector2(-0.110, -1.78), Vector2(-0.115, -0.55)]), 0.036)
			m.paint = STEEL
			m.slab(PackedVector2Array([Vector2(0.080, -0.50), Vector2(0.124, -0.55), Vector2(0.116, -1.55), Vector2(0.127, -1.88), Vector2(0.085, -1.55)]), 0.044)
			m.paint = COAL
			for i: int in 9:
				m.box(Vector3(0.014 * (1 if i % 2 else -1), -0.42 - i * 0.135, 0), Vector3(0.013, 0.155, 0.050), Vector3(0, 0, 0.25 if i % 2 else -0.25))
			for i: int in 4:
				m.box(Vector3(-0.055 + 0.004 * i, -0.62 - i * 0.27, 0), Vector3(0.075, 0.009, 0.048), Vector3(0, 0, 0.5))
		"b":  # a slab with teeth, and a hook to pull with
			m.paint = BLACK
			m.slab(PackedVector2Array([Vector2(-0.10, -0.20), Vector2(0.08, -0.20), Vector2(0.10, -1.60), Vector2(0.20, -1.78), Vector2(0.10, -2.00), Vector2(-0.12, -1.92), Vector2(-0.12, -0.40)]), 0.050)
			m.paint = STEEL
			for i: int in 9:
				var y := -0.40 - i * 0.165
				var big := 0.055 + 0.030 * (i * 5 % 3)
				m.slab(PackedVector2Array([Vector2(-0.10, y), Vector2(-0.12 - big, y - 0.115), Vector2(-0.10, y - 0.150)]), 0.034)
			m.paint = WORN
			m.slab(PackedVector2Array([Vector2(0.080, -0.30), Vector2(0.102, -0.30), Vector2(0.120, -1.60), Vector2(0.225, -1.78), Vector2(0.11, -2.03), Vector2(0.16, -1.79), Vector2(0.085, -1.62)]), 0.030)
			m.paint = RUST
			for i: int in 4:
				m.box(Vector3(0.0 + 0.03 * sin(i * 2.0), -0.55 - i * 0.33, 0), Vector3(0.05, 0.17, 0.056), Vector3(0, 0, 0.2 * sin(i * 3.0)))
			m.paint = WORN
			for i: int in 5:
				m.box(Vector3(0.02, -0.34 - i * 0.34, 0), Vector3(0.035, 0.035, 0.075))
		_:  # three pieces of a longer one, held together with its own chain
			var pieces := [[-0.20, -0.86, 0.00, 0.00], [-0.90, -1.46, 0.035, 0.07], [-1.50, -2.06, -0.02, -0.06]]
			for i: int in 3:
				var top: float = pieces[i][0]
				var low: float = pieces[i][1]
				var off: float = pieces[i][2]
				m.at = Transform3D(Basis(Vector3.BACK, pieces[i][3]), Vector3(off, 0, 0))
				m.paint = STEEL if i % 2 == 0 else BLACK
				var tip := low - (0.10 if i == 2 else 0.05)
				m.slab(PackedVector2Array([Vector2(-0.085, top - 0.05), Vector2(0.085, top + (0.0 if i == 0 else 0.05)), Vector2(0.085, low + 0.05), Vector2(0.02 if i < 2 else 0.06, tip), Vector2(-0.085, low)]), 0.036)
				m.paint = WORN
				m.slab(PackedVector2Array([Vector2(0.066, top), Vector2(0.090, top), Vector2(0.088, low + 0.05), Vector2(0.064, low + 0.05)]), 0.028)
			m.at = Transform3D.IDENTITY
			m.paint = BLACK
			for y: float in [-0.80, -0.90, -1.42, -1.52]:
				m.box(Vector3(0.01, y, 0), Vector3(0.215, 0.034, 0.075), Vector3(0, 0, 0.28 if int(absf(y) * 100) % 4 == 0 else -0.28))
			_bone(m, Vector3(-0.07, -0.84, 0.03), Vector3(0.09, -1.48, 0.03), 0.014, 0.014, 4)


## Alone he leans on the sword. When something hunts him he goes down over it.
func _idle(p: Dictionary) -> void:
	_ready_k = move_toward(_ready_k, 1.0 if armed else 0.0, 0.06)
	var k := smoothstep(0.0, 1.0, _ready_k)
	for key: String in CALM:
		p[key] = (CALM[key] as Vector3) + ((p[key] as Vector3) - (CALM[key] as Vector3)) * k
	var beat := maxf(0.0, sin(_clock * 0.05)) * maxf(0.0, sin(_clock * 0.021))
	p["hl"] += Vector3(0.03 * sin(_clock * 0.05), 0.03 * beat, 0)   # the arm that is not his
	p["chestr"] += Vector3(2.5 * sin(_clock * 0.05), 0, 0)


func _put(p: Dictionary, _move: String, _t: float, floor_y: float) -> void:
	var here := global_transform
	arms = HIS
	var right := _arm(-1.0, here * (p["hr"] as Vector3))
	arms = ITS
	var left := _arm(1.0, here * (p["hl"] as Vector3))
	var way := (here.basis * (p["way"] as Vector3)).normalized()
	sword = Transform3D(_hang(Vector3.ZERO, way, here.basis * (p["flat"] as Vector3)).basis, right)
	_parts["sword"].global_transform = sword
	_hot.global_transform = head
	for s: Array in [["_l", 1.0], ["_r", -1.0]]:
		var leg: Transform3D = _parts["thigh" + s[0]].global_transform
		var at: Vector3 = hips * Vector3(s[1] * 0.135, 0.03, 0.01)
		_parts["tasset" + s[0]].global_transform = Transform3D(_hang(at, at + leg.basis.y.lerp(hips.basis.y, 0.45) * -1.0 + hips.basis.x * s[1] * 0.22, hips.basis.z).basis, at)
	_chain(left, floor_y)
	var roots: Array = []
	for i: int in 11:  # from one shoulder round the back to the other
		var a := PI * 0.5 + 0.12 + (PI - 0.24) * i / 10.0
		var out := Vector3(sin(a), 0, cos(a))
		roots.append([chest * Vector3(out.x * 0.25, 0.47, out.z * 0.20), (chest.basis * out * 0.35 + Vector3.DOWN).normalized(), chest.basis])
	for i: int in 9:
		var a := PI * 0.5 - 0.35 + (PI + 0.70) * i / 8.0
		var out := Vector3(sin(a), 0, cos(a))
		roots.append([chest * Vector3(out.x * 0.285, 0.455, out.z * 0.235), (chest.basis * out * 0.55 + Vector3.DOWN).normalized(), chest.basis])
	roots += _ring(hips, 14, Vector3(0, -0.04, 0), 0.185, 0.155, 0.45)
	_cloth.tick(roots, _shins() + [[hips.origin, chest * Vector3(0, 0.40, 0), 0.235]], floor_y, _wind(), _time <= 1)
	_cloth.draw(roots)


## From the pommel, over the ground if it must, to the iron on his left wrist: he cannot put the sword down.
func _chain(left: Vector3, floor_y: float) -> void:
	var from := sword * Vector3(0, 0.30, 0)
	var wrist: Vector3 = _parts["fore_l"].global_transform * Vector3(0, -0.52, 0)
	var many := 24
	var was := from
	for i: int in many:
		var k := (i + 1.0) / many
		var at := from.lerp(wrist, k) + Vector3.DOWN * 0.62 * sin(k * PI)
		at.y = maxf(at.y, floor_y + 0.03)
		var along := (at - was).normalized()
		var up := Vector3.UP if absf(along.y) < 0.95 else Vector3.RIGHT
		_links.set_instance_transform(i, Transform3D(Basis.looking_at(along, up).rotated(along, PI / 2 * (i % 2)), (was + at) * 0.5))
		was = at
	for i: int in 16:  # and twice round
		var a := i * TAU / 8.0
		var hand: Transform3D = _parts["fore_l"].global_transform
		_links.set_instance_transform(many + i, hand * Transform3D(Basis(Vector3.UP, a), Vector3(sin(a + PI / 2) * 0.150, -0.36 - i * 0.010, cos(a + PI / 2) * 0.150)))
	_links.visible_instance_count = many + 16
