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
##   --weapon=0.03   metres the held weapon must keep above the floor at a run; walking it may be a staff or dragged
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
const DEEP: float = 0.02         # metres a hand or the weapon may sink into a body part before it counts; armour and cloth hide less than that
const TOE_UP: float = 0.03       # metres the lowest point of a foot may be off the floor while it is meant to stand
const LOOP: float = 0.02         # metres a joint may be elsewhere at the same moment of the next stride
const GAP: float = 0.012         # metres a bone may be longer or shorter than itself

var _bones: Dictionary = {}      # bone -> [shortest, longest]
var _bends: Dictionary = {}      # joint -> per tick inner angles
var _folds: Dictionary = {}      # joint -> ticks folded the wrong way
var _slides: Dictionary = {}
var _sinks: Dictionary = {}
var _near: Dictionary = {}       # pair -> [closest, tick, ticks too close]
var _hips: Array[float] = []
var _solid: Dictionary = {}      # part -> bands of [y, middle, half width and depth], from its own mesh
var _skins: Dictionary = {}      # mesh -> some of its points
var _hits: Dictionary = {}       # "hand in thigh" -> [deepest, tick, ticks]
var _under: Dictionary = {}     # foot -> [its lowest point, tick, roll]
var _high: Dictionary = {}       # foot -> [furthest off the floor while down, tick]
var _low: Array = [INF, 0]       # the weapon's lowest point
var _late_low: float = -1.0
var _tour: Array = []            # per tick: phase and where the joints are, seen from the body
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
			_touch(rig, t)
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


## Points of a mesh in its own space, at most about 160.
func _skin(part: Node3D) -> PackedVector3Array:
	var mesh: Mesh = part.get("mesh") if part is MeshInstance3D else null
	if mesh == null:
		return PackedVector3Array()
	if not _skins.has(mesh):
		var all := mesh.get_faces()
		var some := PackedVector3Array()
		var by := maxi(1, all.size() / 160)
		if by % 3 == 0:
			by += 1
		for i: int in range(0, all.size(), by):
			some.append(all[i])
		_skins[mesh] = some
	return _skins[mesh]


## A part as a pile of ovals, one per slice of its length. Spikes and plates that stick out of a slice are left out of it.
func _bands(part: Node3D) -> Array:
	var mesh: Mesh = part.get("mesh")
	if not _solid.has(mesh):
		var all := mesh.get_faces()
		var box := mesh.get_aabb()
		var n := clampi(int(box.size.y / 0.05), 2, 14)
		var out: Array = []
		for i: int in n:
			var xs: Array = []
			var zs: Array = []
			for p: Vector3 in all:
				if absf((p.y - box.position.y) / box.size.y * n - i - 0.5) < 0.9:
					xs.append(p.x)
					zs.append(p.z)
			if xs.size() < 9:
				out.append(null)
				continue
			xs.sort()
			zs.sort()
			var a := xs.size() / 8
			var b := xs.size() - 1 - a
			out.append([(xs[a] + xs[b]) * 0.5, (zs[a] + zs[b]) * 0.5, maxf(0.01, (xs[b] - xs[a]) * 0.5), maxf(0.01, (zs[b] - zs[a]) * 0.5)])
		_solid[mesh] = [box, out]
	return _solid[mesh]


## How deep a point is inside a part, in metres; 0 outside.
func _depth(p: Vector3, part: Node3D) -> float:
	var own := _bands(part)
	var box: AABB = own[0]
	var q := part.global_transform.affine_inverse() * p
	if q.y < box.position.y or q.y >= box.end.y:
		return 0.0
	var band: Variant = own[1][int((q.y - box.position.y) / box.size.y * own[1].size())]
	if band == null:
		return 0.0
	var r := Vector2((q.x - band[0]) / band[2], (q.z - band[1]) / band[3]).length()
	return maxf(0.0, (1.0 - r) * minf(band[2], band[3])) * part.global_basis.x.length()


