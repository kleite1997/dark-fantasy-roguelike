class_name HeroView
extends ValeView
## The Vale with one of the candidate heroes in it instead of Seris.

var rig: HeroRig
var _was: int = -1
var _yaw: float = 0.0
var _behind: float = 0.0      # ticks the body is still behind the game while it catches up
var impact: HitImpact
var stage: ImpactStage        # what is in the world of an impact; `impact` is what the picture does
var _land: Array = []         # the blow that has landed and is still to be shown: [strength, where, way, who it hit, its profile]
var _jerks: Dictionary = {}   # foe id -> Jerk: how the struck take it
var _drawn: Dictionary = {}   # foe id -> where he was last drawn
var _strokes: int = 0         # places of the stroke already in the wake
var _stroke_t: int = -9
var _claw_t: int = -9         # the same for his bare hands
var _settle: float = 0.0      # what the last blow takes off the shake, a second, beyond what it loses anyway
var _ahead: float = 0.0       # seconds those who were not struck are drawn ahead of the game: only the two of a blow stop dead
var _leads: Dictionary = {}   # foe id -> [metres he is drawn ahead, how far his walk is]
var _breath: float = 0.0      # seconds the stop of the last blow still lasts; a pause is no blow
var _eased: float = 0.0       # the shake `_settle` was meant for: a stronger one from elsewhere goes at its own pace
var _walks: Dictionary = {}   # foe id -> [his walk at the last tick, what a tick adds to it]
var _delta: float = 0.0
var _still: float = 0.0       # seconds the world has been holding its breath

const AHEAD: float = 0.15     # the most of it
const NAILS: int = 8          # as many stay where they struck, for so many seconds
const COOLS: float = 2.6
const THROWN: float = 0.3     # how much of being thrown back a tick gives: a head has weight, it is not elsewhere on the next tick
const EASES: float = 5.0      # metres a second between where the game has someone and where he is drawn


class Jerk:
	var way: Vector3
	var lean: float           # how far he is bent over by it
	var twist: float          # and turned, away from the side it came in on
	var hang: float           # seconds he stays on the iron before he goes
	var from: Vector3         # where he was struck
	var t: float = 0.0


var _boards: Dictionary = {}   # foe id -> what was told of a blow his shield stopped, until it is shown
var _barred: Dictionary = {}   # the same for a while after: no wake goes on behind it
const BARS: int = 14           # ticks
var _iron_was: Array = []      # where the pole was a tick ago
var _touched: Dictionary = {}  # things this stroke has already rung on
var _rang: int = -99           # tick of the last of them
var _stuck: Array = []         # nails that have ended in stone: [where, which way, seconds]
var _spent: MultiMesh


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
	stage = ImpactStage.new(p_sim.terrain as ValeTerrain)
	add_child(stage)
	_spent = _many(ValeFoes.nail(false), hot, NAILS, true)
	_yaw = atan2(sim.facing.x, sim.facing.z)
	if Args.has("near"):  # a closer camera must not thin out everyone
		for m: ShaderMaterial in _foe_mats:
			m.set_shader_parameter("thin", Vector3(1.6, 3.0, 0.12))
			m.set_shader_parameter("her_ring", Vector2(0.05, 0.15))


func draw(delta: float, between: float, cam: Camera3D) -> void:
	_delta = delta
	if shake > _eased + 0.001:
		_settle = 0.0
	shake = maxf(0.0, shake - delta * _settle)
	super(delta, between, cam)
	_eased = shake
	_breath = maxf(0.0, _breath - delta)
	stage.at_night((sim as ValeSim).night_k())
	stage.draw(delta, _drawn)
	_draw_spent(delta)


## A nail that met stone stands in it a while, and then drops out of sight along its own length.
func _draw_spent(delta: float) -> void:
	_stuck = _stuck.filter(func(one: Array) -> bool: return one[2] < COOLS)
	for i: int in _stuck.size():
		var one: Array = _stuck[i]
		one[2] += delta
		var shakes := 0.10 * exp(-float(one[2]) * 9.0) * sin(float(one[2]) * 95.0)      # it quivers where it went in
		var on := Basis.looking_at(-(one[1] as Vector3), Vector3.UP if absf((one[1] as Vector3).y) < 0.95 else Vector3.RIGHT)
		_spent.set_instance_transform(i, Transform3D((on * Basis(Vector3.RIGHT, shakes)).scaled(Vector3.ONE * 1.5), (one[0] as Vector3) + (one[1] as Vector3) * 0.9 * smoothstep(COOLS - 0.5, COOLS, one[2])))
		_spent.set_instance_color(i, Color.WHITE * lerpf(1.0, 0.3, minf(1.0, float(one[2]) / 1.8)))      # it cools
		_spent.set_instance_custom_data(i, Color(0, 0, 0, 0))
	_spent.visible_instance_count = _stuck.size()


