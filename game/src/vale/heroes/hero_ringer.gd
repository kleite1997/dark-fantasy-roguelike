class_name HeroRinger
extends HeroRig
## The Bell-ringer: a cracked bell for a head, a mantle of feathers with seven small bells on it, and a hammer made of a
## clapper that swings by itself. The seven bells on his back light one by one.

const BRONZE: Color = Color(0.30, 0.37, 0.335)
const BRONZE_LIT: Color = Color(0.42, 0.49, 0.43)
const FEATHER: Color = Color(0.40, 0.39, 0.43)
const COAT: Color = Color(0.27, 0.235, 0.25)
const WRAPS: Color = Color(0.58, 0.49, 0.42)
const ROPE: Color = Color(0.45, 0.35, 0.27)
const GOLD: Color = Color(1.0, 0.70, 0.22, 0.0)
const EMBER: Color = Color(1.0, 0.33, 0.08, 0.0)

const REST: Dictionary = {
	"hip": Vector3(0, 0.88, 0.0), "hipr": Vector3(6, 0, 0), "chestr": Vector3(16, 0, 0), "headr": Vector3(6, 0, 0),
	"fl": Vector3(0.30, 0, 0.20), "fr": Vector3(-0.30, 0, -0.16), "hr": Vector3(-0.10, 1.12, 0.36), "hl": Vector3(0.10, 1.06, 0.40), "dir": Vector3(0, -1, 0.1)}

const SEVENTH: Array = [
	{"t": 0.0, "all": true},
	{"t": 10.0, "hip": Vector3(0, 0.70, -0.06), "hipr": Vector3(14, -20, 0), "chestr": Vector3(30, -20, 0), "headr": Vector3(0, 20, 0), "dir": Vector3(-0.35, -0.55, -0.75), "hr": Vector3(-0.42, 0.90, -0.02), "hl": Vector3(-0.20, 0.96, 0.18)},
	{"t": 22.0, "hip": Vector3(0, 0.95, -0.04), "hipr": Vector3(-10, 0, 0), "chestr": Vector3(-26, 0, 0), "headr": Vector3(-16, 0, 0), "dir": Vector3(-0.05, 0.92, -0.40), "hr": Vector3(-0.08, 1.92, 0.02), "hl": Vector3(0.08, 1.84, 0.08),
		"fl": Vector3(0.30, 0.10, 0.42)},
	{"t": 28.0, "hip": Vector3(0, 0.97, -0.06), "chestr": Vector3(-32, 0, 0), "dir": Vector3(0, 0.80, -0.60), "hr": Vector3(-0.08, 1.90, -0.04), "hl": Vector3(0.08, 1.84, 0.02), "hipr": Vector3(-12, 0, 0), "headr": Vector3(-18, 0, 0)},
	{"t": 34.0, "hard": true, "hip": Vector3(0, 0.58, 0.28), "hipr": Vector3(34, 0, 0), "chestr": Vector3(48, 0, 0), "headr": Vector3(-30, 0, 0), "dir": Vector3(0, -0.30, 0.95), "hr": Vector3(-0.08, 0.72, 0.74), "hl": Vector3(0.08, 0.68, 0.84), "fl": Vector3(0.30, 0, 0.62)},
	{"t": 38.0, "hip": Vector3(0, 0.62, 0.26), "dir": Vector3(0, -0.24, 0.96), "chestr": Vector3(44, 0, 0)},
	{"t": 58.0, "hip": Vector3(0, 0.60, 0.24), "hipr": Vector3(30, 0, 0), "chestr": Vector3(46, 0, 0), "headr": Vector3(-10, 0, 0), "dir": Vector3(0, -0.28, 0.95), "hr": Vector3(-0.08, 0.72, 0.72), "hl": Vector3(0.08, 0.68, 0.82), "fl": Vector3(0.30, 0, 0.62)},
	{"t": 78.0, "dir": Vector3(0.9, -0.4, 0.1), "all": true}]

var sim: TollSim
var _small: Array[MeshInstance3D] = []
var _lit: Array[MeshInstance3D] = []
var _sway: float = 0.0
var _last: float = 0.0
var _nod: float = 0.0


