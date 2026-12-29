class_name MindsTest
extends RefCounted
## What the dead do between their blows (FoeMind): turns, room round him, threats, fear, the lid and the nails.


static func run(check: Callable) -> void:
	_turns(check)
	_patience(check)
	_fears(check)
	_warden(check)
	_lid(check)
	_weight(check)
	_nails(check)
	_candles(check)
	_waits(check)
	_openings(check)
	_rushes(check)
	_steps_away(check)
	_way_round(check)
	_crack(check)
	_same(check)
	_found(check)
	for kind: String in ArtsSim.new(5).rules["foes"]:
		check.call("minds: the view can break and colour a " + kind, HordeView.PIECES.has(kind) and ValeFoes.TONES.has(kind))


static func _him(seed_: int = 5) -> ArtsSim:
	return WallTest._yard(false, [], [], ArtsSim.new(seed_)) as ArtsSim


static func _foe(sim: ArtsSim, kind: String, away: float, turned: float = 0.0) -> ValeSim.Dead:
	var f := sim.spawn(kind, sim.terrain.grounded(sim.pos + sim.facing.rotated(Vector3.UP, deg_to_rad(turned)) * away)) as ValeSim.Dead
	f.rise = 0
	f.state = "hunt"
	f.wait = 0
	f.home = sim.pos
	var to := sim.pos - f.pos
	f.face = Vector2(to.x, to.z).normalized()
	return f


static func _go(sim: ArtsSim, ticks: int, cmds: Dictionary = {}, whole: bool = true) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: int in ticks:
		if whole:
			sim.hp = sim.max_hp
		sim.step(Vector2.ZERO, cmds.get(t, []))
		for e: Dictionary in sim.events:
			e["t"] = t
		out.append_array(sim.events)
		sim.events.clear()
	return out


static func _all(events: Array[Dictionary], what: String) -> Array[Dictionary]:
	return events.filter(func(e: Dictionary) -> bool: return e["e"] == what)


## Never more than two at once, never two begun together, and nobody who waits is forgotten.
static func _turns(check: Callable) -> void:
	var sim := _him()
	for i: int in 8:
		_foe(sim, "husk", 5.0, i * 45.0)
	var most := 0
	var began: Array[int] = []
	var who := {}
	var was := {}
	for t: int in 1500:
		_go(sim, 1)
		var n := 0
		for f: HordeSim.Foe in sim.foes:
			var d := f as ValeSim.Dead
			if d.state in ["windup", "strike"]:
				n += 1
				if was.get(d.id, "") not in ["windup", "strike"]:
					began.append(t)
					who[d.id] = true
			was[d.id] = d.state
		most = maxi(most, n)
	var least := 999
	for i: int in range(1, began.size()):
		least = mini(least, began[i] - began[i - 1])
	check.call("minds: of eight, never more than two strike at once (%d)" % most, most <= 2)
	check.call("minds: and never two in the same breath (%d ticks)" % least, least >= int(sim.minds.spec["breath"]))
	check.call("minds: all eight get their turn in 25 seconds (%d), %d blows" % [who.size(), began.size()], who.size() == 8 and began.size() >= 14)


