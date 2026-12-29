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
## The wolf up on its hind legs, with the fork in one hand: slower than its claws and much wider. It does not guard and it
## does not stop: what hits it hurts it, and it finishes the blow.
const NEARBY: float = 0.55         # metres: nearer than this his body, arms and the shaft are on them already
const CLAWS: float = 1.35                       # metres from its middle to its claws as it wheels
const SPINS_FROM: int = 7
const SPINS: PackedFloat32Array = [-42, -7, 30, 64, 99, 135, 173, 211, 249, 287, 324, 360, 397, 437, 478, 520, 560, 598, 632, 662, 685, 700, 707, 711]   # degrees round, tick by tick, as WolfReeve.REEL draws it
const REAVE: Dictionary = {"length": 28, "hit": 10, "next": 16, "reach": 3.5, "arc": 190, "lunge": 8.0, "damage": 24, "stamina": 7, "knock": 5.0, "poise": 20}
const HEW: Vector2i = Vector2i(62, 30)            # length, when it lands
const SPLIT: Vector3 = Vector3(6.2, 1.5, 62.0)    # how far on the ground splits, half how wide, what it does
const GALLOPS: float = 4.6                        # faster than this it is on all fours and has only claws
const UPRIGHT: Array[Vector2] = [Vector2(0.35, 0.35)]                       # its chest hangs ahead of its feet
const LEANS: Array[Vector2] = [Vector2(0.5, 0.35)]                          # the man with his weight in a blow or a dodge
const LEANING: Array[String] = ["attack", "heavy_attack", "skewer", "drive", "chain"]
const ROLLS: Array[Vector2] = [Vector2(0.4, 0.4)]
const LUNGES: Array[Vector2] = [Vector2(0.75, 0.35)]                        # and the wolf in one
const ON_FOURS: Array[Vector2] = [Vector2(0.85, 0.3), Vector2(-0.5, 0.3)]   # muzzle and haunches: metres ahead, radius
const SHOULDERS: float = 0.55       # half as wide as the Hound throws its arms when it breaks out: the change needs this much
const SHIFTS: float = 0.9          # metres he staggers at most to find that room
const LOOKS: int = 12              # ticks between two looks for it
const WAITS: int = 200             # ticks before he can throw it again
const PULLS: float = 0.9           # metres a tick at most, on his way to who is too heavy to come; walls are looked for first
const TURNS: Vector2i = Vector2i(28, 47)   # the ticks in which the iron of the heavy blow goes round him
const FADES: float = 0.004
const STRETCH: float = 1.15         # a step fits itself to the distance by this much at most (Keanu, 2026-12-28)
const HELPS: Vector2 = Vector2(0.61, 0.35)   # radians: only who stands within 35 degrees of his way draws a blow, and by 20 at most


var true_iron: bool = not Args.has("as-before")   # a swing in iron.json counts only where its drawn iron comes, and his step is up to 15 % longer for whoever is just out of it. Approved by Keanu 2026-12-28; a replay made before it needs `--as-before`
var iron: IronMap = IronMap.new()
var _stride: float = 1.0            # how much longer the step of this blow is, and which blow that was
var _strode: int = 0
var _reaped: Dictionary = {}       # who has had this heavy blow already
var forked: bool = false           # this blow of the wolf's is the fork's
var vault: Vault = Vault.chosen()  # another way to leap, being tried; null: as before
var _goal: Vector3 = Vector3.INF   # where he staggers to while he changes
var _look: int = 0


func become(p_beast: bool) -> void:
	super(p_beast)
	sheathed = false
	if not p_beast:
		(rules["player"]["light"] as Dictionary).merge(SWEEP, true)
		(rules["player"]["heavy"] as Dictionary).merge(WHIRL, true)


func _fill() -> void:
	super()
	if vault != null:
		vault.stop()
	sheathed = false
	forked = false
	combo = 0
	chain_wait = 0
	stuck = null
	snared = null


## Whoever is on the fork or the chain when it begins is let go.
func _ultimate() -> void:
	super()
	if busy():
		stuck = null
		snared = null


