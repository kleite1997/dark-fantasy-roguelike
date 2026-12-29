class_name ImpactTest
extends RefCounted
## What must stay true of impact frames whoever strikes: they come up and go away by themselves, the strongest is never a
## strobe, nothing plays on air, whoever turned them off sees none, and the change never moves a body by a jump.


static func run(host: Node, check: Callable) -> void:
	_profiles(check)
	_curves(check)
	_turns(check)
	_shown(host, check)
	_in_the_world(host, check)
	_where_it_met(host, check)
	_claws(host, check)
	_met(host, check)
	_only_the_two(host, check)
	_changes(host, check)
	_at_night(host, check)
	_shields_and_nails(host, check)
	_stops_on_wood(host, check)
	_what_it_is_made_of(host, check)


## What nothing lights must be told that it is night, or it is the brightest thing there.
static func _at_night(host: Node, check: Callable) -> void:
	var stage := ImpactStage.new(ArtsTest._with(&"earthbreaker").terrain as ValeTerrain)
	host.add_child(stage)
	var dims: Array = [0.0, 0.5, 1.0].map(func(k: float) -> float:
		stage.at_night(k)
		return (stage.ribbons.material_override as ShaderMaterial).get_shader_parameter("dim"))
	check.call("wakes, wounds and cracks keep their colour by day and are much darker at night", dims[0] == 1.0 and dims[1] < 0.7 and dims[2] < 0.3)
	stage.free()


static func _profiles(check: Callable) -> void:
	var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ImpactProfile.FILE))
	var levels: Dictionary = table["levels"]
	check.call("every number has one value for each of the five strengths", levels.values().all(func(row: Array) -> bool: return row.size() == ImpactProfile.STRENGTHS))
	var known := true
	for change: Dictionary in (table["forms"] as Dictionary).values() + (table["blows"] as Dictionary).values():
		if change.has("like"):
			known = known and (table["blows"] as Dictionary).has(change["like"])
			continue
		for what: String in (change["times"] as Dictionary).keys() + (change["set"] as Dictionary).keys():
			known = known and levels.has(what)
	check.call("no form and no blow changes a number that does not exist", known)
	var names: Array = ArtBook.open().arts.keys().map(func(id: StringName) -> String: return String(id))
	check.call("every art that strikes has a profile", ArtBook.open().arts.values().all(func(a: Art) -> bool: return a.blows.is_empty() or (table["blows"] as Dictionary).has(String(a.id))))
	check.call("each of the six arts has a profile of its own", ["guard_piercer", "headsmans_reap", "iron_verdict", "abyssal_fury", "beast_charge", "earthbreaker"].all(func(id: String) -> bool: return id in names and (table["blows"] as Dictionary).has(id)))
	var climbs := true
	for what: String in ["screen.long", "stop", "rest", "jolt", "sparks.many", "drops.many", "wound.long", "light.energy", "recoil.lean", "wake.wide"]:
		for i: int in range(1, 5):
			climbs = climbs and levels[what][i] >= levels[what][i - 1] and levels[what][4] > levels[what][0]
	check.call("a stronger blow is never less than a weaker one", climbs)
	var man := ImpactProfile.of(HitImpact.HEAVY, false)
	var wolf := ImpactProfile.of(HitImpact.HEAVY, true)
	check.call("the man's sparks keep together, the wolf's wound bleeds wider", man.n("sparks.cone") < wolf.n("sparks.cone") * 0.6 and wolf.n("drops.many") > man.n("drops.many") * 1.5 and wolf.whole("wound.marks") == 3 and man.whole("wound.marks") == 1)
	check.call("a blow nobody wrote a profile for has that of its strength", ImpactProfile.of(2, false, "nothing").n("jolt") == man.n("jolt"))


