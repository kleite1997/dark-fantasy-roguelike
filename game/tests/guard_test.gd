class_name GuardTest
extends RefCounted
## The man's defence: what a held shaft stops and what it costs, when a parry counts, what each kind of blow does to it, and that
## nothing of it can be left hanging, whoever interrupts it.

const FOES: Array[String] = ["husk", "cur", "bearer", "warden", "sexton"]


static func run(_host: Node, check: Callable) -> void:
	_named(check)
	_window(check)
	_holds(check)
	_kinds(check)
	_breaks(check)
	_many(check)
	_answers(check)
	_walls(check)
	_let_go(check)
	_drums(check)
	_audited(check)


static func _him(walls: Array = []) -> ArtsSim:
	return WallTest._yard(false, walls, [], ArtsSim.new(5)) as ArtsSim


## One of them on its last tick before it strikes with its blow number `which`, near enough to reach him.
static func _coming(sim: ArtsSim, kind: String, which: int, aside: float = 0.0, away: float = 0.0) -> ValeSim.Dead:
	var f := ReeveTest._foe(sim, away if away != 0.0 else 1.6 + sim.rules["foes"][kind]["radius"], aside, kind)
	f.max_hp = 5000.0
	f.hp = 5000.0
	var to := sim.pos - f.pos
	f.face = Vector2(to.x, to.z).normalized()
	f.blow = sim.rules["foes"][kind]["blows"][which]
	sim._to(f, "windup")
	f.windup = 30
	f.windup_len = 30
	return f


## `press`: ticks before the blow lands that the button goes down (negative: never). Says what happened, and when it landed.
static func _met(sim: ArtsSim, press: int, ticks: int = 60, let_go: int = 999) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: int in ticks:
		var cmds: Array = []
		if press >= 0 and t == 30 - press:
			cmds.append({"do": "guard"})
		if t == 30 - press + let_go:
			cmds.append({"do": "unguard"})
		sim.step(Vector2.ZERO, cmds)
		for e: Dictionary in sim.events:
			e["t"] = t
		out.append_array(sim.events)
		sim.events.clear()
	return out


static func _has(events: Array[Dictionary], what: String) -> bool:
	return events.any(func(e: Dictionary) -> bool: return e["e"] == what)


static func _named(check: Callable) -> void:
	var sim := _him()
	var spec := sim.guard.spec
	var known := true
	for kind: String in FOES:
		for b: Dictionary in sim.rules["foes"][kind]["blows"]:
			known = known and (spec["categories"] as Dictionary).has(b.get("category", ""))
			known = known and (b.has("slam") == (b.get("category", "") == "area"))
	check.call("every blow of every foe says what a guard is worth against it", known)
	var ms := sim.guard.n("window") * 1000.0 / 60.0
	check.call("the parry lasts between 120 and 180 ms (%d)" % ms, ms >= 120.0 and ms <= 180.0)
	var lands := _met(_struck_at(), -1).filter(func(e: Dictionary) -> bool: return e["e"] == "hurt")
	check.call("the tests know when the blow lands", lands.size() == 1 and int(lands[0]["t"]) == 30)


static func _struck_at() -> ArtsSim:
	var sim := _him()
	_coming(sim, "husk", 0)
	return sim


static func _window(check: Callable) -> void:
	var good: Array[int] = []
	var held: Array[int] = []
	for press: int in 24:
		var sim := _struck_at()
		var events := _met(sim, press)
		if _has(events, "parried"):
			good.append(press)
		elif _has(events, "guarded"):
			held.append(press)
	check.call("a parry counts from the tick of the blow back to the end of its window and nowhere else %s" % [good], good == range(0, 10))
	check.call("pressed sooner it is a plain block %s" % [held], held == range(10, 24))
	var late := _struck_at()
	var after := _met(late, -1, 32)
	late.step(Vector2.ZERO, [{"do": "guard"}])
	check.call("pressed after the blow it is a wound", _has(after, "hurt") and not _has(after, "parried") and late.hp < late.max_hp)
	var tapped := _met(_struck_at(), 7, 60, 2)
	check.call("a tap is enough for a parry", _has(tapped, "parried"))
	check.call("and a tap long before it is nothing", _has(_met(_struck_at(), 20, 60, 2), "hurt"))


