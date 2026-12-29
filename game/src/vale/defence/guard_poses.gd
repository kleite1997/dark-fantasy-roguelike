class_name GuardPoses
extends RefCounted
## How the man defends himself, as drawn extremes (see ArtPoses for what the channels are). Behind the shaft it lies across him,
## and he behind it. A block is taken with knees and elbows; a parry goes to meet the blow, a step in, and beats it out past his
## left shoulder with the shaft upright; the points then fall from there into whoever struck, and after a block it is the other end that goes out.

## Holding it up. Laid over whatever his legs are doing.
const HOLD: Dictionary = {"hip": Vector3(0.0, 1.10, 0.02), "hipr": Vector3(8, -8, 0), "chestr": Vector3(12, -8, -2), "headr": Vector3(-6, 14, 0), "hr": Vector3(-0.42, 1.63, 0.50),
	"way": Vector3(-0.90, 0.42, 0.10), "flat": Vector3(0.12, 0.0, 1.0), "slip": 0.0, "gap": 0.76, "gl": 1.0, "er": Vector3(-0.9, -0.8, -0.1), "el": Vector3(0.9, -0.7, -0.2)}

const KEYS: Dictionary = {
	&"guard_block": [
		{"t": 2.5, "hard": true, "hip": Vector3(0.0, 0.99, -0.10), "hipr": Vector3(10, -12, 0), "chestr": Vector3(20, -12, -4), "headr": Vector3(-10, 22, 0), "hr": Vector3(-0.44, 1.44, 0.32), "way": Vector3(-0.92, 0.34, 0.20)},
		{"t": 7, "hip": Vector3(0.0, 0.96, -0.10), "chestr": Vector3(23, -13, -4), "hr": Vector3(-0.44, 1.40, 0.32), "way": Vector3(-0.92, 0.34, 0.20)},
		{"t": 17, "hip": Vector3(0.0, 1.07, 0.0), "hipr": Vector3(8, -8, 0), "chestr": Vector3(13, -8, -2), "headr": Vector3(-6, 14, 0), "hr": Vector3(-0.42, 1.60, 0.50), "way": Vector3(-0.90, 0.42, 0.10)},
		{"t": 28, "hip": Vector3(0.0, 1.10, 0.02), "hr": Vector3(-0.42, 1.63, 0.50)}],
	&"guard_parry": [
		{"t": 1, "hip": Vector3(-0.03, 1.09, 0.02), "hipr": Vector3(8, -16, 0), "chestr": Vector3(12, -20, -3), "headr": Vector3(-6, 32, 0), "hr": Vector3(-0.32, 1.50, 0.56), "way": Vector3(-0.62, 0.74, 0.26)},
		{"t": 4.5, "hard": true, "hip": Vector3(0.05, 1.08, 0.20), "hipr": Vector3(10, 16, 0), "chestr": Vector3(12, 22, 4), "headr": Vector3(-8, -34, 0), "hr": Vector3(-0.05, 1.59, 0.80), "way": Vector3(0.18, 0.87, 0.46), "gap": 0.60, "er": Vector3(-0.84, -0.32, -0.28)},
		{"t": 9, "hip": Vector3(0.06, 1.07, 0.21), "hipr": Vector3(10, 20, 0), "chestr": Vector3(12, 28, 5), "headr": Vector3(-8, -44, 0), "hr": Vector3(0.04, 1.5, 0.68), "way": Vector3(0.3, 0.85, 0.43), "gap": 0.62, "el": Vector3(1.53, -0.11, -0.26), "slip": 0.04},
		{"t": 11, "hr": Vector3(0.07, 1.31, 0.7), "way": Vector3(0.44, 0.83, 0.26)},
		{"t": 17, "hip": Vector3(0.02, 1.12, 0.08), "hipr": Vector3(6, 6, 0), "chestr": Vector3(8, 8, 0), "headr": Vector3(-4, -10, 0), "hr": Vector3(-0.18, 1.56, 0.50), "way": Vector3(-0.28, 0.90, 0.32), "hl": Vector3(0.33, 1.11, 0.3), "slip": 0.0, "gl": 1.0},
		{"t": 22, "gap": 0.76, "gl": 0.0, "hl": Vector3(0.38, 1.18, 0.38), "hr": Vector3(-0.39, 1.5, 0.36), "slip": 0.0, "way": Vector3(-0.46, 0.87, 0.18)},
		{"t": 25, "hr": Vector3(-0.44, 1.53, 0.44), "way": Vector3(-0.51, 0.85, -0.03)},
		{"t": 28, "all": true}],
	# Both arms are beaten off it. Two steps back, and he only stays up because the pole is still in one hand to hang on.
	&"guard_reel": [
		{"t": 3, "hard": true, "hip": Vector3(-0.02, 1.02, -0.14), "hipr": Vector3(6, 16, 0), "chestr": Vector3(8, 20, -10), "headr": Vector3(-6, -24, 8), "gl": 0.0, "cl": 0.0, "hl": Vector3(0.66, 1.40, 0.12), "hr": Vector3(-0.81, 1.41, 0.13), "way": Vector3(-0.48, -0.15, 0.82), "gap": 0.66},
		{"t": 11, "hip": Vector3(-0.06, 0.94, -0.16), "hipr": Vector3(14, 8, 0), "chestr": Vector3(28, 14, -8), "headr": Vector3(6, -20, 0), "hl": Vector3(0.52, 0.98, 0.40), "hr": Vector3(-0.6, 1.04, 0.2), "way": Vector3(-0.60, 0.30, 0.62), "gap": 0.66},
		{"t": 13, "hr": Vector3(-0.57, 1.05, 0.24), "way": Vector3(-0.5, 0.63, 0.4)},
		{"t": 21, "hard": true, "hip": Vector3(-0.04, 0.80, -0.08), "hipr": Vector3(20, 0, 0), "chestr": Vector3(36, 4, -4), "headr": Vector3(4, -8, 0), "gl": 0.0, "cl": 0.5, "hl": Vector3(0.3, 0.81, 0.41), "hr": Vector3(-0.32, 1.22, 0.46), "way": Vector3(-0.08, 0.98, 0.10), "gap": 0.71},
		{"t": 34, "hip": Vector3(-0.04, 0.82, -0.08), "chestr": Vector3(32, 2, -3), "headr": Vector3(-24, -4, 0), "gl": 0.0, "hl": Vector3(0.26, 0.82, 0.42), "hr": Vector3(-0.32, 1.24, 0.46), "way": Vector3(-0.08, 0.98, 0.10)},
		{"t": 46, "hip": Vector3(-0.02, 1.0, 0.0), "chestr": Vector3(18, 0, 0), "headr": Vector3(-14, 6, 0), "gl": 0.6, "hr": Vector3(-0.34, 1.34, 0.39), "way": Vector3(-0.40, 0.88, 0.16), "gap": 0.72, "slip": 0.04},
		{"t": 55, "gap": 0.76, "hr": Vector3(-0.4, 1.48, 0.37), "slip": 0.0, "way": Vector3(-0.57, 0.82, 0.03)},
		{"t": 64, "all": true}],
	# From where the parry left it: the points fall over his shoulder and go in high, the right foot with them. He stays tall.
	&"riposte": [
		{"t": 5, "gl": 1.0, "hip": Vector3(0.04, 1.15, 0.02), "hipr": Vector3(4, 25.47, 0), "chestr": Vector3(4, 16.9, -2), "headr": Vector3(-4, -48, 0), "hr": Vector3(-0.1, 1.58, 0.59), "way": Vector3(0.06, 0.29, 0.97), "slip": 0, "gap": 0.48, "er": Vector3(-1.21, -0.2, -0.78), "el": Vector3(-0.16, -0.17, 1.28), "flat": Vector3(1, 0, 0)},
		{"t": 8, "hip": Vector3(0.0, 1.12, 0.12), "hipr": Vector3(9, 10.78, -3), "chestr": Vector3(6, 15.97, -2), "headr": Vector3(-10, -48, 0), "hr": Vector3(0.03, 1.58, 0.78), "way": Vector3(0.07, -0.24, 1), "slip": 0.02, "gap": 0.56, "er": Vector3(-0.96, -0.32, -0.63), "el": Vector3(0.74, -0.12, 1.02)},
		{"t": 11, "hard": true, "hip": Vector3(-0.02, 1.03, 0.28), "hipr": Vector3(11, 21, 0), "chestr": Vector3(6, 28, -2), "headr": Vector3(-14, -46, 0), "hr": Vector3(0.12, 1.49, 1.13), "way": Vector3(-0.04, -0.18, 0.98), "slip": 0.44, "gap": 0.39, "er": Vector3(-1.61, -0.3, -1.95), "el": Vector3(0.91, -0.37, 0.23)},
		{"t": 18, "hip": Vector3(-0.02, 0.99, 0.31), "chestr": Vector3(8, 29, -2), "hr": Vector3(0.09, 1.39, 1.15), "way": Vector3(-0.04, -0.2, 0.98), "slip": 0.44, "gap": 0.47, "rl": 34.0},
		{"t": 22, "gap": 0.48, "hr": Vector3(0.02, 1.4, 1.16), "slip": 0.43, "way": Vector3(-0.09, -0.06, 0.97)},
		{"t": 27, "hip": Vector3(0.0, 1.06, 0.14), "hipr": Vector3(8, 14, 0), "chestr": Vector3(6, 18, 0), "headr": Vector3(-10, -30, 0), "hr": Vector3(-0.1, 1.41, 0.78), "way": Vector3(-0.22, 0.24, 0.95), "slip": 0.18, "gap": 0.48, "rl": 0.0},
		{"t": 36, "hip": Vector3(-0.01, 1.14, 0.05), "hr": Vector3(-0.32, 1.46, 0.58), "way": Vector3(-0.56, 0.60, 0.40), "slip": 0.05, "gap": 0.70, "gl": 1.0, "er": Vector3(-0.9, -0.6, -0.2), "el": Vector3(0.9, -0.3, -0.3)},
		{"t": 44, "all": true, "hl": Vector3(0.22, 1.11, 0.32), "hr": Vector3(-0.45, 1.58, 0.33), "slip": 0.0}],
	# Out of a block: the left hand goes out and the right one back. The butt, in the ribs, and all his weight on his left foot.
	&"shove": [
		{"t": 5, "hip": Vector3(-0.03, 1.02, -0.06), "hipr": Vector3(10, 10, 0), "chestr": Vector3(14, 12, 0), "headr": Vector3(-10, -20, 0), "hr": Vector3(-0.50, 1.42, 0.18), "way": Vector3(-0.90, 0.36, -0.24)},
		{"t": 10, "hard": true, "hip": Vector3(0.06, 1.02, 0.28), "hipr": Vector3(14, -24, 0), "chestr": Vector3(14, -30, 0), "headr": Vector3(-14, 48, 0), "hr": Vector3(-0.36, 1.40, 0.12), "way": Vector3(-0.42, 0.14, -0.90), "el": Vector3(0.9, -0.3, -0.3), "rr": 26.0},
		{"t": 15, "hip": Vector3(0.07, 1.0, 0.32), "chestr": Vector3(15, -33, 0), "hr": Vector3(-0.35, 1.38, 0.16), "way": Vector3(-0.42, 0.14, -0.90), "rr": 34.0, "slip": 0.0},
		{"t": 24, "hip": Vector3(0.02, 1.08, 0.10), "hipr": Vector3(8, -8, 0), "chestr": Vector3(10, -8, 0), "headr": Vector3(-6, 14, 0), "hr": Vector3(-0.42, 1.48, 0.30), "way": Vector3(-0.84, 0.52, -0.08), "rr": 0.0},
		{"t": 36, "all": true}]}
