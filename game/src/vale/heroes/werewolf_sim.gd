class_name WerewolfSim
extends HoundSim
## One man, two sets of rules. By night he is the Hound: he dies if he stops. By day he is the Huntsman, and his strength
## is to stand: the longer he keeps his ground, the harder the spear. Heavy plants it for whoever comes at him. Third
## throws the chain from his wrist and hauls someone onto the point. His wounds bleed, and the Hound will smell them.

const DAY: Dictionary = {"length": 24, "hit": 7, "next": 14, "reach": 3.5, "arc": 38, "lunge": 5.0, "damage": 19, "stamina": 11, "knock": 3.0, "poise": 16}
const SET: Vector2i = Vector2i(7, 66)      # ticks between which the planted spear stops them
const STOP: float = 3.5                    # metres: a step and the length of the spear
const RELEASE: int = 26                    # when the body comes off the spear
const RIP: Array[int] = [8, 17, 30]        # wounds in one too heavy to lift
const THROW: Vector2i = Vector2i(10, 16)
const HAUL: Vector2i = Vector2i(19, 28)
const CHAIN: float = 10.0
# where whoever hangs on the spear is: tick, metres ahead, metres up
const HOIST: Array[Vector3] = [Vector3(0, 2.0, 0.0), Vector3(6, 1.7, 0.15), Vector3(17, 0.55, 2.0), Vector3(20, 0.9, 2.05), Vector3(26, 2.25, 0.0)]

# the change of body, in ticks from its start
const TURN: int = 120                      # the last third he can already run
const CRACKS: Array[int] = [14, 24, 34, 42]
const SWAP: int = 50
const HOWL: int = 60

var turn_long: int = TURN
var cracks: Array[int] = CRACKS
var swap: int = SWAP
var howl: int = HOWL
var steady: float = 0.0        # 0 on the move, 1 rooted
var stuck: Dead                # who is on the spear
var snared: Dead               # who the chain has
var chain_wait: int = 0
var cramped: bool = false      # it is night and there is no room here for the Hound: he stays a man until there is
var _drag: Vector3


func _init(seed_value: int, owned: Array[String] = []) -> void:
	super(seed_value, owned)
	become(false)


## What decides which body he has. Now it is the hour alone; a choice of the player's would go here.
func wants_beast() -> bool:
	return is_night()


## Nightfall waits for him to finish what he is doing, but not for long: he does it with his feet on the ground.
func _pass_time() -> void:
	super()
	cramped = cramped and wants_beast()
	if turn_t == 0 and wants_beast() != beast:
		if t <= 1:
			become(wants_beast())
		elif action == "" and dash_t == 0 and heal_t == 0 and on_ground and _has_room():
			begin_turn(turn_long)
	if turn_t > 0:
		_turning(turn_len - turn_t)


## Asked before anything of him changes. Whoever has a body that needs more room than his says no here.
func _has_room() -> bool:
	return true


func _turning(at: int) -> void:
	if beast == wants_beast() and at < swap:  # the hour ran back: nothing to do
		return
	if at in cracks:
		events.append({"e": "cracked", "pos": pos, "n": cracks.find(at) + 1, "beast": not beast})
	elif at == swap:
		become(not beast)
		events.append({"e": "changed", "pos": pos, "beast": beast})
	elif at == howl and beast:
		_warm(1.0)
		events.append({"e": "howled", "pos": pos})
		for f: Foe in struck(pos, 6.5):
			_strike(f, 12.0, (f.pos - pos).slide(Vector3.UP).normalized() * 9.0, "howl")
			_shake(f as Dead, 45.0)


func _wait_for_turn() -> void:
	super()
	become(wants_beast())


func recall(d: Dictionary) -> void:
	super(d)
	become(wants_beast())


func become(p_beast: bool) -> void:
	cramped = false
	beast = p_beast
	heat = 0.0
	steady = 0.0
	stuck = null
	snared = null
	(rules["player"]["light"] as Dictionary).merge(NIGHT if beast else DAY, true)
	stats["speed"] = 1.1 if beast else 0.92


func _own() -> Array:
	return ["leap", "maul", "brace", "skewer", "drive", "chain"]


func _breathe() -> void:
	super()
	if beast:
		return
	chain_wait = maxi(0, chain_wait - 1)
	steady = clampf(steady + (0.014 if vel.slide(Vector3.UP).length() < 1.6 and dash_t == 0 else -0.05), 0.0, 1.0)


