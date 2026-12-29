extends Node
## Whether what is counted is what is seen: every blow thrown at someone who stands at many distances and angles. For each hit, how far
## the drawn iron or claws are from him at their nearest while that blow swings past (ordinary
## blows count for all round him on one tick, the arts on the tick the iron gets there), and out to where each direction is really reached.
##   godot --headless --path game res://tests/blow_audit.tscn [-- --who=man,wolf --only=art1,light --turned=0,40 --tell]

const DOES: Array = [["light", 3, 62], ["heavy", 1, 50], ["third", 1, 40], ["riposte", 1, 30], ["shove", 1, 24], ["art1", 1, 50], ["art2", 1, 60], ["art3", 1, 70], ["requiem", 1, 200], ["devourer", 1, 170], ["sin", 1, 230]]
const CROWNS: Dictionary = {"requiem": &"hunters_requiem", "devourer": &"soul_devourer", "sin": &"last_sin"}   # only when asked for by name
const NEAR: Dictionary = {"light": 5, "heavy": 16, "third": 14}   # ticks before and after the one it counts on; the arts: 2
const SEEN: float = 0.15     # metres of air between the two that anybody would notice

var cam: Camera3D


func _ready() -> void:
	cam = Camera3D.new()
	add_child(cam)
	var who := Args.get_value("who").split(",", false)
	var only := Args.get_value("only").split(",", false)
	print("body  blow      hits  in the air  worst    furthest hit, touching | the worst")
	for beast: bool in [false, true]:
		if not who.is_empty() and ("wolf" if beast else "man") not in who:
			continue
		for one: Array in DOES:
			if beast and one[0] in ["riposte", "shove"] or CROWNS.has(one[0]) and beast != (one[0] == "devourer"):
				continue
			if only.is_empty() and not CROWNS.has(one[0]) or one[0] in only:
				_try(beast, one[0], one[1], one[2])
	get_tree().quit()


func _try(beast: bool, what: String, times: int, ticks: int) -> void:
	var hits := 0
	var airy := 0
	var worst := [-9.0, ""]
	var far := 0.0
	var true_far := 0.0
	var turns: Array = Array(Args.get_value("turned", "0,40,-40,75,-75,180").split_floats(","))
	for turned: float in turns:
		for i: int in 10:
			var away := 0.9 + 0.4 * i
			var got := _throw(beast, what, times, ticks, away, deg_to_rad(turned))
			for g: Array in got:
				hits += 1
				far = maxf(far, away)
				if g[0] <= SEEN:
					true_far = maxf(true_far, away)
				if g[0] > SEEN:
					airy += 1
					if Args.has("tell"):
						print("      %.1f m, %4.0f degrees: %.2f m, tick %d of %s" % [away, turned, g[0], g[1], g[2]])
				if g[0] > worst[0]:
					worst = [g[0], "%.1f m off, %.0f degrees, tick %d of %s" % [away, turned, g[1], g[2]]]
	print("%-5s %-6s %d  %4d  %4d  %6.2f m  %4.1f m  %4.1f m | %s" % ["wolf" if beast else "man", what, times, hits, airy, worst[0], far, true_far, worst[1]])


## Each hit: [metres of air, tick, move].
func _throw(beast: bool, what: String, times: int, ticks: int, away: float, turned: float) -> Array:
	var sim := ArtsTest._with(&"abyssal_fury" if beast else &"headsmans_reap")
	if beast:
		for i: int in 3:
			sim.kit.wear([&"abyssal_fury", &"beast_charge", &"earthbreaker"][i], true, i)
	else:
		for i: int in 3:
			sim.kit.wear([&"headsmans_reap", &"guard_piercer", &"iron_verdict"][i], false, i)
	sim.true_iron = not Args.has("as-before")
	var view := ArtsView.new("reeve")
	add_child(view)
	view.setup(sim)
	for rig: HeroRig in [view.man, view.hound]:
		rig.drapes.clear()
	for t: int in 16:
		view._ready_t = 90
		sim.foes.clear()
		ArtsTest._go(sim, 1)
		view.draw(1.0 / 60.0, 1.0, cam)
	var f := ArtsTest._dummy(sim, 1.0)
	f.pos = sim.pos + sim.facing.rotated(Vector3.UP, turned) * (away + 0.45)
	f.prev = f.pos
	var stands := f.pos
	var air: Array = []        # each tick: metres between him and the iron
	var struck: Array = []
	var pressed := 0
	if CROWNS.has(what):
		sim.kit.wear(CROWNS[what], beast, 0)
		sim.gauge = 100.0
	for t: int in ticks:
		f.pos = stands
		f.prev = stands
		f.hp = 9999.0
		sim.stamina = 100.0
		var asked := {}
		if pressed < times and t % 15 == 0:
			asked = {0: "ultimate" if CROWNS.has(what) else what}
			pressed += 1
		if what in ["riposte", "shove"]:
			asked = {}
			if t == 0:
				sim.guard.face = sim.facing
				sim.action_face = sim.facing
				sim._start(what, int(sim.guard.spec[what]["length"]), 0)
		var said := ArtsTest._go(sim, 1, asked)
		if not ArtsTest._named(said, "hit").is_empty():
			struck.append([air.size(), sim.action_t if sim.action != ArtsSim.ART else sim.doing.tick, view._move_now()])
		view.tell(said)
		view.draw(1.0 / 60.0, 1.0, cam)
		air.append(_air(view, f))
	view.free()
	var near: int = NEAR.get(what, 2)
	return struck.map(func(s: Array) -> Array: return [air.slice(maxi(0, s[0] - near), s[0] + near + 1).min(), s[1], s[2]])


func _air(view: ArtsView, f: ValeSim.Dead) -> float:
	var out := INF
	var low := f.pos + Vector3.UP * 0.1
	var high := f.pos + Vector3.UP * 1.8
	var rig := view.rig
	var lines: Array = []
	var pole: Transform3D = (rig._parts["sword"] as Node3D).global_transform
	if rig is HeroReeve or (rig as WolfReeve).armed > 0.6:
		var iron: Array = view._iron()
		lines.append([pole.origin, (iron[0] + iron[1]) * 0.5])
		lines.append([iron[0], iron[1]])
	if rig is WolfReeve:
		for s: String in ["_l", "_r"]:
			var hand: Transform3D = (rig._parts["fist" + s] as Node3D).global_transform
			lines.append([hand.origin, hand * Vector3(0, -0.34, 0.06)])
		lines.append([rig.head.origin, rig.head * Vector3(0, 0, 0.3)])
	for l: Array in lines:
		var two := Geometry3D.get_closest_points_between_segments(low, high, l[0], l[1])
		out = minf(out, two[0].distance_to(two[1]) - f.radius)
	return out
