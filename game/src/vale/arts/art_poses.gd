class_name ArtPoses
extends RefCounted
## How every art moves the body, as drawn extremes. Each blow is six things in this order: he settles and winds up, the weight
## goes to one leg, the hips go first and the iron last, it lands (`hard` where it stops dead), it drags him on, he gathers
## himself. What follows from another art starts in the pose that one was left in (AFTER), never from the guard.
## The man, see HeroReeve: hr where his right hand is, `way` where the points go, `slip` how far the pole has run out, + is his left.
## The wolf, see WolfReeve: `aim` where the points go, `out` how far the pole has run out, `both` its other hand on the pole.

static var WOLF: Dictionary = ON_IT.merged(WolfPoses.WOLF).merged(CursePoses.WOLF).merged(UltimatePoses.WOLF).merged(SinPoses.WOLF).merged(SecondPoses.WOLF)
static var HEAVES: Dictionary = PANTS.merged(WolfPoses.HEAVES).merged(UltimatePoses.HEAVES).merged(SinPoses.HEAVES).merged(SecondPoses.HEAVES)
static var MAN: Dictionary = SIX.merged(HunterPoses.MAN).merged(CursePoses.MAN).merged(UltimatePoses.MAN).merged(SinPoses.MAN).merged(SecondPoses.MAN)
static var WALKS: Dictionary = STEPS.merged(HunterPoses.WALKS).merged(WolfPoses.WALKS).merged(CursePoses.WALKS).merged(UltimatePoses.WALKS).merged(SinPoses.WALKS).merged(SecondPoses.WALKS)
static var AFTER: Dictionary = FROM.merged(HunterPoses.AFTER).merged(WolfPoses.AFTER)
static var STROKES: Dictionary = CUTS.merged(HunterPoses.STROKES).merged(WolfPoses.STROKES).merged(CursePoses.STROKES).merged(UltimatePoses.STROKES).merged(SinPoses.STROKES).merged(SecondPoses.STROKES)