func _build() -> void:
	rest = REST
	moves = {"seventh": Keyed.new(rest, SEVENTH)}
	_add_parts(BODY)
	_add_parts(["hammer"])
	for i: int in TollSim.LAST:
		for hot: bool in [false, true]:
			var m := LowPoly.new()
			m.lift = 1.2
			m.paint = GOLD if hot else BRONZE
			m.cone(Vector3(0, -0.15, 0), 0.075, 0.035, 0.13, 6).cone(Vector3(0, -0.02, 0), 0.035, 0.0, 0.03, 5)
			(_lit if hot else _small).append(_node(m.mesh()))
	for i: int in 9:
		var a := TAU * i / 9.0
		_cloth.add(5, 0.62 + 0.22 * (0.5 - 0.5 * cos(a)), 0.27, 0.05, COAT if i % 3 else FEATHER.darkened(0.3), Vector3(cos(a), 0, -sin(a)), 0.07)
	for i: int in 13:  # feathers, two rows
		var a := TAU * i / 13.0
		_cloth.add(3, 0.34 + 0.16 * (i % 2) + 0.18 * (0.5 - 0.5 * cos(a)), 0.22, 0.02, FEATHER if i % 2 else FEATHER.darkened(0.25), Vector3(cos(a), 0, -sin(a)), 0.22)
	_tones(Color(1.0, 0.96, 0.82), Color(0.90, 0.66, 0.28), Color(0.34, 0.22, 0.10))


static func bell(m: LowPoly, k: float) -> void:
	m.cone(Vector3(0, 0, 0) * k, 0.25 * k, 0.19 * k, 0.10 * k, 9)
	m.cone(Vector3(0, 0.10, 0) * k, 0.19 * k, 0.15 * k, 0.17 * k, 9)
	m.cone(Vector3(0, 0.27, 0) * k, 0.15 * k, 0.07 * k, 0.08 * k, 9)