func _firm() -> float:
	return 1.0 + 0.6 * steady


func _swing_at(heavy: bool, stick: Vector2) -> bool:
	if not beast and not heavy and action == "brace" and action_t >= SET.x:
		action = ""  # straight out of it into a thrust
	if beast or not heavy:
		return super(heavy, stick)
	if busy() or dash_t > 3 or heal_t > 0 or stamina <= 0.0 or action in _own():
		return false
	if action != "" and not (_swinging() and action_t >= int(_blow_spec()["next"])):
		return false
	action_face = _aim(stick)
	facing = action_face
	combo = 0
	_start("brace", 76, SET.x)
	_spend(14.0)
	return true


func _third() -> void:
	if not beast:
		_throw()


func _throw() -> void:
	if held_by_turn() or chain_wait > 0 or stamina <= 0.0:
		return
	action_face = _aim(Vector2.ZERO)
	snared = null
	var least := INF
	for f: Foe in around(pos, CHAIN):
		var cost := _flat(f.pos, pos) + _ahead(f) * 5.0
		if _ahead(f) < 1.0 and cost < least and _clear_to(f):
			least = cost
			snared = f as Dead
	if snared != null:
		action_face = _dir_to(snared)
	facing = action_face
	chain_wait = 100
	_start("chain", 40, THROW.y)
	_spend(16.0)


## Nothing between him and them, and not a floor above or below: the chain is drawn tight along the ground.
func _clear_to(f: Foe) -> bool:
	return absf(f.pos.y - pos.y) <= 2.8 and not _walled(pos, f.pos)


## Two thrusts that go through whoever stands in line, then the shaft all the way round to make room.
func _reap(heavy: bool) -> void:
	if beast:
		super(heavy)
		return
	var spec: Dictionary = rules["player"]["light"]
	var wide := combo == 3
	var any := false
	for f: Foe in struck(pos, float(spec["reach"]) + 1.7):
		var d := _flat(f.pos, pos) - f.radius
		if d < float(spec["reach"]) and (_ahead(f) < deg_to_rad(200.0 if wide else float(spec["arc"])) * 0.5 or d < 0.4):
			any = true
			scent[f.id] = mini(MOST, int(scent.get(f.id, 0)) + 1)
			_strike(f, float(spec["damage"]) * _firm() * (1.3 if wide else 1.0), (_dir_to(f) if wide else action_face) * float(spec["knock"]) * (3.0 if wide else 1.0), "light")
			_shake(f as Dead, float(spec["poise"]) * (1.6 if wide else 1.0))
	events.append({"e": "thrust", "pos": pos, "dir": action_face, "hit": any, "wide": wide})


func _act() -> void:
	super()
	match action:
		"brace":
			if action_t >= SET.x and action_t <= SET.y:
				steady = minf(1.0, steady + 0.02)
				for f: Dead in around(pos, 4.5):
					if f.state == "strike" and _reaches(pos, f) and _flat(f.pos, pos) - f.radius < STOP and _ahead(f) < 1.0:
						_gore(f)
						return
		"skewer":
			_carry()
		"drive":
			_twist()
		"chain":
			_haul()


## He does not flinch behind it, and what he sees coming ends on the point.
func _hurt(amount: float, from: Vector3, source: String) -> bool:
	if not beast and action == "brace" and action_t >= SET.x and action_t <= SET.y and (from - pos).normalized().dot(action_face) > 0.4:
		for f: Dead in around(from, 0.6):
			if not f.dead and _flat(f.pos, pos) < 4.6:
				_gore(f)
				return false
	if action in ["skewer", "drive"]:
		return false
	var held := snared
	if super(amount, from, source):
		if held != null and action != "chain":
			snared = null
		return true
	return false


func _gore(f: Dead) -> void:
	stuck = f
	snared = null
	action_face = _dir_to(f)
	facing = action_face
	zones = zones.filter(func(z: Dictionary) -> bool: return z["foe"] != f)
	_to(f, "broken")
	f.windup = 0
	scent[f.id] = MOST
	var heavy_one := f.mass > 2.0
	_start("drive" if heavy_one else "skewer", 50 if heavy_one else 48, 0)
	events.append({"e": "gored", "pos": f.pos, "dir": action_face, "big": heavy_one})
	_pierce(30.0)
	iframes = maxi(iframes, 20)


