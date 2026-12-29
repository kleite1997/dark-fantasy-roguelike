class_name PiercedSim
extends WerewolfSim
## The Pierced. By day he wears his sword through his own chest, because it is what keeps the Hound in. The first blow of a
## fight is the pull that takes it out. While it is out the Hound stirs: he hits harder and harder, and once it is wide awake
## it starts on him. Third drives the sword back in, and everything that was coming out bursts from him: the more it had
## stirred, the wider. Then the next blow is a pull again. By night the sword stands half out of the Hound's back, further the
## better the hunt goes, and Third rolls him up round it: a wheel with an edge, through everyone in the way. Numbers estimated by hand, not yet played by anyone.

const CUTS: Dictionary = {"length": 28, "hit": 8, "next": 15, "reach": 3.4, "arc": 170, "lunge": 7.0, "damage": 23, "third": 1.6, "stamina": 12, "knock": 4.0, "poise": 15}
const JUDGED: Dictionary = {"length": 66, "hit": 32, "next": 46, "reach": 4.7, "arc": 250, "lunge": 9.0, "damage": 82, "stamina": 28, "knock": 11.0, "poise": 80}
const DRAW: Vector3i = Vector3i(46, 18, 25)      # length, when it lands, when the next may follow
const SHUT: Vector2i = Vector2i(60, 18)
const WHEEL: Vector3i = Vector3i(46, 8, 30)     # length, first and last tick it cuts
const ROAD: float = 8.5                          # metres it rolls
const GAUGE: Dictionary = {"light": 1.3, "heavy": 3.2, "burst": 1.5, "bite": 2.0, "blade": 1.3, "spear": 1.6, "slam": 1.6}   # what one hit is worth to the ultimate
const LEFT_ALONE: int = 170                      # ticks without anyone near before he puts it back

var driven: int = 97                             # at dawn: when he has it all the way in again; -1 for who has no sword to put there
var sheathed: bool = true
var stir: float = 0.0
var pulled: bool = false                         # the ultimate had to take the sword out first
var _alone: int = 0
var _sawn: Dictionary = {}                       # foe id -> tick it was last cut by the wheel


func _init(seed_value: int, owned: Array[String] = []) -> void:
	super(seed_value, owned)
	turn_long = 165
	cracks = [26, 44, 58, 66]
	swap = 74
	howl = 88


## The sword goes back in before anything else: if it is out when the light goes, he puts it in first. It does not help.
func begin_turn(ticks: int = 90) -> bool:
	if not beast and not sheathed:
		_put_back()
		return false
	return super(ticks)


func _turning(at: int) -> void:
	super(at)
	if at < howl:
		_hush()
	if at == 6 and not beast:
		events.append({"e": "hush", "pos": pos, "ticks": howl - 8})
	if at == driven and not beast:
		events.append({"e": "driven", "pos": pos})


func become(p_beast: bool) -> void:
	super(p_beast)
	sheathed = not p_beast
	stir = 0.0
	if p_beast:
		_woken()
	if not p_beast:
		(rules["player"]["light"] as Dictionary).merge(CUTS, true)
		(rules["player"]["heavy"] as Dictionary).merge(JUDGED, true)
		stats["speed"] = 0.96


## Rested, or woken where he last rested: nothing of the fight is left in him.
func _fill() -> void:
	super()
	sheathed = not beast
	stir = 0.0
	if beast:
		_woken()
	else:
		heat = 0.0
	prey = null
	scent.clear()
	_alone = 0


func _ultimate() -> void:
	super()
	if busy():
		pulled = not beast and sheathed
		if not beast:
			sheathed = false


## Every blow of his own takes what the tree and the relics give, and fills the ultimate. The rite and the bells do not pass here.
func _strike(f: Foe, dmg: float, push: Vector3, source: String) -> void:
	if GAUGE.has(source) and not f.dead:
		dmg *= stats["scythe_damage"]
		_charge(GAUGE[source])
	super(f, dmg, push, source)


