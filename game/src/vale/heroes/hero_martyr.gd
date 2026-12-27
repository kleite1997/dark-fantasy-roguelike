class_name HeroMartyr
extends HeroGleaner
## The Pierced again, on the better body: his hair, his broken black plate, his own sword through him, and black fire coming
## off him. The mask is a saint's, sharp as an axe, and one side of it is gone; what looks out there has teeth. The right arm
## has no armour at all. It is the one that pulls the sword, and it has burnt up to the elbow from doing it.

const MASK: Color = Color(0.70, 0.675, 0.655)
const ASHEN: Color = Color(0.40, 0.40, 0.44)
const BARE: Color = Color(0.43, 0.385, 0.385)
const LIGHT_RED: Color = HeroVigil.WOUND
const BURNT: Color = HeroVigil.BURNT

var fire: float = 1.0          # how much of the black fire is left on him while he changes
var _shroud: MeshInstance3D
var _shroud_mat: ShaderMaterial
var _glare: Strands           # his eye, where it was
var _seen: PackedVector3Array
var _blown: Vector3


func _measure() -> void:
	super()
	tone.merge({"iron": Color(0.235, 0.225, 0.250), "dark": Color(0.130, 0.120, 0.140), "worn": Color(0.47, 0.455, 0.47), "light": LIGHT_RED, "claw": BURNT * 1.15, "nail": Color(0.30, 0.085, 0.085), "glove": Color(0.190, 0.182, 0.205), "tip": Color(0.30, 0.29, 0.31)}, true)
	long = 1.66
	held = 1.16
	stoop = 13.0
	gaze = 6.0
	stand = {"hip": Vector3(0.02, 1.275, 0.03), "hipr": Vector3(-4, 6, -3), "chestr": Vector3(-11, 4, 5), "headr": Vector3(25, -4, -8), "fl": Vector3(0.18, 0, 0.22), "fr": Vector3(-0.19, 0, -0.14),
		"s": 0.56, "free": 0.0, "gr": 0.0, "gl": 0.0, "cl": 0.25, "cr": 0.05, "flat": Vector3(1, 0, 0),
		"hr": Vector3(-0.50, 0.82, 0.24), "hl": Vector3(0.52, 0.84, 0.13), "er": Vector3(-0.9, -0.5, -0.45), "el": Vector3(0.9, -0.4, -0.5)}
	guard = {"s": 1.2, "free": 1.0, "gr": 1.0, "gl": 0.0, "cr": 1.0, "hip": Vector3(0, 1.18, 0), "hipr": Vector3(4, -32, 0), "chestr": Vector3(8, -10, -4), "headr": Vector3(2, 40, 0), "fl": Vector3(0.22, 0, 0.44), "fr": Vector3(-0.27, 0, -0.40),
		"hr": Vector3(-0.48, 1.42, 0.14), "hl": Vector3(0.42, 1.42, 0.46), "way": Vector3(-0.60, 0.62, -0.36), "flat": Vector3(0.3, 0.2, 1), "er": Vector3(-0.9, -0.7, -0.35), "el": Vector3(0.9, -0.7, -0.35)}
	moves = {"turn": _lined(_lower(HeroVigil.DUSK)), "wake": _lined(_lower(HeroVigil.DAWN))}
	_tones(Color(1.0, 0.88, 0.90), Color(0.72, 0.16, 0.20), Color(0.18, 0.05, 0.10))


## The Vigil's nightfall and daybreak on shorter legs, and without a hand on the blade first.
static func _lower(tracks: Dictionary) -> Dictionary:
	var out := tracks.duplicate(true)
	for channel: String in ["hip", "hr", "hl"]:
		for one: Array in out[channel]:
			one[1] = (one[1] as Vector3) * Vector3(1, 0.867, 1)
	out["gl"] = [[0, 0.0]]
	return out


