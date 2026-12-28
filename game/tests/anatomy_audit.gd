extends Node
## Which limbs, claws and weapon are inside the body's own flesh, how deep, on which ticks and for how long, in everything the two
## bodies do: standing, going, every move by itself, moves cut short by others, the change, and blows beside walls. The place
## half way between two ticks is asked as well. Volumes and joint limits: Anatomy. Meant contacts are counted apart.
##   godot --headless --path game res://tests/anatomy_audit.tscn -- [--who=man|wolf] [--only=iron_verdict,idle] [--part=0/3] [--json=/abs/out.json] [--ticks]

const REST: Dictionary = {"man": ["idle", "ready", "braced", "walk", "run", "stop_and_go", "turning"], "wolf": ["idle", "ready", "walk", "stalk", "gallop", "stop_and_go", "turning"]}
## What a blow follows in the game, and on which tick of that one at the earliest (`next` in ReeveSim).
const FOLLOWS: Dictionary = {&"cut_back": [&"cut_down", 17], &"cut_fall": [&"cut_back", 17], &"reave_b": [&"reave_a", 16], &"reave_c": [&"reave_b", 16], &"claw_b": [&"claw_a", 8]}

var all: Dictionary = {}
var cam: Camera3D
var quiet: bool = false              # somebody else asks (`one`): nothing by itself


## What one test saw.
class Seen:
	var hits: Dictionary = {}          # "limb in part" -> [deepest, on tick, ticks, longest run of them, deepest while it cuts]
	var runs: Dictionary = {}
	var strained: Dictionary = {}      # joint -> [worst, on tick, ticks, what it may]
	var ticks: int = 0
	var worst: float = 0.0
	var step: float = 0.0              # metres an elbow or a knee goes in a tick, in the trunk's own space, at most
	var jerk: float = 0.0              # and how much that changes from one tick to the next
	var shakes: int = 0                # ticks it turned back on itself twice in a row by more than a centimetre
	var off: float = 0.0               # metres his left palm is off the pole when the pose says it holds it
	var far: float = 0.0               # metres in front of him the pole gets while it cuts, level
	var was: Dictionary = {}
	var armed: bool = true             # in the change the view moves the fork, not the body: alone it is not where it is seen

	func look(rig: HeroRig, t: int, cuts: bool, lines: Array) -> void:
		ticks += 1
		var now: Array = [Anatomy.limbs(rig), Anatomy.trunk(rig), Anatomy.pole(rig) if armed else []]
		var found := {}
		for c: Array in Anatomy.among(now[0], now[1], now[2]):
			found["%s in %s" % [c[0], c[1]]] = c[2]
		if was.has("all") and was["rig"] == rig:      # half way to here
			var before: Array = was["all"]
			var half := {}
			for limb: String in now[0]:
				half[limb] = [(now[0][limb][0] as Vector3).lerp(before[0][limb][0], 0.5), (now[0][limb][1] as Vector3).lerp(before[0][limb][1], 0.5)]
			var parts: Array = []
			for i: int in (now[1] as Array).size():
				parts.append([now[1][i][0], (now[1][i][1] as Transform3D).orthonormalized().interpolate_with((before[1][i][1] as Transform3D).orthonormalized(), 0.5), now[1][i][2]])
			var iron: Array = [] if now[2].is_empty() or before[2].is_empty() else [(now[2][0] as Vector3).lerp(before[2][0], 0.5), (now[2][1] as Vector3).lerp(before[2][1], 0.5)]
			for c: Array in Anatomy.among(half, parts, iron):
				var name := "%s in %s" % [c[0], c[1]]
				found[name] = maxf(c[2], found.get(name, 0.0))
		was["all"] = now
		if cuts and not (now[2] as Array).is_empty():
			for end: Vector3 in now[2]:
				var off := rig.global_transform.affine_inverse() * end
				if off.z > 0.0:
					far = maxf(far, Vector2(off.x, off.z).length())
		was["rig"] = rig
		for name: String in found:
			var deep: float = found[name]
			var h: Array = hits.get_or_add(name, [0.0, 0, 0, 0, 0.0])
			runs[name] = [t, runs[name][1] + 1 if runs.has(name) and runs[name][0] == t - 1 else 1]
			hits[name] = [maxf(h[0], deep), t if deep > h[0] else h[1], h[2] + 1, maxi(h[3], runs[name][1]), maxf(h[4], deep if cuts else 0.0)]
			worst = maxf(worst, deep)
			lines.append("  %s%3d  %-20s %3.0f mm" % ["*" if cuts else " ", t, name, deep * 1000.0])
		for one: Array in Anatomy.strained(rig):
			var h: Array = strained.get_or_add(one[0], [one[1], t, 0, one[2]])
			var more := absf(float(one[1]) - float(one[2])) > absf(float(h[0]) - float(h[3]))
			strained[one[0]] = [one[1] if more else h[0], t if more else h[1], h[2] + 1, one[2]]
		var back := rig.global_transform.affine_inverse()
		for id: String in ["fore_l", "fore_r", "shin_l", "shin_r"]:
			var at: Vector3 = back * (rig._parts[id] as Node3D).global_position
			if was.has(id):
				var v: Vector3 = at - was[id]
				step = maxf(step, v.length())
				if was.has("v" + id):
					var v0: Vector3 = was["v" + id]
					jerk = maxf(jerk, v.distance_to(v0))
					var turned := v.dot(v0) < 0.0 and minf(v.length(), v0.length()) > 0.010
					if turned and was.get("t" + id, -9) == t - 1:
						shakes += 1
					if turned:
						was["t" + id] = t
				was["v" + id] = v
			was[id] = at
		if rig is HeroReeve and float(rig._last.get("gl", 0.0)) > 0.99 and float(rig._last.get("gr", 1.0)) > 0.99:
			var palm: Vector3 = (rig as HeroReeve).sword.affine_inverse() * ((rig._parts["fist_l"] as Node3D).global_transform * HeroPierced.PALM)
			off = maxf(off, Vector2(palm.x, palm.z).length())
		elif rig is WolfReeve and (rig as WolfReeve)._both() >= 1.0:
			var palm: Vector3 = (rig as WolfReeve).fork.affine_inverse() * ((rig._parts["fist_l"] as Node3D).global_transform * WolfReeve.SECOND)
			off = maxf(off, Vector2(palm.x, palm.z).length())


