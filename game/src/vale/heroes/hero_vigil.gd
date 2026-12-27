class_name HeroVigil
extends KnightRig
## The Vigil. He was set to watch over a dead king for one night, and nobody came to say the night was over. Tall and thin as
## a candle, in mourning purple, helm like a heron's head. What he was watching got up; he is still holding it in, with his own
## sword, through his own chest. One arm has already gone over to it.

const PURPLE: Color = Color(0.315, 0.195, 0.335)
const ASH: Color = Color(0.33, 0.30, 0.33)
const WOUND: Color = Color(1.0, 0.10, 0.12, 0.0)   # what shows wherever he is open
const BURNT: Color = Color(0.115, 0.098, 0.120)

## Nightfall. He gets his hand on the hilt and pushes it deeper. It does not help. The black arm goes first, then the other; every
## time something breaks in him the sword comes back out a hand's breadth.
const DUSK: Dictionary = {
	"s": [[0, 0.46], [14, 0.47], [21, 0.36, true], [32, 0.36], [35, 0.52, true], [50, 0.47], [55, 0.47], [59, 0.66, true], [74, 0.62], [80, 0.80, true], [92, 0.80], [95, 0.96, true], [130, 0.96]],
	"gr": [[0, 0.0], [12, 1.0], [32, 1.0], [35, 0.0]], "gl": [[0, 1.0], [14, 1.0], [24, 0.0]], "gw": [[0, 0.0], [22, 0.0], [32, 1.0], [54, 1.0], [59, 0.0]],
	"cr": [[0, 0.2], [5, -0.05], [12, 1.0], [32, 1.0], [36, -0.15]], "cl": [[0, 0.7], [16, 0.1], [32, 0.55], [54, 0.55], [59, -0.15]], "up": [[0, 0.0], [12, 0.9], [32, 0.7], [38, 0.0]],
	"hip": [[0, Vector3(0.01, 1.47, 0.02)], [12, Vector3(0, 1.45, 0.0)], [21, Vector3(0, 1.32, 0.0), true], [32, Vector3(0, 1.30, -0.02)], [35, Vector3(0.05, 1.38, -0.08), true], [48, Vector3(0, 1.16, -0.05)], [59, Vector3(-0.05, 1.26, -0.08), true], [73, Vector3(0, 0.90, -0.22)], [80, Vector3(0, 0.96, -0.24), true], [90, Vector3(0, 0.80, -0.30)], [104, Vector3(0, 0.80, -0.30)]],
	"hipr": [[0, Vector3(-3, 5, -2)], [21, Vector3(12, 4, 0)], [35, Vector3(-8, -12, 6), true], [48, Vector3(22, 0, 0)], [59, Vector3(-4, 14, -6), true], [73, Vector3(46, 0, 0)], [104, Vector3(58, 0, 0)]],
	"chestr": [[0, Vector3(-9, 4, 4)], [12, Vector3(-16, -4, 0)], [21, Vector3(26, 6, 0), true], [32, Vector3(30, 4, 0)], [35, Vector3(-26, -28, 14), true], [48, Vector3(38, 6, 0)], [59, Vector3(-22, 28, -14), true], [73, Vector3(44, 0, 0)], [80, Vector3(10, -10, 8), true], [90, Vector3(42, 0, 0)], [95, Vector3(8, 0, 0), true], [104, Vector3(36, 0, 0)]],
	"headr": [[0, Vector3(20, -6, -6)], [12, Vector3(-6, 0, 0)], [21, Vector3(26, 0, 0)], [32, Vector3(28, 0, 0)], [35, Vector3(-30, -26, -16), true], [48, Vector3(20, 0, 0)], [59, Vector3(-34, 22, 14), true], [73, Vector3(18, 0, 0)], [80, Vector3(-40, -14, -8), true], [90, Vector3(8, 0, 0)], [96, Vector3(-34, 10, 10), true], [104, Vector3(-16, 0, 0)]],
	"hr": [[0, Vector3(-0.43, 1.02, 0.08)], [6, Vector3(-0.78, 1.90, 0.16)], [12, Vector3(-0.42, 2.36, -0.16)], [32, Vector3(-0.42, 2.0, -0.20)], [35, Vector3(-0.92, 1.96, 0.05), true], [48, Vector3(-0.56, 1.05, 0.50)], [60, Vector3(-0.50, 0.80, 0.62)], [73, Vector3(-0.32, 0.20, 0.62)], [104, Vector3(-0.30, 0.16, 0.60)]],
	"hl": [[0, Vector3(0.36, 1.30, 0.50)], [22, Vector3(0.40, 1.20, 0.45)], [54, Vector3(0.30, 1.20, 0.40)], [59, Vector3(0.90, 1.78, 0.08), true], [73, Vector3(0.40, 0.62, 0.62)], [80, Vector3(0.30, 0.18, 0.66)], [104, Vector3(0.30, 0.16, 0.64)]],
	"heat": [[0, 1.7], [21, 2.6], [35, 5.0, true], [48, 2.6], [59, 5.0, true], [73, 2.8], [80, 5.5, true], [90, 3.2], [95, 5.5, true], [104, 4.0]],
	"er": [[0, Vector3(-0.9, -0.5, -0.45)], [6, Vector3(-1, 0.1, -0.2)], [13, Vector3(-0.75, 0.8, 0.3)], [32, Vector3(-0.75, 0.8, 0.3)], [42, Vector3(-0.9, -0.6, -0.35)]],
	"fl": [[0, Vector3(0.17, 0, 0.18)], [48, Vector3(0.17, 0, 0.18)], [56, Vector3(0.20, 0.08, 0.14)], [64, Vector3(0.22, 0, 0.10), true]], "fr": [[0, Vector3(-0.17, 0, -0.10)], [58, Vector3(-0.17, 0, -0.10)], [66, Vector3(-0.19, 0.08, -0.35)], [72, Vector3(-0.20, 0, -0.62), true]], "rr": [[0, 0.0], [60, 0.0], [72, 46.0]]}