static func _holds(check: Callable) -> void:
	var a := _struck_at()
	_met(a, 20, 33)
	var b := _struck_at()
	_met(b, 5, 33)
	check.call("a block takes no life and costs breath by the force of the blow", a.hp == a.max_hp and a.stamina < a.max_stamina() - 10.0)
	check.call("a parry costs less breath than a block (%.0f, %.0f)" % [b.max_stamina() - b.stamina, a.max_stamina() - a.stamina], b.stamina > a.stamina + 5.0)
	var c := _him()
	_coming(c, "warden", 0)
	var hard := _met(c, 20, 34)
	check.call("a harder blow costs more and holds him longer", _has(hard, "guarded") and c.stamina < a.stamina and c.action_len > a.action_len)
	var e: Dictionary = hard.filter(func(x: Dictionary) -> bool: return x["e"] == "guarded")[0]
	check.call("it says where, which way, whose and how hard", e.has_all(["pos", "dir", "id", "kind", "force", "category"]) and (e["dir"] as Vector3).is_normalized())
	var d := _him()
	_coming(d, "husk", 0, 0.0, -1.9)   # behind him; he is locked on one in front
	d.lock = ReeveTest._foe(d, 5.0)
	check.call("it does not cover his back", _has(_met(d, 20), "hurt"))
	var w := WallTest._yard(true, [], [], ArtsSim.new(5)) as ArtsSim
	_coming(w, "husk", 0)
	check.call("the wolf has no guard", _has(_met(w, 5), "hurt"))


static func _kinds(check: Callable) -> void:
	var said := {}
	for which: Array in [["husk", 0], ["husk", 1], ["bearer", 0], ["sexton", 2]]:
		for press: int in [5, 20]:
			var sim := _him()
			var f := _coming(sim, which[0], which[1])
			var events := _met(sim, press, 34)
			said["%s %d" % [f.blow["category"], press]] = [_has(events, "parried"), f.state == "parried", _has(events, "guarded"), sim.hp < sim.max_hp]
	check.call("parryable: turned aside and open, or held", said["parryable 5"] == [true, true, false, false] and said["parryable 20"] == [false, false, true, false])
	check.call("blockable: held, never thrown open", said["blockable 5"] == [true, false, false, false] and said["blockable 20"] == [false, false, true, false])
	check.call("crushing: some of it gets through a block", said["crushing 5"] == [true, false, false, false] and said["crushing 20"] == [false, false, true, true])
	check.call("evade: a guard is nothing to it %s" % [said["evade 5"]], said["evade 5"][3] and said["evade 20"][3] and not said["evade 5"][0])
	var grabbed := _him()
	var g := _coming(grabbed, "husk", 0)
	g.blow = (g.blow as Dictionary).merged({"category": "grab"}, true)
	check.call("grab: it goes through a guard", _has(_met(grabbed, 20), "hurt"))
	var ground := _him()
	var s := _coming(ground, "bearer", 1)
	ground._begin(s, s.blow)
	s.windup = 30
	ground.zones[-1]["len"] = 30
	ground.zones[-1]["pos"] = ground.pos
	check.call("area: nor does the ground care", _has(_met(ground, 5), "hurt"))


static func _breaks(check: Callable) -> void:
	var sim := _him()
	sim.stamina = 10.0
	sim.stamina_rest = 99
	_coming(sim, "warden", 0)
	var events := _met(sim, 20, 34)
	check.call("without breath the guard is beaten down, and hurts less than no guard", _has(events, "guard_broken") and sim.action == Guard.REEL and sim.hp < sim.max_hp and sim.hp > sim.max_hp - 24.0)
	sim.step(Vector2.ZERO, [{"do": "light"}])
	sim.step(Vector2.ZERO, [{"do": "dash"}])
	check.call("he can do nothing while he reels", sim.action == Guard.REEL and sim.dash_t == 0)
	for i: int in 70:
		sim.step(Vector2.ZERO, [])
	check.call("and then he can", sim.action == "" and sim.stamina > 15.0)
	var tired := _him()
	tired.stamina = 1.0
	_coming(tired, "husk", 0)
	check.call("a parry does not need breath", _has(_met(tired, 4), "parried"))