var _stood: float = 0.0             # how high the rules had him when he was last drawn


func _draw_hero(between: float, cam: Camera3D) -> void:
	super(between, cam)
	hero.visible = false
	var now := hero_at(between)
	_still = 0.0 if sim.t != _was else _still + _delta
	if sim.t != _was:   # the body lives in ticks, not in drawn frames: one for each the game has gone, however many fit in a frame
		var ticked := clampi(sim.t - _was, 1, 6) if _was >= 0 else 1
		_was = sim.t
		now += _calmed(now)
		var ticks := float(sim.rules["player"]["dash"]["ticks"])
		rig.dashing = clampf(1.0 - (sim.dash_t - 1) / ticks, 0.05, 1.0) if sim.dash_t > 0 else 0.0
		rig.struck = minf(pow(sim.hurt_t / 14.0, 1.5), rig.struck + THROWN * ticked)
		var look := sim.dash_dir if sim.dash_t > 0 else sim.action_face if sim.action != "" else sim.facing
		var from := Vector3(rig.global_position.x, _stood, rig.global_position.z) if rig.global_position.distance_to(now) < 3.0 else now   # the body itself may stand a little lower (Footing)
		for i: int in ticked:
			rig.wants(atan2(look.x, look.z))
			_yaw = lerp_angle(_yaw, atan2(look.x, look.z), 0.5 if sim.dash_t > 0 or _whirls() else 0.25)
			rig.global_position = from.lerp(now, float(i + 1) / ticked)
			_covers = _covers.lerp((now - from).slide(Vector3.UP) * 60.0 / ticked, 0.25 if _shaken > 0 else 1.0)
			rig.global_basis = Basis(Vector3.UP, _yaw)
			_behind = float(ticked - 1 - i)
			rig.hangs = _behind < 2.0   # down to 30 frames a second the cloth misses nothing
			_dress()
			_stood = rig.global_position.y
			_tick_rig(sim.terrain.floor_at(rig.global_position, _stood, 0.6))
			_leave_wake()
	rig.fade(_smearing())
	_show_impact(cam)


var _asked: Vector3                 # where the rules had him a tick ago, and how he got there
var _went: Vector3
var _shaken: int = 0                # ticks since they last threw him back and forth
var _covers: Vector3                # metres a second he is really seen to go
var _off: Vector3                   # how far from there he is drawn


## Running into stone the rules push him out and he goes in again, a few centimetres to and fro every tick. His place in them is
## that; what is seen stands still.
func _calmed(now: Vector3) -> Vector3:
	var went := (now - _asked).slide(Vector3.UP)
	_asked = now
	_shaken -= 1
	if went.dot(_went) < 0.0 and minf(went.length(), _went.length()) > 0.02 and went.length() < 0.25:
		_shaken = 14
	if went.length() > 0.004:
		_went = went
	if _shaken > 0:
		_off = ((rig.global_position - now).slide(Vector3.UP) * 0.85).limit_length(0.12)
	else:
		_off = _off.move_toward(Vector3.ZERO, 0.015)
	return _off


func _tick_rig(floor_y: float) -> void:
	rig.tick(_move_now(), maxf(0.0, _move_tick() - _behind), Vector2(sim.vel.x, sim.vel.z).length(), floor_y)


## How strong the blow he is in the middle of is meant to be: what it leaves in the air hangs on that.
func _weighs() -> int:
	return HitImpact.LIGHT if sim.action == "attack" else HitImpact.HEAVY


