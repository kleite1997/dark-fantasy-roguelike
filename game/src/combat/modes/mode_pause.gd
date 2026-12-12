class_name ModePause
extends LabMode
## A. Tactical Pause (V1): real time; Tab freezes the world at any moment, unlimited, for orders.


func _init() -> void:
	code = "A"
	allows_precommit = true
	title = "A  Tactical Pause"
	help = "Tab pause/resume. In pause: 1/2/3 select, RMB ground = move, RMB enemy = attack, Shift+RMB queue, F special at cursor, wheel stance, R Resonate."

var paused: bool = false


func pre_step() -> void:
	if Replay.just_pressed("toggle_tactical"):
		paused = not paused
		if paused:
			w.selected_index = _first_ally()
	super.pre_step()


func _first_ally() -> int:
	for k: int in w.party.size():
		if k != w.controlled_index and w.party[k].alive():
			return k
	return w.controlled_index


func sim_scale() -> float:
	return 0.0 if paused else 1.0


func planning_active() -> bool:
	return paused


func hud_lines() -> Array[String]:
	return ["PAUSED - plan your orders, Tab to resume" if paused else "Tab to pause"]


func debug_state() -> String:
	return "A paused=%s" % paused
