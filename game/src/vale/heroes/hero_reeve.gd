class_name HeroReeve
extends HeroGleaner
## The man as Keanu's model sheet draws him: tall and narrow, a brim over a face that is only iron, one arm in linen and one in
## plate, a great three-sided guard on the left shoulder, red rags down to the ankles, a weight on a chain, a forked pole.

const WINE: Color = Color(0.415, 0.226, 0.258)
const SABLE: Color = Color(0.225, 0.198, 0.212)
const GAUZE: Color = Color(0.540, 0.478, 0.440)
const TAN: Color = Color(0.440, 0.368, 0.342)
const UMBER: Color = Color(0.310, 0.240, 0.230)
const GILT: Color = Color(0.510, 0.430, 0.372)
const BLADE: Color = Color(0.520, 0.465, 0.460)
## Half his width and depth at each height of the trunk, in the chest's space.
const TRUNK: Array = [[-0.06, 0.122, 0.092], [0.04, 0.112, 0.088], [0.14, 0.122, 0.095], [0.27, 0.158, 0.112], [0.37, 0.180, 0.118], [0.43, 0.172, 0.108], [0.48, 0.110, 0.088], [0.54, 0.062, 0.066]]

## Nightfall. The fork goes on his back first, as if he knew he would need both hands. Then it starts in the linen arm.
const NIGHTFALL: Dictionary = {
	"hip": [[0, Vector3(0, 1.262, 0)], [18, Vector3(0.02, 1.23, -0.02)], [34, Vector3(0.06, 1.14, -0.05), true], [48, Vector3(0, 1.02, -0.04)], [58, Vector3(-0.06, 1.10, -0.05), true], [72, Vector3(0, 0.88, -0.10)], [79, Vector3(0, 0.95, -0.12), true], [90, Vector3(0, 0.85, -0.12)], [104, Vector3(0, 0.85, -0.12)]],
	"hipr": [[0, Vector3(1, -6, 0)], [14, Vector3(-4, -18, 2)], [34, Vector3(-6, -16, 6), true], [48, Vector3(22, 0, 0)], [58, Vector3(-4, 14, -6), true], [72, Vector3(34, 0, 0)], [104, Vector3(40, 0, 0)]],
	"chestr": [[0, Vector3(3, 4, 0)], [12, Vector3(-10, -24, -8)], [22, Vector3(4, -20, 0)], [30, Vector3(22, -14, 0)], [34, Vector3(-20, -34, 16), true], [48, Vector3(44, 6, 0)], [58, Vector3(-16, 32, -16), true], [72, Vector3(48, 0, 0)], [79, Vector3(14, -12, 8), true], [90, Vector3(46, 0, 0)], [104, Vector3(38, 0, 0)]],
	"headr": [[0, Vector3(4, 4, 0)], [12, Vector3(6, 22, 6)], [28, Vector3(20, -24, -10)], [34, Vector3(-32, 24, 16), true], [48, Vector3(16, 0, 0)], [58, Vector3(-38, -20, -14), true], [72, Vector3(14, 0, 0)], [79, Vector3(-40, 14, 8), true], [90, Vector3(6, 0, 0)], [96, Vector3(-34, -10, -10), true], [104, Vector3(-20, 0, 0)]],
	"hr": [[0, Vector3(-0.50, 1.34, 0.20)], [10, Vector3(-0.50, 1.92, 0.20)], [17, Vector3(-0.26, 2.00, -0.20)], [27, Vector3(-0.42, 1.42, 0.44)], [31, Vector3(-0.42, 1.44, 0.46)], [35, Vector3(-0.88, 1.62, 0.02), true], [48, Vector3(-0.56, 0.78, 0.50)], [72, Vector3(-0.52, 0.48, 0.54)]],
	"way": [[0, Vector3(-0.10, 1.0, 0.04)], [10, Vector3(-0.30, 0.90, -0.20)], [17, Vector3(0.45, 0.80, -0.35)]], "flat": [[0, Vector3(0.25, 0, 1)]],
	"hl": [[0, Vector3(0.45, 1.085, 0.05)], [18, Vector3(0.40, 1.10, 0.22)], [30, Vector3(-0.12, 1.22, 0.42)], [36, Vector3(0.50, 1.10, 0.40)], [52, Vector3(0.30, 0.98, 0.50)], [58, Vector3(0.86, 1.60, 0.02), true], [72, Vector3(0.46, 0.40, 0.58)], [104, Vector3(0.44, 0.26, 0.58)]],
	"er": [[0, Vector3(-0.8, -0.9, -0.5)], [12, Vector3(-0.9, 0.5, 0.2)], [26, Vector3(-0.8, -0.6, -0.5)]],
	"cl": [[0, 0.12], [20, 0.75], [30, 0.85], [36, 0.0], [58, -0.15]], "cr": [[0, 1.0], [16, 1.0], [24, 0.0], [34, -0.15], [104, 0.1]], "heat": [[0, 1.7]],
	"fl": [[0, Vector3(0.165, 0, 0.10)], [48, Vector3(0.165, 0, 0.10)], [57, Vector3(0.24, 0.08, 0.16)], [64, Vector3(0.30, 0, 0.14), true]], "fr": [[0, Vector3(-0.165, 0, -0.06)], [62, Vector3(-0.165, 0, -0.06)], [70, Vector3(-0.26, 0.08, -0.14)], [76, Vector3(-0.32, 0, -0.18), true]]}
