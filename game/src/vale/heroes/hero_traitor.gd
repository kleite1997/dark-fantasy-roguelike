class_name HeroTraitor
extends HeroRig
## The Traitor: a closed helm, a wound that never went out, and the swords of the eleven he sold fanned across his back.

const CLOTH: Color = Color(0.30, 0.20, 0.20)
const DARK: Color = Color(0.26, 0.215, 0.23)
const PLATE: Color = Color(0.42, 0.41, 0.45)
const WOUND: Color = Color(1.0, 0.16, 0.08, 0.0)

const REST: Dictionary = {
	"hip": Vector3(0, 0.76, 0.0), "hipr": Vector3(14, -20, 0), "chestr": Vector3(26, -8, 0), "headr": Vector3(-6, 24, 0),
	"fl": Vector3(0.28, 0, 0.36), "fr": Vector3(-0.30, 0, -0.34), "hr": Vector3(-0.56, 0.78, 0.30), "hl": Vector3(0.50, 0.92, 0.34),
	"armed_r": 1.0, "armed_l": 0.0, "way": Vector3(-0.12, -0.62, 0.78)}

## Over the shoulder and down into them. The hand comes back empty and finds the next hilt.
const STAB: Array = [
	{"t": 0.0, "all": true},
	{"t": 3.0, "hip": Vector3(0, 0.84, -0.04), "hipr": Vector3(0, -34, 0), "chestr": Vector3(-14, -30, 0), "headr": Vector3(10, 44, 0), "hr": Vector3(-0.30, 1.86, 0.02), "hl": Vector3(0.36, 1.16, 0.46), "way": Vector3(0.05, 0.35, 0.95), "armed_r": 1.0},
	{"t": 7.0, "hard": true, "hip": Vector3(0.04, 0.62, 0.30), "hipr": Vector3(26, 22, 0), "chestr": Vector3(38, 26, 0), "headr": Vector3(-34, -30, 0), "hr": Vector3(-0.02, 1.08, 1.00), "hl": Vector3(0.52, 1.00, -0.20), "way": Vector3(0.05, -0.30, 0.95),
		"fr": Vector3(-0.20, 0, 0.56), "fl": Vector3(0.28, 0, -0.26), "armed_r": 1.0},
	{"t": 8.0, "armed_r": 0.0},
	{"t": 11.0, "hr": Vector3(-0.12, 1.12, 0.84), "chestr": Vector3(32, 18, 0), "armed_r": 0.0},
	{"t": 17.0, "hr": Vector3(-0.30, 1.72, -0.10), "hip": Vector3(0, 0.72, 0.10), "chestr": Vector3(18, -10, 0), "armed_r": 0.0},
	{"t": 18.0, "armed_r": 1.0},
	{"t": 24.0, "all": true}]

const TEAR: Array = [
	{"t": 0.0, "all": true},
	{"t": 10.0, "hip": Vector3(0, 0.62, 0.10), "hipr": Vector3(22, 0, 0), "chestr": Vector3(36, 0, 0), "headr": Vector3(-34, 0, 0), "hr": Vector3(-0.42, 1.20, 0.78), "hl": Vector3(0.42, 1.20, 0.78), "armed_r": 0.0},
	{"t": 17.0, "hip": Vector3(0, 0.58, 0.14), "hipr": Vector3(24, 0, 0), "chestr": Vector3(42, 0, 0), "headr": Vector3(-40, 0, 0), "hr": Vector3(-0.46, 1.16, 0.84), "hl": Vector3(0.46, 1.16, 0.84), "armed_r": 0.0,
		"fl": Vector3(0.32, 0, 0.40), "fr": Vector3(-0.32, 0, -0.34)},
	{"t": 22.0, "hard": true, "hip": Vector3(0, 0.82, -0.16), "hipr": Vector3(-12, 0, 0), "chestr": Vector3(-30, 0, 0), "headr": Vector3(-14, 0, 0), "hr": Vector3(-0.74, 1.10, -0.30), "hl": Vector3(0.74, 1.10, -0.30), "armed_r": 0.0},
	{"t": 33.0, "hip": Vector3(0, 0.80, -0.14), "chestr": Vector3(-26, 0, 0), "headr": Vector3(-18, 0, 0), "hr": Vector3(-0.76, 1.16, -0.28), "hl": Vector3(0.76, 1.16, -0.28), "armed_r": 0.0},
	{"t": 40.0, "hip": Vector3(0, 0.66, 0.08), "chestr": Vector3(36, 0, 0), "armed_r": 0.0},
	{"t": 41.0, "armed_r": 1.0},
	{"t": 48.0, "all": true}]

