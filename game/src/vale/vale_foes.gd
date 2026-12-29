class_name ValeFoes
extends RefCounted
## The dead of the Vale: black shapes with one point of fire in them. Stand-ins until their real design. All face +Z.

const SOOT: Color = Color(0.17, 0.155, 0.17)
const SHROUD: Color = Color(0.27, 0.25, 0.265)
const SKIN: Color = Color(0.36, 0.33, 0.33)
const BONE: Color = Color(0.66, 0.60, 0.50)
const IRON: Color = Color(0.25, 0.25, 0.28)
const EDGE: Color = Color(0.56, 0.56, 0.58)
const BLOOD: Color = Color(0.38, 0.09, 0.09)
const RUST: Color = Color(0.36, 0.215, 0.15)
const WOOD: Color = Color(0.24, 0.165, 0.12)
const CANDLES: int = 7
const EMBER: Color = Color(1.0, 0.33, 0.08, 0.0)
const TONES: Dictionary = {"husk": [SHROUD, SKIN, BLOOD], "cur": [BONE, BLOOD, SOOT], "bearer": [IRON, SHROUD, BLOOD], "lid": [RUST, SHROUD, BLOOD], "mourner": [SHROUD, BONE, BLOOD], "warden": [IRON, RUST, BLOOD], "sexton": [SOOT, BONE, BLOOD]}


static func build(kind: String) -> ArrayMesh:
	var m := LowPoly.new()
	match kind:
		"husk":
			_husk(m)
		"cur":
			_cur(m)
		"bearer":
			_bearer(m)
		"lid":
			_lid(m)
		"mourner":
			_mourner(m)
		"warden":
			_warden(m)
		"sexton":
			_sexton(m)
	return m.mesh()


## A tapering part from one joint to the next.
static func _bone(m: LowPoly, a: Vector3, b: Vector3, r0: float, r1: float, sides: int = 5) -> void:
	var up := (b - a).normalized()
	var side := up.cross(Vector3.RIGHT if absf(up.x) < 0.8 else Vector3.FORWARD).normalized()
	var keep := m.at
	m.at = keep * Transform3D(Basis(side, up, side.cross(up)), a)
	m.cone(Vector3.ZERO, r0, r1, a.distance_to(b), sides)
	m.at = keep


## Long fingers ending in points.
static func _claws(m: LowPoly, at: Vector3, way: Vector3, long: float, thick: float) -> void:
	for i: int in 4:
		var spread := Vector3((i - 1.5) * 0.28, -0.12 * (i % 2), 0)
		var knuckle := at + (way + spread).normalized() * long * 0.5
		_bone(m, at, knuckle, thick, thick * 0.8, 3)
		_bone(m, knuckle, knuckle + (way + spread * 0.4 + Vector3.DOWN * 0.7).normalized() * long * 0.6, thick * 0.8, 0.0, 3)


## Strips of rotten cloth hanging in a ring.
static func _rags(m: LowPoly, at: Vector3, r: float, long: float, count: int, squash: float = 0.8) -> void:
	for i: int in count:
		var a := TAU * i / count
		var fall := long * (0.6 + 0.4 * absf(sin(i * 2.4)))
		var from := at + Vector3(sin(a) * r, 0, cos(a) * r * squash)
		var wide := r * 2.4 / count
		m.box(from + Vector3(sin(a) * 0.06, -fall * 0.5, cos(a) * 0.06), Vector3(wide * 1.25, fall, 0.05), Vector3(-0.08, a, 0.06 * sin(i * 1.7)), 0.05)
		m.cone(from + Vector3(sin(a) * 0.10, -fall * 0.96, cos(a) * 0.10), wide * 0.5, 0.0, -wide * 1.7, 3, Vector3(0, a, 0))


## Buried in a sack, tied at the neck: no face, a tear with fire behind it, and arms that grew in the ground.
static func _husk(m: LowPoly) -> void:
	m.paint = SKIN
	for x: float in [-0.15, 0.15]:
		m.limb(0.7 if x < 0.0 else -0.7, 0.82)
		_bone(m, Vector3(x, 0.84, 0), Vector3(x * 1.2, 0.44, 0.13), 0.09, 0.065)
		_bone(m, Vector3(x * 1.2, 0.46, 0.13), Vector3(x * 1.1, 0.0, -0.02), 0.07, 0.045)
		m.box(Vector3(x * 1.1, 0.04, 0.08), Vector3(0.11, 0.08, 0.28))
	m.limb(0.05, 0.7)
	_bone(m, Vector3(0, 0.78, -0.02), Vector3(0, 1.42, 0.16), 0.15, 0.25, 6)
	m.paint = BONE
	for i: int in 3:  # ribs through the shroud
		m.box(Vector3(0, 1.08 + i * 0.12, 0.24 + i * 0.035), Vector3(0.34 + i * 0.03, 0.035, 0.12), Vector3(0.2, 0, 0.05 * (i - 1)))
	m.paint = SOOT
	_rags(m, Vector3(0, 0.98, 0.02), 0.25, 0.62, 7)
	m.paint = SHROUD
	m.cone(Vector3(0, 1.28, 0.10), 0.36, 0.15, 0.34, 7, Vector3(0.3, 0, 0), 0.8)
	_rags(m, Vector3(0, 1.36, 0.10), 0.33, 0.34, 6)
	m.stone(Vector3(0, 1.66, 0.31), Vector3(0.18, 0.25, 0.21), 0.14, 4)
	m.cone(Vector3(0, 1.84, 0.27), 0.10, 0.0, 0.26, 4, Vector3(-0.9, 0.3, 0))
	m.paint = RUST
	m.cone(Vector3(0, 1.43, 0.24), 0.15, 0.15, 0.06, 7, Vector3(0.3, 0, 0))
	m.paint = EMBER  # the tear
	m.box(Vector3(0.055, 1.71, 0.49), Vector3(0.045, 0.13, 0.05), Vector3(0, 0, 0.35)).box(Vector3(-0.07, 1.69, 0.48), Vector3(0.035, 0.07, 0.05), Vector3(0, 0, -0.3))
	for x: float in [-1.0, 1.0]:
		m.paint = SKIN
		m.limb(-0.3 * x, 1.4, 0.8)
		var elbow := Vector3(x * 0.46, 1.10, 0.28)
		var hand := Vector3(x * 0.36, 0.82, 0.74)
		_bone(m, Vector3(x * 0.27, 1.42, 0.14), elbow, 0.075, 0.055)
		_bone(m, elbow, hand, 0.06, 0.045)
		m.paint = BONE
		_claws(m, hand, Vector3(-x * 0.15, 0.0, 1.0), 0.32, 0.028)


