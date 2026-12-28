class_name HitImpact
extends MeshInstance3D
## What is seen when a blow lands, in five strengths. It is drawn over the picture for a few hundredths of a second, starts
## where the iron meets them and goes the way it was going; the ones who fight are never hidden by it. All of it is there on
## the first frame, and leaves by a curve that is steep at first and never cut off. It runs in real time, so it goes on while
## the world holds its breath. A stronger one takes over from a weaker, never the other way; the great ones need time before
## they can come again; and many blows together each show less: a fight with ten is not ten times as loud.

enum { LIGHT = 1, HEAVY = 2, CRIT = 3, SPECIAL = 4, LAST = 5 }

## By strength. Seconds; picture heights; the most of each; ticks the world stops; how hard the camera takes it; ticks of rest.
## Rest and crowd are counted in ticks of the fight, not in drawn time: how long the world stops hangs on them, and a replay must not change with the frame rate.
const LONG: Array[float] = [0.0, 0.16, 0.30, 0.36, 0.46, 0.62]
const WIDE: Array[float] = [0.0, 0.10, 0.50, 0.55, 0.85, 1.30]
const REACH: Array[float] = [0.0, 0.12, 0.28, 0.32, 0.42, 0.52]
const CUT: Array[float] = [0.0, 0.070, 0.13, 0.17, 0.20, 0.28]
const INK: Array[float] = [0.0, 0.0, 0.62, 0.68, 0.80, 0.87]
const LINES: Array[float] = [0.0, 0.60, 0.95, 1.0, 1.0, 1.0]
const CONTRAST: Array[float] = [0.0, 0.0, 0.50, 0.75, 0.85, 1.0]
const BEND: Array[float] = [0.0, 0.0, 0.006, 0.010, 0.013, 0.018]
const EDGE: Array[float] = [0.0, 0.0, 0.20, 0.35, 0.40, 0.50]
const HOLD: Array[int] = [0, 2, 5, 7, 8, 11]
const JOLT: Array[float] = [0.0, 0.15, 0.40, 0.52, 0.66, 0.82]
const REST: Array[int] = [0, 0, 13, 24, 48, 84]
## [how much of its life it stays whole, how steeply it goes after]
const FADE: Dictionary = {"ink": Vector2(0.16, 2.0), "lines": Vector2(0.26, 1.5), "contrast": Vector2(0.14, 2.0), "bend": Vector2(0.02, 4.0), "edge": Vector2(0.06, 3.0)}
const MOST: int = 14          # bodies kept clear of the ink; the shader has as many places
const WEARS: Vector2 = Vector2(0.12, 1.5)      # when the strokes begin to thin, and how

var level: int = 0
var life: float = 0.0            # seconds since it began
var crowd: float = 0.0           # how much has been landing lately
var stop: int = 0                # ticks the last blow booked is worth
var due: float = 1.0
var much: float = 1.0            # what is left of this one for that
var _mat := ShaderMaterial.new()
var _last: Array[int] = [-9999, -9999, -9999, -9999, -9999, -9999]   # the tick of the last one of this strength or more
var _crowd_at: int = -9999
var _at: Vector3
var _way: Vector3
var _wild: bool
var _count: int = 0


func _init() -> void:
	var m := QuadMesh.new()
	m.size = Vector2(2, 2)
	mesh = m
	_mat.shader = preload("res://assets/shaders/vale_impact.gdshader")
	_mat.render_priority = 126  # one under WallSight
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 16000.0
	visible = false


## A blow landed at this tick of the fight. Says how strong it may show: one that still rests gives way to the next below.
## `stop` is then how many ticks the world holds for it, and `due` how much of it there is left to see, for the crowd.
func book(want: int, now: int) -> int:
	while want > LIGHT and now != _last[want] and absi(now - _last[want]) < REST[want]:
		want -= 1
	var load := crowding(now)
	stop = HOLD[want]
	due = 1.0
	if want < LAST:   # many in a row must not keep stopping him
		stop = maxi(1, roundi(HOLD[want] / (1.0 + 0.35 * load)))
		due = 1.0 / (1.0 + 0.55 * maxf(0.0, load - 0.5))
	if now != _crowd_at:   # two things told of one tick are one blow
		crowd = minf(3.0, load + 0.20 + 0.15 * want)
		_crowd_at = now
	for i: int in range(1, want + 1):
		_last[i] = now
	return want


