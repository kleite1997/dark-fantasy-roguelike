class_name BrokenSecond
extends RefCounted
## The fifth way of The Last Sin (ArtsSim.sin "e"). Within a few metres of him the Vigil holds the duration of everyone and everything:
## who is held spends none of it, and the world outside goes on. He and the Wolf spend their own. He goes from one to the next on his own
## legs, round them and never through stone, and every stroke is real: who the iron met is written down here, once for each stroke, and
## suffers all of it when it lets go. Nothing is struck that the iron did not pass, and nobody is chased who is not there.
## On trial: nothing here is reached unless `--sin=e` asked for it.

const FIRST: StringName = &"last_sin_e"
const LAST: StringName = &"sin_back"
## The strokes in the order he would make them. One that would meet nobody from where he is gives its place to the next.
const STROKES: Array[StringName] = [&"sin_backhand", &"sin_claw", &"sin_rise", &"sin_wheel", &"sin_slant", &"sin_rush", &"sin_low", &"sin_fall"]
const ROUND: int = 18            # ways past one of them that are looked at
const LOOKS: int = 22            # and how many of all of them are tried out

var spec: Dictionary              # rules.json "second"
var phase: String = ""            # "", "halt", "cuts", "back": what he is doing in it
var t: int = 0                    # ticks since it began to hold
var centre: Vector3
var radius: float = 0.0            # how far it holds by now
var cut: int = 0                   # which stroke this is; the first is 0
var many: int = 0                  # how many there will be after the first
var met: Dictionary[int, Array] = {}      # foe id -> [[which stroke, its way], ...]
var due: Array[Array] = []         # what is still to be suffered: [foe, its way, damage, poise, in how many ticks, whether it is his last]
var since: int = 9999              # ticks since it let go
var _art: StringName = &""
var _to: Vector3                  # where this stroke is to end, and where its iron is to go
var _at: Vector3
var _way: Vector3 = Vector3.ZERO    # of the last stroke
var _late: int = 0                 # ticks he has been longer on his way than drawn
var _stuck: int = 0
var _crumbs: Array[Vector3] = []   # where he has stood
var _home: Array[Vector3] = []     # the way back


func _init(p_spec: Dictionary) -> void:
	spec = p_spec


func holds() -> bool:
	return phase != ""


## Whether whatever is there spends no time now.
func held(at: Vector3) -> bool:
	return phase != "" and Vector2(at.x - centre.x, at.z - centre.z).length() < radius and absf(at.y - centre.y) < float(spec["high"])


func forget() -> void:
	phase = ""
	radius = 0.0
	since = 9999
	met.clear()
	due.clear()
	_crumbs.clear()
	_home.clear()


# --- its course --------------------------------------------------------------------------------------------------

## After each tick of what he does. Whatever breaks it off, it lets go, and what has been struck is struck.
func tick(sim: ArtsSim) -> void:
	since = mini(since + 1, 9999)
	_suffer(sim)
	var mine := sim.action == ArtsSim.ART and sim.doing.busy() and sim.kit.book.root(sim.doing.art).id == &"last_sin"
	if phase == "":
		if mine and sim.doing.art.id == FIRST and sim.doing.tick == int(spec["begins"]):
			phase = "halt"
			t = 0
			cut = 0
			radius = 0.0
			centre = sim.pos
			met.clear()
			_crumbs = [centre]
			_way = Vector3.ZERO
			_art = &""
			sim.events.append({"e": "second", "what": "holds", "pos": centre})
		return
	t += 1
	radius = float(spec["radius"]) * smoothstep(0.0, 1.0, float(t) / float(spec["spreads"]))
	if not mine or t > int(spec["longest"]):
		lets_go(sim)
		return
	sim.iframes = maxi(sim.iframes, 2)
	var last := sim.doing.art.length - 1
	if phase == "back" or sim.doing.tick < (int(spec["goes_on"]) if sim.doing.art.id == FIRST else last):
		return
	if phase == "halt":
		phase = "cuts"
		var them := _them(sim).size()
		many = 0 if them == 0 else clampi(int(spec["strokes"][0]) + them - 1, int(spec["strokes"][0]), int(spec["strokes"][1]))
	else:
		_crumbs.append(sim.pos)
	if cut < many and _next(sim):
		return
	_return(sim)


