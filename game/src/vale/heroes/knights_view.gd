class_name KnightsView
extends PiercedView
## One of the new knights in the Vale, man by day and wolf by night: walking, running, the change (BodyChange). Only the Reeve
## (ReeveSim) has blows of his own; the others stand there in a fight.

const NEAR: float = 6.0         # metres: from further off it was thrown
var _held_up: float = 0.0       # how far something in his way keeps him from going where he wants
var who: String
var change: BodyChange
var _shroud: MeshInstance3D       # black fire round him while he changes, and when he means it
var _shroud_mat: ShaderMaterial
var _fire: float = 0.0
var _lean: Vector3
var _moon: float = 0.0
var _ready_t: int = 0             # ticks he keeps his guard up after a fight
var _links: MultiMesh             # the chain while it is thrown
var _weight: MeshInstance3D
var _reel_to: Vector3             # where its end is


var _barred_at: float = -1.0      # tick of the blow under way whose pose lies against a shield; -1 none is in its way
var _springs_at: int = 0          # on which it lets go of the wood
var _barred_in: Array = []        # and which blow that is
var _pole_was: Array = []
static var _iron_map := IronMap.new()
var _pole_ere: Array = []         # and the tick before that
const GIRTH: float = 0.06      # of the pole and its prongs beside its middle
const SPARE: float = 0.14      # and as much again while the blow is still coming: he and the shield both move before it is there
const OVER: float = 0.45       # above the lid is his bowed head: a blow the rules say was stopped does not go through that either
const BOARD: Vector3 = Vector3(0.58, 0.90, 0.48)      # half how wide a shield is, how far down and up from its middle
const CLINGS: int = 2             # ticks the iron stays on the wood,
const SPRINGS: float = 7.0        # and takes to spring back off it; then he takes it back into his guard
const RECOILS: float = 3.4        # ticks of the blow it springs back


func _init(p_who: String) -> void:
	who = p_who


func _make_rig() -> HeroRig:
	man = HeroBare.new(who == "bare_more") if who.begins_with("bare") else HeroReeve.new() if who == "reeve" else HeroMartyr.new() if who == "martyr" else HeroVigil.new() if who == "vigil" else HeroGleaner.new()
	return man


func _make_hound() -> HeroRig:
	return WolfReeve.new() if who == "reeve" else WolfGleaner.new() if who == "gleaner" else WolfVigil.new()


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	blade = [Color(1.0, 0.90, 0.92), Color(0.74, 0.08, 0.22), Color(0.17, 0.04, 0.17)] if who != "gleaner" else [Color(1.0, 0.95, 0.84), Color(0.80, 0.34, 0.10), Color(0.22, 0.07, 0.05)]
	blood = blade
	change = BodyChange.new(man, hound)
	change.weapon = _carry
	var land := sim.terrain as ValeTerrain
	var step: float = sim.rules["player"]["step_up"]
	for one: HeroRig in [man, hound]:
		one.footing.ground = func(p: Vector3, forward: Vector3, feet: float) -> Array: return land.footing(p, forward, feet + step)
		one.footing.under = func(p: Vector3) -> float: return land.floor_at(p, p.y, step)
	if who != "reeve":
		return
	man.smears = false      # the stage draws where the iron has been
	hound.smears = false
	_shroud_mat = ShaderMaterial.new()
	_shroud_mat.shader = preload("res://assets/shaders/vale_aura.gdshader")
	_shroud = MeshInstance3D.new()
	_shroud.mesh = HeroMartyr.shell()
	_shroud.material_override = _shroud_mat
	_shroud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shroud.custom_aabb = HeroRig.WIDE
	add_child(_shroud)
	_links = _many(HeroReeve._link(0, 9), man._mat, 90)
	_weight = MeshInstance3D.new()
	_weight.mesh = HeroReeve._link(9, 9)
	_weight.material_override = man._mat
	add_child(_weight)
	_weight.visible = false


