class_name UltimateTest
extends RefCounted
## The three ultimates: what they ask for and when it is paid, that he can always get out, what breaks them, what they give, that every
## blow counts once, and that walls hold him and them. How they look is measured by pose_audit, anatomy_audit and blow_audit.

const MAN: Array[StringName] = [&"hunters_requiem", &"last_sin"]
const WOLF: Array[StringName] = [&"soul_devourer"]


static func run(check: Callable) -> void:
	_pays(check)
	_kit(check)
	_leaves(check)
	_breaks(check)
	_gives(check)
	_sin(check)
	_foes(check)
	_audited(check)
	_falls(check)
	for them: Array in [[MAN, &"headsmans_reap", "ultimates, the man"], [WOLF, &"bonebreaker", "ultimates, the wolf"]]:
		CalledTest._walls(check, them[0], them[1], them[2])
		CalledTest._crowds(check, them[0], them[1], them[2])
		CalledTest._broken_off(check, them[0], them[1], them[2])


static func _all() -> Array[StringName]:
	return MAN + WOLF


## Ready, with a full gauge and this ultimate in its place.
static func _ready_with(id: StringName, away: float = 1.8, kind: String = "husk", walls: Array = []) -> Array:
	var beast := id in WOLF
	var sim := ArtsTest._with(&"bonebreaker" if beast else &"headsmans_reap", walls)
	sim.set_hour("night" if beast else "day")
	sim.kit.wear(id, beast, 0)
	sim.gauge = 100.0
	return [sim, ArtsTest._dummy(sim, away, 0.0, kind)]


