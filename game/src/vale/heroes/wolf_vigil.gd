class_name WolfVigil
extends WolfRig
## The Vigil by night: tall, starved, on four legs, made for running somebody down in the open. His armour grew into it. The
## ribs of his breastplate have let go in front, the helm has closed over the wolf's face. The sword is still
## in it, half pushed out of its back.

const PURPLE: Color = HeroVigil.PURPLE

## Nightfall: down on four legs that are not finished yet, then the first howl.
const RISE: Dictionary = {
	"hip": [[0, Vector3(0, 0.96, -0.46)], [90, Vector3(0, 0.92, -0.46)], [94, Vector3(0, 1.06, -0.46), true], [104, Vector3(0, 0.94, -0.48)], [118, Vector3(0, 0.72, -0.56)], [128, Vector3(0, 0.98, -0.62), true], [160, Vector3(0, 0.98, -0.62)], [178, Vector3(0, 0.98, -0.52)], [198, Vector3(0, 1.12, -0.52)]],
	"hipr": [[0, Vector3(76, 0, 0)], [104, Vector3(80, 0, 0)], [118, Vector3(86, 0, 0)], [128, Vector3(56, 0, 0), true], [160, Vector3(54, 0, 0)], [178, Vector3(80, 0, 0)], [198, Vector3(78, 0, 0)]],
	"chestr": [[0, Vector3(14, 0, 0)], [90, Vector3(18, 0, 0)], [94, Vector3(-10, 6, 8), true], [104, Vector3(16, 0, 0)], [128, Vector3(-8, 0, 0), true], [160, Vector3(-10, 0, 0)], [198, Vector3(12, 0, 0)]],
	"neckr": [[0, Vector3(100, 0, 0)], [104, Vector3(102, 0, 0)], [118, Vector3(118, 0, 0)], [128, Vector3(16, 0, 0), true], [160, Vector3(10, 0, 0)], [180, Vector3(80, 0, 0)], [198, Vector3(76, 0, 0)]],
	"look": [[0, Vector3(46, 0, 0)], [102, Vector3(48, 0, 0)], [106, Vector3(0, -16, -12), true], [118, Vector3(58, 0, 0)], [128, Vector3(-62, 0, 0), true], [160, Vector3(-68, 0, 0)], [180, Vector3(12, 0, 0)], [198, Vector3(10, 0, 0)]],
	"jaw": [[0, 3.0], [104, 4.0], [106, 32.0, true], [118, 5.0], [128, 36.0, true], [156, 38.0], [174, 8.0], [198, 9.0]],
	"heat": [[0, 1.7], [104, 4.0, true], [118, 2.5], [128, 7.0, true], [160, 5.0], [198, 1.7]],
	"hl": [[0, Vector3(0.20, 0, 0.52)], [118, Vector3(0.22, 0, 0.52)], [126, Vector3(0.20, 0, 0.30)], [198, Vector3(0.17, 0, 0.46)]], "hr": [[0, Vector3(-0.20, 0, 0.44)], [118, Vector3(-0.22, 0, 0.44)], [126, Vector3(-0.20, 0, 0.16)], [198, Vector3(-0.17, 0, 0.20)]]}
const FOLD: Dictionary = {
	"hip": [[0, Vector3(0, 1.12, -0.52)], [16, Vector3(0, 1.06, -0.60)], [34, Vector3(0, 0.90, -0.46), true], [58, Vector3(0, 0.84, -0.40), true], [104, Vector3(0, 0.80, -0.36)]],
	"hipr": [[0, Vector3(78, 0, 0)], [16, Vector3(58, 0, 0)], [34, Vector3(78, 0, 0)], [104, Vector3(74, 0, 0)]],
	"neckr": [[0, Vector3(76, 0, 0)], [16, Vector3(20, 0, 0)], [34, Vector3(104, 0, 0), true]],
	"look": [[0, Vector3(10, 0, 0)], [16, Vector3(-56, 0, 0)], [34, Vector3(48, 0, 0), true]],
	"jaw": [[0, 9.0], [16, 38.0], [34, 4.0]]}