func _shape(id: String, m: LowPoly) -> void:
	match id.trim_suffix("_l").trim_suffix("_r"):
		"hips":
			m.lift = 0.8
			m.paint = COAT
			m.cone(Vector3(0, -0.24, 0), 0.24, 0.19, 0.34, 7, Vector3.ZERO, 0.85)
			m.paint = ROPE
			for i: int in 3:
				m.cone(Vector3(0, 0.02 + i * 0.045, 0), 0.215, 0.21, 0.035, 8, Vector3(0, 0, 0.06 * (i - 1)), 0.88)
			m.box(Vector3(0.02, -0.18, 0.21), Vector3(0.22, 0.46, 0.03), Vector3(-0.1, 0, 0), 0.04)
		"chest":
			m.lift = 0.95
			m.paint = COAT
			_bone(m, Vector3(0, -0.02, 0), Vector3(0, 0.32, 0), 0.19, 0.24, 7)
			_bone(m, Vector3(0, 0.30, 0), Vector3(0, 0.55, 0.03), 0.25, 0.18, 7)
			m.paint = FEATHER
			m.stone(Vector3(0, 0.50, -0.02), Vector3(0.40, 0.17, 0.27), 0.16, 3)
			for i: int in 9:
				var a := TAU * i / 9.0
				m.cone(Vector3(sin(a) * 0.30, 0.52, cos(a) * 0.20), 0.09, 0.0, 0.24, 3, Vector3(cos(a) * 2.1, 0, -sin(a) * 2.1))
			m.paint = ROPE
			for i: int in 8:
				var k := i / 7.0
				m.box(Vector3(lerpf(-0.36, 0.36, k), 0.30 - sin(k * PI) * 0.16, -0.27), Vector3(0.11, 0.022, 0.022), Vector3(0, 0, cos(k * PI) * -0.5))
		"head":
			m.lift = 1.5
			m.at = Transform3D(Basis(Vector3.RIGHT, -0.08), Vector3(0, -0.06, 0.02))
			m.paint = BRONZE
			bell(m, 1.18)
			m.paint = BRONZE_LIT
			m.cone(Vector3(0, 0.115, 0), 0.232, 0.226, 0.025, 9).cone(Vector3(0, 0.30, 0), 0.185, 0.18, 0.02, 9).cone(Vector3(0, -0.012, 0), 0.305, 0.30, 0.03, 9)
			m.paint = IRON
			for x: float in [-0.05, 0.05]:
				m.box(Vector3(x, 0.45, 0), Vector3(0.025, 0.12, 0.03))
			m.box(Vector3(0, 0.51, 0), Vector3(0.125, 0.025, 0.03))
			m.paint = VOID
			m.slab(PackedVector2Array([Vector2(-0.09, -0.01), Vector2(0.08, -0.01), Vector2(0.05, 0.12), Vector2(0.07, 0.17), Vector2(0.0, 0.30), Vector2(-0.03, 0.16)]), 0.01)
			m.at = m.at * Transform3D(Basis(Vector3.RIGHT, -0.33), Vector3(0, 0.0, 0.302))
			m.slab(PackedVector2Array([Vector2(-0.09, -0.01), Vector2(0.08, -0.01), Vector2(0.05, 0.12), Vector2(0.07, 0.17), Vector2(0.0, 0.30), Vector2(-0.03, 0.16)]), 0.03)
			m.paint = EMBER
			m.box(Vector3(-0.035, 0.05, 0.02), Vector3(0.03, 0.03, 0.03)).box(Vector3(0.03, 0.05, 0.02), Vector3(0.03, 0.03, 0.03))
			m.at = Transform3D.IDENTITY
		"thigh":
			m.lift = 0.8
			m.paint = COAT
			_bone(m, Vector3(0, 0.04, 0), Vector3(0, -THIGH, 0), 0.115, 0.08)
		"shin":
			m.lift = 0.45
			m.paint = COAT.darkened(0.2)
			_bone(m, Vector3(0, 0.03, 0), Vector3(0, -SHIN, 0), 0.085, 0.065)
			m.paint = ROPE
			for i: int in 3:
				m.cone(Vector3(0, -0.16 - i * 0.11, 0), 0.092, 0.09, 0.04, 6, Vector3(0.12 * (1 if i % 2 else -1), 0, 0.1))
		"foot":
			m.paint = COAT.darkened(0.3)
			m.box(Vector3(0, 0.05, 0.07), Vector3(0.15, 0.10, 0.31), Vector3.ZERO, 0.03)
		"upper":
			m.lift = 1.4
			m.paint = FEATHER.darkened(0.3)
			_bone(m, Vector3(0, 0.06, 0), Vector3(0, -UPPER * 0.7, 0), 0.12, 0.09)
			m.paint = WRAPS
			_bone(m, Vector3(0, -UPPER * 0.5, 0), Vector3(0, -UPPER, 0), 0.065, 0.06)
		"fore":
			m.lift = 1.1
			m.paint = WRAPS
			_bone(m, Vector3(0, 0.03, 0), Vector3(0, -FORE, 0), 0.065, 0.05)
			for i: int in 4:
				m.cone(Vector3(0, -0.06 - i * 0.075, 0), 0.07 - i * 0.004, 0.068 - i * 0.004, 0.035, 6, Vector3(0.14, 0, 0.16 * (1 if i % 2 else -1)))
		"fist":
			m.lift = 1.0
			m.paint = WRAPS
			m.stone(Vector3(0, -0.05, 0.01), Vector3(0.06, 0.075, 0.07), 0.12, 2)
		"hammer":  # held at the origin, the head at the far end of -Y
			m.lift = 1.0
			m.paint = Color(0.33, 0.27, 0.24)
			_bone(m, Vector3(0, 0.38, 0), Vector3(0, -0.98, 0), 0.03, 0.035, 5)
			m.paint = IRON
			m.box(Vector3(0, -0.98, 0), Vector3(0.12, 0.16, 0.12))
			for i: int in 3:
				m.box(Vector3(0, -1.08 - i * 0.05, 0), Vector3(0.05 if i % 2 else 0.09, 0.06, 0.09 if i % 2 else 0.05))
			m.at = Transform3D(Basis.IDENTITY, Vector3(0, -1.62, 0))
			m.paint = IRON.darkened(0.15)
			bell(m, 1.15)
			m.paint = EDGE
			m.cone(Vector3(0, -0.015, 0), 0.30, 0.295, 0.035, 9)
			m.paint = IRON
			m.stone(Vector3(0, -0.10, 0), Vector3(0.12, 0.13, 0.12), 0.08, 4)
			m.at = Transform3D.IDENTITY


