class_name FoeCircle
extends RefCounted
## Where each of the dead means to stand while several of them fight him, and why. FoeMind asks it; numbers under "minds" / "circle".
## press: one or two stand in his face and crowd him.   flank: out of his sight, by the long way round.   guard: between him and
## whoever throws.   roam: further out, where there is most room.   fade: has just struck, and gets away from him.
## A place is an angle round him and a distance, looked at again a few times a second, never one inside stone.

var spec: Dictionary
var kinds: Dictionary


func _init(p_spec: Dictionary) -> void:
	spec = p_spec["circle"]
	kinds = p_spec["kinds"]


func _is(f: ValeSim.Dead, what: String) -> bool:
	return (kinds.get(f.kind, {}) as Dictionary).get(what, false)


## It has struck, or been shaken off: the small ones do not stay to be answered.
func struck(f: ValeSim.Dead) -> void:
	if _is(f, "fades"):
		f.fades = int(spec["fades"])


## Hands out the parts. `near`: who is hunting him, close by.
func share(sim: ValeSim, near: Array[ValeSim.Dead]) -> void:
	var hands: Array[ValeSim.Dead] = []
	var throws: ValeSim.Dead = null
	for f: ValeSim.Dead in near:
		if (kinds.get(f.kind, {}) as Dictionary).has("keeps"):
			throws = f
		elif f != sim.boss and f.kind != "warden":
			hands.append(f)
	if throws != null and not throws.shut:   # she stands where the ground is high and the way to him open, not behind a stone
		throws.role = "far"
		throws.place = _vantage(sim, throws)
	if near.size() < 2:
		for f: ValeSim.Dead in near:
			if f != throws:
				f.role = ""
		return
	# who was already at it goes on, or they would change their minds with every step he takes
	var order := func(f: ValeSim.Dead) -> float:
		return sim._flat(f.pos, sim.pos) + clampf(f.wait, -240, 0) * 0.02 - (2.5 if _is(f, "front") else 0.0) - (1.6 if f.role == "press" else 0.0) + (4.0 if _is(f, "flanks") or f.fades > 0 or f.shut else 0.0)
	hands.sort_custom(func(a: ValeSim.Dead, b: ValeSim.Dead) -> bool:
		var x: float = order.call(a)
		var y: float = order.call(b)
		return a.id < b.id if x == y else x < y)
	var guard: ValeSim.Dead = null
	if throws != null and hands.size() > 1:
		for f: ValeSim.Dead in hands:
			if _is(f, "guards") and (guard == null or sim._flat(f.pos, throws.pos) < sim._flat(guard.pos, throws.pos) - (1.5 if guard.role == "guard" else 0.0)):
				guard = f
	var press := 1 if near.size() < 4 else 2
	var flank := 1 if near.size() < 5 else 2
	for f: ValeSim.Dead in hands:
		var was := f.role
		if f == guard:
			f.role = "guard"
			f.ward = throws.pos
		elif press > 0 and not _is(f, "flanks"):
			press -= 1
			f.role = "press"
		elif flank > 0:
			flank -= 1
			f.role = "flank"
		else:
			f.role = "roam"
		if was != f.role:
			f.place = Vector2.INF
	var taken: Array[float] = []
	for f: ValeSim.Dead in hands:
		if sim.action != "" and f.place != Vector2.INF:   # nobody walks round to keep up with where a blow turns him
			taken.append(f.place.x)
			continue
		f.place = _place(sim, f, taken)
		taken.append(f.place.x)


## Where to throw from: near where she is, with nothing between, and the higher the better.
func _vantage(sim: ValeSim, f: ValeSim.Dead) -> Vector2:
	var span: Array = kinds[f.kind]["keeps"]
	var here := Vector2(f.pos.x - sim.pos.x, f.pos.z - sim.pos.z).angle()
	var far := (float(span[0]) + float(span[1])) * 0.5
	var best := Vector2(here, far)
	var most := -INF
	for turn: float in [0.0, 0.35, -0.35, 0.8, -0.8, 1.3, -1.3]:
		var at := sim.pos + Vector3(cos(here + turn), 0, sin(here + turn)) * far
		at.y = sim.terrain.floor_at(at, f.pos.y, 1.2)
		var worth := clampf(at.y - sim.pos.y, -2.0, 2.0) * 0.5 - absf(turn) - (0.0 if f.place == Vector2.INF else absf(angle_difference(here + turn, f.place.x)) * 0.4)
		if not sim.vale().fits(at, f.radius, 0.7) or not sim._open_way(at, sim.pos, 0.4):
			worth -= 5.0
		if worth > most:
			most = worth
			best = Vector2(wrapf(here + turn, -PI, PI), far)
	return best