const SIX: Dictionary = {
	# He sits back on his right leg and turns away from them; the pole runs out behind him. The left foot goes, the hips go after
	# it, and the iron last: flat, at the height of the ribs, all the way round until his back foot is only on its toes.
	&"headsmans_reap": [
		{"t": 9, "hip": Vector3(-0.12, 1.09, -0.06), "hipr": Vector3(6, -28, 0), "chestr": Vector3(6, -28, -4), "headr": Vector3(-4, 50, 0), "hr": Vector3(-0.49, 1.26, -0.05), "way": Vector3(-0.62, 0.10, -0.78), "slip": 0.43, "gap": 0.75, "flat": Vector3(0.1, 1, 0.1), "yr": -34.0},
		{"t": 17, "hip": Vector3(-0.10, 1.03, -0.04), "hipr": Vector3(10, -40, 0), "chestr": Vector3(9, -38, -6), "headr": Vector3(-4, 72, 0), "hr": Vector3(-0.4, 1.12, -0.27), "way": Vector3(-0.53, 0.06, -0.85), "slip": 0.92, "gap": 0.37, "yr": -40.0, "yl": 12.0, "rr": 0.0, "hl": Vector3(0.05, 1.1, 0.37)},
		{"t": 20, "hip": Vector3(-0.02, 1.00, 0.12), "hipr": Vector3(11, -8, 0), "chestr": Vector3(11, -38, -3), "headr": Vector3(-6, 42, 0), "hr": Vector3(-0.5, 1.16, 0.02), "way": Vector3(-0.92, -0.05, -0.38), "slip": 0.8, "gap": 0.36},
		{"t": 25, "hip": Vector3(0.06, 0.97, 0.22), "hipr": Vector3(12, 26, 0), "chestr": Vector3(15, 8, 2), "headr": Vector3(-10, -30, 0), "hr": Vector3(-0.06, 1.13, 0.8), "way": Vector3(-0.02, -0.02, 1.0), "rr": 24.0, "gap": 0.46, "slip": 0.83},
		{"t": 28, "hipr": Vector3(12, 40, 0), "chestr": Vector3(15, 30, 5), "headr": Vector3(-10, -62, 0), "hr": Vector3(0.38, 1.13, 0.68), "way": Vector3(0.90, 0.0, 0.42), "gap": 0.69},
		{"t": 31, "hip": Vector3(0.12, 0.98, 0.27), "hipr": Vector3(11, 47, 0), "chestr": Vector3(14, 42, 6), "headr": Vector3(-8, -78, 0), "hr": Vector3(0.50, 1.16, 0.42), "way": Vector3(0.96, 0.05, -0.28), "rr": 42.0, "yr": -4.0},
		{"t": 38, "hip": Vector3(0.14, 1.00, 0.28), "hipr": Vector3(9, 50, 0), "chestr": Vector3(12, 50, 6), "headr": Vector3(-6, -84, 0), "hr": Vector3(0.50, 1.24, 0.26), "way": Vector3(0.60, 0.20, -0.77), "slip": 0.80, "gap": 0.38, "rr": 48.0},
		{"t": 44, "hip": Vector3(0.12, 1.02, 0.22), "hipr": Vector3(8, 44, 0), "chestr": Vector3(12, 42, 5), "headr": Vector3(-6, -72, 0), "hr": Vector3(0.44, 1.23, 0.34), "way": Vector3(0.74, 0.26, -0.62), "slip": 0.83, "gap": 0.35, "rr": 20.0},
		{"t": 50, "hip": Vector3(0.06, 1.08, 0.12), "hr": Vector3(0.21, 1.28, 0.66), "way": Vector3(0.66, 0.47, 0.59), "slip": 0.57, "gap": 0.23, "hl": Vector3(0.19, 1.17, 0.36)},
		{"t": 56, "slip": 0.24, "gap": 0.29, "way": Vector3(-0.52, 0.74, 0.43), "hr": Vector3(-0.14, 1.45, 0.51), "hl": Vector3(0.21, 1.17, 0.35)},
		{"t": 62, "all": true, "er": Vector3(-0.89, -0.9, 0.02), "way": Vector3(-0.77, 0.6, 0.24)}],
	# It has dragged him round; he goes low under it and brings it back the way it came, the right foot through, and up.
	&"headsmans_return": [
		{"t": 6, "hip": Vector3(0.12, 0.94, 0.08), "hipr": Vector3(15, 46, 0), "chestr": Vector3(16, 44, 6), "headr": Vector3(-14, -78, 0), "hr": Vector3(0.47, 1, 0.15), "way": Vector3(0.46, -0.16, -0.87), "slip": 0.80, "gap": 0.49, "rr": 30.0},
		{"t": 11, "hip": Vector3(0.06, 0.96, 0.12), "hipr": Vector3(13, 16, 0), "chestr": Vector3(15, 40, 4), "headr": Vector3(-12, -46, 0), "hr": Vector3(0.50, 1.06, 0.38), "way": Vector3(0.96, -0.08, 0.10), "rr": 0.0},
		{"t": 15, "hip": Vector3(-0.02, 1.00, 0.24), "hipr": Vector3(9, -14, 0), "chestr": Vector3(11, -4, 0), "headr": Vector3(-8, 16, 0), "hr": Vector3(-0.08, 1.24, 0.80), "way": Vector3(0.0, 0.03, 1.0), "rl": 24.0, "slip": 0.81},
		{"t": 18, "hipr": Vector3(7, -34, 0), "chestr": Vector3(8, -28, -4), "headr": Vector3(-4, 56, 0), "hr": Vector3(-0.52, 1.36, 0.48), "way": Vector3(-0.92, 0.14, 0.34)},
		{"t": 22, "hip": Vector3(-0.10, 1.04, 0.28), "hipr": Vector3(5, -42, 0), "chestr": Vector3(6, -42, -6), "headr": Vector3(0, 74, 0), "hr": Vector3(-0.60, 1.44, 0.16), "way": Vector3(-0.90, 0.26, -0.40), "rl": 44.0, "slip": 0.80, "gap": 0.49},
		{"t": 31, "hip": Vector3(-0.12, 1.06, 0.24), "chestr": Vector3(5, -44, -6), "hr": Vector3(-0.56, 1.50, 0.06), "way": Vector3(-0.58, 0.42, -0.70), "slip": 0.82, "gap": 0.38, "er": Vector3(-1.17, -0.93, -0.37), "hl": Vector3(0.21, 1.14, 0.42)},
		{"t": 44, "slip": 0.30, "gap": 0.76, "rl": 0.0},
		{"t": 56, "all": true}],
	# They can no longer stand. He carries it up on one side, waits as long as a breath, and goes down on his knee with it.
	&"headsmans_sentence": [
		{"t": 12, "hip": Vector3(-0.06, 1.18, 0.02), "hipr": Vector3(3, -26, 0), "chestr": Vector3(-3, -26, -8), "headr": Vector3(2, 48, 0), "hr": Vector3(-0.42, 1.84, 0.02), "way": Vector3(-0.44, 0.82, -0.36), "slip": 0.80, "gap": 0.38, "er": Vector3(-0.9, 0.1, 0.3), "el": Vector3(0.6, 0.0, 0.7), "flat": Vector3(0.6, 1, 0.1)},
		{"t": 25, "hip": Vector3(-0.08, 1.20, 0.0), "hipr": Vector3(2, -34, 0), "chestr": Vector3(-5, -32, -12), "headr": Vector3(4, 62, 0), "hr": Vector3(-0.44, 1.90, -0.06), "way": Vector3(-0.42, 0.66, -0.62), "slip": 0.80, "gap": 0.38},
		{"t": 30, "hip": Vector3(-0.02, 1.06, 0.10), "hipr": Vector3(12, -10, 0), "chestr": Vector3(4, -24, -8), "headr": Vector3(-6, 32, 0), "hr": Vector3(-0.46, 1.74, 0.34), "way": Vector3(-0.86, 0.38, 0.34), "slip": 0.8},
		{"t": 34, "hip": Vector3(0.02, 0.80, 0.24), "hipr": Vector3(22, 16, 0), "chestr": Vector3(24, 10, 4), "headr": Vector3(-26, -22, 0), "hr": Vector3(-0.04, 1.02, 0.98), "way": Vector3(0.0, -0.20, 0.98), "er": Vector3(-0.9, -0.4, -0.2), "el": Vector3(0.9, -0.5, -0.2), "rr": 50.0, "hl": Vector3(0.23, 1.06, 0.38)},
		{"t": 37, "hard": true, "hip": Vector3(0.05, 0.64, 0.24), "hipr": Vector3(24, 30, 0), "chestr": Vector3(28, 32, 10), "headr": Vector3(-22, -54, 0), "hr": Vector3(0.38, 0.72, 0.84), "way": Vector3(0.9, -0.23, 0.36), "slip": 0.8, "gap": 0.38, "rr": 62.0, "hl": Vector3(0.23, 1.06, 0.38)},
		{"t": 50, "hip": Vector3(0.05, 0.62, 0.23), "chestr": Vector3(31, 34, 10), "hr": Vector3(0.40, 0.70, 0.80), "way": Vector3(0.93, -0.24, 0.24), "slip": 0.80, "gap": 0.38, "rr": 62.0},
		{"t": 62, "hip": Vector3(0.0, 0.98, 0.10), "chestr": Vector3(16, 14, 2), "hr": Vector3(0.10, 1.06, 0.62), "way": Vector3(0.40, 0.30, 0.86), "slip": 0.40, "gap": 0.76, "rr": 10.0, "hl": Vector3(0.24, 1.11, 0.34)},
		{"t": 66, "way": Vector3(-0.02, 0.46, 0.7)},
		{"t": 68, "gap": 0.67, "hr": Vector3(-0.11, 1.22, 0.41), "slip": 0.29, "way": Vector3(-0.12, 0.5, 0.59)},
		{"t": 72, "gap": 0.76, "hr": Vector3(-0.15, 1.35, 0.34), "slip": 0.08, "way": Vector3(-0.43, 0.66, 0.32), "er": Vector3(-1.04, -1.12, 0.09)},
		{"t": 76, "all": true}],
	# Side on, so that there is little of him to hit. The right hand is only a ring for the pole to run through; the left one, at
	# the end of it, has the whole of him behind it. He leaves the ground, and the points arrive with his front foot.
	&"guard_piercer": [
		{"t": 4, "gap": 0.8, "hr": Vector3(-0.25, 1.37, 0.33), "slip": 0.07, "way": Vector3(-0.36, 0.34, 0.56)},
		{"t": 8, "hip": Vector3(0.05, 0.96, -0.20), "hipr": Vector3(8, 52, 0), "chestr": Vector3(8, 22, 0), "headr": Vector3(-8, -68, 0), "hr": Vector3(-0.1, 1.19, 0.4), "way": Vector3(0.0, 0.01, 1.0), "slip": 0.08, "gap": 0.9, "flat": Vector3(1, 0, 0), "el": Vector3(0.5, 0.2, -0.9), "yl": 58.0, "yr": 10.0, "hl": Vector3(0.32, 1.13, 0.36)},
		{"t": 13, "hip": Vector3(0.02, 1.00, 0.02), "hipr": Vector3(15, 48, 0), "chestr": Vector3(10, 24, 0), "headr": Vector3(-14, -68, 0), "hr": Vector3(-0.11, 1.21, 0.57), "way": Vector3(0.0, 0.0, 1.0), "slip": 0.14, "gap": 0.9, "rl": 40.0},
		{"t": 17, "hard": true, "hip": Vector3(-0.02, 0.88, 0.32), "hipr": Vector3(20, 33, -2), "chestr": Vector3(16, 0, 0), "headr": Vector3(-24, -28, 0), "hr": Vector3(-0.1, 1.14, 1.19), "way": Vector3(0.01, -0.02, 1.0), "slip": 0.63, "gap": 0.39, "yr": 8.0, "er": Vector3(-0.3, -1.33, -0.04)},
		{"t": 23, "hip": Vector3(-0.02, 0.84, 0.37), "chestr": Vector3(18, -3, 0), "hr": Vector3(-0.10, 1.12, 1.21), "way": Vector3(0.01, -0.02, 1.0), "slip": 0.62, "gap": 0.36, "rl": 40.0, "hl": Vector3(0.22, 1.19, 0.34)},
		{"t": 31, "hip": Vector3(0.0, 0.99, 0.10), "hipr": Vector3(10, 34, 0), "chestr": Vector3(10, 16, 0), "headr": Vector3(-10, -46, 0), "hr": Vector3(0.06, 1.32, 0.62), "way": Vector3(-0.92, 0.3, 0.25), "slip": 0.34, "gap": 0.67, "el": Vector3(1.0, -0.1, -0.5), "yl": 40.0, "hl": Vector3(0.24, 1.21, 0.35)},
		{"t": 36, "gap": 0.83, "hr": Vector3(-0.27, 1.33, 0.39), "slip": 0.08, "way": Vector3(-0.58, 0.49, 0.65)},
		{"t": 40, "gap": 0.89, "hr": Vector3(-0.34, 1.45, 0.34), "slip": 0.01, "way": Vector3(-0.73, 0.53, 0.44), "er": Vector3(-0.82, -0.94, 0.04)},
		{"t": 44, "all": true, "hl": Vector3(0.28, 1.11, 0.34), "slip": 0.08}],
	# Straight up and straight down, square to them, the feet under him. He is as tall as he can be, and he waits there; then
	# there is nothing of him left above the pole.
	&"iron_verdict": [
		{"t": 4, "slip": 0.28, "way": Vector3(-0.38, 0.86, -0.17)},
		{"t": 8, "hip": Vector3(0, 1.06, 0.0), "hipr": Vector3(8, 0, 0), "chestr": Vector3(12, 0, 0), "headr": Vector3(-8, 0, 0), "hr": Vector3(-0.12, 1.30, 0.44), "way": Vector3(-0.22, 0.92, 0.32), "slip": 0.52, "gap": 0.44, "flat": Vector3(1, 0, 0), "er": Vector3(-0.8, -0.5, 0.0), "el": Vector3(0.8, -0.5, 0.0), "hl": Vector3(0.3, 1.14, 0.22)},
		{"t": 19, "hip": Vector3(0, 1.24, 0.03), "hipr": Vector3(1, 0, 0), "chestr": Vector3(-3, 0, 0), "headr": Vector3(6, 0, 0), "hr": Vector3(-0.10, 2.04, 0.16), "way": Vector3(-0.03, 0.88, -0.47), "slip": 0.72, "gap": 0.38, "er": Vector3(-0.8, 0.2, 0.7), "el": Vector3(0.8, 0.2, 0.7), "rl": 22.0, "rr": 22.0, "hl": Vector3(0.4, 1.15, 0.2)},
		{"t": 28, "hip": Vector3(0, 1.22, 0.03), "chestr": Vector3(-5, 0, 0), "headr": Vector3(8, 0, 0), "hr": Vector3(-0.1, 2.04, 0.08), "way": Vector3(-0.02, 0.42, -0.91), "slip": 0.73, "gap": 0.38, "rl": 22.0, "rr": 26.0},
		{"t": 32, "hip": Vector3(0, 1.10, 0.20), "hipr": Vector3(14, 0, 0), "chestr": Vector3(4, 0, 0), "headr": Vector3(-26, 0, 0), "hr": Vector3(-0.09, 1.94, 0.53), "way": Vector3(0.03, 0.92, 0.39), "rl": 0.0, "hl": Vector3(0.45, 1.13, 0.3), "el": Vector3(0.71, -0.39, 0.39), "gap": 0.41, "slip": 0.77},
		{"t": 35, "hard": true, "hip": Vector3(0, 0.80, 0.22), "hipr": Vector3(28, 0, 0), "chestr": Vector3(28, 0, 0), "headr": Vector3(-58, 0, 0), "hr": Vector3(-0.08, 0.86, 1.16), "way": Vector3(0, -0.44, 0.90), "slip": 0.72, "gap": 0.38, "er": Vector3(-0.9, -0.2, 0.0), "el": Vector3(0.9, -0.2, 0.0), "rr": 40.0},
		{"t": 41, "hip": Vector3(0, 0.68, 0.18), "hipr": Vector3(30, 0, 0), "chestr": Vector3(33, 0, 0), "headr": Vector3(-48, 0, 0), "hr": Vector3(-0.08, 0.74, 1.1), "way": Vector3(0, -0.36, 0.93), "rr": 48.0, "gap": 0.38, "slip": 0.72},
		{"t": 52, "hip": Vector3(0, 0.70, 0.18), "chestr": Vector3(30, 0, 0), "headr": Vector3(-44, 0, 0), "hr": Vector3(-0.08, 0.76, 1.08), "way": Vector3(0, -0.36, 0.93), "slip": 0.72, "gap": 0.38, "rr": 46.0},
		# Out of it: he goes over the front foot, still low, and draws the other one under him; only when that stands do the legs lift him.
		{"t": 58, "hip": Vector3(0.05, 0.72, 0.25), "hipr": Vector3(27, 4, 0), "chestr": Vector3(27, 0, 0), "headr": Vector3(-38, 0, 0), "hr": Vector3(-0.09, 0.80, 1.05), "way": Vector3(-0.01, -0.28, 0.96), "slip": 0.68, "gap": 0.40, "rr": 30.0},
		{"t": 65, "hip": Vector3(0.02, 0.80, 0.17), "hipr": Vector3(24, 2, 0), "chestr": Vector3(23, 0, 0), "headr": Vector3(-30, 0, 0), "hr": Vector3(-0.11, 0.94, 0.88), "way": Vector3(-0.05, -0.02, 1.0), "slip": 0.56, "gap": 0.46, "rr": 0.0},
		{"t": 74, "hip": Vector3(0, 1.02, 0.08), "hipr": Vector3(13, -2, 0), "chestr": Vector3(13, 0, 0), "headr": Vector3(-14, 0, 0), "slip": 0.19, "gap": 0.71, "hr": Vector3(-0.26, 1.34, 0.56), "way": Vector3(-0.34, 0.52, 0.78)},
		{"t": 78, "gap": 0.62, "hl": Vector3(0.37, 1.13, 0.28), "hr": Vector3(-0.44, 1.4, 0.23), "slip": 0.22, "way": Vector3(-0.3, 0.8, 0.5)},
		{"t": 83, "hr": Vector3(-0.43, 1.63, 0.23), "way": Vector3(-0.66, 0.67, 0.18)},
		{"t": 84, "all": true}]}

