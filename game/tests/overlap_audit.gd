extends Node
## What the picture shows in stone while the rules have him outside it: every part of the drawn body and the fork, thrown at walls.
## This is not going through a wall (body_audit.gd counts that); it is a hand or a point that sinks in for a moment.
##   godot --headless --path game res://tests/overlap_audit.tscn -- [--every=12] [--moves=art1,art2]

const Body: GDScript = preload("res://tests/body_audit.gd")
const MOVES: Array[String] = ["stand", "run", "light", "heavy", "third", "dash", "art1", "art2", "art3"]
const STEP: float = 0.65   # stone up to here above his ground is climbed, not walked into
const SEEN: float = 0.05   # metres in before anybody would notice

var points: Dictionary = {}   # mesh -> a few of its corners


func _ready() -> void:
	await get_tree().process_frame
	var every := 12
	var only := Args.get_value("moves").split(",", false)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--every="):
			every = int(a.get_slice("=", 1))
	var cam := Camera3D.new()
	add_child(cam)
	for night: bool in [false, true]:
		var sim := ArtsSim.new(5)
		for a: Art in sim.kit.book.learnt():
			sim.kit.grant(a.id)
		sim.foes.clear()
		sim.set_hour("night" if night else "day")
		sim.become(night)
		var view := ArtsView.new("reeve")
		add_child(view)
		view.setup(sim)
		var finder: Object = Body.new()
		finder.set("map", sim.vale())
		var spots: Array = finder.call("_spots")
		finder.free()
		for move: String in (only if not only.is_empty() else PackedStringArray(MOVES)):
			var ticks := 0
			var body := 0
			var iron := 0
			var deep: Dictionary = {}
			var told: Dictionary = {}
			for i: int in range(0, spots.size(), every):
				var way: Vector3 = spots[i][1]
				sim._fill()
				sim.set_hour("night" if night else "day")   # or the day ends on the way, and he is measured as he stands and turns
				sim._start("", 0, 0)
				sim.dash_t = 0
				sim.dash_wait = 0
				sim.pos = spots[i][0]
				sim.prev = sim.pos
				sim.vel = Vector3.ZERO
				sim.facing = way
				sim.yaw = rad_to_deg(atan2(-way.x, -way.z))
				for t: int in 100:
					sim.hp = 100.0
					sim.stamina = 100.0
					sim.foes.clear()
					sim.blunt.clear()
					var cmds: Array = [{"do": move}] if t >= 40 and t % 20 == 0 and move not in ["stand", "run"] else []
					sim.step(Vector2(0, 1) if move != "stand" or t < 40 else Vector2.ZERO, cmds)
					var said := sim.events.duplicate()
					sim.events.clear()
					view.tell(said)
					view.draw(1.0 / 60.0, 1.0, cam)
					if t < 40 or t % 2 == 1:
						continue
					ticks += 1
					var rig: HeroRig = view.hound if sim.beast else view.rig
					var in_body := false
					var in_iron := false
					for id: String in rig._parts:
						var node: MeshInstance3D = rig._parts[id]
						if not node.is_visible_in_tree():
							continue
						var d := _depth(sim.vale(), node, sim.pos.y)
						if d > 0.0:
							deep[id] = maxf(d, deep.get(id, 0.0))
						if d > SEEN:
							if d >= deep[id] and OS.get_cmdline_user_args().has("--tell"):
								told[id] = "%s %.2f spot %d tick %d" % [id, d, i, t]
							if id == "sword":
								in_iron = true
							else:
								in_body = true
					body += 1 if in_body else 0
					iron += 1 if in_iron else 0
			var worst: Array = deep.keys()
			worst.sort_custom(func(a: String, b: String) -> bool: return deep[a] > deep[b])
			print("%-5s %-6s body in stone %5.1f%% of ticks, fork %5.1f%%   deepest: %s" % ["wolf" if night else "man", move, 100.0 * body / ticks, 100.0 * iron / ticks,
				", ".join(worst.slice(0, 6).map(func(id: String) -> String: return "%s %.2f" % [id, deep[id]]))])
			for id: String in told:
				print("      ", told[id])
		view.free()
	get_tree().quit()


## How far the deepest corner of it is inside.
func _depth(map: ValeTerrain, node: MeshInstance3D, ground: float) -> float:
	var mesh := node.mesh
	if mesh == null or mesh.get_surface_count() == 0:
		return 0.0
	if not points.has(mesh):
		var few := PackedVector3Array()
		var all: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for i: int in range(0, all.size(), maxi(1, all.size() / 40)):
			few.append(all[i])
		points[mesh] = few
	var out := 0.0
	for p: Vector3 in points[mesh]:
		var at := node.global_transform * p
		if not map.inside(at) or map.floor_at(at, ground, STEP) > at.y:   # a step, or a slab he stands on: a matter for his feet
			continue
		var d := 0.02
		while d < 1.2 and map.inside(at, -d):
			d += 0.02
		out = maxf(out, d)
	return out
