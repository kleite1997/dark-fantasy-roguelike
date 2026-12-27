class_name HeroTorn
extends HeroHound
## The Pierced by night. The same man, torn open: his plate burst along the ribs, his coat and hair still on him, his white
## face split over a wolf's. The sword is still in him, but the beast has half pushed it out: it stands on his back like the
## cross on a grave, and what is bare of it cuts. The harder he hunts, the further out it comes.

const LEAN: Vector3 = Vector3(-0.13, 0.16, -0.98)    # the line the sword lies on in him, towards the hilt, on all fours
const SEAT: Vector3 = Vector3(0, 0.36, -0.06)        # where it goes through him
const OUT: Vector2 = Vector2(0.86, 1.16)             # seat to grip: starving, and in full hunt
const TURNS: float = 2.0

## Rolled up round the blade, over and over, hilt outwards: whoever is in the way meets a saw.
const WHEEL: Array = [
	{"t": 0.0, "all": true},
	{"t": 6.0, "hip": Vector3(0, 0.46, -0.30), "hipr": Vector3(34, 0, 0), "chestr": Vector3(44, 0, 0), "headr": Vector3(-50, 0, 0), "hr": Vector3(-0.42, 0.08, 0.30), "hl": Vector3(0.42, 0.08, 0.34), "fl": Vector3(0.30, 0, -0.06), "fr": Vector3(-0.30, 0, -0.34)},
	{"t": 10.0, "hip": Vector3(0, 0.92, -0.16), "hipr": Vector3(40, 0, 0), "chestr": Vector3(60, 0, 0), "headr": Vector3(26, 0, 0), "hr": Vector3(-0.34, 0.60, 0.34), "hl": Vector3(0.34, 0.60, 0.34), "fl": Vector3(0.20, 0.44, 0.10), "fr": Vector3(-0.20, 0.40, 0.04)},
	{"t": 27.0, "hip": Vector3(0, 0.92, -0.16), "hipr": Vector3(40, 0, 0), "chestr": Vector3(60, 0, 0), "headr": Vector3(26, 0, 0), "hr": Vector3(-0.34, 0.60, 0.34), "hl": Vector3(0.34, 0.60, 0.34), "fl": Vector3(0.20, 0.44, 0.10), "fr": Vector3(-0.20, 0.40, 0.04)},
	{"t": 31.0, "hard": true, "hip": Vector3(0, 0.42, -0.12), "hipr": Vector3(24, 10, 0), "chestr": Vector3(48, 6, 0), "headr": Vector3(-58, -10, 0), "hr": Vector3(-0.56, 0.08, 0.62), "hl": Vector3(0.52, 0.08, 0.42), "fl": Vector3(0.40, 0, 0.16), "fr": Vector3(-0.40, 0, -0.36)},
	{"t": 37.0, "hip": Vector3(0, 0.50, -0.06), "chestr": Vector3(42, 6, 0)},
	{"t": 46.0, "all": true}]

## Out of a man on his knees and up, once, on two legs, for the whole valley. The sword goes with it as far as it will go.
const UP: Array = [
	{"t": 74.0, "hip": Vector3(0, 0.52, -0.12), "hipr": Vector3(36, 0, 0), "chestr": Vector3(54, 0, 0), "headr": Vector3(6, 0, 0), "hr": Vector3(-0.46, 0.08, 0.60), "hl": Vector3(0.46, 0.08, 0.60), "fl": Vector3(0.30, 0, 0.10), "fr": Vector3(-0.28, 0, -0.36)},
	{"t": 82.0, "hip": Vector3(0, 0.42, -0.18), "chestr": Vector3(66, 0, 0), "headr": Vector3(30, 0, 0)},
	{"t": 88.0, "hard": true, "hip": Vector3(0, 0.98, 0.02), "hipr": Vector3(-8, 0, 0), "chestr": Vector3(-22, 0, 0), "headr": Vector3(-42, 0, 0), "hr": Vector3(-1.08, 1.16, 0.12), "hl": Vector3(1.08, 1.16, 0.12), "fl": Vector3(0.32, 0, 0.20), "fr": Vector3(-0.30, 0, -0.22)},
	{"t": 95.0, "chestr": Vector3(-32, 0, 0), "headr": Vector3(-54, 0, 0), "hr": Vector3(-1.12, 1.34, -0.06), "hl": Vector3(1.12, 1.34, -0.06)},
	{"t": 110.0, "hip": Vector3(0, 0.99, 0.0), "chestr": Vector3(-35, 0, 0), "headr": Vector3(-56, 0, 0), "hr": Vector3(-1.08, 1.42, -0.04), "hl": Vector3(1.08, 1.42, -0.04)},
	{"t": 119.0, "hard": true, "hip": Vector3(0, 0.54, -0.08), "hipr": Vector3(34, 0, 0), "chestr": Vector3(46, 0, 0), "headr": Vector3(-62, 0, 0), "hr": Vector3(-0.46, 0.08, 0.68), "hl": Vector3(0.46, 0.08, 0.60), "fl": Vector3(0.34, 0, 0.12), "fr": Vector3(-0.34, 0, -0.36)},
	{"t": 140.0, "all": true}, {"t": 165.0, "all": true}]
