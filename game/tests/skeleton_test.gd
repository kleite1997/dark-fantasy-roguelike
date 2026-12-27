class_name SkeletonTest
extends RefCounted
## The wolf of the model sheet, joint by joint, at the speeds it really moves: paws that keep out of each other's way, limbs
## that neither stretch nor bend the wrong way, hands and feet that stay where they are put down.
## `godot --headless --path game res://tests/run_tests.tscn -- --bones` prints what it measured.


static func run(at: Node, check: Callable) -> void:
	for pace: float in [6.5, 8.1, 9.7]:
		var m := gallop(at, pace)
		if Args.has("bones"):
			print("%.1f m/s %s" % [pace, m])
		check.call("at %.1f m/s its hind paws keep clear of its hands" % pace, m["paws"] > 0.02)
		check.call("at %.1f m/s, seen from the side, no hind leg is ever over an arm" % pace, m["side"] > 0.03)
		check.call("at %.1f m/s neither do its hands meet, nor its feet" % pace, m["hands"] > 0.0 and m["feet"] > 0.0)
		check.call("at %.1f m/s no limb is pulled longer than it is" % pace, m["stretch"] < 0.02)
		check.call("at %.1f m/s no joint folds flat or locks straight" % pace, m["knee"].x > 38.0 and m["elbow"].x > 50.0)
		check.call("at %.1f m/s what is on the ground stays there" % pace, m["slip"] < 0.05)


## Runs it for four seconds and gives the worst of each: metres between limbs (their thickness taken off), degrees in a joint.
static func gallop(at: Node, pace: float) -> Dictionary:
	var wolf := WolfReeve.new()
	at.add_child(wolf)
	var out := {"paws": INF, "when": 0.0, "which": "", "side": INF, "hands": INF, "feet": INF, "stretch": 0.0, "slip": 0.0, "knee": Vector2(180, 0), "elbow": Vector2(180, 0)}
	var was: Dictionary = {}
	for t: int in 240:
		wolf.global_position += Vector3(0, 0, pace / 60.0)
		wolf.going = Vector3(0, 0, pace)
		wolf.tick("", 0.0, pace, 0.0)
		if t < 80:
			continue
		var fore: Dictionary = {}
		var hind: Dictionary = {}
		for s: String in ["_l", "_r"]:
			var hand: Transform3D = wolf._parts["fist" + s].global_transform
			var foot: Transform3D = wolf._parts["foot" + s].global_transform
			var elbow: Vector3 = wolf._parts["fore" + s].global_position
			var knee: Vector3 = wolf._parts["shin" + s].global_position
			var ankle: Vector3 = wolf._parts["hock" + s].global_position
			fore[s] = [[elbow, hand.origin, 0.050], [hand.origin, hand * Vector3(0, -0.36, 0.08), 0.055]]
			hind[s] = [[knee, ankle, 0.065], [ankle, foot.origin + Vector3.UP * 0.05, 0.050], [foot * Vector3(0, 0.05, -0.05), foot * Vector3(0, 0.03, 0.27), 0.060]]
			out["stretch"] = maxf(out["stretch"], maxf(absf(elbow.distance_to(hand.origin) - wolf.arms.y), absf(ankle.distance_to(foot.origin) - wolf.hock)))
			_joint(out, "knee", wolf._parts["thigh" + s].global_position, knee, ankle)
			_joint(out, "elbow", wolf._parts["upper" + s].global_position, elbow, hand.origin)
			var i := 0 if s == "_l" else 1
			for one: Array in [["h" + s, wolf.gait.feet[i + 2], hand.origin], ["f" + s, wolf.gait.feet[i], foot.origin]]:
				var down: bool = (one[1] as Gait.Foot).down
				if down and was.has(one[0]) and (one[1] as Gait.Foot).roll < 4.0:
					var slid: Vector3 = one[2] - was[one[0]]
					out["slip"] = maxf(out["slip"], Vector2(slid.x, slid.z).length())
				if down:
					was[one[0]] = one[2]
				else:
					was.erase(one[0])
		for a: String in fore:
			for b: String in hind:
				out["side"] = minf(out["side"], _gap(_flat(fore[a]), _flat(hind[b])))
				var gap := _gap(fore[a], hind[b])
				if gap < out["paws"]:
					out["paws"] = gap
					out["when"] = snappedf(wolf.gait.phase, 0.01)
					out["which"] = "hand%s foot%s" % [a, b]
		out["hands"] = minf(out["hands"], _gap(fore["_l"], fore["_r"]))
		out["feet"] = minf(out["feet"], _gap(hind["_l"], hind["_r"]))
	at.remove_child(wolf)
	wolf.free()
	return out


static func _joint(out: Dictionary, name: String, a: Vector3, b: Vector3, c: Vector3) -> void:
	var angle := rad_to_deg((a - b).angle_to(c - b))
	out[name] = Vector2(minf(out[name].x, angle), maxf(out[name].y, angle))


static func _gap(some: Array, others: Array) -> float:
	var least := INF
	for a: Array in some:
		for b: Array in others:
			var two := Geometry3D.get_closest_points_between_segments(a[0], a[1], b[0], b[1])
			least = minf(least, two[0].distance_to(two[1]) - a[2] - b[2])
	return least


## The same limb as its outline from the side.
static func _flat(limb: Array) -> Array:
	return limb.map(func(b: Array) -> Array: return [Vector3(0, b[0].y, b[0].z), Vector3(0, b[1].y, b[1].z), b[2]])
