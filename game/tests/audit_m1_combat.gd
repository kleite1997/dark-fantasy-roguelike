extends Node
## QA audit probes for the M1 Combat Lab core (audits/m1/2026-12-12-combat-core.md).
## Each check asserts the behaviour the spec (docs/design/combat-variants.md) or a sane invariant asks for,
## so a FAIL is a reproduced defect. Not wired into run_tests.gd on purpose: it is expected to fail until fixed.
## godot --headless --path game res://tests/audit_m1_combat.tscn

var _failures: int = 0
var _passed: int = 0


func _ready() -> void:
	_token_race()
	_b_shift_queue()
	_rend_iframes()
	_blink_onto_wall()
	_elite_idles_vs_unreachable_controlled()
	_move_order_to_wall_never_ends()
	_cleave_hitbox_outside_decal()
	_hitstop_eats_input()
	_d_wheel_changes_stance()
	_ashbrand_breaks_knockdown()
	_ashbrand_lost_on_hit()
	_cancelled_slam_has_no_cooldown()
	await _pathing()
	await _restart_leak()
	print("\nAUDIT %d passed, %d failed (failures = reproduced defects)" % [_passed, _failures])
	get_tree().quit(1 if _failures > 0 else 0)


func _check(name: String, cond: bool, detail: String = "") -> void:
	if cond:
		_passed += 1
		print("PASS  " + name)
	else:
		_failures += 1
		print("FAIL  " + name + ("  [" + detail + "]" if detail != "" else ""))


func _new_world(mode: LabMode) -> CombatWorld:
	var rig := CameraRig.new()
	add_child(rig)
	var w := CombatWorld.new()
	add_child(w)
	w.setup(rig, mode, false)
	return w


func _free_world(w: CombatWorld) -> void:
	w.rig.queue_free()
	w.queue_free()


func _place(u: Unit, c: Vector2i, off: Vector3 = Vector3.ZERO) -> void:
	u.global_position = u.world.arena.cell_center(c) + Vector3(0, 0.05, 0) + off


func _kill_enemies(w: CombatWorld) -> void:
	for e: Unit in w.enemies:
		e.hp = 0.0
		e.state = Unit.State.DOWNED
		e.global_position.y = -50.0


# 1. Attack tokens: three grunts deciding in the same frame all get a token (cap is 2).
func _token_race() -> void:
	var w := _new_world(ModePause.new())
	var s: Unit = w.party[0]
	_place(s, Vector2i(10, 2))
	_place(w.enemies[3], Vector2i(0, 11))  # elite out of the way
	var offs: Array[Vector3] = [Vector3(1.0, 0, 0), Vector3(-1.0, 0, 0), Vector3(0, 0, 1.0)]
	for k: int in 3:
		w.enemies[k].global_position = s.global_position + offs[k]
	var attackers := 0
	for k: int in 3:  # same loop shape as CombatWorld.step: all brains first, then ticks
		var i: Dictionary = Brains.enemy(w.enemies[k], w)
		if i.has("enemy_action"):
			attackers += 1
	_check("tokens: at most 2 grunts start an attack on one target in the same frame", attackers <= 2, "%d attackers" % attackers)
	_free_world(w)


# 2. Mode B: Shift is held to dilate, and the overlay sends queue = shift_pressed, so a second order is dropped.
func _b_shift_queue() -> void:
	var b := ModeDilation.new()
	var w := _new_world(b)
	b.dilated = true
	b._apply_order({"type": "order", "unit": 1, "kind": "move", "cell": [4, 6], "queue": true})
	b._apply_order({"type": "order", "unit": 1, "kind": "move", "cell": [2, 2], "queue": true})
	var o: Array = w.party[1].orders
	_check("B: a new order while Shift is held replaces the old one", o.size() == 1 and o[0]["cell"] == [2, 2], str(o))
	_free_world(w)


