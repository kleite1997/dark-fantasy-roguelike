class_name ModeExecution
extends LabMode
## C. Tactical Execution (V4 Plan & Clash): Plan with time frozen (2 orders per character, pre-commit one
## Resonance), then a 10 s Clash in real time where you control one character. Then Plan again.

var planning: bool = true
var clash_left: float = 0.0


func _init() -> void:
	code = "C"
	allows_precommit = true
	title = "C  Plan & Clash"
	help = "PLAN: 1/2/3 select, RMB ground = move, RMB enemy = attack, Shift+RMB queue (2), F special, R pre-commit Resonance, Tab = start the Clash (10 s)."


func _cfg() -> Dictionary:
	return w.data.get("modes", {}).get("C", {"clash_frames": 600, "min_clash_before_skip": 180, "orders_per_char": 2})


func attach(world: CombatWorld) -> void:
	super.attach(world)
	w.selected_index = 1


func pre_step() -> void:
	if Replay.just_pressed("toggle_tactical"):
		if planning:
			planning = false
			clash_left = float(_cfg()["clash_frames"])
		elif float(_cfg()["clash_frames"]) - clash_left >= float(_cfg()["min_clash_before_skip"]):
			clash_left = 0.0
	super.pre_step()


func post_step(dt: float) -> void:
	if not planning:
		clash_left -= dt
		if clash_left <= 0.0:
			planning = true


func sim_scale() -> float:
	return 0.0 if planning else 1.0


func planning_active() -> bool:
	return planning


func max_queue() -> int:
	return int(_cfg()["orders_per_char"])


func hud_lines() -> Array[String]:
	if planning:
		return ["PLAN - set orders, Tab to start the Clash" + ("   Resonance pre-committed" if auto_resonate else "")]
	return ["CLASH %.1fs" % (clash_left / 60.0)]


func debug_state() -> String:
	return "C plan=%s clash=%.2f" % [planning, clash_left]
