extends SceneTree
## Plays the real game scene at whatever frame rate Godot is told, and writes down what the hero looked like on every drawn
## frame. Run it once per rate, then compare: a walk that is right at 60 can still fall apart at 30.
##
##   for f in 30 60 144; do godot --headless --fixed-fps $f --path game --script <abs>/frame_rate_check.gd -- \
##       --scene=res://scenes/hero_demo.tscn --hero=reeve --stand --stroll=0:0,30:0.3,150:1,300:0 --ticks=360 --out=/tmp/f$f.json; done
##   godot --headless --path game --script <abs>/frame_rate_check.gd -- --compare=/tmp/f60.json,/tmp/f30.json,/tmp/f144.json
##
## The scene must have `sim` (with `t` and `pos`) and `view.rig` (with `_parts` and `gait`), as vale_lab.gd and its children do.
## Everything after `--` reaches the scene too.

const SHOWN: Array[String] = ["hips", "head", "foot_l", "foot_r", "fist_l", "fist_r"]

## Looks after everything else has moved.
class Eye extends Node:
	var look: Callable

	func _process(_delta: float) -> void:
		look.call()


var _scene: Node
var _rows: Array = []
var _until: int = 0


func _init() -> void:
	_go.call_deferred()


func _arg(key: String, other: String) -> String:
	for one: String in OS.get_cmdline_user_args():
		if one.begins_with("--%s=" % key):
			return one.trim_prefix("--%s=" % key)
	return other


func _go() -> void:
	if _arg("compare", "") != "":
		_compare(_arg("compare", "").split(","))
		quit()
		return
	_until = int(_arg("ticks", "360"))
	_scene = (load(_arg("scene", "res://scenes/hero_demo.tscn")) as PackedScene).instantiate()
	root.add_child(_scene)
	var eye := Eye.new()
	eye.process_priority = 1000
	eye.look = _look
	root.add_child(eye)


func _look() -> void:
	var sim: Object = _scene.get("sim")
	var view: Object = _scene.get("view")
	if sim == null or view == null or view.get("rig") == null or (view.get("rig").get("_parts") as Dictionary).is_empty():
		return
	var rig: Node3D = view.get("rig")
	if int(sim.get("t")) < int(_arg("skip", "20")):
		return
	var parts: Dictionary = rig.get("_parts")
	var row := {"t": sim.get("t"), "phase": rig.get("gait").phase, "ticks": rig.get("_time"), "at": _list(rig.global_position)}
	for id: String in SHOWN:
		row[id] = _list((parts[id] as Node3D).global_position)
	row["down"] = [rig.get("gait").feet[0].down, rig.get("gait").feet[1].down]
	_rows.append(row)
	if int(sim.get("t")) >= _until:
		var out := FileAccess.open(_arg("out", "/tmp/frames.json"), FileAccess.WRITE)
		out.store_string(JSON.stringify(_rows))
		out.close()
		quit()


static func _list(v: Vector3) -> Array:
	return [v.x, v.y, v.z]


static func _at(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


## The first file is the measure for the others. Poses are compared relative to the body, at the same tick of the simulation.
func _compare(files: PackedStringArray) -> void:
	var base: Dictionary = {}
	for file: String in files:
		var rows: Array = JSON.parse_string(FileAccess.get_file_as_string(file))
		var by_tick: Dictionary = {}
		var slide := 0.0
		for i: int in rows.size():
			if not by_tick.has(int(rows[i]["t"])):
				by_tick[int(rows[i]["t"])] = rows[i]
			if i > 0 and rows[i]["t"] != rows[i - 1]["t"]:
				for f: int in 2:
					if rows[i]["down"][f] and rows[i - 1]["down"][f]:
						var moved: Vector3 = _at(rows[i][SHOWN[2 + f]]) - _at(rows[i - 1][SHOWN[2 + f]])
						slide = maxf(slide, Vector2(moved.x, moved.z).length())
		var last: Dictionary = rows[-1]
		print("%s: %d drawn frames, simulation at tick %d, body ticked %d times, a foot that is down moves %.3f m at most (rolling included)" % [file.get_file(), rows.size(), last["t"], last["ticks"], slide])
		if base.is_empty():
			base = by_tick
			continue
		for id: String in SHOWN:
			var worst := 0.0
			var when := 0
			for t: int in by_tick:
				if base.has(t):
					var a: Vector3 = _at(by_tick[t][id]) - _at(by_tick[t]["at"])
					var b: Vector3 = _at(base[t][id]) - _at(base[t]["at"])
					if a.distance_to(b) > worst:
						worst = a.distance_to(b)
						when = t
			print("  %-7s up to %.3f m from the first file, tick %d" % [id, worst, when])
