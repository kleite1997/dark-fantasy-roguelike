class_name YardSet
extends ValeSet
## Draws YardTerrain: its stones as they are in the Vale, a fire and a name at each station, and nothing else.


func _ruin() -> void:
	pass


func _horizon() -> void:
	pass


func _places() -> void:
	_gate()   # the veil in it is something the view asks for
	for b: Dictionary in terrain.bells:
		_bell(b)
	for id: String in YardTerrain.STATIONS:
		var at: Vector2 = YardTerrain.STATIONS[id]
		var stand := Node3D.new()
		add_child(stand)
		stand.position = terrain.grounded(Vector3(at.x - 5.0, 0, at.y + 3.0))
		_flame(stand, Vector3(0, 0.2, 0), 0.6, 2.6, 11.0)
		var sign_ := Label3D.new()
		sign_.text = id
		sign_.font_size = 96
		sign_.pixel_size = 0.005
		sign_.visibility_range_begin = 7.0
		sign_.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		sign_.position = Vector3(5.0, 3.9, -3.0)
		stand.add_child(sign_)
