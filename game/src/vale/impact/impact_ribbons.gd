class_name ImpactRibbons
extends MeshInstance3D
## Thin bands that lie in the world, not on the picture: what the iron leaves in the air along the way it really went, the
## wound it opens and the cracks that run out along the ground. Each point of a band has its own birth, so a band is eaten
## away from where it began, and a crack runs.

const MOST: int = 48
const FINE: int = 4             # steps between two ticks: a blow crosses half a circle in five of them

class Band:
	var at: PackedVector3Array = []
	var half: PackedVector3Array = []     # half its width there, and which way that is
	var born: PackedFloat32Array = []     # seconds, on the clock of the ribbons
	var life: float = 0.3
	var tones: Array[Color] = []          # fresh, going, gone
	var pointed: bool = true              # narrow at both ends
	var bound: int = -1                   # id of whoever carries it
	var stood: Vector3 = Vector3.ZERO     # where he was when he got it
	var carried: Vector3 = Vector3.ZERO   # how far he has taken it since

var bands: Array[Band] = []
var clock: float = 0.0
var _im: ArrayMesh = ArrayMesh.new()
var _where: PackedVector3Array = []      # the corners, filled anew each frame
var _tone: PackedColorArray = []
var _uv: PackedVector2Array = []
var _uv2: PackedVector2Array = []


func _init() -> void:
	mesh = _im
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = HeroRig.WIDE
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/vale_ribbon.gdshader")
	material_override = mat


func add(tones: Array[Color], life: float) -> Band:
	var one := Band.new()
	one.tones = tones
	one.life = life
	bands.append(one)
	if bands.size() > MOST:
		bands.pop_front()
	return one


func lay(band: Band, at: Vector3, half: Vector3, after: float = 0.0) -> void:
	band.at.append(at)
	band.half.append(half)
	band.born.append(clock + after)


func draw(delta: float) -> void:
	clock += delta
	bands = bands.filter(func(b: Band) -> bool: return b.born.is_empty() or clock - maxf(b.born[0], b.born[-1]) < b.life)
	_im.clear_surfaces()
	_where.clear()
	_tone.clear()
	_uv.clear()
	_uv2.clear()
	for b: Band in bands:
		if b.at.size() > 1:
			_band(b)
	if _where.is_empty():
		return
	var all: Array = []
	all.resize(Mesh.ARRAY_MAX)
	all[Mesh.ARRAY_VERTEX] = _where
	all[Mesh.ARRAY_COLOR] = _tone
	all[Mesh.ARRAY_TEX_UV] = _uv
	all[Mesh.ARRAY_TEX_UV2] = _uv2
	_im.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, all)


func _band(b: Band) -> void:
	var last := b.at.size() - 1
	var steps := last * FINE
	var run := 0.0
	var was := Vector3.INF
	for i: int in steps + 1:
		var a := mini(i / FINE, last - 1)
		var k := float(i) / FINE - a
		var at := b.at[a].cubic_interpolate(b.at[a + 1], b.at[maxi(a - 1, 0)], b.at[mini(a + 2, last)], k) + b.carried
		var age := (clock - lerpf(b.born[a], b.born[a + 1], k)) / b.life
		var along := float(i) / steps
		var wide := minf(1.0, sin(along * PI) * 1.6) if b.pointed else smoothstep(0.0, 0.25, along)   # the end by the iron keeps its width
		wide *= 0.0 if age < 0.0 or age >= 1.0 else 1.0 - 0.75 * age * age
		var half := b.half[a].lerp(b.half[a + 1], k) * wide
		if was != Vector3.INF:
			run += at.distance_to(was)
		was = at
		var tone := b.tones[0].lerp(b.tones[1], smoothstep(0.0, 0.35, age)).lerp(b.tones[2], smoothstep(0.30, 0.85, age))
		var twice := (2 if i == 0 and not _where.is_empty() else 1)      # one strip for all of them: the seam between two has no width
		for n: int in twice:
			_corner(at - half, tone, age, run, -1.0)
		_corner(at + half, tone, age, run, 1.0)
	_corner(_where[-1], b.tones[2], 1.0, run, 1.0)


func _corner(at: Vector3, tone: Color, age: float, run: float, side: float) -> void:
	_where.append(at)
	_tone.append(tone)
	_uv.append(Vector2(clampf(age, 0.0, 1.0), run))
	_uv2.append(Vector2(side, 0))
