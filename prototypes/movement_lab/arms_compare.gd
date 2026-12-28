extends SceneTree
## The body of the game and the body on trial through the same test, on the same tick. For each move: limbs inside the body before and
## after, how fast an elbow ever turns, whether both hands are still on the pole, and how far the trial moved what the pose was drawn for.
##   godot --headless --path <game> --script <abs>/arms_compare.gd -- [--plan=no] [--part=0/3] [--who=man|wolf] [--only=a,b] [--json=/abs/out.json]

const TESTS: Dictionary = {"stand": {"ticks": 400, "ready": false}, "guard": {"ticks": 200}, "walk": {"go": 1.4, "ticks": 260}, "run": {"go": 6.5, "ticks": 260, "ready": false}, "run_ready": {"go": 6.5, "ticks": 200}, "start_stop": {"go": -1.0, "ticks": 400, "ready": false}}
var Drive: GDScript
var Volumes: GDScript


class Seen:
	var hits: Dictionary = {}
	var step: float = 0.0
	var jerk: float = 0.0
	var off_pole: float = 0.0
	var was: Dictionary = {}
	var cut_deep: float = 0.0        # deepest while the iron cuts


func _init() -> void:
	_go.call_deferred()


func _go() -> void:
	var here: String = (get_script() as GDScript).resource_path.get_base_dir()
	Drive = load(here + "/drive.gd")
	Volumes = load(here + "/volumes.gd")
	var all := {}
	for who: String in ["man", "wolf"]:
		if Args.get_value("who", who) != who:
			continue
		var makers: Array = [HeroReeve if who == "man" else ArtsWolf, load(here + "/%s_new.gd" % who)]
		var probe: HeroRig = makers[0].new()
		root.add_child(probe)
		ArtPoses.teach(probe)
		var tests := TESTS.duplicate(true)
		for move: String in probe.moves:
			var last := int((probe.moves[move] as Keyed).last)
			tests[move] = {"move": [[move, last]], "lead": 40, "ticks": 40 + last + 30}
		probe.free()
		var usec := 0
		var baked := 0
		var ticks := 0
		var part := Args.get_value("part", "0/1").split("/")
		var nth := -1
		for name: String in tests:
			nth += 1
			if nth % int(part[1]) != int(part[0]):
				continue
			if Args.get_value("only") != "" and name not in Args.get_value("only").split(","):
				continue
			var spec: Dictionary = tests[name]
			if spec.has("go"):
				var pace: float = spec["go"]
				spec["go"] = func(t: int) -> Vector3: return Vector3(0, 0, pace if pace > 0.0 else 6.5 if (t / 70) % 2 == 1 else 0.0)
			var rigs: Array = []
			var runs: Array = []
			var plan: RefCounted = null
			if Args.get_value("plan", "yes") == "yes":
				plan = load(here + "/arm_plan.gd").new()
				if spec.has("move") and name not in ["turn", "wake", "rise", "fold", "die_in"]:
					var began := Time.get_ticks_msec()
					plan.make(makers[1], name, root)
					baked += Time.get_ticks_msec() - began
			for m: GDScript in makers:
				var rig: HeroRig = m.new()
				root.add_child(rig)
				rigs.append(rig)
				runs.append(Drive.new(rig, spec))
				runs[-1].ready()
				if m == makers[1]:
					rig.plan = plan
			var saw := [Seen.new(), Seen.new()]
			var struck := 0.0            # the same for the head of the weapon, only while it cuts
			var moved := [0.0, 0.0]      # the lead hand and the weapon's head: the furthest from where the game draws them
			for i: int in int(spec["ticks"]):
				for j: int in 2:
					runs[j].step()
				var now_t := float(int(runs[0].t) - int(spec.get("lead", 0)))
				var cuts: bool = runs[0]._move != "" and (rigs[0].sweeping(name, now_t) if who == "man" else makers[1].cutting(name, now_t))
				for j: int in 2:
					if i >= 5:
						_see(saw[j], rigs[j], i + 1 - int(spec.get("lead", 0)), cuts)
				moved[0] = maxf(moved[0], _at(rigs[0], "fist_r").distance_to(_at(rigs[1], "fist_r")))
				moved[1] = maxf(moved[1], _head(rigs[0]).distance_to(_head(rigs[1])))
				if cuts:
					struck = maxf(struck, _head(rigs[0]).distance_to(_head(rigs[1])))
			usec += rigs[1].arms_room.cost_usec
			ticks += int(spec["ticks"])
			var line := PackedStringArray()
			var out := {}
			for j: int in 2:
				var deep := 0.0
				var sum := 0
				var worst := ""
				for what: String in saw[j].hits:
					sum += saw[j].hits[what][2]
					if saw[j].hits[what][0] > deep:
						deep = saw[j].hits[what][0]
						worst = "%s t%d" % [what, saw[j].hits[what][1]]
				line.append("%4.0f mm %4d ticks, elbow %.2f/%.2f, off pole %3.0f mm (%s)" % [deep * 1000, sum, saw[j].step, saw[j].jerk, saw[j].off_pole * 1000, worst])
				out[["now", "new"][j]] = {"hits": saw[j].hits, "elbow_step": saw[j].step, "elbow_jerk": saw[j].jerk, "off_pole": saw[j].off_pole, "cut_deep": saw[j].cut_deep}
			out["struck"] = struck
			out["hand_moved"] = moved[0]
			out["head_moved"] = moved[1]
			all["%s/%s" % [who, name]] = out
			print("%s %-19s %s\n%25s %s | hand %.0f mm, head %.0f mm" % [who, name, line[0], "->", line[1], moved[0] * 1000, moved[1] * 1000])
			for rig: HeroRig in rigs:
				rig.free()
		print("%s: the arms on trial cost %.0f us a tick here; making the plans took %d ms" % [who, float(usec) / maxi(1, ticks), baked])
	if Args.get_value("json") != "":
		FileAccess.open(Args.get_value("json"), FileAccess.WRITE).store_string(JSON.stringify(all, " "))
	quit()


