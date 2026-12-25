extends Node
## Minimal dependency-free test runner (GdUnit4 not yet verified on 4.7.2; see docs/tech/tool-verification.md).
## Runs as a scene so autoloads (Replay, TimeService, ...) exist:
## godot --headless --path game res://tests/run_tests.tscn

var _failures: int = 0
var _passed: int = 0


func _ready() -> void:
	var arena := Arena.new()
	add_child(arena)
	arena.load_from_json("res://data/arenas/poc_arena.json")
	var grid := TacticalGrid.new(arena)

	_check("arena size", arena.width == 12 and arena.depth == 12)
	_check("hole is not walkable", not arena.is_walkable(Vector2i(5, 5)))
	_check("cell top uses step height", is_equal_approx(arena.cell_top(Vector2i(8, 2)), 1.0))
	_check("world_to_cell round trip", arena.world_to_cell(arena.cell_center(Vector2i(3, 7))) == Vector2i(3, 7))
	_check("can step one level", grid.can_step(Vector2i(7, 1), Vector2i(8, 1)))
	_check("cannot climb two levels at once", not grid.can_step(Vector2i(4, 4), Vector2i(3, 4)))
	_check("cannot climb 0 -> 3 cliff", not grid.can_step(Vector2i(8, 7), Vector2i(9, 7)))

	var p := grid.path(Vector2i(1, 1), Vector2i(8, 2))
	_check("path to hilltop exists", not p.is_empty() and p[-1] == Vector2i(8, 2))
	var ok_steps := true
	for i: int in range(1, p.size()):
		ok_steps = ok_steps and grid.can_step(p[i - 1], p[i]) and (p[i] - p[i - 1]).length_squared() == 1
	_check("path only uses legal 4-neighbour steps", ok_steps)
	_check("no path onto the 3-high plateau", grid.path(Vector2i(0, 0), Vector2i(9, 7)).is_empty())
	_check("path avoids holes", not grid.path(Vector2i(4, 5), Vector2i(7, 5)).has(Vector2i(5, 5)))

	var r := grid.reachable(Vector2i(1, 1), 5)
	_check("reachable includes start at distance 0", r.get(Vector2i(1, 1), -1) == 0)
	_check("reachable respects range", r.values().max() <= 5)
	_check("reachable excludes holes", not r.has(Vector2i(5, 5)))

	arena.queue_free()
	_combat_tests()
	_mode_tests()
	await _style_tests()
	ArtPuppetTest.run(self, _check)
	print("\n%d passed, %d failed" % [_passed, _failures])
	get_tree().quit(1 if _failures > 0 else 0)


func _check(name: String, cond: bool) -> void:
	if cond:
		_passed += 1
		print("PASS  " + name)
	else:
		_failures += 1
		print("FAIL  " + name)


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


func _combat_tests() -> void:
	var w := _new_world(ModePause.new())
	var s: Unit = w.party[0]
	var g: Unit = w.party[1]
	var c: Unit = w.party[2]
	_check("lab spawns 3 party members", w.party.size() == 3 and s.role == "striker" and c.role == "caster")
	_check("lab spawns wave 1 (3 grunts + elite)", w.enemies.size() == 4)
	var grunt: Unit = w.enemies[0]
	var elite: Unit = w.enemies[3]
	_check("elite cannot climb (step limit 0)", int(elite.stats["max_climb_steps"]) == 0)

	var hp0 := grunt.hp
	w._hit(s, grunt, {"damage": 10, "poise": 5}, 0.0)
	_check("hit removes hp", is_equal_approx(grunt.hp, hp0 - 10.0))
	w._hit(s, grunt, {"damage": 1, "poise": 30}, 0.0)
	_check("poise break staggers an enemy", grunt.state == Unit.State.HURT)

	grunt.state = Unit.State.DODGE
	s.state = Unit.State.DODGE
	s.state_time = 3.0
	s.iframes = Vector2(2, 10)
	var shp := s.hp
	w._hit(grunt, s, {"damage": 8}, 24.0)
	_check("i-frames make a dodge invulnerable", is_equal_approx(s.hp, shp))
	_check("perfect dodge is counted", int(w.telemetry["perfect_dodges"]) == 1)
	s.state = Unit.State.IDLE

	w._hit(grunt, s, {"damage": 8}, 24.0)
	_check("telegraphed hit on party is logged", int(w.telemetry["hits_taken_telegraphed"]) == 1)

	# Resonance: caster marks, striker hits the mark, R fires Ashbrand and cancels a slam.
	g.global_position = s.global_position
	c.global_position = s.global_position + Vector3(1, 0, 0)
	elite.hp = 900.0
	w._hit(c, elite, {"damage": 1, "poise": 0}, 0.0)
	_check("caster hit kindles the target", elite.kindle_time > 0.0)
	_check("no Resonance before the striker hits", not w.resonance_available())
	w._hit(s, elite, {"damage": 1, "poise": 0}, 0.0)
	_check("striker hit on a kindled target opens Ashbrand", w.resonance_available())
	elite.start_action("grave_slam", elite.global_position)
	_check("grave slam shows a telegraph", w._telegraphs.size() >= 1)
	elite.global_position = s.global_position + Vector3(1.5, 0, 0)
	s.state = Unit.State.IDLE
	_check("Ashbrand fires", w.try_resonate())
	_check("Ashbrand costs both specials", s.cooldown("special") > 0.0 and c.cooldown("special") > 0.0)
	w.fire_action(s, "ashbrand", s.action, s.action_target)
	_check("Ashbrand cancels the slam", int(w.telemetry["slam_cancels"]) == 1 and elite.state == Unit.State.HURT)
	_check("Resonance goes on cooldown", not w.resonance_available() and w.resonance_cooldown > 0.0)

	# Elevation bonus: 2 steps above = +20 %.
	var a := {"damage": 10, "poise": 0}
	var before := grunt.hp
	grunt.state = Unit.State.IDLE
	w.arena.heights[s.cell().y][s.cell().x] = 2
	w._hit(s, grunt, a, 0.0)
	_check("attacking from 2 steps above deals +20 %", is_equal_approx(before - grunt.hp, 12.0))

	var o := {"kind": "move", "cell": [1, 1]}
	w.give_order(g, o, false, 2)
	w.give_order(g, o, true, 2)
	w.give_order(g, o, true, 2)
	_check("order queue respects the mode limit", g.orders.size() == 2)
	_check("frozen time does not advance the fight", _frozen_step(w))
	_free_world(w)


