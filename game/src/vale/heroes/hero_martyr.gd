class_name HeroMartyr
extends HeroGleaner
## The Pierced again, on the better body: his face, his hair, his broken black plate, his own sword through him. What he has
## picked up since: a great shoulder off somebody else, belts, a red skirt in rags, a weight on a chain. The right arm has no
## armour at all. It is the one that pulls the sword, and he wants to feel it.
## `face`: a his white mask and hair, b a beaked helm split over the mask's light, c half a hooked helm, the mask under it.

const MASK: Color = Color(0.66, 0.635, 0.62)
const ASHEN: Color = Color(0.37, 0.40, 0.455)
const BARE: Color = Color(0.47, 0.415, 0.405)
const LIGHT_RED: Color = HeroVigil.WOUND

var face: String = "a"


func _init(p_face: String = "a") -> void:
	face = p_face


func _measure() -> void:
	super()
	tone.merge({"iron": Color(0.235, 0.225, 0.250), "dark": Color(0.130, 0.120, 0.140), "worn": Color(0.47, 0.455, 0.47), "light": LIGHT_RED, "claw": Color(0.20, 0.135, 0.115), "nail": Color(0.17, 0.115, 0.10)}, true)
	long = 1.66
	held = 1.16
	stoop = 13.0
	gaze = 6.0
	stand = {"hip": Vector3(0.02, 1.275, 0.03), "hipr": Vector3(-4, 6, -3), "chestr": Vector3(-11, 4, 5), "headr": Vector3(25, -4, -8), "fl": Vector3(0.18, 0, 0.22), "fr": Vector3(-0.19, 0, -0.14),
		"s": 0.56, "free": 0.0, "gr": 0.0, "gl": 0.0, "cl": 0.25, "cr": 0.22, "flat": Vector3(1, 0, 0),
		"hr": Vector3(-0.47, 0.80, 0.17), "hl": Vector3(0.52, 0.84, 0.13), "er": Vector3(-0.9, -0.5, -0.45), "el": Vector3(0.9, -0.4, -0.5)}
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
	var over := func() -> Array: return [[hips.origin, chest * Vector3(0, 0.40, 0), 0.190], [chest * Vector3(-0.17, 0.50, 0), chest * Vector3(0.17, 0.50, 0), 0.115], [_parts["upper_r"].global_position, _parts["fore_r"].global_position, 0.09], [_parts["upper_l"].global_position, _parts["fore_l"].global_position, 0.15]]
	var from := 0.06 if face == "b" else 0.20
	var back := Drape.new(13, 11, [0.86, 0.98, 1.06, 1.14, 1.18, 1.20, 1.22, 1.20, 1.16, 1.12, 1.04, 0.96, 0.84], 0.34, 0.74, ASHEN, 0.42, false, 0.016)
	_drape(back, func() -> Array:
		var out: Array = []
		for i: int in 13:
			var a := lerpf(1.35, TAU - 1.35, i / 12.0)
			var o := Vector3(sin(a), 0, cos(a))
			out.append([head * Vector3(o.x * 0.100, from + 0.03 * absf(cos(a)), o.z * 0.122 - 0.008), (head.basis * Vector3(o.x * 0.7, -1.0, o.z * 0.5)).normalized()])
		return out, over)
	for x: float in [-1.0, 1.0]:  # and in front of his ears
		var lock := Drape.new(4, 11, [0.80, 0.98, 0.92, 0.70], 0.085, 0.13, ASHEN * 1.10, 0.36, false, 0.006)
		_drape(lock, func() -> Array: return Drape.row(head, Vector3(x * 0.090, from + 0.01, 0.070), Vector3(x * 0.104, from, 0.010), 4, Vector3(x * 0.30, -1.0, 0.45)), over)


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
			if face == "b":
				super(id, m)
				m.paint = LIGHT_RED  # split from the brow down
				_bone(m, Vector3(0.020, 0.225, 0.118), Vector3(0.036, 0.130, 0.140), 0.004, 0.009, 4)
				_bone(m, Vector3(0.036, 0.130, 0.140), Vector3(0.016, 0.040, 0.158), 0.009, 0.007, 4)
				_bone(m, Vector3(0.016, 0.040, 0.158), Vector3(0.024, -0.070, 0.150), 0.007, 0.002, 4)
				return
			_mask(m)
			if face == "c":
				_half_helm(m)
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
			if left and id == "upper_l":
				m.paint = dark  # the great shoulder has teeth
				for i: int in 4:
					var a := 0.55 + 0.68 * i
					_bone(m, Vector3(0.030 + sin(a) * 0.165, 0.030, cos(a) * 0.165), Vector3(0.030 + sin(a) * 0.265, 0.110, cos(a) * 0.255), 0.026, 0.0, 4)


