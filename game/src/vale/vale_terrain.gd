class_name ValeTerrain
extends HordeTerrain
## One open region: seven places joined by roads, all walkable from the first step. The places are laid out by hand in
## data/vale/rules.json (`map`); the ground between them comes from the seed. `bells` are where she rests.

var places: Array[Dictionary] = []   # {id, name, at: Vector2, r, level, foes}
var roads: Array[Array] = []         # [Vector2, Vector2, level, level]
var relic_spots: int = 0
## Solid, but drawn by ValeSet as part of something larger: the chapel front, the gate, bell posts, buttresses. Same shape as
## `blocks` and `rounds`. tests/wall_audit.gd says whether anything drawn is still missing here.
var solids: Array[Dictionary] = []
var posts: Array[Dictionary] = []

const STRIDE: float = 0.2      # metres between two looks at the walls: less than half the thinnest thing in the Vale
const HEAD: float = 1.6        # what starts higher than this over his feet he passes under
const CHEST: float = 1.25      # the height at which blows and looks are stopped by stone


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


const HEEL: float = 0.30      # of a foot, behind the ankle
const BROAD: float = 0.05     # metres: half its width
const CLEAR: float = 0.02     # from a step it does not stand on
const TIP: float = 0.03       # and this much more in front, where the toes go when the heel comes up
const EDGE: float = 0.06      # metres of it that have to be on a step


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
	_bodies()


# --- what is solid without being a block of its own --------------------------------------------------

## Everything ValeSet builds by hand, at the size it is drawn. Added last, so the seed gives the same world as before.
func _bodies() -> void:
	_buttressed()
	# the chapel front: two towers, and the great door between them
	for x: float in [-6.4, 6.4]:
		_raised(Vector3(x, 0, -10.4), Vector2(1.85, 1.85), 11.0)
	for side: float in [-1.0, 1.0]:
		_raised(Vector3(side * 3.1, 0, -10.4), Vector2(1.2, 0.8), 9.0)
		_raised(Vector3(side * 2.45, 0, -9.3), Vector2(0.62, 0.55), 6.0)
	for x: float in [-5.0, 3.8]:   # the fire baskets at the door
		_post(grounded(Vector3(x, 0, -5.6)), 0.34, 1.9)
	# the bell gate
	for side: float in [-1.0, 1.0]:
		_raised(gate + Vector3(side * 5.8, 0, -3.0), Vector2(1.5, 1.5), 16.0)
		_raised(gate + Vector3(side * 3.35, 0, -3.0), Vector2(1.15, 0.9), 10.0)
		_raised(gate + Vector3(side * 2.6, 0, -2.0), Vector2(0.6, 0.3), 8.0)
	var keep: Vector2 = place("keep")["at"]
	for c: Array in [[-14, 14, 9.5], [14, 14, 12.0], [14, -14, 17.0], [-14, -14, 8.0]]:
		_post(Vector3(keep.x + c[0], 0, keep.y + c[1]), 2.8, c[2])
	for side: float in [-1.0, 1.0]:
		_raised(Vector3(keep.x + side * 3.25, 0, keep.y + 14.0), Vector2(0.85, 0.8), 7.0)
	var rest: Vector2 = place("rest")["at"]
	_raised(Vector3(rest.x, 0, rest.y + 14.0), Vector2(4.5, 1.1), 6.0)
	var lost: Vector2 = place("graves")["at"]
	for i: int in 4:   # the drowned nave stands askew: each foot of an arch is two round posts
		for side: float in [-1.0, 1.0]:
			for off: float in [1.95, 2.35]:
				var foot := Vector3(side * off, 0, 0).rotated(Vector3.UP, 0.5)
				_post(Vector3(lost.x - 9.0 + i * 5.2, 0, lost.y - 10.0 - i * 2.8) + foot, 0.5, 7.0)
	for g: Dictionary in gallows():
		_post(g["pos"], 0.2, 5.0)
	for b: Dictionary in bells:
		var o: Vector3 = b["pos"]
		_solid(o, Vector2(2.1, 1.3), o.y - 3.0, o.y + 0.2)
		for side: float in [-1.0, 1.0]:
			_solid(o + Vector3(side * 1.25, 0, 0), Vector2(0.39, 0.43), o.y - 3.0, o.y + 3.2)
		_post(o + Vector3(2.4, 0, 1.4), 0.3, 1.2)
	for r: Dictionary in reliquaries:
		_post(r["pos"], 0.62, 1.1)
	for o: Dictionary in rounds:   # half a pillar, lying where it fell
		if o["kind"] == "pillar" and absi(hash(o["pos"])) % 3 != 0:
			var turn := Basis.from_euler(Vector3(1.5, absi(hash(o["pos"])) % 6, 0.1))
			for k: float in [0.25, 0.85, 1.45]:
				var p: Vector3 = o["pos"] + (Vector3(1.0, 0.3, 0.4) + turn * Vector3(0, k, 0)).rotated(Vector3.UP, o["turn"])
				_post(p, 0.36, 0.7)