## How much of the black fire there is now. In the change it climbs with every limb and is blown out by the howl.
func _burning() -> float:
	if sim.turn_t > 0:
		var at := float(_turn_at())
		return smoothstep(4.0, 40.0, at) * (1.0 - smoothstep(150.0, 185.0, at)) if me().wants_beast() else smoothstep(4.0, 30.0, at) * (1.0 - smoothstep(110.0, 160.0, at))
	if who != "reeve":
		return 0.0
	var s := me()
	if s.busy() or s.dark_t > 0:
		return 0.9
	if s.beast:
		return 0.30 * smoothstep(0.7, 1.0, s.heat) + (0.25 if s.action in ["leap", "maul", "wheel"] else 0.65 if s.action == "hew" else 0.40 if s.action == "attack" and (s as ReeveSim).forked else 0.0)
	var much := 0.55 * smoothstep(0.35, 1.0, s.stir)
	if s.action == "heavy_attack" and s.action_t < s.action_hit + 6 or s.action in ["skewer", "drive"]:
		much = maxf(much, 0.75)
	return much


func _tick_shroud() -> void:
	if _shroud == null:
		return
	_fire = lerpf(_fire, _burning(), 0.18)
	_shroud.visible = _fire > 0.02
	_lean = _lean.lerp((sim.vel * -0.11).limit_length(1.0), 0.10)
	var low := rig.chest * Vector3(0, 0.4, 0) if rig.chest.origin != Vector3.ZERO else sim.pos
	var wide := 1.12 if rig == hound or _changing() else 1.0
	_shroud.global_transform = Transform3D(Basis.from_scale(Vector3(wide, clampf((low.y - rig.global_position.y) / 1.6, 0.78, 1.1), wide)), Vector3(lerpf(rig.global_position.x, low.x, 0.5), rig.global_position.y - 0.05, lerpf(rig.global_position.z, low.z, 0.5)))
	_shroud_mat.set_shader_parameter("left", _fire)
	_shroud_mat.set_shader_parameter("now", sim.t / 60.0)
	_shroud_mat.set_shader_parameter("k", 0.20 + 0.42 * _fire)
	_shroud_mat.set_shader_parameter("lean", _lean + Vector3(0.10 * sin(sim.t * 0.031), 0, 0.06 * sin(sim.t * 0.043)))


## True while he is neither one nor the other.
func _changing() -> bool:
	return sim.turn_t > 0 and _turn_at() < BodyChange.OVER


func _wear(beast: bool) -> void:
	var next: HeroRig = hound if beast else man
	if _changing():
		rig = next   # both are being drawn; which one leads makes no difference to the picture
		return
	if man.get("bare") or hound.get("bare"):
		change.finish(beast)
		rig = next
		return
	super(beast)


## A blow of his that ends on a shield: the body stops with it. What it does in the rules goes on as it was, so the next blow comes
## when it always came.
func _barred_by(_struck: Array) -> void:
	if who != "reeve" or sim.action not in ["attack", "heavy_attack", "hew"]:
		return
	if not _is_barred():
		_barred_at = sim.action_t
		_barred_in = [sim.action, sim.combo]
	_springs_at = sim.action_t + CLINGS


func _is_barred() -> bool:
	if _barred_at >= 0.0 and ([sim.action, sim.combo] != _barred_in or sim.action_t < int(_barred_at)):
		_barred_at = -1.0
	return _barred_at >= 0.0


