class_name KnightsSim
extends PiercedSim
## The Pierced's rules on the new knights, with a longer change: limb by limb (BodyChange), then the howl.


func _init(seed_value: int, owned: Array[String] = []) -> void:
	super(seed_value, owned)
	turn_long = 200
	cracks = [34, 58, 78, 94]
	swap = 104
	howl = 128
	driven = -1
