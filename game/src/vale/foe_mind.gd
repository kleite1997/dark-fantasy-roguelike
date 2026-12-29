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
var circle: FoeCircle
var ways: FoeWays                    # the lid and the candles
var phrase: int = 0                  # blows left in this rush of theirs
var lull: int = 0                    # ticks until the next rush: they shift about and threaten, and he breathes
var _near: int = 0                   # how many are at him, not counting who throws
var path: FoePath
var _opened: int = 0                 # ticks until another opening of his is worth anything


## He rested, woke or came back: nothing of the last fight is left.
func forget() -> void:
	path.forget()
	breath = 0
	throwing = 0
	thrown.clear()
	_turned = false
	_busy = false
	_turns = 0
	_next = null
	phrase = 0
	lull = 0
	_near = 0
	_opened = 0


func _init(p_spec: Dictionary) -> void:
	spec = p_spec
	circle = FoeCircle.new(p_spec)
	ways = FoeWays.new(p_spec)
	path = FoePath.new()


func of(f: ValeSim.Dead) -> Dictionary:
	return spec["kinds"].get(f.kind, {})


# --- every tick ---------------------------------------------------------------------------------------------

func tick(sim: ValeSim) -> void:
	breath = maxi(0, breath - 1)
	lull = maxi(0, lull - 1)
	_opened = maxi(0, _opened - 1)
	throwing = 0
	_next = null
	_near = 0
	var near: Array[ValeSim.Dead] = []
	for f: HordeSim.Foe in sim.foes:
		var d := f as ValeSim.Dead
		d.cowed = maxi(0, d.cowed - 1)
		d.menace = maxi(0, d.menace - 1)
		d.fades = maxi(0, d.fades - 1)
		d.eager = maxi(0, d.eager - 1)
		ways.tick(sim, d)
		if d.state not in ["idle", "home"] and not of(d).has("keeps") and sim._flat(d.pos, sim.pos) < 14.0:
			_near += 1
		if d.state == "windup" and d.blow.has("throw"):
			throwing += 1
		if d.state == "hunt" and sim._flat(d.pos, sim.pos) < 14.0:
			near.append(d)
			# whoever cannot get to him after all that time does not keep the others waiting for ever
			if d.wait < -int(spec["patience"]) and d.wait > -3 * int(spec["patience"]) and d.cowed == 0 and not d.shut and not of(d).has("keeps") and (_next == null or d.wait < _next.wait):
				_next = d
	if sim.turn_t > 0 and not _turned:   # the change: the small ones give ground before what he is becoming
		_scare(sim, sim.pos, float(spec["change"]["r"]), int(spec["change"]["ticks"]), null)
		ways.changed(sim, near)
	_turned = sim.turn_t > 0
	if near.any(func(f: ValeSim.Dead) -> bool: return f.shut):
		path.tick(sim)
	var open := _is_open(sim)
	if open and not _busy:
		_opening(near, sim)
	_busy = open
	if sim.t % 12 == 0:
		circle.share(sim, near)
	_fly(sim)


## He drinks, or his own blow has gone by and he is not back on his feet for a while yet.
func _is_open(sim: ValeSim) -> bool:
	return sim.heal_t > 0 or sim.action != "" and sim.action_t > sim.action_hit + 2 and sim.action_len - sim.action_t > int(spec["opening"]["left"])


## The nearest who can take it does not wait any longer, rush or no rush. One of them, not all, and not every time.
func _opening(near: Array[ValeSim.Dead], sim: ValeSim) -> void:
	if _opened > 0:
		return
	var best: ValeSim.Dead = null
	for f: ValeSim.Dead in near:
		if of(f).get("greedy", false) and f.cowed == 0 and sim._flat(f.pos, sim.pos) < 7.0 and (best == null or sim._flat(f.pos, sim.pos) < sim._flat(best.pos, sim.pos)):
			best = f
	if best != null:
		best.wait = mini(best.wait, int(spec["opening"]["wait"]))
		best.fades = 0
		best.eager = 40
		_opened = int(spec["opening"]["every"])


# --- who strikes --------------------------------------------------------------------------------------------

func may(sim: ValeSim, f: ValeSim.Dead, turns: int) -> bool:
	if f.cowed > 0 or f.menace > 0 or f.fades > 0 or f.brace > 0 or f.gap > 0:
		return false
	_turns = turns
	if of(f).has("keeps") and throwing < int(spec["throwers"]):   # a throw has a turn of its own, and never two; `choice` sorts them
		return true
	if lull > 0 and f.eager == 0:
		return false
	if f.role in ["roam", "guard"] and f.eager == 0 and f.wait > -int(spec["patience"]) and sim._flat(f.pos, sim.pos) > f.radius + 2.6:
		return false   # or everyone whose turn it could be would walk up to him at once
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


