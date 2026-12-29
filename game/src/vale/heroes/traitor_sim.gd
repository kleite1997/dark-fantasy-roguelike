class_name TraitorSim
extends HeroSim
## The Traitor. Every blow leaves one of eleven swords in whoever it hits. Heavy tears all of them out at once: the more
## there are in one body, the worse it is. Dodging through someone tears out theirs. Hand-estimated.

const SWORDS: int = 11
const FLY: int = 15

class Blade:
	var where: String = "back"    # back, foe, ground, flying
	var foe: Dead
	var at: Vector3               # in the foe: offset in its own space; on the ground: place
	var lean: float = 0.0
	var way: float = 0.0
	var t: int = 0

var blades: Array[Blade] = []


func _init(seed_value: int, owned: Array[String] = []) -> void:
	super(seed_value, owned)
	(rules["player"]["light"] as Dictionary).merge({"length": 24, "hit": 7, "next": 14, "reach": 2.3, "lunge": 13.0, "damage": 15, "stamina": 6}, true)
	(rules["player"]["heavy"] as Dictionary).merge({"length": 48, "hit": 22, "next": 40, "lunge": 0.0, "stamina": 24}, true)
	for i: int in SWORDS:
		blades.append(Blade.new())


func on_back() -> int:
	return blades.filter(func(b: Blade) -> bool: return b.where == "back").size()


func inside(f: Foe) -> Array:
	return blades.filter(func(b: Blade) -> bool: return b.where == "foe" and b.foe == f)


func _reap(heavy: bool) -> void:
	if heavy:
		_tear(blades.filter(func(b: Blade) -> bool: return b.where in ["foe", "ground"]))
		return
	var f := _first(float(rules["player"]["light"]["reach"]), 2.2)
	var next: int = blades.find_custom(func(b: Blade) -> bool: return b.where == "back")
	if f == null:
		events.append({"e": "whiff", "pos": pos})
		return
	_strike(f, float(rules["player"]["light"]["damage"]) if next >= 0 else 6.0, action_face * 2.0, "light")
	_shake(f, 9.0)
	if next < 0:
		return
	var b := blades[next]
	b.where = "foe"
	b.foe = f
	b.way = atan2(-action_face.x, -action_face.z) - atan2(f.face.x, f.face.y) + rng.randf_range(-0.7, 0.7)
	b.lean = rng.randf_range(0.5, 1.15)
	b.at = Vector3(0, rng.randf_range(0.95, 1.45) * (1.15 if f.kind == "bearer" else 1.0), 0)
	events.append({"e": "left_in", "pos": f.pos + Vector3.UP * b.at.y, "n": inside(f).size()})
	if f.dead:
		_fall(b)


func _slay(f: Foe, push: Vector3) -> void:
	for b: Blade in inside(f):
		_fall(b)
	super(f, push)


## Whoever it was in is gone: it stands in the ground there.
func _fall(b: Blade) -> void:
	b.where = "ground"
	b.at = terrain.grounded(b.foe.pos + Vector3(rng.randf_range(-0.6, 0.6), 0, rng.randf_range(-0.6, 0.6)))
	b.foe = null


func _tear(out: Array) -> void:
	if out.is_empty():
		return
	var counts := {}
	for b: Blade in out:
		if b.where == "foe":
			counts[b.foe] = int(counts.get(b.foe, 0)) + 1
			b.at = b.foe.pos + Vector3.UP * b.at.y
		b.where = "flying"
		b.t = 0
	for f: Dead in counts:
		var n: int = counts[f]
		events.append({"e": "torn", "pos": f.pos, "n": n})
		for b: Blade in out:
			if b.foe == f:
				b.foe = null
		_strike(f, 15.0 * n * (1.0 + 0.14 * n), (pos - f.pos).normalized() * 6.0, "tear")
		_shake(f, 22.0 * n)
	events.append({"e": "all_torn", "pos": pos, "n": out.size(), "bodies": counts.size()})


func _move(stick: Vector2) -> void:
	super(stick)
	if dash_t > 0:
		for f: Foe in around(pos, 1.5):
			if not inside(f).is_empty():
				_tear(inside(f))


func _act() -> void:
	super()
	stats["speed"] = 1.0 + 0.014 * (SWORDS - on_back())
	for b: Blade in blades:
		if b.where == "flying":
			b.t += 1
			if b.t >= FLY + blades.find(b) % 4:
				b.where = "back"
				events.append({"e": "home", "pos": pos})


func _hurt(amount: float, from: Vector3, source: String) -> bool:
	return super(amount * (1.0 + 0.05 * (SWORDS - on_back())), from, source)