## What the independent audit of 2026-12-29 found.
static func _found(check: Callable) -> void:
	var sim := _him()
	sim.minds = null
	_foe(sim, "mourner", 12.0)
	_go(sim, 400)
	check.call("minds: without them nobody throws, and nothing breaks", sim.t >= 400)
	sim = _him()
	var f := _foe(sim, "mourner", 4.0)
	f.wait = -200
	var pos := f.pos
	var ends := _all(_go(sim, 1), "threw").size()
	for t: int in 300:
		f.pos = pos   # it has nowhere to go
		ends += _all(_go(sim, 1), "threw").size()
	check.call("minds: a cornered mourner throws all the same (%d)" % ends, ends > 0)
	sim = _him()
	var w := _foe(sim, "warden", 4.0)
	var o := _foe(sim, "husk", 6.0, 40.0)
	_go(sim, 1)   # who stands where is looked up once a tick
	sim._strike(w, 99999.0, Vector3.ZERO, "blow")
	check.call("minds: a Warden's death frightens who sees it (%d)" % o.cowed, w.dead and o.cowed > 0)
	sim = _him()
	w = _foe(sim, "warden", 3.0)
	for i: int in 3:
		_foe(sim, "husk", 4.0, 90.0 * (i + 1))
	var last := -99
	var least := 999
	var before := {}
	for t: int in 1800:
		_go(sim, 1)
		for one: HordeSim.Foe in sim.foes:
			var d := one as ValeSim.Dead
			if d.state == "windup" and before.get(d.id, "") != "windup":
				least = mini(least, t - last)
				last = t
			before[d.id] = d.state
	check.call("minds: a Warden's second blow waits for its moment too (%d ticks)" % least, least >= int(sim.minds.spec["breath"]))
	var one := sim.state_string()
	(sim.foes[0] as ValeSim.Dead).cowed += 1
	check.call("minds: fear is part of the state", one != sim.state_string())


## The hounds go for his back; but one who never shows it is attacked all the same.
static func _patience(check: Callable) -> void:
	var sim := _him()
	var f := _foe(sim, "cur", 6.0)
	var t := 0
	while f.state == "hunt" and t < 900:
		_go(sim, 1)
		t += 1
	var to := (f.pos - sim.pos).normalized()
	check.call("minds: a hound that he does not follow with his eyes comes from behind (%.2f, tick %d)" % [to.dot(sim.facing), t], to.dot(sim.facing) < 0.36 and t < 600)
	sim = _him()
	f = _foe(sim, "cur", 6.0)
	t = 0
	while f.state == "hunt" and t < 900:
		var way := f.pos - sim.pos
		sim.facing = Vector3(way.x, 0, way.z).normalized()
		_go(sim, 1)
		t += 1
	check.call("minds: if he always faces it, it comes in the end (tick %d)" % t, f.state != "hunt" and t < 400)


static func _fears(check: Callable) -> void:
	var sim := _him()
	var one := _foe(sim, "husk", 2.0)
	var other := _foe(sim, "husk", 3.0, 60.0)
	var big := _foe(sim, "bearer", 4.0, -60.0)
	other.wait = 300
	big.wait = 300
	one.wait = 300
	_go(sim, 1)
	sim._to(one, "parried")
	one.stays = 60
	var from := other.pos.distance_to(sim.pos)
	_go(sim, 10)
	check.call("minds: whoever sees a parry stands still for a moment", other.cowed > 0 and other.pos.distance_to(sim.pos) < from + 0.05)
	_go(sim, 30)
	check.call("minds: then gives ground (%.1f to %.1f m)" % [from, other.pos.distance_to(sim.pos)], other.pos.distance_to(sim.pos) > from + 0.4)
	check.call("minds: the big one fears nothing", big.cowed == 0)
	sim = _him()
	other = _foe(sim, "husk", 3.0)
	other.wait = 300
	sim.turn_t = 90
	_go(sim, 60)
	check.call("minds: the change frightens the small ones", other.cowed > 0 and other.pos.distance_to(sim.pos) > 3.2)
	_go(sim, 200)
	check.call("minds: and not for ever", other.cowed == 0)


static func _warden(check: Callable) -> void:
	var sim := _him()
	var f := _foe(sim, "warden", 3.0)
	var spec: Dictionary = sim.rules["foes"]["warden"]
	f.parried = 2
	var said: Array = []
	for i: int in 30:
		f.parried = 2
		said.append(sim._choose(f, spec, 3.0)["category"])
	check.call("minds: a Warden parried twice does something else", "parryable" not in said)
	f.parried = 0
	said.clear()
	for i: int in 30:
		said.append(sim._choose(f, spec, 3.0)["category"])
	check.call("minds: and is itself again after it", "parryable" in said)


