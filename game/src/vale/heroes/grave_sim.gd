class_name GraveSim
extends HeroSim
## The Gravedigger. On his back the coffin stops blows from behind and slows him. Set down, it leaves him quick with the
## spade, and she takes hold of whoever comes near it. Called back, it runs over everyone on the way. Hand-estimated.

const FALL: float = 2.3        # metres in front of him, for the heavy blow
const BITE: int = 62           # tick of the heavy blow when the lid shuts
const SET: int = 19            # tick when it stands
const PULL: Vector2i = Vector2i(13, 28)  # it leaves, it arrives
const HOLD: int = 84           # ticks she keeps someone

var down: bool = false
var box: Vector3               # where it stands
var box_yaw: float = 0.0
var box_from: Vector3
var held: Dead
var held_t: int = 0
var hungry: float = 0.0
var _rest_t: int = 0
var _run_over: Array[int] = []


func _init(seed_value: int, owned: Array[String] = []) -> void:
	super(seed_value, owned)
	(rules["player"]["heavy"] as Dictionary).merge({"length": 98, "hit": 35, "next": 78, "damage": 58, "lunge": 0.0}, true)
	(rules["player"]["light"] as Dictionary).merge({"length": 24, "hit": 8, "next": 15, "stamina": 9}, true)
	stats["speed"] = 0.86


func _own() -> Array:
	return ["plant", "recall"]


func mouth() -> Vector3:
	return terrain.grounded(pos + action_face * FALL)


func _third() -> void:
	action_face = facing
	if down:
		box_from = box
		action_face = (box - pos).slide(Vector3.UP).normalized()
		facing = action_face
		_run_over.clear()
		_start("recall", 40, PULL.x)
		_spend(16.0)
	else:
		_start("plant", 30, SET)


func _swing_at(heavy: bool, stick: Vector2) -> bool:
	return false if heavy and down else super(heavy, stick)


func _reap(heavy: bool) -> void:
	if not heavy:
		super(heavy)
		return
	_crush(1.9, 1.0, 3.5)
	events.append({"e": "grave_down", "pos": mouth()})


func _act() -> void:
	super()
	match action:
		"heavy_attack":
			if action_t > 44 and action_t < BITE:
				for f: Foe in around(mouth(), 3.4):
					if f.mass < 5.0 and not f.dead:
						var to := mouth() - f.pos
						f.pos += Vector3(to.x, 0, to.z) * (0.03 if action_t < 54 else 0.16)
			if action_t == BITE:
				_crush(1.7, 2.2, 0.0)
				_keep(mouth())
				events.append({"e": "grave_shut", "pos": mouth()})
		"plant":
			if action_t == SET:
				down = true
				box = terrain.grounded(pos + Vector3(0.95, 0, -0.5).rotated(Vector3.UP, atan2(action_face.x, action_face.z)))
				box_yaw = atan2(action_face.x, action_face.z)
				stats["speed"] = 1.14
				events.append({"e": "grave_set", "pos": box})
				for f: Foe in around(box, 2.2):
					_strike(f, 16.0, (f.pos - box).normalized() * 6.0, "set")
		"recall":
			if action_t >= PULL.x and action_t <= PULL.y:
				_come(float(action_t - PULL.x) / (PULL.y - PULL.x))
	if down and action != "recall":
		_feed()


func _come(k: float) -> void:
	held = null
	hungry = 0.0
	box = box_from.lerp(pos, k * k)
	for f: Foe in around(box, 1.5):
		if f.id not in _run_over:
			_run_over.append(f.id)
			_strike(f, 46.0, (pos - box_from).normalized() * 7.0, "chain")
			_shake(f as Dead, 60.0)
	if k >= 1.0:
		down = false
		stats["speed"] = 0.86
		events.append({"e": "grave_home", "pos": pos, "hit": _run_over.size()})


## She keeps one at a time, pulls them to the lid and squeezes.
func _feed() -> void:
	_rest_t = maxi(0, _rest_t - 1)
	if held != null and held.dead:
		held = null
		_rest_t = 30
	if held == null:
		hungry = move_toward(hungry, 0.0, 0.05)
		if _rest_t == 0:
			var near := nearest(box, 4.4) as Dead
			if near != null and near.mass < 5.0:
				held = near
				held_t = HOLD
				events.append({"e": "taken", "pos": near.pos})
		return
	hungry = move_toward(hungry, 1.0, 0.16)
	box_yaw = lerp_angle(box_yaw, atan2(held.pos.x - box.x, held.pos.z - box.z), 0.12)  # it turns to look
	held_t -= 1
	_to(held, "broken")
	held.windup = 0
	var front := box + Vector3(sin(box_yaw), 0, cos(box_yaw)) * 0.95
	held.pos = held.pos.lerp(Vector3(front.x, held.pos.y, front.z), 0.10)
	if held_t % 14 == 0:
		_strike(held, 9.0, Vector3.ZERO, "her")
	if held_t <= 0:
		held = null
		_rest_t = 40


func _keep(at: Vector3) -> void:
	for g: Dictionary in gems.filter(func(g: Dictionary) -> bool: return _flat(g["pos"], at) < 2.5):
		tree.embers += int(g["v"])  # what she takes in, she keeps for him
		gems.erase(g)


func _hurt(amount: float, from: Vector3, source: String) -> bool:
	if not down and iframes == 0 and (from - pos).normalized().dot(facing) < -0.3:
		iframes = 16
		events.append({"e": "lid_stops", "pos": pos})
		return false
	return super(amount, from, source)


func _crush(r: float, times: float, knock: float) -> void:
	var spec: Dictionary = rules["player"]["heavy"]
	for f: Foe in around(mouth(), r + 1.0):
		if _flat(f.pos, mouth()) < r + f.radius:
			_strike(f, float(spec["damage"]) * times, action_face * knock, "heavy")
			_shake(f as Dead, float(spec["poise"]) * 2.0)