## First light. It bucks four times, and every time the sword goes a little further back in.
const DOWN: Array = [
	{"t": 0.0, "all": true},
	{"t": 14.0, "hip": Vector3(0, 0.78, -0.10), "chestr": Vector3(20, 0, 0), "headr": Vector3(-66, 0, 0)},
	{"t": 26.0, "hard": true, "hip": Vector3(0.12, 0.52, -0.14), "chestr": Vector3(48, 16, 14), "headr": Vector3(-6, 20, 20), "hr": Vector3(-0.30, 0.10, 0.40)},
	{"t": 34.0, "hip": Vector3(0.02, 0.66, -0.10), "chestr": Vector3(18, -10, -8), "headr": Vector3(-54, 0, 0), "hr": Vector3(-0.40, 0.10, 0.60)},
	{"t": 44.0, "hard": true, "hip": Vector3(-0.10, 0.46, -0.12), "chestr": Vector3(56, -16, -10), "headr": Vector3(16, -10, 0), "hl": Vector3(0.24, 0.08, 0.40)},
	{"t": 51.0, "hip": Vector3(-0.02, 0.54, -0.12), "chestr": Vector3(28, 6, 4), "headr": Vector3(-34, 0, 0)},
	{"t": 58.0, "hard": true, "hip": Vector3(0, 0.38, -0.12), "hipr": Vector3(28, 0, 0), "chestr": Vector3(62, 0, 0), "headr": Vector3(36, 0, 0), "hr": Vector3(-0.26, 0.08, 0.50), "hl": Vector3(0.26, 0.08, 0.50)},
	{"t": 66.0, "hip": Vector3(0, 0.36, -0.10), "chestr": Vector3(66, 0, 0), "headr": Vector3(40, 0, 0)}, {"t": 80.0, "hip": Vector3(0, 0.36, -0.10), "chestr": Vector3(60, 0, 0), "headr": Vector3(32, 0, 0)}, {"t": 81.0, "all": true}]
## It goes down on its belly and the sword stays standing: a grave with its own cross.
const DIE: Array = [
	{"t": 0.0, "all": true},
	{"t": 9.0, "hard": true, "hip": Vector3(0.06, 0.86, -0.20), "hipr": Vector3(4, 10, 8), "chestr": Vector3(6, 12, 10), "headr": Vector3(-50, -16, 12), "hr": Vector3(-0.72, 0.90, 0.40), "hl": Vector3(0.60, 0.50, 0.50)},
	{"t": 26.0, "hard": true, "hip": Vector3(0, 0.50, -0.14), "hipr": Vector3(34, 0, 4), "chestr": Vector3(48, -8, -6), "headr": Vector3(-20, 10, 0), "hr": Vector3(-0.44, 0.08, 0.60), "hl": Vector3(0.46, 0.08, 0.50)},
	{"t": 50.0, "hip": Vector3(0.02, 0.62, -0.14), "hipr": Vector3(30, 0, -3), "chestr": Vector3(36, 6, 4), "headr": Vector3(-64, -8, -6)},
	{"t": 78.0, "hard": true, "hip": Vector3(0, 0.27, -0.28), "hipr": Vector3(58, 0, 3), "chestr": Vector3(30, 0, 2), "headr": Vector3(-62, 12, 22), "hr": Vector3(-0.72, 0.06, 0.66), "hl": Vector3(0.58, 0.06, 0.86), "fl": Vector3(0.48, 0, -0.52), "fr": Vector3(-0.44, 0, -0.74)},
	{"t": 130.0, "hip": Vector3(0, 0.24, -0.28), "headr": Vector3(-58, 14, 28)}, {"t": 400.0, "hip": Vector3(0, 0.24, -0.28)}]
