class_name FoeMind
extends RefCounted
## What the dead do between their blows: where each one stands round him, who may strike next, and how they take what happens to
## the others. Their life, damage and blows are theirs in rules.json; the numbers here are under "minds" there. It changes no blow
## that has begun. ValeSim asks it; `--old-minds` leaves it out, to compare.

var spec: Dictionary
var breath: int = 0                  # ticks until another of them may begin a blow
var throwing: int = 0                # how many are about to throw
var thrown: Array[Dictionary] = []   # what is in the air: {pos, prev, vel, foe, blow, t, back}
var _turned: bool = false
var _busy: bool = false              # whether he was drinking on the last tick
var _turns: int = 0                  # how many are striking, as last told by `may`
var _next: ValeSim.Dead = null       # who has waited longest, and too long


## He rested, woke or came back: nothing of the last fight is left.
func forget() -> void:
	breath = 0
	throwing = 0
	thrown.clear()
	_turned = false
	_busy = false
	_turns = 0
	_next = null


func _init(p_spec: Dictionary) -> void:
	spec = p_spec


func of(f: ValeSim.Dead) -> Dictionary:
	return spec["kinds"].get(f.kind, {})


# --- every tick ---------------------------------------------------------------------------------------------

func tick(sim: ValeSim) -> void:
	breath = maxi(0, breath - 1)
	throwing = 0
	_next = null
	var near: Array[ValeSim.Dead] = []
	for f: HordeSim.Foe in sim.foes:
		var d := f as ValeSim.Dead
		d.cowed = maxi(0, d.cowed - 1)
		d.menace = maxi(0, d.menace - 1)
		if d.state == "windup" and d.blow.has("throw"):
			throwing += 1
		if d.state == "hunt" and sim._flat(d.pos, sim.pos) < 14.0:
			near.append(d)
			# whoever cannot get to him after all that time does not keep the others waiting for ever
			if d.wait < -int(spec["patience"]) and d.wait > -3 * int(spec["patience"]) and d.cowed == 0 and not d.shut and not of(d).has("keeps") and (_next == null or d.wait < _next.wait):
				_next = d
	if sim.turn_t > 0 and not _turned:   # the change: the small ones give ground before what he is becoming
		_scare(sim, sim.pos, float(spec["change"]["r"]), int(spec["change"]["ticks"]), null)
	_turned = sim.turn_t > 0
	var drinks := sim.heal_t > 0
	if drinks and not _busy:
		_opening(sim, near)
	_busy = drinks
	if sim.t % 8 == 0:
		_spread(sim, near)
	_fly(sim)


## They do not stand in a heap: whoever has someone close beside him goes the other way round.
func _spread(sim: ValeSim, near: Array[ValeSim.Dead]) -> void:
	if near.size() < 2:
		return
	var room := TAU / near.size() * 0.7
	for f: ValeSim.Dead in near:
		if f.shut:
			continue
		var at := Vector2(f.pos.x - sim.pos.x, f.pos.z - sim.pos.z)
		if of(f).get("flanks", false):   # to his back, by the shorter way
			var back := Vector2(-sim.facing.x, -sim.facing.z)
			if absf(at.angle_to(back)) > 0.5:
				f.side = -signf(at.angle_to(back))
				continue
		var least := INF
		for o: ValeSim.Dead in near:
			if o == f:
				continue
			var gap := at.angle_to(Vector2(o.pos.x - sim.pos.x, o.pos.z - sim.pos.z))
			if absf(gap) < absf(least):
				least = gap
		if absf(least) < room:
			f.side = signf(least) if least != 0.0 else (1.0 if f.id % 2 == 0 else -1.0)


## He drinks: the nearest who has been waiting does not wait any longer. One of them, not all.
func _opening(sim: ValeSim, near: Array[ValeSim.Dead]) -> void:
	var best: ValeSim.Dead = null
	for f: ValeSim.Dead in near:
		if of(f).get("greedy", false) and f.cowed == 0 and (best == null or sim._flat(f.pos, sim.pos) < sim._flat(best.pos, sim.pos)):
			best = f
	if best != null:
		best.wait = mini(best.wait, int(spec["opening"]))


# --- who strikes --------------------------------------------------------------------------------------------

func may(sim: ValeSim, f: ValeSim.Dead, turns: int) -> bool:
	if f.cowed > 0 or f.menace > 0:
		return false
	_turns = turns
	if of(f).has("keeps") and throwing < int(spec["throwers"]):   # a throw has a turn of its own, and never two; `choice` sorts them
		return true
	if not _hands(sim) or _next != null and _next != f:
		return false
	if of(f).get("flanks", false) and f.wait > -int(spec["patience"]) and _sees(sim, f):
		return false   # not into his face, unless he has had to wait too long for his back
	return true


## Whether there is room for one more blow at arm's length.
func _hands(sim: ValeSim) -> bool:
	return breath == 0 and _turns < int(sim.rules["fight"]["attackers"])


