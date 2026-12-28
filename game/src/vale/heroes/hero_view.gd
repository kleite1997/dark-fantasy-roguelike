class_name HeroView
extends ValeView
## The Vale with one of the candidate heroes in it instead of Seris.

var rig: HeroRig
var _was: int = -1
var _yaw: float = 0.0
var _behind: float = 0.0      # ticks the body is still behind the game while it catches up
var impact: HitImpact
var _land: Array = []         # the blow that has landed and is still to be shown: [strength, where, way, who it hit]
var _jerks: Dictionary = {}   # foe id -> [way, how hard, seconds]: how the struck take it
var _delta: float = 0.0
var _still: float = 0.0       # seconds the world has been holding its breath


func _make_rig() -> HeroRig:
	return null


## The move the rig should show now.
func _move_now() -> String:
	return ""


func _move_tick() -> float:
	return sim.action_t


func _dress() -> void:
	pass


func _smearing() -> bool:
	return sim.action != ""


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	hero.visible = false
	rig = _make_rig()
	add_child(rig)
	impact = HitImpact.new()
	add_child(impact)
	_yaw = atan2(sim.facing.x, sim.facing.z)
	if Args.has("near"):  # a closer camera must not thin out everyone
		for m: ShaderMaterial in _foe_mats:
			m.set_shader_parameter("thin", Vector3(1.6, 3.0, 0.12))
			m.set_shader_parameter("her_ring", Vector2(0.05, 0.15))


func draw(delta: float, between: float, cam: Camera3D) -> void:
	_delta = delta
	super(delta, between, cam)


func _draw_hero(between: float, cam: Camera3D) -> void:
	super(between, cam)
	hero.visible = false
	var now := hero_at(between)
	_still = 0.0 if sim.t != _was else _still + _delta
	if sim.t != _was:   # the body lives in ticks, not in drawn frames: one for each the game has gone, however many fit in a frame
		var ticked := clampi(sim.t - _was, 1, 6) if _was >= 0 else 1
		_was = sim.t
		var ticks := float(sim.rules["player"]["dash"]["ticks"])
		rig.dashing = clampf(1.0 - (sim.dash_t - 1) / ticks, 0.05, 1.0) if sim.dash_t > 0 else 0.0
		rig.struck = pow(sim.hurt_t / 14.0, 1.5)
		var look := sim.dash_dir if sim.dash_t > 0 else sim.action_face if sim.action != "" else sim.facing
		var from := rig.global_position if rig.global_position.distance_to(now) < 3.0 else now
		for i: int in ticked:
			_yaw = lerp_angle(_yaw, atan2(look.x, look.z), 0.5 if sim.dash_t > 0 else 0.25)
			rig.global_position = from.lerp(now, float(i + 1) / ticked)
			rig.global_basis = Basis(Vector3.UP, _yaw)
			_behind = float(ticked - 1 - i)
			rig.hangs = _behind < 2.0   # down to 30 frames a second the cloth misses nothing
			_dress()
			_tick_rig(sim.terrain.height(rig.global_position.x, rig.global_position.z))
	rig.fade(_smearing())
	_show_impact(cam)


func _tick_rig(floor_y: float) -> void:
	rig.tick(_move_now(), maxf(0.0, _move_tick() - _behind), Vector2(sim.vel.x, sim.vel.z).length(), floor_y)


## Both ends of what he strikes with, or twice the same place if it is his hands.
func _iron() -> Array:
	return [rig.global_position + Vector3.UP, rig.global_position + Vector3.UP]


## Whether what strikes is a beast: its marks are gouges and not cuts.
func _wild() -> bool:
	return false


func _show_impact(cam: Camera3D) -> void:
	var iron := _iron()
	if not _land.is_empty():
		var at: Vector3 = _land[1]
		var way: Vector3 = _land[2]
		if not (_land[3] as Array).is_empty() and iron[0] != iron[1]:   # where the iron is nearest to one of them, on the outside of him
			var least := INF
			for hit: Array in _land[3]:
				var two := Geometry3D.get_closest_points_between_segments(hit[0] + Vector3.UP * 0.3, hit[0] + Vector3.UP * 1.7, iron[0], iron[1])
				if two[0].distance_to(two[1]) < least:
					least = two[0].distance_to(two[1])
					at = two[0] + (two[1] - two[0]).limit_length(0.45)
			if rig._trail.size() > 2 and way != Vector3.ZERO:   # and the way the points really went
				var went: Vector3 = rig._trail[0][0] - rig._trail[2][0]
				if went.length() > 0.15 and went.normalized().dot(way) > -0.35:   # not when he is already pulling it back
					way = went.normalized()
		impact.strike(_land[0], at, way, _wild())
		_land = []
	var bodies: Array = [[rig.global_position, 0.95, 2.9]]
	if impact.level > 0:   # everyone near is kept clear, struck or not: who is about to strike must be seen
		var near := sim.around(sim.pos, 14.0)
		near.sort_custom(func(a: HordeSim.Foe, b: HordeSim.Foe) -> bool: return a.pos.distance_squared_to(sim.pos) < b.pos.distance_squared_to(sim.pos))
		for f: HordeSim.Foe in near.slice(0, HitImpact.MOST - 1):
			bodies.append([f.pos, f.radius + 0.45, 3.4 if f.mass > 2.0 else 2.3])
	impact.draw(_delta, cam, bodies, iron)


