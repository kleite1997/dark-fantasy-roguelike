class_name ValeBench
extends Node
## Measures how fluid the Vale is on this machine: the bot walks the same roads and fights the same fights each time, using
## the arts too, the picture runs as fast as it can, and what it found is written to files. Then the game closes. Nothing is
## saved. A case lasts a number of ticks, not of seconds of the clock, so two runs play exactly the same (see "same" below).
##   VAELORN.exe -- --bench=C:/path/fluidez.txt [--bench-part=stops|fights|quick] [--bench-seconds=60] [--rows=1080]
##   --size=1920x1080   of the window. Where the screen is too small for it, --rows still holds: the picture is drawn larger
##   --rows      how many rows of the 3D picture are really drawn: 1080 is 1080p native. Without it, the game's own 360.
##   --warm=no   the effects are not prepared while loading (ValeView._warm): what stops then is what that saves
##   --salt=N    shaders the graphics driver has not seen before, see ValeBench.salt
## Next to the file go .csv (a line per case), .stops.csv (every stop and what the game knows of its cause) and .frames.csv.
## What the whole machine does no game can see from inside: tools/vale/windows/diagnostico.ps1 writes it to _maquina.csv
## beside it while this runs, and this puts the averages of each case in the report.

const FIVE: String = "husk:3,cur:1,bearer:1"
const TEN: String = "husk:5,cur:3,bearer:2"
const TWENTY: String = "husk:10,cur:6,bearer:4"
const NORTH: String = "chapel,orchard"
const SOUTH: String = "graves,keep"
## name, hour, who stands round him, effects, how much of --bench-seconds, and the places the road goes to or "turns"
const PARTS: Dictionary = {
	"quick": [
		["night, on the road", "night", "", true, 1.0, NORTH],
		["day, on the road", "day", "", true, 1.0, SOUTH],
		["night, against 1", "night", "warden:1", true, 1.0, ""],
		["night, against 10", "night", TEN, true, 1.0, ""],
		["the same, no effects", "night", TEN, false, 1.0, ""]],
	"stops": [
		["night, on the road", "night", "", true, 1.0, NORTH],
		["day, on the road", "day", "", true, 1.0, SOUTH],
		["against 10, changing body", "day", TEN, true, 1.0, "turns"]],
	"fights": [
		["night, on the road", "night", "", true, 1.5, NORTH],
		["day, on the road", "day", "", true, 1.5, SOUTH],
		["night, against 1", "night", "warden:1", true, 1.0, ""],
		["night, against 5", "night", FIVE, true, 1.0, ""],
		["night, against 10", "night", TEN, true, 1.0, ""],
		["night, 10, no effects", "night", TEN, false, 1.0, ""],
		["night, against 20", "night", TWENTY, true, 1.0, ""],
		["night, 20, no effects", "night", TWENTY, false, 1.0, ""],
		["against 10, changing body", "day", TEN, true, 1.0, "turns"]]}
const FIRST: int = 60           # ticks of each case that are kept apart: things are being loaded
const TURN: int = 720           # ticks between one change of body and the next
const LATE: float = 16.7        # ms: a frame longer than this, and twice as long as those before it, is a stop
const PIPES: Array = [Performance.PIPELINE_COMPILATIONS_CANVAS, Performance.PIPELINE_COMPILATIONS_MESH, Performance.PIPELINE_COMPILATIONS_SURFACE, Performance.PIPELINE_COMPILATIONS_DRAW]
const HEAD: Array[String] = ["average", "1% low", "0.1% low", "50% ms", "95% ms", "99% ms", "99.9% ms", "worst ms", "over 16.7", "stops", "scripts ms", "hand over", "GPU ms", "him ms", "dead ms", "effects ms", "rules ms", "video MB", "loading ms"]

var lab: Node3D
var _cases: Array = PARTS.get(Args.get_value("bench-part", "quick"), PARTS["quick"])
var _case: int = -1
var _ticks: int = 0
var _long: float = float(Args.get_value("bench-seconds", "12"))
var _last: int = 0
var _frames: PackedFloat32Array = []
var _all: Array[PackedFloat32Array] = []     # of every case, written down at the end: nothing is written while it plays
var _gpu: float = 0.0
var _cpu: float = 0.0
var _hitch: float = 0.0
var _usual: float = 0.0
var _was: Dictionary = {}
var _stops: Array[Dictionary] = []
var _since: String = ""
var _spans: Array = []
var _out: Array[String] = []
var _csv: Array[String] = ["case," + ",".join(HEAD) + ",same"]
var _began: int = Time.get_ticks_msec()
var _nodes: int = 0

static var _salted: Array[Shader] = []


