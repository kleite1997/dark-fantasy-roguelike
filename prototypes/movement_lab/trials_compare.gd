extends SceneTree
## The numbers behind the films: turn, thrust, leap and ramp. The arms have arms_compare.gd.
##   run.sh <game> trials_compare.gd [--only=turn,thrust,leap,ramp]

var here: String
var Trials: GDScript
var Drive: GDScript


func _init() -> void:
	_go.call_deferred()


func _go() -> void:
	here = (get_script() as GDScript).resource_path.get_base_dir()
	Trials = load(here + "/trials.gd")
	Drive = load(here + "/drive.gd")
	var only := Args.get_value("only", "turn,thrust,leap,ramp").split(",")
	for name: String in only:
		for fresh: bool in [false, true]:
			call("_" + name, fresh)
	quit()


func _start(name: String, fresh: bool, at: float = -1.0) -> RefCounted:
	var got: Array = Trials.side(name, fresh, root, here, at)
	var d: RefCounted = Drive.new(got[1], got[0])
	d.ready()
	return d


func _yaw(n: Node3D) -> float:
	return atan2(n.global_basis.z.x, n.global_basis.z.z)


## When each part of him is half way round, after the stick has gone over by 90 degrees at tick 100; and what his feet do.
func _turn(fresh: bool) -> void:
	var d := _start("turn", fresh)
	var half := {}
	var slid := 0.0
	var lean := 0.0
	var snap := 0.0
	var last := 0.0
	var was: Array = [Vector3.ZERO, Vector3.ZERO]
	for i: int in 330:
		d.step()
		var rig: HeroRig = d.rig
		if i >= 99 and i < 180:
			for id: String in ["head", "chest", "hips"]:
				if not half.has(id) and wrapf(_yaw(rig._parts[id]), -PI, PI) > PI * 0.25:
					half[id] = i - 98
			if not half.has("way") and Vector2(d.vel.x, d.vel.z).angle() < PI * 0.25:
				half["way"] = i - 98
		var up := rig.chest.origin - rig.hips.origin
		if i > 30:
			var flat: Vector3 = d.vel.cross(Vector3.UP).normalized()
			lean = maxf(lean, absf(rad_to_deg(asin(clampf(rig.hips.basis.y.normalized().dot(flat), -1, 1)))))
			snap = maxf(snap, absf(rad_to_deg(wrapf(_yaw(rig._parts["head"]) - last, -PI, PI))))
		last = _yaw(rig._parts["head"])
		for f: int in 2:
			var foot: Gait.Foot = rig.get("gait").feet[f]
			if foot.down and was[f] != Vector3.ZERO:
				slid = maxf(slid, foot.at.distance_to(was[f]))
			was[f] = foot.at if foot.down else Vector3.ZERO
	print("turn %s: half way round after (ticks) %s; most sideways lean of the hips %.0f deg; head turns at most %.0f deg a tick; feet slide %.0f mm" % ["new" if fresh else "now", half, lean, snap, slid * 1000])


## Where the points are, against the near side of a foe, on the tick the thrust lands.
func _thrust(fresh: bool) -> void:
	var line := PackedStringArray()
	for far: float in [1.4, 2.0, 2.6, 3.2, 3.8, 4.4, 5.0, 5.4]:
		var d := _start("thrust", fresh, far)
		var from := 0.0
		for i: int in 40 + 17:
			if i == 40:
				from = d.rig.global_position.z
			d.step()
		var pole: Transform3D = (d.rig._parts["sword"] as Node3D).global_transform
		var tip := pole * Vector3(0, -HeroReeve.FORK, 0)
		line.append("%.1f m: he goes %.2f, points %+.2f" % [far, d.rig.global_position.z - from, tip.z - from - far])
		d.rig.free()
	print("thrust %s: %s" % ["new" if fresh else "now", "; ".join(line)])


## Its middle through the air: how high, and what gravity that would take; which limb comes down first.
func _leap(fresh: bool) -> void:
	var d := _start("leap", fresh)
	var ys: Array[float] = []
	var limbs := PackedStringArray()
	var bend := Vector2(999, -999)
	for i: int in int(d.spec["ticks"]):
		d.step()
		var t := i + 1 - 40
		if t < 1 or t > 31:
			continue
		var rig: HeroRig = d.rig
		var mid := rig.hips.origin.lerp(rig.chest * Vector3(0, 0.25, 0), 0.55)
		ys.append(mid.y)
		var b := rad_to_deg(rig.hips.basis.y.signed_angle_to(rig.chest.basis.y, rig.hips.basis.x))
		bend = Vector2(minf(bend.x, b), maxf(bend.y, b))
		var low := {}
		for id: String in ["fist_l", "fist_r", "foot_l", "foot_r"]:
			var y: float = (rig._parts[id] as Node3D).global_position.y
			low[id] = y - (0.20 if id.begins_with("fist") else 0.0)
		if t in [7, 12, 15, 17, 18, 19, 21]:
			limbs.append("t%d hands %.2f feet %.2f" % [t, minf(low["fist_l"], low["fist_r"]), minf(low["foot_l"], low["foot_r"])])
	var fall := PackedStringArray()
	for t: int in range(8, 16):
		fall.append("%.0f" % (-(ys[t + 1] - 2.0 * ys[t] + ys[t - 1]) * 3600.0 / 9.8))
	print("leap %s: middle rises %.2f m; pull needed in the air, in g, tick by tick: %s; back bends %.0f to %.0f deg; %s" % ["new" if fresh else "now", ys.max() - ys[6], " ".join(fall), bend.x, bend.y, "; ".join(limbs)])


## Soles against the ground they stand on.
func _ramp(fresh: bool) -> void:
	var d := _start("ramp", fresh)
	var sums := {"up": [0.0, 0.0, 0.0, 0.0, 0], "down": [0.0, 0.0, 0.0, 0.0, 0], "steps": [0.0, 0.0, 0.0, 0.0, 0]}
	for i: int in 420:
		d.step()
		var rig: HeroRig = d.rig
		var z := rig.global_position.z
		var where := "up" if z > 1.3 and z < 3.4 else "down" if z > 4.8 and z < 6.9 else "steps" if z > 7.8 and z < 9.4 else ""
		if where == "":
			continue
		for f: int in 2:
			var foot: Gait.Foot = rig.get("gait").feet[f]
			if not foot.down or foot.spent < 0.30 or foot.spent > 0.50:
				continue
			var at: Transform3D = (rig._parts["foot_l" if f == 0 else "foot_r"] as Node3D).global_transform
			var heel := at * Vector3(0, 0, -0.08)
			var ball := at * Vector3(0, 0, 0.14)
			var gap_h: float = heel.y - Trials.ground(heel)
			var gap_b: float = ball.y - Trials.ground(ball)
			var s: Array = sums[where]
			s[0] = maxf(s[0], -minf(gap_h, gap_b))
			s[1] = maxf(s[1], maxf(gap_h, gap_b))
			s[2] += absf(gap_h) + absf(gap_b)
			s[4] += 2
	for w: String in sums:
		var s: Array = sums[w]
		print("ramp %s, %s: sole in the ground at most %.0f mm, off it at most %.0f mm, on average %.0f mm out (%d looks)" % ["new" if fresh else "now", w, s[0] * 1000, s[1] * 1000, s[2] / maxi(1, s[4]) * 1000, s[4]])
