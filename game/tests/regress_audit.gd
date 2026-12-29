extends SceneTree
## The combat brief's list, all of it: every art of both bodies (the called ones too) at the eight obstacles, then against 1, 3, 5 and 10,
## then somebody who presses everything at once in the middle of real fights. Each part is a run of its own, so that they go side by side:
##   godot --headless --path game --script res://tests/regress_audit.gd -- --part=walls|groups|mess [--night|--day] [--from=100] [--seeds=6] [--only=wild_hunt] [--tell]
## walls:  stone, beyond, jumps, sunk: as in yard_audit; through: someone behind stone was struck; stuck: he was not free afterwards.
## groups: struck, of how many; most: blows one of them takes from one use; twice: the same one struck twice by one source in one tick.
## mess:   the same faults, and numbers out of their range (breath, gauge, life), a guard on the wolf, an action that never ends, and
##         whether the same presses end the same way. Fails (exit 1) on any fault.

const PLACES: Array[String] = ["thick wall", "thin wall", "inner corner", "outer corner", "gap", "ramp", "stairs", "closet"]
const SETS: Dictionary = {1: ["husk"], 3: ["husk", "lid", "cur"], 5: ["husk", "husk", "cur", "mourner", "bearer"],
	10: ["husk", "husk", "husk", "husk", "lid", "cur", "cur", "mourner", "bearer", "warden"]}
const WHERE: Dictionary = {"open": Vector3(0, 0, 66), "chapel": Vector3(0, 0, 3), "keep": Vector3(60, 0, -46)}
const FASTEST: float = 1.3
const KEYS: Array[String] = ["light", "light", "light", "heavy", "heavy", "third", "art1", "art2", "art3", "ultimate", "dash", "dash", "jump", "guard", "guard", "unguard", "heal", "change", "lock"]


## Writes down who is struck, by what, and whether there was stone between.
class Told extends YardSim:
	var blows: Array[Dictionary] = []
	func _round() -> Vector3:   # what bursts from the ground before him goes round the end of a wall
		var way := action_face * 2.0
		return pos + way * vale().stopped_at(pos, pos + way)
	func _strike(f: HordeSim.Foe, dmg: float, push: Vector3, source: String) -> void:
		blows.append({"t": t, "id": f.id, "by": source, "behind": not _reaches(pos, f) and not (doing.busy() and _reaches(_round(), f)), "he": pos, "it": f.pos})
		super(f, dmg, push, source)


class Wild extends ArtsSim:
	var blows: Array[Dictionary] = []
	func _strike(f: HordeSim.Foe, dmg: float, push: Vector3, source: String) -> void:
		blows.append({"t": t, "id": f.id, "by": source, "behind": false})
		super(f, dmg, push, source)


var tells: bool = Args.has("tell")
var bad: int = 0


func _initialize() -> void:
	await process_frame
	match Args.get_value("part", "walls"):
		"walls":
			_walls()
		"groups":
			_groups()
		"mess":
			_mess()
	print("%d faults" % bad)
	quit(1 if bad > 0 else 0)


func _arts(sim: ArtsSim) -> Array[Art]:
	var out: Array[Art] = []
	for one: Art in sim.kit.book.learnt():
		sim.kit.grant(one.id)
		if not one.passive and (Args.get_value("only") == "" or String(one.id) in Args.get_value("only").split(",")):
			out.append(one)
	return out


func _hours(one: Art) -> Array[bool]:
	var out: Array[bool] = []
	if one.form != Art.Form.BEAST and not Args.has("night"):
		out.append(false)
	if one.form != Art.Form.MAN and not Args.has("day"):
		out.append(true)
	return out


func _begins(sim: ArtsSim, one: Art) -> void:
	sim.hp = 100.0
	sim.stamina = 100.0
	sim.gauge = 100.0
	sim.blunt.clear()
	sim._enter(one, 0)


func _count(sum: Dictionary, what: String, says: String) -> void:
	sum[what] = int(sum.get(what, 0)) + 1
	bad += 1
	if tells and sum[what] < 4:
		print("  %s: %s" % [what, says])


## What is wrong with where he stands after this tick.
func _stands(sim: ArtsSim, sum: Dictionary, says: String) -> void:
	var land := sim.vale()
	if not land.fits(sim.pos, 0.3, 0.65):
		_count(sum, "stone", says)
	if land.stopped_at(sim.prev, sim.pos, 0.9) < 1.0:
		_count(sum, "beyond", says)
	if Vector2(sim.pos.x - sim.prev.x, sim.pos.z - sim.prev.z).length() > FASTEST:
		_count(sum, "jumps", says)
	if sim.pos.y < land.height(sim.pos.x, sim.pos.z) - 0.06:
		_count(sum, "sunk", says)