## Daybreak. He comes up out of the crouch by himself, and the last thing he does is take the fork down again.
const DAYBREAK: Dictionary = {
	"hip": [[0, Vector3(0, 0.88, -0.10)], [104, Vector3(0, 0.80, -0.06)], [124, Vector3(0, 0.83, -0.04)], [150, Vector3(0, 1.10, 0.0)], [178, Vector3(0, 1.262, 0)]],
	"hipr": [[0, Vector3(36, 0, 0)], [104, Vector3(34, 0, 0)], [150, Vector3(12, -10, 0)], [178, Vector3(1, -6, 0)]],
	"chestr": [[0, Vector3(38, 0, 0)], [94, Vector3(42, 0, 0)], [104, Vector3(24, -14, 0), true], [124, Vector3(38, 0, 0)], [146, Vector3(12, -20, -4)], [162, Vector3(-4, -18, -6)], [184, Vector3(3, 4, 0)]],
	"headr": [[0, Vector3(6, 0, 0)], [34, Vector3(-20, 0, 0), true], [104, Vector3(8, -20, 0)], [124, Vector3(14, -30, -8)], [150, Vector3(4, 14, 0)], [184, Vector3(4, 4, 0)]],
	"hr": [[0, Vector3(-0.50, 0.48, 0.54)], [104, Vector3(-0.50, 0.48, 0.54)], [124, Vector3(-0.38, 0.95, 0.46)], [142, Vector3(-0.52, 1.50, 0.16)], [152, Vector3(-0.26, 1.86, -0.18)], [158, Vector3(-0.28, 1.92, -0.16)], [170, Vector3(-0.52, 1.86, 0.20)], [186, Vector3(-0.50, 1.34, 0.20)]],
	"way": [[0, Vector3(0.45, 0.80, -0.35)], [156, Vector3(0.45, 0.80, -0.35)], [170, Vector3(-0.30, 0.92, -0.10)], [186, Vector3(-0.10, 1.0, 0.04)]], "flat": [[0, Vector3(0.25, 0, 1)]],
	"hl": [[0, Vector3(0.44, 0.26, 0.56)], [112, Vector3(0.44, 0.26, 0.56)], [150, Vector3(0.46, 0.80, 0.34)], [182, Vector3(0.45, 1.085, 0.05)]],
	"er": [[0, Vector3(-0.8, -0.6, -0.5)], [134, Vector3(-0.8, -0.6, -0.5)], [150, Vector3(-0.9, 0.5, 0.2)], [184, Vector3(-0.8, -0.9, -0.5)]],
	"cr": [[0, 0.0], [146, 0.0], [156, 1.0]], "cl": [[0, 0.1], [104, -0.1], [124, 0.6], [150, 0.25]], "heat": [[0, 1.7]],
	"fl": [[0, Vector3(0.30, 0, 0.14)], [140, Vector3(0.30, 0, 0.14)], [148, Vector3(0.22, 0.07, 0.12)], [156, Vector3(0.165, 0, 0.10)]], "fr": [[0, Vector3(-0.32, 0, -0.18)], [156, Vector3(-0.32, 0, -0.18)], [164, Vector3(-0.24, 0.07, -0.12)], [172, Vector3(-0.165, 0, -0.06)]]}

const FORK: float = 0.80      # from his right hand to the points
const END: float = 1.24       # and to the other end

var empty: bool = false       # as on the sheet: arms away from him and nothing in his hands


func _measure() -> void:
	super()
	tone = {"iron": Color(0.330, 0.302, 0.304), "dark": Color(0.246, 0.224, 0.228), "worn": Color(0.415, 0.376, 0.362), "hide": UMBER, "skin": Color(0.170, 0.152, 0.162), "light": Color(1.0, 0.5, 0.12, 0.0),
		"glove": Color(0.215, 0.192, 0.202), "blunt": 0.8, "tip": Color(0.205, 0.182, 0.192), "claw": Color(0.215, 0.192, 0.202), "nail": Color(0.205, 0.182, 0.192)}
	legs = Vector2(0.60, 0.505)
	stoop = 8.0
	gait.length = Vector2(1.05, 0.46)
	gait.lift = Vector2(0.09, 0.26)
	arms = Vector2(0.372, 0.350)
	shoulders = Vector3(0.215, 0.405, 0.0)
	neck = Vector3(0, 0.53, 0.015)
	hip_wide = 0.115
	long = 0.80
	held = -0.76
	stand = {"hip": Vector3(0, 1.262, 0), "hipr": Vector3(1, -6, 0), "chestr": Vector3(3, 4, 0), "headr": Vector3(4, 4, 0), "fl": Vector3(0.165, 0, 0.10), "fr": Vector3(-0.165, 0, -0.06),
		"hr": Vector3(-0.50, 1.34, 0.20), "way": Vector3(-0.10, 1.0, 0.04), "flat": Vector3(0.25, 0, 1), "er": Vector3(-0.8, -0.9, -0.5), "hl": Vector3(0.45, 1.085, 0.05), "el": Vector3(0.9, -0.1, -0.55), "cl": 0.25}
	guard = {"hip": Vector3(-0.02, 1.185, 0), "hipr": Vector3(3, -4, 0), "chestr": Vector3(4, 2, 0), "headr": Vector3(6, 4, 0), "fl": Vector3(0.40, 0, 0.16), "fr": Vector3(-0.42, 0, 0.02),
		"hr": Vector3(-0.38, 1.545, 0.30), "hl": Vector3(0.24, 1.10, 0.34), "gl": 1.0, "way": Vector3(-0.72, 0.66, 0.12), "flat": Vector3(0.12, 0.0, 1.0), "er": Vector3(-0.9, -0.9, -0.2), "el": Vector3(1.0, -0.1, -0.5)}
	moves = {"turn": _lined(NIGHTFALL), "wake": _lined(DAYBREAK)}
	_tones(Color(1.0, 0.93, 0.90), Color(0.66, 0.15, 0.20), Color(0.17, 0.05, 0.09))
	if empty:
		stand.merge({"hipr": Vector3.ZERO, "chestr": Vector3.ZERO, "headr": Vector3.ZERO, "hip": Vector3(0, 1.268, 0), "gr": 0.0, "cr": -0.1, "cl": -0.1, "fl": Vector3(0.165, 0, 0.0), "fr": Vector3(-0.165, 0, 0.0),
			"hr": Vector3(-0.485, 1.115, 0.05), "hl": Vector3(0.485, 1.115, 0.05), "er": Vector3(-0.15, 0.2, -1.0), "el": Vector3(0.15, 0.2, -1.0)}, true)

	for one: Dictionary in [stand, guard]:
		one["slip"] = 0.0


