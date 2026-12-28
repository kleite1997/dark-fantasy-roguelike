extends SceneTree
## Throws him, in both bodies and with every move he has, at one of every thing a body can meet (YardTerrain), and lets him
## change body in front of it. Then throws the dead at it. Counts, for each station:
##   stone    ticks his middle stands in stone            beyond   times a tick carried him through it
##   jumps    ticks he went further than any move goes    sunk     ticks his feet were under the floor
##   stuck    moves that never gave him back his hands    ends     after a change, a body that does not fit
##   (no room for the change: he stayed a man there and changed when he came out; not a fault)
##   idle     a move that never began, or a throw that broke off: it proves nothing
##   godot --headless --path game --script res://tests/yard_audit.gd -- [--only=closet] [--tell]
## Fails (exit 1) if any is not zero.

const MOVES: Array[String] = ["run", "jump", "dash", "light", "heavy", "third", "art1", "art2", "art3", "ultimate", "change", "block", "parry", "reel"]
const GUARDS: Array[String] = ["block", "parry", "reel"]   # struck from behind the way he goes, so that what is there is at his back
const WHAT: Array[String] = ["stone", "beyond", "jumps", "sunk", "stuck", "ends", "idle"]
const FASTEST: float = 1.3          # metres in one tick: the chain pulls him at 0.9
const CROSSED: Array[String] = ["passage", "door", "ramp", "stairs", "terraces", "gap", "pillar"]   # he must be able to run past these

var tells: bool = false
var met: Dictionary = {}            # what his guard really did meanwhile: with nothing in it, nothing was tried


func _initialize() -> void:
	await process_frame
	var only := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.get_slice("=", 1)
		tells = tells or a == "--tell"
	var sim := YardSim.new(5)
	for one: Art in sim.kit.book.learnt():
		sim.kit.grant(one.id)
	var bad := 0
	var runs := 0
	for station: String in YardTerrain.STATIONS:
		if only != "" and station != only:
			continue
		var sum := {}
		var waits := 0
		for what: String in WHAT:
			sum[what] = 0
		for night: bool in [false, true]:
			for turn: float in [0.0, 0.45, -0.45, PI * 0.5]:
				for move: String in MOVES:
					if night and move in GUARDS:   # the wolf has none
						continue
					for near: bool in [false, true]:
						runs += 1
						var got: Dictionary = _throw(sim, station, night, turn, move, near)
						if not got.has("over"):   # also when a script error ended it
							got["idle"] = 1
							got["at"] = "nowhere"
						waits += int(got.get("waited", 0))
						for what: String in WHAT:
							sum[what] += int(got.get(what, 0))
							bad += int(got.get(what, 0))
							if tells and got.get(what, 0) > 0:
								print("  %s, %s, turned %.2f, %s%s: %s %d, at %s from the middle" % [station, "wolf" if night else "man", turn, move, ", close" if near else "", what, got[what], got["at"]])
		var dead := _dead(sim, station)
		bad += dead
		var past := "" if station not in CROSSED else "  passed by both" if _crosses(sim, station, false) and _crosses(sim, station, true) else "  NOT PASSED"
		bad += 1 if past.contains("NOT") else 0
		print("%-18s %s   the dead in stone %d%s" % [station, "  ".join(WHAT.map(func(w: String) -> String: return "%s %d" % [w, sum[w]])), dead, past + ("" if waits == 0 else "  no room for the change %d times" % waits)])
	print("%d runs, %d faults, his guard: %s" % [runs, bad, met])
	quit(1 if bad > 0 or runs == 0 else 0)


## The Sexton's scoop, the hardest blow a guard can take, from the other side of him than the stone; and what he does about it.
func _struck(sim: YardSim, move: String, beat: int) -> Array:
	var ahead := sim.stick_to_world(Vector2(0, 1)).normalized()
	if beat == 2:
		sim.foes.clear()
		var f := sim.spawn("sexton" if move != "parry" else "warden", sim.terrain.grounded(sim.pos - ahead * 2.6)) as ValeSim.Dead
		f.rise = 0
		f.hp = 90000.0
		f.max_hp = f.hp
		f.face = Vector2(ahead.x, ahead.z)
		f.blow = sim.rules["foes"][f.kind]["blows"][0]
		sim._to(f, "windup")
		f.windup = 14
		f.windup_len = 14
		sim.lock = f
	if move == "reel" and beat > 2 and beat < 20:
		sim.stamina = 1.0
	if beat == (2 if move != "parry" else 10):
		return [{"do": "guard"}]
	if beat in [28, 30]:
		return [{"do": "unguard"} if beat == 28 else {"do": "light"}]
	return []


