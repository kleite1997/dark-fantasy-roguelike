class_name Morsels
extends MultiMeshInstance3D
## What Soul Devourer takes out of whoever its jaws meet: splinters that go from the wound into its mouth. It keeps none of them for
## long, except a few it cannot get down. Those stay between its ribs until the art is over. Only a picture: the rules gave it the life.

const MOST: int = 18
const KEPT: int = 4            # those that stay
const FLIES: float = 18.0      # ticks from the wound to the throat
const APART: float = 0.4       # between one leaving and the next
const FADES: float = 40.0

var dim: float = 1.0
var _t: float = -1.0           # ticks since the bite; under 0: nothing to show
var _left: float = -1.0        # ticks since they were let go
var _from: Vector3
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = HeroRig.WIDE
	var shard := PrismMesh.new()
	shard.size = Vector3(0.05, 0.17, 0.03)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = shard
	multimesh.instance_count = MOST
	for i: int in MOST:
		multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY * 0.001, Vector3.ZERO))
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/vale_morsel.gdshader")
	material_override = mat


func take(from: Vector3) -> void:
	_from = from
	_t = 0.0
	_left = -1.0
	visible = true


func let_go() -> void:
	if _t >= 0.0 and _left < 0.0:
		_left = 0.0


## `ticks` went by. Where its throat and its breast are now.
func draw(ticks: float, throat: Vector3, breast: Transform3D) -> void:
	if _t < 0.0:
		return
	_t += ticks
	if _left >= 0.0:
		_left += ticks
	if _left > FADES:
		_t = -1.0
		visible = false
		return
	(material_override as ShaderMaterial).set_shader_parameter("dim", dim)
	for i: int in MOST:
		_rng.seed = 97 + i * 31
		var out := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-0.6, 1), _rng.randf_range(-1, 1))
		var k := clampf((_t - i * APART) / FLIES, 0.0, 1.0)
		var there := smoothstep(0.0, 0.2, k)
		var at := (_from + out * 0.34 * smoothstep(0.0, 0.35, k)).lerp(throat, k * k * k)
		var hot := 1.0 - k
		var size := lerpf(1.0, 0.45, k * k)
		if i < KEPT and k >= 1.0:
			var goes := smoothstep(0.0, 26.0, _t - i * APART - FLIES)
			var hangs := breast * Vector3([-0.10, 0.09, -0.03, 0.05][i], [0.10, 0.02, -0.12, -0.20][i] + 0.012 * sin(_t * 0.09 + i * 2.0), 0.24)
			at = throat.lerp(hangs, goes)
			hot = 0.35 + 0.25 * sin(_t * 0.13 + i * 1.7)
			size = 0.55
			there = 1.0 - smoothstep(0.0, FADES, _left)
		elif k >= 1.0:
			there = 0.0
		var turn := Basis.from_euler(out * TAU + Vector3(0.05, 0.08, 0.03) * _t * (1.0 if k < 1.0 else 0.25))
		multimesh.set_instance_transform(i, Transform3D(turn.scaled(Vector3.ONE * maxf(size, 0.001)), at))
		multimesh.set_instance_custom_data(i, Color(there, hot, 0, 0))
