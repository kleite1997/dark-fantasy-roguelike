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
	var i := n - 1
	while i > 0 and _when(when, n, i) > u:
		i -= 1
	var t0 := _when(when, n, i)
	var t1 := _when(when, n, i + 1)
	var a := _key(keys, n, i, flip)
	var b := _key(keys, n, i + 1, flip)
	var span := t1 - t0
	var k := (u - t0) / span
	var into := (b - _key(keys, n, i - 1, flip)) / (t1 - _when(when, n, i - 1)) * span
	var away := (_key(keys, n, i + 2, flip) - a) / (_when(when, n, i + 2) - t0) * span
	var k2 := k * k
	var k3 := k2 * k
	return (2.0 * k3 - 3.0 * k2 + 1.0) * a + (k3 - 2.0 * k2 + k) * into + (3.0 * k2 - 2.0 * k3) * b + (k3 - k2) * away


static func _when(when: Array, n: int, i: int) -> float:
	var j := posmod(i, n)
	return (float(when[j]) if when.size() == n else float(j) / n) + floorf(float(i) / n)


static func _key(keys: Array, n: int, i: int, flip: float) -> float:
	return float(keys[posmod(i, n)]) * (flip if posmod(floori(float(i) / n), 2) == 1 else 1.0)
