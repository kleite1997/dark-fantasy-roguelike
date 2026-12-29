extends Node
## Screenshots at given frames, state dump and quit, for reproducible visual checks.
## Args: --capture-frames=30,90 --out=/abs/dir --quit-at=120
## Run with `--fixed-fps 60` so exactly one physics step happens per rendered frame.

var _capture_frames: Array[int] = []
var _out_dir: String = "user://captures"
var _quit_at: int = -1
var _done: Dictionary = {}


func _ready() -> void:
	process_priority = 100
	for s: String in Args.get_value("capture-frames").split(",", false):
		_capture_frames.append(int(s))
	_out_dir = Args.get_value("out", _out_dir)
	_quit_at = int(Args.get_value("quit-at", "-1"))
	if not _capture_frames.is_empty():
		DirAccess.make_dir_recursive_absolute(_out_dir)


func _process(_delta: float) -> void:
	var f: int = Replay.frame
	if not _capture_frames.is_empty():   # frames nobody will see are not drawn; needs --fixed-fps, and no GPU particles
		RenderingServer.render_loop_enabled = f < 3 or f in _capture_frames or f > _capture_frames.max()
	if f in _capture_frames and not _done.has(f):
		_done[f] = true
		await RenderingServer.frame_post_draw
		var path := "%s/frame_%04d.png" % [_out_dir, f]
		get_viewport().get_texture().get_image().save_png(path)
		print("Captured %s" % path)
	if _quit_at > 0 and f >= _quit_at:
		_quit_at = -1
		print("STATE %s" % state_string())
		print("STATE_HASH %s" % state_string().md5_text())
		Replay.save()
		get_tree().quit()


## Deterministic summary of gameplay state, used to compare two runs of the same replay.
func state_string() -> String:
	var parts: Array[String] = ["frame=%d" % Replay.frame]
	for n: Node in get_tree().get_nodes_in_group("state_dump"):
		parts.append(n.call("get_state_string"))
	return " | ".join(parts)
