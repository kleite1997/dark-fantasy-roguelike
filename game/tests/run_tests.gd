extends Node
## Minimal dependency-free test runner (GdUnit4 not yet verified on 4.7.2; see docs/tech/tool-verification.md).
## Runs as a scene so autoloads (Replay, TimeService, ...) exist:
## godot --headless --path game res://tests/run_tests.tscn

var _failures: int = 0
var _passed: int = 0
var _done: bool = false
var _heard := Heard.new()


## A script error ends a test function in the middle, and its other checks would be missing without a word.
class Heard extends Logger:
	var errors: int = 0

	func _log_error(_function: String, _file: String, _line: int, _code: String, _why: String, _notify: bool, type: int, _back: Array[ScriptBacktrace]) -> void:
		if type == ERROR_TYPE_SCRIPT:
			errors += 1


## A script that does not load ends `_ready` in the middle, and the run would wait for ever.
func _process(_delta: float) -> void:
	if not _done:
		_done = true
		print("FAIL  a script error stopped the tests, see above")
		get_tree().quit(1)


func _ready() -> void:
	OS.add_logger(_heard)
	if Args.has("only"):   # -- --only=impact,sync   just these, while something is being fixed
		var suites := {"pierced": func() -> void: PiercedTest.run(_check), "skeleton": func() -> void: SkeletonTest.run(self, _check), "reeve": func() -> void: ReeveTest.run(self, _check),
			"wall": func() -> void: WallTest.run(_check), "vale": func() -> void: ValeTest.run(_check), "impact": func() -> void: ImpactTest.run(self, _check), "sync": func() -> void: SyncTest.run(self, _check), "arts": func() -> void: ArtsTest.run(self, _check), "combo": func() -> void: ComboTest.run(_check), "called": func() -> void: CalledTest.run(_check), "wild": func() -> void: WildTest.run(_check), "curse": func() -> void: CurseTest.run(_check), "ultimate": func() -> void: UltimateTest.run(_check), "vigil": func() -> void: VigilTest.run(_check), "page": func() -> void: PageTest.run(self, _check), "room": func() -> void: RoomTest.run(self, _check), "ground": func() -> void: GroundTest.run(self, _check), "minds": func() -> void: MindsTest.run(_check), "guard": func() -> void: GuardTest.run(self, _check), "anatomy": func() -> void: AnatomyTest.run(self, _check)}
		for one: String in Args.get_value("only").split(","):
			_check("there is a suite called " + one, suites.has(one))
			if suites.has(one):
				(suites[one] as Callable).call()
		_finish()
		return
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
	_pixel_tests()
	_pact_tests()
	ArtPuppetTest.run(self, _check)
	HordeTest.run(_check)
	ValeTest.run(_check)
	PiercedTest.run(_check)
	SkeletonTest.run(self, _check)
	ReeveTest.run(self, _check)
	WallTest.run(_check)
	ImpactTest.run(self, _check)
	GroundTest.run(self, _check)
	SyncTest.run(self, _check)
	RoomTest.run(self, _check)
	ComboTest.run(_check)
	ArtsTest.run(self, _check)
	CalledTest.run(_check)
	WildTest.run(_check)
	CurseTest.run(_check)
	UltimateTest.run(_check)
	PageTest.run(self, _check)
	GuardTest.run(self, _check)
	MindsTest.run(_check)
	AnatomyTest.run(self, _check)
	_finish()


func _finish() -> void:
	_done = true
	OS.remove_logger(_heard)
	_check("no script error on the way (%d)" % _heard.errors, _heard.errors == 0)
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


