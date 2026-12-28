extends SceneTree
## How the Hunter turns, starts and stops, in numbers: the same scripts for any version of him.
##   godot --headless --path game --script res://tests/turn_audit.gd [-- --only=run_180] [--who=wolf] [--lead=8]
## head, chest, hips: ticks until that part is half way round. lean: most degrees his hips lean sideways. spins: degrees a foot that stands is
## turned on the ground. slide: the most millimetres its ball moves in a tick. apart: the least room (cm) between his shins. joints: the most a thigh, shin, head or
## upper arm turns in one tick, in degrees.

static var PACES: Dictionary = {"rest": [0.0, 3.0], "walk": [1.4, 1.4], "run": [6.5, 6.5]}      # before the turn, and after it
const AT: int = 90
const LAST: int = 170


func _init() -> void:
	_go.call_deferred()


func _go() -> void:
	print("%-10s head chest hips  lean spins slide apart  thigh shin head arm" % "")
	if Args.get_value("who") == "wolf":
		PACES["run"] = [9.0, 9.0]
	for pace: String in PACES:
		for by: int in [45, 90, 135, 180]:
			_turns("%s_%d" % [pace, by], PACES[pace], deg_to_rad(by))
	for one: Array in [["start_run", 0.0, 6.5], ["start_walk", 0.0, 1.4], ["stop_run", 6.5, 0.0], ["stop_walk", 1.4, 0.0], ["walk_run", 1.4, 6.5], ["run_walk", 6.5, 1.4]]:
		_turns(one[0], [one[1], one[2]], 0.0)
	_weight()
	quit()


class Runner:
	var rig: HeroRig
	var yaw: float = 0.0
	var vel: Vector3
	var facing: Vector3 = Vector3.BACK

	func step(want: Vector3) -> void:
		vel = vel.lerp(want, 0.24)      # as HordeSim moves him on the ground
		if want.length() > 0.1:
			facing = want.normalized()
		elif vel.length() < 0.05:
			vel = Vector3.ZERO
		if rig.has_method("wants"):
			rig.call("wants", atan2(facing.x, facing.z))
		yaw = lerp_angle(yaw, atan2(facing.x, facing.z), 0.25)      # as HeroView turns him
		rig.global_basis = Basis(Vector3.UP, yaw)
		rig.global_position += vel / 60.0
		rig.global_position.y = 0.0
		rig.going = vel
		rig.tick("", 0.0, vel.length(), 0.0)


func _man() -> Runner:
	var r := Runner.new()
	r.rig = WolfReeve.new() if Args.get_value("who") == "wolf" else HeroReeve.new()
	root.add_child(r.rig)
	r.rig.set("sheathed", true)
	return r


## Which way a part looks, by its left side: that holds for a trunk that lies as for one that stands.
static func _heading(part: Node3D) -> float:
	var x := part.global_basis.x
	return atan2(-x.z, x.x)


func _turns(name: String, pace: Array, by: float) -> void:
	if Args.get_value("only") != "" and Args.get_value("only") != name:
		return
	var worst := {"lean": 0.0, "spins": 0.0, "slide": 0.0, "apart": 99.0, "thigh": 0.0, "shin": 0.0, "head": 0.0, "upper": 0.0}
	var half := {"head": 0, "chest": 0, "hips": 0}
	for lead: int in range(0, 64, int(Args.get_value("lead", "4"))):      # the turn meets another moment of the step each time
		var r := _man()
		var of := r.rig._parts
		var was := {}
		var spins := 0.0
		var done := {}
		for t: int in LAST + lead:
			var turned := t >= AT + lead
			r.step((Vector3.BACK.rotated(Vector3.UP, by) if turned else Vector3.BACK) * float(pace[1 if turned else 0]))
			if t > AT + lead - 30:
				for id: String in ["thigh_l", "thigh_r", "shin_l", "shin_r", "head", "upper_l", "upper_r"]:
					var now: Quaternion = (of[id] as Node3D).global_basis.get_rotation_quaternion()
					if was.has(id):
						var key := id.get_slice("_", 0)
						worst[key] = maxf(worst[key], rad_to_deg((was[id] as Quaternion).angle_to(now)))
					was[id] = now
				for i: int in 2:
					var foot: Node3D = of["foot_l" if i == 0 else "foot_r"]
					var down: bool = (r.rig.get("gait") as Gait).feet[i].down
					var way := atan2(foot.global_basis.z.x, foot.global_basis.z.z)
					if down and was.get("down%d" % i, false):
						spins += absf(rad_to_deg(wrapf(way - float(was["way%d" % i]), -PI, PI)))
						worst["slide"] = maxf(worst["slide"], (foot.global_transform * Vector3(0, 0.0, 0.15) - (was["at%d" % i] as Vector3)).slide(Vector3.UP).length() * 1000.0)
					was["down%d" % i] = down
					was["way%d" % i] = way
					was["at%d" % i] = foot.global_transform * Vector3(0, 0.0, 0.15)
				worst["apart"] = minf(worst["apart"], _between(of) * 100.0)
				worst["lean"] = maxf(worst["lean"], absf(rad_to_deg(asin(clampf(r.rig.hips.basis.x.normalized().y, -1.0, 1.0)))))
			if turned and by > 0.0:
				for id: String in half:
					var now := _heading(of[id])
					if not done.has(id) and (now > by * 0.5 - (0.0 if by < 3.0 else 0.01) or now < -1.6):
						done[id] = t - AT - lead + 1
		for id: String in half:
			half[id] = maxi(half[id], done.get(id, 0))
		worst["spins"] = maxf(worst["spins"], spins)
		r.rig.free()
	print("%-10s %4d %5d %4d %5.0f %5.0f %5.1f %5.1f  %5.0f %4.0f %4.0f %3.0f" % [name, half["head"], half["chest"], half["hips"], worst["lean"], worst["spins"], worst["slide"], worst["apart"], worst["thigh"], worst["shin"], worst["head"], worst["upper"]])


## The least gap between the two lower legs, taken as rods 9 cm thick at the calf.
func _between(of: Dictionary) -> float:
	var a := [of["shin_l"].global_position, of["foot_l"].global_transform * Vector3(0, 0.1, 0)]
	var b := [of["shin_r"].global_position, of["foot_r"].global_transform * Vector3(0, 0.1, 0)]
	var got := Geometry3D.get_closest_points_between_segments(a[0], a[1], b[0], b[1])
	return got[0].distance_to(got[1]) - 0.09


## Where in a step his hips are lowest: it should be after the foot has come down, while it takes the weight.
func _weight() -> void:
	if Args.get_value("who") == "wolf":
		return
	for pace: float in [1.4, 6.5]:
		var r := _man()
		var low := INF
		var high := -INF
		var spent := 0.0
		for t: int in 400:
			r.step(Vector3.BACK * pace)
			if t < 200:
				continue
			var y := r.rig.hips.origin.y
			high = maxf(high, y)
			if y < low:
				low = y
				spent = 1.0
				for foot: Gait.Foot in (r.rig.get("gait") as Gait).feet:
					if foot.down:
						spent = minf(spent, foot.spent)
		print("%.1f m/s: hips lowest %.0f%% into the stance of the foot that has just landed, rise and fall %.1f cm" % [pace, spent * 100.0, (high - low) * 100.0])
		r.rig.free()
