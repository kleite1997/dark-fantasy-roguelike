class_name SecondView
extends Node3D
## What is seen of the second that is held (BrokenSecond). The world loses its colour outwards from him and stands; every stroke leaves
## the way its iron really went hanging in the air, a line across whoever it met, pieces that fly a hand's breadth and stop, and now and
## then the Wolf as it was a moment ago. When it lets go all of it burns once, moves again and is gone. It only reads.

const SCARS: int = 14
const WOLVES: int = 5
const BITS: int = 640
const RUNS: float = 26.0          # ticks its edge takes to run out when it lets go
const FAR: float = 24.0           # metres
const FINE: int = 6               # points of a scar for each tick
const PAIN: Array[float] = [0.16, 0.30, 0.50]      # what a body bleeds, by how heavy it is

class Scar:
	var node: MeshInstance3D
	var mat: ShaderMaterial
	var way: Array[Array] = []        # both ends of the iron, tick by tick
	var claw: bool = false
	var nth: int = -1
	var loose: int = -1               # ticks since it was let go

class Shade:
	var node: MeshInstance3D
	var mat: ShaderMaterial
	var age: int = -1
	var loose: int = -1

class Bit:
	var p: Vector3
	var v: Vector3
	var turn: Vector3
	var spin: Vector3
	var s: float
	var c: Color
	var left: float = 1.0             # of its life, once time goes on
	var free: bool = false
	var to_him: float = -1.0          # it is drawn to him: how far along it is
	var from: Vector3

var flow: float = 1.0                # how fast time goes for everything but him
var lost: float = 0.0                # seconds the grass and the banners have to catch up
var dim: float = 1.0
var asleep: bool = true
var _scars: Array[Scar] = []
var _open: Scar                      # the one that is being cut
var _shades: Array[Shade] = []
var _bits: Array[Bit] = []
var _mm: MultiMesh
var _lines: MeshInstance3D           # across everyone the iron met
var _lines_mat: ShaderMaterial
var _pts: PackedVector3Array = []
var _run: PackedVector3Array = []
var _uv: PackedVector2Array = []
var _uv2: PackedVector2Array = []
var _held: MeshInstance3D
var _held_mat := ShaderMaterial.new()
var _lamp := OmniLight3D.new()
var _rng := RandomNumberGenerator.new()
var _second: BrokenSecond
var _k: float = 0.0
var _draws: float = 0.0
var _gathers: float = 0.0
var _seen_radius: float = 0.0
var _cut_seen: int = -1


func _init() -> void:
	top_level = true
	_rng.seed = 5
	for i: int in SCARS:
		var one := Scar.new()
		one.mat = _paint()
		one.node = _shape(one.mat)
		_scars.append(one)
	for i: int in WOLVES:
		var was := Shade.new()
		was.mat = ShaderMaterial.new()
		was.mat.shader = preload("res://assets/shaders/vale_vestige.gdshader")
		was.node = _shape(was.mat)
		_shades.append(was)
	_lines_mat = _paint()
	_lines = _shape(_lines_mat)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	var chip := PrismMesh.new()
	chip.size = Vector3(0.55, 1.5, 0.22)
	var skin := StandardMaterial3D.new()
	skin.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	skin.vertex_color_use_as_albedo = true
	skin.disable_fog = true
	chip.material = skin
	_mm.mesh = chip
	_mm.instance_count = BITS
	_mm.visible_instance_count = 0
	var all := MultiMeshInstance3D.new()
	all.multimesh = _mm
	all.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	all.custom_aabb = HeroRig.WIDE
	add_child(all)
	_held = MeshInstance3D.new()
	var over := QuadMesh.new()
	over.size = Vector2(2, 2)
	_held.mesh = over
	_held_mat.shader = preload("res://assets/shaders/vale_held.gdshader")
	_held_mat.render_priority = 120     # under a blow's own (HitImpact)
	_held.material_override = _held_mat
	_held.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_held.extra_cull_margin = 16000.0
	_held.visible = false
	add_child(_held)
	_lamp.light_color = Color(1.0, 0.10, 0.08)
	_lamp.omni_range = 6.5
	_lamp.light_energy = 0.0
	_lamp.visible = false
	add_child(_lamp)