func _frozen_step(w: CombatWorld) -> bool:
	var t := w.fight_time
	w.step(0.0)
	return is_equal_approx(w.fight_time, t)


func _mode_tests() -> void:
	var a := ModePause.new()
	var w := _new_world(a)
	_check("A runs at full speed until paused", a.sim_scale() == 1.0 and not a.planning_active())
	a.paused = true
	_check("A pause freezes and plans", a.sim_scale() == 0.0 and a.planning_active())
	_free_world(w)

	var b := ModeDilation.new()
	w = _new_world(b)
	b.dilated = true
	_check("B slows time to 0.25", is_equal_approx(b.sim_scale(), 0.25))
	_check("B allows one order per ally", b.max_queue() == 1)
	b.focus = 50.0
	b.on_perfect_dodge(w.party[0])
	_check("B perfect dodge refunds 15 Focus", is_equal_approx(b.focus, 65.0))
	_free_world(w)

	var cm := ModeExecution.new()
	w = _new_world(cm)
	_check("C starts in Plan (frozen)", cm.planning and cm.sim_scale() == 0.0)
	cm.planning = false
	cm.clash_left = 1.0
	cm.post_step(1.0)
	_check("C returns to Plan when the Clash ends", cm.planning)
	_free_world(w)

	var d := ModeLive.new()
	w = _new_world(d)
	_check("D never changes time", d.sim_scale() == 1.0)
	_free_world(w)

	var e := ModeAnchors.new()
	w = _new_world(e)
	_check("E anchors every character you are not playing", w.party[1].anchored and w.party[2].anchored and not w.party[0].anchored)
	e.on_swap(w.party[0], w.party[1])
	_check("E: swapping away leaves an anchor", w.party[0].anchored and not w.party[1].anchored)
	_free_world(w)


## Style comparison (pixel art vs low-poly): both versions must carry the same clips, at the length the game times hits with.
func _style_tests() -> void:
	var clips: Array[String] = ["idle", "run", "heavy_attack"]
	var game_clips: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/seris/anims.json"))
	var length := float(game_clips["heavy_attack"]["length"])

	var dir := "res://assets/characters/seris/pixel/seris_small/"
	var sheet: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "sheet.json"))
	var complete := true
	for facing: String in ["front_right", "front_left", "back_right", "back_left"]:
		for clip: String in clips:
			var frames: Array = sheet["facings"][facing].get(clip, [])
			complete = complete and not frames.is_empty()
			for file: String in frames:
				complete = complete and FileAccess.file_exists(dir + file)
	_check("small pixel set has every clip in four facings", complete)
	var held := (sheet["facings"]["front_right"]["heavy_attack"] as Array).size() / float(sheet["fps"]["heavy_attack"])
	_check("pixel swing lasts as long as the game's clip", absf(held - length) < 0.02)

	var model := LowpolyModel.new()
	add_child(model)
	var player := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_check("low-poly model has every clip", clips.all(func(c: String) -> bool: return player.has_animation(c)))
	_check("low-poly swing lasts as long as the game's clip", absf(player.get_animation("heavy_attack").length - length) < 0.02)
	_check("only idle and run loop", player.get_animation("run").loop_mode == Animation.LOOP_LINEAR
			and player.get_animation("heavy_attack").loop_mode == Animation.LOOP_NONE)

	var smear := model.find_children("*", "BladeSmear", true, false)[0] as BladeSmear
	model.show_anim("heavy_attack")
	var drawn := 0
	for i: int in 51:
		await get_tree().physics_frame
		drawn += 1 if (smear.mesh as ImmediateMesh).get_surface_count() > 0 else 0
	_check("blade smear is brief (%d ticks)" % drawn, drawn >= 4 and drawn <= 14)
	model.queue_free()
