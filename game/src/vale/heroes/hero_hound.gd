class_name HeroHound
extends HeroRig
## The Hound: a man they muzzled and kept on a chain until he answered to it. Runs on his hands.

const HIDE: Color = Color(0.49, 0.47, 0.47)
const SCAR: Color = Color(0.45, 0.27, 0.26)
const MANE: Color = Color(0.17, 0.15, 0.175)
const STRAP: Color = Color(0.27, 0.19, 0.15)
const CLAW: Color = Color(0.80, 0.75, 0.62)
const COAL: Color = Color(1.0, 0.24, 0.08, 0.0)

const REST: Dictionary = {
	"hip": Vector3(0, 0.62, -0.10), "hipr": Vector3(26, 0, 0), "chestr": Vector3(38, 0, 0), "headr": Vector3(-52, 0, 0),
	"fl": Vector3(0.30, 0, 0.10), "fr": Vector3(-0.32, 0, -0.34), "hr": Vector3(-0.36, 0.10, 0.62), "hl": Vector3(0.40, 0.10, 0.46)}

const CLAW_R: Array = [
	{"t": 0.0, "all": true},
	{"t": 2.0, "hip": Vector3(0, 0.74, 0.02), "hipr": Vector3(8, -28, 0), "chestr": Vector3(12, -34, -10), "headr": Vector3(-14, 52, 0), "hr": Vector3(-0.86, 1.42, -0.05), "hl": Vector3(0.42, 0.62, 0.62)},
	{"t": 5.0, "hard": true, "hip": Vector3(0.02, 0.60, 0.30), "hipr": Vector3(28, 26, 0), "chestr": Vector3(34, 38, 8), "headr": Vector3(-44, -46, 0), "hr": Vector3(0.46, 0.62, 0.98), "hl": Vector3(0.56, 0.72, -0.20), "fr": Vector3(-0.24, 0, 0.54), "fl": Vector3(0.30, 0, -0.34)},
	{"t": 8.0, "hr": Vector3(0.58, 0.44, 0.72), "chestr": Vector3(36, 44, 8)},
	{"t": 15.0, "all": true}]

const LEAP: Array = [
	{"t": 0.0, "all": true},
	{"t": 4.0, "hip": Vector3(0, 0.44, -0.34), "hipr": Vector3(40, 0, 0), "chestr": Vector3(36, 0, 0), "headr": Vector3(-66, 0, 0), "hr": Vector3(-0.34, 0.08, 0.36), "hl": Vector3(0.34, 0.08, 0.36), "fl": Vector3(0.26, 0, -0.10), "fr": Vector3(-0.26, 0, -0.30)},
	{"t": 8.0, "hip": Vector3(0, 0.72, 0.0), "hipr": Vector3(48, 0, 0), "chestr": Vector3(20, 0, 0), "headr": Vector3(-54, 0, 0), "hr": Vector3(-0.42, 1.34, 0.92), "hl": Vector3(0.42, 1.34, 0.92), "fl": Vector3(0.18, 0.18, -0.86), "fr": Vector3(-0.20, 0.10, -0.94)},
	{"t": 13.0, "hip": Vector3(0, 0.76, 0.0), "hipr": Vector3(30, 0, 0), "chestr": Vector3(-14, 0, 0), "headr": Vector3(-16, 0, 0), "hr": Vector3(-0.72, 1.62, 0.44), "hl": Vector3(0.72, 1.62, 0.44), "fl": Vector3(0.24, 0.40, 0.10), "fr": Vector3(-0.24, 0.34, 0.02)},
	{"t": 17.0, "hard": true, "hip": Vector3(0, 0.56, 0.20), "hipr": Vector3(44, 0, 0), "chestr": Vector3(44, 0, 0), "headr": Vector3(-40, 0, 0), "hr": Vector3(-0.26, 0.72, 0.96), "hl": Vector3(0.26, 0.72, 0.96), "fl": Vector3(0.34, 0, 0.30), "fr": Vector3(-0.34, 0, 0.16)},
	{"t": 20.0, "chestr": Vector3(50, 0, 0), "headr": Vector3(-30, 0, 0), "hr": Vector3(-0.24, 0.62, 0.92), "hl": Vector3(0.24, 0.62, 0.92)},
	{"t": 23.0, "hard": true, "hip": Vector3(0, 0.66, 0.02), "chestr": Vector3(6, 10, 0), "headr": Vector3(-20, -14, 14), "hr": Vector3(-0.90, 1.00, 0.30), "hl": Vector3(0.90, 1.06, 0.30)},
	{"t": 31.0, "all": true}]

