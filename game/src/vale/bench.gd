class_name ValeBench
extends Node
## Measures how fluid the Vale is on this machine: the bot plays the same fights each time, the picture runs as fast as it can,
## and what it found is written to a file. Then the game closes. Nothing is saved.
##   DarkFantasyVale.exe -- --bench=C:/path/fluidez.txt [--bench-seconds=12]     without a path: user://bench.txt

const CASES: Array = [   # name, hour, who stands round him
	["day, on the road", "day", ""],
	["night, on the road", "night", ""],
	["day, against 5", "day", "husk:3,cur:1,bearer:1"],
	["night, against 5", "night", "husk:3,cur:1,bearer:1"],
	["day, against 10", "day", "husk:5,cur:3,bearer:2"],
	["night, against 10", "night", "husk:5,cur:3,bearer:2"]]
const FIRST: float = 2.0   # seconds of each case that are kept apart: things are being loaded

var lab: Node3D
var _case: int = -1
var _left: float = 0.0
var _long: float = float(Args.get_value("bench-seconds", "12"))
var _last: int = 0
var _frames: Array[float] = []
var _gpu: float = 0.0
var _hitch: float = 0.0
var _out: Array[String] = []


func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var size := get_window().size
	_out.append("The Vale, how fluid. %s   %s   %d x %d   %s" % [RenderingServer.get_video_adapter_name(), OS.get_processor_name(), size.x, size.y, Engine.get_version_info()["string"]])
	_out.append("%-20s %8s %8s %10s %9s %9s %12s" % ["", "average", "slow 1%", "worst ms", "GPU ms", "over 16.7", "loading ms"])
	_next()


func _next() -> void:
	_case += 1
	_frames = []
	_gpu = 0.0
	_hitch = 0.0
	_last = 0
	_left = _long + FIRST
	if _case == CASES.size():
		_write()
		return
	lab.call("bench_case", CASES[_case][1], CASES[_case][2])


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
		return
	_frames.append(ms)
	_gpu += RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())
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
	_out.append("%-20s %8.0f %8.0f %10.1f %9.2f %8.1f%% %12.1f" % [CASES[_case][0], 1000.0 * n / total, 1000.0 * tail.size() / sum, _frames[-1], _gpu / n, 100.0 * slow / n, _hitch])


func _write() -> void:
	_out.append("average and slow 1%% (the worst hundredth) are frames a second. loading: the longest frame of the first %d seconds of each case." % int(FIRST))
	var path := Args.get_value("bench")
	if path.is_empty() or path == "true":
		path = "user://bench.txt"
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:   # a place it may not write to
		path = "user://bench.txt"
		f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string("\n".join(_out) + "\n")
	f.close()
	print("\n".join(_out), "\nBENCH ", ProjectSettings.globalize_path(path))
	get_tree().quit()