## Where the feet go, and when: [foot, tick it lifts, tick it lands, where in his own space on that tick, how high it goes].
## The wolf also stands on its hands: [hand, tick it goes down, tick it is down, where, until when].
## Between steps a foot stays where it is in the world and he goes over it, so a stride needs a step for each foot.
const STEPS: Dictionary = {
	&"headsmans_reap": [["fr", 2, 8, Vector3(-0.30, 0, 0.02), 0.05], ["fl", 9, 18, Vector3(0.24, 0, 0.37), 0.10], ["fr", 42, 52, Vector3(-0.36, 0, 0.04), 0.07], ["fl", 52, 60, Vector3(0.38, 0, 0.16), 0.05]],
	&"headsmans_return": [["fr", 4, 13, Vector3(-0.20, 0, 0.50), 0.10], ["fl", 34, 44, Vector3(0.36, 0, 0.12), 0.07]],
	&"headsmans_sentence": [["fl", 4, 12, Vector3(0.22, 0, 0.10), 0.06], ["fr", 15, 22, Vector3(-0.26, 0, 0.0), 0.05], ["fl", 25, 33, Vector3(0.22, 0, 0.46), 0.14], ["fr", 56, 66, Vector3(-0.38, 0, 0.04), 0.08]],
	&"guard_piercer": [["fl", 1, 7, Vector3(0.16, 0, -0.34), 0.05], ["fr", 7, 16, Vector3(-0.10, 0, 0.56), 0.16], ["fl", 10, 19, Vector3(0.16, 0, -0.42), 0.10], ["fr", 25, 34, Vector3(-0.36, 0, 0.10), 0.07], ["fl", 34, 42, Vector3(0.36, 0, 0.12), 0.05]],
	&"iron_verdict": [["fr", 2, 9, Vector3(-0.24, 0, 0.16), 0.05], ["fl", 7, 14, Vector3(0.24, 0, 0.04), 0.05], ["fl", 24, 33, Vector3(0.24, 0, 0.42), 0.16], ["fr", 55, 64, Vector3(-0.34, 0, 0.0), 0.04]],
	&"abyssal_fury": [["fl", 1, 7, Vector3(0.42, 0, 0.32), 0.08], ["fr", 3, 9, Vector3(-0.44, 0, -0.34), 0.06], ["hl", 5, 9, Vector3(0.26, 0.16, 0.66), 14], ["fr", 13, 19, Vector3(-0.32, 0, 0.42), 0.16], ["fl", 15, 21, Vector3(0.42, 0, -0.16), 0.12], ["hl", 22, 26, Vector3(0.62, 0.16, 0.52), 38], ["fr", 40, 49, Vector3(-0.40, 0, 0.0), 0.06]],
	&"abyssal_rise": [["hl", 1, 4, Vector3(0.52, 0.16, 0.46), 7], ["fr", 6, 12, Vector3(-0.34, 0, 0.30), 0.14], ["fl", 7, 14, Vector3(0.38, 0, -0.10), 0.12], ["fr", 30, 38, Vector3(-0.40, 0, 0.0), 0.06]],
	&"abyssal_fall": [["fl", 5, 14, Vector3(0.42, 0, 0.36), 0.42], ["fr", 6, 14, Vector3(-0.44, 0, -0.10), 0.46], ["hl", 11, 14, Vector3(0.44, 0.16, 0.92), 33], ["fl", 36, 44, Vector3(0.40, 0, 0.06), 0.08], ["fr", 44, 52, Vector3(-0.40, 0, 0.0), 0.06]],
	&"beast_crouch": [["fr", 1, 6, Vector3(-0.30, 0, -0.46), 0.05], ["hr", 11, 15, Vector3(-0.22, 0.15, 0.44), 16], ["fl", 4, 9, Vector3(0.30, 0, -0.34), 0.05], ["hl", 4, 9, Vector3(0.22, 0.15, 0.48), 15], ["fr", 15, 22, Vector3(-0.28, 0, -0.30), 0.14], ["fl", 16, 23, Vector3(0.28, 0, -0.24), 0.14]],
	&"beast_strike": [["fl", 1, 16, Vector3(0.36, 0, 0.18), 0.30], ["fr", 2, 18, Vector3(-0.38, 0, 0.0), 0.34], ["hr", 13, 17, Vector3(-0.26, 0.15, 1.04), 28], ["hl", 13, 18, Vector3(0.44, 0.15, 0.96), 33], ["fr", 32, 40, Vector3(-0.40, 0, 0.0), 0.06], ["fl", 38, 46, Vector3(0.40, 0, 0.02), 0.05]],
	&"beast_halt": [["fl", 1, 6, Vector3(0.34, 0, 0.08), 0.10], ["fr", 2, 9, Vector3(-0.36, 0, -0.40), 0.12], ["hl", 14, 18, Vector3(0.44, 0.15, 0.50), 25], ["fr", 24, 32, Vector3(-0.40, 0, 0.0), 0.06]],
	&"earthbreaker": [["fl", 2, 8, Vector3(0.46, 0, 0.18), 0.07], ["fr", 6, 12, Vector3(-0.48, 0, -0.06), 0.07], ["fl", 44, 50, Vector3(0.48, 0, 0.44), 0.26], ["fr", 44, 50, Vector3(-0.50, 0, 0.14), 0.24], ["fr", 72, 80, Vector3(-0.42, 0, -0.10), 0.08], ["fl", 82, 91, Vector3(0.40, 0, 0.04), 0.07]]}
