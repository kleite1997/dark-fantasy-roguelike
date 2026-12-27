class_name HeroOath
extends HeroKnight
## Four more answers to who the man is, each with his own body. The beast is somewhere else in every one of them:
## d: behind the bars of his own ribs. e: standing behind him, holding him. f: already halfway out. g: pinned inside him by the sword.

const TONES: Dictionary = {
	"d": {"steel": Color(0.275, 0.27, 0.29), "black": Color(0.165, 0.16, 0.18), "worn": Color(0.42, 0.405, 0.40), "rust": Color(0.27, 0.185, 0.14), "mail": Color(0.24, 0.23, 0.25),
		"cloth": [Color(0.27, 0.21, 0.18), Color(0.19, 0.155, 0.14), Color(0.32, 0.25, 0.21)], "light": Color(0.80, 0.95, 1.0, 0.0)},
	"e": {"steel": Color(0.30, 0.31, 0.35), "black": Color(0.17, 0.17, 0.20), "worn": Color(0.56, 0.57, 0.62), "rust": Color(0.30, 0.25, 0.22), "mail": Color(0.21, 0.21, 0.25),
		"cloth": [Color(0.315, 0.31, 0.335), Color(0.215, 0.21, 0.24), Color(0.265, 0.255, 0.275)], "light": Color(0.25, 0.70, 1.0, 0.0)},
	"f": {"steel": Color(0.34, 0.32, 0.33), "black": Color(0.19, 0.175, 0.19), "worn": Color(0.52, 0.49, 0.47), "rust": Color(0.42, 0.20, 0.13), "mail": Color(0.24, 0.21, 0.22),
		"cloth": [Color(0.50, 0.10, 0.09), Color(0.33, 0.07, 0.08), Color(0.42, 0.13, 0.10)], "light": Color(1.0, 0.62, 0.10, 0.0)},
	"g": {"steel": Color(0.29, 0.28, 0.32), "black": Color(0.175, 0.165, 0.195), "worn": Color(0.50, 0.49, 0.53), "rust": Color(0.36, 0.17, 0.15), "mail": Color(0.21, 0.20, 0.235),
		"cloth": [Color(0.20, 0.185, 0.22), Color(0.145, 0.135, 0.165), Color(0.42, 0.06, 0.08)], "light": Color(1.0, 0.05, 0.08, 0.0)}}
const HAIR: Color = Color(0.34, 0.325, 0.36)
const PELT: Color = Color(0.17, 0.155, 0.18)
const HORN: Color = Color(0.42, 0.37, 0.32)
## [hanging about, ready to fight]
const STANCES: Dictionary = {
	"d": [{"hip": Vector3(0, 0.98, 0), "hipr": Vector3(2, -6, 0), "chestr": Vector3(6, 8, 3), "headr": Vector3(10, -4, 0), "fl": Vector3(0.44, 0, 0.12), "fr": Vector3(-0.40, 0, -0.10),
			"hr": Vector3(-0.62, 1.30, 0.42), "hl": Vector3(0.84, 0.72, 0.16), "way": Vector3(0.24, 0.72, -0.62), "flat": Vector3(0.75, 0.1, 0.5)},
		{"hip": Vector3(0, 0.82, 0), "hipr": Vector3(10, -24, 0), "chestr": Vector3(14, -8, 0), "headr": Vector3(-6, 30, 0), "fl": Vector3(0.52, 0, 0.46), "fr": Vector3(-0.50, 0, -0.42),
			"hr": Vector3(-0.50, 1.32, 0.62), "hl": Vector3(0.80, 0.95, 0.72), "way": Vector3(-0.30, -0.80, 0.34), "flat": Vector3(0.1, 0.3, 1.0)}],
	"e": [{"hip": Vector3(0, 1.40, 0), "hipr": Vector3(0, 0, 0), "chestr": Vector3(7, 0, 2), "headr": Vector3(16, 0, 7), "fl": Vector3(0.12, 0, 0.08), "fr": Vector3(-0.12, 0, -0.04),
			"hr": Vector3(-0.03, 1.34, 0.44), "hl": Vector3(0.05, 1.42, 0.45), "way": Vector3(0, -1, 0.02), "flat": Vector3(0, 0, 1), "bl": Vector3(-0.10, 1.66, 0.34), "br": Vector3(0.12, 1.88, 0.32)},
		{"hip": Vector3(0, 1.22, 0), "hipr": Vector3(6, -26, 0), "chestr": Vector3(16, -6, 0), "headr": Vector3(-6, 30, 4), "fl": Vector3(0.26, 0, 0.50), "fr": Vector3(-0.24, 0, -0.46),
			"hr": Vector3(-0.62, 1.34, 0.40), "hl": Vector3(0.36, 1.20, 0.50), "way": Vector3(-0.92, -0.28, 0.40), "flat": Vector3(0.2, 0.5, 1), "bl": Vector3(1.10, 1.86, 0.40), "br": Vector3(-1.06, 2.16, 0.10)}],
	"f": [{"hip": Vector3(0, 0.82, -0.16), "hipr": Vector3(46, -8, 0), "chestr": Vector3(20, 6, -6), "headr": Vector3(-52, 6, 8), "fl": Vector3(0.28, 0, 0.12), "fr": Vector3(-0.32, 0, -0.44),
			"hr": Vector3(-0.66, 0.60, 0.36), "hl": Vector3(0.52, 0.18, 0.92), "way": Vector3(-0.50, -0.22, -0.62), "flat": Vector3(0.2, 1, 0)},
		{"hip": Vector3(0, 0.66, -0.18), "hipr": Vector3(52, -20, 0), "chestr": Vector3(16, -10, -8), "headr": Vector3(-56, 26, 6), "fl": Vector3(0.40, 0, 0.36), "fr": Vector3(-0.42, 0, -0.64),
			"hr": Vector3(-0.80, 0.86, 0.10), "hl": Vector3(0.62, 0.16, 0.98), "way": Vector3(-0.72, 0.46, -0.50), "flat": Vector3(0.3, 1, 0)}],
	"g": [{"hip": Vector3(0.02, 1.13, 0.04), "hipr": Vector3(-4, 6, -3), "chestr": Vector3(-14, 4, 5), "headr": Vector3(28, 0, -9), "fl": Vector3(0.17, 0, 0.16), "fr": Vector3(-0.17, 0, -0.12),
			"hr": Vector3(-0.42, 0.74, 0.16), "hl": Vector3(0.44, 0.76, 0.14), "way": Vector3(0, -1, 0), "flat": Vector3(0, 0, 1)},
		{"hip": Vector3(0, 1.00, 0), "hipr": Vector3(4, -34, 0), "chestr": Vector3(6, -10, -4), "headr": Vector3(4, 42, 0), "fl": Vector3(0.24, 0, 0.44), "fr": Vector3(-0.30, 0, -0.40),
			"hr": Vector3(-0.52, 1.22, 0.10), "hl": Vector3(0.44, 1.30, 0.46), "way": Vector3(-0.66, 0.56, -0.40), "flat": Vector3(0.3, 0.2, 1)}]}