## The rules count a swing on one tick, and by then the pole may be past the wood. So it is looked at as it comes: if on the next tick it
## would be through a shield that is held up, it goes no further.
func _look_for_boards() -> void:
	var pole: Array = _iron()
	var was := _pole_was
	var ere := _pole_ere
	_pole_ere = was
	_pole_was = pole
	if _is_barred() and sim.action_t <= _springs_at and _through_any(pole):      # it was a guess: back to where it only touches
		_barred_at -= 0.5
	if who != "reeve" or pole[0] == pole[1] or was.is_empty() or ere.is_empty() or _is_barred() or sim.action not in ["attack", "heavy_attack", "hew"]:
		return
	var hit := me().action_hit
	if sim.action_t < hit - 5 or sim.action_t > hit:
		return
	for i: int in 9:      # a tick of a swing is a metre and more, and it is still gaining speed: where it was measured (IronMap) that is known, else it is guessed
		var on := i * 0.125
		var way := _iron_map.goes(_move_now(), sim.action_t, on)
		var then := [_on_from(ere[0], was[0], pole[0], on), _on_from(ere[1], was[1], pole[1], on)]
		if not way.is_empty():
			var his := Basis(Vector3.UP, atan2(sim.action_face.x, sim.action_face.z))
			then = [(pole[0] as Vector3) + his * (way[0] as Vector3), (pole[1] as Vector3) + his * (way[1] as Vector3)]
		if not _through_any(then, SPARE):
			continue
		_barred_at = sim.action_t + maxf(0.0, on - 0.125)
		_barred_in = [sim.action, sim.combo]
		_springs_at = hit + CLINGS
		return


## Where something that was here on three ticks will be, part of a tick on.
static func _on_from(ere: Vector3, was: Vector3, now: Vector3, on: float) -> Vector3:
	return now + (now - was) * on + (now - was * 2.0 + ere) * on * (on + 1.0) * 0.5


## Whether a pole that lies so would be through a shield someone near holds against him.
func _through_any(pole: Array, spare: float = 0.0) -> bool:
	for f: HordeSim.Foe in sim.around(sim.pos, 4.0):
		var d := f as ValeSim.Dead
		if d == null or d.dead or (sim as ValeSim)._shielded(d).is_empty():
			continue
		var face := Vector3(d.face.x, 0, d.face.y)
		var wood := _wood(d.id)
		if wood.is_empty():
			wood = [Transform3D(Basis(face.cross(Vector3.UP), Vector3.UP, face), d.pos + face * d.radius * 1.4 + Vector3.UP * (1.15 + (BOARD.z - BOARD.y) * 0.5)), Vector2(BOARD.x, (BOARD.y + BOARD.z) * 0.5)]
		if through_board(pole, wood[0], (wood[1] as Vector2) + Vector2.ONE * (GIRTH + spare), OVER):
			return true
	return false


## Whether a pole, from his hand to its points, is past the wood of a shield there.
static func through_board(pole: Array, held: Transform3D, half: Vector2, over: float = 0.0) -> bool:
	var to := held.affine_inverse()
	var a: Vector3 = to * (pole[0] as Vector3)
	var b: Vector3 = to * (pole[1] as Vector3)
	if b.z >= 0.0:
		return false
	var on := a.lerp(b, a.z / (a.z - b.z)) if a.z > 0.0 else a
	return absf(on.x) < half.x and on.y > -half.y and on.y < half.y + over


func _move_tick() -> float:
	if not _is_barred():
		return super()
	return _barred_at - RECOILS * (1.0 - pow(1.0 - clampf((sim.action_t - _springs_at) / SPRINGS, 0.0, 1.0), 2.2))


func _leave_wake() -> void:
	_look_for_boards()
	if _is_barred() and sim.action_t > _barred_at:
		_strokes = rig.strokes
		_stroke_t = -9
	else:
		super()


func _move_now() -> String:
	if _is_barred() and sim.action_t > _springs_at + SPRINGS:
		return ""
	var s := sim as ReeveSim
	if s != null and s._by_itself() and s.turn_t == 0:
		return ""      # drawn as part of how it runs (Bound)
	if s != null and s.beast and s.forked and s.action == "attack" and s.turn_t == 0:
		return ["reave_a", "reave_a", "reave_b", "reave_c"][s.combo]
	return super()


func _smearing() -> bool:
	var move := _move_now()
	if rig is WolfReeve and WolfReeve.FORKED.has(move):
		return sim.action_t >= WolfReeve.FORKED[move].x and sim.action_t <= WolfReeve.FORKED[move].y
	return super()