## Nobody dies on the spear before he has thrown them off it.
func _pierce(much: float) -> void:
	_strike(stuck, minf(much * _firm(), _spared(stuck)), Vector3.ZERO, "spear")


## The most a blow may do before everything that multiplies it (a crit on someone broken is 2.8), if it is to leave them alive.
func _spared(f: Dead) -> float:
	var more: float = 2.8 * stats["scythe_damage"] * (stats["damage"] + (float(rules["ultimate"]["pact"]["damage"]) if dark_t > 0 else 0.0))
	return maxf(0.0, f.hp - 1.0) / (more * (1.4 if has("executioner") else 1.0))


## He steps in behind the point, so nobody hangs at arm's length from it.
func _step_in() -> void:
	var gap := _flat(stuck.pos, pos) - stuck.radius - 1.55
	if action_t <= 6 and gap > 0.0:
		_carry_him(action_face * gap * 0.4)


## Someone held at the end of the fork: as far out as it is long, or as far as the wall behind them lets him.
func _hold_out(f: Dead, far: float, high: float) -> void:
	var at := vale().travel(pos, action_face * far, minf(0.35, f.radius * 0.8), 0.7)
	f.pos = Vector3(at.x, terrain.floor_at(at, at.y, 0.7) + high, at.z)


func _carry() -> void:
	if stuck == null or action_t > RELEASE:
		return
	iframes = maxi(iframes, 4)
	var i := 0
	while i < HOIST.size() - 2 and HOIST[i + 1].x <= action_t:
		i += 1
	var k := smoothstep(HOIST[i].x, HOIST[i + 1].x, float(action_t))
	var at := HOIST[i].lerp(HOIST[i + 1], k)
	_step_in()
	if action_t <= 6:
		at.y = lerpf(_flat(stuck.pos, pos), at.y, action_t / 6.0)
	_hold_out(stuck, at.y, at.z)
	if not stuck.dead:
		_to(stuck, "broken")
	if action_t == RELEASE:
		var spot := stuck.pos
		events.append({"e": "slammed", "pos": spot, "dir": action_face, "n": struck(spot, 2.8).size()})
		for f: Foe in struck(spot, 2.8):
			_strike(f, (74.0 if f == stuck else 44.0) * _firm(), (f.pos - spot).slide(Vector3.UP).normalized() * 6.0 + Vector3.UP * 2.0, "slam")
			_shake(f as Dead, 60.0)
		stuck = null


func _twist() -> void:
	if stuck == null:
		return
	iframes = maxi(iframes, 4)
	_to(stuck, "broken")
	_step_in()
	var n := RIP.find(action_t)
	if n >= 0:
		events.append({"e": "wrenched", "pos": stuck.pos, "dir": action_face, "n": n + 1})
		_carry_foe(stuck, action_face * 0.25)
		if n < 2:
			_pierce(34.0)
		else:
			_strike(stuck, 62.0 * _firm(), action_face * 5.0, "spear")
			stuck = null


func _haul() -> void:
	if action_t == THROW.y and snared != null:
		if snared.dead or _flat(snared.pos, pos) > CHAIN + 1.0 or not _clear_to(snared):
			snared = null
			return
		_drag = snared.pos
		events.append({"e": "snared", "pos": snared.pos, "dir": action_face})
		_strike(snared, minf(8.0, _spared(snared)), Vector3.ZERO, "chain")
		_shake(snared, 40.0)
	if snared == null or action_t <= THROW.y:
		return
	if snared.dead:
		snared = null
		return
	if snared.mass > 2.0:  # it is he who would come
		if action_t == HAUL.y:
			_carry_foe(snared, _dir_to(snared) * -0.8)
			snared = null
		return
	_to(snared, "broken")
	snared.windup = 0
	if action_t < HAUL.x:
		snared.pos = Vector3(_drag.x, snared.pos.y, _drag.z)
	else:
		var k := pow(float(action_t - HAUL.x) / (HAUL.y - HAUL.x), 1.6)
		_carry_foe(snared, _drag.lerp(pos + action_face * HOIST[0].y, k) - snared.pos, 0.9 * sin(k * PI))
		if action_t == HAUL.y and _flat(snared.pos, pos) > HOIST[0].y + 1.5:   # caught on a corner on the way
			snared = null
		elif action_t == HAUL.y:
			_gore(snared)