func _paint() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/vale_scar.gdshader")
	return mat


func _shape(mat: ShaderMaterial) -> MeshInstance3D:
	var one := MeshInstance3D.new()
	one.mesh = ArrayMesh.new()
	one.material_override = mat
	one.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	one.custom_aabb = HeroRig.WIDE
	one.visible = false
	add_child(one)
	return one


## Drawn once while the place loads, too small to be seen, so that nothing has to be made ready in the middle of it.
func warms(at: Vector3) -> Array[Node]:
	var out: Array[Node] = []
	for mat: ShaderMaterial in [_paint(), _shades[0].mat.duplicate()]:
		var speck := _shape(mat)
		speck.mesh = BoxMesh.new()
		(speck.mesh as BoxMesh).size = Vector3.ONE * 0.001
		speck.position = at
		speck.visible = true
		out.append(speck)
	var quad := _held.duplicate() as MeshInstance3D
	quad.visible = true
	add_child(quad)
	out.append(quad)
	return out


# --- what it is told -----------------------------------------------------------------------------------------------

func tell(events: Array[Dictionary], iron: Array) -> void:
	for e: Dictionary in events:
		match e["e"]:
			"second":
				if e["what"] == "holds":
					_clear()
					asleep = false
				elif e["what"] == "lets_go":
					_lets_go(e)
			"held_blow":
				_across(e, iron)
			"suffers":
				_bleeds(e)


func _clear() -> void:
	_bits.clear()
	_open = null
	_cut_seen = -1
	for one: Scar in _scars:
		one.nth = -1
		one.node.visible = false
	for was: Shade in _shades:
		was.age = -1
		was.node.visible = false
	_pts.clear()
	_run.clear()
	_uv.clear()
	_uv2.clear()
	(_lines.mesh as ArrayMesh).clear_surfaces()
	_lines.visible = false
	_draws = 0.0
	_gathers = 0.0


## Where the iron is this tick, if it cuts now. `body`: the wolf, as it stands.
func cuts(iron: Array, now: bool, nth: int, claw: bool, body: HeroRig) -> void:
	if asleep:
		return
	if not now:
		_open = null
		return
	if _open == null or _open.nth != nth:
		for one: Scar in _scars:
			if one.nth < 0:
				_open = one
				break
		if _open == null or _open.nth >= 0 and _open.nth != nth:
			return
		_open.nth = nth
		_open.way.clear()
		_open.claw = claw
		_open.loose = -1
		_open.mat.set_shader_parameter("gone", 0.0)
	_open.way.append(iron.duplicate())
	if _open.way.size() == 4 and nth % 2 == 1:
		_leaves_himself(body)
	if _open.way.size() < 2:
		return
	_draw_scar(_open)
	var tip: Vector3 = iron[1]
	var went := tip - (_open.way[-2][1] as Vector3)
	for i: int in 7:
		_throws(tip.lerp(iron[0], _rng.randf() * 0.4) - went * _rng.randf(), went * _rng.randf_range(6.0, 16.0) + _any() * 2.4, 0.03 + 0.09 * pow(_rng.randf(), 2.0), _shard())


func _shard() -> Color:
	var h := _rng.randf()
	return Color(0.012, 0.006, 0.010) if h < 0.55 else Color(0.34, 0.006, 0.016) if h < 0.85 else Color(0.72, 0.02, 0.03) if h < 0.96 else Color(0.95, 0.50, 0.40)


func _any() -> Vector3:
	return Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1))