func _dress() -> void:
	super()
	# his legs go by what he covers, not by what he wants: against a wall they would take a step that never ends
	var wants := Vector3(sim.vel.x, 0, sim.vel.z)
	var stopped := _shaken > 0 or sim.action == "" and _covers.length() < wants.length() * 0.8
	_held_up = move_toward(_held_up, 1.0 if stopped else 0.0, 0.25 if stopped else 0.1)
	rig.set("going", wants.lerp(_covers.limit_length(wants.length()), _held_up) + rig.global_basis.z * 0.001)   # never quite nothing: then he would take it from the rules
	if who == "reeve":
		var busy := sim.action != "" or (sim as ValeSim).hunted()
		_ready_t = 90 if busy else maxi(0, _ready_t - 1)
		man.sheathed = _ready_t == 0 and not Args.has("ready")
		(hound as WolfReeve).vault = (sim as ReeveSim).vault if sim is ReeveSim else null
		if sim.action != "" and not (sim as ReeveSim)._by_itself():
			(hound as WolfReeve).wary = 32
		_throw_chain()
		var moon := 1.0 if me().beast and sim.turn_t == 0 else 0.0   # in the dark its outline catches the moon, or nobody could follow it
		if not is_equal_approx(moon, _moon):
			_moon = move_toward(_moon, moon, 0.02)
			hound._mat.set_shader_parameter("cold", lerpf(0.22, 3.6, _moon))
			hound._mat.set_shader_parameter("own", lerpf(0.34, 0.66, _moon))
			for d: Array in (hound as WolfReeve).drapes:
				(d[0] as Drape).look("cold", lerpf(0.25, 2.2, _moon))
	elif not me().beast:
		man.sheathed = not Args.has("ready")   # he has no way of drawing it
	if sim.turn_t > 0 and _turn_at() < me().howl and sim.t % 2 == 0:  # it comes out of the ground round him
		var a := _rng.randf() * TAU
		_bit(sim.pos + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(0.2, 1.3) + Vector3.UP * 0.05, Vector3(0, _rng.randf_range(2.0, 5.0), 0), _rng.randf_range(0.015, 0.05), blade[1] if _rng.randf() < 0.4 else SOOT)


## The chain runs out of his left hand to the weight, slack while it flies and tight when he pulls.
func _throw_chain() -> void:
	var s := me()
	var out := 0.0
	if s.action == "chain" and s.action_t >= WerewolfSim.THROW.x:
		out = clampf(float(s.action_t - WerewolfSim.THROW.x + 1) / (WerewolfSim.THROW.y - WerewolfSim.THROW.x + 1), 0.0, 1.0)
		if s.snared != null:
			_reel_to = s.snared.pos + Vector3.UP * (1.1 if s.snared.kind != "cur" else 0.6)
		elif s.action_t <= WerewolfSim.THROW.y:
			_reel_to = s.pos + s.action_face * 7.0 + Vector3.UP * 0.8
		elif s.action_t > WerewolfSim.HAUL.y:
			out = 0.0
		else:
			_reel_to = _reel_to.lerp(s.pos + Vector3.UP, 0.22)
	_weight.visible = out > 0.0
	_links.visible_instance_count = 0
	if out <= 0.0:
		return
	var from: Vector3 = man._parts["fist_l"].global_transform * Vector3(0, -0.06, 0.03)
	var to := from.lerp(_reel_to, out)
	var tight := smoothstep(WerewolfSim.THROW.y, WerewolfSim.HAUL.x, s.action_t)
	var n := mini(_links.instance_count, int(from.distance_to(to) / 0.115) + 1)
	var was := from
	for i: int in n:
		var k := float(i + 1) / n
		var at := from.lerp(to, k) + Vector3(0.10 * sin(k * 9.0 + s.action_t), -0.5 + 0.16 * sin(k * 13.0 - s.action_t * 0.9), 0.0) * sin(k * PI) * (1.0 - tight)
		_links.set_instance_transform(i, HeroRig._hang(at, was, Vector3.UP if absf((at - was).normalized().y) < 0.9 else Vector3.RIGHT).scaled_local(Vector3.ONE * 2.4))
		was = at
	_links.visible_instance_count = n
	_weight.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * 2.0), to)


