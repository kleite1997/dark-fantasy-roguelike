class_name WerewolfView
extends HoundView
## The man's fight, seen. (The Hound's half is HoundView.)

const STEEL: Array = [Color(1.0, 0.97, 0.90), Color(0.66, 0.60, 0.55), Color(0.24, 0.20, 0.22)]


var man: HeroHuntsman
var hound: HeroHound
var _spear: MeshInstance3D            # standing in the ground where he let go of it
var _spear_t: int = 0
var _coal: OmniLight3D            # what burns in him, on him and on the ground round him


func _make_rig() -> HeroRig:
	man = HeroHuntsman.new()
	return man


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	hound = HeroHound.new()
	add_child(hound)
	hound.visible = false
	var m := LowPoly.new()
	man._shape("spear", m)
	_spear = man._node(m.mesh())
	_spear.reparent(self)
	_spear.visible = false
	_coal = OmniLight3D.new()
	_coal.light_color = Color(1.0, 0.42, 0.20)
	_coal.omni_range = 5.0
	_coal.light_energy = 0.0
	add_child(_coal)


## Which body is drawn. The one that was away starts where it stands, with its cloth hanging straight.
func _wear(beast: bool) -> void:
	var next: HeroRig = hound if beast else man
	if rig == next:
		return
	rig.visible = false
	next.visible = true
	next.global_transform = rig.global_transform
	next._time = 0
	next._trail.clear()
	next._run = 0.0
	rig = next
	if not beast:
		man.break_out(0)
		man.loose = false
		_spear_t = 0


func _turn_at() -> int:
	var s := sim as WerewolfSim
	return s.turn_len - s.turn_t


func _move_tick() -> float:
	return float(_turn_at()) if sim.turn_t > 0 and sim.action == "" else super()


func _move_now() -> String:
	if sim.turn_t > 0 and sim.action == "" and (sim.held_by_turn() or sim.vel.length() < 1.0):
		if (sim as WerewolfSim).beast:
			return "rise" if _turn_at() >= WerewolfSim.SWAP else "fold"
		return "wake" if _turn_at() >= WerewolfSim.SWAP else "turn"
	if (sim as WerewolfSim).beast:
		return super()
	return ["thrust", "thrust", "thrust_high", "sweep"][sim.combo] if sim.action == "attack" else sim.action


func _smearing() -> bool:
	if (sim as WerewolfSim).beast:
		return super()
	var t := sim.action_t
	return sim.action == "attack" and t >= 4 and t < 10 or sim.action == "skewer" and t >= 19 and t < 28 or sim.action == "drive" and t >= 27 and t < 32


func _dress() -> void:
	var s := sim as WerewolfSim
	if s.turn_t == 0:
		_wear(s.beast)
	_coal.position = s.pos + Vector3(0, 1.0, 1.1).rotated(Vector3.UP, _yaw)
	_coal.light_energy = lerpf(_coal.light_energy, (0.9 + 0.8 * s.heat if s.beast else 0.0) + (1.2 if s.turn_t > 0 and s.wants_beast() else 0.0) + (0.7 + 0.35 * sin(s.t * 0.09) if s.cramped else 0.0), 0.12)   # it breathes in him while it waits
	if _spear_t > 0:
		_spear_t -= 1
		if _spear_t < 60:
			_spear.position.y -= 0.045
	_spear.visible = _spear_t > 0
	if s.turn_t > 0 and _turn_at() == 9 and not s.beast:
		man.loose = true
		var at := s.pos + Vector3(-0.75, 0, 0.75).rotated(Vector3.UP, _yaw)
		_spear.global_transform = Transform3D(Basis(Vector3.RIGHT, 0.16).rotated(Vector3.UP, _yaw + 0.6), s.terrain.grounded(at) + Vector3.UP * 1.62)
		_spear_t = 600
		_dust(s.terrain.grounded(at), 6, Color(0.42, 0.36, 0.32), 3.0)
	if s.beast:
		super()
		return
	man.fever = 0.0 if s.is_night() or s.hour() != "dusk" else clampf(1.0 - s.until_turn() / 20.0, 0.0, 1.0)
	man.armed = s.hunted() or s.action != ""
	man.firm = s.steady
	man.stuck = s.stuck.pos + Vector3.UP * (1.05 if s.stuck.mass < 2.0 else 1.5) if s.stuck != null else null
	man.snared = null
	if s.action == "chain" and s.snared != null and s.action_t >= WerewolfSim.THROW.x:
		var body := s.snared.pos + Vector3.UP * (1.0 if s.snared.kind != "cur" else 0.6)
		var out := clampf(float(s.action_t - WerewolfSim.THROW.x + 1) / (WerewolfSim.THROW.y - WerewolfSim.THROW.x + 1), 0.0, 1.0)
		man.snared = (s.pos + Vector3.UP * 1.3).lerp(body, out)


