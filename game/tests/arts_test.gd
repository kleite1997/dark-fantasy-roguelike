class_name ArtsTest
extends RefCounted
## The arts: the data is sound, learning keeps to its rules, each one lands when its iron is there, nothing of it goes through
## stone, combos open only when they should and never feed themselves, and nothing that worked before has to know of them.

const REACHES: float = 0.80      # metres between the iron and the struck when it counts, as in SyncTest


static func run(host: Node, check: Callable) -> void:
	_book(check)
	_kit(check)
	_audited(check)
	_lands(check)
	_blunt(check)
	_chains(check)
	_grades(check)
	_stone(check)
	_stopped(check)
	_kept(check)
	_twice(check)
	_halts(check)
	_drawn(host, check)


static func _roots() -> Array[Art]:
	return ArtBook.open().learnt().filter(func(one: Art) -> bool: return not one.called and not one.passive and not one.ultimate)   # those with a button


## He, in one of his bodies, on empty ground, knowing everything, with this art on the first button.
static func _with(id: StringName, walls: Array = []) -> ArtsSim:
	var one := ArtBook.open().art(id)
	var sim := WallTest._yard(one.form == Art.Form.BEAST, walls, [], ArtsSim.new(5)) as ArtsSim
	for other: Art in ArtBook.open().learnt():
		sim.kit.grant(other.id)
	sim.kit.wear(id, sim.beast, 0)
	return sim


static func _dummy(sim: ArtsSim, away: float, aside: float = 0.0, kind: String = "husk") -> ValeSim.Dead:
	var f := ReeveTest._foe(sim, away, aside, kind)
	f.max_hp = 5000.0
	f.hp = 5000.0
	return f


## Steps on; every event in order. `cmds`: tick -> what he does.
static func _go(sim: ArtsSim, ticks: int, cmds: Dictionary = {}) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: int in ticks:
		sim.step(Vector2.ZERO, [{"do": cmds[t]}] if cmds.has(t) else [])
		out.append_array(sim.events)
		sim.events.clear()
	return out


static func _named(events: Array[Dictionary], what: String) -> Array:
	return events.filter(func(e: Dictionary) -> bool: return e["e"] == what)


static func _began(events: Array[Dictionary]) -> Array:
	return _named(events, "art").map(func(e: Dictionary) -> String: return String(e["id"]))


static func _book(check: Callable) -> void:
	var book := ArtBook.open()
	check.call("the arts are read: twenty-three to learn, nine of them on a button", book.learnt().size() == 23 and _roots().size() == 9)
	check.call("nothing is wrong with any of them %s" % [book.faults()], book.faults().is_empty())
	var shown := true
	var heard := true
	for one: Art in book.arts.values():
		shown = shown and (one.pose == &"" or (ArtPoses.MAN if one.form == Art.Form.MAN else ArtPoses.WOLF).has(one.pose))
		for what: StringName in [one.voice, one.bites]:
			heard = heard and (what == &"" or ValeSound.TAKES.has(String(what)) or ResourceLoader.exists(ValeSound.PATH % what))
	check.call("each has a body drawn for the form it is for", shown)
	check.call("each is heard with a sound that exists", heard)
	var broken := Art.new()
	broken.id = &"x"
	broken.needs = [&"nothing"]
	check.call("a wrong one is noticed", broken.faults(book).size() >= 3)


static func _kit(check: Callable) -> void:
	var kit := ArtKit.new()
	check.call("at first he knows none", kit.at(false, 0) == null and kit.at(true, 0) == null)
	check.call("what needs another first cannot be learnt", kit.learn(&"iron_verdict", 999) == 0)
	check.call("nor what he cannot pay", kit.learn(&"guard_piercer", 3) == 0)
	check.call("nor a part of one by itself", kit.learn(&"abyssal_fall", 999) == 0)
	var paid := kit.learn(&"guard_piercer", 999)
	check.call("learnt, it is on the first free button", paid > 0 and kit.at(false, 0).id == &"guard_piercer")
	paid += kit.learn(&"iron_verdict", 999) + kit.learn(&"iron_verdict", 999)
	check.call("no more grades than there are", kit.grade(&"iron_verdict") == 2 and kit.learn(&"iron_verdict", 999) == 0)
	check.call("the wolf cannot wear what is the man's", not kit.wear(&"iron_verdict", true, 0))
	kit.wear(&"iron_verdict", false, 0)
	check.call("two of them change places", kit.at(false, 0).id == &"iron_verdict" and kit.at(false, 1).id == &"guard_piercer")
	check.call("unlearning gives back all it cost", kit.unlearn() == paid and kit.known.is_empty() and kit.at(false, 0) == null)
	kit.recall({"known": {"guard_piercer": 99, "nonsense": 2, "abyssal_fall": 1}, "worn": {"man": ["nonsense", "guard_piercer", "abyssal_fury", "x", "y"]}})
	check.call("a file that lies is not believed", kit.known.size() == 1 and kit.grade(&"guard_piercer") == 2 and kit.at(false, 1).id == &"guard_piercer" and kit.at(false, 2) == null)