## The howl of the ultimate comes later in this wolf's rise than in the old one's.
func _rite() -> Array:
	var r := super()
	if who == "reeve" and not r.is_empty() and r[0] == "rise":
		r[3] = 113
		r[4] = 154 if BodyChange.refined else 158
	return r


## With the Reeve everything that flies is thrown by the stage, from a place and a way. The change keeps what it had, and so
## does the cold light of bells, embers and rest, which is no impact.
func _dust(at: Vector3, many: int, tone: Color, speed: float) -> void:
	if who != "reeve" or sim.turn_t > 0 or tone.b > tone.r * 1.2 and tone.b > 0.3:
		super(at, many, tone, speed)
		return
	if tone.r > tone.g * 2.5:      # blood
		stage.spray.throw(ImpactSpray.DROP, many, at, Vector3.UP, 1.2, speed * 0.8, 0.032, 1.6, ImpactStage.BLOOD, 0.1)
		return
	for i: int in ceili(many / 3.0):
		var out := Vector3.FORWARD.rotated(Vector3.UP, _rng.randf() * TAU)
		stage.spray.throw(ImpactSpray.DUST, 1, at + Vector3.UP * 0.12, out + Vector3.UP * 0.25, 0.3, speed * 0.35, 0.10 + 0.035 * speed, 0.5, ImpactStage.EARTH, 0.12)


func _embers(at: Vector3, many: int, speed: float) -> void:
	if who != "reeve" or sim.turn_t > 0:      # where a blow lands the wound throws its own, and the way of the blow
		super(at, many, speed)


func _slabs(at: Vector3, many: int = 16) -> void:
	if who != "reeve" or sim.turn_t > 0:
		super(at, many)
		return
	stage.spray.throw(ImpactSpray.CHIP, ceili(many * 0.6), at + Vector3.UP * 0.05, Vector3.UP, 0.8, 4.5, 0.045, 1.1, ImpactStage.STONE, 0.3)


## Only the ultimate dims the place. A heavy blow comes every few seconds, and with ten round him he must see them all.
func _dims() -> float:
	return super() if who != "reeve" else 0.55 if sim.busy() else 0.0


func _lights_up() -> float:
	return super() if who != "reeve" or sim.turn_t > 0 else 0.14


func _weighs() -> int:
	var move := _move_now()
	return HitImpact.SPECIAL if move == "hew" else HitImpact.HEAVY if move == "reave_c" else super()


## A stroke left hanging in the air, leaning `lean` radians about the way it went, so that it shows from behind him too.
func _hung(at: Vector3, dir: Vector3, r: float, arc: float, heavy: bool, lean: float) -> void:
	if who == "reeve":      # the wake of his iron is where it really was
		return
	_slash({"pos": at, "dir": dir, "r": r, "arc": arc, "heavy": heavy, "tones": blade})
	(_fx[-1]["node"] as Node3D).basis = Basis(dir.normalized(), lean)