var CLOTH: Array
var LIGHT: Color
var _hang_from: Array = []   # per strip: which part, where on it, which way out, how much it flares
var _thick: float = 0.20     # the body the cloth has to go round


func _build() -> void:
	_catch_light()
	_take_tones()
	rest = (STANCES[look][1] as Dictionary).duplicate()
	match look:
		"d":
			legs = Vector2(0.52, 0.50)
			shoulders = Vector3(0.47, 0.60, -0.02)
			neck = Vector3(0, 0.74, 0.12)
			hip_wide = 0.20
			_thick = 0.30
			for i: int in 11:
				_strip("hips", TAU * (i + 0.5) / 11.0, -0.08, 0.29, 0.25, 0.25, 5, 0.40 + 0.13 * absf(sin(i * 2.7)), 0.20, 0.12, CLOTH[i % 3], 0.10)
		"e":
			legs = Vector2(0.72, 0.70)
			shoulders = Vector3(0.23, 0.60, 0.0)
			neck = Vector3(0, 0.74, 0.05)
			hip_wide = 0.10
			_thick = 0.21
			for i: int in 13:  # from the helm, open over the face
				_strip("head", 1.10 + (TAU - 2.2) * i / 12.0, 0.27, 0.125, 0.13, 0.30, 11, 1.25 + 0.55 * absf(sin(i * 1.9)), 0.13, 0.03, CLOTH[i % 3], 0.05)
			for i: int in 17:
				var a := 0.55 + (TAU - 1.1) * i / 16.0
				_strip("chest", a, 0.52, 0.25, 0.19, 0.22, 14, 2.05 + 0.45 * absf(sin(i * 2.3)) * (1.0 - cos(a)) * 0.6, 0.21, 0.05, CLOTH[(i + 1) % 3], 0.05)
		"f":
			legs = Vector2(0.50, 0.50)
			shoulders = Vector3(0.36, 0.44, 0.02)
			neck = Vector3(0, 0.60, 0.16)
			hip_wide = 0.16
			for i: int in 9:
				_strip("hips", PI * 0.42 + PI * 1.16 * i / 8.0, -0.05, 0.19, 0.16, 0.45, 9, 0.80 + 0.45 * absf(sin(i * 2.1)), 0.16, 0.02, CLOTH[i % 3], 0.06)
			for i: int in 5:  # what is left of a banner, still round his neck
				_strip("chest", PI + 0.22 * (i - 2), 0.50, 0.19, 0.16, 0.7, 12, 1.4 + 0.3 * absf(sin(i * 1.7)), 0.15, 0.03, CLOTH[i % 3], 0.01)
		"g":
			legs = Vector2(0.57, 0.57)
			shoulders = Vector3(0.27, 0.47, 0.0)
			neck = Vector3(0, 0.62, 0.05)
			_thick = 0.18
			for i: int in 17:  # his hair, grown since
				_strip("head", 1.15 + (TAU - 2.3) * i / 16.0, 0.27, 0.09, 0.10, 0.75, 10, 0.80 + 0.45 * absf(sin(i * 2.6)), 0.060, 0.012, HAIR * (0.72 + 0.28 * absf(sin(i * 1.3))), 0.05)
			for i: int in 13:  # a coat, slit in front
				_strip("hips", 0.45 + (TAU - 0.9) * i / 12.0, 0.02, 0.165, 0.14, 0.34, 9, 0.92 + 0.12 * absf(sin(i * 2.7)), 0.17, 0.09, CLOTH[2] if i % 4 == 1 else CLOTH[i % 2], 0.06)
	_add_parts(BODY)
	_add_parts(["sword"])
	if look == "e":
		_add_parts(["bupper_l", "bupper_r", "bfore_l", "bfore_r", "bfist_l", "bfist_r"])
	_links = MultiMesh.new()
	_links.transform_format = MultiMesh.TRANSFORM_3D
	var m := LowPoly.new()
	m.paint = WORN if look == "d" else BLACK
	m.box(Vector3.ZERO, Vector3(0.075, 0.034, 0.125))
	_links.mesh = m.mesh()
	_links.instance_count = 90
	_links.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.multimesh = _links
	node.material_override = _mat
	node.top_level = true
	node.custom_aabb = WIDE
	add_child(node)


## What he is made of, in colours.
func _take_tones() -> void:
	var tones: Dictionary = TONES[look]
	STEEL = tones["steel"]
	BLACK = tones["black"]
	WORN = tones["worn"]
	RUST = tones["rust"]
	MAIL = tones["mail"]
	CLOTH = tones["cloth"]
	LIGHT = tones["light"]


func _strip(part: String, a: float, y: float, wide_x: float, wide_z: float, flare: float, count: int, long: float, wide: float, tip: float, tone: Color, stiff: float) -> void:
	_cloth.add(count, long, wide, tip, tone, Vector3(cos(a), 0, -sin(a)), stiff)
	var out := Vector3(sin(a), 0, cos(a))
	_hang_from.append([part, Vector3(out.x * wide_x, y, out.z * wide_z), out, flare])


## Tufts standing up along a line, longest in the middle.
func _mane(m: LowPoly, a: Vector3, b: Vector3, out: Vector3, count: int, long: float, thick: float, spread: float) -> void:
	for i: int in count:
		var k := float(i) / (count - 1)
		var at := a.lerp(b, k)
		var way := (out + Vector3(spread * sin(i * 2.4), 0, 0) + (b - a).normalized() * 0.7).normalized()
		m.paint = PELT * (0.8 + 0.5 * absf(sin(i * 1.9)))
		_bone(m, at, at + way * long * (0.55 + 0.45 * sin(k * PI)) * (0.8 + 0.3 * absf(sin(i * 3.1))), thick, 0.0, 4)