## Where the iron, or the claws, really went this tick.
func _leave_wake() -> void:
	if rig.smears:
		return
	var hands := _claws()
	if sim.t - maxi(_stroke_t, _claw_t) > 2:
		_touched.clear()
	for i: int in hands.size():
		_touches([hands[i][2], hands[i][2]], [hands[i][2], hands[i][0]])
		if _behind_a_board(hands[i][0]):
			continue
		stage.trail(ImpactProfile.of(_weighs(), true), hands[i][0], hands[i][1], hands[i][2], true, sim.t - _claw_t > 2, i + 1)
	if not hands.is_empty():
		_claw_t = sim.t
	var pole := _iron()
	var was := _iron_was
	_iron_was = pole
	if rig.strokes == _strokes or rig._trail.is_empty():
		return
	if pole[0] != pole[1] and was.size() == 2:
		_touches(was, pole)
	var one: Array = rig._trail[0]
	if _behind_a_board(one[0]):      # what is behind the wood was never there: the wake ends on it, and a new one begins past it
		_strokes = rig.strokes
		_stroke_t = -9
		return
	var fresh := sim.t - _stroke_t > 2 or rig._trail.size() < 2 or (rig._trail[1][0] as Vector3).distance_to(one[0]) > 2.4
	stage.trail(ImpactProfile.of(_weighs(), _wild()), one[0], one[1], one[2], _wild(), fresh)
	_strokes = rig.strokes
	_stroke_t = sim.t


## What stands there and what he strikes with have met: once for each thing and stroke, where they really touch.
func _touches(was: Array, now: Array) -> void:
	var one := Matter.met(sim.terrain as ValeTerrain, was, now)
	if one.is_empty() or _touched.has(one["which"]) or (one["dir"] as Vector3).y > 0.5:      # the ground has its own
		return
	_touched[one["which"]] = true
	if sim.t - _rang < 4:
		return
	_ring(one["pos"], one["dir"], one["of"], ((now[1] as Vector3) - was[1]) * 60.0)


func _ring(at: Vector3, out: Vector3, of: String, vel: Vector3) -> void:
	_rang = sim.t
	stage.glance(at, out, true, of, vel, 1.0 if _weighs() < HitImpact.HEAVY else 1.6)
	rung.append({"e": "rang", "of": of, "pos": at})


## The rules say that stone was in the way, straight ahead of him. If the iron itself has not told where, it is where its points are nearest
## to that face.
func _on_stone(e: Dictionary) -> void:
	if sim.t - _rang < 10:
		return
	var out: Vector3 = e["dir"]
	var iron := _iron()
	var tip: Vector3 = iron[1]
	var on := tip - out * (tip - (e["pos"] as Vector3)).dot(out)
	_ring(on if iron[0] != iron[1] and on.distance_to(e["pos"]) < 1.2 else e["pos"], out, "stone", rig.global_basis.x * 4.0)


## Whether a place is on the far side of a shield that has just stopped him.
func _behind_a_board(at: Vector3) -> bool:
	for id: int in _barred.keys():
		var e: Dictionary = _barred[id]
		if sim.t - int(e["t"]) > BARS:
			_barred.erase(id)
			continue
		var face: Vector3 = e["dir"]
		var foe := _foe(id)
		var wood := _wood(id)
		var on: Vector3 = (wood[0] as Transform3D).origin if not wood.is_empty() else e["pos"] if foe == null else foe.pos + face * foe.radius * 1.4 + Vector3.UP * 1.15
		var off := at - on
		var deep := -off.dot(face)
		if deep > 0.0 and deep < 2.2 and absf(off.dot(face.cross(Vector3.UP))) < 0.55 + deep * 0.6:
			return true
	return false


## Each hand that is tearing through someone right now: [the points of its claws, half how wide they stand, its wrist].
func _claws() -> Array:
	return []


## Both ends of what he strikes with, or twice the same place if it is his hands.
func _iron() -> Array:
	return [rig.global_position + Vector3.UP, rig.global_position + Vector3.UP]


## Whether what strikes is a beast: its marks are gouges and not cuts.
func _wild() -> bool:
	return false