func tell(events: Array[Dictionary]) -> int:
	if who != "reeve":
		return super(events)
	if events.any(func(e: Dictionary) -> bool: return e["e"] in ["gored", "slammed", "wrenched", "snared", "stabbed", "pointed", "reaped_on", "hewn", "reaved", "riposte"]):
		events = events.filter(func(e: Dictionary) -> bool: return e["e"] != "broken")
	var broken := events.filter(func(e: Dictionary) -> bool: return e["e"] == "broken")
	var hold := super(events.filter(func(e: Dictionary) -> bool: return e["e"] != "broken"))
	for e: Dictionary in broken:      # his feet go: dust round them, and the camera feels it
		_dust(e["pos"], 12, ImpactStage.EARTH[0], 4.0)
		shake = maxf(shake, 0.4)
		hold = maxi(hold, 4)
	for e: Dictionary in events:
		match e["e"]:
			"cleft":  # the mark of it hangs in the air, wider than he is tall
				_hung(e["pos"] + Vector3.UP * 0.55, e["dir"], e["r"] + 0.7, 2.9, e["hit"], -0.5 if sim.combo == 1 else 0.42)
			"verdict":
				for i: int in 2:
					_hung(e["pos"] + Vector3.UP * (0.45 + 0.35 * i), e["dir"].rotated(Vector3.UP, PI * i), e["r"] + 0.9, 3.4, true, 0.16)
			"reaped_on":   # the first one stops it, the rest it goes on through
				var stops := _landed(HitImpact.HEAVY if e["first"] else HitImpact.LIGHT, e, events, e["pos"] + e["dir"] * 1.6 + Vector3.UP * 1.1)
				hold = maxi(hold, stops + 1 if e["first"] else mini(stops, 2))
			"reaved":  # one mark, as wide as the iron reaches
				var down: bool = e["combo"] == 3
				_hung(e["pos"] + Vector3.UP * (0.75 if down else 0.45), e["dir"], e["r"] + 0.9, 1.9 if down else 3.3, true, 1.35 if down else -0.30 if e["combo"] == 2 else 0.34)
				if e["hit"]:
					hold = maxi(hold, _landed(HitImpact.HEAVY if down else HitImpact.LIGHT, e, events, e["pos"] + e["dir"] * 1.8 + Vector3.UP * 0.9) + 1)
				if down:
					stage.ground(ImpactProfile.of(HitImpact.HEAVY, true, "reaved"), e["pos"], e["dir"], 2.2)
					shake = maxf(shake, 0.4)
			"hewn":  # the ground goes, all the way along
				_furrow(e["pos"], e["dir"], 1.6, 7, 3)
				stage.ground(ImpactProfile.of(HitImpact.SPECIAL, true, "hewn"), e["pos"], e["dir"], 1.8, 5.0)
				_hung(e["pos"] + Vector3.UP * 0.8, e["dir"], 5.2, 2.2, true, 1.45)
				_dust(e["pos"] + e["dir"] * 2.0 * stage.land.stopped_at(e["pos"], e["pos"] + e["dir"] * 2.5), 12, Color(0.13, 0.115, 0.125), 7.0)
				shake = maxf(shake, 0.6)
				hold = maxi(hold, _landed(HitImpact.SPECIAL if e["n"] > 1 else HitImpact.HEAVY, e, events, e["pos"] + e["dir"] * 2.0 + Vector3.UP * 0.7) + 1 if e["hit"] else 3)
			"guarded":   # heavier blows are felt more, up to what a great one of his own would be
				var force := float(e["force"])
				hold = maxi(hold, _met(e, HitImpact.LIGHT if force < 20.0 else HitImpact.HEAVY if force < 42.0 else HitImpact.SPECIAL))
			"parried":
				hold = maxi(hold, _met(e, HitImpact.CRIT))
			"guard_broken":
				hold = maxi(hold, _met(e, HitImpact.SPECIAL))
			"riposte", "shove":
				if e["hit"]:
					hold = maxi(hold, _landed(HitImpact.CRIT if e["e"] == "riposte" else HitImpact.LIGHT, e, events, e["pos"] + e["dir"] * 1.6 + Vector3.UP * 1.1) + 1)
			"clawed":
				for i: int in 3:  # three claws, three marks
					_hung(e["pos"] + Vector3.UP * (0.15 + 0.42 * i), e["dir"], 2.9 - 0.25 * absi(i - 1), 1.9, false, 0.55 if sim.combo == 2 else -0.55)
			"sawn":
				_hung(sim.pos + Vector3.UP * 0.55, sim.action_face.rotated(Vector3.UP, sim.action_t * 0.41), 2.8, 3.6, true, 0.2)
			"fell":  # it splits the ground on in front of him
				if _is_barred():      # not when a shield has stopped it
					continue
				_furrow(e["pos"], e["dir"], 2.2, 4, 2)
				stage.ground(ImpactProfile.of(HitImpact.HEAVY, false, "fell"), e["pos"], e["dir"], 2.2, 2.8)
			"shafted":  # wood on bone: dust, no blood
				_dust(e["pos"] + Vector3.UP, 4, Color(0.42, 0.36, 0.32), 3.0)
			"snared":
				stage.glance(e["pos"] + Vector3.UP * 1.1, (sim.pos - e["pos"]).slide(Vector3.UP).normalized(), false)
				shake = maxf(shake, 0.25)
				hold = maxi(hold, 4)
			"gored", "stabbed":
				hold = maxi(hold, _landed(HitImpact.HEAVY, e, events, e["pos"] + Vector3.UP * 1.1))
			"wrenched":
				hold = maxi(hold, _landed(HitImpact.SPECIAL if e["n"] == 3 else HitImpact.LIGHT, e, events, e["pos"] + Vector3.UP * 1.4) + e["n"] - 1)
			"slammed":
				stage.ground(ImpactProfile.of(HitImpact.SPECIAL, _wild(), "slammed"), e["pos"], Vector3.ZERO)
				hold = maxi(hold, _landed(HitImpact.SPECIAL, {}, events, e["pos"] + Vector3.UP * 0.8))
	return hold


