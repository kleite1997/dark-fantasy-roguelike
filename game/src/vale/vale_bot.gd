class_name ValeBot
extends RefCounted
## Walks and fights in the Vale through the same commands a player sends: for balance runs, replays and videos.
## Follows the roads, visits the places in `route`, fights what notices it, dodges late enough to be fair.

const PATHS: Array[String] = ["hunter", "wolf", "curse"]

var route: Array[String] = ["chapel", "orchard", "tower", "gate"]
var branch: int = 0
var careless: bool = false   # neither dodges nor drinks: to see a death
var bold: bool = Args.has("bold")   # films: parries, answers and uses his arts as well, by what he sees
var waits: bool = Args.get_value("bold", "") == "waits"       # and only that: it lets them come (--bold=waits)
var log: Array[String] = []
var _leg: int = 0
var _path: Array[Vector2] = []
var _yaw: float = 0.0
var _stuck: int = 0
var _detour: int = 0
var _tries: int = 0
var _around: Vector3
var _last: Vector3
var _rested: Dictionary = {}
var _roll_at: int = -99


func face(yaw: float) -> void:
	_yaw = yaw


func think(sim: ValeSim) -> Dictionary:
	if sim.phase == "rest" and sim is ArtsSim:   # first what is on the path it was given, then whatever it can pay
		var kit := (sim as ArtsSim).kit
		for one: Art in kit.book.learnt(branch) + kit.book.learnt():
			if kit.blocked(one.id, sim.tree.embers) == "":
				return {"stick": Vector2.ZERO, "cmds": [{"do": "learn", "id": one.id}]}
		return {"stick": Vector2.ZERO, "cmds": [{"do": "leave"}]}
	if sim.phase == "rest":
		for n: Dictionary in sim.tree.data["branches"][branch]["nodes"]:
			if sim.tree.blocked(n["id"]) == "":
				return {"stick": Vector2.ZERO, "cmds": [{"do": "buy", "id": n["id"]}]}
		return {"stick": Vector2.ZERO, "cmds": [{"do": "leave"}]}
	if sim.phase != "run":
		_path.clear()
		_leg = 0
		_rested.clear()
		return {"stick": Vector2.ZERO, "cmds": []}
	var cmds: Array = []
	var want := Vector3.ZERO
	var look := Vector3.ZERO
	var foe := _foe(sim)
	if foe != null:
		var d := foe.pos - sim.pos
		d.y = 0.0
		look = d
		var dist := d.length() - foe.radius
		var danger := _danger(sim) if not careless or sim.deaths > 0 else Vector3.ZERO
		if waits and dist > 3.0:
			_brave(sim as ArtsSim, dist, cmds)
		elif bold and _brave(sim as ArtsSim, dist, cmds):
			pass
		elif danger != Vector3.ZERO:
			want = danger
			if sim.dash_wait == 0 and sim.stamina > 0.0 and sim.t - _roll_at > 24:
				_roll_at = sim.t
				cmds.append({"do": "dash"})
		elif (not careless or sim.deaths > 0) and sim.hp < sim.max_hp * 0.45 and sim.flasks > 0 and sim.heal_t == 0 and foe.state not in ["windup", "strike"]:
			cmds.append({"do": "heal"})
			want = -d.normalized()
		elif sim.ultimate_ready() and dist < 5.0 and (foe.kind in ["warden", "sexton"] or sim.around(sim.pos, 7.0).size() >= 3):
			cmds.append({"do": "ultimate"})
		elif sim.stamina < 18.0 or sim.heal_t > 0:
			want = -d.normalized() * 0.7 + d.normalized().cross(Vector3.UP) * 0.7
		elif _art(sim as ArtsSim, dist) > 0:
			cmds.append({"do": "art%d" % _art(sim as ArtsSim, dist)})
		elif _third(sim as PiercedSim, dist):
			cmds.append({"do": "third"})
		elif dist > 2.0:
			want = d.normalized()
		elif sim.action == "" or sim.action_t >= 15:
			want = d.normalized() * 0.3
			var slow := foe.state in ["broken", "idle"] or foe.state == "recover" and foe.state_t < 14 and int(foe.blow["recover"]) > 60
			cmds.append({"do": "heavy" if slow and sim.stamina > 34.0 else "light"})
	else:
		want = _travel(sim, cmds)
		look = want
	if sim.t % 30 == 0:
		_stuck = _stuck + 1 if want.length() > 0.5 and _far(sim, foe) and _last.distance_to(sim.pos) < 1.0 else 0
		_last = sim.pos
	if _stuck > 0 and _detour <= 0:  # walls: a while in some other direction, longer each time
		_tries += 1
		_detour = 40 + mini(_tries, 6) * 22
		_around = Vector3.FORWARD.rotated(Vector3.UP, _tries * 2.4 + 0.7)
		_stuck = 0
	if _detour > 0 and _far(sim, foe):
		_detour -= 1
		want = _around * 0.9 + want * 0.3
		if sim.t % 25 == 0:
			cmds.append({"do": "jump"})
	want.y = 0.0
	want = want.limit_length(1.0)
	if look.length() > 0.2:
		var to := rad_to_deg(atan2(-look.x, -look.z)) + (14.0 if foe != null else 0.0)
		_yaw = wrapf(_yaw + clampf(wrapf(to - _yaw, -180.0, 180.0) * 0.05, -2.4, 2.4), -180.0, 180.0)
	cmds.append({"look": [snappedf(_yaw, 0.01), -16.0]})
	var a := deg_to_rad(_yaw)
	var stick := Vector2(want.dot(Vector3(cos(a), 0, -sin(a))), want.dot(Vector3(-sin(a), 0, -cos(a))))
	return {"stick": Vector2(snappedf(stick.x, 0.001), snappedf(stick.y, 0.001)), "cmds": cmds}


