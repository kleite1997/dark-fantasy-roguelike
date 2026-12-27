class_name ReeveSim
extends KnightsSim
## The man with the fork. Its points are at the far end: whoever they meet bleeds, and the blood wakes the Hound in him
## (`stir`), which makes every blow heavier. Whoever has come in under them only gets the shaft, which hurts little and
## throws him back to where the points are. Third throws the weight on his belt, hauls someone onto the fork, lifts and
## slams them, and all that has stirred bursts out of the ground there. The big ones cannot be hauled: the chain takes him
## to them, and they stay on the fork only if the Hound is half awake. Nothing in this eats him by day; it fades when the
## fight is over. The night is the Pierced's, on two legs. Numbers estimated by hand, not yet played by anyone.

const SWEEP: Dictionary = {"length": 30, "hit": 10, "next": 17, "reach": 3.6, "arc": 170, "lunge": 7.5, "damage": 25, "third": 1.7, "stamina": 12, "knock": 4.0, "poise": 15}
const WHIRL: Dictionary = {"length": 66, "hit": 32, "next": 48, "reach": 4.8, "arc": 360, "lunge": 9.0, "damage": 80, "stamina": 28, "knock": 11.0, "poise": 80}
const POINTS: float = 1.0          # metres between him and them from which the points reach them
const SHAFT: Vector3 = Vector3(0.45, 2.2, 1.7)   # what the shaft does of a blow's damage, push and poise
const HOLDS: float = 0.5           # how far it must have stirred before a big one stays on the fork
const WAITS: int = 200             # ticks before he can throw it again
const FADES: float = 0.004


func become(p_beast: bool) -> void:
	super(p_beast)
	sheathed = false
	if not p_beast:
		(rules["player"]["light"] as Dictionary).merge(SWEEP, true)
		(rules["player"]["heavy"] as Dictionary).merge(WHIRL, true)


func _fill() -> void:
	super()
	sheathed = false


## There is nothing to put away first.
func begin_turn(ticks: int = 90) -> bool:
	sheathed = true
	var began := super(ticks)
	sheathed = false
	return began


func _breathe() -> void:
	sheathed = true     # what a drawn sword did to the Pierced does not happen to him
	super()
	sheathed = false
	if not beast and not hunted() and action == "":
		stir = maxf(0.0, stir - FADES)


func feeding() -> bool:
	return beast and super()


func _own() -> Array:
	return super() + ["skewer", "drive", "chain"]


func _third() -> void:
	if beast:
		super()
	elif not busy() and action not in _own():
		_throw()
		if action == "chain":
			chain_wait = WAITS


func _cleave(reach: float, arc: float, much: float, push: float, poise: float, what: String) -> void:
	reach *= _reach()
	var n := 0
	var near := 0
	for f: Foe in around(pos, reach + 1.7):
		var d := f.pos - pos
		if _flat(f.pos, pos) > reach + f.radius or absf(d.y) > 2.8 or _ahead(f) > deg_to_rad(arc) * 0.5 and d.length() > 1.0:
			continue
		n += 1
		var points := _flat(f.pos, pos) - f.radius >= POINTS
		var by := Vector3.ONE if points else SHAFT
		if points:
			scent[f.id] = mini(MOST, int(scent.get(f.id, 0)) + 1)
			stir = minf(1.0, stir + (0.12 if what == "verdict" else 0.08))
		else:
			near += 1
		var asleep := (f as Dead).state == "idle"
		var at := f.pos
		_strike(f, much * by.x * _firm() * (float(rules["player"]["ambush"]) if asleep else 1.0), _dir_to(f) * push * by.y, "heavy" if what == "verdict" else "light")
		_shake(f as Dead, poise * by.z)
		events.append({"e": "pointed" if points else "shafted", "pos": at, "dir": _dir_to(f)})
	events.append({"e": what, "pos": pos, "dir": action_face, "hit": n > near, "n": n, "r": reach})


# --- the chain -------------------------------------------------------------------------------------------

func _haul() -> void:
	if snared == null or snared.dead or snared.mass <= 2.0 or action_t <= THROW.y:
		super()
		return
	if action_t < HAUL.x:
		return
	iframes = maxi(iframes, 2)
	var gap := _flat(snared.pos, pos) - snared.radius - 1.55
	if gap > 0.0:
		_carry_him(_dir_to(snared) * gap / (HAUL.y - action_t + 1))
	if action_t < HAUL.y:
		return
	var prey_ := snared
	snared = null
	if _flat(prey_.pos, pos) - prey_.radius > 2.4:   # something stood between them
		return
	if stir >= HOLDS or prey_.state == "broken":
		_gore(prey_)
		return
	scent[prey_.id] = mini(MOST, int(scent.get(prey_.id, 0)) + 1)
	stir = minf(1.0, stir + 0.12)
	_strike(prey_, 34.0 * _firm(), Vector3.ZERO, "spear")
	_shake(prey_, 40.0)
	events.append({"e": "stabbed", "pos": prey_.pos, "dir": action_face})


func _carry() -> void:
	var on := stuck
	super()
	if on != null and stuck == null:
		_let_out(on.pos)


func _twist() -> void:
	var on := stuck
	super()
	if on != null and stuck == null:
		_let_out(on.pos)


## All that has stirred goes down the fork and comes out of the ground round whoever is on it.
func _let_out(at: Vector3) -> void:
	if stir < 0.15:
		return
	var wide := 2.8 + 3.2 * stir
	events.append({"e": "burst", "pos": at, "dir": action_face, "r": wide, "k": stir, "n": around(at, wide).size()})
	for f: Foe in around(at, wide):
		_strike(f, 95.0 * stir, (f.pos - at).slide(Vector3.UP).normalized() * (5.0 + 7.0 * stir) + Vector3.UP * 3.0 * stir, "burst")
		_shake(f as Dead, 80.0 * stir)
	stir = 0.0
