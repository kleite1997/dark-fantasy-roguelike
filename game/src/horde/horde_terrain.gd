class_name HordeTerrain
extends RefCounted
## The parish at night: a walkable height field plus blocks to climb, round things to walk around, and the places of
## interest. Built from a seed; knows nothing about drawing (see HordeSet), so the simulation runs headless.

var half: float
var cell: float
var n: int  # vertices per side
var heights: PackedFloat32Array
## Things with a flat top: {pos (centre of the foot), half: Vector2, top, base, kind}. Axis aligned.
var blocks: Array[Dictionary] = []
## Things to walk around: {pos, r, kind, turn, size}.
var rounds: Array[Dictionary] = []
var bells: Array[Dictionary] = []        # {pos, charge, done}
var reliquaries: Array[Dictionary] = []  # {pos, done}
var gate: Vector3
var _buckets: Dictionary = {}

const BUCKET: float = 6.0


func _init(map: Dictionary, seed_value: int) -> void:
	half = map["half"]
	cell = map["cell"]
	n = int(half * 2.0 / cell) + 1
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.026
	noise.fractal_octaves = 2
	heights.resize(n * n)
	for z: int in n:
		for x: int in n:
			var at := Vector2(x, z) * cell - Vector2(half, half)
			heights[z * n + x] = _rise(at, noise)
	_lay_out(map, rng)
	_index()


func _rise(at: Vector2, noise: FastNoiseLite) -> float:
	var h := noise.get_noise_2d(at.x, at.y) * 7.0
	h *= smoothstep(9.0, 24.0, at.length())  # the chapel yard is flat
	return h + maxf(0.0, maxf(absf(at.x), absf(at.y)) - (half - 7.0)) * 1.5  # the valley walls


func _lay_out(map: Dictionary, rng: RandomNumberGenerator) -> void:
	var angle := rng.randf() * TAU
	gate = grounded(Vector3(cos(angle), 0, sin(angle)) * (half - 17.0))
	_chapel()
	_ruins(rng)
	for i: int in int(map["bells"]):
		var p := _free_spot(rng, 16.0, half - 12.0, 5.0, 14.0)
		bells.append({"pos": p, "charge": 0.0, "done": false})
	for i: int in int(map["reliquaries"]):
		reliquaries.append({"pos": _free_spot(rng, 11.0, half - 10.0, 3.0, 9.0), "done": false})
	_scatter(rng)


## Height of the open ground, on the very triangles that are drawn.
func height(x: float, z: float) -> float:
	var fx := clampf((x + half) / cell, 0.0, n - 1.001)
	var fz := clampf((z + half) / cell, 0.0, n - 1.001)
	var ix := int(fx)
	var iz := int(fz)
	fx -= ix
	fz -= iz
	var i := iz * n + ix
	var a := heights[i]
	var d := heights[i + n + 1]
	if fx >= fz:
		var b := heights[i + 1]
		return a + (b - a) * fx + (d - b) * fz
	var c := heights[i + n]
	return a + (d - c) * fx + (c - a) * fz


func grounded(p: Vector3) -> Vector3:
	return Vector3(p.x, height(p.x, p.z), p.z)


func slope(x: float, z: float) -> Vector2:
	return Vector2(height(x + 0.4, z) - height(x - 0.4, z), height(x, z + 0.4) - height(x, z - 0.4)) / 0.8


## Ground under someone whose feet are at `feet`: blocks count once they can be stepped on.
func floor_at(p: Vector3, feet: float, step: float) -> float:
	var h := height(p.x, p.z)
	for b: Dictionary in _near(p, 0):
		if absf(p.x - b["pos"].x) < b["half"].x + 0.15 and absf(p.z - b["pos"].z) < b["half"].y + 0.15 and b["top"] <= feet + step:
			h = maxf(h, b["top"])
	return h


## Moves someone out of walls and pillars. With `climb`, blocks are no obstacle (the dead clamber over them).
func push_out(p: Vector3, r: float, step: float, climb: bool) -> Vector3:
	if not climb:
		for b: Dictionary in _near(p, 0):
			if b["top"] <= p.y + step or b["base"] > p.y + 1.6:
				continue
			var hx: float = b["half"].x + r
			var hz: float = b["half"].y + r
			var dx: float = p.x - b["pos"].x
			var dz: float = p.z - b["pos"].z
			if absf(dx) < hx and absf(dz) < hz:
				if hx - absf(dx) < hz - absf(dz):
					p.x = b["pos"].x + hx * (1.0 if dx >= 0.0 else -1.0)
				else:
					p.z = b["pos"].z + hz * (1.0 if dz >= 0.0 else -1.0)
	for o: Dictionary in _near(p, 1):
		var d := Vector2(p.x - o["pos"].x, p.z - o["pos"].z)
		var reach: float = o["r"] + r
		if d.length_squared() < reach * reach and p.y < o["pos"].y + 3.0:
			d = d.normalized() * reach if d.length_squared() > 0.0001 else Vector2(reach, 0)
			p.x = o["pos"].x + d.x
			p.z = o["pos"].z + d.y
	var edge := half - 4.5
	p.x = clampf(p.x, -edge, edge)
	p.z = clampf(p.z, -edge, edge)
	return p


