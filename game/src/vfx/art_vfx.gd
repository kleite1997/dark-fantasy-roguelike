class_name ArtVfx
extends Node3D
## 3D effects for animation events of an ArtPuppet character (M1 Art Lab): weapon trails, the weapon
## transformation flash, the Last Rite ritual circle and release, dodge afterimages, hit sparks.
## Effects live in world space (top-level) so they stay where they were cast. They advance on the physics
## tick and freeze in Tactical Mode, and particles use fixed seeds, so captures are reproducible.

signal shake(strength: float)

const SLASH_SHADER: Shader = preload("res://assets/shaders/slash.gdshader")
const RUNE_SHADER: Shader = preload("res://assets/shaders/rune_circle.gdshader")
const GHOST_SHADER: Shader = preload("res://assets/shaders/ghost.gdshader")
const SOUL: Color = Color(0.45, 1.0, 0.9)
const STEEL: Color = Color(1.0, 0.86, 0.62)

## Card that is copied for dodge afterimages (optional).
var card: MeshInstance3D
var card_texture: Texture2D
var _fx: Array[Dictionary] = []
var _seed: int = 1


func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY


## `origin` = character feet, `facing` = horizontal unit vector the character faces.
func play(event_name: String, origin: Vector3, facing: Vector3) -> void:
	facing = Vector3(facing.x, 0.0, facing.z).normalized()
	if facing == Vector3.ZERO:
		facing = Vector3.FORWARD
	var side := facing.cross(Vector3.UP).normalized()
	match event_name:
		"slash_light":
			# overhead vertical arc, tilted toward the camera side so it reads in isometric views
			var b := Basis(facing, Vector3.UP, facing.cross(Vector3.UP)).rotated(facing, deg_to_rad(20.0))
			_arc(Transform3D(b, origin + Vector3.UP * 1.05), 1.05, 1.6, 160.0, -45.0, STEEL, 8, 14)
			_light(origin + Vector3.UP * 1.2 + facing * 0.6, STEEL, 1.4, 2.5, 10)
		"slash_heavy":
			var b := Basis(facing, side, Vector3.UP)
			_arc(Transform3D(b, origin + Vector3.UP * 0.75), 1.4, 2.4, -170.0, 70.0, Color(0.75, 0.95, 1.0), 10, 20)
			_sparks(origin + Vector3.UP * 0.8 + facing * 1.4, Color(0.8, 1.0, 1.0), 26, 3.5)
			_light(origin + Vector3.UP * 0.8 + facing * 1.0, Color(0.7, 0.95, 1.0), 2.5, 4.0, 14)
			shake.emit(0.12)
		"transform", "transform_back":
			var hand := origin + Vector3.UP * 1.05 + facing * 0.35
			_sparks(hand, SOUL, 18, 2.2)
			_light(hand, SOUL, 2.0, 2.5, 14)
		"special_charge":
			_rune(origin + Vector3.UP * 0.03, 2.6, 52)
			_light(origin + Vector3.UP * 1.0, SOUL, 3.0, 6.0, 52, true)
			_wisps(origin, 40)
		"special_release":
			var b := Basis(facing, side, Vector3.UP)
			_arc(Transform3D(b, origin + Vector3.UP * 0.5), 0.5, 3.4, -150.0, 150.0, SOUL, 14, 34)
			_ring(origin + Vector3.UP * 0.05, 30)
			_sparks(origin + Vector3.UP * 0.6 + facing * 1.5, SOUL, 60, 6.0)
			_light(origin + Vector3.UP * 1.0 + facing * 1.0, SOUL, 6.0, 9.0, 30)
			shake.emit(0.35)
		"dodge":
			# one GPU readback per dodge, shared by its afterimages
			var snap := _snapshot()
			if snap != null:
				for k: int in 4:
					_fx.append({"kind": "ghost_spawn", "age": -k * 3, "life": 1, "tex": snap})
		"hurt":
			_sparks(origin + Vector3.UP * 1.1, Color(1.0, 0.35, 0.3), 16, 3.0)
			_light(origin + Vector3.UP * 1.1, Color(1.0, 0.3, 0.25), 1.5, 3.0, 10)
			shake.emit(0.15)


func hit_spark(pos: Vector3, heavy: bool = false) -> void:
	_sparks(pos, Color(1.0, 0.8, 0.5) if not heavy else Color(0.8, 1.0, 1.0), 14 if not heavy else 28, 3.0)


func _physics_process(_delta: float) -> void:
	if TimeService.tactical:
		return
	for i: int in range(_fx.size() - 1, -1, -1):
		var e: Dictionary = _fx[i]
		e["age"] = int(e["age"]) + 1
		var age: int = e["age"]
		if age <= 0:
			continue
		var t := float(age) / float(e["life"])
		match e["kind"]:
			"arc":
				var m: ShaderMaterial = e["mat"]
				var sweep := float(e["sweep"])
				m.set_shader_parameter("head", clampf(age / sweep, 0.0, 1.0) * 1.0 + 0.0)
				m.set_shader_parameter("fade", clampf((age - sweep) / maxf(float(int(e["life"]) - sweep), 1.0), 0.0, 1.0))
			"light":
				var l: OmniLight3D = e["node"]
				var peak := float(e["energy"])
				l.light_energy = peak * (t / 0.5 if bool(e["ramp"]) and t < 0.5 else (1.0 - t) * (1.0 - t))
			"rune":
				var m: ShaderMaterial = e["mat"]
				m.set_shader_parameter("grow", clampf(t * 2.5, 0.0, 1.0))
				m.set_shader_parameter("spin", t * 1.5)
				m.set_shader_parameter("fade", clampf((t - 0.85) / 0.15, 0.0, 1.0))
			"ring":
				var n: Node3D = e["node"]
				var r := 0.4 + 4.0 * sqrt(t)
				n.scale = Vector3(r, 1.0, r)
				(e["mat"] as ShaderMaterial).set_shader_parameter("fade", t)
			"ghost":
				(e["mat"] as ShaderMaterial).set_shader_parameter("fade", t)
			"ghost_spawn":
				_ghost(e["tex"])
		if age >= int(e["life"]):
			if e.has("node"):
				(e["node"] as Node).queue_free()
			_fx.remove_at(i)


