extends RefCounted
## The eight things on trial, each as one script that both bodies play. `now` and `new` say what differs; everything else is the same.

const REACH_IN: float = 0.25       # metres the points should be inside him on the tick a thrust lands
const LANDS: int = 17              # the tick Guard Piercer lands
const STEPS: Vector2 = Vector2(0.45, 1.35)      # how much a drawn step may be shortened or lengthened before it stops looking like itself


static func all() -> Dictionary:
	return {
		"walk": {"who": "man", "ticks": 260, "go": func(t: int) -> Vector3: return Vector3(0, 0, 1.4) if t > 20 and t < 220 else Vector3.ZERO, "new": {"arms_on": true}},
		"turn": {"who": "man", "ticks": 330, "go": _bends, "new": {"arms_on": false, "turns_on": true}},
		"heavy": {"who": "man", "move": "iron_verdict", "new": {"arms_on": true}},
		"thrust": {"who": "man", "move": "guard_piercer", "foe_at": 3.6, "art": &"guard_piercer", "new": {"arms_on": true}},
		"parry": {"who": "man", "move": "guard_parry", "then": "riposte", "new": {"arms_on": true}},
		"leap": {"who": "wolf", "move": "leap", "new": {"arms_on": true}},
		"ramp": {"who": "man", "ticks": 420, "go": func(t: int) -> Vector3: return Vector3(0, 0, 1.6) if t > 10 and t < 400 else Vector3.ZERO, "floor": ground, "new": {"arms_on": false, "ground_on": true}},
		"arms": {"who": "man", "move": "cut_down", "then": "cut_back", "last": "cut_fall", "new": {"arms_on": true}}}


static func _bends(t: int) -> Vector3:
	if t < 20 or t > 280:
		return Vector3.ZERO
	return Vector3(0, 0, 5.0) if t < 100 else Vector3(5.0, 0, 0) if t < 190 else Vector3(-5.0, 0, 0)


## Two metres flat, up 20 degrees, a landing, down 15, then four steps of 18 cm up.
static func ground(p: Vector3) -> float:
	var z := p.z
	var up := tan(deg_to_rad(20.0))
	var down := tan(deg_to_rad(15.0))
	if z < 1.0:
		return 0.0
	if z < 3.5:
		return (z - 1.0) * up
	if z < 4.5:
		return 2.5 * up
	if z < 7.0:
		return 2.5 * up - (z - 4.5) * down
	if z < 7.6:
		return 2.5 * (up - down)
	return 2.5 * (up - down) + 0.18 * minf(4.0, floorf((z - 7.6) / 0.40) + 1.0)


## [drive spec, body] for one side of a trial.
static func side(name: String, fresh: bool, under: Node, here: String, at: float = -1.0) -> Array:
	var one: Dictionary = all()[name]
	var man: bool = one["who"] == "man"
	var maker: GDScript = load(here + ("/man_new.gd" if man else "/wolf_new.gd")) if fresh else (HeroReeve if man else ArtsWolf)
	var rig: HeroRig = maker.new()
	under.add_child(rig)
	ArtPoses.teach(rig)
	var spec := one.duplicate()
	if one.has("move"):
		var names: Array = [one["move"]]
		for key: String in ["then", "last"]:
			if one.has(key):
				names.append(one[key])
		if name == "leap" and fresh:
			names = ["leap_low"]
		spec["move"] = names.map(func(n: String) -> Array: return [n, {"cut_down": 26, "cut_back": 22}.get(n, int((rig.moves[n] as Keyed).last))])
		spec["lead"] = 40
		spec["ticks"] = 40 + spec["move"].reduce(func(sum: int, m: Array) -> int: return sum + int(m[1]), 0) + 30
	if fresh:
		for key: String in one["new"]:
			rig.set(key, one["new"][key])
		if one["new"].get("arms_on", false) and spec.has("move"):
			rig.plan = load(here + "/arm_plan.gd").new()
			for m: Array in spec["move"]:
				rig.plan.make(maker, m[0], under)
	if name == "leap":
		spec["up"] = _low if fresh else _high
		spec["carry"] = func(_m: String, t: int) -> float: return 4.0 / 10.0 if t > 7 and t <= 17 else 0.0
	if name == "thrust":
		_thrust(spec, fresh, at if at > 0.0 else float(one["foe_at"]))
	return [spec, rig]


## As the game has it: 1.25 m high in ten ticks, a half sine.
static func _high(_m: String, t: int) -> float:
	return 1.25 * sin(clampf((t - 7) / 10.0, 0.0, 1.0) * PI)


## A thrown body: a parabola, no higher than it needs to be to clear what it leaps over.
static func _low(_m: String, t: int) -> float:
	var k := clampf((t - 7) / 10.0, 0.0, 1.0)
	return 0.42 * 4.0 * k * (1.0 - k)


## Both walk the drawn steps (ArtStep). The game's stops `gap` from his near side; on trial they are scaled so that the points
## arrive on their tick. `foe`: extra metres on this tick, given what the drawn step does. The near side of the foe is at `far`.
static func _thrust(spec: Dictionary, fresh: bool, far: float) -> void:
	spec["far"] = far
	var step: ArtStep = ArtBook.open().art(&"guard_piercer").steps[0]
	var gone := [0.0]
	var tip := 2.58                 # metres before his middle the points are on the tick it lands: measured by trials_compare (he stands at 1.4 m and does not step)
	var scale := clampf((far + REACH_IN - tip) / step.metres, STEPS.x, STEPS.y)
	spec["foe"] = func(_m: String, t: int, on: float) -> float:
		if t <= 1:
			gone[0] = 0.0
		var want := minf(on * (scale if fresh else 1.0), maxf(0.0, far - step.gap - gone[0]))      # neither ever walks into him
		gone[0] += want
		return want - on