## The buttresses ValeSet puts against high walls.
func _buttressed() -> void:
	var walls: Array[Dictionary] = blocks.filter(func(b: Dictionary) -> bool: return b["kind"] == "wall")
	for b: Dictionary in walls:
		for at: float in buttresses(b):
			var along: bool = b["half"].x >= b["half"].y
			var thin := minf(b["half"].x, b["half"].y) + 0.5
			var o: Vector3 = b["pos"] + (Vector3(at, 0, 0) if along else Vector3(0, 0, -at))
			_solid(o, Vector2(0.375, thin) if along else Vector2(thin, 0.375), b["base"], b["base"] + (b["top"] - b["base"]) * 0.66)


## Where the buttresses of a wall stand along it. ValeSet draws them there.
static func buttresses(b: Dictionary) -> Array[float]:
	var out: Array[float] = []
	if b["top"] - b["base"] < 2.0:
		return out
	var long: float = maxf(b["half"].x, b["half"].y)
	var n := int(long / 2.2)
	for i: int in n:
		out.append((i + 0.5) / n * long * 2.0 - long)
	return out


func gallows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var o: Vector2 = place("orchard")["at"]
	for i: int in 9:
		var a := i * 2.4
		out.append({"pos": grounded(Vector3(o.x + sin(a) * (5.0 + i * 1.6), 0, o.y + cos(a) * (5.0 + i * 1.6))), "turn": a * 1.7})
	return out


func _solid(at: Vector3, half_size: Vector2, base: float, top: float) -> void:
	solids.append({"pos": Vector3(at.x, base, at.z), "half": half_size, "top": top, "base": base, "kind": "solid"})


func _raised(at: Vector3, half_size: Vector2, tall: float) -> void:
	var h := height(at.x, at.z)
	_solid(at, half_size, h - 1.5, h + tall)


func _post(at: Vector3, r: float, tall: float) -> void:
	var foot := at if at.y != 0.0 else grounded(at)
	posts.append({"pos": foot, "r": r, "tall": tall, "kind": "post"})


func _index() -> void:
	super()
	var drawn := [blocks, rounds]
	blocks = solids
	rounds = posts
	super()
	blocks = drawn[0]
	rounds = drawn[1]


# --- the one rule for everything that moves ----------------------------------------------------------

## How deep a body stands in whatever holds it worst here, and the way out: {deep, out, curved}. Corners are round, so he slides off them.
func _worst(p: Vector3, r: float, step: float) -> Dictionary:
	var deep := 0.0005
	var out := Vector3.ZERO
	var curved := false      # a post or a corner: there is a way round it
	for b: Dictionary in _near(p, 0):
		if b["top"] <= p.y + step or b["base"] > p.y + HEAD:
			continue
		var d := Vector2(p.x - b["pos"].x, p.z - b["pos"].z)
		var h: Vector2 = b["half"]
		var edge := d.clamp(-h, h)
		var gap := d - edge
		var push: Vector2
		var much: float
		if gap != Vector2.ZERO:
			much = r - gap.length()
			push = gap.normalized()
		elif h.x - absf(d.x) < h.y - absf(d.y):
			much = r + h.x - absf(d.x)
			push = Vector2(1.0 if d.x >= 0.0 else -1.0, 0)
		else:
			much = r + h.y - absf(d.y)
			push = Vector2(0, 1.0 if d.y >= 0.0 else -1.0)
		if much > deep:
			deep = much
			out = Vector3(push.x, 0, push.y)
			curved = gap.x != 0.0 and gap.y != 0.0
	for o: Dictionary in _near(p, 1):
		if p.y + step >= o["pos"].y + float(o.get("tall", 3.0)):
			continue
		var d := Vector2(p.x - o["pos"].x, p.z - o["pos"].z)
		var much: float = o["r"] + r - d.length()
		if much > deep:
			deep = much
			out = Vector3(d.x, 0, d.y).normalized() if d != Vector2.ZERO else Vector3.RIGHT
			curved = true
	return {"deep": deep if out != Vector3.ZERO else 0.0, "out": out, "curved": curved}


