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
	check.call("the strongest is given when it is asked for", hit.book(HitImpact.LAST, 100) == HitImpact.LAST and hit.stop == HitImpact.HOLD[5])
	hit.strike(HitImpact.LAST, Vector3.ZERO, Vector3.RIGHT)
	hit.strike(HitImpact.LIGHT, Vector3.ZERO, Vector3.RIGHT)
	check.call("a light one does not cut it short", hit.level == HitImpact.LAST)
	check.call("nor does it come twice in a second", hit.book(HitImpact.LAST, 150) < HitImpact.LAST)
	check.call("and then it may again", hit.book(HitImpact.LAST, 100 + HitImpact.REST[5]) == HitImpact.LAST)
	hit.free()
	hit = HitImpact.new()
	check.call("two things told of one tick are one blow", hit.book(HitImpact.HEAVY, 10) == HitImpact.HEAVY and hit.book(HitImpact.HEAVY, 10) == HitImpact.HEAVY)
	var first := 0.0
	for i: int in 12:
		hit.book(HitImpact.HEAVY, 1000 + i * 14)
		if i == 0:
			first = hit.due
	check.call("many blows together each show less and hold less", first == 1.0 and hit.due < 0.6 and hit.due > 0.35 and hit.stop < HitImpact.HOLD[2])
	hit.book(HitImpact.HEAVY, 1400)
	check.call("until it is quiet again", hit.due == 1.0 and hit.stop == HitImpact.HOLD[2])
	hit.free()
	# the world's stops belong to the fight: however often it is drawn in between, they are the same
	var dice := RandomNumberGenerator.new()
	dice.seed = 3
	var stops: Array = [[], []]
	var two := [HitImpact.new(), HitImpact.new()]
	var now := 0
	for i: int in 200:
		now += dice.randi_range(1, 30)
		var want := dice.randi_range(1, 5)
		for which: int in 2:
			var one: HitImpact = two[which]
			var got := one.book(want, now)
			stops[which].append(one.stop)
			if which == 0 or i % 3 == 0:   # the second machine drops two pictures of three
				one.strike(got, Vector3.ZERO, Vector3.RIGHT)
				one.life += 0.02 if which == 0 else 0.2
	check.call("how long the world stops does not hang on how often it is drawn", stops[0] == stops[1])
	for one: HitImpact in two:
		one.free()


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
	BodyChange.refined = true   # the one with more movement in it; a wolf is built with it or without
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
	for i: int in range(124, 155):   # the ultimate lets go of the howl before its ears are up again
		wolf.tick("rise", i, 0.0, 0.0)
	for i: int in 60:
		wolf.tick("", i, 0.0, 0.0)
	check.call("the wolf keeps nothing of the pain afterwards", wolf.lash == 0.0 and wolf.pinned == 0.0)
	BodyChange.refined = false
	man.free()
	wolf.free()
