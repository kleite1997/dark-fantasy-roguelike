class_name WolfGleaner
extends WolfRig
## The Gleaner by night: up on two legs, bent under its own shoulders, long arms. The beak of the helm has become the upper
## half of a mouth. The bandaged arm has torn out of its bandages and grown round the fork; the other is all claw. The
## weight still hangs from it, on a collar now, because somebody tried.

const RED: Color = HeroGleaner.RED
const LINEN: Color = HeroGleaner.LINEN

## Nightfall: bent double while it breaks out of him, then upright once, arms wide, for the whole valley.
const RISE: Dictionary = {
	"hip": [[0, Vector3(0, 1.08, -0.10)], [84, Vector3(0, 0.98, -0.12)], [94, Vector3(0, 1.06, -0.10), true], [104, Vector3(0, 0.96, -0.12)], [118, Vector3(0, 0.80, -0.18)], [128, Vector3(0, 1.32, -0.02), true], [160, Vector3(0, 1.33, -0.02)], [176, Vector3(0, 1.02, -0.18), true], [198, Vector3(0, 1.18, -0.16)]],
	"hipr": [[0, Vector3(40, 0, 0)], [104, Vector3(46, 0, 0)], [118, Vector3(58, 0, 0)], [128, Vector3(-4, 0, 0), true], [160, Vector3(-6, 0, 0)], [176, Vector3(38, -4, 0)], [198, Vector3(24, -6, 0)]],
	"chestr": [[0, Vector3(30, 0, 0)], [84, Vector3(38, 0, 0)], [94, Vector3(10, 10, 8), true], [104, Vector3(36, 0, 0)], [118, Vector3(44, 0, 0)], [128, Vector3(-18, 0, 0), true], [160, Vector3(-22, 0, 0)], [176, Vector3(36, 6, 2)], [198, Vector3(26, 10, 4)]],
	"neckr": [[0, Vector3(94, 0, 0)], [104, Vector3(96, 0, 0)], [118, Vector3(112, 0, 0)], [128, Vector3(14, 0, 0), true], [160, Vector3(8, 0, 0)], [178, Vector3(78, 0, 0)], [198, Vector3(74, 0, 0)]],
	"look": [[0, Vector3(40, 0, 0)], [102, Vector3(44, 0, 0)], [106, Vector3(-4, 14, 10), true], [118, Vector3(56, 0, 0)], [128, Vector3(-58, 0, 0), true], [160, Vector3(-64, 0, 0)], [178, Vector3(16, 4, 0)], [198, Vector3(12, 4, -4)]],
	"jaw": [[0, 4.0], [104, 6.0], [106, 34.0, true], [118, 8.0], [128, 44.0, true], [156, 46.0], [172, 14.0], [198, 20.0]],
	"heat": [[0, 1.7], [104, 4.0, true], [118, 2.5], [128, 7.0, true], [160, 5.0], [198, 1.7]],
	"hl": [[0, Vector3(0.55, 0.30, 0.60)], [104, Vector3(0.52, 0.24, 0.62)], [118, Vector3(0.46, 0.20, 0.56)], [128, Vector3(1.10, 1.62, 0.16), true], [160, Vector3(1.12, 1.80, 0.0)], [176, Vector3(0.66, 0.42, 0.62)], [198, Vector3(0.62, 0.62, 0.52)]],
	"hr": [[0, Vector3(-0.60, 0.60, 0.52)], [104, Vector3(-0.60, 0.50, 0.56)], [118, Vector3(-0.50, 0.45, 0.50)], [128, Vector3(-1.10, 1.72, 0.10), true], [160, Vector3(-1.12, 1.92, -0.05)], [176, Vector3(-0.72, 0.62, 0.52)], [198, Vector3(-0.66, 0.78, 0.40)]]}