## The second blow of two that belong together waits for its moment too.
func has_room(sim: ValeSim, f: ValeSim.Dead, b: Dictionary) -> bool:
	return breath == 0 and not _together(sim, f, b)


## It keeps its distance, but has found none to keep: it throws from where it stands.
func pressed(f: ValeSim.Dead) -> bool:
	return of(f).has("keeps") and f.wait < -int(spec["patience"])


func began(f: ValeSim.Dead) -> void:
	if f.blow.has("throw"):
		throwing += 1
	else:
		breath = int(spec["breath"])


func _sees(sim: ValeSim, f: ValeSim.Dead) -> bool:
	var to := Vector2(f.pos.x - sim.pos.x, f.pos.z - sim.pos.z).normalized()
	return to.dot(Vector2(sim.facing.x, sim.facing.z)) > 0.35


## Whether a blow begun now would land in the same moment as another's: two at once cannot both be answered.
func _together(sim: ValeSim, f: ValeSim.Dead, b: Dictionary) -> bool:
	for o: HordeSim.Foe in sim.foes:
		var d := o as ValeSim.Dead
		if d != f and d.state == "windup" and not d.blow.has("throw") and absi(d.windup - int(b["windup"])) < int(spec["apart"]):
			return true
	return false


## Of the blows that would reach him, those that would not land together with another's. Who has been parried twice stops offering what can be parried.
func choice(sim: ValeSim, f: ValeSim.Dead, can: Array) -> Array:
	if f != sim.boss:
		can = can.filter(func(b: Dictionary) -> bool: return throwing < int(spec["throwers"]) if b.has("throw") else _hands(sim) and not _together(sim, f, b))
	if f.parried < 2:
		return can
	var other := can.filter(func(b: Dictionary) -> bool: return b["category"] != "parryable")
	if other.is_empty():
		return can
	f.parried = 0
	return other


# --- where the others stand ---------------------------------------------------------------------------------

## Whoever does not strike now. `dir`: from him to the man; returns metres a second.
func waits(sim: ValeSim, f: ValeSim.Dead, dist: float, dir: Vector2) -> Vector2:
	var m := of(f)
	var across := Vector2(-dir.y, dir.x) * f.side
	if f.cowed > 0:
		if sim.t - f.startled < int(spec["startled"]):   # it takes a moment to see it, or it would slip out from under a blow
			return Vector2.ZERO
		return -dir * f.speed * 0.6 if dist < f.radius + 7.0 else across * f.speed * 0.35
	if m.has("keeps"):
		var span: Array = m["keeps"]
		if dist < float(span[0]):
			return (-dir + across * 0.35).normalized() * f.speed
		return dir * f.speed if dist > float(span[1]) else across * f.speed * 0.35
	var ring := f.radius + float(m.get("ring", 4.2)) + float(f.id % 3) * 0.8
	if dist > ring + 5.0:
		return dir * f.speed
	if f.menace > 0:   # a step at him and back again: it threatens, and does not strike
		var long := int(spec["menace"]["ticks"])
		if f.menace > long / 2:
			return dir * f.speed * 1.15 if dist > f.radius + 2.7 else Vector2.ZERO
		return -dir * f.speed * 0.8
	if m.get("menaces", false) and f.wait > 20 and (sim.t + f.id * 53) % int(spec["menace"]["every"]) == 0:
		f.menace = int(spec["menace"]["ticks"])
		sim.events.append({"e": "menaced", "pos": f.pos, "kind": f.kind})
	return (across * float(m.get("across", 0.42)) + dir * clampf((dist - ring) * 0.5, -0.7, 0.8)) * f.speed


# --- what they see happen ------------------------------------------------------------------------------------

func parried(sim: ValeSim, f: ValeSim.Dead) -> void:
	f.parried += 1
	breath = maxi(breath, int(spec["parry"]["breath"]))
	_scare(sim, f.pos, float(spec["parry"]["r"]), int(spec["parry"]["ticks"]), f)


func broken(sim: ValeSim, f: ValeSim.Dead) -> void:
	_scare(sim, f.pos, float(spec["fall"]["r"]), int(spec["fall"]["ticks"]), f)


## Not whoever is in the middle of a blow, and never the great ones.
## The last blow of an ultimate, seen from near by.
func awe(sim: ValeSim) -> void:
	_scare(sim, sim.pos, float(spec["awe"]["r"]), int(spec["awe"]["ticks"]), null)


func _scare(sim: ValeSim, at: Vector3, r: float, ticks: int, but: ValeSim.Dead) -> void:
	for o: HordeSim.Foe in sim.around(at, r):
		var d := o as ValeSim.Dead
		if d != but and d.state == "hunt" and of(d).get("fears", false):
			d.cowed = ticks
			d.startled = sim.t
			d.menace = 0