## `slip`: how far the pole has run out through his hands, in metres. Far out, the fork reaches and drags; the end is all he holds.
func _put(p: Dictionary, move: String, t: float, floor_y: float) -> void:
	var out: float = p.get("slip", 0.0)
	long = FORK + out
	held = -minf(0.76, END - out - 0.14)
	super(p, move, t, floor_y)
	_parts["sword"].global_transform = sword.translated_local(Vector3(0, -out, 0))


func _forge() -> void:
	super()
	_glow.visible = false
	_mat.set_shader_parameter("rust", 0.05)
	_mat.set_shader_parameter("cold", 0.22)
	_mat.set_shader_parameter("grain", 34.0)
	_mat.set_shader_parameter("grime", 1.0)
	_parts["sword"].visible = not empty
	_ball = Tether.new([0.036, 0.036, 0.036, 0.036, 0.036, 0.036, 0.036, 0.036, 0.036, 0.036], 0.15)


# --- cloth ---------------------------------------------------------------------------------------------

func _cloak() -> void:
	super()
	for d: Array in drapes:  # the Gleaner's rags; only his chain is kept
		(d[0] as Drape).queue_free()
	drapes.clear()
	for i: int in _links_at.size():
		_links_at[i].mesh = _link(i, _links_at.size() - 1)
	# under it all, short and nearly black
	var lining := Drape.new(16, 7, 0.74, 0.66, 1.35, SABLE * 0.85, 0.36, false, 0.10)
	_plainly(lining)
	_drape(lining, func() -> Array: return _hung(16, 1.35, TAU - 0.35, 0.07, 0.130, 0.105, 0.24), func() -> Array: return _leg_cores(0.098))
	# his right side: the long panel in front, longest at the side, round to the middle of the back
	_panel([0.40, 0.66, 0.90, 1.02, 0.94, 0.90, 1.00, 1.14, 1.27, 1.24, 1.10, 1.00, 0.98, 0.94, 1.02, 0.88], 0.16, -PI + 0.05, 0.10, WINE)
	# his left: cut away in front so the armoured leg comes out of it
	_panel([0.20, 0.30, 0.44, 0.62, 0.84, 1.06, 1.24, 1.27, 1.16, 1.04, 0.98, 1.04, 0.92, 1.00, 0.84], 0.22, PI - 0.08, 0.10, WINE * 0.96)
	# and what is left of an older one over the hips
	_panel([0.24, 0.33, 0.30, 0.36, 0.26, 0.30], 0.62, 2.05, 0.016, WINE * 1.08)
	for z: float in [1.0, -1.0]:  # the sash hangs down before and behind the left shoulder
		var sash := Drape.new(4, 8, [0.34, 0.37, 0.33, 0.36] if z > 0.0 else [0.40, 0.44, 0.38, 0.42], 0.085, 0.080, WINE, 0.12, false, 0.05)
		_plainly(sash)
		_drape(sash, func() -> Array:
			var out: Array = []
			for i: int in 4:
				out.append([chest * Vector3(0.058 + 0.026 * i, 0.452 - 0.008 * i, z * 0.158 + 0.012), (chest.basis * Vector3(-0.05, -1, z * 0.02)).normalized()])
			return out, func() -> Array: return [[chest * Vector3(0, -0.05, 0), chest * Vector3(0, 0.36, 0), 0.128]])


## The knees stand further out than the rest of the legs.
func _skirt_cores() -> Array:
	var out := _leg_cores(0.100)
	for s: String in ["_l", "_r"]:
		var knee: Transform3D = _parts["shin" + s].global_transform
		out.append([knee * Vector3(0, 0.10, 0.01), knee * Vector3(0, -0.10, 0.01), 0.148])
	return out


## Broad pixels at the hem and no cold light on it, like the sheet.
static func _plainly(sheet: Drape) -> void:
	sheet.look("weft", 34.0)
	sheet.look("cold", 0.25)