## The driver of the card keeps what it has prepared in a store of its own, which no folder of ours empties, so a second
## first launch is not a first one. A line that never does anything, with a number of its own, makes the Vale's shaders new
## to it. Not the engine's own (plain materials, lettering, shadows of those).
static func salt(number: int) -> void:
	for file: String in ResourceLoader.list_directory("res://assets/shaders"):
		if not file.ends_with(".gdshader") or not (file.begins_with("vale_") or file.begins_with("horde_")):
			continue
		var s := load("res://assets/shaders/" + file) as Shader
		if s.code.contains("shader_type spatial") and s.code.contains("void fragment() {"):
			s.code = s.code.replace("void fragment() {", "void fragment() {\n\tif (FRAGCOORD.x < -%d.0) { ALBEDO = vec3(0.0); }" % number)
			_salted.append(s)


func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	if Args.has("size"):   # no frame round it, so that it may be as large as the screen, or larger
		var want := Args.get_value("size").split_floats("x")
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
		DisplayServer.window_set_size(Vector2i(int(want[0]), int(want[1])))
		DisplayServer.window_set_position(DisplayServer.screen_get_position())
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	get_tree().node_added.connect(func(_n: Node) -> void: _nodes += 1)
	_next()


func _title() -> void:
	var size := get_window().size
	var build: Dictionary = {}
	if FileAccess.file_exists("res://data/build.json"):
		build = JSON.parse_string(FileAccess.get_file_as_string("res://data/build.json"))
	var share := get_viewport().scaling_3d_scale
	_out.append("VAELORN, how fluid: part \"%s\". Build %s, %s" % [Args.get_value("bench-part", "quick"), build.get("commit", build.get("build", "?")), Time.get_datetime_string_from_system(false, true)])
	_out.append("Card: %s, %s. Processor: %s, %d threads. Memory: %.0f GB. System: %s %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), OS.get_processor_name(), OS.get_processor_count(),
		float(OS.get_memory_info().get("physical", 0)) / 1073741824.0, OS.get_name(), OS.get_version()])
	_out.append("Window %d x %d, 3D picture drawn at %.0f x %.0f (%.0f%%), no vertical sync, renderer %s, %s" % [size.x, size.y, size.x * share, size.y * share, share * 100.0,
		RenderingServer.get_current_rendering_method(), Engine.get_version_info()["string"]])
	_out.append("Effects prepared while loading: %s. Shaders new to the driver: %s. Folder of this run: %s" % ["no" if Args.get_value("warm") == "no" else "yes", "%d of them" % _salted.size() if not _salted.is_empty() else "no", OS.get_user_data_dir()])
	_out.append("")
	_out.append("%-27s" % "" + "".join(HEAD.map(func(h: String) -> String: return "%11s" % h)))


func _next() -> void:
	_case += 1
	_frames = []
	_gpu = 0.0
	_cpu = 0.0
	_hitch = 0.0
	_last = 0
	_usual = 0.0
	_ticks = 0
	_since = Time.get_datetime_string_from_system()
	if _case == _cases.size():
		_write()
		return
	var one: Array = _cases[_case]
	lab.call("bench_case", one[1], one[2], (one[5] as String).split(",") if one[2] == "" else PackedStringArray())
	(lab.get("view") as BenchView).quiet = not one[3]
	_last = 0


func _physics_process(_delta: float) -> void:
	if _case >= _cases.size():
		return
	var one: Array = _cases[_case]
	var sim := lab.get("sim") as ArtsSim
	if one[2] != "" and sim.t % 100 == 50:   # the bot alone would not use them
		(lab.get("_late") as Array).append({"do": "art%d" % (1 + (sim.t / 100) % 3)})
	_ticks += 1
	if one[5] == "turns" and _ticks % TURN == TURN / 4:
		sim.clock += maxi(0, int((sim.until_turn() - 1.0) * 60.0))
	if _ticks >= FIRST + int(_long * float(one[4]) * 60.0):
		_sum_up()
		_next()


func _process(_delta: float) -> void:
	if _case >= _cases.size():
		return
	var now := Time.get_ticks_usec()
	var ms := (now - _last) / 1000.0
	var first := _last == 0
	_last = now
	var view := lab.get("view") as BenchView
	var is_ := _counters(view)
	if first:
		_was = is_
		return
	var port := get_viewport().get_viewport_rid()
	var gpu := RenderingServer.viewport_get_measured_render_time_gpu(port)
	var cpu := RenderingServer.viewport_get_measured_render_time_cpu(port) + RenderingServer.get_frame_setup_time_cpu()
	for s: Dictionary in _stops.slice(-3):   # the card answers up to three pictures late
		if int(s["frame"]) >= Engine.get_process_frames() - 3:
			s["gpu"] = maxf(s["gpu"], gpu)
	if ms > LATE and ms > 2.0 * _usual:
		_stop(ms, is_, gpu, cpu)
	_usual = minf(ms, 3.0 * LATE) if _usual == 0.0 else lerpf(_usual, minf(ms, 3.0 * _usual), 0.05)
	_was = is_
	(lab.get("told") as Array).clear()
	if _ticks < FIRST:
		_hitch = maxf(_hitch, ms)
		view.forget()
		lab.set("ruled", 0)
		lab.set("worked", 0)
		_was = _counters(view)
		return
	_frames.append(ms)
	_gpu += gpu
	_cpu += cpu


