extends RefCounted
## What the arms have to do differently in a move, worked out before it is played. A blow is keys: every tick of it is known, so
## the elbow can start to go round the ribs before it reaches them. A correction made on the tick itself always comes late.
##   hands: the least shift that brings hand and pole out on each tick, smoothed over its neighbours, topped up where that let it in again
##   elbows: the cheapest path through all ticks at once (dynamic programming over angles): out of the body, close to the pose, not jumping
## The plan is a few numbers a tick, in the body's own space; it can be made when the game is built, and read like any other key.

const ANGLES: int = 25
const FAN: float = 2.9             # radians to either side
const TAIL: int = 16               # ticks after the move in which he is still coming out of it
const TURN: float = 0.030          # price of a radian squared of elbow turning in a tick, against metres inside
const ASTRAY: float = 0.004        # price of a radian away from the pose, a tick

const Drive: GDScript = preload("drive.gd")

var moves: Dictionary = {}         # move -> {"r": [Vector3], "l": [Vector3], "_r": [float], "_l": [float]}
var _was: String = ""
var _since: int = 0


## The corrections of tick `t`; for a while after a move, those of its way out.
func at(move: String, t: float) -> Dictionary:
	if moves.has(move):
		_was = move
		_since = 0
		return _read(move, t)
	_since += 1
	if move == "" and moves.has(_was) and _since <= TAIL:
		return _read(_was, float(moves[_was]["last"] + _since))
	return {}


func _read(move: String, t: float) -> Dictionary:
	var out := {}
	for key: String in ["r", "l", "_r", "_l"]:
		var line: Array = moves[move][key]
		var i := clampi(int(t), 0, line.size() - 1)
		out[key] = lerp(line[i], line[mini(i + 1, line.size() - 1)], t - floorf(t))
	return out


## Plays `move` on a body of its own in three passes: what the pose asks, then with its hands moved out, then the elbows.
func make(maker: GDScript, move: String, under: Node) -> void:
	var last := 0
	for go: int in 2:
		var rig: HeroRig = maker.new()
		under.add_child(rig)
		ArtPoses.teach(rig)
		last = int((rig.moves[move] as Keyed).last)
		if go == 0:
			moves[move] = _empty(last)
		rig.plan = self
		var drive: RefCounted = Drive.new(rig, {"move": [[move, last]], "lead": 40})
		drive.ready()
		var ticks: Array = []
		for i: int in 40 + last + TAIL:
			rig.arms_room.record = {"points": {}, "arms": {}} if i >= 40 else null
			drive.step()
			if i >= 40:
				rig.arms_room.record["parts"] = rig.arms_room.parts.duplicate()
				rig.arms_room.record["thighs"] = rig.arms_room.thighs.duplicate()
				rig.arms_room.record["body"] = rig.global_basis
				rig.arms_room.record["most"] = rig.arms_room.most
				ticks.append(rig.arms_room.record)
		rig.arms_room.record = null
		if go == 0:
			for id: String in ["r", "l"]:
				moves[move][id] = _hands(rig, ticks, id)
		else:
			for side: String in ["_r", "_l"]:
				moves[move][side] = _elbows(rig, ticks, side)
		rig.free()


static func _empty(last: int) -> Dictionary:
	var out := {"last": last}
	for key: String in ["r", "l"]:
		out[key] = range(last + TAIL + 1).map(func(_i: int) -> Vector3: return Vector3.ZERO)
		out["_" + key] = range(last + TAIL + 1).map(func(_i: int) -> float: return 0.0)
	return out


func _hands(rig: HeroRig, ticks: Array, id: String) -> Array:
	var line: Array = [Vector3.ZERO]
	for one: Dictionary in ticks:
		line.append(Vector3.ZERO)
	for go: int in 4:
		for i: int in ticks.size():
			var one: Dictionary = ticks[i]
			if not one["points"].has(id):
				continue
			rig.arms_room.parts = one["parts"]
			rig.arms_room.thighs = one["thighs"]
			rig.arms_room.most = one["most"]
			var body: Basis = one["body"]
			line[i + 1] = body.inverse() * (rig.arms_room.need(one["points"][id][0], body * (line[i + 1] as Vector3), one["points"][id][1]) as Vector3)
		line = _soft(line, Vector3.ZERO)
	return line


## Each tick a quarter of its neighbours; the ends stay with the guard.
static func _soft(line: Array, nothing: Variant) -> Array:
	var out := line.duplicate()
	for i: int in line.size():
		var before: Variant = line[i - 1] if i > 0 else nothing
		var after: Variant = line[i + 1] if i < line.size() - 1 else nothing
		out[i] = line[i] * 0.5 + (before + after) * 0.25
	out[0] = nothing
	return out


func _elbows(rig: HeroRig, ticks: Array, side: String) -> Array:
	var l1: float = rig.arms.x
	var l2: float = rig.arms.y
	var angle := func(k: int) -> float: return lerpf(-FAN, FAN, k / float(ANGLES - 1))
	var best := PackedFloat32Array()
	best.resize(ANGLES)
	best.fill(INF)
	best[ANGLES / 2] = 0.0
	var from_which: Array = []
	var before: Array = []
	for one: Dictionary in ticks:
		var path := PackedInt32Array()
		path.resize(ANGLES)
		var next := PackedFloat32Array()
		next.resize(ANGLES)
		if not one["arms"].has(side):
			from_which.append(PackedInt32Array(range(ANGLES)))
			before = []
			continue
		var arm: Array = one["arms"][side]
		var d: Vector3 = arm[1] - arm[0]
		var along := d.normalized()
		var far := clampf(d.length(), absf(l1 - l2) + 0.01, l1 + l2 - 0.002)
		var x := (l1 * l1 - l2 * l2 + far * far) / (2.0 * far)
		var r := sqrt(maxf(0.0, l1 * l1 - x * x))
		var carried := 0.0      # how far the pose itself turns the elbow in this tick
		if not before.is_empty():
			var old: Vector3 = Quaternion(before[0], along) * (before[1] as Vector3)
			carried = old.signed_angle_to(arm[2], along)
		before = [along, arm[2]]
		rig.arms_room.parts = one["parts"]
		rig.arms_room.thighs = one["thighs"]
		for k: int in ANGLES:
			var a: float = angle.call(k)
			var here: float = rig.arms_room._bad(arm[0], arm[0] + along * x + (arm[2] as Vector3).rotated(along, a) * r, arm[1], arm[3]) + ASTRAY * absf(a)
			var least := INF
			for j: int in range(maxi(0, k - 4), mini(ANGLES, k + 5)):
				var turned: float = a - angle.call(j) + carried
				var price := best[j] + TURN * turned * turned
				if price < least:
					least = price
					path[k] = j
			next[k] = least + here
		best = next
		from_which.append(path)
	var k := ANGLES / 2
	for j: int in ANGLES:      # it ends near the guard's own angle, or as near as pays
		if best[j] + 0.03 * absf(angle.call(j)) < best[k] + 0.03 * absf(angle.call(k)):
			k = j
	var line: Array = [0.0]
	line.resize(ticks.size() + 1)
	for i: int in range(ticks.size(), 0, -1):
		line[i] = angle.call(k)
		k = from_which[i - 1][k]
	line[0] = 0.0
	return _soft(_soft(line, 0.0), 0.0)


func save(path: String) -> void:
	FileAccess.open(path, FileAccess.WRITE).store_string(var_to_str(moves))


func open(path: String) -> void:
	if FileAccess.file_exists(path):
		moves = str_to_var(FileAccess.get_file_as_string(path))
