class_name PiercedView
extends HoundView
## The man's fight and the Hound's, seen. (The Hound's half is HoundView.) What makes him heavy is what happens before he
## strikes: the picture goes dark round him, his hair and coat rise, the dead hesitate. Then one blow.

var blade: Array = [Color(1.0, 0.90, 0.88), Color(0.74, 0.10, 0.12), Color(0.18, 0.03, 0.06)]   # what comes out of him
const SOOT: Color = Color(0.055, 0.04, 0.06)

var man: HeroPierced
var hound: HeroRig
var _broken: int = 0          # how much of him has given way
var _down_shown: int = 0
var _hush: ColorRect
var _hush_k: float = 0.0
var _hush_to: float = 0.0


func me() -> PiercedSim:
	return sim as PiercedSim


func _make_rig() -> HeroRig:
	man = HeroPierced.new()
	man.look = "g"
	return man


func _make_hound() -> HeroRig:
	return HeroTorn.new()


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	blood = blade
	hound = _make_hound()
	add_child(hound)
	hound.visible = false
	_hush = ColorRect.new()
	_hush.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hush.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/vale_hush.gdshader")
	_hush.material = mat
	var layer := CanvasLayer.new()
	layer.layer = 0
	add_child(layer)
	layer.add_child(_hush)
	if Args.get_value("warm") != "no":
		_hush_k = 0.04   # seen by nobody, but drawn once while the place loads: see ValeView._warm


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


func _turn_at() -> int:
	return sim.turn_len - sim.turn_t


## The ultimate, told with the moves he has: [what, from tick, to tick, first tick of that move, last].
func _rite() -> Array:
	var s := me()
	if s.action == "dark_shift":
		return ["rise", 0, 118, 76, 141] if s.beast else ["verdict", 0, 118, 0, 64] if not s.pulled else ["draw", 0, 40, 0, 28] if s.action_t < 40 else ["verdict", 40, 118, 14, 66]
	if s.action != "special":
		return []
	var cuts: Array = sim.rules["ultimate"]["rite"]["cuts"]
	var first := int(cuts[0]) - 4
	var end := int(cuts[-1]) + 1
	if s.action_t < first:
		return ["rise", 0, first, 82, 112] if s.beast else ["draw", 0, first, 0, 30] if s.pulled else ["verdict", 0, first, 0, 26]
	if s.action_t >= end:
		return ["wheel", end, 92, 7, 46] if s.beast else ["verdict", end, 118, 20, 66]
	for i: int in cuts.size():
		if s.action_t <= int(cuts[i]):
			var from := int(cuts[i - 1]) + 1 if i > 0 else first
			return [["claw_a", "claw_b"][i % 2] if s.beast else ["cut_down", "cut_back"][i % 2], from, int(cuts[i]), 2 if s.beast else 5, 6 if s.beast else 11]
	return []


func _rite_tick(r: Array) -> float:
	return remap(minf(sim.action_t, r[2]), r[1], maxf(r[2], r[1] + 1), r[3], r[4])


func _move_tick() -> float:
	var rite := _rite()
	if not rite.is_empty():
		return _rite_tick(rite)
	return float(_turn_at()) if sim.turn_t > 0 and sim.action == "" else super()


func _move_now() -> String:
	if sim.turn_t > 0 and sim.action == "" and (sim.held_by_turn() or sim.vel.length() < 1.0):
		if me().beast:
			return "rise" if _turn_at() >= me().swap else "fold"
		return "wake" if _turn_at() >= me().swap else "turn"
	var rite := _rite()
	if not rite.is_empty():
		return rite[0]
	if me().beast:
		return super()
	match sim.action:
		"attack":
			return ["cut_down", "cut_down", "cut_back", "cut_fall"][sim.combo]
		"heavy_attack":
			return "verdict"
	return sim.action


## How dark the place gets while he gathers himself, and how fast it is light again.
func _dims() -> float:
	return 0.85


func _lights_up() -> float:
	return 0.35


