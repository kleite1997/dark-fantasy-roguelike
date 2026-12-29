class_name VigilTest
extends RefCounted
## The new ways of the Last Sin that are on trial (ArtsSim.sin), and the Vestiges two of them leave. Above all: nothing of it is in
## the game unless asked for, a Vestige strikes only where its stroke went, and all of it together does no more than it may.

const WAYS: Array[String] = ["a", "b", "c", "d"]
const PLAYED: Array[String] = ["c", "d"]


static func run(check: Callable) -> void:
	_absent(check)
	for way: String in WAYS:
		ArtsSim.sin = way
		_whole(check, way)
		_leaves(check, way)
	for way: String in PLAYED:
		ArtsSim.sin = way
		_watch(check, way)
		_runs_out(check, way)
		_stopped(check, way)
	ArtsSim.sin = "d"
	_places(check)
	_walls(check)
	_bounds(check)
	_ends(check)
	ArtsSim.sin = ""


static func _absent(check: Callable) -> void:
	ArtsSim.sin = ""
	var got := UltimateTest._ready_with(&"last_sin")
	var out := UltimateTest._calm(got, 280)
	check.call("vigil: the Last Sin in the game is the one that was in it", ArtsTest._began(out) == ["last_sin"] and out.all(func(e: Dictionary) -> bool: return not String(e["e"]).begins_with("ves") and e["e"] != "vigil"))
	var ids: Array = got[0].kit.known.keys()
	check.call("vigil: none of the new ones can be learnt", ids.all(func(id: StringName) -> bool: return not String(id).begins_with("last_sin_")))


## Pressed with a full gauge, and in the vigil three strokes and the last one. [sim, foe, all events, what it cost him]
static func _play(way: String, away: float = 2.0, kind: String = "husk", strokes: int = 3) -> Array:
	var got := UltimateTest._ready_with(&"last_sin", away, kind)
	var sim: ArtsSim = got[0]
	var one := sim.kit.book.art(StringName("last_sin_" + way))
	var foe: ValeSim.Dead = got[1]
	var at := foe.pos
	var had := foe.hp
	var out: Array[Dictionary] = []
	var asks := {0: "ultimate"}
	if one.vigil > 0:
		for i: int in strokes:
			asks[one.vigil + 4 + i * 20] = "light"
		asks[one.vigil + 4 + strokes * 20 + 10] = "ultimate"
	for t: int in one.length + 260:
		foe.pos = at
		foe.wait = 100000
		out.append_array(ArtsTest._go(sim, 1, {0: asks[t]} if asks.has(t) else {}))
	return [sim, foe, out, had - foe.hp]


static func _whole(check: Callable, way: String) -> void:
	var said := {}
	for kind: String in ["husk", "warden"]:
		var got := _play(way, 2.0 if kind == "husk" else 2.6, kind)
		var arts := {}
		for e: Dictionary in ArtsTest._named(got[2], "art_blow"):
			if e["hit"]:
				arts["%s %s" % [e["id"], e["which"]]] = true
		var of_it := 0.0
		for e: Dictionary in ArtsTest._named(got[2], "hit"):
			of_it += float(e.get("damage", 0.0))
		said[kind] = [arts.size(), int(got[3])]
		check.call("%s: the wolf is what he ends as, and he is free" % way, got[0].beast and got[0].action == "" and got[0].gauge < 100.0)
	check.call("%s: how many of its blows land, what they take %s" % [way, said], said.values().all(func(v: Array) -> bool: return v[0] >= 3 and v[1] >= 300))


static func _leaves(check: Callable, way: String) -> void:
	var one := ArtBook.open().art(StringName("last_sin_" + way))
	var longest := 0
	var since := one.feint
	var outs: Array[Vector2i] = [Vector2i(0, one.feint - 1)]
	outs.append_array(one.breaths)
	outs.append(Vector2i(one.dodges, one.length))
	for w: Vector2i in outs:
		longest = maxi(longest, w.x - since)
		since = w.y
		var got := UltimateTest._ready_with(&"last_sin")
		ArtsTest._go(got[0], 1, {0: "ultimate"})
		ArtsTest._go(got[0], maxi(1, w.x + 1))
		check.call("%s is left with a dodge at %d" % [way, w.x], not ArtsTest._named(ArtsTest._go(got[0], 4, {0: "dash"}), "dash").is_empty())
	check.call("%s never keeps him longer than a second without a way out (%d ticks)" % [way, longest], longest <= 60)
	for hard: bool in [false, true]:
		var got := UltimateTest._ready_with(&"last_sin")
		ArtsTest._go(got[0], 1, {0: "ultimate"})
		ArtsTest._go(got[0], one.blows[0].first - 4)
		got[0]._hurt(40.0 if hard else 12.0, got[1].pos, "test")
		check.call("%s: a %s blow before it is paid for" % [way, "great" if hard else "small"], (got[0].action == "art") != hard and (got[0].gauge == 100.0))