func _put(p: Dictionary, move: String, t: float, floor_y: float) -> void:
	var here := global_transform
	var x := sim.across()
	var out := sqrt(maxf(0.0, 1.0 - x * x))
	var dir: Vector3
	var hr: Vector3 = p["hr"]
	var hl: Vector3 = p["hl"]
	var striking := sim.action == "attack"
	if move == "seventh":
		dir = p["dir"]
		var start := Vector3(sim.from_side * 0.95, -0.25, 0.10)
		dir = start.lerp(dir, smoothstep(0.0, 8.0, t)).normalized()
	else:  # hanging it goes under him, struck it goes out in front, always through the same two ends
		dir = Vector3(x * 0.98, -0.20 - 0.80 * out, 0.16) if not striking else Vector3(x * 0.98, -0.20 + 0.16 * out, 0.10 + 1.0 * out)
		dir = dir.normalized()
		var wide := 0.30 if striking else 0.12
		hr += Vector3(x * wide, 0.05 * absf(x), 0.16 * out if striking else 0.0) + dir * 0.02
		hl = hr + dir * 0.30 + Vector3(0, 0.02, 0)
	var right := _arm(-1.0, here * hr)
	var left := _arm(1.0, here * hl)
	var way := (here.basis * dir).normalized()
	if left.distance_to(right) > 0.12 and move != "seventh":
		way = (left - right).normalized().slerp(way, 0.7)
	var hammer := Transform3D(_hang(Vector3.ZERO, way, here.basis.z if absf(way.dot(here.basis.z)) < 0.9 else Vector3.UP).basis, right)
	hammer.origin.y = maxf(hammer.origin.y, floor_y + 0.10 - minf(0.0, way.y * 1.78))
	_parts["hammer"].global_transform = hammer
	_nod *= 0.86
	for i: int in TollSim.LAST:
		var k := i / 6.0
		var hook := chest * Vector3(lerpf(-0.36, 0.36, k), 0.29 - sin(k * PI) * 0.16, -0.30)
		var swing := Transform3D(here.basis * Basis(Vector3.BACK, -0.35 * x + 0.8 * _nod * sin(_time * 0.9 + i)), hook)
		_small[i].global_transform = Transform3D(swing.basis * 1.25, swing.origin)
		_lit[i].global_transform = _small[i].global_transform
		_lit[i].visible = i < sim.tolls
		_small[i].visible = i >= sim.tolls
	var roots := _ring(hips, 9, Vector3(0, -0.02, 0), 0.215, 0.19, 0.30) + _ring(chest, 13, Vector3(0, 0.46, 0), 0.38, 0.25, 0.75)
	_cloth.tick(roots, _shins(), floor_y, _wind(), _time <= 1)
	_cloth.draw(roots)
	if striking and t >= sim.action_hit - 5 and t <= sim.action_hit + 5 or move == "seventh" and t >= 27.0 and t <= 35.0:
		_stroke(hammer * Vector3(0, -1.72, 0), Vector3.UP * 0.22 if striking else here.basis.x * 0.22, hammer * Vector3(0, -1.0, 0), 8)


## His whole body follows the hammer: weight on the side it hangs, hips first.
func _idle(p: Dictionary) -> void:
	var x := sim.across()
	var strike := 1.0 if sim.action == "attack" else 0.0
	_sway = lerpf(_sway, x, 0.35 + 0.4 * strike)
	p["hip"] += Vector3(-0.07 * _sway, -0.05 * strike - 0.03 * absf(_sway), 0.12 * strike)
	p["hipr"] += Vector3(8 * strike, lerpf(10.0, 26.0, strike) * _sway, 4.0 * _sway)
	p["chestr"] += Vector3(10 * strike, lerpf(12.0, 44.0, strike) * _sway, 6.0 * _sway)
	p["headr"] += Vector3(0, -lerpf(16.0, 52.0, strike) * _sway, 8.0 * (_sway - _last) * 6.0)
	_last = lerpf(_last, _sway, 0.2)
	if strike > 0.0:
		p["fl"] = Vector3(0.32, 0, 0.42 if sim.from_side < 0.0 else 0.02)
		p["fr"] = Vector3(-0.32, 0, 0.42 if sim.from_side > 0.0 else 0.02)


func rung() -> void:
	_nod = 1.0
