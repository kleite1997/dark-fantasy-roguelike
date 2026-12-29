class_name VesterRig
extends RefCounted
## Draws Vester: the build of a Warden, but every joint by itself. Reads what he does (Vester, VesterPoses) and never changes it.
## His helm is nailed shut and has no eyes, so all there is of a face is how he holds his head.

const HIP: float = 0.21
const THIGH: float = 0.70
const SHIN: float = 0.68
const ANKLE: float = 0.09
const SHOULDER: Vector3 = Vector3(0.60, 0.94, 0.02)     # from the pelvis, in his chest's space
const UPPER: float = 0.68
const FORE: float = 0.64
const NECK: Vector3 = Vector3(0, 1.06, 0.10)
const CYCLE: float = 1.24                               # metres he goes in two steps
const STANDS: float = 0.62                              # of that, how long each foot is down
const STRIPS: int = 5
const IRON: Color = Color(0.27, 0.275, 0.30)
const EDGE: Color = Color(0.50, 0.50, 0.52)
const CLOTH: Color = Color(0.30, 0.285, 0.30)
const WOOL: Color = Color(0.255, 0.175, 0.17)

var view: ValeView
var broom: Transform3D                 # where the broom is, for as long as nobody holds it
var broom_shown: bool = true
var hand_l: Transform3D                # his left hand, in the world: whatever he carries hangs from it
var body: Transform3D
var helm: Transform3D
var belt_bell: bool = true
var _all: Dictionary = {}              # part -> MultiMesh
var _out: Dictionary = {}              # the pose as it was drawn last
var _from: Dictionary = {}             # and as it was when he began this one
var _pose: String = ""
var _since: float = 0.0
var _look: Vector2                     # his head, on top of the pose: round, up
var _guard: float = 0.0
var _sway: float = 0.0
var _time: float = 0.0
var _swing: float = 0.0
var _bell_was: Vector3
var _links: Array = []                 # of his cloak: strips of three points each, and where they were
var _seated: float = 1.0
var _broom_at: Transform3D


func _init(p_view: ValeView, mat: Material) -> void:
	view = p_view
	for part: String in ["thigh", "shin", "foot", "hips", "chest", "helm", "upper", "fore", "hand", "spear", "broom", "book", "bell"]:
		_all[part] = view._many(_mesh(part), mat, 2, true, true)
	_all["cloak"] = view._many(_mesh("cloak"), mat, STRIPS * 3, true, true)
	for i: int in STRIPS:
		_links.append([Vector3.INF, Vector3.INF, Vector3.INF, Vector3.INF, Vector3.INF, Vector3.INF])