func _throw(sim: YardSim, station: String, night: bool, turn: float, move: String, near: bool) -> Dictionary:
	var out := {}
	var land := sim.vale()
	sim.stand(station, night if move != "change" else not night, turn)
	var way := Vector2(0, 1) if move != "change" else Vector2.ZERO
	if near:   # against it already
		for t: int in 45:
			sim.step(Vector2(0, 1), [])
	if move == "change":
		sim.clock = sim._ends()[1 if night else 2] - 2
	sim.gauge = 100.0
	var hands_off := 0
	var began := move in ["run", "jump", "change"]
	for t: int in 320 if move == "change" else 130:
		sim.hp = 100.0
		sim.stamina = 100.0
		sim.blunt.clear()
		var asked: Array = [{"do": move}] if t % 40 == 2 and move not in ["run", "change"] + GUARDS and (move != "ultimate" or t < 10) else []
		var hour := sim.clock
		if move in GUARDS:
			asked = _struck(sim, move, t % 40)
			way = Vector2(0, 1) if t % 40 < 2 else Vector2.ZERO
		sim.step(way, asked)
		if move != "change":
			sim.clock = hour
		for e: Dictionary in sim.events:
			if e["e"] in ["guarded", "parried", "guard_broken", "riposte", "shove"]:
				met[e["e"]] = int(met.get(e["e"], 0)) + 1
		began = began or sim.action != "" or sim.dash_t > 0 or sim.dark_t > 0 or sim.busy() or move in GUARDS and sim.guard.held
		sim.events.clear()
		var before: Dictionary = out.duplicate()
		var gone := Vector2(sim.pos.x - sim.prev.x, sim.pos.z - sim.prev.z).length()
		if not land.fits(sim.pos, 0.3, 0.65):
			out["stone"] = out.get("stone", 0) + 1
		if land.stopped_at(sim.prev, sim.pos, 0.9) < 1.0:
			out["beyond"] = out.get("beyond", 0) + 1
		if gone > (0.12 if sim.turn_t > 0 and sim.held_by_turn() else FASTEST):
			out["jumps"] = out.get("jumps", 0) + 1
		if sim.pos.y < land.floor_at(sim.pos, sim.pos.y, 0.05) - 0.06 or sim.pos.y < land.height(sim.pos.x, sim.pos.z) - 0.06:
			out["sunk"] = out.get("sunk", 0) + 1
		hands_off = hands_off + 1 if sim.action != "" and asked.is_empty() and t > 122 else 0
		if out != before:
			var mid: Vector2 = YardTerrain.STATIONS[station]
			out["at"] = Vector3(sim.pos.x - mid.x, sim.pos.y, sim.pos.z - mid.y).snappedf(0.01)
	if move != "change":   # whatever he was doing, he must be able to walk off afterwards
		var free := false
		for t: int in 240:
			sim.step(Vector2(0, -1), [])
			free = free or sim.action == "" and not sim.busy()
			if free and t > 200:
				break
		if not free:
			out["stuck"] = 1
			out["at"] = sim.action
	else:
		if sim.cramped:   # no room for it there: he must still be a man, and it must take him once he is out
			if sim.beast or sim.room_near() != Vector3.INF:
				out["stuck"] = 1
				out["at"] = "refused with room"
			for t: int in 600:
				sim.hp = 100.0
				sim.step(Vector2(0, -1) if not sim.beast and sim.turn_t == 0 else Vector2.ZERO, [])
			out["waited"] = 1
		if sim.beast != night or sim.turn_t > 0:
			out["stuck"] = 1
			out["at"] = "never changed"
		for part: Vector2 in sim._length() + ([Vector2(0, 0.4)] as Array[Vector2]):
			var end := sim.pos + sim.facing * part.x
			if not land.fits(end, part.y - 0.08, 0.6):
				out["ends"] = 1
				out["at"] = end - sim.pos
	if began:
		out["over"] = true
	return out


func _crosses(sim: YardSim, station: String, night: bool) -> bool:
	sim.stand(station, night)
	var mid: Vector2 = YardTerrain.STATIONS[station]
	for t: int in 420:
		sim.step(Vector2(0, 1), [{"do": "jump"}] if station == "terraces" and t % 50 == 30 else [])
		sim.clock -= 1
		if sim.pos.z < mid.y - 4.0:
			return true
	return false


## One of each kind hunts him from the other side, and is knocked into the stone again and again.
func _dead(sim: YardSim, station: String) -> int:
	var bad := 0
	for kind: String in ["husk", "cur", "bearer", "warden"]:
		sim.stand(station, false)
		var mid: Vector2 = YardTerrain.STATIONS[station]
		var f := sim.spawn(kind, sim._open_ground(Vector3(mid.x + 0.7, 0, mid.y - 6.0))) as ValeSim.Dead
		f.hp = 1e6
		f.state = "hunt"
		for t: int in 400:
			sim.hp = 100.0
			sim.clock -= 1
			sim.step(Vector2.ZERO, [])
			sim.events.clear()
			if t % 50 == 10:
				f.push = Vector3(0, 0, -1).rotated(Vector3.UP, t * 0.4) * 22.0
			if not sim.vale().fits(f.pos, f.radius * 0.6, 0.75):
				bad += 1
				if tells:
					print("  %s: the %s stands in stone at %s from the middle, tick %d, %s" % [station, kind, f.pos - Vector3(mid.x, 0, mid.y), t, f.state])
	return bad