const FOLD: Dictionary = {
	"hip": [[0, Vector3(0, 1.18, -0.16)], [16, Vector3(0, 1.26, -0.10)], [34, Vector3(0, 0.98, -0.14), true], [58, Vector3(0, 0.92, -0.12), true], [104, Vector3(0, 0.86, -0.10)]],
	"hipr": [[0, Vector3(24, -6, 0)], [16, Vector3(4, 0, 0)], [34, Vector3(44, 0, 0)], [104, Vector3(46, 0, 0)]],
	"chestr": [[0, Vector3(26, 10, 4)], [16, Vector3(-8, 0, 0)], [34, Vector3(40, 12, 8), true], [58, Vector3(34, 0, 0)], [104, Vector3(36, 0, 0)]],
	"look": [[0, Vector3(12, 4, -4)], [16, Vector3(-50, 0, 0)], [34, Vector3(44, 0, 0), true], [104, Vector3(44, 0, 0)]],
	"jaw": [[0, 20.0], [16, 44.0], [34, 6.0]],
	"hl": [[0, Vector3(0.62, 0.62, 0.52)], [34, Vector3(0.50, 0.24, 0.60), true]], "hr": [[0, Vector3(-0.66, 0.78, 0.40)], [34, Vector3(-0.56, 0.44, 0.52), true]]}

var _ball: Tether = Tether.new([0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05], 0.12)
var _links_at: Array[MeshInstance3D] = []


func _measure() -> void:
	tone = {"iron": Color(0.29, 0.28, 0.305), "dark": Color(0.205, 0.195, 0.215), "worn": Color(0.445, 0.415, 0.385), "hide": Color(0.275, 0.200, 0.170), "pelt": Color(0.205, 0.180, 0.185), "bone": Color(0.58, 0.52, 0.42), "light": Color(1.0, 0.50, 0.12, 0.0)}
	four = false
	legs = Vector2(0.56, 0.56)
	arms = Vector2(0.62, 0.60)
	shoulders = Vector3(0.365, 0.46, 0.02)
	neck = Vector3(0, 0.60, 0.05)
	spine = 0.20
	hip_wide = 0.17
	neck_long = 0.26
	hock = 0.36
	hock_lean = 26.0
	stand = {"hip": Vector3(0, 1.18, -0.16), "hipr": Vector3(24, -6, 0), "chestr": Vector3(26, 10, 4), "neckr": Vector3(74, 0, 0), "look": Vector3(12, 4, -4), "jaw": 20.0, "fl": Vector3(0.28, 0, 0.16), "fr": Vector3(-0.30, 0, -0.26),
		"hl": Vector3(0.62, 0.62, 0.52), "hr": Vector3(-0.66, 0.78, 0.40)}
	moves = {"rise": HeroPierced._lined(RISE), "fold": HeroPierced._lined(FOLD)}
	_tones(Color(1.0, 0.95, 0.84), Color(0.80, 0.40, 0.16), Color(0.24, 0.09, 0.07))


func _hinge() -> Vector3:
	return Vector3(0, -0.035, 0.030)


