class_name HeroGleaner
extends KnightRig
## The Gleaner. After every battle he walked the field and took what was left, off whoever was left. One of them was not dead
## yet, and bit him. Beaked helm, one arm in bandages, a fork on a pole for lifting bodies, a weight on a chain.

const RED: Color = Color(0.355, 0.155, 0.160)
const LINEN: Color = Color(0.50, 0.455, 0.405)
const SOOT: Color = Color(0.185, 0.175, 0.185)

var _ball: Tether = Tether.new([0.034, 0.034, 0.034, 0.034, 0.034, 0.034, 0.034, 0.034, 0.034, 0.034], 0.15)   # the chain, the weight at its end
var _links_at: Array[MeshInstance3D] = []

## Nightfall. It starts where he was bitten. He holds the arm up and watches it come.
const DUSK: Dictionary = {
	"hip": [[0, Vector3(0.02, 1.295, 0.0)], [18, Vector3(0.02, 1.27, -0.02)], [34, Vector3(0.06, 1.18, -0.05), true], [48, Vector3(0, 1.06, -0.04)], [58, Vector3(-0.06, 1.14, -0.05), true], [72, Vector3(0, 0.92, -0.10)], [79, Vector3(0, 0.98, -0.12), true], [90, Vector3(0, 0.88, -0.12)], [104, Vector3(0, 0.88, -0.12)]],
	"hipr": [[0, Vector3(5, -10, -3)], [34, Vector3(-6, -16, 6), true], [48, Vector3(22, 0, 0)], [58, Vector3(-4, 14, -6), true], [72, Vector3(34, 0, 0)], [104, Vector3(40, 0, 0)]],
	"chestr": [[0, Vector3(13, 4, 5)], [18, Vector3(20, -14, 0)], [30, Vector3(24, -16, 0)], [34, Vector3(-18, -34, 16), true], [48, Vector3(44, 6, 0)], [58, Vector3(-14, 32, -16), true], [72, Vector3(48, 0, 0)], [79, Vector3(14, -12, 8), true], [90, Vector3(46, 0, 0)], [104, Vector3(38, 0, 0)]],
	"headr": [[0, Vector3(8, 6, -4)], [18, Vector3(14, -24, -8)], [30, Vector3(18, -26, -10)], [34, Vector3(-30, 24, 16), true], [48, Vector3(16, 0, 0)], [58, Vector3(-36, -20, -14), true], [72, Vector3(14, 0, 0)], [79, Vector3(-38, 14, 8), true], [90, Vector3(6, 0, 0)], [96, Vector3(-34, -10, -10), true], [104, Vector3(-20, 0, 0)]],
	"hr": [[0, Vector3(-0.58, 1.12, 0.16)], [18, Vector3(-0.44, 1.32, 0.48)], [30, Vector3(-0.42, 1.38, 0.48)], [34, Vector3(-0.98, 1.62, 0.05), true], [48, Vector3(-0.60, 0.80, 0.52)], [72, Vector3(-0.56, 0.52, 0.56)]],
	"way": [[0, Vector3(-0.62, -0.72, 0.34)], [18, Vector3(-0.52, 0.55, 0.62)], [30, Vector3(-0.52, 0.60, 0.60)], [36, Vector3(-0.85, 0.10, 0.4)], [48, Vector3(-0.5, -0.5, 0.7)]],
	"hl": [[0, Vector3(0.56, 0.98, 0.14)], [18, Vector3(-0.10, 1.12, 0.40)], [30, Vector3(-0.12, 1.16, 0.42)], [36, Vector3(0.50, 1.10, 0.40)], [52, Vector3(0.30, 1.0, 0.50)], [58, Vector3(0.98, 1.62, 0.02), true], [72, Vector3(0.50, 0.40, 0.60)], [104, Vector3(0.48, 0.24, 0.60)]],
	"cl": [[0, 0.12], [20, 0.75], [30, 0.85], [36, 0.1], [58, -0.15]], "cr": [[0, 1.0], [104, 1.0]],
	"heat": [[0, 1.7], [20, 3.0], [34, 6.0, true], [48, 3.0], [58, 6.5, true], [72, 3.0], [79, 7.0, true], [104, 8.0]],
	"fl": [[0, Vector3(0.17, 0, 0.30)], [48, Vector3(0.17, 0, 0.30)], [57, Vector3(0.24, 0.08, 0.26)], [64, Vector3(0.27, 0, 0.18), true]], "fr": [[0, Vector3(-0.20, 0, -0.18)], [62, Vector3(-0.20, 0, -0.18)], [70, Vector3(-0.26, 0.08, -0.24)], [76, Vector3(-0.29, 0, -0.30), true]]}