## Those it holds that he could go to.
func _them(sim: ArtsSim) -> Array[HordeSim.Foe]:
	return sim.foes.filter(func(f: HordeSim.Foe) -> bool: return not f.dead and held(f.pos) and sim._flat(f.pos, centre) < radius - 0.5 and absf(f.pos.y - sim.pos.y) < float(spec["climbs"]))


## Where the next stroke goes. Ways past them are looked at, and what each stroke would meet on each of them, tick by tick as the iron
## goes: whoever has had the fewest counts most, and the way the last one went counts least. What would meet nobody is not made.
func _next(sim: ArtsSim) -> bool:
	var them := _them(sim)
	var from := sim.pos
	var ways: Array[Array] = []        # [worth, to, along at which somebody stands, whether straight at him, side]
	for f: HordeSim.Foe in them:
		_straight_at(sim, f, them, from, ways)
		_past(sim, f, them, from, ways)
	ways.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var open: Array[Array] = []
	for w: Array in ways:
		if _free(sim, from, w[1]):
			open.append(w)
		if open.size() >= LOOKS:
			break
	var turn := cut % STROKES.size()
	var wants: Array[StringName] = [STROKES[turn], STROKES[(turn + 1) % STROKES.size()], STROKES[(turn + 2) % STROKES.size()]]
	if cut == many - 1:   # the last of them comes from above, if there is room for it
		wants = [&"sin_fall", &"sin_wheel", &"sin_backhand"]
	var best := _best(sim, them, from, open, wants)
	if best.is_empty():
		best = _best(sim, them, from, open, STROKES)
	if best.is_empty():
		return false
	cut += 1
	_go(sim, best[1], best[2], best[3])
	return true


func _best(sim: ArtsSim, them: Array, from: Vector3, open: Array[Array], wants: Array[StringName]) -> Array:
	var best: Array = []
	for i: int in wants.size():
		var id := wants[i]
		if id == _art:
			continue
		var one := sim.kit.book.art(id)
		for w: Array in open:
			if (id == &"sin_fall") != bool(w[3]) and id != &"sin_rise":
				continue
			var to: Vector3 = w[1]
			var way := (to - from).slide(Vector3.UP).normalized()
			for before: float in ([0.0] if w[3] else [0.7, 1.3, 1.9]):
				var at := from + way * maxf(0.0, float(w[2]) - before)
				var got := 0.0
				for f: HordeSim.Foe in them:
					if _meets(sim, one, at, to, way, f):
						got += 3.0 / (1.0 + 1.5 * (met.get(f.id, []) as Array).size())
				if got <= 0.0:
					continue
				var worth := got * 1.4 + float(w[4]) - 0.55 * i
				if best.is_empty() or worth > float(best[0]):
					best = [worth, id, to, at]
	return best


## Whether that stroke, made on that way, would meet him.
func _meets(sim: ArtsSim, one: Art, at: Vector3, to: Vector3, way: Vector3, f: HordeSim.Foe) -> bool:
	for b: ArtBlow in one.blows:
		var step := (to - at).slide(Vector3.UP) / float(one.blows[0].last + 3 - one.blows[0].first)
		for tick: int in range(b.first, b.last + 1):
			var off := (f.pos - at - step * (tick - one.blows[0].first + 1)).slide(Vector3.UP)
			var gap := off.length() - f.radius
			if gap > b.reach - 0.1:
				continue
			if b.shape == ArtBlow.Shape.LINE:
				var along := off.dot(way)
				if along > 0.0 and (off - way * along).length() < b.half_width + f.radius * 0.8 and b.passed(tick, along - f.radius, 0.0, 0.0):
					return true
			elif b.passed(tick, gap, rad_to_deg(way.signed_angle_to(off.normalized(), Vector3.UP)), rad_to_deg(asin(clampf(f.radius / maxf(f.radius, off.length()), 0.0, 0.9))) * 0.7):
				return true
	return false