func _cloak() -> void:
	var lengths: Array = []
	for i: int in 17:
		lengths.append(0.62 + 0.20 * absf(sin(i * 1.3)) + 0.16 * absf(8.0 - i) / 8.0)
	var skirt := Drape.new(17, 8, lengths, 1.25, 2.6, RED, 0.55)
	_drape(skirt, func() -> Array: return Drape.belt(hips, 17, 0.60, TAU - 0.35, -0.02, 0.205, 0.175, 0.50), func() -> Array: return _leg_cores(0.155))
	var mantle := Drape.new(13, 9, 0.98, 0.95, 1.45, RED * 0.92, 0.50, false, 0.012)  # what is left on its back
	_drape(mantle, func() -> Array:
		var out: Array = []
		for i: int in 13:
			var a := lerpf(-1.25, 1.25, i / 12.0)
			out.append([chest * Vector3(sin(a) * 0.36, 0.55 - 0.10 * absf(sin(a)), -0.02 - cos(a) * 0.215), (chest.basis * Vector3(sin(a) * 0.3, -1.0, -0.55)).normalized()])
		return out, func() -> Array: return [[hips.origin, chest * Vector3(0, 0.34, 0.01), 0.27], [_parts["upper_l"].global_position, _parts["fore_l"].global_position, 0.12], [_parts["upper_r"].global_position, _parts["fore_r"].global_position, 0.12]] + _leg_cores(0.15))
	for i: int in 4:  # bandages, let go of
		var strip := Drape.new(3, 9, 0.55 + 0.17 * (i % 3), 0.055, 0.06, LINEN * (0.9 + 0.1 * (i % 2)), 0.20, false, 0.0)
		_drape(strip, func() -> Array:
			var f: Transform3D = _parts["upper_r" if i < 2 else "fore_r"].global_transform
			var y := [-0.20, -0.48, -0.16, -0.36][i] as float
			return [[f * Vector3(-0.07, y, -0.05), Vector3.DOWN], [f * Vector3(-0.08, y, -0.02), Vector3.DOWN], [f * Vector3(-0.07, y, 0.01), Vector3.DOWN]], func() -> Array: return _leg_cores(0.14))
	for i: int in 13:
		var m := LowPoly.new()
		m.lift = 0.9
		m.paint = tone["worn"] * 0.9
		if i < 12:
			m.box(Vector3.ZERO, Vector3(0.038, 0.064, 0.014) if i % 2 else Vector3(0.014, 0.064, 0.038))
		else:
			m.stone(Vector3.ZERO, Vector3(0.095, 0.095, 0.095), 0.03, 5)
			m.paint = tone["dark"]
			m.cone(Vector3(0, -0.016, 0), 0.099, 0.099, 0.028, 8)
			m.paint = tone["iron"]
			for j: int in 6:
				var a := TAU * j / 6.0
				_bone(m, Vector3(sin(a), 0.1 * (j % 2), cos(a)) * 0.07, Vector3(sin(a), 0.2 * (j % 2), cos(a)) * 0.155, 0.022, 0.0, 4)
		_links_at.append(_node(m.mesh()))


