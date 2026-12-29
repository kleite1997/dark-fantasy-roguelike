class_name HoundSim
extends HeroSim
## The Hound. Claws leave a scent on whoever they open. Heavy is a leap onto the one he smells best, and a kill in his
## jaws gives the leap back. While he hunts he grows faster and hits harder; when he stops, it eats him. Hand-estimated.

const MOST_A_TICK: float = 0.85   # metres: a corner that held him in the air lets go of him, and he does not catch up at once
const AIR: Vector2i = Vector2i(7, 17)
const FAR: float = 9.0
const BITES: Array[int] = [23, 31, 39]
const OFF: Vector2i = Vector2i(45, 56)
const GRIP: int = 3            # claws that must be in a big one before he can hold on to it
const MOST: int = 6            # scent one body can carry

const NIGHT: Dictionary = {"length": 15, "hit": 5, "next": 8, "reach": 2.3, "arc": 150, "lunge": 15.0, "damage": 13, "stamina": 5, "knock": 1.5, "poise": 8}

var beast: bool = true         # false: the man he is by day
var heat: float = 0.0          # 0 starving, 1 in full hunt
var scent: Dictionary = {}     # foe id -> claws in it
var prey: Dead
var _from: Vector3
var _off: Vector3
var _since: int = 0


func is_beast() -> bool:
	return beast


func _init(seed_value: int, owned: Array[String] = []) -> void:
	super(seed_value, owned)
	(rules["player"]["light"] as Dictionary).merge(NIGHT, true)


func _own() -> Array:
	return ["leap", "maul"]


func _breathe() -> void:
	super()
	if not beast:
		return
	_since += 1
	if _since > 50:
		heat = maxf(0.0, heat - 0.012)
		if heat == 0.0 and hunted():
			hp = maxf(1.0, hp - 5.0 / 60.0)
	stats["speed"] = 1.1 + 0.3 * heat


## However he came to be the Hound, he is given a moment before it starts on him.
func _woken() -> void:
	heat = 0.5
	_since = -180


## What the tree and the relics add to how far he reaches.
func _reach() -> float:
	return stats["area"] * stats["scythe_area"]


func _warm(much: float) -> void:
	heat = minf(1.0, heat + much)
	_since = 0


func _swing_at(heavy: bool, stick: Vector2) -> bool:
	if not heavy:
		return super(heavy, stick)
	if busy() or dash_t > 3 or heal_t > 0 or stamina <= 0.0 or action in _own():
		return false
	var best: Dead = null
	var least := INF
	var want := stick_to_world(stick).normalized() if stick.length() > 0.2 else facing
	for f: Foe in around(pos, FAR):
		if _walled(pos, f.pos):
			continue
		var cost: float = _flat(f.pos, pos) + absf(want.signed_angle_to(_dir_to(f), Vector3.UP)) * 4.0 - 1.5 * scent.get(f.id, 0)
		if cost < least:
			least = cost
			best = f as Dead
	if best == null:  # nobody to leap at: his claws, so the button is never dead
		return super(false, stick)
	prey = best
	_from = pos
	action_face = _dir_to(prey)
	facing = action_face
	var big := prey.mass > 2.0
	_start("maul" if big else "leap", 60 if big else 31, AIR.y)
	_spend(26.0 if big else 16.0)
	return true


func _reap(_heavy: bool) -> void:
	var spec: Dictionary = rules["player"]["light"]
	var whole := combo == 3 and has("third_swing")
	var reach := float(spec["reach"]) * _reach()
	var any := false
	for f: Foe in struck(pos, reach + 1.7):
		if _flat(f.pos, pos) < reach + f.radius and (whole or _ahead(f) < deg_to_rad(float(spec["arc"])) * 0.5):
			any = true
			scent[f.id] = mini(MOST, int(scent.get(f.id, 0)) + 1)
			_strike(f, float(spec["damage"]) * (1.0 + 0.5 * heat) * (1.6 if whole else 1.0), action_face * float(spec["knock"]), "light")
			_shake(f as Dead, float(spec["poise"]))
	if any:
		_warm(0.10)
	events.append({"e": "clawed", "pos": pos, "dir": action_face, "hit": any})