## Nothing begins, and nothing is spent, before there is known to be room: he fights on as a man and it is tried again as he
## moves. Told once, not every time it is tried.
func _has_room() -> bool:
	if not wants_beast():
		return true
	_look -= 1
	if _look > 0:
		return false
	_look = LOOKS
	_goal = room_near()
	if _goal != Vector3.INF:
		_look = 0
		cramped = false
		return true
	if not cramped:
		cramped = true
		events.append({"e": "cramped", "pos": pos})
	return false


## The nearest place the Hound can stand up in and then turn at least one way on all fours, if he can stagger there without
## a wall between. INF if there is none.
func room_near() -> Vector3:
	var step := float(rules["player"]["step_up"])
	var at := vale().push_out(pos, SHOULDERS, step, false)
	if _flat(at, pos) > SHIFTS or not vale().fits(at, SHOULDERS - 0.02, step):
		return Vector3.INF
	if _flat(vale().travel(pos, at - pos, float(rules["player"]["radius"]), step, false), at) > 0.05:
		return Vector3.INF
	for i: int in 8:
		var way := Vector3.FORWARD.rotated(Vector3.UP, i * PI / 4.0)
		if ON_FOURS.all(func(part: Vector2) -> bool: return vale().fits(at + way * (part.x + 0.35), part.y, step)):   # after a first step that way
			return at
	return Vector3.INF


func _turning(at: int) -> void:
	if at < swap and wants_beast() and _goal != Vector3.INF:   # slowly: nobody should see him slide, nor stagger off a ledge
		var to := vale().travel(pos, (_goal - pos).slide(Vector3.UP).limit_length(0.02), float(rules["player"]["radius"]), float(rules["player"]["step_up"]))
		if vale().floor_at(to, to.y, float(rules["player"]["step_up"])) > pos.y - 0.1:
			pos = to
	super(at)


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
	if beast:
		chain_wait = maxi(0, chain_wait - 1)
	elif not hunted() and action == "":
		stir = maxf(0.0, stir - FADES)


func feeding() -> bool:
	return beast and super()


## On all fours it is a head longer in front than a man, and its haunches trail behind. Rolling it is a ball.
func _length() -> Array[Vector2]:
	if turn_t > 0 and wants_beast():   # it finds the room before it needs it
		return UPRIGHT
	if not beast:
		return LEANS if dash_t > 0 or action in LEANING else []
	if action == "wheel":
		return ROLLS
	if forked and action in ["attack", "hew"]:
		return LUNGES
	if action == "" and dash_t == 0 and vel.slide(Vector3.UP).length() < GALLOPS:
		return UPRIGHT
	return ON_FOURS


## Flat out it is longer than it is standing: its jaws are there, not its hips. Never so far that it would land behind where it left.
func _short() -> float:
	return clampf(_flat(_from, prey.pos) - prey.radius, 0.0, 0.95) if action == "leap" else super()


## It goes at them, not over them.
func _arc(k: float) -> float:
	return Pounce.HIGH * 4.0 * k * (1.0 - k)


func _by_itself() -> bool:
	return vault != null and action == "leap"


func _command(c: Dictionary) -> void:
	if c.get("do", "") == "jump" and vault != null and beast and turn_t == 0 and action != "leap":
		if _can_vault():
			vault.begin(vel)
			return
		if vault.busy() or not on_ground:      # too early: it goes as soon as it is down
			vault.asked = Vault.ASKED
			return
	super(c)


## On its four legs, on the ground, and nothing else in hand. From a landing it goes straight into the next one.
func _can_vault() -> bool:
	return on_ground and action == "" and dash_t == 0 and vel.slide(Vector3.UP).length() > GALLOPS and (not vault.busy() or vault.s >= 2.0)


