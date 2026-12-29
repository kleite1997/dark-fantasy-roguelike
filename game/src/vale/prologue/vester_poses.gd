class_name VesterPoses
extends RefCounted
## What Vester does, as drawn extremes (Keyed). His own space: the ground between his feet is 0, he faces +Z, his left is +X.
##   hip, hipr         the pelvis, and how it is turned (degrees: forward, round, to the side)
##   chestr, headr     on top of that
##   fl, fr            his feet
##   butt, shaft       the foot of the spear, and which way it stands
##   grip, hold        how far up it his right hand is, and whether it holds it (1) or is at `hr` (0)
##   two, second       whether his left hand holds it too, and how far up; else it is at `hl`
## He is a hundred and twenty-three years at his post: everything begins in the head, goes through the back, and reaches the knees last.

const REST: Dictionary = {"hip": Vector3(0, 1.37, 0), "hipr": Vector3(2, 0, 0), "chestr": Vector3(5, 0, 0), "headr": Vector3(6, 0, 0), "fl": Vector3(0.29, 0, 0.07), "fr": Vector3(-0.29, 0, -0.06),
	"butt": Vector3(-0.92, 0, 0.36), "shaft": Vector3(0.01, 1, 0.0), "grip": 1.52, "hold": 1.0, "two": 0.0, "second": 2.0, "hl": Vector3(0.78, 1.16, 0.20), "hr": Vector3(-0.78, 1.16, 0.20)}
const LEANT: Vector3 = Vector3(-1.02, 0, -0.10)            # the spear, put against the step beside him
const LEANS: Vector3 = Vector3(0.06, 0.96, -0.27)
const SITS: Dictionary = {"hip": Vector3(0, 0.76, -0.66), "hipr": Vector3(-4, 0, 0), "chestr": Vector3(20, 0, 0), "headr": Vector3(16, 0, 0), "fl": Vector3(0.33, 0, 0.20), "fr": Vector3(-0.31, 0, 0.10),
	"butt": LEANT, "shaft": LEANS, "grip": 1.30, "hold": 0.0, "two": 0.0, "second": 2.0, "hl": Vector3(0.10, 1.12, 0.12), "hr": Vector3(-0.08, 1.30, 0.10)}

const RISE: Array = [
	{"t": 1, "headr": Vector3(16, 0, 0)},
	{"t": 34, "headr": Vector3(-12, 0, 0), "chestr": Vector3(18, 0, 0)},                                                   # he has seen somebody
	{"t": 78, "headr": Vector3(-8, 0, 0), "chestr": Vector3(16, 0, 0), "hr": Vector3(-0.08, 1.28, 0.10)},
	{"t": 104, "hr": Vector3(-0.92, 1.26, -0.38), "chestr": Vector3(14, -16, -5), "headr": Vector3(2, -34, 0), "hold": 0.0, "hl": Vector3(0.34, 1.06, 0.20)},
	{"t": 112, "hold": 1.0, "grip": 1.30, "butt": LEANT, "shaft": LEANS},
	{"t": 138, "butt": Vector3(-0.72, 0, 0.50), "shaft": Vector3(0, 1, -0.04), "chestr": Vector3(26, 0, 0), "headr": Vector3(-14, 0, 0), "hip": Vector3(0, 0.76, -0.64), "fr": Vector3(-0.31, 0, -0.06)},
	{"t": 164, "hip": Vector3(0, 0.79, -0.48), "hipr": Vector3(18, 0, 0), "chestr": Vector3(40, 0, 0), "headr": Vector3(-26, 0, 0), "grip": 1.42},           # rocks forward over his feet
	{"t": 176, "hip": Vector3(0, 0.78, -0.50), "chestr": Vector3(38, 0, 0)},                                                 # not the first time: again
	{"t": 214, "hip": Vector3(-0.05, 1.10, -0.16), "hipr": Vector3(24, 0, -3), "chestr": Vector3(34, 0, 0), "headr": Vector3(-20, 0, 0), "grip": 1.50},
	{"t": 246, "hip": Vector3(-0.03, 1.32, -0.02), "hipr": Vector3(8, 0, -1), "chestr": Vector3(24, 0, 0), "headr": Vector3(-6, 0, 0), "hl": Vector3(0.62, 1.10, 0.34)},
	{"t": 284, "hip": Vector3(0, 1.37, 0), "hipr": Vector3(2, 0, 0), "chestr": Vector3(8, 8, 0), "headr": Vector3(8, 26, 0), "hl": Vector3(0.98, 1.10, 0.10)},
	{"t": 322, "hip": Vector3(0.05, 1.34, -0.02), "chestr": Vector3(12, 18, 8), "headr": Vector3(16, 34, 0), "hl": Vector3(1.24, 1.02, -0.22)},           # leans the broom where it will not fall
	{"t": 350, "hl": Vector3(1.18, 1.08, -0.14), "headr": Vector3(18, 36, 0)},
	{"t": 368, "hl": Vector3(1.14, 1.12, -0.06), "headr": Vector3(18, 36, 4)},                                              # and waits to see if it does
	{"t": 420, "all": true}]