## A hound worn down to spine and jaw, coals where its belly was.
static func _cur(m: LowPoly) -> void:
	for i: int in 4:
		var x := -0.17 if i % 2 == 0 else 0.17
		var z := 0.40 if i < 2 else -0.46
		var back := -0.16 if i < 2 else 0.18
		m.paint = SOOT
		m.limb(0.9 if i in [0, 3] else -0.9, 0.78)
		_bone(m, Vector3(x, 0.84, z), Vector3(x * 1.35, 0.44, z + back), 0.10, 0.05)
		_bone(m, Vector3(x * 1.35, 0.46, z + back), Vector3(x * 1.2, 0.05, z - back * 0.3), 0.05, 0.03)
		m.paint = BONE
		_bone(m, Vector3(x * 1.2, 0.08, z - back * 0.3), Vector3(x * 1.2, 0.0, z + 0.16), 0.055, 0.0, 3)
	m.limb(0.08, 0.7)
	m.paint = SOOT
	_bone(m, Vector3(0, 0.88, -0.55), Vector3(0, 0.98, 0.1), 0.10, 0.12)
	_bone(m, Vector3(0, 0.98, 0.1), Vector3(0, 0.92, 0.55), 0.17, 0.13)
	m.paint = BONE
	for i: int in 5:
		var z := -0.22 + i * 0.16
		var wide := 0.17 + 0.035 * i
		for x: float in [-1.0, 1.0]:
			_bone(m, Vector3(0, 0.97, z), Vector3(x * wide, 0.78, z + 0.03), 0.03, 0.026, 3)
			_bone(m, Vector3(x * wide, 0.78, z + 0.03), Vector3(x * wide * 0.45, 0.56, z + 0.07), 0.026, 0.0, 3)
		_bone(m, Vector3(0, 0.98, z - 0.2), Vector3(0, 1.22 + 0.05 * i, z - 0.32), 0.045, 0.0, 3)
	m.paint = Color(0.9, 0.24, 0.06, 0.0)
	m.stone(Vector3(0, 0.76, 0.12), Vector3(0.085, 0.075, 0.19), 0.3, 2)
	m.paint = SOOT
	_bone(m, Vector3(0, 0.95, 0.5), Vector3(0, 1.08, 0.72), 0.12, 0.10)
	m.paint = BONE  # skull, long as a horse's, and a jaw that hangs
	_bone(m, Vector3(0, 1.12, 0.64), Vector3(0, 0.98, 1.28), 0.14, 0.05)
	_bone(m, Vector3(0, 0.98, 0.68), Vector3(0, 0.74, 1.14), 0.08, 0.03)
	for i: int in 4:
		for x: float in [-1.0, 1.0]:
			_bone(m, Vector3(x * (0.085 - i * 0.012), 1.02 - i * 0.012, 0.86 + i * 0.11), Vector3(x * 0.07, 0.90 - i * 0.012, 0.87 + i * 0.11), 0.018, 0.0, 3)
	for x: float in [-1.0, 1.0]:
		_bone(m, Vector3(x * 0.09, 1.18, 0.68), Vector3(x * 0.2, 1.42, 0.46), 0.045, 0.0, 3)
	m.paint = EMBER
	for x: float in [-0.09, 0.09]:
		m.box(Vector3(x, 1.13, 0.83), Vector3(0.05, 0.05, 0.07))
	m.limb(0.5, 0.88)
	m.paint = SOOT
	_bone(m, Vector3(0, 0.88, -0.55), Vector3(0, 0.62, -0.95), 0.05, 0.03, 3)
	_bone(m, Vector3(0, 0.62, -0.95), Vector3(0, 0.72, -1.3), 0.03, 0.0, 3)