static func _curves(check: Callable) -> void:
	var ends := true
	var soft := true
	for how: Vector2 in HitImpact.FADE.values():
		ends = ends and HitImpact.fade(how, 0.0) == 1.0 and is_zero_approx(HitImpact.fade(how, 1.0))
		for level: int in [2, 3, 4, 5]:
			var frame := 1.0 / 60.0 / ImpactProfile.of(level, true).n("screen.long")
			var u := 0.0
			while u < 1.0:   # nothing to be cut off: the last frame before the end has nearly nothing left
				soft = soft and HitImpact.fade(how, u) - HitImpact.fade(how, minf(1.0, u + frame)) < 0.27
				u += frame
	check.call("every part of an impact is whole on its first frame and gone by its last", ends)
	check.call("and goes away by degrees", soft)
	var dark := true
	for wild: bool in [false, true]:
		dark = dark and ImpactProfile.of(HitImpact.LIGHT, wild).n("screen.ink") == 0.0 and ImpactProfile.of(HitImpact.HEAVY, wild).n("screen.ink") == 0.0 and ImpactProfile.of(HitImpact.LAST, wild).n("screen.ink") <= 0.5
	check.call("everyday blows never darken the picture, and the last one leaves half of its light", dark)


static func _turns(check: Callable) -> void:
	var hit := HitImpact.new()
	check.call("the strongest is given when it is asked for", hit.book(HitImpact.LAST, 100) == HitImpact.LAST and hit.stop == ImpactProfile.of(5, false).whole("stop"))
	hit.strike(HitImpact.LAST, Vector3.ZERO, Vector3.RIGHT)
	hit.strike(HitImpact.LIGHT, Vector3.ZERO, Vector3.RIGHT)
	check.call("a light one does not cut it short", hit.level == HitImpact.LAST)
	check.call("nor does it come twice in a second", hit.book(HitImpact.LAST, 150) < HitImpact.LAST)
	check.call("and then it may again", hit.book(HitImpact.LAST, 100 + ImpactProfile.of(5, false).whole("rest")) == HitImpact.LAST)
	hit.free()
	hit = HitImpact.new()
	check.call("two things told of one tick are one blow", hit.book(HitImpact.HEAVY, 10) == HitImpact.HEAVY and hit.book(HitImpact.HEAVY, 10) == HitImpact.HEAVY)
	var first := 0.0
	for i: int in 12:
		hit.book(HitImpact.HEAVY, 1000 + i * 14)
		if i == 0:
			first = hit.due
	check.call("many blows together each show less and hold less", first == 1.0 and hit.due < 0.6 and hit.due > 0.35 and hit.stop < ImpactProfile.of(2, false).whole("stop"))
	hit.book(HitImpact.HEAVY, 1400)
	check.call("until it is quiet again", hit.due == 1.0 and hit.stop == ImpactProfile.of(2, false).whole("stop"))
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


## What flies is somewhere: it falls, lies on the ground, and does not go through a wall. What is left is gone by itself.
static func _in_the_world(host: Node, check: Callable) -> void:
	var sim := ReeveSim.new(5)
	var land := sim.vale()
	var stage := ImpactStage.new(land)
	host.add_child(stage)
	var wall: Dictionary = {}
	for b: Dictionary in land.solids:
		if minf(b["half"].x, b["half"].y) > 0.4 and maxf(b["half"].x, b["half"].y) > 2.0 and b["top"] - b["base"] > 2.5:
			wall = b
			break
	var thin_x: bool = wall["half"].x < wall["half"].y
	var into := Vector3.RIGHT if thin_x else Vector3.BACK
	var off: Vector3 = into * ((wall["half"].x if thin_x else wall["half"].y) + 0.5)
	var at: Vector3 = Vector3(wall["pos"].x, 0, wall["pos"].z) - off
	at = land.grounded(at) + Vector3.UP * 1.1
	var p := ImpactProfile.of(HitImpact.LAST, true)
	stage.wound(p, at, into * 12.0, -into, true, 1, 1.0)
	stage.ground(p, at - Vector3.UP * 1.1, into, 2.0)
	var shown: bool = stage._lamp_much > 0.0 and not stage.ribbons.bands.is_empty()
	var through := false
	var under := false
	var most := 0
	for i: int in 260:
		stage.draw(1.0 / 60.0, {})
		var n := 0
		for kind: int in [ImpactSpray.SPARK, ImpactSpray.DROP, ImpactSpray.CHIP, ImpactSpray.DUST]:
			for one: ImpactSpray.Bit in stage.spray.bits[kind]:
				n += 1
				through = through or (one.p - at).dot(into) > 0.5 + 0.12
				under = under or one.p.y < land.height(one.p.x, one.p.z) - 0.001
		most = maxi(most, n)
	for b: ImpactRibbons.Band in stage.ribbons.bands:
		for one: Vector3 in b.at:
			through = through or b.bound < 0 and (one - at).dot(into) > 0.6
	check.call("a great blow throws something, lights it and marks it", most > 20 and shown)
	check.call("nothing it throws goes through the wall behind them", not through)
	check.call("or under the ground", not under)
	check.call("four seconds later nothing is left", stage.ribbons.bands.is_empty() and stage.spray.bits.all(func(b: Array) -> bool: return b.is_empty()) and not stage._lamp.visible)
	for i: int in 40:
		stage.wound(p, at, into * 12.0, -into, true, 1, 1.0)
	stage.draw(0.001, {})
	var within := stage.ribbons.bands.size() <= ImpactRibbons.MOST
	for kind: int in ImpactSpray.MOST.size():
		within = within and (stage.spray.bits[kind] as Array).size() <= ImpactSpray.MOST[kind]
	check.call("forty of them at once stay within what may be drawn", within)
	stage.free()
	var was := Comfort.flashes
	Comfort.flashes = 0.0
	stage = ImpactStage.new(land)
	host.add_child(stage)
	stage.wound(p, at, into * 12.0, -into, true, 1, 1.0)
	stage.draw(1.0 / 60.0, {})
	check.call("without flashes no light is thrown", stage._lamp_much == 0.0)
	Comfort.flashes = was
	stage.free()