const DAWN: Dictionary = {
	"hip": [[0, Vector3(0, 0.90, -0.10)], [104, Vector3(0, 0.84, -0.06)], [124, Vector3(0, 0.86, -0.04)], [150, Vector3(0, 1.08, 0.0)], [178, Vector3(0.02, 1.295, 0.0)]],
	"hipr": [[0, Vector3(36, 0, 0)], [104, Vector3(34, 0, 0)], [150, Vector3(18, -4, 0)], [178, Vector3(5, -10, -3)]],
	"chestr": [[0, Vector3(38, 0, 0)], [94, Vector3(42, 0, 0)], [104, Vector3(26, -14, 0), true], [124, Vector3(38, 0, 0)], [150, Vector3(28, 0, 0)], [180, Vector3(13, 4, 5)]],
	"headr": [[0, Vector3(6, 0, 0)], [34, Vector3(-20, 0, 0), true], [104, Vector3(8, -20, 0)], [124, Vector3(10, -30, -8)], [150, Vector3(4, 0, 0)], [184, Vector3(8, 6, -4)]],
	"hr": [[0, Vector3(-0.56, 0.50, 0.54)], [104, Vector3(-0.56, 0.50, 0.54)], [124, Vector3(-0.42, 0.98, 0.46)], [150, Vector3(-0.50, 1.02, 0.36)], [182, Vector3(-0.58, 1.12, 0.16)]], "hl": [[0, Vector3(0.48, 0.24, 0.56)], [112, Vector3(0.48, 0.24, 0.56)], [150, Vector3(0.52, 0.70, 0.36)], [182, Vector3(0.56, 0.98, 0.14)]],
	"fl": [[0, Vector3(0.27, 0, 0.18)], [140, Vector3(0.27, 0, 0.18)], [148, Vector3(0.22, 0.07, 0.24)], [156, Vector3(0.17, 0, 0.30)]], "fr": [[0, Vector3(-0.29, 0, -0.28)], [156, Vector3(-0.29, 0, -0.28)], [164, Vector3(-0.24, 0.07, -0.22)], [172, Vector3(-0.20, 0, -0.18)]]}

func _measure() -> void:
	tone = {"iron": Color(0.29, 0.28, 0.305), "dark": Color(0.205, 0.195, 0.215), "worn": Color(0.445, 0.415, 0.385), "hide": Color(0.275, 0.200, 0.170), "skin": Color(0.165, 0.150, 0.160), "light": Color(1.0, 0.50, 0.12, 0.0)}
	legs = Vector2(0.60, 0.60)
	arms = Vector2(0.50, 0.49)
	shoulders = Vector3(0.265, 0.47, 0.02)
	neck = Vector3(0, 0.60, 0.075)
	hip_wide = 0.125
	long = 0.95
	held = -0.62
	stoop = 14.0
	gaze = 13.0
	stand = {"hip": Vector3(0.02, 1.295, 0.0), "hipr": Vector3(5, -10, -3), "chestr": Vector3(13, 4, 5), "headr": Vector3(8, 6, -4), "fl": Vector3(0.17, 0, 0.30), "fr": Vector3(-0.20, 0, -0.18),
		"hr": Vector3(-0.58, 1.12, 0.16), "hl": Vector3(0.56, 0.98, 0.14), "way": Vector3(-0.62, -0.72, 0.34), "flat": Vector3(0.6, 0.0, 0.8), "cl": 0.12, "er": Vector3(-0.8, -0.3, -0.7), "el": Vector3(0.75, -0.2, -0.8)}
	guard = {"hip": Vector3(0, 1.17, 0), "hipr": Vector3(12, -30, 0), "chestr": Vector3(16, -14, -4), "headr": Vector3(-8, 40, 0), "fl": Vector3(0.22, 0, 0.44), "fr": Vector3(-0.28, 0, -0.42),
		"hr": Vector3(-0.40, 1.27, 0.10), "hl": Vector3(0.24, 1.25, 0.58), "gl": 1.0, "way": Vector3(0.52, -0.06, 0.84), "flat": Vector3(0.1, 1, 0)}
	moves = {"turn": _lined(DUSK), "wake": _lined(DAWN)}
	_tones(Color(1.0, 0.95, 0.84), Color(0.80, 0.40, 0.16), Color(0.24, 0.09, 0.07))


