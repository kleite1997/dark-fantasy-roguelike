class_name Vestiges
extends Node3D
## Shows the Vestiges (Vigil). Each is taken off his own body as it really went, tick by tick, from a little before the stroke to a
## little after. What hangs there is the movement and not him: the iron and the arm that led it, as they were at three moments of the
## stroke, and the way between them. When the last stroke has them made again, it goes through the very same ticks.

const PARTS: Array[String] = ["sword", "upper_r", "fore_r", "fist_r", "upper_l", "fore_l", "fist_l"]
const SWEPT: Array[String] = ["sword", "fore_r"]      # what is seen of the moments before
const FAN: Array[int] = [-2, 1]                # when those are, in ticks from the stroke's first
const BEFORE: int = 9          # ticks of it that are kept from before the iron counts
const AFTER: int = 9           # and from after
const HANGS: int = 5           # the last moment of it that is seen, as long after
const MOST: int = 7            # one more than the rules keep: the first of them may still be going
const COMES: float = 16.0      # ticks it takes to come
const GOES: float = 34.0
const WAITS: float = 0.60      # how whole it is meanwhile

class Trace:
	var node: Node3D
	var bodies: Array[MeshInstance3D] = []
	var fan: Array = []                  # for each moment of FAN, one body for each of SWEPT
	var mat: ShaderMaterial
	var way_mat: ShaderMaterial
	var way: MeshInstance3D
	var nth: int = -1                    # -1: nobody has it
	var frames: Array[Dictionary] = []
	var late: int = 0                    # ticks still to be taken down
	var age: int = 0
	var again: int = -1                  # ticks into being made again; -1: it waits
	var gone: int = -1                   # ticks since it was let go

var _all: Array[Trace] = []
var _past: Array[Dictionary] = []
var _left: int = 0
var dim: float = 1.0


func _init() -> void:
	top_level = true
	for n: int in MOST:
		var one := Trace.new()
		one.node = Node3D.new()
		one.mat = _paint(0.0)
		one.way_mat = _paint(1.0)
		for id: String in PARTS:
			one.bodies.append(_shape(one.mat, one.node))
			one.bodies[-1].set_instance_shader_parameter("keeps", 1.5 if id == "sword" else 0.9)
		for i: int in FAN.size():
			one.fan.append(SWEPT.map(func(id: String) -> MeshInstance3D:
				var was := _shape(one.mat, one.node)
				was.set_instance_shader_parameter("keeps", lerpf(0.5, 1.0, float(i) / FAN.size()) * (1.0 if id == "sword" else 0.6))
				return was))
		one.way = _shape(one.way_mat, one.node)
		one.way.mesh = ArrayMesh.new()
		one.node.visible = false
		add_child(one.node)
		_all.append(one)


func _paint(arc: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/vale_vestige.gdshader")
	mat.set_shader_parameter("arc", arc)
	return mat


func _shape(mat: ShaderMaterial, under: Node3D) -> MeshInstance3D:
	var one := MeshInstance3D.new()
	one.material_override = mat
	one.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	one.custom_aabb = HeroRig.WIDE
	under.add_child(one)
	return one


## How he stands this tick, whichever of his two bodies each part is of. `iron`: both ends of what he strikes with.
func take(bodies: Array[HeroRig], iron: Array, armed: bool) -> void:
	var now := {"iron": iron}
	for id: String in PARTS:
		if id == "sword" and not armed or armed and id.ends_with("_l"):   # with the iron it is his right arm that leads
			continue
		for body: HeroRig in bodies:
			var part := body._parts.get(id) as MeshInstance3D
			if part != null and part.is_visible_in_tree():
				now[id] = [part.mesh, part.global_transform]
				break
	_past.append(now)
	if _past.size() > BEFORE:
		_past.pop_front()
	for one: Trace in _all:
		if one.nth >= 0 and one.late > 0:
			one.frames.append(now)
			one.late -= 1
			if one.late == 0:
				_way_of(one)
				_open_fan(one)


func tell(events: Array[Dictionary]) -> void:
	for e: Dictionary in events:
		match e["e"]:
			"vigil":
				_left = e["ticks"]
			"vestige":
				var one := _spare()
				one.nth = e["nth"]
				one.frames = _past.duplicate()
				one.late = AFTER
				one.age = 0
				one.again = -1
				one.gone = -1
				one.node.visible = false
			"vestige_wakes":
				for one: Trace in _all:
					if one.nth == e["nth"]:
						one.again = 0
			"vestige_gone":
				for one: Trace in _all:
					if one.nth == e["nth"] and one.gone < 0:
						one.gone = 0
			"vigil_over":
				for one: Trace in _all:
					if one.nth >= 0 and one.late > 0:   # it was not even whole yet
						one.nth = -1
						one.late = 0
						one.node.visible = false
					if one.nth >= 0 and one.gone < 0:
						one.again = -1
						one.gone = 0


func _spare() -> Trace:
	var oldest := _all[0]
	for one: Trace in _all:
		if one.nth < 0:
			return one
		if one.nth < oldest.nth:
			oldest = one
	return oldest


## The band the iron went along: its outer third, tick by tick.
func _way_of(one: Trace) -> void:
	var mesh := one.way.mesh as ArrayMesh
	mesh.clear_surfaces()
	var at: PackedVector3Array = []
	var uv: PackedVector2Array = []
	var last := one.frames.size() - 1
	for i: int in last * 4 + 1:
		var a := mini(i / 4, last - 1)
		var k := i / 4.0 - a
		var ends: Array[Vector3] = []
		for s: int in 2:
			var row: Array = range(-1, 3).map(func(n: int) -> Vector3: return one.frames[clampi(a + n, 0, last)]["iron"][s])
			ends.append((row[1] as Vector3).cubic_interpolate(row[2], row[0], row[3], k))
		at.append(ends[0].lerp(ends[1], 0.80))
		at.append(ends[1])
		uv.append(Vector2(float(i) / (last * 4), -1.0))
		uv.append(Vector2(float(i) / (last * 4), 1.0))
	var all: Array = []
	all.resize(Mesh.ARRAY_MAX)
	all[Mesh.ARRAY_VERTEX] = at
	all[Mesh.ARRAY_TEX_UV] = uv
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, all)