## Daybreak, on his knees, with it half out of him. Once more, to the guard; then up.
const DAWN: Dictionary = {
	"s": [[0, 0.96], [104, 0.90], [118, 0.92], [122, 0.44, true], [140, 0.46]],
	"gr": [[0, 0.0], [104, 0.0], [113, 1.0], [130, 1.0], [140, 0.0]], "gl": [[0, 0.0], [152, 0.0], [172, 1.0]], "gw": [[0, 0.0], [104, 0.0], [112, 1.0], [140, 1.0], [156, 0.0]],
	"cr": [[0, 0.0], [106, -0.05], [114, 1.0], [130, 1.0], [140, 0.2]], "cl": [[0, 0.0], [112, 0.55], [150, 0.4], [172, 0.7]], "up": [[0, 0.0], [104, 0.0], [113, 0.8], [130, 0.5], [142, 0.0]],
	"heat": [[0, 4.0], [104, 3.5], [118, 2.8], [122, 6.0, true], [142, 3.0], [180, 1.7]],
	"hip": [[0, Vector3(0, 0.84, -0.26)], [104, Vector3(0, 0.80, -0.22)], [118, Vector3(0, 0.88, -0.16)], [122, Vector3(0, 0.78, -0.10), true], [150, Vector3(0, 1.10, -0.06)], [180, Vector3(0.01, 1.47, 0.02)]],
	"hipr": [[0, Vector3(50, 0, 0)], [104, Vector3(44, 0, 0)], [118, Vector3(8, 0, 0)], [122, Vector3(22, 0, 0)], [150, Vector3(18, 0, 0)], [180, Vector3(-3, 5, -2)]],
	"chestr": [[0, Vector3(36, 0, 0)], [94, Vector3(40, 0, 0)], [104, Vector3(30, -10, 0), true], [118, Vector3(-16, -6, 0)], [122, Vector3(34, 0, 0), true], [136, Vector3(-14, 0, 2)], [150, Vector3(18, 0, 0)], [182, Vector3(-9, 4, 4)]],
	"headr": [[0, Vector3(6, 0, 0)], [34, Vector3(-20, 0, 0), true], [104, Vector3(16, 0, 0)], [118, Vector3(-16, 0, 0)], [122, Vector3(32, 0, 0)], [136, Vector3(-32, 0, 0)], [152, Vector3(10, 0, 0)], [186, Vector3(20, -6, -6)]],
	"hr": [[0, Vector3(-0.30, 0.16, 0.56)], [102, Vector3(-0.30, 0.16, 0.56)], [108, Vector3(-0.80, 1.20, 0.20)], [114, Vector3(-0.42, 1.80, -0.24)], [130, Vector3(-0.42, 1.80, -0.24)], [144, Vector3(-0.80, 1.40, 0.10)], [178, Vector3(-0.43, 1.02, 0.08)]],
	"hl": [[0, Vector3(0.30, 0.16, 0.60)], [102, Vector3(0.30, 0.16, 0.60)], [112, Vector3(0.30, 0.95, 0.40)], [180, Vector3(0.36, 1.30, 0.50)]],
	"er": [[0, Vector3(-0.9, -0.6, -0.35)], [106, Vector3(-1, 0.1, -0.2)], [114, Vector3(-0.75, 0.8, 0.3)], [130, Vector3(-0.75, 0.8, 0.3)], [146, Vector3(-0.9, -0.5, -0.45)]],
	"fl": [[0, Vector3(0.20, 0, 0.10)], [140, Vector3(0.20, 0, 0.10)], [152, Vector3(0.17, 0, 0.18)]], "fr": [[0, Vector3(-0.20, 0, -0.60)], [140, Vector3(-0.20, 0, -0.60)], [152, Vector3(-0.18, 0.10, -0.30)], [162, Vector3(-0.17, 0, -0.10)]], "rr": [[0, 46.0], [140, 46.0], [156, 0.0]]}


