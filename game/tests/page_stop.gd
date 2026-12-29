extends Node
## What opening the page of the arts costs the first time: ms of the frames and the pipelines compiled in them. With a window:
##   godot --path game res://tests/page_stop.tscn -- --at=chapel --arts=all [--warm=no]
var lab: Node
var n: int = 0
var last: int = 0
var pipes: int = 0


func _ready() -> void:
	lab = (load("res://scenes/vale.tscn") as PackedScene).instantiate()
	add_child(lab)


func _process(_d: float) -> void:
	n += 1
	var now := Time.get_ticks_usec()
	var all := 0
	for one: int in ValeBench.PIPES:
		all += int(Performance.get_monitor(one))
	if n > 100:
		print("%s frame %d: %.0f ms, %d pipelines" % ["page" if n > 110 else "play", n, (now - last) / 1000.0, all - pipes])
	last = now
	pipes = all
	if n == 110:
		lab.sim.phase = "rest"
		lab.hud.screen = "rest"
	if n == 122:
		get_tree().quit()
