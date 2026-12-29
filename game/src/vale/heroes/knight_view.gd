class_name KnightView
extends HeroView
## Only the figure for now, standing (`--guard`: ready to fight). His moves come once the design is agreed.
## `--look=g` is the one that was chosen: `--draw=60` he pulls the sword out of himself at that tick, `--quick` the way he does it
## in a fight, `--log` prints where everything is, to look for jumps.

var _since: int = 0


func _make_rig() -> HeroRig:
	var l: String = Args.get_value("look", "g")
	var k: HeroKnight = HeroPierced.new() if l == "g" else HeroOath.new() if l in HeroOath.TONES else HeroKnight.new()
	k.look = l
	return k


var _at: float = 0.0


func _move_now() -> String:
	return ("draw" if Args.has("quick") else "draw_long") if _at > 0.0 and rig is HeroPierced and (rig as HeroPierced).sheathed else ""


func _move_tick() -> float:
	return _at


func _smearing() -> bool:
	return rig is HeroPierced and (rig as HeroPierced).sweeping(_move_now(), _at)


func _dress() -> void:
	var k := rig as HeroKnight
	k.armed = Args.has("guard") or Args.has("orbit") and sim.t > 170
	if not (rig is HeroPierced):
		return
	var him := rig as HeroPierced
	if Args.has("guard") and not Args.has("draw"):
		him.sheathed = false
		return
	var from := int(Args.get_value("draw", "170" if Args.has("orbit") else "1000000"))
	if sim.t < from or not him.sheathed:
		return
	_at += 1.0
	if _at >= (him.quick.last / HeroPierced.DRAW_RATE if Args.has("quick") else him.pull.last):
		him.sheathed = false
	elif not Args.has("quick"):
		_felt(him, _at - 1.0, _at)


## What the world does about it.
func _felt(him: HeroPierced, was: float, now: float) -> void:
	var red := Color(0.62, 0.05, 0.07)
	var hole := him.chest * Vector3(0.05, 0.29, 0.22)
	if was < 64.0 and now >= 64.0:
		_bit(hole, him.chest.basis * Vector3(0.2, 0.5, 1.2), 0.03, red)
	if now > 80.0 and now < 104.0 and int(now) % 6 == 0:
		_bit(hole, him.chest.basis * Vector3(_rng.randf_range(-0.6, 0.6), 0.6, 1.4), 0.025, red)
	if was < 127.0 and now >= 127.0:  # it lets go of him
		for i: int in 16:
			var out := him.chest.basis * Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(0.2, 1.4), _rng.randf_range(0.6, 1.6))
			_bit(hole, out * _rng.randf_range(1.5, 4.0), _rng.randf_range(0.015, 0.045), red if i % 3 == 0 else HeroOath.PELT)
		shake = maxf(shake, 0.22)
	if was < HeroPierced.OUT and now >= HeroPierced.OUT:  # and strikes the stones
		var at := him.sword * Vector3(0, -HeroPierced.LONG, 0)
		at = sim.terrain.grounded(at)
		for i: int in 14:
			var out := Vector3(_rng.randf_range(-1.0, 1.0), 0, _rng.randf_range(-1.0, 1.0)) * 2.4
			_bit(at, out + Vector3.UP * _rng.randf_range(1.0, 3.2), _rng.randf_range(0.025, 0.075), Color(0.20, 0.18, 0.19) * _rng.randf_range(0.8, 1.2))
		for i: int in 8:
			_bit(at, him.global_basis * Vector3(_rng.randf_range(-1.6, 1.6), _rng.randf_range(2.0, 4.5), _rng.randf_range(0.5, 3.5)), 0.035, Color(1.0, 0.62, 0.35))
		shake = maxf(shake, 0.38)


func _draw_hero(between: float, cam: Camera3D) -> void:
	var fresh := sim.t != _since
	_since = sim.t
	super(between, cam)
	if fresh and Args.has("log") and rig is HeroPierced:
		(rig as HeroPierced).report(sim.t, _at)