# 3. Rend has 12 i-frames in the spec; is_invulnerable() only checks the DODGE state.
func _rend_iframes() -> void:
	var w := _new_world(ModePause.new())
	var s: Unit = w.party[0]
	var grunt: Unit = w.enemies[0]
	s.intent = {}
	s.start_action("special", s.global_position + Vector3(4, 0, 0))
	for k: int in 10:
		s.tick(1.0)
	var hp := s.hp
	w._hit(grunt, s, {"damage": 8, "poise": 5}, true)
	_check("Rend dash i-frames protect the striker", is_equal_approx(s.hp, hp), "hp %.0f -> %.0f, state_time %.0f" % [hp, s.hp, s.state_time])
	_free_world(w)


# 4. Caster blink from the west plateau lands on top of the wall (same height, only the target cell is checked).
func _blink_onto_wall() -> void:
	var w := _new_world(ModePause.new())
	var c: Unit = w.party[2]
	_place(c, Vector2i(3, 2))
	c.start_dodge(Vector3(1, 0, 0))
	var cc := c.cell()
	var on_wall := (cc.x == 5 or cc.x == 6) and not (cc.y == 5 or cc.y == 6)
	_check("caster blink cannot land on a wall top", not on_wall, "landed on %s height %d" % [cc, w.arena.height_steps(cc)])
	_check("a unit on a wall top is reachable by grunts", not w.grid.path(Vector2i(7, 2), cc).is_empty() or not on_wall, "no path from (7,2)")
	_free_world(w)


# 5. Elite only chases the controlled character; if that one is unreachable it stands still forever.
func _elite_idles_vs_unreachable_controlled() -> void:
	var w := _new_world(ModePause.new())
	w.controlled_index = 2
	var c: Unit = w.party[2]
	var elite: Unit = w.enemies[3]
	_place(c, Vector2i(9, 9))  # east plateau, height 2
	_place(elite, Vector2i(7, 9))
	_place(w.party[0], Vector2i(7, 11))  # striker reachable, 2 cells away
	w.fight_time = 0.0
	var i: Dictionary = Brains.enemy(elite, w)
	var acts: bool = (i["move"] as Vector3).length() > 0.01 or i.has("enemy_action")
	_check("elite does something when the controlled character is on the east plateau", acts, str(i))
	_free_world(w)


# 6. Move order to an unreachable cell (wall top): the ally stops and the order never completes or drops.
func _move_order_to_wall_never_ends() -> void:
	var w := _new_world(ModePause.new())
	var g: Unit = w.party[1]
	w.give_order(g, {"kind": "move", "cell": [5, 1]}, false, 3)
	var i: Dictionary = Brains.ally(g, w)
	_check("unreachable move order is dropped or the ally keeps moving", g.orders.is_empty() or (i["move"] as Vector3).length() > 0.01, "move %s orders %d" % [i["move"], g.orders.size()])
	_free_world(w)


# 7. Elite cleave: the hitbox (range 2.0, arc 120) reaches outside the red decal (circle r 1.2 at 1.2 ahead).
func _cleave_hitbox_outside_decal() -> void:
	var w := _new_world(ModePause.new())
	var elite: Unit = w.enemies[3]
	var s: Unit = w.party[0]
	_place(elite, Vector2i(10, 2))
	elite.facing = Vector3(1, 0, 0)
	elite.start_action("cleave", elite.global_position + Vector3(1, 0, 0))
	var ang := deg_to_rad(55.0)
	s.global_position = elite.global_position + Vector3(cos(ang), 0, sin(ang)) * 1.95
	var t: Dictionary = w._telegraphs[0]
	var dist := CombatWorld._flat(s.global_position - (t["center"] as Vector3)).length()
	var hp := s.hp
	w._melee(elite, elite.action)
	var hit := s.hp < hp
	_check("cleave never hits a target standing outside its decal", not (hit and dist > float(t["radius"])), "hit=%s, %.2f from decal centre, decal r %.2f" % [hit, dist, float(t["radius"])])
	w.fight_time += float(w.data["ally_ai"]["reaction"])  # allies notice telegraphs after their reaction time (spec)
	_check("ally AI telegraph escape covers the real hitbox", not hit or w.escape_telegraph(s) != Vector3.ZERO, "escape_telegraph returned ZERO for a unit that gets hit")
	_free_world(w)