func _panel(lengths: Array, a0: float, a1: float, out: float, dye: Color) -> void:
	var n := lengths.size()
	var turn := absf(a1 - a0)
	var far: float = lengths.max()
	var sheet := Drape.new(n, 10, far, turn * 0.145, turn * (0.145 + 0.40 * far), dye, 0.75, false, 0.22)
	var cut := PackedFloat32Array()
	for l: float in lengths:
		cut.append(l / far)
	cut.resize(24)
	sheet.look("cut", cut)
	sheet.look("cuts", n)
	_plainly(sheet)
	sheet.look("holes", 0.0)
	var lift := 0.02 if out < 0.05 else 0.0
	_drape(sheet, func() -> Array: return _hung(n, a0, a1, 0.075, 0.140 + lift, 0.114 + lift, 0.42), func() -> Array: return _skirt_cores())


## Pins round the belt. The cloth stands out to the sides more than it does in front.
func _hung(n: int, a0: float, a1: float, y: float, wide: float, deep: float, flare: float) -> Array:
	var out: Array = []
	for i: int in n:
		var a := lerpf(a0, a1, float(i) / (n - 1))
		var o := Vector3(sin(a), 0, cos(a))
		var lean := Vector3(o.x * flare, 0, o.z * flare * (0.45 if o.z > 0.0 else 0.85))
		out.append([hips * Vector3(o.x * wide, y, o.z * deep), (hips.basis * lean + Vector3.DOWN).normalized()])
	return out


## The chain leaves the buckle on his left and lies across to the right of the split.
func _swing_ball(floor_y: float) -> void:
	_ball.tick(hips * Vector3(0.062, 0.085, 0.142), _leg_cores(0.175), floor_y, [], 0.0, 0.06)
	for i: int in range(1, _ball.at.size()):
		_ball.at[i] -= hips.basis.x * 0.0016
	_link_up()


## One link of the chain, or the weight at its end.
static func _link(i: int, last: int) -> Mesh:
	var m := LowPoly.new()
	m.lift = 0.9
	m.paint = GILT
	if i < last:
		m.box(Vector3(0.007 if i % 2 else -0.007, 0, 0), Vector3(0.024, 0.040, 0.010) if i % 2 else Vector3(0.010, 0.046, 0.024), Vector3(0, 0, 0.35 if i % 2 else -0.35))
		return m.mesh()
	m.cone(Vector3(0, 0.050, 0), 0.024, 0.017, 0.040, 8)
	var rings: Array = []
	for j: int in 7:
		var a := PI * (0.06 + 0.88 * j / 6.0)
		rings.append([0.060 * cos(a), 0.060 * sin(a), 0.060 * sin(a)])
	Forge.loft(m, rings, 10)
	return m.mesh()


## Walking he leans on it like a staff: its end comes down with the left foot, stays where it is while he goes past it, and is
## lifted on. Running he lets it run out behind him, and its points drag along the stones.
func _arms_on(p: Dictionary, k: float, run: float, a: float) -> void:
	var upright: Array = [p["hr"], p["way"], p["flat"], p["er"]]
	super(p, k, run, a)
	var hip: float = (p["hip"] as Vector3).y
	var fast := smoothstep(0.05, 0.45, run) * k
	var ph := fposmod(gait.phase + 0.02, 1.0)
	var far := 0.27 * (gait.length.x + gait.length.y * 1.8)   # half of what he covers while it stands
	var up := smoothstep(0.54, 1.0, ph)
	var foot := lerpf(far, -far, ph / 0.54) if ph < 0.54 else lerpf(-far, far, up)
	var lifted := 0.10 * sin(PI * up)
	var hand := Vector3(-0.44, 0, 0.21 + 0.30 * foot)
	var lean := hand.z - (foot + 0.20)
	hand.y = 0.07 + lifted + sqrt(END * END - lean * lean) - 0.02
	var staff := (hand - Vector3(-0.47, 0.05 + lifted, foot + 0.20)).normalized()
	p["hr"] = (upright[0] as Vector3).lerp(hand, k).lerp(Vector3(-0.42, hip - 0.13 + 0.015 * cos(2.0 * a), -0.15 - 0.045 * cos(a - 0.45)), fast)
	p["way"] = (upright[1] as Vector3).normalized().lerp(staff, k).lerp(Vector3(-0.30 - 0.03 * cos(a), -0.62, -0.80), fast)
	p["flat"] = (upright[2] as Vector3).lerp(Vector3(0.3, 0.9, -0.5), fast)
	p["er"] = (upright[3] as Vector3).lerp(Vector3(-0.7, -0.2, -0.9), fast)
	p["slip"] = lerpf(p.get("slip", 0.0), 0.86, fast)
	p["gl"] = lerpf(p["gl"], 0.0, maxf(fast, smoothstep(0.4, 1.0, k)))   # only one hand on it when he goes anywhere


# --- shapes --------------------------------------------------------------------------------------------

static func _girth(y: float) -> Vector2:
	for i: int in TRUNK.size() - 1:
		if y <= TRUNK[i + 1][0]:
			var k := clampf(inverse_lerp(TRUNK[i][0], TRUNK[i + 1][0], y), 0.0, 1.0)
			return Vector2(lerpf(TRUNK[i][1], TRUNK[i + 1][1], k), lerpf(TRUNK[i][2], TRUNK[i + 1][2], k))
	return Vector2(TRUNK[-1][1], TRUNK[-1][2])