func _cloak() -> void:
	super()
	for i: int in 34:  # his hair, from the parting out and down
		var k := i / 33.0
		var a := lerpf(1.32, TAU - 1.32, k)
		var tone_ := ASHEN * (0.62 + 0.42 * absf(sin(i * 1.7)))
		tone_.a = 1.0
		var front := absf(cos(a)) if cos(a) > 0.0 else 0.0
		_strip("head", a, 0.282 - 0.03 * front, 0.082, 0.092, 0.30 + 0.25 * absf(sin(i * 2.9)), 12, 0.98 + 0.42 * absf(sin(i * 2.6)) - 0.25 * front, 0.062, 0.008, tone_, 0.035)
	for one: Array in [["fore_r", -0.10, 0.62], ["fore_r", -0.24, 0.80], ["upper_r", -0.22, 0.50]]:  # the ends of the linen
		var tail := Drape.new(3, 11, one[2], 0.035, 0.050, LINEN * 0.95, 0.30, false, 0.0)
		_drape(tail, func() -> Array:
			var f: Transform3D = _parts[one[0]].global_transform
			return [-0.017, 0.0, 0.017].map(func(z: float) -> Array: return [f * Vector3(-0.055, one[1], z), (f.basis * Vector3(-1.0, -0.6, -0.5)).normalized()]), func() -> Array: return [])
	_cloth.material_override = _mat
	_light_shroud()


## The shell the black fire is drawn on.
static func shell() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array = [[0.0, 0.20], [0.35, 0.34], [0.9, 0.45], [1.4, 0.54], [1.9, 0.50], [2.4, 0.34], [2.9, 0.17], [3.2, 0.03]]
	for i: int in rings.size() - 1:
		for j: int in 20:
			for c: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]:
				var a: float = TAU * c[1] / 20.0
				st.set_normal(Vector3(sin(a), 0.1, cos(a)).normalized())
				st.set_uv(Vector2(c[1] / 20.0, rings[c[0]][0] / 3.2))
				st.add_vertex(Vector3(sin(a) * rings[c[0]][1], rings[c[0]][0], cos(a) * rings[c[0]][1]))
	return st.commit()


func _light_shroud() -> void:
	_shroud_mat = ShaderMaterial.new()
	_shroud_mat.shader = preload("res://assets/shaders/vale_aura.gdshader")
	_shroud = _node(shell())
	_shroud.material_override = _shroud_mat
	_shroud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glare = Strands.new(_mat)
	_glare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glare.add(13, 1.0, 0.030, 0.002, LIGHT_RED, Vector3.UP)
	add_child(_glare)


func dress(floor_y: float) -> void:
	super(floor_y)
	var roots: Array = []
	for h: Array in _hang_from:
		roots.append([head * (h[1] as Vector3), (head.basis * (h[2] as Vector3) * (h[3] as float) + Vector3.DOWN * 0.9).normalized(), head.basis])
	_cloth.tick(roots, [[head * Vector3(0, 0.08, -0.005), head * Vector3(0, 0.24, -0.012), 0.122], [hips.origin, chest * Vector3(0, 0.42, 0), 0.185], [chest * Vector3(-0.15, 0.50, 0), chest * Vector3(0.17, 0.50, 0), 0.115]], floor_y, _wind(), _time <= 1)
	_cloth.draw(roots)
	_blown = _blown.lerp((_slow * -0.11).limit_length(1.0), 0.10)
	var bent := chest * Vector3(0, 0.45, 0) - hips.origin          # it follows a bowed back, and stands lower over it
	var tall := clampf((chest * Vector3(0, 0.45, 0)).y - floor_y, 0.7, 1.5) / 1.5
	_shroud.global_transform = Transform3D(Basis.from_scale(Vector3(1, lerpf(1.0, tall, 0.7), 1)), Vector3(hips.origin.x + 0.4 * bent.x, floor_y - 0.05, hips.origin.z + 0.4 * bent.z))
	_shroud_mat.set_shader_parameter("left", fire)
	_shroud_mat.set_shader_parameter("now", _clock / 60.0)
	_shroud_mat.set_shader_parameter("k", 0.42 + 0.58 * aura)
	_shroud_mat.set_shader_parameter("lean", _blown + Vector3(0.10 * sin(_clock * 0.031), 0, 0.06 * sin(_clock * 0.043)))
	var eye := head * Vector3(0.047, 0.178, 0.122)
	if _time <= 1 or _seen.is_empty():
		_seen.resize(13)
		_seen.fill(eye)
	for i: int in range(12, 0, -1):
		_seen[i] = _seen[i - 1]
	_seen[0] = eye
	_glare.strips[0].pts = _seen
	_glare.draw([[eye, Vector3.DOWN, Basis.IDENTITY]])


