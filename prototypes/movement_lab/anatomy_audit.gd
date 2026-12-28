extends SceneTree
## Every move of both bodies, tick by tick, coming in from the guard and going back to it: what is inside the body, how deep, when, how long.
##   godot --headless --path <game> --script <abs>/anatomy_audit.gd -- [--body=now|new] [--only=iron_verdict] [--json=/abs/out.json]

var Drive: GDScript
var Volumes: GDScript


func _init() -> void:
	_go.call_deferred()


func _go() -> void:
	var here: String = (get_script() as GDScript).resource_path.get_base_dir()
	Drive = load(here + "/drive.gd")
	Volumes = load(here + "/volumes.gd")
	var fresh := Args.get_value("body", "now") == "new"
	var all := {}
	for who: String in ["man", "wolf"]:
		var maker: GDScript = load(here + "/%s_new.gd" % who) if fresh else (HeroReeve if who == "man" else ArtsWolf)
		var probe: HeroRig = maker.new()
		root.add_child(probe)
		ArtPoses.teach(probe)
		var tests := {"stand": {"ticks": 400, "ready": false}, "guard": {"ticks": 200}, "walk": {"go": 1.4, "ticks": 260}, "run": {"go": 6.5, "ticks": 260, "ready": false}, "run_ready": {"go": 6.5, "ticks": 200}, "start_stop": {"go": -1.0, "ticks": 400, "ready": false}}
		for move: String in probe.moves:
			tests[move] = {"move": [[move, int((probe.moves[move] as Keyed).last)]], "lead": 40, "ticks": 40 + int((probe.moves[move] as Keyed).last) + 30}
		probe.free()
		for name: String in tests:
			if Args.get_value("only") != "" and name not in Args.get_value("only").split(","):
				continue
			var spec: Dictionary = tests[name]
			if spec.has("go"):
				var pace: float = spec["go"]
				spec["go"] = func(t: int) -> Vector3: return Vector3(0, 0, pace if pace > 0.0 else 6.5 if (t / 70) % 2 == 1 else 0.0)
			var rig: HeroRig = maker.new()
			root.add_child(rig)
			var d: RefCounted = Drive.new(rig, spec)
			d.ready()
			var hits := {}
			var was := {}
			var snap := 0.0
			for i: int in int(spec["ticks"]):
				d.step()
				for s: String in ["_l", "_r"]:
					var e: Vector3 = rig.global_transform.affine_inverse() * (rig._parts["fore" + s] as Node3D).global_position
					if was.has(s) and i > 5:
						snap = maxf(snap, e.distance_to(was[s]))
					was[s] = e
				if i < 5:
					continue
				var seen: Dictionary = Volumes.look(rig)
				for what: String in seen:
					if seen[what] > Volumes.GRAZE:
						var h: Array = hits.get_or_add(what, [0.0, 0, 0])
						hits[what] = [maxf(h[0], seen[what]), i + 1 - int(spec.get("lead", 0)) if seen[what] > h[0] else h[1], h[2] + 1]
			all["%s/%s" % [who, name]] = {"hits": hits, "elbow_step": snap}
			var line := PackedStringArray()
			for what: String in hits:
				line.append("%s %.0f mm at %d, %d ticks" % [what, hits[what][0] * 1000.0, hits[what][1], hits[what][2]])
			print("%-5s %-20s elbow %.2f m/tick | %s" % [who, name, snap, "; ".join(line) if not line.is_empty() else "clear"])
			rig.free()
	if Args.get_value("json") != "":
		FileAccess.open(Args.get_value("json"), FileAccess.WRITE).store_string(JSON.stringify(all, " "))
	quit()
