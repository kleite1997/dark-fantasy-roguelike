class_name WolfPoses
extends RefCounted
## The wolf's later arts, as drawn extremes. The channels are explained in ArtPoses, which teaches these with its own. Nothing here
## is quiet: the body throws itself, and the hand, the jaws or the iron are only what arrives first.

const WOLF: Dictionary = {
	# No wind-up to speak of: the iron is left hanging behind it, and the empty hand goes in over the arm that has missed.
	&"predators_rend": [
		{"t": 6.0, "hip": Vector3(0.04, 0.88, -0.04), "hipr": Vector3(22, 24, 4), "chestr": Vector3(26, 40, 10), "neckr": Vector3(74, -36, 0), "look": Vector3(14, -14, 0), "jaw": 14.0, "hl": Vector3(0.94, 1.52, 0.10), "hr": Vector3(-0.66, 0.92, 0.30), "aim": Vector3(-0.50, -0.30, 0.80), "out": 0.50},
		{"t": 10.0, "hip": Vector3(0.0, 0.86, 0.26), "hipr": Vector3(26, 0, 0), "chestr": Vector3(30, 6, 0), "neckr": Vector3(78, -4, 0), "look": Vector3(16, -4, 0), "jaw": 36.0, "hl": Vector3(0.62, 1.26, 1.06), "hr": Vector3(-0.78, 0.94, 0.06), "aim": Vector3(-0.80, -0.30, 0.50)},
		{"t": 12.5, "hard": true, "hip": Vector3(-0.06, 0.82, 0.34), "hipr": Vector3(28, -20, -4), "chestr": Vector3(34, -34, -10), "neckr": Vector3(80, 30, 0), "look": Vector3(18, 10, 0), "hl": Vector3(-0.12, 0.96, 1.18), "hr": Vector3(-0.88, 0.98, -0.20), "aim": Vector3(-0.90, -0.30, 0.10), "jaw": 44.0},
		{"t": 16.0, "chestr": Vector3(38, -44, -12), "hl": Vector3(-0.28, 0.78, 0.98), "jaw": 20.0},
		{"t": 23.0, "hip": Vector3(-0.04, 0.86, 0.20), "chestr": Vector3(32, -24, -6), "hl": Vector3(0.16, 0.76, 0.82), "aim": Vector3(-0.70, -0.30, 0.60)},
		{"t": 33.0, "all": true}],
	# What the claw has opened the head follows into. The hand holds on, the neck goes long, the jaws shut, and it tears sideways.
	&"rend_bite": [
		{"t": 4.0, "hip": Vector3(-0.02, 0.84, 0.10), "hipr": Vector3(26, -10, 0), "chestr": Vector3(20, -14, 0), "neckr": Vector3(56, 10, 0), "look": Vector3(4, 4, 0), "jaw": 30.0, "hl": Vector3(0.40, 1.16, 0.92), "hr": Vector3(-0.88, 0.98, -0.10), "aim": Vector3(-0.90, -0.30, 0.20), "out": 0.50},
		{"t": 8.0, "hip": Vector3(0.0, 0.88, 0.38), "hipr": Vector3(34, 4, 0), "chestr": Vector3(34, 6, 0), "neckr": Vector3(92, -4, 0), "look": Vector3(-2, 0, 0), "jaw": 58.0, "hl": Vector3(0.36, 1.20, 1.16), "hr": Vector3(-0.86, 1.02, -0.06)},
		{"t": 10.0, "hard": true, "hip": Vector3(0.0, 0.84, 0.44), "chestr": Vector3(38, 8, 2), "neckr": Vector3(96, -4, 0), "look": Vector3(8, 0, 0), "jaw": 8.0},
		{"t": 15.0, "hip": Vector3(0.0, 0.78, 0.34), "chestr": Vector3(42, 8, 6), "neckr": Vector3(98, -18, 0), "look": Vector3(16, -10, 20), "jaw": 6.0, "hl": Vector3(0.40, 1.08, 1.08)},
		{"t": 20.0, "hip": Vector3(0.06, 0.82, 0.16), "hipr": Vector3(28, 18, 4), "chestr": Vector3(32, 32, 8), "neckr": Vector3(82, -40, 0), "look": Vector3(6, -20, -18), "jaw": 12.0, "hl": Vector3(0.60, 0.92, 0.86)},
		{"t": 28.0, "jaw": 34.0, "look": Vector3(8, -8, 0), "neckr": Vector3(76, -14, 0), "chestr": Vector3(30, 10, 2)},
		{"t": 40.0, "all": true}],
	# It does not stop for him. The hand nearest to him leaves the ground, goes through him, and comes down again further on.
	&"hunt_rake": [
		{"t": 3.0, "hip": Vector3(-0.02, 0.88, -0.10), "hipr": Vector3(64, -8, -4), "chestr": Vector3(10, -12, -6), "neckr": Vector3(66, 24, 0), "look": Vector3(4, 14, 0), "jaw": 30.0, "hl": Vector3(0.18, 0.94, 0.92), "hr": Vector3(-0.34, 0.26, 0.96), "out": 0.30},
		{"t": 7.0, "hip": Vector3(-0.06, 0.92, 0.10), "hipr": Vector3(58, 10, -8), "chestr": Vector3(10, 24, -10), "neckr": Vector3(64, 10, 0), "look": Vector3(6, 20, 0), "jaw": 48.0, "hl": Vector3(0.78, 1.12, 1.02), "hr": Vector3(-0.36, 0.24, 0.70)},
		{"t": 10.0, "hard": true, "hip": Vector3(-0.06, 0.84, 0.14), "hipr": Vector3(58, 20, -8), "chestr": Vector3(16, 38, -8), "neckr": Vector3(72, -14, 0), "hl": Vector3(1.10, 0.92, 0.36), "hr": Vector3(-0.38, 0.24, 0.50), "jaw": 30.0},
		{"t": 15.0, "hip": Vector3(0.0, 0.70, -0.06), "hipr": Vector3(56, 10, 4), "chestr": Vector3(26, 14, 2), "neckr": Vector3(78, -10, 0), "look": Vector3(6, 0, 0), "hl": Vector3(0.50, 0.32, 0.72), "hr": Vector3(-0.36, 0.28, 0.84), "jaw": 16.0},
		{"t": 23.0, "hip": Vector3(0.0, 0.66, -0.18), "hipr": Vector3(50, 0, 0), "chestr": Vector3(32, 0, 0), "neckr": Vector3(82, 0, 0), "look": Vector3(4, 0, 0), "jaw": 26.0, "hl": Vector3(0.38, 0.30, 0.76), "hr": Vector3(-0.32, 0.34, 0.86), "aim": Vector3(0.50, 0.33, 0.80), "out": 0.05, "er": Vector3(-1.0, 0.3, -0.2)},
		{"t": 32.0, "hipr": Vector3(38, -6, -2), "hr": Vector3(-0.56, 0.95, 0.62), "aim": Vector3(0.31, 0.9, 0.32), "out": 0.07, "er": Vector3(-1.0, 0.5, 0.0)},
		{"t": 37.0, "hr": Vector3(-0.62, 1.30, 0.44), "aim": Vector3(-0.10, 0.25, 0.96), "out": 0.28, "er": Vector3(-1.0, 0.2, -0.5)},
		{"t": 44.0, "all": true}],
	# Low, and slowly round to its right with both hands on it, until its back is to them. The hips go first; the iron comes last,
	# level, and does not come out on the other side: it stops in whoever is there, and the whole body runs up against it.
	&"bonebreaker": [
		{"t": 9.0, "hip": Vector3(-0.06, 0.78, -0.06), "hipr": Vector3(30, -24, -4), "chestr": Vector3(32, -30, -6), "neckr": Vector3(82, 40, 0), "look": Vector3(16, 16, 0), "jaw": 6.0, "hr": Vector3(-0.78, 0.82, 0.42), "aim": Vector3(-0.72, -0.16, 0.66), "out": 0.6, "hl": Vector3(0.52, 0.62, 0.62), "el": Vector3(0.44, 0.46, -0.66)},
		{"t": 16, "aim": Vector3(-0.82, -0.09, -0.18), "hr": Vector3(-1.12, 0.83, 0.09), "out": 0.65, "el": Vector3(0.63, 0.47, -0.73)},
		{"t": 20.0, "hip": Vector3(-0.14, 0.68, -0.26), "hipr": Vector3(32, -46, -8), "chestr": Vector3(32, -58, -10), "neckr": Vector3(84, 64, 0), "look": Vector3(14, 30, 0), "jaw": 12.0, "hr": Vector3(-0.95, 0.81, -0.12), "aim": Vector3(-0.68, 0.32, -0.66), "out": 0.54, "hl": Vector3(0.12, 0.60, 0.74), "el": Vector3(0.86, 0.08, -1.14)},
		{"t": 25.0, "hip": Vector3(-0.10, 0.68, -0.18), "hipr": Vector3(32, -22, -6), "chestr": Vector3(32, -58, -10), "jaw": 30.0, "hr": Vector3(-0.98, 0.86, 0.06), "aim": Vector3(-0.92, -0.04, -0.30), "hl": Vector3(0.10, 0.80, 0.86), "both": 0.0},
		{"t": 28.5, "hip": Vector3(0.0, 0.76, 0.16), "hipr": Vector3(28, 14, 0), "chestr": Vector3(30, -20, -4), "neckr": Vector3(80, 18, 0), "look": Vector3(14, 6, 0), "jaw": 50.0, "hr": Vector3(-0.50, 0.98, 0.96), "aim": Vector3(-0.94, 0.0, 0.34), "both": 1.0, "out": 0.64},
		{"t": 31.5, "hard": true, "hip": Vector3(0.06, 0.78, 0.34), "hipr": Vector3(28, 34, 4), "chestr": Vector3(28, 12, 4), "neckr": Vector3(80, -20, 0), "look": Vector3(16, -6, 0), "jaw": 40.0, "hr": Vector3(0.08, 1.02, 1.24), "aim": Vector3(-0.42, 0.02, 0.90), "out": 0.64, "hl": Vector3(0.3, 0.91, 0.81)},
		{"t": 38.0, "hip": Vector3(0.08, 0.76, 0.36), "hipr": Vector3(30, 38, 6), "chestr": Vector3(32, 16, 6), "hr": Vector3(0.04, 0.97, 1.47), "aim": Vector3(-0.28, -0.11, 0.95), "jaw": 12.0, "both": 1.0, "el": Vector3(0.55, -0.32, -1.11), "hl": Vector3(0.33, 0.93, 0.97), "out": 0.46},
		{"t": 43, "aim": Vector3(-0.64, 0.03, 0.76), "hl": Vector3(0.44, 0.92, 0.82), "hr": Vector3(0.29, 0.88, 1.15), "out": 0.48},
		{"t": 48.0, "hip": Vector3(0.06, 0.74, 0.24), "chestr": Vector3(38, 8, 4), "neckr": Vector3(88, -16, 0), "look": Vector3(24, 0, 0), "hr": Vector3(0.25, 0.88, 0.92), "aim": Vector3(-0.92, 0.31, 0.25), "jaw": 30.0, "both": 0.0, "hl": Vector3(0.62, 0.62, 0.74), "er": Vector3(-1.32, 0.12, -1.41)},
		{"t": 53, "aim": Vector3(-0.25, 0.78, 0.57), "el": Vector3(0.68, -0.37, -1.4), "hl": Vector3(0.61, 0.62, 0.68), "hr": Vector3(-0.26, 0.89, 1.01), "out": 0.56},
		{"t": 60.0, "hip": Vector3(-0.02, 0.80, 0.06), "hipr": Vector3(28, 2, 0), "chestr": Vector3(36, -10, -2), "neckr": Vector3(82, 10, 0), "look": Vector3(16, 6, 6), "hr": Vector3(-0.62, 0.84, 0.66), "aim": Vector3(-0.50, -0.24, 0.82), "hl": Vector3(0.52, 0.62, 0.56)},
		{"t": 80.0, "all": true}]}