func fits(p: Vector3, r: float, step: float) -> bool:
	return _worst(p, r, step)["deep"] < 0.01


## Out of whatever he stands in. Several looks, because the way out of one wall can lead into the next.
func push_out(p: Vector3, r: float, step: float, climb: bool) -> Vector3:
	if climb:
		return super(p, r, step, climb)
	for i: int in 8:
		var w := _worst(p, r, step)
		if w["deep"] <= 0.0:
			break
		p += w["out"] * (w["deep"] + 0.001)
	var edge := half - 4.5
	return Vector3(clampf(p.x, -edge, edge), p.y, clampf(p.z, -edge, edge))


## Carries a body from where it stands along `by`, in steps too short to miss a wall, sliding along what it meets. It never
## ends somewhere it does not fit unless it began there. With `walks`, its feet follow the ground up as it goes.
func travel(from: Vector3, by: Vector3, r: float, step: float, walks: bool = true) -> Vector3:
	var flat := Vector3(by.x, 0, by.z)
	var n := maxi(1, ceili(flat.length() / STRIDE))
	var p := from
	for i: int in n:
		var bit := flat / n
		var met := _worst(p + bit, r, step)
		if met["curved"] and met["out"].dot(bit) < -0.7 * bit.length():   # head on into a post: he would stick to it, so he is led round
			bit += (bit - met["out"] * bit.dot(met["out"])).normalized() * bit.length() * 0.6
		var next := push_out(p + bit, r, step, false)
		if not fits(next, r, step) and fits(p, r, step):   # wedged: here is as far as it goes
			break
		if walks:
			next.y = maxf(next.y, floor_at(next, next.y, step))
		p = next
	return Vector3(p.x, p.y if walks else from.y, p.z)


## Nothing solid between two places, at the height of a chest over each. Graves, rocks, bare trees and lanterns do not count.
func clear(a: Vector3, b: Vector3, over: float = CHEST) -> bool:
	return stopped_at(a, b, over) >= 1.0


## How far along the way from a to b, 0 to 1, the first stone stands; 1 when the way is free. Narrower things than `wide`
## (metres, the longer side) are looked past.
func stopped_at(a: Vector3, b: Vector3, over: float = CHEST, wide: float = 0.0) -> float:
	var from := a + Vector3.UP * over
	var way := b - a
	var least := 1.0
	var steps := maxi(1, ceili(Vector2(way.x, way.z).length() / 2.0))
	for i: int in steps + 1:
		var at := from + way * i / steps
		for o: Dictionary in _near(at, 0):
			var box := AABB(Vector3(o["pos"].x - o["half"].x, o["base"], o["pos"].z - o["half"].y), Vector3(o["half"].x * 2.0, o["top"] - o["base"], o["half"].y * 2.0))
			if maxf(o["half"].x, o["half"].y) * 2.0 < wide or box.has_point(from):
				continue
			var hit: Variant = box.intersects_segment(from, from + way)
			if hit != null:
				least = minf(least, ((hit as Vector3) - from).length() / maxf(way.length(), 0.001))
		for o: Dictionary in _near(at, 1):
			if o["r"] < 0.5 or o["r"] * 2.0 < wide or o["kind"] not in ["pillar", "post"] or minf(at.y, from.y) > o["pos"].y + float(o.get("tall", 2.4)):
				continue
			var k := Geometry2D.segment_intersects_circle(Vector2(from.x, from.z), Vector2(b.x, b.z), Vector2(o["pos"].x, o["pos"].z), o["r"] * 0.85)
			if k >= 0.0:
				least = minf(least, k)
	return least


## The same spot on whatever carries someone who stands at that height: a step, a terrace, or the bare ground.
func on_top(p: Vector3, step: float = 1.0) -> Vector3:
	return Vector3(p.x, floor_at(p, p.y, step), p.z)