const SEAT: Vector3 = Vector3(-0.012, 0.31, 0.05)         # where the sword passes through its chest
const LEAN: Vector3 = Vector3(-0.10, -0.34, -0.935)      # and the line it lies on, towards the hilt
const OUT: float = 1.04                                  # from there to the grip

var sword: Transform3D
var out: float = OUT
var _tail: Tether = Tether.new([0.14, 0.14, 0.14, 0.14, 0.13, 0.12, 0.11, 0.10], 0.42)
var _bones: Array[MeshInstance3D] = []


func _measure() -> void:
	tone = {"iron": Color(0.255, 0.248, 0.272), "dark": Color(0.165, 0.156, 0.180), "worn": Color(0.445, 0.425, 0.42), "pelt": Color(0.205, 0.190, 0.215), "bone": Color(0.56, 0.52, 0.45), "light": HeroVigil.WOUND}
	legs = Vector2(0.52, 0.52)
	arms = Vector2(0.50, 0.58)
	shoulders = Vector3(0.150, 0.46, 0.10)
	neck = Vector3(0, 0.60, -0.07)
	hip_wide = 0.115
	neck_long = 0.40
	skull = 1.34
	hock = 0.36
	stand = {"hip": Vector3(0, 1.12, -0.52), "hipr": Vector3(78, 0, 0), "chestr": Vector3(12, 0, 0), "neckr": Vector3(76, 0, 0), "look": Vector3(10, 0, 0), "jaw": 9.0, "fl": Vector3(0.19, 0, -0.84), "fr": Vector3(-0.18, 0, -0.56), "hl": Vector3(0.17, 0, 0.46), "hr": Vector3(-0.17, 0, 0.20)}
	moves = {"rise": HeroPierced._lined(RISE), "fold": HeroPierced._lined(FOLD)}
	_tones(Color(1.0, 0.88, 0.92), Color(0.62, 0.16, 0.34), Color(0.17, 0.06, 0.16))


func _hinge() -> Vector3:
	return Vector3(0, -0.005, 0.045)


func _cloak() -> void:
	for x: float in [-1.0, 1.0]:  # the scarf, still wound round it, and all of it behind when it runs
		var lengths: Array = []
		for i: int in 8:
			lengths.append((1.15 if x < 0.0 else 0.80) + 0.07 * i)
		var side := Drape.new(8, 11, lengths, 0.60, 0.95, PURPLE * (1.0 if x < 0.0 else 0.88), 0.36, false, 0.004)
		_drape(side, func() -> Array: return Drape.row(chest, Vector3(x * 0.03, 0.56, -0.235), Vector3(x * 0.215, 0.52, 0.10), 8, Vector3(x * 0.55, -1.0, 0.10)),
			func() -> Array: return [[hips.origin, chest * Vector3(0, 0.35, 0.03), 0.215], [_parts["upper_l"].global_position, _parts["fore_l"].global_position, 0.10], [_parts["upper_r"].global_position, _parts["fore_r"].global_position, 0.10]] + _leg_cores(0.12))
	var pall := Drape.new(13, 9, 0.92, 0.80, 1.35, PURPLE * 0.94, 0.55, false, 0.006)
	_drape(pall, func() -> Array:
		var out: Array = []
		for i: int in 13:
			var a := lerpf(-1.5, 1.5, i / 12.0)
			out.append([chest * Vector3(sin(a) * 0.165, 0.57 - 0.05 * absf(sin(a)), 0.03 - cos(a) * 0.255), (chest.basis * Vector3(sin(a) * 0.45, -1.0, -0.10)).normalized()])
		return out, func() -> Array: return [[hips * Vector3(0, -0.1, 0), chest * Vector3(0, 0.02, 0.0), 0.205], [chest * Vector3(0, 0.05, 0.03), chest * Vector3(0, 0.50, 0.03), 0.275]] + _leg_cores(0.13))
	var rags := Drape.new(11, 6, 0.46, 0.75, 0.95, Color(0.235, 0.195, 0.245), 0.62, false, 0.02)  # his skirt, over its loins
	_drape(rags, func() -> Array:
		var out: Array = []
		for i: int in 11:
			var a := lerpf(-2.1, 2.1, i / 10.0)
			var o := Vector3(sin(a), 0, -cos(a))
			out.append([hips * Vector3(o.x * 0.135, 0.02, 0.01 + o.z * 0.155), (hips.basis * (o + Vector3(0, -0.4, 0)) + Vector3.DOWN * 0.8).normalized()])
		return out, func() -> Array: return [[hips * Vector3(0, -0.12, 0), hips * Vector3(0, 0.3, 0), 0.15]] + _leg_cores(0.11))
	for i: int in 8:  # bone, iron and fur, thinner and thinner
		var m := LowPoly.new()
		m.lift = 0.9
		var r := 0.044 - 0.0045 * i
		m.paint = tone["pelt"] * 1.2
		_bone(m, Vector3.ZERO, Vector3(0, -0.14, 0), r, r * 0.82, 6)
		if i < 5:
			m.paint = tone["iron"]
			m.cone(Vector3(0, -0.05, 0), r * 1.25, r * 1.1, 0.035, 6)
			_bone(m, Vector3(0, -0.02, -r * 0.8), Vector3(0, -0.07, -r * 0.8 - 0.075), 0.017, 0.0, 4)
		if i > 1:
			for x: float in [-1.0, 1.0]:
				Forge.fur(m, Vector3(x * r * 0.5, 0.0, 0), Vector3(x * r * 0.5, -0.12, 0), Vector3(x * 0.5, -1.0, 0.5), Vector3(0, 0, 0.03), 4, 0.10 + 0.022 * i, 0.022 + 0.002 * i, tone["pelt"] * 1.15)
		_bones.append(_node(m.mesh()))
	_add_parts(["sword"])


