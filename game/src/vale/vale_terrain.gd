class_name ValeTerrain
extends HordeTerrain
## One open region: seven places joined by roads, all walkable from the first step. The places are laid out by hand in
## data/vale/rules.json (`map`); the ground between them comes from the seed. `bells` are where she rests.

var places: Array[Dictionary] = []   # {id, name, at: Vector2, r, level, foes}
var roads: Array[Array] = []         # [Vector2, Vector2, level, level]
var relic_spots: int = 0


func _init(map: Dictionary, seed_value: int) -> void:
	for p: Dictionary in map["places"]:
		places.append({"id": p["id"], "name": p["name"], "at": Vector2(p["at"][0], p["at"][1]), "r": float(p["r"]), "level": float(p["level"]), "foes": p["foes"]})
	for r: Array in map["roads"]:
		var a := place(r[0])
		var b := place(r[1])
		roads.append([a["at"], b["at"], a["level"], b["level"]])
	super(map, seed_value)


func place(id: String) -> Dictionary:
	for p: Dictionary in places:
		if p["id"] == id:
			return p
	return {}


## The place she stands in, or {}.
func place_at(p: Vector3) -> Dictionary:
	for o: Dictionary in places:
		if (o["at"] as Vector2).distance_to(Vector2(p.x, p.z)) < o["r"]:
			return o
	return {}


## How far from the middle of the nearest road, and how high the road runs there.
func road_near(at: Vector2) -> Vector2:
	var best := Vector2(INF, 0.0)
	for r: Array in roads:
		var q := Geometry2D.get_closest_point_to_segment(at, r[0], r[1])
		var d := q.distance_to(at)
		if d < best.x:
			best = Vector2(d, lerpf(r[2], r[3], smoothstep(0.18, 0.82, q.distance_to(r[0]) / (r[0] as Vector2).distance_to(r[1]))))
	return best


func _rise(at: Vector2, noise: FastNoiseLite) -> float:
	var h := 3.5 + noise.get_noise_2d(at.x * 0.55, at.y * 0.55) * 15.0 + noise.get_noise_2d(at.x * 2.0 + 300.0, at.y * 2.0) * 2.5
	var road := road_near(at)
	h = lerpf(road.y, h, smoothstep(3.5, 17.0, road.x))
	for p: Dictionary in places:
		var d := (p["at"] as Vector2).distance_to(at)
		var bumps := noise.get_noise_2d(at.x * 3.0, at.y * 3.0) * (1.6 if p["id"] in ["orchard", "graves"] else 0.0)
		h = lerpf(float(p["level"]) + bumps, h, smoothstep(float(p["r"]) * 0.72, float(p["r"]) * 1.45, d))
	return h + maxf(0.0, maxf(absf(at.x), absf(at.y)) - (half - 9.0)) * 1.7


func _lay_out(map: Dictionary, rng: RandomNumberGenerator) -> void:
	gate = grounded(Vector3(map["gate"][0], 0, map["gate"][1]))
	_chapel()
	_keep(place("keep")["at"])
	_tower(place("tower")["at"])
	for p: Dictionary in map["places"]:
		bells.append({"pos": grounded(Vector3(p["bell"][0], 0, p["bell"][1])), "charge": 0.0, "done": false, "place": p["id"]})
		for c: Array in p.get("chests", []):
			_chest(Vector3(c[0], 0, c[1]))
	_fallen(rng)
	_plant(rng)


func _chest(at: Vector3) -> void:
	var p := grounded(at)
	p.y = floor_at_any(p)
	reliquaries.append({"pos": p, "done": false})


## Highest top at a spot, before the index exists.
func floor_at_any(p: Vector3) -> float:
	var h := height(p.x, p.z)
	for b: Dictionary in blocks:
		if absf(p.x - b["pos"].x) < b["half"].x and absf(p.z - b["pos"].z) < b["half"].y:
			h = maxf(h, b["top"])
	return h


## A square fort: broken walls, two ways in, a raised yard at the back.
func _keep(at: Vector2) -> void:
	var walls: Array = [  # x, z, half x, half z, height; ways in on the south (+z) and west
		[-9.0, 14.0, 5.6, 0.9, 5.0], [9.0, 14.0, 5.6, 0.9, 5.0], [0.0, -14.0, 14.6, 0.9, 6.5], [14.0, 0.0, 0.9, 14.0, 5.5],
		[-14.0, -8.5, 0.9, 5.2, 5.5], [-14.0, 8.8, 0.9, 5.2, 4.2], [7.5, -8.6, 5.4, 4.4, 1.9], [0.6, -8.6, 1.5, 2.2, 0.95],
		[-7.5, -9.5, 2.0, 2.0, 1.3], [-6.0, 5.0, 0.8, 3.0, 1.2],
	]
	for w: Array in walls:
		_block(Vector3(at.x + w[0], 0, at.y + w[1]), Vector2(w[2], w[3]), w[4], "wall" if w[4] > 2.5 else "terrace")