func _beast_arm(m: LowPoly, long: float, r0: float, r1: float) -> void:
	m.paint = PELT * 1.25
	_bone(m, Vector3(0, 0.06, 0), Vector3(0, -long * 0.35, 0.01), r0 * 0.9, r0, 6)
	_bone(m, Vector3(0, -long * 0.35, 0.01), Vector3(0, -long, 0), r0, r1, 6)
	_mane(m, Vector3(0, 0, -r0 * 0.7), Vector3(0, -long * 0.9, -r1 * 0.7), Vector3(0, 0, -1), 8, r0 * 2.2, r0 * 0.5, 0.5)


func _paw(m: LowPoly, size: float) -> void:
	m.paint = PELT * 1.4
	m.stone(Vector3(0, -0.06, 0) * size, Vector3(0.10, 0.115, 0.07) * size, 0.16, 2)
	m.paint = HORN
	ValeFoes._claws(m, Vector3(0, -0.12, 0.02) * size, Vector3(0, -1.0, 0.45), 0.32 * size, 0.034 * size)


func _shape(id: String, m: LowPoly) -> void:
	var left := id.ends_with("_l")
	var part := id.trim_suffix("_l").trim_suffix("_r")
	m.lift = {"hips": 0.9, "chest": 1.2, "head": 1.6, "thigh": 0.7, "shin": 0.4, "foot": 0.1}.get(part, 1.2)
	if part.begins_with("b"):
		match part:
			"bupper": _beast_arm(m, 0.62, 0.105, 0.075)
			"bfore": _beast_arm(m, 0.70, 0.095, 0.060)
			_: _paw(m, 1.35)
		return
	match look:
		"d": _gaoler(part, left, m)
		"e": _pall(part, left, m)
		"f": _breaking(part, left, m)
		_: _sheath(part, left, m)


# --- d: the beast is locked in his chest, and the sword is the door of the cell ------------------------

func _gaoler(part: String, left: bool, m: LowPoly) -> void:
	match part:
		"hips":
			m.paint = MAIL
			m.cone(Vector3(0, -0.24, 0), 0.30, 0.25, 0.34, 9, Vector3.ZERO, 0.84)
			m.paint = LEATHER * 1.5
			m.cone(Vector3(0, 0.02, 0), 0.285, 0.28, 0.10, 9, Vector3.ZERO, 0.86)
			m.paint = WORN  # keys, a whole ring of them
			for i: int in 5:
				m.box(Vector3(0.16 + 0.022 * i, -0.10 - 0.02 * (i % 2), 0.24 - 0.02 * i), Vector3(0.014, 0.17, 0.014), Vector3(0, 0, 0.18 * (i - 2)))
		"chest":
			m.paint = VOID
			m.stone(Vector3(0, 0.36, 0.05), Vector3(0.30, 0.31, 0.24), 0.05, 3)
			m.paint = STEEL  # the back and the flanks are whole
			for i: int in 4:
				var y := 0.06 + i * 0.145
				for j: int in 9:
					var a := 1.05 + (TAU - 2.1) * j / 8.0
					var r := 0.36 + 0.035 * sin(i * 0.9)
					m.paint = [STEEL, BLACK, STEEL, RUST * 0.8][(i * 2 + j) % 4]
					m.box(Vector3(sin(a) * r, y + 0.03, cos(a) * r * 0.86), Vector3(0.265, 0.165, 0.035), Vector3(-0.10, a, 0), 0.012)
			m.paint = STEEL  # the gate
			for i: int in 6:
				var x := (i - 2.5) * 0.098
				var z := 0.345 - 0.06 * absf(i - 2.5)
				_bone(m, Vector3(x, 0.02, z - 0.03), Vector3(x * 1.06, 0.40, z + 0.02), 0.017, 0.017, 4)
				_bone(m, Vector3(x * 1.06, 0.40, z + 0.02), Vector3(x * 0.9, 0.66, z - 0.10), 0.017, 0.015, 4)
			m.paint = BLACK
			for y: float in [0.03, 0.62]:
				_bone(m, Vector3(-0.32, y, 0.17), Vector3(0, y, 0.33 if y < 0.5 else 0.27), 0.034, 0.034, 5)
				_bone(m, Vector3(0.32, y, 0.17), Vector3(0, y, 0.33 if y < 0.5 else 0.27), 0.034, 0.034, 5)
			m.paint = LIGHT  # it looks out
			m.box(Vector3(-0.100, 0.42, 0.292), Vector3(0.125, 0.050, 0.03), Vector3(0, 0, -0.40))
			m.box(Vector3(0.100, 0.42, 0.292), Vector3(0.125, 0.050, 0.03), Vector3(0, 0, 0.40))
			m.paint = HORN  # and has got its claws through
			for i: int in 4:
				_bone(m, Vector3(-0.21 + i * 0.045, 0.21 - 0.02 * (i % 2), 0.30), Vector3(-0.20 + i * 0.048, 0.10 - 0.02 * (i % 2), 0.40), 0.020, 0.0, 4)
			m.paint = BRASS
			m.box(Vector3(0.0, 0.10, 0.375), Vector3(0.12, 0.14, 0.06))
			m.paint = VOID
			m.box(Vector3(0.0, 0.085, 0.408), Vector3(0.022, 0.055, 0.012))
			m.paint = BLACK
			m.cone(Vector3(0, 0.62, 0.02), 0.32, 0.17, 0.12, 9, Vector3.ZERO, 0.80)
			_mane(m, Vector3(0, 0.70, -0.20), Vector3(0, 0.10, -0.34), Vector3(0, 0.75, -1), 18, 0.56, 0.100, 1.7)
		"head":  # an iron bucket, bolted down, not a hole in it
			m.paint = STEEL
			m.cone(Vector3(0, -0.02, 0), 0.128, 0.142, 0.25, 8)
			m.paint = BLACK
			m.cone(Vector3(0, 0.23, 0), 0.150, 0.130, 0.04, 8).cone(Vector3(0, 0.05, 0), 0.142, 0.146, 0.035, 8)
			m.box(Vector3(0, 0.12, 0.138), Vector3(0.035, 0.24, 0.02))
			m.paint = WORN
			for i: int in 5:
				m.box(Vector3(0, 0.02 + i * 0.05, 0.152), Vector3(0.016, 0.016, 0.016))
		"thigh":
			m.paint = MAIL
			_bone(m, Vector3(0, 0.06, 0), Vector3(0, -0.50, 0), 0.165, 0.115, 7)
			_lame(m, Vector3(0, -0.36, 0.015), 0.150, 0.180, 0.25, STEEL, Vector3.ZERO, 1.0, 7)
		"shin":
			_lame(m, Vector3(0, -0.45, 0), 0.115, 0.150, 0.40, STEEL if left else BLACK, Vector3.ZERO, 1.0, 7)
			m.paint = BLACK
			m.stone(Vector3(0, 0.0, 0.04), Vector3(0.125, 0.115, 0.11), 0.05, 5)
			m.paint = RUST
			m.box(Vector3(0.03, -0.22, 0.128), Vector3(0.07, 0.16, 0.02), Vector3(0.05, 0, 0.2))
		"foot":
			m.paint = BLACK
			m.box(Vector3(0, 0.07, 0.05), Vector3(0.21, 0.14, 0.34), Vector3.ZERO, 0.03)
			m.paint = WORN
			m.box(Vector3(0, 0.045, 0.205), Vector3(0.20, 0.08, 0.06))
		"upper":
			m.paint = MAIL
			_bone(m, Vector3(0, 0.05, 0), Vector3(0, -0.46, 0), 0.150, 0.115, 7)
			var s := 1.0 if left else -1.0
			for i: int in 3:
				m.paint = STEEL if i % 2 == 0 else BLACK
				m.stone(Vector3(s * 0.04, 0.05 - 0.10 * i, 0), Vector3(0.245 - 0.025 * i, 0.15, 0.235 - 0.02 * i), 0.05, 4 + i)
			m.paint = WORN
			for i: int in 3 if left else 0:
				m.cone(Vector3(0.10, 0.12 - 0.09 * i, 0.05 - 0.05 * i), 0.055, 0.0, 0.24, 4, Vector3(0, 0, -0.7 - 0.25 * i))
		"fore":
			_lame(m, Vector3(0, -0.40, 0), 0.105, 0.145, 0.38, STEEL, Vector3.ZERO, 1.0, 7)
			m.paint = BLACK
			m.cone(Vector3(0, -0.42, 0), 0.128, 0.128, 0.06, 7).cone(Vector3(0, -0.20, 0), 0.140, 0.140, 0.04, 7)
		"fist":
			m.paint = BLACK
			m.stone(Vector3(0, -0.05, 0), Vector3(0.105, 0.115, 0.11), 0.10, 2)
			m.paint = STEEL
			m.box(Vector3(0, -0.055, 0.085), Vector3(0.17, 0.10, 0.06), Vector3.ZERO, 0.02)
		"sword":
			m.paint = LEATHER * 1.4
			_bone(m, Vector3(0, 0.30, 0), Vector3(0, -0.16, 0), 0.032, 0.036, 6)
			m.paint = WORN
			m.cone(Vector3(0, 0.30, 0), 0.055, 0.055, 0.05, 6)
			m.paint = STEEL  # frame, bars, and a plate ground to an edge
			m.slab(PackedVector2Array([Vector2(-0.25, -0.18), Vector2(0.25, -0.18), Vector2(0.25, -0.28), Vector2(-0.25, -0.28)]), 0.075)
			for x: float in [-0.215, 0.215]:
				m.box(Vector3(x, -0.48, 0), Vector3(0.07, 0.42, 0.07))
			m.paint = WORN
			for i: int in 3:
				_bone(m, Vector3((i - 1) * 0.095, -0.25, 0), Vector3((i - 1) * 0.095 + (0.05 if i == 1 else 0.0), -0.70, 0), 0.017, 0.017, 4)
			m.paint = STEEL
			m.slab(PackedVector2Array([Vector2(-0.25, -0.66), Vector2(0.25, -0.66), Vector2(0.27, -1.72), Vector2(-0.16, -2.08), Vector2(-0.25, -1.95)]), 0.055)
			m.paint = BLACK
			for y: float in [-0.76, -1.45]:
				m.box(Vector3(0, y, 0), Vector3(0.51, 0.085, 0.080))
			m.paint = WORN
			m.slab(PackedVector2Array([Vector2(0.215, -0.68), Vector2(0.285, -0.70), Vector2(0.300, -1.74), Vector2(-0.17, -2.13), Vector2(-0.16, -2.05), Vector2(0.23, -1.71)]), 0.030)
			m.paint = RUST
			for i: int in 4:
				m.box(Vector3(-0.12 + 0.08 * i, -1.0 - 0.17 * (i % 3), 0), Vector3(0.05, 0.22, 0.060), Vector3(0, 0, 0.1 * i))


