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