const SINK: Array[Vector2] = [Vector2(0, 0.90), Vector2(26, 0.90), Vector2(28, 0.78), Vector2(44, 0.78), Vector2(46, 0.66), Vector2(58, 0.66), Vector2(60, 0.54), Vector2(90, 0.50)]

var kin: HeroPierced          # the man, for his shapes and colours; never drawn
var sword: Transform3D
var bare: float = 0.0         # 0 to 1: how much of the blade is out
var _hang_from: Array = []
var _glow: OmniLight3D
var _over: float = 0.0        # how far round the wheel has gone, in radians


func _build() -> void:
	kin = HeroPierced.new()
	kin.look = "g"
	kin._take_tones()
	_mat.set_shader_parameter("own", 1.3)
	_mat.set_shader_parameter("edge", 3.2)
	arms = Vector2(0.50, 0.50)
	legs = Vector2(0.50, 0.49)
	shoulders = Vector3(0.30, 0.46, 0.02)
	neck = Vector3(0, 0.62, 0.10)
	hip_wide = 0.14
	rest = REST.duplicate()
	rest["hip"] = Vector3(0, 0.70, -0.14)
	moves = {"claw_a": Keyed.new(rest, CLAW_R), "claw_b": Keyed.new(rest, Keyed.mirrored(CLAW_R)), "leap": Keyed.new(rest, LEAP), "maul": Keyed.new(rest, _maul()),
		"rise": Keyed.new(rest, UP), "fold": Keyed.new(rest, DOWN), "die": Keyed.new(rest, DIE), "wheel": Keyed.new(rest, WHEEL)}
	_add_parts(BODY)
	_add_parts(["sword"])
	for i: int in 15:  # his hair, all of it, down both sides of the neck and over the shoulders
		var row := i / 5
		var x := (i % 5 - 2) / 2.0
		_strip("head" if row == 0 else "chest", [Vector3(x * 0.09, 0.27, -0.06), Vector3(x * 0.17, 0.60, -0.10), Vector3(x * 0.25, 0.48, -0.19)][row],
			Vector3(x * 1.1, -0.35, -0.75), 10, 0.74 + 0.34 * absf(sin(i * 2.6)), 0.105, 0.012, HeroOath.HAIR * (0.95 + 0.40 * absf(sin(i * 1.3))), 0.03)
	for i: int in 10:  # his coat, what the change left of it
		var a := 0.9 + (TAU - 1.8) * i / 9.0
		var out := Vector3(sin(a), 0, cos(a))
		_strip("hips", Vector3(out.x * 0.17, 0.06, out.z * 0.15), out * 0.7 + Vector3.DOWN * 0.4, 9, 0.60 + 0.34 * absf(sin(i * 2.7)), 0.27, 0.07, kin.CLOTH[2] if i % 4 == 1 else kin.CLOTH[1] * (1.2 + 0.35 * (i % 2)), 0.02)
	for i: int in 6:
		var x := -1.0 if i % 2 else 1.0
		_strip("chest", Vector3(x * 0.19, 0.12 + 0.13 * (i / 2), -0.08), Vector3(x * 0.8, -0.5, -0.3), 7, 0.46 + 0.16 * absf(sin(i * 2.1)), 0.13, 0.02, kin.CLOTH[2] if i == 2 or i == 5 else kin.CLOTH[i % 2], 0.05)
	for i: int in 3:
		_strip("hips", Vector3(0.03 * (i - 1), 0.04, -0.15), Vector3(0.12 * (i - 1), -0.3, -1.0), 8, 0.85 + 0.12 * i, 0.13, 0.02, HeroOath.PELT * (0.9 + 0.25 * i), 0.10)
	_glow = OmniLight3D.new()
	_glow.light_color = Color(1.0, 0.10, 0.10)
	_glow.omni_range = 5.0
	_glow.top_level = true
	add_child(_glow)
	_tones(Color(1.0, 0.86, 0.84), Color(0.72, 0.12, 0.14), Color(0.20, 0.04, 0.07))


