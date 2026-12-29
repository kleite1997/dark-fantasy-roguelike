class_name ComboTest
extends RefCounted
## ComboWays: what opens after a blow, a parry, a dodge and a change of body, and that nothing opens that should not.

const MAN: Array[StringName] = [&"headsmans_reap", &"guard_piercer", &"iron_verdict"]
const WOLF: Array[StringName] = [&"abyssal_fury", &"beast_charge", &"earthbreaker"]


static func run(check: Callable) -> void:
	_data(check)
	_after_blows(check)
	_after_defence(check)
	_after_dodge(check)
	_words(check)
	_limits(check)
	_iron(check)
	_helps(check)
	_goes_round(check)


static func _sim(beast: bool) -> ArtsSim:
	var sim := ArtsTest._with(&"abyssal_fury" if beast else &"headsmans_reap")
	for i: int in 3:
		sim.kit.wear((WOLF if beast else MAN)[i], beast, i)
	return sim


## Presses `first` at tick 0 and `then` on tick `at`; the tick on which an art began and the one it came in at, or empty.
static func _press(sim: ArtsSim, first: String, then: String, at: int, ticks: int = 60, stick: Vector2 = Vector2.ZERO) -> Dictionary:
	for t: int in ticks:
		var asked: Array = [{"do": first}] if t == 0 and first != "" else [{"do": then}] if t == at else []
		sim.step(stick if t >= at else Vector2.ZERO, asked)
		for e: Dictionary in sim.events:
			if e["e"] == "art":
				var came := sim.doing.tick
				sim.events.clear()
				return {"id": e["id"], "at": t, "enters": came, "link": e["link"]}
		sim.events.clear()
	return {}


static func _data(check: Callable) -> void:
	var faults := ComboWays.new().faults(ArtBook.open())
	check.call("combos: every line of the data is sound %s" % str(faults), faults.is_empty())
	var bad: Array[Dictionary] = [{"after": "sneeze", "first": 4, "last": 2, "button": "art", "to": "worn", "enters": 40}]
	check.call("combos: a wrong line is found out", ComboWays.new(bad).faults(ArtBook.open()).size() >= 3)


static func _after_blows(check: Callable) -> void:
	for beast: bool in [false, true]:
		var who := "the wolf" if beast else "the man"
		var sim := _sim(beast)
		ArtsTest._dummy(sim, 1.6)
		var met := _press(sim, "light", "art1", 4)
		sim = _sim(beast)
		var air := _press(sim, "light", "art1", 4)
		check.call("combos: %s goes on into an art sooner from a blow that met someone (%s, %s)" % [who, met, air], not met.is_empty() and not air.is_empty() and met["at"] < air["at"] and met["enters"] > air["enters"])
		check.call("combos: %s still needs the blow to land first" % who, met.get("at", 0) > 7)
		check.call("combos: %s begins a chain with it" % who, met.get("link", 0) == 1)


static func _after_defence(check: Callable) -> void:
	var sim := _sim(false)
	sim._start(Guard.PARRY, 26, 7)
	var got := _press(sim, "", "art3", 1)
	check.call("combos: from a parry the Verdict only has to fall (%s)" % got, got.get("id") == &"iron_verdict" and got["enters"] > 10 and got["at"] >= 6)
	sim = _sim(false)
	sim._start(Guard.REEL, 64, 0)
	check.call("combos: nothing comes out of a broken guard", _press(sim, "", "art1", 1, 40).is_empty())


static func _after_dodge(check: Callable) -> void:
	var sim := _sim(false)
	var plain := _press(sim, "dash", "art2", 8)
	sim = _sim(false)
	sim.slipped_ago = 0
	sim._slips = sim.perfects
	var slip := _press(sim, "", "art2", 1)
	check.call("combos: a dodge at the last moment buys time, a common one none (%s, %s)" % [slip, plain], slip.get("enters", 0) > plain.get("enters", 99))
	sim = _sim(true)
	var charge := _press(sim, "dash", "art2", 8)
	check.call("combos: the wolf's leap runs on into the charge (%s)" % charge, charge.get("id") == &"beast_charge" and charge["enters"] > 4)