static func _watch(check: Callable, way: String) -> void:
	var got := _play(way)
	var out: Array = got[2]
	var marks := ArtsTest._named(out, "vestige")
	var again := ArtsTest._named(out, "vestige_strikes")
	check.call("%s: a Vestige of each stroke, his first one too (%d), and each is made again once (%d)" % [way, marks.size(), again.size()], marks.size() == 5 and again.size() == marks.size())
	check.call("%s: where they were made, and the way they went" % way, range(marks.size()).all(func(i: int) -> bool: return marks[i]["pos"] == again[i]["pos"] and marks[i]["dir"] == again[i]["dir"]))
	check.call("%s: the last stroke asked for no gauge" % way, ArtsTest._began(out).has("last_sin_sentence"))
	var none := _play(way, 2.0, "husk", 0)
	check.call("%s: at once, with no stroke between, it is still an ultimate (%d)" % [way, none[3]], none[3] >= 250)
	var many := _play(way, 2.0, "husk", 9)
	var most: int = got[0].vigil.spec["most"]
	check.call("%s: never more than %d of them" % [way, most], ArtsTest._named(many[2], "vestige_strikes").size() <= most and ArtsTest._named(many[2], "vestige_gone").size() >= 1)


static func _runs_out(check: Callable, way: String) -> void:
	var got := UltimateTest._ready_with(&"last_sin", 30.0)
	var sim: ArtsSim = got[0]
	var one := sim.kit.book.art(StringName("last_sin_" + way))
	ArtsTest._go(sim, 1, {0: "ultimate"})
	var out := ArtsTest._go(sim, one.length + int(sim.vigil.spec["ticks"]) + 5)
	check.call("%s: not asked for, it ends by itself, and the Vestiges are gone" % way, ArtsTest._named(out, "vigil_over").size() == 1 and sim.vigil.marks.is_empty() and ArtsTest._named(out, "vestige_strikes").is_empty())
	check.call("%s: and then the button does nothing" % way, ArtsTest._began(ArtsTest._go(sim, 20, {0: "ultimate"})).is_empty())


## A Vestige of one stroke, and somebody somewhere: [what he loses, the world, how many times].
static func _lone(b: ArtBlow, at: Vector3, times: int = 1, walls: Array = [], move: String = "last_sin_d") -> Array:
	var sim := ArtsTest._with(&"bonebreaker", walls)
	var f := ArtsTest._dummy(sim, 30.0)
	f.pos = sim.pos + at
	sim.vigil.begin(sim)
	for i: int in times:
		sim.vigil.keep(sim, sim.pos, Vector3.FORWARD, b, move)
	sim.vigil.release()
	var had := f.hp
	var stays := f.pos
	var hits := 0
	for t: int in 90:
		f.pos = stays
		f.wait = 100000
		var was := f.hp
		ArtsTest._go(sim, 1)
		hits += int(f.hp < was)
	return [had - f.hp, sim, hits]


static func _sweep() -> ArtBlow:   # from straight ahead to his left
	var b := ArtBlow.new()
	b.first = 10
	b.last = 14
	b.from_deg = 0.0
	b.to_deg = 100.0
	b.reach = 2.6
	return b


static func _places(check: Callable) -> void:
	var b := _sweep()
	var left := Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(60.0))
	var right := Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(-70.0))
	check.call("a Vestige strikes who stands where the iron went", _lone(b, left * 2.0)[0] > 0.0)
	check.call("not who stands where it did not go", _lone(b, right * 2.0)[0] == 0.0)
	check.call("nor behind it", _lone(b, Vector3.BACK * 2.0)[0] == 0.0)
	check.call("nor beyond it", _lone(b, left * 4.2)[0] == 0.0)
	check.call("nor a storey higher", _lone(b, left * 2.0 + Vector3.UP * 2.5)[0] == 0.0)


static func _walls(check: Callable) -> void:
	var b := _sweep()
	b.from_deg = -40.0
	b.to_deg = 40.0
	b.angles = []
	check.call("nor through a wall", _lone(b, Vector3.FORWARD * 2.1, 1, [[0.0, -1.15, 3.0, 0.2, 4.0]])[0] == 0.0)
	check.call("with no wall there it does", _lone(b, Vector3.FORWARD * 2.1)[0] > 0.0)