func _shape(id: String, m: LowPoly) -> void:
	var left := id.ends_with("_l")
	var s := 1.0 if left else -1.0
	var iron: Color = tone["iron"]
	var dark: Color = tone["dark"]
	var edge: Color = tone["worn"]
	var hide: Color = tone["hide"]
	var pelt: Color = tone["pelt"]
	m.lift = 1.1
	match id.trim_suffix("_l").trim_suffix("_r"):
		"hips":
			m.paint = pelt
			Forge.loft(m, [[-0.18, 0.150, 0.130], [-0.03, 0.190, 0.160], [0.12, 0.145, 0.130], [0.24, 0.140, 0.130]], 9)
			Forge.band(m, 0.030, 0.198, 0.172, 0.070, hide, Vector3(0, 0, 0.10))
			Forge.band(m, -0.050, 0.210, 0.182, 0.045, hide * 0.85, Vector3(0.05, 0, -0.18))
			m.paint = edge
			m.box(Vector3(0.0, 0.034, 0.182), Vector3(0.072, 0.080, 0.022))
			for i: int in 2:
				var a := -0.75 - 0.75 * i
				m.paint = hide * (1.0 - 0.1 * i)
				m.box(Vector3(sin(a) * 0.235, -0.10, cos(a) * 0.200), Vector3(0.12, 0.13, 0.08), Vector3(0, a, 0.10), 0.02)
				m.paint = hide * 1.25
				m.box(Vector3(sin(a) * 0.243, -0.06, cos(a) * 0.208), Vector3(0.126, 0.062, 0.084), Vector3(0, a, 0.10), 0.01)
		"chest":
			m.paint = pelt
			Forge.loft(m, [[-0.05, 0.140, 0.130], [0.10, 0.165, 0.150], [0.26, 0.255, 0.195, 0, 0.0], [0.42, 0.315, 0.210, 0, -0.015], [0.55, 0.265, 0.180, 0, -0.030], [0.65, 0.130, 0.120, 0, 0.0]], 11)
			for i: int in 4:  # ribs of its own, showing
				for x: float in [-1.0, 1.0]:
					var pts: Array = []
					for j: int in 5:
						var a := 0.30 + 1.0 * j / 4.0
						var r := 0.160 + 0.030 * i
						pts.append(Vector3(x * sin(a) * (r + 0.012), 0.06 + i * 0.062 + 0.03 * j / 4.0, cos(a) * (0.148 + 0.018 * i) + 0.008))
					m.paint = pelt * 1.7
					Forge.curl(m, pts, 0.016, 0.010, 4)
			# half a breastplate, on the side that still has its armour
			Forge.plate(m, [[0.17, 0.215, 0.185, 0, 0, 0.02], [0.30, 0.285, 0.216, 0, 0, 0.02], [0.45, 0.318, 0.222, 0, -0.012, 0.01], [0.55, 0.270, 0.188, 0, -0.028]], 0.02, 1.35, 7, dark, edge, 0.014)
			var rope: Array = []
			for i: int in 13:
				var a := TAU * i / 12.0
				rope.append(Vector3(sin(a) * 0.305, 0.30 + 0.20 * sin(a), cos(a) * 0.232 - 0.01))
			m.paint = LINEN * 0.8
			Forge.curl(m, rope, 0.022, 0.022, 5)
			for row: int in 4:  # everything it has, on its back
				Forge.fur(m, Vector3(-0.30 + 0.03 * row, 0.60 - 0.13 * row, -0.10 - 0.03 * sin(row)), Vector3(0.30 - 0.03 * row, 0.60 - 0.13 * row, -0.10 - 0.03 * sin(row)), Vector3(0, -0.35, -1), Vector3(0, 0.05, 0), 13, 0.30 - 0.03 * row, 0.055, pelt * (1.0 + 0.08 * row))
			Forge.fur(m, Vector3(-0.12, 0.56, 0.12), Vector3(0.12, 0.56, 0.12), Vector3(0, -0.8, 1), Vector3(0, 0.06, 0), 10, 0.20, 0.040, pelt * 1.1)
			Forge.band(m, 0.655, 0.150, 0.140, 0.075, iron, Vector3(0.30, 0, 0), 10, 0.01)  # the collar
			m.paint = edge
			for i: int in 7:
				var a := TAU * i / 7.0
				_bone(m, Vector3(sin(a) * 0.145, 0.655 - 0.03 * cos(a), 0.01 + cos(a) * 0.135), Vector3(sin(a) * 0.225, 0.685 - 0.03 * cos(a), 0.01 + cos(a) * 0.215), 0.020, 0.0, 4)
		"neck":
			m.lift = 1.4
			m.paint = pelt
			Forge.loft(m, [[-0.10, 0.130, 0.135], [0.08, 0.115, 0.125], [0.30, 0.090, 0.100]], 8)
			Forge.fur(m, Vector3(-0.06, 0.28, -0.07), Vector3(-0.09, -0.02, -0.10), Vector3(-0.5, -0.7, -1), Vector3(0.05, 0, 0), 9, 0.26, 0.046, pelt * 1.05)
			Forge.fur(m, Vector3(0.06, 0.28, -0.07), Vector3(0.09, -0.02, -0.10), Vector3(0.5, -0.7, -1), Vector3(0.05, 0, 0), 9, 0.28, 0.046, pelt * 1.15)
			for x: float in [-1.0, 1.0]:
				Forge.fur(m, Vector3(x * 0.09, 0.24, 0.03), Vector3(x * 0.12, 0.0, 0.05), Vector3(x, -0.9, 0.1), Vector3(0, 0, 0.05), 7, 0.20, 0.038, pelt * 1.2)
		"head":  # the helm lies along the skull now; its beak is the upper jaw
			m.lift = 1.5
			_forwards(m)
			m.paint = pelt
			Forge.loft(m, [[-0.13, 0.070, 0.075, 0, 0.02], [-0.02, 0.110, 0.105, 0, 0.02], [0.10, 0.100, 0.090, 0, 0.015], [0.20, 0.066, 0.060, 0, -0.002], [0.33, 0.046, 0.036, 0, -0.012]], 8)
			m.at = Transform3D.IDENTITY
			var top := Vector3(0, 0.150, 0.015)
			var tip := Vector3(0, -0.085, 0.560)
			var brow := Vector3(0, 0.150, 0.150)
			for x: float in [-1.0, 1.0]:
				var ear := Vector3(x * 0.225, 0.265, -0.165)
				var cheek := Vector3(x * 0.132, 0.020, 0.120)
				var lip := Vector3(x * 0.060, -0.035, 0.340)
				var back := Vector3(x * 0.120, 0.040, -0.110)
				var crown := Vector3(0, 0.165, -0.120)
				m.paint = iron
				m.tri(top, ear, brow)
				m.tri(brow, ear, cheek)
				m.paint = iron.lightened(0.05)
				m.tri(brow, cheek, lip)
				m.tri(brow, lip, tip)
				m.paint = dark
				m.tri(ear, back, cheek)
				m.tri(ear, crown, back)
				m.tri(top, crown, ear)
				m.paint = edge
				for pair: Array in [[top, ear], [ear, cheek], [cheek, lip], [lip, tip], [ear, back]]:
					_bone(m, pair[0], pair[1], 0.0095, 0.0085, 4)
				m.paint = pelt * 0.95  # the ears have gone through it
				_bone(m, Vector3(x * 0.105, 0.150, -0.080), Vector3(x * 0.150, 0.395, -0.190), 0.055, 0.0, 4)
				var inner := brow * 0.60 + lip * 0.40 + Vector3(x * 0.012, 0.006, 0.006)
				var outer := brow * 0.20 + cheek * 0.50 + ear * 0.30 + Vector3(x * 0.012, 0.006, 0.014)
				m.paint = VOID
				_bone(m, inner.lerp(outer, 0.06), inner.lerp(outer, 0.86), 0.020, 0.013, 4)
				m.paint = tone["light"]
				_bone(m, inner.lerp(outer, 0.20) + Vector3(x * 0.004, 0.003, 0.010), inner.lerp(outer, 0.76) + Vector3(x * 0.006, 0.003, 0.008), 0.0115, 0.006, 4)
				m.paint = VOID
				for i: int in 3:  # the holes he breathed through
					m.box(lip.lerp(brow, 0.30).lerp(tip, 0.12 + 0.14 * i) + Vector3(x * 0.004, 0.004, 0), Vector3(0.012, 0.012, 0.026), Vector3(0.3, 0, 0))
			m.paint = edge
			_bone(m, top, brow, 0.011, 0.011, 4)
			_bone(m, brow, tip, 0.011, 0.006, 4)
			_fangs(m, [[0.105, 0.000, 0.165, 0.045], [0.092, -0.010, 0.205, 0.052], [0.080, -0.020, 0.250, 0.048], [0.068, -0.030, 0.295, 0.056], [0.052, -0.042, 0.365, 0.105], [0.030, -0.060, 0.440, 0.050], [0.014, -0.072, 0.495, 0.040]], false)
		"jaw":
			m.lift = 1.4
			_forwards(m)
			m.paint = pelt * 0.95
			Forge.loft(m, [[-0.03, 0.085, 0.050, 0, -0.030], [0.12, 0.066, 0.036, 0, -0.030], [0.30, 0.042, 0.024, 0, -0.022], [0.42, 0.022, 0.016, 0, -0.012]], 8)
			m.at = Transform3D.IDENTITY
			m.paint = Color(0.30, 0.09, 0.09)
			m.box(Vector3(0, -0.006, 0.17), Vector3(0.075, 0.016, 0.28))
			_fangs(m, [[0.070, -0.004, 0.105, 0.040], [0.062, -0.004, 0.150, 0.050], [0.054, -0.002, 0.195, 0.042], [0.046, 0.0, 0.240, 0.050], [0.034, 0.0, 0.335, 0.095], [0.014, 0.002, 0.390, 0.040]], true)
			Forge.fur(m, Vector3(0, -0.06, 0.0), Vector3(0, -0.05, 0.26), Vector3(0, -1, -0.3), Vector3(0.045, 0, 0), 9, 0.13, 0.030, pelt * 1.05)
		"thigh":
			m.lift = 0.8
			m.paint = pelt
			Forge.loft(m, [[0.08, 0.090, 0.100], [-0.04, 0.125, 0.150], [-0.22, 0.108, 0.128, 0, 0.012], [-0.42, 0.070, 0.082, 0, 0.012], [-legs.x, 0.056, 0.066]], 8)
			if left:
				Forge.plate(m, [[-0.08, 0.134, 0.160, 0, 0.004, 0.01], [-0.24, 0.122, 0.144, 0, 0.012, 0.02], [-0.42, 0.088, 0.100, 0, 0.012, 0.015]], -0.6, 2.4, 9, iron, edge)
			Forge.fur(m, Vector3(0, 0, -0.12), Vector3(0, -0.42, -0.06), Vector3(0, -0.5, -1), Vector3(0.06, 0, 0), 10, 0.18, 0.040, pelt * 1.15)
		"shin":
			m.lift = 0.5
			m.paint = pelt
			Forge.loft(m, [[0.04, 0.060, 0.072], [-0.12, 0.064, 0.082, 0, -0.014], [-0.34, 0.040, 0.050, 0, -0.006], [-legs.y, 0.034, 0.042]], 7)
			if left:
				Forge.plate(m, [[0.11, 0.036, 0.044, 0, 0.026, 0.03], [0.01, 0.078, 0.084, 0, 0.012, 0.045], [-0.10, 0.060, 0.064, 0, 0.010, 0.02]], -1.8, 1.8, 8, dark, edge, 0.012)
				Forge.plate(m, [[-0.10, 0.068, 0.076, 0, 0, 0.022], [-0.46, 0.046, 0.050, 0, 0, 0.012]], -1.7, 1.7, 8, iron, edge, 0.014)
			else:
				for i: int in 4:
					Forge.band(m, -0.20 - 0.066 * i, 0.062 - 0.005 * i, 0.074 - 0.006 * i, 0.036, hide * (0.75 + 0.14 * (i % 2)), Vector3(0.12 * (i % 3 - 1), 0, 0.14), 8)
			Forge.fur(m, Vector3(0, -0.04, -0.07), Vector3(0, -0.34, -0.04), Vector3(0, -0.6, -1), Vector3(0.035, 0, 0), 7, 0.14, 0.030, pelt * 1.15)
		"hock":
			m.lift = 0.3
			m.paint = pelt * 1.05
			Forge.loft(m, [[0.03, 0.036, 0.048, 0, -0.008], [-0.10, 0.034, 0.038], [-hock, 0.042, 0.044]], 7)
			Forge.fur(m, Vector3(0, 0.02, -0.03), Vector3(0, -0.20, -0.03), Vector3(0, -0.5, -1), Vector3(0.02, 0, 0), 5, 0.11, 0.024, pelt * 1.15)
			if left:
				Forge.plate(m, [[-0.04, 0.046, 0.050], [-0.25, 0.044, 0.048]], -1.9, 1.9, 7, iron, edge, 0.010)
		"foot":
			m.lift = 0.05
			_pad(m, 1.35, 0.10)
		"upper":
			m.paint = pelt
			Forge.loft(m, [[0.13, 0.070, 0.090], [0.04, 0.130, 0.140], [-0.14, 0.112, 0.120], [-0.34, 0.078, 0.088], [-0.50, 0.066, 0.074], [-arms.x, 0.056, 0.062]], 8)
			Forge.fur(m, Vector3(0, 0.05, -0.11), Vector3(0, -0.52, -0.05), Vector3(s * 0.2, -0.5, -1), Vector3(0.05, 0, 0), 12, 0.20, 0.042, pelt * 1.12)
			if left:
				# the great plate fits, at last
				Forge.plate(m, [[0.225, 0.040, 0.070, -0.030], [0.165, 0.150, 0.165, 0.010], [0.030, 0.200, 0.205, 0.024], [-0.130, 0.188, 0.196, 0.040], [-0.200, 0.160, 0.170, 0.050]], PI * 0.5 - 1.75, PI * 0.5 + 1.75, 9, iron, edge, 0.018)
				Forge.plate(m, [[-0.165, 0.150, 0.158, 0.030], [-0.280, 0.124, 0.132, 0.032]], PI * 0.5 - 1.6, PI * 0.5 + 1.6, 8, dark, edge, 0.014)
				m.paint = iron
				m.slab(PackedVector2Array([Vector2(-0.07, 0.15), Vector2(0.22, 0.04), Vector2(0.330, 0.13), Vector2(0.215, 0.58), Vector2(0.115, 0.28)]), 0.030)
				m.paint = edge
				m.slab(PackedVector2Array([Vector2(0.318, 0.135), Vector2(0.340, 0.13), Vector2(0.215, 0.60), Vector2(0.103, 0.28), Vector2(-0.07, 0.165), Vector2(-0.07, 0.145), Vector2(0.120, 0.262), Vector2(0.214, 0.54)]), 0.040)
				m.paint = dark
				for i: int in 4:
					_bone(m, Vector3(0.19, 0.06 - 0.055 * i, 0.12 - 0.08 * i), Vector3(0.37, 0.14 - 0.07 * i, 0.19 - 0.13 * i), 0.040, 0.0, 4)
			else:  # some of the linen is still on
				for i: int in 5:
					Forge.band(m, -0.12 - 0.085 * i, 0.112 - 0.012 * i, 0.120 - 0.011 * i, 0.050, LINEN * (0.72 + 0.16 * absf(sin(i * 2.3))), Vector3(0.22 * sin(i * 1.9), 0, 0.30 * cos(i * 1.4)), 8)
				Forge.band(m, -0.32, 0.092, 0.098, 0.034, Color(0.36, 0.13, 0.11), Vector3(0.12, 0, 0.2), 8)
		"fore":
			m.lift = 0.8
			m.paint = pelt
			Forge.loft(m, [[0.04, 0.062, 0.070], [-0.14, 0.076, 0.084], [-0.38, 0.054, 0.060], [-arms.y, 0.046, 0.050]], 8)
			if left:
				Forge.fur(m, Vector3(0, 0.02, -0.06), Vector3(0, -0.46, -0.04), Vector3(0, -0.6, -1), Vector3(0.05, 0, 0), 12, 0.21, 0.040, pelt * 1.15)
				Forge.plate(m, [[-0.10, 0.086, 0.094, 0, 0, 0.01], [-0.30, 0.074, 0.080, 0, 0, 0.01], [-0.46, 0.058, 0.063]], -1.7, 1.7, 8, iron, edge, 0.014)
			else:
				for i: int in 3:
					Forge.band(m, -0.05 - 0.085 * i, 0.080 - 0.003 * i, 0.088 - 0.003 * i, 0.044, LINEN * (0.70 + 0.16 * (i % 2)), Vector3(0.2 * (i % 2), 0, 0.26), 8)
				m.paint = hide * 0.9  # the pole, inside the arm; it comes out at the elbow
				_bone(m, Vector3(0, -0.10, -0.05), Vector3(0.01, 0.30, -0.14), 0.024, 0.022, 6)
				m.paint = edge
				_bone(m, Vector3(0.01, 0.30, -0.14), Vector3(0.012, 0.40, -0.165), 0.028, 0.0, 6)
				m.paint = iron
				for i: int in 5:  # and the iron has spread
					var a := i * 2.4
					_bone(m, Vector3(sin(a) * 0.045, -0.30 - 0.05 * i, cos(a) * 0.045), Vector3(sin(a) * 0.110, -0.24 - 0.05 * i, cos(a) * 0.110), 0.022, 0.0, 4)
		"fist":
			m.lift = 0.5
			if left:
				m.paint = pelt * 1.15
				m.stone(Vector3(0, -0.07, 0), Vector3(0.080, 0.100, 0.055), 0.12, 2)
				for i: int in 5:
					var x := (i - 1.5) * 0.045 if i < 4 else -0.085
					var y := -0.145 + 0.012 * absf(i - 1.5) if i < 4 else -0.050
					m.paint = pelt * 1.3
					var mid := Vector3(x * 1.35, y - 0.085, 0.030)
					_bone(m, Vector3(x, y, 0), mid, 0.027, 0.021, 5)
					m.paint = tone["bone"] * 0.75
					Forge.curl(m, [mid, mid + Vector3(x * 0.25, -0.090, 0.018), mid + Vector3(x * 0.15, -0.165, 0.070), mid + Vector3(0, -0.200, 0.120)], 0.023, 0.002, 5)
			else:  # the fork: two horns, grown out of the wrist, longer than a man's arm
				m.paint = iron
				_bone(m, Vector3(0, 0.05, 0), Vector3(0, -0.13, 0), 0.058, 0.075, 7)
				for x: float in [-1.0, 1.0]:
					var tall := 1.0 if x < 0.0 else 0.78
					m.paint = Color(0.40, 0.375, 0.39)
					m.slab(PackedVector2Array([Vector2(0, -0.06), Vector2(x * 0.15, -0.09), Vector2(x * 0.285, -0.20), Vector2(x * 0.330, -0.20 - 0.24 * tall), Vector2(x * 0.245, -0.20 - 0.70 * tall),
						Vector2(x * 0.232, -0.20 - 0.28 * tall), Vector2(x * 0.165, -0.275), Vector2(x * 0.075, -0.225), Vector2(0, -0.215)]), 0.036)
					m.paint = Color(0.60, 0.55, 0.52)
					m.slab(PackedVector2Array([Vector2(x * 0.245, -0.20 - 0.70 * tall), Vector2(x * 0.262, -0.20 - 0.42 * tall), Vector2(x * 0.250, -0.20 - 0.26 * tall), Vector2(x * 0.178, -0.258), Vector2(x * 0.075, -0.206), Vector2(0, -0.196),
						Vector2(0, -0.222), Vector2(x * 0.073, -0.232), Vector2(x * 0.162, -0.284), Vector2(x * 0.230, -0.20 - 0.28 * tall)]), 0.018)
					m.paint = iron
					_bone(m, Vector3(x * 0.285, -0.20, 0), Vector3(x * 0.400, -0.12, 0), 0.026, 0.0, 4)
				Forge.fur(m, Vector3(-0.05, 0.02, -0.04), Vector3(0.05, 0.02, -0.04), Vector3(0, -1, -0.4), Vector3(0, 0.03, 0), 6, 0.15, 0.030, pelt * 1.2)


## The arm with the fork never turns its blade edge-on to whoever it is looking at.
func _reach(side: String, s: float, to: Vector3, floor_y: float) -> void:
	super(side, s, to, floor_y)
	if side == "_r":
		var f: Transform3D = _parts["fist_r"].global_transform
		var way: Vector3 = (-(_parts["fore_r"].global_basis.y)).slerp((global_basis * Vector3(-0.25, -0.55, 0.75)).normalized(), 0.45)
		_parts["fist_r"].global_transform = _hang(f.origin, f.origin + way, global_basis * Vector3(-0.35, 0.55, 0.75))


func extras() -> Array:
	return _links_at


func dress(floor_y: float) -> void:
	super(floor_y)
	_ball.tick(chest * Vector3(0.04, 0.62, 0.17), _leg_cores(0.22), floor_y, [], 0.0, 0.10)
	for i: int in 13:
		var up := (_ball.at[maxi(i - 1, 0)] - _ball.at[maxi(i, 1)]).normalized()
		_links_at[i].global_transform = _hang(_ball.at[i], _ball.at[i] - up, chest.basis.z)
