class_name HordeFoes
extends RefCounted
## The dead as simple solids: stand-ins with clear silhouettes, until their real design. All face +Z.

const BONE: Color = Color(0.66, 0.62, 0.52)
const CLOTH: Color = Color(0.25, 0.23, 0.225)
const RAG: Color = Color(0.36, 0.31, 0.27)
const FLESH: Color = Color(0.42, 0.33, 0.31)
const IRON: Color = Color(0.3, 0.32, 0.35)
const EMBER: Color = Color(1.0, 0.42, 0.14, 0.0)
const GOLD: Color = Color(0.72, 0.54, 0.24)


static func build(kind: String) -> ArrayMesh:
	var m := LowPoly.new()
	match kind:
		"husk":
			_husk(m)
		"cur":
			_cur(m)
		"bearer":
			_bearer(m)
		"warden":
			_warden(m)
		"sexton":
			_sexton(m)
	return m.mesh()


static func _eyes(m: LowPoly, y: float, z: float, gap: float, size: float) -> void:
	m.paint = EMBER
	for x: float in [-gap, gap]:
		m.box(Vector3(x, y, z), Vector3(size, size, size))


static func _husk(m: LowPoly) -> void:  # a hooded corpse, arms out
	m.paint = FLESH
	m.limb(0.7, 0.75).box(Vector3(-0.16, 0.36, 0), Vector3(0.17, 0.78, 0.2))
	m.limb(-0.7, 0.75).box(Vector3(0.16, 0.36, 0), Vector3(0.17, 0.78, 0.2))
	m.limb(0.05, 0.6)
	m.paint = CLOTH
	m.cone(Vector3(0, 0.45, 0), 0.42, 0.24, 0.95, 6, Vector3(0.22, 0, 0), 0.8)
	m.paint = RAG
	m.cone(Vector3(0, 1.2, 0.16), 0.32, 0.0, 0.62, 5, Vector3(-0.15, 0, 0))
	m.paint = BONE
	m.box(Vector3(0, 1.38, 0.31), Vector3(0.26, 0.3, 0.2))
	_eyes(m, 1.42, 0.42, 0.07, 0.065)
	m.paint = BONE
	m.limb(0.3, 1.22, 0.8).box(Vector3(-0.32, 1.14, 0.42), Vector3(0.12, 0.13, 0.72), Vector3(0.15, 0.1, 0))
	m.limb(-0.3, 1.22, 0.8).box(Vector3(0.32, 1.1, 0.38), Vector3(0.12, 0.13, 0.72), Vector3(-0.1, -0.1, 0))


static func _cur(m: LowPoly) -> void:  # a starved hound of ribs
	for i: int in 4:
		var x := -0.17 if i % 2 == 0 else 0.17
		var z := 0.42 if i < 2 else -0.42
		m.paint = FLESH
		m.limb(0.9 if i in [0, 3] else -0.9, 0.62).box(Vector3(x, 0.3, z), Vector3(0.11, 0.66, 0.13))
	m.limb(0.08, 0.6)
	m.paint = CLOTH
	m.box(Vector3(0, 0.74, 0), Vector3(0.36, 0.34, 1.05), Vector3(-0.08, 0, 0), 0.06)
	m.paint = BONE
	for i: int in 4:
		m.box(Vector3(0, 0.75, -0.25 + i * 0.2), Vector3(0.42, 0.3, 0.06))
		m.cone(Vector3(0, 0.88, -0.35 + i * 0.22), 0.07, 0.0, 0.26, 3, Vector3(-0.5, 0, 0))
	m.box(Vector3(0, 0.92, 0.72), Vector3(0.24, 0.24, 0.5), Vector3(0.25, 0, 0), 0.04)
	_eyes(m, 1.0, 0.82, 0.1, 0.07)
	m.paint = FLESH
	m.limb(0.5, 0.8).cone(Vector3(0, 0.82, -0.5), 0.07, 0.0, 0.6, 3, Vector3(-1.9, 0, 0))


static func _bearer(m: LowPoly) -> void:  # bent under his own gravestone
	m.paint = FLESH
	m.limb(0.45, 0.8).box(Vector3(-0.35, 0.4, 0), Vector3(0.4, 0.85, 0.45), Vector3.ZERO, 0.06)
	m.limb(-0.45, 0.8).box(Vector3(0.35, 0.4, 0), Vector3(0.4, 0.85, 0.45), Vector3.ZERO, 0.06)
	m.limb(0.04, 0.7)
	m.paint = CLOTH
	m.box(Vector3(0, 1.25, 0.05), Vector3(1.15, 1.05, 0.8), Vector3(0.35, 0, 0), 0.12)
	m.paint = FLESH
	m.box(Vector3(0, 1.5, 0.62), Vector3(0.42, 0.42, 0.4), Vector3(0.2, 0, 0), 0.06)
	_eyes(m, 1.55, 0.84, 0.11, 0.09)
	m.paint = IRON
	m.at = Transform3D(Basis(Vector3.RIGHT, 0.4), Vector3(0, 0.85, -0.45))
	m.slab(PackedVector2Array([Vector2(-0.75, 0), Vector2(0.75, 0), Vector2(0.75, 1.5), Vector2(0.4, 1.95), Vector2(0, 2.1), Vector2(-0.4, 1.95), Vector2(-0.75, 1.5)]), 0.34)
	m.at = Transform3D.IDENTITY
	m.paint = FLESH
	m.limb(0.35, 1.5, 1.2).box(Vector3(-0.72, 0.95, 0.35), Vector3(0.32, 1.15, 0.34), Vector3(-0.35, 0, 0), 0.05)
	m.limb(-0.35, 1.5, 1.2).box(Vector3(0.72, 0.95, 0.35), Vector3(0.32, 1.15, 0.34), Vector3(-0.35, 0, 0), 0.05)


