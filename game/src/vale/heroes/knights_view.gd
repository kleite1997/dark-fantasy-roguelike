class_name KnightsView
extends PiercedView
## One of the new knights in the Vale, man by day and wolf by night: walking, running, the change (BodyChange). Only the Reeve
## (ReeveSim) has blows of his own; the others stand there in a fight.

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
	var over := func(p: Vector3) -> float: return sim.terrain.height(p.x, p.z)
	change = BodyChange.new(man, hound)
	change.weapon = _carry
	(man as KnightRig).gait.ground = over
	(hound as WolfRig).gait.ground = over
	if who != "reeve":
		return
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


func _move_now() -> String:
	var s := sim as ReeveSim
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
	rig.set("going", Vector3(sim.vel.x, 0, sim.vel.z))
	if who == "reeve":
		var busy := sim.action != "" or (sim as ValeSim).hunted()
		_ready_t = 90 if busy else maxi(0, _ready_t - 1)
		man.sheathed = _ready_t == 0 and not Args.has("ready")
		if sim.action != "":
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
		r[4] = 158
	return r


## A stroke left hanging in the air, leaning `lean` radians about the way it went, so that it shows from behind him too.
func _hung(at: Vector3, dir: Vector3, r: float, arc: float, heavy: bool, lean: float) -> void:
	_slash({"pos": at, "dir": dir, "r": r, "arc": arc, "heavy": heavy, "tones": blade})
	(_fx[-1]["node"] as Node3D).basis = Basis(dir.normalized(), lean)


