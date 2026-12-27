class_name Stride
extends RefCounted
## One way of going, read from data/vale/walks.json: poses with a time each, and a smooth curve through them. A curve of four
## is one step, mirrored for the other foot (`side`) or the same for both (`both`); a curve of eight is a whole stride.

static var _all: Dictionary = {}

var name: String
var own: Dictionary


## The ways of the man. The wolf's is `_wolf`, with some curves of its own.
static func all() -> Dictionary:
	if _all.is_empty():
		_all = JSON.parse_string(FileAccess.get_file_as_string("res://data/vale/walks.json"))
	var men := _all.duplicate()
	for key: String in _all:
		if key.begins_with("_"):
			men.erase(key)
	return men


func _init(way: String) -> void:
	name = way
	all()
	own = _all[way]


## A plain number, walking to running.
func of(key: String, run: float) -> float:
	return lerpf(own["walk"][key], own["run"][key], run)


func pair(key: String) -> Vector2:
	return Vector2(own["walk"][key], own["run"][key])


## The same in both steps: height, lean.
func both(key: String, phase: float, run: float) -> float:
	var u := fposmod(phase, 0.5) * 2.0
	return lerpf(_on(own["walk"][key], own["walk"]["when"], u, 1.0), _on(own["run"][key], own["run"]["when"], u, 1.0), run)


## Turned over in the step of the right foot: sway, turn, tilt. That step is `uneven` smaller: nobody is the same on both sides.
func side(key: String, phase: float, run: float) -> float:
	var ph := fposmod(phase, 1.0)
	var u := fposmod(ph, 0.5) * 2.0
	var value := lerpf(_on(own["walk"][key], own["walk"]["when"], u, -1.0), _on(own["run"][key], own["run"]["when"], u, -1.0), run)
	return value * (1.0 if ph < 0.5 else -1.0) * (1.0 + float(own["uneven"]) * sin(TAU * ph))


## The whole stride, keyed in eighths.
func round_trip(key: String, phase: float, run: float) -> float:
	var u := fposmod(phase, 1.0)
	return lerpf(_on(own["walk"][key], [], u, 1.0), _on(own["run"][key], [], u, 1.0), run)


## Hermite through the keys, `flip` for what comes round with the other sign.
static func _on(keys: Array, when: Array, u: float, flip: float) -> float:
	var n := keys.size()
	var time := func(i: int) -> float: return (float(when[posmod(i, n)]) if when.size() == n else float(posmod(i, n)) / n) + floorf(float(i) / n)
	var key := func(i: int) -> float: return float(keys[posmod(i, n)]) * (flip if posmod(floori(float(i) / n), 2) == 1 else 1.0)
	var i := n - 1
	while i > 0 and time.call(i) > u:
		i -= 1
	var span: float = time.call(i + 1) - time.call(i)
	var k: float = (u - time.call(i)) / span
	var into: float = (key.call(i + 1) - key.call(i - 1)) / (time.call(i + 1) - time.call(i - 1)) * span
	var away: float = (key.call(i + 2) - key.call(i)) / (time.call(i + 2) - time.call(i)) * span
	var k2 := k * k
	var k3 := k2 * k
	return (2.0 * k3 - 3.0 * k2 + 1.0) * key.call(i) + (k3 - 2.0 * k2 + k) * into + (3.0 * k2 - 2.0 * k3) * key.call(i + 1) + (k3 - k2) * away