## Up on his feet for the only time, and the whole valley hears it. Then down on all fours.
const RISE: Array = [
	{"t": 50.0, "hip": Vector3(0, 0.50, -0.14), "hipr": Vector3(36, 0, 0), "chestr": Vector3(56, 0, 0), "headr": Vector3(6, 0, 0), "hr": Vector3(-0.46, 0.08, 0.60), "hl": Vector3(0.46, 0.08, 0.60), "fl": Vector3(0.28, 0, 0.0), "fr": Vector3(-0.28, 0, -0.30)},
	{"t": 54.0, "hip": Vector3(0, 0.44, -0.16), "chestr": Vector3(62, 0, 0), "headr": Vector3(24, 0, 0)},
	{"t": 60.0, "hard": true, "hip": Vector3(0, 0.90, 0.02), "hipr": Vector3(-10, 0, 0), "chestr": Vector3(-26, 0, 0), "headr": Vector3(-46, 0, 0), "hr": Vector3(-0.98, 1.10, 0.10), "hl": Vector3(0.98, 1.10, 0.10), "fl": Vector3(0.28, 0, 0.18), "fr": Vector3(-0.28, 0, -0.18)},
	{"t": 66.0, "chestr": Vector3(-34, 0, 0), "headr": Vector3(-54, 0, 0), "hr": Vector3(-1.02, 1.22, -0.06), "hl": Vector3(1.02, 1.22, -0.06)},
	{"t": 74.0, "hip": Vector3(0, 0.92, 0.0), "chestr": Vector3(-36, 0, 0), "headr": Vector3(-56, 0, 0), "hr": Vector3(-1.0, 1.30, -0.04), "hl": Vector3(1.0, 1.30, -0.04)},
	{"t": 82.0, "hard": true, "hip": Vector3(0, 0.50, -0.06), "hipr": Vector3(34, 0, 0), "chestr": Vector3(46, 0, 0), "headr": Vector3(-62, 0, 0), "hr": Vector3(-0.44, 0.08, 0.66), "hl": Vector3(0.44, 0.08, 0.60), "fl": Vector3(0.32, 0, 0.12), "fr": Vector3(-0.32, 0, -0.34)},
	{"t": 100.0, "all": true}, {"t": 120.0, "all": true}]
## First light takes it out of him.
const FOLD: Array = [
	{"t": 0.0, "all": true},
	{"t": 14.0, "hard": true, "hip": Vector3(0.10, 0.50, -0.14), "chestr": Vector3(48, 16, 14), "headr": Vector3(-6, 20, 20), "hr": Vector3(-0.30, 0.10, 0.40)},
	{"t": 19.0, "hip": Vector3(0.02, 0.62, -0.10), "chestr": Vector3(20, -10, -8), "headr": Vector3(-50, 0, 0), "hr": Vector3(-0.40, 0.10, 0.60)},
	{"t": 24.0, "hard": true, "hip": Vector3(-0.08, 0.44, -0.12), "chestr": Vector3(56, -16, -10), "headr": Vector3(16, -10, 0), "hl": Vector3(0.24, 0.08, 0.40)},
	{"t": 34.0, "hard": true, "hip": Vector3(0, 0.36, -0.12), "hipr": Vector3(28, 0, 0), "chestr": Vector3(62, 0, 0), "headr": Vector3(36, 0, 0), "hr": Vector3(-0.26, 0.08, 0.50), "hl": Vector3(0.26, 0.08, 0.50)},
	{"t": 50.0, "hip": Vector3(0, 0.34, -0.10), "chestr": Vector3(60, 0, 0), "headr": Vector3(32, 0, 0)}, {"t": 51.0, "all": true}]

var heat: float = 0.0
var _coals: Array[MeshInstance3D] = []
var _tips: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]


