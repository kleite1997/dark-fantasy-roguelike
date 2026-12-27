class_name ImpactTest
extends RefCounted
## What must stay true of impact frames whoever strikes: they come up and go away by themselves, the strongest is never a
## strobe, nothing plays on air, whoever turned them off sees none, and the change never moves a body by a jump.


static func run(host: Node, check: Callable) -> void:
	_curves(check)
	_turns(check)
	_shown(host, check)
	_changes(host, check)


static func _curves(check: Callable) -> void:
	var ends := true
	var soft := true
	for rows: Array in [HitImpact.INK, HitImpact.LINES, HitImpact.CONTRAST, HitImpact.BEND]:
		for level: int in [1, 2, 3]:
			ends = ends and is_zero_approx(HitImpact.curve(rows[level], 1.0))
	for level: int in [1, 2, 3]:
		ends = ends and is_zero_approx(HitImpact.curve(HitImpact.INK[level], 0.0))
		for i: int in 60:   # going away it never drops by a third from one frame to the next
			var u := i / 60.0
			var next := u + 1.0 / 60.0 / HitImpact.LONG[level]
			soft = soft and HitImpact.curve(HitImpact.INK[level], u) - HitImpact.curve(HitImpact.INK[level], minf(1.0, next)) < 0.34
	check.call("the ink of an impact starts and ends at nothing, and so does the rest by its end", ends)
	check.call("the ink goes away by degrees", soft)
	check.call("a light blow never darkens the picture", (HitImpact.INK[1] as Array).all(func(k: Array) -> bool: return k[1] == 0.0))
	check.call("stronger blows last longer, hold longer and shake more", HitImpact.LONG[1] < HitImpact.LONG[2] and HitImpact.LONG[2] < HitImpact.LONG[3]
		and HitImpact.HOLD[1] < HitImpact.HOLD[2] and HitImpact.HOLD[2] < HitImpact.HOLD[3] and HitImpact.JOLT[1] < HitImpact.JOLT[2] and HitImpact.JOLT[2] < HitImpact.JOLT[3])
	check.call("no impact lasts half a second", HitImpact.LONG[3] < 0.5)


static func _turns(check: Callable) -> void:
	var hit := HitImpact.new()
	check.call("the strongest is given when it is asked for", hit.strike(HitImpact.LAST, Vector3.ZERO, Vector3.RIGHT) == HitImpact.LAST)
	check.call("a light one does not cut it short", hit.strike(HitImpact.LIGHT, Vector3.ZERO, Vector3.RIGHT) == HitImpact.LAST and hit.level == HitImpact.LAST)
	hit.level = 0
	hit._since_last = 0.5
	check.call("nor does it come twice in a second", hit.strike(HitImpact.LAST, Vector3.ZERO, Vector3.RIGHT) == HitImpact.HEAVY)
	hit.level = 0
	hit._since_last = HitImpact.REST
	check.call("and then it may again", hit.strike(HitImpact.LAST, Vector3.ZERO, Vector3.RIGHT) == HitImpact.LAST)
	hit.free()


static func _shown(host: Node, check: Callable) -> void:
	var cam := Camera3D.new()
	host.add_child(cam)
	cam.position = Vector3(0, 1, 5)
	var hit := HitImpact.new()
	host.add_child(hit)
	var iron := [Vector3.ZERO, Vector3.UP]
	hit.strike(HitImpact.HEAVY, Vector3.ZERO, Vector3.RIGHT)
	hit.draw(0.05, cam, [[Vector3.ZERO, 0.9, 2.5]], iron)
	var seen := hit.visible
	for i: int in 10:
		hit.draw(0.05, cam, [], iron)
	check.call("an impact is seen, and is over by itself", seen and not hit.visible and hit.level == 0)
	var was := Comfort.impact
	Comfort.impact = 0.0
	hit.strike(HitImpact.LAST, Vector3.ZERO, Vector3.RIGHT)
	hit.draw(0.05, cam, [], iron)
	check.call("whoever turned impacts off sees none", not hit.visible)
	Comfort.impact = was
	hit.free()
	cam.free()


## Tick by tick through nightfall and daybreak: no joint of either body may leap, and none goes under the floor.
static func _changes(host: Node, check: Callable) -> void:
	var man := HeroReeve.new()
	var wolf := WolfReeve.new()
	host.add_child(man)
	host.add_child(wolf)
	for night: bool in [true, false]:
		var change := BodyChange.new(man, wolf)
		var was: Dictionary = {}
		var worst := 0.0
		var low := 1.0
		for at: int in range(1, int(BodyChange.OVER)):
			change.step(at, night, 0.0)
			for id: String in ["chest", "head", "fist_l", "fist_r", "fore_l", "fore_r"]:
				var p: Vector3 = (wolf._parts[id] as Node3D).global_position
				if was.has(id):
					worst = maxf(worst, p.distance_to(was[id]))
				was[id] = p
				low = minf(low, p.y)
		print("    change %s: furthest in a tick %.3f m, lowest %.3f m" % ["to wolf" if night else "to man", worst, low])
		check.call("nothing leaps in the change %s" % ("to wolf" if night else "to man"), worst < 0.30)
		check.call("nor goes under the floor %s" % ("to wolf" if night else "to man"), low > 0.0)
		change.finish(night)
	check.call("the wolf keeps nothing of the pain afterwards", wolf.lash == 0.0 and wolf.pinned == 0.0)
	man.free()
	wolf.free()
