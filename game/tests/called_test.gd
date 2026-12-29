class_name CalledTest
extends RefCounted
## The arts no button holds, because the fight offers them (ComboWays), and the dance, whose steps he chooses: they open when they
## should and only then, go where they say, strike whom they should once, stay on this side of stone, and let go of him.

const NEW: Array[StringName] = [&"predators_step", &"predators_step_left", &"judgement", &"silent_execution", &"dance_of_blades", &"dance_thrust", &"dance_left", &"dance_right", &"dance_back", &"dance_end"]
const DANCE: Dictionary = {&"dance_thrust": Vector2(0, 1), &"dance_left": Vector2(-1, 0), &"dance_right": Vector2(1, 0), &"dance_back": Vector2(0, -1)}


static func run(check: Callable) -> void:
	_worn(check)
	_step(check)
	_judgement(check)
	_execution(check)
	_dance(check)
	_walls(check)
	_crowds(check)
	_broken_off(check)


## He has just parried a husk (or another) with everything learnt.
static func _parried(kind: String = "husk", walls: Array = []) -> Array:
	var sim := ArtsTest._with(&"headsmans_reap", walls)
	var f := GuardTest._coming(sim, kind, 0)
	GuardTest._met(sim, 5, 33)
	return [sim, f]


## Steps on with the stick held; the tick each art began, by its name.
static func _hold(sim: ArtsSim, ticks: int, cmds: Dictionary, stick: Vector2 = Vector2.ZERO) -> Dictionary:
	var out := {}
	for t: int in ticks:
		sim.step(stick, [{"do": cmds[t]}] if cmds.has(t) else [])
		for e: Dictionary in sim.events:
			if e["e"] == "art":
				out[e["id"]] = t
		sim.events.clear()
	return out


static func _worn(check: Callable) -> void:
	var kit := ArtKit.new()
	kit.learn(&"predators_step", 999)
	check.call("called: what the fight offers takes no button", kit.grade(&"predators_step") == 1 and kit.at(false, 0) == null and not kit.wear(&"predators_step", false, 0))
	var none := ArtsTest._with(&"headsmans_reap")
	none.kit.unlearn()
	GuardTest._coming(none, "husk", 0)
	GuardTest._met(none, 5, 33)
	check.call("called: who has learnt none of it dodges and strikes as before", _hold(none, 40, {2: "dash", 20: "heavy"}, Vector2(1, 0)).is_empty())


static func _step(check: Callable) -> void:
	for side: float in [1.0, -1.0]:
		var got := _parried()
		var sim: ArtsSim = got[0]
		var f: ValeSim.Dead = got[1]
		var from := sim._dir_to(f)
		var most := 0.0
		var seen := {}
		for t: int in 26:
			var was := sim.pos
			seen.merge(_hold(sim, 1, {0: "dash"} if t == 2 else {}, Vector2(side, 0)))
			most = maxf(most, sim._flat(was, sim.pos))
			if t == 21:
				var round := rad_to_deg(from.signed_angle_to(sim._dir_to(f), Vector3.UP)) * side
				check.call("called: Predator's Step takes him %.0f degrees round who he parried, and he looks at him" % round, round > 45.0 and sim.facing.angle_to(sim._dir_to(f)) < 0.3)
		check.call("called: on his own feet, never faster than a dodge (%.2f m in a tick)" % most, most <= 0.26 and seen.keys() == [&"predators_step" if side > 0.0 else &"predators_step_left"])
		check.call("called: he who was parried is still open to the answer", ArtsTest._go(sim, 20, {0: "light"}).any(func(e: Dictionary) -> bool: return e["e"] == "riposte"))
	var stays: Array[int] = []
	for grade: int in [1, 2]:
		var got := _parried()
		got[0].kit.known[&"predators_step"] = grade
		_hold(got[0], 14, {2: "dash"}, Vector2(1, 0))
		stays.append((got[1] as ValeSim.Dead).stays)
	check.call("called: only the second grade holds him open for longer %s" % [stays], stays[1] > stays[0])
	var plain := ArtsTest._with(&"headsmans_reap")
	ArtsTest._dummy(plain, 1.8)
	check.call("called: without a parry a dodge is a dodge", _hold(plain, 20, {2: "dash"}, Vector2(1, 0)).is_empty() and plain.pos.distance_to(WallTest.YARD) > 2.0)
	var back := _parried()
	check.call("called: and away from him it stays one after it", _hold(back[0], 20, {2: "dash"}, Vector2(0, -1)).is_empty())
	var bare := _parried()
	(bare[0] as ArtsSim)._command({"do": "guard"})
	_hold(bare[0], 8, {2: "dash"}, Vector2(1, 0))
	var had: float = bare[0].hp
	bare[0]._hurt(12.0, bare[1].pos, "test")
	check.call("called: nothing protects him on the way", bare[0].hp < had)


