extends SceneTree
## Walks a code-built body with nobody watching and measures its skeleton on every tick: what stretches, bends the wrong way,
## snaps, slides or sinks. Prints one line per joint and foot, then FAIL lines (and leaves with 1), and can write every tick to a CSV.
##
##   godot --headless --path game --script <abs>/joint_probe.gd -- --rig=res://src/vale/heroes/wolf_reeve.gd --go=1.4
##   --go=0:0,60:1.4,240:6.5,420:0   the pace in metres a second from those ticks on (also a single number)
##   --ticks=600     how long            --skip=60    ticks at the start that are not judged
##   --turn=0        degrees a second it turns while it goes
##   --ease=14       metres a second it may gain or lose in a second when the pace changes
##   --way=hunter    a manner of going, for bodies that have `go(way)`
##   --csv=/abs/out.csv
## At one steady pace it also prints CHARACTER: how the body goes, in figures. Run it per manner and put them side by side: two
## walks that differ only in the weapon show the same figures.
##
## The body must keep its parts in `_parts` (id -> Node3D whose origin is the joint nearer the trunk), have a `gait` whose feet
## say `down`, and a `tick(move, t, speed, floor_y)`: HeroRig, KnightRig and WolfRig all do. It faces +Z; +X is its left.

## joint: [above, at, below, which way it may fold: 1 knee forward, -1 hock or elbow backward, 0 either, least and most inner angle]
const JOINTS: Dictionary = {
	"knee": ["thigh", "shin", "hock|foot", 1, 40.0, 178.0],
	"hock": ["shin", "hock", "foot", -1, 50.0, 172.0],
	"elbow": ["upper", "fore", "fist", -1, 35.0, 178.0],
}
const SNAP: float = 20.0         # degrees a joint may turn in one tick; a sprinting knee gets near 17
const JERK: float = 13.0         # and how much that may change from one tick to the next
const SOLE: Array[Vector3] = [Vector3(0, 0, -0.08), Vector3.ZERO, Vector3(0, 0.02, 0.15)]   # heel, middle, toe, from the foot's origin
const ANKLE: float = 0.10        # metres from a man's sole up to his ankle: KnightRig._legs
const SLIDE: float = 0.004       # metres a foot that is down may move in a tick
const CLEAR: float = 0.10        # metres two paws or feet must keep between their middles: about the width of one
const TOES: float = 0.22         # how far a foot reaches forward of its joint, and a hand below its own
const CLAWS: float = 0.30
const GAP: float = 0.012         # metres a bone may be longer or shorter than itself

var _bones: Dictionary = {}      # bone -> [shortest, longest]
var _bends: Dictionary = {}      # joint -> per tick inner angles
var _folds: Dictionary = {}      # joint -> ticks folded the wrong way
var _slides: Dictionary = {}
var _sinks: Dictionary = {}
var _near: Dictionary = {}       # pair -> [closest, tick, ticks too close]
var _hips: Array[float] = []
var _rows: PackedStringArray = []
var _life: Array = []            # per tick, see _live
var _paces: Dictionary = {}


func _init() -> void:
	_go.call_deferred()


func _arg(key: String, other: String) -> String:
	for one: String in OS.get_cmdline_user_args():
		if one.begins_with("--%s=" % key):
			return one.get_slice("=", 1)
	return other


func _pace(line: String, t: int) -> float:
	if not line.contains(":"):
		return float(line)
	var out := 0.0
	for one: String in line.split(","):
		if t >= int(one.get_slice(":", 0)):
			out = float(one.get_slice(":", 1))
	return out


func _part(parts: Dictionary, names: String, side: String) -> Node3D:
	for one: String in names.split("|"):
		if parts.has(one + side):
			return parts[one + side]
	return null