static func _mesh(part: String) -> ArrayMesh:
	var m := LowPoly.new()
	m.high = 0.8
	match part:
		"thigh":
			m.paint = IRON
			ValeFoes._bone(m, Vector3(0, -0.04, 0), Vector3(0, THIGH, 0), 0.17, 0.115, 7)
			m.paint = EDGE
			m.box(Vector3(0, 0.30, 0.13), Vector3(0.20, 0.42, 0.05), Vector3(0.05, 0, 0), 0.02)
		"shin":
			m.paint = IRON
			ValeFoes._bone(m, Vector3(0, -0.02, 0), Vector3(0, SHIN, 0), 0.135, 0.085, 7)
			m.paint = EDGE
			m.stone(Vector3(0, 0.0, 0.07), Vector3(0.13, 0.13, 0.11), 0.1, 3)
			m.box(Vector3(0, 0.34, 0.09), Vector3(0.05, 0.46, 0.05), Vector3.ZERO, 0.01)
		"foot":
			m.high = 0.1
			m.paint = IRON
			m.box(Vector3(0, 0.0, 0.08), Vector3(0.19, 0.17, 0.42), Vector3.ZERO, 0.03)
			ValeFoes._bone(m, Vector3(0, -0.03, 0.26), Vector3(0, -0.05, 0.44), 0.085, 0.03, 5)
		"hips":
			m.paint = IRON
			ValeFoes._bone(m, Vector3(0, -0.14, 0), Vector3(0, 0.36, 0.01), 0.27, 0.23, 8)
			m.paint = ValeFoes.RUST
			m.cone(Vector3(0, 0.10, 0), 0.275, 0.265, 0.09, 8)
			m.paint = CLOTH
			for i: int in 9:     # the skirt of his surcoat, open in front of the knees
				var a := TAU * i / 9.0 + 0.35
				if i in [0, 8]:
					continue
				m.box(Vector3(sin(a) * 0.30, -0.24, cos(a) * 0.26), Vector3(0.24, 0.56 + 0.10 * (i % 3), 0.04), Vector3(-0.10 * cos(a), a, 0), 0.04)
		"chest":
			m.paint = IRON
			ValeFoes._bone(m, Vector3(0, 0.26, 0.0), Vector3(0, 0.96, 0.05), 0.25, 0.47, 8)
			m.stone(Vector3(0, 0.95, 0.02), Vector3(0.50, 0.17, 0.33), 0.08, 5)
			m.paint = CLOTH      # what is left of the surcoat of the watch: a bell on it, worn nearly off
			m.box(Vector3(0, 0.56, 0.40), Vector3(0.42, 0.66, 0.04), Vector3(-0.26, 0, 0), 0.03)
			m.paint = Color(0.40, 0.31, 0.17)
			m.cone(Vector3(0, 0.50, 0.40), 0.10, 0.05, 0.16, 6, Vector3(-0.26, 0, 0), 0.25)
			for x: float in [-1.0, 1.0]:
				m.paint = IRON
				m.stone(Vector3(x * 0.60, 0.98, 0.02), Vector3(0.27, 0.19, 0.27), 0.08, 6)
				m.paint = EDGE
				m.cone(Vector3(x * 0.60, 0.88, 0.02), 0.275, 0.25, 0.05, 8)
			m.paint = ValeFoes.SOOT
			ValeFoes._bone(m, Vector3(0, 0.98, 0.06), Vector3(0, 1.16, 0.12), 0.15, 0.13, 6)
		"helm":     # shaped like the lid of a coffin, and shut by somebody else
			m.paint = IRON
			m.cone(Vector3(0, -0.08, 0.02), 0.17, 0.235, 0.34, 8, Vector3.ZERO, 1.12).cone(Vector3(0, 0.26, 0.02), 0.235, 0.12, 0.30, 8, Vector3.ZERO, 1.12)
			m.paint = EDGE
			m.box(Vector3(0, 0.20, 0.285), Vector3(0.045, 0.60, 0.04)).box(Vector3(0, 0.26, 0.28), Vector3(0.38, 0.05, 0.04))
			m.paint = Color(0.015, 0.013, 0.015)
			m.box(Vector3(-0.095, 0.205, 0.272), Vector3(0.10, 0.022, 0.03)).box(Vector3(0.095, 0.205, 0.272), Vector3(0.10, 0.022, 0.03))
			m.paint = ValeFoes.RUST
			for i: int in 10:     # the nails, driven in at every height but one
				var side := -1.0 if i % 2 == 0 else 1.0
				var y := -0.02 + 0.058 * i
				if i == 7:
					continue
				var r := lerpf(0.17, 0.235, clampf((y + 0.08) / 0.34, 0.0, 1.0)) if y < 0.26 else lerpf(0.235, 0.12, (y - 0.26) / 0.30)
				ValeFoes._bone(m, Vector3(side * r * 0.80, y, 0.02 + r * 0.62), Vector3(side * (r * 0.80 + 0.075), y + 0.015, 0.02 + r * 0.62 + 0.07), 0.020, 0.028, 4)
		"upper":
			m.paint = IRON
			ValeFoes._bone(m, Vector3(0, -0.03, 0), Vector3(0, UPPER, 0), 0.135, 0.10, 7)
		"fore":
			m.paint = IRON
			m.stone(Vector3.ZERO, Vector3(0.12, 0.12, 0.12), 0.08, 4)
			ValeFoes._bone(m, Vector3.ZERO, Vector3(0, FORE - 0.05, 0), 0.115, 0.075, 7)
			m.paint = EDGE
			m.cone(Vector3(0, FORE - 0.17, 0), 0.10, 0.115, 0.11, 7)
		"hand":     # a gauntlet, half shut round whatever lies along X
			m.paint = IRON
			m.box(Vector3(0, 0.05, 0.0), Vector3(0.15, 0.15, 0.09), Vector3.ZERO, 0.02)
			m.paint = EDGE
			for i: int in 4:
				var x := -0.055 + i * 0.037
				ValeFoes._bone(m, Vector3(x, 0.11, -0.01), Vector3(x, 0.165, 0.055), 0.021, 0.019, 4)
				ValeFoes._bone(m, Vector3(x, 0.165, 0.055), Vector3(x, 0.115, 0.105), 0.019, 0.013, 4)
			ValeFoes._bone(m, Vector3(-0.075, 0.03, 0.03), Vector3(-0.05, 0.10, 0.10), 0.022, 0.015, 4)
		"spear":
			m.high = 0.6
			m.paint = Color(0.25, 0.19, 0.145)
			m.cone(Vector3.ZERO, 0.030, 0.027, 2.75, 6)
			m.paint = IRON
			m.cone(Vector3(0, -0.02, 0), 0.026, 0.040, 0.20, 6)
			m.cone(Vector3(0, 2.58, 0), 0.042, 0.036, 0.24, 6)
			m.paint = EDGE
			m.at = Transform3D(Basis(), Vector3(0, 2.80, 0))
			m.slab(PackedVector2Array([Vector2(-0.030, 0.0), Vector2(0.030, 0.0), Vector2(0.095, 0.17), Vector2(0.0, 0.62), Vector2(-0.095, 0.17)]), 0.030)
			m.at = Transform3D.IDENTITY
			m.paint = WOOL
			m.box(Vector3(0.05, 2.46, 0), Vector3(0.09, 0.26, 0.015), Vector3(0, 0, 0.18), 0.03)
		"broom":
			m.high = 0.5
			m.paint = Color(0.34, 0.265, 0.19)
			m.cone(Vector3(0, 0.36, 0), 0.020, 0.017, 1.34, 5)
			m.paint = Color(0.40, 0.335, 0.215)
			for i: int in 14:
				var a := i * 2.4
				var r := 0.035 + 0.012 * (i % 4)
				ValeFoes._bone(m, Vector3(sin(a) * r * 0.4, 0.48, cos(a) * r * 0.4), Vector3(sin(a) * r * 2.6, 0.0 + 0.03 * (i % 3), cos(a) * r * 1.5), 0.014, 0.006, 3)
			m.paint = WOOL
			m.cone(Vector3(0, 0.38, 0), 0.050, 0.046, 0.06, 6)
		"book":
			m.paint = Color(0.23, 0.155, 0.12)
			m.box(Vector3(-0.17, 0.0, 0), Vector3(0.33, 0.05, 0.44), Vector3(0, 0, -0.12)).box(Vector3(0.17, 0.0, 0), Vector3(0.33, 0.05, 0.44), Vector3(0, 0, 0.12))
			m.paint = Color(0.66, 0.61, 0.50)
			m.box(Vector3(-0.155, 0.062, 0), Vector3(0.28, 0.085, 0.39), Vector3(0, 0, -0.12)).box(Vector3(0.155, 0.062, 0), Vector3(0.28, 0.085, 0.39), Vector3(0, 0, 0.12))
		"bell":
			m.paint = Color(0.44, 0.32, 0.15)
			m.cone(Vector3(0, -0.15, 0), 0.066, 0.050, 0.035, 7).cone(Vector3(0, -0.115, 0), 0.050, 0.032, 0.08, 7).cone(Vector3(0, -0.035, 0), 0.032, 0.0, 0.035, 7)
		"cloak":
			m.paint = WOOL
			m.box(Vector3(0, 0.29, 0), Vector3(0.31, 0.62, 0.035), Vector3.ZERO, 0.045)
	return m.mesh()