## Directions, needs, forms and what is over: tried with lines of our own, so that the words hold before the game uses them.
static func _words(check: Callable) -> void:
	var one: Dictionary = {"after": "attack1", "first": 9, "last": 24, "button": "heavy", "to": "guard_piercer", "enters": 0}
	for stick: Array in [["ahead", Vector2(0, 1)], ["back", Vector2(0, -1)], ["side", Vector2(1, 0)], ["still", Vector2.ZERO]]:
		var opens: Array[String] = []
		for word: String in ["ahead", "back", "side", "still", "any"]:
			var sim := _sim(false)
			var lines: Array[Dictionary] = [one.merged({"stick": word})]
			sim.ways = ComboWays.new(lines)
			if not _press(sim, "light", "heavy", 8, 13, stick[1]).is_empty():
				opens.append(word)
		check.call("combos: a stick held %s opens what asks for it and nothing else %s" % [stick[0], opens], opens.size() == 2 and opens[0] == stick[0] and opens[1] == "any")
	var sim := _sim(false)
	var needy: Array[Dictionary] = [one.merged({"needs": "beast_charge"})]
	sim.ways = ComboWays.new(needy)
	sim.kit.unlearn()
	check.call("combos: a way that must be learnt is shut until it is", _press(sim, "light", "heavy", 8, 13).is_empty())
	sim = _sim(false)
	var turned: Array[Dictionary] = [{"after": "change", "form": "wolf", "first": 0, "last": 30, "button": "light", "to": "abyssal_fury", "enters": 2}]
	sim.ways = ComboWays.new(turned)
	sim.set_hour("night")
	sim.become(true)
	var got := _press(sim, "", "light", 2, 10)
	check.call("combos: a new body can go straight into an art (%s)" % got, got.get("id") == &"abyssal_fury")
	sim = _sim(false)
	sim.ways = ComboWays.new(turned)
	sim.set_hour("night")
	sim.become(true)
	check.call("combos: but not for ever", _press(sim, "", "light", 40, 50).is_empty())


static func _limits(check: Callable) -> void:
	var sim := _sim(false)
	ArtsTest._dummy(sim, 1.6)
	sim.blunt[&"headsmans_reap"] = Vector2i(3, 600)
	check.call("combos: a blunt art stays blunt", _press(sim, "light", "art1", 4, 30).is_empty())
	sim = _sim(false)
	ArtsTest._dummy(sim, 1.6)
	sim.stamina = 1.0
	check.call("combos: without breath nothing follows", _press(sim, "light", "art1", 4, 22).is_empty())
	sim = _sim(false)
	var f := ArtsTest._dummy(sim, 1.6)
	var hits := 0
	for t: int in 90:
		sim.stamina = 100.0
		sim.step(Vector2.ZERO, [{"do": "light"}] if t == 0 else [{"do": "art1"}] if t == 6 else [])
		hits += ArtsTest._named(sim.events, "hit").size()
		sim.events.clear()
	check.call("combos: a blow and the art after it strike once each (%d)" % hits, hits == 2 and not f.dead)
	sim = _sim(false)
	var seen := {}
	for t: int in 2600:   # hammering every button: he must always come free, and stay in a state that exists
		sim.stamina = 100.0
		if t % 200 == 0:
			sim.blunt.clear()
		sim.step(Vector2(sin(t * 0.1), cos(t * 0.07)), [{"do": ["light", "art1", "heavy", "art3", "dash", "art2", "guard", "unguard", "jump"][(t / 17) % 9]}] if t % 17 == 0 and t < 2400 else [])
		seen[ComboWays.doing(sim)] = true
		sim.events.clear()
	check.call("combos: hammering every button leaves him free in the end (%s)" % ", ".join(seen.keys()), sim.action == "" and not sim.doing.busy() and seen.size() >= 6)


## The iron's own reach (IronMap).
static func _iron(check: Callable) -> void:
	var map := IronMap.new({"swing": range(24).map(func(i: int) -> float: return 2.0 if absi(i - 12) <= 3 else 0.0)})
	check.call("iron: it reaches where it swings and nowhere else", map.reach("swing", 0.0, 8.0) > 1.99 and map.reach("swing", 180.0, 8.0) < 0.5 and map.reach("swing", -170.0, 8.0) < 0.5)
	check.call("iron: a blow nobody measured is left alone", is_inf(map.reach("nothing", 0.0, 8.0)))
	for away: float in [2.4, 4.0]:
		for honest: bool in [false, true]:
			var sim := _sim(false)
			sim.true_iron = honest
			ArtsTest._dummy(sim, away + 0.45)
			var hit := not ArtsTest._named(ArtsTest._go(sim, 20, {0: "light"}), "hit").is_empty()
			check.call("iron: someone %.1f m off is %s when a blow counts %s" % [away, "hit" if hit else "not hit", "only its iron" if honest else "as it always has"], hit == (away < 3.0 or not honest))