## The way of the iron so far: the sheet behind it and the line at its end; three lines if it is a claw.
func _draw_scar(one: Scar) -> void:
	var mesh := one.node.mesh as ArrayMesh
	mesh.clear_surfaces()
	var last := one.way.size() - 1
	var n := last * FINE + 1
	var ends: Array[Vector3] = []
	var holds: Array[Vector3] = []
	for i: int in n:
		var a := mini(i / FINE, last - 1)
		var k := i / float(FINE) - a
		for s: int in 2:
			var row: Array = range(-1, 3).map(func(j: int) -> Vector3: return one.way[clampi(a + j, 0, last)][s])
			(holds if s == 0 else ends).append((row[1] as Vector3).cubic_interpolate(row[2], row[0], row[3], k))
	var all: Array = []
	all.resize(Mesh.ARRAY_MAX)
	var at: PackedVector3Array = []
	var way: PackedVector3Array = []
	var uv: PackedVector2Array = []
	var uv2: PackedVector2Array = []
	for i: int in n:
		var x := float(i) / (n - 1)
		at.append(ends[i].lerp(holds[i], 0.62 if not one.claw else 0.9))
		at.append(ends[i])
		way.append(Vector3.UP)
		way.append(Vector3.UP)
		uv.append(Vector2(x, 0.0))
		uv.append(Vector2(x, 1.0))
		uv2.append(Vector2.ZERO)
		uv2.append(Vector2.ZERO)
	all[Mesh.ARRAY_VERTEX] = at
	all[Mesh.ARRAY_NORMAL] = way
	all[Mesh.ARRAY_TEX_UV] = uv
	all[Mesh.ARRAY_TEX_UV2] = uv2
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, all)
	for finger: float in ([-1.0, 0.0, 1.0] if one.claw else [0.0]):
		at = PackedVector3Array()
		way = PackedVector3Array()
		uv = PackedVector2Array()
		uv2 = PackedVector2Array()
		for i: int in n:
			var x := float(i) / (n - 1)
			var along := (ends[mini(i + 1, n - 1)] - ends[maxi(i - 1, 0)])
			along = along.normalized() if along.length() > 0.0001 else Vector3.UP
			var beside := along.cross((ends[i] - holds[i]).normalized())
			var here := ends[i] + beside * finger * 0.15 - along * absf(finger) * 0.12
			var wide := (0.024 if one.claw else 0.050) * pow(sin(PI * clampf(lerpf(0.02, 0.99, pow(x, 1.5)), 0.0, 1.0)), 1.1) * (0.75 + 0.35 * sin(x * 9.0 + one.nth * 2.0 + finger))
			for s: float in [-1.0, 1.0]:
				at.append(here)
				way.append(along)
				uv.append(Vector2(x, s))
				uv2.append(Vector2(maxf(wide, 0.002), 0.0))
		all[Mesh.ARRAY_VERTEX] = at
		all[Mesh.ARRAY_NORMAL] = way
		all[Mesh.ARRAY_TEX_UV] = uv
		all[Mesh.ARRAY_TEX_UV2] = uv2
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, all)
	one.node.visible = true


## The iron has gone through somebody: the cut stands on him, and what came out of him stands in the air.
func _across(e: Dictionary, iron: Array) -> void:
	var foot: Vector3 = e["pos"]
	var r: float = e["r"]
	var heavy := 0 if r < 0.55 else 1 if r < 0.9 else 2
	var tall: float = [1.35, 1.75, 2.4][heavy]
	var two := Geometry3D.get_closest_points_between_segments(foot + Vector3.UP * 0.45, foot + Vector3.UP * tall, iron[0], iron[1])
	var on := two[0]
	var went: Vector3 = (e["dir"] as Vector3)
	if _open != null and _open.way.size() > 1:
		var real := (_open.way[-1][1] as Vector3) - (_open.way[-2][1] as Vector3)
		if real.length() > 0.05:
			went = real.normalized()
	var nth: int = e["many"]
	went = (went + Vector3.UP * (0.5 if nth % 3 == 1 else -0.4 if nth % 3 == 2 else 0.1)).normalized()      # no two of them on one line
	on.y = clampf(on.y + 0.22 * ((nth % 3) - 1), foot.y + 0.4, foot.y + tall)
	var long := r + 0.55 + 0.12 * nth
	_line(on - went * long, on + went * long, 0.026 + 0.012 * heavy, r + 0.12)
	_lines.visible = true
	for i: int in 14:
		var out := (went * _rng.randf_range(2.0, 7.0) + _any() * 1.7 + Vector3.UP * _rng.randf_range(0.0, 2.2))
		_throws(on + went * r * 0.6, out, _rng.randf_range(0.025, 0.075), Color(0.30, 0.004, 0.012) if _rng.randf() < 0.75 else Color(0.62, 0.012, 0.022))


