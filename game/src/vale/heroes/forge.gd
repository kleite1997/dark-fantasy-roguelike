class_name Forge
extends RefCounted
## Armour and bodies out of rings instead of cones, on top of LowPoly: limbs that swell and narrow, plates that wrap part of
## the way round with a worn edge, trim, straps, fur. A ring is [y, wide, deep, x, z, keel]; what is left out is 0. The keel
## pushes the front of a ring out into a ridge. Angles run from the front (0) to the left (PI / 2) and round.


static func _spot(ring: Array, a: float, out: float = 0.0) -> Vector3:
	var x: float = ring[3] if ring.size() > 3 else 0.0
	var z: float = ring[4] if ring.size() > 4 else 0.0
	var keel: float = ring[5] if ring.size() > 5 else 0.0
	return Vector3(x + (ring[1] + out) * sin(a), ring[0], z + (ring[2] + out) * cos(a) + keel * pow(maxf(0.0, cos(a)), 8.0))


## A closed body through the rings, first to last.
static func loft(m: LowPoly, rings: Array, sides: int = 8, turn: float = 0.0) -> void:
	for i: int in rings.size() - 1:
		for j: int in sides:
			var a := TAU * j / sides + turn
			var b := TAU * (j + 1) / sides + turn
			m.quad(_spot(rings[i], a), _spot(rings[i], b), _spot(rings[i + 1], b), _spot(rings[i + 1], a))
	for end: Array in [rings[0], rings[-1]]:
		var c := Vector3(end[3] if end.size() > 3 else 0.0, end[0], end[4] if end.size() > 4 else 0.0)
		for j: int in sides:
			m.tri(c, _spot(end, TAU * j / sides + turn), _spot(end, TAU * (j + 1) / sides + turn))


## Plate wrapped from angle `a0` to `a1`, with thickness, and an edge where the paint is gone. `edge` 0: no trim.
static func plate(m: LowPoly, rings: Array, a0: float, a1: float, steps: int, tone: Color, worn: Color, edge: float = 0.014, thick: float = 0.016) -> void:
	m.paint = tone
	for i: int in rings.size() - 1:
		for j: int in steps:
			var a := lerpf(a0, a1, float(j) / steps)
			var b := lerpf(a0, a1, float(j + 1) / steps)
			m.quad(_spot(rings[i], a), _spot(rings[i], b), _spot(rings[i + 1], b), _spot(rings[i + 1], a))
	m.paint = tone.darkened(0.55)
	for i: int in rings.size() - 1:
		for j: int in steps:
			var a := lerpf(a0, a1, float(j) / steps)
			var b := lerpf(a0, a1, float(j + 1) / steps)
			m.quad(_spot(rings[i], b, -thick), _spot(rings[i], a, -thick), _spot(rings[i + 1], a, -thick), _spot(rings[i + 1], b, -thick))
	m.paint = worn
	for j: int in steps:
		var a := lerpf(a0, a1, float(j) / steps)
		var b := lerpf(a0, a1, float(j + 1) / steps)
		for ring: Array in [rings[0], rings[-1]]:
			m.quad(_spot(ring, a, -thick), _spot(ring, b, -thick), _spot(ring, b, 0.003), _spot(ring, a, 0.003))
	if edge <= 0.0:
		return
	for j: int in steps:
		var a := lerpf(a0, a1, float(j) / steps)
		var b := lerpf(a0, a1, float(j + 1) / steps)
		for ends: Array in [[rings[0], rings[1]], [rings[-1], rings[-2]]]:
			var k: float = clampf(edge / maxf(0.001, absf(ends[1][0] - ends[0][0])), 0.0, 0.6)
			m.quad(_spot(ends[0], a, 0.004), _spot(ends[0], b, 0.004), _spot(ends[0], b, 0.004).lerp(_spot(ends[1], b, 0.004), k), _spot(ends[0], a, 0.004).lerp(_spot(ends[1], a, 0.004), k))
	if absf(a1 - a0) < TAU - 0.05:
		for i: int in rings.size() - 1:
			for a: float in [a0, a1]:
				var inward := signf(a0 + a1 - 2.0 * a) * edge / maxf(0.03, rings[i][1])
				m.quad(_spot(rings[i], a, 0.004), _spot(rings[i], a + inward, 0.004), _spot(rings[i + 1], a + inward, 0.004), _spot(rings[i + 1], a, 0.004))
				m.quad(_spot(rings[i], a, -thick), _spot(rings[i], a, 0.004), _spot(rings[i + 1], a, 0.004), _spot(rings[i + 1], a, -thick))


## A band round a body: belt, collar, wrapping. `tip` leans it.
static func band(m: LowPoly, y: float, wide: float, deep: float, tall: float, tone: Color, tip: Vector3 = Vector3.ZERO, sides: int = 10, z: float = 0.0) -> void:
	var was := m.at
	m.at = was * Transform3D(Basis.from_euler(tip), Vector3(0, y, z))
	m.paint = tone
	loft(m, [[-tall * 0.5, wide, deep], [-tall * 0.3, wide * 1.04, deep * 1.04], [tall * 0.3, wide * 1.04, deep * 1.04], [tall * 0.5, wide, deep]], sides)
	m.at = was


## Something bent: a horn, a hook, a claw, a rope. Points, and how thick at the first and at the last.
static func curl(m: LowPoly, points: Array, r0: float, r1: float, sides: int = 5) -> void:
	for i: int in points.size() - 1:
		HeroRig._bone(m, points[i], points[i + 1], lerpf(r0, r1, float(i) / (points.size() - 1)), lerpf(r0, r1, float(i + 1) / (points.size() - 1)), sides)


## Tufts lying over one another from `a` to `b`, the way fur does. `out` is where they point.
static func fur(m: LowPoly, a: Vector3, b: Vector3, out: Vector3, across: Vector3, count: int, long: float, thick: float, tone: Color) -> void:
	for i: int in count:
		var k := float(i) / maxi(1, count - 1)
		var h := absf(sin(i * 12.9898 + long * 78.0) * 43.7) - floorf(absf(sin(i * 12.9898 + long * 78.0) * 43.7))
		var at := a.lerp(b, k) + across * (sin(i * 2.4) * 0.8)
		var way := (out.normalized() + across.normalized() * sin(i * 2.4) * 0.45 + (b - a).normalized() * 0.55).normalized()
		m.paint = tone * (0.72 + 0.6 * h)
		m.paint.a = 1.0
		HeroRig._bone(m, at, at + way * long * (0.65 + 0.5 * h), thick, 0.0, 4)


static func rivets(m: LowPoly, points: Array, size: float, tone: Color) -> void:
	m.paint = tone
	for p: Vector3 in points:
		m.box(p, Vector3.ONE * size)


## A loft with a colour for each storey.
static func loft_painted(m: LowPoly, rings: Array, sides: int, tones: Array) -> void:
	for i: int in rings.size() - 1:
		m.paint = tones[i % tones.size()]
		loft(m, [rings[i], rings[i + 1]], sides)
