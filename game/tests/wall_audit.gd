extends SceneTree
## What is drawn against what stops you. Walks over every drawn solid of the Vale at body height and counts the surface
## where the middle of a body could stand: stone you would walk into and through.
##   godot --headless --path game --script res://tests/wall_audit.gd -- [--list]
## Left out: grass, rubble, cloth, thin branches, and anything not made of the set's own solid materials.

const STEP: float = 0.14
const CELL: float = 0.5


func _initialize() -> void:
	await process_frame
	var sim := ReeveSim.new(5)
	var ground := ValeSet.new()
	root.add_child(ground)
	ground.setup(sim.terrain)
	var open := {}      # Vector2i cell -> metres squared of drawn surface without a body behind it
	var seen := 0.0
	for node: Node in ground.find_children("*", "MeshInstance3D", true, false):
		var m := node as MeshInstance3D
		if m.material_override not in [ground._wall, ground._raw, ground._paint] or m.mesh == null:
			continue
		var faces := m.mesh.get_faces()
		for i: int in range(0, faces.size(), 3):
			var a := m.global_transform * faces[i]
			var b := m.global_transform * faces[i + 1]
			var c := m.global_transform * faces[i + 2]
			var area := (b - a).cross(c - a).length() * 0.5
			var n := maxi(1, ceili(maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a))) / STEP))
			for u: int in n:
				for v: int in n - u:
					var p := a + (b - a) * (u + 0.33) / n + (c - a) * (v + 0.33) / n
					var foot := sim.terrain.floor_at(p, p.y, 0.0)
					if p.y < foot + 0.7 or p.y > foot + 1.7 or foot > sim.terrain.height(p.x, p.z) + 2.4:   # nobody stands up there
						continue
					var bit := area * 2.0 / (n * n)
					seen += bit
					var at := Vector3(p.x, foot, p.z)
					if at.distance_to(sim.terrain.push_out(at, 0.3, 0.6, false)) < 0.01:
						var key := Vector2i((Vector2(p.x, p.z) / CELL).round())
						open[key] = float(open.get(key, 0.0)) + bit
	var total := 0.0
	var by_place := {}
	for key: Vector2i in open:
		if open[key] < 0.05:
			continue
		total += open[key]
		var p := sim.vale().place_at(Vector3(key.x, 0, key.y) * CELL)
		var name: String = p.get("id", "between")
		by_place[name] = float(by_place.get(name, 0.0)) + open[key]
	print("drawn at body height: %.0f m2; without a body: %.1f m2 (%.1f%%)" % [seen, total, 100.0 * total / seen])
	print(by_place)
	if OS.get_cmdline_user_args().has("--list"):
		var keys := open.keys()
		keys.sort_custom(func(x: Vector2i, y: Vector2i) -> bool: return open[x] > open[y])
		for key: Vector2i in keys.slice(0, 60):
			var at := Vector2(key) * CELL
			var by := "?"
			for o: Dictionary in sim.terrain.rounds:
				if at.distance_to(Vector2(o["pos"].x, o["pos"].z)) < o["r"] + 1.6:
					by = "%s %.2f off its middle, size %.2f" % [o["kind"], at.distance_to(Vector2(o["pos"].x, o["pos"].z)), o["size"]]
			print("  %6.1f %6.1f  %.2f m2  %s" % [at.x, at.y, open[key], by])
	quit()