func _go() -> void:
	var body := load(_arg("rig", "")) as GDScript if _arg("rig", "") != "" else null
	if body == null:
		printerr("Say which body: --rig=res://....gd")
		quit(2)
		return
	var rig: Node3D = body.new()
	root.add_child(rig)
	if _arg("way", "") != "" and rig.has_method("go"):
		rig.call("go", _arg("way", ""))
	var ticks := int(_arg("ticks", "600"))
	var skip := int(_arg("skip", "60"))
	var line := _arg("go", "1.4")
	var turn := deg_to_rad(float(_arg("turn", "0"))) / 60.0
	var soles: Dictionary = {}
	var pace := _pace(line, 0)
	var most := float(_arg("ease", "14")) / 60.0
	for t: int in ticks:
		pace = move_toward(pace, _pace(line, t), most)
		rig.rotate_y(turn)
		var way := rig.global_basis.z * pace
		rig.global_position += way / 60.0
		if "going" in rig:
			rig.set("going", way)
		rig.call("tick", "", 0.0, pace, 0.0)
		if t >= skip:
			_measure(rig, t, pace, soles)
			_live(rig, t, pace)
	var bad := _report()
	if _arg("csv", "") != "":
		var out := FileAccess.open(_arg("csv", ""), FileAccess.WRITE)
		out.store_string("\n".join(_rows) + "\n")
	quit(1 if bad > 0 else 0)


## Where a bone ends. A man's foot has its origin on the sole, `ANKLE` under the joint; a leg with a hock ends at the paw itself.
static func _end(part: Node3D, parts: Dictionary, side: String) -> Vector3:
	if part == parts.get("foot" + side) and not parts.has("hock" + side):
		return part.global_transform * Vector3(0, ANKLE, 0)
	return part.global_position


func _measure(rig: Node3D, t: int, pace: float, soles: Dictionary) -> void:
	var parts: Dictionary = rig.get("_parts")
	var left := rig.global_basis.x
	var row: Array = [t, pace]
	var hip: float = (parts["hips"] as Node3D).global_position.y
	_hips.append(hip)
	row.append(snappedf(hip, 0.001))
	var first := _rows.is_empty()
	var head: Array = ["tick", "pace", "hip_y"]
	for side: String in ["_l", "_r"]:
		for joint: String in JOINTS:
			var rule: Array = JOINTS[joint]
			var a := _part(parts, rule[0], side)
			var b := _part(parts, rule[1], side)
			var c := _part(parts, rule[2], side)
			if a == null or b == null or c == null or a == b or b == c:
				continue
			var key := joint + side
			var up := a.global_position - b.global_position
			var low := _end(c, parts, side) - b.global_position
			var angle := rad_to_deg(up.angle_to(low))
			(_bends.get_or_add(key, []) as Array).append(angle)
			var fold := (-up).cross(low).dot(left)
			if rule[3] != 0 and angle < 170.0 and signf(fold) != float(rule[3]):
				_folds[key] = int(_folds.get(key, 0)) + 1
			for bone: Array in [[rule[0] + side, up.length()], [rule[1] + side, low.length()]]:
				var span: Array = _bones.get_or_add(bone[0], [INF, 0.0])
				_bones[bone[0]] = [minf(span[0], bone[1]), maxf(span[1], bone[1])]
			head.append(key)
			row.append(snappedf(angle, 0.1))
	var feet: Array = rig.get("gait").feet if "gait" in rig and rig.get("gait") != null else []
	var names: Array = ["foot_l", "foot_r", "fist_l", "fist_r"]
	for i: int in mini(feet.size(), int(rig.get("gait").active) if not feet.is_empty() else 0):
		var foot: Object = feet[i]
		var at: Vector3 = (parts[names[i]] as Node3D).global_position
		if i < 2:   # the shown foot, not the planned one: a clamped leg leaves its plan
			_sinks[names[i]] = minf(_sinks.get(names[i], 0.0), at.y)
			if foot.get("down") and soles.has(i):
				var least := INF   # a foot that rolls turns about its heel or its toe: one of them must stay
				for p: Vector3 in SOLE:
					var moved: Vector3 = (parts[names[i]] as Node3D).global_transform * p - (soles[i] as Transform3D) * p
					least = minf(least, Vector2(moved.x, moved.z).length())
				if least > _slides.get(names[i], [0.0])[0]:
					_slides[names[i]] = [least, t, foot.get("roll")]
		if foot.get("down"):
			soles[i] = (parts[names[i]] as Node3D).global_transform
		else:
			soles.erase(i)
		head.append(names[i] + "_down")
		row.append(int(foot.get("down")))
	if feet.size() > 0 and int(rig.get("gait").active) == 4:   # do the hind paws run into the front ones?
		for hind: String in ["foot_l", "foot_r"]:
			for fore: String in ["fist_l", "fist_r"]:
				var far := _apart(parts[hind], parts[fore])
				var pair := "%s and %s" % [hind, fore]
				var was: Array = _near.get_or_add(pair, [INF, 0, 0])
				_near[pair] = [minf(was[0], far), t if far < was[0] else was[1], was[2] + int(far < CLEAR)]
	if first:
		_rows.append(",".join(head.map(func(x: Variant) -> String: return str(x))))
	_rows.append(",".join(row.map(func(x: Variant) -> String: return str(x))))