## A hand with its fingers (its children, or kept in `_fingers` or `_digits` by side), or a foot with its toes.
static func _limb(rig: Node3D, id: String) -> Array:
	var parts: Dictionary = rig.get("_parts")
	var side := id.right(2)
	var out: Array = [parts[id]] + (parts[id] as Node3D).find_children("*", "MeshInstance3D", true, false)
	if id.begins_with("foot") and parts.has("toes" + side):
		out.append(parts["toes" + side])
	if id.begins_with("fist"):
		for kept: String in ["_fingers", "_digits"]:
			if rig.get(kept) is Dictionary and (rig.get(kept) as Dictionary).has(side):
				for one: Variant in rig.get(kept)[side]:
					for node: Variant in (one if one is Array else [one]):
						if node is MeshInstance3D and not node in out:
							out.append(node)
	return out.filter(func(one: Node3D) -> bool: return one.is_visible_in_tree())


func _hit(what: String, deep: float, t: int) -> void:
	var was: Array = _hits.get_or_add(what, [0.0, 0, 0])
	_hits[what] = [maxf(was[0], deep), t if deep > was[0] else was[1], was[2] + int(deep > DEEP)]


## Hands and weapon against the body, feet and weapon against the floor (which is at 0), and the pose for _loop.
func _touch(rig: Node3D, t: int) -> void:
	var parts: Dictionary = rig.get("_parts")
	var body: Array = ["hips", "chest", "head", "thigh_l", "thigh_r", "shin_l", "shin_r"].filter(func(id: String) -> bool: return parts.has(id))
	for side: String in ["_l", "_r"]:
		var points: Array = []
		for part: Node3D in _limb(rig, "fist" + side):
			for p: Vector3 in _skin(part):
				points.append(part.global_transform * p)
		for id: String in body:
			var deep := 0.0
			for p: Vector3 in points:
				deep = maxf(deep, _depth(p, parts[id]))
			if deep > 0.0:
				_hit("hand%s in %s" % [side, id], deep, t)
	var held: bool = parts.has("sword") and (parts["sword"] as Node3D).visible and (not rig.get("armed") is float or rig.get("armed") > 0.99)
	if held:
		var sword: Node3D = parts["sword"]
		var points: Array = Array(_skin(sword)).map(func(p: Vector3) -> Vector3: return sword.global_transform * p)
		var box := (sword.get("mesh") as Mesh).get_aabb()
		for i: int in 40:   # the pole between its rings
			points.append(sword.global_transform * Vector3(0, box.position.y + box.size.y * i / 39.0, 0))
		for p: Vector3 in points:
			if p.y < _low[0]:
				_low = [p.y, t]
		for id: String in body:
			var deep := 0.0
			for p: Vector3 in points:
				deep = maxf(deep, _depth(p, parts[id]))
			if deep > 0.0:
				_hit("weapon in %s" % id, deep, t)
	if not "gait" in rig or rig.get("gait") == null:
		return
	var gait: Object = rig.get("gait")
	var names: Array = ["foot_l", "foot_r", "fist_l", "fist_r"]
	for i: int in mini(gait.feet.size(), int(gait.active)):
		var least := INF
		for part: Node3D in _limb(rig, names[i]):
			for p: Vector3 in _skin(part):
				least = minf(least, (part.global_transform * p).y)
		if least == INF:
			continue
		if least < _under.get(names[i], [0.0])[0]:
			_under[names[i]] = [least, t, gait.feet[i].roll]
		if gait.feet[i].down and least > _high.get(names[i], [0.0])[0]:
			_high[names[i]] = [least, t]
	var own := rig.global_transform.affine_inverse()
	var pose := {}
	for id: String in ["hips", "chest", "head", "foot_l", "foot_r", "fist_l", "fist_r"]:   # knees and elbows are held to JERK
		if parts.has(id):
			pose[id] = own * (parts[id] as Node3D).global_position
	_tour.append([gait.phase, pose])


