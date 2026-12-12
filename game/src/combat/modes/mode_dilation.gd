class_name ModeDilation
extends LabMode
## B. Tactical Time Dilation: hold Shift to slow everything (you too) to 0.25x and give orders.
## Focus gauge limits it: drains 25/real s, regenerates 4/game s, +15 per perfect dodge, +2 per hit.

var focus: float = 100.0
var dilated: bool = false


func _init() -> void:
	code = "B"
	title = "B  Time Dilation"
	help = "Hold Shift to slow time (costs Focus). While slowed: 1/2/3 select, RMB ground = move, RMB enemy = attack, F special at cursor, R Resonate."


func pre_step() -> void:
	var cfg := _cfg()
	var want := Replay.held("dilate")
	if want and not dilated and focus >= float(cfg["min_start"]):
		dilated = true
		w.selected_index = _first_ally()
	elif not want or focus <= 0.0:
		dilated = false
	if dilated:
		focus = maxf(0.0, focus - float(cfg["drain_per_real_s"]) / 60.0)
	super.pre_step()


func _first_ally() -> int:
	for k: int in w.party.size():
		if k != w.controlled_index and w.party[k].alive():
			return k
	return w.controlled_index


func _cfg() -> Dictionary:
	return w.data.get("modes", {}).get("B", {"min_start": 20, "drain_per_real_s": 25, "regen_per_game_s": 4,
		"perfect_dodge": 15, "per_hit": 2, "slow": 0.25})


func sim_scale() -> float:
	return float(_cfg()["slow"]) if dilated else 1.0


func planning_active() -> bool:
	return dilated


## B's bet: perfect dodges while slowed. Attacks stay blocked (the mouse is giving orders).
func blocks_player_dodge() -> bool:
	return false


func max_queue() -> int:
	return 1


func on_perfect_dodge(_u: Unit) -> void:
	focus = minf(100.0, focus + float(_cfg()["perfect_dodge"]))


func on_party_hit_landed(_u: Unit) -> void:
	focus = minf(100.0, focus + float(_cfg()["per_hit"]))


func post_step(dt: float) -> void:
	if not dilated:
		focus = minf(100.0, focus + float(_cfg()["regen_per_game_s"]) * dt / 60.0)


func hud_lines() -> Array[String]:
	var bar := ""
	for k: int in 20:
		bar += "|" if focus >= (k + 1) * 5 else "."
	return ["FOCUS [%s] %d%s" % [bar, int(focus), "   SLOWED" if dilated else "   hold Shift"]]


func debug_state() -> String:
	return "B focus=%.3f dil=%s" % [focus, dilated]