## Help with the aim and with the step: a little, and only for who is nearly there already (Keanu, 2026-12-28).
static func _helps(check: Callable) -> void:
	for beast: bool in [false, true]:
		var who := "wolf" if beast else "man"
		var turns: Array = []
		for off: float in [15.0, 30.0, 50.0, 100.0]:
			for button: String in ["light", "heavy", "art1"]:
				var sim := _sim(beast)
				var face := sim.facing
				var f := ArtsTest._dummy(sim, 2.0)
				f.pos = sim.pos + sim.facing.rotated(Vector3.UP, deg_to_rad(off)) * 2.2
				ArtsTest._go(sim, 1)
				sim.facing = face
				var most := 0.0
				var seen := {0: button}
				for t: int in 40:
					ArtsTest._go(sim, 1, seen if t == 0 else {})
					if sim.action in ["attack", "heavy_attack", "art"]:
						most = maxf(most, rad_to_deg(face.angle_to(sim.action_face)))
				turns.append(snappedf(most, 0.1))
		check.call("aim: no blow of the %s turns him more than 20 degrees by itself %s" % [who, turns], turns.max() <= 20.5 and turns[0] > 10.0 and turns.slice(6).max() < 1.0)
	var went: Array[float] = []
	for away: float in [1.6, 3.1, 3.33, 3.4, 5.0]:
		var sim := _sim(false)
		var f := ArtsTest._dummy(sim, 1.0)
		f.pos = sim.pos + sim.facing * (away + f.radius)
		ArtsTest._go(sim, 1)
		var from := sim.pos
		for t: int in 20:
			f.pos = from + sim.facing * (away + f.radius)
			ArtsTest._go(sim, 1, {0: "light"} if t == 0 else {})
		went.append(snappedf(sim._flat(sim.pos, from), 0.001))
	check.call("step: as it always was for who is in reach or far too far, longer by need for who is just out of it, by 15 %% at most %s" % [went], went[4] <= went[1] + 0.001 and went[3] > went[1] and went[3] > went[2] and went[2] > went[1] and went[3] <= went[1] * 1.151)
	var ticks := {}
	var sim := _sim(false)
	var them: Array = [[1.4, -30.0], [1.5, 5.0], [1.4, 50.0], [1.2, 85.0]].map(func(a: Array) -> ValeSim.Dead:
		var f := ArtsTest._dummy(sim, 1.0)
		f.pos = sim.pos + sim.facing.rotated(Vector3.UP, deg_to_rad(a[1])) * (a[0] + 0.6)
		return f)
	for t: int in 60:
		ArtsTest._go(sim, 1, {0: "heavy"} if t == 0 else {})
		for i: int in 4:
			if them[i].hp < them[i].max_hp and not ticks.has(i):
				ticks[i] = sim.action_t
	check.call("heavy: each is struck when the iron comes past him %s" % [ticks], ticks.size() >= 3 and ticks.get(0, 99) <= ticks.get(1, 0) and ticks.get(2, 0) > ticks.get(0, 99))


## No blow carries him into the body of somebody: from close, from the right distance, from far, light ones and heavy ones.
static func _goes_round(check: Callable) -> void:
	for beast: bool in [false, true]:
		var worst := {}
		for kind: String in ["husk", "warden"]:
			for away: float in [1.0, 1.5, 2.2, 3.0]:
				for button: String in ["light", "heavy", "art1", "art2", "art3"]:
					var sim := _sim(beast)
					var f := ArtsTest._dummy(sim, away, 0.0, kind)
					f.pos = sim.pos + sim.facing * (away + f.radius)
					var stands := f.pos
					ArtsTest._go(sim, 1)
					for t: int in 90:
						ArtsTest._go(sim, 1, {0: button} if t in [0, 24, 48] and (button == "light" or t == 0) else {})
						var gap := sim._flat(f.pos, sim.pos) - f.radius
						if gap < float(worst.get(button, [INF])[0]):
							worst[button] = [snappedf(gap, 0.01), kind, away, t]
						f.pos = stands
						f.prev = stands
		check.call("aim: no blow of the %s carries him into anybody %s" % ["wolf" if beast else "man", worst], worst.values().all(func(w: Array) -> bool: return w[0] >= 0.40))