func _measure() -> void:
	tone = {"iron": Color(0.275, 0.268, 0.292), "dark": Color(0.165, 0.156, 0.180), "worn": Color(0.445, 0.425, 0.42), "hide": Color(0.285, 0.215, 0.185), "skin": Color(0.17, 0.155, 0.17), "light": WOUND, "claw": BURNT * 1.2, "nail": Color(0.42, 0.39, 0.37)}
	legs = Vector2(0.67, 0.66)
	arms = Vector2(0.47, 0.46)
	shoulders = Vector3(0.235, 0.50, 0.0)
	neck = Vector3(0, 0.67, 0.03)
	hip_wide = 0.105
	long = 1.66
	stoop = 9.0
	held = 1.16
	stand = {"hip": Vector3(0.01, 1.47, 0.02), "hipr": Vector3(-3, 5, -2), "chestr": Vector3(-9, 4, 4), "headr": Vector3(20, -6, -6), "fl": Vector3(0.17, 0, 0.18), "fr": Vector3(-0.17, 0, -0.10),
		"s": 0.46, "free": 0.0, "gr": 0.0, "gl": 1.0, "cl": 0.7, "cr": 0.2, "flat": Vector3(1, 0, 0),
		"hr": Vector3(-0.43, 1.02, 0.08), "hl": Vector3(0.36, 1.30, 0.50), "er": Vector3(-0.9, -0.5, -0.45), "el": Vector3(1.0, -0.45, -0.15)}
	guard = {"s": 1.2, "free": 1.0, "gr": 1.0, "gl": 0.0, "cr": 1.0, "hip": Vector3(0, 1.36, 0), "hipr": Vector3(4, -32, 0), "chestr": Vector3(8, -10, -4), "headr": Vector3(2, 40, 0), "fl": Vector3(0.20, 0, 0.44), "fr": Vector3(-0.24, 0, -0.40),
		"hr": Vector3(-0.46, 1.62, 0.16), "hl": Vector3(0.40, 1.62, 0.46), "pom": 0.0, "way": Vector3(-0.60, 0.62, -0.36), "flat": Vector3(0.3, 0.2, 1), "cl": 0.25, "er": Vector3(-0.9, -0.7, -0.35), "el": Vector3(0.9, -0.7, -0.35)}
	moves = {"turn": _lined(DUSK), "wake": _lined(DAWN)}
	_tones(Color(1.0, 0.88, 0.92), Color(0.62, 0.16, 0.34), Color(0.17, 0.06, 0.16))