func _counters(view: BenchView) -> Dictionary:
	var pipes := 0
	for p: int in PIPES:
		pipes += int(Performance.get_monitor(p))
	return {"pipes": pipes, "later": int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION)), "video": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		"scripts": int(lab.get("worked")), "rules": int(lab.get("ruled")), "him": view.him, "dead": view.dead, "effects": view.effects(), "sound": int(lab.get("heard")), "nodes": _nodes}


func _stop(ms: float, is_: Dictionary, gpu: float, cpu: float) -> void:
	var s := {"case": _case, "at": _ticks / 60.0, "loading": _ticks < FIRST, "ms": ms, "usual": _usual, "gpu": gpu, "cpu": cpu, "frame": Engine.get_process_frames(),
		"told": " ".join(lab.get("told") as Array), "where": (lab.get("sim") as ValeSim).here_name}
	for k: String in is_:
		s[k] = float(is_[k]) - float(_was[k])
	for k: String in ["scripts", "rules", "him", "dead", "effects", "sound"]:
		s[k] = maxf(0.0, s[k] / 1000.0)
	_stops.append(s)


## What the numbers say, and no more: where none of them explains it, it says so.
static func cause(s: Dictionary) -> String:
	if s["pipes"] > 0.0:
		return "something drawn for the first time: %d pipelines prepared" % int(s["pipes"])
	var half: float = 0.5 * s["ms"]
	if s["scripts"] > half:
		var most := "rules"
		for k: String in ["him", "dead", "effects", "sound"]:
			if s[k] > s[most]:
				most = k
		return "the game's own scripts" + (", mostly " + most if s[most] > 0.5 * s["scripts"] else "")
	if s["gpu"] > half:
		return "the card, drawing"
	if s["cpu"] > half:
		return "the engine, handing the picture over"
	if s["video"] > 4.0:
		return "%.0f MB sent to the card" % s["video"]
	if s["later"] > 0.0:
		return "nothing certain: %d pipelines were being made better in the background" % int(s["later"])
	return "nothing the game can see: driver, Windows or another program"


func _sum_up() -> void:
	if _out.is_empty():
		_title()   # not before the window has its size
	_spans.append([_since, Time.get_datetime_string_from_system()])
	_all.append(_frames)
	var sorted := _frames.duplicate()
	sorted.sort()
	var n := maxi(1, sorted.size())
	if sorted.is_empty():
		sorted.append(0.001)
	var total := 0.0
	var slow := 0
	for ms: float in sorted:
		total += ms
		slow += 1 if ms > LATE else 0
	var low := func(share: float) -> float:
		var many := maxi(1, int(n * share))
		var sum := 0.0
		for i: int in many:
			sum += sorted[n - 1 - i]
		return 1000.0 * many / sum
	var at := func(share: float) -> float: return sorted[mini(n - 1, int(n * share))]
	var view := lab.get("view") as BenchView
	var each := func(us: int) -> float: return us / 1000.0 / n
	var stops := _stops.filter(func(s: Dictionary) -> bool: return s["case"] == _case and not s["loading"]).size()
	var got: Array[float] = [1000.0 * n / total, low.call(0.01), low.call(0.001), at.call(0.5), at.call(0.95), at.call(0.99), at.call(0.999), sorted[n - 1], 100.0 * slow / n, stops,
		each.call(lab.get("worked")), _cpu / n, _gpu / n, each.call(view.him), each.call(view.dead), each.call(view.effects()), each.call(lab.get("ruled")),
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, _hitch]
	var line := "%-27s" % _cases[_case][0]
	for i: int in got.size():
		line += "%11s" % (("%.0f" if i < 3 or i in [9, 17] else "%.2f%%" if i == 8 else "%.2f") % got[i])
	_out.append(line)
	_csv.append("\"%d %s\",%s,%s" % [_case + 1, _cases[_case][0], ",".join(got.map(func(g: float) -> String: return "%.3f" % g)), _same()])