## From when to when the wolf stands and gets its breath back after a blow.
const PANTS: Dictionary = {&"abyssal_fury": Vector2(28, 52), &"abyssal_rise": Vector2(20, 46), &"abyssal_fall": Vector2(20, 60), &"beast_strike": Vector2(20, 48), &"beast_halt": Vector2(16, 36), &"earthbreaker": Vector2(56, 96)}

const ON_IT: Dictionary = {
	# Down on three limbs, all of it wound away from them, the iron lying on the stones behind it. Then it throws itself, and the
	# iron only comes along; it would go over, if there were no hand to catch it.
	&"abyssal_fury": [
		{"t": 3, "aim": Vector3(-0.34, -0.41, 0.26), "el": Vector3(0.25, -0.08, -1.3), "er": Vector3(-0.1, 0.05, -1.13), "hr": Vector3(-0.84, 0.89, 0.08), "out": 0.51},
		{"t": 8.0, "hip": Vector3(-0.10, 0.72, -0.24), "hipr": Vector3(36, -30, -6), "chestr": Vector3(38, -48, -14), "neckr": Vector3(96, 52, 0), "look": Vector3(22, 30, 0), "jaw": 5.0, "hr": Vector3(-0.88, 0.69, -0.47), "aim": Vector3(-0.28, -0.24, -0.93), "out": 0.62, "hl": Vector3(0.22, 0.40, 0.64), "el": Vector3(0.32, -0.07, -1.35)},
		{"t": 13.5, "hip": Vector3(-0.14, 0.66, -0.30), "hipr": Vector3(38, -38, -8), "chestr": Vector3(42, -58, -16), "neckr": Vector3(100, 62, 0), "jaw": 12.0, "hr": Vector3(-0.74, 0.58, -0.56), "aim": Vector3(-0.18, -0.22, -0.96)},
		{"t": 16.0, "hip": Vector3(-0.02, 0.88, 0.04), "hipr": Vector3(26, -8, 0), "chestr": Vector3(32, -44, -8), "hr": Vector3(-0.98, 0.84, 0.10), "aim": Vector3(-1.0, -0.10, 0.02), "jaw": 40.0},
		{"t": 18.5, "hip": Vector3(0.10, 0.94, 0.30), "hipr": Vector3(24, 32, 4), "chestr": Vector3(28, 36, 10), "neckr": Vector3(78, -36, 0), "look": Vector3(20, -12, 0), "hr": Vector3(-0.08, 0.94, 1.10), "aim": Vector3(0.06, -0.02, 1.0), "hl": Vector3(0.88, 1.04, -0.36), "rl": 30.0},
		{"t": 21.0, "hr": Vector3(0.56, 0.84, 0.88), "aim": Vector3(0.98, -0.12, 0.18), "chestr": Vector3(32, 60, 14)},
		{"t": 27.0, "hip": Vector3(0.22, 0.70, 0.22), "hipr": Vector3(36, 46, 12), "chestr": Vector3(46, 60, 18), "neckr": Vector3(98, -62, 0), "look": Vector3(26, -30, 10), "hr": Vector3(0.62, 0.62, 0.30), "aim": Vector3(0.50, -0.34, -0.80), "out": 0.62, "hl": Vector3(0.74, 0.40, 0.10), "jaw": 16.0, "rl": 0.0},
		{"t": 31, "aim": Vector3(0.52, -0.46, -0.72), "el": Vector3(0.9, 0.02, -1.22), "hl": Vector3(0.72, 0.44, 0.18), "hr": Vector3(0.85, 0.59, 0.28), "out": 0.37},
		{"t": 36.0, "hip": Vector3(0.16, 0.76, 0.14), "chestr": Vector3(42, 48, 12), "jaw": 24.0, "aim": Vector3(0.82, -0.09, -0.57), "el": Vector3(0.9, 0.02, -1.22), "hl": Vector3(0.67, 0.52, 0.28), "hr": Vector3(0.08, 0.77, 0.88), "out": 0.82},
		{"t": 42, "aim": Vector3(0.92, 0.3, 0.25), "hr": Vector3(-0.17, 0.95, 0.89), "out": 0.54},
		{"t": 46, "aim": Vector3(-0.29, -0.47, 0.57), "hl": Vector3(0.71, 0.6, 0.38), "hr": Vector3(-0.42, 0.75, 0.32), "out": 0.48},
		{"t": 52.0, "all": true}],
	# From where that one ended, over its left side: it lets go of the ground with everything at once, and the iron rips upwards.
	&"abyssal_rise": [
		{"t": 5.0, "hip": Vector3(0.14, 0.56, 0.02), "hipr": Vector3(48, 40, 8), "chestr": Vector3(48, 52, 14), "neckr": Vector3(108, -48, 0), "look": Vector3(16, -22, 0), "jaw": 4.0, "hr": Vector3(0.67, 0.58, 0.41), "aim": Vector3(0.34, -0.07, -0.94), "out": 0.73, "er": Vector3(-0.1, 1.0, -0.8), "hl": Vector3(0.5, 0.4, 0.45)},
		{"t": 9.0, "hip": Vector3(0.06, 0.84, 0.18), "hipr": Vector3(28, 12, 2), "chestr": Vector3(34, 44, 8), "hr": Vector3(0.34, 0.74, 0.65), "aim": Vector3(0.70, -0.30, 0.62), "jaw": 34.0, "rr": 30.0, "out": 0.64, "el": Vector3(1.44, -0.15, -1.21), "hl": Vector3(0.71, 0.53, 0.04)},
		{"t": 11.0, "hip": Vector3(0.0, 1.06, 0.26), "hipr": Vector3(12, -8, 0), "chestr": Vector3(18, 4, 0), "neckr": Vector3(66, 0, 0), "look": Vector3(10, 0, 0), "hr": Vector3(-0.06, 1.12, 1.02), "aim": Vector3(0.02, 0.10, 1.0), "hl": Vector3(0.78, 0.72, -0.24), "out": 0.61},
		{"t": 14.0, "hip": Vector3(-0.06, 1.17, 0.18), "hipr": Vector3(2, -22, -4), "chestr": Vector3(2, -30, -10), "neckr": Vector3(44, 34, 0), "look": Vector3(4, 14, 0), "jaw": 52.0, "hr": Vector3(-0.46, 1.90, 0.52), "aim": Vector3(-0.26, 0.92, 0.28), "hl": Vector3(0.92, 0.94, -0.10), "rr": 20.0, "rl": 30.0},
		{"t": 19.0, "hip": Vector3(-0.08, 1.13, 0.14), "chestr": Vector3(0, -38, -12), "neckr": Vector3(42, 42, 0), "hr": Vector3(-0.62, 1.90, 0.08), "aim": Vector3(-0.24, 0.62, -0.74), "out": 0.62, "jaw": 38.0, "rr": 0.0, "rl": 14.0},
		{"t": 27.0, "chestr": Vector3(10, -34, -8), "hip": Vector3(-0.06, 1.02, 0.08), "hr": Vector3(-0.68, 1.76, 0.02)},
		{"t": 34, "aim": Vector3(-0.31, -0.17, 0.16), "hr": Vector3(-1.03, 1.28, 0.32), "out": 0.23, "hl": Vector3(0.71, 0.83, 0.24)},
		{"t": 37, "aim": Vector3(-0.55, -0.2, 0.8), "hr": Vector3(-0.9, 0.85, 0.22), "out": 0.32},
		{"t": 46.0, "all": true}],
	# It is up there already, so it jumps. The points go down first and it lands on top of them, on the other hand, on whoever it is.
	&"abyssal_fall": [
		{"t": 5.0, "hip": Vector3(0, 0.90, 0.02), "hipr": Vector3(16, -14, 0), "chestr": Vector3(12, -24, -4), "neckr": Vector3(56, 26, 0), "look": Vector3(10, 10, 0), "jaw": 30.0, "hr": Vector3(-0.60, 1.62, 0.02), "aim": Vector3(-0.10, 0.50, -0.86), "out": 0.62, "hl": Vector3(0.80, 0.80, 0.10)},
		{"t": 7.8, "aim": Vector3(-0.08, 0.98, 0.16)},
		{"t": 10.0, "hip": Vector3(0, 1.42, 0.10), "hipr": Vector3(18, -12, 0), "chestr": Vector3(2, -26, -4), "neckr": Vector3(56, 24, 0), "look": Vector3(28, 6, 0), "jaw": 54.0, "hr": Vector3(-0.44, 2.36, 0.16), "aim": Vector3(-0.06, -0.06, 1.0), "out": 0.50, "hl": Vector3(0.74, 1.94, 0.46)},
		{"t": 14.0, "hard": true, "hip": Vector3(0, 0.62, 0.26), "hipr": Vector3(48, 8, 0), "chestr": Vector3(34, 14, 4), "neckr": Vector3(90, -14, 0), "look": Vector3(44, -4, 0), "jaw": 14.0, "hr": Vector3(-0.16, 1.02, 1.12), "aim": Vector3(0.0, -0.66, 0.75), "out": 0.50, "hl": Vector3(0.40, 0.40, 0.90)},
		{"t": 19.0, "hip": Vector3(0, 0.50, 0.22), "hipr": Vector3(52, 8, 0), "chestr": Vector3(38, 14, 4), "hr": Vector3(-0.16, 0.96, 1.10)},
		{"t": 30.0, "hip": Vector3(0, 0.56, 0.18), "chestr": Vector3(32, 12, 4), "hr": Vector3(-0.16, 0.98, 1.08), "aim": Vector3(0.0, -0.66, 0.75), "out": 0.50, "jaw": 28.0, "er": Vector3(-1.01, 0.52, -1.26)},
		{"t": 37.0, "hip": Vector3(-0.08, 0.80, 0.04), "hipr": Vector3(28, -20, -4), "chestr": Vector3(30, -34, -10), "neckr": Vector3(84, 38, 0), "look": Vector3(16, 18, 14), "hr": Vector3(-0.71, 0.92, 0.41), "aim": Vector3(-0.72, -0.18, 0.67), "jaw": 40.0, "out": 0.51},
		{"t": 60.0, "all": true}],
	# Down on its hands, lower and further back than it needs to be, and still for a moment. Then the hind legs go off.
	# On the way its right hand lays the iron across its back, over the shoulder; it is let go when it lies there.
	&"beast_crouch": [
		{"t": 4.0, "hr": Vector3(-0.64, 1.14, 0.38), "aim": Vector3(-0.15, 0.20, 0.97), "out": 0.28, "er": Vector3(-1.0, 0.2, -0.5)},
		{"t": 7.0, "hip": Vector3(0, 0.70, -0.42), "hipr": Vector3(66, 0, 0), "chestr": Vector3(16, 0, 0), "neckr": Vector3(76, 0, 0), "look": Vector3(2, 0, 0), "jaw": 4.0, "hl": Vector3(0.22, 0.24, 0.52), "hr": Vector3(-0.33, 1.27, 0.16), "aim": Vector3(0.34, 0.42, 0.84), "out": 0.21, "er": Vector3(-1.0, 0.5, 0.0)},
		{"t": 9.5, "hr": Vector3(-0.37, 1.05, 0.51), "aim": Vector3(-0.17, 0.96, 0.2), "out": 0.0, "hip": Vector3(0, 0.65, -0.45), "chestr": Vector3(17, 1, -1), "er": Vector3(-0.57, 0.35, 0.02), "hl": Vector3(0.23, 0.29, 0.58)},
		{"t": 13.0, "hip": Vector3(-0.02, 0.61, -0.51), "hipr": Vector3(66, -1, 1), "chestr": Vector3(20, 3, 1), "neckr": Vector3(74, 0, 0), "jaw": 18.0, "aim": Vector3(-0.1, 0.98, 0.2), "el": Vector3(-0.47, 0.8, -1.76), "hr": Vector3(-0.58, 0.36, 0.66), "out": 0.38, "er": Vector3(-1.02, 0.06, -0.13), "hl": Vector3(0.41, 0.28, 0.79)},
		{"t": 15.0, "hr": Vector3(-0.44, 0.18, 0.65), "er": Vector3(-0.45, 0.05, -1.0), "out": 0.11, "aim": Vector3(0.07, 0.99, 0.09), "hip": Vector3(-0.01, 0.7, -0.39), "hipr": Vector3(69, 0, 1), "hl": Vector3(0.37, 0.31, 1)},
		{"t": 18.0, "hip": Vector3(0, 0.88, -0.10), "hipr": Vector3(74, 0, 0), "chestr": Vector3(0, 0, 0), "neckr": Vector3(66, 0, 0), "jaw": 30.0, "hl": Vector3(0.21, 0.4, 0.95), "hr": Vector3(-0.22, 0.32, 0.94), "rl": 34.0, "rr": 34.0, "el": Vector3(-0.25, 0.54, -1.54), "out": 0.33},
		{"t": 34.0, "all": true}],
	# It does not stop and strike: it leaves the ground, and what hits them is all of it, the right shoulder first, both hands open.
	# It comes down on those hands with them under it, and has to brake.
	&"beast_strike": [
		{"t": 3.0, "hip": Vector3(0, 0.78, -0.22), "hipr": Vector3(66, -6, 0), "chestr": Vector3(14, -8, 0), "neckr": Vector3(74, 6, 0), "look": Vector3(6, 4, 0), "jaw": 16.0, "hr": Vector3(-0.34, 0.6, 0.53), "hl": Vector3(0.30, 0.52, 0.62), "out": 0.44},
		{"t": 7.0, "hip": Vector3(0, 1.16, 0.06), "hipr": Vector3(54, -14, -4), "chestr": Vector3(-4, -26, -8), "neckr": Vector3(56, 26, 0), "look": Vector3(8, 12, 0), "jaw": 54.0, "hr": Vector3(-0.74, 1.66, 0.42), "hl": Vector3(0.62, 1.44, 0.80), "rl": 50.0, "rr": 50.0, "aim": Vector3(-0.15, -0.54, 0.83), "el": Vector3(1.48, -0.22, -1.39)},
		{"t": 10.0, "hard": true, "hip": Vector3(0.02, 1.02, 0.34), "hipr": Vector3(48, 14, 2), "chestr": Vector3(18, 22, 6), "neckr": Vector3(74, -20, 0), "look": Vector3(18, -8, 0), "jaw": 40.0, "hr": Vector3(-0.12, 1.14, 1.34), "hl": Vector3(0.40, 1.10, 1.14)},
		{"t": 14.0, "hip": Vector3(0.04, 0.84, 0.30), "hipr": Vector3(58, 16, 4), "chestr": Vector3(28, 20, 6), "hr": Vector3(-0.10, 0.50, 1.24), "hl": Vector3(0.44, 0.40, 1.06), "jaw": 8.0},
		{"t": 20.0, "hip": Vector3(0.04, 0.60, -0.12), "hipr": Vector3(52, 10, 6), "chestr": Vector3(30, 8, 4), "neckr": Vector3(80, -10, 0), "look": Vector3(2, -6, 0), "jaw": 22.0, "hr": Vector3(-0.30, 0.30, 0.86), "hl": Vector3(0.40, 0.30, 0.78), "rl": -6.0, "rr": -6.0},
		{"t": 29.0, "hip": Vector3(0.0, 0.66, -0.18), "hipr": Vector3(46, -6, -4), "chestr": Vector3(36, -10, -4), "neckr": Vector3(84, 12, 0), "look": Vector3(8, 10, -14), "rl": 0.0, "rr": 0.0, "aim": Vector3(0.50, 0.33, 0.80), "out": 0.05, "er": Vector3(-1.0, 0.3, -0.2)},
		{"t": 36.0, "hr": Vector3(-0.56, 0.95, 0.62), "aim": Vector3(0.31, 0.9, 0.32), "out": 0.07, "er": Vector3(-1.0, 0.5, 0.0)},
		{"t": 41.0, "hr": Vector3(-0.62, 1.30, 0.44), "aim": Vector3(-0.10, 0.25, 0.96), "out": 0.28, "er": Vector3(-1.0, 0.2, -0.5)},
		{"t": 48.0, "all": true}],
	# Stone. Both hands on it, the arms take what they can, and it throws itself off again.
	&"beast_halt": [
		{"t": 4.0, "hard": true, "hip": Vector3(0, 0.92, 0.10), "hipr": Vector3(26, 0, 0), "chestr": Vector3(8, 0, 0), "neckr": Vector3(56, 0, 0), "look": Vector3(12, 0, 0), "jaw": 10.0, "hr": Vector3(-0.36, 1.46, 0.98), "hl": Vector3(0.34, 1.30, 1.00)},
		{"t": 9.0, "hip": Vector3(0, 0.82, 0.20), "hipr": Vector3(28, 6, 4), "chestr": Vector3(18, 8, 4), "neckr": Vector3(64, 20, 0), "look": Vector3(10, 24, 10), "hr": Vector3(-0.36, 1.42, 0.98), "hl": Vector3(0.34, 1.26, 1.00), "jaw": 30.0},
		{"t": 17.0, "hip": Vector3(-0.04, 0.74, -0.26), "hipr": Vector3(38, -10, -4), "chestr": Vector3(38, -16, -6), "neckr": Vector3(84, 20, 0), "look": Vector3(10, 10, -16), "hr": Vector3(-0.58, 0.66, 0.43), "hl": Vector3(0.50, 0.40, 0.40), "jaw": 36.0, "aim": Vector3(-0.03, 0.45, 0.89), "out": 0.0, "er": Vector3(-0.51, -0.48, -0.17), "el": Vector3(0.14, 0.05, -1.2)},
		{"t": 24.0, "hr": Vector3(-0.73, 1.2, 0.44), "aim": Vector3(0.1, 0.27, 0.96), "out": 0.56, "er": Vector3(-1.01, -0.39, 0.01), "el": Vector3(-0.16, -0.67, -1.23), "hl": Vector3(0.55, 0.52, 0.39)},
		{"t": 29.0, "hr": Vector3(-0.58, 1.29, 0.34), "aim": Vector3(-0.19, 0.18, 0.97), "out": 0.28, "er": Vector3(-0.51, -0.58, -0.47), "el": Vector3(-0.21, 0.58, -1.88), "hl": Vector3(0.6, 0.66, 0.35)},
		{"t": 36.0, "all": true}],
	# It takes hold low down with both hands. The iron comes up slowly, for it is heavy, and the legs do the lifting. For a moment
	# neither foot is on the ground. Then everything goes through the iron into the stone, and it stays folded over it.
	&"earthbreaker": [
		{"t": 4, "aim": Vector3(-0.3, -0.44, 0.84), "hl": Vector3(0.35, 0.81, 0.4), "hr": Vector3(-0.73, 0.72, 0.78), "out": 0.39},
		{"t": 12.0, "hip": Vector3(0, 0.60, -0.10), "hipr": Vector3(40, -6, 0), "chestr": Vector3(48, -8, 0), "neckr": Vector3(102, 10, 0), "look": Vector3(22, 0, 0), "jaw": 6.0, "hr": Vector3(-0.4, 0.56, 1.26), "aim": Vector3(-0.10, -0.24, 0.96), "out": 0.50, "both": 1.0, "el": Vector3(0.74, 0.13, -0.94)},
		{"t": 16, "aim": Vector3(0, 0.1, 1), "el": Vector3(0.99, -0.2, -0.82), "hr": Vector3(-0.2, 0.66, 1.17), "out": 0.34},
		{"t": 22.0, "hip": Vector3(0, 0.68, -0.18), "hipr": Vector3(34, -6, 0), "chestr": Vector3(38, -8, 0), "hr": Vector3(-0.2, 0.95, 1.08), "aim": Vector3(-0.06, 0.34, 0.94), "el": Vector3(0.61, -0.09, -0.76), "out": 0.44},
		{"t": 32.0, "hip": Vector3(0, 0.86, -0.12), "hipr": Vector3(18, -4, 0), "chestr": Vector3(12, -6, 0), "neckr": Vector3(62, 6, 0), "look": Vector3(12, 0, 0), "jaw": 18.0, "hr": Vector3(-0.2, 1.7, 0.57), "aim": Vector3(0.0, 0.96, 0.24), "out": 0.53},
		{"t": 36, "aim": Vector3(0, 0.82, -0.34), "hr": Vector3(-0.19, 1.9, 0.41), "out": 0.62},
		{"t": 40.0, "hip": Vector3(0, 1.12, -0.02), "hipr": Vector3(2, -2, 0), "chestr": Vector3(-8, -4, 0), "neckr": Vector3(34, 4, 0), "look": Vector3(4, 0, 0), "jaw": 52.0, "hr": Vector3(-0.18, 2.10, 0.26), "aim": Vector3(0, 0.60, -0.80), "out": 0.60, "rl": 24.0, "rr": 24.0},
		{"t": 43.0, "hip": Vector3(0, 1.06, 0.0), "chestr": Vector3(-11, -4, 0), "hr": Vector3(-0.19, 2.07, 0.17), "aim": Vector3(0, 0.48, -0.88), "both": 1.0, "hl": Vector3(0.45, 1.2, 0.4), "rl": 0.0, "rr": 0.0},
		{"t": 46.4, "hip": Vector3(0, 1.36, 0.16), "hipr": Vector3(16, 0, 0), "chestr": Vector3(6, 0, 0), "neckr": Vector3(56, 0, 0), "look": Vector3(24, 0, 0), "hr": Vector3(-0.16, 2.20, 0.74), "aim": Vector3(0, 0.80, 0.60), "both": 0.0, "hl": Vector3(0.50, 1.95, 0.86), "rl": 40.0, "rr": 40.0},
		{"t": 50.0, "hard": true, "hip": Vector3(0, 0.66, 0.24), "hipr": Vector3(40, -3, -4), "chestr": Vector3(36, 2, 0), "neckr": Vector3(90, 0, 0), "look": Vector3(40, 0, 0), "jaw": 12.0, "hr": Vector3(-0.12, 0.72, 1.20), "aim": Vector3(0, -0.34, 0.94), "out": 0.68, "rl": 0.0, "rr": 0.0, "hl": Vector3(0.46, 0.12, 1.10), "el": Vector3(0.9, 0.3, -0.5)},
		{"t": 54.0, "hip": Vector3(0, 0.46, 0.14), "hipr": Vector3(50, 2, 0), "chestr": Vector3(44, 2, 0), "neckr": Vector3(104, 0, 0), "look": Vector3(56, 0, 0), "hr": Vector3(-0.12, 0.61, 1.17), "out": 0.71, "hl": Vector3(0.48, 0.10, 1.04), "el": Vector3(0.9, 0.3, -0.5)},
		{"t": 60.0, "hip": Vector3(0, 0.54, 0.16), "chestr": Vector3(38, 2, 0), "hr": Vector3(-0.12, 0.66, 1.14)},
		{"t": 70.0, "hip": Vector3(0, 0.52, 0.14), "chestr": Vector3(40, 2, 0), "neckr": Vector3(108, 4, 0), "look": Vector3(60, 0, 6), "jaw": 30.0, "hr": Vector3(-0.14, 0.66, 1.18), "aim": Vector3(0, -0.34, 0.94)},
		{"t": 74, "aim": Vector3(-0.22, -0.46, 0.86), "hr": Vector3(-0.36, 0.69, 1.06), "out": 0.58},
		{"t": 79.0, "hl": Vector3(0.50, 0.14, 0.92), "hr": Vector3(-0.65, 0.71, 0.68), "aim": Vector3(-0.52, -0.20, 0.83), "hip": Vector3(-0.06, 0.80, -0.04), "hipr": Vector3(28, -14, -4), "chestr": Vector3(38, -22, -8), "neckr": Vector3(90, 26, 0), "look": Vector3(20, 14, 12), "out": 0.56},
		{"t": 96.0, "all": true}]}