func _exit_tree() -> void:
	if kin != null:
		kin.free()
		kin = null


func _strip(part: String, at: Vector3, out: Vector3, count: int, long: float, wide: float, tip: float, tone: Color, stiff: float) -> void:
	_cloth.add(count, long, wide, tip, tone, Vector3(1, 0, 0) if absf(out.x) < 0.6 else Vector3(0.3, 0, 1), stiff)
	_hang_from.append([part, at, out.normalized()])


func _shape(id: String, m: LowPoly) -> void:
	var left := id.ends_with("_l")
	var s := 1.0 if left else -1.0
	var pelt := HeroOath.PELT * 1.35
	m.lift = 0.9
	match id.trim_suffix("_l").trim_suffix("_r"):
		"hips":
			m.paint = pelt * 1.1
			m.cone(Vector3(0, -0.17, 0), 0.185, 0.145, 0.27, 8, Vector3.ZERO, 0.88)
			m.paint = kin.LEATHER * 1.3
			m.cone(Vector3(0, 0.05, 0), 0.158, 0.152, 0.07, 9, Vector3(0, 0, 0.08), 0.90)
			kin._mane(m, Vector3(0, 0.12, -0.12), Vector3(0, -0.12, -0.15), Vector3(0, 0.3, -1), 6, 0.24, 0.05, 0.6)
		"chest":
			m.lift = 1.1
			m.paint = pelt * 1.1
			_bone(m, Vector3(0, -0.04, 0), Vector3(0, 0.22, -0.01), 0.130, 0.205, 8)
			_bone(m, Vector3(0, 0.22, -0.01), Vector3(0, 0.46, 0.0), 0.230, 0.235, 8)
			_bone(m, Vector3(0, 0.46, 0.0), Vector3(0, 0.66, 0.06), 0.225, 0.120, 8)
			for i: int in 5:  # his plate, burst off the ribs and still hanging on
				for x: float in [-1.0, 1.0]:
					m.paint = [kin.STEEL, kin.BLACK, kin.WORN][(i + (1 if x > 0 else 0)) % 3]
					m.at = Transform3D(Basis.from_euler(Vector3(0.0, x * (PI / 2 + 0.35 + 0.10 * i), x * (0.12 + 0.09 * i))), Vector3(x * (0.135 + 0.018 * i), 0.04 + 0.105 * i, 0.03))
					m.slab(PackedVector2Array([Vector2(-0.12, 0.055), Vector2(0.10, 0.075), Vector2(0.27 + 0.03 * (i % 2), 0.03), Vector2(0.12, -0.045), Vector2(-0.12, -0.055)]), 0.026)
					m.at = Transform3D.IDENTITY
			for i: int in 4:  # the breastplate, open round the point as it was round the hilt
				for x: float in [-1.0, 1.0]:
					var a: float = (0.35 + i * 0.75) * x
					m.paint = kin.STEEL if i % 2 else kin.WORN
					m.cone(Vector3(sin(a) * 0.09, 0.34 + cos(a) * 0.10, 0.205), 0.055, 0.0, 0.20, 3, Vector3(PI / 2 - 0.9 * cos(a), 0, -0.9 * sin(a)))
			for z: float in [0.232, -0.232]:
				m.paint = VOID
				m.stone(Vector3(0, 0.35, z), Vector3(0.095, 0.115, 0.022), 0.1, 3)
				m.paint = kin.LIGHT
				for i: int in 9:
					var a := TAU * i / 9.0 + 0.3
					var c := Vector3(0, 0.35, z * 1.05)
					_bone(m, c + Vector3(sin(a), cos(a), 0) * 0.055, c + Vector3(sin(a + 0.3), cos(a + 0.3), 0) * (0.14 + 0.08 * (i % 3)) - Vector3(0, 0, z * 0.14), 0.016, 0.003, 4)
			m.paint = HeroOath.HORN
			for i: int in 6:  # the spine, everywhere but where the sword is
				if i != 3:
					m.cone(Vector3(0, 0.0 + i * 0.11, -0.165 - 0.05 * sin(i * 0.6)), 0.036, 0.0, 0.15, 4, Vector3(-1.2, 0, 0))
			for x: float in [-1.0, 1.0]:
				kin._mane(m, Vector3(x * 0.10, 0.66, -0.06), Vector3(x * 0.22, 0.42, -0.16), Vector3(x * 0.6, 0.6, -1), 7, 0.30, 0.06, 0.4)
			m.paint = kin.BLACK
			m.cone(Vector3(0, 0.60, 0.05), 0.150, 0.140, 0.09, 9, Vector3(0.35, 0, 0))
		"head":  # a wolf's, coming out through the face he wore
			m.lift = 1.5
			m.paint = pelt * 1.15
			m.stone(Vector3(0, 0.16, -0.01), Vector3(0.125, 0.150, 0.140), 0.08, 4)
			_bone(m, Vector3(0, 0.15, 0.05), Vector3(0, 0.085, 0.36), 0.098, 0.046, 6)
			m.paint = pelt * 1.35  # the jaw, open a little
			_bone(m, Vector3(0, 0.055, 0.03), Vector3(0, -0.025, 0.30), 0.066, 0.028, 5)
			m.paint = VOID
			_bone(m, Vector3(0, 0.080, 0.06), Vector3(0, 0.035, 0.29), 0.070, 0.036, 5)
			m.stone(Vector3(0, 0.095, 0.385), Vector3(0.036, 0.028, 0.03), 0.05, 2)
			m.paint = Color(0.70, 0.66, 0.58)
			for x: float in [-1.0, 1.0]:
				for i: int in 4:
					m.cone(Vector3(x * (0.068 - 0.010 * i), 0.070 - 0.004 * i, 0.15 + 0.055 * i), 0.012, 0.0, 0.075 if i == 3 else 0.045, 3, Vector3(PI, 0, 0))
					m.cone(Vector3(x * (0.052 - 0.008 * i), 0.020 - 0.010 * i, 0.13 + 0.050 * i), 0.010, 0.0, 0.060 if i == 3 else 0.036, 3)
				m.paint = pelt * 0.95
				m.cone(Vector3(x * 0.090, 0.27, -0.06), 0.060, 0.0, 0.30, 4, Vector3(-0.75, 0, -x * 0.38))
				m.paint = Color(0.70, 0.66, 0.58)
			# the white face: whole on his left, broken off on his right
			m.paint = Color(0.66, 0.635, 0.62)
			_bone(m, Vector3(0.018, 0.265, 0.055), Vector3(0.024, 0.165, 0.185), 0.088, 0.072, 6)
			_bone(m, Vector3(0.024, 0.165, 0.180), Vector3(0.016, 0.128, 0.325), 0.070, 0.030, 5)
			m.cone(Vector3(0.088, 0.13, 0.11), 0.040, 0.0, 0.15, 3, Vector3(PI + 0.25, 0, -0.10))
			m.box(Vector3(-0.092, 0.225, 0.075), Vector3(0.050, 0.090, 0.060), Vector3(-0.4, -0.5, 0.5))
			m.box(Vector3(-0.070, 0.115, 0.205), Vector3(0.030, 0.050, 0.075), Vector3(0.3, -0.2, 0.5))
			m.paint = VOID
			m.box(Vector3(0.072, 0.218, 0.158), Vector3(0.062, 0.034, 0.05), Vector3(0.1, 0.55, 0.38))
			m.box(Vector3(-0.030, 0.225, 0.150), Vector3(0.011, 0.17, 0.10), Vector3(-0.85, 0.15, 0.30))
			m.paint = kin.LIGHT
			m.box(Vector3(0.078, 0.218, 0.170), Vector3(0.050, 0.020, 0.045), Vector3(0.1, 0.55, 0.38))
			m.box(Vector3(-0.078, 0.190, 0.135), Vector3(0.050, 0.026, 0.045), Vector3(0.1, -0.55, -0.42))
			m.box(Vector3(0.086, 0.150, 0.165), Vector3(0.010, 0.12, 0.016), Vector3(0.35, 0.6, 0.10))
		"thigh":
			m.paint = pelt * 1.15
			_bone(m, Vector3(0, 0.05, 0), Vector3(0, -legs.x, 0), 0.140, 0.074, 6)
			kin._lame(m, Vector3(0, -0.34, 0.02), 0.100, 0.135, 0.26, kin.STEEL if left else kin.BLACK, Vector3(0.1, 0, 0), 1.0, 6)
			kin._mane(m, Vector3(0, 0, -0.09), Vector3(0, -0.40, -0.05), Vector3(0, 0, -1), 5, 0.18, 0.05, 0.6)
		"shin":
			m.paint = pelt * 1.3
			_bone(m, Vector3(0, 0.03, 0), Vector3(0, -legs.y, 0), 0.080, 0.044, 6)
			m.paint = kin.STEEL if left else kin.WORN  # split down the calf
			m.box(Vector3(0, -0.20, 0.070), Vector3(0.12, 0.32, 0.026), Vector3(0.06, 0, 0.06 * s), 0.02)
			m.paint = kin.BLACK
			m.cone(Vector3(0, -0.02, 0.05), 0.058, 0.0, 0.20, 4, Vector3(0.45, 0, 0))
			kin._mane(m, Vector3(0, 0, -0.05), Vector3(0, -0.36, -0.03), Vector3(0, 0, -1), 5, 0.15, 0.04, 0.4)
		"foot":
			m.paint = pelt * 1.35
			m.box(Vector3(0, 0.05, 0.05), Vector3(0.14, 0.085, 0.25), Vector3.ZERO, 0.03)
			m.paint = HeroOath.HORN
			for i: int in 3:
				m.cone(Vector3((i - 1) * 0.050, 0.040, 0.16), 0.024, 0.0, 0.12, 4, Vector3(PI / 2 + 0.2, 0, 0))
		"upper":
			kin._beast_arm(m, arms.x, 0.120, 0.082)
			for i: int in 3:
				kin._lame(m, Vector3(s * 0.02, -0.01 - i * 0.075, 0), 0.165 - 0.014 * i, 0.125 - 0.008 * i, 0.11, kin.STEEL if i % 2 == 0 else kin.BLACK, Vector3(0, 0, s * 0.24))
			m.paint = kin.BLACK
			m.cone(Vector3(s * 0.09, 0.06, 0), 0.055, 0.0, 0.30, 4, Vector3(-0.3, 0, -s * 0.65))
			m.cone(Vector3(s * 0.11, -0.02, -0.03), 0.045, 0.0, 0.22, 4, Vector3(-0.5, 0, -s * 1.0))
		"fore":
			kin._beast_arm(m, arms.y, 0.100, 0.066)
			m.paint = kin.LIGHT  # the same cracks he has by day, wider
			for i: int in 4:
				m.box(Vector3(0.016 * (1 if i % 2 else -1), -0.06 - 0.085 * i, 0.092 - 0.007 * i), Vector3(0.012, 0.092, 0.018), Vector3(0, 0, 0.35 if i % 2 else -0.35))
		"fist":
			kin._paw(m, 1.10)
		"sword":
			kin._shape("sword", m)