## It never quite hangs still.
func _wind() -> Vector3:
	return super() + Vector3(0.9 * sin(_clock * 0.037), 0.7 + 0.5 * sin(_clock * 0.053), 0.7 * sin(_clock * 0.029))


func extras() -> Array:
	return super() + [_cloth, _glare, _shroud]


func _shape(id: String, m: LowPoly) -> void:
	var left := id.ends_with("_l")
	var iron: Color = tone["iron"]
	var dark: Color = tone["dark"]
	var edge: Color = tone["worn"]
	var hide: Color = tone["hide"]
	match id:
		"thigh_r", "shin_r", "foot_r":
			super(id.replace("_r", "_l"), m)
		"chest":
			m.lift = 1.3
			m.paint = tone["skin"]
			Forge.loft(m, [[-0.02, 0.108, 0.092], [0.13, 0.112, 0.094], [0.30, 0.172, 0.122], [0.44, 0.200, 0.118], [0.53, 0.140, 0.095], [0.62, 0.062, 0.064, 0, 0.045]], 10)
			Forge.plate(m, [[0.17, 0.146, 0.122, 0, 0, 0.018], [0.28, 0.180, 0.136, 0, 0, 0.026], [0.40, 0.202, 0.140, 0, 0, 0.026], [0.50, 0.186, 0.118]], -PI, PI, 14, dark, edge, 0.010)
			for i: int in 4:  # the belly, one hoop over the other
				Forge.plate(m, [[-0.015 + 0.055 * i, 0.128 + 0.008 * i, 0.110 + 0.005 * i, 0, 0, 0.012], [0.040 + 0.055 * i, 0.122 + 0.008 * i, 0.105 + 0.005 * i, 0, 0, 0.012]], -PI, PI, 12, iron if i % 2 else dark, edge, 0.011)
			HeroVigil._burst(m, tone)
			for one: Array in [[0.150, 0.300, 0.026], [-0.165, 0.290, 0.022]]:  # two straps, crossed under it
				var strap: Array = []
				for i: int in 15:
					var a := TAU * i / 14.0
					strap.append(Vector3(sin(a) * 0.206, one[1] + one[0] * sin(a) - 0.04 * cos(a), cos(a) * 0.158))
				m.paint = hide * 0.9
				Forge.curl(m, strap, one[2] * 0.6, one[2] * 0.6, 4)
			m.paint = edge
			m.box(Vector3(0.105, 0.345, 0.142), Vector3(0.036, 0.044, 0.018), Vector3(0, 0.5, 0.7))
			Forge.band(m, 0.555, 0.165, 0.145, 0.10, SOOT, Vector3(0.18, 0, 0), 11, 0.02)
			Forge.band(m, 0.615, 0.118, 0.120, 0.08, SOOT * 1.15, Vector3(0.24, 0, 0.06), 11, 0.04)
		"head":
			m.lift = 1.8
			_mask(m)
		"upper_l":
			_plate_upper(m)
		"fore_l":
			_plate_fore(m)
		"fist_l":
			m.lift = 0.9
			m.paint = dark
			m.stone(Vector3(0, -0.045, -0.004), Vector3(0.054, 0.068, 0.035), 0.08, 2)
			m.at = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.002))  # the back of the hand, two plates
			Forge.plate(m, [[0.010, 0.050, 0.046, 0, 0, 0.006], [-0.050, 0.056, 0.044, 0, 0, 0.008]], -1.2, 1.2, 6, iron, edge, 0.006, 0.010)
			Forge.plate(m, [[-0.044, 0.053, 0.038, 0, 0, 0.006], [-0.098, 0.050, 0.030, 0, 0, 0.004]], -1.2, 1.2, 6, iron, edge, 0.006, 0.010)
			m.at = Transform3D.IDENTITY
		"upper_r":
			bare_upper(m, arms.x)
		"fore_r":
			bare_fore(m, arms.y, hide)
		"sword":
			m.lift = 1.3
			var him := HeroVigil.new()
			him._measure()
			him._shape("sword", m)
			him.free()
		_:
			super(id, m)


