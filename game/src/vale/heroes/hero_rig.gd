class_name HeroRig
extends Node3D
## A player character built like the dead of the Vale: few faces, one colour per face, dirt from the shader. Faces +Z.
## Joints are solved, not baked: feet stay where they stand, hands stay on what they hold, cloth has weight.
## Each hero adds its shapes, its resting pose, its moves (Keyed) and what it does with its hands (`_put`).

const SKIN: Color = Color(0.50, 0.40, 0.355)
const PALE: Color = Color(0.80, 0.75, 0.72)
const IRON: Color = Color(0.36, 0.36, 0.39)
const EDGE: Color = Color(0.70, 0.70, 0.72)
const VOID: Color = Color(0.05, 0.04, 0.05)
const THIGH: float = 0.47
const SHIN: float = 0.45
const UPPER: float = 0.38
const FORE: float = 0.37
const BODY: Array[String] = ["hips", "chest", "head", "thigh_l", "thigh_r", "shin_l", "shin_r", "foot_l", "foot_r", "upper_l", "upper_r", "fore_l", "fore_r", "fist_l", "fist_r"]
const WIDE: AABB = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)

var rest: Dictionary
var moves: Dictionary = {}           # name -> Keyed
var arms: Vector2 = Vector2(UPPER, FORE)   # how long they are, shoulder to elbow to fist
var legs: Vector2 = Vector2(THIGH, SHIN)
var shoulders: Vector3 = Vector3(0.35, 0.45, 0.02)
var neck: Vector3 = Vector3(0, 0.60, 0.13)
var hip_wide: float = 0.13
var dashing: float = 0.0             # 0 to 1 through a dodge, 0 when not
var clear: Clearance                 # what keeps its limbs out of itself; null in those that have none
var room: BodyRoom                   # what it does beside walls; null where there are none
var gives: float = 0.30              # metres its trunk moves off a wall
var fists: float = 0.09              # metres a hand takes up
var ankles: Vector3 = Vector3(0, 0.10, 0)   # from its sole
var toes: float = 0.10               # and how far before its middle a foot ends
var struck: float = 0.0              # 1 when just hit, falling to 0
var footing: Footing = Footing.new() # what the ground under him does to his pose
var hips: Transform3D
var chest: Transform3D
var head: Transform3D
var _mat: ShaderMaterial = ShaderMaterial.new()
var _parts: Dictionary = {}
var _cloth: Strands
var _time: int = 0
var _clock: int = 78   # where he is in his breathing
var _run: float = 0.0
var _stride: float = 0.0
var _trail: Array = []
var _trail_mat: ShaderMaterial = ShaderMaterial.new()
var strokes: int = 0          # how many places have been added to the stroke since he was made
var smears: bool = true       # false: the stroke is only kept, and someone else draws it (ImpactStage)
var hangs: bool = true        # false: this tick is only caught up on, and cloth and chains, which cost the most, sit it out
var _smear_mesh: ImmediateMesh = ImmediateMesh.new()


## A blow that comes out of another movement starts from where that left him (Keyed.take_up). `was`: what he was doing, `blow`: the
## tick from which the new one's iron counts, 0 if it is no blow.
func _take_up(move: String, t: float, was: String, pose: Dictionary, blow: float) -> void:
	var one: Keyed = moves[move]
	one.begin_fresh()
	if blow > 0.0 and not pose.is_empty() and (was == "dash" or moves.has(was)):
		one.take_up(t, pose, ArtPoses.between(was, move, t), blow)


func _ready() -> void:
	_mat.shader = preload("res://assets/shaders/vale_hero.gdshader")
	_cloth = Strands.new(_mat)
	add_child(_cloth)
	var smear := MeshInstance3D.new()
	smear.mesh = _smear_mesh
	smear.top_level = true
	smear.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	smear.custom_aabb = WIDE
	_trail_mat.shader = preload("res://assets/shaders/horde_fx.gdshader")
	_tones(Color(0.96, 0.92, 0.84), Color(0.56, 0.50, 0.47), Color(0.22, 0.19, 0.21))
	smear.material_override = _trail_mat
	add_child(smear)
	_build()


func _build() -> void:
	pass


func _shape(_id: String, _m: LowPoly) -> void:
	pass


func _put(_p: Dictionary, _move: String, _t: float, _floor_y: float) -> void:
	pass


## Extra life while standing.
func _idle(_p: Dictionary) -> void:
	pass


