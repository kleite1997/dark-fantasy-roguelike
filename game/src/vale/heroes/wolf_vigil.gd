class_name WolfVigil
extends WolfRig
## The Vigil by night: tall, starved, on four legs, made for running somebody down in the open. His armour grew into it. The
## ribs of his breastplate have let go in front, the helm has closed over the wolf's face, and the sword is its tail.

const PURPLE: Color = HeroVigil.PURPLE

var sword: Transform3D
var _tail: Tether = Tether.new([0.13, 0.13, 0.13, 0.13, 0.13, 0.13, 1.05], 0.42)
var _bones: Array[MeshInstance3D] = []


func _measure() -> void:
	tone = {"iron": Color(0.30, 0.295, 0.32), "dark": Color(0.205, 0.198, 0.222), "worn": Color(0.445, 0.425, 0.42), "pelt": Color(0.205, 0.190, 0.215), "bone": Color(0.56, 0.52, 0.45), "light": Color(0.62, 0.30, 1.0, 0.0)}
	legs = Vector2(0.52, 0.52)
	arms = Vector2(0.50, 0.58)
	shoulders = Vector3(0.150, 0.46, 0.10)
	neck = Vector3(0, 0.60, -0.07)
	hip_wide = 0.115
	neck_long = 0.40
	skull = 1.34
	hock = 0.36
	stand = {"hip": Vector3(0, 1.12, -0.52), "hipr": Vector3(78, 0, 0), "chestr": Vector3(12, 0, 0), "neckr": Vector3(76, 0, 0), "look": Vector3(10, 0, 0), "jaw": 9.0, "fl": Vector3(0.19, 0, -0.84), "fr": Vector3(-0.18, 0, -0.56), "hl": Vector3(0.17, 0, 0.46), "hr": Vector3(-0.17, 0, 0.20)}
	_tones(Color(0.97, 0.94, 1.0), Color(0.56, 0.38, 0.80), Color(0.18, 0.10, 0.26))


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
	for i: int in 6:
		var m := LowPoly.new()
		m.lift = 0.9
		var r := 0.046 - 0.004 * i
		m.paint = tone["pelt"] * 1.2
		_bone(m, Vector3.ZERO, Vector3(0, -0.13, 0), r, r * 0.8, 6)
		m.paint = tone["iron"]
		m.cone(Vector3(0, -0.05, 0), r * 1.25, r * 1.1, 0.035, 6)
		_bone(m, Vector3(0, -0.02, -r * 0.8), Vector3(0, -0.07, -r * 0.8 - 0.075), 0.017, 0.0, 4)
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
			for i: int in 6:  # the spine stands up through it
				m.paint = iron if i % 2 else dark
				_bone(m, Vector3(0, 0.02 + 0.10 * i, -0.135 - 0.02 * sin(i * 0.7)), Vector3(0, -0.06 + 0.10 * i, -0.265 - 0.045 * sin(i * 0.7)), 0.034, 0.0, 4)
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
		"sword":  # the guard is the last joint of the tail, the blade is the rest of it
			var him := HeroVigil.new()
			him._measure()
			m.at = Transform3D(Basis.IDENTITY, Vector3(0, 0.13, 0))
			him._shape("sword", m)
			m.at = Transform3D.IDENTITY
			him.free()


func _put(p: Dictionary, move: String, t: float, floor_y: float) -> void:
	super(p, move, t, floor_y)
	var here := global_transform
	var root := hips * Vector3(0, -0.15, -0.02)
	var shape: Array = [root]
	var sway := 0.22 * sin(_clock * 0.045) + 0.12 * sin(gait.phase * TAU) * _run
	var ways: Array = [Vector3(0, 0.15, -1), Vector3(0, 0.55, -1), Vector3(0, 0.9, -0.8), Vector3(0, 1.0, -0.45), Vector3(0, 0.9, -0.55), Vector3(0, 0.55, -1), Vector3(0, -0.10, -1)]
	var flat_out: Array = [Vector3(0, 0.05, -1), Vector3(0, 0.25, -1), Vector3(0, 0.35, -1), Vector3(0, 0.30, -1), Vector3(0, 0.15, -1), Vector3(0, 0.0, -1), Vector3(0, -0.08, -1)]
	for i: int in 7:
		var way := ((ways[i] as Vector3).lerp(flat_out[i], 0.8 * _run) + Vector3(sway * (0.3 + 0.2 * i), 0, 0)).normalized()
		shape.append(shape[-1] + here.basis * way * (0.13 if i < 6 else 1.05))
	_tail.tick(root, [], floor_y, shape, 0.16, 0.04)
	for i: int in 6:
		_bones[i].global_transform = _hang(_tail.at[i], _tail.at[i + 1], -here.basis.y)
	sword = _hang(_tail.at[6], _tail.at[7], here.basis.x)
	_parts["sword"].global_transform = sword