func tell(events: Array[Dictionary]) -> int:
	if events.any(func(e: Dictionary) -> bool: return e["e"] in ["gored", "slammed", "wrenched", "snared"]):
		events = events.filter(func(e: Dictionary) -> bool: return e["e"] != "broken")
	var hold := super(events)
	for e: Dictionary in events:
		match e["e"]:
			"cracked":
				var beastly: bool = e["beast"]
				if beastly:
					man.break_out(e["n"])
				var heart: Vector3 = e["pos"] + Vector3.UP * 0.8
				_coal.light_energy = 5.0 if beastly else 0.5
				for i: int in 4 + 2 * e["n"]:  # what he was wearing
					var a := _rng.randf() * TAU
					_bit(heart, Vector3(cos(a) * 5.5, _rng.randf_range(1.0, 4.0), sin(a) * 5.5), _rng.randf_range(0.05, 0.13), (RED[1] if i % 3 == 0 else HeroHuntsman.COAT) if beastly else HeroHound.MANE)
				shake = maxf(shake, 0.25 + 0.12 * e["n"])
				hold = maxi(hold, 4 + e["n"])
			"changed":
				_wear(e["beast"])
				if not e["beast"]:
					_dust(e["pos"] + Vector3.UP * 0.5, 22, Color(0.75, 0.78, 0.78), 3.5)
				hold = maxi(hold, 4)
			"howled":
				_wall_ring(e["pos"], 7.0, 34, RED[0], RED[1], RED[2], 2.2)
				_dust(e["pos"], 18, Color(0.42, 0.36, 0.32), 10.0)
				_coal.light_energy = 7.0
				_slabs(e["pos"], 12)
				_impact_at(e["pos"] + Vector3.UP * 1.9)
				shake = 1.0
				hold = maxi(hold, 12)
			"thrust":
				if e["hit"]:
					_dust(e["pos"] + e["dir"] * 2.6 + Vector3.UP * 1.1, 7, RED[1], 5.0)
					shake = maxf(shake, 0.2)
					hold = maxi(hold, 3)
			"snared":
				_dust(e["pos"] + Vector3.UP, 8, STEEL[0], 4.0)
				shake = maxf(shake, 0.25)
				hold = maxi(hold, 4)
			"gored":
				_impact_at(e["pos"] + Vector3.UP * 1.1)
				_dust(e["pos"] + Vector3.UP * 1.1, 16, RED[1], 7.0)
				_dust(e["pos"], 8, Color(0.42, 0.36, 0.32), 4.0)
				shake = maxf(shake, 0.6)
				hold = maxi(hold, 9)
			"wrenched":
				_dust(e["pos"] - e["dir"] * 0.7 + Vector3.UP * 1.5, 8 + 6 * e["n"], RED[1], 6.0)
				shake = maxf(shake, 0.3 + 0.15 * e["n"])
				hold = maxi(hold, 3 + e["n"])
				if e["n"] == 3:
					_wall_ring(e["pos"], 3.2, 20, STEEL[0], STEEL[1], STEEL[2], 1.2)
			"slammed":
				_wall_ring(e["pos"], 3.6, 26, STEEL[0], STEEL[1], STEEL[2], 1.4)
				_slabs(e["pos"], 18)
				_dust(e["pos"], 20, Color(0.42, 0.36, 0.32), 6.0)
				_impact_at(e["pos"] + Vector3.UP * 0.6)
				shake = 1.0
				hold = maxi(hold, 9)
	return hold