static func _audited(check: Callable) -> void:   # what the audit of 2026-12-28 found
	for wrong: Variant in [null, "x", [], 3, {"known": [], "worn": null}, {"known": {"guard_piercer": "abc", "abyssal_fury": -5, "iron_verdict": 2}, "worn": {"man": 7}}]:
		var d := ArtsSim.new(5).keep()
		d["embers"] = 777
		d["arts"] = wrong
		var sim := ArtsSim.new(5)
		sim.recall(JSON.parse_string(JSON.stringify(d)))
		check.call("a save with %s for arts keeps everything else, and gives none" % str(wrong).left(30), sim.tree.embers == 777 and sim.kit.known.is_empty())
	var highs: Array[float] = []
	for grade: int in [1, 2]:
		var sim := _with(&"earthbreaker")
		sim.kit.known[&"earthbreaker"] = grade
		var f := _dummy(sim, 2.8)
		var top := 0.0
		for t: int in 160:
			_go(sim, 1, {0: "art1"} if t == 2 else {})
			top = maxf(top, f.pos.y - sim.terrain.floor_at(sim.pos, sim.pos.y, 0.7))
		highs.append(top)
		check.call("whoever was thrown up comes down again", absf(f.pos.y - sim.terrain.height(f.pos.x, f.pos.z)) < 0.05 and sim.flung.is_empty())
	check.call("the second grade of Earthbreaker throws them up %s" % [highs], highs[0] < 0.1 and highs[1] > 0.8)
	var low := _with(&"earthbreaker", [[0.0, -4.6, 5.0, 0.2, 1.0]])
	var thrown := _dummy(low, 3.0)
	_go(low, 160, {2: "art1"})
	check.call("and not over a wall", thrown.pos.z - WallTest.YARD.z > -4.4)
	for id: StringName in [&"iron_verdict", &"beast_charge"]:
		var sim := _with(id)
		_go(sim, 30, {2: "art1"})
		sim._hurt(float(sim.rules["foes"]["husk"]["damage"]), sim.pos + Vector3(0, 0, 3), "test")
		check.call("%s goes on through the claw of a husk" % id, sim.action == "art")
	var back := _with(&"headsmans_reap")
	for side: float in [-1.2, 1.2]:
		back._to(_dummy(back, -2.2, side), "broken")
	check.call("those broken behind him do not call for the last blow", "headsmans_sentence" not in _began(_go(back, 140, {2: "art1", 40: "art1", 70: "art1"})))
	var hop := _with(&"earthbreaker")
	_go(hop, 45, {2: "art1", 36: "jump"})
	check.call("he does not jump while he breaks the ground", hop.on_ground)
	var bare := ArtsSim.new(5)
	bare._want = "light"
	bare._command({"do": "art1"})
	check.call("an empty button takes nothing away", bare._want == "light")


static func _lands(check: Callable) -> void:
	for one: Art in _roots():
		var sim := _with(one.id)
		var f := _dummy(sim, 2.5)
		var far := _dummy(sim, 14.0, 6.0)
		var seen := _go(sim, 110, {2: "art1"})
		check.call("%s hits who is before him" % one.name, f.hp < f.max_hp and _named(seen, "art_blow").any(func(e: Dictionary) -> bool: return e["hit"]))
		check.call("%s does not hit who is not there" % one.name, is_equal_approx(far.hp, far.max_hp))
		check.call("%s ends" % one.name, sim.action == "" and not sim.doing.busy())
	var sweep := _with(&"headsmans_reap")
	var row: Array[ValeSim.Dead] = [_dummy(sweep, 1.3, -1.5), _dummy(sweep, 1.9), _dummy(sweep, 1.3, 1.5)]
	var when: Array[int] = [-1, -1, -1]
	for t: int in 60:
		_go(sweep, 1, {0: "art1"} if t == 0 else {})
		for i: int in 3:
			if when[i] < 0 and row[i].hp < row[i].max_hp:
				when[i] = t
	check.call("the reap gets to them one after the other %s" % [when], when[0] > 0 and absi(when[2] - when[0]) >= 3 and when[1] > mini(when[0], when[2]) and when[1] < maxi(when[0], when[2]))