# --- e: thin and tall under a pall, and the beast stands behind him with its arms round him ------------

func _pall(part: String, left: bool, m: LowPoly) -> void:
	match part:
		"hips":
			m.paint = BLACK
			m.cone(Vector3(0, -0.22, 0), 0.15, 0.115, 0.34, 8, Vector3.ZERO, 0.85)
		"chest":
			m.paint = BLACK
			_bone(m, Vector3(0, -0.02, 0), Vector3(0, 0.34, 0), 0.105, 0.160, 8)
			_bone(m, Vector3(0, 0.34, 0), Vector3(0, 0.66, 0), 0.175, 0.090, 8)
			for i: int in 5:
				_lame(m, Vector3(0, 0.00 + i * 0.075, 0), 0.124 + i * 0.013, 0.116 + i * 0.013, 0.06, STEEL if i % 2 else BLACK, Vector3.ZERO, 0.92, 8)
			m.paint = CLOTH[1]  # the pall lies on his shoulders
			m.cone(Vector3(0, 0.50, 0), 0.265, 0.110, 0.17, 9, Vector3.ZERO, 0.78)
			_mane(m, Vector3(0, 0.72, -0.12), Vector3(0, 0.30, -0.20), Vector3(0, 0.6, -1), 9, 0.26, 0.07, 1.6)
		"head":  # long, narrow, one slit, and the moon on top
			m.paint = STEEL
			_bone(m, Vector3(0, 0.12, 0), Vector3(0, 0.36, -0.015), 0.105, 0.080, 6)
			_bone(m, Vector3(0, 0.13, 0.010), Vector3(0, -0.17, 0.070), 0.105, 0.018, 6)
			m.paint = WORN
			_bone(m, Vector3(0, 0.38, 0.050), Vector3(0, 0.27, 0.095), 0.024, 0.020, 4)
			m.paint = VOID
			for x: float in [-1.0, 1.0]:
				m.box(Vector3(x * 0.045, 0.13, 0.095), Vector3(0.030, 0.16, 0.02), Vector3(0.05, x * 0.45, x * 0.10))
			m.paint = LIGHT
			m.box(Vector3(0.0, 0.12, 0.128), Vector3(0.034, 0.27, 0.02), Vector3(0.12, 0, 0))
			m.paint = CLOTH[0]
			m.cone(Vector3(0, 0.22, -0.02), 0.135, 0.095, 0.15, 8)
			var was := Vector3.ZERO
			for i: int in 13:  # horns up
				var a := -2.35 + 4.7 * i / 12.0
				var at := Vector3(sin(a) * 0.27, 0.62 - cos(a) * 0.27, -0.03)
				if i > 0:
					var thick := 0.036 * sin(PI * i / 13.0) + 0.006
					m.paint = WORN if i % 4 else STEEL
					_bone(m, was, at, thick, 0.036 * sin(PI * minf(i + 1, 12.6) / 13.0) + 0.004, 4)
				was = at
		"thigh":
			m.paint = MAIL
			_bone(m, Vector3(0, 0.04, 0), Vector3(0, -0.72, 0), 0.085, 0.060, 6)
		"shin":
			_lame(m, Vector3(0, -0.64, 0), 0.050, 0.075, 0.58, STEEL)
			m.paint = BLACK
			m.cone(Vector3(0, 0, 0.05), 0.050, 0.0, 0.12, 4, Vector3(PI / 2 - 0.4, 0, 0))
		"foot":
			m.paint = BLACK
			m.box(Vector3(0, 0.05, 0.05), Vector3(0.085, 0.09, 0.22), Vector3.ZERO, 0.02)
			m.cone(Vector3(0, 0.03, 0.14), 0.04, 0.0, 0.18, 4, Vector3(PI / 2, 0, 0))
		"upper":
			m.paint = MAIL
			_bone(m, Vector3(0, 0.04, 0), Vector3(0, -0.43, 0), 0.066, 0.048)
			_lame(m, Vector3(0, -0.10, 0), 0.105, 0.080, 0.16, STEEL)
		"fore":
			_lame(m, Vector3(0, -0.38, 0), 0.046, 0.072, 0.36, STEEL)
			m.paint = CLOTH[2]
			for i: int in 3:
				m.cone(Vector3(0, -0.12 - 0.10 * i, 0), 0.075 - 0.006 * i, 0.070 - 0.006 * i, 0.04, 6, Vector3(0.15 * (i - 1), 0, 0.1))
		"fist":
			m.paint = STEEL
			m.stone(Vector3(0, -0.04, 0), Vector3(0.050, 0.065, 0.055), 0.08, 2)
			m.paint = BLACK
			for i: int in 4:
				m.box(Vector3((i - 1.5) * 0.024, -0.060, 0.046), Vector3(0.021, 0.075, 0.034), Vector3(0.3, 0, 0))
		"sword":  # a grave marker with an edge on it
			m.paint = LEATHER
			_bone(m, Vector3(0, 0.16, 0), Vector3(0, -0.14, 0), 0.020, 0.022, 6)
			m.paint = WORN
			m.stone(Vector3(0, 0.19, 0), Vector3(0.040, 0.050, 0.040), 0.08, 4)
			_bone(m, Vector3(-0.27, -0.16, 0), Vector3(0.27, -0.16, 0), 0.024, 0.024, 4)
			for x: float in [-0.27, 0.27]:
				m.cone(Vector3(x, -0.10, 0), 0.0, 0.032, 0.0001, 4)
				_bone(m, Vector3(x, -0.08, 0), Vector3(x, -0.26, 0), 0.026, 0.0, 4)
			m.paint = STEEL
			m.slab(PackedVector2Array([Vector2(-0.050, -0.16), Vector2(0.050, -0.16), Vector2(0.036, -1.05), Vector2(0.0, -1.38), Vector2(-0.036, -1.05)]), 0.030)
			m.paint = WORN
			m.slab(PackedVector2Array([Vector2(-0.012, -0.20), Vector2(0.012, -0.20), Vector2(0.006, -1.25), Vector2(-0.006, -1.25)]), 0.040)


