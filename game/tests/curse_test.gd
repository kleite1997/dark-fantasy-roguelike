class_name CurseTest
extends RefCounted
## The third path, where one body begins what the other one ends: the change inside a blow and what it may cost, how long a
## borrowed body lasts, what each body keeps of the other, and the fragment that pays for a death with another one.

const MAN: Array[StringName] = [&"offensive_metamorphosis", &"echo_claw", &"taken_back_wolf"]
const WOLF: Array[StringName] = [&"metamorphosis_man", &"human_vestige", &"taken_back_man"]


static func run(check: Callable) -> void:
	_changes(check)
	_borrowed(check)
	_room(check)
	_memory(check)
	_echo(check)
	_vestige(check)
	_converges(check)
	_fragment(check)
	_audited(check)
	for them: Array in [[MAN, &"headsmans_reap", "curse, the man"], [WOLF, &"bonebreaker", "curse, the wolf"]]:
		CalledTest._walls(check, them[0], them[1], them[2])
		CalledTest._crowds(check, them[0], them[1], them[2])
		CalledTest._broken_off(check, them[0], them[1], them[2])


## A body with everything of the path at `grade`, at the hour that is its own, with someone in front of it.
static func _begun(beast: bool, grade: int = 1, away: float = 1.7, kind: String = "husk", walls: Array = []) -> Array:
	var sim := ArtsTest._with(&"bonebreaker" if beast else &"headsmans_reap", walls)
	for id: StringName in [&"offensive_metamorphosis", &"flesh_memory", &"echo_of_the_beast", &"human_vestige", &"convergence", &"last_fragment"]:
		sim.kit.known[id] = grade
	sim.set_hour("night" if beast else "day")
	return [sim, ArtsTest._dummy(sim, away, 0.0, kind)]


## Steps on; what happened, by name, with the tick it first did.
static func _tells(sim: ArtsSim, ticks: int, cmds: Dictionary = {}) -> Dictionary:
	var out := {}
	for i: int in ticks:
		for e: Dictionary in ArtsTest._go(sim, 1, {0: cmds[i]} if cmds.has(i) else {}):
			var what: String = String(e["id"]) if e["e"] == "art" else e["e"]
			if not out.has(what):
				out[what] = i
	return out


static func _changes(check: Callable) -> void:
	for beast: bool in [false, true]:
		var who := "wolf" if beast else "man"
		var into: String = "metamorphosis_man" if beast else "offensive_metamorphosis"
		var got := _begun(beast)
		var sim: ArtsSim = got[0]
		var seen := _tells(sim, 14, {1: "light"})
		var hp: float = got[1].hp
		seen = _tells(sim, 40, {1: "change"})
		check.call("curse: a blow of the %s that met someone goes on into the other body, which lands it" % who, seen.has(into) and seen.has("other_body") and sim.beast != beast and got[1].hp < hp)
		check.call("curse: the body is another one before the iron is there (ticks %s and %s)" % [seen.get("other_body"), seen.get("art_blow")], seen.get("other_body", 99) < seen.get("art_blow", 0))
		var air := _begun(beast, 1, 6.0)
		seen = _tells(air[0], 40, {1: "light", 14: "change"})
		check.call("curse: a blow of the %s that met nobody does not" % who, not seen.has(into) and air[0].beast == beast)
		var none: Array[bool] = []
		for grade: int in [1, 2]:
			var still := _begun(beast, grade)
			none.append(_tells(still[0], 20, {1: "change"}).has(into))
		check.call("curse: out of nothing only with the second grade %s" % [none], none == [false, true])
		var cost := _begun(beast, 2)
		var was: float = cost[0].stamina
		_tells(cost[0], 3, {1: "change"})
		check.call("curse: it costs the %s breath, once, and is blunt after it" % who, cost[0].stamina < was - 10.0 and cost[0].stamina > was - 20.0 and cost[0].blunt.has(&"offensive_metamorphosis"))
		var hurt := _begun(beast, 2)
		_tells(hurt[0], 8, {1: "change"})
		hurt[0]._hurt(20.0, hurt[1].pos, "test")
		_tells(hurt[0], 60)
		check.call("curse: struck before it has begun to change, the %s stays who he was" % who, hurt[0].beast == beast and hurt[0].action == "" and hurt[0].borrowed == 0)
	var unlearnt := ArtsTest._with(&"headsmans_reap")
	unlearnt.kit.known.erase(&"offensive_metamorphosis")
	ArtsTest._dummy(unlearnt, 1.7)
	check.call("curse: who has not learnt it only strikes", not _tells(unlearnt, 60, {1: "light", 14: "change"}).has("other_body"))


