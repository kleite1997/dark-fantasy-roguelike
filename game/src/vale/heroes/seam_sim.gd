class_name SeamSim
extends HeroSim
## The Seamstress. Her needles sew whoever they pass through to the one before. What hurts one of them hurts the others,
## and none can walk away from the rest. Heavy hauls the thread in: all of them meet in one place. Weak up close.

const MOST: int = 6
const SPEED: float = 34.0
const SHARED: float = 0.45     # of every wound, to each of the others
const LEASH: float = 6.5       # metres two neighbours on the thread can be apart
const HAUL: Vector2i = Vector2i(24, 36)

var seam: Array[Dead] = []            # in the order she sewed them
var needles: Array[Dictionary] = []   # {pos, prev, dir, foe, t}
var knot: Vector3
var _sharing: bool = false


func _init(seed_value: int, owned: Array[String] = []) -> void:
	super(seed_value, owned)
	(rules["player"]["light"] as Dictionary).merge({"length": 26, "hit": 11, "next": 18, "lunge": 0.0, "damage": 16, "stamina": 9, "poise": 12}, true)
	(rules["player"]["heavy"] as Dictionary).merge({"length": 60, "hit": HAUL.x, "next": 52, "lunge": 0.0, "stamina": 28}, true)


func sewn(f: Foe) -> bool:
	return f in seam


## A needle goes for whoever has no thread yet, if one stands in that direction.
func _aim(stick: Vector2) -> Vector3:
	var want := stick_to_world(stick).normalized() if stick.length() > 0.2 else facing
	var best := want
	var least := INF
	for f: Foe in around(pos, 16.0):
		var to := _dir_to(f)
		var cost: float = _flat(f.pos, pos) + absf(want.signed_angle_to(to, Vector3.UP)) * 6.0 + (9.0 if sewn(f) else 0.0)
		if cost < least:
			least = cost
			best = to
	return best


func _swing_at(heavy: bool, stick: Vector2) -> bool:
	if heavy and seam.size() < 2:
		return false
	if not super(heavy, stick):
		return false
	if heavy:
		var mid := Vector3.ZERO
		var weight := 0.0
		for f: Dead in seam:  # the heaviest moves least
			mid += f.pos * f.mass
			weight += f.mass
		knot = terrain.grounded(mid / weight)
		action_face = (knot - pos).slide(Vector3.UP).normalized()
		facing = action_face
	return true


func _reap(heavy: bool) -> void:
	if heavy:
		events.append({"e": "taut", "pos": knot, "n": seam.size()})
		return
	needles.append({"pos": pos + action_face * 0.9 + Vector3.UP * 1.35, "prev": pos + Vector3.UP * 1.35, "dir": action_face, "t": 0})
	events.append({"e": "needle", "pos": pos + action_face * 0.9 + Vector3.UP * 1.35})


func _act() -> void:
	super()
	seam = seam.filter(func(f: Dead) -> bool: return not f.dead)
	for n: Dictionary in needles:
		n["t"] += 1
		n["prev"] = n["pos"]
		n["pos"] += n["dir"] * SPEED / 60.0
		n["pos"].y = lerpf(n["pos"].y, terrain.height(n["pos"].x, n["pos"].z) + 1.15, 0.2)
		for f: Foe in around(n["pos"], 1.6):
			if _flat(f.pos, n["pos"]) < f.radius + 0.35:
				n["t"] = 999
				_sew(f as Dead, n["dir"])
				break
	needles = needles.filter(func(n: Dictionary) -> bool: return n["t"] < 34)
	_hold_together()
	if action == "heavy_attack" and action_t > HAUL.x and action_t <= HAUL.y:
		var k := float(action_t - HAUL.x) / (HAUL.y - HAUL.x)
		for f: Dead in seam:
			_to(f, "broken")
			f.windup = 0
			var at := f.pos.lerp(knot, pow(k, 3.0) * (0.75 if f.mass < 2.0 else 0.4))
			f.pos = terrain.grounded(at) + Vector3.UP * (sin(k * PI) * 1.1 if f.mass < 2.0 else 0.0)
		zones = zones.filter(func(z: Dictionary) -> bool: return z["foe"] not in seam)
		if action_t == HAUL.y:
			_meet()


func _sew(f: Dead, way: Vector3) -> void:
	if f not in seam:
		seam.append(f)
		if seam.size() > MOST:
			seam.pop_front()
	events.append({"e": "sewn", "pos": f.pos + Vector3.UP * 1.15, "n": seam.size()})
	_strike(f, float(rules["player"]["light"]["damage"]), way * 2.0, "needle")
	_shake(f, 12.0)


func _hold_together() -> void:
	for i: int in range(1, seam.size()):
		var a := seam[i - 1]
		var b := seam[i]
		var gap := (b.pos - a.pos).slide(Vector3.UP)
		if gap.length() > LEASH:
			var fix := gap.normalized() * (gap.length() - LEASH) * 0.2
			a.pos += fix * b.mass / (a.mass + b.mass)
			b.pos -= fix * a.mass / (a.mass + b.mass)


func _meet() -> void:
	var many := seam.duplicate()
	events.append({"e": "hauled", "pos": knot, "n": many.size()})
	_sharing = true
	for f: Dead in many:
		_strike(f, 24.0 * many.size(), ((f.pos - knot).slide(Vector3.UP).normalized() + Vector3.UP) * 3.0, "haul")
	_sharing = false
	seam.clear()


## One thread, one wound.
func _strike(f: Foe, dmg: float, push: Vector3, source: String) -> void:
	super(f, dmg, push, source)
	if _sharing or f not in seam:
		return
	_sharing = true
	for o: Dead in seam.duplicate():
		if o != f:
			super(o, dmg * SHARED, Vector3.ZERO, "thread")
			events.append({"e": "shared", "from": f.pos, "pos": o.pos})
	_sharing = false
