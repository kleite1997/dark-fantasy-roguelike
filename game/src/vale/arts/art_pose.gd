class_name ArtPose
extends Keyed
## The body of one art: drawn extremes, as in Keyed, with three things added. It may take up where another one was left; the
## pole is drawn in when there is no room for it; and the wolf's free hand can be laid on the pole.

const LOWER: float = 0.46           # metres down the pole from the wolf's right hand to its left

var short: float = 0.0              # metres of the pole there is no room for


## `from`: the pose it begins in, else the one it rests in.
func _init(moved: Keyed, from: Dictionary = {}) -> void:
	_tracks = moved._tracks
	last = moved.last
	for channel: String in from:
		if _tracks.has(channel) and _tracks[channel][0][0] <= 0.0:
			_tracks[channel][0] = [0.0, from[channel], false]


func at(t: float) -> Dictionary:
	var p := super(t)
	var out := "slip" if p.has("slip") else "out" if p.has("out") else ""
	if short > 0.0 and out != "":
		var gives := minf(short, maxf(0.0, p[out]))   # first it runs back through his hands, then the hands come back
		p[out] -= gives
		p["hr"] += Vector3(0, 0, -minf(0.45, short - gives))
	var both: float = p.get("both", 0.0)
	if both > 0.0:
		p["hl"] = (p["hl"] as Vector3).lerp((p["hr"] as Vector3) - (p["aim"] as Vector3).normalized() * LOWER, both)
	return p