static func _blunt(check: Callable) -> void:
	var sim := _with(&"guard_piercer")
	_dummy(sim, 2.6)
	var twice := _go(sim, 120, {2: "art1", 60: "art1"})
	check.call("used, an art is blunt", _began(twice).size() == 1 and sim.blunt.has(&"guard_piercer"))
	for i: int in 3:
		sim.combo = 0
		_go(sim, 40, {1: "light"})
	check.call("his own blows sharpen it again", not sim.blunt.has(&"guard_piercer"))
	var alone := _with(&"guard_piercer")
	_go(alone, 700, {2: "art1"})
	check.call("and so does time", alone.blunt.is_empty())
	var tired := _with(&"iron_verdict")
	tired.stamina = 0.0
	check.call("without breath there is no art", tired.why_not(tired.kit.at(false, 0)) == "stamina")


static func _chains(check: Callable) -> void:
	var sim := _with(&"guard_piercer")
	sim.kit.wear(&"iron_verdict", false, 1)
	sim.kit.wear(&"headsmans_reap", false, 2)
	_dummy(sim, 2.8)
	var seen := _go(sim, 170, {2: "art1", 24: "art2", 70: "art1", 85: "art1"})
	check.call("Piercer that hit, then Verdict %s" % [_began(seen)], _began(seen) == ["guard_piercer", "iron_verdict"])
	var miss := _with(&"guard_piercer")
	miss.kit.wear(&"iron_verdict", false, 1)
	var early := _go(miss, 32, {2: "art1", 14: "art2"})
	check.call("a thrust that missed opens nothing", _began(early) == ["guard_piercer"])
	var wolf := _with(&"abyssal_fury")
	_dummy(wolf, 2.8)
	check.call("Fury goes on in three blows", _began(_go(wolf, 200, {2: "art1", 27: "art1", 46: "art1", 75: "art1", 100: "art1", 110: "art1"})) == ["abyssal_fury", "abyssal_rise", "abyssal_fall"])
	var one := _with(&"abyssal_fury")
	check.call("and stops if nobody asks", _began(_go(one, 100, {2: "art1"})) == ["abyssal_fury"])
	var charge := _with(&"beast_charge")
	charge.kit.wear(&"earthbreaker", true, 1)
	_dummy(charge, 8.0)
	var ran := _go(charge, 200, {2: "art1", 60: "art2", 70: "art2", 80: "art2"})
	check.call("the charge crouches, runs, strikes, and the ground may follow %s" % [_began(ran)], _began(ran) == ["beast_charge", "beast_run", "beast_strike", "earthbreaker"])
	var mash := _with(&"headsmans_reap")
	mash.kit.wear(&"guard_piercer", false, 1)
	mash.kit.wear(&"iron_verdict", false, 2)
	_dummy(mash, 2.6)
	var cmds := {}
	for t: int in range(1, 500, 5):
		cmds[t] = ["art1", "art2", "art3"][int(t / 5.0) % 3]
	mash.rules["player"]["stamina"] = 1000.0
	var all := _began(_go(mash, 500, cmds))
	check.call("whatever he presses, arts do not feed arts %s" % [all], all.size() <= 5)


static func _grades(check: Callable) -> void:
	var low := _with(&"headsmans_reap")
	low.kit.known[&"headsmans_reap"] = 1
	_dummy(low, 2.6)
	check.call("the way back of the reap has to be learnt", _began(_go(low, 90, {2: "art1", 40: "art1"})) == ["headsmans_reap"])
	var mid := _with(&"headsmans_reap")
	_dummy(mid, 2.6)
	check.call("one broken foe does not call for the last blow", _began(_go(mid, 140, {2: "art1", 40: "art1", 70: "art1"})) == ["headsmans_reap", "headsmans_return"])
	var high := _with(&"headsmans_reap")
	for side: float in [-1.2, 1.2]:
		var f := _dummy(high, 2.2, side)
		high._to(f, "broken")
	check.call("two of them do", _began(_go(high, 140, {2: "art1", 40: "art1", 70: "art1"})) == ["headsmans_reap", "headsmans_return", "headsmans_sentence"])
	var hold: Array[bool] = []
	for grade: int in [1, 2]:
		var sim := _with(&"beast_charge")
		sim.kit.known[&"beast_charge"] = grade
		_go(sim, 28, {2: "art1"})
		sim._hurt(8.0, sim.pos + Vector3(0, 0, 3), "test")
		hold.append(sim.action == "art")
	check.call("only the second grade of the charge runs on through a small blow", hold == [false, true])