func _cloak() -> void:
	var lengths: Array = []
	for i: int in 17:
		lengths.append(0.86 + 0.16 * absf(sin(i * 1.3)) + 0.14 * absf(8.0 - i) / 8.0)
	var skirt := Drape.new(17, 9, lengths, 1.02, 2.70, RED, 0.40)
	_drape(skirt, func() -> Array: return Drape.belt(hips, 17, 0.55, TAU - 0.10, -0.03, 0.165, 0.140, 0.55), func() -> Array: return _leg_cores(0.125))
	var sash := Drape.new(5, 8, 0.70, 0.17, 0.22, RED * 1.08, 0.30, false, 0.02)  # over the left shoulder, down the chest
	_drape(sash, func() -> Array:
		var out: Array = []
		for i: int in 5:
			out.append([chest * Vector3(0.03 + 0.035 * i, 0.47 - 0.004 * i, 0.150 - 0.006 * i), (chest.basis * Vector3(0.06, -1, 0.10)).normalized()])
		return out, func() -> Array: return [[hips.origin, chest * Vector3(0, 0.40, 0), 0.165]] + _leg_cores(0.14))
	var cowl := Drape.new(14, 5, 0.30, 0.95, 1.35, SOOT, 0.55, true, 0.10)
	_drape(cowl, func() -> Array:
		var out: Array = []
		for i: int in 14:
			var a := TAU * i / 14.0
			var o := Vector3(sin(a), 0, cos(a))
			out.append([chest * Vector3(o.x * 0.150, 0.575 + 0.02 * cos(a * 2.0), 0.015 + o.z * 0.130), (chest.basis * (o * 0.95 + Vector3.DOWN * 0.7)).normalized()])
		return out, func() -> Array: return [[hips.origin, chest * Vector3(0, 0.42, 0), 0.195], [_parts["upper_l"].global_position, _parts["fore_l"].global_position, 0.10], [_parts["upper_r"].global_position, _parts["fore_r"].global_position, 0.08]])
	var loose := Drape.new(3, 9, 0.52, 0.045, 0.05, LINEN, 0.25, false, 0.0)
	_drape(loose, func() -> Array:
		var f: Transform3D = _parts["upper_r"].global_transform
		return [[f * Vector3(-0.045, -0.40, -0.02), Vector3.DOWN], [f * Vector3(-0.045, -0.40, 0.0), Vector3.DOWN], [f * Vector3(-0.045, -0.40, 0.02), Vector3.DOWN]], func() -> Array: return [])
	for i: int in 11:
		var m := LowPoly.new()
		m.lift = 0.8
		m.paint = tone["worn"]
		if i < 10:
			m.box(Vector3.ZERO, Vector3(0.026, 0.044, 0.010) if i % 2 else Vector3(0.010, 0.044, 0.026))
		else:
			m.cone(Vector3(0, 0.055, 0), 0.026, 0.020, 0.040, 6)
			m.stone(Vector3.ZERO, Vector3(0.068, 0.068, 0.068), 0.03, 5)
			m.paint = tone["dark"]
			m.cone(Vector3(0, -0.012, 0), 0.071, 0.071, 0.020, 8)
		_links_at.append(_node(m.mesh()))