static func _borrowed(check: Callable) -> void:
	for beast: bool in [false, true]:
		var who := "wolf" if beast else "man"
		var sim: ArtsSim = _begun(beast, 2, 9.0)[0]
		_tells(sim, 20, {1: "change"})
		var ran := 0
		while sim.beast != beast and ran < 900:
			_tells(sim, 1)
			ran += 1
		check.call("curse: what the hour does not give the %s it takes back (after %d ticks)" % [who, ran], ran > ArtsSim.BORROWS - 20 and ran < ArtsSim.BORROWS + 60)
		_tells(sim, 90)
		check.call("curse: and he is free again, and stays the %s" % who, sim.action == "" and sim.beast == beast and sim.borrowed == 0 and sim.phase == "run")
		var turn: ArtsSim = _begun(beast, 2, 9.0)[0]
		_tells(turn, 80, {1: "change"})
		turn.set_hour("day" if beast else "night")
		var again := _tells(turn, 700)
		check.call("curse: if the hour comes round to the body he has, he keeps it", turn.beast != beast and turn.borrowed == 0 and not again.has("other_body"))
		var mid: ArtsSim = _begun(beast, 2, 9.0)[0]
		_tells(mid, 8, {1: "change"})
		mid.set_hour("day" if beast else "night")
		_tells(mid, 400)
		check.call("curse: the hour turning in the middle of it leaves him whole", mid.beast != beast and mid.action == "" and mid.turn_t == 0)
		var back := _begun(beast, 2)
		var first := _tells(back[0], 60, {1: "change"})
		back[0].blunt.clear()
		_tells(back[0], 60, {1: "change"})
		check.call("curse: he can strike his own way back", first.has("other_body") and back[0].beast == beast and back[0].borrowed == 0)


static func _room(check: Callable) -> void:
	var tight: Array = [[-0.75, 0.0, 0.3, 4.0, 4.0], [0.75, 0.0, 0.3, 4.0, 4.0]]
	var sim: ArtsSim = _begun(false, 2, 1.7, "husk", tight)[0]
	var was := sim.stamina
	var seen := _tells(sim, 40, {1: "change"})
	check.call("curse: where the wolf cannot stand nothing begins, nothing is spent, and he is told", seen.has("cramped") and not seen.has("offensive_metamorphosis") and sim.stamina >= was and sim.blunt.is_empty() and not sim.beast)


static func _memory(check: Callable) -> void:
	for beast: bool in [false, true]:
		var third: Array[bool] = []
		for knows: bool in [false, true]:
			var got := _begun(beast)
			var sim: ArtsSim = got[0]
			if not knows:
				sim.kit.known.erase(&"flesh_memory")
			got[1].mass = 50.0
			got[1].poise = 9999.0
			sim.kit.known.erase(&"predators_rend")
			for i: int in 60:   # the first, the second, and the change as soon as the second has met him
				if sim.combo == 2 and sim.met:
					break
				_tells(sim, 1, {0: "light"} if i % 6 == 1 else {})
			_tells(sim, 44, {1: "change", 5: "change"})
			sim.stamina = 100.0
			var reached := false
			for i: int in 40:
				_tells(sim, 1, {0: "light"} if i % 5 == 0 else {})
				if sim.combo > 0:
					reached = sim.combo == 3
					break
			third.append(reached and sim.beast != beast)
		check.call("curse: whoever changes after the second strikes the third, if the flesh remembers %s" % [third], third == [false, true])
	var opens: Array[bool] = []
	for grade: int in [1, 2]:
		var got := CalledTest._parried()
		var sim: ArtsSim = got[0]
		sim.kit.known[&"flesh_memory"] = grade
		sim.kit.known[&"offensive_metamorphosis"] = 2
		var stays: int = got[1].stays
		sim._enter(sim.kit.book.art(&"offensive_metamorphosis"), 0)
		for i: int in 15:
			_tells(sim, 1)
			stays = maxi(stays, got[1].stays)
		opens.append(got[1].stays > 20 if got[1].state == "parried" else false)
	print("    who stood open still does, by grade: %s" % [opens])
	check.call("curse: with the second grade whoever stood open stands open to the other one too", opens[1])