## The same moment of one stride and the next: a joint that is not where it was means a loop that does not close. Ticks fall
## at other moments of every stride, so a pose is held against the path between the ticks around it, not against one of them.
func _loop() -> Array:
	if _paces.size() != 1 or float(_paces.keys()[0]) < 0.45:
		return []
	var along: Array = []      # strides gone by, so that it never wraps
	var turns := 0
	for i: int in _tour.size():
		turns += int(i > 0 and _tour[i][0] < _tour[i - 1][0])
		along.append(turns + float(_tour[i][0]))
	var worst: Array = [0.0, "hips", 0.0]
	var j := 1
	for i: int in _tour.size():
		if along[i] < 3.0:   # the first strides are still finding their pace
			continue
		while along[j] < along[i] - 1.0:
			j += 1
		for id: String in _tour[i][1]:
			var here: Vector3 = _tour[i][1][id]
			var far := INF
			for n: int in range(maxi(1, j - 1), mini(j + 2, _tour.size())):
				far = minf(far, Geometry3D.get_closest_point_to_segment(here, _tour[n - 1][1][id], _tour[n][1][id]).distance_to(here))
			if far > worst[0]:
				worst = [far, id, _tour[i][0]]
	return worst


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
		"hip": rad_to_deg(atan2(hips.basis.x.z, hips.basis.x.x)), "nod": rad_to_deg(asin(clampf((own * (parts["head"] as Node3D).global_transform).basis.z.normalized().y, -1.0, 1.0))), "ribs": rad_to_deg(atan2(chest.basis.x.z, chest.basis.x.x)), "hands": hands,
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
	print("  hips: rise and fall %.3f, sway %.3f, lowest %.0f%% of a stride after landing; head rises and falls %.3f, nods %.0f degrees" % [_span(of.call("y")), _span(of.call("x")), 100.0 * low / stride, _span(of.call("head")), _span(of.call("nod"))])
	if pace <= 2.5 and (low / stride < 0.03 or low / stride > 0.25):
		_late_low = 100.0 * low / stride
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
	for foot: String in _under:
		var u: Array = _under[foot]
		if u[0] < -0.02:
			bad.append("%s has a point %.3f m under the floor in tick %d, rolled %.0f degrees" % [foot, -u[0], u[1], u[2]])
	for foot: String in _high:
		if _high[foot][0] > TOE_UP:
			bad.append("%s hangs %.3f m over the floor in tick %d while it is meant to stand" % [foot, _high[foot][0], _high[foot][1]])
	print("TOUCHING (depth in the part's own shape, plates and spikes left out)")
	for what: String in _hits:
		var h: Array = _hits[what]
		print("  %s: %.3f m at the deepest, tick %d" % [what, h[0], h[1]])
		if h[2] > 0:
			bad.append("%s: %.3f m deep, tick %d, too deep on %d ticks" % [what, h[0], h[1], h[2]])
	if _low[0] < INF:
		var room := float(_arg("weapon", "0.03"))
		print("  weapon's lowest point %.3f m over the floor, tick %d" % [_low[0], _low[1]])
		if _low[0] < room and _paces.keys().max() > 2.5:
			bad.append("weapon comes to %.3f m from the floor, tick %d (least %.3f)" % [_low[0], _low[1], room])
	var loop := _loop()
	if not loop.is_empty():
		print("LOOP  one stride to the next, %s is up to %.3f m elsewhere at %.2f of it" % [loop[1], loop[0], loop[2]])
		if loop[0] > LOOP + float(_paces.keys()[0]) / 120.0:   # a foot lands on a whole tick, so up to half a tick's travel off
			bad.append("the loop does not close: %s is %.3f m elsewhere one stride later, at %.2f of it" % [loop[1], loop[0], loop[2]])
	print("HIPS  %.3f to %.3f m, rise and fall %.3f" % [_hips.min(), _hips.max(), _hips.max() - _hips.min()])
	_character()
	if _late_low >= 0.0:
		bad.append("hips are lowest %.0f%% of a stride after landing: walking, the weight should drop at about 12" % _late_low)
	for one: String in bad:
		print("FAIL  ", one)
	print("%d to fix" % bad.size())
	return bad.size()