## Two runs that played the same end each case with the same mark.
func _same() -> String:
	var sim := lab.get("sim") as ValeSim
	var all := [sim.t, sim.pos, sim.stamina]
	for f: HordeSim.Foe in sim.foes:
		all.append_array([f.id, f.pos, f.hp])
	return "%08x" % (hash(all) & 0xffffffff)


func _write() -> void:
	var path := Args.get_value("bench")
	if path.is_empty() or path == "true":
		path = "user://bench.txt"
	_out.append("")
	_out.append("average, 1% low and 0.1% low (the mean of the worst hundredth and thousandth) are frames a second; all other times are for one frame, 50% ms being the middle one.")
	_out.append("stops: frames over %.1f ms that took twice as long as those before. scripts: everything the game itself works out, but for the lettering; him, dead, effects and rules are parts of it. hand over: the engine preparing the picture. GPU: the card drawing it." % LATE)
	_out.append("effects: what sparks, blood, dust and wakes cost the processor; what they cost the card is the difference from the same case with no effects. video MB: what the game holds on the card. loading: the longest frame of the first second of each case, kept out of the rest.")
	_out.append_array(_machine(path.get_basename() + "_maquina.csv"))
	_out.append_array(_told())
	if not _put(path, _out):   # a place it may not write to
		path = "user://bench.txt"
		_put(path, _out)
	_put(path.get_basename() + ".csv", _csv)
	var stops: Array[String] = ["case,second,loading,ms,usual ms,cause,pipelines,prepared in the background,scripts ms,rules ms,him ms,dead ms,effects ms,sound ms,hand over ms,GPU ms,video MB more,new nodes,place,what had just happened"]
	for s: Dictionary in _stops:
		stops.append("\"%d %s\",%.2f,%s,%.2f,%.2f,\"%s\",%d,%d,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.1f,%d,\"%s\",\"%s\"" % [s["case"] + 1, _cases[s["case"]][0], s["at"], "yes" if s["loading"] else "no", s["ms"], s["usual"], cause(s),
			s["pipes"], s["later"], s["scripts"], s["rules"], s["him"], s["dead"], s["effects"], s["sound"], s["cpu"], s["gpu"], s["video"], s["nodes"], s["where"], s["told"]])
	_put(path.get_basename() + ".stops.csv", stops)
	var each: Array[String] = ["case,frame,ms"]
	for c: int in _all.size():
		for i: int in _all[c].size():
			each.append("%d,%d,%.3f" % [c + 1, i, _all[c][i]])
	_put(path.get_basename() + ".frames.csv", each)
	print("\n".join(_out), "\nBENCH ", ProjectSettings.globalize_path(path))
	get_tree().quit()


func _told() -> Array[String]:
	var out: Array[String] = ["", "Stops, and what the game knows of each"]
	for s: Dictionary in _stops:
		out.append("  %-27s second %6.2f%s  %7.1f ms (usual %.1f)  %s" % [_cases[s["case"]][0], s["at"], " loading" if s["loading"] else "", s["ms"], s["usual"], cause(s)])
	if _stops.is_empty():
		out.append("  none")
	return out


## Lines of diagnostico.ps1: local time, then numbers. Those of each case, averaged; the two memories at their most.
func _machine(path: String) -> Array[String]:
	if not FileAccess.file_exists(path):
		return ["", "The whole machine was not watched: start it through medir_fluidez.bat for that."]
	var rows: Array[PackedStringArray] = []
	for line: String in FileAccess.get_file_as_string(path).split("\n", false).slice(1):
		rows.append(line.strip_edges().split(","))
	var out: Array[String] = ["", "%-27s%13s%13s%11s%10s%14s%8s%11s" % ["The whole machine", "processor %", "of threads", "game MB", "card %", "card MB, all", "card C", "card MHz"]]
	for i: int in _spans.size():
		var sum: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
		var many: Array[int] = [0, 0, 0, 0, 0, 0, 0]
		for r: PackedStringArray in rows:
			if r[0] < _spans[i][0] or r[0] > _spans[i][1]:
				continue
			for k: int in mini(7, r.size() - 1):
				if r[k + 1].is_valid_float():
					many[k] += 1
					sum[k] = maxf(sum[k], float(r[k + 1])) if k in [2, 4] else sum[k] + float(r[k + 1])
		var line := "%-27s" % _cases[i][0]
		for k: int in 7:
			var shown := "-" if many[k] == 0 else "%.1f" % (sum[k] if k in [2, 4] else sum[k] / many[k])
			line += shown.lpad([13, 13, 11, 10, 14, 8, 11][k])
		out.append(line)
	return out


func _put(path: String, lines: Array[String]) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string("\n".join(lines) + "\n")
	return true
