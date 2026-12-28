class_name YardSim
extends ArtsSim
## The same rules in YardTerrain, with nobody else there.


func _make_terrain(seed_value: int) -> HordeTerrain:
	rules["map"] = YardTerrain.MAP.duplicate(true)
	return YardTerrain.new(rules["map"], seed_value)


## Puts him before one of the stations, ready for anything.
func stand(station: String, night: bool, turn: float = 0.0) -> void:
	_fill()
	set_hour("night" if night else "day")
	become(night)
	pos = (terrain as YardTerrain).start(station)
	prev = pos
	on_ground = true
	yaw = rad_to_deg(turn)
	facing = Vector3.FORWARD.rotated(Vector3.UP, turn)
	action_face = facing