func _shape(id: String, m: LowPoly) -> void:
	var left := id.ends_with("_l")
	var s := 1.0 if left else -1.0
	var iron: Color = tone["iron"]
	var dark: Color = tone["dark"]
	var edge: Color = tone["worn"]
	var hide: Color = tone["hide"]
	var skin: Color = tone["skin"]
	var part := id.trim_suffix("_l").trim_suffix("_r")
	m.lift = {"hips": 1.1, "chest": 1.3, "head": 1.8, "thigh": 0.8, "shin": 0.55, "foot": 0.1}.get(part, 1.3)
	match part:
		"hips":
			m.paint = dark
			Forge.loft(m, [[-0.16, 0.150, 0.125], [-0.02, 0.160, 0.130], [0.10, 0.118, 0.102]], 9)
			Forge.band(m, 0.030, 0.165, 0.138, 0.060, hide, Vector3(0, 0, -0.06))
			Forge.band(m, -0.040, 0.178, 0.150, 0.040, hide * 0.85, Vector3(0.04, 0, 0.22))
			m.paint = edge
			m.box(Vector3(0.0, 0.034, 0.148), Vector3(0.062, 0.070, 0.022))
			m.paint = hide * 0.7
			m.box(Vector3(0.0, 0.034, 0.155), Vector3(0.034, 0.040, 0.020))
			for i: int in 3:  # pouches, for what he finds
				var a := -0.55 - 0.62 * i
				var size := Vector3(0.105, 0.125 - 0.012 * i, 0.070)
				var at := Vector3(sin(a) * 0.200, -0.085 - 0.012 * i, cos(a) * 0.170)
				m.paint = hide * (1.0 - 0.10 * i)
				m.box(at, size, Vector3(0, a, 0.05 * i), 0.012)
				m.paint = hide * 1.25
				m.box(at + Vector3(sin(a) * 0.008, 0.035, cos(a) * 0.008), Vector3(size.x * 1.06, 0.062, size.z * 1.06), Vector3(0, a, 0.05 * i), 0.008)
				m.paint = edge
				m.box(at + Vector3(sin(a) * 0.042, 0.004, cos(a) * 0.042), Vector3(0.018, 0.022, 0.014), Vector3(0, a, 0))
		"chest":
			m.paint = skin
			Forge.loft(m, [[-0.02, 0.108, 0.092], [0.13, 0.112, 0.094], [0.30, 0.172, 0.122], [0.44, 0.200, 0.118], [0.53, 0.140, 0.095], [0.62, 0.062, 0.064, 0, 0.045]], 10)
			Forge.plate(m, [[0.10, 0.126, 0.108, 0, 0, 0.012], [0.22, 0.158, 0.126, 0, 0, 0.026], [0.36, 0.198, 0.140, 0, 0, 0.030], [0.47, 0.196, 0.126, 0, 0, 0.0]], -PI, PI, 14, dark, edge, 0.010)
			for i: int in 2:  # lames under it
				Forge.plate(m, [[0.045 - 0.05 * i, 0.124 + 0.004 * i, 0.108, 0, 0, 0.012], [0.105 - 0.05 * i, 0.128, 0.110, 0, 0, 0.012]], -2.2, 2.2, 10, iron if i else dark, edge, 0.008)
			var rope: Array = []  # a rope from shoulder to hip, all the way round
			for i: int in 13:
				var a := TAU * i / 12.0
				rope.append(Vector3(sin(a) * 0.200, 0.27 + 0.165 * sin(a), cos(a) * 0.158))
			m.paint = LINEN * 0.82
			Forge.curl(m, rope, 0.019, 0.019, 5)
			m.paint = SOOT  # what the cowl is made of, close to the neck
			Forge.band(m, 0.555, 0.165, 0.145, 0.10, SOOT, Vector3(0.18, 0, 0), 11, 0.02)
			Forge.band(m, 0.615, 0.118, 0.120, 0.08, SOOT * 1.15, Vector3(0.24, 0, 0.06), 11, 0.04)
		"head":  # a beak: broad where it meets the light, and all of it runs down to one point
			m.paint = VOID
			Forge.loft(m, [[-0.05, 0.050, 0.060, 0, 0.0], [0.10, 0.088, 0.095], [0.22, 0.085, 0.095, 0, -0.02]], 8)
			var top := Vector3(0, 0.285, 0.030)
			var tip := Vector3(0, -0.215, 0.178)
			var brow := Vector3(0, 0.160, 0.172)
			for x: float in [-1.0, 1.0]:
				var ear := Vector3(x * 0.182, 0.350, -0.050)
				var cheek := Vector3(x * 0.096, 0.050, 0.062)
				var back := Vector3(x * 0.095, 0.090, -0.110)
				var nape := Vector3(0, 0.080, -0.135)
				var crown := Vector3(0, 0.300, -0.095)
				m.paint = iron
				m.tri(top, ear, brow)
				m.tri(brow, ear, cheek)
				m.paint = iron.lightened(0.05)
				m.tri(brow, cheek, tip)
				m.paint = dark
				m.tri(ear, back, cheek)
				m.tri(cheek, back, Vector3(x * 0.050, -0.06, 0.040))
				m.tri(cheek, Vector3(x * 0.050, -0.06, 0.040), tip)
				m.tri(ear, crown, back)
				m.tri(crown, nape, back)
				m.tri(top, crown, ear)
				m.paint = edge  # every edge of it is bare
				for pair: Array in [[top, ear], [ear, cheek], [cheek, tip], [ear, back]]:
					_bone(m, pair[0], pair[1], 0.0085, 0.0085, 4)
				var inner := brow * 0.74 + tip * 0.26 + Vector3(x * 0.012, 0, 0)
				var outer := brow * 0.34 + cheek * 0.50 + ear * 0.16 + Vector3(x * 0.006, 0, 0.006)
				m.paint = VOID
				_bone(m, inner.lerp(outer, 0.08), inner.lerp(outer, 0.92), 0.014, 0.009, 4)
				m.paint = tone["light"]
				_bone(m, inner.lerp(outer, 0.24) + Vector3(x * 0.004, 0.002, 0.007), inner.lerp(outer, 0.78) + Vector3(x * 0.005, 0.002, 0.006), 0.0068, 0.004, 4)
			m.paint = edge
			_bone(m, top, brow, 0.010, 0.010, 4)
			_bone(m, brow, tip, 0.010, 0.006, 4)
		"thigh":
			m.paint = skin
			Forge.loft(m, [[0.05, 0.088, 0.092], [-0.16, 0.090, 0.094], [-legs.x, 0.056, 0.060]], 7)
			if left:
				Forge.plate(m, [[-0.10, 0.108, 0.112, 0, 0, 0.02], [-0.30, 0.100, 0.104, 0, 0, 0.022], [-0.50, 0.078, 0.082, 0, 0, 0.012]], -2.1, 2.1, 9, iron, edge)
				Forge.plate(m, [[-0.02, 0.112, 0.116, 0, 0, 0.02], [-0.13, 0.116, 0.120, 0, 0, 0.02]], -1.9, 1.9, 8, dark, edge)
			else:
				for i: int in 4:
					Forge.band(m, -0.34 - 0.055 * i, 0.078 - 0.005 * i, 0.082 - 0.005 * i, 0.030, hide * (0.9 + 0.1 * (i % 2)), Vector3(0.10 * (i % 2), 0, 0.12))
		"shin":
			m.paint = skin
			Forge.loft(m, [[0.02, 0.058, 0.060], [-0.22, 0.060, 0.066], [-legs.y, 0.038, 0.042]], 7)
			if left:
				Forge.plate(m, [[-0.05, 0.074, 0.078, 0, 0, 0.022], [-0.18, 0.077, 0.086, 0, -0.004, 0.032], [-0.36, 0.060, 0.066, 0, 0, 0.026], [-0.54, 0.052, 0.056, 0, 0, 0.016]], -2.6, 2.6, 10, iron, edge)
				Forge.plate(m, [[0.105, 0.036, 0.044, 0, 0.030, 0.03], [0.02, 0.076, 0.082, 0, 0.014, 0.045], [-0.08, 0.060, 0.066, 0, 0.010, 0.02]], -1.8, 1.8, 8, dark, edge, 0.012)
			else:  # one leg of the pair was never found
				for i: int in 7:
					Forge.band(m, -0.10 - 0.066 * i, 0.066 - 0.0035 * i, 0.070 - 0.0035 * i, 0.042, hide * (0.72 + 0.14 * (i % 2)), Vector3(0.14 * (i % 3 - 1), 0, 0.16))
				Forge.plate(m, [[0.08, 0.040, 0.046, 0, 0.022, 0.02], [-0.06, 0.066, 0.070, 0, 0.010, 0.02]], -1.4, 1.4, 6, dark, edge, 0.010)
		"foot":
			for i: int in 4:
				var z := -0.055 + i * 0.058
				var h := 0.112 - 0.021 * i
				m.paint = (iron if i % 2 == 0 else dark) if left else hide * (0.7 + 0.1 * (i % 2))
				_bone(m, Vector3(0, h * 0.5, z), Vector3(0, h * 0.42, z + 0.068), h * 0.64, h * 0.52, 7)
			if left:
				m.paint = edge
				_bone(m, Vector3(0, 0.030, 0.175), Vector3(0, 0.018, 0.275), 0.032, 0.0, 5)
			m.paint = dark
			m.box(Vector3(0, 0.012, 0.045), Vector3(0.090, 0.024, 0.23))
		"upper":
			if left:
				m.paint = skin
				Forge.loft(m, [[0.03, 0.058, 0.060], [-0.2, 0.056, 0.058], [-arms.x, 0.042, 0.045]], 7)
				for i: int in 3:
					Forge.plate(m, [[-0.15 - 0.10 * i, 0.075 - 0.006 * i, 0.078 - 0.006 * i], [-0.26 - 0.10 * i, 0.070 - 0.007 * i, 0.073 - 0.007 * i]], -PI, PI, 9, iron if i % 2 else dark, edge, 0.011)
				# one great plate, far too big, off somebody else
				Forge.plate(m, [[0.185, 0.030, 0.060, -0.030, 0.0], [0.140, 0.120, 0.135, 0.012, 0.0], [0.030, 0.170, 0.172, 0.030, 0.0], [-0.110, 0.158, 0.165, 0.048, 0.0], [-0.170, 0.135, 0.145, 0.060, 0.0]], PI * 0.5 - 1.75, PI * 0.5 + 1.75, 9, iron, edge, 0.016)
				Forge.plate(m, [[-0.140, 0.128, 0.132, 0.036, 0.0], [-0.225, 0.110, 0.116, 0.040, 0.0]], PI * 0.5 - 1.6, PI * 0.5 + 1.6, 8, dark, edge, 0.012)
				m.paint = iron
				for z: float in [0.020]:  # and it stands up beside his head
					m.at = Transform3D(Basis.from_euler(Vector3(0, -z * 3.0, 0)), Vector3(0, 0, z))
					m.paint = iron
					m.slab(PackedVector2Array([Vector2(-0.07, 0.12), Vector2(0.19, 0.03), Vector2(0.265, 0.11), Vector2(0.175, 0.44), Vector2(0.10, 0.22)]), 0.022)
					m.paint = edge
					m.slab(PackedVector2Array([Vector2(0.255, 0.115), Vector2(0.272, 0.11), Vector2(0.175, 0.455), Vector2(0.090, 0.22), Vector2(-0.07, 0.13), Vector2(-0.07, 0.115), Vector2(0.105, 0.205), Vector2(0.174, 0.41)]), 0.030)
				m.at = Transform3D.IDENTITY
				m.paint = dark
				_bone(m, Vector3(0.17, 0.02, 0.05), Vector3(0.31, 0.07, 0.07), 0.034, 0.0, 4)
				_bone(m, Vector3(0.175, -0.05, -0.05), Vector3(0.30, -0.04, -0.07), 0.030, 0.0, 4)
				Forge.rivets(m, [Vector3(0.175, -0.09, 0.09), Vector3(0.205, -0.09, 0.0), Vector3(0.175, -0.09, -0.09)], 0.016, edge)
			else:  # bandaged from the shoulder down
				m.paint = LINEN * 0.7
				Forge.loft(m, [[0.105, 0.030, 0.045, 0.045], [0.075, 0.072, 0.080, 0.030], [0.01, 0.080, 0.084, 0.012], [-0.08, 0.062, 0.066], [-0.2, 0.052, 0.055], [-arms.x, 0.040, 0.043]], 8)
				for i: int in 9:
					Forge.band(m, 0.030 - 0.056 * i, (0.084 if i == 0 else 0.076 if i == 1 else 0.066) - 0.0028 * i - (0.004 if i % 2 else 0.0), (0.088 if i == 0 else 0.079 if i == 1 else 0.070) - 0.0028 * i, 0.044, LINEN * (0.86 + 0.16 * absf(sin(i * 2.3))), Vector3(0.18 * sin(i * 1.9), 0, 0.24 * cos(i * 1.4)), 8)
				Forge.band(m, -0.235, 0.060, 0.063, 0.036, Color(0.36, 0.13, 0.11), Vector3(0.1, 0, 0.2), 8)
		"fore":
			m.paint = skin
			Forge.loft(m, [[0.02, 0.044, 0.047], [-arms.y, 0.032, 0.034]], 7)
			if left:
				Forge.plate(m, [[-0.06, 0.062, 0.065, 0, 0, 0.012], [-0.22, 0.058, 0.062, 0, 0, 0.012], [-0.42, 0.044, 0.047, 0, 0, 0.008]], -PI, PI, 9, iron, edge)
				Forge.plate(m, [[0.080, 0.040, 0.044, 0, -0.014], [0.0, 0.070, 0.072, 0, -0.012], [-0.07, 0.056, 0.058, 0, -0.006]], PI - 1.9, PI + 1.9, 7, dark, edge, 0.010)
				m.paint = iron
				_bone(m, Vector3(0, 0.01, -0.06), Vector3(0, 0.07, -0.17), 0.032, 0.0, 4)
				Forge.plate(m, [[-0.38, 0.048, 0.050], [-0.47, 0.068, 0.070]], -PI, PI, 9, dark, edge, 0.012)
			else:
				for i: int in 4:
					Forge.band(m, 0.0 - 0.050 * i, 0.050 - 0.0015 * i, 0.053 - 0.0015 * i, 0.044, LINEN * (0.80 + 0.16 * (i % 2)), Vector3(0.12 * (i % 2), 0, 0.2), 8)
				Forge.plate(m, [[-0.20, 0.058, 0.061], [-0.45, 0.044, 0.047]], -PI, PI, 9, hide, hide * 1.35, 0.016)
				for i: int in 3:
					Forge.band(m, -0.25 - 0.075 * i, 0.060 - 0.005 * i, 0.063 - 0.005 * i, 0.016, hide * 0.6, Vector3.ZERO, 8)
		"fist":
			m.paint = dark if left else hide * 0.8
			m.stone(Vector3(0, -0.045, -0.004), Vector3(0.054, 0.068, 0.035), 0.10, 2)
			if left:
				m.paint = edge
				m.box(Vector3(0, -0.045, -0.034), Vector3(0.074, 0.074, 0.012), Vector3.ZERO, 0.01)
		"sword":  # a pole, and on it a new moon with a bite out of it
			m.paint = hide * 0.85
			Forge.curl(m, [Vector3(0.008, 1.02, 0), Vector3(-0.006, 0.55, 0.006), Vector3(0.006, 0.0, 0), Vector3(0, -0.62, 0)], 0.020, 0.022, 6)
			m.paint = edge
			m.cone(Vector3(0.008, 1.02, 0), 0.026, 0.0, 0.10, 6)
			for y: float in [0.92, 0.36, -0.40]:
				m.cone(Vector3(0, y, 0), 0.027, 0.027, 0.030, 6)
			m.paint = LINEN * 0.7
			for i: int in 5:
				m.cone(Vector3(0, -0.10 + 0.045 * i, 0), 0.026, 0.026, 0.034, 6, Vector3(0.15 * (i % 2), 0, 0.12))
			m.paint = tone["iron"]
			m.cone(Vector3(0, -0.66, 0), 0.034, 0.030, 0.17, 6)
			_bone(m, Vector3(0.02, -0.54, 0), Vector3(0.115, -0.47, 0), 0.020, 0.0, 4)
			_bone(m, Vector3(-0.02, -0.54, 0), Vector3(-0.085, -0.49, 0), 0.018, 0.0, 4)
			var steel := Color(0.42, 0.40, 0.42)
			for x: float in [-1.0, 1.0]:  # the two horns are not the same length
				var tall := 1.0 if x < 0.0 else 0.80
				m.paint = steel
				m.slab(PackedVector2Array([Vector2(0, -0.62), Vector2(x * 0.13, -0.66), Vector2(x * 0.245, -0.76), Vector2(x * 0.285, -0.76 - 0.18 * tall), Vector2(x * 0.225, -0.76 - 0.47 * tall),
					Vector2(x * 0.205, -0.76 - 0.20 * tall), Vector2(x * 0.150, -0.815), Vector2(x * 0.070, -0.775), Vector2(0, -0.765)]), 0.026)
				m.paint = Color(0.62, 0.59, 0.57)  # ground on the inside
				m.slab(PackedVector2Array([Vector2(x * 0.225, -0.76 - 0.47 * tall), Vector2(x * 0.236, -0.76 - 0.30 * tall), Vector2(x * 0.222, -0.76 - 0.18 * tall), Vector2(x * 0.160, -0.800), Vector2(x * 0.070, -0.752), Vector2(0, -0.742),
					Vector2(0, -0.768), Vector2(x * 0.068, -0.780), Vector2(x * 0.146, -0.822), Vector2(x * 0.203, -0.76 - 0.20 * tall)]), 0.014)