## One thing one body does, for a test that has limits of its own.
func one(who: String, name: String) -> Seen:
	var seen := Seen.new()
	_alone(who, name, seen, [])
	return seen


func _ready() -> void:
	if quiet:
		return
	cam = Camera3D.new()
	add_child(cam)
	await get_tree().process_frame
	var only := Args.get_value("only").split(",", false)
	var part := Args.get_value("part", "0/1").split("/")
	var n := -1
	for who: String in ["man", "wolf"]:
		if Args.get_value("who", who) != who:
			continue
		var probe := _body(who)
		var names: Array = REST[who].duplicate()
		for move: String in probe.moves:
			names.append(move)
			names.append(move + ">dash")
			names.append(move + ">stop")
		names.append_array(["change", "walls"])
		if who == "man":
			names.append("chain")
		else:
			names.append_array(["claws", "chain"])
		probe.free()
		for name: String in names:
			n += 1
			if n % int(part[1]) != int(part[0]) or not only.is_empty() and name not in only and name.get_slice(">", 0) not in only:
				continue
			var seen := Seen.new()
			var lines: Array = []
			match name:
				"change", "walls", "chain", "claws":
					_live(who, name, seen, lines)
				_:
					_alone(who, name, seen, lines)
			_tell(who, name, seen, lines)
	if Args.get_value("json") != "":
		FileAccess.open(Args.get_value("json"), FileAccess.WRITE).store_string(JSON.stringify(all, " "))
	get_tree().quit()


func _body(who: String) -> HeroRig:
	var rig: HeroRig = HeroReeve.new() if who == "man" else ArtsWolf.new()
	add_child(rig)
	ArtPoses.teach(rig)
	return rig