func _tones(core: Color, body: Color, tail: Color) -> void:
	_trail_mat.set_shader_parameter("core", core)
	_trail_mat.set_shader_parameter("body", body)
	_trail_mat.set_shader_parameter("tail", tail)


func _add_parts(ids: Array[String]) -> void:
	for id: String in ids:
		var m := LowPoly.new()
		_shape(id, m)
		_parts[id] = _node(m.mesh())


func _node(mesh: Mesh) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _mat
	node.top_level = true
	add_child(node)
	return node


static func _bone(m: LowPoly, a: Vector3, b: Vector3, r0: float, r1: float, sides: int = 6) -> void:
	ValeFoes._bone(m, a, b, r0, r1, sides)


# --- movement ------------------------------------------------------------------------------------------

## Which way (yaw) whoever moves him wants him to face, told before he is turned there.
func wants(_yaw: float) -> void:
	pass


## One tick of the world. `t` is the tick of the move being played; `speed` in metres a second.
func tick(move: String, t: float, speed: float, floor_y: float) -> void:
	_time += 1
	_clock += 1
	var playing := moves.has(move)
	_run = lerpf(_run, clampf(speed / 6.0, 0.0, 1.0) if not playing and dashing <= 0.0 else 0.0, 0.18)
	_stride += (0.115 + 0.075 * _run) * minf(1.0, _run * 3.0)
	var p: Dictionary = (moves[move] as Keyed).at(t) if playing else rest.duplicate()
	if not playing:
		var b := sin(_clock * 0.042)
		p["hip"] += Vector3(0.012 * sin(_clock * 0.021), 0.012 * b - 0.01, 0)
		p["chestr"] += Vector3(-2.2 * b, 0, 0.8 * sin(_clock * 0.021))
		p["headr"] += Vector3(1.6 * sin(_clock * 0.042 - 0.7), 3.0 * sin(_clock * 0.013), 0)
		p["hl"] += Vector3(0, 0.010 * b, 0)
		p["hr"] += Vector3(0, 0.008 * b, 0)
		_idle(p)
		_walk(p)
		if dashing > 0.0:
			_dodge(p, dashing)
	if struck > 0.0:  # thrown back, then over his own feet
		p["hip"] += Vector3(0, -0.10, -0.12) * struck
		p["chestr"] += Vector3(-34, 16, 8) * struck
		p["headr"] += Vector3(26, -20, 0) * struck
	hips = global_transform * Transform3D(_turn(p["hipr"]), p["hip"])
	chest = hips * Transform3D(_turn(p["chestr"]), Vector3(0, 0.09, 0))
	head = chest * Transform3D(_turn(p["headr"]), neck)
	_parts["hips"].global_transform = hips
	_parts["chest"].global_transform = chest
	_parts["head"].global_transform = head
	_legs(p)
	_put(p, move if playing else "", t, floor_y)


## The places of the trunk that must stay out of walls, [where, radius], the head last.
func trunk(p: Dictionary) -> Array:
	var hip := global_transform * Transform3D(_turn(p["hipr"]), p["hip"])
	var breast := hip * Transform3D(_turn(p["chestr"]), Vector3(0, 0.09, 0))
	var top := breast * Transform3D(_turn(p["headr"]), neck)
	return _knees(p, hip, 0.13) + [[hip.origin, 0.17], [breast * Vector3(shoulders.x, shoulders.y - 0.05, 0), 0.11], [breast * Vector3(-shoulders.x, shoulders.y - 0.05, 0), 0.11], [top * Vector3(0, 0.10, 0.02), 0.15]]


## About where its knees will be, once the ground has changed the pose as it did a tick ago.
func _knees(p: Dictionary, hip: Transform3D, r: float) -> Array:
	var out: Array = []
	for s: Array in [["fl", 1.0], ["fr", -1.0]]:
		var ankle := global_transform * ((p[s[0]] as Vector3) + ankles) + Vector3(0, footing.rises(s[0], global_position.y), 0)
		out.append([_elbow(hip * Vector3(s[1] * hip_wide, -0.08, 0) + Vector3(0, footing.off, 0), ankle, legs.x, legs.y, global_basis.z), r])
	return out


## What it holds, where there is no room for it (BodyRoom.hold).
func _yield_pole(_p: Dictionary, _move: String, _t: float) -> void:
	pass