## On the back of something too big to bring down at once: holds on, and tears.
static func _maul() -> Array:
	var keys: Array = LEAP.slice(0, 4)
	var hold := {"hip": Vector3(0, 0.62, 0.02), "hipr": Vector3(10, 0, 0), "chestr": Vector3(20, 0, 0), "headr": Vector3(-8, 0, 0), "hr": Vector3(-0.40, 1.34, 0.72), "hl": Vector3(0.40, 1.34, 0.72), "fl": Vector3(0.36, 0.24, 0.42), "fr": Vector3(-0.36, 0.10, 0.42)}
	keys.append(hold.merged({"t": 17.0, "hard": true}))
	for i: int in 3:
		var s := 1.0 if i % 2 == 0 else -1.0
		var t := 23.0 + 8.0 * i
		keys.append(hold.merged({"t": t - 4.0, "chestr": Vector3(-16, -26.0 * s, 0), "headr": Vector3(-26, -10.0 * s, 0), ("hr" if s > 0.0 else "hl"): Vector3(-0.72 * s, 1.92, 0.10)}, true))
		keys.append(hold.merged({"t": t, "hard": true, "hip": Vector3(0, 0.62, 0.14), "chestr": Vector3(34, 26.0 * s, 0), "headr": Vector3(18, 12.0 * s, 16.0 * s), ("hr" if s > 0.0 else "hl"): Vector3(0.20 * s, 0.96, 0.86)}, true))
	keys.append(hold.merged({"t": 45.0, "hip": Vector3(0, 0.52, 0.10)}, true))
	keys.append({"t": 50.0, "hip": Vector3(0, 0.80, -0.16), "hipr": Vector3(-20, 0, 0), "chestr": Vector3(-10, 0, 0), "headr": Vector3(10, 0, 0), "hr": Vector3(-0.80, 1.20, 0.30), "hl": Vector3(0.80, 1.20, 0.30), "fl": Vector3(0.24, 0.30, 0.46), "fr": Vector3(-0.24, 0.26, 0.36)})
	keys.append({"t": 56.0, "hard": true, "hip": Vector3(0, 0.46, -0.20), "hipr": Vector3(36, 0, 0), "chestr": Vector3(40, 0, 0), "headr": Vector3(-62, 0, 0), "hr": Vector3(-0.40, 0.08, 0.60), "hl": Vector3(0.40, 0.08, 0.60), "fl": Vector3(0.36, 0, 0.06), "fr": Vector3(-0.36, 0, -0.30)})
	keys.append({"t": 60.0, "all": true})
	return keys


func _build() -> void:
	arms = Vector2(0.46, 0.45)
	rest = REST
	moves = {"claw_a": Keyed.new(rest, CLAW_R), "claw_b": Keyed.new(rest, Keyed.mirrored(CLAW_R)), "leap": Keyed.new(rest, LEAP), "maul": Keyed.new(rest, _maul()), "rise": Keyed.new(rest, RISE), "fold": Keyed.new(rest, FOLD)}
	_add_parts(BODY)
	for i: int in 2:
		var m := LowPoly.new()
		m.paint = COAL
		if i == 0:  # eyes behind the muzzle
			for x: float in [-0.055, 0.055]:
				m.box(Vector3(x, 0.17, 0.165), Vector3(0.045, 0.028, 0.03), Vector3(0, 0, x * 5.0))
		else:  # what burns between his ribs while he hunts
			for k: int in 4:
				for x: float in [-1.0, 1.0]:
					m.box(Vector3(x * 0.13, 0.12 + k * 0.085, 0.215 + 0.012 * k), Vector3(0.13, 0.022, 0.03), Vector3(0, x * 0.5, x * 0.25))
		_coals.append(_node(m.mesh()))
	for i: int in 13:  # the mane: shoulders, nape, spine
		_cloth.add(5, 0.44 + 0.22 * absf(sin(i * 2.1)), 0.17, 0.02, MANE if i % 3 else Color(0.25, 0.22, 0.24), Vector3(1, 0, 0.3 * sin(i)), 0.045)
	for i: int in 8:
		_cloth.add(4, 0.34 + 0.16 * (i % 2), 0.20, 0.04, STRAP if i % 2 else MANE, Vector3(cos(TAU * i / 8.0), 0, -sin(TAU * i / 8.0)), 0.10)
	for i: int in 3:  # a tail, or what was left of the pelt
		_cloth.add(7, 0.74 + 0.10 * i, 0.13, 0.03, MANE if i else Color(0.30, 0.27, 0.29), Vector3(1, 0, 0.5 * (i - 1)), 0.09)
	_cloth.add(12, 1.5, 0.055, 0.075, IRON, Vector3(1, 0, 0), 0.0)
	_tones(Color(1.0, 0.95, 0.88), Color(0.86, 0.22, 0.14), Color(0.30, 0.06, 0.08))