## Up to somebody, for a stroke straight before him.
func _straight_at(sim: ArtsSim, f: HordeSim.Foe, them: Array, from: Vector3, ways: Array[Array]) -> void:
	var to := (f.pos - from).slide(Vector3.UP)
	var ends := to.length() - f.radius - float(spec["before"])
	if ends < 1.0 or ends > 9.0:
		return
	var at := from + to.normalized() * ends
	var fresh := _fresh(sim, from, at, to.normalized())
	ways.append([_worth(sim, them, from, at, to.normalized()) + fresh, at, ends, true, fresh])


## The ways past somebody: from here to a place on the far side of them, near enough for the iron and too far for a shoulder.
func _past(sim: ArtsSim, f: HordeSim.Foe, them: Array, from: Vector3, ways: Array[Array]) -> void:
	for i: int in ROUND:
		var to := f.pos + Vector3(f.radius + float(spec["beyond"]), 0, 0).rotated(Vector3.UP, TAU * i / ROUND)
		var line := (to - from).slide(Vector3.UP)
		var long := line.length()
		if long < 1.8 or sim._flat(to, centre) > radius:
			continue
		var way := line / long
		var off := (f.pos - from).slide(Vector3.UP)
		var along := off.dot(way)
		var by := absf(off.dot(way.cross(Vector3.UP)))
		if along < 0.4 or along > long or by < f.radius + 0.5 or by > f.radius + 1.5:
			continue
		var fresh := _fresh(sim, from, to, way)
		ways.append([_worth(sim, them, from, to, way) + fresh, to, along, false, fresh])


## How many it could meet on that way.
func _worth(sim: ArtsSim, them: Array, from: Vector3, to: Vector3, way: Vector3) -> float:
	var out := 0.0
	var long := sim._flat(from, to)
	for f: HordeSim.Foe in them:
		var off := (f.pos - from).slide(Vector3.UP)
		var along := clampf(off.dot(way), 0.0, long + 1.2)
		var by := (off - way * along).length() - f.radius
		if by < 1.5:
			out += 3.0 / (1.0 + 1.5 * (met.get(f.id, []) as Array).size())
	return out


## What speaks for that way besides: that the last one did not go along it, that it is not far, that nobody stands in it, that he wants it.
func _fresh(sim: ArtsSim, from: Vector3, to: Vector3, way: Vector3) -> float:
	var long := sim._flat(from, to)
	var out := -0.30 * maxf(0.0, long - 5.0)
	if _way != Vector3.ZERO:
		out += 1.1 * absf(_way.cross(way).y)
	if sim._stick.length() > 0.2:
		out += 0.5 * sim.stick_to_world(sim._stick).normalized().dot(way)
	for f: HordeSim.Foe in sim.around(from.lerp(to, 0.5), long * 0.5 + 1.0):
		var off := (f.pos - from).slide(Vector3.UP)
		if not f.dead and off.length() > f.radius + 0.6 and (off - way * clampf(off.dot(way), 0.0, long)).length() < f.radius + 0.42:   # he would have to go round
			out -= 0.7
	return out


## Whether he can get there on his legs: no stone, no drop, no wall too close, all the way.
func _free(sim: ArtsSim, from: Vector3, to: Vector3) -> bool:
	var land := sim.vale()
	var body := float(sim.rules["player"]["radius"])
	var step := float(sim.rules["player"]["step_up"])
	var long := sim._flat(from, to)
	var n := maxi(1, ceili(long / 0.7))
	var y := from.y
	for i: int in range(1, n + 1):
		var at := from.lerp(to, float(i) / n)
		var floor_y := land.floor_at(at, y, step)
		if absf(floor_y - y) > 0.6:
			return false
		y = floor_y
		at.y = y
		if not land.fits(at, body, step):
			return false
	return land.clear(from, Vector3(to.x, y, to.z))