# --- f: it has already opened his back ----------------------------------------------------------------

func _breaking(part: String, left: bool, m: LowPoly) -> void:
	match part:
		"hips":
			m.paint = PELT * 1.2
			m.stone(Vector3(0, -0.05, 0), Vector3(0.20, 0.21, 0.175), 0.10, 3)
			m.paint = LEATHER * 1.4
			m.cone(Vector3(0, -0.03, 0), 0.205, 0.200, 0.06, 9, Vector3(0.1, 0, 0.15), 0.88)
			_mane(m, Vector3(0, 0.12, -0.13), Vector3(0, -0.12, -0.17), Vector3(0, 0.3, -1), 7, 0.32, 0.07, 0.9)
		"chest":
			m.paint = PELT * 1.25
			_bone(m, Vector3(0, -0.02, 0), Vector3(0, 0.26, 0.0), 0.155, 0.235, 8)
			_bone(m, Vector3(0, 0.26, 0.0), Vector3(0, 0.56, 0.03), 0.265, 0.130, 8)
			m.paint = STEEL  # the breastplate still holds, in front
			for i: int in 3:
				for x: float in [-1.0, 1.0]:
					m.paint = STEEL if i % 2 == 0 else BLACK
					m.box(Vector3(x * 0.10, 0.10 + i * 0.13, 0.215 + 0.02 * sin(i * 1.5)), Vector3(0.21, 0.125, 0.035), Vector3(-0.12, x * 0.42, 0), 0.02)
			for i: int in 6:  # and behind it stands open like a burst chest of drawers
				var x := -1.0 if i % 2 else 1.0
				var y := 0.10 + 0.15 * int(i / 2.0)
				m.paint = STEEL if i % 3 else WORN
				m.at = Transform3D(Basis.from_euler(Vector3(0.1, x * (PI / 2 + 0.55), x * 0.25)), Vector3(x * 0.20, y, -0.10))
				m.slab(PackedVector2Array([Vector2(-0.02, 0), Vector2(0.30, 0.10), Vector2(0.40, 0.03), Vector2(0.27, -0.06), Vector2(-0.02, -0.11)]), 0.022)
				m.at = Transform3D.IDENTITY
			m.paint = HORN  # the spine
			for i: int in 6:
				m.cone(Vector3(0, 0.02 + i * 0.095, -0.16 - 0.09 * sin(i * 0.6)), 0.045, 0.0, 0.17 + 0.05 * (i % 2), 4, Vector3(-1.15, 0, 0))
			for x: float in [-0.10, 0.10]:
				_mane(m, Vector3(x, 0.60, -0.14), Vector3(x, 0.05, -0.17), Vector3(x * 4.0, 0.75, -1), 12, 0.62, 0.095, 0.7)
			_mane(m, Vector3(-0.24, 0.52, 0.02), Vector3(0.24, 0.52, 0.02), Vector3(0, 1.0, -0.6), 8, 0.30, 0.075, 0.2)
			m.paint = BLACK
			m.cone(Vector3(0, 0.53, 0.06), 0.165, 0.150, 0.06, 9, Vector3(0.4, 0, 0))
		"head":  # the helm has split at the mouth, because the mouth got longer
			m.paint = PELT * 1.3
			m.stone(Vector3(0, 0.13, 0.0), Vector3(0.115, 0.14, 0.13), 0.10, 4)
			m.paint = STEEL
			_bone(m, Vector3(0, 0.23, -0.04), Vector3(0, 0.135, 0.205), 0.125, 0.052, 6)
			m.paint = WORN
			_bone(m, Vector3(0, 0.335, -0.02), Vector3(0, 0.185, 0.215), 0.018, 0.014, 4)
			m.paint = BLACK  # both sides of the visor swept back
			for x: float in [-1.0, 1.0]:
				_bone(m, Vector3(x * 0.10, 0.22, 0.03), Vector3(x * 0.20, 0.37, -0.24), 0.055, 0.0, 4)
				_bone(m, Vector3(x * 0.11, 0.15, 0.02), Vector3(x * 0.23, 0.18, -0.20), 0.045, 0.0, 4)
			m.paint = VOID
			_bone(m, Vector3(0, 0.075, 0.03), Vector3(0, 0.055, 0.20), 0.080, 0.045, 6)
			m.paint = PELT * 1.5  # the jaw
			_bone(m, Vector3(0, 0.02, 0.02), Vector3(0, -0.035, 0.225), 0.070, 0.030, 5)
			m.paint = Color(0.82, 0.76, 0.64)
			for x: float in [-1.0, 1.0]:
				for i: int in 4:
					m.cone(Vector3(x * (0.070 - 0.011 * i), 0.098 - 0.006 * i, 0.08 + 0.042 * i), 0.012, 0.0, 0.070 if i == 3 else 0.045, 3, Vector3(PI, 0, 0))
					m.cone(Vector3(x * (0.055 - 0.009 * i), 0.005 - 0.010 * i, 0.08 + 0.042 * i), 0.011, 0.0, 0.065 if i == 3 else 0.040, 3)
			m.paint = LIGHT
			for x: float in [-1.0, 1.0]:
				m.box(Vector3(x * 0.070, 0.192, 0.124), Vector3(0.074, 0.028, 0.03), Vector3(0, x * 0.55, x * 0.45))
		"thigh":
			m.paint = PELT * 1.2
			_bone(m, Vector3(0, 0.05, 0), Vector3(0, -0.50, 0), 0.155, 0.085, 6)
			_lame(m, Vector3(0, -0.30, 0.03), 0.120, 0.155, 0.24, STEEL if left else BLACK, Vector3(0.1, 0, 0), 1.0, 6)
			_mane(m, Vector3(0, 0, -0.10), Vector3(0, -0.42, -0.06), Vector3(0, 0, -1), 5, 0.20, 0.06, 0.6)
		"shin":
			m.paint = PELT * 1.35
			_bone(m, Vector3(0, 0.03, 0), Vector3(0, -0.50, 0), 0.090, 0.052, 6)
			_mane(m, Vector3(0, 0, -0.06), Vector3(0, -0.40, -0.04), Vector3(0, 0, -1), 5, 0.17, 0.05, 0.4)
			if left:
				m.paint = STEEL
				m.box(Vector3(0, -0.20, 0.080), Vector3(0.13, 0.32, 0.025), Vector3(0.06, 0, 0.08), 0.02)
			else:
				m.paint = LEATHER * 1.4
				for i: int in 3:
					m.cone(Vector3(0, -0.20 - i * 0.09, 0), 0.084 - i * 0.008, 0.080 - i * 0.008, 0.03, 6, Vector3(0.1, 0, 0.12))
		"foot":
			m.paint = PELT * 1.4
			m.box(Vector3(0, 0.055, 0.05), Vector3(0.15, 0.09, 0.25), Vector3.ZERO, 0.03)
			m.paint = HORN
			for i: int in 3:
				m.cone(Vector3((i - 1) * 0.052, 0.045, 0.16), 0.026, 0.0, 0.13, 4, Vector3(PI / 2 + 0.2, 0, 0))
		"upper":
			_beast_arm(m, 0.52, 0.135, 0.090)
			m.paint = STEEL if left else BLACK
			m.stone(Vector3(0.05 if left else -0.05, 0.03, 0), Vector3(0.175, 0.13, 0.17), 0.10, 4)
			m.paint = WORN
			m.cone(Vector3(0.10 if left else -0.10, 0.08, 0.0), 0.06, 0.0, 0.25, 4, Vector3(-0.3, 0, -0.8 if left else 0.8))
		"fore":
			_beast_arm(m, 0.56 if left else 0.44, 0.115, 0.075)
			if not left:  # the sword is tied to him; there is no hand that could hold it
				m.paint = STEEL
				for i: int in 4:
					m.cone(Vector3(0, -0.10 - 0.095 * i, 0), 0.135 - 0.012 * i, 0.130 - 0.012 * i, 0.045, 7, Vector3(0.12 * (i % 2), 0, 0.12))
			else:
				m.paint = BLACK
				m.cone(Vector3(0, -0.44, 0), 0.110, 0.115, 0.075, 7)
		"fist":
			_paw(m, 1.15 if left else 0.85)
		"sword":  # broken a long time ago, sharpened on stones since
			m.paint = BLACK
			m.cone(Vector3(0, 0.02, 0), 0.05, 0.05, 0.12, 5)
			_bone(m, Vector3(-0.20, -0.14, 0), Vector3(0.20, -0.08, 0), 0.032, 0.026, 5)
			m.paint = STEEL
			m.slab(PackedVector2Array([Vector2(-0.10, -0.10), Vector2(0.10, -0.10), Vector2(0.155, -0.60), Vector2(0.10, -0.72), Vector2(0.17, -0.98), Vector2(0.12, -1.25), Vector2(-0.02, -1.66), Vector2(-0.05, -1.30), Vector2(-0.12, -1.12), Vector2(-0.08, -0.80), Vector2(-0.13, -0.55)]), 0.045)
			m.paint = WORN
			m.slab(PackedVector2Array([Vector2(0.075, -0.15), Vector2(0.105, -0.15), Vector2(0.168, -0.60), Vector2(0.115, -0.72), Vector2(0.185, -0.98), Vector2(0.13, -1.27), Vector2(-0.02, -1.70), Vector2(0.08, -1.22), Vector2(0.13, -0.97), Vector2(0.07, -0.72), Vector2(0.12, -0.60)]), 0.028)
			m.paint = CLOTH[0]
			for i: int in 3:
				m.box(Vector3(0, -0.20 - 0.07 * i, 0), Vector3(0.24, 0.040, 0.066), Vector3(0, 0, 0.25 if i % 2 else -0.2))