static func _stone(check: Callable) -> void:
	for one: Art in _roots():
		var thin := true
		var corner := true
		var tight := true
		for walls: Array in [[[0.0, -2.2, 5.0, 0.1, 4.0]], [[0.0, -3.0, 5.0, 0.4, 4.0], [3.0, 0.0, 0.4, 5.0, 4.0]], [[-0.95, -3.0, 0.3, 3.0, 4.0], [0.95, -3.0, 0.3, 3.0, 4.0]]]:
			var sim := _with(one.id, walls)
			var ok := true
			for t: int in 160:
				sim.blunt.clear()
				sim.stamina = 100.0
				sim.step(Vector2(0.7 if walls.size() == 2 and walls[1][2] == 0.4 else 0.0, 1), [{"do": "art1"}] if t % 40 == 1 else [])
				sim.events.clear()
				ok = ok and sim.vale().fits(sim.pos, 0.3, 0.65)
			if walls.size() == 1:
				thin = ok and sim.pos.z - WallTest.YARD.z > -2.1
			elif walls[1][2] == 0.4:
				corner = ok and sim.pos.z - WallTest.YARD.z > -2.6 and sim.pos.x < 2.6
			else:
				tight = ok
		check.call("%s stops at a wall 20 cm thick, in a corner, and in a passage" % one.name, thin and corner and tight)
		var hurt: Array[bool] = []
		var sparks := false
		for wall: bool in [true, false]:
			var sim := _with(one.id, [[0.0, -1.3, 5.0, 0.1, 4.0]] if wall else [])
			var f := _dummy(sim, 2.4)
			var seen := _go(sim, 110, {2: "art1"})
			hurt.append(f.hp < f.max_hp)
			if wall:
				sparks = not _named(seen, "stone").is_empty()
		check.call("%s hurts nobody behind a wall, and strikes sparks from it" % one.name, hurt == [false, true] and sparks)
	var ring := _with(&"earthbreaker", [[3.0, -2.6, 0.1, 5.0, 4.0]])
	var open := _dummy(ring, 2.6, -3.6)
	var behind := _dummy(ring, 2.6, 3.8)
	_go(ring, 100, {2: "art1"})
	check.call("the shock in the ground stops at a wall and goes on where there is none", open.hp < open.max_hp and is_equal_approx(behind.hp, behind.max_hp))


static func _stopped(check: Callable) -> void:
	var sim := _with(&"headsmans_reap")
	_go(sim, 18, {2: "art1"})
	sim._hurt(9.0, sim.pos + Vector3(0, 0, -3), "test")
	_go(sim, 1)
	check.call("a blow breaks an art off", sim.action != "art" and not sim.doing.busy())
	var out := _with(&"iron_verdict")
	var early := _go(out, 30, {2: "art1", 9: "dash"})
	check.call("a dodge breaks it off while he is still lifting", not _named(early, "dash").is_empty())
	var late := _with(&"iron_verdict")
	var stuck := _go(late, 45, {2: "art1", 24: "dash"})
	check.call("and not once the iron is on its way", _named(stuck, "dash").is_empty())
	var rite := _with(&"headsmans_reap")
	rite.gauge = 100.0
	rite.kit.crown["man"] = &""
	_dummy(rite, 2.6)
	_go(rite, 260, {2: "art1", 60: "ultimate"})
	check.call("the Last Rite comes after an art as it always did, for who has learnt nothing in its place", rite.gauge < 100.0 and not rite.doing.busy())
	var dusk := _with(&"headsmans_reap")
	dusk.set_hour("day")
	dusk.clock += int(dusk.until_turn() * 60.0) - 20
	_go(dusk, 420, {2: "art1"})
	check.call("night still falls on him in the middle of one", dusk.beast and not dusk.doing.busy())
	_dummy(dusk, 2.8)
	var night := _began(_go(dusk, 60, {2: "art1"}))
	check.call("and then the same button is the wolf's", night.size() >= 1 and ArtBook.open().art(StringName(night[0])).form == Art.Form.BEAST)
	var bare := ArtsSim.new(5)
	check.call("without any learnt the buttons do nothing", _began(_go(bare, 20, {2: "art1", 8: "art3"})).is_empty() and bare.action == "")