static func _judgement(check: Callable) -> void:
	var got := _parried()
	var sim: ArtsSim = got[0]
	var f: ValeSim.Dead = got[1]
	var other := ArtsTest._dummy(sim, 1.7, 1.5)
	var seen := _hold(sim, 34, {2: "heavy"})
	check.call("called: Judgement breaks a small one at once and draws little blood (%.0f)" % (f.max_hp - f.hp), seen.keys() == [&"judgement"] and f.state == "broken" and f.max_hp - f.hp < 60.0)
	check.call("called: and only him", is_equal_approx(other.hp, other.max_hp))
	seen = _hold(sim, 40, {0: "heavy"})
	check.call("called: who lies there can be finished straight out of it %s" % seen, seen.keys() == [&"silent_execution"] and f.max_hp - f.hp > 150.0)
	var big := _parried("warden")
	var held: float = (big[1] as ValeSim.Dead).poise
	_hold(big[0], 34, {2: "heavy"})
	check.call("called: a great one loses much of his footing and not all of it (%.0f of %.0f)" % [held - big[1].poise, held], big[1].state != "broken" and held - big[1].poise > 60.0)
	var slipped := ArtsTest._with(&"headsmans_reap")
	ArtsTest._dummy(slipped, 1.8)
	var opens: Array[bool] = []
	for grade: int in [1, 2]:
		slipped.kit.known[&"judgement"] = grade
		slipped.slipped_ago = 0
		slipped._slips = slipped.perfects
		opens.append(_hold(slipped, 6, {1: "heavy"}).has(&"judgement"))
		slipped.action = ""
		slipped.doing.stop()
		slipped.blunt.clear()
	check.call("called: a dodge at the last moment opens it from the second grade %s" % [opens], opens == [false, true])


static func _execution(check: Callable) -> void:
	var sim := ArtsTest._with(&"headsmans_reap")
	var f := ReeveTest._foe(sim, 1.9)
	sim._to(f, "broken")
	var near := ArtsTest._dummy(sim, 1.9, 0.9)
	check.call("called: Silent Execution finishes a broken husk", _hold(sim, 40, {1: "heavy"}).has(&"silent_execution") and f.dead)
	check.call("called: and touches nobody else", is_equal_approx(near.hp, near.max_hp))
	var up := ArtsTest._with(&"headsmans_reap")
	ArtsTest._dummy(up, 1.9)
	check.call("called: on someone who still stands heavy is what it was", _hold(up, 40, {1: "heavy"}).is_empty() and up.action == "heavy_attack")
	var far := ArtsTest._with(&"headsmans_reap")
	far._to(ArtsTest._dummy(far, 4.2), "broken")
	check.call("called: nor from far off", _hold(far, 40, {1: "heavy"}).is_empty())
	var stands: Array[bool] = []
	for grade: int in [1, 2]:
		var held := ArtsTest._with(&"headsmans_reap")
		held.kit.known[&"silent_execution"] = grade
		held._to(ArtsTest._dummy(held, 1.9), "broken")
		_hold(held, 19, {1: "heavy"})
		held._hurt(9.0, held.pos + Vector3(0, 0, 2), "test")
		stands.append(held.action == "art")
	check.call("called: from the second grade a small blow does not pull him off %s" % [stands], stands == [false, true])
	var boss := ArtsTest._with(&"headsmans_reap")
	var b := ReeveTest._foe(boss, 2.6, 0.0, "warden")
	boss._to(b, "broken")
	_hold(boss, 40, {1: "heavy"})
	check.call("called: a Warden feels it and does not die of it (%.0f of %.0f)" % [b.max_hp - b.hp, b.max_hp], b.hp < b.max_hp - 100.0 and b.hp > b.max_hp * 0.7)