## The arm that is still a knight's: plates lying over one another from the neck to the wrist, each with a ridge down the
## outside, and three hooks along it. Everything on it follows the arm.
func _plate_upper(m: LowPoly) -> void:
	m.lift = 1.3
	var iron: Color = tone["iron"]
	var dark: Color = tone["dark"]
	var edge: Color = tone["worn"]
	m.paint = tone["skin"]
	Forge.loft(m, [[0.06, 0.060, 0.062], [-0.2, 0.054, 0.058], [-arms.x, 0.044, 0.048]], 8)
	for i: int in 4:  # down to the elbow, close to it
		var y := -0.215 - 0.066 * i
		Forge.plate(m, [[y + 0.012, 0.070 - 0.003 * i, 0.074 - 0.003 * i], [y - 0.066, 0.073 - 0.003 * i, 0.077 - 0.003 * i]], -PI, PI, 10, dark if i % 2 else iron, edge, 0.006, 0.010)
	m.at = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO)  # front is outside from here
	var rows: Array = [[-0.120, -0.245, 0.092, 0.100], [-0.055, -0.180, 0.106, 0.116], [0.015, -0.110, 0.114, 0.130]]
	for i: int in 3:
		var one: Array = rows[i]
		Forge.plate(m, [[one[0], one[2], one[2] - 0.004, 0, 0.004, 0.012], [lerpf(one[0], one[1], 0.6), one[3] - 0.004, one[3] - 0.004, 0, 0.012, 0.024], [one[1], one[3], one[3], 0, 0.018, 0.036]], -1.75, 1.75, 10, dark if i % 2 else iron, edge, 0.009, 0.014)
	Forge.plate(m, [[0.150, 0.044, 0.040, 0, -0.058, 0.0], [0.118, 0.092, 0.086, 0, -0.026, 0.008], [0.055, 0.120, 0.120, 0, 0.004, 0.022], [-0.030, 0.128, 0.136, 0, 0.018, 0.040]], -1.95, 1.95, 12, iron, edge, 0.010, 0.014)
	m.paint = edge  # the ridge
	Forge.curl(m, [Vector3(0, 0.118, 0.070), Vector3(0, 0.055, 0.148), Vector3(0, -0.030, 0.196)], 0.007, 0.007, 4)
	m.paint = dark
	for i: int in 3:  # hooks, swept up and back
		var y := 0.075 - 0.095 * i
		var z := 0.128 + 0.026 * minf(i, 1)
		var far := 1.0 - 0.24 * i
		Forge.curl(m, [Vector3(0, y, z), Vector3(0.004, y + 0.045 * far, z + 0.075 * far), Vector3(0.016, y + 0.125 * far, z + 0.105 * far), Vector3(0.034, y + 0.205 * far, z + 0.090 * far)], 0.032 * far, 0.002, 5)
	m.at = Transform3D.IDENTITY