## Chained to his own gravestone, candles still burning on it; where the face was there is only a furnace mouth.
static func _bearer(m: LowPoly) -> void:
	for x: float in [-0.34, 0.34]:
		m.paint = SOOT
		m.limb(0.45 if x < 0.0 else -0.45, 0.85)
		_bone(m, Vector3(x, 0.95, -0.05), Vector3(x * 1.25, 0.5, 0.16), 0.25, 0.2, 6)
		_bone(m, Vector3(x * 1.25, 0.52, 0.16), Vector3(x * 1.2, 0.0, 0.02), 0.2, 0.17, 6)
		m.paint = RUST
		m.cone(Vector3(x * 1.2, 0.16, 0.03), 0.23, 0.22, 0.11, 6)
	m.limb(0.04, 0.8)
	m.paint = SHROUD
	_bone(m, Vector3(0, 0.75, -0.05), Vector3(0, 1.55, 0.28), 0.52, 0.66, 7)
	m.stone(Vector3(0, 1.62, 0.22), Vector3(0.74, 0.34, 0.5), 0.2, 3)
	m.paint = SOOT
	_rags(m, Vector3(0, 0.98, 0.0), 0.55, 0.62, 9)
	m.paint = BLOOD
	m.box(Vector3(0.05, 0.86, 0.54), Vector3(0.4, 0.75, 0.05), Vector3(-0.12, 0, 0.05), 0.05)
	m.paint = SKIN  # the head hangs low, before the chest
	m.stone(Vector3(0, 1.50, 0.74), Vector3(0.23, 0.28, 0.23), 0.16, 7)
	m.paint = BONE
	m.box(Vector3(0, 1.29, 0.88), Vector3(0.24, 0.09, 0.16), Vector3(0.2, 0, 0))
	for i: int in 5:
		_bone(m, Vector3(-0.1 + i * 0.05, 1.33, 0.95), Vector3(-0.1 + i * 0.05, 1.41, 0.95), 0.018, 0.0, 3)
	m.paint = EMBER
	m.box(Vector3(0, 1.45, 0.93), Vector3(0.17, 0.10, 0.09)).box(Vector3(-0.09, 1.60, 0.92), Vector3(0.05, 0.04, 0.05)).box(Vector3(0.09, 1.60, 0.92), Vector3(0.05, 0.04, 0.05))
	m.at = Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 0.95, -0.48))
	m.paint = Color(0.33, 0.33, 0.37)
	m.slab(PackedVector2Array([Vector2(-0.78, 0), Vector2(0.7, 0.1), Vector2(0.78, 1.45), Vector2(0.52, 1.86), Vector2(0.12, 2.12), Vector2(0.02, 1.90), Vector2(-0.36, 2.02), Vector2(-0.78, 1.5)]), 0.32)
	m.paint = Color(0.20, 0.20, 0.23)
	m.box(Vector3(0, 1.2, -0.18), Vector3(0.12, 0.9, 0.05)).box(Vector3(0, 1.4, -0.18), Vector3(0.5, 0.12, 0.05))
	for i: int in 4:
		var top := Vector3(-0.55 + i * 0.36, 1.78 + 0.13 * (1 - absi(i - 2)), 0.02)
		m.paint = BONE
		m.cone(top, 0.055, 0.045, 0.16 + 0.05 * (i % 2), 5)
		m.paint = EMBER
		m.cone(top + Vector3.UP * (0.17 + 0.05 * (i % 2)), 0.035, 0.0, 0.12, 3)
	m.at = Transform3D.IDENTITY
	m.paint = RUST
	for s: float in [-1.0, 1.0]:  # chains across him
		for i: int in 6:
			var k := i / 5.0
			m.box(Vector3(s * lerpf(0.66, -0.36, k), lerpf(1.80, 1.02, k), 0.42 + sin(k * PI) * 0.26), Vector3(0.13, 0.07 if i % 2 == 0 else 0.13, 0.07), Vector3(0, 0, s * 0.65))
	for x: float in [-1.0, 1.0]:
		m.paint = SHROUD
		m.limb(-0.35 * x, 1.6, 1.2)
		var elbow := Vector3(x * 0.98, 1.05, 0.25)
		var fist := Vector3(x * 0.86, 0.48, 0.62)
		_bone(m, Vector3(x * 0.66, 1.62, 0.15), elbow, 0.24, 0.19, 6)
		_bone(m, elbow, fist, 0.2, 0.17, 6)
		m.paint = SKIN
		m.stone(fist, Vector3(0.21, 0.2, 0.22), 0.25, 5)
		_claws(m, fist + Vector3(0, -0.02, 0.1), Vector3(0, -0.5, 0.8), 0.3, 0.05)


