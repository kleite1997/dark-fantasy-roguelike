class_name ArtPuppetTest
## Checks for the Art Lab rig (ArtPuppet + Seris data). Called from run_tests.gd.

const REQUIRED: Array[String] = ["idle", "run", "attack", "heavy_attack", "dodge", "hurt", "special"]


static func run(root: Node, check: Callable) -> void:
	var p := ArtPuppet.new()
	root.add_child(p)
	p.setup("seris")
	var rig: Dictionary = p.rig
	check.call("art rig builds every bone", p.bones.size() == (rig["bones"] as Array).size())
	var missing: Array = []
	for a: String in REQUIRED:
		if not p.player.has_animation(a):
			missing.append(a)
	check.call("art rig has all M1 clips %s" % str(missing), missing.is_empty())
	var fd: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/poc_frame_data.json"))
	var la: Dictionary = fd["light_attack"]
	var la_frames := int(la["startup"]) + int(la["active"]) + int(la["recovery"])
	check.call("light attack clip matches frame data", absf(p.animation_length("attack") * 60.0 - la_frames) < 0.6)
	check.call("dodge clip matches frame data", absf(p.animation_length("dodge") * 60.0 - float(fd["dodge"]["duration"])) < 0.6)

	# weapon transform: special turns the blade into the reaper and back
	p.show_pose("special", "front", false, 0)
	for i: int in 40:
		p.step(1.0 / 60.0)
	var blade: Bone2D = p.bones["blade"]
	check.call("special opens the reaper (blade folds ~90 deg)", absf(rad_to_deg(blade.rotation) - 90.0) < 2.0)
	for i: int in ceili(p.animation_length("special") * 60.0) - 30:  # 40 ticks in, so 10 past its end
		p.step(1.0 / 60.0)
	check.call("special ends in blade form", absf(blade.rotation) < 0.02)

	# events fire on the fixed tick
	var events: Array[String] = []
	p.anim_event.connect(func(e: String) -> void: events.append(e))
	p.show_pose("attack", "front", false, 0)
	for i: int in 25:
		p.step(1.0 / 60.0)
	check.call("light attack emits slash_light once %s" % str(events), events.count("slash_light") == 1)

	# springs are deterministic: two puppets fed the same input end in the same pose
	var q := ArtPuppet.new()
	root.add_child(q)
	q.setup("seris")
	for pp: ArtPuppet in [p, q]:
		pp.reset_springs()
		pp.current = ""
		pp.show_pose("run", "front", false, 0)
		pp.external_velocity = Vector2(1700, 0)
	for i: int in 50:
		p.step(1.0 / 60.0)
		q.step(1.0 / 60.0)
	var a: Bone2D = p.bones["cape2"]
	var b: Bone2D = q.bones["cape2"]
	check.call("cape springs deterministic", a.rotation == b.rotation and absf(a.rotation) > 0.0)
	var cape0: Bone2D = p.bones["cape0"]
	check.call("running forward makes the cape trail backward", cape0.rotation > 0.1)

	# clip time-scaling to gameplay frames
	p.clip_frames["heavy_attack"] = 45
	p.current = ""
	p.show_pose("heavy_attack", "front", false, 0)
	for i: int in 45:
		p.step(1.0 / 60.0)
	check.call("heavy clip scaled to 45 frames ends on time", p.player.current_animation_position >= p.animation_length("heavy_attack") - 0.02)
	# F1: cancelling a reaper move returns the weapon to blade form
	p.show_pose("special", "front", false, 0)
	for i: int in 30:
		p.step(1.0 / 60.0)
	p.show_pose("dodge", "front", false, 0)
	for i: int in 14:
		p.step(1.0 / 60.0)
	p.show_pose("idle", "front", false, 0)
	for i: int in 10:
		p.step(1.0 / 60.0)
	check.call("cancelled special returns to blade form", absf(p.reaper) < 0.01 and absf((p.bones["blade"] as Bone2D).rotation) < 0.02)

	# F2: callers that send index 0 every frame (PocCharacter dodge) must not restart the clip
	events.clear()
	for i: int in 12:
		p.show_pose("dodge", "front", false, 0)
		p.step(1.0 / 60.0)
	p.show_pose("idle", "front", false, 0)
	check.call("dodge with index 0 every frame fires once %s" % str(events), events.count("dodge") == 1)
	p.free()
	q.free()