static func cuts(rig: HeroRig, move: String, t: float) -> bool:
	if rig is HeroReeve:
		return (rig as HeroReeve).sweeping(move, t)
	for table: Dictionary in [WolfReeve.FORKED, WolfReeve.STROKES]:
		if table.has(move) and table[move] is Vector2 and t >= table[move].x and t <= table[move].y:
			return true
	return false


## One body on an endless floor, driven by hand. `move>dash`: cut short by a dodge a third of the way; `move>stop`: cut short in the middle, back to nothing.
func _alone(who: String, name: String, seen: Seen, lines: Array) -> void:
	var rig := _body(who)
	var move := name.get_slice(">", 0) if rig.moves.has(name.get_slice(">", 0)) else ""
	var how := name.get_slice(">", 1) if name.contains(">") else ""
	seen.armed = move not in ["turn", "wake", "rise", "fold"]
	var last := int((rig.moves[move] as Keyed).last) if move != "" else 0
	var ends := last if how == "" else maxi(4, last / (3 if how == "dash" else 2))
	var from: Array = FOLLOWS.get(StringName(move), ArtPoses.AFTER.get(StringName(move), GuardPoses.AFTER.get(StringName(move), [])))      # what it follows in the game
	var guards := GuardPoses.KEYS.has(StringName(move))
	var ready := move != "" or name in ["ready", "braced", "stalk"]
	var vel := Vector3.ZERO
	var yaw := 0.0
	for i: int in (40 + ends + 45 if move != "" else 420):
		var t := i - 39
		var now := move if move != "" and t >= 1 and t <= ends else ""
		var at := t
		if t < 1 and t > -9 and not from.is_empty():
			now = String(from[0])
			at = int(from[1]) + t
		var want := 0.0
		match name:
			"walk", "stalk": want = 1.4
			"run", "gallop": want = 6.5
			"turning": want = 5.0
			"stop_and_go": want = [0.0, 1.4, 6.5, 0.0, 6.5, 1.4][(i / 70) % 6]
		if name == "turning":
			yaw += deg_to_rad(4.0 if (i / 60) % 2 == 0 else -6.0)
		vel = vel.lerp(Basis(Vector3.UP, yaw) * Vector3(0, 0, want), 0.24)
		if vel.length() < 0.05 and want == 0.0:
			vel = Vector3.ZERO
		if rig is HeroReeve:
			(rig as HeroReeve).sheathed = not ready
			(rig as HeroReeve).braced = move_toward((rig as HeroReeve).braced, 1.0, 0.2) if name == "braced" and i > 60 and i % 160 < 110 or guards and t < 1 else move_toward((rig as HeroReeve).braced, 0.0, 0.08)
		else:
			(rig as WolfReeve).wary = 60 if ready else 0
		rig.dashing = clampf(float(t - ends) / 20.0, 0.0, 1.0) if how == "dash" and t > ends and t < ends + 20 else 0.0
		rig.global_basis = Basis(Vector3.UP, yaw)
		rig.global_position += vel / 60.0
		rig.set("going", vel)
		var pose := rig.moves.get(now) as ArtPose
		if pose != null:
			pose.stand(rig.global_transform, float(at), {"fl": rig.get("gait").feet[0].at, "fr": rig.get("gait").feet[1].at})
		rig.tick(now, float(at) if now != "" else 0.0, vel.length(), 0.0)
		if i > 5 and (from.is_empty() or t > 0):
			seen.look(rig, t if move != "" else i, now != "" and cuts(rig, now, t), lines)
	rig.free()