## He got out of his coffin and took its lid with him. All there is to see of him over it is a cracked skull and one coal.
static func _lid(m: LowPoly) -> void:
	for x: float in [-0.2, 0.2]:
		m.paint = SKIN
		m.limb(0.55 if x < 0.0 else -0.55, 0.8)
		_bone(m, Vector3(x, 0.84, -0.06), Vector3(x * 1.35, 0.44, 0.16), 0.13, 0.09)
		_bone(m, Vector3(x * 1.35, 0.46, 0.16), Vector3(x * 1.25, 0.0, -0.04), 0.09, 0.07)
		m.paint = RUST
		m.cone(Vector3(x * 1.25, 0.10, -0.03), 0.12, 0.11, 0.09, 6)
	m.limb(0.04, 0.75)   # bent under it: his back over his knees, his head low between his shoulders
	m.paint = SOOT
	_bone(m, Vector3(0, 0.76, -0.14), Vector3(0, 1.36, 0.12), 0.24, 0.35, 7)
	_rags(m, Vector3(0, 1.0, -0.08), 0.33, 0.6, 7)
	m.paint = SHROUD
	m.stone(Vector3(0, 1.40, 0.08), Vector3(0.44, 0.18, 0.30), 0.18, 5)
	m.paint = BONE
	m.stone(Vector3(0.05, 1.62, 0.29), Vector3(0.17, 0.20, 0.19), 0.12, 9)
	m.box(Vector3(0.05, 1.49, 0.40), Vector3(0.17, 0.07, 0.12), Vector3(0.15, 0, 0))
	m.paint = EMBER
	m.box(Vector3(0.115, 1.63, 0.46), Vector3(0.055, 0.05, 0.05))
	m.paint = SKIN   # the arm that holds it; the rest of that arm goes with the lid (FoeRig)
	m.limb(0.0, 0.0)
	_bone(m, Vector3(-0.34, 1.34, 0.06), Vector3(-0.46, 1.06, 0.26), 0.10, 0.08)
	m.at = Transform3D.IDENTITY
	m.paint = SKIN   # and the one with the hook
	m.limb(-0.35, 1.36, 1.5)
	_bone(m, Vector3(0.34, 1.38, 0.06), Vector3(0.58, 1.10, 0.0), 0.10, 0.08)
	_bone(m, Vector3(0.58, 1.12, 0.0), Vector3(0.60, 0.98, 0.42), 0.08, 0.06)
	m.paint = RUST
	_bone(m, Vector3(0.60, 0.98, 0.30), Vector3(0.62, 1.36, 0.92), 0.032, 0.03, 4)
	m.paint = EDGE
	_bone(m, Vector3(0.62, 1.34, 0.90), Vector3(0.62, 1.44, 1.14), 0.045, 0.04, 4)
	_bone(m, Vector3(0.62, 1.44, 1.12), Vector3(0.62, 1.12, 1.30), 0.045, 0.0, 4)


## The lid by itself, its foot at 0, its boards towards +Z. `wear`: 0 whole, 1 split and notched, 2 what is left of it.
static func board(wear: int) -> ArrayMesh:
	var m := LowPoly.new()
	m.high = 0.25
	m.paint = WOOD
	var edge: PackedVector2Array = [
		PackedVector2Array([Vector2(-0.26, 0.0), Vector2(0.26, 0.0), Vector2(0.47, 1.02), Vector2(0.27, 1.45), Vector2(-0.12, 1.45), Vector2(-0.20, 1.34), Vector2(-0.28, 1.42), Vector2(-0.47, 1.02)]),
		PackedVector2Array([Vector2(-0.26, 0.0), Vector2(0.10, 0.0), Vector2(0.16, 0.14), Vector2(0.26, 0.10), Vector2(0.40, 0.72), Vector2(0.30, 0.80), Vector2(0.45, 0.94), Vector2(0.34, 1.28), Vector2(0.16, 1.16), Vector2(0.10, 1.42), Vector2(-0.12, 1.45), Vector2(-0.20, 1.22), Vector2(-0.30, 1.36), Vector2(-0.47, 1.02)]),
		PackedVector2Array([Vector2(-0.22, 0.06), Vector2(-0.06, 0.0), Vector2(0.02, 0.20), Vector2(0.14, 0.12), Vector2(0.20, 0.52), Vector2(0.10, 0.64), Vector2(0.28, 0.86), Vector2(0.18, 1.06), Vector2(0.04, 0.98), Vector2(-0.06, 1.24), Vector2(-0.18, 1.04), Vector2(-0.30, 1.16), Vector2(-0.45, 0.98), Vector2(-0.34, 0.70), Vector2(-0.38, 0.52)])][wear]
	m.slab(edge, 0.12)
	m.paint = Color(0.165, 0.115, 0.09)
	for x: float in [[-0.17, 0.02, 0.2], [-0.17, 0.02], [-0.17]][wear]:   # its boards
		m.box(Vector3(x, 0.66, 0.065), Vector3(0.022, [1.22, 1.02, 0.80][wear], 0.02))
	m.paint = IRON
	m.box(Vector3(-0.06 if wear == 2 else 0.0, 0.36, 0.08), Vector3([0.66, 0.60, 0.38][wear], 0.08, 0.04), Vector3(0, 0, [0.0, -0.05, -0.16][wear]))
	m.box(Vector3(0.0 if wear == 0 else -0.12 if wear == 1 else -0.20, 1.02, 0.08), Vector3([0.92, 0.66, 0.44][wear], 0.09, 0.04), Vector3(0, 0, [0.0, 0.04, 0.22][wear]))
	m.box(Vector3(0, 0.62, -0.07), Vector3(0.10, 0.50, 0.03)).box(Vector3(0.02, 0.86, -0.085), Vector3(0.30, 0.05, 0.05))   # what he holds it by
	m.paint = BONE   # a cross somebody nailed on it upside down
	m.box(Vector3(-0.02 * wear, 0.70, 0.10), Vector3(0.065, 0.62 if wear < 2 else 0.40, 0.035), Vector3(0, 0, 0.09 * wear))
	if wear < 2:
		m.box(Vector3(0.0 if wear == 0 else -0.05, 0.54, 0.10), Vector3(0.30 if wear == 0 else 0.18, 0.065, 0.035), Vector3(0, 0, 0.09 * wear))
	m.paint = EDGE
	for i: int in [4, 3, 1][wear]:
		var at := Vector3(-0.36 if i % 2 == 0 else 0.36, 1.03 if i < 2 else 0.36, 0.10)
		m.cone(at if i < 2 else at * Vector3(0.78, 1, 1), 0.03, 0.0, 0.07, 4, Vector3(PI / 2, 0, 0))
	if wear > 0:   # where it has split the wood is new
		m.paint = Color(0.46, 0.33, 0.22)
		for i: int in 4 + wear * 2:
			var from: Vector2 = edge[(3 + i * 2) % edge.size()]
			_bone(m, Vector3(from.x * 0.92, from.y * 0.97, 0.0), Vector3(from.x * 1.04, from.y + 0.07, 0.03 * (1 - 2 * (i % 2))), 0.028, 0.0, 3)
		m.box(Vector3(0.09, 0.84, 0.066), Vector3(0.020, 0.52, 0.012), Vector3(0, 0, -0.22))
	return m.mesh()


