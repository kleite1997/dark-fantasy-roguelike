class_name HitImpact
extends MeshInstance3D
## What is seen when a blow lands, in three strengths. It is drawn over the picture for a few hundredths of a second, starts
## where the iron meets them and goes the way it was going; the ones who fight are never hidden by it. It runs in real time,
## so it goes on while the world holds its breath. A stronger one takes over from a weaker, never the other way, and the
## strongest cannot come twice in quick succession: a combo is not a strobe.

enum { LIGHT = 1, HEAVY = 2, LAST = 3 }

const LONG: Array[float] = [0.0, 0.13, 0.24, 0.46]         # seconds
const WIDE: Array[float] = [0.0, 0.17, 0.46, 1.60]         # picture heights
const CUT: Array[float] = [0.0, 0.085, 0.17, 0.34]
const REST: float = 1.1                                     # seconds before the strongest may come again
const HOLD: Array[int] = [0, 3, 6, 9]                      # ticks the world stops
const JOLT: Array[float] = [0.0, 0.20, 0.48, 0.80]

## Strength of each part through its life: [part of its life, value]. Rows: light, heavy, last.
const INK: Array = [[], [[0, 0.0], [1, 0.0]], [[0, 0.0], [0.14, 0.62], [0.40, 0.50], [1, 0.0]], [[0, 0.0], [0.10, 0.90], [0.42, 0.82], [0.75, 0.30], [1, 0.0]]]
const LINES: Array = [[], [[0, 0.7], [0.25, 0.9], [1, 0.0]], [[0, 0.5], [0.12, 1.0], [0.55, 0.65], [1, 0.0]], [[0, 0.4], [0.09, 1.0], [0.40, 0.80], [0.75, 0.20], [1, 0.0]]]
const CONTRAST: Array = [[], [[0, 0.0], [0.2, 0.35], [1, 0.0]], [[0, 0.0], [0.10, 0.80], [0.5, 0.45], [1, 0.0]], [[0, 0.0], [0.08, 1.0], [0.5, 0.75], [1, 0.0]]]
const BEND: Array = [[], [[0, 0.0], [1, 0.0]], [[0, 0.012], [0.25, 0.004], [1, 0.0]], [[0, 0.022], [0.18, -0.006], [0.45, 0.0], [1, 0.0]]]
const GONE: Array = [[], [[0, 0.0], [0.45, 0.0], [1, 0.9]], [[0, 0.0], [0.5, 0.0], [1, 0.85]], [[0, 0.0], [0.55, 0.0], [1, 0.80]]]

var level: int = 0
var life: float = 0.0            # seconds since it began
var _mat := ShaderMaterial.new()
var _since_last: float = 99.0
var _at: Vector3
var _way: Vector3
var _count: int = 0


func _init() -> void:
	var m := QuadMesh.new()
	m.size = Vector2(2, 2)
	mesh = m
	_mat.shader = preload("res://assets/shaders/vale_impact.gdshader")
	_mat.render_priority = 127
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 16000.0
	visible = false


## Says which strength it was given: the strongest gives way to the next one down while it rests.
func strike(want: int, at: Vector3, way: Vector3) -> int:
	if want == LAST and _since_last < REST:
		want = HEAVY
	if level > want and life < LONG[level] * 0.6:
		return level
	level = want
	life = 0.0
	_at = at
	_way = way
	_count += 1
	if want == LAST:
		_since_last = 0.0
	return want


## `bodies`: [feet, how wide, how tall] of whoever must stay to be seen. `iron`: both ends of what he holds.
func draw(delta: float, cam: Camera3D, bodies: Array, iron: Array) -> void:
	_since_last += delta
	if level == 0:
		visible = false
		return
	var u := life / LONG[level]
	life += delta
	if u >= 1.0 or Comfort.impact <= 0.0 or cam.is_position_behind(_at):
		level = 0 if u >= 1.0 else level
		visible = false
		return
	visible = true
	global_position = cam.global_position
	var size := get_viewport().get_visible_rect().size
	var spot := cam.unproject_position(_at)
	var way := Vector2.ZERO
	if _way != Vector3.ZERO and not cam.is_position_behind(_at + _way * 0.4):
		way = cam.unproject_position(_at + _way * 0.4) - spot
		way = way.normalized() if way.length() > 2.0 else Vector2.ZERO
	_mat.set_shader_parameter("at", spot / size)
	_mat.set_shader_parameter("way", way)
	_mat.set_shader_parameter("wide", WIDE[level])
	_mat.set_shader_parameter("cut", CUT[level])
	_mat.set_shader_parameter("age", u)
	_mat.set_shader_parameter("seed", float(_count % 17))
	_mat.set_shader_parameter("ink", curve(INK[level], u) * Comfort.impact)
	_mat.set_shader_parameter("lines", curve(LINES[level], u) * Comfort.impact)
	_mat.set_shader_parameter("contrast", curve(CONTRAST[level], u) * Comfort.impact)
	_mat.set_shader_parameter("bend", curve(BEND[level], u) * Comfort.impact)
	_mat.set_shader_parameter("gone", curve(GONE[level], u))
	var who := PackedVector4Array()
	var tall := PackedFloat32Array()
	for one: Array in bodies.slice(0, 7):
		who.append(Vector4(one[0].x, one[0].y, one[0].z, one[1]))
		tall.append(one[2])
	_mat.set_shader_parameter("many", who.size())
	who.resize(7)
	tall.resize(7)
	_mat.set_shader_parameter("who", who)
	_mat.set_shader_parameter("tall", tall)
	_mat.set_shader_parameter("iron_a", iron[0])
	_mat.set_shader_parameter("iron_b", iron[1])


static func curve(keys: Array, u: float) -> float:
	for i: int in range(1, keys.size()):
		if u <= keys[i][0]:
			var a: Array = keys[i - 1]
			return lerpf(a[1], keys[i][1], smoothstep(a[0], keys[i][0], u))
	return keys[-1][1]
