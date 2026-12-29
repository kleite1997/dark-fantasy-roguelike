class_name Strands
extends MeshInstance3D
## Cloth and hair as loose strips that hang, lag behind, swing past and settle. World space; one mesh for all of them.

class Strip:
	var pts: PackedVector3Array
	var old: PackedVector3Array
	var link: float
	var wide: float
	var tip: float
	var tone: Color
	var side: Vector3   # which way the strip is wide, in the space it hangs from
	var stiff: float

var strips: Array[Strip] = []
var _im: ImmediateMesh = ImmediateMesh.new()


func _init(mat: Material) -> void:
	mesh = _im
	material_override = mat
	top_level = true
	custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)


func add(count: int, long: float, wide: float, tip: float, tone: Color, side: Vector3, stiff: float = 0.0) -> void:
	var s := Strip.new()
	s.pts.resize(count)
	s.old.resize(count)
	s.link = long / (count - 1)
	s.wide = wide
	s.tip = tip
	s.tone = tone
	s.side = side
	s.stiff = stiff
	strips.append(s)


## `roots`: per strip [where it hangs, which way it wants to fall, basis it hangs from]. `cores`: [foot, head, radius] to stay out of.
func tick(roots: Array, cores: Array, floor_y: float, wind: Vector3, first: bool) -> void:
	for n: int in strips.size():
		var s := strips[n]
		var root: Vector3 = roots[n][0]
		var way: Vector3 = roots[n][1]
		if first or s.pts[0].distance_to(root) > 3.0:
			for i: int in s.pts.size():
				s.pts[i] = root + way * s.link * i
				s.old[i] = s.pts[i]
		s.pts[0] = root
		for i: int in range(1, s.pts.size()):
			var p := s.pts[i]
			var v := (p - s.old[i]) * 0.94
			s.old[i] = p
			s.pts[i] = p + v + (Vector3.DOWN * 11.0 + wind * (0.6 + 0.4 * i)) / 3600.0
			s.pts[i] = s.pts[i].lerp(root + way * s.link * i, s.stiff / i)
		for pass_n: int in 4:
			for i: int in range(1, s.pts.size()):
				var d := s.pts[i] - s.pts[i - 1]
				var fix := d.normalized() * (d.length() - s.link)
				s.pts[i] -= fix * (1.0 if i == 1 else 0.5)
				if i > 1:
					s.pts[i - 1] += fix * 0.5
			for i: int in range(1, s.pts.size()):
				for c: Array in cores:
					var near := Geometry3D.get_closest_point_to_segment(s.pts[i], c[0], c[1])
					var off := s.pts[i] - near
					if off.length() < c[2]:
						s.pts[i] = near + off.normalized() * c[2]
				s.pts[i].y = maxf(s.pts[i].y, floor_y + 0.03)


func draw(roots: Array) -> void:
	_im.clear_surfaces()
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for n: int in strips.size():
		var s := strips[n]
		var side := ((roots[n][2] as Basis) * s.side).normalized()
		var last := s.pts.size() - 1
		for i: int in last:
			var w0 := side * lerpf(s.wide, s.tip, pow(float(i) / last, 1.6)) * 0.5
			var w1 := side * lerpf(s.wide, s.tip, pow(float(i + 1) / last, 1.6)) * 0.5
			var a := s.pts[i]
			var b := s.pts[i + 1]
			var normal := (b - a).cross(side).normalized()
			var tall := s.link * (last - i)
			for c: Array in [[a - w0, tall], [a + w0, tall], [b + w1, tall - s.link], [a - w0, tall], [b + w1, tall - s.link], [b - w1, tall - s.link]]:
				_im.surface_set_normal(normal)
				_im.surface_set_color(s.tone)
				_im.surface_set_uv2(Vector2(0.4 + c[1] - (c[0] as Vector3).y, 0))
				_im.surface_add_vertex(c[0])
	_im.surface_end()