func _own() -> Array:
	return ["leap", "maul", "draw", "shut", "wheel"]


func _firm() -> float:
	return 1.0 + 0.5 * stir


func _breathe() -> void:
	super()
	if beast:
		return
	stats["speed"] = 0.96
	if sheathed:
		return
	stir = minf(1.0, stir + 0.0007)
	if stir >= 1.0 and hunted():
		hp = maxf(1.0, hp - 3.0 / 60.0)
	_alone = 0 if hunted() or action != "" or dash_t > 0 else _alone + 1
	if _alone > LEFT_ALONE and vel.slide(Vector3.UP).length() < 0.5 and turn_t == 0 and dark_t == 0:
		_put_back()


func _swing_at(heavy: bool, stick: Vector2) -> bool:
	if beast:
		return super(heavy, stick)
	if busy() or dash_t > 3 or heal_t > 0 or stamina <= 0.0:
		return false
	var free := action == "" or _swinging() and action_t >= int(_blow_spec()["next"]) or action == "draw" and action_t >= DRAW.z or action == "shut" and action_t >= 40
	if not free:
		return false
	action_face = _aim(stick)
	facing = action_face
	combo_t = 60
	if sheathed:
		combo = 0
		_start("draw", DRAW.x, DRAW.y)
		_spend(14.0)
		return true
	combo = 0 if heavy else combo % 3 + 1
	var spec: Dictionary = rules["player"]["heavy" if heavy else "light"]
	_start("heavy_attack" if heavy else "attack", int(spec["length"]), int(spec["hit"]))
	_spend(float(spec["stamina"]))
	return true


func _third() -> void:
	if held_by_turn() or stamina <= 0.0:
		return
	if beast:
		if busy() or action in _own():
			return
		action_face = _aim(Vector2.ZERO)
		facing = action_face
		_sawn.clear()
		_start("wheel", WHEEL.x, WHEEL.y)
		_spend(20.0)
		return
	if sheathed:
		_swing_at(false, Vector2.ZERO)
		return
	_put_back()


func _put_back() -> void:
	_alone = 0
	_start("shut", SHUT.x, SHUT.y)
	_spend(12.0)


func _act() -> void:
	super()
	match action:
		"wheel":
			_roll()
		"draw":
			if action_t == 10:
				sheathed = false
			if action_t >= 8 and action_t < DRAW.y:  # the weight of it takes him with it
				var gap := INF
				for f: Foe in around(pos + action_face, 2.4):
					gap = minf(gap, _flat(f.pos, pos) - f.radius)
				if gap > 1.3:
					_carry_him(action_face * 0.11)
			if action_t == DRAW.y:
				_cleave(3.7, 110.0, 46.0, 7.0, 45.0, "drew")
		"heavy_attack":
			if action_t < action_hit:
				_hush()
			if action_t == 4:
				events.append({"e": "hush", "pos": pos, "ticks": action_hit - 4})
		"shut":
			if action_t < SHUT.y:
				_hush()
			if action_t in range(8, 30):
				iframes = maxi(iframes, 2)
			if action_t == SHUT.y:
				sheathed = true
				var wide := 3.0 + 3.5 * stir
				events.append({"e": "burst", "pos": pos, "dir": action_face, "r": wide, "k": stir, "n": struck(pos, wide).size()})
				for f: Foe in struck(pos, wide):
					_strike(f, 30.0 + 95.0 * stir, (f.pos - pos).slide(Vector3.UP).normalized() * (6.0 + 8.0 * stir) + Vector3.UP * 3.0 * stir, "burst")
					_shake(f as Dead, 40.0 + 80.0 * stir)
				stir = 0.0


func _saws(f: Foe, reach: float) -> bool:
	return _flat(f.pos, pos + action_face * 0.6) <= reach + f.radius