func _put(part: String, i: int, at: Transform3D) -> void:
	var mm: MultiMesh = _all[part]
	mm.set_instance_transform(i, at)
	mm.set_instance_custom_data(i, Color(PI / 2.0, 0, 0, 0))


static func _bent(root: Vector3, to: Vector3, a: float, b: float, pole: Vector3) -> Vector3:
	var d := to - root
	var far := clampf(d.length(), absf(a - b) + 0.02, a + b - 0.004)
	var way := d.normalized()
	var side := pole.slide(way).normalized()
	var c := (a * a + far * far - b * b) / (2.0 * far)
	return root + way * c + side * sqrt(maxf(0.0, a * a - c * c))


static func _turned(d: Vector3) -> Basis:
	return Basis.from_euler(Vector3(deg_to_rad(d.x), deg_to_rad(d.y), deg_to_rad(d.z)))


# --- the pose --------------------------------------------------------------------------------------------

func _pose_now(v: Vester, between: float, delta: float) -> Dictionary:
	if v.pose != _pose:
		_from = _out.duplicate()
		_pose = v.pose
		_since = 0.0
	_since += delta * 60.0
	var p := VesterPoses.at(v.pose, v.pose_t + between)
	if v.pose in ["sit", "sit_down", "write"]:
		_seated = minf(1.0, _seated + delta)
	else:
		_seated = maxf(0.0, _seated - delta)
	if v.going():
		_steps(p, v.walked)
	elif v.pose in ["stand", "keep"] and v.turn_to != Vector2.ZERO and absf(v.face.angle_to(v.turn_to)) > 0.04:   # on the spot, a foot at a time
		var u := fposmod(v.walked / 0.30, 1.0)
		p["fl"] += Vector3.UP * 0.055 * maxf(0.0, sin(u * TAU))
		p["fr"] += Vector3.UP * 0.055 * maxf(0.0, -sin(u * TAU))
		p["hipr"] += Vector3(0, 0, 2.5 * sin(u * TAU))
	var up := 1.0 if v.guard > 0 and not v.away else 0.0
	_guard = move_toward(_guard, up, delta * (8.0 if up > _guard else 1.6))
	if _guard > 0.0:
		var k := smoothstep(0.0, 1.0, _guard)
		var jolt := exp(-(Vester.COVERS - v.guard) * 0.16) * k
		var g := VesterPoses.GUARDS.duplicate()
		if p["hip"].y < 1.0:   # sitting: only his arms go up
			for c: String in ["hip", "fl", "fr"]:
				g.erase(c)
			g["butt"] += Vector3(0, -0.10, 0.0)
		for c: String in g:
			p[c] = lerp(p[c], g[c], k)
		p["hold"] = lerpf(p["hold"], 1.0, k)
		p["chestr"] += Vector3(-7.0 * jolt, 26.0 * v.from * k, 4.0 * v.from * jolt)
		p["butt"] += Vector3(0.10 * v.from * k, 0, -0.13 * jolt)
	if _since < 20.0 and not _from.is_empty():
		var k := smoothstep(0.0, 20.0, _since)
		for c: String in p:
			p[c] = lerp(_from[c], p[c], k)
	_out = p.duplicate()
	# breath, and his weight going from one leg to the other: never quite still, never restless
	var b := sin(_time * 1.15)
	p["chestr"] += Vector3(1.3 * b, 0, 0)
	p["headr"] += Vector3(-1.1 * sin(_time * 1.15 - 0.5), 1.4 * sin(_time * 0.31), 1.2 * sin(_time * 0.23 + 1.0))
	var lean := sin(_time * 0.21) * 0.6 + sin(_time * 0.13 + 2.0) * 0.4
	if p["hip"].y > 1.2:
		p["hip"] += Vector3(0.045 * lean, -0.012 * absf(lean) + 0.004 * b, 0)
		p["hipr"] += Vector3(0, 0, -1.7 * lean)
		p["chestr"] += Vector3(0, 0, 2.2 * lean)
	return p