## A strap all the way round the trunk, high on one side and low on the other.
static func _sling(m: LowPoly, mid: float, rise: float, tall: float, out: float, dye: Color, sides: int = 18) -> void:
	for j: int in sides:
		var at: Array = []
		for a: float in [TAU * j / sides, TAU * (j + 1) / sides]:
			for up: float in [0.5, -0.5]:
				var y := mid + rise * sin(a) + tall * up
				var r := _girth(y) + Vector2.ONE * out
				at.append([Vector3(sin(a) * r.x, y, cos(a) * r.y), Vector3(sin(a) * (r.x - out), y, cos(a) * (r.y - out))])
		m.paint = dye * (0.94 + 0.12 * absf(sin(j * 2.7)))
		m.quad(at[0][0], at[2][0], at[3][0], at[1][0])
		m.paint = dye * 0.62
		m.quad(at[0][1], at[2][1], at[2][0], at[0][0])
		m.quad(at[1][0], at[3][0], at[3][1], at[1][1])


## Cloth laid round the neck in folds that sag before and behind.
static func _folds(m: LowPoly, dye: Color) -> void:
	var sides := 20
	var rows: Array = []      # height at the shoulders, how far it sags in front and behind, half width, half depth
	for i: int in 5:
		var k := i / 4.0
		var y := lerpf(0.600, 0.440, k)
		var sag := lerpf(0.0, 0.150, pow(k, 1.2))
		var wide := lerpf(0.080, 0.205, pow(k, 0.9))
		var deep := lerpf(0.088, 0.146, pow(k, 0.7))
		rows.append([y + 0.016, sag, wide * 0.97, deep * 0.97])
		rows.append([y - 0.012, sag, wide * 1.04, deep * 1.05])
		rows.append([y - 0.032, sag, wide * 1.01, deep * 1.01])
	var spot := func(row: Array, j: int) -> Vector3:
		var a := TAU * j / sides
		var c := cos(a)
		var droop: float = row[1] * pow(absf(c), 1.25) * (0.80 if c > 0.0 else 1.25)
		return Vector3(sin(a) * row[2] * (1.0 - 0.10 * absf(c)), row[0] - droop + 0.007 * sin(j * 2.1 + row[2] * 40.0), c * row[3] + 0.012)
	for i: int in rows.size() - 1:
		m.paint = dye * [1.10, 0.90, 0.72][i % 3]
		m.paint.a = 1.0
		for j: int in sides:
			m.quad(spot.call(rows[i], j), spot.call(rows[i], j + 1), spot.call(rows[i + 1], j + 1), spot.call(rows[i + 1], j))


## Three sides of iron to one point, every edge of it worn down.
static func _guard_plate(m: LowPoly, iron: Color, edge: Color) -> void:
	var top := Vector3(0.262, 0.640, -0.020)
	var low: Array = [Vector3(0.118, 0.372, 0.160), Vector3(0.392, 0.262, 0.070), Vector3(0.400, 0.252, -0.105), Vector3(0.128, 0.362, -0.172)]
	for i: int in 4:
		var a: Vector3 = low[i]
		var b: Vector3 = low[(i + 1) % 4]
		m.paint = iron * [1.0, 1.10, 0.94, 0.72][i]
		m.paint.a = 1.0
		var c := (a + b) * 0.5
		var mid := top.lerp(c, 0.56) + (c - Vector3(0.24, 0.32, -0.01)).normalized() * 0.014
		m.tri(top, a, mid)
		m.tri(top, mid, b)
		m.tri(a, b, mid)
		m.paint = iron * 0.45
		m.paint.a = 1.0
		m.tri(a, Vector3(0.25, 0.40, -0.01), b)
		m.paint = edge
		HeroRig._bone(m, a, b, 0.0085, 0.0085, 4)
		HeroRig._bone(m, top, a, 0.004, 0.0075, 4)


## The brim runs from a point over the face up to two corners behind; iron to the chin under it.
static func _helm(m: LowPoly, iron: Color, edge: Color) -> void:
	var top := Vector3(0, 0.302, 0.014)
	var peak := Vector3(0, 0.118, 0.142)
	var chin := Vector3(0, -0.026, 0.104)
	var nape := Vector3(0, 0.195, -0.150)
	m.paint = VOID
	Forge.loft(m, [[-0.10, 0.052, 0.058], [0.04, 0.062, 0.068], [0.17, 0.088, 0.084, 0, -0.03]], 8)
	for x: float in [-1.0, 1.0]:
		var ear := Vector3(x * 0.138, 0.226, -0.118)
		var jaw := Vector3(x * 0.064, 0.000, 0.020)
		var back := Vector3(x * 0.050, 0.000, -0.080)
		var half := (peak + ear) * 0.5 + Vector3(x * 0.012, -0.004, 0.012)
		m.paint = iron * (1.05 if x < 0.0 else 0.92)
		m.tri(top, peak, half)
		m.paint = iron * (0.96 if x < 0.0 else 0.86)
		m.tri(top, half, ear)
		m.paint = iron * 0.80
		m.tri(top, ear, nape)
		m.paint = iron * 0.70
		m.tri(peak, chin, jaw)
		m.paint = iron * 0.60
		m.tri(peak, jaw, half)
		m.tri(half, jaw, ear)
		m.paint = iron * 0.52
		m.tri(ear, jaw, back)
		m.tri(ear, back, nape)
		m.tri(nape, back, Vector3(0, 0.0, -0.092))
		m.paint = edge
		_bone(m, peak, half, 0.0095, 0.0088, 4)
		_bone(m, half, ear, 0.0088, 0.0065, 4)
		m.paint = edge * 0.80
		_bone(m, ear, nape, 0.0060, 0.0060, 4)
	m.paint = edge * 0.9
	_bone(m, peak, chin, 0.0075, 0.0035, 4)
	m.paint = iron * 1.25
	_bone(m, top, peak, 0.0035, 0.0045, 4)