## An enemy's blow has met his pole. Held, it slides up and off; parried, it goes past him to the side and takes its owner with
## it; if the guard breaks, everything goes the way of the blow.
func _met(e: Dictionary, want: int) -> int:
	var what: String = e["e"]
	impact.book(want, sim.t, false, what)
	var p := impact.profile
	var blow: Vector3 = e["dir"]
	var side := blow.cross(Vector3.UP)
	var iron := _iron()      # his pole pushes it out on the side it stands on
	if side.dot((iron[1] as Vector3) - (iron[0] as Vector3)) < 0.0:
		side = -side
	side = e.get("side", side)
	var off := {"guarded": Vector3.UP * 0.8 - blow * 0.7 + side * 0.4, "parried": side + Vector3.UP * 0.35 + blow * 0.25, "guard_broken": blow + Vector3.DOWN * 0.3}[what] as Vector3
	stage.clash(p, e["pos"], off.normalized(), blow, sim.pos)
	shake = maxf(shake, p.n("jolt"))
	shake_way = side if what == "parried" else blow
	_settle = p.n("settle") - 2.2
	_eased = shake
	_breath = (impact.stop + 3) / 60.0
	if what != "guard_broken":
		var f := _foe(e["id"])
		if f != null and f.pos.distance_to(sim.pos) < NEAR:      # who threw it does not feel it
			_begin_jerk(f, (side * 0.8 - blow * 0.6).normalized() if what == "parried" else -blow, 0.0)
			_take_it(f.id, p)
	return impact.stop


## The ground goes in `many` places on from him, up to the first stone.
func _furrow(from: Vector3, dir: Vector3, first: float, many: int, each: int) -> void:
	for i: int in many:
		var to := from + dir * (first + 0.75 * i)
		if stage.land.stopped_at(from, to + dir * 0.3) < 1.0:
			return
		_slabs(stage.land.on_top(to), each)


func _tick_rig(floor_y: float) -> void:
	_tick_shroud()
	if not _changing():
		if man.get("bare"):
			change.finish(me().beast)
			rig = hound if me().beast else man
		super(floor_y)
		if who == "reeve" and sim.turn_t > 0 and not me().beast and _turn_at() < 168:
			_carry(float(_turn_at()), false)   # his hand has yet to go round and take it
		return
	var at := float(_turn_at())
	hound.global_transform = rig.global_transform
	man.global_transform = rig.global_transform
	if at <= 1.0:
		(hound if me().wants_beast() else man)._time = 0
	change.step(at, me().wants_beast(), floor_y)