static func _dance(check: Callable) -> void:
	for id: StringName in DANCE:
		var sim := ArtsTest._with(&"dance_of_blades")
		_hold(sim, 22, {1: "art1"})
		var from := sim.pos
		var face := sim.facing
		var seen := _hold(sim, 18, {0: "light"}, DANCE[id])
		var went := (sim.pos - from).slide(Vector3.UP)
		var right := face.cross(Vector3.UP)
		var way := Vector2(went.dot(right), went.dot(face))
		check.call("dance: the stick chooses %s, and he goes there (%.1f, %.1f)" % [id, way.x, way.y], seen.keys() == [id] and way.dot(DANCE[id]) > 0.5)
	var many: Array[int] = []
	for grade: int in [1, 2]:
		var sim := ArtsTest._with(&"dance_of_blades")
		sim.kit.known[&"dance_of_blades"] = grade
		var n := 0
		for t: int in range(1, 261):
			sim.stamina = 100.0
			n += _hold(sim, 1, {0: "art1"} if t == 1 else {0: "light"} if t % 4 == 0 else {}, Vector2(1, 0)).size()
		many.append(n)
	check.call("dance: three in one go, then five %s" % [many], many == [3, 5])
	var last := ArtsTest._with(&"dance_of_blades")
	last.kit.known[&"dance_of_blades"] = 1
	var ends := _hold(last, 190, {1: "art1", 24: "light", 46: "light", 70: "heavy", 100: "light", 112: "heavy"})
	check.call("dance: heavy ends it, whatever is left of it %s" % ends, ends.has(&"dance_end") and last.action == "" and not last.doing.busy())
	var costs: Array[float] = []
	for at: int in [20, 28]:
		var sim := ArtsTest._with(&"dance_of_blades")
		_hold(sim, at, {1: "art1"})
		sim.stamina = 60.0
		_hold(sim, 2, {0: "light"})
		costs.append(60.0 - sim.stamina)
	check.call("dance: a step in time costs no breath, a hasty one does %s" % [costs], costs[0] > 5.0 and costs[1] <= 0.01)
	var told := ArtsTest._with(&"dance_of_blades")
	check.call("dance: and when it is time can be seen and heard", ArtsTest._go(told, 40, {1: "art1"}).filter(func(e: Dictionary) -> bool: return e["e"] == "in_time").size() == 1)
	var tired := ArtsTest._with(&"dance_of_blades")
	_hold(tired, 22, {1: "art1"})
	tired.stamina = 0.0
	check.call("dance: without breath it is over", _hold(tired, 6, {0: "light"}).is_empty())
	var hit := ArtsTest._with(&"dance_of_blades")
	var f := ArtsTest._dummy(hit, 2.4)
	var blows := 0
	for t: int in 110:
		hit.step(Vector2.ZERO, [{"do": "art1"}] if t == 1 else [{"do": "light"}] if t in [24, 50] else [])
		blows += ArtsTest._named(hit.events, "hit").size()
		hit.events.clear()
		f.pos = f.pos.move_toward(hit.pos + hit.facing * 1.9, 0.1)
	check.call("dance: each step strikes once (%d)" % blows, blows == 3)