func _shape(id: String, m: LowPoly) -> void:
	match id.trim_suffix("_l").trim_suffix("_r"):
		"hips":
			m.lift = 0.6
			m.paint = MANE
			m.cone(Vector3(0, -0.16, 0), 0.20, 0.17, 0.24, 7, Vector3.ZERO, 0.85)
			m.paint = STRAP
			m.cone(Vector3(0, 0.03, 0), 0.195, 0.19, 0.06, 8, Vector3.ZERO, 0.88)
		"chest":
			m.lift = 0.9
			m.paint = HIDE
			_bone(m, Vector3(0, -0.04, 0), Vector3(0, 0.26, -0.02), 0.145, 0.24, 7)
			_bone(m, Vector3(0, 0.24, -0.02), Vector3(0, 0.52, 0.02), 0.27, 0.20, 7)
			m.stone(Vector3(0.33, 0.45, 0.0), Vector3(0.17, 0.16, 0.17), 0.14, 6)
			m.stone(Vector3(-0.33, 0.45, 0.0), Vector3(0.17, 0.16, 0.17), 0.14, 3)
			for i: int in 6:  # the spine shows
				m.cone(Vector3(0, 0.0 + i * 0.09, -0.19 - 0.012 * i), 0.045, 0.0, 0.10, 4, Vector3(-1.3, 0, 0))
			for k: int in 4:
				for x: float in [-1.0, 1.0]:
					m.box(Vector3(x * 0.13, 0.16 + k * 0.085, 0.205 + 0.012 * k), Vector3(0.20, 0.045, 0.05), Vector3(0, x * 0.5, x * 0.25))
			m.paint = SCAR
			m.box(Vector3(0.10, 0.30, -0.255), Vector3(0.05, 0.40, 0.03), Vector3(0.1, 0, 0.5))
			m.box(Vector3(-0.08, 0.28, -0.255), Vector3(0.04, 0.34, 0.03), Vector3(0.1, 0, 0.4))
			m.paint = STRAP
			m.box(Vector3(0, 0.24, 0.0), Vector3(0.52, 0.07, 0.50), Vector3(0, 0, 0.45))
			m.paint = IRON  # the collar was closed hot
			m.cone(Vector3(0, 0.51, 0.05), 0.165, 0.15, 0.10, 9, Vector3(0.25, 0, 0))
			for i: int in 6:
				var a := TAU * i / 6.0
				m.cone(Vector3(sin(a) * 0.155, 0.56, 0.06 + cos(a) * 0.155), 0.026, 0.0, 0.11, 4, Vector3(PI / 2 * cos(a), 0, -PI / 2 * sin(a)))
		"head":
			m.lift = 1.2
			m.paint = HIDE
			m.stone(Vector3(0, 0.15, 0.02), Vector3(0.135, 0.17, 0.155), 0.10, 4)
			m.paint = MANE
			m.stone(Vector3(0, 0.23, -0.04), Vector3(0.155, 0.13, 0.17), 0.22, 8)
			for x: float in [-1.0, 1.0]:  # ears, now
				m.cone(Vector3(x * 0.105, 0.29, -0.05), 0.065, 0.0, 0.27, 4, Vector3(-0.55, 0, -x * 0.42))
				m.stone(Vector3(x * 0.13, 0.12, -0.03), Vector3(0.055, 0.15, 0.12), 0.24, 5)
			m.paint = VOID
			_bone(m, Vector3(0, 0.03, 0.08), Vector3(0, -0.01, 0.30), 0.075, 0.05, 6)
			m.paint = MANE  # the face has grown into the iron that was made for it
			_bone(m, Vector3(0, 0.15, 0.06), Vector3(0, 0.075, 0.36), 0.095, 0.050, 6)
			m.paint = VOID
			m.stone(Vector3(0, 0.085, 0.385), Vector3(0.036, 0.028, 0.03), 0.05, 2)
			m.paint = CLAW
			for x: float in [-1.0, 1.0]:
				for i: int in 4:
					m.cone(Vector3(x * (0.066 - 0.008 * i), 0.055, 0.17 + 0.05 * i), 0.012, 0.0, 0.065 if i == 3 else 0.045, 3, Vector3(PI, 0, 0))
			m.paint = IRON  # the muzzle
			m.box(Vector3(0, 0.125, 0.155), Vector3(0.25, 0.035, 0.05))
			m.box(Vector3(0, 0.03, 0.31), Vector3(0.13, 0.13, 0.025))
			m.box(Vector3(0, 0.23, 0.13), Vector3(0.03, 0.22, 0.03), Vector3(-0.3, 0, 0))
			m.paint = EDGE
			for i: int in 5:
				var a := -1.5 + i * 0.75
				_bone(m, Vector3(sin(a) * 0.125, 0.06 + cos(a) * 0.055, 0.11), Vector3(sin(a) * 0.07, 0.03 + cos(a) * 0.055, 0.32), 0.015, 0.015, 4)
			for i: int in 5:
				m.cone(Vector3((i - 2) * 0.026, 0.045, 0.325), 0.012, 0.0, 0.055, 3, Vector3(PI * (0.9 if i % 2 else 0.1), 0, 0))
		"thigh":
			m.lift = 0.6
			m.paint = MANE
			_bone(m, Vector3(0, 0.04, 0), Vector3(0, -THIGH, 0), 0.135, 0.085)
		"shin":
			m.lift = 0.35
			m.paint = HIDE
			_bone(m, Vector3(0, 0.02, 0), Vector3(0, -SHIN, 0), 0.085, 0.055)
			m.paint = STRAP
			for i: int in 3:
				m.cone(Vector3(0, -0.14 - i * 0.10, 0), 0.085 - i * 0.008, 0.08 - i * 0.008, 0.055, 6, Vector3(0.1 * (i - 1), 0, 0.12))
		"foot":
			m.paint = HIDE
			m.box(Vector3(0, 0.05, 0.05), Vector3(0.12, 0.08, 0.24), Vector3.ZERO, 0.02)
			m.paint = CLAW
			for i: int in 3:
				m.cone(Vector3((i - 1) * 0.04, 0.035, 0.16), 0.02, 0.0, 0.08, 3, Vector3(PI / 2, 0, 0))
		"upper":
			m.lift = 1.0
			m.paint = HIDE
			_bone(m, Vector3(0, 0.05, 0), Vector3(0, -0.46, 0), 0.115, 0.075)
			m.paint = MANE
			for i: int in 5:
				m.cone(Vector3(0.05 * (i % 3 - 1), -0.04 - 0.06 * i, -0.075), 0.055, 0.0, 0.17, 4, Vector3(-2.5, 0, 0.25 * (i % 3 - 1)))
			m.paint = SCAR
			m.box(Vector3(0.0, -0.20, 0.085), Vector3(0.10, 0.03, 0.03), Vector3(0, 0, 0.4)).box(Vector3(0.0, -0.27, 0.08), Vector3(0.10, 0.03, 0.03), Vector3(0, 0, 0.3))
		"fore":
			m.lift = 0.7
			m.paint = HIDE
			_bone(m, Vector3(0, 0.03, 0), Vector3(0, -0.45, 0), 0.085, 0.06)
			m.paint = MANE
			for i: int in 5:
				m.cone(Vector3(0.045 * (i % 3 - 1), -0.03 - 0.065 * i, -0.055), 0.05, 0.0, 0.17, 4, Vector3(-2.6, 0, 0.3 * (i % 3 - 1)))
			m.paint = IRON
			m.cone(Vector3(0, -0.41, 0), 0.085, 0.09, 0.12, 7)
			if id.ends_with("_r"):
				m.box(Vector3(0, -0.29, 0.10), Vector3(0.03, 0.10, 0.03))
				m.box(Vector3(0, -0.22, 0.10), Vector3(0.08, 0.03, 0.03))
		"fist":
			m.lift = 0.3
			m.paint = HIDE
			m.stone(Vector3(0, -0.04, 0.01), Vector3(0.075, 0.07, 0.065), 0.12, 2)
			m.paint = CLAW
			ValeFoes._claws(m, Vector3(0, -0.06, 0.02), Vector3(0, -1.0, 0.25), 0.30, 0.026)


