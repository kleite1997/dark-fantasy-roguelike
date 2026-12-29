extends SceneTree
## Throws him at every wall, pillar, post and gate of the Vale, in both bodies, with every way he has of moving, and counts
## the ticks his middle is inside stone, and the times he comes out on the far side of it.
##   godot --headless --path game --script res://tests/body_audit.gd -- [--every=3]
## Fails (exit 1) if there is a single one.

const MOVES: Array[String] = ["run", "dash", "light", "heavy", "third", "jump", "leap", "chain", "art1", "art2", "art3"]
const TICKS: int = 80

var map: ValeTerrain   # what is solid


func _initialize() -> void:
	await process_frame
	var every := 1
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--every="):
			every = int(a.get_slice("=", 1))
	var bad := 0
	for night: bool in [false, true]:
		var sim := ArtsSim.new(5)
		for one: Art in sim.kit.book.learnt():
			sim.kit.grant(one.id)
		if map == null:
			map = _solid_map(sim)
		sim.foes.clear()
		sim.set_hour("night" if night else "day")
		sim.become(night)
		var inside := {}
		var through := {}
		var runs := 0
		var spots := _spots()
		for i: int in range(0, spots.size(), every):
			for turn: float in [-0.7, 0.0, 0.35]:
				for move: String in MOVES:
					runs += 1
					var got := _throw(sim, spots[i], turn, move)
					inside[move] = int(inside.get(move, 0)) + got.x
					through[move] = int(through.get(move, 0)) + got.y
					bad += got.x + got.y
		print("%s, %d runs. Ticks inside stone: %s   Came out behind it: %s" % ["night" if night else "day", runs, inside, through])
	quit(1 if bad > 0 else 0)


func _solid_map(sim: ValeSim) -> ValeTerrain:
	return sim.vale()


## Where he starts, and the way to the stone: 2 m from the middle of each side.
func _spots() -> Array[Array]:
	var out: Array[Array] = []
	for b: Dictionary in map.blocks + map.solids:
		if b["top"] - map.height(b["pos"].x, b["pos"].z) < 1.7:
			continue
		for side: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
			var from: Vector3 = map.grounded(b["pos"] + side * (absf(side.x) * b["half"].x + absf(side.z) * b["half"].y + 2.0))
			if map.fits(from, 1.0, 0.6):
				out.append([from, -side])
	for o: Dictionary in map.rounds + map.posts:
		if o["kind"] == "post" or o["kind"] == "pillar":
			var from: Vector3 = map.grounded(o["pos"] + Vector3(0, 0, o["r"] + 2.0))
			if map.fits(from, 1.0, 0.6):
				out.append([from, Vector3.FORWARD])
	return out


## x: ticks inside. y: 1 if a straight line from where he was a tick ago to where he is goes through stone.
func _throw(sim: ArtsSim, spot: Array, turn: float, move: String) -> Vector2i:
	var way := (spot[1] as Vector3).rotated(Vector3.UP, turn)
	sim._fill()
	sim.action = ""
	sim.dash_t = 0
	sim.dash_wait = 0
	sim.pos = spot[0]
	sim.prev = sim.pos
	sim.vel = way * 7.0
	sim.facing = way
	sim.on_ground = true
	sim.yaw = rad_to_deg(atan2(-way.x, -way.z))
	sim.foes.clear()
	sim.zones.clear()
	sim.chain_wait = 0
	if move in ["leap", "chain"]:   # someone on the other side, to be pulled to
		var f := sim.spawn("warden" if move == "chain" else "husk", sim.terrain.grounded(spot[0] + way * 6.5)) as ValeSim.Dead
		f.state = "idle"
		sim._index_foes()
	var out := Vector2i.ZERO
	for t: int in TICKS:
		sim.hp = 100.0
		sim.stamina = 100.0
		var cmds: Array = []
		if t % 26 == 2:
			match move:
				"dash", "light", "heavy", "third", "jump", "art1", "art2", "art3":
					sim.blunt.clear()
					cmds = [{"do": move}]
				"leap":
					cmds = [{"do": "heavy"}]
				"chain":
					cmds = [{"do": "third"}]
		sim.step(Vector2(0, 1), cmds)
		sim.events.clear()
		if not map.fits(sim.pos, 0.3, 0.65):
			out.x += 1
		if sim.pos.distance_to(sim.prev) < 3.0 and map.stopped_at(sim.prev, sim.pos, 0.9) < 1.0:
			out.y += 1
	return out