func _plate_fore(m: LowPoly) -> void:
	m.lift = 0.9
	var iron: Color = tone["iron"]
	var dark: Color = tone["dark"]
	var edge: Color = tone["worn"]
	m.paint = tone["skin"]
	Forge.loft(m, [[0.03, 0.050, 0.054], [-0.12, 0.052, 0.056], [-arms.y, 0.034, 0.037]], 8)
	Forge.plate(m, [[-0.060, 0.066, 0.070], [-0.150, 0.068, 0.072], [-0.300, 0.054, 0.058], [-0.420, 0.045, 0.049]], -PI, PI, 11, iron, edge, 0.007, 0.010)
	Forge.plate(m, [[-0.385, 0.050, 0.054], [-0.430, 0.056, 0.060], [-0.478, 0.070, 0.073]], -PI, PI, 11, dark, edge, 0.007, 0.010)
	m.at = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO)
	Forge.plate(m, [[-0.085, 0.064, 0.076, 0, 0, 0.008], [-0.200, 0.058, 0.074, 0, 0, 0.016], [-0.390, 0.040, 0.054, 0, 0, 0.012]], -0.95, 0.95, 6, dark, edge, 0.007, 0.008)
	m.at = Transform3D(Basis(Vector3.UP, PI * 0.86), Vector3.ZERO)  # the elbow: a cup with a point, and a wing on the outside
	Forge.plate(m, [[0.092, 0.042, 0.040, 0, 0.012, 0.004], [0.050, 0.072, 0.070, 0, 0.012, 0.018], [0.0, 0.080, 0.080, 0, 0.012, 0.038], [-0.050, 0.072, 0.072, 0, 0.008, 0.018], [-0.085, 0.058, 0.060, 0, 0.004, 0.004]], -1.75, 1.75, 10, iron, edge, 0.008, 0.012)
	m.paint = dark
	Forge.curl(m, [Vector3(0, 0.004, 0.115), Vector3(0, 0.030, 0.165), Vector3(0, 0.080, 0.195)], 0.026, 0.002, 5)
	m.at = Transform3D.IDENTITY