## The wake is where his iron was, the wound is on the one he struck and goes with him, and what falls stays on a terrace.
static func _where_it_met(host: Node, check: Callable) -> void:
	var cam := Camera3D.new()
	host.add_child(cam)
	for beast: bool in [false, true]:
		var sim := ReeveSim.new(5)
		sim.clock = sim._ends()[1] + 60 if beast else 60
		sim.become(beast)
		sim._fill()
		sim.foes.clear()
		var struck := ReeveTest._foe(sim, 1.9)
		struck.hp = 9999.0
		struck.max_hp = 9999.0
		var view := KnightsView.new("reeve")
		host.add_child(view)
		view.setup(sim)
		var off := 0.0
		var laid := 0
		var wounds := 0
		var astray := 0.0
		var gone := 0.0
		for i: int in 60:
			sim.step(Vector2.ZERO, [{"do": "light"}] if i == 5 else [])
			var said := sim.events.duplicate()
			sim.events.clear()
			view.tell(said)
			view.draw(1.0 / 60.0, 1.0, cam)
			for b: ImpactRibbons.Band in view.stage.ribbons.bands:
				if b.bound == struck.id:
					wounds += 1
					gone = maxf(gone, b.carried.length())
					var middle := b.at[b.at.size() / 2] + b.carried - view._drawn[struck.id] as Vector3
					astray = maxf(astray, middle.slide(Vector3.UP).length())
			if view._stroke_t == sim.t and not view.stage._wakes[0].is_empty():
				laid += 1
				var tip: Vector3 = view.rig._trail[0][0]
				off = maxf(off, view.stage._wakes[0][view.stage._wakes[0].size() / 2].at[-1].distance_to(tip))
		var whom := "wolf" if beast else "man"
		check.call("the %s's iron leaves a wake where it was" % whom, laid >= 3 and off < 0.35)
		check.call("the %s's wound is on the one he struck, and goes with him" % whom, wounds >= 3 and gone > 0.05 and astray < struck.radius + 0.35)
		sim.foes.clear()
		view.free()
	var land := ReeveSim.new(5).vale()
	var stage := ImpactStage.new(land)
	host.add_child(stage)
	var top: Dictionary = land.blocks.filter(func(b: Dictionary) -> bool: return b["kind"] == "terrace" and b["top"] > land.height(b["pos"].x, b["pos"].z) + 0.8 and maxf(b["half"].x, b["half"].y) > 1.8)[0]
	var on := Vector3(top["pos"].x, top["top"], top["pos"].z)
	stage.wound(ImpactProfile.of(HitImpact.LAST, true), on + Vector3.UP, Vector3.RIGHT * 4.0, Vector3.LEFT, true, -2, 1.0)
	stage.ground(ImpactProfile.of(HitImpact.LAST, true), on, Vector3.ZERO)
	var sunk := false
	for i: int in 90:
		stage.draw(1.0 / 60.0, {})
		for those: Array in stage.spray.bits:
			for one: ImpactSpray.Bit in those:
				sunk = sunk or absf(one.p.x - on.x) < top["half"].x and absf(one.p.z - on.z) < top["half"].y and one.p.y < on.y - 0.01
	for b: ImpactRibbons.Band in stage.ribbons.bands:
		for one: Vector3 in b.at:
			sunk = sunk or one.y < on.y - 0.4
	check.call("what falls on a terrace stays on it", not sunk)
	stage.free()
	cam.free()