static func _lid(check: Callable) -> void:
	var took := func(turned: bool, state: String, much: float, pierce: bool) -> Array:
		var sim := _him()
		var f := _foe(sim, "lid", 2.0)
		f.state = state
		if turned:
			f.face = -f.face
		if pierce:
			sim.kit.wear(&"guard_piercer", false, 0)
			sim._enter(sim.kit.book.art(&"guard_piercer"), 0)
		sim.stats["crit"] = -1.0
		sim._strike(f, 40.0, Vector3.ZERO, "light")
		sim._shake(f, much)
		return [f.max_hp - f.hp, f.max_poise - f.poise, not _all(sim.events, "shielded").is_empty()]
	var front: Array = took.call(false, "hunt", 15.0, false)
	var back: Array = took.call(true, "hunt", 15.0, false)
	var after: Array = took.call(false, "recover", 15.0, false)
	var heavy: Array = took.call(false, "hunt", 80.0, false)
	var pierced: Array = took.call(false, "hunt", 15.0, true)
	check.call("minds: the lid takes most of a blow from the front %s" % [front], front[2] and front[0] < back[0] * 0.2 and front[1] < 6.0)
	check.call("minds: from behind there is no lid %s" % [back], not back[2] and back[1] >= 15.0)
	check.call("minds: nor after its own blow %s" % [after], not after[2] and after[0] == back[0])
	check.call("minds: a heavy blow shakes it through the lid %s" % [heavy], heavy[1] >= 80.0)
	check.call("minds: the Guard Piercer goes through it %s" % [pierced], not pierced[2] and pierced[0] == back[0])


## The lid wears, hangs lower as he loses his footing, can be knocked aside, and is set down before a blow.
static func _weight(check: Callable) -> void:
	var sim := _him()
	var f := _foe(sim, "lid", 2.0)
	var through: Array[float] = []
	var said := 0
	for i: int in 14:
		f.hp = f.max_hp
		through.append(sim.minds.past_shield(sim, f)["through"])
		sim._strike(f, 25.0, Vector3.ZERO, "light")
		said += _all(sim.events, "split").size()
		sim.events.clear()
	check.call("minds: the lid wears in steps and lets more through %s" % [through], said == 2 and through[0] < through[7] and through[7] < through[13] and through[13] < 0.5)
	f.face = Vector2(-sim.facing.x, -sim.facing.z).rotated(deg_to_rad(52.0))
	f.poise = f.max_poise
	var firm := not sim.minds.past_shield(sim, f).is_empty()
	f.poise = 10.0
	check.call("minds: what covers his side while he stands firm does not when he reels", firm and sim.minds.past_shield(sim, f).is_empty())
	f.face = Vector2(-sim.facing.x, -sim.facing.z)
	f.poise = f.max_poise
	sim._shake(f, 45.0)
	var open := sim.minds.past_shield(sim, f).is_empty()
	var ticks := 0
	while f.gap > 0 and ticks < 200:
		sim.minds.ways.tick(sim, f)
		ticks += 1
	check.call("minds: a heavy blow knocks it aside, for %d ticks" % ticks, open and ticks > 12 and ticks < 45 and not sim.minds.past_shield(sim, f).is_empty())
	sim = _him()
	f = _foe(sim, "lid", 3.2)
	f.wait = 400
	var at := f.pos
	var set_down := 0
	var held := 0
	for t: int in 200:
		sim.hp = sim.max_hp
		sim.step(Vector2.ZERO, [{"do": "light"}] if t % 30 == 0 else [])
		set_down += _all(sim.events, "set_down").size()
		sim.events.clear()
		held += int(f.brace > 0)
	check.call("minds: he sets it down before a blow, and not all the time (%d, %d ticks of 200)" % [set_down, held], set_down >= 1 and set_down <= 3 and held > 0 and held < 110)


