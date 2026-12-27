class_name SyncTest
extends RefCounted
## A blow is one thing: the tick the rules count it is the tick the iron is drawn in whoever it hits, and the impact, the
## recoil of the struck and the stop of the world all begin there. Measured on the bodies as they are drawn.

const REACHES: float = 0.75      # metres between the iron and the struck, from head to foot, when it counts


static func run(host: Node, check: Callable) -> void:
	var cam := Camera3D.new()
	host.add_child(cam)
	var sim := ReeveSim.new(5)
	var view := KnightsView.new("reeve")
	host.add_child(view)
	view.setup(sim)
	for one: Array in [["first light", false, 1, "light", 2.7], ["second light", false, 2, "light", 2.7], ["third light", false, 3, "light", 2.7], ["heavy", false, 1, "heavy", 2.9],
			["wolf first", true, 1, "light", 2.3], ["wolf second", true, 2, "light", 2.3], ["wolf third", true, 3, "light", 2.3], ["wolf heavy", true, 1, "heavy", 2.6]]:
		sim.foes.clear()
		sim.events.clear()
		sim._start("", 0, 0)
		sim.clock = sim._ends()[1] + 60 if one[1] else 60
		sim.become(one[1])
		sim._fill()
		sim.vel = Vector3.ZERO
		sim.stamina = 100.0
		sim.stir = 0.0
		var f := ReeveTest._foe(sim, one[4])
		f.hp = 900.0
		var stands := f.pos
		f.max_hp = 900.0
		cam.global_position = sim.pos + Vector3(4, 2.5, 4)
		cam.look_at(sim.pos + Vector3.UP)
		view.impact.level = 0
		view.impact._last.fill(-9999)
		view.impact.crowd = 0.0
		view._jerks.clear()
		var hit_at := -1
		var gaps: Array[float] = []
		var held := 0
		var seen := false
		var recoils := false
		var at := Vector3.INF
		var off := INF
		for t: int in 60:
			var cmds: Array = []
			if t == 3:
				sim.combo = int(one[2]) - 1
				sim.combo_t = 60
				cmds = [{"do": one[3]}]
			if hit_at < 0:   # it is the blow that is looked at, not how they circle him
				f.pos = stands
				f.prev = stands
			sim.step(Vector2.ZERO, cmds)
			var said := sim.events.duplicate()
			sim.events.clear()
			var hold := view.tell(said)
			view.draw(1.0 / 60.0, 1.0, cam)
			var iron: Array = view._iron()
			var two := Geometry3D.get_closest_points_between_segments(f.pos + Vector3.UP * 0.3, f.pos + Vector3.UP * 1.7, iron[0], iron[1])
			gaps.append(two[0].distance_to(two[1]))
			if hit_at < 0 and said.any(func(e: Dictionary) -> bool: return e["e"] == "hit"):
				hit_at = t
				held = hold
				seen = view.impact.level > 0
				at = view.impact._at
				off = at.distance_to(Geometry3D.get_closest_point_to_segment(at, f.pos, f.pos + Vector3.UP * 2.0))
				recoils = view._jerks.has(f.id)
			if hit_at >= 0 and t > hit_at + 8:
				break
		if hit_at < 0:
			check.call("%s lands" % one[0], false)
			continue
		var best := hit_at
		for t: int in range(maxi(3, hit_at - 8), gaps.size()):
			if gaps[t] < gaps[best]:
				best = t
		print("    %s: lands at %d, iron %.2f m away then, nearest %.2f m %+d ticks from it, holds %d, mark %.2f m from them" % [one[0], hit_at, gaps[hit_at], gaps[best], best - hit_at, held, off])
		check.call("%s: the iron is in them on the tick it counts" % one[0], minf(gaps[hit_at], gaps[hit_at - 1]) < REACHES)   # a whirl goes past in one
		check.call("%s: the mark is on them" % one[0], off < 0.6)
		check.call("%s: the impact, the recoil and the stop begin on that tick" % one[0], seen and recoils and held > 0)
	sim.foes.clear()
	view.free()
	cam.free()