## Along +Y, 0.40 long, the hand at its end.
static func forearm() -> ArrayMesh:
	var m := LowPoly.new()
	m.high = 1.0
	m.paint = SKIN
	_bone(m, Vector3.ZERO, Vector3(0, 0.40, 0), 0.08, 0.06)
	m.stone(Vector3(0, 0.40, 0), Vector3(0.075, 0.08, 0.075), 0.2, 5)
	m.paint = RUST
	m.cone(Vector3(0, 0.27, 0), 0.078, 0.074, 0.05, 6)
	return m.mesh()


## Who was paid to weep over them. Too tall, her face a shroud with candles set round it, and nails from the coffins in her sleeve.
static func _mourner(m: LowPoly) -> void:
	m.limb(0.12, 1.0)
	m.paint = SOOT   # no feet: a gown that drags
	_bone(m, Vector3(0, 0.0, -0.05), Vector3(0, 1.25, 0.0), 0.36, 0.17, 8)
	_rags(m, Vector3(0, 0.62, -0.02), 0.30, 0.62, 9, 0.9)
	m.paint = SHROUD
	_bone(m, Vector3(0, 1.2, 0.0), Vector3(0, 1.72, 0.08), 0.17, 0.25, 7)
	_rags(m, Vector3(0, 1.66, 0.06), 0.25, 0.85, 7)
	for i: int in 3:   # a train behind her
		m.box(Vector3((i - 1) * 0.17, 0.10, -0.48 - 0.12 * (i % 2)), Vector3(0.18, 0.04, 0.62), Vector3(0.12, 0.10 * (i - 1), 0), 0.05)
	m.paint = SKIN
	_bone(m, Vector3(0, 1.70, 0.08), Vector3(0, 1.92, 0.17), 0.07, 0.06, 5)
	m.paint = SHROUD   # drawn up to her chin
	_bone(m, Vector3(0, 1.66, 0.07), Vector3(0, 1.90, 0.15), 0.26, 0.11, 7)


## A candle of her crown: [its foot, the end of its wick], from the neck.
static func candle(i: int) -> Array[Vector3]:
	var a := -1.9 + i * 0.633
	var at := Vector3(sin(a) * 0.21, 0.30 + 0.05 * (i % 2), 0.01 - cos(a) * 0.16)
	return [at, at + Vector3.UP * (0.17 + 0.05 * ((i * 3) % 4))]


## Her head by itself, the neck at 0. The flames are drawn apart: they can go out.
static func crown() -> ArrayMesh:
	var m := LowPoly.new()
	m.high = 1.9
	m.paint = BONE
	m.stone(Vector3(0, 0.12, 0.06), Vector3(0.15, 0.22, 0.16), 0.06, 11)
	m.paint = SHROUD   # the veil, open where the mouth is
	m.cone(Vector3(0, 0.02, 0.02), 0.23, 0.14, 0.36, 7)
	for i: int in 5:   # and falling behind her
		var x := (i - 2) * 0.085
		m.box(Vector3(x, -0.12 - 0.05 * (i % 2), -0.17 + absf(x) * 0.35), Vector3(0.10, 0.52, 0.03), Vector3(0.14, 0, x * 0.8), 0.04)
	m.paint = EMBER
	m.box(Vector3(0, 0.07, 0.235), Vector3(0.05, 0.15, 0.04))
	m.paint = RUST
	m.cone(Vector3(0, 0.29, 0.01), 0.19, 0.20, 0.035, 9)
	for i: int in CANDLES:
		var c := candle(i)
		m.paint = BONE
		m.cone(c[0], 0.03, 0.024, c[0].distance_to(c[1]) - 0.02, 5)
		m.cone(c[0] + Vector3(0.022, 0.02, 0.012), 0.012, 0.0, -0.10 - 0.03 * (i % 3), 3)   # what has run down
		m.paint = SOOT
		m.cone(c[1] + Vector3.DOWN * 0.03, 0.005, 0.004, 0.03, 3)
	return m.mesh()