## Blows come in rushes: two or three from different sides, close behind each other but never together, and then a lull. Evenly
## spaced they looked like people waiting in line.
func began(sim: ValeSim, f: ValeSim.Dead) -> void:
	if f.blow.has("throw"):
		throwing += 1
		return
	breath = int(spec["breath"])
	f.eager = 0
	if f == sim.boss or _near < 3:
		return
	if phrase <= 0:
		phrase = 1 + sim.rng.randi() % mini(3, _near - 1)
	phrase -= 1
	if phrase == 0:
		var span: Array = spec["lull"]
		lull = f.windup + sim.rng.randi_range(int(span[0]), int(span[1]))


## Its blow is over and it has its feet again.
func done(f: ValeSim.Dead) -> void:
	circle.struck(f)


func _sees(sim: ValeSim, f: ValeSim.Dead) -> bool:
	var to := Vector2(f.pos.x - sim.pos.x, f.pos.z - sim.pos.z).normalized()
	return to.dot(Vector2(sim.facing.x, sim.facing.z)) > 0.35


## Whether a blow begun now would land in the same moment as another's: two at once cannot both be answered. What is thrown lands
## when it has flown there.
func _together(sim: ValeSim, f: ValeSim.Dead, b: Dictionary) -> bool:
	var mine := int(b["windup"]) + ways.flight(sim, f.pos, b)
	for o: HordeSim.Foe in sim.foes:
		var d := o as ValeSim.Dead
		if d != f and d.state == "windup" and absi(d.windup + ways.flight(sim, d.pos, d.blow) - mine) < int(spec["apart"]):
			return true
	for s: Dictionary in thrown:
		if not s["back"] and absi(ways.flight(sim, s["pos"], s["blow"]) - mine) < int(spec["apart"]):
			return true
	return false


## Of the blows that would reach him, those that would not land together with another's. Who has been parried twice stops offering what can be parried.
func choice(sim: ValeSim, f: ValeSim.Dead, can: Array) -> Array:
	if f != sim.boss:
		can = can.filter(func(b: Dictionary) -> bool: return throwing < int(spec["throwers"]) and f.out == 0 and not _together(sim, f, b) if b.has("throw") else _hands(sim) and not _together(sim, f, b))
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
		return ways.keeps(sim, f, dist, dir)
	if f.brace > 0 or f.gap > 0:
		return Vector2.ZERO
	var ring := f.radius + float(m.get("ring", 4.2)) + float(f.id % 3) * 0.8
	if f.role == "" and dist > ring + 5.0:
		return dir * f.speed
	if f.menace > 0:   # a step at him and back again: it threatens, and does not strike
		var long := int(spec["menace"]["ticks"])
		if f.menace > long / 2:
			return dir * f.speed * 1.15 if dist > f.radius + 2.7 else Vector2.ZERO
		return -dir * f.speed * 0.8
	if m.get("menaces", false) and f.fades == 0 and (f.wait > 20 or lull > 20) and (sim.t + f.id * 53) % int(spec["menace"]["every"]) == 0:
		f.menace = int(spec["menace"]["ticks"])
		sim.events.append({"e": "menaced", "pos": f.pos, "kind": f.kind})
	if f.role != "" or f.fades > 0:
		return circle.go(sim, f, dist, dir)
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

## How much of a blow gets past what he carries before him, or nothing if it does not stand in the way.
func past_shield(sim: ValeSim, f: ValeSim.Dead, from: Vector3 = Vector3.ZERO) -> Dictionary:
	return ways.covers(sim, f, from)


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
		if sim.is_held(s["pos"]):
			continue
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
	var all: Array = [breath, _turned, _busy, phrase, lull, _opened]
	for f: HordeSim.Foe in sim.foes:
		var d := f as ValeSim.Dead
		all.append_array([d.cowed, d.menace, d.startled, d.parried, d.role, d.place.snappedf(0.001), d.fades, d.eager, snappedf(d.worn, 0.01), d.wear, d.gap, d.brace, d.braces, d.out])
	for s: Dictionary in thrown:
		all.append_array([(s["pos"] as Vector3).snappedf(0.001), (s["vel"] as Vector3).snappedf(0.001), s["back"], s["t"]])
	return " minds=%d/%d" % [thrown.size(), all.hash()]