## He walks as if every step were on ice: short, both feet flat, the spear going with the bad knee.
func _steps(p: Dictionary, gone: float) -> void:
	var u := fposmod(gone / CYCLE, 1.0)
	var half := CYCLE * STANDS * 0.5
	for one: Array in [["fl", 0.0, 0.15], ["fr", 0.5, 0.09]]:
		var w := fposmod(u + float(one[1]), 1.0)
		var foot: Vector3 = p[one[0]]
		if w < STANDS:
			foot.z = lerpf(half, -half, w / STANDS)
		else:
			var k := (w - STANDS) / (1.0 - STANDS)
			foot.z = lerpf(-half, half, k * k * (3.0 - 2.0 * k))
			foot.y = float(one[2]) * sin(PI * pow(k, 0.85))
		foot.x *= 0.82
		p[one[0]] = foot
	var sway := cos((u - STANDS * 0.5) * TAU)
	p["hip"] += Vector3(0.050 * sway, -0.055 - 0.020 * cos(u * TAU * 2.0), 0.02)
	p["hipr"] += Vector3(5.0, 5.0 * sin(u * TAU), -2.4 * sway)
	p["chestr"] += Vector3(9.0, -6.0 * sin(u * TAU), 3.2 * sway)
	p["headr"] += Vector3(-3.0, 1.0 * sin(u * TAU), -1.0 * sway)
	p["hl"] += Vector3(0.0, 0.03, 0.20 * -cos(u * TAU + 0.5) + 0.06)
	var w := fposmod(u + 0.05, 1.0)     # the butt of the spear is a third foot
	var butt: Vector3 = p["butt"]
	if w < 0.72:
		butt.z = lerpf(0.62, 0.62 - CYCLE * 0.72, w / 0.72)
	else:
		var k := (w - 0.72) / 0.28
		butt.z = lerpf(0.62 - CYCLE * 0.72, 0.62, smoothstep(0.0, 1.0, k))
		butt.y = 0.16 * sin(PI * k)
	p["butt"] = butt
	p["shaft"] = (Vector3(-0.72, 1.55, 0.34) - butt).normalized()
	p["grip"] = (Vector3(-0.72, 1.55, 0.34) - butt).length()