## Twice over, hilt outwards. It goes through the light ones and is slowed by the heavy; everyone it opens smells of it after.
func _roll() -> void:
	if action_t < WHEEL.y or action_t > WHEEL.z:
		return
	iframes = maxi(iframes, 2)
	var slow := around(pos + action_face * 0.8, 1.9).any(func(f: Foe) -> bool: return f.mass > 2.0)
	var was := pos
	_carry_him(action_face * ROAD / (WHEEL.z - WHEEL.y + 1) * (0.35 if slow else 1.0))
	if slow and around(pos, 2.0).any(func(f: Foe) -> bool: return f.mass > 2.0 and _flat(f.pos, pos) < minf(f.radius + 0.40, _flat(f.pos, was))):
		pos = was   # it turns against the heavy one, not inside him
	var reach := (1.7 + 0.5 * heat) * _reach()
	for f: Foe in struck(pos, reach + 1.6):
		if action_t - int(_sawn.get(f.id, -99)) < 9 or not _saws(f, reach):
			continue
		_sawn[f.id] = action_t
		scent[f.id] = mini(MOST, int(scent.get(f.id, 0)) + 2)
		_warm(0.10)
		events.append({"e": "sawn", "pos": f.pos, "dir": action_face})
		_strike(f, 30.0 * (1.0 + 0.6 * heat), action_face * 3.5 + Vector3.UP * 2.0, "blade")
		_shake(f as Dead, 34.0)
	if action_t == WHEEL.z:
		events.append({"e": "reeled", "pos": pos, "dir": action_face, "n": _sawn.size()})


## Nothing dead wants to be the one that moves while he does that.
func _hush() -> void:
	for f: Dead in around(pos, 9.0):
		if f.state == "hunt":
			f.wait = maxi(f.wait, 14)


func _reap(heavy: bool) -> void:
	if beast:
		super(heavy)
		return
	var spec: Dictionary = rules["player"]["heavy" if heavy else "light"]
	var fall := not heavy and combo == 3
	var whole := fall and has("third_swing")
	_cleave(float(spec["reach"]), 400.0 if whole else 90.0 if fall else float(spec["arc"]), float(spec["damage"]) * (float(spec["third"]) if fall else 1.0) * (1.6 if whole else 1.0), float(spec["knock"]), float(spec["poise"]) * (1.8 if fall else 1.0), "verdict" if heavy else "fell" if fall else "cleft")


func _cleave(reach: float, arc: float, much: float, push: float, poise: float, what: String) -> void:
	var n := 0
	reach *= _reach()
	for f: Foe in struck(pos, reach + 1.7):
		var d := f.pos - pos
		if _flat(f.pos, pos) > reach + f.radius or absf(d.y) > 2.8 or _ahead(f) > deg_to_rad(arc) * 0.5 and d.length() > 1.0:
			continue
		n += 1
		scent[f.id] = mini(MOST, int(scent.get(f.id, 0)) + 1)
		var asleep := (f as Dead).state == "idle"
		_strike(f, much * _firm() * (float(rules["player"]["ambush"]) if asleep else 1.0), _dir_to(f) * push, "heavy" if what == "verdict" else "light")
		_shake(f as Dead, poise)
	if n > 0:
		stir = minf(1.0, stir + (0.16 if what in ["verdict", "drew"] else 0.09))
	events.append({"e": what, "pos": pos, "dir": action_face, "hit": n > 0, "n": n, "r": reach})


## The Hound inside has nothing more to wait for: it takes it out of him.
func feeding() -> bool:
	return hunted() and (heat <= 0.0 if beast else stir >= 1.0)


## Pulling it out or putting it back, he does not notice what hits him.
func _hurt(amount: float, from: Vector3, source: String) -> bool:
	var doing := action
	var at := action_t
	if not super(amount, from, source):
		return false
	if doing in ["draw", "shut", "wheel"] and phase != "dead":
		action = doing
		action_t = at
		hurt_t = 5
	return true
