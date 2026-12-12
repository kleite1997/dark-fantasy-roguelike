class_name LabMode
extends RefCounted
## Base for the Combat Lab variants. A mode = time rules + how orders reach allies + what the HUD shows.
## Everything here runs on replayed input, so a recorded fight replays the same in every mode.
## Subclasses override the hooks; the shared input (swap, select, orders, aim, Resonance) lives here.

var code: String = "?"
var title: String = ""
var help: String = ""
var w: CombatWorld
var auto_resonate: bool = false  # pre-committed Resonance fires itself when Ready
var allows_precommit: bool = false  # spec: only A and C can pre-commit Resonance in planning
var wheel_sets_stance: bool = true  # D uses the wheel to pick the commanded ally instead


func attach(world: CombatWorld) -> void:
	w = world


## Game frames to simulate this physics frame (0 = frozen, 0.25 = slow, 1 = normal).
func sim_scale() -> float:
	return 1.0


func planning_active() -> bool:
	return false


func blocks_player_attacks() -> bool:
	return planning_active()


## Mouse buttons give orders while planning, so attacks are blocked; dodge (Space) can stay free.
func blocks_player_dodge() -> bool:
	return blocks_player_attacks()


func blocks_player_move() -> bool:
	return false


func player_casts_special() -> bool:
	return true


func max_queue() -> int:
	return 3


func mouse_orders_lmb_move() -> bool:
	return false


## Called every physics frame after the world steps, with the game frames simulated.
func post_step(_dt: float) -> void:
	pass


## Called every physics frame before the world steps.
func pre_step() -> void:
	_shared_input()


func _shared_input() -> void:
	for cmd: Dictionary in Replay.commands():
		match cmd.get("type", ""):
			"aim":
				w.aim_cell = Vector2i(int(cmd["cell"][0]), int(cmd["cell"][1]))
			"select":
				w.selected_index = clampi(int(cmd["index"]), 0, w.party.size() - 1)
			"order":
				_apply_order(cmd)
	for k: int in 3:
		if Replay.just_pressed("swap_%d" % (k + 1)):
			if planning_active():
				w.selected_index = k
			else:
				w.swap_to(k)
	if Replay.just_pressed("resonate"):
		if not w.try_resonate() and planning_active() and allows_precommit:
			auto_resonate = true
	if auto_resonate and w.try_resonate():
		auto_resonate = false
	if planning_active():
		var sel := w.party[w.selected_index]
		if wheel_sets_stance and (Replay.just_pressed("stance_next") or Replay.just_pressed("stance_prev")):
			var order := ["aggressive", "defensive", "hold"]
			var step := 1 if Replay.just_pressed("stance_next") else 2
			sel.stance = order[(order.find(sel.stance) + step) % 3]
		if Replay.just_pressed("special") and sel != w.controlled() and w.aim_cell.x >= 0:
			w.give_order(sel, {"kind": "special", "cell": [w.aim_cell.x, w.aim_cell.y]}, true, max_queue())


func _apply_order(cmd: Dictionary) -> void:
	var u: Unit = w.unit_by_id(int(cmd["unit"]))
	if u == null or u.team != "party" or not u.alive() or u == w.controlled():
		return
	var order := {"kind": cmd["kind"]}
	if cmd.has("cell"):
		order["cell"] = cmd["cell"]
	if cmd.has("target"):
		order["target"] = cmd["target"]
	w.give_order(u, order, bool(cmd.get("queue", false)), max_queue())
	u.anchored = false


# --- hooks from the world -------------------------------------------------------------------------

func on_swap(_old: Unit, _new: Unit) -> void:
	pass


func on_party_dodge(_u: Unit) -> void:
	pass


func on_perfect_dodge(_u: Unit) -> void:
	pass


func on_party_hit_landed(_u: Unit) -> void:
	pass


func hud_lines() -> Array[String]:
	return []


## Mode-specific state for the replay hash (Focus, phase, ...).
func debug_state() -> String:
	return code
