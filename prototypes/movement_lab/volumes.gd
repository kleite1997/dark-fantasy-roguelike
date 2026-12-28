extends RefCounted
## The two bodies as simple volumes, for asking how deep a limb is inside them. Not colliders: nothing here pushes anything.
## A trunk part is a pile of ovals read off the shapes the game draws: [height, half width, half depth, middle in z], in the
## part's own space, armour points and cloth left out. A limb is a line with a thickness.

const MAN_CHEST: Array = [[-0.06, 0.122, 0.092, 0.0], [0.04, 0.112, 0.088, 0.0], [0.14, 0.122, 0.095, 0.0], [0.27, 0.158, 0.112, 0.0], [0.37, 0.180, 0.118, 0.0], [0.43, 0.172, 0.108, 0.0], [0.48, 0.110, 0.088, 0.0], [0.54, 0.062, 0.066, 0.0]]
const HIPS: Array = [[-0.16, 0.125, 0.105, 0.0], [-0.02, 0.140, 0.112, 0.0], [0.12, 0.122, 0.098, 0.0], [0.20, 0.112, 0.090, 0.0]]
const MAN_HEAD: Array = [[-0.02, 0.055, 0.075, 0.03], [0.10, 0.085, 0.120, 0.01], [0.20, 0.110, 0.120, 0.0], [0.28, 0.050, 0.060, 0.0]]
const WOLF_CHEST: Array = [[-0.10, 0.120, 0.100, 0.0], [0.02, 0.122, 0.104, 0.0], [0.14, 0.150, 0.124, 0.0], [0.27, 0.196, 0.150, -0.012], [0.37, 0.204, 0.150, -0.024], [0.45, 0.140, 0.124, -0.012], [0.52, 0.080, 0.086, 0.0]]
const WOLF_NECK: Array = [[-0.05, 0.120, 0.120, 0.0], [0.05, 0.112, 0.118, 0.0], [0.17, 0.094, 0.102, 0.0], [0.29, 0.078, 0.086, 0.0]]
const FAT: Dictionary = {"upper": 0.060, "fore": 0.050, "hand": 0.040, "thigh": 0.078, "pole": 0.022}
const GRAZE: float = 0.02      # metres: cloth and padding hide this much; deeper is counted

## Metres from `p` to the surface of the pile that stands in `frame`; below 0 inside.
static func gap(p: Vector3, frame: Transform3D, rows: Array) -> float:
	return near(frame.affine_inverse() * p, rows)


## The same for a point already in the part's own space.
static func near(q: Vector3, rows: Array) -> float:
	var y := clampf(q.y, rows[0][0], rows[-1][0])
	var i := 0
	while i < rows.size() - 2 and y > rows[i + 1][0]:
		i += 1
	var k := inverse_lerp(float(rows[i][0]), float(rows[i + 1][0]), y)
	var w := lerpf(rows[i][1], rows[i + 1][1], k)
	var d := lerpf(rows[i][2], rows[i + 1][2], k)
	var flat := Vector2(q.x, q.z - lerpf(rows[i][3], rows[i + 1][3], k))
	var r := Vector2(flat.x / w, flat.y / d).length()
	var side := flat.length() * (1.0 - 1.0 / r) if r > 0.001 else -minf(w, d)
	var over := absf(q.y - y)
	return side if over <= 0.0 else Vector2(maxf(side, 0.0), over).length()


## [frame, rows, name] of everything in this body a limb must stay out of.
static func trunk(rig: HeroRig) -> Array:
	if rig is WolfRig:
		return [[rig.chest, WOLF_CHEST, "chest"], [rig.hips, HIPS, "hips"], [(rig as WolfRig).throat, WOLF_NECK, "neck"]]
	return [[rig.chest, MAN_CHEST, "chest"], [rig.hips, HIPS, "hips"], [rig.head, MAN_HEAD, "head"]]


## How deep a line with a thickness is inside the trunk, and in what: [metres, name]. From `from` to `to` of its length.
static func depth(a: Vector3, b: Vector3, fat: float, parts: Array, from: float = 0.0, to: float = 1.0, looks: int = 6) -> Array:
	var worst := -INF
	var what := ""
	for i: int in looks:
		var p := a.lerp(b, lerpf(from, to, float(i) / (looks - 1)))
		for one: Array in parts:
			var deep := fat - gap(p, one[0], one[1])
			if deep > worst:
				worst = deep
				what = one[2]
	return [worst, what]


## Every limb of a drawn body against its trunk and thighs: name -> metres inside (0 when clear).
static func look(rig: HeroRig) -> Dictionary:
	var out := {}
	var parts := trunk(rig)
	var of := rig._parts
	for s: String in ["_l", "_r"]:
		var a: Vector3 = of["upper" + s].global_position
		var b: Vector3 = of["fore" + s].global_position
		var fist: Transform3D = (of["fist" + s] as Node3D).global_transform
		var tips := fist * Vector3(0, -0.10, 0)
		for one: Array in [["upper", a, b, 0.45, 1.0], ["fore", b, fist.origin, 0.0, 1.0], ["hand", fist.origin, tips, 0.0, 1.0]]:   # the top of the arm lies on the ribs in anybody
			var d := depth(one[1], one[2], FAT[one[0]], parts, one[3], one[4])
			if d[0] > 0.0:
				out["%s%s in %s" % [one[0], s, d[1]]] = d[0]
		for other: String in ["_l", "_r"]:
			var knee: Vector3 = of["shin" + other].global_position
			var hip: Vector3 = of["thigh" + other].global_position
			for one: Array in [["fore", b, fist.origin], ["hand", fist.origin, tips]]:
				var near := Geometry3D.get_closest_points_between_segments(one[1], one[2], hip, knee)
				var deep: float = FAT[one[0]] + FAT["thigh"] - near[0].distance_to(near[1])
				if deep > 0.0:
					out["%s%s in thigh%s" % [one[0], s, other]] = deep
	var pole: Node3D = of["sword"]
	if pole.visible and (not rig is WolfReeve or (rig as WolfReeve).armed > 0.99):
		var y := pole.global_basis.y.normalized()
		var d := depth(pole.global_position + y * 1.24, pole.global_position - y * 0.95, FAT["pole"], parts, 0.0, 1.0, 28)
		if d[0] > 0.0:
			out["pole in %s" % d[1]] = d[0]
	return out


## Elevation of an upper arm from hanging, and how far it is behind the plane of the ribs, in degrees.
static func shoulder(rig: HeroRig, s: String) -> Vector2:
	var way: Vector3 = rig.chest.basis.inverse() * ((rig._parts["fore" + s].global_position as Vector3) - rig._parts["upper" + s].global_position)
	way = way.normalized()
	return Vector2(rad_to_deg(way.angle_to(Vector3.DOWN)), rad_to_deg(asin(clampf(-way.z, -1, 1))))
