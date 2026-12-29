class_name IronMap
extends RefCounted
## How far the drawn iron really goes in each swinging blow, by direction, so that a blow can count for no more than is seen.
## Measured off the bodies by tests/iron_measure.tscn into data/vale/iron.json: measure again when a pose changes.
## Keanu decided on 2026-12-28 that a blow counts only where its weapon touches (ReeveSim.true_iron).

const PATH: String = "res://data/vale/iron.json"
const STEP: float = 15.0        # degrees between two values; the first is straight behind him, and it goes round to his left
const SPARE: float = 0.0        # metres of air that would still count

var far: Dictionary = {}        # move -> Array of metres from his middle


func _init(from: Dictionary = {}) -> void:
	far = from if not from.is_empty() else JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else {}


## The tick on which the iron comes past the direction `off`, for a move that goes round far enough for that to matter; -1 if it
## was not measured. "<move>_when" in iron.json.
func when(move: String, off: float) -> int:
	var all: Array = far.get(move + "_when", [])
	return -1 if all.is_empty() else int(all[roundi(fposmod(off + 180.0, 360.0) / STEP) % all.size()])


## Metres from his middle the iron gets to someone `off` degrees round (to his left above 0) who is `half` degrees wide to each
## side. A move that was never measured has no say: INF.
func reach(move: String, off: float, half: float) -> float:
	if not far.has(move):
		return INF
	var all: Array = far[move]
	var best := 0.0
	var a := off - half
	while a <= off + half + 0.01:
		var at := fposmod(a + 180.0, 360.0) / STEP
		var i := int(at)
		best = maxf(best, lerpf(all[i % all.size()], all[(i + 1) % all.size()], at - i))
		a += maxf(1.0, half / 4.0)
	return best + SPARE


## How his hand and the points of the iron go from tick `t` of a move to `on` of a tick later, as he sees it (x to his left, z ahead);
## empty where it was not measured. "<move>_path" in iron.json: the first tick, then six numbers for each.
func goes(move: String, t: int, on: float) -> Array:
	var all: Array = far.get(move + "_path", [])
	var i := t - int(all[0]) + 1 if not all.is_empty() else 0
	if i < 1 or i + 1 >= all.size():
		return []
	var way := range(6).map(func(k: int) -> float: return (all[i + 1][k] - all[i][k]) * on)
	return [Vector3(way[0], way[1], way[2]), Vector3(way[3], way[4], way[5])]
