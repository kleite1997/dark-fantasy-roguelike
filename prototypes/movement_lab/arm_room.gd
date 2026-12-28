extends RefCounted
## Keeps two arms and what they hold out of a body, on trial. Three steps, each only when the one before was not enough:
##   1 the collar: the shoulder is not nailed to the ribs. It rises with the arm and comes forward when the arm reaches across.
##   2 the elbow: hand and shoulder stay where they are; the elbow goes round the line between them to the nearest free angle.
##   3 the hand: what is still inside is moved out by the shortest way, and the pole goes with the hand that leads.
## Every step has a speed limit, so nothing jumps when a pose changes its mind; the limit is wider while the hand itself is
## fast, because there a correction that comes late is a fault and one that comes quickly is part of the blow.

const Volumes: GDScript = preload("volumes.gd")
const ROOM: float = 0.010          # metres of air it tries to leave
const BEHIND: float = 0.77         # sine of the furthest an upper arm goes back past the ribs (50 degrees)
const STEP: float = 0.26           # radians between the angles it looks at

## Metres the shoulder may travel in its body's own space: [up, forward, back, in]. The wolf's blade is loose, as a hunting animal's.
var play: Vector4 = Vector4(0.048, 0.045, 0.025, 0.018)
var parts: Array = []              # [inverse frame, rows, frame] this tick
var thighs: Array = []             # [hip, knee] this tick
var collar: Dictionary = {}        # side -> where the shoulder is off its rest, body space
var round_by: Dictionary = {}      # side -> radians the elbow is off the angle the pose asked for
var moved: Dictionary = {}         # name -> what the hand has been moved by, world space
var most: float = 0.20             # metres a hand may be moved; much less while the iron cuts, for then its path is the blow
var record = null                  # while a plan is made: what each tick asked for, instead of answering it
var cost_usec: int = 0
var _hands: Dictionary = {}        # name -> where the hand was asked to be last tick, body space
var _fast: Dictionary = {}         # name -> metres it was asked to go this tick


func begin(rig: HeroRig) -> void:
	parts.clear()
	for one: Array in Volumes.trunk(rig):
		parts.append([(one[0] as Transform3D).affine_inverse(), one[1], one[0]])
	thighs.clear()
	for s: String in ["_l", "_r"]:
		thighs.append([(rig._parts["thigh" + s] as Node3D).global_position, (rig._parts["shin" + s] as Node3D).global_position])


## Metres from a point to the nearest surface of the trunk; below 0 inside.
func air(p: Vector3) -> float:
	var least := INF
	for one: Array in parts:
		least = minf(least, Volumes.near(one[0] * p, one[1]))
	return least


func _out_of_trunk(p: Vector3) -> Vector3:
	var h := 0.008
	var here := air(p)
	return Vector3(air(p + Vector3(h, 0, 0)) - here, air(p + Vector3(0, h, 0)) - here, air(p + Vector3(0, 0, h)) - here).normalized()


## 1. `wrist` in the world; `rest`: the shoulder in the body's own space. Returns how far to shift it, in the same space.
func shift(side: String, s: float, chest: Transform3D, rest: Vector3, wrist: Vector3, long: float) -> Vector3:
	var to := chest.affine_inverse() * wrist - rest
	var far := clampf(to.length() / long, 0.0, 1.0)
	var way := to.normalized()
	var up := smoothstep(deg_to_rad(30.0), deg_to_rad(150.0), way.angle_to(Vector3.DOWN))
	var across := smoothstep(0.0, 0.7, -way.x * s)
	var want := Vector3(-s * play.w * across, play.x * up, 0)
	want.z = play.y * maxf(maxf(way.z, 0.0) * smoothstep(0.55, 1.0, far), across) if way.z > -0.2 else play.z * way.z * smoothstep(0.4, 1.0, far)
	var was: Vector3 = collar.get(side, want)
	collar[side] = was + ((want - was) * 0.35).limit_length(0.012)
	return collar[side]


## How much of an arm with its elbow there is inside, and how far beyond what a shoulder does. 0: free and possible.
func _bad(from: Vector3, elbow: Vector3, wrist: Vector3, chest: Basis) -> float:
	var sum := 0.0
	for k: float in [0.62, 1.0]:
		sum += maxf(0.0, Volumes.FAT["upper"] + ROOM - air(from.lerp(elbow, k)))
	for k: float in [0.35, 0.7]:
		sum += maxf(0.0, Volumes.FAT["fore"] + ROOM - air(elbow.lerp(wrist, k)))
	var back := -(elbow - from).normalized().dot(chest.z)
	if thighs.size() > 0:
		var low := elbow.lerp(wrist, 0.75)
		for leg: Array in thighs:
			sum += maxf(0.0, Volumes.FAT["fore"] + Volumes.FAT["thigh"] - low.distance_to(Geometry3D.get_closest_point_to_segment(low, leg[0], leg[1])))
	var wing := (elbow - from).dot(chest.y) - maxf(0.0, (wrist - from).dot(chest.y))      # an elbow above both shoulder and hand
	return sum + 0.5 * maxf(0.0, back - BEHIND) + 0.25 * maxf(0.0, wing - 0.05)