func _move(stick: Vector2) -> void:
	if vault == null or not beast or turn_t > 0:
		super(stick)
		return
	vault.asked = maxi(0, vault.asked - 1)
	if vault.asked > 0 and on_ground and (not vault.busy() or vault.s >= 2.0):
		vault.asked = 0
		if _can_vault():
			vault.begin(vel)
		else:
			_jump_want = 2
	if action == "leap":
		if action_t == 0:
			vault.begin(vel)
		var was := [pos, vel, on_ground]
		vel = Vector3.ZERO
		super(Vector2.ZERO)      # for all that is counted there; it moves nobody
		pos = was[0]
		vel = was[1]
		on_ground = was[2]
		vault.leaps(self, stick)
		facing = action_face
		return
	if vault.busy() and vault.at_someone and vault.s < 2.0:      # a wound took the leap from it: it must not go on as a jump nobody asked for
		vault.stop()
		vel = Vector3(0.0, minf(vel.y, 0.0), 0.0)
	if vault.busy() and (action != "" or dash_t > 0):
		vault.stop()
	if not vault.busy():
		super(stick)
		return
	var p: Dictionary = rules["player"]
	var usual := [p["jump"], p["gravity"], p["accel_air"]]
	var held := facing
	if vault.s < 1.0:
		vault.measures(vale(), pos, _onward(), float(p["radius"]), _length())
	if vault.gathers():
		_jump_want = 2
		_coyote = 2
	if vault.s < 2.0:
		p["jump"] = vault.rises
		p["gravity"] = vault.own["falls"]
		p["accel_air"] = 0.004
	var fell := vel.y
	super(stick)
	p["jump"] = usual[0]
	p["gravity"] = usual[1]
	p["accel_air"] = usual[2]
	var flat := vel.slide(Vector3.UP)
	if vault.s < 1.0:
		flat = _onward() * vault.runs()
		vault.go = flat.normalized() * vault._on * float(vault.own["gains"]) * vault.slows
		vel = Vector3(flat.x, vel.y, flat.z)
		if not on_ground:
			vault.off(vel)
			events.append({"e": "sprung", "pos": pos, "dir": facing})
	elif vault.s < 2.0:
		facing = held
		if on_ground:
			vault.touches(fell, flat.length())
		else:
			if flat.length() < Vault.PRESSES and stick_to_world(stick).dot(facing) > 0.5:
				vel = facing * Vault.PRESSES + Vector3.UP * vel.y
			vault.falls(vel.y, pos.y - _under(pos + flat / 60.0 * vault.left))
	else:
		vault.settles()


## The way it is going, or would be: stone it runs up against can throw its speed back, and it must never leap backwards off a wall.
func _onward() -> Vector3:
	var flat := vel.slide(Vector3.UP)
	return flat.normalized() if flat.dot(facing) > 0.5 else facing


func _tips(end: float) -> float:
	return Vault.tips(end, vault.s - 1.0) if vault != null and vault.flies() else 0.0


func state_string() -> String:
	return super() + (vault.state_string() if vault != null else "")


## The floor it will come down on, as far as it can be told from here.
func _under(at: Vector3) -> float:
	return terrain.floor_at(Vector3(at.x, pos.y, at.z), pos.y, 0.2)


func _own() -> Array:
	return super() + ["skewer", "drive", "chain", "hew"]


func _swing_at(heavy: bool, stick: Vector2) -> bool:
	if not beast:
		return super(heavy, stick)
	if busy() or dash_t > 3 or heal_t > 0 or stamina <= 0.0 or action in _own():
		return false
	if action != "" and not (_swinging() and action_t >= int(_blow_spec()["next"])):
		return false
	var upright := vel.slide(Vector3.UP).length() < GALLOPS or _swinging() and forked
	if heavy and upright and around(pos, 4.2).any(func(f: Foe) -> bool: return _ahead(f) < 1.8):   # someone in reach: no need to leap
		forked = true
		combo = 0
		action_face = _aim(stick)
		facing = action_face
		_start("hew", HEW.x, HEW.y)
		_spend(24.0)
		return true
	forked = upright
	(rules["player"]["light"] as Dictionary).merge(REAVE if forked else NIGHT, true)
	return super(heavy, stick)


## His step is as much longer as whoever is just out of the iron's way needs, and never more than 15 %. Told once, as it begins:
## nobody can draw it out by walking away. Nothing for who is within reach, and nothing for who would not be reached with it either.
func _fits(_gap: float) -> float:
	if not true_iron:
		return 1.0
	if action_t <= maxi(action_hit - 8, 1) or _strode != action_len * 1000 + combo:
		_strode = action_len * 1000 + combo
		_stride = 1.0
		var steps := float(_blow_spec()["lunge"]) * mini(8, action_hit) / 60.0
		var far := iron.reach(_swing_now(), 0.0, 0.0) * _reach()
		var gap := INF
		for f: Foe in around(pos + action_face * 2.4, 2.0):
			if _ahead(f) < 0.5:
				gap = minf(gap, _flat(f.pos, pos) - f.radius)
		var needs := (gap - far + 0.05) / steps
		if is_finite(far) and needs <= STRETCH:
			_stride = clampf(needs, 1.0, STRETCH)
	return _stride