func _open_fan(one: Trace) -> void:
	for i: int in FAN.size():
		var then: Dictionary = one.frames[clampi(BEFORE + FAN[i], 0, one.frames.size() - 1)]
		for n: int in SWEPT.size():
			var body: MeshInstance3D = one.fan[i][n]
			var here: Array = then.get(SWEPT[n], [])
			body.visible = not here.is_empty()
			if body.visible:
				body.mesh = here[0]
				body.global_transform = here[1]


## Once a tick of the world.
func tick(left: int) -> void:
	_left = left
	for one: Trace in _all:
		if one.nth < 0 or one.late > 0:
			continue
		one.age += 1
		if one.gone >= 0:
			one.gone += 1
		if one.again >= 0:
			one.again += 1
		if one.gone > GOES or one.again > one.frames.size() + 10:
			one.nth = -1
			one.node.visible = false


func draw(him: Vector3, between: float) -> void:
	for one: Trace in _all:
		if one.nth < 0 or one.late > 0:
			continue
		var there := WAITS * smoothstep(0.0, COMES, one.age + between)
		var wakes := 0.0
		var at := float(BEFORE + HANGS)
		if one.again >= 0:
			var t := one.again + between
			var n := one.frames.size() - 1
			at = clampf(t, 0.0, n)
			wakes = smoothstep(0.0, 6.0, t)
			there = lerpf(WAITS, 1.0, wakes) * (1.0 - smoothstep(n - 3.0, n + 10.0, t))
		elif one.gone >= 0:
			there *= 1.0 - smoothstep(0.0, GOES, one.gone + between)
		elif _left > 0 and _left < 60:   # they are about to go
			there *= 0.72 + 0.28 * sin(_left * 0.55)
		_stand(one, at)
		if one.again >= 0:   # it goes through them, and takes each with it
			for i: int in FAN.size():
				if at >= BEFORE + FAN[i]:
					for body: MeshInstance3D in one.fan[i]:
						body.visible = false
		one.node.visible = there > 0.01
		for mat: ShaderMaterial in [one.mat, one.way_mat]:
			mat.set_shader_parameter("there", there)
			mat.set_shader_parameter("wakes", wakes)
			mat.set_shader_parameter("him", him)
			mat.set_shader_parameter("dim", dim)
			mat.set_shader_parameter("upto", clampf(at / (one.frames.size() - 1), 0.0, 1.0) if one.again >= 0 else 1.0)


func _stand(one: Trace, at: float) -> void:
	var a := clampi(int(at), 0, one.frames.size() - 1)
	var b := mini(a + 1, one.frames.size() - 1)
	for i: int in PARTS.size():
		var here: Array = one.frames[a].get(PARTS[i], [])
		one.bodies[i].visible = not here.is_empty()
		if here.is_empty():
			continue
		var next: Array = one.frames[b].get(PARTS[i], here)
		one.bodies[i].mesh = here[0]
		one.bodies[i].global_transform = (here[1] as Transform3D).interpolate_with(next[1], at - a) if next[0] == here[0] else here[1]