func _pact_tests() -> void:
	var w := _new_world(ModeLive.new())
	var s: Unit = w.party[0]
	var c: Unit = w.party[2]
	var elite: Unit = w.enemies[3]
	var form: Dictionary = s.stats["dark_form"]
	var own_speed := float(s.stats["move_speed"])
	s.hp = float(form["min_hp"]) - 1.0
	_check("the Pact refuses her when she is too weak", not s.try_pact() and not s.dark)
	s.hp = 80.0
	_check("the Pact costs life at once", s.try_pact() and is_equal_approx(s.hp, 80.0 - float(form["entry_cost"])))
	_check("nothing hurts her while she turns", s.is_invulnerable())
	var paid := s.hp
	s.state = Unit.State.IDLE
	for i: int in 60:
		s._tick_pact(1.0)
	_check("the Pact drinks life by the second", absf(paid - s.hp - float(form["drain_per_s"])) < 0.01)
	w._hit(s, elite, {"damage": 1, "poise": 0}, 0.0)
	_check("a hit gives some life back", absf(paid - s.hp - float(form["drain_per_s"]) + float(form["hp_per_hit"])) < 0.01)
	for i: int in 50:
		w._hit(s, elite, {"damage": 0, "poise": 0}, 0.0)
	_check("hits never give back more than she had", is_equal_approx(s.hp, paid))
	c.global_position = s.global_position
	w._hit(c, elite, {"damage": 1, "poise": 0}, 0.0)
	w._hit(s, elite, {"damage": 1, "poise": 0}, 0.0)
	_check("no Resonance while the Pact holds", not w.resonance_available())
	elite.global_position = s.global_position + Vector3(1.0, 0.0, 0.0)
	var before := elite.hp
	s.start_action("light", elite.global_position)
	for i: int in 30:
		s._tick_action(1.0)
		s.state_time += 1.0
	_check("the dark light attack cuts twice", is_equal_approx(before - elite.hp, 2.0 * float(s.stats["light"]["damage"])))
	before = elite.hp
	s.start_action("special", elite.global_position)
	for i: int in 100:
		if s.action_name == "special":
			s._tick_action(1.0)
			s.state_time += 1.0
	_check("the rite strikes, then spends the form", before > elite.hp and not s.dark and s.action_name == "dark_end")
	_check("her own numbers come back, and the Pact must wait", is_equal_approx(float(s.stats["move_speed"]), own_speed) and s.cooldown("pact") > 0.0)
	s.cooldowns["pact"] = 0.0
	s.state = Unit.State.IDLE
	s.hp = 40.0
	s.try_pact()
	s.state = Unit.State.IDLE
	s.hp = 1.02
	s._tick_pact(1.0)
	_check("out of life she collapses, but does not die of it", not s.dark and s.state == Unit.State.HURT and s.hp >= 1.0)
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


## Pixels of the weapon layer in the smear's colours (the lantern is on the body layer).
func _teal(img: Image) -> int:
	var n := 0
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c := img.get_pixel(x, y)
			n += 1 if c.a > 0.5 and c.g > c.r + 0.1 else 0
	return n


func _pixel_tests() -> void:
	var clips: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/seris/anims.json"))
	var dir := Unit.SERIS_SET + "/"
	var found: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir + "sheet.json"))
	_check("the game's pixel set can be read", found is Dictionary)
	if not found is Dictionary:
		return
	var sheet: Dictionary = found
	var complete := true
	var timed := true
	var smears := true
	for facing: String in ["front_right", "front_left", "back_right", "back_left"]:
		for clip: String in clips:
			if clip.begins_with("_"):
				continue
			var frames: Array = sheet["facings"][facing].get(clip, [])
			complete = complete and not frames.is_empty()
			for file: String in frames:
				if file.contains("/"):
					complete = complete and FileAccess.file_exists(dir + file)
				else:
					complete = complete and FileAccess.file_exists(dir + "body/" + file) and FileAccess.file_exists(dir + "weapon/" + file)
			if clip not in SpriteQuad.PIXEL_LOOPS:
				timed = timed and frames.size() == roundi(float(clips[clip]["length"]) * 60.0)
		for hit: String in ["attack", "heavy_attack", "special"]:
			var events: Array = clips[hit]["events"]
			for e: Array in events:
				if str(e[1]) in ["slash_light", "slash_heavy", "special_release"]:
					var file: String = sheet["facings"][facing][hit][roundi(float(e[0]) * 60.0)]
					timed = timed and int(sheet["hits"][hit]) == roundi(float(e[0]) * 60.0)
					smears = smears and _teal((load(dir + (file if file.contains("/") else "weapon/" + file)) as Texture2D).get_image()) > 40
	var dark := true
	for clip: String in ["shift", "idle", "run", "attack", "heavy_attack", "dodge", "hurt", "special", "end"]:
		var frames: Array = sheet["facings"]["front_right"].get("dark_" + clip, [])
		dark = dark and not frames.is_empty() and (sheet["fps"] as Dictionary).has("dark_" + clip)
		for file: String in frames:
			dark = dark and FileAccess.file_exists(dir + file)
	for clip: String in ArtLabHero.DARK_LANDS:
		for land: Array in ArtLabHero.DARK_LANDS[clip]:
			dark = dark and int(land[0]) < (sheet["facings"]["front_right"].get(clip, []) as Array).size()
	_check("the dark form has every move, and lands inside its drawings", dark)
	var body := (load(dir + "body/front_right_idle_0.png") as Texture2D).get_image()
	_check("pixel body frame is 64x64", body.get_size() == Vector2i(64, 64))
	_check("a smear is on screen at every hit, in four facings", smears)
	_check("the game's pixel set has every clip in four facings", complete)
	_check("pixel one-shots last as long as the game's clips", timed)