func _smearing() -> bool:
	if sim.busy():
		return sim.action_t > 36
	if sim.action == "wheel":
		return sim.action_t >= 8 and sim.action_t <= 31
	return super() if me().beast else man.sweeping(_move_now(), sim.action_t)


func _dress() -> void:
	var s := me()
	if s.turn_t == 0:
		_wear(s.beast)
	var into := _turn_at() if s.turn_t > 0 else 0
	man.swell = lerpf(man.swell, _broken * 0.25 if s.turn_t > 0 and not s.beast and s.wants_beast() else 0.0, 0.35)
	if s.turn_t == 0:
		_broken = 0
	if s.beast:
		_hush_to = 0.95 if s.turn_t > 0 and s.wants_beast() and into < s.howl else 0.0
		super()
		if s.action == "wheel" and s.action_t >= PiercedSim.WHEEL.y and s.action_t <= PiercedSim.WHEEL.z:  # it ploughs
			for i: int in 3:
				_bit(s.pos + Vector3(_rng.randf_range(-0.2, 0.2), 0.08, _rng.randf_range(-0.2, 0.2)), -s.action_face * _rng.randf_range(2.0, 6.0) + Vector3.UP * _rng.randf_range(2.0, 5.0), _rng.randf_range(0.015, 0.05), blade[i % 2] if i < 2 else SOOT)
		return
	man.sheathed = s.sheathed
	man.stir = s.stir
	var winding := s.busy() and s.action_t < s.action_hit or s.action == "heavy_attack" and s.action_t < s.action_hit or s.action == "shut" and s.action_t < 36
	_hush_to = _dims() if winding and s.action_t > 3 else 0.0
	if s.dark_t > 0:
		winding = true
	if s.turn_t > 0 and s.wants_beast():
		winding = true
		_hush_to = minf(0.95, 0.25 * _broken + 0.3)
	man.aura = lerpf(man.aura, 1.0 if winding else 0.45 * smoothstep(0.5, 1.0, s.stir), 0.12)
	if man.aura > 0.15 and s.t % 2 == 0:  # it comes off him like soot off a wick
		var a := _rng.randf() * TAU
		var at := s.pos + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(0.3, 1.1) + Vector3.UP * 0.1
		_bit(at, Vector3(0, _rng.randf_range(3.5, 7.0) * man.aura + 2.0, 0), _rng.randf_range(0.02, 0.06), blade[1] if _rng.randf() < 0.35 else SOOT)


## Dead, the world stands still but he does not: down on his knees, or the Hound on its belly under the sword.
func _go_down() -> void:
	var down := (sim as ValeSim)._down_t
	if sim.phase == "dead" and down != _down_shown:
		rig.tick("die" if me().beast else "die_in" if me().sheathed else "die_out", float(down), 0.0, sim.terrain.height(sim.pos.x, sim.pos.z))
	_down_shown = down


func _draw_hero(between: float, cam: Camera3D) -> void:
	_go_down()
	if Args.has("log") and sim.t != _was and rig == man:
		man.report(sim.t, sim.action_t)
	super(between, cam)
	_hush_k = lerpf(_hush_k, _hush_to, 0.10 if _hush_to > _hush_k else _lights_up())
	_hush.visible = _hush_k > 0.02
	var mat := _hush.material as ShaderMaterial
	mat.set_shader_parameter("k", _hush_k)
	mat.set_shader_parameter("rows", ROWS)
	mat.set_shader_parameter("middle", cam.unproject_position(rig.global_position + Vector3.UP * 1.1) / get_viewport().get_visible_rect().size)