# --- g: the sword goes through him, and that is what keeps it in ---------------------------------------

func _sheath(part: String, left: bool, m: LowPoly) -> void:
	match part:
		"hips":
			m.paint = BLACK
			m.cone(Vector3(0, -0.14, 0), 0.170, 0.128, 0.26, 9, Vector3.ZERO, 0.85)
			m.paint = LEATHER * 1.3
			m.cone(Vector3(0, 0.05, 0), 0.142, 0.138, 0.07, 9, Vector3(0, 0, 0.08), 0.88)
			m.paint = WORN
			m.box(Vector3(0, 0.085, 0.128), Vector3(0.06, 0.06, 0.02))
		"chest":
			m.paint = BLACK
			_bone(m, Vector3(0, -0.02, 0), Vector3(0, 0.24, 0), 0.118, 0.165, 8)
			_bone(m, Vector3(0, 0.24, 0.005), Vector3(0, 0.40, 0.01), 0.170, 0.210, 8)
			_bone(m, Vector3(0, 0.40, 0.01), Vector3(0, 0.56, 0.01), 0.210, 0.100, 8)
			for i: int in 4:
				_lame(m, Vector3(0, 0.00 + i * 0.062, 0), 0.134 + i * 0.013, 0.126 + i * 0.013, 0.05, STEEL if i % 2 else BLACK, Vector3.ZERO, 0.90, 8)
			for x: float in [-1.0, 1.0]:  # the breastplate opens round it like a flower
				for i: int in 4:
					var a: float = (0.35 + i * 0.75) * x
					m.paint = STEEL if i % 2 else WORN
					m.cone(Vector3(0.05 + sin(a) * 0.075, 0.29 + cos(a) * 0.085, 0.175), 0.050, 0.0, 0.17, 3, Vector3(PI / 2 - 0.9 * cos(a), 0, -0.9 * sin(a)))
			for z: float in [0.205, -0.205]:
				m.paint = VOID
				m.stone(Vector3(0.05 if z > 0 else -0.05, 0.29 if z > 0 else 0.54, z * (1.0 if z > 0 else 0.62)), Vector3(0.080, 0.100, 0.020), 0.1, 3)
				m.paint = LIGHT
				for i: int in 7:
					var a := TAU * i / 7.0 + 0.3
					var c := Vector3(0.05 if z > 0 else -0.05, 0.29 if z > 0 else 0.54, z * (1.03 if z > 0 else 0.66))
					_bone(m, c + Vector3(sin(a), cos(a), 0) * 0.050, c + Vector3(sin(a + 0.3), cos(a + 0.3), 0) * (0.11 + 0.055 * (i % 3)) - Vector3(0, 0, z * 0.10), 0.014, 0.003, 4)
			m.paint = BLACK
			m.cone(Vector3(0, 0.53, 0.02), 0.105, 0.115, 0.10, 8, Vector3(0.1, 0, 0))
			_mane(m, Vector3(-0.16, 0.52, -0.08), Vector3(0.16, 0.52, -0.08), Vector3(0, 0.8, -1), 8, 0.22, 0.06, 0.4)
		"head":  # a white face that is not his
			m.paint = HAIR * 0.75
			m.stone(Vector3(0, 0.18, -0.015), Vector3(0.112, 0.145, 0.120), 0.06, 4)
			m.paint = Color(0.66, 0.635, 0.62)
			_bone(m, Vector3(0, 0.245, 0.030), Vector3(0, 0.120, 0.045), 0.082, 0.082, 6)
			_bone(m, Vector3(0, 0.120, 0.045), Vector3(0, 0.005, 0.062), 0.082, 0.026, 6)
			m.paint = VOID
			for x: float in [-1.0, 1.0]:
				m.box(Vector3(x * 0.038, 0.165, 0.112), Vector3(0.042, 0.022, 0.03), Vector3(0, x * 0.35, x * -0.28))
			m.box(Vector3(0.036, 0.09, 0.108), Vector3(0.007, 0.13, 0.02), Vector3(0.1, 0.3, 0.12))
			m.paint = LIGHT
			m.box(Vector3(-0.038, 0.165, 0.121), Vector3(0.024, 0.014, 0.02), Vector3(0, -0.35, 0.28))
			m.box(Vector3(-0.040, 0.105, 0.112), Vector3(0.008, 0.10, 0.015), Vector3(0.1, -0.35, 0.04))
		"thigh":
			m.paint = MAIL
			_bone(m, Vector3(0, 0.04, 0), Vector3(0, -0.57, 0), 0.100, 0.066, 6)
			_lame(m, Vector3(0, -0.42, 0.012), 0.086, 0.104, 0.24, STEEL)
		"shin":
			_lame(m, Vector3(0, -0.52, 0), 0.056, 0.082, 0.46, STEEL)
			m.paint = WORN
			m.box(Vector3(0, -0.27, 0.074), Vector3(0.014, 0.40, 0.02), Vector3(0.05, 0, 0))
			m.paint = BLACK
			m.cone(Vector3(0, -0.02, 0.05), 0.058, 0.0, 0.17, 4, Vector3(0.35, 0, 0))
		"foot":
			super._shape("foot_l", m)
		"upper":
			m.paint = MAIL
			_bone(m, Vector3(0, 0.05, 0), Vector3(0, -0.43, 0), 0.078, 0.058)
			var s := 1.0 if left else -1.0
			for i: int in 3:
				_lame(m, Vector3(s * 0.01, -0.02 - i * 0.066, 0), 0.135 - 0.013 * i, 0.100 - 0.008 * i, 0.10, STEEL if i % 2 == 0 else BLACK, Vector3(0, 0, s * 0.20))
			m.paint = BLACK
			m.cone(Vector3(s * 0.07, 0.05, 0), 0.050, 0.0, 0.24, 4, Vector3(0, 0, -s * 0.55))
		"fore":  # black to the elbow, and not with paint
			m.paint = PELT * 0.9
			_bone(m, Vector3(0, 0.02, 0), Vector3(0, -0.42, 0), 0.072, 0.048, 6)
			_mane(m, Vector3(0, 0.02, -0.05), Vector3(0, -0.34, -0.035), Vector3(0, 0, -1), 6, 0.16, 0.04, 0.5)
			m.paint = LIGHT
			for i: int in 3:
				m.box(Vector3(0.012 * (1 if i % 2 else -1), -0.05 - 0.085 * i, 0.066 - 0.006 * i), Vector3(0.008, 0.085, 0.014), Vector3(0, 0, 0.35 if i % 2 else -0.35))
		"fist":
			_paw(m, 0.72)
		"sword":  # plain, straight, long: the only clean thing about him
			m.paint = LEATHER * 1.3
			_bone(m, Vector3(0, 0.24, 0), Vector3(0, -0.13, 0), 0.022, 0.025, 6)
			m.paint = WORN
			m.cone(Vector3(0, 0.23, 0), 0.030, 0.052, 0.05, 6).cone(Vector3(0, 0.28, 0), 0.052, 0.0, 0.05, 6)
			_bone(m, Vector3(0, -0.15, 0), Vector3(-0.30, -0.10, 0), 0.034, 0.018, 4)
			_bone(m, Vector3(0, -0.15, 0), Vector3(0.30, -0.10, 0), 0.034, 0.018, 4)
			m.paint = Color(0.40, 0.40, 0.45)
			m.slab(PackedVector2Array([Vector2(-0.075, -0.15), Vector2(0.075, -0.15), Vector2(0.062, -1.75), Vector2(0.0, -2.02), Vector2(-0.062, -1.75)]), 0.034)
			m.paint = LIGHT
			m.slab(PackedVector2Array([Vector2(-0.012, -0.80), Vector2(0.012, -0.80), Vector2(0.004, -1.85), Vector2(-0.004, -1.85)]), 0.044)