func _dummy(sim: ArtsSim, kind: String, at: Vector3) -> ValeSim.Dead:
	var f := sim.spawn(kind, sim.terrain.grounded(at)) as ValeSim.Dead
	f.rise = 0
	f.hp = 90000.0
	f.max_hp = f.hp
	f.state = "hunt"
	f.wait = 9999
	return f


func _walls() -> void:
	var sim := Told.new(5)
	print("%-24s runs   what went wrong" % "art")
	for one: Art in _arts(sim):
		var sum := {}
		var runs := 0
		for night: bool in _hours(one):
			for place: String in PLACES:
				for turn: float in [0.0, 0.5, -0.5, PI * 0.5]:
					for near: bool in [true, false]:
						runs += 1
						var says := "%s at %s, turned %.1f%s" % [one.id, place, turn, ", close" if near else ""]
						sim.stand(place, night, turn)
						for t: int in 45 if near else 12:
							sim.step(Vector2(0, 1), [])
						# someone on the far side of it
						var ahead := sim.facing
						sim.minds.forget()
						_dummy(sim, "husk", sim.pos + ahead * 2.6)
						sim.blows.clear()
						_begins(sim, one)
						for t: int in one.length + 30:
							sim.hp = 100.0
							sim.step(Vector2(0, 1) if t > one.length else Vector2.ZERO, [])
							_stands(sim, sum, says)
							sim.events.clear()
						for b: Dictionary in sim.blows:
							if b["behind"] and place in ["thick wall", "thin wall", "inner corner"]:
								_count(sum, "through", says + " by %s, he %s, it %s" % [b["by"], b["he"], b["it"]])
						sim.foes.clear()
						var free := false
						for t: int in 420:
							sim.step(Vector2(0, -1), [])
							free = sim.action == "" and not sim.busy()
							if free:
								break
						if not free:
							_count(sum, "stuck", says + " in " + sim.action)
		print("%-24s %4d   %s" % [one.id, runs, sum if not sum.is_empty() else "nothing"])


func _groups() -> void:
	print("%-24s %-6s struck of 1, 3, 5, 10 (average over 6 turns)   most blows on one   twice in a tick" % ["art", "body"])
	var sim := Told.new(5)
	for one: Art in _arts(sim):
		for night: bool in _hours(one):
			var sum := {}
			var struck: Array[String] = []
			var most := 0
			for n: int in SETS:
				var had := 0
				for turn: int in 6:
					sim.stand("low wall", night)
					sim.pos = sim.terrain.grounded(Vector3(0, 0, 52))   # flat and open
					sim.prev = sim.pos
					for i: int in n:   # as they stand round him in a fight: the first before him, the others spread
						var a := TAU * i / n + turn * 0.25 * (1 if i > 0 else 0)
						_dummy(sim, SETS[n][i], sim.pos + sim.facing.rotated(Vector3.UP, a) * (1.9 + (i % 3) * 0.7))
					sim.step(Vector2.ZERO, [])
					sim.blows.clear()
					_begins(sim, one)
					for t: int in one.length + 40:
						sim.hp = 100.0
						sim.step(Vector2.ZERO, [])
						_stands(sim, sum, "%s against %d" % [one.id, n])
						sim.events.clear()
					var per := {}
					var ticks := {}
					for b: Dictionary in sim.blows:
						per[b["id"]] = int(per.get(b["id"], 0)) + 1
						most = maxi(most, per[b["id"]])
						var key := "%d %d %s" % [b["t"], b["id"], b["by"]]
						if ticks.has(key):
							_count(sum, "twice", "%s against %d: %s" % [one.id, n, key])
						ticks[key] = true
					had += per.size()
				struck.append("%.1f" % (had / 6.0))
			print("%-24s %-6s %-46s %4d   %s" % [one.id, "wolf" if night else "man", " ".join(struck), most, sum if not sum.is_empty() else "nothing"])


func _mess() -> void:
	var from := int(Args.get_value("from", "100"))
	for s: int in int(Args.get_value("seeds", "6")):
		var sum := {}
		var one := _pressing(from + s, sum)
		var again := _pressing(from + s, {})
		if one["end"] != again["end"]:
			_count(sum, "not the same twice", "seed %d" % (from + s))
		print("seed %d, %s, %d ticks: %s   felled %d, died %d, arts %d, parries %d, guards broken %d, changes %d, worst tick %d us" % [from + s, one["where"], one["ticks"], sum if not sum.is_empty() else "nothing wrong",
			one["slain"], one["died"], one["art"], one["parried"], one["guard_broken"], one["changes"], one["worst"]])