func tell(events: Array[Dictionary]) -> int:
	if events.any(func(e: Dictionary) -> bool: return e["e"] in ["verdict", "drew", "burst", "fell"]):
		events = events.filter(func(e: Dictionary) -> bool: return e["e"] != "broken")
	var rite := events.filter(func(e: Dictionary) -> bool: return e["e"] in ["cut", "last_cut"])
	var hold := super(events.filter(func(e: Dictionary) -> bool: return e not in rite))
	for e: Dictionary in rite:  # the bells ring for him in red
		if e["e"] == "cut":
			_slash({"pos": e["pos"], "dir": Vector3.FORWARD.rotated(Vector3.UP, _rng.randf() * TAU), "r": 7.0, "arc": 2.6, "heavy": true, "tones": blade})
			shake = maxf(shake, 0.35)
			hold = maxi(hold, 2)
		else:
			_wall_ring(e["pos"], e["r"], 34, blade[0], blade[1], blade[2], 1.2)
			_embers(e["pos"] + Vector3.UP * 1.2, 18, 11.0)
			_slabs(e["pos"], 14)
			hold = maxi(hold, _landed(HitImpact.LAST, {}, events, e["pos"] + Vector3.UP * 1.2) + 2)
	for e: Dictionary in events:
		var tip := sim.terrain.grounded(e["pos"] + e.get("dir", Vector3.ZERO) * 2.3) if e.has("pos") else Vector3.ZERO
		match e["e"]:
			"cramped":
				_embers(e["pos"] + Vector3.UP * 1.1, 8, 2.0)
			"cracked":
				var heart: Vector3 = e["pos"] + Vector3.UP * (1.2 - 0.12 * e["n"])
				if e["beast"]:
					_broken = e["n"]
				_embers(heart, 10 + 6 * e["n"], 4.0 + e["n"])
				for i: int in 5 + 3 * e["n"]:  # plate, and what the plate was holding
					var a := _rng.randf() * TAU
					_bit(heart, Vector3(cos(a) * 4.5, _rng.randf_range(1.0, 4.5), sin(a) * 4.5), _rng.randf_range(0.03, 0.09), man.STEEL if i % 3 else SOOT)
				_wall_ring(e["pos"], 1.2 + 0.5 * e["n"], 16, blade[0], blade[1], blade[2], 0.3 + 0.2 * e["n"])
				shake = maxf(shake, 0.25 + 0.14 * e["n"])
				hold = maxi(hold, 4 + 2 * e["n"])
			"changed":
				_wear(e["beast"])
				for i: int in 46:
					var a := _rng.randf() * TAU
					var out := Vector3(cos(a), 0, sin(a))
					_bit(e["pos"] + out * 0.4 + Vector3.UP * _rng.randf_range(0.1, 1.3), out * _rng.randf_range(1.0, 5.0) + Vector3.UP * _rng.randf_range(0.5, 5.0), _rng.randf_range(0.04, 0.11) if i % 4 else _rng.randf_range(0.015, 0.045), SOOT if i % 4 else blade[1])
				hold = maxi(hold, 6)
			"howled":
				_wall_ring(e["pos"], 7.0, 36, blade[0], blade[1], blade[2], 3.4)
				_wall_ring(e["pos"], 3.4, 24, blade[0], blade[1], blade[2], 1.6)
				_embers(e["pos"] + Vector3.UP * 1.5, 60, 12.0)
				_dust(e["pos"], 18, Color(0.13, 0.115, 0.125), 10.0)
				_slabs(e["pos"], 26)
				_impact_at(e["pos"] + Vector3.UP * 1.9, HitImpact.LAST, Vector3.ZERO, [], "howled")
				shake = 0.9
				hold = maxi(hold, 14)
			"driven":
				_wall_ring(e["pos"], 3.2, 24, blade[0], blade[1], blade[2], 1.4)
				_embers(e["pos"] + Vector3.UP * 0.9, 26, 7.0)
				_impact_at(e["pos"] + Vector3.UP * 0.9, HitImpact.HEAVY, Vector3.ZERO, [], "driven")
				shake = maxf(shake, 0.7)
				hold = maxi(hold, 9)
			"cleft":
				if e["hit"]:
					_embers(e["pos"] + e["dir"] * 1.8 + Vector3.UP * 1.1, 5, 4.0)
					hold = maxi(hold, _landed(HitImpact.LIGHT, e, events, e["pos"] + e["dir"] * 1.8 + Vector3.UP * 1.1))
			"fell":
				_slabs(tip, 7)
				_dust(tip, 8, Color(0.13, 0.115, 0.125), 3.5)
				shake = maxf(shake, 0.25)
				if e["hit"]:
					hold = maxi(hold, _landed(HitImpact.HEAVY, e, events, e["pos"] + e["dir"] * 1.8 + Vector3.UP * 0.9))
			"drew":
				_embers(e["pos"] + Vector3.UP * 1.4, 16, 6.0)
				_wall_ring(tip, 2.4, 18, blade[0], blade[1], blade[2], 0.8)
				_slabs(tip, 9)
				shake = maxf(shake, 0.6)
				if e["hit"]:
					hold = maxi(hold, _landed(HitImpact.HEAVY, e, events, tip + Vector3.UP))
			"sawn":
				_embers(e["pos"] + Vector3.UP * 1.2, 12, 7.0)
				hold = maxi(hold, _landed(HitImpact.LIGHT, e, events, e["pos"] + Vector3.UP * 1.1))
			"reeled":
				_slabs(e["pos"] + e["dir"] * 0.6, 12)
				_dust(e["pos"], 10, Color(0.13, 0.115, 0.125), 5.0)
				_wall_ring(e["pos"], 2.6, 20, blade[0], blade[1], blade[2], 0.8)
				shake = maxf(shake, 0.4)
				if e["n"] > 1:
					hold = maxi(hold, _landed(HitImpact.HEAVY, e, events, e["pos"] + Vector3.UP))
			"verdict":
				_embers(e["pos"] + e["dir"] * 2.0 + Vector3.UP * 1.2, 8, 9.0)
				_dust(e["pos"], 10, Color(0.13, 0.115, 0.125), 7.0)
				shake = maxf(shake, 0.25)
				if e["hit"]:
					hold = maxi(hold, _landed(HitImpact.HEAVY, e, events, e["pos"] + e["dir"] * 1.6 + Vector3.UP * 1.2) + 1)
			"burst":
				_wall_ring(e["pos"], e["r"], 30, blade[0], blade[1], blade[2], 0.6 + 0.8 * e["k"])
				_embers(e["pos"] + Vector3.UP * 1.3, 8 + int(14 * e["k"]), 5.0 + 6.0 * e["k"])
				if e["k"] > 0.3 and e["n"] > 0:
					_slabs(e["pos"], 10 + int(14 * e["k"]))
					hold = maxi(hold, _landed(HitImpact.SPECIAL if e["k"] > 0.6 else HitImpact.HEAVY, {}, events, e["pos"] + Vector3.UP * 1.3))
				shake = maxf(shake, 0.25 + 0.55 * e["k"])
	return hold


## Broken paving, darker and smaller than the Vale's own.
func _slabs(at: Vector3, many: int = 16) -> void:
	for i: int in many:
		var a := TAU * i / many + _rng.randf_range(-0.2, 0.2)
		var out := Vector3(sin(a), 0, cos(a))
		_bit(at + out * 0.5 + Vector3.UP * 0.1, out * _rng.randf_range(1.5, 4.5) + Vector3.UP * _rng.randf_range(3.0, 7.5), _rng.randf_range(0.03, 0.11), Color(0.115, 0.105, 0.12) * _rng.randf_range(0.8, 1.2))


## The Hound's own colours were fire; his are what is left of a wound.
func _dust(at: Vector3, many: int, tone: Color, speed: float) -> void:
	if tone == RED[1]:
		_embers(at, many * 2, speed)
	else:
		super(at, many, tone, speed)


func _embers(at: Vector3, many: int, speed: float) -> void:
	for i: int in many:
		var a := _rng.randf() * TAU
		_bit(at, Vector3(cos(a), _rng.randf_range(-0.1, 0.9), sin(a)) * speed * _rng.randf_range(0.4, 1.0), _rng.randf_range(0.012, 0.04), blade[1] if i % 3 else blade[0])