## Thin and thick stone, corners outside and in, a passage, a gap, a small room: he stays on his side, and nobody is struck through it.
static func _walls(check: Callable, them_all: Array[StringName] = NEW, wears: StringName = &"dance_of_blades", says: String = "called") -> void:
	var yards: Dictionary = {"a wall of 20 cm": [[0.0, -2.0, 5.0, 0.1, 4.0]], "a wall of 80 cm": [[0.0, -2.0, 5.0, 0.4, 4.0]], "an inner corner": [[0.0, -2.0, 5.0, 0.3, 4.0], [1.4, 0.0, 0.3, 5.0, 4.0]],
		"an outer corner": [[1.9, -2.2, 1.2, 1.2, 4.0]], "a passage": [[-0.95, -3.0, 0.3, 4.0, 4.0], [0.95, -3.0, 0.3, 4.0, 4.0]], "a small room": [[0.0, -1.6, 2.0, 0.3, 4.0], [0.0, 1.6, 2.0, 0.3, 4.0], [1.6, 0.0, 0.3, 2.0, 4.0], [-1.6, 0.0, 0.3, 2.0, 4.0]]}
	for yard: String in yards:
		var out: Array[String] = []
		for id: StringName in them_all:
			for turn: float in [0.0, 1.3, -1.3]:
				var sim := ArtsTest._with(wears, yards[yard])
				sim.facing = sim.facing.rotated(Vector3.UP, turn)
				sim.action_face = sim.facing
				sim._enter(sim.kit.book.art(id), 0)
				for t: int in (sim.doing.art.length if sim.doing.art.ultimate else 70):
					sim.step(Vector2.ZERO, [])
					sim.events.clear()
					if not sim.vale().fits(sim.pos, 0.3, 0.65):
						out.append(String(id))
						break
		check.call("%s: nobody ends up in %s %s" % [says, yard, out], out.is_empty())
	var through: Array[String] = []
	for id: StringName in them_all:
		if ArtBook.open().art(id).blows.is_empty():
			continue
		var sim := ArtsTest._with(wears, [[0.0, -1.1, 5.0, 0.1, 4.0]])
		var f := ArtsTest._dummy(sim, 1.75)
		sim._enter(sim.kit.book.art(id), 0)
		ArtsTest._go(sim, sim.doing.art.length if sim.doing.art.ultimate else 60)
		if f.hp < f.max_hp:
			through.append(String(id))
	check.call("%s: and nobody is struck through a wall %s" % [says, through], through.is_empty())


static func _crowds(check: Callable, them_all: Array[StringName] = NEW, wears: StringName = &"dance_of_blades", says: String = "called") -> void:
	for n: int in [1, 3, 5, 10]:
		var sound := true
		var said := ""
		for id: StringName in them_all:
			var one := ArtBook.open().art(id)
			var sim := ArtsTest._with(wears)
			var them: Array[ValeSim.Dead] = []
			for i: int in n:
				them.append(ArtsTest._dummy(sim, 1.7 + 0.25 * (i % 3), lerpf(-1.6, 1.6, float(i) / maxf(1.0, n - 1)) if n > 1 else 0.0))
			sim._enter(one, 0)
			var hits := {}
			for t: int in one.length + 10:
				sim.step(Vector2.ZERO, [])
				for e: Dictionary in ArtsTest._named(sim.events, "art_blow"):
					hits[e["which"]] = int(hits.get(e["which"], 0)) + int(e["n"])
				sim.events.clear()
			for i: int in one.blows.size():
				var most := one.blows[i].most
				if hits.get(i, 0) > (n if most == 0 else most):
					sound = false
					said += " %s:%d" % [id, hits[i]]
			sound = sound and sim.action == "" and not sim.doing.busy()
		check.call("%s: among %d each blow counts once for each, or for as many as it may%s" % [says, n, said], sound)


static func _broken_off(check: Callable, them_all: Array[StringName] = NEW, wears: StringName = &"dance_of_blades", says: String = "called") -> void:
	var sound := true
	for id: StringName in them_all:
		for at: int in [2, 9, 16, 24]:
			for how: String in ["hurt", "dead", "night"]:
				var sim := ArtsTest._with(wears)
				var f := ArtsTest._dummy(sim, 1.8)
				sim._enter(sim.kit.book.art(id), 0)
				ArtsTest._go(sim, at)
				match how:
					"hurt":
						sim._hurt(14.0, f.pos, "test")
					"dead":
						f.dead = true
					"night":
						sim.set_hour("day" if sim.beast else "night")
						sim.become(not sim.beast)
				ArtsTest._go(sim, maxi(150, ArtBook.open().art(id).length + 10))
				sound = sound and sim.phase == "run" and (sim.action == "" or how == "night") and not sim.doing.busy()
	check.call("%s: whatever breaks them off, he is free again" % says, sound)