## Which one it takes up from, and at which tick of that one it is as a rule left.
const FROM: Dictionary = {&"headsmans_return": [&"headsmans_reap", 40], &"headsmans_sentence": [&"headsmans_return", 30], &"abyssal_rise": [&"abyssal_fury", 28], &"abyssal_fall": [&"abyssal_rise", 20]}
## From when to when the iron draws a stroke in the air.
const CUTS: Dictionary = {&"headsmans_reap": Vector2i(21, 32), &"headsmans_return": Vector2i(12, 23), &"headsmans_sentence": Vector2i(30, 39), &"guard_piercer": Vector2i(15, 18), &"iron_verdict": Vector2i(31, 40),
	&"abyssal_fury": Vector2i(15, 24), &"abyssal_rise": Vector2i(8, 17), &"abyssal_fall": Vector2i(10, 16), &"earthbreaker": Vector2i(46, 52)}


## The steps of the ordinary blows, whose poses are HeroReeve's and WolfReeve's: the same rule for the feet as in the arts.
const TREADS: Dictionary = {
	"cut_down": [["fl", 1, 8, Vector3(0.24, 0, 0.66), 0.07], ["fr", 8, 15, Vector3(-0.30, 0, -0.22), 0.05], ["fl", 23, 30, Vector3(0.36, 0, 0.14), 0.05]],
	"cut_back": [["fr", 2, 10, Vector3(-0.30, 0, 0.58), 0.10], ["fl", 10, 17, Vector3(0.26, 0, -0.14), 0.05], ["fr", 23, 30, Vector3(-0.36, 0, 0.02), 0.05]],
	"cut_fall": [["fr", 0, 4, Vector3(-0.28, 0, 0.12), 0.05], ["fl", 4, 10, Vector3(0.26, 0, 0.70), 0.14], ["fr", 13, 20, Vector3(-0.32, 0, -0.22), 0.05], ["fl", 24, 31, Vector3(0.36, 0, 0.14), 0.05]],
	# He steps to where he will turn, turns on that foot, and the other comes round with him.
	"verdict": [["fr", 2, 10, Vector3(-0.38, 0, -0.10), 0.05], ["fl", 20, 28, Vector3(-0.05, 0, 0.38), 0.07], ["fr", 27, 40, Vector3(-0.60, 0, 0.10), 0.16], ["fl", 42, 49, Vector3(0.34, 0, 0.30), 0.05], ["fr", 56, 64, Vector3(-0.30, 0, -0.04), 0.05]],
	"reave_a": [["fl", 0, 4, Vector3(0.36, 0, 0.40), 0.05], ["fr", 4, 11, Vector3(-0.34, 0, 0.62), 0.12], ["fl", 13, 19, Vector3(0.36, 0, -0.10), 0.06], ["fr", 21, 27, Vector3(-0.42, 0, 0.06), 0.05]],
	"reave_b": [["fl", 2, 10, Vector3(0.36, 0, 0.62), 0.12], ["fr", 12, 18, Vector3(-0.36, 0, -0.20), 0.06], ["fl", 21, 27, Vector3(0.40, 0, 0.12), 0.05]],
	"hew": [["fl", 1, 7, Vector3(0.42, 0, 0.22), 0.05], ["fr", 6, 12, Vector3(-0.46, 0, -0.34), 0.05], ["fl", 22, 30, Vector3(0.42, 0, 0.56), 0.18], ["fr", 31, 39, Vector3(-0.44, 0, -0.26), 0.06], ["fl", 51, 59, Vector3(0.40, 0, 0.12), 0.05]],
	"reave_c": [["fr", 0, 4, Vector3(-0.38, 0, 0.16), 0.05], ["fl", 4, 10, Vector3(0.38, 0, 0.64), 0.18], ["fr", 11, 17, Vector3(-0.38, 0, -0.26), 0.06], ["fl", 20, 27, Vector3(0.40, 0, 0.12), 0.05]]}


