class_name HeroSim
extends ValeSim
## What the three candidate heroes share: moves of their own that slow them down, and a third button.

const OWN: Array[String] = []


func _own() -> Array:
	return []


func _command(c: Dictionary) -> void:
	if c.get("do", "") == "third":
		if phase == "run" and action == "" and dash_t == 0 and heal_t == 0:
			_third()
	else:
		super(c)


func _third() -> void:
	pass


func _move(stick: Vector2) -> void:
	var held := facing
	var own := action in _own()
	super(stick * (0.08 if own else 1.0))
	if own:
		facing = held


## A move that carries him: walls and slopes hold as they do when he walks, and a ledge lets him fall.
func _carry_him(by: Vector3) -> void:
	var p: Dictionary = rules["player"]
	pos = terrain.push_out(pos + by, float(p["radius"]), float(p["step_up"]), false)
	var ground := terrain.floor_at(pos, pos.y, float(p["step_up"]))
	if ground > pos.y - 0.45:
		pos.y = ground


## Something between two places too high to leap over.
func _walled(a: Vector3, b: Vector3) -> bool:
	var steps := ceili(_flat(a, b) / 0.4)
	for i: int in range(1, steps):
		var p := a.lerp(b, float(i) / steps)
		if terrain.floor_at(p, INF, 0.0) > p.y + 1.7:
			return true
	return false


func _ahead(f: Foe) -> float:
	return absf(_dir_to(f).signed_angle_to(action_face, Vector3.UP))


## The nearest one within reach in front of him.
func _first(reach: float, arc: float) -> Dead:
	var best: Dead = null
	var least := INF
	for f: Foe in around(pos, reach + 1.7):
		var d := _flat(f.pos, pos) - f.radius
		if d < reach and d < least and (_ahead(f) < arc * 0.5 or d < 0.5):
			least = d
			best = f as Dead
	return best