## A white face that is not his: one half whole and weeping, the other broken at the eye.
func _mask(m: LowPoly) -> void:
	m.paint = ASHEN * 0.72
	Forge.loft(m, [[-0.03, 0.050, 0.055], [0.08, 0.084, 0.092, 0, -0.006], [0.20, 0.098, 0.116, 0, -0.012], [0.29, 0.082, 0.098, 0, -0.014], [0.345, 0.040, 0.050, 0, -0.016]], 10)
	Forge.plate(m, [[0.300, 0.070, 0.092, 0, 0, 0.004], [0.225, 0.090, 0.118, 0, 0, 0.004], [0.150, 0.090, 0.120, 0, 0, 0.010], [0.070, 0.070, 0.116, 0, 0, 0.014], [0.000, 0.040, 0.106, 0, 0, 0.012], [-0.060, 0.012, 0.096]], -1.22, 1.22, 10, MASK, MASK * 0.62, 0.0, 0.020)
	for x: float in [-1.0, 1.0]:
		m.paint = VOID
		_bone(m, Vector3(x * 0.018, 0.158, 0.126), Vector3(x * 0.066, 0.182, 0.092), 0.013, 0.017, 4)
		m.paint = MASK * 0.55  # the hollow of the cheek
		_bone(m, Vector3(x * 0.052, 0.105, 0.098), Vector3(x * 0.026, 0.020, 0.106), 0.006, 0.003, 3)
	m.paint = VOID  # gone, from the left eye to the edge
	m.stone(Vector3(0.058, 0.205, 0.098), Vector3(0.030, 0.046, 0.020), 0.25, 3)
	_bone(m, Vector3(0.044, 0.235, 0.112), Vector3(0.010, 0.305, 0.098), 0.007, 0.002, 4)
	_bone(m, Vector3(0.050, 0.165, 0.110), Vector3(0.022, 0.060, 0.122), 0.006, 0.002, 4)
	m.box(Vector3(0, 0.026, 0.122), Vector3(0.036, 0.004, 0.010))
	m.paint = LIGHT_RED
	_bone(m, Vector3(-0.026, 0.163, 0.131), Vector3(-0.058, 0.178, 0.108), 0.006, 0.007, 4)
	m.stone(Vector3(0.050, 0.182, 0.114), Vector3(0.011, 0.012, 0.010), 0.1, 3)
	_bone(m, Vector3(-0.042, 0.155, 0.122), Vector3(-0.040, 0.050, 0.108), 0.006, 0.002, 4)