## Something landed at `at`, going `way` (nothing: it goes out all round). `struck`: [where, foe id] of each it hit.
func _impact_at(at: Vector3, want: int = HitImpact.HEAVY, way: Vector3 = Vector3.ZERO, struck: Array = []) -> int:
	want = impact.book(want, sim.t)
	if _land.is_empty() or want >= int(_land[0]):
		_land = [want, at, way, struck]
	return want


## One blow that hit, whole: what is seen of it, how the camera takes it, and for how many ticks the world stops.
func _landed(want: int, e: Dictionary, events: Array[Dictionary], at: Vector3) -> int:
	var struck: Array = []
	for one: Dictionary in events:
		if one["e"] == "hit":
			struck.append([one["pos"], one["id"]])
			if one["crit"]:
				want = maxi(want, HitImpact.CRIT)
		elif one["e"] == "slain" and one["kind"] not in ["husk", "cur"]:
			want = HitImpact.LAST   # the blow that ends a big one
	if Args.has("strength"):   # films only: every blow as if it were of this strength
		want = int(Args.get_value("strength"))
	var way: Vector3 = e.get("dir", Vector3.ZERO)
	want = _impact_at(at, want, way, struck)
	shake = maxf(shake, HitImpact.JOLT[want] * (1.12 if _wild() else 0.92))
	shake_way = way
	return impact.stop


## The struck go the way of the blow and come back; while the world stands still they tremble under it.
func _draw_foes(between: float) -> void:
	super(between)
	for id: int in _jerks.keys():
		_jerks[id][2] += _delta if _still < 0.02 else 0.0
		if _jerks[id][2] > 0.6:
			_jerks.erase(id)
	var used := {}
	for f: HordeSim.Foe in sim.foes:
		var mm: MultiMesh = _mobs[f.kind]
		var i: int = used.get(f.kind, 0)
		if i >= mm.instance_count:
			continue
		used[f.kind] = i + 1
		if f.flash > 0:
			var c := mm.get_instance_custom_data(i)
			c.g *= 0.05 * Comfort.flashes   # a paler moment, not a white cut-out
			mm.set_instance_custom_data(i, c)
		if not _jerks.has(f.id):
			continue
		var j: Array = _jerks[f.id]
		var way: Vector3 = j[0]
		var t: float = j[2]
		var bent: float = j[1] * exp(-t * 7.0) * cos(t * 17.0)
		var was := mm.get_instance_transform(i)
		var shiver := way * 0.035 * sin(_still * 190.0) * exp(-_still * 9.0) if _still > 0.02 else Vector3.ZERO
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP.cross(way).normalized(), bent) * was.basis, was.origin + shiver))


func _feel(events: Array[Dictionary]) -> void:
	for e: Dictionary in events:
		if e["e"] != "hit":
			continue
		for f: HordeSim.Foe in sim.foes:
			if f.id == e["id"]:
				var way := f.push.slide(Vector3.UP)
				way = way.normalized() if way.length() > 0.3 else (f.pos - sim.pos).slide(Vector3.UP).normalized()
				if way != Vector3.ZERO:
					_jerks[f.id] = [way, clampf(0.10 + float(e["n"]) * 0.006, 0.12, 0.55) / maxf(1.0, f.mass * 0.45), 0.0]
				break


func _slabs(at: Vector3, many: int = 16) -> void:
	for i: int in many:
		var a := TAU * i / many
		var out := Vector3(sin(a), 0, cos(a))
		_bit(at + out * 0.6 + Vector3.UP * 0.1, out * _rng.randf_range(2.0, 5.0) + Vector3.UP * _rng.randf_range(4.0, 8.5), _rng.randf_range(0.10, 0.25), Color(0.20, 0.19, 0.21) * _rng.randf_range(0.8, 1.15))


func _draw_glints(between: float, cam: Camera3D) -> void:
	super(between, cam)
	if Args.has("near"):
		for i: int in _glints.visible_instance_count:
			var t := _glints.get_instance_transform(i)
			_glints.set_instance_transform(i, Transform3D(t.basis * 0.5, t.origin))


func tell(events: Array[Dictionary]) -> int:
	if Args.has("log"):
		for e: Dictionary in events:
			if e["e"] in ["grave_set", "taken", "grave_home", "grave_down", "grave_shut", "lid_stops", "all_torn", "toll", "seventh", "lost_count", "leapt", "mauled", "fed", "sewn", "hauled", "worn", "shed", "stone", "gored", "slammed", "snared", "wrenched", "cracked", "changed", "howled"]:
				print("EV F%d L%d %s %s" % [Engine.get_process_frames(), sim.t, e["e"], str((e["falls"] as Array).size() if e.has("falls") else e.get("n", e.get("hit", "")))])
	_feel(events)
	return super(events)