## Where the iron has to go round to come out of one blow into the next: poses between the two, on the ticks of the second.
const BETWEEN: Dictionary = {
	# From his left over his head to his right: the pole never stops, he only gets under it.
	"headsmans_reap": {"cut_down": OVER, "cut_fall": ALONG},
	"cut_down": {"cut_fall": AGAIN}}
## Off the ground and round on his right, clear of the stones.
const ALONG: Array = [
	{"t": 10, "hr": Vector3(-0.44, 1.12, 0.40), "way": Vector3(-0.86, -0.12, 0.30), "slip": 0.55}]
## Out of the ground and back over his right shoulder, for the first blow again.
const AGAIN: Array = [
	{"t": 4.6, "hip": Vector3(-0.05, 1.12, -0.04), "hipr": Vector3(4, -30, 0), "chestr": Vector3(2, -28, -6), "headr": Vector3(2, 50, 0), "hr": Vector3(-0.54, 1.44, 0.06), "way": Vector3(-0.78, 0.36, -0.42), "slip": 0.30, "flat": Vector3(0.2, 1, 0.3)}]
const OVER: Array = [
	{"t": 8, "hip": Vector3(0.02, 1.10, 0.10), "hipr": Vector3(6, 24, 0), "chestr": Vector3(2, 26, 4), "headr": Vector3(0, -44, 0), "hr": Vector3(0.10, 1.80, 0.24), "way": Vector3(0.72, 0.24, -0.62), "slip": 0.62, "flat": Vector3(0.1, 1, 0.1)},
	{"t": 12, "hip": Vector3(-0.06, 1.12, 0.02), "hipr": Vector3(5, -14, 0), "chestr": Vector3(0, -16, -4), "headr": Vector3(2, 30, 0), "hr": Vector3(-0.34, 1.82, 0.02), "way": Vector3(-0.42, 0.30, -0.84), "slip": 0.66}]


