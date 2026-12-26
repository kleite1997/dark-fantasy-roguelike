class_name ValeSet
extends HordeSet
## Draws the Vale with the stones, trees and fog of HordeSet, and gives each place a shape that can be told from afar.

func land() -> ValeTerrain:
	return terrain as ValeTerrain


func _sky() -> void:
	super()
	for c: Node in get_children():
		if c is WorldEnvironment:
			(c as WorldEnvironment).environment.fog_density = 0.0125  # further to see: the next place should call


func _is_paved(p: Vector3) -> bool:
	var flat := Vector2(p.x, p.z)
	for spec: Array in [["chapel", 13.0], ["keep", 14.5], ["gate", 13.0], ["rest", 5.0], ["tower", 9.0]]:
		if flat.distance_to(land().place(spec[0])["at"]) < spec[1]:
			return hash(Vector2i(flat)) % 9 != 0
	return land().road_near(flat).x < 2.6 and hash(Vector2i(flat)) % 6 != 0


func _ruin() -> void:
	super()
	var lp := LowPoly.new()  # the chapel's west front: seen from every road that leads to it
	lp.at = Transform3D(Basis.IDENTITY, Vector3(0, -0.4, -10.4))
	lp.arch(10.0, 13.0, 2.4, 5.0, 1.5, 3.0)
	for x: float in [-6.4, 6.4]:
		var tall := 19.0 if x < 0.0 else 11.0
		lp.box(Vector3(x, tall * 0.5, 0), Vector3(3.2, tall, 3.2), Vector3.ZERO, 0.25)
		if x < 0.0:
			lp.cone(Vector3(x, tall, 0), 2.2, 0.05, 8.0, 6)
	_put(lp.mesh(), _wall)


func _places() -> void:
	super()
	for b: Dictionary in terrain.bells:  # a fire at every bell: rest is something seen from the road
		var lp := LowPoly.new()
		lp.paint = Color(0.13, 0.12, 0.13)
		lp.cone(Vector3(0, 0, 0), 0.12, 0.1, 0.8, 5).cone(Vector3(0, 0.75, 0), 0.22, 0.5, 0.35, 7)
		var stand := _put(lp.mesh(), _paint, terrain.grounded(b["pos"] + Vector3(2.4, 0, 1.4)))
		_flame(stand, Vector3(0, 1.0, 0), 0.85, 2.6, 11.0)
	_keep_look()
	_tower_look()
	_orchard_look()
	_graves_look()
	_rest_look()


func _spot(id: String, x: float = 0.0, z: float = 0.0) -> Vector3:
	var at: Vector2 = land().place(id)["at"]
	return terrain.grounded(Vector3(at.x + x, 0, at.y + z))


func _keep_look() -> void:
	var lp := LowPoly.new()
	var o := _spot("keep")
	for c: Array in [[-14, 14, 9.5], [14, 14, 12.0], [14, -14, 17.0], [-14, -14, 8.0]]:
		var p := _spot("keep", c[0], c[1])
		lp.cone(p + Vector3.DOWN * 1.5, 2.9, 2.5, c[2] + 1.5, 8)
		for i: int in 6:  # battlements, some fallen
			if (i + int(c[0])) % 4 != 0:
				var a := TAU * i / 6.0
				lp.box(p + Vector3(sin(a) * 2.3, c[2] + 0.5, cos(a) * 2.3), Vector3(1.1, 1.2, 0.8), Vector3(0, a, 0), 0.1)
	for i: int in 7:
		if i not in [2, 5]:
			lp.box(Vector3(o.x - 11.0 + i * 3.6, o.y + 7.0, o.z - 14.0), Vector3(1.6, 1.2, 1.4), Vector3.ZERO, 0.15)
	lp.at = Transform3D(Basis.IDENTITY, _spot("keep", 0, 14) + Vector3.DOWN * 0.5)
	lp.arch(8.2, 8.0, 2.4, 3.2, 1.6)
	_put(lp.mesh(), _wall)
	var cloth := LowPoly.new()
	cloth.paint = Color(0.42, 0.10, 0.10)
	for x: float in [-7.0, 7.0]:
		cloth.at = Transform3D(Basis.IDENTITY, Vector3(o.x + x, o.y + 1.4, o.z + 15.0))
		cloth.slab(PackedVector2Array([Vector2(-0.8, 3.6), Vector2(0.8, 3.6), Vector2(0.8, 0.6), Vector2(0.3, 0.9), Vector2(0.0, 0.0), Vector2(-0.4, 0.8), Vector2(-0.8, 0.4)]), 0.08)
	_put(cloth.mesh(), _paint)
	for x: float in [-3.6, 3.6]:
		_flame(self, Vector3(o.x + x, o.y + 2.6, o.z + 15.3), 0.6, 2.2, 9.0)


func _tower_look() -> void:
	var lp := LowPoly.new()  # above the climb it goes on, out of reach
	var top := _spot("tower", 0, -5)
	lp.at = Transform3D(Basis.IDENTITY, top)
	for x: float in [-2.6, 2.6]:
		for z: float in [-2.6, 2.6]:
			lp.box(Vector3(x, 14.6, z), Vector3(1.0, 4.4, 1.0), Vector3.ZERO, 0.1)
	lp.box(Vector3(0, 17.2, 0), Vector3(7.4, 0.8, 7.4), Vector3.ZERO, 0.2).cone(Vector3(0, 17.6, 0), 4.6, 0.05, 12.0, 6)
	_put(lp.mesh(), _wall)
	var tongues := LowPoly.new()  # bell clappers hung from the beams
	tongues.paint = Color(0.45, 0.33, 0.16)
	for i: int in 9:
		var p := top + Vector3(-2.4 + (i % 3) * 2.4, 16.6, -2.4 + (i / 3) * 2.4)
		var long := 1.0 + (i * 7 % 5) * 0.3
		tongues.box(p + Vector3.DOWN * long * 0.5, Vector3(0.08, long, 0.08)).cone(p + Vector3.DOWN * (long + 0.4), 0.2, 0.1, 0.45, 5)
	_put(tongues.mesh(), _paint)
	_flame(self, top + Vector3(1.4, 12.75, 1.4), 0.7, 2.6, 12.0)