## The wheel turns the whole of him about his middle.
func tick(move: String, t: float, speed: float, floor_y: float) -> void:
	bare = lerpf(bare, 1.0 if move == "wheel" else heat, 0.12)
	_over = smoothstep(7.0, 30.0, t) * TAU * TURNS if move == "wheel" else 0.0
	var stood := global_transform
	if _over > 0.0:
		var middle := Vector3(0, 0.98, 0.06)
		global_transform = stood * Transform3D(Basis.IDENTITY, middle) * Transform3D(Basis(Vector3.RIGHT, _over), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -middle)
	super(move, t, speed, floor_y)
	global_transform = stood


func _put(p: Dictionary, move: String, t: float, floor_y: float) -> void:
	var here := global_transform
	_arm(-1.0, here * ((p["hr"] as Vector3) + Vector3.UP * 0.05))
	_arm(1.0, here * ((p["hl"] as Vector3) + Vector3.UP * 0.05))
	for side: Array in [["fist_r", 0.10], ["fist_l", -0.10]]:  # flat on the ground when it carries him
		var paw: Transform3D = _parts[side[0]].global_transform
		var on := 1.0 - smoothstep(0.16, 0.42, paw.origin.y - floor_y)
		if on > 0.0 and _over == 0.0:
			var ahead := (-paw.basis.y).slerp((here.basis * Vector3(-side[1], -0.10, 1.0)).normalized(), on * 0.92)
			_parts[side[0]].global_transform = _hang(paw.origin, paw.origin + ahead, here.basis.y.slerp(chest.basis.z, 0.3) if on > 0.5 else chest.basis.z)
	# running, the wind and its own weight lay it back; it rocks a little with every stride, because he is not a scabbard
	var lean := (LEAN + Vector3(0.05 * sin(_stride * 1.15), -0.62 * _run + 0.05 * cos(_stride * 1.15), 0)).normalized()
	var out := lerpf(OUT.x, OUT.y, bare)
	if move == "rise":
		out = lerpf(lerpf(0.62, 1.28, smoothstep(85.0, 90.0, t)), out, smoothstep(112.0, 124.0, t))
	elif move == "fold":
		for i: int in SINK.size() - 1:
			if t >= SINK[i].x:
				out = lerpf(SINK[i].y, SINK[i + 1].y, clampf((t - SINK[i].x) / (SINK[i + 1].x - SINK[i].x), 0.0, 1.0))
	sword = _hang(chest * (SEAT + lean * out), chest * SEAT, chest.basis.x)
	_parts["sword"].global_transform = sword
	var left := 1.0 - 0.95 * smoothstep(30.0, 130.0, t) if move == "die" else 1.0
	_mat.set_shader_parameter("heat", (1.5 + 1.1 * bare + 0.12 * sin(_clock * 0.11)) * left)
	_glow.global_position = chest * Vector3(0, 0.36, -0.75) + Vector3.UP * 0.5
	_glow.light_energy = (1.1 + 1.0 * bare) * left
	var roots: Array = []
	for h: Array in _hang_from:
		var from: Transform3D = {"head": head, "chest": chest, "hips": hips}[h[0]]
		roots.append([from * (h[1] as Vector3), Vector3.DOWN if _time <= 1 else (from.basis * (h[2] as Vector3) + Vector3.DOWN * 1.3).normalized(), from.basis])
	_cloth.tick(roots, _shins() + [[hips.origin, chest * Vector3(0, 0.40, 0), 0.19]], floor_y, _wind(), _time <= 1)
	_cloth.draw(roots)
	var tip_r: Vector3 = _parts["fist_r"].global_transform * Vector3(0, -0.34, 0.12)
	var tip_l: Vector3 = _parts["fist_l"].global_transform * Vector3(0, -0.34, 0.12)
	if move == "claw_a" and t >= 2.0 and t <= 6.0 or move == "leap" and t >= 20.0 and t <= 23.0 or move == "maul" and (t >= 20.0 and t <= 24.0 or t >= 36.0 and t <= 40.0):
		_stroke(tip_r, Vector3.UP * 0.18, _parts["fist_r"].global_position, 6)
	elif move == "claw_b" and t >= 2.0 and t <= 6.0 or move == "maul" and t >= 28.0 and t <= 32.0:
		_stroke(tip_l, Vector3.UP * 0.18, _parts["fist_l"].global_position, 6)
	elif move == "wheel" and t >= 8.0 and t <= 30.0:
		_stroke(sword * Vector3(0, 0.26, 0), sword.basis.x * 0.16, chest * SEAT, 12)