## The Vigil's sword never leaves the chest it is in; it only stands differently in the other one. The Gleaner's
## fork goes into the arm, and has to come out of it again.
func _carry(at: float, to_wolf: bool) -> void:
	var sword: Node3D = man._parts["sword"]
	if who == "gleaner":
		var t := change.since("arm_r")
		var left := 1.0 - smoothstep(-3.0, 9.0, t) if to_wolf else smoothstep(-6.0, 10.0, t)
		sword.visible = left > 0.03
		var hand: Transform3D = man._parts["fist_r"].global_transform
		sword.global_transform = sword.global_transform.scaled_local(Vector3(1, maxf(0.03, left), 1)) if t < 0.0 == to_wolf else Transform3D(sword.global_basis, hand * HeroPierced.PALM).scaled_local(Vector3(1, maxf(0.03, left), 1))
		return
	(hound._parts["sword"] as Node3D).visible = false
	if who == "reeve":  # it goes on his back before anything breaks, and is the last thing he takes up again
		var on := smoothstep(12.0, 24.0, at) if to_wolf else 1.0 - smoothstep(156.0, 168.0, at)
		var back: Transform3D = hound.call("seated")
		var new := smoothstep(-8.0, 8.0, change.since("trunk")) if _changing() else 1.0
		back = back.interpolate_with(_on_his_back(), 1.0 - new if to_wolf else new)
		var hand_: Transform3D = sword.global_transform
		var over := (man.chest.basis * Vector3(-0.10, 0.10, -0.14)) * sin(PI * on)   # beside the shoulder, not through it
		sword.visible = true
		sword.global_transform = Transform3D(Basis(hand_.basis.get_rotation_quaternion().slerp(back.basis.get_rotation_quaternion(), on)), hand_.origin.lerp(back.origin, on) + over).scaled_local(Vector3.ONE * lerpf(1.0, back.basis.get_scale().x, on))
		return
	sword.visible = true
	var k := change._k("trunk", 26.0, 12.0) if to_wolf else change._k("trunk", 14.0, 34.0)
	var there: Transform3D = hound.call("seated")
	var here: Transform3D = sword.global_transform
	sword.global_transform = Transform3D(Basis(here.basis.get_rotation_quaternion().slerp(there.basis.get_rotation_quaternion(), k)), here.origin.lerp(there.origin, k))


## The same place on the man, who is flatter and straighter than the wolf: laid as on that one it would go through his hips.
func _on_his_back() -> Transform3D:
	var up := (man.chest.basis.orthonormalized() * Vector3(0.52, 0.80, -0.04)).normalized()
	return Transform3D((hound as WolfReeve)._facing_back(-up), man.chest * Vector3(0.10, 0.29, -0.185)).scaled_local(Vector3.ONE * 0.80)


func _iron() -> Array:
	var pole: Node3D = rig._parts.get("sword")
	if pole == null or not pole.visible or rig is WolfReeve and not _move_now() in WolfReeve.FORKED:
		return super()
	var y := pole.global_basis.y.normalized()
	return [pole.global_position + y * 0.5, pole.global_position - y * (HeroReeve.FORK + 0.12)]


func _claws() -> Array:
	if not rig is WolfReeve or sim.turn_t > 0 or WolfReeve.FORKED.has(_move_now()) or not _tears():
		return []
	return ["_r", "_l"].map(func(s: String) -> Array:
		var hand := (rig._parts["fist" + s] as Node3D).global_transform
		return [hand * Vector3(0, -0.34, 0.06), hand.basis.x.normalized() * 0.09, hand.origin])


## Whether bare hands are in the middle of a blow.
func _tears() -> bool:
	return sim.action == "attack" and sim.action_t >= me().action_hit - 5 and sim.action_t <= me().action_hit + 3


func _wild() -> bool:
	return me().beast