func _cloak() -> void:
	var skirt := Drape.new(15, 9, 1.26, 0.95, 1.85, Color(0.235, 0.195, 0.245), 0.42)
	_drape(skirt, func() -> Array: return Drape.belt(hips, 15, 0.12, TAU - 0.75, -0.02, 0.150, 0.125, 0.16), func() -> Array: return _leg_cores(0.115))
	var over := Drape.new(11, 6, 0.68, 0.72, 1.05, ASH, 0.55)
	_drape(over, func() -> Array: return Drape.belt(hips, 11, -2.3, 1.1, 0.05, 0.165, 0.140, 0.20), func() -> Array: return _leg_cores(0.150))
	var lengths: Array = []
	for i: int in 9:
		lengths.append(0.95 + 0.62 * float(i) / 8.0)
	var tail := Drape.new(9, 12, lengths, 0.44, 0.60, PURPLE, 0.30, false, 0.008)
	_drape(tail, _scarf_pins, func() -> Array: return [[hips.origin, chest * Vector3(0, 0.44, -0.01), 0.20], [_parts["upper_r"].global_position, _parts["fore_r"].global_position, 0.09]] + _leg_cores(0.17))
	var short := Drape.new(5, 7, 0.62, 0.20, 0.24, PURPLE * 0.85, 0.35, false, 0.01)
	_drape(short, func() -> Array: return Drape.row(chest, Vector3(0.10, 0.60, -0.15), Vector3(0.24, 0.55, -0.06), 5, Vector3(0.1, -1, -0.4)), func() -> Array: return [[hips.origin, chest * Vector3(0, 0.44, -0.01), 0.21]])


func _scarf_pins() -> Array:
	return Drape.row(chest, Vector3(0.04, 0.60, -0.16), Vector3(-0.27, 0.54, -0.05), 9, Vector3(-0.3, -1, -0.5))