# --- standing ----------------------------------------------------------------------------------------

func _idle(p: Dictionary) -> void:
	_ready_k = move_toward(_ready_k, 1.0 if armed else 0.0, 0.05)
	var k := smoothstep(0.0, 1.0, _ready_k)
	var calm: Dictionary = STANCES[look][0]
	for key: String in calm:
		p[key] = (calm[key] as Vector3) + ((p[key] as Vector3) - (calm[key] as Vector3)) * k
	p["chestr"] += Vector3(2.0 * sin(_clock * 0.05), 0, 0)
	if look == "f":
		p["headr"] += Vector3(0, 5.0 * sin(_clock * 0.031), 4.0 * sin(_clock * 0.05))


func _put(p: Dictionary, _move: String, _t: float, floor_y: float) -> void:
	var here := global_transform
	arms = {"d": Vector2(0.48, 0.46), "e": Vector2(0.45, 0.43), "f": Vector2(0.50, 0.46), "g": Vector2(0.43, 0.42)}[look]
	var right := _arm(-1.0, here * (p["hr"] as Vector3))
	if look == "f":
		arms = Vector2(0.52, 0.58)
	_arm(1.0, here * (p["hl"] as Vector3))
	sword = Transform3D(_hang(Vector3.ZERO, (here.basis * (p["way"] as Vector3)).normalized(), here.basis * (p["flat"] as Vector3)).basis, right)
	match look:
		"g":  # in him, until he needs it
			var from := chest * Vector3(0.20, 0.92, -0.66)
			var stuck := _hang(from, chest * Vector3(0, 0.40, 0), chest.basis.x)
			if _ready_k < 0.5:
				sword = stuck
			else:
				sword = stuck.interpolate_with(sword, smoothstep(0.5, 0.8, _ready_k))
		"e":
			for s: Array in [["_l", 1.0, "bl"], ["_r", -1.0, "br"]]:
				var root := chest * Vector3(s[1] * 0.17, 0.52, -0.14)
				var to := here * ((p[s[2]] as Vector3) + Vector3(0, 0.012 * sin(_clock * 0.05), 0))
				var elbow := _elbow(root, to, 0.62, 0.66, chest.basis * Vector3(s[1] * 1.0, 0.25, -0.25))
				var hand := elbow + (to - elbow).normalized() * 0.66
				_parts["bupper" + s[0]].global_transform = _hang(root, elbow, chest.basis.z)
				_parts["bfore" + s[0]].global_transform = _hang(elbow, hand, chest.basis.z)
				_parts["bfist" + s[0]].global_transform = _hang(hand, hand + (hand - elbow) + Vector3.DOWN * 0.25, chest.basis.z)
	_parts["sword"].global_transform = sword
	var roots: Array = []
	for h: Array in _hang_from:
		var from: Transform3D = {"head": head, "chest": chest, "hips": hips}[h[0]]
		roots.append([from * (h[1] as Vector3), (from.basis * (h[2] as Vector3) * (h[3] as float) + Vector3.DOWN).normalized(), from.basis])
	var cores := _shins() + [[hips.origin, chest * Vector3(0, 0.40, 0), _thick]]
	if look == "e":
		cores = [[hips.origin, here * Vector3(0, 0.0, 0), 0.20], [hips.origin, chest * Vector3(0, 0.5, 0), _thick]]
	_cloth.tick(roots, cores, floor_y, _wind(), _time <= 1)
	_cloth.draw(roots)
	if look == "d":
		_chains(floor_y)


## The chains of the door hang from his fist and his shoulder.
func _chains(floor_y: float) -> void:
	var n := 0
	for run: Array in [[sword * Vector3(0, 0.33, 0), chest * Vector3(-0.30, 0.10, 0.30), 0.34, 15], [_parts["fore_l"].global_transform * Vector3(0, -0.40, 0.10), hips * Vector3(0.24, 0.02, 0.10), 0.30, 13]]:
		var was: Vector3 = run[0]
		for i: int in run[3]:
			var k: float = (i + 1.0) / run[3]
			var at := (run[0] as Vector3).lerp(run[1], k) + Vector3.DOWN * (run[2] as float) * sin(k * PI)
			at.y = maxf(at.y, floor_y + 0.03)
			var along := (at - was).normalized()
			_links.set_instance_transform(n, Transform3D(Basis.looking_at(along, Vector3.UP if absf(along.y) < 0.95 else Vector3.RIGHT).rotated(along, PI / 2 * (i % 2)), (was + at) * 0.5))
			was = at
			n += 1
	_links.visible_instance_count = n
