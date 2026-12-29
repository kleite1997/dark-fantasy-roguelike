class_name RoomTest
extends RefCounted
## BodyRoom: beside a wall the picture gives, and what is seen still agrees with what the rules count.

const REACHES: float = 0.80   # metres between the iron and the struck when it counts, as in ArtsTest
## Metres a hand may be inside him beside a wall where it is not 0.05: faults that are known (KNOWN_ISSUES.md), held where they are.
const PRESSED: Dictionary = {&"earthbreaker": 0.11, &"light": 0.11, &"heavy": 0.06, &"wolf light": 0.17, &"wolf heavy": 0.08}
const NARROW: float = 0.10    # and this much more between two walls 2.1 m apart, where a pole of two metres cannot be swung whole


static func run(host: Node, check: Callable) -> void:
	var cam := Camera3D.new()
	host.add_child(cam)
	_open_ground(host, cam, check)
	_beside(host, cam, check)
	_let_go(host, cam, check)
	_still(host, cam, check)
	cam.free()


static func _view(host: Node, sim: ArtsSim) -> ArtsView:
	var view := ArtsView.new("reeve")
	host.add_child(view)
	view.setup(sim)
	return view


## The same fight drawn twice, once by bodies that know no walls. Calls `each` with (tick, view, twin, events) after every tick.
static func _twice(host: Node, cam: Camera3D, sim: ArtsSim, id: StringName, ticks: int, each: Callable) -> void:
	var view := _view(host, sim)
	var twin := _view(host, sim)
	twin.man.room = null
	twin.hound.room = null
	var art := ArtBook.open().art(id)
	for t: int in ticks:
		if t == 3 and art != null:
			sim._enter(art, 0)
		var said: Array[Dictionary] = ArtsTest._go(sim, 1, {0: String(id)} if art == null and t in [3, 14, 34] else {})
		for one: ArtsView in [view, twin]:
			one.tell(said)
			one.draw(1.0 / 60.0, 1.0, cam)
		each.call(t, view, twin, said)
	view.free()
	twin.free()


static func _open_ground(host: Node, cam: Camera3D, check: Callable) -> void:
	for beast: bool in [false, true]:
		for id: StringName in ([&"abyssal_fury", &"beast_charge", &"earthbreaker", &"light", &"heavy"] if beast else [&"headsmans_reap", &"guard_piercer", &"iron_verdict", &"light", &"heavy"]):
			var sim := ArtsTest._with(&"abyssal_fury" if beast else &"headsmans_reap")
			var off := [0.0]
			_twice(host, cam, sim, id, 110, func(_t: int, a: ArtsView, b: ArtsView, _said: Array[Dictionary]) -> void:
				for part: String in ["fist_l", "fist_r", "fore_l", "head", "leg_l", "sword"]:
					if a.rig._parts.has(part):
						off[0] = maxf(off[0], (a.rig._parts[part] as Node3D).global_position.distance_to((b.rig._parts[part] as Node3D).global_position)))
			check.call("room: %s of %s is the same in the open (%.3f m)" % [id, "the wolf" if beast else "the man", off[0]], off[0] < 0.002)


## Which way iron points, seen from above.
static func _heading(view: ArtsView) -> Vector2:
	var iron: Array = view._iron()
	return Vector2(iron[1].x - iron[0].x, iron[1].z - iron[0].z)