## The game itself: one blow running into the next, the change, and the same beside stone.
func _live(who: String, name: String, seen: Seen, lines: Array) -> void:
	var beast := who == "wolf"
	var sim := ArtsSim.new(5)
	for a: Art in sim.kit.book.learnt():
		sim.kit.grant(a.id)
	var view := ArtsView.new("reeve")
	add_child(view)
	view.setup(sim)
	var starts: Array = [[sim.terrain.grounded(Vector3(62, 0, -42)), Vector3.FORWARD]]
	if name == "walls":
		var finder: Object = (load("res://tests/body_audit.gd") as GDScript).new()
		finder.set("map", sim.vale())
		var spots: Array = finder.call("_spots")
		finder.free()
		starts = []
		for i: int in range(0, spots.size(), 25):
			starts.append(spots[i])
	var asks: Array = {"chain": ["light", "light", "light", "heavy", "light", "light", "art1", "light", "art2", "dash", "light", "art3", "heavy", "dash", "heavy", "light"], "claws": ["light", "light", "light", "heavy", "light"], "change": [], "walls": ["light", "art1", "light", "art2", "light", "light", "art3", "heavy"]}[name]
	var t := 0
	for k: int in starts.size():
		sim.foes.clear()
		sim._start("", 0, 0)
		sim.set_hour("night" if beast else "day")
		sim.become(beast)
		sim._fill()
		sim.pos = starts[k][0]
		sim.prev = sim.pos
		sim.vel = Vector3.ZERO
		sim.facing = starts[k][1]
		sim.yaw = rad_to_deg(atan2(-sim.facing.x, -sim.facing.z))
		if name == "change":      # from this body into the other
			sim.clock = sim._ends()[2 if beast else 1] - 20
		var n := 0
		var long := 420 if name == "change" else 110 if name == "walls" else asks.size() * 34 + 60
		var next := 30
		for i: int in long:
			sim.hp = 100.0
			sim.stamina = 100.0
			sim.foes.clear()
			sim.blunt.clear()
			var cmds: Array = []
			if name == "walls" and i in [30, 64]:
				cmds = [{"do": asks[(k * 2 + int(i == 64)) % asks.size()]}]
			elif name in ["chain", "claws"] and i >= next and n < asks.size() and (sim.action == "" or sim.action_t >= 14):
				cmds = [{"do": asks[n]}]
				n += 1
				next = i + 16 + (n * 7) % 22
			var stick := Vector2(0, 1) if name == "walls" and i < 30 or name == "claws" else Vector2.ZERO
			var hour := sim.clock
			sim.step(stick, cmds)
			if name != "change":
				sim.clock = hour
			var said := sim.events.duplicate()
			sim.events.clear()
			view.tell(said)
			view.draw(1.0 / 60.0, 1.0, cam)
			t += 1
			if i < 6:
				continue
			var rig: HeroRig = view.rig
			if sim.turn_t > 0:
				rig = view.hound if view.change.is_wolf("trunk") else view.man
			seen.look(rig, t, cuts(rig, view._move_now(), view._move_tick()), lines)
	view.free()


func _tell(who: String, name: String, seen: Seen, lines: Array) -> void:
	var sum := 0
	var out := PackedStringArray()
	var order: Array = seen.hits.keys()
	order.sort_custom(func(a: String, b: String) -> bool: return seen.hits[a][0] > seen.hits[b][0])
	for what: String in order:
		sum += seen.hits[what][2]
		if out.size() < 5:
			out.append("%s %.0f mm t%d, %d ticks (%d in a row)" % [what, seen.hits[what][0] * 1000.0, seen.hits[what][1], seen.hits[what][2], seen.hits[what][3]])
	var bent := PackedStringArray()
	for j: String in seen.strained:
		bent.append("%s %.0f (%.0f) t%d, %d ticks" % [j, seen.strained[j][0], seen.strained[j][3], seen.strained[j][1], seen.strained[j][2]])
	all["%s/%s" % [who, name]] = {"hits": seen.hits, "strained": seen.strained, "ticks": seen.ticks, "sum": sum, "worst": seen.worst, "step": seen.step, "jerk": seen.jerk, "shakes": seen.shakes, "off": seen.off}
	print("%-4s %-24s %3.0f mm %4d limb-ticks of %4d | joint %.2f/%.2f m, shakes %d, palm off %3.0f mm | %s%s" % [who, name, seen.worst * 1000.0, sum, seen.ticks, seen.step, seen.jerk, seen.shakes, seen.off * 1000.0, "; ".join(out) if not out.is_empty() else "clear", " || " + "; ".join(bent) if not bent.is_empty() else ""])
	if Args.has("ticks"):
		for line: String in lines:
			print(line)
