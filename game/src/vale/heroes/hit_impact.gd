class_name HitImpact
extends MeshInstance3D
## What the picture itself does when a blow lands, and the one place that decides how strong a blow may show. Little is left
## to the picture: the place behind them darkens for the great ones only, it gives way a hair where the iron lands, and
## whoever is near is lit from there. All that flies, glows or lies on someone is in the world (ImpactStage). The numbers are
## an ImpactProfile's. It runs in real time, so it goes on while the world holds its breath. A stronger one takes over from a
## weaker, never the other way; the great ones need time before they can come again; and many blows together each show less.

enum { LIGHT = 1, HEAVY = 2, CRIT = 3, SPECIAL = 4, LAST = 5 }

## [how much of its life it stays whole, how steeply it goes after]
const FADE: Dictionary = {"lines": Vector2(0.26, 1.5), "ink": Vector2(0.10, 2.0), "contrast": Vector2(0.12, 2.0), "bend": Vector2(0.02, 3.4), "edge": Vector2(0.06, 3.0)}
const MOST: int = 14          # bodies kept clear of the ink; the shader has as many places
const COMES: float = 0.045     # seconds the dark takes to come: a jump in the light of the whole picture is what hurts the eyes

var level: int = 0
var life: float = 0.0            # seconds since it began
var crowd: float = 0.0           # how much has been landing lately
var stop: int = 0                # ticks the last blow booked is worth
var due: float = 1.0
var much: float = 1.0            # what is left of this one for that
var _mat := ShaderMaterial.new()
var profile: ImpactProfile = ImpactProfile.of(LIGHT, false)   # of the last blow booked
var _shown: ImpactProfile = profile                            # of the one on the picture
var _last: Array[int] = [-9999, -9999, -9999, -9999, -9999, -9999]   # the tick of the last one of this strength or more
var _crowd_at: int = -9999
var _at: Vector3
var _way: Vector3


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
func book(want: int, now: int, wild: bool = false, blow: String = "") -> int:
	while want > LIGHT and now != _last[want] and absi(now - _last[want]) < ImpactProfile.of(want, wild).whole("rest"):
		want -= 1
	var load := crowding(now)
	profile = ImpactProfile.of(want, wild, blow)
	var whole := profile.n("stop")
	stop = maxi(1, roundi(whole))
	due = 1.0
	if want < LAST:   # many in a row must not keep stopping him
		stop = maxi(1, roundi(whole / (1.0 + 0.35 * load)))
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


## Begins to show it, unless something stronger is still in its first half.
func strike(want: int, at: Vector3, way: Vector3) -> void:
	if level > want and life < _shown.n("screen.long") * 0.6:
		return
	level = want
	life = 0.0
	much = due
	_at = at
	_way = way
	_shown = profile


## `bodies`: [feet, how wide, how tall] of whoever must stay to be seen. `iron`: both ends of what he holds.
func draw(delta: float, cam: Camera3D, bodies: Array, iron: Array) -> void:
	visible = false
	if level == 0:
		return
	var u := life / _shown.n("screen.long")
	var came := minf(1.0, (life + delta) / COMES)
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
	var set := {"at": spot / size, "way": way, "wide": _shown.n("screen.wide") * near, "reach": _shown.n("screen.reach") * near,
		"ink": of("ink", u) * came, "contrast": of("contrast", u) * came, "bend": of("bend", u), "edge": of("edge", u) * Comfort.flashes,
		"lines": of("lines", u), "thin": 1.0 - fade(Vector2(0.12, 1.5), u), "age": 1.0 - pow(1.0 - u, 3.0)}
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


func of(what: String, u: float) -> float:
	return _shown.n("screen." + what) * fade(FADE[what], u) * much * Comfort.impact


## Whole at once, held a moment, then away: fast, and slower and slower until there is nothing to cut off.
static func fade(how: Vector2, u: float) -> float:
	return 1.0 if u <= how.x else pow(maxf(0.0, 1.0 - (u - how.x) / (1.0 - how.x)), how.y)