## As ArtsTest._go, but whoever stands there does not strike back nor walk off.
static func _calm(got: Array, ticks: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var stays: Vector3 = got[1].pos
	for t: int in ticks:
		(got[1] as ValeSim.Dead).wait = 100000
		got[1].pos = stays
		out.append_array(ArtsTest._go(got[0], 1, {0: "ultimate"} if t == 0 else {}))
	return out


static func _pays(check: Callable) -> void:
	for id: StringName in _all():
		var one := ArtBook.open().art(id)
		var first := one.blows[0].first
		var got := _ready_with(id)
		var began := ArtsTest._began(ArtsTest._go(got[0], 3, {0: "ultimate"}))
		check.call("%s begins on its button with a full gauge" % id, began == [String(id)] and got[0].gauge == 100.0)
		ArtsTest._go(got[0], first - 5)
		var before: float = got[0].gauge
		ArtsTest._go(got[0], 6)
		check.call("%s is paid for with its first blow, not before (%.0f, %.0f)" % [id, before, got[0].gauge], before == 100.0 and got[0].gauge == 0.0)
		ArtsTest._go(got[0], one.length)
		check.call("%s does not fill the next one, and leaves him free (%.0f)" % [id, got[0].gauge], got[0].gauge == 0.0 and got[0].action == "" and not got[0].doing.busy())
		var low := _ready_with(id)
		low[0].gauge = 99.0
		check.call("%s asks for all of it" % id, ArtsTest._began(ArtsTest._go(low[0], 30, {0: "ultimate"})).is_empty() and low[0].gauge == 99.0)
		var tired := _ready_with(id)
		tired[0].stamina = 0.0
		check.call("%s asks for no breath" % id, ArtsTest._began(ArtsTest._go(tired[0], 3, {0: "ultimate"})).size() == 1)
		var twice := _ready_with(id)
		check.call("%s pressed again and again is one" % id, ArtsTest._began(ArtsTest._go(twice[0], one.length, {0: "ultimate", 4: "ultimate", 30: "ultimate", 90: "ultimate", 150: "ultimate"})).size() == 1)


static func _kit(check: Callable) -> void:
	var kit := ArtKit.new()
	check.call("an ultimate cannot be learnt before what it grows from", kit.learn(&"hunters_requiem", 999) == 0)
	for id: StringName in _all() + ([&"offensive_metamorphosis"] as Array[StringName]):
		kit.grant(id)
	check.call("each body has its own place for one, and none on the three buttons", kit.crown["man"] in MAN and kit.crown["beast"] == &"soul_devourer" and _all().all(func(id: StringName) -> bool: return id not in kit.worn["man"] and id not in kit.worn["beast"]))
	check.call("the wolf cannot wear his", not kit.wear(&"hunters_requiem", true, 0) and kit.wear(&"last_sin", false, 0) and kit.crown["man"] == &"last_sin")
	var full := ArtKit.new()
	for one: Art in full.book.learnt():
		full.grant(one.id)
	full.wear(&"last_sin", false, 0)
	var again := ArtKit.new()
	again.recall(JSON.parse_string(JSON.stringify(full.keep())))
	check.call("it is kept with the rest", again.crown["man"] == &"last_sin" and again.crown["beast"] == &"soul_devourer")
	for wrong: Variant in [7, "x", {"man": 3, "beast": "headsmans_reap"}, null]:
		var d := full.keep()
		d["crown"] = wrong
		again.recall(d)
		check.call("a save with %s for it gives none" % str(wrong), again.crown["man"] == &"" and again.crown["beast"] == &"")


## Nothing holds the player: before it is paid for, in every breath, and after the last blow.
static func _leaves(check: Callable) -> void:
	for id: StringName in _all():
		var one := ArtBook.open().art(id)
		var longest := 0
		var since := one.feint
		var outs: Array[Vector2i] = [Vector2i(0, one.feint - 1)]
		outs.append_array(one.breaths)
		outs.append(Vector2i(one.dodges, one.length))
		for w: Vector2i in outs:
			longest = maxi(longest, w.x - since)
			since = w.y
			var got := _ready_with(id)
			ArtsTest._go(got[0], 1, {0: "ultimate"})
			ArtsTest._go(got[0], maxi(1, w.x + 1))
			var out := ArtsTest._go(got[0], 4, {0: "dash"})
			ArtsTest._go(got[0], 60)
			if ArtsTest._named(out, "dash").is_empty() or got[0].doing.busy():
				check.call("%s is left with a dodge at %d" % [id, w.x], false)
		check.call("%s never keeps him longer than a second without a way out (%d ticks)" % [id, longest], longest <= 60)
		var turned := _ready_with(id, 30.0)
		var breath := one.breaths[0]
		ArtsTest._go(turned[0], 1, {0: "ultimate"})
		ArtsTest._go(turned[0], breath.x - 1)
		var was: Vector3 = turned[0].action_face
		for t: int in breath.y - breath.x + 2:
			turned[0].step(Vector2(1, 0), [])
		check.call("%s looks again between two blows where he is going (%.0f degrees)" % [id, rad_to_deg(was.angle_to(turned[0].action_face))], was.angle_to(turned[0].action_face) > 0.35)


static func _breaks(check: Callable) -> void:
	for id: StringName in _all():
		var one := ArtBook.open().art(id)
		for when: Array in [["before", one.blows[0].first - 6], ["after", one.blows[1].first - 3]]:
			for hard: bool in [false, true]:
				var got := _ready_with(id)
				ArtsTest._go(got[0], 1, {0: "ultimate"})
				ArtsTest._go(got[0], when[1])
				got[0]._hurt(40.0 if hard else 12.0, got[1].pos, "test")
				var on: bool = got[0].action == "art"
				var gauge: float = got[0].gauge
				ArtsTest._go(got[0], 100)
				check.call("%s, a %s blow %s it is paid for: goes on %s, gauge %.0f" % [id, "great" if hard else "small", when[0], on, gauge], on != hard and gauge == (100.0 if when[0] == "before" else 0.0) and (not hard or not got[0].doing.busy()))


static func _gives(check: Callable) -> void:
	for grade: int in [1, 2]:
		var got := _ready_with(&"hunters_requiem")
		got[0].kit.known[&"hunters_requiem"] = grade
		got[0].blunt[&"headsmans_reap"] = Vector2i(9, 9000)
		_calm(got, 230)
		check.call("the Requiem's last blow sharpens his arts, with the second grade (%d)" % grade, got[0].blunt.has(&"headsmans_reap") == (grade == 1))
		var ate := _ready_with(&"soul_devourer")
		ate[0].kit.known[&"soul_devourer"] = grade
		ate[0].hp = 30.0
		_calm(ate, 230)
		check.call("the Devourer lives on what the jaws took, with the second grade (%.0f)" % ate[0].hp, (ate[0].hp > 60.0) == (grade == 2))
		var none := _ready_with(&"soul_devourer", 30.0)
		none[0].hp = 30.0
		ArtsTest._go(none[0], 230, {0: "ultimate"})
		check.call("and from nobody it takes nothing", none[0].hp <= 40.0)


static func _sin(check: Callable) -> void:
	var one := ArtBook.open().art(&"last_sin")
	var got := _ready_with(&"last_sin")
	ArtsTest._go(got[0], 1, {0: "ultimate"})
	ArtsTest._go(got[0], one.becomes - 3)
	var man: bool = not got[0].beast
	ArtsTest._go(got[0], 5)
	check.call("the Last Sin: he begins it and the wolf goes on", man and got[0].beast and got[0].action == "art")
	ArtsTest._go(got[0], one.length)
	check.call("the wolf stays, and the hour takes it back later", got[0].beast and got[0].borrowed > 0)
	ArtsTest._go(got[0], ArtsSim.BORROWS + 60)
	check.call("then he is himself again", not got[0].beast and not got[0].doing.busy())
	var low := _ready_with(&"last_sin", 1.8, "husk", [[0.62, 0.0, 0.1, 3.0, 4.0], [-0.62, 0.0, 0.1, 3.0, 4.0]])
	var said := ArtsTest._go(low[0], 20, {0: "ultimate"})
	check.call("where the wolf has no room it does not begin, and costs nothing", ArtsTest._began(said).is_empty() and low[0].gauge == 100.0 and ArtsTest._named(said, "cramped").size() == 1)


## One, a Warden, the Sexton: all of it lands on who stands there, each blow once, and it is worth a full gauge.
static func _foes(check: Callable) -> void:
	for id: StringName in _all():
		var said := {}
		for kind: String in ["husk", "warden", "sexton"]:
			var got := _ready_with(id, 2.2 if kind == "husk" else 2.8, kind)
			var had: float = got[1].hp
			var met := {}
			for e: Dictionary in ArtsTest._named(_calm(got, 270), "art_blow"):
				if e["hit"]:
					met[e["which"]] = int(met.get(e["which"], 0)) + 1
			said[kind] = [met.size(), int(had - got[1].hp), met.values().max()]
		check.call("%s: how many of its blows land, what they take, how often each %s" % [id, said], said.values().all(func(v: Array) -> bool: return v[0] >= 3 and v[2] == 1 and v[1] >= 200))


static func _audited(check: Callable) -> void:   # what the audit of 2026-12-29 found
	var late: Array[bool] = []
	for steps_in: int in [0, 46]:
		var sim := ArtsTest._with(&"headsmans_reap")
		var f := ArtsTest._dummy(sim, 1.7)
		var hp := f.hp
		var at := f.pos
		if steps_in > 0:
			f.pos += Vector3(30, 0, 30)
		for i: int in 60:
			if i == steps_in and i > 0:
				f.pos = at
			sim.step(Vector2.ZERO, [{"do": "heavy"}] if i == 1 else [])
			sim.events.clear()
		late.append(f.hp < hp)
	check.call("audit: the heavy blow meets who stands there, and not who steps in once the iron has gone by %s" % [late], late == [true, false])
	var walls: Array = [[-0.75, -4.6, 0.3, 3.0, 4.0], [0.75, -4.6, 0.3, 3.0, 4.0]]   # a passage that begins a little way on
	var seen: Array[String] = []
	for side: float in [1.0, -1.0]:
		var sim := ArtsTest._with(&"last_sin", walls.map(func(w: Array) -> Array: return [w[0], w[1] * side, w[2], w[3], w[4]]))
		sim._enter(sim.kit.book.art(&"last_sin"), 0)
		var became := false
		for i: int in 100:
			sim.step(Vector2.ZERO, [])
			if sim.beast and not became:
				became = true
				seen.append("room" if sim._fits_here(false) else "none")
	check.call("audit: the Last Sin does not walk him to where the wolf has no room %s" % [seen], seen.size() == 2 and "none" not in seen)
	var cut: Array[bool] = []
	for aside: float in [0.9, 2.0]:   # metres beside its way; the claws get to 1.35, the rules once took 1.7 for it
		var sim := ArtsTest._with(&"abyssal_fury")
		var f := ArtsTest._dummy(sim, 1.5)
		f.pos = sim.pos + sim.facing * 1.5 + sim.facing.cross(Vector3.UP) * aside
		var hp := f.hp
		ArtsTest._go(sim, 46, {1: "third"})
		cut.append(f.hp < hp)
	check.call("iron: the wheel cuts whom its claws pass, and nobody further off %s" % [cut], cut == [true, false])
	var big := ArtsTest._with(&"abyssal_fury")
	var stands := ArtsTest._dummy(big, 1.7, 0.0, "bearer")
	var at := stands.pos
	var nearest := 9.0
	for i: int in 60:
		stands.pos = at
		big.step(Vector2.ZERO, [{"do": "third"}] if i == 1 else [])
		nearest = minf(nearest, big._flat(at, big.pos))
	check.call("iron: the wheel turns against a heavy one, not inside him (%.2f m from his middle)" % nearest, nearest > stands.radius + 0.3)


## The last blow throws down who is light, brings who is heavy to his knees, and makes whoever only watched give ground.
static func _falls(check: Callable) -> void:
	for id: StringName in _all():
		var got := _ready_with(id, 1.7)
		var f: ValeSim.Dead = got[1]
		f.hp = 9999.0
		var sees := ArtsTest._dummy(got[0], -4.0)      # behind him, out of reach of everything
		got[0].minds.of(sees)
		var where: float = sees.pos.distance_to(got[0].pos)
		var last := ArtBook.open().art(id).blows[-1].first
		var back := 0
		var cowed := 0
		var broken := 0
		for t: int in last + 60:
			sees.wait = 100000
			f.wait = 100000
			if t < last - 30:      # the others blows push him about: here only the last one is asked
				f.pos = got[0].pos + got[0].facing * 1.7
			for e: Dictionary in ArtsTest._go(got[0], 1, {0: "ultimate"} if t == 0 else {}):
				if e["e"] == "felled" and e["back"] != Vector3.ZERO:
					back += 1
			cowed = maxi(cowed, sees.cowed)
			broken += int(t > last and f.state == "broken")
		check.call("%s: its last blow throws a husk on his back, once (%d)" % [id, back], back == 1)
		check.call("%s: and he stays there, however long he had been broken (%d ticks)" % [id, broken], broken >= 50)
		check.call("%s: who only watched gives ground (%.1f m, then %.1f m)" % [id, where, sees.pos.distance_to(got[0].pos)], cowed > 0)
		var big := _ready_with(id, 2.6, "warden")
		big[1].hp = 99999.0
		var told: Array[Dictionary] = _calm(big, last - 2)
		big[1].poise = 20.0       # tired by the fight before it, and on his feet
		big[1].state = "hunt"
		var stands: Vector3 = big[1].pos
		for t: int in 20:
			big[1].pos = stands
			told.append_array(ArtsTest._go(big[0], 1))
		var knees := told.filter(func(e: Dictionary) -> bool: return e["e"] == "felled")
		check.call("%s: a Warden is not thrown, he kneels (%d)" % [id, knees.size()], knees.size() >= 1 and knees.all(func(e: Dictionary) -> bool: return e["back"] == Vector3.ZERO))