## Hurt, she has no light to heat a nail in; pressed, she goes behind somebody; her nail and another's blow do not arrive together.
static func _candles(check: Callable) -> void:
	var sim := _him()
	var f := _foe(sim, "mourner", 9.0)
	sim._begin(f, sim.rules["foes"]["mourner"]["blows"][0])
	sim._strike(f, 5.0, Vector3.ZERO, "light")
	var dark := f.out
	f.wait = 0
	var events := _go(sim, dark - 2)
	check.call("minds: hurt, she lets go of the nail she was heating and has none until her candles burn again", dark > 100 and _all(events, "threw").is_empty() and f.state != "windup")
	events = _go(sim, 400)
	check.call("minds: then she throws again", not _all(events, "threw").is_empty())
	sim = _him()
	f = _foe(sim, "mourner", 4.0)
	f.wait = 9999
	var lid := _foe(sim, "lid", 6.5, 40.0)
	lid.wait = 9999
	_go(sim, 150)
	var mine := (f.pos - sim.pos).slide(Vector3.UP)
	var his := (lid.pos - sim.pos).slide(Vector3.UP)
	check.call("minds: pressed, she gets behind the lid (%.1f m, %.1f m, %.0f degrees)" % [mine.length(), his.length(), rad_to_deg(mine.angle_to(his))], mine.length() > his.length() + 1.0 and mine.angle_to(his) < 0.9)
	sim = _him()
	f = _foe(sim, "mourner", 9.0)
	var husk := _foe(sim, "husk", 2.4, 90.0)
	sim._begin(f, sim.rules["foes"]["mourner"]["blows"][0])
	var lands := f.windup + sim.minds.ways.flight(sim, f.pos, f.blow)
	for i: int in 200:
		if absi(lands - int(sim.rules["foes"]["husk"]["blows"][0]["windup"])) < 3:
			break
		lands -= 1
		f.windup -= 1
		if f.windup == 0:
			sim._to(f, "recover")
			sim.minds.throws(sim, f)
		sim.minds._fly(sim)
	check.call("minds: a blow that would land with a nail waits", sim.minds._together(sim, husk, sim.rules["foes"]["husk"]["blows"][0]))


static func _nails(check: Callable) -> void:
	var throw := func(cmds: Dictionary, wall: bool, side: float) -> Array:
		var sim := _him() if not wall else WallTest._yard(false, [[Vector2(-3, -4.0), Vector2(3, -4.0)]], [], ArtsSim.new(5)) as ArtsSim
		var f := _foe(sim, "mourner", 9.0)
		sim._begin(f, sim.rules["foes"]["mourner"]["blows"][0])
		var hp := sim.max_hp
		var out: Array[Dictionary] = []
		for t: int in 200:
			sim.step(Vector2(side, 0), cmds.get(t, []))
			for e: Dictionary in sim.events:
				e["t"] = t
			out.append_array(sim.events)
			sim.events.clear()
			hp = minf(hp, sim.hp)
			if t > 90 and sim.minds.thrown.is_empty():
				break
		return [sim.max_hp - hp, out, f, sim]
	var plain: Array = throw.call({}, false, 0.0)
	var hurt := _all(plain[1], "hurt")
	check.call("minds: a nail that nothing stops wounds him (%.0f)" % plain[0], plain[0] > 5.0)
	var threw := _all(plain[1], "threw")
	check.call("minds: it is wound up before, for most of a second", threw.size() == 1 and int(threw[0]["t"]) >= 50)
	var aside: Array = throw.call({}, false, 1.0)
	check.call("minds: walking out of its way is enough", aside[0] == 0.0)
	if hurt.is_empty():
		check.call("minds: the wound is told", false)
		return
	var lands: int = hurt[0]["t"]
	var held: Array = throw.call({lands - 30: [{"do": "guard"}]}, false, 0.0)
	check.call("minds: the shaft stops it", held[0] == 0.0 and not _all(held[1], "guarded").is_empty())
	var back: Array = throw.call({lands - 4: [{"do": "guard"}]}, false, 0.0)
	var f: ValeSim.Dead = back[2]
	check.call("minds: met in time it goes back and strikes her (%.0f of %.0f left)" % [f.hp, f.max_hp], back[0] == 0.0 and f.hp < f.max_hp)
	check.call("minds: and she does not stand open for it, so far away", f.state != "parried")