## The drawn move of the blow he is in, as iron.json calls it.
func _swing_now() -> String:
	if beast:
		return ["reave_a", "reave_b", "reave_c"][clampi(combo - 1, 0, 2)]
	return "verdict" if action == "heavy_attack" else ["cut_down", "cut_back", "cut_fall"][clampi(combo - 1, 0, 2)]


## Where a blow goes: at the locked one, or where he pushes or looks. Someone standing close to that way draws it a little
## towards them, and no more: whoever wants to strike to the side has to turn there himself.
func _aim(stick: Vector2) -> Vector3:
	if not true_iron:
		return super(stick)
	if lock != null and not lock.dead:
		return _dir_to(lock)
	var want := stick_to_world(stick).normalized() if stick.length() > 0.2 else _meant()
	var best := 0.0
	var least := INF
	for f: Foe in around(pos, 5.5):
		var off := want.signed_angle_to(_dir_to(f), Vector3.UP)
		var cost := _flat(f.pos, pos) + absf(off) * 2.2
		if absf(off) < HELPS.x and cost < least:
			least = cost
			best = off
	return want.rotated(Vector3.UP, clampf(best, -HELPS.y, HELPS.y))


## The way he looks by himself, before any help.
func _meant() -> Vector3:
	return facing


## Whether he stands where the drawn iron of this swing never comes. Only asked with `true_iron`.
func _past_iron(move: String, f: Foe) -> bool:
	if not true_iron or _flat(f.pos, pos) - f.radius < NEARBY:
		return false
	var off := rad_to_deg(action_face.signed_angle_to(_dir_to(f), Vector3.UP))
	return _flat(f.pos, pos) - f.radius > iron.reach(move, off, rad_to_deg(asin(clampf(f.radius / _flat(f.pos, pos), 0.0, 0.9)))) * _reach()


func _reap(heavy: bool) -> void:
	if not beast or not forked:
		super(heavy)
		return
	var reach: float = REAVE["reach"] * _reach()
	var last := combo == 3
	var whole := last and has("third_swing")   # 400 degrees: 360 would miss, by a rounding, who stands exactly behind
	var n := 0
	for f: Foe in struck(pos, reach + 1.7):
		if not whole and _past_iron(["reave_a", "reave_b", "reave_c"][clampi(combo - 1, 0, 2)], f):
			continue
		if _flat(f.pos, pos) > reach + f.radius or absf(f.pos.y - pos.y) > 2.8 or _ahead(f) > deg_to_rad(400.0 if whole else 80.0 if last else float(REAVE["arc"])) * 0.5 and _flat(f.pos, pos) > 1.0:
			continue
		n += 1
		scent[f.id] = mini(MOST, int(scent.get(f.id, 0)) + 1)
		_strike(f, float(REAVE["damage"]) * (1.0 + 0.5 * heat) * (1.6 if last else 1.0) * (1.6 if whole else 1.0), _dir_to(f) * float(REAVE["knock"]), "light")
		_shake(f as Dead, float(REAVE["poise"]) * (1.6 if last else 1.0))
	if n > 0:
		_warm(0.12)
	_scrape(reach, 1.2)
	events.append({"e": "reaved", "pos": pos, "dir": action_face, "hit": n > 0, "n": n, "r": reach, "combo": combo})


