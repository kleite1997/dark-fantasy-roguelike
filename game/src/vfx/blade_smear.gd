class_name BladeSmear
extends MeshInstance3D
## Smear for a fast 3D swing: one solid crescent in three flat tones, swept between two markers on the blade.
## Drawn only for the few ticks of the strike. Same shape and colours as the smear in the pixel-art sprites
## (tools/art_pipeline/pixel_render.py), so both styles can be compared fairly.

const TONES: Array[Color] = [Color("17706f"), Color("45dcc6"), Color("ddfff5")]
## How far along the crescent each band keeps the pale tail tone.
const TAIL_ENDS: Array[float] = [0.42, 0.32, 0.18]
const SUBSTEPS: int = 4
const FADE_TICKS: int = 5
const DROP: float = 0.40  # the inner edge is lifted above the blade path: a curtain, readable from a low camera

var _points: Array[Array] = []  # [inner, outer] per tick, world space
var _fade: int = 0
var _im: ImmediateMesh = ImmediateMesh.new()


func _ready() -> void:
	top_level = true
	mesh = _im
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = m


## Call once per tick. While `active`, the crescent grows; afterwards its tail catches up with the blade.
func track(inner: Vector3, outer: Vector3, active: bool) -> void:
	global_transform = Transform3D.IDENTITY
	if active:
		if _fade > 0:
			_points.clear()
			_fade = 0
		_points.append([inner, outer + (outer - inner) * 0.22])
	elif not _points.is_empty():
		_fade += 1
		if _fade > FADE_TICKS:
			_points.clear()
			_fade = 0
	_rebuild()


func _rebuild() -> void:
	_im.clear_surfaces()
	if _points.size() < 2:
		return
	var tail := float(_fade) / (FADE_TICKS + 1)
	var last := (_points.size() - 1) * SUBSTEPS
	var first := int(last * tail)
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(first, last):
		var f0 := float(i - first) / (last - first)
		var f1 := float(i + 1 - first) / (last - first)
		var e0 := _edge(i, f0, tail)
		var e1 := _edge(i + 1, f1, tail)
		var bands: Array[float] = [0.0, 0.34, 0.72, 1.0]
		for b: int in 3:
			var tone := b if f0 >= TAIL_ENDS[b] else (2 if b < 2 else 1)
			_quad(e0[0].lerp(e0[1], bands[b]), e0[0].lerp(e0[1], bands[b + 1]), e1[0].lerp(e1[1], bands[b + 1]),
					e1[0].lerp(e1[1], bands[b]), TONES[tone])
	_im.surface_end()


func _edge(step: int, along: float, tail: float) -> Array[Vector3]:
	var k := mini(step / SUBSTEPS, _points.size() - 2)
	var t := float(step) / SUBSTEPS - k
	var p: Array[Vector3] = []
	for side: int in 2:
		var a: Vector3 = _points[maxi(k - 1, 0)][side]
		var d: Vector3 = _points[mini(k + 2, _points.size() - 1)][side]
		p.append((_points[k][side] as Vector3).cubic_interpolate(_points[k + 1][side], a, d, t))
	var width := pow(along, 0.6) * (1.0 - 0.9 * tail)
	var inner := (p[0] - p[1]) * 0.55 + Vector3.UP * DROP
	return [p[1] + inner * width, p[1]]


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	_im.surface_set_color(color)
	for v: Vector3 in [a, b, c, a, c, d]:
		_im.surface_add_vertex(v)