## What a sole finds here: [how high, which way is up, how far it has to move to stand well,
## how high it has to be to touch nothing]. `forward` goes from the ankle to the
## tip of the foot. Blocks count at their real size. A foot that has only its edge over a step is moved off it, one with
## more is moved on, so that none stands on nothing. Tops above `reach` are walls.
func footing(p: Vector3, forward: Vector3, reach: float) -> Array:
	var h := height(p.x, p.z)
	var up := slope(p.x, p.z)
	var ahead := forward.normalized()
	if forward != Vector3.ZERO:      # where the ground bends under it, a sole lies on heel and tip, and not in the fold
		var tip := height(p.x + forward.x, p.z + forward.z)
		var heel := height(p.x - forward.x * HEEL, p.z - forward.z * HEEL)
		var along := Vector2(ahead.x, ahead.z)
		var rises := up.dot(along) * forward.length()
		var folds := smoothstep(0.004, 0.02, maxf(tip - h - rises, heel - h + rises * HEEL))
		if folds > 0.0:
			up += along * ((tip - heel) / (1.0 + HEEL) - rises) / forward.length() * folds
			h += maxf(0.0, lerpf(heel, tip, HEEL / (1.0 + HEEL)) - h) * folds
	var normal := Vector3(-up.x, 1.0, -up.y).normalized()
	var moves := Vector3.ZERO
	var over := h
	var side := Vector3(forward.z, 0, -forward.x).normalized() * BROAD
	for b: Dictionary in _near(p, 0):
		if b["top"] > reach or b["top"] <= h:
			continue
		var d := Vector3(p.x - b["pos"].x, 0, p.z - b["pos"].z)
		var on := -CLEAR - TIP       # how far the point of the sole that is deepest in lies from the edge
		var out := Vector3.ZERO
		for bit: Vector3 in [Vector3.ZERO, forward + side, forward - side, side - forward * HEEL, -side - forward * HEEL]:
			var q := d + bit
			var in_x: float = b["half"].x - absf(q.x)
			var in_z: float = b["half"].y - absf(q.z)
			if minf(in_x, in_z) > on:
				on = minf(in_x, in_z)
				out = Vector3(signf(q.x), 0, 0) if in_x < in_z else Vector3(0, 0, signf(q.z))
			if bit == Vector3.ZERO and minf(in_x, in_z) > 0.0:
				on = 9.0
				break
		var clear := CLEAR + TIP * maxf(0.0, -out.dot(ahead))
		if on <= -clear:
			continue
		if on > 0.0:
			over = maxf(over, b["top"])
		if on < EDGE:
			if forward != Vector3.ZERO:
				moves += out * (on + clear)
			continue
		moves -= out * maxf(0.0, EDGE * 1.6 - on)
		h = b["top"]
		normal = Vector3.UP
	return [h, normal, moves, maxf(h, over)]


## Whether this very point is inside stone, or closer to it than `skin`.
func inside(p: Vector3, skin: float = 0.0) -> bool:
	for b: Dictionary in _near(p, 0):
		if p.y > b["base"] and p.y < b["top"] + skin and absf(p.x - b["pos"].x) < b["half"].x + skin and absf(p.z - b["pos"].z) < b["half"].y + skin:
			return true
	for o: Dictionary in _near(p, 1):
		if o["kind"] in ["pillar", "post"] and p.y < o["pos"].y + float(o.get("tall", 2.4)) + skin and Vector2(p.x - o["pos"].x, p.z - o["pos"].z).length() < o["r"] + skin:
			return true
	return false


## The way out of the stone that a ball at `p` is in, sideways, to the side `mid` is on; the deepest of them if there are more.
## What is no higher than `step` above the feet of `mid` does not count.
func off_stone(p: Vector3, r: float, mid: Vector3, step: float = 0.0) -> Vector3:
	var out := Vector3.ZERO
	var deep := 0.0
	for b: Dictionary in _near(p, 0):
		if p.y > b["top"] or p.y < b["base"] or b["top"] <= mid.y + step:
			continue
		var h: Vector2 = b["half"]
		var d := Vector2(p.x - b["pos"].x, p.z - b["pos"].z)
		if absf(d.x) >= h.x + r or absf(d.y) >= h.y + r:
			continue
		var m := Vector2(mid.x - b["pos"].x, mid.z - b["pos"].z)
		var x := h.x + r - d.x * signf(m.x) if absf(m.x) > h.x else INF   # only faces his middle is in front of
		var y := h.y + r - d.y * signf(m.y) if absf(m.y) > h.y else INF
		var least := minf(x, y)
		if least < INF and least > deep:
			deep = least
			out = Vector3(signf(m.x) * x, 0, 0) if x <= y else Vector3(0, 0, signf(m.y) * y)
	for o: Dictionary in _near(p, 1):
		if o["kind"] not in ["pillar", "post"] or p.y > o["pos"].y + float(o.get("tall", 2.4)):
			continue
		var d := Vector2(p.x - o["pos"].x, p.z - o["pos"].z)
		var much: float = o["r"] + r - d.length()
		if much > deep:
			var way := d.normalized() if d.length() > 0.02 else Vector2(mid.x - o["pos"].x, mid.z - o["pos"].z).normalized()
			deep = much
			out = Vector3(way.x, 0, way.y) * much
	return out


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