func _shape(id: String, m: LowPoly) -> void:
	var left := id.ends_with("_l")
	var s := 1.0 if left else -1.0
	var iron: Color = tone["iron"]
	var dark: Color = tone["dark"]
	var edge: Color = tone["worn"]
	var hide: Color = tone["hide"]
	var part := id.trim_suffix("_l").trim_suffix("_r")
	m.lift = {"hips": 1.2, "chest": 1.4, "head": 2.0, "thigh": 0.9, "shin": 0.65, "foot": 0.1}.get(part, 1.4)
	match part:
		"hips":
			m.paint = dark
			Forge.loft(m, [[-0.16, 0.135, 0.115], [-0.02, 0.150, 0.122], [0.10, 0.112, 0.098]], 9)
			Forge.band(m, 0.035, 0.150, 0.128, 0.045, hide, Vector3(0, 0, 0.10))
			Forge.band(m, -0.035, 0.162, 0.138, 0.038, hide * 0.85, Vector3(0.05, 0, -0.26))
			m.paint = edge
			m.box(Vector3(0.015, 0.038, 0.136), Vector3(0.055, 0.060, 0.020))
			m.paint = hide  # a strap with an iron ring, and a candle case
			m.box(Vector3(-0.075, -0.15, 0.150), Vector3(0.034, 0.22, 0.014), Vector3(-0.06, -0.3, 0.04))
			m.paint = edge
			for i: int in 8:
				var a := TAU * i / 8.0
				var b := TAU * (i + 1) / 8.0
				_bone(m, Vector3(-0.082 + sin(a) * 0.042, -0.295 + cos(a) * 0.042, 0.158), Vector3(-0.082 + sin(b) * 0.042, -0.295 + cos(b) * 0.042, 0.158), 0.009, 0.009, 4)
			m.paint = iron
			m.cone(Vector3(-0.165, -0.22, 0.07), 0.038, 0.038, 0.15, 7).cone(Vector3(-0.165, -0.07, 0.07), 0.043, 0.030, 0.030, 7)
			m.paint = edge
			m.cone(Vector3(-0.165, -0.17, 0.07), 0.042, 0.042, 0.012, 7)
		"chest":
			m.paint = tone["skin"]
			Forge.loft(m, [[-0.02, 0.105, 0.092], [0.16, 0.112, 0.095], [0.34, 0.165, 0.115], [0.48, 0.185, 0.110], [0.56, 0.130, 0.085], [0.64, 0.060, 0.060, 0, 0.01]], 10)
			Forge.plate(m, [[0.17, 0.128, 0.112, 0, 0, 0.02], [0.30, 0.172, 0.132, 0, 0, 0.035], [0.43, 0.196, 0.138, 0, 0, 0.030], [0.53, 0.172, 0.112, 0, 0, 0.0]], -PI, PI, 14, dark, edge, 0.010)
			_burst(m, tone)
			for i: int in 5:  # his own ribs, in iron, on the outside; three of them broken where it comes through
				for x: float in [-1.0, 1.0]:
					var y := 0.185 + i * 0.062
					var r := 0.150 + 0.046 * sin(minf(1.0, (i + 0.6) / 3.6) * PI * 0.5)
					var pts: Array = []
					for j: int in 7:
						var broken := 0.52 if i in [1, 2, 3] else 0.0
						var a := 0.10 + broken + (1.75 - broken) * j / 6.0
						pts.append(Vector3(x * sin(a) * r, y + 0.050 * sin(a * 0.85) - 0.010 * j * 0.6, cos(a) * r * 0.80 + 0.034 * maxf(0.0, cos(a)) + (0.055 if broken > 0.0 and j == 0 else 0.0)))
					m.paint = iron.lerp(edge, 0.22)
					Forge.curl(m, pts, 0.018, 0.010, 4)
			m.paint = edge
			Forge.curl(m, [Vector3(0, 0.43, 0.172), Vector3(0, 0.51, 0.130)], 0.013, 0.018, 4)
			m.paint = PURPLE  # the scarf, wound twice
			Forge.band(m, 0.565, 0.175, 0.150, 0.085, PURPLE * 0.98, Vector3(0.14, 0, 0.10), 11, 0.01)
			Forge.band(m, 0.625, 0.138, 0.132, 0.085, PURPLE * 1.10, Vector3(0.20, 0, -0.12), 11, 0.015)
			Forge.band(m, 0.505, 0.205, 0.150, 0.050, PURPLE * 0.78, Vector3(0.10, 0, 0.16), 11, 0.0)
		"head":  # narrow, ridged, blind but for one slit; the crown runs back into a hook
			Forge.loft_painted(m, [[-0.105, 0.028, 0.030, 0, 0.070, 0.015], [-0.03, 0.062, 0.072, 0, 0.038, 0.030], [0.07, 0.076, 0.098, 0, 0.012, 0.038], [0.18, 0.084, 0.112, 0, 0.0, 0.036], [0.27, 0.080, 0.112, 0, -0.012, 0.028], [0.35, 0.056, 0.086, 0, -0.050, 0.014]], 10, [dark, iron, iron, iron, dark])
			m.paint = iron
			Forge.curl(m, [Vector3(0, 0.30, -0.045), Vector3(0, 0.395, -0.095), Vector3(0, 0.455, -0.175), Vector3(0, 0.470, -0.270), Vector3(0, 0.430, -0.350), Vector3(0, 0.355, -0.370), Vector3(0, 0.300, -0.325), Vector3(0, 0.310, -0.265), Vector3(0, 0.350, -0.250)], 0.070, 0.008, 6)
			m.paint = edge  # the ridge and the brow
			Forge.curl(m, [Vector3(0, -0.10, 0.118), Vector3(0, -0.03, 0.146), Vector3(0, 0.07, 0.150), Vector3(0, 0.18, 0.146), Vector3(0, 0.26, 0.124), Vector3(0, 0.355, 0.040), Vector3(0, 0.435, -0.060), Vector3(0, 0.505, -0.160), Vector3(0, 0.515, -0.270)], 0.008, 0.007, 4)
			for x: float in [-1.0, 1.0]:
				Forge.curl(m, [Vector3(0, 0.150, 0.150), Vector3(x * 0.050, 0.178, 0.112), Vector3(x * 0.096, 0.190, 0.030), Vector3(x * 0.088, 0.200, -0.070)], 0.010, 0.006, 4)
				m.paint = VOID
				m.box(Vector3(x * 0.040, 0.140, 0.112), Vector3(0.060, 0.020, 0.030), Vector3(0, x * 0.72, x * 0.20))
				m.paint = tone["light"]
				m.box(Vector3(x * 0.040, 0.139, 0.120), Vector3(0.040, 0.007, 0.022), Vector3(0, x * 0.72, x * 0.20))
				m.paint = VOID  # breaths
				for i: int in 3:
					m.box(Vector3(x * (0.034 + 0.006 * i), 0.065 - 0.032 * i, 0.112 - 0.004 * i), Vector3(0.008, 0.020, 0.014), Vector3(0, x * 0.6, 0))
				m.paint = edge
			m.paint = tone["light"]  # the helm is split from the left eye down
			_bone(m, Vector3(0.044, 0.128, 0.120), Vector3(0.050, 0.060, 0.106), 0.008, 0.007, 4)
			_bone(m, Vector3(0.050, 0.060, 0.106), Vector3(0.034, -0.030, 0.108), 0.007, 0.002, 4)
			_bone(m, Vector3(0.050, 0.155, 0.108), Vector3(0.044, 0.250, 0.092), 0.005, 0.002, 4)
		"thigh":
			m.paint = tone["skin"]
			Forge.loft(m, [[0.05, 0.080, 0.085], [-0.18, 0.082, 0.086], [-legs.x, 0.052, 0.056]], 7)
			Forge.plate(m, [[-0.13, 0.096, 0.100, 0, 0, 0.02], [-0.34, 0.090, 0.094, 0, 0, 0.02], [-0.56, 0.070, 0.074, 0, 0, 0.012]], -1.9, 1.9, 8, iron, edge)
		"shin":
			m.paint = tone["skin"]
			Forge.loft(m, [[0.02, 0.054, 0.056], [-0.25, 0.056, 0.060], [-legs.y, 0.036, 0.040]], 7)
			Forge.plate(m, [[-0.05, 0.068, 0.072, 0, 0, 0.022], [-0.20, 0.071, 0.080, 0, -0.004, 0.030], [-0.40, 0.056, 0.062, 0, 0, 0.026], [-0.60, 0.048, 0.052, 0, 0, 0.016]], -2.5, 2.5, 10, iron, edge)
			Forge.plate(m, [[0.085, 0.040, 0.046, 0, 0.022, 0.03], [0.02, 0.068, 0.074, 0, 0.012, 0.04], [-0.07, 0.056, 0.062, 0, 0.010, 0.02]], -1.7, 1.7, 7, dark, edge, 0.010)
		"foot":
			for i: int in 4:
				var z := -0.055 + i * 0.062
				var h := 0.105 - 0.020 * i
				m.paint = iron if i % 2 == 0 else dark
				_bone(m, Vector3(0, h * 0.5, z), Vector3(0, h * 0.42, z + 0.072), h * 0.62, h * 0.50, 7)
			m.paint = edge
			_bone(m, Vector3(0, 0.030, 0.185), Vector3(0, 0.018, 0.315), 0.030, 0.0, 5)
			m.paint = dark
			m.box(Vector3(0, 0.012, 0.045), Vector3(0.085, 0.024, 0.23))
		"upper":
			m.paint = tone["skin"]
			Forge.loft(m, [[0.03, 0.052, 0.055], [-0.2, 0.052, 0.055], [-arms.x, 0.040, 0.043]], 7)
			Forge.plate(m, [[-0.20, 0.060, 0.064], [-0.40, 0.055, 0.058]], -2.4, 2.4, 7, iron, edge, 0.012)
			for i: int in 3:  # small, sharp, one under the other
				var y := 0.075 - i * 0.055
				Forge.plate(m, [[y + 0.020, 0.040, 0.060, s * 0.004], [y - 0.030, 0.092 - 0.006 * i, 0.098 - 0.006 * i, s * 0.010], [y - 0.090, 0.104 - 0.010 * i, 0.108 - 0.010 * i, s * 0.018]], s * PI * 0.5 - 1.9, s * PI * 0.5 + 1.9, 8, iron if i != 1 else dark, edge, 0.012)
			m.paint = iron
			_bone(m, Vector3(s * 0.075, 0.050, 0), Vector3(s * 0.150, 0.115, -0.015), 0.040, 0.0, 4)
		"fore" when not left:  # it is not his any more: burnt black, split, thick with fur at the elbow
			m.paint = BURNT
			Forge.loft(m, [[0.03, 0.058, 0.062], [-0.12, 0.066, 0.072], [-0.32, 0.048, 0.052], [-arms.y, 0.042, 0.046]], 7)
			Forge.fur(m, Vector3(0, 0.03, -0.05), Vector3(0, -0.34, -0.04), Vector3(0, 0.25, -1), Vector3(0.04, 0, 0), 9, 0.15, 0.030, BURNT * 1.25)
			_cracks(m, [[Vector3(-0.02, 0.02, 0.066), Vector3(0.025, -0.09, 0.074), Vector3(-0.015, -0.19, 0.068), Vector3(0.018, -0.29, 0.056), Vector3(-0.008, -0.41, 0.048)], [Vector3(0.025, -0.09, 0.074), Vector3(0.062, -0.17, 0.040)], [Vector3(-0.015, -0.19, 0.068), Vector3(-0.056, -0.27, 0.030)]])
		"fore":
			m.paint = tone["skin"]
			Forge.loft(m, [[0.02, 0.042, 0.045], [-arms.y, 0.032, 0.034]], 7)
			Forge.plate(m, [[-0.07, 0.060, 0.063, 0, 0, 0.012], [-0.20, 0.056, 0.060, 0, 0, 0.012], [-0.40, 0.043, 0.046, 0, 0, 0.008]], -PI, PI, 9, iron, edge)
			Forge.plate(m, [[-0.36, 0.047, 0.050], [-0.45, 0.066, 0.068]], -PI, PI, 9, dark, edge, 0.012)
			m.paint = iron
			Forge.plate(m, [[0.065, 0.044, 0.046, 0, -0.014], [0.0, 0.062, 0.064, 0, -0.012], [-0.06, 0.052, 0.054, 0, -0.006]], PI - 1.8, PI + 1.8, 7, dark, edge, 0.010)
			_bone(m, Vector3(0, 0.01, -0.06), Vector3(0, 0.05, -0.15), 0.030, 0.0, 4)
		"fist":
			if not left:
				m.paint = BURNT * 1.1
				m.stone(Vector3(0, -0.045, -0.004), Vector3(0.062, 0.070, 0.038), 0.12, 2)
				_cracks(m, [[Vector3(0.0, 0.0, -0.040), Vector3(0.012, -0.04, -0.042), Vector3(-0.006, -0.085, -0.036)]])
				return
			m.paint = iron
			m.stone(Vector3(0, -0.045, -0.004), Vector3(0.052, 0.066, 0.034), 0.10, 2)
			m.paint = edge
			m.box(Vector3(0, -0.045, -0.034), Vector3(0.070, 0.070, 0.012), Vector3.ZERO, 0.01)
		"sword":  # for lying in state beside someone, not for this
			m.paint = hide * 0.9
			_bone(m, Vector3(0, 0.17, 0), Vector3(0, -0.13, 0), 0.016, 0.019, 6)
			m.paint = edge
			for i: int in 5:
				m.cone(Vector3(0, 0.13 - i * 0.055, 0), 0.021, 0.021, 0.010, 6)
			m.stone(Vector3(0, 0.205, 0), Vector3(0.032, 0.040, 0.032), 0.05, 4)
			m.cone(Vector3(0, 0.24, 0), 0.016, 0.0, 0.05, 5)
			for x: float in [-1.0, 1.0]:  # the guard, and a smaller one below it, like a cross on a cross
				_bone(m, Vector3(0, -0.145, 0), Vector3(x * 0.225, -0.130, 0), 0.020, 0.011, 4)
				m.cone(Vector3(x * 0.225, -0.155, 0), 0.020, 0.020, 0.05, 4)
				_bone(m, Vector3(x * 0.012, -0.34, 0), Vector3(x * 0.100, -0.30, 0), 0.013, 0.004, 4)
				_bone(m, Vector3(x * 0.100, -0.30, 0), Vector3(x * 0.085, -0.245, 0), 0.009, 0.002, 4)
			m.paint = Color(0.50, 0.50, 0.55)
			m.slab(PackedVector2Array([Vector2(-0.054, -0.15), Vector2(0.054, -0.15), Vector2(0.043, -1.36), Vector2(0.0, -long), Vector2(-0.043, -1.36)]), 0.022)
			m.paint = WOUND
			m.slab(PackedVector2Array([Vector2(-0.007, -0.46), Vector2(0.007, -0.46), Vector2(0.003, -1.55), Vector2(-0.003, -1.55)]), 0.030)