func _at(rig: HeroRig, id: String) -> Vector3:
	return rig.global_transform.affine_inverse() * (rig._parts[id] as Node3D).global_position


func _head(rig: HeroRig) -> Vector3:
	return rig.global_transform.affine_inverse() * ((rig._parts["sword"] as Node3D).global_transform * Vector3(0, -1.2, 0))


func _see(saw: Seen, rig: HeroRig, t: int, cuts: bool) -> void:
	for s: String in ["_l", "_r"]:
		var e := _at(rig, "fore" + s)
		if saw.was.has(s):
			var v: Vector3 = e - saw.was[s]
			saw.step = maxf(saw.step, v.length())
			if saw.was.has("v" + s):
				saw.jerk = maxf(saw.jerk, v.distance_to(saw.was["v" + s]))
			saw.was["v" + s] = v
		saw.was[s] = e
	if rig is HeroReeve and rig._last.get("gl", 0.0) > 0.99:
		var pole: Transform3D = (rig._parts["sword"] as Node3D).global_transform
		var palm: Vector3 = (rig._parts["fist_l"] as Node3D).global_transform * HeroReeve.PALM
		saw.off_pole = maxf(saw.off_pole, Vector2((pole.affine_inverse() * palm).x, (pole.affine_inverse() * palm).z).length())
	var seen: Dictionary = Volumes.look(rig)
	for what: String in seen:
		if cuts:
			saw.cut_deep = maxf(saw.cut_deep, seen[what])
		if seen[what] > Volumes.GRAZE:
			var h: Array = saw.hits.get_or_add(what, [0.0, 0, 0])
			saw.hits[what] = [maxf(h[0], seen[what]), t if seen[what] > h[0] else h[1], h[2] + 1]