static func _kept(check: Callable) -> void:
	var sim := _with(&"iron_verdict")
	var d: Dictionary = JSON.parse_string(JSON.stringify(sim.keep()))
	var again := ArtsSim.new(5)
	again.recall(d)
	check.call("a saved world remembers them", again.kit.known == sim.kit.known and again.kit.worn == sim.kit.worn)
	d.erase("arts")
	var old := ArtsSim.new(5)
	old.recall(d)
	check.call("a world saved before there were any still opens", old.kit.known.is_empty() and old.phase == "run")


static func _twice(check: Callable) -> void:
	var ends: Array[String] = []
	for n: int in 2:
		var sim := _with(&"beast_charge")
		for i: int in 5:
			sim.spawn("husk", sim.terrain.grounded(sim.pos + Vector3(i - 2, 0, -6)))
		_go(sim, 300, {2: "art1", 50: "art2", 90: "light", 120: "art3", 160: "heavy", 220: "art1"})
		ends.append(sim.state_string())
	check.call("the same presses end the same way", ends[0] == ends[1])


## Stone ends the charge, from however far; stone beside him or behind him does not.
static func _halts(check: Callable) -> void:
	for far: float in [3.0, 5.0, 8.0]:
		for thick: float in [0.1, 0.4]:
			var ids := _charge([[0.0, -far, 14.0, thick, 5.0]], Vector3.FORWARD)
			check.call("the charge runs into stone %.0f m on, %d cm thick, and that is the end of it %s" % [far, thick * 200, ids], ids == ["beast_charge", "beast_run", "beast_halt"])
	var free := _charge([[0.9, 0.0, 0.2, 14.0, 5.0]], Vector3.FORWARD.rotated(Vector3.UP, 0.15))
	check.call("begun beside a wall it runs on %s" % [free], free == ["beast_charge", "beast_run", "beast_strike"])


static func _charge(walls: Array, way: Vector3) -> Array:
	var sim := _with(&"beast_charge", walls)
	sim.action_face = way
	sim.facing = way
	sim._enter(sim.kit.book.art(&"beast_charge"), 0)
	sim.action_face = way
	sim.facing = way
	sim.yaw = rad_to_deg(atan2(-way.x, -way.z))
	return _began(_go(sim, 110))


## As SyncTest: the tick it counts is the tick the iron is drawn in whoever it hits, and the impact begins there.
static func _drawn(host: Node, check: Callable) -> void:
	var cam := Camera3D.new()
	host.add_child(cam)
	for one: Art in ArtBook.open().arts.values():
		if one.blows.is_empty():
			continue
		var sim := _with(one.id)
		var view := ArtsView.new("reeve")
		host.add_child(view)
		view.setup(sim)
		cam.global_position = sim.pos + Vector3(4, 2.5, 4)
		cam.look_at(sim.pos + Vector3.UP)
		var f := _dummy(sim, 1.85 if ArtBook.open().root(one).called or ArtBook.open().root(one).passive or one.steps.any(func(s: ArtStep) -> bool: return s.side != 0.0) else 2.9)
		var stands := f.pos
		var gap := INF
		var before := INF
		var lands := false
		var held := 0
		for t: int in one.length + 6:
			f.pos = stands
			f.prev = stands
			if t == 3:
				sim._enter(one, 0)
			var cmds: Array[Dictionary] = _go(sim, 1)
			held = view.tell(cmds)
			view.draw(1.0 / 60.0, 1.0, cam)
			var iron: Array = view._iron()
			var two := Geometry3D.get_closest_points_between_segments(f.pos + Vector3.UP * 0.3, f.pos + Vector3.UP * 1.7, iron[0], iron[1])
			before = gap
			gap = two[0].distance_to(two[1])
			if not _named(cmds, "hit").is_empty():
				lands = true
				break
		print("    %s: iron %.2f m away as it lands, holds %d" % [one.name, minf(gap, before), held])
		check.call("%s: the iron is in them on the tick it counts, and the world stops" % one.name, lands and minf(gap, before) < REACHES and held > 0 and view.impact.level > 0)
		view.free()
	cam.free()
