class_name YardTerrain
extends ValeTerrain
## A yard with one of every thing a body can meet, for tests and for the eye. tests/yard_audit.gd throws him at each of them;
## `--yard` opens it in the game, and `--yard=stairs` starts there. Drawn by YardSet, played in by YardSim.

const MAP: Dictionary = {"half": 60.0, "cell": 2.0, "gate": [0, -54], "bells": 0, "reliquaries": 0, "wanderers": {}, "roads": [],
	"places": [{"id": "rest", "name": "The Yard", "at": [0, 50], "r": 6, "level": 0.0, "foes": {}},
		{"id": "chapel", "name": "", "at": [54, 54], "r": 0.1, "level": 0.0, "foes": {}}, {"id": "keep", "name": "", "at": [54, 54], "r": 0.1, "level": 0.0, "foes": {}},
		{"id": "gate", "name": "", "at": [54, 54], "r": 0.1, "level": 0.0, "foes": {}}, {"id": "tower", "name": "", "at": [54, 54], "r": 0.1, "level": 0.0, "foes": {}},
		{"id": "orchard", "name": "", "at": [54, 54], "r": 0.1, "level": 0.0, "foes": {}}, {"id": "graves", "name": "", "at": [54, 54], "r": 0.1, "level": 0.0, "foes": {}}]}

## name -> where its middle is. He starts START metres south of it, looking north.
const STATIONS: Dictionary = {
	"thick wall": Vector2(-42, 36), "thin wall": Vector2(-28, 36), "inner corner": Vector2(-14, 36), "outer corner": Vector2(0, 36),
	"passage": Vector2(14, 36), "narrow passage": Vector2(28, 36), "door": Vector2(42, 36),
	"pillar": Vector2(-42, 12), "row of pillars": Vector2(-28, 12), "ramp": Vector2(-14, 12), "steep ramp": Vector2(0, 12),
	"stairs": Vector2(14, 12), "ledge": Vector2(28, 12), "low wall": Vector2(42, 12),
	"closet": Vector2(-42, -12), "slab over nothing": Vector2(-28, -12), "wall on a ramp": Vector2(-14, -12), "post by a wall": Vector2(0, -12),
	"wedge": Vector2(14, -12), "terraces": Vector2(28, -12), "gap": Vector2(42, -12),
	"slot": Vector2(-42, -34), "broken stairs": Vector2(-14, -34), "bent ramp": Vector2(0, -34)}
## No two steps alike: [how deep, how much higher than the one before].
const BROKEN: Array[Vector2] = [Vector2(0.42, 0.16), Vector2(0.75, 0.31), Vector2(0.36, 0.12), Vector2(0.50, 0.35), Vector2(0.40, 0.22), Vector2(0.90, 0.10)]
const START: float = 4.5


func _init(map: Dictionary, seed_value: int) -> void:
	super(map, seed_value)


func start(station: String) -> Vector3:
	var at: Vector2 = STATIONS[station]
	return grounded(Vector3(at.x, 0, at.y + START - (3.6 if station == "closet" else 0.0)))


## Ground that rises north of the middle: 20 degrees, 38 degrees, and a slope with a wall along it.
func _rise(at: Vector2, _noise: FastNoiseLite) -> float:
	for one: Array in [["ramp", 0.36, 8.0], ["steep ramp", 0.78, 6.0], ["wall on a ramp", 0.36, 8.0]]:
		var mid: Vector2 = STATIONS[one[0]]
		if absf(at.x - mid.x) < 4.5:
			var up := clampf(mid.y + 2.0 - at.y, 0.0, one[2])
			if at.y > mid.y - 11.0:
				return up * float(one[1])
	var bent: Vector2 = STATIONS["bent ramp"]      # steep, level, steep down, up again: from one to the next at once
	if absf(at.x - bent.x) < 4.5 and at.y > bent.y - 11.0:
		var on := clampf(bent.y + 2.0 - at.y, 0.0, 12.0)
		return minf(on, 2.0) * 0.7 - clampf(on - 4.0, 0.0, 2.0) * 0.5 + clampf(on - 6.0, 0.0, 4.0) * 0.6
	return 0.0