func _line(from: Vector3, to: Vector3, wide: float, nearer: float) -> void:
	var way := (to - from).normalized()
	var bow := way.cross(Vector3.UP).cross(way) * from.distance_to(to) * 0.05
	var n := 7
	for i: int in n - 1:
		var a := float(i) / (n - 1)
		var b := float(i + 1) / (n - 1)
		var pa := from.lerp(to, a) + bow * sin(PI * a)
		var pb := from.lerp(to, b) + bow * sin(PI * b)
		var wa := wide * maxf(0.06, sin(PI * pow(a, 1.4)))
		var wb := wide * maxf(0.06, sin(PI * pow(b, 1.4)))
		for c: Array in [[pa, a, -1.0, wa], [pa, a, 1.0, wa], [pb, b, -1.0, wb], [pb, b, -1.0, wb], [pa, a, 1.0, wa], [pb, b, 1.0, wb]]:
			_pts.append(c[0])
			_run.append(way)
			_uv.append(Vector2(c[1], c[2]))
			_uv2.append(Vector2(c[3], nearer))
	var all: Array = []
	all.resize(Mesh.ARRAY_MAX)
	all[Mesh.ARRAY_VERTEX] = _pts
	all[Mesh.ARRAY_NORMAL] = _run
	all[Mesh.ARRAY_TEX_UV] = _uv
	all[Mesh.ARRAY_TEX_UV2] = _uv2
	var mesh := _lines.mesh as ArrayMesh
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all)


## The Wolf as it was a moment ago: all of it that is seen, in one piece.
func _leaves_himself(body: HeroRig) -> void:
	if body == null:
		return
	var into: Shade = _shades[0]
	for was: Shade in _shades:
		if was.age < 0:
			into = was
			break
		if was.age > into.age:
			into = was
	var whole := SurfaceTool.new()
	whole.begin(Mesh.PRIMITIVE_TRIANGLES)
	for id: String in body._parts:
		var part := body._parts[id] as MeshInstance3D
		if part == null or part.mesh == null or not part.is_visible_in_tree():
			continue
		for s: int in part.mesh.get_surface_count():
			whole.append_from(part.mesh, s, part.global_transform)
	into.node.mesh = whole.commit()
	into.node.set_instance_shader_parameter("keeps", 1.0)
	into.age = 0
	into.loose = -1
	into.node.visible = true


## Dust, too, that he throws up while nothing else moves.
func throws_up(at: Vector3, v: Vector3, size: float, tone: Color) -> void:
	_throws(at, v * 0.8, size * 0.45, tone)


func _throws(at: Vector3, v: Vector3, size: float, tone: Color) -> Bit:
	if _bits.size() >= BITS:
		_bits.pop_front()
	var one := Bit.new()
	one.p = at
	one.v = v
	one.s = size
	one.c = tone
	one.turn = _any() * PI
	one.spin = _any() * 9.0
	_bits.append(one)
	return one


## It lets go: whatever hung there has all of its speed back at once.
func _lets_go(e: Dictionary) -> void:
	var from: Vector3 = (e["pos"] as Vector3) + Vector3.UP * 0.6
	for one: Scar in _scars:
		one.loose = 0 if one.nth >= 0 else -1
	for was: Shade in _shades:
		was.loose = 0 if was.age >= 0 else -1
	for b: Bit in _bits:
		if b.to_him >= 0.0:
			b.left = 0.0
			continue
		b.free = true
		var out := b.p - from
		b.v = out.normalized() * _rng.randf_range(3.0, 9.0) + _any() * 2.5 + Vector3.UP * _rng.randf_range(0.5, 4.0)
		b.left = _rng.randf_range(0.5, 1.0)
	_draws = 0.0