var sim: TraitorSim
var _swords: Array[MeshInstance3D] = []
var _hits: float = 0.0   # swords landing on his back push him


func _build() -> void:
	rest = REST
	moves = {"stab_a": Keyed.new(rest, STAB), "stab_b": Keyed.new(rest, _other_hand()), "tear": Keyed.new(rest, TEAR)}
	_add_parts(BODY)
	_add_parts(["in_hand"])
	for i: int in TraitorSim.SWORDS:
		var m := LowPoly.new()
		_sword(m, i)
		_swords.append(_node(m.mesh()))
	for i: int in 10:
		var a := TAU * i / 10.0
		_cloth.add(5, 0.50 + 0.18 * absf(sin(i * 2.3)), 0.24, 0.05, CLOTH if i % 2 else DARK, Vector3(cos(a), 0, -sin(a)), 0.08)
	for i: int in 6:
		_cloth.add(4, 0.34 + 0.16 * (i % 2), 0.20, 0.04, CLOTH if i % 2 else DARK, Vector3(cos(TAU * i / 6.0), 0, -sin(TAU * i / 6.0)), 0.18)
	_tones(Color(1.0, 0.93, 0.86), Color(0.92, 0.26, 0.16), Color(0.32, 0.07, 0.08))


## The left hand's stab starts and ends with the sword still in the right.
static func _other_hand() -> Array:
	var keys: Array = [{"t": 0.0, "all": true}]
	for k: Dictionary in Keyed.mirrored(STAB):
		if not k.has("all"):
			if k.has("armed_r"):
				k["armed_l"] = k["armed_r"] if k["t"] < 10.0 else 0.0
				k["armed_r"] = 0.0 if k["t"] < 17.5 else 1.0
			keys.append(k)
	keys.append({"t": 24.0, "all": true})
	return keys


## Eleven owners, no two alike. The guard is the origin, the blade runs down -Y.
static func _sword(m: LowPoly, i: int) -> void:
	m.lift = 1.2
	var long: float = [0.86, 0.74, 0.94, 0.78, 0.90, 0.70][i % 6]
	var wide: float = [0.040, 0.034, 0.046, 0.050, 0.030, 0.042][i % 6]
	m.paint = Color(0.47, 0.47, 0.51)
	match i % 4:
		0, 2:
			m.slab(PackedVector2Array([Vector2(-wide, 0), Vector2(wide, 0), Vector2(wide * 0.8, -long * 0.85), Vector2(0, -long), Vector2(-wide * 0.8, -long * 0.85)]), 0.025)
		1:  # curved
			m.slab(PackedVector2Array([Vector2(-wide, 0), Vector2(wide, 0), Vector2(wide * 1.6, -long * 0.5), Vector2(wide * 0.4, -long), Vector2(-wide * 0.2, -long * 0.55)]), 0.025)
		3:  # broken teeth
			m.slab(PackedVector2Array([Vector2(-wide, 0), Vector2(wide, 0), Vector2(wide, -long * 0.30), Vector2(wide * 0.4, -long * 0.36), Vector2(wide, -long * 0.42), Vector2(wide * 0.9, -long * 0.7), Vector2(-wide * 0.6, -long), Vector2(-wide, -long * 0.8)]), 0.03)
	m.paint = WOUND  # what they were left in is still on them
	m.box(Vector3(0, -long * 0.36, 0), Vector3(wide * 0.36, long * 0.5, 0.045))
	m.paint = [Color(0.55, 0.43, 0.24), PLATE, IRON][i % 3]
	m.box(Vector3(0, 0.0, 0), Vector3(0.24 if i % 3 else 0.30, 0.04, 0.05), Vector3(0, 0, 0.12 * (i % 3 - 1)))
	m.stone(Vector3(0, 0.27, 0), Vector3(0.04, 0.04, 0.04), 0.1, i)
	m.paint = DARK
	_bone(m, Vector3(0, 0.02, 0), Vector3(0, 0.25, 0), 0.022, 0.02, 4)