const WALKS: Dictionary = {
	&"predators_rend": [["fl", 1, 8, Vector3(0.34, 0, 0.44), 0.10], ["fr", 5, 12, Vector3(-0.38, 0, -0.26), 0.08], ["fr", 20, 27, Vector3(-0.40, 0, 0.0), 0.05], ["fl", 26, 32, Vector3(0.40, 0, 0.12), 0.05]],
	&"rend_bite": [["fr", 1, 8, Vector3(-0.32, 0, 0.44), 0.12], ["fl", 5, 11, Vector3(0.40, 0, -0.20), 0.10], ["fr", 21, 29, Vector3(-0.40, 0, 0.0), 0.06], ["fl", 29, 37, Vector3(0.40, 0, 0.06), 0.05]],
	&"hunt_rake": [["hr", 1, 4, Vector3(-0.34, 0.15, 1.10), 14], ["fl", 1, 12, Vector3(0.34, 0, 0.12), 0.26], ["fr", 1, 13, Vector3(-0.36, 0, -0.06), 0.30], ["hr", 8, 14, Vector3(-0.36, 0.15, 0.92), 29], ["hl", 11, 15, Vector3(0.42, 0.15, 0.84), 26], ["fr", 27, 35, Vector3(-0.40, 0, 0.0), 0.06], ["fl", 33, 41, Vector3(0.40, 0, 0.02), 0.05]],
	&"bonebreaker": [["fr", 2, 9, Vector3(-0.44, 0, -0.26), 0.06], ["fl", 11, 18, Vector3(0.30, 0, 0.26), 0.05], ["fl", 21, 29, Vector3(0.40, 0, 0.56), 0.12], ["fr", 27, 35, Vector3(-0.44, 0, -0.18), 0.09], ["fr", 54, 63, Vector3(-0.42, 0, -0.04), 0.06], ["fl", 64, 73, Vector3(0.40, 0, 0.06), 0.06]]}
## When it heaves for breath afterwards; when it changes hold of the iron, or that it keeps it (WolfReeve.CARRIES); which hand draws.
const HEAVES: Dictionary = {&"rend_bite": Vector2(24, 40), &"hunt_rake": Vector2(24, 44), &"bonebreaker": Vector2(42, 80)}
const CARRIES: Dictionary = {"predators_rend": Vector3(-2, -1, 1), "rend_bite": Vector3(-2, -1, 1), "hunt_rake": Vector3(31, 34, 1)}
const CLAWS: Dictionary = {"predators_rend": [["_l", 7, 14]], "hunt_rake": [["_l", 4, 11]]}
const STROKES: Dictionary = {&"bonebreaker": Vector2i(26, 33)}
const AFTER: Dictionary = {&"rend_bite": [&"predators_rend", 15]}
## What tears with its jaws and not with its hands.
const BITES: Array[StringName] = [&"rend_bite"]
