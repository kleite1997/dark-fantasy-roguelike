class_name WildTest
extends RefCounted
## The wolf's later arts: the Rend that a missed blow opens, the instinct that goes on as long as blows land, the hunt from one to
## the next, and the blow that takes the footing of the great ones.

const NEW: Array[StringName] = [&"predators_rend", &"rend_bite", &"wild_hunt", &"hunt_run", &"hunt_rake", &"bonebreaker"]


static func run(check: Callable) -> void:
	_rend(check)
	_instinct(check)
	_hunt(check)
	_bones(check)
	CalledTest._walls(check, NEW, &"bonebreaker", "wild")
	CalledTest._crowds(check, NEW, &"bonebreaker", "wild")
	CalledTest._broken_off(check, NEW, &"bonebreaker", "wild")


static func _open(away: float = 1.7, state: String = "recover") -> Array:
	var sim := ArtsTest._with(&"bonebreaker")
	var f := ArtsTest._dummy(sim, away)
	f.blow = sim.rules["foes"]["husk"]["blows"][0]
	sim._to(f, state)
	f.stays = 60
	return [sim, f]


static func _rend(check: Callable) -> void:
	for state: String in ["recover", "broken", "parried"]:
		var got := _open(1.7, state)
		var seen := CalledTest._hold(got[0], 14, {1: "light"})
		check.call("wild: light on someone who is %s is the Rend, and it is there in a dozen ticks" % state, seen.keys() == [&"predators_rend"] and got[1].hp < got[1].max_hp)
	var ready := _open(1.7, "hunt")
	check.call("wild: on someone who is not, light is what it was", CalledTest._hold(ready[0], 14, {1: "light"}).is_empty() and ready[0].action == "attack")
	var far := _open(3.4)
	check.call("wild: nor from far off", CalledTest._hold(far[0], 14, {1: "light"}).is_empty())
	var bites: Array[bool] = []
	for grade: int in [1, 2]:
		var got := _open()
		got[0].kit.known[&"predators_rend"] = grade
		bites.append(CalledTest._hold(got[0], 30, {1: "light", 17: "light"}).has(&"rend_bite"))
	check.call("wild: the jaws come with the second grade %s" % [bites], bites == [false, true])
	var missed := _open(2.0)
	CalledTest._hold(missed[0], 3, {1: "light"})
	(missed[1] as ValeSim.Dead).pos += Vector3(6, 0, 0)
	check.call("wild: and only if the claw met him", not CalledTest._hold(missed[0], 26, {15: "light"}).has(&"rend_bite"))


## So many blows of his that land on someone, `apart` ticks from each other.
static func _lands(sim: ArtsSim, f: ValeSim.Dead, n: int, apart: int = 20) -> void:
	for i: int in n:
		ArtsTest._go(sim, apart)
		sim._strike(f, 10.0, Vector3.ZERO, "light")


static func _instinct(check: Callable) -> void:
	var got := _open()
	var sim: ArtsSim = got[0]
	_lands(sim, got[1], 3)
	var before := sim.instinct
	_lands(sim, got[1], 1)
	check.call("wild: four blows in a row wake the instinct, three do not", before == 0 and sim.instinct > 0)
	var slow := _open()
	_lands(slow[0], slow[1], 6, 100)
	check.call("wild: who waits between them does not wake it", slow[0].instinct == 0)
	var sweep := _open()
	for i: int in 6:
		sweep[0]._strike(ArtsTest._dummy(sweep[0], 1.6), 10.0, Vector3.ZERO, "light")
	check.call("wild: one swing through six of them is one blow", sweep[0].instinct == 0)
	var ran := 0
	while sim.instinct > 0 and ran < 900:
		ArtsTest._go(sim, 1)
		ran += 1
	check.call("wild: without another blow it is over in two seconds (%d ticks)" % ran, absi(ran - ArtsSim.INSTINCT.x) <= 2)
	_lands(sim, got[1], 5)
	check.call("wild: and does not come back at once", sim.instinct == 0)
	var fed := _open()
	_lands(fed[0], fed[1], 4)
	var most := 0
	while fed[0].instinct > 0 and most < 1200:
		_lands(fed[0], fed[1], 1, 30)
		most += 30
	check.call("wild: fed without a pause it lasts ten seconds and no more (%d ticks)" % most, most >= 570 and most <= 660)
	var goes: Array[bool] = []
	for awake: bool in [false, true]:
		var one := ArtsTest._with(&"bonebreaker")
		one.instinct = 100 if awake else 0
		goes.append(CalledTest._hold(one, 40, {1: "light", 12: "art1"}).get(&"bonebreaker", 99) < 16)
	check.call("wild: while it lasts a blow that met nobody still goes on into an art %s" % [goes], goes == [false, true])
	var hard := _open()
	hard[0].instinct = 100
	hard[0]._hurt(ArtsSim.WAKES + 4.0, hard[1].pos, "test")
	check.call("wild: one hard blow ends it", hard[0].instinct == 0)
	var kills: Array[bool] = []
	for grade: int in [1, 2]:
		var one := ArtsTest._with(&"bonebreaker")
		one.kit.known[&"carnivores_instinct"] = grade
		one.instinct = 100
		one.blunt[&"earthbreaker"] = Vector2i(3, 500)
		one._strike(ReeveTest._foe(one, 1.6), 9999.0, Vector3.ZERO, "light")
		kills.append(not one.blunt.has(&"earthbreaker"))
	check.call("wild: from the second grade whoever falls gives the arts back %s" % [kills], kills == [false, true])