## What is left of a helm with a hook, on the side where the mask is broken. The wolf still wears the whole of it.
func _half_helm(m: LowPoly) -> void:
	var iron: Color = tone["iron"]
	var edge: Color = tone["worn"]
	Forge.plate(m, [[0.375, 0.050, 0.070, 0, -0.030], [0.300, 0.098, 0.122, 0, -0.012], [0.205, 0.112, 0.134, 0, -0.006, 0.010], [0.120, 0.108, 0.130, 0, -0.004, 0.012]], 0.10, TAU - 1.30, 14, iron, edge, 0.010, 0.012)
	Forge.plate(m, [[0.125, 0.108, 0.128, 0, -0.004], [0.030, 0.092, 0.114, 0, 0.004], [-0.070, 0.058, 0.098, 0, 0.012]], 0.62, 1.95, 6, tone["dark"], edge, 0.010, 0.012)
	m.paint = iron
	Forge.curl(m, [Vector3(0, 0.345, -0.045), Vector3(0, 0.430, -0.100), Vector3(0, 0.480, -0.185), Vector3(0, 0.485, -0.280), Vector3(0, 0.440, -0.355), Vector3(0, 0.365, -0.370), Vector3(0, 0.320, -0.325)], 0.066, 0.007, 6)
	m.paint = edge
	Forge.curl(m, [Vector3(0.012, 0.205, 0.140), Vector3(0.008, 0.300, 0.112), Vector3(0, 0.380, 0.040), Vector3(0, 0.468, -0.065), Vector3(0, 0.530, -0.180), Vector3(0, 0.530, -0.280)], 0.008, 0.006, 4)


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


## An arm with nothing on it but skin and linen.
static func bare_upper(m: LowPoly, reach: float) -> void:
	m.lift = 1.2
	m.paint = BARE
	Forge.loft(m, [[0.095, 0.034, 0.045, 0.040], [0.065, 0.070, 0.074, 0.024], [0.0, 0.080, 0.082, 0.006], [-0.075, 0.068, 0.073], [-0.17, 0.058, 0.070, 0, 0.008], [-0.28, 0.058, 0.068, 0, 0.010], [-0.40, 0.046, 0.050], [-reach, 0.042, 0.045]], 9)
	for i: int in 7:
		var y := -0.135 - 0.050 * i
		Forge.band(m, y, 0.066 - 0.0022 * i - (0.003 if i % 2 else 0.0), 0.078 - 0.0035 * i, 0.044 if i != 3 else 0.022, LINEN * (0.86 + 0.18 * absf(sin(i * 2.3))), Vector3(0.20 * sin(i * 1.9), 0, 0.26 * cos(i * 1.4)), 9, 0.006)
	Forge.band(m, -0.285, 0.064, 0.072, 0.030, Color(0.34, 0.10, 0.09), Vector3(0.1, 0, 0.2), 9, 0.006)  # it has bled through
	HeroVigil._cracks(m, [[Vector3(-0.012, 0.070, 0.070), Vector3(-0.040, 0.020, 0.078), Vector3(-0.020, -0.040, 0.078), Vector3(-0.045, -0.105, 0.064)], [Vector3(-0.040, 0.020, 0.078), Vector3(-0.078, -0.010, 0.040), Vector3(-0.074, -0.070, 0.020)]])
	var rope: Array = []  # tied off round the shoulder
	for i: int in 11:
		var a := TAU * i / 10.0
		rope.append(Vector3(0.012 + sin(a) * 0.074, 0.040 - 0.045 * sin(a), cos(a) * 0.084))
	m.paint = LINEN * 0.75
	Forge.curl(m, rope, 0.012, 0.012, 4)


static func bare_fore(m: LowPoly, reach: float, hide: Color) -> void:
	m.lift = 0.9
	m.paint = BARE * 0.96
	Forge.loft(m, [[0.03, 0.046, 0.050], [-0.08, 0.055, 0.060], [-0.20, 0.048, 0.053], [-0.36, 0.036, 0.039], [-reach, 0.032, 0.034]], 8)
	for i: int in 3:
		Forge.band(m, 0.005 - 0.052 * i, 0.056 + 0.002 * i, 0.061 + 0.002 * i, 0.038, LINEN * (0.82 + 0.16 * (i % 2)), Vector3(0.16 * (i % 2), 0, 0.22 - 0.2 * i), 8)
	Forge.plate(m, [[-0.215, 0.060, 0.064], [-0.33, 0.050, 0.053], [-0.46, 0.044, 0.047]], -PI, PI, 9, hide * 0.85, hide * 1.4, 0.014)  # the glove
	for i: int in 3:
		Forge.band(m, -0.26 - 0.075 * i, 0.060 - 0.005 * i, 0.063 - 0.005 * i, 0.016, hide * 0.55, Vector3.ZERO, 8)