# --- every picture --------------------------------------------------------------------------------------

func draw(v: Vester, delta: float, between: float) -> void:
	_time += delta
	var shown := not v.away
	for part: String in _all:
		(_all[part] as MultiMesh).visible_instance_count = 0 if not shown else {"hips": 1, "chest": 1, "helm": 1, "spear": 1, "broom": 0, "book": 1 if v.holds["book"] else 0, "bell": 1 if belt_bell else 0, "cloak": STRIPS * 3}.get(part, 2)
	if not shown:
		_lay_broom(v)
		return
	var p := _pose_now(v, between, delta)
	var land := view.sim.terrain as ValeTerrain
	body = Transform3D(Basis(Vector3.UP, atan2(v.face.x, v.face.y)), v.was.lerp(v.spot, between))
	var hips := Transform3D(_turned(p["hipr"]), p["hip"])
	var chest := hips * Transform3D(_turned(p["chestr"]), Vector3(0, 0.06, 0))
	_head(v, chest, p, delta)
	_put("hips", 0, body * hips)
	_put("chest", 0, body * chest)
	for i: int in 2:
		var s := 1.0 if i == 0 else -1.0
		var foot: Vector3 = p["fl" if i == 0 else "fr"]
		var there := body * foot
		foot.y += maxf(0.0, land.floor_at(there, body.origin.y + 0.3, 0.35) - body.origin.y) if v.pose != "sit" else 0.0   # each on whatever step is under it
		var ankle := foot + Vector3(0, ANKLE, 0)
		var root := hips * Vector3(s * HIP, -0.03, 0)
		var far := (ankle - root).length()
		var lift := clampf((far - THIGH - SHIN + 0.01) * 1.0, 0.0, 0.16)   # at the end of a step the heel comes up
		ankle += (root - ankle).normalized() * lift
		var knee := _bent(root, ankle, THIGH, SHIN, Vector3(s * 0.22, 0.25, 1.0))
		_put("thigh", i, body * FoeRig.along(root, knee, Vector3.BACK))
		_put("shin", i, body * FoeRig.along(knee, ankle, Vector3.BACK))
		_put("foot", i, body * Transform3D(Basis(Vector3.UP, s * 0.16) * Basis(Vector3.RIGHT, lift * 3.4), ankle))
	var shaft := (p["shaft"] as Vector3).normalized()
	var butt: Vector3 = p["butt"]
	if butt.y < 0.05 and not v.going():
		butt.y += maxf(0.0, land.floor_at(body * butt, body.origin.y + 0.3, 0.35) - body.origin.y)
	var spear := Transform3D(FoeRig.along(Vector3.ZERO, shaft, Vector3.BACK).basis, butt)
	_put("spear", 0, body * spear)
	for i: int in 2:
		var s := 1.0 if i == 0 else -1.0
		var on: float = p["two"] if i == 0 else p["hold"]
		var free: Vector3 = p["hl" if i == 0 else "hr"]
		var held := butt + shaft * float(p["second" if i == 0 else "grip"])
		var palm := free.lerp(held, on)
		var root := chest * Vector3(s * SHOULDER.x, SHOULDER.y - 0.06, SHOULDER.z)
		var wrist := palm - (palm - root).normalized() * 0.09
		wrist = root + (wrist - root).limit_length(UPPER + FORE - 0.01)
		var pole := Vector3(s * 0.75, -0.75, -0.45)
		var elbow := _bent(root, wrist, UPPER, FORE, pole)
		_put("upper", i, body * FoeRig.along(root, elbow, Vector3.BACK))
		var arm := FoeRig.along(elbow, wrist, Vector3.BACK)
		_put("fore", i, body * arm)
		var y := (palm - elbow).normalized()
		var x := shaft.slide(y).normalized() if on > 0.5 else (arm.basis.x)      # the knuckles go across what he holds
		var hand := Transform3D(Basis(x, y, x.cross(y)), wrist)
		_put("hand", i, body * hand)
		if i == 0:
			hand_l = body * hand
	if v.holds["book"]:
		_put("book", 0, body * Transform3D(Basis(Vector3.RIGHT, 0.30), hips.origin + Vector3(0.02, 0.24, 0.42)))
	_bell(hips, delta)
	_cloak(chest, delta)
	_lay_broom(v)