## Between two paws: each is a line from its joint, a foot forwards to its toes, a hand down to its claws.
func _apart(hind: Node3D, fore: Node3D) -> float:
	var a := hind.global_position
	var c := fore.global_position
	var pts := Geometry3D.get_closest_points_between_segments(a, a + hind.global_basis.z.normalized() * TOES, c, c - fore.global_basis.y.normalized() * CLAWS)
	return pts[0].distance_to(pts[1])


func _live(rig: Node3D, t: int, pace: float) -> void:
	_paces[snappedf(pace, 0.01)] = true
	if not "gait" in rig or rig.get("gait") == null:
		return
	var parts: Dictionary = rig.get("_parts")
	var own := rig.global_transform.affine_inverse()
	var hips := own * (parts["hips"] as Node3D).global_transform
	var chest := own * (parts["chest"] as Node3D).global_transform
	var up := chest.basis.y.normalized()
	var hands: Array = []
	for s: String in ["_l", "_r"]:
		hands.append((own * (parts["fist" + s] as Node3D).global_position).z)
	var feet: Array = rig.get("gait").feet
	_life.append({"t": t, "y": hips.origin.y, "x": hips.origin.x, "head": (own * (parts["head"] as Node3D).global_position).y, "lean": rad_to_deg(atan2(up.z, up.y)),
		"hip": rad_to_deg(atan2(hips.basis.x.z, hips.basis.x.x)), "ribs": rad_to_deg(atan2(chest.basis.x.z, chest.basis.x.x)), "hands": hands,
		"down": [feet[0].get("down"), feet[1].get("down")], "at": [own * (feet[0].get("at") as Vector3), own * (feet[1].get("at") as Vector3)]})


static func _span(some: Array) -> float:
	return some.max() - some.min()


func _character() -> void:
	if _paces.size() != 1 or _life.is_empty() or float(_paces.keys()[0]) < 0.45:
		return
	var pace: float = _paces.keys()[0]
	var lands: Array = [[], []]       # ticks each foot comes down
	var held: Array = [0, 0]
	var wide: Array = []
	for i: int in range(1, _life.size()):
		for f: int in 2:
			held[f] += int(_life[i]["down"][f])
			if _life[i]["down"][f] and not _life[i - 1]["down"][f]:
				lands[f].append(i)
				wide.append(absf(_life[i]["at"][0].x - _life[i]["at"][1].x))
	if lands[0].size() < 3 or lands[1].size() < 3:
		return
	var stride: float = float(lands[0][-1] - lands[0][0]) / (lands[0].size() - 1)
	var first: int = lands[0][0]
	var whole: Array = _life.slice(first, lands[0][-1])      # whole strides only
	var of := func(key: String) -> Array: return whole.map(func(r: Dictionary) -> float: return r[key])
	var low := 0
	for i: int in int(stride * 0.5):                   # when, after the left foot lands, he is lowest
		if _life[first + i]["y"] < _life[first + low]["y"]:
			low = i
	var most := {"hip": [-INF, 0], "ribs": [-INF, 0]}
	for i: int in int(stride):
		for key: String in most:
			if _life[first + i][key] > most[key][0]:
				most[key] = [_life[first + i][key], i]
	var leans: Array = of.call("lean")
	print("CHARACTER at %.1f m/s" % pace)
	print("  stride %.2f m in %.0f ticks, feet %.2f m apart, down %.2f and %.2f of it" % [pace * stride / 60.0, stride, wide.reduce(func(a: float, b: float) -> float: return a + b) / wide.size(), held[0] / float(_life.size()), held[1] / float(_life.size())])
	print("  hips: rise and fall %.3f, sway %.3f, lowest %.0f%% of a stride after landing; head rises and falls %.3f" % [_span(of.call("y")), _span(of.call("x")), 100.0 * low / stride, _span(of.call("head"))])
	print("  chest leans %.0f degrees, moves %.0f; pelvis turns %.0f, ribs %.0f, ribs %.0f%% of a stride after the pelvis (50 is against it)" % [leans.reduce(func(a: float, b: float) -> float: return a + b) / leans.size(), _span(leans), _span(of.call("hip")), _span(of.call("ribs")), 100.0 * fposmod((most["ribs"][1] - most["hip"][1]) / stride, 1.0)])
	print("  hands travel %.2f (left) and %.2f (right) m forward and back" % [_span(whole.map(func(r: Dictionary) -> float: return r["hands"][0])), _span(whole.map(func(r: Dictionary) -> float: return r["hands"][1]))])