func tell(events: Array[Dictionary]) -> int:
	if who != "reeve":
		return super(events)
	if events.any(func(e: Dictionary) -> bool: return e["e"] in ["gored", "slammed", "wrenched", "snared", "stabbed", "pointed", "hewn", "reaved"]):
		events = events.filter(func(e: Dictionary) -> bool: return e["e"] != "broken")
	var hold := super(events)
	for e: Dictionary in events:
		match e["e"]:
			"cleft":  # the mark of it hangs in the air, wider than he is tall
				_hung(e["pos"] + Vector3.UP * 0.55, e["dir"], e["r"] + 0.7, 2.9, e["hit"], -0.5 if sim.combo == 1 else 0.42)
			"verdict":
				for i: int in 2:
					_hung(e["pos"] + Vector3.UP * (0.45 + 0.35 * i), e["dir"].rotated(Vector3.UP, PI * i), e["r"] + 0.9, 3.4, true, 0.16)
			"reaved":  # one mark, as wide as the iron reaches
				var down: bool = e["combo"] == 3
				_hung(e["pos"] + Vector3.UP * (0.75 if down else 0.45), e["dir"], e["r"] + 0.9, 1.9 if down else 3.3, true, 1.35 if down else -0.30 if e["combo"] == 2 else 0.34)
				_embers(e["pos"] + e["dir"] * 1.8 + Vector3.UP, 6 + 6 * mini(e["n"], 4), 6.0)
				if e["hit"]:
					hold = maxi(hold, _landed(HitImpact.HEAVY if down else HitImpact.LIGHT, e, events, e["pos"] + e["dir"] * 1.8 + Vector3.UP * 0.9) + 1)
				if down:
					_slabs(sim.terrain.grounded(e["pos"] + e["dir"] * 2.2), 8)
					shake = maxf(shake, 0.4)
			"hewn":  # the ground goes, all the way along
				for i: int in 7:
					var at: Vector3 = sim.terrain.grounded(e["pos"] + e["dir"] * (1.6 + 0.75 * i))
					_slabs(at, 7)
					_embers(at, 7, 7.0)
				for i: int in 2:
					_hung(e["pos"] + Vector3.UP * 0.8, e["dir"], 4.6 + 0.8 * i, 2.2, true, 1.45 - 0.2 * i)
				_wall_ring(sim.terrain.grounded(e["pos"] + e["dir"] * 2.0), 4.0, 26, blade[0], blade[1], blade[2], 0.9)
				_dust(e["pos"] + e["dir"] * 2.0, 18, Color(0.13, 0.115, 0.125), 7.0)
				shake = maxf(shake, 0.6)
				hold = maxi(hold, _landed(HitImpact.LAST if e["n"] > 1 else HitImpact.HEAVY, e, events, e["pos"] + e["dir"] * 2.0 + Vector3.UP * 0.7) + 1 if e["hit"] else 3)
			"clawed":
				for i: int in 3:  # three claws, three marks
					_hung(e["pos"] + Vector3.UP * (0.15 + 0.42 * i), e["dir"], 2.9 - 0.25 * absi(i - 1), 1.9, false, 0.55 if sim.combo == 2 else -0.55)
			"sawn":
				_hung(sim.pos + Vector3.UP * 0.55, sim.action_face.rotated(Vector3.UP, sim.action_t * 0.41), 2.8, 3.6, true, 0.2)
			"fell":  # it splits the ground on in front of him
				for i: int in 4:
					var at: Vector3 = sim.terrain.grounded(e["pos"] + e["dir"] * (2.2 + 0.75 * i))
					_slabs(at, 5)
					_embers(at, 5, 5.0)
				_wall_ring(sim.terrain.grounded(e["pos"] + e["dir"] * 2.4), 2.8, 18, blade[0], blade[1], blade[2], 0.5)
			"pointed":
				_embers(e["pos"] + Vector3.UP * 1.2, 9, 6.0)
			"shafted":  # wood on bone: dust, no blood
				_dust(e["pos"] + Vector3.UP, 4, Color(0.42, 0.36, 0.32), 3.0)
			"snared":
				_embers(e["pos"] + Vector3.UP * 1.1, 8, 4.0)
				shake = maxf(shake, 0.25)
				hold = maxi(hold, 4)
			"gored", "stabbed":
				_embers(e["pos"] + Vector3.UP * 1.1, 24, 8.0)
				hold = maxi(hold, _landed(HitImpact.HEAVY, e, events, e["pos"] + Vector3.UP * 1.1))
			"wrenched":
				_embers(e["pos"] - e["dir"] * 0.7 + Vector3.UP * 1.5, 10 + 8 * e["n"], 7.0)
				hold = maxi(hold, _landed(HitImpact.LAST if e["n"] == 3 else HitImpact.LIGHT, e, events, e["pos"] + Vector3.UP * 1.4) + e["n"] - 1)
			"slammed":
				_wall_ring(e["pos"], 3.8, 26, blade[0], blade[1], blade[2], 0.6)
				_slabs(e["pos"], 22)
				_dust(e["pos"], 18, Color(0.13, 0.115, 0.125), 7.0)
				hold = maxi(hold, _landed(HitImpact.LAST, {}, events, e["pos"] + Vector3.UP * 0.8))
	return hold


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
		var hand_: Transform3D = sword.global_transform
		sword.visible = true
		sword.global_transform = Transform3D(Basis(hand_.basis.get_rotation_quaternion().slerp(back.basis.get_rotation_quaternion(), on)), hand_.origin.lerp(back.origin, on)).scaled_local(Vector3.ONE * lerpf(1.0, back.basis.get_scale().x, on))
		return
	sword.visible = true
	var k := change._k("trunk", 26.0, 12.0) if to_wolf else change._k("trunk", 14.0, 34.0)
	var there: Transform3D = hound.call("seated")
	var here: Transform3D = sword.global_transform
	sword.global_transform = Transform3D(Basis(here.basis.get_rotation_quaternion().slerp(there.basis.get_rotation_quaternion(), k)), here.origin.lerp(there.origin, k))


func _iron() -> Array:
	var pole: Node3D = rig._parts.get("sword")
	if pole == null or not pole.visible or rig is WolfReeve and not _move_now() in WolfReeve.FORKED:
		return super()
	var y := pole.global_basis.y.normalized()
	return [pole.global_position + y * 0.5, pole.global_position - y * (HeroReeve.FORK + 0.12)]