static func between(was: String, move: String, t: float) -> Array:
	var all: Dictionary = BETWEEN.get(move, {})
	return (all.get(was, []) as Array).filter(func(k: Dictionary) -> bool: return float(k["t"]) > t + 2.0)


## Gives a body every art that is made for it. Call it once, after the body is in the tree.
static func teach(rig: HeroRig) -> void:
	if rig is HeroReeve:
		var man := rig as HeroReeve
		GuardPoses.teach(man)   # first: some of these begin where a parry ends
		for id: StringName in MAN:
			rig.moves[String(id)] = ArtPose.new(man._flow(MAN[id]), _left(rig, id), WALKS.get(id, []))
			if STROKES.has(id):
				HeroReeve.STROKES[String(id)] = Vector2(STROKES[id])
	elif rig is WolfReeve:
		rig.rest.merge({"both": 0.0, "yl": 0.0, "yr": 0.0, "er": Vector3(-0.45, 0.05, -1.0), "el": Vector3(0.45, 0.05, -1.0)})
		WolfReeve.CARRIES.merge({"beast_crouch": Vector3(8, 11, -1), "beast_strike": Vector3(35, 38, 1), "beast_halt": Vector3(23, 26, 1)})
		WolfReeve.CARRIES.merge(WolfPoses.CARRIES)
		WolfReeve.CARRIES.merge(CursePoses.CARRIES)
		WolfReeve.CARRIES.merge(UltimatePoses.CARRIES)
		WolfReeve.CARRIES.merge(SinPoses.CARRIES)
		WolfReeve.CARRIES.merge(SecondPoses.CARRIES)
		WolfReeve.STROKES.merge(SecondPoses.CLAWS)
		WolfReeve.SPINS.assign(["wheel"] + SecondPoses.SPINS)
		WolfReeve.STROKES.merge(WolfPoses.CLAWS)
		for id: StringName in WOLF:
			rig.moves[String(id)] = ArtPose.new(Keyed.new(rig.rest, WOLF[id]), _left(rig, id), WALKS.get(id, []))
			(rig.moves[String(id)] as ArtPose).heaves = HEAVES.get(id, Vector2.ZERO)
			(rig.moves[String(id)] as ArtPose).shakes = SecondPoses.SHAKES.get(id, Vector4.ZERO)
			if STROKES.has(id):
				WolfReeve.FORKED[String(id)] = STROKES[id]
	for move: String in TREADS:
		if rig.moves.has(move):
			rig.moves[move] = ArtPose.new(rig.moves[move], {}, TREADS[move])


static func _left(rig: HeroRig, id: StringName) -> Dictionary:
	return (rig.moves[String(AFTER[id][0])] as ArtPose).at(float(AFTER[id][1])) if AFTER.has(id) else {}