func _lay_out(map: Dictionary, _rng: RandomNumberGenerator) -> void:
	gate = grounded(Vector3(map["gate"][0], 0, map["gate"][1]))
	bells.append({"pos": Vector3(8, 0, 50), "charge": 0.0, "done": false, "place": "rest"})
	_box("thick wall", 0, 0, 4, 0.6, 3.0)
	_box("thin wall", 0, 0, 4, 0.1, 3.0)
	_box("inner corner", 0, -0.5, 4, 0.5, 3.0)
	_box("inner corner", 1.5, 2.0, 0.5, 2.0, 3.0)
	_box("outer corner", 2.2, -2.0, 2.0, 2.0, 3.0)
	for side: float in [-1.0, 1.0]:
		_box("passage", side * 0.95, 0, 0.3, 3.0, 3.0, "terrace")   # terraces have no buttresses to narrow it
		_box("narrow passage", side * 0.75, 0, 0.3, 3.0, 3.0, "terrace")
		_box("door", side * 2.7, 0, 2.0, 0.4, 3.0)
		_box("closet", side * 1.25, 0, 0.3, 1.6, 3.0)
		_box("gap", side * 2.15, -0.5, 1.6, 2.5, 1.6, "terrace")
		_box("slot", side * 1.9, -0.5, 1.6, 2.5, 1.0)   # too narrow for him: from above he must not drop into it
	_box("narrow passage", 0, -3.0, 1.0, 0.3, 3.0)   # and it ends in a wall
	_box("closet", 0, -1.3, 1.4, 0.3, 3.0)
	_pole("pillar", 0.05, 0)
	for i: int in 5:
		_pole("row of pillars", -3.4 + i * 1.7, 0)
	for i: int in 6:
		_box("stairs", 0, 0.5 - i * 0.6, 2.0, 0.3, 0.28 * (i + 1))
	_box("stairs", 0, -5.0, 2.0, 2.2, 0.28 * 6)
	var z := 1.0
	var tall := 0.0
	for one: Vector2 in BROKEN:
		z -= one.x
		tall += one.y
		_box("broken stairs", 0, z + one.x * 0.5, 0.6, one.x * 0.5, tall)
	_box("broken stairs", 0, z - 1.5, 0.6, 1.5, tall)
	_box("ledge", 0, -2.0, 3.0, 2.0, 1.1)
	_box("low wall", 0, 0, 3.0, 0.2, 0.9)
	_box("slab over nothing", 0, 0, 2.5, 1.5, 0.45)   # he steps up on it, and off its far side
	_box("slab over nothing", 0, -2.2, 2.5, 0.4, 2.6)
	_box("wall on a ramp", 1.4, -3.0, 0.3, 4.5, 3.4)
	_box("wall on a ramp", 0, -7.0, 3.0, 0.4, 3.0)
	_box("post by a wall", 0, -0.6, 3.5, 0.4, 3.0)
	_pole("post by a wall", 0.9, 0.9)
	_box("wedge", -1.0, 0, 0.5, 2.0, 3.0)
	_box("wedge", 1.0, -0.8, 0.5, 2.0, 3.0)
	_pole("wedge", 0.0, -1.8)
	for i: int in 4:
		_box("terraces", 0, -i * 1.6, 3.0, 0.8, 0.5 * (i + 1))
	_buttressed()


func _box(station: String, x: float, z: float, half_x: float, half_z: float, tall: float, kind: String = "wall") -> void:
	var at: Vector2 = STATIONS[station]
	_block(Vector3(at.x + x, 0, at.y + z), Vector2(half_x, half_z), tall, kind)


func _pole(station: String, x: float, z: float) -> void:
	var at: Vector2 = STATIONS[station]
	rounds.append({"pos": grounded(Vector3(at.x + x, 0, at.y + z)), "r": 0.6, "kind": "pillar", "turn": 0.0, "size": 1.0, "tall": 3.0})