func _go(sim: ArtsSim, id: StringName, to: Vector3, at: Vector3) -> void:
	_art = id
	_to = to
	_at = at
	_late = 0
	_stuck = 0
	var way := (to - sim.pos).slide(Vector3.UP).normalized()
	_way = way
	sim.enters_held(sim.kit.book.art(id), way)
	sim.events.append({"e": "second", "what": "cut", "pos": sim.pos, "to": to, "nth": cut})


## Back to where he stood when it began, by a way he can go: straight if it is free, else by way of where he has been.
func _return(sim: ArtsSim) -> void:
	phase = "back"
	_home.clear()
	var from := sim.pos
	var i := _crumbs.size() - 1
	while from != centre and _home.size() < 16:
		var next := _crumbs[maxi(0, i - 1)]
		for k: int in maxi(0, i):
			if _free(sim, from, _crumbs[k]):
				next = _crumbs[k]
				i = k
				break
			if k == i - 1:
				i = k
		_home.append(next)
		from = next
		if i <= 0:
			break
	var first := (_home[0] - sim.pos).slide(Vector3.UP) if not _home.is_empty() else Vector3.ZERO
	_go(sim, LAST, _home[0] if not _home.is_empty() else sim.pos, sim.pos)
	if first.length() < 0.3:   # he is there already
		sim.action_face = sim.facing if sim.facing != Vector3.ZERO else Vector3.BACK


# --- his way from one to the next --------------------------------------------------------------------------------------

## Moves him for this tick. True while he is still on his way and the body has to hold what it is in the middle of.
func carries(sim: ArtsSim) -> bool:
	if phase not in ["cuts", "back"] or sim.doing.art.id != _art:
		return false
	var now := sim.doing.tick + 1
	if phase == "back":
		return _runs_home(sim, now)
	var b := sim.doing.art.blows[0]
	var goal := _at if now < b.first else _to
	var left := (goal - sim.pos).slide(Vector3.UP).length()
	var ticks := maxi(1, b.first - now) if now < b.first else maxi(1, b.last + 3 - now)
	var much := minf(left / ticks, float(spec["speed"]))
	if now > b.last + 3 or left < 0.02:
		return false
	_steps(sim, goal, much)
	if now == b.first - 1 and left - much > 0.35 and _late < int(spec["late"]) and _stuck < 4:
		_late += 1
		return true
	return false


func _runs_home(sim: ArtsSim, now: int) -> bool:
	if _home.is_empty() or now < 3:
		return false
	var left := (_home[0] - sim.pos).slide(Vector3.UP).length()
	var lands := int(spec["lands"])
	var ticks := maxi(1, lands - now)
	_steps(sim, _home[0], minf(left / ticks if _home.size() == 1 else float(spec["speed"]), float(spec["speed"])))
	if _stuck >= 6:   # he stays where he is
		_home.clear()
		return false
	if (_home[0] - sim.pos).slide(Vector3.UP).length() < 0.25:
		_home.remove_at(0)
		if not _home.is_empty():
			sim.faces_held((_home[0] - sim.pos).slide(Vector3.UP).normalized())
	if not _home.is_empty() and now == lands - 3 and _late < 40:
		_late += 1
		return true
	return false


## A stretch of the way, round whoever stands in it.
func _steps(sim: ArtsSim, goal: Vector3, much: float) -> void:
	var was := sim.pos
	var by := (goal - sim.pos).slide(Vector3.UP).limit_length(much)
	for f: HordeSim.Foe in sim.around(sim.pos, 3.4):
		var off := (sim.pos + by - f.pos).slide(Vector3.UP)
		var near := f.radius + float(spec["round"])
		if absf(f.pos.y - sim.pos.y) < 2.0 and off.length() < near:
			by += (off.normalized() if off.length() > 0.05 else sim.action_face.cross(Vector3.UP)) * minf(near - off.length(), 0.3)
	sim._carry_him(by)
	_stuck = _stuck + 1 if (goal - was).slide(Vector3.UP).length() - (goal - sim.pos).slide(Vector3.UP).length() < much * 0.2 else 0


