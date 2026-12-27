class_name HeroVigil
extends KnightRig
## The Vigil. He was set to watch over a dead king for one night, and nobody came to say the night was over. Tall and thin as
## a candle, in mourning purple, with a sword made for ceremonies. Helm like a heron's head.

const PURPLE: Color = Color(0.315, 0.195, 0.335)
const ASH: Color = Color(0.33, 0.30, 0.33)


func _measure() -> void:
	tone = {"iron": Color(0.30, 0.295, 0.32), "dark": Color(0.205, 0.198, 0.222), "worn": Color(0.445, 0.425, 0.42), "hide": Color(0.285, 0.215, 0.185), "skin": Color(0.17, 0.155, 0.17), "light": Color(0.62, 0.30, 1.0, 0.0)}
	legs = Vector2(0.67, 0.66)
	arms = Vector2(0.47, 0.46)
	shoulders = Vector3(0.235, 0.50, 0.0)
	neck = Vector3(0, 0.67, 0.03)
	hip_wide = 0.105
	long = 1.66
	stoop = 9.0
	stand = {"hip": Vector3(-0.02, 1.485, 0.0), "hipr": Vector3(0, 0, 2), "chestr": Vector3(3, -4, -2), "headr": Vector3(9, 10, 3), "fl": Vector3(0.15, 0, 0.16), "fr": Vector3(-0.16, 0, -0.05),
		"hr": Vector3(-0.02, 1.68, 0.38), "hl": Vector3(0.03, 1.76, 0.38), "pom": 1.0, "way": Vector3(0.02, -1, 0.05), "er": Vector3(-1.0, -0.45, -0.15), "el": Vector3(1.0, -0.45, -0.15)}
	guard = {"hip": Vector3(0, 1.36, 0), "hipr": Vector3(4, -32, 0), "chestr": Vector3(8, -10, -4), "headr": Vector3(2, 40, 0), "fl": Vector3(0.20, 0, 0.44), "fr": Vector3(-0.24, 0, -0.40),
		"hr": Vector3(-0.46, 1.62, 0.16), "hl": Vector3(0.40, 1.62, 0.46), "pom": 0.0, "way": Vector3(-0.60, 0.62, -0.36), "flat": Vector3(0.3, 0.2, 1), "cl": 0.25, "er": Vector3(-0.9, -0.7, -0.35), "el": Vector3(0.9, -0.7, -0.35)}
	_tones(Color(0.97, 0.94, 1.0), Color(0.56, 0.38, 0.80), Color(0.18, 0.10, 0.26))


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
			for i: int in 5:  # his own ribs, in iron, on the outside
				for x: float in [-1.0, 1.0]:
					var y := 0.185 + i * 0.062
					var r := 0.150 + 0.046 * sin(minf(1.0, (i + 0.6) / 3.6) * PI * 0.5)
					var pts: Array = []
					for j: int in 7:
						var a := 0.10 + 1.75 * j / 6.0
						pts.append(Vector3(x * sin(a) * r, y + 0.050 * sin(a * 0.85) - 0.010 * j * 0.6, cos(a) * r * 0.80 + 0.034 * maxf(0.0, cos(a))))
					m.paint = iron.lerp(edge, 0.22)
					Forge.curl(m, pts, 0.018, 0.010, 4)
			m.paint = edge
			Forge.curl(m, [Vector3(0, 0.15, 0.140), Vector3(0, 0.27, 0.166), Vector3(0, 0.42, 0.172), Vector3(0, 0.51, 0.130)], 0.013, 0.018, 4)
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
		"fore":
			m.paint = tone["skin"]
			Forge.loft(m, [[0.02, 0.042, 0.045], [-arms.y, 0.032, 0.034]], 7)
			Forge.plate(m, [[-0.07, 0.060, 0.063, 0, 0, 0.012], [-0.20, 0.056, 0.060, 0, 0, 0.012], [-0.40, 0.043, 0.046, 0, 0, 0.008]], -PI, PI, 9, iron, edge)
			Forge.plate(m, [[-0.36, 0.047, 0.050], [-0.45, 0.066, 0.068]], -PI, PI, 9, dark, edge, 0.012)
			m.paint = iron
			Forge.plate(m, [[0.065, 0.044, 0.046, 0, -0.014], [0.0, 0.062, 0.064, 0, -0.012], [-0.06, 0.052, 0.054, 0, -0.006]], PI - 1.8, PI + 1.8, 7, dark, edge, 0.010)
			_bone(m, Vector3(0, 0.01, -0.06), Vector3(0, 0.05, -0.15), 0.030, 0.0, 4)
		"fist":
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
			m.slab(PackedVector2Array([Vector2(-0.032, -0.15), Vector2(0.032, -0.15), Vector2(0.024, -1.40), Vector2(0.0, -long), Vector2(-0.024, -1.40)]), 0.016)
			m.paint = Color(0.66, 0.65, 0.68)
			m.slab(PackedVector2Array([Vector2(-0.007, -0.17), Vector2(0.007, -0.17), Vector2(0.003, -1.58), Vector2(-0.003, -1.58)]), 0.024)


## On the move the sword lies back along his arm, point low behind him, and dips with every step.
func _arms_on(p: Dictionary, k: float, run: float, a: float) -> void:
	super(p, k, run, a)
	var hip: float = (p["hip"] as Vector3).y
	p["pom"] *= 1.0 - k
	var swing := cos(a - 0.35)
	p["hr"] = (p["hr"] as Vector3).lerp(Vector3(-0.44, hip - 0.16 + 0.03 * swing, -0.10 + lerpf(0.10, 0.12, run) * swing), k)
	p["way"] = (p["way"] as Vector3).lerp(Vector3(-0.20, -0.42 - 0.9 * _spring.x + 0.04 * swing, -0.86), k)
	p["flat"] = (p["flat"] as Vector3).lerp(Vector3(0.9, 0.4, -0.3), k)
	p["er"] = (p["er"] as Vector3).lerp(Vector3(-0.7, -0.3, -0.9), k)