static func _many(check: Callable) -> void:
	var lost := {}
	for n: int in [1, 3, 5, 10]:
		for press: int in [-1, 5, 20]:
			var sim := _him()
			for i: int in n:
				_coming(sim, "husk", 0, lerpf(-0.9, 0.9, float(i) / maxf(1.0, n - 1)) if n > 1 else 0.0)
			var events := _met(sim, press, 44)
			lost[[n, press]] = [sim.max_hp - sim.hp, _has(events, "guard_broken"), events.filter(func(e: Dictionary) -> bool: return e["e"] in ["parried", "guarded"]).size(), sim.max_stamina() - sim.stamina]
	for n: int in [1, 3, 5]:
		check.call("%d at once, all in front: a parry or a block lets none through" % n, lost[[n, 5]][0] == 0.0 and lost[[n, 20]][0] == 0.0)
	check.call("a block pays for each blow it takes, so standing in a crowd behind it does not last (%.0f, %.0f, %.0f, %.0f)" % [lost[[1, 20]][3], lost[[3, 20]][3], lost[[5, 20]][3], lost[[10, 20]][3]], lost[[3, 20]][3] > lost[[1, 20]][3] * 2.0 and lost[[5, 20]][3] > lost[[1, 20]][3] * 2.0)
	check.call("ten at once are no worse parried than taken (%s)" % [lost[[10, 5]]], lost[[10, 5]][0] <= lost[[10, -1]][0])


static func _answers(check: Callable) -> void:
	var sim := _him()
	var f := _coming(sim, "husk", 0)
	_met(sim, 5, 33)
	var had := f.hp
	var after := ArtsTest._go(sim, 40, {0: "light"})
	check.call("after a parry a light blow is the points, into who struck", _has(after, "riposte") and f.hp < had - 50.0)
	var b := _him()
	var g := _coming(b, "husk", 0)
	_met(b, 20, 33)
	var was := g.pos
	var shoved := ArtsTest._go(b, 40, {0: "light"})
	check.call("after a block it is the butt, and it sends them off (%.1f m)" % was.distance_to(g.pos), _has(shoved, "shove") and was.distance_to(g.pos) > 0.8)
	var c := _him()
	_coming(c, "husk", 0)
	_met(c, 5, 33)
	ArtsTest._go(c, 60)
	check.call("the opening does not wait for ever", not _has(ArtsTest._go(c, 40, {0: "light"}), "riposte"))
	var two := _him()
	var first := _coming(two, "husk", 0)
	var other := _coming(two, "husk", 0, 0.9)
	other.wait = 400
	two._to(other, "hunt")
	_met(two, 5, 33)
	var kept := other.hp
	ArtsTest._go(two, 40, {0: "light"})
	check.call("the points go through one of them, the one he answers", first.hp < first.max_hp and other.hp == kept)


static func _walls(check: Callable) -> void:
	var sound := true
	var tried := true
	for back: Array in [[[0.0, 0.7, 4.0, 0.3, 4.0]], [[0.0, 0.62, 4.0, 0.1, 4.0]], [[0.0, 0.7, 4.0, 0.3, 4.0], [0.8, 0.0, 0.3, 4.0, 4.0]], [[-0.8, 0.0, 0.3, 4.0, 4.0], [0.8, 0.0, 0.3, 4.0, 4.0]]]:
		for press: int in [5, 20]:
			for kind: String in ["husk", "warden"]:
				var sim := _him(back)
				_coming(sim, kind, 0)
				var from := sim.pos
				var met := _met(sim, press, 60)
				tried = tried and (_has(met, "parried") or _has(met, "guarded"))
				ArtsTest._go(sim, 40, {0: "light"})
				sound = sound and sim.pos.distance_to(from) < 3.0 and sim.vale().clear(from, sim.pos, 1.0)
	check.call("driven against stone he stays on his side of it", sound and tried)