func _pressing(s: int, sum: Dictionary) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = s
	var sim := Wild.new(s)
	for one: Art in sim.kit.book.learnt():
		sim.kit.grant(one.id)
	var place: String = WHERE.keys()[s % 3]
	var out := {"where": place, "slain": 0, "died": 0, "art": 0, "parried": 0, "guard_broken": 0, "changes": 0, "worst": 0, "ticks": 5400}
	sim.foes.clear()
	sim.set_hour("night" if s % 2 == 1 else "day")
	sim.become(s % 2 == 1)
	sim._woken()
	sim.pos = sim._open_ground(WHERE[place])
	sim.prev = sim.pos
	var stick := Vector2.ZERO
	var same := 0
	var was := ""
	var was_t := 0
	var beast := sim.beast
	for t: int in 5400:
		if sim.foes.size() < 2 and sim.phase == "run":
			var n: int = SETS.keys()[rng.randi() % 4]
			for i: int in n:
				var a := TAU * i / n
				var f := sim.spawn(SETS[n][i], sim._open_ground(sim.pos + Vector3(sin(a), 0, cos(a)) * 6.0)) as ValeSim.Dead
				f.state = "hunt"
				f.wait = 20 + 15 * i
		if t % 23 == 0:
			stick = Vector2.from_angle(rng.randf() * TAU) if rng.randf() < 0.7 else Vector2.ZERO
		var cmds: Array = []
		if rng.randf() < (0.5 if t / 600 % 2 == 0 else 0.12):   # ten seconds of hammering, ten of somebody who thinks
			for i: int in 1 + rng.randi() % 3:
				var key: String = KEYS[rng.randi() % KEYS.size()]
				if key == "change":
					if rng.randf() < 0.04:
						sim.set_hour("night" if not sim.is_night() else "day")   # the hour turns in the middle of whatever he does
				else:
					cmds.append({"do": key})
		if t % 700 == 650:
			sim.stamina = 0.0
		if t % 400 == 0:
			sim.gauge = 100.0
			sim.hp = maxf(sim.hp, 70.0)
		sim.blows.clear()
		var at := Time.get_ticks_usec()
		sim.step(stick, cmds)
		out["worst"] = maxi(out["worst"], Time.get_ticks_usec() - at)
		var says := "seed %d tick %d, %s, %s %d" % [s, t, "wolf" if sim.beast else "man", sim.action, sim.action_t]
		for e: Dictionary in sim.events:
			if out.has(e["e"]):
				out[e["e"]] += 1
		sim.events.clear()
		if sim.phase != "run":
			if sim.phase == "dead":
				out["died"] += 1
				for k: int in 400:   # he wakes
					sim.step(Vector2.ZERO, [])
					if sim.phase == "run":
						break
				sim.events.clear()
				sim.pos = sim._open_ground(WHERE[place])
				sim.prev = sim.pos
				same = 0
				if sim.phase != "run":
					_count(sum, "does not wake", says)
					break
			else:
				sim.step(Vector2.ZERO, [{"do": "leave"}])
			continue
		_stands(sim, sum, says)
		out["changes"] += 1 if sim.beast != beast else 0
		beast = sim.beast
		if not sim.pos.is_finite() or not is_finite(sim.hp) or not is_finite(sim.stamina):
			_count(sum, "not a number", says)
		if sim.stamina > sim.max_stamina() + 0.01 or sim.gauge < -0.01 or sim.gauge > 100.01 or sim.hp > sim.max_hp + 0.01:
			_count(sum, "out of range", says + " breath %.1f gauge %.1f life %.1f" % [sim.stamina, sim.gauge, sim.hp])
		same = same + 1 if sim.action != "" and sim.action == was and sim.action_t > was_t else 0
		was = sim.action
		was_t = sim.action_t
		if same > 480:
			_count(sum, "never ends", says)
			same = 0
		var seen := {}
		for b: Dictionary in sim.blows:
			var key := "%d %s" % [b["id"], b["by"]]
			if seen.has(key):
				_count(sum, "twice", says + " " + key)
			seen[key] = true
		for f: HordeSim.Foe in sim.foes:
			if not f.pos.is_finite() or not sim.vale().fits(f.pos, f.radius * 0.6, 0.75):
				_count(sum, "the dead in stone", says + " " + f.kind + " " + (f as ValeSim.Dead).state)
	var free := false
	for t: int in 480:
		sim.step(Vector2.ZERO, [{"do": "unguard"}] if t == 0 else [])
		sim.hp = 100.0
		free = free or sim.action == "" and not sim.busy()
	if not free:
		_count(sum, "stuck", "seed %d in %s" % [s, sim.action])
	out["end"] = sim.state_string().hash()
	return out