# --- the shield ----------------------------------------------------------------------------------------------

## How much of a blow gets past what he carries before him: 1.0 for all of it. It covers him while he waits and winds up; as he
## strikes, and until he has his feet again, he is open. So is his back, and the side he has not turned to him yet.
func past_shield(sim: ValeSim, f: ValeSim.Dead, from: Vector3 = Vector3.ZERO) -> Dictionary:
	var s: Dictionary = of(f).get("shield", {})
	if s.is_empty() or f.state not in ["hunt", "windup"]:
		return {}
	var way := from if from != Vector3.ZERO else sim.pos - f.pos
	var to := Vector2(way.x, way.z).normalized()
	return s if f.face.dot(to) > cos(deg_to_rad(float(s["arc"]) * 0.5)) else {}


# --- what they throw -----------------------------------------------------------------------------------------

func throws(sim: ValeSim, f: ValeSim.Dead) -> void:
	var from := f.pos + Vector3(f.face.x, 0, f.face.y) * 0.7 + Vector3.UP * 1.7
	var way := (sim.pos + Vector3.UP * 1.1 - from).normalized()
	var flat := Vector3(f.face.x, way.y, f.face.y).normalized()   # where he was turned as he let go: it does not follow
	thrown.append({"pos": from, "prev": from, "vel": flat * float(f.blow["throw"]), "foe": f, "blow": f.blow, "t": 0, "back": false})
	sim.events.append({"e": "threw", "pos": from, "dir": flat, "kind": f.kind})


func _fly(sim: ValeSim) -> void:
	for s: Dictionary in thrown:
		s["prev"] = s["pos"]
		s["t"] += 1
		var to: Vector3 = s["pos"] + (s["vel"] as Vector3) / 60.0
		var land := sim.vale()
		if s["t"] > 150 or not land.clear(s["pos"] - Vector3.UP * 1.1, to - Vector3.UP * 1.1) or to.y < land.height(to.x, to.z) + 0.1:
			s["t"] = 999
			sim.events.append({"e": "nail_ends", "pos": s["pos"], "dir": (s["vel"] as Vector3).normalized()})
			continue
		s["pos"] = to
		if s["back"]:
			for o: HordeSim.Foe in sim.around(to, 1.4):
				if absf(to.y - o.pos.y - 1.0) < 1.6 and sim._flat(o.pos, to) < o.radius + 0.35:
					s["t"] = 999
					sim.events.append({"e": "nail_home", "pos": to, "dir": (s["vel"] as Vector3).normalized(), "id": o.id})
					sim._strike(o, float(spec["returned"]["damage"]), (s["vel"] as Vector3).normalized() * 6.0, "returned")
					sim._shake(o as ValeSim.Dead, float(spec["returned"]["poise"]))   # heavy enough for a shield
					break
		elif sim._flat(to, sim.pos) < 0.75 and to.y > sim.pos.y and to.y < sim.pos.y + 2.1:
			_lands(sim, s)
	thrown = thrown.filter(func(s: Dictionary) -> bool: return s["t"] < 999)


## It has reached him. The guard is asked as for any blow; the one who threw it stands too far off for it to change what he does.
func _lands(sim: ValeSim, s: Dictionary) -> void:
	if sim.phase != "run" or sim.iframes > 0 and sim.since_dash > int(sim.rules["player"]["dash"]["perfect"]):
		return   # it passes through a dodge
	var f: ValeSim.Dead = s["foe"]
	var was: Array = [f.state, f.state_t, f.blow, f.push, f.face]
	var way: Vector3 = s["vel"]
	var before := sim.events.size()
	f.blow = s["blow"]
	f.face = Vector2(way.x, way.z).normalized()
	s["t"] = 999
	if not sim._meets(f):
		sim._hurt(f.damage * float(f.blow["mult"]), s["prev"], "%s: %s" % [f.kind, f.blow["name"]])
	f.state = was[0]
	f.state_t = was[1]
	f.blow = was[2]
	f.push = was[3]
	f.face = was[4]
	for i: int in range(before, sim.events.size()):
		if sim.events[i]["e"] == "parried" and not f.dead:   # in time: it goes back where it came from
			var back := f.pos + Vector3.UP * 1.2 - (s["pos"] as Vector3)
			s["vel"] = back.normalized() * way.length() * 1.5
			s["back"] = true
			s["t"] = 0


func state_string(sim: ValeSim) -> String:
	var all: Array = [breath, _turned, _busy]
	for f: HordeSim.Foe in sim.foes:
		var d := f as ValeSim.Dead
		all.append_array([d.cowed, d.menace, d.startled, d.parried])
	for s: Dictionary in thrown:
		all.append_array([(s["pos"] as Vector3).snappedf(0.001), (s["vel"] as Vector3).snappedf(0.001), s["back"], s["t"]])
	return " minds=%d/%d" % [thrown.size(), all.hash()]