const SALUTE: Array = [
	{"t": 1, "headr": Vector3(6, 0, 0)},
	{"t": 40, "hip": Vector3(0, 1.39, 0), "chestr": Vector3(-3, 0, 0), "headr": Vector3(-2, 0, 0)},                            # he straightens, for the first time in a long while
	{"t": 62, "butt": Vector3(-0.74, 0.22, 0.30), "grip": 1.46, "fl": Vector3(0.24, 0, 0.0), "fr": Vector3(-0.24, 0, 0.0)},
	{"t": 71, "hard": true, "butt": Vector3(-0.74, 0.0, 0.30)},
	{"t": 104, "hl": Vector3(0.36, 1.74, 0.62), "chestr": Vector3(-4, -4, 0)},
	{"t": 122, "hard": true, "hl": Vector3(-0.10, 1.98, 0.42)},                                                              # the fist on the breast
	{"t": 156, "headr": Vector3(20, 0, 0), "chestr": Vector3(3, -4, 0)},
	{"t": 262, "headr": Vector3(22, 0, 0), "hl": Vector3(-0.10, 1.97, 0.42), "butt": Vector3(-0.74, 0.0, 0.30), "grip": 1.46, "chestr": Vector3(3, -4, 0), "hip": Vector3(0, 1.39, 0), "fl": Vector3(0.24, 0, 0.0), "fr": Vector3(-0.24, 0, 0.0)},
	{"t": 330, "all": true}]
const SIT_DOWN: Array = [
	{"t": 1, "headr": Vector3(8, 0, 0)},
	{"t": 30, "headr": Vector3(20, -22, 0), "chestr": Vector3(12, -8, 0)},                                                     # looks where the step is
	{"t": 70, "hip": Vector3(0, 1.18, -0.22), "hipr": Vector3(18, 0, 0), "chestr": Vector3(28, 0, 0), "headr": Vector3(4, 0, 0), "grip": 1.40, "butt": Vector3(-0.82, 0, 0.40)},
	{"t": 112, "hip": Vector3(0, 0.90, -0.56), "hipr": Vector3(12, 0, 0), "chestr": Vector3(32, 0, 0), "grip": 1.24},
	{"t": 124, "hard": true, "hip": Vector3(0, 0.76, -0.66), "hipr": Vector3(-2, 0, 0), "chestr": Vector3(26, 0, 0), "fl": Vector3(0.33, 0, 0.20), "fr": Vector3(-0.31, 0, 0.10)},   # the last of it is a drop
	{"t": 160, "chestr": Vector3(16, 0, 0), "headr": Vector3(10, 0, 0), "butt": LEANT, "shaft": LEANS, "grip": 1.26, "hold": 1.0},
	{"t": 178, "hold": 0.0, "hr": Vector3(-0.92, 1.24, -0.30)},
	{"t": 210, "hr": Vector3(-0.38, 0.92, 0.02), "headr": Vector3(10, 30, 0), "chestr": Vector3(14, 12, 4)},                    # the broom is where somebody might sit
	{"t": 240, "hl": Vector3(1.12, 0.98, -0.26), "chestr": Vector3(16, 24, 12), "headr": Vector3(12, 40, 0)},
	{"t": 296, "hl": Vector3(0.34, 1.20, 0.40), "chestr": Vector3(12, 0, 0), "headr": Vector3(6, 0, 0)},
	{"t": 350, "hl": Vector3(-0.42, 1.14, 0.34), "hr": Vector3(-0.70, 0.98, 0.02), "chestr": Vector3(14, -18, -6), "headr": Vector3(12, -34, 0)},
	{"t": 376, "hl": Vector3(-0.44, 1.10, 0.30)},
	{"t": 440, "all": true, "chestr": Vector3(12, 0, 0), "headr": Vector3(6, 0, 0)}]
const UP: Array = [      # on his feet again, with nothing in his other hand
	{"t": 1, "headr": Vector3(6, 0, 0)},
	{"t": 26, "hr": Vector3(-0.92, 1.26, -0.38), "headr": Vector3(-8, -20, 0), "hold": 0.0},
	{"t": 32, "hold": 1.0, "grip": 1.30, "butt": LEANT, "shaft": LEANS},
	{"t": 52, "butt": Vector3(-0.72, 0, 0.50), "shaft": Vector3(0, 1, -0.04), "hip": Vector3(0, 0.79, -0.48), "hipr": Vector3(18, 0, 0), "chestr": Vector3(38, 0, 0), "headr": Vector3(-24, 0, 0), "grip": 1.42},
	{"t": 84, "hip": Vector3(-0.05, 1.12, -0.14), "hipr": Vector3(20, 0, -3), "chestr": Vector3(30, 0, 0), "grip": 1.50},
	{"t": 124, "all": true}]