## A cuff that flares downwards: one lame of an arm or a leg.
static func _cuff(m: LowPoly, y0: float, y1: float, r0: Vector2, r1: Vector2, dye: Color, edge: Color, keel: float = 0.0, z: float = 0.0, sides: int = 8) -> void:
	Forge.plate(m, [[y0, r0.x, r0.y, 0, z, keel * 0.5], [y1, r1.x, r1.y, 0, z, keel]], -PI, PI, sides, dye, edge, 0.007, 0.014)


func _shape(id: String, m: LowPoly) -> void:
	var left := id.ends_with("_l")
	var iron: Color = tone["iron"]
	var dark: Color = tone["dark"]
	var edge: Color = tone["worn"]
	var skin: Color = tone["skin"]
	var part := id.trim_suffix("_l").trim_suffix("_r")
	m.lift = {"hips": 1.1, "chest": 1.3, "head": 1.8, "thigh": 0.8, "shin": 0.6, "foot": 0.35}.get(part, 1.3)
	match part:
		"hips":
			m.paint = SABLE
			Forge.loft(m, [[-0.16, 0.125, 0.105], [-0.02, 0.140, 0.112], [0.12, 0.122, 0.098], [0.20, 0.112, 0.090]], 10)
			Forge.band(m, 0.150, 0.124, 0.100, 0.040, UMBER * 0.72, Vector3(0, 0, 0.02), 12)
			Forge.band(m, 0.092, 0.146, 0.120, 0.052, UMBER * 1.22, Vector3(0.02, 0, -0.17), 14)
			m.paint = GILT
			m.at = Transform3D(Basis.from_euler(Vector3(0, 0.30, -0.17)), Vector3(0.058, 0.082, 0.124))
			for b: Array in [[Vector3(0, 0.026, 0), Vector3(0.050, 0.010, 0.014)], [Vector3(0, -0.026, 0), Vector3(0.050, 0.010, 0.014)], [Vector3(-0.022, 0, 0), Vector3(0.010, 0.056, 0.014)], [Vector3(0.022, 0, 0), Vector3(0.010, 0.056, 0.014)]]:
				m.box(b[0], b[1])
			m.at = Transform3D.IDENTITY
			for one: Array in [[-0.50, 1.0], [-1.02, 0.94], [-1.95, 0.98], [-2.45, 0.90]]:  # two pouches before the hip and two behind it
				var a: float = one[0]
				var shade: float = one[1]
				m.at = Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 0.196, -0.030, cos(a) * 0.172))
				m.paint = UMBER * 1.0 * shade
				m.box(Vector3(0, -0.030, 0), Vector3(0.090, 0.130, 0.066), Vector3.ZERO, 0.008)
				m.paint = UMBER * 1.18 * shade
				m.box(Vector3(0, 0.026, 0.004), Vector3(0.096, 0.056, 0.074), Vector3.ZERO, 0.006)
				m.paint = UMBER * 0.85
				m.box(Vector3(0, -0.018, 0.038), Vector3(0.018, 0.075, 0.008))
			for a: float in [-0.76, -2.20]:  # the loops they hang from
				m.at = Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 0.168, 0.080, cos(a) * 0.142))
				m.paint = UMBER * 1.2
				m.box(Vector3(0, 0, 0), Vector3(0.026, 0.150, 0.014), Vector3(0.10, 0, 0.06))
			m.at = Transform3D.IDENTITY
		"chest":
			m.paint = skin
			Forge.loft(m, TRUNK, 12)
			for i: int in 3:  # the coat is wrapped under the ribs
				var g := _girth(0.02 + 0.055 * i)
				Forge.band(m, 0.02 + 0.055 * i, g.x + 0.004, g.y + 0.004, 0.050, SABLE * (0.80 + 0.10 * (i % 2)), Vector3(0.03, 0, 0.07 * (1 - i)), 12)
			for x: float in [-1.0, 1.0]:  # and stops in a point at each shoulder
				m.paint = SABLE * 0.95
				_bone(m, Vector3(x * 0.10, 0.440, 0), Vector3(x * 0.222, 0.425, 0), 0.078, 0.050, 6)
			_sling(m, 0.275, 0.150, 0.080, 0.018, TAN)
			_folds(m, SABLE)
			m.paint = WINE * 0.84  # the sash where it goes over the shoulder
			for i: int in 5:
				var a0 := PI * i / 5.0
				var a1 := PI * (i + 1) / 5.0
				var p0 := Vector3(0, 0.455 + 0.062 * sin(a0), 0.012 + 0.158 * cos(a0))
				var p1 := Vector3(0, 0.455 + 0.062 * sin(a1), 0.012 + 0.158 * cos(a1))
				m.quad(p0 + Vector3(0.054, 0.012, 0), p0 + Vector3(0.140, -0.012, 0), p1 + Vector3(0.140, -0.012, 0), p1 + Vector3(0.054, 0.012, 0))
			_guard_plate(m, iron * 1.05, GILT * 0.92)
		"head":
			_helm(m, dark * 1.35, GILT)
		"thigh":
			m.paint = skin
			Forge.loft(m, [[0.05, 0.080, 0.084], [-0.20, 0.080, 0.084], [-legs.x, 0.052, 0.058]], 8)
			m.paint = dark * 0.8
			Forge.loft(m, [[-0.44, 0.070, 0.080, 0, 0.008], [-0.545, 0.076, 0.088, 0, 0.012]], 9)   # so the plates are not hollow from below
			Forge.plate(m, [[-0.10, 0.082, 0.088, 0, 0, 0.012], [-0.24, 0.084, 0.092, 0, 0, 0.016], [-0.40, 0.076, 0.084, 0, 0, 0.014]], -PI, PI, 9, iron * 0.90, edge * 0.85, 0.006)
			Forge.plate(m, [[-0.370, 0.080, 0.088, 0, 0.004, 0.016], [-0.480, 0.094, 0.108, 0, 0.012, 0.034]], -PI, PI, 9, iron, edge, 0.009)
			Forge.plate(m, [[-0.470, 0.076, 0.086, 0, 0.008, 0.016], [-0.560, 0.082, 0.094, 0, 0.012, 0.020]], -PI, PI, 9, iron * 0.86, edge, 0.0)
		"shin":
			Forge.plate(m, [[0.060, 0.076, 0.088, 0, 0.010, 0.018], [-0.020, 0.084, 0.098, 0, 0.012, 0.024], [-0.095, 0.098, 0.112, 0, 0.012, 0.040]], -PI, PI, 9, iron * 1.04, edge, 0.009)
			m.paint = dark * 1.25
			m.stone(Vector3(0, 0.004, 0.012), Vector3(0.080, 0.086, 0.094), 0.0)   # the knee between the two plates
			m.paint = dark
			Forge.loft(m, [[-0.02, 0.072, 0.080, 0, 0, 0.012], [-0.14, 0.070, 0.080, 0, -0.006, 0.016], [-0.30, 0.056, 0.064, 0, -0.004, 0.014], [-legs.y + 0.05, 0.045, 0.050, 0, 0, 0.010], [-legs.y, 0.045, 0.050]], 10)
			m.paint = iron * 0.92  # a ridge down the front of it
			_bone(m, Vector3(0, -0.09, 0.090), Vector3(0, -legs.y + 0.05, 0.056), 0.009, 0.006, 4)
			Forge.plate(m, [[-legs.y + 0.075, 0.052, 0.058, 0, 0, 0.010], [-legs.y + 0.005, 0.078, 0.088, 0, 0.008, 0.026]], -PI, PI, 9, iron, edge, 0.009)
		"foot":  # three plates to a point
			var rows: Array = [[-0.078, 0.046, 0.100], [0.0, 0.056, 0.125], [0.070, 0.058, 0.088], [0.135, 0.050, 0.060], [0.200, 0.030, 0.038], [0.262, 0.004, 0.016]]
			for i: int in rows.size() - 1:
				var a: Array = rows[i]
				var b: Array = rows[i + 1]
				for x: float in [-1.0, 1.0]:
					m.paint = iron * (1.02 if i % 2 else 0.88)
					m.quad(Vector3(0, a[2], a[0]), Vector3(x * a[1] * 0.72, a[2] * 0.72, a[0]), Vector3(x * b[1] * 0.72, b[2] * 0.72, b[0]), Vector3(0, b[2], b[0]))
					m.paint = dark * 1.15
					m.quad(Vector3(x * a[1] * 0.72, a[2] * 0.72, a[0]), Vector3(x * a[1], 0.004, a[0]), Vector3(x * b[1], 0.004, b[0]), Vector3(x * b[1] * 0.72, b[2] * 0.72, b[0]))
			m.paint = dark
			m.box(Vector3(0, 0.050, -0.078), Vector3(0.078, 0.092, 0.010))
			m.box(Vector3(0, 0.006, 0.030), Vector3(0.100, 0.012, 0.215))
		"upper":
			if left:
				m.paint = skin
				Forge.loft(m, [[0.05, 0.050, 0.056], [-0.08, 0.062, 0.066], [-arms.x, 0.044, 0.048]], 8)
				_cuff(m, -0.02, -0.160, Vector2(0.066, 0.070), Vector2(0.072, 0.076), dark, edge)
				_cuff(m, -0.145, -0.275, Vector2(0.060, 0.064), Vector2(0.076, 0.082), iron, edge)
				_cuff(m, -0.262, -0.335, Vector2(0.054, 0.058), Vector2(0.060, 0.064), dark, edge)
			else:  # bandaged from the shoulder down
				var rough := [[0.075, 0.020], [0.055, 0.058], [0.0, 0.074], [-0.070, 0.070], [-0.120, 0.056], [-0.128, 0.066], [-0.185, 0.066], [-0.195, 0.054], [-0.205, 0.062], [-0.262, 0.060], [-0.272, 0.049], [-0.282, 0.057], [-0.340, 0.054], [-0.350, 0.046], [-arms.x - 0.01, 0.050]]
				_wrapped(m, rough)
		"fore":
			if left:
				m.paint = skin
				Forge.loft(m, [[0.02, 0.044, 0.047], [-arms.y, 0.034, 0.036]], 7)
				m.stone(Vector3(0, 0.0, 0), Vector3(0.056, 0.060, 0.060), 0.0)
				Forge.plate(m, [[0.075, 0.056, 0.060, 0, -0.004], [0.010, 0.078, 0.084, 0, -0.006, 0.010], [-0.062, 0.088, 0.096, 0, -0.004, 0.020]], -PI, PI, 8, iron * 1.05, edge, 0.009)
				for i: int in 5:
					var r := 0.060 - 0.0045 * i
					_cuff(m, -0.050 - 0.054 * i, -0.112 - 0.054 * i, Vector2(r * 0.96, r), Vector2(r * 1.03, r * 1.07), dark * (1.06 if i % 2 else 1.18), edge)
				_cuff(m, -0.305, -0.372, Vector2(0.040, 0.043), Vector2(0.058, 0.062), iron, edge)
			else:
				_wrapped(m, [[0.050, 0.040], [0.030, 0.052], [-0.020, 0.052], [-0.040, 0.046]])
				for i: int in 5:
					var r := 0.057 - 0.0045 * i
					_cuff(m, -0.012 - 0.060 * i, -0.078 - 0.060 * i, Vector2(r * 1.03, r * 1.07), Vector2(r * 0.93, r * 0.97), UMBER * (0.92 if i % 2 else 1.04), UMBER * 1.45, 0.0, 0.0, 9)
				_cuff(m, -0.310, -0.368, Vector2(0.038, 0.041), Vector2(0.050, 0.054), UMBER * 1.2, UMBER * 1.5)
		"fist":
			m.paint = tone["glove"]
			m.stone(Vector3(0, -0.045, -0.002), Vector3(0.050, 0.066, 0.031), 0.08, 2)
			m.at = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)   # the back of the hand is plated
			Forge.plate(m, [[0.012, 0.050, 0.042, 0, 0, 0.004], [-0.055, 0.058, 0.040, 0, 0, 0.008], [-0.092, 0.054, 0.034, 0, 0, 0.004]], -1.25, 1.25, 6, dark * 1.12 if left else dark * 0.95, edge * 0.9, 0.006, 0.010)
			m.at = Transform3D.IDENTITY
		"sword":
			_fork(m)