## What is left at this tick of all that has been landing.
func crowding(now: int) -> float:
	return maxf(0.0, crowd - absi(now - _crowd_at) * 0.018) if now != _crowd_at else crowd


## Begins to show it, unless something stronger is still in its first half. `wild`: the wolf's.
func strike(want: int, at: Vector3, way: Vector3, wild: bool = false) -> void:
	if level > want and life < LONG[level] * 0.6:
		return
	level = want
	life = 0.0
	much = due
	_at = at
	_way = way
	_wild = wild
	_count += 1


## `bodies`: [feet, how wide, how tall] of whoever must stay to be seen. `iron`: both ends of what he holds.
func draw(delta: float, cam: Camera3D, bodies: Array, iron: Array) -> void:
	visible = false
	if level == 0:
		return
	var u := life / LONG[level]
	life += delta
	if u >= 1.0:
		level = 0
		return
	if Comfort.impact <= 0.0 or cam.is_position_behind(_at):
		return
	visible = true
	global_position = cam.global_position
	var size := get_viewport().get_visible_rect().size
	var spot := cam.unproject_position(_at)
	var way := Vector2.ZERO
	if _way != Vector3.ZERO and not cam.is_position_behind(_at + _way * 0.4):
		way = cam.unproject_position(_at + _way * 0.4) - spot
		way = way.normalized() if way.length() > 2.0 else Vector2.ZERO
	# never larger than the fight looks from here, whatever the distance
	var near := clampf(6.5 / maxf(1.0, cam.global_position.distance_to(_at)), 0.55, 1.15)
	var set := {"at": spot / size, "way": way, "wild": 1.0 if _wild else 0.0, "skew": 1.0 if _count % 2 else -1.0, "seed": float(_count % 17), "cross_": 1.0 if level == CRIT else 0.0,
		"wide": WIDE[level] * near, "reach": REACH[level] * near * (1.25 if _wild else 1.12), "cut": CUT[level] * near * (1.15 if _wild else 0.9) * lerpf(0.6, 1.0, much),
		"ink": of("ink", INK, u) * (1.0 if _wild else 0.90), "lines": of("lines", LINES, u), "contrast": of("contrast", CONTRAST, u), "bend": of("bend", BEND, u) * (1.4 if _wild else 0.8), "edge": of("edge", EDGE, u) * Comfort.flashes,
		"thin": 1.0 - fade(WEARS, u) * lerpf(0.7, 1.0, much), "age": 1.0 - pow(1.0 - u, 3.0)}
	for id: String in set:
		_mat.set_shader_parameter(id, set[id])
	var who := PackedVector4Array()
	var tall := PackedFloat32Array()
	for one: Array in bodies.slice(0, MOST):
		who.append(Vector4(one[0].x, one[0].y, one[0].z, one[1]))
		tall.append(one[2])
	_mat.set_shader_parameter("many", who.size())
	who.resize(MOST)
	tall.resize(MOST)
	_mat.set_shader_parameter("who", who)
	_mat.set_shader_parameter("tall", tall)
	_mat.set_shader_parameter("iron_a", iron[0])
	_mat.set_shader_parameter("iron_b", iron[1])


func of(what: String, most: Array[float], u: float) -> float:
	return most[level] * fade(FADE[what], u) * much * Comfort.impact


## Whole at once, held a moment, then away: fast, and slower and slower until there is nothing to cut off.
static func fade(how: Vector2, u: float) -> float:
	return 1.0 if u <= how.x else pow(maxf(0.0, 1.0 - (u - how.x) / (1.0 - how.x)), how.y)