# --- what it does ------------------------------------------------------------------------------------------------------

## The iron has met somebody. It is written down; one stroke is one, however many bodies were behind it.
func writes(sim: ArtsSim, b: ArtBlow, f: HordeSim.Foe, way: Vector3) -> void:
	var row: Array = met.get_or_add(f.id, [])
	if row.any(func(one: Array) -> bool: return one[0] == cut):
		return
	row.append([cut, way])
	sim.events.append({"e": "held_blow", "pos": f.pos, "id": f.id, "kind": f.kind, "r": f.radius, "dir": way, "nth": cut, "many": row.size(), "by": b.by})


## It lets go: all of it, at once as far as anyone can tell.
func lets_go(sim: ArtsSim) -> void:
	var out: Array = []
	for f: HordeSim.Foe in sim.foes:
		var row: Array = met.get(f.id, [])
		if f.dead or row.is_empty():
			continue
		var each := minf(float(spec["damage"]), float(spec["most"]) / row.size())
		for i: int in row.size():
			due.append([f, row[i][1], each, float(spec["poise"]), 1 + i * int(spec["within"]) / row.size(), i == row.size() - 1])
		out.append(f.id)
	sim.events.append({"e": "second", "what": "lets_go", "pos": sim.pos, "centre": centre, "ids": out, "r": radius})
	for f: HordeSim.Foe in sim.around(sim.pos, float(spec["wave"]) + 1.7):   # the roar itself only throws them back
		if not f.dead and sim._reaches(sim.pos, f):
			f.push += sim._dir_to(f) * float(spec["roars"]) / maxf(1.0, f.mass)
	phase = ""
	since = 0
	radius = 0.0
	met.clear()
	sim.iframes = maxi(sim.iframes, int(spec["safe"]))


## He is dead. What he struck is struck all the same.
func falls(sim: ArtsSim) -> void:
	if holds():
		lets_go(sim)
	while not due.is_empty():
		_suffer(sim)


func _suffer(sim: ArtsSim) -> void:
	if due.is_empty():
		return
	for one: Array in due:
		one[4] -= 1
		if one[4] > 0:
			continue
		var f := one[0] as ValeSim.Dead
		if not f.dead:
			_one(sim, f, one)
	due = due.filter(func(one: Array) -> bool: return one[4] > 0 and not (one[0] as ValeSim.Dead).dead)


## One of the strokes, now that there is time for it. The last of them shows what they were together, by how heavy he is.
func _one(sim: ArtsSim, f: ValeSim.Dead, one: Array) -> void:
	var way: Vector3 = one[1]
	var ends: bool = one[5]
	var out := (sim._dir_to(f) * 0.6 + way).normalized()
	sim.events.append({"e": "suffers", "pos": f.pos, "id": f.id, "kind": f.kind, "dir": way, "r": f.radius, "last": ends})
	sim._strike(f, one[2], out * (float(spec["push"]) if ends else 1.0), "heavy")
	if f.dead:
		return
	sim._shake(f, one[3])
	if not ends:
		return
	if f.mass <= float(spec["fells"]):
		sim.events.append({"e": "felled", "pos": f.pos, "id": f.id, "back": out if f.mass <= ArtsSim.LIFTS else Vector3.ZERO})
		sim._shake(f, f.poise / (1.0 + float(sim.stats["poise"])) + 1.0)
		if f.mass <= ArtsSim.LIFTS:
			sim._off_the_ground(f, float(spec["lift"]) / maxf(1.0, f.mass))
	elif f.state == "broken":   # too heavy to be thrown: on its knees
		sim.events.append({"e": "felled", "pos": f.pos, "id": f.id, "back": Vector3.ZERO})


func state_string() -> String:
	return " second=%s:%d:%d/%d:%.2f:%d:%d:%s" % [phase, t, cut, many, radius, met.size(), due.size(), _to.snappedf(0.001)]