## The mask, flat planes meeting in edges. Its left side is broken away from the brow to the jaw.
func _mask(m: LowPoly) -> void:
	m.paint = ASHEN * 0.45
	Forge.loft(m, [[-0.03, 0.045, 0.050, 0, -0.012], [0.08, 0.080, 0.084, 0, -0.014], [0.20, 0.096, 0.108, 0, -0.018], [0.275, 0.084, 0.098, 0, -0.020], [0.318, 0.050, 0.064, 0, -0.022]], 10)
	m.paint = VOID  # what is under it: a jaw too long for a man
	Forge.loft(m, [[-0.075, 0.020, 0.030, 0.012, 0.060], [-0.01, 0.050, 0.056, 0.006, 0.040], [0.08, 0.072, 0.070, 0.004, 0.030], [0.20, 0.082, 0.082, 0, 0.010], [0.26, 0.070, 0.080]], 9)
	var c := Vector3(0, 0.14, -0.02)
	var top := Vector3(0, 0.325, 0.056)
	var brow := Vector3(0, 0.212, 0.128)
	var root := Vector3(0, 0.180, 0.117)
	var nose := Vector3(0, 0.098, 0.154)
	var under := Vector3(0, 0.084, 0.126)
	var lip := Vector3(0, 0.052, 0.126)
	var chin := Vector3(0, -0.078, 0.124)
	var gorge := Vector3(0, -0.100, 0.082)
	for x: float in [-1.0, 1.0]:
		var broken := x > 0.0
		var v := func(a: float, y: float, z: float) -> Vector3: return Vector3(a * x, y, z)
		var temple: Vector3 = v.call(0.088, 0.262, 0.030)
		var arch: Vector3 = v.call(0.050, 0.226, 0.120)
		var horn: Vector3 = v.call(0.101, 0.246, 0.048)
		var inner: Vector3 = v.call(0.017, 0.170, 0.110)
		var outer: Vector3 = v.call(0.088, 0.206, 0.066)
		var lower: Vector3 = v.call(0.052, 0.154, 0.100)
		var bone: Vector3 = v.call(0.090, 0.140, 0.076)
		var hollow: Vector3 = v.call(0.050, 0.074, 0.082)
		var mouth: Vector3 = v.call(0.030, 0.040, 0.108)
		var jaw: Vector3 = v.call(0.054, -0.002, 0.066)
		var hinge: Vector3 = v.call(0.092, 0.090, 0.004)
		var faces: Array = [[top, temple, arch, 1.0], [top, arch, brow, 1.08], [temple, horn, arch, 0.88], [brow, arch, inner, 0.72], [brow, inner, root, 0.80], [root, inner, nose, 1.0], [inner, lower, nose, 0.94]]
		if broken:  # it goes in teeth along the break
			faces += [[nose, lower, Vector3(0.024, 0.088, 0.116), 0.86], [nose, Vector3(0.024, 0.088, 0.116), under, 0.6], [under, Vector3(0.020, 0.070, 0.118), lip, 0.9], [lip, Vector3(0.018, 0.022, 0.118), chin, 1.0], [Vector3(0.018, 0.022, 0.118), Vector3(0.030, -0.030, 0.098), chin, 0.86], [lower, outer, bone, 0.8], [horn, outer, hinge, 0.7], [outer, bone, hinge, 0.7]]
		else:
			faces += [[lower, outer, bone, 1.04], [lower, bone, hollow, 0.84], [nose, lower, hollow, 0.88], [nose, hollow, under, 0.60], [under, hollow, mouth, 0.82], [under, mouth, lip, 0.95], [lip, mouth, chin, 1.05], [mouth, hollow, jaw, 0.80], [mouth, jaw, chin, 0.92], [hollow, bone, jaw, 0.70], [bone, hinge, jaw, 0.62], [horn, hinge, outer, 0.72], [outer, hinge, bone, 0.72], [chin, jaw, gorge, 0.5]]
		for f: Array in faces:
			m.paint = MASK * (f[3] as float)
			m.paint.a = 1.0
			var a: Vector3 = f[0]
			var b: Vector3 = f[1]
			var d: Vector3 = f[2]
			if (b - a).cross(d - a).dot((a + b + d) / 3.0 - c) < 0.0:
				m.tri(a, d, b)
			else:
				m.tri(a, b, d)
		m.paint = VOID  # the eyes, cut, not round
		_bone(m, inner.lerp(brow, 0.25) + Vector3(0, -0.004, -0.004), outer + Vector3(0, 0.004, 0.002), 0.012, 0.015, 4)
		m.paint = LIGHT_RED
		_bone(m, inner.lerp(outer, 0.16) + Vector3(0, 0.007, 0.010), inner.lerp(outer, 0.82) + Vector3(0, 0.008, 0.012), 0.0065, 0.0035, 4)
	m.paint = LIGHT_RED  # the other eye is not a slit
	m.stone(Vector3(0.050, 0.186, 0.112), Vector3(0.013, 0.014, 0.012), 0.1, 3)
	# split from the brow up, and what runs down from the good eye
	for line: Array in [[Vector3(0.018, 0.214, 0.130), Vector3(0.030, 0.258, 0.108), Vector3(0.016, 0.300, 0.080), Vector3(0.028, 0.332, 0.052)], [Vector3(0.030, 0.258, 0.108), Vector3(0.058, 0.272, 0.072)],
			[Vector3(-0.040, 0.160, 0.110), Vector3(-0.044, 0.110, 0.100), Vector3(-0.040, 0.060, 0.094), Vector3(-0.034, 0.010, 0.094)]]:
		for i: int in line.size() - 1:
			_bone(m, line[i], line[i + 1], 0.0050 - 0.0011 * i, 0.0040 - 0.0011 * i, 4)
	m.paint = Color(0.62, 0.56, 0.47)  # teeth, where there should be a cheek
	for i: int in 6:
		var a := 0.28 + 0.19 * i
		var at := Vector3(sin(a) * 0.066 + 0.004, 0.052 + 0.012 * i, 0.040 + cos(a) * 0.082)
		var long_ := 0.052 if i == 1 else 0.034 - 0.002 * i
		_bone(m, at, at + Vector3(0.004, -long_, 0.004), 0.0085, 0.0, 4)
		var low := at + Vector3(-0.003, -0.066, -0.004)
		_bone(m, low, low + Vector3(0.003, long_ * 0.85, 0.004), 0.0080, 0.0, 4)
	m.paint = ASHEN * 0.62  # the hair as it lies on the skull, swept back in locks
	for i: int in 15:
		var a := lerpf(-2.3, 2.3, i / 14.0)
		var o := Vector3(sin(a), 0, cos(a))
		m.paint = ASHEN * (0.52 + 0.40 * absf(sin(i * 1.7)))
		m.paint.a = 1.0
		_bone(m, Vector3(o.x * 0.010, 0.318, -0.010 + o.z * 0.050), Vector3(o.x * 0.088, 0.262 - 0.02 * absf(o.x), -0.016 + o.z * 0.094), 0.017, 0.022, 4)