static func _let_go(check: Callable) -> void:
	var sim := _struck_at()
	sim.step(Vector2.ZERO, [{"do": "guard"}])
	sim.become(true)
	for i: int in 40:
		sim.step(Vector2.ZERO, [])
	check.call("turned into the wolf with his guard up, there is no guard", not sim.guard.covers(sim))
	var dies := _him()
	dies.stamina = 1.0
	dies.hp = 1.0
	_coming(dies, "warden", 0)
	_met(dies, 20)
	check.call("killed through his guard he is dead and not reeling", dies.phase == "dead" and dies.action != Guard.REEL)
	for i: int in 400:
		dies.step(Vector2.ZERO, [])
	check.call("and wakes with his hands free", dies.phase == "run" and not dies.guard.held and dies.guard.opening == 0)
	var swings := _him()
	swings.step(Vector2.ZERO, [{"do": "heavy"}])
	for i: int in 4:
		swings.step(Vector2.ZERO, [])
	swings.step(Vector2.ZERO, [{"do": "guard"}])
	swings.step(Vector2.ZERO, [])
	check.call("a blow that has hardly begun gives way to the guard", swings.action == "" and swings.guard.covers(swings))
	var falls := _him()
	falls.step(Vector2.ZERO, [{"do": "heavy"}])
	for i: int in 18:
		falls.step(Vector2.ZERO, [])
	falls.step(Vector2.ZERO, [{"do": "guard"}])
	falls.step(Vector2.ZERO, [])
	check.call("one that is on its way does not", falls.action == "heavy_attack" and not falls.guard.covers(falls))
	var rolls := _struck_at()
	_met(rolls, 20, 29)
	rolls.step(Vector2.ZERO, [{"do": "dash"}])
	var events := ArtsTest._go(rolls, 6)
	check.call("the perfect dodge is what it was, guard held or not", _has(events, "perfect") and not _has(events, "guarded"))


## What the audit of 2026-12-28 found.
static func _audited(check: Callable) -> void:
	for what: String in ["light", "heavy"]:
		var sim := _him()
		var f := ReeveTest._foe(sim, 2.0)
		f.max_hp = 5000.0
		f.hp = 5000.0
		sim.step(Vector2.ZERO, [{"do": "guard"}])
		for i: int in 15:
			sim.step(Vector2.ZERO, [])
		ArtsTest._go(sim, 90, {0: what})
		check.call("a %s blow from behind a guard he holds is struck, and the guard is there after it" % what, f.hp < 5000.0 and sim.guard.covers(sim))
	var breath := ArtsSim.new(5, ["last_breath"] as Array[String])
	WallTest._yard(false, [], [], breath)
	breath.hp = 1.0
	breath.stamina = 1.0
	breath.stamina_rest = 99
	_coming(breath, "warden", 0)
	check.call("his last breath is as long behind a guard", _has(_met(breath, 20, 34), "breath") and breath.iframes > 100)
	var two := _him()
	two.stamina = 1.0
	two.stamina_rest = 99
	_coming(two, "warden", 0, -0.4)
	_coming(two, "warden", 0, 0.4)
	_met(two, 20, 40)
	check.call("two at once through a broken guard are not worse than none (%.0f)" % (two.max_hp - two.hp), two.max_hp - two.hp <= 24.0)
	var best := 0.0
	for every: int in range(12, 60, 4):
		var hits := 0
		for off: int in range(0, every, 4):
			var sim := _him()
			_coming(sim, "husk", 0)
			sim.guard.since = every - off - 1   # he has been at it for a while
			for t: int in 32:
				sim.step(Vector2.ZERO, [{"do": "guard"}] if t % every == off % every else [{"do": "unguard"}] if t % every == (off + every / 2) % every else [])
			hits += 1 if sim.guard.parries > 0 else 0
		best = maxf(best, float(hits) / ceili(every / 4.0))
	check.call("pressing to any beat parries at most a third (%.2f)" % best, best <= 0.34)


static func _drums(check: Callable) -> void:
	var sim := _struck_at()
	var out: Array[Dictionary] = []
	for t: int in 40:
		sim.step(Vector2.ZERO, [{"do": "guard" if t % 4 == 0 else "unguard"}] if t % 2 == 0 else [])
		out.append_array(sim.events)
		sim.events.clear()
	check.call("drumming on the button parries nothing", not _has(out, "parried"))
	var a := _struck_at()
	var b := _struck_at()
	_met(a, 6)
	_met(b, 6)
	check.call("the same again comes out the same", a.state_string() == b.state_string())
