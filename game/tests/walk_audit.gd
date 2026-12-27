extends SceneTree
## What a walk does, in numbers: weight, hips, shoulders, head, knees, arms, feet, and how far the ways are from each other.
## godot --headless --path game --script res://tests/walk_audit.gd [-- --pace=1.8,7]
## It judges nothing. tests/skeleton_test.gd holds the limits; this shows what to look for before looking.

const PARTS: Array[String] = ["head", "chest", "thigh_l", "thigh_r", "shin_l", "shin_r", "foot_l", "foot_r", "fore_l", "fist_l"]
const POSES: int = 32                 # samples kept of one stride


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var paces: Array = Array(Args.get_value("pace", "1.8,7").split(","))
	for pace: String in paces:
		var shapes: Dictionary = {}
		for way: String in Stride.all():
			var man := HeroReeve.new()
			root.add_child(man)
			man.go(way)
			shapes[way] = _measure(man, man.gait, pace.to_float(), "%s %s m/s" % [way, pace])
			man.free()
		for pair: Array in [["pilgrim", "headsman"], ["pilgrim", "hunter"], ["headsman", "hunter"]]:
			print("  apart %s-%s: %.1f cm" % [pair[0], pair[1], _apart(shapes[pair[0]], shapes[pair[1]])])
	for pace: float in [1.4, 6.5]:
		var wolf := WolfReeve.new()
		root.add_child(wolf)
		_measure(wolf, wolf.gait, pace, "wolf %.1f m/s" % pace)
		wolf.free()
	quit()


## Mean distance between the same joints at the same moment of the stride, the weapon and the arm that holds it left out.
static func _apart(a: Array, b: Array) -> float:
	var sum := 0.0
	var n := 0
	for i: int in POSES:
		for j: int in PARTS.size():
			sum += (a[i][j] as Vector3).distance_to(b[i][j])
			n += 1
	return 100.0 * sum / n


static func _angle(a: Vector3, b: Vector3, c: Vector3) -> float:
	return rad_to_deg((a - b).angle_to(c - b))


static func _yaw(b: Basis) -> float:
	return rad_to_deg(atan2(b.x.z, b.x.x)) * -1.0


func _measure(body: HeroRig, gait: Gait, pace: float, title: String) -> Array:
	var shape: Array = []
	shape.resize(POSES)
	var rows: Array = []
	var strides := 0
	var last := 0.0
	var slip := 0.0
	var under := 0.0
	var was: Array = [null, null]
	for t: int in 420:
		body.global_position += Vector3(0, 0, pace / 60.0)
		body.set("going", Vector3(0, 0, pace))
		body.tick("", 0.0, pace, 0.0)
		if t < 180:
			last = gait.phase
			continue
		strides += int(gait.phase < last)
		last = gait.phase
		var at := func(part: String) -> Vector3: return body._parts[part].global_position - body.global_position
		var row: Dictionary = {"ph": gait.phase, "y": body.hips.origin.y, "x": body.hips.origin.x, "z": body.hips.origin.z - body.global_position.z, "head_y": at.call("head").y, "head_x": at.call("head").x,
			"hip_yaw": _yaw(body.hips.basis), "chest_yaw": _yaw(body._parts["chest"].global_basis), "hip_roll": rad_to_deg(asin(clampf(body.hips.basis.x.y, -1, 1))),
			"lean": rad_to_deg(asin(clampf(body._parts["chest"].global_basis.orthonormalized().y.z, -1, 1))),
			"arm": rad_to_deg(atan2(at.call("fore_l").z - at.call("thigh_l").z - body._parts["chest"].global_basis.y.z * 0.4, 0.37)), "hand_z": at.call("fist_l").z}
		for s: String in ["_l", "_r"]:
			row["knee" + s] = _angle(at.call("thigh" + s), at.call("shin" + s), at.call("foot" + s))
			var i := 0 if s == "_l" else 1
			var foot: Transform3D = body._parts["foot" + s].global_transform
			under = minf(under, minf((foot * Vector3(0, 0.02, 0.15)).y, (foot * Vector3(0, 0.02, -0.06)).y))
			var ball := foot * Vector3(0, 0.02, 0.15)
			if gait.feet[i].down and was[i] != null and gait.feet[i].roll >= 0.0:
				slip = maxf(slip, Vector2(ball.x - was[i].x, ball.z - was[i].z).length())
			was[i] = ball if gait.feet[i].down else null
			row["foot_x" + s] = gait.feet[i].at.x
		rows.append(row)
		var joints: Array = []
		for part: String in PARTS:
			joints.append(at.call(part) if body._parts.has(part) else Vector3.ZERO)
		shape[int(gait.phase * POSES) % POSES] = joints
	for i: int in range(1, POSES):
		if shape[i] == null:
			shape[i] = shape[i - 1]
	if shape[0] == null:
		shape[0] = shape[-1]
	var span := func(key: String) -> Array:
		var lo: Dictionary = rows[0]
		var hi: Dictionary = rows[0]
		for r: Dictionary in rows:
			lo = r if r[key] < lo[key] else lo
			hi = r if r[key] > hi[key] else hi
		return [hi[key] - lo[key], fposmod(lo["ph"], 0.5), fposmod(hi["ph"], 0.5), lo[key], hi[key], hi["ph"]]
	var feet_apart := 0.0
	for r: Dictionary in rows:
		feet_apart += (r["foot_x_l"] - r["foot_x_r"]) / rows.size()
	var y: Array = span.call("y")
	print("== %s: stride %.2f m, %.2f strides/s, on the ground %.0f%%" % [title, pace / maxf(0.01, strides / (rows.size() / 60.0)), strides / (rows.size() / 60.0), gait.duty * 100.0])
	print("  feet   apart %.1f cm, slip %.2f cm a tick, under the floor %.1f cm" % [feet_apart * 100, slip * 100, -under * 100])
	print("  weight hips up and down %.1f cm (lowest at %.2f, highest at %.2f of the stride; a step is 0.5), side to side %.1f cm (most left at %.2f)" % [y[0] * 100, y[1], y[2], span.call("x")[0] * 100, span.call("x")[5]])
	print("  hips   turn %.0f, tilt %.0f degrees; shoulders turn %.0f; lean %.0f to %.0f" % [span.call("hip_yaw")[0], span.call("hip_roll")[0], span.call("chest_yaw")[0], span.call("lean")[3], span.call("lean")[4]])
	print("  head   up and down %.1f cm, side to side %.1f cm" % [span.call("head_y")[0] * 100, span.call("head_x")[0] * 100])
	print("  hand   fore and aft %.0f cm (most forward at %.2f)" % [span.call("hand_z")[0] * 100, span.call("hand_z")[5]])
	var knees: Array = []
	for i: int in 8:
		var best: Dictionary = rows[0]
		for r: Dictionary in rows:
			if absf(angle_difference(r["ph"] * TAU, i * TAU / 8)) < absf(angle_difference(best["ph"] * TAU, i * TAU / 8)):
				best = r
		knees.append("%d" % (180 - best["knee_l"]))
	print("  left knee bend at 0, 12, 25 ... 87%% of the stride: %s" % " ".join(knees))
	return shape