func _orchard_look() -> void:
	var wood := LowPoly.new()
	for i: int in 9:
		var a := i * 2.4
		var p := _spot("orchard", sin(a) * (5.0 + i * 1.6), cos(a) * (5.0 + i * 1.6))
		wood.at = Transform3D(Basis(Vector3.UP, a * 1.7), p)
		wood.paint = Color(0.2, 0.16, 0.13)
		wood.box(Vector3(0, 2.6, 0), Vector3(0.32, 5.6, 0.32), Vector3(0.03, 0, 0.04), 0.05).box(Vector3(1.0, 5.1, 0), Vector3(2.6, 0.28, 0.28), Vector3.ZERO, 0.04)
		wood.box(Vector3(0.6, 4.5, 0), Vector3(0.16, 1.5, 0.16), Vector3(0, 0, -0.8))
		wood.paint = Color(0.45, 0.4, 0.33)
		wood.box(Vector3(2.0, 4.4, 0), Vector3(0.07, 1.4, 0.07))
		if i % 3 != 1:  # a sack, or an empty bell
			wood.paint = Color(0.36, 0.3, 0.26) if i % 2 == 0 else Color(0.45, 0.33, 0.16)
			wood.cone(Vector3(2.0, 2.3, 0), 0.34, 0.12, 1.4, 6)
	_put(wood.mesh(), _paint)


func _graves_look() -> void:
	var at := _spot("graves")
	var water := PlaneMesh.new()
	water.size = Vector2(62, 62)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.045, 0.06, 0.06)
	m.roughness = 0.12
	m.metallic_specular = 0.7
	var pool := _put(water, m, Vector3(at.x, -5.75, at.z))
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lp := LowPoly.new()  # a drowned nave: arches standing in the water
	for i: int in 4:
		lp.at = Transform3D(Basis(Vector3.UP, 0.5), _spot("graves", -9.0 + i * 5.2, -10.0 - i * 2.8) + Vector3.DOWN * 0.8)
		lp.arch(5.2, 9.0 - i, 1.8, 2.6, 1.0, 1.2 * i)
	_put(lp.mesh(), _wall)
	for i: int in 6:  # corpse candles over the water
		var a := i * 1.9 + 0.4
		_flame(self, Vector3(at.x + sin(a) * 13.0, -5.2, at.z + cos(a) * 13.0), 0.4, 1.7, 8.0, Color(0.42, 0.95, 0.78))


func _rest_look() -> void:
	var lp := LowPoly.new()  # the way in is shut behind her
	lp.at = Transform3D(Basis.IDENTITY, _spot("rest", 0, 14) + Vector3.DOWN)
	lp.arch(9.0, 9.0, 2.2, 4.0, 1.8, 1.0).box(Vector3(0, 2.0, -0.6), Vector3(4.4, 5.0, 1.8), Vector3(0.1, 0, 0), 1.0)
	_put(lp.mesh(), _wall)


## What she dropped: her own mark, planted where she fell, and a thread of light to find it by.
func fallen_mark() -> Node3D:
	var root := Node3D.new()
	var lp := LowPoly.new()
	lp.paint = Color(0.30, 0.20, 0.15)
	lp.box(Vector3(0, 0.95, 0), Vector3(0.09, 2.3, 0.09), Vector3(0.12, 0, 0.16))
	lp.paint = Color(0.72, 0.78, 0.78)
	lp.at = Transform3D(Basis.from_euler(Vector3(0.12, 0, 0.16)), Vector3(-0.17, 2.0, 0.13))
	lp.slab(PackedVector2Array([Vector2(0, 0.1), Vector2(0.55, 0.12), Vector2(1.0, -0.12), Vector2(1.25, -0.6), Vector2(0.85, -0.25), Vector2(0.45, -0.1), Vector2(0, -0.1)]), 0.06)
	lp.at = Transform3D.IDENTITY
	lp.paint = Color(0.62, 0.12, 0.17)  # her ribbon
	lp.slab(PackedVector2Array([Vector2(-0.12, 1.5), Vector2(0.0, 1.55), Vector2(-0.5, 0.95), Vector2(-0.62, 1.05)]), 0.05)
	lp.paint = Color(0.16, 0.15, 0.16)
	for i: int in 7:
		var a := TAU * i / 7.0
		lp.stone(Vector3(sin(a) * 0.55, 0.06, cos(a) * 0.55), Vector3(0.2, 0.15, 0.2), 0.3, i)
	_put(lp.mesh(), _paint, Vector3.ZERO, 0.0, root)
	_flame(root, Vector3(0.1, 0.15, 0.1), 0.95, 2.8, 9.0, Color(0.36, 0.95, 0.78))
	var ray := LowPoly.new()
	ray.cone(Vector3(0, 1.2, 0), 0.07, 0.02, 26.0, 4)
	var light := glow(Color(0.45, 0.95, 0.8))
	light.disable_fog = true
	var beam := _put(ray.mesh(), light, Vector3.ZERO, 0.0, root)
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(root)
	return root


func forget(node: Node3D) -> void:
	_flames = _flames.filter(func(f: Dictionary) -> bool: return not node.is_ancestor_of(f["fire"]))
	node.queue_free()