func _chapel() -> void:
	var walls: Array = [  # x, z, half x, half z, height
		[-6.5, 0.0, 0.6, 6.5, 2.6], [6.5, -3.5, 0.6, 3.0, 2.6], [6.5, 5.2, 0.6, 1.4, 1.6], [-4.2, -7.0, 2.6, 0.6, 3.4],
		[4.2, -7.0, 2.6, 0.6, 1.5], [0.0, -4.6, 2.0, 1.2, 0.5], [0.0, -5.0, 1.0, 0.6, 1.0],
	]
	for w: Array in walls:
		_block(Vector3(w[0], 0, w[1]), Vector2(w[2], w[3]), w[4], "wall")


func _ruins(rng: RandomNumberGenerator) -> void:
	for i: int in 16:
		var p := _free_spot(rng, 14.0, half - 13.0, 5.0, 0.0)
		var wide := rng.randf() < 0.5
		var size := Vector2(rng.randf_range(2.0, 3.6), rng.randf_range(1.2, 2.2))
		if wide:
			size = Vector2(size.y, size.x)
		_block(p, size, rng.randf_range(1.2, 1.7), "terrace")
		if rng.randf() < 0.65:  # a second storey: jump twice, get a view
			_block(p, size * 0.55, rng.randf_range(2.7, 3.1), "terrace")


func _scatter(rng: RandomNumberGenerator) -> void:
	for kind: Array in [["tree", 74, 0.45], ["grave", 90, 0.4], ["rock", 34, 0.9], ["pillar", 22, 0.6], ["lantern", 26, 0.25]]:
		for i: int in int(kind[1]):
			var p := _free_spot(rng, 9.0, half - 5.0, 2.2, 0.0)
			var size := rng.randf_range(0.8, 1.35)
			rounds.append({"pos": p, "r": float(kind[2]) * (size if kind[0] == "rock" else 1.0), "kind": kind[0], "turn": rng.randf() * TAU, "size": size})


func _block(p: Vector3, half_size: Vector2, tall: float, kind: String) -> void:
	var low := INF
	var high := -INF
	for sx: float in [-1.0, 0.0, 1.0]:
		for sz: float in [-1.0, 0.0, 1.0]:
			var h := height(p.x + sx * half_size.x, p.z + sz * half_size.y)
			low = minf(low, h)
			high = maxf(high, h)
	blocks.append({"pos": Vector3(p.x, low, p.z), "half": half_size, "top": height(p.x, p.z) + tall, "base": low - 0.6, "kind": kind})


## A spot away from what is already there; `apart` also keeps the places of interest away from each other.
func _free_spot(rng: RandomNumberGenerator, from: float, to: float, room: float, apart: float) -> Vector3:
	var p := Vector3.ZERO
	for tries: int in 60:
		p = Vector3(rng.randf_range(-to, to), 0, rng.randf_range(-to, to))
		if Vector2(p.x, p.z).length() < from or p.distance_to(Vector3(gate.x, 0, gate.z)) < 7.0 + room:
			continue
		var ok := true
		for b: Dictionary in blocks:
			ok = ok and (absf(p.x - b["pos"].x) > b["half"].x + room or absf(p.z - b["pos"].z) > b["half"].y + room)
		for o: Dictionary in rounds:
			ok = ok and Vector2(p.x - o["pos"].x, p.z - o["pos"].z).length() > float(o["r"]) + minf(room, 2.2)
		for o: Dictionary in bells + reliquaries:
			ok = ok and Vector2(p.x - o["pos"].x, p.z - o["pos"].z).length() > maxf(apart, 4.0)
		if ok:
			break
	return grounded(p)


func _index() -> void:
	for which: int in 2:
		for o: Dictionary in ([blocks, rounds][which] as Array):
			var reach: Vector2 = o["half"] if which == 0 else Vector2(o["r"], o["r"])
			reach += Vector2(2.5, 2.5)
			for z: int in range(floori((o["pos"].z - reach.y) / BUCKET), floori((o["pos"].z + reach.y) / BUCKET) + 1):
				for x: int in range(floori((o["pos"].x - reach.x) / BUCKET), floori((o["pos"].x + reach.x) / BUCKET) + 1):
					var key := Vector3i(x, z, which)
					if not _buckets.has(key):
						_buckets[key] = []
					(_buckets[key] as Array).append(o)


func _near(p: Vector3, which: int) -> Array:
	return _buckets.get(Vector3i(floori(p.x / BUCKET), floori(p.z / BUCKET), which), [])