func dress(floor_y: float) -> void:
	super(floor_y)
	_swing_ball(floor_y)


func extras() -> Array:
	return _links_at


## Ten links and a weight, from the ring on his belt.
func _swing_ball(floor_y: float) -> void:
	_ball.tick(hips * Vector3(0.095, -0.05, 0.165), _leg_cores(0.175), floor_y, [], 0.0, 0.07)
	_link_up()


func _link_up() -> void:
	for i: int in 11:
		var up := (_ball.at[maxi(i - 1, 0)] - _ball.at[maxi(i, 1)]).normalized()
		_links_at[i].global_transform = _hang(_ball.at[i], _ball.at[i] - up, hips.basis.z)


## He carries it by the neck, the fork low behind him, and swings with the whole trunk.
func _arms_on(p: Dictionary, k: float, run: float, a: float) -> void:
	super(p, k, run, a)
	var hip: float = (p["hip"] as Vector3).y
	p["gl"] *= 1.0 - k
	var swing := cos(a - 0.35)
	p["hr"] = (p["hr"] as Vector3).lerp(Vector3(-0.46, hip - 0.06 + 0.03 * swing, -0.02 + lerpf(0.10, 0.13, run) * swing), k)
	p["way"] = (p["way"] as Vector3).lerp(Vector3(-0.30, -0.30 - 0.9 * _spring.x + 0.05 * swing, -0.90), k)
	p["flat"] = (p["flat"] as Vector3).lerp(Vector3(0.8, 0.5, -0.3), k)
	p["er"] = (p["er"] as Vector3).lerp(Vector3(-0.7, -0.3, -0.9), k)