# --- builders -------------------------------------------------------------------------------------

func _add(n: Node3D, pos: Vector3) -> void:
	add_child(n)
	n.global_position = pos


func _arc(xf: Transform3D, r0: float, r1: float, a_start: float, a_end: float, color: Color, sweep: int, life: int) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 40
	var inner: Array[Vector3] = []
	var outer: Array[Vector3] = []
	for i: int in n + 1:
		var u := float(i) / n
		var a := deg_to_rad(lerpf(a_start, a_end, u))
		var dir := Vector3(cos(a), sin(a), 0.0)
		inner.append(dir * lerpf(r1 - (r1 - r0) * 0.35, r0, u))  # tapers toward the start
		outer.append(dir * r1)
	for i: int in n:
		var u0 := float(i) / n
		var u1 := float(i + 1) / n
		for v: Array in [[inner[i], u0, 0.0], [outer[i], u0, 1.0], [outer[i + 1], u1, 1.0],
				[inner[i], u0, 0.0], [outer[i + 1], u1, 1.0], [inner[i + 1], u1, 0.0]]:
			st.set_uv(Vector2(float(v[1]), float(v[2])))
			st.add_vertex(v[0])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = SLASH_SHADER
	m.set_shader_parameter("color", color)
	m.set_shader_parameter("head", 0.0)
	mi.material_override = m
	add_child(mi)
	mi.global_transform = xf
	_fx.append({"kind": "arc", "node": mi, "mat": m, "age": 0, "life": life, "sweep": sweep})


func _light(pos: Vector3, color: Color, energy: float, light_range: float, life: int, ramp: bool = false) -> void:
	var l := OmniLight3D.new()
	l.light_color = color
	l.omni_range = light_range
	l.light_energy = 0.0 if ramp else energy
	l.shadow_enabled = false
	_add(l, pos)
	_fx.append({"kind": "light", "node": l, "age": 0, "life": life, "energy": energy, "ramp": ramp})


func _particle_material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_color = color
	return m


func _particles(pos: Vector3, amount: int, life_s: float, color: Color) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.06, 0.06)
	q.material = _particle_material(color)
	p.mesh = q
	p.amount = amount
	p.lifetime = life_s
	p.one_shot = true
	p.explosiveness = 1.0
	p.use_fixed_seed = true
	_seed += 1
	p.seed = _seed
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = g
	_add(p, pos)
	p.emitting = true
	_fx.append({"kind": "particles", "node": p, "age": 0, "life": int(life_s * 60.0) + 10})
	return p


func _sparks(pos: Vector3, color: Color, amount: int, speed: float) -> void:
	var p := _particles(pos, amount, 0.45, color)
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -6.0, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.4


func _wisps(origin: Vector3, amount: int) -> void:
	var p := _particles(origin + Vector3.UP * 0.1, amount, 1.1, SOUL)
	p.explosiveness = 0.3
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = 1.3
	p.emission_ring_inner_radius = 0.9
	p.emission_ring_height = 0.05
	p.direction = Vector3.UP
	p.spread = 10.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 2.2
	p.gravity = Vector3.ZERO
	p.radial_accel_min = -1.5
	p.radial_accel_max = -0.8
	p.tangential_accel_min = 2.0
	p.tangential_accel_max = 3.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.2


func _rune(pos: Vector3, radius: float, life: int) -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(radius * 2.0, radius * 2.0)
	mi.mesh = pm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = RUNE_SHADER
	m.set_shader_parameter("grow", 0.0)
	mi.material_override = m
	_add(mi, pos)
	_fx.append({"kind": "rune", "node": mi, "mat": m, "age": 0, "life": life + 40})


func _ring(pos: Vector3, life: int) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i: int in 65:
		var a := TAU * i / 64.0
		var d := Vector3(cos(a), 0.0, sin(a))
		st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(d * 0.85)
		st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(d * 1.0)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = SLASH_SHADER
	m.set_shader_parameter("color", SOUL)
	m.set_shader_parameter("head", 1.0)
	m.set_shader_parameter("tail", 10.0)
	mi.material_override = m
	_add(mi, pos)
	_fx.append({"kind": "ring", "node": mi, "mat": m, "age": 0, "life": life})


func _snapshot() -> Texture2D:
	if card == null or card_texture == null:
		return null
	var img := card_texture.get_image()
	return ImageTexture.create_from_image(img) if img != null else null


func _ghost(tex: Texture2D) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = card.mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = GHOST_SHADER
	m.set_shader_parameter("tex", tex)
	mi.material_override = m
	add_child(mi)
	var cam := get_viewport().get_camera_3d()
	var xf := card.global_transform
	if cam != null:
		var fwd := cam.global_basis.z
		fwd.y = 0.0
		xf.basis = Basis.looking_at(-fwd.normalized(), Vector3.UP)
	mi.global_transform = xf
	_fx.append({"kind": "ghost", "node": mi, "mat": m, "age": 0, "life": 18})