func _dodge(p: Dictionary, k: float) -> void:
	var deep := sin(minf(1.0, k * 1.5) * PI * 0.5) * (1.0 - smoothstep(0.75, 1.0, k))
	p["hip"] = (p["hip"] as Vector3).lerp(Vector3(0, 0.52, 0.16), deep)
	p["hipr"] = (p["hipr"] as Vector3).lerp(Vector3(38, -20, 0), deep)
	p["chestr"] = (p["chestr"] as Vector3).lerp(Vector3(34, -14, -8), deep)
	p["headr"] = (p["headr"] as Vector3).lerp(Vector3(-50, 20, 0), deep)
	p["fl"] = (p["fl"] as Vector3).lerp(Vector3(0.22, 0.05, 0.62), deep)
	p["fr"] = (p["fr"] as Vector3).lerp(Vector3(-0.24, 0.10, -0.62), deep)


func _walk(p: Dictionary) -> void:
	if _run < 0.02:
		return
	var k := _run
	var hip: Vector3 = p["hip"]
	p["hip"] = hip + Vector3(0.045 * sin(_stride), (-0.05 + 0.055 * absf(cos(_stride))) , 0.06) * k
	p["hipr"] += Vector3(8, 14 + 12 * sin(_stride), 3 * sin(_stride)) * k
	p["chestr"] += Vector3(12, 6 - 16 * sin(_stride), -4 * sin(_stride)) * k
	p["headr"] += Vector3(-16, -14 + 5 * sin(_stride), 0) * k
	for s: Array in [["fl", 0.0, 0.17], ["fr", PI, -0.17]]:
		var a: float = _stride + s[1]
		var step := Vector3(s[2], maxf(0.0, cos(a)) * 0.24, sin(a) * 0.52 + 0.05)
		p[s[0]] = (p[s[0]] as Vector3).lerp(step, k)
	p["hr"] = (p["hr"] as Vector3).lerp(Vector3(-0.44, 0.86, 0.05 - 0.16 * sin(_stride)), k)


static func _turn(deg: Vector3) -> Basis:
	return Basis.from_euler(Vector3(deg_to_rad(deg.x), deg_to_rad(deg.y), deg_to_rad(deg.z)))


## The joint between two bones, bent towards `pole`.
static func _elbow(a: Vector3, b: Vector3, l1: float, l2: float, pole: Vector3) -> Vector3:
	var d := b - a
	var far := clampf(d.length(), absf(l1 - l2) + 0.01, l1 + l2 - 0.002)
	var along := d.normalized()
	var x := (l1 * l1 - l2 * l2 + far * far) / (2.0 * far)
	var side := (pole - along * pole.dot(along)).normalized()
	return a + along * x + side * sqrt(maxf(0.0, l1 * l1 - x * x))


## A bone hanging from `a` to `b`, its front turned to `front`.
static func _hang(a: Vector3, b: Vector3, front: Vector3, long: float = 1.0) -> Transform3D:
	var up := (a - b).normalized()
	var side := up.cross(front).normalized()
	return Transform3D(Basis(side, up * long, side.cross(up)), a)


## The same, turned by the hinge it hangs in, an axis to his left. A bone that comes to point the way he faces still has that, and no front.
static func _hinged(a: Vector3, b: Vector3, axis: Vector3) -> Transform3D:
	return _hang(a, b, axis.cross((a - b).normalized()))


func _legs(p: Dictionary) -> void:
	var here := global_transform
	for s: Array in [["_l", hip_wide, "fl", 12.0], ["_r", -hip_wide, "fr", -22.0]]:
		var from := hips * Vector3(s[1], -0.10, 0)
		var sole: Vector3 = p[s[2]]
		var lifted := clampf(sole.y * 3.0, 0.0, 0.8)
		var ankle := here * (sole + Vector3(0, 0.10, 0))
		var most := legs.x + legs.y - 0.01
		if from.distance_to(ankle) > most:
			ankle = from + (ankle - from).normalized() * most
		var out := here.basis * _turn(Vector3(0, s[3], 0)) * Vector3.BACK
		var knee := _elbow(from, ankle, legs.x, legs.y, out)
		_parts["thigh" + s[0]].global_transform = _hang(from, knee, out)
		_parts["shin" + s[0]].global_transform = _hang(knee, ankle, out)
		_parts["foot" + s[0]].global_transform = Transform3D(here.basis * _turn(Vector3(0, s[3], 0)) * _turn(Vector3(lifted * 55.0, 0, 0)), ankle - Vector3(0, 0.10, 0))


