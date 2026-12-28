class_name ImpactSpray
extends Node3D
## What flies when iron meets someone: sparks, drops, dust and chips. They leave from where it met him, the way it was going,
## fall, stop at walls and at the ground, and the drops stay there a moment. All real places in the world: turn the camera
## and they are still where they were.

enum { SPARK, DROP, DUST, CHIP, STAIN }

const MOST: Array[int] = [120, 160, 40, 60, 90]
const FALLS: Array[float] = [9.0, 17.0, -0.35, 20.0, 0.0]
const DRAGS: Array[float] = [5.0, 1.2, 3.4, 0.6, 0.0]      # a second: iron dust stops short, a drop flies on
const STAYS: float = 2.6                                  # seconds a drop is seen where it fell

class Bit:
	var p: Vector3
	var v: Vector3
	var size: float
	var tone: Color
	var t: float = 0.0
	var life: float
	var far: float = INF       # level metres it may still go before it meets stone
	var up: Vector3 = Vector3.UP
	var which: float = 0.0

var land: ValeTerrain
var bits: Array = [[], [], [], [], []]        # by kind
var _many: Array[MultiMesh] = []
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(p_land: ValeTerrain) -> void:
	land = p_land
	_dice.seed = 11
	var rod := BoxMesh.new()
	rod.size = Vector3.ONE
	var card := QuadMesh.new()
	card.size = Vector2.ONE * 2.0
	var puff := ShaderMaterial.new()
	puff.shader = preload("res://assets/shaders/vale_puff.gdshader")
	for kind: int in MOST.size():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = kind == DUST
		mm.mesh = card if kind == DUST else rod
		mm.instance_count = MOST[kind]
		mm.visible_instance_count = 0
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = puff if kind == DUST else _plain(kind != SPARK)
		node.custom_aabb = HeroRig.WIDE
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		_many.append(mm)


static func _plain(lit: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL if lit else BaseMaterial3D.SHADING_MODE_UNSHADED
	m.roughness = 0.35 if lit else 1.0      # wet
	return m


## `many` of a kind from `at`, inside `cone` radians round `way`, up to `speed` metres a second.
func throw(kind: int, many: int, at: Vector3, way: Vector3, cone: float, speed: float, size: float, life: float, tones: Array[Color], from: float = 0.05) -> void:
	way = way.normalized() if way.length() > 0.01 else Vector3.UP
	var side := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized()
	var over := side.cross(way)
	for i: int in many:
		var one := Bit.new()
		var turn := _dice.randf() * TAU
		var wide := cone * sqrt(_dice.randf())      # more in the middle than at the edge
		var dir := (way * cos(wide) + (side * cos(turn) + over * sin(turn)) * sin(wide)).normalized()
		one.p = at + (side * _dice.randf_range(-1, 1) + over * _dice.randf_range(-1, 1)) * from
		one.v = dir * speed * lerpf(1.0, _dice.randf_range(0.25, 0.8), minf(1.0, wide / maxf(cone, 0.01)))
		one.size = size * _dice.randf_range(0.6, 1.4)
		one.life = life * _dice.randf_range(0.6, 1.25)
		one.tone = tones[i % tones.size()]
		one.which = _dice.randf()
		if land != null:
			var reach := one.v.slide(Vector3.UP) * one.life      # level: what goes up may come down behind it
			var free := land.stopped_at(one.p, one.p + reach, 0.0)
			if free < 1.0:
				one.far = maxf(0.0, free * reach.length() - (one.size if kind == DUST else 0.0))      # a cloud has a breadth
		_put(kind, one)


func _put(kind: int, one: Bit) -> void:
	var those: Array = bits[kind]
	those.append(one)
	if those.size() > MOST[kind]:
		those.pop_front()


func draw(delta: float) -> void:
	for kind: int in bits.size():
		for one: Bit in bits[kind]:
			_fly(kind, one, delta)
		bits[kind] = (bits[kind] as Array).filter(func(b: Bit) -> bool: return b.t < b.life)
		var mm := _many[kind]
		var n := mini((bits[kind] as Array).size(), MOST[kind])
		for i: int in n:
			_show(kind, mm, i, bits[kind][i])
		mm.visible_instance_count = n


func _fly(kind: int, one: Bit, delta: float) -> void:
	one.t += delta
	if kind == STAIN:
		return
	one.v *= exp(-DRAGS[kind] * delta)
	one.v.y -= FALLS[kind] * delta
	var step := one.v * delta
	one.far -= step.slide(Vector3.UP).length()
	if one.far <= 0.0:      # stone: it goes no further, and runs down
		one.v = Vector3(0, minf(one.v.y, 0.0) * 0.3, 0)
		one.far = INF
		return
	one.p += step
	if land == null or kind == DUST:
		return
	var floor_y := land.floor_at(one.p, one.p.y - step.y, 0.05)      # whatever it was above: a terrace, a step, the ground
	if one.p.y > floor_y:
		return
	one.p.y = floor_y
	match kind:
		DROP:
			one.t = one.life
			var spot := Bit.new()
			var lean := land.slope(one.p.x, one.p.z)
			spot.up = Vector3(-lean.x, 1.0, -lean.y).normalized()
			spot.p = one.p + spot.up * 0.012
			spot.v = one.v.slide(spot.up)
			spot.size = one.size * 1.7
			spot.life = STAYS * _dice.randf_range(0.6, 1.2)
			spot.tone = one.tone * 0.75
			_put(STAIN, spot)
		_:
			one.v = Vector3(one.v.x * 0.45, absf(one.v.y) * 0.30, one.v.z * 0.45)


func _show(kind: int, mm: MultiMesh, i: int, one: Bit) -> void:
	var k := one.t / one.life
	var tone := one.tone
	var s := one.size
	match kind:
		DUST:
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * s * (0.55 + 1.1 * (1.0 - pow(1.0 - k, 2.5)))), one.p))
			mm.set_instance_custom_data(i, Color(one.which, 0, 0))
			mm.set_instance_color(i, Color(tone, k))
			return
		STAIN:
			var way := one.v if one.v.length() > 0.3 else Vector3(sin(one.which * TAU), 0, cos(one.which * TAU))
			var along := way.slide(one.up).normalized()
			s *= 1.0 - smoothstep(0.55, 1.0, k)
			mm.set_instance_transform(i, Transform3D(Basis(one.up.cross(along) * s, one.up * 0.004, along * s * (1.0 + minf(2.2, one.v.length() * 0.35))), one.p))
		CHIP:
			mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(one.which, one.which * 2.0, one.which * 3.0) * (2.0 + 9.0 * one.t)).scaled(Vector3.ONE * s * (1.0 - smoothstep(0.75, 1.0, k))), one.p))
		_:      # drawn out along the way it goes, and shorter as it slows
			var speed := one.v.length()
			var dir := one.v / maxf(speed, 0.01)
			var side := dir.cross(Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT).normalized()
			s *= 1.0 - k * k if kind == SPARK else 1.0
			mm.set_instance_transform(i, Transform3D(Basis(side * s, side.cross(dir) * s, dir * maxf(s, speed * (0.034 if kind == SPARK else 0.020))), one.p))
			if kind == SPARK:      # white iron, ember, soot
				tone = tone.lerp(Color(0.55, 0.13, 0.03), smoothstep(0.15, 0.55, k)).lerp(Color(0.05, 0.02, 0.02), smoothstep(0.6, 1.0, k))
	mm.set_instance_color(i, tone)