func _show_impact(cam: Camera3D) -> void:
	var iron := _iron()
	if not _land.is_empty():
		var way: Vector3 = _land[2]
		var vel := way * 9.0
		if rig._trail.size() > 2 and way != Vector3.ZERO:   # the way the points really went
			var went: Vector3 = rig._trail[0][0] - rig._trail[2][0]
			if went.length() > 0.15 and went.normalized().dot(way) > -0.35:   # not when he is already pulling it back
				vel = went * 30.0
				way = went.normalized()
		impact.strike(_land[0], _open_wounds(_land[3], iron, _land[1], vel, _land[4]), way)
		_land = []
	for id: int in _boards:      # stopped, and no blow of his own told of it
		var e: Dictionary = _boards[id]
		if not e.has("shown"):
			var on := _on_the_board(e, [e["pos"], e["pos"]])
			stage.board(ImpactProfile.of(HitImpact.LIGHT, _wild(), "shielded"), on[0], -(on[1] as Vector3) * 6.0, on[1], on[2], id, 1.0)
	_boards.clear()
	var bodies: Array = [[rig.global_position, 0.95, 2.9]]
	if impact.level > 0:   # everyone near is kept clear, struck or not: who is about to strike must be seen
		var near := sim.around(sim.pos, 14.0)
		near.sort_custom(func(a: HordeSim.Foe, b: HordeSim.Foe) -> bool: return a.pos.distance_squared_to(sim.pos) < b.pos.distance_squared_to(sim.pos))
		for f: HordeSim.Foe in near.slice(0, HitImpact.MOST - 1):
			bodies.append([f.pos, f.radius + 0.45, 3.4 if f.mass > 2.0 else 2.3])
	impact.draw(_delta, cam, bodies, iron)


## A wound for each it went through, where the iron is nearest to him and on the outside of him. Says where the first one is.
func _open_wounds(struck: Array, iron: Array, at: Vector3, vel: Vector3, p: ImpactProfile) -> Vector3:
	var places: Array = []
	var stopped := Vector3.INF
	for hit: Array in struck:
		if _boards.has(hit[1]):
			var on := _on_the_board(_boards[hit[1]], iron)
			if _boards[hit[1]].has("shown"):
				continue
			_boards[hit[1]]["shown"] = true
			stage.board(p, on[0], vel, on[1], on[2], hit[1], impact.due)
			stopped = on[0] if stopped == Vector3.INF else stopped
			continue
		var foe := _foe(hit[1])
		var foot: Vector3 = foe.pos if foe != null else hit[0]
		var where := Vector3(foot.x, clampf(at.y, foot.y + 0.5, foot.y + 1.7), foot.z)
		var out := (rig.global_position - foot).slide(Vector3.UP).normalized()
		var gap := foot.distance_to(rig.global_position)
		if iron[0] != iron[1]:
			var two := Geometry3D.get_closest_points_between_segments(foot + Vector3.UP * 0.3, foot + Vector3.UP * (1.7 if foe == null or foe.mass < 2.0 else 2.3), iron[0], iron[1])
			gap = two[0].distance_to(two[1])
			where = two[0]
			var beside := (two[1] - two[0]).slide(Vector3.UP)
			if beside.length() > 0.05:
				out = (out + beside.normalized()).normalized()
		places.append([gap, where + out * (0.30 if foe == null else clampf(foe.radius * 0.75, 0.24, 0.7)), out, int(hit[1]) if foe != null else -2, foot])
	places.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for i: int in mini(places.size(), 4):
		var foe := _foe(places[i][3])
		stage.wound(p if foe == null else p.against(Matter.worn(foe.kind)), places[i][1], vel, places[i][2], _wild(), places[i][3], impact.due * (1.0 if i == 0 else 0.45), i == 0, places[i][4])
	return places[0][1] if not places.is_empty() else stopped if stopped != Vector3.INF else at


## Where on what he holds before him the iron came nearest: [there, the way it faces, his feet].
func _on_the_board(e: Dictionary, iron: Array) -> Array:
	var wood := _wood(e["id"])
	var foe := _foe(e["id"])
	var foot: Vector3 = foe.pos if foe != null else (e["pos"] as Vector3) - (e["dir"] as Vector3) * 0.75 + Vector3.DOWN * 1.15
	if wood.is_empty():
		wood = [Transform3D(Basis((e["dir"] as Vector3).cross(Vector3.UP), Vector3.UP, e["dir"]), (e["pos"] as Vector3) + Vector3.DOWN * 0.2), Vector2(0.34, 0.55)]
	var held: Transform3D = wood[0]
	var half: Vector2 = wood[1]
	var near: Vector3 = iron[1]
	if iron[0] != iron[1]:
		near = Geometry3D.get_closest_points_between_segments(held * Vector3(0, -half.y, 0), held * Vector3(0, half.y, 0), iron[0], iron[1])[1]
	var on := held.affine_inverse() * near
	return [held * Vector3(clampf(on.x, -half.x * 0.85, half.x * 0.85), clampf(on.y, -half.y, half.y), 0), held.basis.z, foot]