## A gallop: hands and feet in turns, the back opening and closing.
func _walk(p: Dictionary) -> void:
	if _run < 0.02:
		return
	var k := minf(1.0, _run * 1.3)
	var beat := _stride * 1.15
	var open := sin(beat)
	p["hip"] = (p["hip"] as Vector3).lerp(Vector3(0, 0.62 + 0.10 * cos(beat), -0.16), k)
	p["hipr"] = (p["hipr"] as Vector3).lerp(Vector3(44 - 16 * open, 0, 4 * sin(beat * 0.5)), k)
	p["chestr"] = (p["chestr"] as Vector3).lerp(Vector3(30 + 14 * open, 0, 0), k)
	p["headr"] = (p["headr"] as Vector3).lerp(Vector3(-66 + 6 * open, 0, 0), k)
	for s: Array in [["hl", 0.0, 0.26], ["hr", 0.55, -0.26]]:
		var a: float = beat + s[1]
		p[s[0]] = (p[s[0]] as Vector3).lerp(Vector3(s[2], 0.10 + maxf(0.0, cos(a)) * 0.42, 0.66 + sin(a) * 0.52), k)
	for s: Array in [["fl", PI, 0.20], ["fr", PI + 0.5, -0.20]]:
		var a: float = beat + s[1]
		p[s[0]] = (p[s[0]] as Vector3).lerp(Vector3(s[2], maxf(0.0, cos(a)) * 0.34, -0.16 + sin(a) * 0.52), k)