func _act() -> void:
	super()
	if action == "heavy_attack" and not beast and true_iron:
		if action_t <= 1:
			_reaped.clear()
		elif action_t != action_hit and action_t >= TURNS.x and action_t <= TURNS.y:
			_reap(true)
	if action != "hew":
		return
	if action_t < HEW.y:
		_hush()
	if action_t > HEW.y - 7 and action_t < HEW.y and not around(pos + action_face, 2.0).any(func(f: Foe) -> bool: return _flat(f.pos, pos) - f.radius < 1.4):
		_carry_him(action_face * 0.16)
	if action_t != HEW.y:
		return
	var n := 0
	for f: Foe in struck(pos, SPLIT.x + 1.7):   # along the crack, and whoever is under the iron itself
		var to := (f.pos - pos).slide(Vector3.UP)
		var on := to.dot(action_face)
		if on < -0.6 or on > SPLIT.x + f.radius or (to - action_face * on).length() > SPLIT.y + f.radius or absf(f.pos.y - pos.y) > 2.8:
			continue
		n += 1
		scent[f.id] = mini(MOST, int(scent.get(f.id, 0)) + 2)
		_strike(f, SPLIT.z * (1.0 + 0.5 * heat) * (1.0 if on < 3.4 else 0.6), action_face * 5.0 + Vector3.UP * 3.0, "heavy")
		_shake(f as Dead, 75.0)
	if n > 0:
		_warm(0.25)
	_scrape(2.4, 0.0)
	events.append({"e": "hewn", "pos": pos, "dir": action_face, "hit": n > 0, "n": n, "r": SPLIT.x})


## It turns twice with both arms out: whoever stands where a claw passes in this tick, or against its body.
func _saws(f: Foe, reach: float) -> bool:
	if not true_iron:
		return super(f, reach)
	var gap := _flat(f.pos, pos) - f.radius
	if gap > CLAWS * _reach() or absf(f.pos.y - pos.y) > 1.6:
		return false
	var off := rad_to_deg(action_face.signed_angle_to(_dir_to(f), Vector3.UP))
	var i := clampi(action_t - SPINS_FROM, 1, SPINS.size() - 1)
	var past := SPINS[i] - SPINS[i - 1]
	var half := rad_to_deg(asin(clampf(f.radius / maxf(0.1, gap + f.radius), 0.0, 1.0)))
	return gap < 0.45 or fposmod(off - SPINS[i - 1] + 90.0 + half, 180.0) <= past + half * 2.0   # two arms, one line


## With the fork in its hand it does not flinch.
func _hurt(amount: float, from: Vector3, source: String) -> bool:
	var doing := action
	var at := action_t
	var ends := action_len
	var lands := action_hit
	var nth := combo
	if not super(amount, from, source):
		return false
	if beast and forked and (doing == "hew" or doing == "attack") and phase != "dead":
		action = doing
		action_t = at
		action_len = ends
		action_hit = lands
		combo = nth
		hurt_t = 5
	return true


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
	var by_turns := what == "verdict" and true_iron and iron.when("verdict", 0.0) > 0
	for f: Foe in struck(pos, reach + 1.7):
		var d := f.pos - pos
		if _flat(f.pos, pos) > reach + f.radius or absf(d.y) > 2.8 or _ahead(f) > deg_to_rad(arc) * 0.5 and d.length() > 1.0:
			continue
		if arc < 400.0 and _past_iron({"verdict": "verdict", "fell": "cut_fall", "cleft": "cut_back" if combo == 2 else "cut_down"}.get(what, ""), f):
			continue
		if by_turns:   # each when the iron comes past him, not all of them at once
			var comes := iron.when("verdict", rad_to_deg(action_face.signed_angle_to(_dir_to(f), Vector3.UP)))
			if _reaped.has(f.id) or action_t < comes or action_t > comes + 1 and action_t > action_hit + 1:   # nor whoever steps in after it
				continue
			_reaped[f.id] = true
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
	if by_turns and action_t != action_hit:
		if n > near:
			events.append({"e": "reaped_on", "pos": pos, "dir": action_face, "hit": true, "n": n, "r": reach, "first": _reaped.size() == n})
		return
	_scrape(reach, deg_to_rad(minf(arc, 180.0)) * 0.5)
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
		if _walled(pos, snared.pos):
			snared = null
			return
		_carry_him(_dir_to(snared) * minf(PULLS, gap / (HAUL.y - action_t + 1)))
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
	events.append({"e": "burst", "pos": at, "dir": action_face, "r": wide, "k": stir, "n": struck(at, wide).size()})
	for f: Foe in struck(at, wide):
		_strike(f, 95.0 * stir, (f.pos - at).slide(Vector3.UP).normalized() * (5.0 + 7.0 * stir) + Vector3.UP * 3.0 * stir, "burst")
		_shake(f as Dead, 80.0 * stir)
	stir = 0.0
