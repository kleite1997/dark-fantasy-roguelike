class_name GraveView
extends HeroView
## The Gravedigger's fight, seen.

const STONE: Array = [Color(1.0, 0.95, 0.85), Color(0.60, 0.52, 0.45), Color(0.22, 0.18, 0.18)]


func _make_rig() -> HeroRig:
	return HeroGravedigger.new()


func _move_now() -> String:
	match sim.action:
		"heavy_attack":
			return "burial"
		"attack":
			return "cut_b" if (sim as GraveSim).combo == 2 else "cut_a"
	return sim.action


func _smearing() -> bool:
	return sim.action == "heavy_attack" and sim.action_t >= 24 and sim.action_t < 35 or sim.action == "attack" and sim.action_t >= 4 and sim.action_t < 9


func _dress() -> void:
	var s := sim as GraveSim
	var d := rig as HeroGravedigger
	d.away = s.down
	d.hungry = s.hungry
	d.grabbed.clear()
	if s.held != null:
		d.grabbed.append(s.held.pos)
	elif not s.down:
		for f: HordeSim.Foe in sim.around(s.mouth(), 3.4):
			d.grabbed.append(f.pos)
	if s.down:
		d.stand = Transform3D(Basis(Vector3.UP, s.box_yaw + PI), s.box + Vector3.UP * 0.86)
		if s.held != null:
			d.stand.basis = d.stand.basis * Basis(Vector3.BACK, 0.05 * sin(sim.t * 1.3))
		if s.action == "recall" and s.action_t > GraveSim.PULL.x:
			var k := float(s.action_t - GraveSim.PULL.x) / (GraveSim.PULL.y - GraveSim.PULL.x)
			var from := (s.box_from - s.pos).slide(Vector3.UP).normalized()
			var up := from.lerp(Vector3.UP, maxf(pow(1.0 - k, 6.0), smoothstep(0.75, 1.0, k))).normalized()
			var side := up.cross(-from + Vector3(0, 0.01, 0)).normalized()
			d.stand = Transform3D(Basis(side, up, side.cross(up)).rotated(up, k * TAU), s.box + Vector3.UP * (0.55 + 0.7 * sin(k * PI) + 0.7 * k))
			_dust(s.box, 2, Color(0.42, 0.38, 0.33), 2.5)


func tell(events: Array[Dictionary]) -> int:
	if events.any(func(e: Dictionary) -> bool: return e["e"] in ["grave_down", "grave_shut", "grave_home"]):
		events = events.filter(func(e: Dictionary) -> bool: return e["e"] != "broken")  # one ring at a time
	events = events.filter(func(e: Dictionary) -> bool: return e["e"] != "reap" or not e["heavy"])
	for e: Dictionary in events:
		if e["e"] == "reap":
			e["tones"] = STONE
	var hold := super(events)
	for e: Dictionary in events:
		match e["e"]:
			"grave_down":
				_wall_ring(e["pos"], 4.4, 26, STONE[0], STONE[1], STONE[2], 1.1)
				_dust(e["pos"], 34, Color(0.42, 0.38, 0.33), 7.5)
				_slabs(e["pos"])
				shake = 1.0
				_impact_at(e["pos"])
				hold = maxi(hold, 7)
			"grave_shut":
				_wall_ring(e["pos"], 3.0, 22, Color(0.9, 1.0, 0.97), TEAL, Color(0.1, 0.38, 0.36), 0.8)
				_dust(e["pos"], 16, Color(0.42, 0.38, 0.33), 4.5)
				shake = 0.8
				hold = maxi(hold, 5)
			"grave_set":
				_wall_ring(e["pos"], 2.4, 20, STONE[0], STONE[1], STONE[2], 0.7)
				_dust(e["pos"], 18, Color(0.42, 0.38, 0.33), 4.5)
				_slabs(e["pos"], 7)
				shake = maxf(shake, 0.6)
				hold = maxi(hold, 3)
			"grave_home":
				_dust(e["pos"], 14, Color(0.42, 0.38, 0.33), 4.0)
				shake = maxf(shake, 0.7)
				hold = maxi(hold, 4)
			"taken":
				_dust(e["pos"], 8, TEAL, 3.0)
			"lid_stops":
				_dust(e["pos"] + Vector3.UP, 12, Color(1.0, 0.8, 0.5), 5.0)
				shake = maxf(shake, 0.3)
	return hold