func _shape(id: String, m: LowPoly) -> void:
	match id.trim_suffix("_l").trim_suffix("_r"):
		"hips":
			m.lift = 0.8
			m.paint = DARK
			m.cone(Vector3(0, -0.18, 0), 0.22, 0.20, 0.28, 7, Vector3.ZERO, 0.85)
			m.paint = PLATE
			for i: int in 5:
				var a := -1.4 + i * 0.7
				m.box(Vector3(sin(a) * 0.23, -0.10, cos(a) * 0.20), Vector3(0.15, 0.24, 0.03), Vector3(-0.16, a, 0), 0.02)
			m.paint = CLOTH
			m.cone(Vector3(0, 0.04, 0), 0.225, 0.22, 0.07, 8, Vector3.ZERO, 0.88)
		"chest":
			m.lift = 0.95
			m.paint = DARK
			_bone(m, Vector3(0, -0.02, 0), Vector3(0, 0.30, 0), 0.20, 0.27, 7)
			_bone(m, Vector3(0, 0.28, 0), Vector3(0, 0.54, 0.04), 0.28, 0.21, 7)
			m.paint = PLATE
			m.box(Vector3(0, 0.36, 0.17), Vector3(0.36, 0.30, 0.14), Vector3(-0.1, 0, 0), 0.04)
			m.stone(Vector3(-0.36, 0.49, 0.02), Vector3(0.17, 0.13, 0.17), 0.08, 3)
			m.box(Vector3(-0.38, 0.40, 0.02), Vector3(0.20, 0.10, 0.24), Vector3(0, 0, 0.3), 0.02)
			m.paint = CLOTH
			m.stone(Vector3(0.34, 0.47, 0.0), Vector3(0.16, 0.13, 0.17), 0.14, 6)
			m.cone(Vector3(0, 0.46, 0.02), 0.27, 0.13, 0.16, 8, Vector3(0.2, 0, 0), 0.9)
			m.paint = WOUND
			m.slab(PackedVector2Array([Vector2(-0.02, 0.10), Vector2(0.03, 0.14), Vector2(0.10, 0.50), Vector2(0.03, 0.42)]), 0.54)
		"head":  # a helm with one slit
			m.lift = 1.5
			m.paint = PLATE
			m.cone(Vector3(0, -0.02, 0.05), 0.135, 0.15, 0.32, 8)
			m.cone(Vector3(0, 0.30, 0.05), 0.15, 0.10, 0.05, 8)
			m.paint = VOID
			m.box(Vector3(0, 0.17, 0.19), Vector3(0.20, 0.028, 0.03))
			m.paint = IRON
			m.box(Vector3(0, 0.13, 0.195), Vector3(0.03, 0.30, 0.03))
			for i: int in 3:
				m.box(Vector3(0.06, 0.04 + i * 0.035, 0.187), Vector3(0.03, 0.012, 0.02))
		"thigh":
			m.lift = 0.8
			m.paint = DARK
			_bone(m, Vector3(0, 0.04, 0), Vector3(0, -THIGH, 0), 0.13, 0.095)
			if id.ends_with("_l"):
				m.paint = PLATE
				m.box(Vector3(0, -0.24, 0.07), Vector3(0.20, 0.34, 0.13), Vector3.ZERO, 0.04)
		"shin":
			m.lift = 0.45
			m.paint = PLATE
			_bone(m, Vector3(0, 0.02, 0), Vector3(0, -SHIN, 0), 0.10, 0.075)
			m.paint = EDGE
			m.stone(Vector3(0, 0.0, 0.06), Vector3(0.10, 0.11, 0.09), 0.1, 2)
		"foot":
			m.paint = IRON
			m.box(Vector3(0, 0.05, 0.05), Vector3(0.14, 0.09, 0.26), Vector3.ZERO, 0.02)
			m.cone(Vector3(0, 0.045, 0.16), 0.07, 0.0, 0.16, 4, Vector3(PI / 2, 0, 0))
		"upper":
			m.lift = 1.4
			m.paint = DARK if id.ends_with("_r") else CLOTH
			_bone(m, Vector3(0, 0.05, 0), Vector3(0, -UPPER, 0), 0.105, 0.085)
		"fore":
			m.lift = 1.1
			m.paint = PLATE
			_bone(m, Vector3(0, 0.03, 0), Vector3(0, -FORE, 0), 0.085, 0.065)
			m.paint = EDGE
			m.cone(Vector3(0, -FORE * 0.8, 0), 0.085, 0.095, 0.10, 6)
		"fist":
			m.lift = 1.0
			m.paint = IRON
			m.stone(Vector3(0, -0.05, 0.01), Vector3(0.07, 0.075, 0.08), 0.12, 2)
			for i: int in 4:
				m.box(Vector3((i - 1.5) * 0.034, -0.075, 0.06), Vector3(0.03, 0.08, 0.045), Vector3(0.3, 0, 0))
		"in_hand":
			_sword(m, 2)