const WALKS: Dictionary = {
	&"guard_block": [["fr", 1, 7, Vector3(-0.42, 0, -0.26), 0.04], ["fl", 7, 14, Vector3(0.36, 0, 0.18), 0.04]],
	&"guard_parry": [["fl", 0, 5, Vector3(0.26, 0, 0.50), 0.05], ["fr", 15, 23, Vector3(-0.38, 0, 0.0), 0.05]],
	&"guard_reel": [["fr", 1, 8, Vector3(-0.34, 0, -0.40), 0.07], ["fl", 7, 15, Vector3(0.32, 0, -0.10), 0.07], ["fr", 14, 22, Vector3(-0.28, 0, -0.34), 0.05], ["fl", 44, 53, Vector3(0.38, 0, 0.14), 0.05], ["fr", 53, 61, Vector3(-0.40, 0, 0.0), 0.05]],
	&"riposte": [["fr", 2, 11, Vector3(-0.18, 0, 0.56), 0.12], ["fl", 11, 19, Vector3(0.24, 0, -0.34), 0.05], ["fr", 27, 37, Vector3(-0.40, 0, 0.02), 0.07]],
	&"shove": [["fl", 2, 10, Vector3(0.20, 0, 0.52), 0.07], ["fr", 11, 20, Vector3(-0.36, 0, -0.12), 0.06], ["fl", 24, 32, Vector3(0.40, 0, 0.16), 0.04]]}
## What each begins in: a tick of another, or the shaft held up.
const AFTER: Dictionary = {&"riposte": [&"guard_parry", 9], &"shove": [&"guard_block", 7]}
const STROKES: Dictionary = {&"guard_parry": Vector2(1, 6), &"riposte": Vector2(8, 12), &"shove": Vector2(6, 11)}
## What he is doing (Guard) -> how it looks.
const SHOWS: Dictionary = {Guard.BLOCK: "guard_block", Guard.PARRY: "guard_parry", Guard.REEL: "guard_reel", Guard.RIPOSTE: "riposte", Guard.SHOVE: "shove"}


static func teach(man: HeroReeve) -> void:
	for id: StringName in KEYS:
		var from: Dictionary = (man.moves[String(AFTER[id][0])] as ArtPose).at(float(AFTER[id][1])) if AFTER.has(id) else man.drawn.merged(HOLD, true)
		man.moves[String(id)] = ArtPose.new(man._flow(KEYS[id]), from, WALKS[id])
		if STROKES.has(id):
			HeroReeve.STROKES[String(id)] = STROKES[id]