static func _echo(check: Callable) -> void:
	var seen: Array[bool] = []
	for echo: int in [0, 200]:
		var got := _begun(false, 1, 2.0)
		got[0].echo = echo
		var told := {}
		for i: int in 40:
			got[0].step(Vector2(1, 0) if i < 4 else Vector2.ZERO, [{"do": "dash"}] if i == 1 else [{"do": "light"}] if i > 8 and i % 4 == 0 else [])
			for e: Dictionary in got[0].events:
				told[str(e.get("id", e["e"]))] = true
			got[0].events.clear()
		seen.append(told.has("echo_claw"))
	check.call("curse: out of a dodge the left hand strikes by itself, while there is an echo of the wolf in him %s" % [seen], seen == [false, true])
	var back := _begun(true, 1)
	_tells(back[0], 60, {1: "light", 14: "change"})
	check.call("curse: the echo begins when he is a man again (%d)" % back[0].echo, not back[0].beast and back[0].echo > 200)
	var longer: Array[int] = []
	for grade: int in [1, 2]:
		var one := _begun(false, grade, 1.4)
		one[0].echo = 100
		one[0]._enter(one[0].kit.book.art(&"echo_claw"), 0)
		_tells(one[0], 30)
		longer.append(one[0].echo)
	check.call("curse: with the second grade each claw that meets someone keeps it awake %s" % [longer], longer[0] == 70 and longer[1] == 70 + ArtsSim.ECHOES.y)


static func _vestige(check: Callable) -> void:
	for kind: String in ["husk", "warden"]:
		var out: Array[String] = []
		for grade: int in [1, 2]:
			var got := _begun(true, grade, 2.0, kind)
			var f: ValeSim.Dead = got[1]
			f.blow = got[0].rules["foes"][kind]["blows"][0]
			got[0]._to(f, "windup")
			f.windup = 60
			_tells(got[0], 18, {1: "guard"})
			out.append(f.state)
		check.call("curse: the man in the wolf stops a %s that is winding up, by grade: %s" % [kind, out], out == ["parried", "parried"] if kind == "husk" else out[0] != "parried" and out[1] == "parried")
	var calm := _begun(true, 1, 2.0)
	_tells(calm[0], 18, {1: "guard"})
	check.call("curse: on someone who is not, it does little", calm[1].state != "parried" and calm[1].hp < calm[1].max_hp)
	var none := _begun(true, 1, 2.0)
	none[0].kit.known.erase(&"human_vestige")
	check.call("curse: a wolf that has not learnt it has no guard", not _tells(none[0], 18, {1: "guard"}).has("human_vestige") and none[0].action == "")


static func _converges(check: Callable) -> void:
	var out: Array[String] = []
	for by: Array in [[true, false], [false, true], [true, true]]:   # who has struck him: the man, the wolf
		var got := _begun(false, 2, 1.8, "warden")
		got[1].poise = 1000.0
		got[0].knows[got[1].id] = Vector2i(got[0].t + 300 if by[0] else 0, got[0].t + 300 if by[1] else 0)
		got[0].blunt[&"iron_verdict"] = Vector2i(3, 500)
		var seen := _tells(got[0], 40, {1: "change"})
		out.append("%s%s" % ["broken" if seen.has("converged") and got[1].state == "broken" else "-", "+" if not got[0].blunt.has(&"iron_verdict") else ""])
	check.call("curse: only whom both have struck has no stance left against the change %s" % [out], out[0] == "-" and out[1] == "-" and out[2] == "broken+")