func landed() -> void:
	_hits = minf(1.0, _hits + 0.45)


## Where sword `i` sits: hilts out like the rays of a black sun.
func _slot(i: int) -> Transform3D:
	var a := deg_to_rad(lerpf(-122.0, 122.0, float(i) / (TraitorSim.SWORDS - 1)))
	var out := Vector3(sin(a), cos(a), -0.30).normalized()
	var turn := _hang(Vector3.ZERO, -out, Vector3(0, 0, -1))
	return Transform3D(turn.basis, Vector3(0, 0.34, -0.25 - 0.012 * (i % 3)) + out * 0.66)


func _put(p: Dictionary, move: String, t: float, floor_y: float) -> void:
	_hits *= 0.82
	if _hits > 0.02:
		chest.basis = chest.basis * _turn(Vector3(16.0 * _hits, 0, 0))
		_parts["chest"].global_transform = chest
	var here := global_transform
	var right := _arm(-1.0, here * (p["hr"] as Vector3))
	var left := _arm(1.0, here * (p["hl"] as Vector3))
	var spare := sim.on_back() > 0
	var way := (here.basis * (p["way"] as Vector3)).normalized()
	var hand := right if p["armed_r"] >= 0.5 else left
	var blade := Transform3D(_hang(Vector3.ZERO, way, here.basis.x).basis, hand + way * 0.10)
	_parts["in_hand"].visible = spare and (p["armed_r"] >= 0.5 or p["armed_l"] >= 0.5)
	_parts["in_hand"].global_transform = blade
	var held: int = sim.blades.find_custom(func(b: TraitorSim.Blade) -> bool: return b.where == "back")
	for i: int in _swords.size():
		var b := sim.blades[i]
		var node := _swords[i]
		node.visible = not (b.where == "back" and i == held)
		match b.where:
			"back":
				node.global_transform = chest * _slot(i)
			"foe":
				var turn := Basis(Vector3.UP, atan2(b.foe.face.x, b.foe.face.y) + b.way) * Basis(Vector3.RIGHT, b.lean)
				node.global_transform = Transform3D(turn, b.foe.pos + Vector3.UP * b.at.y + turn.y * (0.62 if b.foe.kind != "bearer" else 0.95))
			"ground":
				node.global_transform = Transform3D(Basis(Vector3.UP, i * 1.9) * Basis(Vector3.RIGHT, 0.25 + 0.1 * (i % 3)), b.at + Vector3.UP * 0.62)
			"flying":  # hilt first, up and over, into its own place
				var k := clampf(float(b.t) / (TraitorSim.FLY + i % 4), 0.0, 1.0)
				var home := chest * _slot(i)
				var at := b.at.lerp(home.origin, k * k * (3.0 - 2.0 * k)) + Vector3.UP * sin(k * PI) * (0.9 + 0.22 * (i % 4)) + here.basis.x * sin(k * PI) * (i - 5) * 0.16
				var dir := (home.origin - b.at).normalized()
				var turn := _hang(Vector3.ZERO, -dir, Vector3.UP).basis.rotated(dir.cross(Vector3.UP).normalized(), 0.0)
				node.global_transform = Transform3D(turn.orthonormalized().slerp(home.basis.orthonormalized(), smoothstep(0.6, 1.0, k)), at)
	var roots := _ring(hips, 10, Vector3(0, -0.02, 0), 0.215, 0.19, 0.30) + _ring(chest, 6, Vector3(0, 0.44, 0), 0.34, 0.22, 0.5)
	_cloth.tick(roots, _shins(), floor_y, _wind(), _time <= 1)
	_cloth.draw(roots)
	if move.begins_with("stab") and t >= 3.0 and t <= 8.0:
		_stroke(blade * Vector3(0, -1.0, 0), here.basis.x * 0.05, blade * Vector3(0, -0.15, 0), 6)