func _bleeds(e: Dictionary) -> void:
	var r: float = e["r"]
	var at: Vector3 = (e["pos"] as Vector3) + Vector3.UP * _rng.randf_range(0.7, 1.4)
	for i: int in 5 if not e["last"] else 14:
		var one := _throws(at, (e["dir"] as Vector3) * _rng.randf_range(2.0, 8.0) + _any() * 2.6 + Vector3.UP * _rng.randf_range(0.5, 4.0), _rng.randf_range(0.03, 0.08) * (1.0 + r * 0.4), Color(0.34, 0.004, 0.012) if _rng.randf() < 0.7 else Color(0.02, 0.004, 0.008))
		one.free = true
		one.left = _rng.randf_range(0.6, 1.0)


# --- its course ----------------------------------------------------------------------------------------------------

## Once a tick of the rules.
func tick(second: BrokenSecond, him: Vector3, art_tick: int) -> void:
	if asleep:
		return
	_second = second
	const T := 1.0 / 60.0
	var on := second.holds()
	flow = move_toward(flow, 0.0, 1.0 / 22.0) if on else 1.0
	_k = move_toward(_k, 1.0, 1.0 / 34.0) if on else move_toward(_k, 0.0, 1.0 / 7.0)
	if on:
		lost += T * (1.0 - flow)
		_seen_radius = second.radius
	else:
		lost = lerpf(lost, 0.0, 0.07) if lost > 0.02 else 0.0      # the grass makes up for what it missed
	var ends := on and second.phase == "back"
	_gathers = smoothstep(20.0, 100.0, art_tick) if ends else 0.0
	_draws = move_toward(_draws, 1.0 if ends and art_tick > 84 else 0.0, 0.05 if on else 0.2)
	if ends and art_tick > 24 and art_tick < 96 and art_tick % 2 == 0:
		_calls(him)
	var chest := him + Vector3.UP * 0.9
	for b: Bit in _bits:
		if b.to_him >= 0.0:
			b.to_him += T * lerpf(0.8, 2.4, b.to_him)
			var u := minf(1.0, b.to_him)
			b.p = b.from.lerp(chest, u * u) + Vector3.UP * sin(PI * u) * 0.5
			b.turn += b.spin * T
			b.left = 0.0 if u >= 1.0 else 1.0
		elif b.free or not on:
			b.free = true
			b.v.y -= 17.0 * T
			b.v *= 0.985
			b.p += b.v * T
			b.turn += b.spin * T
			b.left -= T * 0.9
			if b.p.y < him.y + 0.02 and b.v.y < 0.0:      # near enough to the ground he stands on
				b.v = Vector3(b.v.x * 0.3, 0.0, b.v.z * 0.3)
				b.spin *= 0.5
		elif b.v.length_squared() > 0.0004:
			b.p += b.v * T
			b.turn += b.spin * T
			b.v *= 0.80      # it is caught
			b.spin *= 0.80
	_bits = _bits.filter(func(b: Bit) -> bool: return b.left > 0.0)
	var alive := on or not _bits.is_empty() or second.since < 60
	for one: Scar in _scars:
		if one.nth < 0 or one.loose < 0:
			continue
		one.loose += 1
		if one.loose > 40:
			one.nth = -1
			one.node.visible = false
	for was: Shade in _shades:
		if was.age < 0:
			continue
		was.age += 1
		if was.loose >= 0:
			was.loose += 1
			if was.loose > 16:
				was.age = -1
				was.node.visible = false
	if not alive:
		_clear()
		asleep = true
		lost = 0.0
		flow = 1.0