func _shape(id: String, m: LowPoly) -> void:
	var left := id.ends_with("_l")
	var s := 1.0 if left else -1.0
	var iron: Color = tone["iron"]
	var dark: Color = tone["dark"]
	var edge: Color = tone["worn"]
	var pelt: Color = tone["pelt"]
	m.lift = 0.9
	match id.trim_suffix("_l").trim_suffix("_r"):
		"hips":
			m.paint = pelt
			Forge.loft(m, [[-0.17, 0.065, 0.085, 0, 0.01], [-0.08, 0.120, 0.140, 0, 0.015], [0.06, 0.122, 0.142, 0, 0.0], [0.20, 0.090, 0.112, 0, -0.022], [0.32, 0.090, 0.116, 0, -0.022]], 9)
			for i: int in 5:
				m.paint = iron
				_bone(m, Vector3(0, -0.12 + 0.10 * i, -0.125), Vector3(0, -0.17 + 0.10 * i, -0.215), 0.028, 0.0, 4)
			Forge.band(m, 0.10, 0.122, 0.140, 0.050, Color(0.285, 0.215, 0.185), Vector3(0.1, 0, 0.06), 9, -0.006)
			m.paint = pelt * 1.1
			Forge.fur(m, Vector3(-0.09, 0.0, -0.10), Vector3(0.09, 0.0, -0.10), Vector3(0, -1, -0.5), Vector3(0, 0.12, 0), 9, 0.14, 0.032, pelt * 1.2)
		"chest":
			m.paint = pelt
			Forge.loft(m, [[-0.04, 0.090, 0.116, 0, -0.018], [0.10, 0.118, 0.170, 0, 0.020], [0.27, 0.140, 0.222, 0, 0.055], [0.44, 0.142, 0.222, 0, 0.050], [0.56, 0.112, 0.165, 0, 0.010], [0.66, 0.070, 0.100, 0, -0.045]], 10)
			for i: int in 6:  # his ribs: hooked on the spine, open underneath, the ends standing off
				for x: float in [-1.0, 1.0]:
					var y := 0.045 + i * 0.080
					var deep := 0.150 + 0.085 * sin(minf(1.0, (i + 0.5) / 4.2) * PI * 0.5)
					var pts: Array = []
					for j: int in 9:
						var a := 0.10 + (1.95 + 0.10 * (i % 2)) * j / 8.0
						var off := 0.020 + 0.055 * pow(j / 8.0, 3.0)
						pts.append(Vector3(x * sin(a) * (0.128 + off + 0.012 * sin(i)), y - 0.055 * sin(a * 0.8) - 0.02 * j / 8.0, 0.045 - cos(a) * (deep + off * 0.6)))
					m.paint = iron.lerp(edge, 0.25)
					Forge.curl(m, pts, 0.021, 0.006, 5)
			for i: int in [0, 1, 4, 5]:  # the spine stands up through it, except where the sword does
				m.paint = iron if i % 2 else dark
				_bone(m, Vector3(0, 0.02 + 0.10 * i, -0.135 - 0.02 * sin(i * 0.7)), Vector3(0, -0.06 + 0.10 * i, -0.265 - 0.045 * sin(i * 0.7)), 0.034, 0.0, 4)
			for up: bool in [true, false]:  # torn open where the sword goes in and where it comes out
				var c := SEAT + LEAN * (0.235 if up else -0.225)
				var o := LEAN if up else -LEAN
				var u := o.cross(Vector3.RIGHT).normalized()
				m.paint = VOID
				m.stone(c, Vector3(0.075, 0.095, 0.050), 0.12, 3)
				m.paint = HeroVigil.WOUND
				m.stone(c + o * 0.022, Vector3(0.044, 0.060, 0.034), 0.2, 3)
				for j: int in 8:
					var a := TAU * (j + 0.3 * sin(j * 2.7)) / 8.0
					var w := Vector3.RIGHT * sin(a) + u * cos(a)
					m.paint = edge if j % 3 else iron
					_bone(m, c + w * 0.075 - o * 0.02, c + w * 0.135 + o * (0.10 + 0.05 * absf(sin(j * 1.9))), 0.032, 0.0, 3)
				var lines: Array = []
				for x: float in [-1.0, 1.0]:
					for j: int in 3:
						var line: Array = []
						for n: int in 4:
							var a := (0.30 + 0.32 * n) * x
							var y := c.y + (j - 1) * (0.05 + 0.055 * n) + 0.018 * (1 if (n + j) % 2 else -1)
							line.append(Vector3(sin(a) * 0.158, y, 0.045 + (-1.0 if up else 1.0) * cos(a) * 0.238))
						lines.append(line)
				HeroVigil._cracks(m, lines)
			Forge.fur(m, Vector3(0, 0.62, 0.10), Vector3(0, 0.30, 0.27), Vector3(0, -0.6, 1.0), Vector3(0.06, 0, 0), 12, 0.17, 0.035, pelt * 1.15)
			Forge.band(m, 0.600, 0.125, 0.165, 0.10, PURPLE * 0.95, Vector3(-0.30, 0, 0.06), 10, -0.030)
		"neck":
			m.lift = 1.3
			m.paint = pelt * 1.05
			Forge.loft(m, [[-0.10, 0.115, 0.165, 0, 0.02], [0.10, 0.100, 0.135, 0, 0.01], [0.28, 0.086, 0.110], [0.42, 0.074, 0.092, 0, 0.0]], 8)
			Forge.band(m, 0.030, 0.125, 0.170, 0.100, PURPLE * 1.08, Vector3(0.16, 0, -0.08), 10, 0.005)
			for x: float in [-0.05, 0.05]:
				Forge.fur(m, Vector3(x, 0.40, -0.07), Vector3(x, 0.02, -0.13), Vector3(x * 6.0, -0.9, -1.0), Vector3(0.05, 0, 0), 13, 0.30, 0.046, pelt * 1.1)
				Forge.fur(m, Vector3(x * 0.8, 0.36, 0.07), Vector3(x, 0.04, 0.13), Vector3(x * 6.0, -1.0, 0.7), Vector3(0.05, 0, 0), 9, 0.22, 0.038, pelt * 1.05)
			for x: float in [-1.0, 1.0]:
				Forge.fur(m, Vector3(x * 0.075, 0.38, 0.0), Vector3(x * 0.105, 0.06, 0.02), Vector3(x, -1.1, -0.2), Vector3(0, 0, 0.09), 13, 0.25, 0.042, pelt * 1.2)
		"head":
			m.lift = 1.4
			_forwards(m)
			m.paint = pelt * 1.1
			Forge.loft(m, [[-0.10, 0.050, 0.060, 0, 0.035], [0.0, 0.084, 0.088, 0, 0.045], [0.10, 0.078, 0.078, 0, 0.045], [0.18, 0.050, 0.052, 0, 0.032], [0.36, 0.033, 0.034, 0, 0.020], [0.455, 0.024, 0.022, 0, 0.016]], 9)
			# the helm: over the brow and down the whole snout to a point, ridge and all
			Forge.plate(m, [[-0.075, 0.076, 0.088, 0, 0.048, 0.010], [0.02, 0.096, 0.104, 0, 0.048, 0.022], [0.115, 0.088, 0.090, 0, 0.046, 0.026]], -1.75, 1.75, 8, iron, edge, 0.010, 0.012)
			Forge.plate(m, [[0.115, 0.086, 0.088, 0, 0.046, 0.024], [0.20, 0.058, 0.060, 0, 0.034, 0.022], [0.36, 0.040, 0.041, 0, 0.022, 0.018], [0.50, 0.012, 0.014, 0, 0.004, 0.010]], -1.5, 1.5, 8, dark, edge, 0.008, 0.010)
			m.at = Transform3D.IDENTITY
			m.paint = iron  # the hook, longer than it was
			Forge.curl(m, [Vector3(0, 0.115, 0.01), Vector3(0, 0.185, -0.090), Vector3(0, 0.215, -0.210), Vector3(0, 0.205, -0.330), Vector3(0, 0.160, -0.440), Vector3(0, 0.085, -0.500), Vector3(0, 0.020, -0.480), Vector3(0, 0.005, -0.425)], 0.060, 0.005, 6)
			m.paint = edge
			Forge.curl(m, [Vector3(0, 0.020, 0.500), Vector3(0, 0.080, 0.36), Vector3(0, 0.118, 0.20), Vector3(0, 0.162, 0.10), Vector3(0, 0.180, 0.02), Vector3(0, 0.242, -0.095), Vector3(0, 0.268, -0.215)], 0.007, 0.007, 4)
			for x: float in [-1.0, 1.0]:
				m.paint = pelt * 0.9  # ears, laid back under the iron
				_bone(m, Vector3(x * 0.072, 0.095, -0.030), Vector3(x * 0.150, 0.285, -0.120), 0.042, 0.0, 4)
				m.paint = edge
				Forge.curl(m, [Vector3(x * 0.012, 0.128, 0.175), Vector3(x * 0.058, 0.122, 0.120), Vector3(x * 0.100, 0.112, 0.030), Vector3(x * 0.125, 0.120, -0.070)], 0.010, 0.004, 4)
				m.paint = VOID
				_bone(m, Vector3(x * 0.048, 0.080, 0.172), Vector3(x * 0.088, 0.098, 0.070), 0.020, 0.014, 4)
				m.paint = tone["light"]
				_bone(m, Vector3(x * 0.057, 0.086, 0.160), Vector3(x * 0.094, 0.100, 0.082), 0.011, 0.006, 4)
				m.paint = VOID
				for i: int in 3:
					m.box(Vector3(x * (0.040 - 0.004 * i), 0.046 - 0.004 * i, 0.270 + 0.045 * i), Vector3(0.010, 0.010, 0.022))
			_fangs(m, [[0.040, 0.008, 0.20, 0.030], [0.037, 0.008, 0.24, 0.034], [0.034, 0.008, 0.28, 0.030], [0.031, 0.006, 0.32, 0.036], [0.027, 0.004, 0.385, 0.075], [0.012, 0.0, 0.43, 0.030]], false)
		"jaw":
			m.lift = 1.3
			_forwards(m)
			m.paint = pelt * 0.9
			Forge.loft(m, [[-0.02, 0.055, 0.036, 0, -0.020], [0.12, 0.038, 0.024, 0, -0.018], [0.30, 0.024, 0.016, 0, -0.012], [0.38, 0.015, 0.012, 0, -0.006]], 7)
			m.at = Transform3D.IDENTITY
			m.paint = Color(0.26, 0.10, 0.12)
			m.box(Vector3(0, -0.002, 0.17), Vector3(0.040, 0.012, 0.26))
			_fangs(m, [[0.036, -0.002, 0.13, 0.028], [0.033, -0.002, 0.17, 0.034], [0.029, 0.0, 0.21, 0.028], [0.026, 0.0, 0.25, 0.030], [0.021, 0.0, 0.325, 0.062]], true)
			Forge.fur(m, Vector3(0, -0.04, 0.02), Vector3(0, -0.03, 0.20), Vector3(0, -1, -0.4), Vector3(0.025, 0, 0), 6, 0.085, 0.020, pelt)
		"thigh":
			m.paint = pelt
			Forge.loft(m, [[0.08, 0.055, 0.080], [-0.02, 0.085, 0.140], [-0.20, 0.076, 0.115, 0, 0.01], [-0.40, 0.050, 0.070, 0, 0.01], [-legs.x, 0.040, 0.052]], 8)
			Forge.plate(m, [[0.02, 0.095, 0.150], [-0.13, 0.096, 0.142, 0, 0.006], [-0.29, 0.076, 0.108, 0, 0.012]], s * PI * 0.5 - 1.35, s * PI * 0.5 + 1.35, 8, iron, edge)
			Forge.plate(m, [[-0.27, 0.078, 0.106, 0, 0.012], [-0.43, 0.060, 0.078, 0, 0.012]], s * PI * 0.5 - 1.25, s * PI * 0.5 + 1.25, 7, dark, edge, 0.012)
			Forge.fur(m, Vector3(0, 0, -0.10), Vector3(0, -0.38, -0.055), Vector3(0, -0.5, -1), Vector3(0.04, 0, 0), 8, 0.13, 0.028, pelt * 1.15)
		"shin":
			m.paint = pelt
			Forge.loft(m, [[0.03, 0.046, 0.058], [-0.10, 0.048, 0.066, 0, -0.012], [-0.30, 0.030, 0.038, 0, -0.006], [-legs.y, 0.024, 0.030]], 7)
			Forge.plate(m, [[0.075, 0.032, 0.036, 0, 0.018, 0.02], [0.0, 0.058, 0.064, 0, 0.010, 0.03], [-0.10, 0.046, 0.050, 0, 0.008, 0.02]], -1.7, 1.7, 7, dark, edge, 0.010)
			Forge.plate(m, [[-0.12, 0.048, 0.056, 0, 0, 0.018], [-0.42, 0.034, 0.038, 0, 0, 0.010]], -1.5, 1.5, 7, iron, edge, 0.012)
		"hock":
			m.lift = 0.3
			m.paint = pelt * 1.1
			Forge.loft(m, [[0.03, 0.026, 0.036, 0, -0.006], [-0.08, 0.024, 0.027], [-hock, 0.028, 0.030]], 7)
			Forge.plate(m, [[-0.03, 0.036, 0.040], [-0.24, 0.033, 0.036]], -1.9, 1.9, 7, iron, edge, 0.010)
			m.paint = iron  # his spur, on its heel
			_bone(m, Vector3(0, 0.01, -0.02), Vector3(0, 0.07, -0.13), 0.020, 0.0, 4)
		"foot":
			m.lift = 0.05
			_pad(m, 0.95, 0.055)
		"upper":
			m.paint = pelt
			Forge.loft(m, [[0.12, 0.050, 0.080], [0.0, 0.078, 0.125], [-0.18, 0.066, 0.094], [-0.36, 0.048, 0.060], [-arms.x, 0.040, 0.050]], 8)
			for i: int in 3:  # the same small sharp shoulder, one plate under the other
				var y := 0.130 - i * 0.075
				Forge.plate(m, [[y + 0.02, 0.060, 0.086, s * 0.010], [y - 0.05, 0.100 - 0.004 * i, 0.144 - 0.010 * i, s * 0.014], [y - 0.13, 0.110 - 0.010 * i, 0.150 - 0.018 * i, s * 0.022]], s * PI * 0.5 - 1.35, s * PI * 0.5 + 1.35, 8, iron if i != 1 else dark, edge, 0.013)
			m.paint = iron
			_bone(m, Vector3(s * 0.080, 0.090, -0.01), Vector3(s * 0.170, 0.215, -0.070), 0.040, 0.0, 4)
			_bone(m, Vector3(s * 0.090, 0.020, -0.05), Vector3(s * 0.170, 0.090, -0.140), 0.030, 0.0, 4)
			Forge.fur(m, Vector3(0, -0.10, -0.07), Vector3(0, -0.46, -0.04), Vector3(0, -0.6, -1), Vector3(0.03, 0, 0), 8, 0.12, 0.024, pelt * 1.15)
		"fore":
			m.lift = 0.6
			m.paint = pelt
			Forge.loft(m, [[0.03, 0.042, 0.054], [-0.14, 0.037, 0.045], [-0.40, 0.026, 0.030], [-arms.y, 0.027, 0.030]], 7)
			Forge.plate(m, [[-0.05, 0.052, 0.062, 0, 0, 0.012], [-0.22, 0.044, 0.052, 0, 0, 0.012], [-0.48, 0.035, 0.040, 0, 0, 0.008]], -1.9, 1.9, 8, iron, edge)
			if not left:
				HeroVigil._cracks(m, [[Vector3(-0.030, 0.0, 0.062), Vector3(0.030, -0.10, 0.074), Vector3(-0.020, -0.20, 0.070), Vector3(0.020, -0.32, 0.062), Vector3(-0.010, -0.46, 0.054)], [Vector3(0.030, -0.10, 0.074), Vector3(0.062, -0.19, 0.030)]])
			m.paint = dark
			_bone(m, Vector3(0, 0.0, -0.04), Vector3(0, 0.075, -0.155), 0.028, 0.0, 4)
			Forge.fur(m, Vector3(0, -0.06, -0.04), Vector3(0, -0.40, -0.025), Vector3(0, -0.7, -1), Vector3(0.02, 0, 0), 7, 0.10, 0.020, pelt * 1.15)
		"fist":
			m.lift = 0.2
			m.paint = pelt * 1.1
			Forge.loft(m, [[0.01, 0.027, 0.030], [-0.10, 0.027, 0.028], [-pastern + 0.03, 0.036, 0.036]], 7)
			m.at = Transform3D(Basis.IDENTITY, Vector3(0, -pastern - 0.004, 0.012))
			_pad(m, 1.0, 0.065)
			m.at = Transform3D.IDENTITY
		"sword":
			var him := HeroVigil.new()
			him._measure()
			him._shape("sword", m)
			him.free()