## Broken off between his first stroke and the vigil, by a dodge or a blow: nothing of it stays.
static func _stopped(check: Callable, way: String) -> void:
	var one := ArtBook.open().art(StringName("last_sin_" + way))
	var left_over: Array[String] = []
	for by: String in ["dash", "blow"]:
		for at: int in range(one.blows[0].first - 1, one.vigil + 4):
			var got := UltimateTest._ready_with(&"last_sin", 30.0)
			var sim: ArtsSim = got[0]
			ArtsTest._go(sim, 1, {0: "ultimate"})
			ArtsTest._go(sim, at)
			if by == "blow":
				sim._hurt(40.0, got[1].pos, "test")
			ArtsTest._go(sim, 60, {0: "dash"} if by == "dash" else {})
			if not sim.vigil.open() and not sim.vigil.marks.is_empty():
				left_over.append("%s %d" % [by, at])
	check.call("%s: stopped before the vigil opens, no Vestige is left behind %s" % [way, left_over], left_over.is_empty())


static func _bounds(check: Callable) -> void:
	var b := _sweep()
	var left := Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(60.0)) * 2.0
	var got := _lone(b, left, 5)
	var spec: Dictionary = got[1].vigil.spec
	check.call("no more than %d of them count for the same one (%d)" % [spec["each"], got[2]], got[2] == int(spec["each"]))
	var sim := ArtsTest._with(&"bonebreaker")
	var crowd: Array[ValeSim.Dead] = []
	for i: int in 12:
		var f := ArtsTest._dummy(sim, 30.0)
		f.pos = sim.pos + Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(8.0 * i)) * 2.0
		crowd.append(f)
	var worst := 0.0
	for luck: int in 24:
		worst = maxf(worst, _crowd(b, luck, 0.35 if luck % 2 == 1 else 0.0))
	check.call("whatever his luck and what he has learnt, still no more (%.0f)" % worst, worst > 200.0 and worst <= float(spec["budget"]) + 0.5)
	var stood := crowd.map(func(f: ValeSim.Dead) -> Vector3: return f.pos)
	sim.vigil.begin(sim)
	for i: int in 5:
		sim.vigil.keep(sim, sim.pos, Vector3.FORWARD, b, "last_sin_d")
	sim.vigil.release()
	for t: int in 90:
		for i: int in crowd.size():
			crowd[i].pos = stood[i]
			crowd[i].wait = 100000
		ArtsTest._go(sim, 1)
	var all: float = crowd.reduce(func(sum: float, f: ValeSim.Dead) -> float: return sum + f.max_hp - f.hp, 0.0)
	check.call("all of them together, on twelve, do no more than they may (%.0f of %.0f)" % [all, spec["budget"]], all > 0.0 and all <= float(spec["budget"]) + 0.5)


## Dead, or a man again: nothing of it is left hanging.
static func _ends(check: Callable) -> void:
	var got := UltimateTest._ready_with(&"last_sin", 30.0)
	var sim: ArtsSim = got[0]
	ArtsTest._go(sim, 1, {0: "ultimate"})
	ArtsTest._go(sim, sim.kit.book.art(&"last_sin_d").vigil + 10)
	var was := sim.vigil.open()
	for i: int in 2:   # the first time something of him holds on
		sim._hurt(9999.0, got[1].pos, "test")
		ArtsTest._go(sim, 90 if i == 0 and sim.phase != "dead" else 3)
	was = was and sim.phase == "dead"
	check.call("he dies in it: it is over", was and not sim.vigil.open() and sim.vigil.marks.is_empty())
	got = UltimateTest._ready_with(&"last_sin", 30.0)
	sim = got[0]
	sim.vigil.begin(sim)
	for i: int in 3:
		sim.vigil.keep(sim, sim.pos, Vector3.FORWARD, _sweep(), "last_sin_d")
	sim.vigil.release()
	ArtsTest._go(sim, 4)
	for i: int in 2:
		sim._hurt(9999.0, got[1].pos, "test")
		ArtsTest._go(sim, 90 if i == 0 and sim.phase != "dead" else 3)
	check.call("he dies with them on their way: none of them strikes any more", sim.phase == "dead" and sim.vigil.again.is_empty())


## What five Vestiges do to twelve of them, with that luck and so much more damage.
static func _crowd(b: ArtBlow, luck: int, more: float) -> float:
	var sim := ArtsTest._with(&"bonebreaker")
	sim.rng.seed = 1000 + luck
	sim.stats["damage"] += more
	var crowd: Array = []
	for i: int in 12:
		var f := ArtsTest._dummy(sim, 30.0)
		f.pos = sim.pos + Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(8.0 * i)) * 2.0
		crowd.append([f, f.pos])
	sim.vigil.begin(sim)
	for i: int in 5:
		sim.vigil.keep(sim, sim.pos, Vector3.FORWARD, b, "last_sin_d")
	sim.vigil.release()
	for t: int in 90:
		for one: Array in crowd:
			one[0].pos = one[1]
			one[0].wait = 100000
		ArtsTest._go(sim, 1)
	return crowd.reduce(func(sum: float, one: Array) -> float: return sum + one[0].max_hp - one[0].hp, 0.0)