## What meets his pole: it draws no blood, starts where it met, the parry stops the world longest, and stronger blows are felt more.
static func _met(host: Node, check: Callable) -> void:
	var cam := Camera3D.new()
	host.add_child(cam)
	var felt := {}
	for one: Array in [["guarded", 13.0], ["guarded", 28.0], ["guarded", 50.0], ["parried", 28.0], ["guard_broken", 28.0]]:
		var sim := ReeveSim.new(5)
		sim.foes.clear()
		var view := KnightsView.new("reeve")
		host.add_child(view)
		view.setup(sim)
		var foe := ReeveTest._foe(sim, 1.8)
		view.draw(1.0 / 60.0, 1.0, cam)
		var at := sim.pos + sim.facing * 0.7 + Vector3.UP * 1.3
		var told: Array[Dictionary] = [{"e": one[0], "pos": at, "dir": -sim.facing, "id": foe.id, "kind": "husk", "force": one[1], "category": "plain"}]
		var hold := view.tell(told)
		var spray := view.stage.spray
		var near := true
		for spark: ImpactSpray.Bit in spray.bits[ImpactSpray.SPARK]:
			near = near and spark.p.distance_to(at) < 0.2
		check.call("%s (%d) begins where the two met, without blood or wound" % one, near and spray.bits[ImpactSpray.SPARK].size() > 0 and spray.bits[ImpactSpray.DROP].is_empty() and view.stage.ribbons.bands.is_empty())
		felt[one[0] + str(int(one[1]))] = [hold, view.shake, (view._jerks[foe.id] as HeroView.Jerk).lean if view._jerks.has(foe.id) else 0.0]
		view.free()
	check.call("a heavier blow on the guard is felt more", felt["guarded13"][1] < felt["guarded28"][1] and felt["guarded28"][1] < felt["guarded50"][1] and felt["guarded13"][0] <= felt["guarded50"][0])
	check.call("a parry stops the world longer than a held block and throws the other further", felt["parried28"][0] > felt["guarded28"][0] and felt["parried28"][2] > felt["guarded28"][2] * 1.5)
	check.call("a broken guard shakes him more than any that holds, and leaves the enemy as he is", felt["guard_broken28"][1] > felt["guarded50"][1] and felt["guard_broken28"][2] == 0.0)
	print("    met: ", felt)
	cam.free()


## A blow of his bare hands leaves the marks of both of them.
static func _claws(host: Node, check: Callable) -> void:
	var cam := Camera3D.new()
	host.add_child(cam)
	var sim := ArtsTest._with(&"beast_charge")
	var view := ArtsView.new("reeve")
	host.add_child(view)
	view.setup(sim)
	sim._enter(ArtBook.open().arts[&"beast_strike"], 0)
	var laid := [0, 0]
	for i: int in 20:
		sim.step(Vector2.ZERO, [])
		sim.events.clear()
		view.draw(1.0 / 60.0, 1.0, cam)
		for hand: int in 2:
			laid[hand] += 0 if view._claw_t != sim.t or view.stage._wakes[hand + 1].is_empty() else 1
	check.call("claws leave a wake behind each hand", laid[0] >= 5 and laid[1] >= 5)
	view.free()
	cam.free()