# 8. An attack press during hitstop is lost (rules.input_buffer = 6 is never read).
func _hitstop_eats_input() -> void:
	var w := _new_world(ModePause.new())
	var s: Unit = w.party[0]
	Replay.current = {"move": [0.0, 0.0], "pressed": ["attack"], "held": [], "cmds": []}
	w.step(1.0)
	var baseline := s.state == Unit.State.ACTION
	_free_world(w)
	w = _new_world(ModePause.new())
	s = w.party[0]
	w._hitstop = 3.0
	Replay.current = {"move": [0.0, 0.0], "pressed": ["attack"], "held": [], "cmds": []}
	w.step(1.0)
	Replay.current = Replay.EMPTY_FRAME
	for k: int in 4:
		w.step(1.0)
	_check("sanity: attack press starts an attack without hitstop", baseline)
	_check("attack pressed during hitstop is buffered (input_buffer 6)", s.state == Unit.State.ACTION, "state %s" % Unit.State.keys()[s.state])
	_free_world(w)


# 9. Mode D: the wheel cycles the commanded ally AND cycles that ally's stance (shared planning input).
func _d_wheel_changes_stance() -> void:
	var d := ModeLive.new()
	var w := _new_world(d)
	Replay.current = {"move": [0.0, 0.0], "pressed": [], "held": ["toggle_tactical"], "cmds": []}
	d.pre_step()
	var stances_before: Array = w.party.map(func(u: Unit) -> String: return u.stance)
	Replay.current = {"move": [0.0, 0.0], "pressed": ["stance_next"], "held": ["toggle_tactical"], "cmds": []}
	d.pre_step()
	var stances_after: Array = w.party.map(func(u: Unit) -> String: return u.stance)
	Replay.current = Replay.EMPTY_FRAME
	_check("D: wheel cycles the commanded ally without changing stances", stances_before == stances_after, "%s -> %s" % [stances_before, stances_after])
	_free_world(w)


func _arm_resonance(w: CombatWorld) -> void:
	var s: Unit = w.party[0]
	var c: Unit = w.party[2]
	var elite: Unit = w.enemies[3]
	c.global_position = s.global_position + Vector3(1, 0, 0)
	elite.global_position = s.global_position + Vector3(1.5, 0, 0)
	w._hit(c, elite, {"damage": 1, "poise": 0}, false)
	w._hit(s, elite, {"damage": 1, "poise": 0}, false)


# 10. Ashbrand forces the striker into ACTION from any state, including a knockdown.
func _ashbrand_breaks_knockdown() -> void:
	var w := _new_world(ModePause.new())
	var s: Unit = w.party[0]
	_arm_resonance(w)
	s.take_hit(1.0, 0.0, Vector3.ZERO, 40.0)
	var was_down := s.state == Unit.State.KNOCKDOWN
	var fired := w.try_resonate()
	_check("Ashbrand cannot be used to cancel a knockdown", not (was_down and fired), "knockdown=%s fired=%s" % [was_down, fired])
	_free_world(w)


# 11. Any hit during the 20 f Ashbrand startup cancels it, but the full cost is already paid.
func _ashbrand_lost_on_hit() -> void:
	var w := _new_world(ModePause.new())
	var s: Unit = w.party[0]
	_arm_resonance(w)
	w.try_resonate()
	w._hit(w.enemies[0], s, {"damage": 8, "poise": 5}, true)
	for k: int in 25:
		s.tick(1.0)
	_check("Ashbrand still fires (or refunds) when the striker is hit during its startup",
		int(w.telemetry["ashbrands"]) == 1 or w.resonance_cooldown <= 0.0,
		"ashbrands=%d cooldown=%.0f" % [int(w.telemetry["ashbrands"]), w.resonance_cooldown])
	_free_world(w)


