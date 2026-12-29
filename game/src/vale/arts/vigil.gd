class_name Vigil
extends RefCounted
## The part of The Last Sin that is played, not watched. For a few seconds the wolf fights as it always does, and every stroke it makes
## leaves an impression where it was made: a Vestige. The last stroke has them all made again, each in its own place, on its own arc,
## with stone in its way as before. They look for nobody. They are impressions of a movement, not anyone's soul.
## On trial (ArtsSim.sin): nothing here is reached unless one of the new ways of the Last Sin has been chosen.

var spec: Dictionary                      # rules.json "vigil"
var left: int = 0                         # ticks of it that are left
var marks: Array[Dictionary] = []         # {nth, at, dir, blow: ArtBlow, move, turned: he struck to both sides}
var again: Array[Dictionary] = []         # those being made again: {mark, t: ticks until (below 0) and since, met: {foe id: true}}
var budget: float = 0.0                   # what all of them together may still do
var _nth: int = 0
var _took: Dictionary[int, int] = {}      # foe id -> how many have found it

const WAKES: int = 9                      # ticks before it strikes that it begins to move again: as long as its wind-up is (Vestiges.BEFORE)


func _init(p_spec: Dictionary) -> void:
	spec = p_spec


func open() -> bool:
	return left > 0


func begin(sim: ArtsSim) -> void:
	left = int(spec["ticks"])
	sim.events.append({"e": "vigil", "pos": sim.pos, "ticks": left})


func end(sim: ArtsSim) -> void:
	if left > 0 or not marks.is_empty() or not again.is_empty():
		sim.events.append({"e": "vigil_over", "pos": sim.pos})
	left = 0
	marks.clear()
	again.clear()


## He was stopped between his first stroke and the vigil itself: there is none, and nothing of it stays.
func _broken_off(sim: ArtsSim) -> bool:
	return left == 0 and not marks.is_empty() and not (sim.action == ArtsSim.ART and sim.doing.busy() and sim.doing.art.vigil > 0)


## What he has just done stays there, whether it met anyone or not. The oldest makes room.
func keep(sim: ArtsSim, at: Vector3, dir: Vector3, blow: ArtBlow, move: String) -> void:
	_nth += 1
	marks.append({"nth": _nth, "at": at, "dir": dir, "blow": blow, "move": move})
	if marks.size() > int(spec["most"]):
		sim.events.append({"e": "vestige_gone", "nth": marks.pop_front()["nth"]})
	sim.events.append({"e": "vestige", "nth": _nth, "pos": at, "dir": dir, "blow": blow, "many": marks.size()})


## The last stroke has landed: one after another, the oldest first.
func release() -> void:
	budget = float(spec["budget"])
	_took.clear()
	for i: int in marks.size():
		again.append({"mark": marks[i], "t": -int(spec["waits"]) - i * int(spec["apart"]), "met": {}})
	marks.clear()
	left = 0


func tick(sim: ArtsSim) -> void:
	if _broken_off(sim):
		end(sim)
	if left > 0 and not (sim.action == ArtsSim.ART and sim.doing.busy() and sim.doing.art.ultimate):
		left -= 1
		if left == 0 or not sim.beast or sim.phase == "dead":
			end(sim)
	for one: Dictionary in again.duplicate():
		one["t"] += 1
		if one["t"] == -WAKES:
			sim.events.append({"e": "vestige_wakes", "nth": one["mark"]["nth"]})
		if one["t"] < 0:
			continue
		var b: ArtBlow = one["mark"]["blow"]
		if one["t"] == 0:
			sim.events.append({"e": "vestige_strikes", "nth": one["mark"]["nth"], "pos": one["mark"]["at"], "dir": one["mark"]["dir"], "blow": b})
		_strike(sim, one)
		if one["t"] >= b.last - b.first:
			again.erase(one)


## Only who stands where the iron went, at the height it went, with nothing of stone between.
func _strike(sim: ArtsSim, one: Dictionary) -> void:
	var m: Dictionary = one["mark"]
	var b: ArtBlow = m["blow"]
	var at: Vector3 = m["at"]
	var dir: Vector3 = m["dir"]
	for f: HordeSim.Foe in sim.struck(at, b.reach + 1.7):
		if f.dead or one["met"].has(f.id) or absf(f.pos.y - at.y) > float(spec["high"]) or budget <= 0.0:
			continue
		var to := (f.pos - at).slide(Vector3.UP)
		var gap := to.length() - f.radius
		var off := rad_to_deg(dir.signed_angle_to(to.normalized(), Vector3.UP)) if to.length() > 0.05 else 0.0
		var slack := rad_to_deg(asin(clampf(f.radius / maxf(f.radius, to.length()), 0.0, 0.9)))
		var on := false
		if b.shape == ArtBlow.Shape.LINE:
			var along := to.dot(dir)
			on = along > -0.3 and (to - dir * along).length() < b.half_width + f.radius and b.passed(b.first + int(one["t"]), along - f.radius, 0.0, 0.0)
		else:
			on = b.passed(b.first + int(one["t"]), gap, off, slack) and gap <= sim.iron.reach(m["move"], off, slack)
		if not on:
			continue
		one["met"][f.id] = true
		if int(_took.get(f.id, 0)) >= int(spec["each"]):
			continue
		_took[f.id] = int(_took.get(f.id, 0)) + 1
		var more := float(sim.rules["player"]["broken_bonus"]) if (f as ValeSim.Dead).state == "broken" else 1.0   # as every blow: it counts too
		var much := minf(float(spec["damage"]), budget / (more * _at_best(sim)))
		if much < 1.0:
			budget = 0.0
			return
		var had := f.hp
		sim._strike(f, much, to.normalized() * float(spec["push"]), "vestige")
		budget -= had - f.hp   # what it really did: luck and whatever he has learnt are in it
		sim._shake(f as ValeSim.Dead, float(spec["poise"]))


## How many times over a blow of his can count besides, at the very most.
func _at_best(sim: ArtsSim) -> float:
	var p: Dictionary = sim.rules["player"]
	return float(p["crit_mult"]) * (float(sim.stats["damage"]) + (float(sim.rules["ultimate"]["pact"]["damage"]) if sim.dark_t > 0 else 0.0)) * (1.4 if sim.has("executioner") else 1.0)