## Along +Y, as long as FoeRig.UPPER.
static func upper_arm() -> ArrayMesh:
	var m := LowPoly.new()
	m.high = 1.3
	m.paint = SOOT
	_bone(m, Vector3(0, -0.02, 0), Vector3(0, 0.46, 0), 0.09, 0.095)
	return m.mesh()


## Along +Y, as long as FoeRig.FORE to the palm: the mouth of the sleeve, and fingers.
static func sleeve_arm() -> ArrayMesh:
	var m := LowPoly.new()
	m.high = 1.2
	m.paint = SOOT
	_bone(m, Vector3(0, -0.03, 0), Vector3(0, 0.36, 0), 0.095, 0.15, 7)
	m.paint = SKIN
	_bone(m, Vector3(0, 0.30, 0), Vector3(0, 0.44, 0), 0.034, 0.028, 4)
	m.paint = BONE
	m.at = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0, 0.43, 0))
	_claws(m, Vector3.ZERO, Vector3(0, 0.0, 1.0), 0.24, 0.02)
	m.at = Transform3D.IDENTITY
	return m.mesh()


## What hangs from the sleeve, along +Y from the wrist: FoeRig turns it to where it falls.
static func sleeve_cloth() -> ArrayMesh:
	var m := LowPoly.new()
	m.high = 0.8
	m.paint = SOOT
	for i: int in 4:
		var x := (i - 1.5) * 0.065
		var long := 0.62 + 0.10 * (i % 2)
		m.box(Vector3(x, long * 0.5 - 0.06, 0.03 * (i % 2)), Vector3(0.085, long, 0.04), Vector3(0, 0.3 * (i - 1.5), 0.05 * (i - 1.5)), 0.03)
		m.cone(Vector3(x * 1.1, long - 0.08, 0.03 * (i % 2)), 0.05, 0.0, 0.16, 3)
	return m.mesh()


## The nail she throws: long, square, its head still hot. `flies`: with the glow it draws after it.
static func nail(flies: bool = true) -> ArrayMesh:
	var m := LowPoly.new()
	m.paint = EDGE
	_bone(m, Vector3(0, 0, 0.05), Vector3(0, 0, 0.42), 0.045, 0.0, 4)
	m.paint = EMBER   # held in her candles until it glows, and it draws that glow after it: seen end on, it is this that he sees coming
	m.stone(Vector3(0, 0, -0.02), Vector3(0.09, 0.09, 0.1), 0.1, 3)
	for a: float in [0.0, PI / 2.0]:
		m.box(Vector3.ZERO, Vector3(0.24, 0.028, 0.028), Vector3(0, 0, a), 0.0)
	if flies:
		_bone(m, Vector3(0, 0, -0.08), Vector3(0, 0, -1.0), 0.055, 0.0, 4)
	return m.mesh()