func _report() -> int:
	var bad: PackedStringArray = []
	print("BONES (m)")
	for bone: String in _bones:
		var s: Array = _bones[bone]
		print("  %-10s %.3f to %.3f" % [bone, s[0], s[1]])
		if s[1] - s[0] > GAP:
			bad.append("%s changes length by %.3f m: the joint comes apart, or the limb reaches further than it can" % [bone, s[1] - s[0]])
	print("JOINTS (inner angle, 180 is straight)")
	for key: String in _bends:
		var all: Array = _bends[key]
		var rule: Array = JOINTS[key.left(-2)]
		var fast := 0.0
		var jerk := 0.0
		for i: int in range(1, all.size()):
			fast = maxf(fast, absf(all[i] - all[i - 1]))
			if i > 1:
				jerk = maxf(jerk, absf(all[i] - 2.0 * all[i - 1] + all[i - 2]))
		print("  %-8s %5.1f to %5.1f   fastest %4.1f a tick, sharpest %4.1f" % [key, all.min(), all.max(), fast, jerk])
		if all.min() < rule[4]:
			bad.append("%s folds to %.0f degrees (least %.0f)" % [key, all.min(), rule[4]])
		if all.max() > rule[5]:
			bad.append("%s locks straight at %.0f degrees (most %.0f)" % [key, all.max(), rule[5]])
		if fast > SNAP:
			bad.append("%s turns %.1f degrees in one tick" % [key, fast])
		if jerk > JERK:
			bad.append("%s jerks: its turning changes by %.1f degrees between two ticks" % [key, jerk])
		if _folds.has(key):
			bad.append("%s folds the wrong way on %d of %d ticks" % [key, _folds[key], all.size()])
	print("FEET")
	for foot: String in _sinks:
		var slide: Array = _slides.get(foot, [0.0, 0, 0.0])
		print("  %-8s slides %.4f m at most in a tick while down, lowest %.3f" % [foot, slide[0], _sinks[foot]])
		if slide[0] > SLIDE:
			bad.append("%s slides %.3f m in tick %d while it is down (%s)" % [foot, slide[0], slide[1], "just landed, toes still up" if slide[2] < -1.0 else "heel coming up" if slide[2] > 4.0 else "flat"])
		if _sinks[foot] < -0.02:
			bad.append("%s goes %.3f m under the floor" % [foot, -_sinks[foot]])
	for pair: String in _near:
		var n: Array = _near[pair]
		print("  %s: %.3f m apart at the closest, tick %d" % [pair, n[0], n[1]])
		if n[2] > 0:
			bad.append("%s run into each other: %.3f m apart, too close on %d ticks" % [pair, n[0], n[2]])
	print("HIPS  %.3f to %.3f m, rise and fall %.3f" % [_hips.min(), _hips.max(), _hips.max() - _hips.min()])
	_character()
	for one: String in bad:
		print("FAIL  ", one)
	print("%d to fix" % bad.size())
	return bad.size()