## The sword stays where it is and both arms swing; the bare one hangs lower.
func _arms_on(p: Dictionary, k: float, run: float, a: float) -> void:
	var was: Vector3 = p["hr"]
	super(p, k, run, a)
	if sheathed:
		var late := cos(a - 0.5)
		p["hr"] = was.lerp(Vector3(-0.44, (p["hip"] as Vector3).y - lerpf(0.20, 0.02, run) + 0.10 * run * late, 0.05 + lerpf(0.18, 0.36, run) * late), k)


func _swing_ball(floor_y: float) -> void:
	_ball.tick(hips * Vector3(0.035, -0.02, 0.185), _leg_cores(0.20), floor_y, [], 0.0, 0.07)
	_link_up()


## An arm with nothing on it: a big shoulder, a hard thin upper arm, linen wound round it and coming loose, and light in the veins.
static func bare_upper(m: LowPoly, reach: float) -> void:
	m.lift = 1.2
	m.paint = BARE
	Forge.loft(m, [[0.03, 0.050, 0.052], [-0.14, 0.050, 0.056], [-0.30, 0.046, 0.050], [-reach, 0.038, 0.042]], 8)
	m.paint = BARE * 1.10
	Forge.loft(m, [[0.105, 0.026, 0.034, 0.034], [0.075, 0.066, 0.070, 0.014], [0.015, 0.082, 0.086, -0.006], [-0.060, 0.074, 0.078, -0.012], [-0.130, 0.048, 0.054, -0.016], [-0.185, 0.018, 0.024, -0.030]], 9)
	m.paint = BARE * 1.04  # front and back of it
	Forge.loft(m, [[-0.085, 0.020, 0.018, 0.004, 0.036], [-0.170, 0.042, 0.036, 0.004, 0.040], [-0.250, 0.044, 0.038, 0.002, 0.036], [-0.340, 0.030, 0.026, 0, 0.026], [-0.410, 0.014, 0.014, 0, 0.024]], 7)
	m.paint = BARE * 0.88
	Forge.loft(m, [[-0.060, 0.022, 0.020, 0.006, -0.040], [-0.150, 0.046, 0.034, 0.004, -0.040], [-0.240, 0.040, 0.030, 0, -0.036], [-0.360, 0.024, 0.018, 0, -0.030]], 7)
	_wind_linen(m, -0.205, -0.440, 3.2, 0.055, 0.075, 0.044, 0.050, 0.038, 0.4)
	_wind_linen(m, 0.050, -0.075, 1.0, 0.088, 0.092, 0.080, 0.084, 0.034, 1.9)
	HeroVigil._cracks(m, [[Vector3(-0.030, -0.020, 0.084), Vector3(-0.058, -0.075, 0.062), Vector3(-0.040, -0.130, 0.060), Vector3(-0.050, -0.200, 0.050)], [Vector3(-0.058, -0.075, 0.062), Vector3(-0.086, -0.050, 0.020), Vector3(-0.078, 0.020, -0.010)], [Vector3(-0.030, -0.020, 0.084), Vector3(0.010, 0.030, 0.086), Vector3(0.030, 0.075, 0.062)]])