## A knight too long for a man, his helm nailed shut and crowned with the nails.
static func _warden(m: LowPoly) -> void:
	for x: float in [-0.25, 0.25]:
		m.paint = IRON
		m.limb(0.5 if x < 0.0 else -0.5, 1.4)
		_bone(m, Vector3(x, 1.45, 0), Vector3(x * 1.2, 0.78, 0.12), 0.18, 0.13, 6)
		_bone(m, Vector3(x * 1.2, 0.80, 0.10), Vector3(x * 1.2, 0.05, 0), 0.16, 0.10, 6)
		m.box(Vector3(x * 1.2, 0.07, 0.1), Vector3(0.2, 0.13, 0.46), Vector3.ZERO, 0.03)
		m.paint = EDGE
		_bone(m, Vector3(x * 1.2, 0.78, 0.2), Vector3(x * 1.25, 1.02, 0.42), 0.11, 0.0, 4)
	m.limb(0.04, 1.2)
	m.paint = IRON
	_bone(m, Vector3(0, 1.3, 0), Vector3(0, 1.75, 0.02), 0.27, 0.22, 7)
	_bone(m, Vector3(0, 1.7, 0.02), Vector3(0, 2.4, 0.08), 0.26, 0.5, 7)
	m.paint = BLOOD
	m.box(Vector3(0, 1.0, 0.31), Vector3(0.34, 1.05, 0.05), Vector3(-0.08, 0, 0.03), 0.05)
	m.paint = SOOT
	_rags(m, Vector3(0, 1.45, 0), 0.34, 0.85, 8)
	for i: int in 6:  # what is left of the cloak
		var x := (i - 2.5) * 0.2
		var long := 1.75 - 0.22 * absf(sin(i * 2.1)) * 2.0
		m.box(Vector3(x * 1.15, 2.42 - long * 0.5, -0.42 - 0.06 * (i % 2)), Vector3(0.24, long, 0.05), Vector3(0.12, 0, x * 0.13), 0.06)
		m.cone(Vector3(x * 1.3, 2.46 - long, -0.54), 0.12, 0.0, -0.4, 3)
	m.paint = RUST
	for i: int in 3:
		m.box(Vector3(0, 1.95 + i * 0.16, 0.40 + i * 0.05), Vector3(0.42 + i * 0.12, 0.05, 0.07), Vector3(0.1, 0, 0))
	for x: float in [-1.0, 1.0]:  # shoulders like broken wings
		m.paint = IRON
		m.stone(Vector3(x * 0.60, 2.42, 0.04), Vector3(0.30, 0.22, 0.30), 0.12, 6)
		m.paint = EDGE
		for i: int in 3:
			_bone(m, Vector3(x * (0.55 + i * 0.1), 2.52 - i * 0.04, -0.05), Vector3(x * (0.78 + i * 0.2), 3.0 - i * 0.2, -0.28), 0.07, 0.0, 3)
	m.paint = SOOT
	_bone(m, Vector3(0, 2.4, 0.08), Vector3(0, 2.66, 0.14), 0.14, 0.12)
	m.paint = IRON  # a helm like a coffin lid
	m.cone(Vector3(0, 2.52, 0.16), 0.15, 0.25, 0.34, 6, Vector3.ZERO, 1.1).cone(Vector3(0, 2.86, 0.16), 0.25, 0.13, 0.36, 6, Vector3.ZERO, 1.1)
	m.paint = EDGE
	m.box(Vector3(0, 2.86, 0.43), Vector3(0.04, 0.66, 0.05))
	for i: int in 9:
		var a := TAU * i / 9.0
		_bone(m, Vector3(sin(a) * 0.18, 3.08, 0.16 + cos(a) * 0.18), Vector3(sin(a) * 0.34, 3.36 + 0.14 * (i % 3), 0.16 + cos(a) * 0.32), 0.028, 0.0, 3)
	m.paint = EMBER
	m.box(Vector3(-0.10, 2.93, 0.40), Vector3(0.12, 0.035, 0.06), Vector3(0, 0, -0.22)).box(Vector3(0.10, 2.93, 0.40), Vector3(0.12, 0.035, 0.06), Vector3(0, 0, 0.22))
	m.paint = IRON
	m.limb(0.3, 2.35)
	_bone(m, Vector3(-0.62, 2.35, 0.04), Vector3(-0.82, 1.72, 0.08), 0.15, 0.11, 6)
	_bone(m, Vector3(-0.82, 1.74, 0.08), Vector3(-0.72, 1.16, 0.34), 0.14, 0.09, 6)
	m.paint = EDGE
	_claws(m, Vector3(-0.72, 1.16, 0.34), Vector3(0, -1, 0.3), 0.34, 0.04)
	m.paint = IRON
	m.limb(-0.1, 2.35, 1.9)
	_bone(m, Vector3(0.62, 2.35, 0.04), Vector3(0.86, 1.78, 0.12), 0.15, 0.11, 6)
	_bone(m, Vector3(0.86, 1.80, 0.12), Vector3(0.78, 1.28, 0.55), 0.14, 0.09, 6)
	m.at = Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(0.78, 1.2, 0.55))  # the sword lies along +Z, edge down
	m.paint = SOOT
	m.box(Vector3(-0.1, 0, 0), Vector3(0.75, 0.08, 0.08))
	m.paint = RUST
	m.box(Vector3(0.28, 0, 0), Vector3(0.12, 0.82, 0.12), Vector3(0, 0, 0.12))
	m.paint = Color(0.40, 0.40, 0.43)
	m.slab(PackedVector2Array([Vector2(0.3, 0.17), Vector2(1.5, 0.15), Vector2(2.35, 0.22), Vector2(2.95, 0.0), Vector2(2.4, -0.2), Vector2(2.05, -0.12), Vector2(1.9, -0.2), Vector2(1.2, -0.17), Vector2(1.08, -0.10), Vector2(0.95, -0.18), Vector2(0.3, -0.17)]), 0.07)
	m.paint = BLOOD
	m.box(Vector3(1.6, 0.0, 0), Vector3(1.3, 0.05, 0.09))
	m.at = Transform3D.IDENTITY