## 2. `side_way`: the unit direction, square to the line shoulder-wrist, the pose wants the elbow in. Returns the one it gets.
func turn(side: String, from: Vector3, wrist: Vector3, l1: float, l2: float, side_way: Vector3, chest: Basis, known: float = 0.0) -> Vector3:
	if record != null:
		record["arms"][side] = [from, wrist, side_way, chest]
		return side_way.rotated((wrist - from).normalized(), known)
	side_way = side_way.rotated((wrist - from).normalized(), known)
	var d := wrist - from
	var far := clampf(d.length(), absf(l1 - l2) + 0.01, l1 + l2 - 0.002)
	var along := d.normalized()
	var x := (l1 * l1 - l2 * l2 + far * far) / (2.0 * far)
	var middle := from + along * x
	var r := sqrt(maxf(0.0, l1 * l1 - x * x))
	var was: float = round_by.get(side, 0.0)
	var goal := 0.0
	var asked := _bad(from, middle + side_way * r, wrist, chest)
	if asked > 0.0005 and r > 0.02:
		var best := asked + 0.012 * absf(was)      # turning costs a little, turning back and forth more
		for i: int in range(1, 10):
			for way: float in [1.0, -1.0]:
				var a := STEP * i * way
				var price := 0.010 * absf(a) + 0.012 * absf(a - was)
				if price >= best:
					continue
				price += _bad(from, middle + side_way.rotated(along, a) * r, wrist, chest)
				if price < best:
					best = price
					goal = a
		if goal != 0.0:      # the angle that is just enough lies between this one and the last that was not
			var low := goal - signf(goal) * STEP
			var high := goal
			var enough := _bad(from, middle + side_way.rotated(along, goal) * r, wrist, chest) + 0.002
			for i: int in 3:
				var half := (low + high) * 0.5
				if _bad(from, middle + side_way.rotated(along, half) * r, wrist, chest) <= enough:
					high = half
				else:
					low = half
			goal = high
	var quick := 0.28 + 1.6 * float(_fast.get(side[1], 0.0))
	was += clampf((goal - was) * 0.6, -quick, quick)
	round_by[side] = was
	return side_way.rotated(along, was)


## Tells it where a hand is asked to be, in its body's space, so that it knows how fast this moment is.
func asked(id: String, at: Vector3) -> void:
	_fast[id] = at.distance_to(_hands.get(id, at))
	_hands[id] = at


## The shift that brings `points` (each [place, thickness]) out by the shortest way, starting from `by`, and leaves every hand
## where its arm can get to: `ties` are [place, shoulder, length of the arm]. A hand let go of the pole is no better than one in the ribs.
func need(points: Array, by: Vector3, ties: Array = []) -> Vector3:
	for go: int in 7:
		for one: Array in ties:
			var d: Vector3 = one[0] + by - one[1]
			if d.length() > one[2]:
				by -= d.normalized() * (d.length() - one[2])
		var deepest := 0.0
		var way := Vector3.ZERO
		for one: Array in points:
			var p: Vector3 = one[0] + by
			var deep: float = one[1] + ROOM - air(p)
			if deep > deepest:
				deepest = deep
				way = _out_of_trunk(p)
			for leg: Array in thighs:
				var on := Geometry3D.get_closest_point_to_segment(p, leg[0], leg[1])
				deep = one[1] + Volumes.FAT["thigh"] - p.distance_to(on)
				if deep > deepest:
					deepest = deep
					way = (p - on).normalized()
		if deepest <= 0.001:
			break
		by += way * deepest
	return by.limit_length(most)


## 3. Where a thing that wants to be at `points` has to be moved to be outside. `known`: what the plan of this move says.
func out(id: String, points: Array, known: Vector3 = Vector3.ZERO, ties: Array = []) -> Vector3:
	if record != null:
		record["points"][id] = [points, ties]
		return known
	var by := need(points, known, ties) - known
	var was: Vector3 = moved.get(id, by)
	was += ((by - was) * 0.7).limit_length(0.035 + 0.6 * float(_fast.get(id, 0.0)))
	moved[id] = was if was.length() > 0.0005 else Vector3.ZERO
	return moved[id] + known