## Parries what can be parried, answers when they stand open, and spends an art on whoever is near enough.
func _brave(him: ArtsSim, dist: float, cmds: Array) -> bool:
	if him.guard.held:
		if him.guard.since > 5:
			cmds.append({"do": "unguard"})
		return true
	if him.guard.opening > 0 and him.action == Guard.PARRY and him.action_t > 8:
		cmds.append({"do": "light"})
		return true
	if not him.beast:
		for f: HordeSim.Foe in him.around(him.pos, 5.0):
			var d := f as ValeSim.Dead
			if d.state == "windup" and d.windup == 4 and d.blow["category"] in ["parryable", "blockable", "crushing"]:
				cmds.append({"do": "guard"})
				return true
		for s: Dictionary in him.minds.thrown if him.minds != null else []:
			if not s["back"] and (s["pos"] as Vector3).distance_to(him.pos + Vector3.UP * 1.1) < 2.1:
				cmds.append({"do": "guard"})
				return true
	if him.action == "" and dist < 2.6 and him.t % 70 < 2:
		cmds.append({"do": "art%d" % (1 + him.t / 70 % 3)})
		return true
	return false


## The button of an art that is sharp and would reach, or 0. Never two breaths in a row: it still has to be able to dodge.
func _art(sim: ArtsSim, dist: float) -> int:
	if sim == null or sim.action != "" or sim.stamina < 45.0 or dist > 2.2:
		return 0
	for i: int in ArtKit.SLOTS:
		if sim.kit.at(sim.beast, i) != null and sim.why_not(sim.kit.at(sim.beast, i)) == "":
			return i + 1
	return 0


## His own button: by day once the Hound is wide awake, or the chain if that is what he has, by night through more than one of them.
func _third(him: PiercedSim, dist: float) -> bool:
	if him == null or him.action != "" or him.stamina < 30.0:
		return false
	if him.beast:
		return dist > 1.0 and dist < 6.0 and him.around(him.pos, 6.5).size() >= 2 and him.t % 5 == 0
	if him is ReeveSim:   # the chain, at who is out of the fork's reach
		return him.chain_wait == 0 and dist > 3.5 and dist < 8.0
	return not him.sheathed and him.stir > 0.75 and dist < 2.5


func _far(sim: ValeSim, foe: ValeSim.Dead) -> bool:
	return foe == null or foe.pos.distance_to(sim.pos) > foe.radius + 2.2


func _foe(sim: ValeSim) -> ValeSim.Dead:
	var best: ValeSim.Dead = null
	var least := 15.0
	for f: HordeSim.Foe in sim.around(sim.pos, 15.0):
		var d := f as ValeSim.Dead
		var far := d.pos.distance_to(sim.pos) + (6.0 if d.state in ["idle", "home"] else 0.0) - (2.0 if d.state == "broken" else 0.0)
		if far < least and absf(d.pos.y - sim.pos.y) < 4.0:
			least = far
			best = d
	return best