const STOOP: Array = [   # down to the ground with his left hand, and up again
	{"t": 1, "headr": Vector3(10, 0, 0)},
	{"t": 40, "hip": Vector3(-0.04, 1.16, -0.18), "hipr": Vector3(24, 0, 0), "chestr": Vector3(30, 8, 0), "headr": Vector3(-6, 0, 0), "grip": 1.30, "hl": Vector3(0.52, 0.80, 0.70)},
	{"t": 66, "hip": Vector3(-0.05, 0.98, -0.24), "hipr": Vector3(34, 0, 0), "chestr": Vector3(38, 12, 0), "headr": Vector3(-8, 0, 0), "grip": 1.16, "hl": Vector3(0.42, 0.22, 0.86)},
	{"t": 92, "hip": Vector3(-0.05, 0.98, -0.24), "hl": Vector3(0.42, 0.21, 0.86), "hipr": Vector3(34, 0, 0), "chestr": Vector3(38, 12, 0), "grip": 1.16},
	{"t": 160, "all": true, "hl": Vector3(0.40, 1.36, 0.52)}]
const REACHES: Array = [   # to something at the height of his breast
	{"t": 36, "hl": Vector3(0.24, 1.40, 0.92), "chestr": Vector3(12, -8, 0), "headr": Vector3(14, 0, 0)},
	{"t": 70, "hl": Vector3(0.24, 1.36, 0.94), "chestr": Vector3(13, -8, 0), "headr": Vector3(16, 0, 0)},
	{"t": 116, "all": true}]
const WRITES: Array = [
	{"t": 30, "headr": Vector3(30, -4, 0), "chestr": Vector3(24, -4, 0), "hr": Vector3(-0.10, 1.08, 0.20), "hl": Vector3(0.24, 1.02, 0.14)},
	{"t": 58, "hr": Vector3(-0.04, 1.05, 0.22)}, {"t": 66, "hr": Vector3(-0.02, 1.07, 0.18)}, {"t": 76, "hr": Vector3(0.02, 1.05, 0.22)}, {"t": 84, "hr": Vector3(0.05, 1.07, 0.18)},
	{"t": 96, "hr": Vector3(0.09, 1.05, 0.22)}, {"t": 106, "hr": Vector3(0.12, 1.07, 0.18)}, {"t": 118, "hr": Vector3(0.15, 1.05, 0.21), "headr": Vector3(32, 6, 0)},
	{"t": 150, "hr": Vector3(-0.02, 1.16, 0.16), "headr": Vector3(28, 0, 0)}, {"t": 176, "headr": Vector3(28, 0, 5)}, {"t": 214, "all": true}]
const SHOVES: Array = [
	{"t": 8, "two": 1.0, "butt": Vector3(-1.10, 0.95, 0.30), "shaft": Vector3(0.96, 0.26, 0.06), "grip": 0.62, "second": 1.72, "hip": Vector3(0, 1.28, -0.10), "chestr": Vector3(2, 0, 0)},
	{"t": 15, "hard": true, "butt": Vector3(-1.10, 1.10, 0.92), "hip": Vector3(0, 1.22, 0.16), "hipr": Vector3(12, 0, 0), "chestr": Vector3(16, 0, 0), "fl": Vector3(0.31, 0, 0.48)},
	{"t": 28, "butt": Vector3(-1.10, 1.08, 0.84), "two": 1.0, "shaft": Vector3(0.96, 0.26, 0.06), "grip": 0.62, "second": 1.72},
	{"t": 56, "all": true}]

## [from what it rests in, its keys]
const MOVES: Dictionary = {"rise": [RISE, true], "salute": [SALUTE, false], "sit_down": [SIT_DOWN, false, SITS], "up": [UP, true], "stoop": [STOOP, false], "reach": [REACHES, false], "write": [WRITES, true, SITS], "shove": [SHOVES, false]}
const LAST: Dictionary = {"rise": 420, "salute": 330, "sit_down": 440, "up": 124, "stoop": 160, "reach": 116, "write": 214, "shove": 56}
## The spear before him: across the way in, or turned to where the blow comes from.
const GUARDS: Dictionary = {"two": 1.0, "butt": Vector3(-0.98, 0.62, 0.62), "shaft": Vector3(0.86, 0.50, 0.04), "grip": 0.55, "second": 1.75, "hip": Vector3(0, 1.27, -0.06), "hipr": Vector3(4, 0, 0), "chestr": Vector3(8, 0, 0), "fl": Vector3(0.36, 0, 0.26), "fr": Vector3(-0.36, 0, -0.22)}

static var _made: Dictionary = {}


static func move(what: String) -> Keyed:
	if not _made.has(what):
		var spec: Array = MOVES[what]
		var keys: Array = (spec[0] as Array).duplicate(true)
		var ends: Dictionary = spec[2] if spec.size() > 2 else REST
		if spec[1]:   # begins sitting
			keys.push_front({"t": 0}.merged(SITS))
		if ends != REST:
			for k: Dictionary in keys:
				if k.has("all"):
					k.merge(ends)
		_made[what] = Keyed.new(REST, keys)
	return _made[what]


static func at(what: String, t: float) -> Dictionary:
	if MOVES.has(what):
		return move(what).at(t)
	return (SITS if what == "sit" else REST).duplicate()