func _head(v: Vester, chest: Transform3D, p: Dictionary, delta: float) -> void:
	var neck := chest * NECK
	var want := Vector2.ZERO
	if v.eyes != Vector3.INF:
		var d := body.affine_inverse() * v.eyes - neck
		if d.length() > 0.6:
			want = Vector2(clampf(rad_to_deg(atan2(d.x, d.z)), -62.0, 62.0) if absf(atan2(d.x, d.z)) < 2.3 else 0.0, clampf(rad_to_deg(-atan2(d.y, Vector2(d.x, d.z).length())), -22.0, 34.0))
	_look = _look.lerp(want, 1.0 - exp(-2.6 * delta))
	var h: Vector3 = p["headr"]
	var on := _turned(Vector3(h.x * (0.45 if v.eyes != Vector3.INF else 1.0) + _look.y * 0.8, h.y + _look.x, h.z + _look.x * 0.05))
	var lean := chest.basis.get_euler()
	helm = body * Transform3D(Basis(Vector3.RIGHT, lean.x * 0.45) * on, neck)
	_put("helm", 0, helm)


func _bell(hips: Transform3D, delta: float) -> void:
	var at := body * hips * Vector3(0.27, 0.05, 0.14)
	var went := (at - _bell_was) / maxf(delta, 0.001) if _bell_was != Vector3.ZERO else Vector3.ZERO
	_bell_was = at
	_swing += (-went.limit_length(3.0).dot(body.basis.z) * 0.25 - _swing) * minf(1.0, delta * 6.0)
	if belt_bell:
		_put("bell", 0, Transform3D(body.basis * Basis(Vector3.RIGHT, _swing), at))


## Five strips from his shoulders, each a chain of three that hangs, comes after him, and lies on what he sits on.
func _cloak(chest: Transform3D, delta: float) -> void:
	var on := body * chest
	var land := view.sim.terrain as ValeTerrain
	var behind := -body.basis.z
	for i: int in STRIPS:
		var x := (i - (STRIPS - 1) * 0.5) * 0.22
		var root := on * Vector3(x, 0.98 - absf(x) * 0.12, -0.30 + absf(x) * 0.16)
		var row: Array = _links[i]
		var above := root
		for j: int in 3:
			var long := 0.60 - 0.06 * ((i + j) % 2)
			if row[j] == Vector3.INF or (row[j] as Vector3).distance_to(above) > 3.0:
				row[j] = above + Vector3.DOWN * long + behind * 0.05 * (j + 1)
				row[j + 3] = row[j]
			var now: Vector3 = row[j]
			var last: Vector3 = row[j + 3]
			if delta > 0.0:
				var next := now + (now - last) * pow(0.90, delta * 60.0) + (Vector3.DOWN * 9.0 + behind * (0.7 + 0.5 * sin(_time * 1.3 + i * 0.7))) * delta * delta
				row[j + 3] = now
				now = next
			now = above + (now - above).normalized() * long
			var local := on.affine_inverse() * now     # not through his back
			var thick := 0.34 + 0.05 * j
			if local.z > -thick:
				local.z = -thick
				now = on * local
			var floor_y := land.floor_at(now, body.origin.y + 1.2, 0.0) + 0.05
			if now.y < floor_y:
				now.y = floor_y
				now += behind * 0.02
			row[j] = now
			_put("cloak", i * 3 + j, FoeRig.along(above, now, -behind))
			above = now


func _lay_broom(v: Vester) -> void:
	var mm: MultiMesh = _all["broom"]
	mm.visible_instance_count = 1 if broom_shown and (v.holds["broom"] or broom != Transform3D()) else 0
	if mm.visible_instance_count == 0:
		return
	if v.holds["broom"] and not v.away:
		var at := hand_l.origin + hand_l.basis.y * 0.09
		var foot := Vector3(at.x, body.origin.y, at.z) + body.basis.z * 0.10
		if v.pose == "sit":
			foot = body * Vector3(0.02, 0.0, 0.34)
		var up := (at - foot).normalized()
		_broom_at = Transform3D(FoeRig.along(Vector3.ZERO, up, body.basis.z).basis, at - up * clampf((at - foot).length(), 0.7, 1.35))
	else:
		_broom_at = _broom_at.interpolate_with(broom, 0.18) if _broom_at.origin.distance_to(broom.origin) < 1.6 and _broom_at != Transform3D() else broom
	_put("broom", 0, _broom_at)