## While the world is held only the two of a blow stop: another one goes on, comes back to where the game has him, and one who
## is winding up is always drawn where he is.
static func _only_the_two(host: Node, check: Callable) -> void:
	var cam := Camera3D.new()
	host.add_child(cam)
	var sim := ReeveSim.new(5)
	var view := KnightsView.new("reeve")
	host.add_child(view)
	view.setup(sim)
	sim.foes.clear()
	var struck := ReeveTest._foe(sim, 2.0)
	var walks := ReeveTest._foe(sim, 5.0)
	var winds := ReeveTest._foe(sim, 6.0)
	for f: HordeSim.Foe in [struck, walks, winds]:
		f.prev = f.pos - Vector3(0.05, 0, 0)
	winds.windup = 10
	winds.windup_len = 20
	view.draw(1.0 / 60.0, 1.0, cam)
	struck.push = Vector3(0, 0, -5)
	var told: Array[Dictionary] = [{"e": "hit", "pos": struck.pos, "id": struck.id, "n": 30.0, "crit": false, "kind": "husk"}]
	view.tell(told)
	view._landed(HitImpact.SPECIAL, {"dir": Vector3.FORWARD}, told, struck.pos)
	sim.t += 1
	struck.pos += Vector3(0, 0, -0.3)
	view.draw(1.0 / 60.0, 1.0, cam)
	var hangs: float = view._drawn[struck.id].distance_to(struck.pos)
	for i: int in 5:
		view.draw(1.0 / 60.0, 1.0, cam)
	check.call("the struck stays on the iron while it holds", hangs > 0.2)
	check.call("and hangs there a moment longer than the world is held", (view._jerks[struck.id] as HeroView.Jerk).hang > 1.9 / 60.0)
	check.call("who is not in it goes on", view._drawn[walks.id].distance_to(walks.pos) > 0.1)
	var before: Vector3 = view._drawn[walks.id]
	walks.prev = walks.pos      # he stops short, in the game
	view.draw(1.0 / 60.0, 1.0, cam)
	check.call("and does not leap when he stops", view._drawn[walks.id].distance_to(before) < 0.1)
	for i: int in 60:           # a pause: the same tick, for a second
		view.draw(1.0 / 60.0, 1.0, cam)
	check.call("nor is he left ahead by a pause", view._ahead == 0.0 and view._drawn[walks.id].distance_to(walks.pos) < 0.001)
	check.call("who is winding up is drawn where he is", view._drawn[winds.id].distance_to(winds.pos) < 0.001)
	for i: int in 40:
		sim.t += 1
		view.draw(1.0 / 60.0, 1.0, cam)
	check.call("and all are back where the game has them", view._ahead == 0.0 and view._drawn[walks.id].distance_to(walks.pos) < 0.001 and view._drawn[struck.id].distance_to(struck.pos) < 0.02)
	sim.foes.clear()
	view.free()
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