## Where to roll, or zero when nothing is about to land.
func _danger(sim: ValeSim) -> Vector3:
	for z: Dictionary in sim.zones:
		var d: Vector3 = sim.pos - z["pos"]
		d.y = 0.0
		if d.length() < float(z["r"]) + 0.4 and int(z["len"]) - int(z["t"]) < 26:
			return d.normalized() if d.length() > 0.2 else Vector3.RIGHT
	for f: HordeSim.Foe in sim.around(sim.pos, 9.0):
		var d := f as ValeSim.Dead
		if d.state == "windup" and d.windup <= 5 and d.windup > 0 and not d.blow.has("slam") and not d.blow.has("throw"):
			if d.pos.distance_to(sim.pos) < float(d.blow["reach"]) + float(d.blow["lunge"]) * 0.09 + 0.5:
				if _misses(d, sim.t):
					return Vector3.ZERO
				var away := (sim.pos - d.pos).normalized()
				return (away.cross(Vector3.UP) * d.side + away * 0.35).normalized()
	for s: Dictionary in sim.minds.thrown if sim.minds != null else []:
		if not s["back"] and (s["pos"] as Vector3).distance_to(sim.pos) < 4.0 and int(s["t"]) % 6 != 0:
			return (s["vel"] as Vector3).cross(Vector3.UP).normalized()
	return Vector3.ZERO


## Nobody dodges everything.
func _misses(d: ValeSim.Dead, t: int) -> bool:
	return (d.id * 7 + t / 60) % 6 == 0


func _travel(sim: ValeSim, cmds: Array) -> Vector3:
	var here := sim.in_reach()
	match here.get("kind", ""):
		"bell":
			if not _rested.has(here["index"]) and not sim.hunted():
				_rested[here["index"]] = true
				cmds.append({"do": "use"})
		"reliquary":
			cmds.append({"do": "use"})
		"gate":
			if sim.gate_open():
				cmds.append({"do": "use"})
	for i: int in sim.terrain.bells.size():
		if not _rested.has(i) and sim.terrain.bells[i]["pos"].distance_to(sim.pos) < 20.0:
			return (sim.terrain.bells[i]["pos"] - sim.pos).normalized()
	for r: Dictionary in sim.terrain.reliquaries:
		if not r["done"] and r["pos"].distance_to(sim.pos) < 22.0 and absf(r["pos"].y - sim.pos.y) < 4.0 and _tries < 6:
			return (r["pos"] - sim.pos).normalized()
	var me := Vector2(sim.pos.x, sim.pos.z)
	if not sim.pile.is_empty():  # back for what she dropped
		var to: Vector3 = sim.pile["pos"]
		if to.distance_to(sim.pos) < 28.0:
			return (to - sim.pos).normalized()
		if _path.is_empty():
			_path = _roads(sim.vale(), me, _nearest(sim.vale(), Vector2(to.x, to.z)))
	if _path.is_empty():
		if _leg >= route.size():
			return Vector3.ZERO if sim.boss_slain else (sim.terrain.gate + Vector3(0, 0, 2) - sim.pos).normalized()
		_path = _roads(sim.vale(), me, route[_leg])
		_leg += 1
	if me.distance_to(_path[0]) < 7.0:
		_tries = 0
		_path.pop_front()
		if _path.is_empty():
			return Vector3.ZERO
	var d := _path[0] - me
	return Vector3(d.x, 0, d.y).normalized()


## Shortest way along the roads, from the place nearest to her.
func _roads(land: ValeTerrain, from: Vector2, to: String) -> Array[Vector2]:
	var start := _nearest(land, from)
	var came := {start: ""}
	var queue: Array[String] = [start]
	while not queue.is_empty():
		var at: String = queue.pop_front()
		for r: Array in land.roads:
			for k: int in 2:
				if (r[k] as Vector2).is_equal_approx(land.place(at)["at"]):
					for p: Dictionary in land.places:
						if (p["at"] as Vector2).is_equal_approx(r[1 - k]) and not came.has(p["id"]):
							came[p["id"]] = at
							queue.append(p["id"])
	var out: Array[Vector2] = []
	var at := to
	while at != "":
		out.push_front(land.place(at)["at"])
		at = came.get(at, "")
	return out


func _nearest(land: ValeTerrain, from: Vector2) -> String:
	var best := ""
	var least := INF
	for p: Dictionary in land.places:
		var d := (p["at"] as Vector2).distance_to(from)
		if d < least:
			least = d
			best = p["id"]
	return best