func _act() -> void:
	super()
	if action not in ["leap", "maul"] or _by_itself():
		return
	if action_t >= AIR.x and action_t < OFF.x:
		iframes = maxi(iframes, 2)
	var up := 1.05 if action == "maul" else 0.0
	var spot := prey.pos - action_face * (prey.radius + _short())
	if action_t >= AIR.x and action_t <= AIR.y:
		var k := float(action_t - AIR.x) / (AIR.y - AIR.x)
		_place(_from.lerp(spot, k), _arc(k) + up * k)
	if action_t == AIR.y and _flat(pos, prey.pos) > prey.radius + 1.5:   # stone stood in the way: he comes down short of them
		pos.y = terrain.floor_at(pos, pos.y, 0.6)
		action_t = OFF.y
		action_len = OFF.y + 6 if action == "maul" else action_len
		return
	if action_t == AIR.y:
		if up > 0.0:
			_warm(0.2)
			events.append({"e": "leapt", "pos": prey.pos, "dir": action_face, "big": true})
		else:
			_lands_on()
			if prey.dead:  # and on to the next one
				action_len = action_t + 5
	if action == "maul" and action_t > AIR.y:
		if action_t < OFF.x and not prey.dead:
			_place(spot, up)
			prey.wait = maxi(prey.wait, 30)
			if action_t in BITES:
				_bite(26.0, 40.0)
				events.append({"e": "mauled", "pos": prey.pos, "dir": action_face, "n": BITES.find(action_t) + 1})
				if scent.get(prey.id, 0) < GRIP:  # nothing to hold on by: it throws him off
					action_t = OFF.x - 1
				elif action_t == BITES[-1]:  # and what he held on by tears out
					scent.erase(prey.id)
			_off = pos
		elif action_t < OFF.x:
			action_t = OFF.x
		if action_t >= OFF.x and action_t <= OFF.y:
			var k := float(action_t - OFF.x) / (OFF.y - OFF.x)
			_place(_off - action_face * 2.6 * k, up * (1.0 - k) + 0.8 * sin(k * PI))


## Its claws are in them.
func _lands_on() -> void:
	_warm(0.2)
	events.append({"e": "leapt", "pos": prey.pos, "dir": action_face, "big": false})
	_bite(58.0, 60.0)


## Whether something else moves him through this leap (Vault).
func _by_itself() -> bool:
	return false


## Metres before its prey at which it comes down.
func _short() -> float:
	return 0.42


## Metres off the ground, `k` of the way there.
func _arc(k: float) -> float:
	return 1.25 * sin(k * PI)


func _bite(much: float, poise: float) -> void:
	_strike(prey, (much + 9.0 * scent.get(prey.id, 0)) * (1.0 + 0.5 * heat), action_face * 2.0, "bite")
	_shake(prey, poise)


func _slay(f: Foe, push: Vector3) -> void:
	super(f, push)
	scent.erase(f.id)
	if not beast:
		return
	hp = minf(max_hp, hp + 9.0)
	stamina = max_stamina()
	_warm(0.3)
	events.append({"e": "fed", "pos": f.pos, "jaws": action in _own()})


func _place(at: Vector3, over: float) -> void:
	var high := maxf(_from.y, prey.pos.y)
	var p := vale().travel(Vector3(pos.x, high + over, pos.z), (at - pos).slide(Vector3.UP).limit_length(MOST_A_TICK), float(rules["player"]["radius"]), 0.6, false)
	pos = terrain.push_out(Vector3(p.x, terrain.floor_at(p, high, 0.6) + over, p.z), float(rules["player"]["radius"]), 0.6, false)
	vel = Vector3.ZERO
	on_ground = over <= 0.02