## Nobody just stands there, and nobody comes nearer than it should without a blow.
static func _waits(check: Callable) -> void:
	var sim := _him()
	for i: int in 6:
		_foe(sim, ["husk", "cur", "bearer", "lid", "mourner", "husk"][i], 7.0, i * 25.0)
	var still := 0
	var all := 0
	var far := 0
	var menaced := 0
	for t: int in 2400:
		menaced += _all(_go(sim, 1), "menaced").size()
		for o: HordeSim.Foe in sim.foes:
			var f := o as ValeSim.Dead
			if f.state == "hunt" and t > 120:
				all += 1
				still += 1 if f.pos.distance_to(f.prev) < 0.002 else 0
				far += 1 if f.pos.distance_to(sim.pos) > 18.0 else 0
	check.call("minds: whoever waits moves (still %.0f%% of the time)" % (100.0 * still / all), still < all * 0.25)
	check.call("minds: and stays in the fight", far < all * 0.02)
	check.call("minds: the husks threaten now and then (%d)" % menaced, menaced >= 2 and menaced <= 40)


static func _same(check: Callable) -> void:
	var said: Array = []
	for i: int in 2:
		var sim := _him(11)
		for k: int in 6:
			_foe(sim, ["husk", "cur", "bearer", "lid", "mourner", "husk"][k], 7.0, k * 60.0)
		_go(sim, 900, {}, false)
		said.append(sim.state_string())
	check.call("minds: the same fight twice", said[0] == said[1])


## His own heavy blow leaves him open while he comes back from it, and the nearest greedy one is told so. Standing still does not.
static func _openings(check: Callable) -> void:
	var told := {}
	for what: String in ["", "heavy"]:
		var sim := _him()
		var f := _foe(sim, "husk", 5.0, 150.0)
		var open := 0
		var eager := false
		for t: int in 90:
			f.wait = 200
			_go(sim, 1, {0: [{"do": what}]} if what != "" and t == 0 else {})
			open += int(sim.minds._is_open(sim))
			eager = eager or f.eager > 0
		told[what] = [open, eager]
	check.call("minds: a heavy blow of his leaves an opening, and one of them takes it (%s)" % str(told["heavy"]), told["heavy"][0] > 0 and told["heavy"][1])
	check.call("minds: standing still is no opening", told[""][0] == 0 and not told[""][1])


## Their blows come close behind each other and then there is a lull: not evenly, as from a queue.
static func _rushes(check: Callable) -> void:
	var sim := _him()
	for i: int in 6:
		_foe(sim, "husk", 5.0, i * 60.0)
	var began: Array[int] = []
	var was := {}
	var lulls := 0
	for t: int in 2400:
		_go(sim, 1)
		lulls += int(sim.minds.lull > 0)
		for f: HordeSim.Foe in sim.foes:
			var d := f as ValeSim.Dead
			if d.state == "windup" and was.get(d.id, "") != "windup":
				began.append(t)
			was[d.id] = d.state
	var gaps: Array[float] = []
	for i: int in range(1, began.size()):
		gaps.append(float(began[i] - began[i - 1]))
	var mean := 0.0
	for g: float in gaps:
		mean += g / maxf(1.0, gaps.size())
	var off := 0.0
	for g: float in gaps:
		off += (g - mean) * (g - mean) / maxf(1.0, gaps.size())
	var uneven := sqrt(off) / maxf(1.0, mean)
	check.call("minds: blows come in rushes with lulls between (%d blows, unevenness %.2f, %d ticks of lull)" % [began.size(), uneven, lulls], began.size() > 10 and lulls > 200 and uneven > 0.45)