static func bare_fore(m: LowPoly, reach: float, _hide: Color) -> void:
	m.lift = 0.9
	var gone := BURNT * 1.05
	Forge.loft_painted(m, [[0.035, 0.040, 0.044], [-0.05, 0.056, 0.058, -0.004], [-0.12, 0.057, 0.056, -0.004], [-0.22, 0.044, 0.046], [-0.33, 0.034, 0.036], [-reach, 0.032, 0.036]], 9, [BARE, BARE * 0.95, BARE.lerp(gone, 0.45), gone, gone])
	m.paint = BARE * 0.92
	Forge.loft(m, [[0.02, 0.016, 0.018, -0.030, 0.020], [-0.07, 0.032, 0.032, -0.030, 0.022], [-0.15, 0.026, 0.026, -0.024, 0.018], [-0.24, 0.012, 0.012, -0.014, 0.014]], 6)
	m.paint = gone * 1.3  # sinew standing out of the wrist
	for z: float in [-0.016, 0.004, 0.022]:
		Forge.curl(m, [Vector3(-0.030, -0.20, z), Vector3(-0.034, -0.33, z * 0.9), Vector3(-0.036, -reach, z * 1.2)], 0.007, 0.009, 4)
	_wind_linen(m, -0.015, -0.300, 3.4, 0.066, 0.068, 0.043, 0.046, 0.034, 2.2)
	m.paint = gone  # burnt off in splinters at the elbow
	for i: int in 4:
		_bone(m, Vector3(0.010 - 0.006 * i, 0.010 - 0.060 * i, -0.044), Vector3(0.020 - 0.014 * i, 0.085 - 0.055 * i, -0.150 + 0.022 * i), 0.017, 0.0, 4)
	HeroVigil._cracks(m, [[Vector3(-0.012, -reach + 0.01, 0.040), Vector3(0.012, -0.39, 0.040), Vector3(-0.014, -0.32, 0.042), Vector3(0.010, -0.25, 0.050), Vector3(-0.012, -0.17, 0.058), Vector3(0.008, -0.08, 0.062)], [Vector3(-0.014, -0.32, 0.042), Vector3(-0.042, -0.26, 0.018), Vector3(-0.052, -0.18, 0.010)], [Vector3(0.012, -0.39, 0.040), Vector3(0.038, -0.33, 0.014), Vector3(0.044, -0.27, -0.008)]])


## One strip, round and round, not very straight.
static func _wind_linen(m: LowPoly, y0: float, y1: float, turns: float, w0: float, d0: float, w1: float, d1: float, tall: float, from: float) -> void:
	var steps := int(turns * 10.0)
	for i: int in steps:
		var p: Array = []
		for j: int in 2:
			var k := float(i + j) / steps
			var a := from + TAU * turns * k
			var y := lerpf(y0, y1, k) + 0.008 * sin(a * 0.7 + from)
			var r := Vector2(lerpf(w0, w1, k), lerpf(d0, d1, k)) * (1.0 + 0.03 * sin(a * 1.9))
			for up: float in [0.5, -0.5]:
				p.append(Vector3(sin(a) * r.x, y + up * tall, cos(a) * r.y))
		m.paint = LINEN * (0.80 + 0.22 * absf(sin(i * 0.83 + from)))
		if i % 17 in [6, 7, 8]:
			m.paint = Color(0.36, 0.13, 0.11)
		m.paint.a = 1.0
		m.quad(p[2], p[0], p[1], p[3])
