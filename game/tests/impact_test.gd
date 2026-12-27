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
	for how: Vector2 in HitImpact.FADE.values() + [HitImpact.WEARS]:
		ends = ends and HitImpact.fade(how, 0.0) == 1.0 and is_zero_approx(HitImpact.fade(how, 1.0))
		for level: int in [2, 3, 4, 5]:
			var frame := 1.0 / 60.0 / HitImpact.LONG[level]
			var u := 0.0
			while u < 1.0:   # nothing to be cut off: the last frame before the end has nearly nothing left
				soft = soft and HitImpact.fade(how, u) - HitImpact.fade(how, minf(1.0, u + frame)) < 0.27
				u += frame
	check.call("every part of an impact is whole on its first frame and gone by its last", ends)
	check.call("and goes away by degrees", soft)
	check.call("a light blow never darkens the picture", HitImpact.INK[HitImpact.LIGHT] == 0.0)
	check.call("not even the last blow leaves the place black", HitImpact.INK[HitImpact.LAST] < 0.90)
	var climbs := true
	for of: Array in [HitImpact.LONG, HitImpact.WIDE, HitImpact.REACH, HitImpact.CUT, HitImpact.INK, HitImpact.HOLD, HitImpact.JOLT, HitImpact.REST]:
		for level: int in range(2, 6):
			climbs = climbs and of[level] > of[level - 1]
	check.call("each of the five strengths is more than the one below it in everything", climbs)


static func _turns(check: Callable) -> void:
	var hit := HitImpact.new()
	var blow := func(want: int, now: int) -> int: return hit.strike(want, Vector3.ZERO, Vector3.RIGHT, now)
	check.call("the strongest is given when it is asked for", blow.call(HitImpact.LAST, 100) == HitImpact.LAST)
	check.call("a light one does not cut it short", blow.call(HitImpact.LIGHT, 104) == HitImpact.LAST and hit.level == HitImpact.LAST)
	hit.level = 0
	check.call("nor does it come twice in a second", blow.call(HitImpact.LAST, 150) < HitImpact.LAST)
	hit.level = 0
	check.call("and then it may again", blow.call(HitImpact.LAST, 100 + HitImpact.REST[5]) == HitImpact.LAST)
	var first := 0.0
	hit.free()
	hit = HitImpact.new()
	for i: int in 12:
		hit.level = 0
		hit.strike(HitImpact.HEAVY, Vector3.ZERO, Vector3.RIGHT, 1000 + i * 14)
		if i == 0:
			first = hit.much
	check.call("many blows together each show less", first == 1.0 and hit.much < 0.6 and hit.much > 0.35)
	hit.level = 0
	hit.strike(HitImpact.HEAVY, Vector3.ZERO, Vector3.RIGHT, 1400)
	check.call("until it is quiet again", hit.much == 1.0)
	hit.free()


static func _shown(host: Node, check: Callable) -> void:
	var cam := Camera3D.new()
	host.add_child(cam)
	cam.position = Vector3(0, 1, 5)
	var hit := HitImpact.new()
	host.add_child(hit)
	var iron := [Vector3.ZERO, Vector3.UP]
	hit.strike(HitImpact.HEAVY, Vector3.ZERO, Vector3.RIGHT, 0)
	hit.draw(0.05, cam, [[Vector3.ZERO, 0.9, 2.5]], iron)
	var seen := hit.visible
	for i: int in 10:
		hit.draw(0.05, cam, [], iron)
	check.call("an impact is seen, and is over by itself", seen and not hit.visible and hit.level == 0)
	var was := Comfort.impact
	Comfort.impact = 0.0
	hit.strike(HitImpact.LAST, Vector3.ZERO, Vector3.RIGHT, 0)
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
	BodyChange.refined = true   # the one with more movement in it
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
	BodyChange.refined = false
	man.free()
	wolf.free()