## A little of every scar comes off and goes to him.
func _calls(him: Vector3) -> void:
	for i: int in 3:
		var one := _scars[_rng.randi() % SCARS]
		if one.nth < 0 or one.way.is_empty():
			continue
		var b := _throws(one.way[_rng.randi() % one.way.size()][1], Vector3.ZERO, _rng.randf_range(0.02, 0.05), Color(0.70, 0.015, 0.03) if _rng.randf() < 0.7 else Color(0.9, 0.35, 0.28))
		b.from = b.p
		b.to_him = 0.0 if b.p.distance_to(him) > 0.6 else 1.0


func draw(him: Vector3, between: float) -> void:
	RenderingServer.global_shader_parameter_set("held", lost)
	if asleep or _second == null:
		_held.visible = false
		_lamp.visible = false
		_mm.visible_instance_count = 0
		return
	var since := float(_second.since) + between
	var let_go := not _second.holds()
	var runs := clampf(since / RUNS, 0.0, 1.0) if let_go else 1.0
	_held.visible = _k > 0.004 or let_go and runs < 1.0
	_held_mat.set_shader_parameter("centre", _second.centre)
	_held_mat.set_shader_parameter("him", him)
	_held_mat.set_shader_parameter("radius", _seen_radius)
	_held_mat.set_shader_parameter("k", smoothstep(0.0, 1.0, _k))
	_held_mat.set_shader_parameter("draws", _draws)
	_held_mat.set_shader_parameter("wave", FAR * (1.0 - pow(1.0 - runs, 2.2)) if let_go else 0.0)
	_held_mat.set_shader_parameter("runs", (1.0 - runs) * (1.0 - runs) if let_go else 0.0)
	var beat := _gathers * (0.55 + 0.45 * sin(_second.t * 0.21))
	for one: Scar in _scars:
		if one.nth < 0:
			continue
		var at := one.loose + between - one.nth * 0.5 if one.loose >= 0 else -1.0
		one.mat.set_shader_parameter("lit", smoothstep(-1.0, 1.0, at) * (1.0 - smoothstep(3.0, 14.0, at)) if one.loose >= 0 else 0.0)
		one.mat.set_shader_parameter("gone", smoothstep(3.0, 26.0, at) if one.loose >= 0 else 0.0)
		one.mat.set_shader_parameter("beats", beat)
		one.mat.set_shader_parameter("dim", dim)
	_lines_mat.set_shader_parameter("lit", smoothstep(0.0, 2.0, since) * (1.0 - smoothstep(4.0, 12.0, since)) if let_go else 0.0)
	_lines_mat.set_shader_parameter("grows", 1.0 + (1.2 * smoothstep(0.0, 4.0, since) if let_go else 0.0))
	_lines_mat.set_shader_parameter("gone", smoothstep(4.0, 16.0, since) if let_go else 0.0)
	_lines_mat.set_shader_parameter("beats", beat)
	_lines_mat.set_shader_parameter("dim", dim)
	if let_go and since > 17.0:
		_lines.visible = false
	for was: Shade in _shades:
		if was.age < 0:
			continue
		var there := 0.62 * smoothstep(0.0, 5.0, was.age + between)
		if was.loose >= 0:
			there *= 1.0 - smoothstep(0.0, 14.0, was.loose + between)
		was.mat.set_shader_parameter("there", there)
		was.mat.set_shader_parameter("him", him)
		was.mat.set_shader_parameter("dim", dim)
		was.mat.set_shader_parameter("wakes", 0.35 + 0.3 * beat)
	_lamp.position = him + Vector3.UP * 1.1
	var glow := 1.1 * _gathers * (1.0 - 0.75 * _draws) if not let_go else 3.2 * (1.0 - smoothstep(0.0, 22.0, since)) * smoothstep(0.0, 2.0, since)
	_lamp.light_energy = glow
	_lamp.visible = glow > 0.02
	var n := mini(_bits.size(), BITS)
	for i: int in n:
		var b := _bits[i]
		_mm.set_instance_transform(i, Transform3D(Basis.from_euler(b.turn).scaled(Vector3.ONE * b.s * minf(1.0, b.left * 3.0)), b.p))
		_mm.set_instance_color(i, Color(b.c.r * dim, b.c.g * dim, b.c.b * dim))
	_mm.visible_instance_count = n