## Every blow with iron, a wall close on his left, on his right, on both sides, somebody straight before him.
static func _beside(host: Node, cam: Camera3D, check: Callable) -> void:
	for id: StringName in [&"headsmans_reap", &"guard_piercer", &"iron_verdict", &"abyssal_fury", &"earthbreaker", &"light", &"heavy", &"wolf light", &"wolf heavy"]:
		var beast := String(id).begins_with("wolf")
		var does := StringName(String(id).trim_prefix("wolf "))
		var kin := does if ArtBook.open().art(does) != null else (&"abyssal_fury" if beast else &"headsmans_reap")
		var far := [0.0, 0.0, 0]    # metres off, degrees off its heading, how often it landed
		var flips := [0.0]
		var stone := [0, 0]         # ticks with iron in a wall: as drawn, and without BodyRoom
		var deep := [0.0, 0.0]      # metres a hand is inside his own flesh at most, and on how many ticks
		var inside := [0, 0]
		for where: Array in [[-1.0], [1.0], [-1.0, 1.0]]:
			var walls: Array = where.map(func(side: float) -> Array: return [side * (0.80 if where.size() == 1 else 1.05), 0.0, 0.3, 5.0, 4.0])
			var sim := ArtsTest._with(kin, walls)
			for called: Art in ArtBook.open().learnt().filter(func(a: Art) -> bool: return a.called):   # or a light blow at someone it has just broken would be the Rend
				sim.kit.known.erase(called.id)
			var f := ArtsTest._dummy(sim, 2.2)
			var stands := f.pos
			var before := [INF, 0.0]
			_twice(host, cam, sim, does, 110, func(_t: int, a: ArtsView, b: ArtsView, said: Array[Dictionary]) -> void:
				var iron: Array = a._iron()
				var two := Geometry3D.get_closest_points_between_segments(stands + Vector3.UP * 0.3, stands + Vector3.UP * 1.7, iron[0], iron[1])
				var gap := two[0].distance_to(two[1])
				var one := _heading(a)
				var other := _heading(b)
				var turned := absf(rad_to_deg(one.angle_to(other))) if minf(one.length(), other.length()) > 0.5 * (iron[0] as Vector3).distance_to(iron[1]) else 0.0
				if f.pos != stands or not ArtsTest._named(said, "hit").is_empty():
					f.pos = stands
					f.prev = stands
				if not ArtsTest._named(said, "hit").is_empty():
					far[0] = maxf(far[0], minf(gap, before[0]) - (NARROW if where.size() == 2 else 0.0))
					far[1] = maxf(far[1], turned)
					far[2] += 1
				if before[0] < INF:
					flips[0] = maxf(flips[0], turned - before[1])
				before[0] = gap
				before[1] = turned
				for i: int in 2:
					var drawn: Array = (a if i == 0 else b)._iron()
					for c: Array in Anatomy.crossings((a if i == 0 else b).rig):
						if String(c[0]).begins_with("hand") and c[1] in ["chest", "hips", "head"]:
							deep[i] = maxf(deep[i], c[2])
							inside[i] += 1
					if (sim.terrain as ValeTerrain).stopped_at(drawn[1], drawn[0], 0.0) < 0.97:
						stone[i] += 1)
		print("    %s beside a wall: as it lands iron at most %.2f m from him (between two walls less %.2f) and turned %.0f degrees; %.0f degrees more in one tick; in stone %d ticks, %d without; a hand %.0f mm inside him on %d ticks of 330, %.0f mm on %d without" % [id, far[0], NARROW, far[1], flips[0], stone[0], stone[1], deep[0] * 1000.0, inside[0], deep[1] * 1000.0, inside[1]])
		check.call("room: %s still meets him when it counts, wall left, right or both" % id, far[2] >= 3 and far[0] < REACHES)
		check.call("room: %s lands at the angle it is counted at" % id, far[1] < 12.0)
		check.call("room: %s, its pole does not flip" % id, flips[0] < 30.0)
		check.call("room: %s, no hand is pressed into him" % id, deep[0] < PRESSED.get(id, 0.05))
		check.call("room: %s, a wall is given way to" % id, stone[0] <= stone[1] * 0.5 + 6)


## A blow between two walls, then open ground: nothing of the walls may be left in his hands.
static func _let_go(host: Node, cam: Camera3D, check: Callable) -> void:
	for beast: bool in [false, true]:
		var sim := ArtsTest._with(&"abyssal_fury" if beast else &"headsmans_reap", [[-0.75, 0.0, 0.3, 5.0, 4.0], [0.75, 0.0, 0.3, 5.0, 4.0]])
		var view := _view(host, sim)
		var most := 0.0
		var left := 0.0
		for t: int in 130:
			sim.foes.clear()
			if t == 50:
				sim.pos += Vector3(0, 0, 12)
				sim.prev = sim.pos
			view.tell(ArtsTest._go(sim, 1, {0: "heavy"} if t == 3 else {}))
			view.draw(1.0 / 60.0, 1.0, cam)
			var room := view.rig.room
			left = room.aside.length() + absf(room._runs) + room._pulls + room._lean.length()
			most = maxf(most, left)
		check.call("room: %s lets go of a wall that is gone (%.2f, then %.2f)" % ["the wolf" if beast else "the man", most, left], most > 0.2 and left == 0.0)
		view.free()


## Standing against it he must come to rest: nothing that gives may go back and forth.
static func _still(host: Node, cam: Camera3D, check: Callable) -> void:
	for beast: bool in [false, true]:
		var sim := ArtsTest._with(&"abyssal_fury" if beast else &"headsmans_reap", [[0.0, -0.85, 5.0, 0.4, 4.0]])
		var view := _view(host, sim)
		var moved := 0.0
		var was := Vector3.INF
		var bow := 0.0
		for t: int in 200:
			sim.foes.clear()
			view.tell(ArtsTest._go(sim, 1))
			view.draw(1.0 / 60.0, 1.0, cam)
			var room := (view.hound if beast else view.man).room
			if t > 80:
				moved = maxf(moved, room.aside.distance_to(was) + absf(room._bow - bow) / 60.0)
			was = room.aside
			bow = room._bow
		check.call("room: %s against a wall comes to rest (%.3f m a tick)" % ["the wolf" if beast else "the man", moved], moved < 0.01)
		view.free()