static func _fragment(check: Callable) -> void:
	for beast: bool in [false, true]:
		var who := "wolf" if beast else "man"
		var got := _begun(beast, 1)
		var sim: ArtsSim = got[0]
		sim._hurt(9999.0, got[1].pos, "test")
		check.call("curse: the blow that would have ended the %s is taken by the other one" % who, sim.phase == "run" and sim.hp == 1.0 and sim.debt == ArtsSim.DEBT)
		got[1].dead = true   # and not by his hand
		var ran := 0
		while sim.phase == "run" and ran < 600:
			_tells(sim, 1)
			ran += 1
		check.call("curse: if nobody falls for it, he does, after %d ticks" % ran, absi(ran - ArtsSim.DEBT) <= 1)
		var paid := _begun(beast, 1)
		paid[0]._hurt(9999.0, paid[1].pos, "test")
		paid[1].dead = true
		_tells(paid[0], 60)
		paid[0]._strike(ReeveTest._foe(paid[0], 1.6), 9999.0, Vector3.ZERO, "light")
		_tells(paid[0], 400)
		check.call("curse: someone falls, and he lives, with no more than he had left", paid[0].phase == "run" and paid[0].debt == 0 and paid[0].hp < 30.0)
		paid[0].iframes = 0
		paid[0]._hurt(9999.0, paid[1].pos, "test")
		check.call("curse: and not twice between two rests", paid[0].phase == "dead")
	var none := _begun(false, 1)
	none[0].kit.known.erase(&"last_fragment")
	none[0]._hurt(9999.0, none[1].pos, "test")
	check.call("curse: who has not learnt it dies as always", none[0].phase == "dead")
	var falls := _begun(false, 1)
	falls[0]._hurt(9999.0, falls[1].pos, "test")
	falls[0]._hurt(9999.0, falls[1].pos, "test")
	check.call("curse: struck again while he changes he is not hit twice by one blow", falls[0].phase == "run")


static func _audited(check: Callable) -> void:   # what the audit of 2026-12-29 found
	for left: float in [40.0, 1.0]:   # the guard holds, and the guard breaks
		var got := _begun(false, 1)
		got[0].hp = 2.0
		got[0].stamina = left
		got[1].blow = got[0].rules["foes"]["husk"]["blows"][0]
		got[0].guard._blocked(got[0], got[1], {"force": 1.0, "dir": Vector3.BACK}, 400.0, 0.5)
		_tells(got[0], 40)
		check.call("audit: a fatal blow through the guard (breath %d) still gives him to the wolf" % left, got[0].beast and got[0].phase == "run")
	for source: String in ["rite", "howl"]:
		var paid := _begun(false, 1)
		paid[0]._hurt(9999.0, paid[1].pos, "test")
		paid[0]._strike(paid[1], 9999.0, Vector3.ZERO, source)
		check.call("audit: someone felled by the %s falls in his place too" % source, paid[0].debt == 0)
	var claws := _begun(false, 1, 1.4)
	claws[0].echo = 300
	claws[0]._enter(claws[0].kit.book.art(&"echo_claw"), 0)
	check.call("audit: a claw does not end the echo", claws[0].blunt.is_empty())
	var cost: Array[Vector2i] = []
	for beast: bool in [false, true]:
		var got := _begun(beast, 2)
		_tells(got[0], 3, {1: "change"})
		cost.append(got[0].blunt.get(&"offensive_metamorphosis", Vector2i.ZERO))
	check.call("audit: the change costs both bodies the same %s" % [cost], cost[0] == cost[1] and cost[0].x == 5)
	var hour := _begun(false, 1)
	hour[0].become(true)
	hour[0].borrowed = 2
	_tells(hour[0], 40)
	check.call("audit: what the hour does with him is not his doing", not hour[0].beast and not hour[0].blunt.has(&"offensive_metamorphosis"))
	for stick: Vector2 in [Vector2.ZERO, Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
		var got := _begun(false, 2)
		var hp: float = got[1].hp
		got[0]._stick = stick
		got[0]._hurt(9999.0, got[1].pos, "test")
		for i: int in 40:
			got[0].step(stick, [])
		check.call("audit: the change strikes back at who did it, stick %s" % stick, got[1].hp < hp or got[1].dead)
	var pit := _begun(true, 1, 1.7, "husk", [[-0.75, 0.0, 0.3, 4.0, 4.0], [0.75, 0.0, 0.3, 4.0, 4.0]])
	pit[0].set_hour("night")
	pit[0].become(false)
	pit[0].borrowed = 2
	var times := 0
	for i: int in 300:
		pit[0].step(Vector2.ZERO, [])
		for e: Dictionary in pit[0].events:
			times += int(e["e"] == "cramped")
		pit[0].events.clear()
	check.call("audit: waiting for room he is not told so five times a second (%d, wolf %s)" % [times, pit[0].beast], times <= 1)
	var tree := HordeTree.new()
	tree.embers = 0
	tree.owned.assign(["no such thing"])
	tree.refund()
	check.call("audit: a node there is no more gives nothing back and is gone", tree.embers == 0 and tree.owned.is_empty())