## The one who dug every grave here. His hat hides all but a jaw; the bells of those he buried hang from his coat.
static func _sexton(m: LowPoly) -> void:
	for x: float in [-0.45, 0.45]:
		m.paint = SOOT
		m.limb(0.4 if x < 0.0 else -0.4, 2.1)
		_bone(m, Vector3(x, 2.2, 0), Vector3(x * 1.2, 1.1, 0.2), 0.32, 0.22, 6)
		_bone(m, Vector3(x * 1.2, 1.12, 0.2), Vector3(x * 1.2, 0.05, 0), 0.24, 0.17, 6)
		m.box(Vector3(x * 1.2, 0.12, 0.2), Vector3(0.36, 0.24, 0.8), Vector3.ZERO, 0.06)
	m.limb(0.03, 1.6)
	m.paint = SOOT
	_bone(m, Vector3(0, 1.9, -0.05), Vector3(0, 3.3, 0.15), 0.62, 0.55, 8)
	_bone(m, Vector3(0, 3.2, 0.13), Vector3(0, 4.1, 0.5), 0.6, 0.95, 8)
	_rags(m, Vector3(0, 2.35, 0.0), 0.75, 1.9, 12)
	m.paint = SHROUD
	_rags(m, Vector3(0, 4.0, 0.36), 1.0, 1.25, 11)
	m.stone(Vector3(0, 4.05, 0.3), Vector3(1.12, 0.42, 0.72), 0.2, 9)
	m.paint = BONE
	for i: int in 4:  # an open chest
		for x: float in [-1.0, 1.0]:
			_bone(m, Vector3(x * 0.12, 3.62 - i * 0.24, 0.98 - i * 0.09), Vector3(x * (0.55 - i * 0.05), 3.52 - i * 0.24, 0.72 - i * 0.09), 0.05, 0.03, 4)
	m.paint = Color(0.9, 0.24, 0.06, 0.0)
	m.stone(Vector3(0, 3.28, 0.80), Vector3(0.10, 0.22, 0.12), 0.3, 3)
	for i: int in 7:  # grave bells on their cords
		var a := -1.35 + i * 0.45
		var from := Vector3(sin(a) * 0.95, 2.72 - 0.16 * (i % 3), cos(a) * 0.80 + 0.06)
		m.paint = RUST
		m.box(from + Vector3.UP * 0.2, Vector3(0.025, 0.42, 0.025))
		m.paint = Color(0.50, 0.37, 0.18)
		m.cone(from + Vector3.DOWN * 0.2, 0.13, 0.05, 0.22, 6)
	m.paint = BONE  # a long skull, the jaw unhinged
	_bone(m, Vector3(0, 4.35, 0.72), Vector3(0, 4.62, 0.98), 0.24, 0.32, 7)
	_bone(m, Vector3(0, 4.52, 0.95), Vector3(0, 4.22, 1.42), 0.27, 0.11, 6)
	_bone(m, Vector3(0, 4.28, 0.86), Vector3(0, 3.78, 1.28), 0.17, 0.08, 5)
	for i: int in 5:
		_bone(m, Vector3(-0.14 + i * 0.07, 4.20, 1.30), Vector3(-0.12 + i * 0.06, 4.03, 1.30), 0.026, 0.0, 3)
	m.paint = EMBER
	for x: float in [-0.15, 0.15]:
		m.box(Vector3(x, 4.55, 1.20), Vector3(0.10, 0.08, 0.10))
	m.paint = Color(0.12, 0.105, 0.12)
	m.cone(Vector3(0, 4.76, 0.90), 1.42, 1.22, 0.09, 10, Vector3(0.20, 0, 0.05)).cone(Vector3(0, 4.82, 0.90), 0.52, 0.30, 1.15, 7, Vector3(-0.22, 0, 0.10))
	_rags(m, Vector3(0, 4.76, 0.86), 1.25, 0.42, 14, 1.0)
	m.paint = SHROUD
	m.limb(0.25, 4.0)
	_bone(m, Vector3(-1.0, 4.0, 0.3), Vector3(-1.55, 3.0, 0.3), 0.27, 0.2, 6)
	_bone(m, Vector3(-1.55, 3.02, 0.3), Vector3(-1.35, 2.05, 0.72), 0.22, 0.14, 6)
	m.paint = BONE
	_claws(m, Vector3(-1.35, 2.05, 0.72), Vector3(0, -1, 0.25), 0.5, 0.055)
	m.paint = IRON
	m.box(Vector3(-1.35, 1.68, 0.76), Vector3(0.04, 0.5, 0.04)).cone(Vector3(-1.35, 1.32, 0.76), 0.34, 0.04, 0.26, 6).cone(Vector3(-1.35, 0.86, 0.76), 0.22, 0.26, 0.08, 6)
	for i: int in 6:
		var a := TAU * i / 6.0
		m.box(Vector3(-1.35 + sin(a) * 0.24, 1.12, 0.76 + cos(a) * 0.24), Vector3(0.035, 0.46, 0.035))
	m.paint = EMBER
	m.cone(Vector3(-1.35, 0.95, 0.76), 0.15, 0.0, 0.36, 5)
	m.paint = SHROUD
	m.limb(-0.08, 4.0, 1.7)
	_bone(m, Vector3(1.0, 4.0, 0.3), Vector3(1.55, 3.1, 0.55), 0.27, 0.2, 6)
	_bone(m, Vector3(1.55, 3.12, 0.55), Vector3(1.32, 2.1, 1.35), 0.22, 0.14, 6)
	m.paint = BONE
	_claws(m, Vector3(1.32, 2.1, 1.3), Vector3(0, -0.3, 1), 0.42, 0.055)
	m.paint = Color(0.22, 0.15, 0.12)
	_bone(m, Vector3(1.3, 2.25, -0.6), Vector3(1.3, 1.75, 3.6), 0.08, 0.07, 5)
	m.at = Transform3D(Basis(Vector3.RIGHT, PI / 2.0 + 0.12), Vector3(1.3, 1.76, 3.5))  # the spade, worn to a point
	m.paint = IRON
	m.slab(PackedVector2Array([Vector2(-0.52, 0.0), Vector2(0.52, 0.0), Vector2(0.56, 0.75), Vector2(0.36, 1.25), Vector2(0.06, 1.75), Vector2(-0.24, 1.36), Vector2(-0.56, 0.8)]), 0.1)
	m.paint = EDGE
	m.slab(PackedVector2Array([Vector2(0.56, 0.75), Vector2(0.36, 1.25), Vector2(0.06, 1.75), Vector2(-0.24, 1.36), Vector2(-0.56, 0.8), Vector2(-0.18, 1.2), Vector2(0.05, 1.5), Vector2(0.28, 1.14)]), 0.12)
	m.at = Transform3D.IDENTITY