## Light through black: lines of it, thin at the ends.
static func _cracks(m: LowPoly, lines: Array) -> void:
	m.paint = WOUND
	for line: Array in lines:
		for i: int in line.size() - 1:
			_bone(m, line[i], line[i + 1], 0.0085 * (1.0 - 0.6 * float(i) / line.size()), 0.0085 * (1.0 - 0.6 * float(i + 1) / line.size()), 4)


## The breastplate where the blade comes out, and behind, where it goes in: burst outwards, and red inside.
static func _burst(m: LowPoly, iron: Dictionary) -> void:
	for front: float in [1.0, -1.0]:
		var c := Vector3(0.045, 0.315, 0.150) if front > 0.0 else Vector3(-0.055, 0.525, -0.105)
		var size := 1.0 if front > 0.0 else 0.75
		m.paint = VOID
		m.stone(c, Vector3(0.080, 0.092, 0.028) * size, 0.12, 3)
		m.paint = WOUND
		m.stone(c + Vector3(0, 0, 0.012 * front), Vector3(0.046, 0.056, 0.024) * size, 0.2, 3)
		for i: int in 8:  # petals of iron, no two the same
			var a := TAU * (i + 0.3 * sin(i * 2.7)) / 8.0
			var o := Vector3(sin(a), cos(a), 0)
			var far := (0.085 + 0.045 * absf(sin(i * 1.9))) * size
			m.paint = (iron["worn"] as Color) if i % 3 else (iron["iron"] as Color)
			_bone(m, c + o * 0.082 * size - Vector3(0, 0, 0.012 * front), c + o * (0.082 * size + far * 0.55) + Vector3(0, 0, far * front), 0.034 * size, 0.0, 3)
		var lines: Array = []
		for i: int in 6 if front > 0.0 else 4:
			var a := TAU * i / 6.0 + 0.5
			var o := Vector3(sin(a), cos(a), 0)
			var at: Array = [c + o * 0.070]
			for j: int in 3:
				var p := c + o * (0.12 + 0.06 * j) + Vector3(-o.y, o.x, 0) * 0.022 * (1.0 if (i + j) % 2 else -1.0)
				p.y = clampf(p.y, 0.175 + 0.01 * j, 0.54)
				var wide := lerpf(0.150, 0.205, smoothstep(0.17, 0.40, p.y))
				p.x = clampf(p.x, -wide * 0.92, wide * 0.92)
				p.z = front * (lerpf(0.128, 0.160, smoothstep(0.17, 0.32, p.y)) - 0.035 * smoothstep(0.42, 0.54, p.y)) * sqrt(1.0 - pow(p.x / wide, 2.0))
				at.append(p)
			lines.append(at)
		_cracks(m, lines)


