class_name ModeLive
extends LabMode
## D. Live Command (the control group): time never changes. Hold Tab for a command overlay at full speed:
## LMB = move order, RMB = attack order for the commanded ally (wheel cycles it), F = its special.
## You can still walk while commanding, but you cannot attack.

var commanding: bool = false


func _init() -> void:
	code = "D"
	wheel_sets_stance = false
	title = "D  Live Command"
	help = "Hold Tab: command overlay at full speed. LMB ground = move, RMB enemy = attack, wheel = next ally, F = ally special at cursor. You can walk, not attack."


func pre_step() -> void:
	var was := commanding
	commanding = Replay.held("toggle_tactical")
	if commanding and not was:
		w.selected_index = _next_ally(w.controlled_index)
	if commanding and (Replay.just_pressed("stance_next") or Replay.just_pressed("stance_prev")):
		w.selected_index = _next_ally(w.selected_index)
	super.pre_step()


func _next_ally(from: int) -> int:
	for k: int in w.party.size():
		var idx := (from + 1 + k) % w.party.size()
		if idx != w.controlled_index and w.party[idx].alive():
			return idx
	return w.controlled_index


func planning_active() -> bool:
	return commanding


func mouse_orders_lmb_move() -> bool:
	return true


func max_queue() -> int:
	return 1


func hud_lines() -> Array[String]:
	return ["COMMANDING %s" % w.party[w.selected_index].role.capitalize() if commanding else "Hold Tab to command"]