## The wood he holds before him, where it is drawn: [the middle of it, half how wide and high]. Empty if he has none that moves by itself.
func _wood(id: int) -> Array:
	return parts.board_of(id) if parts != null else []


func _foe(id: int) -> HordeSim.Foe:
	for f: HordeSim.Foe in sim.foes:
		if f.id == id:
			return f
	return null


## Something landed at `at`, going `way` (nothing: it goes out all round). `struck`: [where, foe id] of each it hit. `blow`:
## its name among the profiles, if it has one of its own.
func _impact_at(at: Vector3, want: int = HitImpact.HEAVY, way: Vector3 = Vector3.ZERO, struck: Array = [], blow: String = "") -> int:
	want = impact.book(want, sim.t, _wild(), blow)
	if _land.is_empty() or want >= int(_land[0]):
		_land = [want, at, way, struck, impact.profile]
	return want


## One blow that hit, whole: what is seen of it, how the camera and the struck take it, and for how many ticks the world stops.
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
	var shut := not struck.is_empty() and struck.all(func(hit: Array) -> bool: return _boards.has(hit[1]))
	_impact_at(at, want, way, struck, "shielded" if shut else str(e.get("id", e.get("e", ""))))
	if shut:
		_barred_by(struck)
	var p := impact.profile
	shake = maxf(shake, p.n("jolt"))
	shake_way = way
	_settle = p.n("settle") - 2.2
	_eased = shake
	_breath = (impact.stop + 3) / 60.0
	for hit: Array in struck:
		_take_it(hit[1], ImpactProfile.of(want, _wild(), "shielded") if _boards.has(hit[1]) else p)
	return impact.stop


## All of a blow has ended on wood.
func _barred_by(_struck: Array) -> void:
	pass


## The struck are held on the iron a moment longer than the world is, and then go: bent over and turned the way of the blow.
func _take_it(id: int, p: ImpactProfile) -> void:
	var f := _foe(id)
	if f == null or not _jerks.has(id):
		return
	var j: Jerk = _jerks[id]
	var heavy := maxf(1.0, f.mass * 0.45)
	j.lean = p.n("recoil.lean") / heavy
	var side := (f.pos - sim.pos).slide(Vector3.UP).normalized().cross(j.way).y      # past him to the left turns him the other way
	if rig._trail.size() > 2:
		var went: Vector3 = rig._trail[0][0] - rig._trail[2][0]
		side = (f.pos - sim.pos).slide(Vector3.UP).normalized().cross(went.normalized()).y
	j.twist = p.n("recoil.twist") * clampf(side * 1.4, -1.0, 1.0) / heavy
	j.hang = p.n("hang") / 60.0 / heavy


## Only the two of a blow stop dead. The rest of the fight goes on through it, drawn a little ahead, and lets the game catch
## up; but never someone who is winding up or striking: when he strikes, and where, must be true.
func _draw_foes(between: float) -> void:
	super(between)
	_ahead = minf(AHEAD, _ahead + _delta) if _still > 0.02 and _breath > 0.0 else maxf(0.0, _ahead - _delta * 0.7)
	var leads := {}
	for id: int in _jerks.keys():
		var j: Jerk = _jerks[id]
		j.t += _delta if _still < 0.02 else 0.0
		if j.t > 0.7:
			_jerks.erase(id)
	_drawn.clear()
	var used := {}
	for f: HordeSim.Foe in sim.foes:
		var mm: MultiMesh = _mobs[f.kind]
		var i: int = used.get(f.kind, 0)
		if i >= mm.instance_count:
			continue
		used[f.kind] = i + 1
		var c := mm.get_instance_custom_data(i)
		c.g *= 0.05 * Comfort.flashes   # a paler moment, not a white cut-out
		var was := mm.get_instance_transform(i)
		was.origin = f.prev.lerp(f.pos, between)
		if _jerks.has(f.id):
			was = _jerked(_jerks[f.id], was, f.windup > 0)
		else:
			var to := Vector3.ZERO
			var step := 0.0
			if _ahead > 0.0 and f.windup == 0 and f.flash == 0 and (not f is ValeSim.Dead or (f as ValeSim.Dead).state != "strike"):
				to = ((f.pos - f.prev) * 60.0 * _ahead).limit_length(0.5)
				step = float(_walks[f.id][1]) * 60.0 * _ahead if _walks.has(f.id) else 0.0
			var lead: Array = _leads.get(f.id, [Vector3.ZERO, 0.0])
			lead = [(lead[0] as Vector3).move_toward(to, _delta * EASES), move_toward(lead[1], step, _delta * 12.0)]
			if lead[0] != Vector3.ZERO or lead[1] != 0.0:
				leads[f.id] = lead
				was.origin += lead[0]
				c.r += lead[1]
		mm.set_instance_custom_data(i, c)
		mm.set_instance_transform(i, was)
		_drawn[f.id] = was.origin
		_drawn_at[f.id] = was
	_leads = leads