## A blow the lid stops tears splinters out of it and draws no blood; a nail goes into what it meets and stands there.
static func _shields_and_nails(host: Node, check: Callable) -> void:
	var cam := Camera3D.new()
	host.add_child(cam)
	var bled := {}
	for turned: bool in [false, true]:
		var sim := ReeveSim.new(5)
		sim.foes.clear()
		var view := KnightsView.new("reeve")
		host.add_child(view)
		view.setup(sim)
		var foe := ReeveTest._foe(sim, 1.8, 0.0, "lid") as ValeSim.Dead
		foe.state = "hunt"
		foe.face = Vector2(-sim.facing.x, -sim.facing.z) * (-1.0 if turned else 1.0)
		view.draw(1.0 / 60.0, 1.0, cam)
		sim.events.clear()
		sim._strike(foe, 20.0, sim.facing * 3.0, "light")
		var told := sim.events.duplicate()
		var stopped := told.any(func(e: Dictionary) -> bool: return e["e"] == "shielded")
		told.append({"e": "riposte", "pos": sim.pos, "dir": sim.facing, "hit": true, "n": 1, "r": 3.0})
		view.tell(told)
		view.draw(1.0 / 60.0, 1.0, cam)
		var bits := view.stage.spray.bits
		bled[turned] = [stopped, (bits[ImpactSpray.DROP] as Array).size(), (bits[ImpactSpray.CHIP] as Array).size(), view.stage.ribbons.bands.size(), (view._jerks[foe.id] as HeroView.Jerk).lean]
		if not turned:
			var at := foe.pos + Vector3(foe.face.x, 0, foe.face.y) * foe.radius * 1.4 + Vector3.UP * 1.15
			var near := (bits[ImpactSpray.SPARK] as Array).all(func(b: ImpactSpray.Bit) -> bool: return b.p.distance_to(at) < 1.1)
			check.call("the sparks of a stopped blow start on the shield", near and not (bits[ImpactSpray.SPARK] as Array).is_empty())
			var chips := (bits[ImpactSpray.CHIP] as Array).size()
			view.tell([{"e": "shielded", "pos": at, "dir": Vector3(foe.face.x, 0, foe.face.y), "id": foe.id}] as Array[Dictionary])
			view.draw(1.0 / 60.0, 1.0, cam)
			check.call("one that nothing else tells of is seen too, and only once", (bits[ImpactSpray.CHIP] as Array).size() > chips and view._boards.is_empty())
		view.free()
	check.call("a blow on the shield draws no blood, one past it does %s" % bled, bled[false][0] and not bled[true][0] and bled[false][1] == 0 and bled[false][2] > 0 and bled[true][1] > 0)
	check.call("and the shield takes most of what bends him", bled[false][4] < bled[true][4] * 0.6)
	var sim := ReeveSim.new(5)
	sim.foes.clear()
	var view := KnightsView.new("reeve")
	host.add_child(view)
	view.setup(sim)
	var from := sim.pos + Vector3.UP * 0.4
	view.tell([{"e": "nail_ends", "pos": from, "dir": Vector3(0.6, -0.8, 0)}] as Array[Dictionary])
	view.draw(1.0 / 60.0, 1.0, cam)
	var stands: Vector3 = view._stuck[0][0]
	var point := stands + Vector3(0.6, -0.8, 0) * 0.63
	var floor_y := view.stage.land.on_top(from).y
	check.call("a nail stands in the ground with its point in and its head out (%.2f, %.2f)" % [point.y - floor_y, stands.y - floor_y], point.y < floor_y and stands.y > floor_y + 0.05)
	for i: int in 20:
		view.tell([{"e": "nail_ends", "pos": from, "dir": Vector3(0.6, -0.8, 0)}] as Array[Dictionary])
	view.draw(1.0 / 60.0, 1.0, cam)
	check.call("no more of them stand than may be drawn", view._spent.visible_instance_count == HeroView.NAILS)
	for i: int in int(HeroView.COOLS * 60.0) + 5:
		view.draw(1.0 / 60.0, 1.0, cam)
	check.call("and then they are gone", view._stuck.is_empty() and view._spent.visible_instance_count == 0)
	var far := ReeveTest._foe(sim, 9.0)
	view.draw(1.0 / 60.0, 1.0, cam)
	view.tell([{"e": "parried", "pos": from, "dir": -sim.facing, "id": far.id, "kind": "mourner", "force": 16.0, "category": "parryable"}] as Array[Dictionary])
	check.call("who threw it from far off is not bent by the parry", not view._jerks.has(far.id))
	view.free()
	cam.free()