func extras() -> Array:
	return _bones


func dress(floor_y: float) -> void:
	super(floor_y)
	var here := global_transform
	var root := hips * Vector3(0, -0.15, -0.02)
	var shape: Array = [root]
	var sway := 0.22 * sin(_clock * 0.045) + 0.12 * sin(gait.phase * TAU) * _run
	var ways: Array = [Vector3(0, 0.05, -1), Vector3(0, -0.45, -1), Vector3(0, -0.7, -0.8), Vector3(0, -0.6, -0.7), Vector3(0, -0.25, -0.9), Vector3(0, 0.1, -1), Vector3(0, 0.35, -0.9), Vector3(0, 0.5, -0.7)]
	for i: int in 8:
		var flat_out := Vector3(0, 0.22 * cos(gait.phase * TAU - i * 0.55), -1)
		var way := ((ways[i] as Vector3).lerp(flat_out, 0.85 * _run) + Vector3(sway * (0.3 + 0.2 * i), 0, 0)).normalized()
		shape.append(shape[-1] + here.basis * way * 0.13)
	_tail.tick(root, [], floor_y, shape, 0.16, 0.04)
	for i: int in 8:
		_bones[i].global_transform = _hang(_tail.at[i], _tail.at[i + 1], -here.basis.y)
	if not bare:
		sword = seated()
		_parts["sword"].global_transform = sword


## The sword as it stands in its back. It works a little with every breath and every stride.
func seated() -> Transform3D:
	var lean := (LEAN + Vector3(0.018 * sin(_clock * 0.05), 0.03 * sin(gait.phase * TAU) * _run, 0)).normalized()
	return _hang(chest * (SEAT + lean * out), chest * SEAT, chest.basis.x)