## Linen wound round an arm: rough rings, some of them slack.
static func _wrapped(m: LowPoly, rings: Array) -> void:
	for i: int in rings.size() - 1:
		var out: Array = []
		for one: Array in [rings[i], rings[i + 1]]:
			out.append([one[0], one[1] * 0.96, one[1] * 1.03])
		m.paint = GAUZE * (0.86 + 0.20 * absf(sin(i * 2.3)))
		m.paint.a = 1.0
		Forge.loft(m, out, 8, 0.35 * sin(i * 1.7))


## Its head is one piece: a long blade with a hook under it, and a straight tine on the other side.
static func _fork(m: LowPoly) -> void:
	m.paint = UMBER * 1.22
	m.cone(Vector3(0, -0.17, 0), 0.0205, 0.0215, 1.42, 8)
	for y: float in [-0.02, 0.24, 0.50, 0.76, 1.02]:
		m.paint = TAN * 1.05
		m.cone(Vector3(0, y, 0), 0.0265, 0.0265, 0.026, 8)
	m.paint = GILT
	m.cone(Vector3(0, 1.22, 0), 0.027, 0.030, 0.055, 8)
	m.cone(Vector3(0, -0.185, 0), 0.031, 0.031, 0.030, 8)
	m.cone(Vector3(0, -0.225, 0), 0.026, 0.030, 0.045, 8)
	# as drawn, in hundredths from the collar up; y runs down the pole
	var outline := [[2.4, 0], [2.7, 21], [4.6, 36], [7.4, 61], [2.6, 48], [-0.6, 34], [-3.6, 27.5], [-8.6, 26.5], [-13.2, 30], [-15.4, 38], [-14.2, 50], [-12.2, 61], [-18.5, 51], [-24.0, 38], [-26.0, 24], [-24.5, 12], [-19.4, 1], [-18.0, 9], [-14.0, 15.5], [-7.5, 18.5], [-2.6, 17.5], [-2.4, 0]]
	var pts := PackedVector2Array()
	for p: Array in outline:
		pts.append(Vector2(p[0] * 0.86, -21.0 - float(p[1]) * 0.90) * 0.01)
	m.paint = BLADE * 0.80
	m.slab(pts, 0.022)
	var bright := PackedVector2Array()     # ground along the outer edge
	for p: Array in [[-19.4, 1], [-24.5, 12], [-26.0, 24], [-24.0, 38], [-18.5, 51], [-12.2, 61], [-16.4, 50], [-20.6, 38], [-22.2, 24], [-21.4, 13]]:
		bright.append(Vector2(p[0] * 0.86, -21.0 - float(p[1]) * 0.90) * 0.01)
	m.paint = BLADE * 1.12
	m.slab(bright, 0.028)
	m.slab(PackedVector2Array([Vector2(0.004, -0.40), Vector2(0.040, -0.53), Vector2(0.064, -0.758), Vector2(0.029, -0.61)]), 0.028)