## A blow that a shield stops: the pole is never drawn behind the wood (tests/board_audit.tscn asks it from every distance), leaves nothing in the air there,
## and comes back off it. The rules of the blow are not touched, and one that meets no shield is drawn as ever.
static func _stops_on_wood(host: Node, check: Callable) -> void:
	var cam := Camera3D.new()
	host.add_child(cam)
	for beast: bool in [false, true]:
		var ends: Dictionary = {}
		for held: bool in [true, false]:
			var sim := ArtsSim.new(5)
			sim.foes.clear()
			sim.set_hour("night" if beast else "day")
			sim.become(beast)
			sim._fill()
			sim.pos = sim.terrain.grounded(Vector3(62, 0, -42))
			sim.prev = sim.pos
			sim.facing = Vector3.FORWARD
			var f := sim.spawn("lid", sim.terrain.grounded(sim.pos + Vector3(0, 0, -2.3))) as ValeSim.Dead
			f.rise = 0
			f.state = "hunt"
			f.max_hp = 4000.0
			f.hp = 4000.0
			var home := f.pos
			var view := ArtsView.new("reeve")
			host.add_child(view)
			view.setup(sim)
			var behind := 0
			var sprang := 0
			var laid := 0
			var lengths: Array = []
			for i: int in 130:
				f.pos = home
				f.face = Vector2(0, 1.0 if held else -1.0)
				f.wait = 100000
				sim.stamina = 100.0
				sim.step(Vector2.ZERO, [{"do": "light" if i < 80 else "heavy"}] if i in [8, 28, 48, 85] else [])
				var told := sim.events.duplicate()
				sim.events.clear()
				view.tell(told)
				view.draw(1.0 / 60.0, 1.0, cam)
				lengths.append([sim.action, sim.action_t, sim.combo])
				var at := f.pos + Vector3(0, 1.15, f.radius * 1.4)
				if sim.action != "" and sim.action_t > sim.action_hit and sim.action_t < sim.action_hit + 12:
					if view._through_any(view._iron()):
						behind += 1
					if view._move_tick() < sim.action_t - 2.0:
						sprang += 1
					if view._stroke_t == sim.t and view._behind_a_board(view.rig._trail[0][0]):
						laid += 1
			ends[held] = [behind, sprang, laid, lengths]
			view.free()
		var who := "the wolf's" if beast else "the man's"
		check.call("%s four blows end on the wood and not behind it (%d ticks), and leave no wake there" % [who, ends[true][0]], ends[true][0] == 0 and ends[true][2] == 0)
		check.call("%s pole comes back off it" % who, ends[true][1] >= 24)
		check.call("%s blows that meet no shield are drawn as ever" % who, ends[false][1] == 0)
		check.call("%s blows last as long either way" % who, ends[true][3] == ends[false][3])
	cam.free()


## Wood, metal and stone are not the same thing to strike.
static func _what_it_is_made_of(host: Node, check: Callable) -> void:
	var cam := Camera3D.new()
	host.add_child(cam)
	var got := {}
	for kind: String in ["tree", "lantern", "pillar"]:
		var sim := ArtsSim.new(5)
		sim.foes.clear()
		var land := sim.terrain as ValeTerrain
		for o: Dictionary in land.rounds:
			var there: Vector3 = land.grounded(o["pos"] + Vector3(0, 0, 1.7))
			if o["kind"] != kind or absf(there.y - (o["pos"] as Vector3).y) > 0.3 or not land.fits(there, 0.5, 0.3) or not land.fits(there + Vector3(1.5, 0, 1.0), 1.0, 0.3) or not land.fits(there + Vector3(-1.5, 0, 1.0), 1.0, 0.3):
				continue
			sim.pos = there
			sim.prev = there
			sim.facing = Vector3.FORWARD
			var view := ArtsView.new("reeve")
			host.add_child(view)
			view.setup(sim)
			for i: int in 24:
				sim.step(Vector2.ZERO, [{"do": "light"}] if i == 4 else [])
				sim.events.clear()
				view.draw(1.0 / 60.0, 1.0, cam)
				if not view.rung.is_empty() and not got.has(kind):
					var bits := view.stage.spray.bits
					got[kind] = [view.rung[0]["of"], view.rung.size(), (bits[ImpactSpray.SPARK] as Array).size(), (bits[ImpactSpray.CHIP] as Array).size(), ((view.rung[0]["pos"] as Vector3) - o["pos"]).slide(Vector3.UP).length()]
			got[kind] = got.get(kind, []) + [view.rung.size()]
			view.free()
			break
	check.call("a tree is wood, a lantern metal, a pillar stone: %s" % got, got["tree"][0] == "wood" and got["lantern"][0] == "metal" and got["pillar"][0] == "stone")
	check.call("they are met where they stand", got.values().all(func(g: Array) -> bool: return g[4] < 0.75))
	check.call("and once in a blow", got.values().all(func(g: Array) -> bool: return g[-1] == 1))
	check.call("wood splinters and hardly sparks, metal only sparks", got["tree"][3] > got["tree"][2] and got["lantern"][3] == 0 and got["lantern"][2] > got["pillar"][2])
	var flesh := ImpactProfile.of(HitImpact.LIGHT, false)
	var iron := flesh.against(Matter.worn("warden"))
	check.call("iron on a body throws more sparks and less blood than bone", iron.n("sparks.many") > flesh.n("sparks.many") and iron.n("drops.many") < flesh.n("drops.many") and iron.on == "iron")
	check.call("and does not hold the world any longer", iron.whole("stop") == flesh.whole("stop"))
	cam.free()
