class_name HunterPoses
extends RefCounted
## The man's later arts, as drawn extremes: what follows a parry, what ends a foe who cannot stand, and the dance. The channels are
## explained in ArtPoses, which teaches these with its own. All of them are quiet: no more of him moves than the iron needs.

const MAN: Dictionary = {
	# Low, the right shoulder first; the points never leave them, and the end of the pole trails.
	&"predators_step": [
		{"t": 4, "hip": Vector3(-0.1, 0.96, 0.02), "hipr": Vector3(12, 26, 4), "chestr": Vector3(14, 18, 4), "headr": Vector3(-12, -42, -4), "hr": Vector3(-0.24, 1.28, 0.52), "way": Vector3(0.02, 0.24, 0.97), "slip": 0.12, "gap": 0.7, "flat": Vector3(1, 0, 0), "er": Vector3(-0.8, -0.6, -0.4), "el": Vector3(0.7, -0.5, -0.2)},
		{"t": 9, "hip": Vector3(-0.08, 0.89, 0.02), "hipr": Vector3(14, 30, 6), "chestr": Vector3(16, 20, 6), "headr": Vector3(-14, -48, -6), "hr": Vector3(-0.23, 1.11, 0.52), "way": Vector3(0, 1, 0.12), "slip": 0.29, "gap": 0.9, "er": Vector3(-0.76, -0.85, -0.6), "gl": 0.0},
		{"t": 14, "hard": true, "hip": Vector3(0.06, 0.94, 0.02), "hipr": Vector3(12, 20, -3), "chestr": Vector3(13, 14, -4), "headr": Vector3(-10, -32, 0), "hr": Vector3(-0.24, 1.27, 0.56), "way": Vector3(-0.11, 0.29, 0.95), "slip": 0.0, "gap": 0.75},
		{"t": 20, "hip": Vector3(0, 1.09, 0.02), "hipr": Vector3(6, 4, 0), "chestr": Vector3(8, 6, 0), "headr": Vector3(-5, -8, 0), "hr": Vector3(-0.37, 1.43, 0.46), "way": Vector3(-0.49, 0.7, 0.53), "slip": 0.04, "gap": 0.74},
		{"t": 26, "all": true, "gap": 0.85, "hl": Vector3(0.26, 1.17, 0.28), "slip": 0.0}],
	# To the other side the pole stands up beside him, out of the way of his knees, and his left shoulder opens the way.
	&"predators_step_left": [
		{"t": 2, "hr": Vector3(-0.26, 1.55, 0.63)},
		{"t": 4, "hip": Vector3(0.09, 0.98, 0.04), "hipr": Vector3(11, 10, -4), "chestr": Vector3(13, 6, -5), "headr": Vector3(-11, -14, 4), "hr": Vector3(-0.4, 1.41, 0.45), "way": Vector3(-0.6, 0.63, 0.45), "slip": 0.1, "gap": 0.47, "flat": Vector3(0.12, 0, 1), "er": Vector3(-0.9, -0.7, -0.1), "el": Vector3(0.8, -0.6, -0.1)},
		{"t": 9, "hip": Vector3(0.08, 0.9, 0.05), "hipr": Vector3(14, 14, -7), "chestr": Vector3(17, 8, -8), "headr": Vector3(-14, -20, 6), "hr": Vector3(-0.42, 1.19, 0.51), "way": Vector3(-0.49, 0.78, 0.34), "slip": 0.1, "gap": 0.68, "hl": Vector3(0.28, 1.17, 0.26)},
		{"t": 14, "hard": true, "hip": Vector3(-0.06, 0.94, 0.04), "hipr": Vector3(12, 4, 3), "chestr": Vector3(14, 2, 5), "headr": Vector3(-11, -5, -3), "hr": Vector3(-0.4, 1.31, 0.38), "way": Vector3(-0.34, 0.84, 0.38), "slip": 0.05, "gap": 0.72},
		{"t": 20, "hip": Vector3(0, 1.09, 0.02), "hipr": Vector3(6, 0, 0), "chestr": Vector3(8, 0, 0), "headr": Vector3(-5, 0, 0), "hr": Vector3(-0.42, 1.47, 0.36), "way": Vector3(-0.52, 0.78, 0.3), "slip": 0.02, "gap": 0.74},
		{"t": 24, "hr": Vector3(-0.32, 1.48, 0.35), "slip": 0.11, "way": Vector3(-0.53, 0.82, -0.07)},
		{"t": 26, "all": true}],
	# The fork stands over them from the parry. It falls round the neck, he waits for as long as it takes to feel it hold, and then
	# his hips go round to the left and down, and the neck has to come along.
	&"judgement": [
		{"t": 5, "hip": Vector3(0.04, 1.16, 0.08), "hipr": Vector3(4, 18, 0), "chestr": Vector3(2, 22, 0), "headr": Vector3(-6, -38, 0), "hr": Vector3(-0.08, 1.72, 0.52), "way": Vector3(0.06, 0.66, 0.74), "slip": 0.3, "gap": 0.56, "flat": Vector3(1, 0, 0), "er": Vector3(-0.9, -0.1, -0.1), "el": Vector3(0.8, -0.4, -0.1)},
		{"t": 10, "hard": true, "hip": Vector3(0, 1.06, 0.24), "hipr": Vector3(10, 20, 0), "chestr": Vector3(8, 26, 0), "headr": Vector3(-12, -44, 0), "hr": Vector3(0, 1.47, 1.01), "way": Vector3(-0.02, 0.09, 1), "slip": 0.43, "gap": 0.29, "er": Vector3(0.5, -1.45, 0.26), "el": Vector3(0.6, -0.6, -0.05)},
		{"t": 14, "hip": Vector3(0, 1.03, 0.22), "hipr": Vector3(11, 18, 0), "chestr": Vector3(10, 24, 0), "headr": Vector3(-12, -40, 0), "hr": Vector3(-0.03, 1.41, 0.98), "way": Vector3(-0.03, 0.04, 1), "slip": 0.4, "gap": 0.46},
		{"t": 17, "hip": Vector3(0.05, 0.95, 0.12), "hipr": Vector3(14, 30, 0), "chestr": Vector3(15, 16, 2), "headr": Vector3(-12, -44, 0), "hr": Vector3(0.06, 1.22, 0.92), "way": Vector3(0.16, -0.16, 0.97), "gap": 0.45, "slip": 0.45},
		{"t": 20, "hard": true, "hip": Vector3(0.08, 0.83, 0.02), "hipr": Vector3(18, 40, 0), "chestr": Vector3(20, 8, 4), "headr": Vector3(-14, -46, 0), "hr": Vector3(0.23, 0.94, 0.86), "way": Vector3(0.46, -0.3, 0.84), "slip": 0.42, "gap": 0.27, "er": Vector3(-0.7, -0.6, 0.1), "el": Vector3(0.8, -0.2, -0.4), "hl": Vector3(0.31, 1.1, 0.42)},
		{"t": 24, "el": Vector3(0.95, -0.1, -0.3), "gap": 0.38, "hr": Vector3(0.24, 0.90, 0.80), "slip": 0.50, "way": Vector3(0.50, -0.32, 0.82), "hl": Vector3(0.25, 1.11, 0.39)},
		{"t": 29, "hip": Vector3(0.08, 0.81, 0.01), "hipr": Vector3(18, 42, 0), "chestr": Vector3(21, 8, 4), "headr": Vector3(-14, -48, 0), "hr": Vector3(0.24, 0.90, 0.78), "way": Vector3(0.50, -0.32, 0.80), "slip": 0.54, "gap": 0.42, "el": Vector3(0.95, -0.1, -0.3), "hl": Vector3(0.29, 1.1, 0.4)},
		{"t": 38, "hip": Vector3(0.03, 0.98, 0.04), "hipr": Vector3(12, 26, 0), "chestr": Vector3(14, 18, 2), "headr": Vector3(-9, -40, 0), "hr": Vector3(0.01, 1.23, 0.79), "way": Vector3(0.1, 0.17, 0.98), "slip": 0.0, "gap": 0.77, "el": Vector3(1.33, -0.47, -0.38), "hl": Vector3(0.25, 1.06, 0.41)},
		{"t": 46, "hip": Vector3(0, 1.11, 0.02), "hipr": Vector3(5, 8, 0), "chestr": Vector3(7, 6, 0), "headr": Vector3(-4, -12, 0), "hr": Vector3(-0.32, 1.43, 0.46), "way": Vector3(-0.46, 0.7, 0.44), "slip": 0.04, "gap": 0.71, "el": Vector3(1.3, -0.53, -0.1), "hl": Vector3(0.16, 1.14, 0.42)},
		{"t": 49, "gap": 0.75, "hr": Vector3(-0.35, 1.48, 0.39), "way": Vector3(-0.58, 0.68, 0.34)},
		{"t": 54, "all": true, "er": Vector3(-1.46, -1.14, -1.02), "way": Vector3(-0.74, 0.67, 0.07)}],
	# He makes himself no bigger than he is. The points come up to where the ribs end and stand still there; then the back leg pushes,
	# and nothing else. He holds it until it is over, and takes them out the way they went in.
	&"silent_execution": [
		{"t": 3, "er": Vector3(-0.99, -0.96, -0.48), "gap": 0.9, "hr": Vector3(-0.43, 1.35, 0.16), "slip": 0.15, "way": Vector3(-0.87, 0.34, 0.36)},
		{"t": 5, "hr": Vector3(-0.38, 1.4, 0.38), "slip": 0, "way": Vector3(-0.24, 0.12, 0.82)},
		{"t": 7, "hip": Vector3(0, 1.1, -0.02), "hipr": Vector3(5, 28, 0), "chestr": Vector3(6, 18, 0), "headr": Vector3(-4, -44, 0), "hr": Vector3(-0.25, 1.25, 0.45), "way": Vector3(0.02, 0.02, 1), "slip": 0.14, "gap": 0.74, "flat": Vector3(1, 0, 0), "er": Vector3(-0.93, -0.78, -0.6), "el": Vector3(0.7, -0.4, -0.3), "hl": Vector3(0.23, 1, 0.29)},
		{"t": 15, "hip": Vector3(0.02, 1.06, -0.07), "hipr": Vector3(6, 34, 0), "chestr": Vector3(8, 20, 0), "headr": Vector3(-5, -52, 0), "hr": Vector3(-0.24, 1.19, 0.36), "way": Vector3(0.04, 0.03, 1), "slip": 0.14, "gap": 0.76},
		{"t": 20, "hard": true, "hip": Vector3(-0.01, 1, 0.26), "hipr": Vector3(12, 24, 0), "chestr": Vector3(8, 16, 0), "headr": Vector3(-10, -36, 0), "hr": Vector3(-0.06, 1.2, 1.06), "way": Vector3(0, 0.06, 1), "slip": 0.42, "gap": 0.46, "er": Vector3(-0.8, -0.6, -0.2), "el": Vector3(0.6, -0.6, -0.1), "rl": 24.0},
		{"t": 26, "hip": Vector3(-0.01, 0.97, 0.31), "hipr": Vector3(13, 26, 0), "chestr": Vector3(10, 18, 0), "headr": Vector3(-8, -40, 0), "hr": Vector3(-0.04, 1.2, 1.1), "way": Vector3(0, 0.09, 1), "slip": 0.44, "gap": 0.44, "rl": 34.0},
		{"t": 34, "hip": Vector3(-0.01, 0.98, 0.29), "chestr": Vector3(11, 17, 0), "headr": Vector3(4, -38, 0), "hr": Vector3(-0.04, 1.18, 1.08), "way": Vector3(0, 0.05, 1), "slip": 0.44, "gap": 0.44, "rl": 30.0},
		{"t": 42, "hip": Vector3(0.01, 1.06, 0.04), "hipr": Vector3(6, 28, 0), "chestr": Vector3(8, 18, 0), "headr": Vector3(4, -44, 0), "hr": Vector3(-0.28, 1.22, 0.44), "way": Vector3(-0.15, -0.11, 0.98), "slip": 0.14, "gap": 0.77, "rl": 0.0, "el": Vector3(1.07, -0.19, -0.56)},
		{"t": 47, "gap": 0.89, "hr": Vector3(-0.33, 1.28, 0.5), "slip": 0.02, "way": Vector3(-0.18, 0.14, 0.97)},
		{"t": 49, "gap": 0.78, "hr": Vector3(-0.02, 1.19, 0.63), "slip": 0.02, "way": Vector3(-0.07, 0.1, 0.99)},
		{"t": 51, "hip": Vector3(0, 1.14, 0), "hipr": Vector3(3, 8, 0), "chestr": Vector3(4, 8, 0), "headr": Vector3(6, -14, 0), "hr": Vector3(0.18, 1.23, 0.57), "way": Vector3(-0.17, 0.26, 0.95), "slip": 0.0, "gap": 0.62},
		{"t": 60, "all": true, "gap": 0.75, "hr": Vector3(-0.33, 1.51, 0.32), "slip": 0.01}],
	# Upright, and hardly a wind-up: the points fall from his right shoulder across to his left hip and are carried on round by the turn of his waist.
	&"dance_of_blades": [
		{"t": 6, "hip": Vector3(-0.06, 1.1, -0.03), "hipr": Vector3(4, -22, 0), "chestr": Vector3(4, -28, -4), "headr": Vector3(-3, 46, 0), "hr": Vector3(-0.52, 1.52, 0.1), "way": Vector3(-0.7, 0.44, -0.5), "slip": 0.55, "gap": 0.55, "flat": Vector3(0.2, 1, 0.1)},
		{"t": 10, "hip": Vector3(-0.04, 1.08, 0.02), "hipr": Vector3(6, -18, 0), "chestr": Vector3(6, -30, -4), "headr": Vector3(-4, 44, 0), "hr": Vector3(-0.56, 1.44, 0.18), "way": Vector3(-0.88, 0.24, -0.3), "slip": 0.72, "gap": 0.46},
		{"t": 13, "hip": Vector3(0, 1.05, 0.12), "hipr": Vector3(8, 4, 0), "chestr": Vector3(9, -14, 0), "headr": Vector3(-6, 8, 0), "hr": Vector3(-0.42, 1.36, 0.58), "way": Vector3(-0.8, 0.06, 0.58), "slip": 0.76, "gap": 0.44},
		{"t": 15, "hip": Vector3(0.02, 1.03, 0.17), "hipr": Vector3(9, 16, 0), "chestr": Vector3(10, 6, 2), "headr": Vector3(-6, -20, 0), "hr": Vector3(-0.08, 1.28, 0.8), "way": Vector3(-0.1, -0.04, 1), "slip": 0.78, "gap": 0.44},
		{"t": 18, "hip": Vector3(0.05, 1.02, 0.2), "hipr": Vector3(9, 30, 0), "chestr": Vector3(10, 26, 4), "headr": Vector3(-6, -54, 0), "hr": Vector3(0.32, 1.18, 0.68), "way": Vector3(0.88, -0.14, 0.42), "slip": 0.78, "gap": 0.46, "rr": 18.0},
		{"t": 23, "hip": Vector3(0.06, 1.05, 0.18), "hipr": Vector3(7, 36, 0), "chestr": Vector3(8, 34, 4), "headr": Vector3(-4, -68, 0), "hr": Vector3(0.44, 1.2, 0.46), "way": Vector3(0.96, 0.06, -0.14), "slip": 0.72, "gap": 0.48, "rr": 22.0},
		{"t": 31, "hip": Vector3(0.04, 1.1, 0.1), "hipr": Vector3(5, 24, 0), "chestr": Vector3(6, 22, 2), "headr": Vector3(-3, -44, 0), "hr": Vector3(0.28, 1.32, 0.54), "way": Vector3(0.7, 0.5, 0.3), "slip": 0.46, "gap": 0.44, "rr": 0.0},
		{"t": 34, "slip": 0.45, "way": Vector3(0.22, 0.7, 0.31)},
		{"t": 39, "hip": Vector3(0, 1.14, 0.02), "hr": Vector3(-0.18, 1.46, 0.48), "way": Vector3(-0.4, 0.8, 0.36), "slip": 0.18, "gap": 0.5},
		{"t": 41, "hr": Vector3(-0.2, 1.43, 0.47), "way": Vector3(-0.47, 0.86, 0.16)},
		{"t": 46, "all": true}],
	# Through the middle of them: the right foot passes the left one and the right arm goes on until it is straight.
	&"dance_thrust": [
		{"t": 5, "hip": Vector3(0.02, 1.09, -0.05), "hipr": Vector3(5, 28, 0), "chestr": Vector3(6, 20, 0), "headr": Vector3(-4, -46, 0), "hr": Vector3(-0.21, 1.39, 0.41), "way": Vector3(-0.28, -0.08, 0.96), "slip": 0.34, "gap": 0.50, "flat": Vector3(1, 0, 0), "er": Vector3(-0.8, -0.6, -0.4), "el": Vector3(0.72, 0.18, 0.33)},
		{"t": 9, "hip": Vector3(0.02, 1.07, 0.03), "hipr": Vector3(8, 24, 0), "chestr": Vector3(7, 22, 0), "headr": Vector3(-6, -44, 0), "hr": Vector3(-0.09, 1.4, 0.89), "way": Vector3(0.01, 0.02, 1), "slip": 0.19, "gap": 0.67, "el": Vector3(0.59, 0.03, 0.33), "er": Vector3(-1.14, -0.8, -0.73)},
		{"t": 13, "hard": true, "hip": Vector3(0, 0.99, 0.28), "hipr": Vector3(12, 20, 0), "chestr": Vector3(7, 28, 0), "headr": Vector3(-12, -46, 0), "hr": Vector3(0.08, 1.41, 1.15), "way": Vector3(-0.04, -0.17, 0.98), "slip": 0.44, "gap": 0.35, "er": Vector3(-1.14, -0.74, -0.58), "el": Vector3(0.5, -0.7, -0.05), "rl": 30.0, "hl": Vector3(0.26, 1.2, 0.35)},
		{"t": 18, "hip": Vector3(0, 0.98, 0.3), "chestr": Vector3(9, 29, 0), "hr": Vector3(0.12, 1.42, 1.29), "way": Vector3(-0.04, -0.19, 0.98), "slip": 0.41, "gap": 0.45, "rl": 34.0},
		{"t": 22, "gap": 0.48, "hr": Vector3(0.12, 1.42, 1.09), "slip": 0.42, "way": Vector3(0.07, 0.07, 0.97)},
		{"t": 27, "hip": Vector3(0, 1.06, 0.13), "hipr": Vector3(8, 16, 0), "chestr": Vector3(7, 18, 0), "headr": Vector3(-8, -32, 0), "hr": Vector3(-0.08, 1.4, 0.78), "way": Vector3(-0.2, 0.28, 0.94), "slip": 0.2, "gap": 0.54, "rl": 0.0},
		{"t": 32, "gap": 0.76, "hl": Vector3(0.18, 1.1, 0.46), "hr": Vector3(-0.28, 1.52, 0.69), "slip": 0.02, "way": Vector3(-0.38, 0.48, 0.71)},
		{"t": 36, "hip": Vector3(0, 1.13, 0.04), "hipr": Vector3(4, 6, 0), "chestr": Vector3(5, 8, 0), "headr": Vector3(-3, -12, 0), "hr": Vector3(-0.28, 1.5, 0.54), "way": Vector3(-0.52, 0.66, 0.4), "slip": 0.08, "gap": 0.74},
		{"t": 46, "all": true}],
	# He leaves to the left, and the points go the other way across the place he was in.
	&"dance_left": [
		{"t": 5, "hip": Vector3(0.1, 1.04, 0), "hipr": Vector3(8, 30, -4), "chestr": Vector3(9, 32, -4), "headr": Vector3(-6, -58, 4), "hr": Vector3(0.42, 1.28, 0.42), "way": Vector3(0.9, 0.12, -0.3), "slip": 0.6, "gap": 0.5, "flat": Vector3(0.1, 1, 0.1)},
		{"t": 10, "hip": Vector3(0.1, 1.02, 0.06), "hipr": Vector3(9, 14, -4), "chestr": Vector3(10, 30, -4), "headr": Vector3(-7, -42, 4), "hr": Vector3(0.42, 1.24, 0.6), "way": Vector3(0.96, 0.02, 0.24), "slip": 0.74, "gap": 0.46},
		{"t": 14, "hip": Vector3(0.02, 1.02, 0.12), "hipr": Vector3(8, -10, 0), "chestr": Vector3(10, 2, 0), "headr": Vector3(-6, 8, 0), "hr": Vector3(-0.02, 1.3, 0.82), "way": Vector3(0.04, 0.02, 1), "slip": 0.78, "gap": 0.46},
		{"t": 17, "hip": Vector3(-0.04, 1.03, 0.12), "hipr": Vector3(7, -28, 2), "chestr": Vector3(9, -24, -2), "headr": Vector3(-5, 50, 0), "hr": Vector3(-0.48, 1.36, 0.56), "way": Vector3(-0.92, 0.12, 0.36), "slip": 0.76, "gap": 0.48},
		{"t": 22, "hip": Vector3(-0.06, 1.07, 0.08), "hipr": Vector3(5, -34, 0), "chestr": Vector3(7, -34, -4), "headr": Vector3(-3, 64, 0), "hr": Vector3(-0.58, 1.44, 0.28), "way": Vector3(-0.9, 0.32, -0.28), "slip": 0.66, "gap": 0.5},
		{"t": 31, "hip": Vector3(-0.03, 1.12, 0.04), "hipr": Vector3(4, -22, 0), "chestr": Vector3(5, -22, -2), "headr": Vector3(-2, 42, 0), "hr": Vector3(-0.5, 1.5, 0.3), "way": Vector3(-0.66, 0.72, -0.1), "slip": 0.34, "gap": 0.62},
		{"t": 38, "hip": Vector3(0, 1.15, 0.02), "hr": Vector3(-0.44, 1.52, 0.34), "way": Vector3(-0.62, 0.72, 0.12), "slip": 0.12, "gap": 0.72},
		{"t": 40, "hr": Vector3(-0.41, 1.53, 0.36), "way": Vector3(-0.55, 0.79, 0.01)},
		{"t": 46, "all": true}],
	# To the right, under his own arm: the pole is still behind his shoulder when his feet have already gone.
	&"dance_right": [
		{"t": 5, "hip": Vector3(-0.1, 1.05, 0), "hipr": Vector3(7, -28, 4), "chestr": Vector3(8, -30, 4), "headr": Vector3(-5, 54, -4), "hr": Vector3(-0.56, 1.42, 0.12), "way": Vector3(-0.86, 0.26, -0.42), "slip": 0.6, "gap": 0.5, "flat": Vector3(0.1, 1, 0.1)},
		{"t": 10, "hip": Vector3(-0.1, 1.02, 0.06), "hipr": Vector3(9, -14, 4), "chestr": Vector3(9, -30, 2), "headr": Vector3(-6, 42, -4), "hr": Vector3(-0.56, 1.32, 0.34), "way": Vector3(-0.96, 0.1, 0.2), "slip": 0.74, "gap": 0.46},
		{"t": 14, "hip": Vector3(-0.02, 1.01, 0.14), "hipr": Vector3(9, 12, 0), "chestr": Vector3(10, -2, 0), "headr": Vector3(-6, -8, 0), "hr": Vector3(-0.12, 1.24, 0.82), "way": Vector3(-0.06, 0, 1), "slip": 0.78, "gap": 0.46},
		{"t": 17, "hip": Vector3(0.04, 1.02, 0.16), "hipr": Vector3(9, 28, -2), "chestr": Vector3(10, 24, 4), "headr": Vector3(-6, -50, 0), "hr": Vector3(0.34, 1.22, 0.66), "way": Vector3(0.9, -0.04, 0.4), "slip": 0.78, "gap": 0.48},
		{"t": 22, "hip": Vector3(0.06, 1.05, 0.14), "hipr": Vector3(7, 36, 0), "chestr": Vector3(8, 34, 4), "headr": Vector3(-4, -68, 0), "hr": Vector3(0.44, 1.24, 0.44), "way": Vector3(0.95, 0.12, -0.2), "slip": 0.7, "gap": 0.5, "er": Vector3(-1, -0.93, -0.37)},
		{"t": 31, "hip": Vector3(0.03, 1.11, 0.08), "hipr": Vector3(5, 22, 0), "chestr": Vector3(6, 20, 2), "headr": Vector3(-3, -42, 0), "hr": Vector3(0.28, 1.38, 0.58), "way": Vector3(0.66, 0.58, 0.3), "slip": 0.47, "gap": 0.43},
		{"t": 39, "hip": Vector3(0, 1.14, 0.02), "hr": Vector3(-0.18, 1.46, 0.48), "way": Vector3(-0.4, 0.8, 0.36), "slip": 0.18, "gap": 0.5, "er": Vector3(-1, -0.93, -0.37)},
		{"t": 46, "all": true}],
	# He goes away from them behind a long low cut; the hands are at the end of the pole and the points are where he was.
	&"dance_back": [
		{"t": 4, "hip": Vector3(0.04, 1.02, -0.06), "hipr": Vector3(12, 28, 0), "chestr": Vector3(14, 30, 2), "headr": Vector3(-10, -54, 0), "hr": Vector3(0.54, 0.99, 0.43), "way": Vector3(1, 0.03, -0.03), "slip": 0.59, "gap": 0.65, "flat": Vector3(0.1, 1, 0.1), "hl": Vector3(0.18, 1.1, 0.34)},
		{"t": 9, "hip": Vector3(0.02, 0.96, -0.1), "hipr": Vector3(14, 12, 0), "chestr": Vector3(16, 24, 0), "headr": Vector3(-12, -34, 0), "hr": Vector3(0.38, 1.1, 0.73), "way": Vector3(0.86, -0.14, 0.5), "slip": 0.82, "gap": 0.42, "hl": Vector3(0.14, 1.01, 0.36)},
		{"t": 12, "hip": Vector3(0, 0.95, -0.1), "hipr": Vector3(14, -6, 0), "chestr": Vector3(16, 0, 0), "headr": Vector3(-12, 8, 0), "hr": Vector3(-0.06, 1.12, 0.82), "way": Vector3(0, -0.12, 1), "slip": 0.88, "gap": 0.42},
		{"t": 15, "hip": Vector3(-0.03, 0.96, -0.1), "hipr": Vector3(13, -24, 0), "chestr": Vector3(15, -22, -2), "headr": Vector3(-10, 48, 0), "hr": Vector3(-0.48, 1.16, 0.58), "way": Vector3(-0.88, -0.06, 0.46), "slip": 0.86, "gap": 0.44},
		{"t": 20, "hip": Vector3(-0.05, 1, -0.06), "hipr": Vector3(10, -32, 0), "chestr": Vector3(11, -32, -4), "headr": Vector3(-7, 62, 0), "hr": Vector3(-0.58, 1.26, 0.3), "way": Vector3(-0.95, 0.1, -0.22), "slip": 0.74, "gap": 0.5},
		{"t": 30, "hip": Vector3(-0.02, 1.1, 0), "hipr": Vector3(5, -20, 0), "chestr": Vector3(6, -20, -2), "headr": Vector3(-3, 38, 0), "hr": Vector3(-0.66, 1.53, 0.33), "way": Vector3(-0.7, 0.68, -0.06), "slip": 0.24, "gap": 0.72},
		{"t": 38, "hip": Vector3(0, 1.15, 0.02), "hr": Vector3(-0.47, 1.59, 0.37), "way": Vector3(-0.62, 0.72, 0.12), "slip": 0.09, "gap": 0.84},
		{"t": 46, "all": true, "gap": 0.79, "hr": Vector3(-0.4, 1.57, 0.31), "slip": 0.0}],
	# The last one comes from under them. He sinks on his right leg with the points behind him by the ground, and rises with everything he has
	# until he stands at his full height with the fork over his left shoulder; and there he stays for a moment.
	&"dance_end": [
		{"t": 5, "gap": 0.33, "hr": Vector3(-0.19, 0.95, 0.2)},
		{"t": 8, "hip": Vector3(-0.08, 0.98, -0.06), "hipr": Vector3(14, -28, 0), "chestr": Vector3(18, -32, 4), "headr": Vector3(-14, 56, 0), "hr": Vector3(-0.54, 1.1, 0.06), "way": Vector3(-0.66, -0.24, -0.7), "slip": 0.62, "gap": 0.54, "flat": Vector3(0.2, 1, 0.1)},
		{"t": 14, "hip": Vector3(-0.1, 0.86, -0.04), "hipr": Vector3(18, -34, 0), "chestr": Vector3(24, -36, 6), "headr": Vector3(-20, 66, 0), "hr": Vector3(-0.54, 0.94, 0.1), "way": Vector3(-0.78, -0.32, -0.52), "slip": 0.8, "gap": 0.46},
		{"t": 18, "hip": Vector3(-0.02, 0.94, 0.14), "hipr": Vector3(12, -6, 0), "chestr": Vector3(16, -22, 0), "headr": Vector3(-14, 28, 0), "hr": Vector3(-0.42, 1.06, 0.58), "way": Vector3(-0.76, -0.22, 0.62), "slip": 0.82, "gap": 0.44},
		{"t": 20, "hip": Vector3(0.02, 1.04, 0.2), "hipr": Vector3(8, 12, 0), "chestr": Vector3(8, 2, 0), "headr": Vector3(-8, -12, 0), "hr": Vector3(-0.06, 1.32, 0.82), "way": Vector3(-0.06, 0.1, 1), "slip": 0.82, "gap": 0.44},
		{"t": 23, "hip": Vector3(0.05, 1.18, 0.2), "hipr": Vector3(2, 28, 0), "chestr": Vector3(0, 26, 4), "headr": Vector3(0, -50, 0), "hr": Vector3(0.3, 1.68, 0.6), "way": Vector3(0.74, 0.52, 0.44), "slip": 0.8, "gap": 0.44, "el": Vector3(0.9, -0.1, 0.2), "er": Vector3(-0.6, -0.5, 0.4), "rr": 30.0},
		{"t": 28, "hard": true, "hip": Vector3(0.05, 1.22, 0.18), "hipr": Vector3(0, 34, 0), "chestr": Vector3(-3, 32, 6), "headr": Vector3(2, -62, 0), "hr": Vector3(0.26, 1.82, 0.44), "way": Vector3(0.6, 0.8, -0.1), "slip": 0.74, "gap": 0.46, "rr": 36.0},
		{"t": 39, "hip": Vector3(0.05, 1.21, 0.17), "chestr": Vector3(-2, 32, 6), "hr": Vector3(0.25, 1.8, 0.42), "way": Vector3(0.58, 0.8, -0.14), "slip": 0.7, "gap": 0.48, "rr": 34.0},
		{"t": 50, "hip": Vector3(0.02, 1.14, 0.08), "hipr": Vector3(4, 14, 0), "chestr": Vector3(5, 14, 2), "headr": Vector3(-2, -26, 0), "hr": Vector3(0, 1.56, 0.5), "way": Vector3(0.1, 0.96, 0.26), "slip": 0.34, "gap": 0.54, "rr": 0.0},
		{"t": 58, "hip": Vector3(0, 1.15, 0.02), "hr": Vector3(-0.3, 1.52, 0.42), "way": Vector3(-0.44, 0.86, 0.24), "slip": 0.1, "gap": 0.66},
		{"t": 61, "hr": Vector3(-0.36, 1.51, 0.4), "way": Vector3(-0.56, 0.81, 0.08)},
		{"t": 66, "all": true}]}