func _dodge(p: Dictionary, k: float) -> void:
	super(p, k)
	var deep := sin(k * PI)
	p["hr"] = (p["hr"] as Vector3).lerp(Vector3(-0.34, 0.12, 0.86), deep)
	p["hl"] = (p["hl"] as Vector3).lerp(Vector3(0.34, 0.16, 0.74), deep)


## Breath through iron.
func _idle(p: Dictionary) -> void:
	p["chestr"] += Vector3(3.0 * sin(_clock * 0.16), 0, 0)
	p["headr"] += Vector3(0, 14.0 * sin(_clock * 0.05) * maxf(0.0, sin(_clock * 0.021)), 0)


func _put(p: Dictionary, move: String, t: float, floor_y: float) -> void:
	var here := global_transform
	_arm(-1.0, here * (p["hr"] as Vector3))
	_arm(1.0, here * (p["hl"] as Vector3))
	_coals[0].global_transform = head
	_coals[1].global_transform = chest.scaled_local(Vector3(1, 1, lerpf(0.88, 1.06, heat)))
	var roots: Array = []
	for i: int in 13:
		var row := i / 5
		var x := (i % 5 - 2) * 0.13
		var from := [Vector3(x, 0.58, -0.10), Vector3(x * 1.3, 0.46, -0.22), Vector3(x * 0.8, 0.30, -0.22)][row] as Vector3
		roots.append([chest * from, (chest.basis * Vector3(x * 1.6, -0.45, -0.75)).normalized(), chest.basis])
	roots += _ring(hips, 8, Vector3(0, -0.02, 0), 0.19, 0.17, 0.35)
	for i: int in 3:
		roots.append([hips * Vector3(0.03 * (i - 1), 0.02, -0.17), (hips.basis * Vector3(0.12 * (i - 1) + 0.25 * sin(_time * 0.06), -0.35, -1.0)).normalized(), hips.basis])
	roots.append([chest * Vector3(0, 0.54, -0.12), (Vector3.DOWN - here.basis.z * 0.4).normalized(), here.basis])
	_cloth.tick(roots, _shins(), floor_y, _wind(), _time <= 1)
	_cloth.draw(roots)
	var tip_r: Vector3 = _parts["fist_r"].global_transform * Vector3(0, -0.30, 0.08)
	var tip_l: Vector3 = _parts["fist_l"].global_transform * Vector3(0, -0.30, 0.08)
	if move == "claw_a" and t >= 2.0 and t <= 6.0 or move == "leap" and t >= 20.0 and t <= 23.0 or move == "maul" and (t >= 20.0 and t <= 24.0 or t >= 36.0 and t <= 40.0):
		_stroke(tip_r, Vector3.UP * 0.16, _parts["fist_r"].global_position, 6)
	elif move == "claw_b" and t >= 2.0 and t <= 6.0 or move == "maul" and t >= 28.0 and t <= 32.0:
		_stroke(tip_l, Vector3.UP * 0.16, _parts["fist_l"].global_position, 6)