## Puts a hand (`side` 1 left, -1 right) at `to` as far as the arm reaches, and says where it got.
func _arm(side: float, to: Vector3) -> Vector3:
	var s := "_l" if side > 0.0 else "_r"
	var shoulder := chest * Vector3(side * shoulders.x, shoulders.y, shoulders.z)
	var elbow := _elbow(shoulder, to, arms.x, arms.y, chest.basis * Vector3(side * 0.9, -0.7, -0.35))
	var hand := elbow + (to - elbow).normalized() * arms.y
	_parts["upper" + s].global_transform = _hang(shoulder, elbow, chest.basis.z)
	_parts["fore" + s].global_transform = _hang(elbow, hand, chest.basis.z)
	_parts["fist" + s].global_transform = _hang(hand, hand + (hand - elbow), chest.basis.z)
	return hand


## What the coat must stay out of.
func _shins() -> Array:
	return [[hips.origin, _parts["shin_l"].global_position, 0.15], [hips.origin, _parts["shin_r"].global_position, 0.15],
		[_parts["shin_l"].global_position, _parts["foot_l"].global_position, 0.12], [_parts["shin_r"].global_position, _parts["foot_r"].global_position, 0.12]]


func _ring(from: Transform3D, count: int, at: Vector3, wide: float, deep: float, flare: float) -> Array:
	var roots: Array = []
	for i: int in count:
		var a := TAU * i / count
		var out := Vector3(sin(a), 0, cos(a))
		roots.append([from * (at + Vector3(out.x * wide, 0, out.z * deep)), (from.basis * out * flare + Vector3.DOWN).normalized(), from.basis])
	return roots


func _wind() -> Vector3:
	return Vector3(1.6 + 1.3 * sin(_time * 0.05), 0, 0.8 * sin(_time * 0.031)) - global_basis.z * 0.6


## Adds one place to the stroke: where the far edge is, half its width, and how far in it reaches.
func _stroke(tip: Vector3, half: Vector3, inner: Vector3, most: int = 7) -> void:
	_trail.push_front([tip, half, inner])
	strokes += 1
	if _trail.size() > most:
		_trail.pop_back()


## A blow crosses half a circle in five ticks; without this the stroke would show five corners.
func _smooth(line: Array) -> Array:
	var out: Array = []
	for i: int in line.size() - 1:
		for j: int in 5:
			var at: Array = []
			for c: int in 3:
				var a: Vector3 = line[maxi(i - 1, 0)][c]
				var b: Vector3 = line[i][c]
				var d: Vector3 = line[i + 1][c]
				at.append(b.cubic_interpolate(d, a, line[mini(i + 2, line.size() - 1)][c], j / 5.0))
			out.append(at)
	out.append(line[-1])
	return out


## Runs on through a held blow, so the stroke is gone before the dust is.
func fade(on: bool) -> void:
	if not on and not _trail.is_empty():
		_trail.pop_back()
	var im := _smear_mesh
	im.clear_surfaces()
	if _trail.size() < 3 or not smears:
		return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var line := _smooth(_trail)
	var last := line.size() - 1
	for i: int in last:
		var k0 := float(i) / last
		var k1 := float(i + 1) / last
		var a0: Vector3 = line[i][0]
		var a1: Vector3 = line[i + 1][0]
		var w0: Vector3 = line[i][1] * (1.0 - k0)
		var w1: Vector3 = line[i + 1][1] * (1.0 - k1)
		var in0 := a0.lerp(line[i][2], 0.75 * (1.0 - k0))
		var in1 := a1.lerp(line[i + 1][2], 0.75 * (1.0 - k1))
		for c: Array in [[a0 - w0, 0.0, k0], [a0 + w0, 1.0, k0], [a1 + w1, 1.0, k1], [a0 - w0, 0.0, k0], [a1 + w1, 1.0, k1], [a1 - w1, 0.0, k1],
				[a0, 0.0, k0], [in0, 1.0, k0], [in1, 1.0, k1], [a0, 0.0, k0], [in1, 1.0, k1], [a1, 0.0, k1]]:
			im.surface_set_uv(Vector2(c[1], 0.16 + c[2] * 0.84))
			im.surface_add_vertex(c[0])
	im.surface_end()


## Forearms and hands, for cloth that hangs inside them (Drape).
func _arm_cores(middle: Vector3, fat: float, fingers: float) -> Array:
	var out: Array = []
	for side: String in ["_l", "_r"]:
		var fist: Transform3D = _parts["fist" + side].global_transform
		out.append([_parts["fore" + side].global_position, fist.origin, fat, middle])
		out.append([fist.origin, fist * Vector3(0, -fingers, 0.02), fat, middle])
	return out