## Steps wind up around the tower; the reward lies on top.
func _tower(at: Vector2) -> void:
	_block(Vector3(at.x, 0, at.y - 5.0), Vector2(3.4, 3.4), 12.6, "wall")
	var ring: Array = [[-5.4, 1.0], [-6.2, -3.6], [-6.0, -8.4], [-1.6, -10.4], [3.4, -10.2], [6.0, -7.0], [6.2, -2.4], [3.0, 0.3]]
	for i: int in ring.size():
		_block(Vector3(at.x + ring[i][0], 0, at.y + ring[i][1]), Vector2(1.75, 1.75), 1.4 * (i + 1) + 0.1, "terrace")
	var top := Vector3(at.x, 0, at.y - 5.0)
	_chest(top)


func _fallen(rng: RandomNumberGenerator) -> void:
	for i: int in 30:
		var p := _free_spot(rng, 14.0, half - 16.0, 5.0, 6.0)
		var size := Vector2(rng.randf_range(2.0, 3.8), rng.randf_range(1.1, 2.0))
		if rng.randf() < 0.5:
			size = Vector2(size.y, size.x)
		_block(p, size, rng.randf_range(1.1, 1.6), "terrace")
		if rng.randf() < 0.5:
			_block(p, size * 0.55, rng.randf_range(2.5, 3.0), "terrace")


## What grows and lies where: each place has its own look from afar.
func _plant(rng: RandomNumberGenerator) -> void:
	for r: Array in roads:  # lanterns lead from place to place
		var way: Vector2 = r[1] - r[0]
		var steps := int(way.length() / 15.0)
		for i: int in range(1, steps):
			var p: Vector2 = r[0] + way * i / steps + way.orthogonal().normalized() * (3.6 if i % 2 == 0 else -3.6)
			_stand("lantern", Vector3(p.x, 0, p.y), 0.25, 1.0, rng)
	for spec: Array in [["orchard", "tree", 46, 0.45], ["graves", "grave", 72, 0.4], ["chapel", "grave", 14, 0.4], ["rest", "grave", 12, 0.4],
			["gate", "pillar", 12, 0.6], ["tower", "rock", 12, 0.9], ["graves", "pillar", 6, 0.6]]:
		var o := place(spec[0])
		for i: int in int(spec[2]):
			var a := rng.randf() * TAU
			var d := float(o["r"]) * sqrt(rng.randf_range(0.14, 1.25))
			var p := Vector3(o["at"].x + cos(a) * d, 0, o["at"].y + sin(a) * d)
			if _clear(p, 1.6):
				_stand(spec[1], p, spec[3], rng.randf_range(0.85, 1.45), rng)
	for kind: Array in [["tree", 120, 0.45], ["grave", 60, 0.4], ["rock", 64, 0.9], ["pillar", 24, 0.6]]:
		for i: int in int(kind[1]):
			var p := Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)) * (half - 6.0)
			if _clear(p, 2.0) and place_at(p).is_empty():
				_stand(kind[0], p, kind[2], rng.randf_range(0.8, 1.6), rng)


func _stand(kind: String, p: Vector3, r: float, size: float, rng: RandomNumberGenerator) -> void:
	rounds.append({"pos": grounded(p), "r": r * (size if kind == "rock" else 1.0), "kind": kind, "turn": rng.randf() * TAU, "size": size})


func _clear(p: Vector3, room: float) -> bool:
	var flat := Vector2(p.x, p.z)
	if absf(p.x) > half - 5.0 or absf(p.z) > half - 5.0 or road_near(flat).x < 3.0 or flat.distance_to(Vector2(gate.x, gate.z)) < 14.0:
		return false
	for b: Dictionary in blocks:
		if absf(p.x - b["pos"].x) < b["half"].x + room and absf(p.z - b["pos"].z) < b["half"].y + room:
			return false
	for o: Dictionary in rounds:
		if flat.distance_to(Vector2(o["pos"].x, o["pos"].z)) < float(o["r"]) + room:
			return false
	for o: Dictionary in bells + reliquaries:
		if flat.distance_to(Vector2(o["pos"].x, o["pos"].z)) < 4.0:
			return false
	return true


func _free_spot(rng: RandomNumberGenerator, _from: float, to: float, room: float, _apart: float) -> Vector3:
	for tries: int in 80:
		var p := Vector3(rng.randf_range(-to, to), 0, rng.randf_range(-to, to))
		if _clear(p, room) and road_near(Vector2(p.x, p.z)).x > 7.0 and (place_at(p).is_empty() or place_at(p)["id"] in ["orchard", "graves"]):
			return grounded(p)
	return grounded(Vector3(to, 0, to))