# 12. Cooldowns are written only when an action completes: a cancelled Grave Slam has no cooldown.
func _cancelled_slam_has_no_cooldown() -> void:
	var w := _new_world(ModePause.new())
	var elite: Unit = w.enemies[3]
	var s: Unit = w.party[0]
	w.controlled_index = 0
	elite.global_position = s.global_position + Vector3(1.5, 0, 0)
	w.fight_time = 600.0
	elite.start_action("grave_slam", elite.global_position)
	elite.stagger(120.0)  # what an Ashbrand cancel does
	elite.intent = {}
	for k: int in 121:
		elite.tick(1.0)
	var i: Dictionary = Brains.enemy(elite, w)
	_check("a cancelled Grave Slam still goes on its 600 f cooldown", i.get("enemy_action", "") != "grave_slam",
		"slam cooldown %.0f, next intent %s" % [elite.cooldown("grave_slam"), i.get("enemy_action", "none")])
	_free_world(w)


# 13. Pathing through the chokepoint and bridge, onto both plateaus, and the elite crossing to the west.
func _pathing() -> void:
	var w := _new_world(ModePause.new())
	_kill_enemies(w)
	await get_tree().physics_frame
	var g: Unit = w.party[1]
	var c: Unit = w.party[2]
	w.give_order(g, {"kind": "move", "cell": [10, 10]}, false, 3)  # east plateau via the bridge and the ramp
	w.give_order(c, {"kind": "move", "cell": [3, 2]}, false, 3)  # west plateau via the ramp
	var done_g := -1
	var done_c := -1
	var cell_g := Vector2i(-1, -1)
	var cell_c := Vector2i(-1, -1)
	for f: int in 900:
		await get_tree().physics_frame
		w.step(1.0)
		if done_g < 0 and g.orders.is_empty():
			done_g = f
			cell_g = g.cell()
		if done_c < 0 and c.orders.is_empty():
			done_c = f
			cell_c = c.cell()
	_check("guardian reaches the east plateau through choke + bridge", cell_g == Vector2i(10, 10), "frame %d cell %s" % [done_g, cell_g])
	_check("caster reaches the west plateau via the ramp", cell_c == Vector2i(3, 2), "frame %d cell %s" % [done_c, cell_c])
	_free_world(w)

	w = _new_world(ModePause.new())
	for k: int in 3:
		w.enemies[k].hp = 0.0
		w.enemies[k].state = Unit.State.DOWNED
		w.enemies[k].global_position.y = -50.0
	var elite: Unit = w.enemies[3]
	w.party[1].stance = "hold"
	w.party[2].stance = "hold"
	await get_tree().physics_frame
	var best := 99.0
	for f: int in 1200:
		await get_tree().physics_frame
		w.step(1.0)
		best = minf(best, CombatWorld._flat(elite.global_position - w.party[0].global_position).length())
		if not elite.alive():
			break
	_check("elite crosses bridge + choke to reach the striker", best <= 2.0 and elite.alive(), "closest %.2f alive %s" % [best, elite.alive()])
	_free_world(w)


# 14. Restarting the fight (F2 / F5-F9) must not leak nodes.
func _restart_leak() -> void:
	var lab: Node = load("res://scenes/combat_lab.tscn").instantiate()
	add_child(lab)
	for k: int in 3:
		await get_tree().physics_frame
	lab.call("_start_fight")
	for k: int in 5:
		await get_tree().process_frame
	var n0 := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var o0 := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	for r: int in 20:
		lab.call("_start_fight")
		for k: int in 3:
			await get_tree().physics_frame
	for k: int in 5:
		await get_tree().process_frame
	var n1 := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var o1 := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	_check("20 restarts do not leak nodes", absf(n1 - n0) <= 20.0 and o1 <= o0, "nodes %d -> %d, orphans %d -> %d" % [n0, n1, o0, o1])
	lab.queue_free()