static func _warden(m: LowPoly) -> void:  # a tall knight who kept the door
	m.paint = IRON
	m.limb(0.5, 1.2).box(Vector3(-0.28, 0.6, 0), Vector3(0.34, 1.25, 0.4), Vector3.ZERO, 0.04)
	m.limb(-0.5, 1.2).box(Vector3(0.28, 0.6, 0), Vector3(0.34, 1.25, 0.4), Vector3.ZERO, 0.04)
	m.limb(0.04, 1.0)
	m.paint = Color(0.33, 0.12, 0.11)
	m.cone(Vector3(0, 0.75, -0.05), 0.68, 0.42, 1.0, 6, Vector3.ZERO, 0.75)
	m.paint = IRON
	m.box(Vector3(0, 2.0, 0), Vector3(1.05, 0.9, 0.66), Vector3(0.08, 0, 0), 0.06)
	for x: float in [-0.68, 0.68]:
		m.cone(Vector3(x, 2.2, 0), 0.36, 0.1, 0.42, 6)
	m.cone(Vector3(0, 2.4, 0.06), 0.27, 0.3, 0.5, 6).cone(Vector3(0, 2.9, 0.06), 0.3, 0.0, 0.3, 6)
	m.paint = GOLD
	for i: int in 5:
		m.cone(Vector3(sin(i * 1.256) * 0.3, 2.86, cos(i * 1.256) * 0.3 + 0.06), 0.06, 0.0, 0.3, 3)
	m.paint = EMBER
	m.box(Vector3(0, 2.68, 0.34), Vector3(0.34, 0.06, 0.06))
	m.paint = IRON
	m.limb(0.3, 2.1).box(Vector3(-0.72, 1.6, 0.1), Vector3(0.28, 1.05, 0.3), Vector3.ZERO, 0.04)
	m.limb(-0.1, 2.1, 1.9).box(Vector3(0.74, 1.6, 0.22), Vector3(0.28, 1.05, 0.3), Vector3(-0.3, 0, 0), 0.04)
	m.paint = Color(0.5, 0.5, 0.48)
	m.box(Vector3(0.76, 1.15, 1.45), Vector3(0.1, 0.36, 2.2)).box(Vector3(0.76, 1.15, 0.4), Vector3(0.16, 0.75, 0.14))


static func _sexton(m: LowPoly) -> void:  # the one who dug every grave here: long coat, wide hat, his spade, his lantern
	var coat := Color(0.19, 0.175, 0.185)
	m.paint = coat
	m.limb(0.4, 1.9).box(Vector3(-0.5, 0.95, 0), Vector3(0.55, 1.95, 0.65), Vector3.ZERO, 0.1)
	m.limb(-0.4, 1.9).box(Vector3(0.5, 0.95, 0), Vector3(0.55, 1.95, 0.65), Vector3.ZERO, 0.1)
	m.limb(0.03, 1.5)
	m.cone(Vector3(0, 1.0, -0.1), 1.35, 0.8, 2.2, 7, Vector3(0.1, 0, 0), 0.8)
	m.box(Vector3(0, 3.55, 0.25), Vector3(2.0, 1.35, 1.2), Vector3(0.25, 0, 0), 0.2)
	m.paint = RAG
	m.cone(Vector3(0, 3.9, -0.1), 1.3, 0.5, 0.55, 7, Vector3(0.2, 0, 0))
	m.paint = BONE
	m.box(Vector3(0, 4.45, 0.72), Vector3(0.62, 0.72, 0.6), Vector3(0.15, 0, 0), 0.08)
	m.paint = Color(0.1, 0.09, 0.1)
	m.cone(Vector3(0, 4.72, 0.6), 1.35, 1.15, 0.12, 8, Vector3(0.12, 0, 0)).cone(Vector3(0, 4.8, 0.6), 0.6, 0.42, 0.85, 7, Vector3(0.05, 0, 0))
	_eyes(m, 4.48, 1.04, 0.16, 0.15)
	m.paint = coat
	m.limb(0.25, 3.8).box(Vector3(-1.25, 2.9, 0.2), Vector3(0.5, 1.9, 0.55), Vector3(-0.15, 0, -0.1), 0.08)
	m.paint = IRON
	m.cone(Vector3(-1.35, 1.2, 0.45), 0.24, 0.24, 0.5, 4).cone(Vector3(-1.35, 1.7, 0.45), 0.34, 0.0, 0.3, 4)
	m.paint = EMBER
	m.cone(Vector3(-1.35, 1.25, 0.45), 0.27, 0.27, 0.36, 4)
	m.paint = coat
	m.limb(-0.08, 3.8, 1.7).box(Vector3(1.25, 2.9, 0.5), Vector3(0.5, 1.9, 0.55), Vector3(-0.45, 0, 0.1), 0.08)
	m.paint = Color(0.3, 0.22, 0.16)
	m.box(Vector3(1.3, 2.0, 1.6), Vector3(0.16, 0.16, 4.2), Vector3(0.12, 0, 0))
	m.paint = Color(0.52, 0.52, 0.5)
	m.box(Vector3(1.3, 1.72, 4.1), Vector3(0.9, 0.12, 1.25), Vector3(0.12, 0, 0)).cone(Vector3(1.3, 1.64, 4.7), 0.45, 0.0, 0.7, 4, Vector3(1.69, PI / 4.0 * 0.0, 0))