## With the sword in him both arms swing; with it out, it lies back along his arm, point low behind him, and dips
## with every step.
func _arms_on(p: Dictionary, k: float, run: float, a: float) -> void:
	super(p, k, run, a)
	p["gl"] *= 1.0 - k
	if sheathed:  # the black one hangs, and is dragged along more than it swings
		var late := cos(a - 0.75)
		p["hr"] = (p["hr"] as Vector3).lerp(Vector3(-0.42, (p["hip"] as Vector3).y - 0.24 + 0.05 * absf(late), 0.02 + lerpf(0.14, 0.24, run) * late), k)
		return
	var hip: float = (p["hip"] as Vector3).y
	p["pom"] *= 1.0 - k
	var swing := cos(a - 0.35)
	p["hr"] = (p["hr"] as Vector3).lerp(Vector3(-0.44, hip - 0.16 + 0.03 * swing, -0.10 + lerpf(0.10, 0.12, run) * swing), k)
	p["way"] = (p["way"] as Vector3).lerp(Vector3(-0.20, -0.42 - 0.9 * _spring.x + 0.04 * swing, -0.86), k)
	p["flat"] = (p["flat"] as Vector3).lerp(Vector3(0.9, 0.4, -0.3), k)
	p["er"] = (p["er"] as Vector3).lerp(Vector3(-0.7, -0.3, -0.9), k)