## An angle in the world, and metres from him.
func _place(sim: ValeSim, f: ValeSim.Dead, taken: Array[float]) -> Vector2:
	var out := Vector2(f.pos.x - sim.pos.x, f.pos.z - sim.pos.z)
	var here := out.angle()
	var ahead := Vector2(sim.facing.x, sim.facing.z).angle()
	var want := here
	var far := f.radius + float((spec["far"] as Dictionary).get(f.role, 4.2)) + (float(spec["beast"]) if sim.is_beast() and f.role != "guard" else 0.0)
	match f.role:
		"press":
			want = ahead + clampf(angle_difference(ahead, here), -0.75, 0.75)
		"flank":
			var side := signf(angle_difference(ahead, here))
			want = ahead + (side if side != 0.0 else f.side) * 2.35
		"guard":
			var to := Vector2(f.ward.x - sim.pos.x, f.ward.z - sim.pos.z)
			want = to.angle()
			far = clampf(to.length() - 3.0, f.radius + 2.6, 8.0)
		_:
			far += float(f.id % 3) * 0.8
	var best := Vector2(here, far)
	var least := INF
	for turn: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.3, -2.3, PI]:
		var a := want + turn
		var cost := absf(turn) + absf(angle_difference(here, a)) * (0.25 if f.role in ["flank", "guard"] else 0.6)
		for t: float in taken:
			cost += maxf(0.0, 1.15 - absf(angle_difference(t, a))) * 4.0
		if cost >= least:
			continue
		var at := sim.pos + Vector3(cos(a), 0, sin(a)) * far
		at.y = sim.terrain.floor_at(at, sim.pos.y, 1.2)
		if absf(at.y - sim.pos.y) > 2.2 or not sim.vale().fits(at, f.radius, 0.7) or not sim._open_way(at, sim.pos, 0.3):
			cost += 4.0
		if cost < least:
			least = cost
			best = Vector2(wrapf(a, -PI, PI), far)
	return best


## Metres a second towards its place. `dir`: from it to him. It goes round him, not through where his iron reaches, and once it is
## there it does not stand like a post: it steps in and out and sideways, each in its own time.
func go(sim: ValeSim, f: ValeSim.Dead, dist: float, dir: Vector2) -> Vector2:
	var out := -dir
	if f.fades > 0:
		if dist > f.radius + float(spec["clear"]):
			f.fades = 0
		return (out + Vector2(-out.y, out.x) * f.side * 0.5).normalized() * f.speed * 0.85
	if f.place == Vector2.INF:
		return Vector2.ZERO
	var off := angle_difference(out.angle(), f.place.x)
	var across := Vector2(-out.y, out.x)
	var far := f.place.y
	if absf(off) > 0.9:
		far = maxf(far, f.radius + 3.6)
	var gap := far - dist
	var hurry := float((spec["hurry"] as Dictionary).get(f.role, 0.6))
	var room := Vector2.ZERO   # not in one another's steps
	for o: HordeSim.Foe in sim.around(f.pos, 2.3):
		if o != f:
			var by := Vector2(f.pos.x - o.pos.x, f.pos.z - o.pos.z)
			room += by.normalized() * clampf(1.4 - by.length() * 0.6, 0.0, 1.0)
	if room == Vector2.ZERO and absf(off) * dist < 0.7 and absf(gap) < 0.6:
		var beat := float(sim.t + f.id * 71) / 60.0
		var steps := across * sin(beat * (1.1 + 0.13 * (f.id % 4))) * 0.30 + out * sin(beat * 1.7 + f.id) * 0.22
		return (steps + out * gap * 0.4) * f.speed
	var way := across * clampf(off * dist * 0.7, -1.0, 1.0) + out * clampf(gap * 0.7, -1.0, 1.0) + room
	f.side = signf(off) if absf(off) > 0.2 else f.side
	if sim.action != "" and dist < 6.0:   # they watch what is coming, or they would slip out from under it by chance
		hurry *= float(spec["watch"])
	return way.limit_length(1.0) * f.speed * (1.0 if dist > far + 5.0 else hurry)