## `winds`: he is about to strike all the same. He bends, but stands where he is.
func _jerked(j: Jerk, was: Transform3D, winds: bool = false) -> Transform3D:
	var t := maxf(0.0, j.t - j.hang)
	var give := 1.0 - pow(1.0 - minf(1.0, (j.t + _still * 0.6) / 0.05), 2.0)      # he folds round it at once
	var bent := j.lean * give * exp(-t * 6.0) * cos(t * 13.0)
	var turned := j.twist * give * exp(-t * 5.0) * cos(t * 9.0)
	var at := was.origin
	if not winds and j.from.distance_to(at) < 3.0:
		at = j.from.lerp(at, smoothstep(0.0, 0.09, t))
	if not winds and _still > 0.02:
		at += j.way * 0.03 * sin(_still * 190.0) * exp(-_still * 9.0)
	return Transform3D(Basis(Vector3.UP.cross(j.way).normalized(), bent) * Basis(Vector3.UP, turned) * was.basis, at)


func _feel(events: Array[Dictionary]) -> void:
	var walks := {}
	for f: HordeSim.Foe in sim.foes:
		walks[f.id] = [f.walk, clampf(f.walk - float(_walks[f.id][0]), 0.0, 0.5) if _walks.has(f.id) else 0.0]
	_walks = walks
	for e: Dictionary in events:
		if e["e"] != "hit":
			continue
		var f := _foe(e["id"])
		if f == null:
			continue
		var way := f.push.slide(Vector3.UP)
		way = way.normalized() if way.length() > 0.3 else (f.pos - sim.pos).slide(Vector3.UP).normalized()
		if way == Vector3.ZERO:
			continue
		_begin_jerk(f, way, clampf(0.10 + float(e["n"]) * 0.004, 0.12, 0.35) / maxf(1.0, f.mass * 0.45))


func _begin_jerk(f: HordeSim.Foe, way: Vector3, lean: float) -> void:
	var j := Jerk.new()
	j.way = way
	j.from = _drawn.get(f.id, f.pos)
	j.lean = lean
	_jerks[f.id] = j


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
	var least := 0
	for e: Dictionary in events:
		match e["e"]:
			"stone":
				_on_stone(e)
			"shielded":
				_boards[e["id"]] = e
				_barred[e["id"]] = {"t": sim.t, "pos": e["pos"], "dir": e["dir"]}
				least = 2
			"threw":
				stage.let_go(e["pos"], e["dir"])
			"nail_ends":
				_stuck.append([stage.nail_in(e["pos"], e["dir"]), e["dir"], 0.0])
				if _stuck.size() > NAILS:
					_stuck.pop_front()
			"nail_home":
				if not events.any(func(one: Dictionary) -> bool: return one["e"] == "shielded" and one["id"] == e["id"]):
					var f := _foe(e["id"])
					stage.wound(ImpactProfile.of(HitImpact.HEAVY, false, "nail_home"), e["pos"], (e["dir"] as Vector3) * 14.0, -(e["dir"] as Vector3), false, e["id"] if f != null else -2, 1.0, true, f.pos if f != null else e["pos"])
	return maxi(least, super(events.filter(func(e: Dictionary) -> bool: return e["e"] != "stone")))


## Whether he throws himself from one side to the other faster than he is otherwise seen to turn.
func _whirls() -> bool:
	return false
