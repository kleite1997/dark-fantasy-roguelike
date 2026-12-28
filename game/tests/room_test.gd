class_name RoomTest
extends RefCounted
## BodyRoom: beside a wall the picture gives, and what is seen still agrees with what the rules count.

const REACHES: float = 0.80   # metres between the iron and the struck when it counts, as in ArtsTest


static func run(host: Node, check: Callable) -> void:
	var cam := Camera3D.new()
	host.add_child(cam)
	_open_ground(host, cam, check)
	_beside(host, cam, check)
	_still(host, cam, check)
	cam.free()


static func _view(host: Node, sim: ArtsSim) -> ArtsView:
	var view := ArtsView.new("reeve")
	host.add_child(view)
	view.setup(sim)
	return view


static func _open_ground(host: Node, cam: Camera3D, check: Callable) -> void:
	var sim := ArtsTest._with(&"headsmans_reap")
	var view := _view(host, sim)
	var gave := 0.0
	for t: int in 90:
		var cmds: Array[Dictionary] = ArtsTest._go(sim, 1, {0: "art1"} if t == 5 else {})
		view.tell(cmds)
		view.draw(1.0 / 60.0, 1.0, cam)
		var room := view.man.room
		gave = maxf(gave, room.aside.length() + absf(room._runs) + room._pulls + room._bent)
	check.call("room: in the open nothing about him changes", gave == 0.0)
	view.free()


## Every blow with iron, a wall close on his left, on his right, on both sides, somebody straight before him.
static func _beside(host: Node, cam: Camera3D, check: Callable) -> void:
	for id: StringName in [&"headsmans_reap", &"guard_piercer", &"iron_verdict", &"abyssal_fury", &"earthbreaker", &"light", &"heavy"]:
		var worst := 0.0
		var lands := 0
		for where: Array in [[-1.0], [1.0], [-1.0, 1.0]]:
			var art := ArtBook.open().art(id)
			var walls: Array = where.map(func(side: float) -> Array: return [side * (0.80 if where.size() == 1 else 1.05), 0.0, 0.3, 5.0, 4.0])
			var sim := ArtsTest._with(id if art != null else &"headsmans_reap", walls)
			var view := _view(host, sim)
			var f := ArtsTest._dummy(sim, 2.2)
			var stands := f.pos
			var before := INF
			for t: int in 110:
				f.pos = stands
				f.prev = stands
				if t == 3 and art != null:
					sim._enter(art, 0)
				var said: Array[Dictionary] = ArtsTest._go(sim, 1, {0: String(id)} if art == null and t == 3 else {})
				view.tell(said)
				view.draw(1.0 / 60.0, 1.0, cam)
				var iron: Array = view._iron()
				var two := Geometry3D.get_closest_points_between_segments(f.pos + Vector3.UP * 0.3, f.pos + Vector3.UP * 1.7, iron[0], iron[1])
				var gap := two[0].distance_to(two[1])
				if not ArtsTest._named(said, "hit").is_empty():
					lands += 1
					worst = maxf(worst, minf(gap, before))
					break
				before = gap
			view.free()
		print("    %s beside a wall: iron at most %.2f m from him as it lands" % [id, worst])
		check.call("room: %s still meets him when it counts, wall left, right or both" % id, lands == 3 and worst < REACHES)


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