const WALKS: Dictionary = {
	&"predators_step": [["fr", 1, 6, Vector3(-0.48, 0, 0.06), 0.07], ["fl", 5, 11, Vector3(-0.02, 0, 0.2), 0.07], ["fr", 10, 15, Vector3(-0.4, 0, 0), 0.06], ["fl", 14, 21, Vector3(0.38, 0, 0.14), 0.05]],
	&"predators_step_left": [["fl", 1, 6, Vector3(0.48, 0, 0.1), 0.07], ["fr", 5, 11, Vector3(0.02, 0, -0.12), 0.07], ["fl", 10, 15, Vector3(0.4, 0, 0.14), 0.06], ["fr", 14, 21, Vector3(-0.4, 0, 0), 0.05]],
	&"judgement": [["fr", 2, 10, Vector3(-0.2, 0, 0.46), 0.07], ["fl", 13, 20, Vector3(0.34, 0, -0.3), 0.06], ["fr", 31, 39, Vector3(-0.36, 0, 0.1), 0.05], ["fl", 39, 47, Vector3(0.38, 0, 0.14), 0.05]],
	&"silent_execution": [["fl", 3, 9, Vector3(0.24, 0, -0.22), 0.04], ["fr", 10, 19, Vector3(-0.2, 0, 0.52), 0.07], ["fl", 26, 33, Vector3(0.26, 0, -0.3), 0.03], ["fr", 37, 45, Vector3(-0.38, 0, 0), 0.05], ["fl", 45, 53, Vector3(0.38, 0, 0.14), 0.05]],
	&"dance_of_blades": [["fr", 1, 6, Vector3(-0.36, 0, -0.06), 0.04], ["fl", 7, 14, Vector3(0.26, 0, 0.44), 0.08], ["fr", 22, 31, Vector3(-0.36, 0, 0), 0.06], ["fl", 31, 39, Vector3(0.38, 0, 0.15), 0.05]],
	&"dance_thrust": [["fr", 3, 12, Vector3(-0.16, 0, 0.52), 0.12], ["fl", 12, 19, Vector3(0.24, 0, -0.2), 0.06], ["fr", 24, 32, Vector3(-0.38, 0, 0), 0.06], ["fl", 31, 39, Vector3(0.38, 0, 0.15), 0.05]],
	&"dance_left": [["fl", 1, 7, Vector3(0.52, 0, 0.16), 0.08], ["fr", 6, 13, Vector3(-0.2, 0, 0), 0.08], ["fl", 13, 19, Vector3(0.38, 0, 0.2), 0.05], ["fr", 22, 31, Vector3(-0.4, 0, 0), 0.05]],
	&"dance_right": [["fr", 1, 7, Vector3(-0.54, 0, 0.1), 0.08], ["fl", 6, 13, Vector3(0.2, 0, 0.24), 0.08], ["fr", 13, 20, Vector3(-0.4, 0, -0.02), 0.05], ["fl", 24, 33, Vector3(0.38, 0, 0.15), 0.05]],
	&"dance_back": [["fl", 9, 16, Vector3(0.24, 0, -0.36), 0.07], ["fr", 14, 21, Vector3(-0.32, 0, -0.40), 0.09], ["fl", 20, 26, Vector3(0.36, 0, 0.16), 0.06], ["fr", 30, 38, Vector3(-0.4, 0, 0), 0.05]],
	&"dance_end": [["fr", 1, 8, Vector3(-0.38, 0, -0.18), 0.05], ["fl", 10, 18, Vector3(0.24, 0, 0.42), 0.08], ["fr", 44, 53, Vector3(-0.4, 0, 0), 0.06], ["fl", 52, 60, Vector3(0.38, 0, 0.15), 0.05]]}

const STROKES: Dictionary = {&"judgement": Vector2i(8, 21), &"silent_execution": Vector2i(18, 22), &"dance_of_blades": Vector2i(12, 19), &"dance_thrust": Vector2i(11, 14), &"dance_left": Vector2i(10, 18), &"dance_right": Vector2i(10, 18), &"dance_back": Vector2i(8, 16), &"dance_end": Vector2i(17, 25), &"predators_step": Vector2i(-2, -1), &"predators_step_left": Vector2i(-2, -1)}
const AFTER: Dictionary = {&"dance_thrust": [&"dance_of_blades", 27], &"dance_left": [&"dance_of_blades", 27], &"dance_right": [&"dance_left", 27], &"dance_back": [&"dance_of_blades", 27], &"dance_end": [&"dance_of_blades", 27], &"predators_step": [&"guard_parry", 9], &"predators_step_left": [&"guard_parry", 9], &"judgement": [&"guard_parry", 9]}