static func _hunt(check: Callable) -> void:
	var sim := ArtsTest._with(&"wild_hunt")
	var a := ArtsTest._dummy(sim, 5.0)
	var b := ArtsTest._dummy(sim, 6.0, 4.0)
	for f: ValeSim.Dead in [a, b]:
		sim._to(f, "hunt")
	var hits: Array = []
	var fastest := 0.0
	var turned := 0.0
	for t: int in 190:
		var was := sim.pos
		var face := sim.facing
		for f: ValeSim.Dead in [a, b]:
			f.wait = 60
		sim.step(Vector2.ZERO, [{"do": "art1"}] if t == 1 or t % 4 == 0 and sim.doing.art != null and sim.doing.art.id == &"hunt_rake" and sim.action_t > 13 else [])
		fastest = maxf(fastest, sim._flat(was, sim.pos))
		turned = maxf(turned, face.angle_to(sim.facing))
		for e: Dictionary in ArtsTest._named(sim.events, "hit"):
			hits.append(e.get("id", e.get("foe")))
		sim.events.clear()
	check.call("wild: the hunt rakes the first, then the other, then the first again (%d hits, %.0f and %.0f)" % [hits.size(), a.max_hp - a.hp, b.max_hp - b.hp], a.hp < a.max_hp and b.hp < b.max_hp)
	check.call("wild: running, never faster than %.2f m in a tick, never round faster than %.0f degrees" % [fastest, rad_to_deg(turned)], fastest < 0.30 and turned < 0.2)
	var runs: Array[int] = []
	for grade: int in [1, 2]:
		var one := ArtsTest._with(&"wild_hunt")
		one.kit.known[&"wild_hunt"] = grade
		var f := ArtsTest._dummy(one, 4.0)
		var n := 0
		for t: int in 420:
			one.stamina = 100.0
			one._to(f, "hunt")
			n += int(CalledTest._hold(one, 1, {0: "art1"} if t == 1 or one.doing.art != null and one.doing.art.id == &"hunt_rake" else {}).has(&"hunt_rake"))
		runs.append(n)
	check.call("wild: it goes for two more, then three %s" % [runs], runs == [3, 4])
	var wall := ArtsTest._with(&"wild_hunt", [[0.0, -4.0, 5.0, 0.3, 4.0]])
	var f := ArtsTest._dummy(wall, 6.0)
	wall._to(f, "hunt")
	ArtsTest._go(wall, 120, {1: "art1"})
	check.call("wild: stone it only runs into", f.hp == f.max_hp and wall.action == "")


static func _bones(check: Callable) -> void:
	var takes: Array[float] = []
	for kind: String in ["husk", "warden"]:
		var sim := ArtsTest._with(&"bonebreaker")
		var f := ReeveTest._foe(sim, 2.2, 0.0, kind)
		f.hp = 5000.0
		f.max_hp = 5000.0
		var held := f.poise
		var broke := false
		for t: int in 50:
			sim.step(Vector2.ZERO, [{"do": "art1"}] if t == 1 else [])
			broke = broke or f.state == "broken"
			if f.hp < f.max_hp and takes.size() < (1 if kind == "husk" else 2):
				takes.append(held if broke else held - f.poise)
		check.call("wild: Bonebreaker takes %.0f of the footing of a %s (it had %.0f) and little blood (%.0f)" % [takes[-1] if not takes.is_empty() else 0.0, kind, held, f.max_hp - f.hp], f.max_hp - f.hp < 110.0 and (broke if kind == "husk" else takes.size() == 2 and takes[1] > 120.0))
	var stands: Array[bool] = []
	for grade: int in [1, 2]:
		var held := ArtsTest._with(&"bonebreaker")
		held.kit.known[&"bonebreaker"] = grade
		CalledTest._hold(held, 22, {1: "art1"})
		held._hurt(12.0, held.pos + Vector3(0, 0, 2), "test")
		stands.append(held.action == "art")
	check.call("wild: from the second grade a small blow does not stop it once it turns %s" % [stands], stands == [false, true])
