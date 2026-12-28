class_name ValeBench
extends Node
## Measures how fluid the Vale is on this machine: the bot plays the same fights each time, using the arts too, the picture
## runs as fast as it can, and what it found is written to a file. Then the game closes. Nothing is saved.
##   VAELORN.exe -- --bench=C:/path/fluidez.txt [--bench-seconds=12]     without a path: user://bench.txt
## Next to the file goes the same with .csv, one line per case, and .frames.csv, every frame's milliseconds.
## The clock on each part is BenchView's. What the whole machine does (processor and card in use) no game can see from
## inside: tools/vale/diagnostico.ps1 writes that down beside it while this runs.

const TEN: String = "husk:5,cur:3,bearer:2"
const CASES: Array = [   # name, hour, who stands round him, effects
	["night, on the road", "night", "", true],
	["day, on the road", "day", "", true],
	["night, against 1", "night", "warden:1", true],
	["night, against 3", "night", "husk:2,cur:1", true],
	["night, against 5", "night", "husk:3,cur:1,bearer:1", true],
	["night, against 10", "night", TEN, true],
	["the same, no effects", "night", TEN, false],
	["day, against 5", "day", "husk:3,cur:1,bearer:1", true],
	["day, against 10", "day", TEN, true],
	["the same, no effects", "day", TEN, false]]
const FIRST: float = 2.0   # seconds of each case that are kept apart: things are being loaded
const HEAD: Array[String] = ["average", "slow 1%", "middle ms", "99% ms", "worst ms", "over 16.7", "scripts ms", "hand over", "GPU ms", "him ms", "dead ms", "effects ms", "rules ms", "loading ms"]

var lab: Node3D
var _case: int = -1
var _left: float = 0.0
var _long: float = float(Args.get_value("bench-seconds", "12"))
var _last: int = 0
var _frames: Array[float] = []
var _gpu: float = 0.0
var _cpu: float = 0.0
var _hitch: float = 0.0
var _out: Array[String] = []
var _csv: Array[String] = ["case," + ",".join(HEAD)]
var _each: Array[String] = ["case,seconds since the start,ms"]
var _began: int = Time.get_ticks_msec()


func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var size := get_window().size
	var build: Dictionary = {}
	if FileAccess.file_exists("res://data/build.json"):
		build = JSON.parse_string(FileAccess.get_file_as_string("res://data/build.json"))
	_out.append("VAELORN, how fluid. Build %s, %s" % [build.get("commit", build.get("build", "?")), Time.get_datetime_string_from_system(false, true)])
	_out.append("Card: %s, %s. Processor: %s, %d threads. Memory: %.0f GB. System: %s %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), OS.get_processor_name(), OS.get_processor_count(),
		float(OS.get_memory_info().get("physical", 0)) / 1073741824.0, OS.get_name(), OS.get_version()])
	_out.append("Window %d x %d, world drawn at %.0f%% of that, no vertical sync, renderer %s, %s, %.0f seconds a case" % [size.x, size.y, get_viewport().scaling_3d_scale * 100.0,
		RenderingServer.get_current_rendering_method(), Engine.get_version_info()["string"], _long])
	_out.append("")
	_out.append("%-22s" % "" + "".join(HEAD.map(func(h: String) -> String: return "%11s" % h)))
	_next()


func _next() -> void:
	_case += 1
	_frames = []
	_gpu = 0.0
	_cpu = 0.0
	_hitch = 0.0
	_last = 0
	_left = _long + FIRST
	if _case == CASES.size():
		_write()
		return
	lab.call("bench_case", CASES[_case][1], CASES[_case][2])
	(lab.get("view") as BenchView).quiet = not CASES[_case][3]


func _physics_process(_delta: float) -> void:
	var sim := lab.get("sim") as ArtsSim
	if CASES[mini(_case, CASES.size() - 1)][2] != "" and sim.t % 100 == 50:   # the bot alone would not use them
		(lab.get("_late") as Array).append({"do": "art%d" % (1 + (sim.t / 100) % 3)})


func _process(_delta: float) -> void:
	if _case >= CASES.size():
		return
	var now := Time.get_ticks_usec()
	var ms := (now - _last) / 1000.0
	var first := _last == 0
	_last = now
	if first:
		return
	var loading := _left > _long
	_left -= ms / 1000.0
	if loading:
		_hitch = maxf(_hitch, ms)
		(lab.get("view") as BenchView).forget()
		lab.set("ruled", 0)
		lab.set("worked", 0)
		return
	_frames.append(ms)
	_each.append("\"%d %s\",%.3f,%.3f" % [_case + 1, CASES[_case][0], (Time.get_ticks_msec() - _began) / 1000.0, ms])
	var port := get_viewport().get_viewport_rid()
	_gpu += RenderingServer.viewport_get_measured_render_time_gpu(port)
	_cpu += RenderingServer.viewport_get_measured_render_time_cpu(port) + RenderingServer.get_frame_setup_time_cpu()
	if _left <= 0.0:
		_sum_up()
		_next()


func _sum_up() -> void:
	var total := 0.0
	var slow := 0
	for ms: float in _frames:
		total += ms
		slow += 1 if ms > 16.7 else 0
	var n := _frames.size()
	_frames.sort()
	var tail := _frames.slice(n - maxi(1, n / 100))
	var sum := 0.0
	for ms: float in tail:
		sum += ms
	var view := lab.get("view") as BenchView
	var each := func(us: int) -> float: return us / 1000.0 / n
	var got: Array[float] = [1000.0 * n / total, 1000.0 * tail.size() / sum, _frames[n / 2], _frames[mini(n - 1, n * 99 / 100)], _frames[-1], 100.0 * slow / n, each.call(lab.get("worked")), _cpu / n, _gpu / n,
		each.call(view.him), each.call(view.dead), each.call(view.effects()), each.call(lab.get("ruled")), _hitch]
	var line := "%-22s" % CASES[_case][0]
	for i: int in got.size():
		line += "%11s" % (("%.0f" if i < 2 else "%.1f%%" if i == 5 else "%.2f") % got[i])
	_out.append(line)
	_csv.append("\"%d %s\",%s" % [_case + 1, CASES[_case][0], ",".join(got.map(func(g: float) -> String: return "%.3f" % g))])


func _write() -> void:
	_out.append("")
	_out.append("average and slow 1% (the worst hundredth) are frames a second; all other columns are for one frame.")
	_out.append("scripts: everything the game itself works out, but for the lettering on the screen; him, dead, effects and rules are parts of it. hand over: the engine preparing the picture for the card. GPU: the card drawing it.")
	_out.append("him, dead: moving their bodies (made by code, no clips), feet on the ground and limbs off the walls included. on the road: the Vale as it is, its own dead in it, none near at first.")
	_out.append("effects: moving sparks, blood, dust and wakes on the processor; what they cost the card is the difference between a case and the same with no effects. rules: the fight itself.")
	_out.append("loading: the longest frame of the first %d seconds of each case, kept out of the rest." % int(FIRST))
	var path := Args.get_value("bench")
	if path.is_empty() or path == "true":
		path = "user://bench.txt"
	if not _put(path, _out):   # a place it may not write to
		path = "user://bench.txt"
		_put(path, _out)
	_put(path.get_basename() + ".csv", _csv)
	_put(path.get_basename() + ".frames.csv", _each)
	print("\n".join(_out), "\nBENCH ", ProjectSettings.globalize_path(path))
	get_tree().quit()


func _put(path: String, lines: Array[String]) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string("\n".join(lines) + "\n")
	return true