## Whoever has struck gets away from him: compared with the same fight without it, for at the edge of the ring they would stand anyway.
static func _steps_away(check: Callable) -> void:
	var got: Array[float] = []
	for with: bool in [true, false]:
		var sim := _him()
		if not with:
			sim.minds.circle.spec = sim.minds.circle.spec.duplicate()
			sim.minds.circle.spec["fades"] = 0
		for i: int in 4:
			_foe(sim, "husk", 4.0, i * 90.0)
		var ends := {}
		var was := {}
		var sum := 0.0
		var all := 0
		for t: int in 1500:
			_go(sim, 1)
			for f: HordeSim.Foe in sim.foes:
				var d := f as ValeSim.Dead
				if was.get(d.id, "") not in ["hunt", ""] and d.state == "hunt":
					ends[d.id] = t
				was[d.id] = d.state
				if ends.has(d.id) and t == int(ends[d.id]) + 40:
					all += 1
					sum += sim._flat(d.pos, sim.pos)
		got.append(sum / maxf(1.0, all))
	check.call("minds: who has struck gets away from him (%.2f m after 40 ticks, %.2f without)" % got, got[0] > got[1] + 0.4)


## He stands inside the chapel, they outside its long wall. They have to find the door, not shuffle along the stone.
static func _way_round(check: Callable) -> void:
	var reached := {}
	for with: bool in [true, false]:
		var sim := ArtsSim.new(3)
		sim.foes.clear()
		sim.pos = sim.terrain.grounded(Vector3(-4.4, 0, -4.6))
		sim.prev = sim.pos
		for at: Vector3 in [Vector3(-8.2, 0, -2.0), Vector3(-8.2, 0, -0.8), Vector3(-8.2, 0, 0.4)]:
			var f := sim.spawn("husk", sim.terrain.grounded(at)) as ValeSim.Dead
			f.rise = 0
			f.state = "hunt"
			f.home = sim.pos
		if not with:
			sim.minds.path = NoWay.new()
		var hit := 9999
		for t: int in 1500:
			sim.hp = sim.max_hp
			sim.step(Vector2.ZERO, [])
			if hit == 9999 and not sim.damage_taken.is_empty():   # a blow that landed, not one swung at the stone
				hit = t
			sim.events.clear()
		reached[with] = hit
	check.call("minds: they find the door when he stands behind a wall (%d ticks; without it %d)" % [reached[true], reached[false]], reached[true] < 900 and reached[false] == 9999)


## Off a block and into the crack behind it, which is narrower than he is; or in it from the start, as in an old save. He must
## end where he can walk out.
static func _crack(check: Callable) -> void:
	for at: Vector3 in [Vector3(-5.441769, 1.341668, -5.929541), Vector3(-5.499, 0.0, -5.999)]:
		var sim := ArtsSim.new(3)
		sim.foes.clear()
		sim.become(true)
		sim.pos = at
		sim.prev = at
		sim.on_ground = false
		for t: int in 60:
			sim.step(Vector2(0, 1) if t < 20 else Vector2.ZERO, [])
		var from := sim.pos
		var far := 0.0
		for t: int in 160:
			sim.step(Vector2.RIGHT.rotated(int(t / 40.0) * PI / 2.0), [])
			far = maxf(far, sim._flat(from, sim.pos))
		check.call("minds: a crack narrower than he is does not keep him (%s, then %.1f m)" % [from.snappedf(0.01), far], sim.vale().fits(from, 0.36, 0.6) and far > 0.5)


class NoWay extends FoePath:
	func toward(_p: Vector3) -> Vector2:
		return Vector2.ZERO
