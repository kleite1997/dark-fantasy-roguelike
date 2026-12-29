class_name CursePoses
extends RefCounted
## The moves in which one body begins and the other one ends. Both know the whole move, for in the middle of it both are drawn
## (BodyChange): the same feet, the same iron, the same way of going. ArtPoses explains the channels and teaches these.

const MAN: Dictionary = {
	# He winds up as for the Reap, and it winds on without him.
	&"offensive_metamorphosis": [
		{"t": 6, "hip": Vector3(-0.08, 1.08, -0.04), "hipr": Vector3(8, -24, 0), "chestr": Vector3(10, -26, -4), "headr": Vector3(-6, 44, 0), "hr": Vector3(-0.49, 1.24, 0.0), "way": Vector3(-0.66, 0.08, -0.74), "slip": 0.43, "gap": 0.75, "flat": Vector3(0.1, 1, 0.1)},
		{"t": 12, "hip": Vector3(-0.10, 1.0, -0.06), "hipr": Vector3(16, -36, -4), "chestr": Vector3(18, -40, -6), "headr": Vector3(-8, 66, 0), "hr": Vector3(-0.52, 1.10, -0.12), "way": Vector3(-0.72, 0.04, -0.70), "slip": 0.80, "gap": 0.40},
		{"t": 18, "hip": Vector3(-0.02, 1.00, 0.12), "hipr": Vector3(14, -8, 0), "chestr": Vector3(18, -36, -3), "headr": Vector3(-8, 42, 0), "hr": Vector3(-0.56, 1.14, 0.06), "way": Vector3(-0.95, 0.0, -0.30), "slip": 0.8, "gap": 0.36},
		{"t": 24, "hip": Vector3(0.06, 0.98, 0.22), "hipr": Vector3(14, 30, 0), "chestr": Vector3(18, 20, 2), "headr": Vector3(-10, -40, 0), "hr": Vector3(0.2, 1.10, 0.86), "way": Vector3(0.5, 0.0, 0.86)},
		{"t": 44, "hr": Vector3(-0.26, 1.28, 0.56), "way": Vector3(0.05, 0.44, 0.41)},
		{"t": 47, "hr": Vector3(-0.29, 1.3, 0.57)},
		{"t": 56, "way": Vector3(-0.53, 0.64, -0.09)},
		{"t": 62, "all": true}],
	# It throws the iron up over itself, and whoever is under it when it comes down has both hands on it.
	&"metamorphosis_man": [
		{"t": 8, "hip": Vector3(0, 1.18, -0.02), "hipr": Vector3(3, -10, 0), "chestr": Vector3(0, -12, 0), "headr": Vector3(4, 18, 0), "hr": Vector3(-0.22, 1.90, 0.18), "way": Vector3(-0.05, 0.74, -0.66), "slip": 0.62, "gap": 0.42, "flat": Vector3(1, 0, 0), "er": Vector3(-0.8, 0.2, 0.7), "el": Vector3(0.8, 0.2, 0.7), "hl": Vector3(0.4, 1.15, 0.2)},
		{"t": 15, "hip": Vector3(0, 1.20, 0.02), "chestr": Vector3(-3, -6, 0), "headr": Vector3(6, 8, 0), "hr": Vector3(-0.12, 2, 0.2), "way": Vector3(-0.02, 0.66, -0.74), "slip": 0.7, "gap": 0.38, "rr": 20.0},
		{"t": 18, "hip": Vector3(0, 1.10, 0.18), "hipr": Vector3(12, 2, 0), "chestr": Vector3(4, 0, 0), "headr": Vector3(-20, 0, 0), "hr": Vector3(-0.09, 1.90, 0.56), "way": Vector3(0, 0.92, 0.40), "hl": Vector3(0.41, 1.17, 0.24)},
		{"t": 21, "hard": true, "hip": Vector3(0, 0.94, 0.24), "hipr": Vector3(18, 2, 0), "chestr": Vector3(18, 0, 0), "headr": Vector3(-36, 0, 0), "hr": Vector3(-0.08, 1.12, 1.06), "way": Vector3(0, -0.04, 1.0), "slip": 0.6, "gap": 0.42, "er": Vector3(-0.9, -0.3, 0.0), "el": Vector3(0.9, -0.3, 0.0), "rr": 34.0},
		{"t": 28, "hip": Vector3(0, 0.92, 0.24), "chestr": Vector3(20, 0, 0), "headr": Vector3(-34, 0, 0), "hr": Vector3(-0.08, 1.08, 1.04), "way": Vector3(0, -0.02, 1.0)},
		{"t": 40, "hip": Vector3(0.0, 1.04, 0.08), "hipr": Vector3(10, 0, 0), "chestr": Vector3(12, 0, 0), "headr": Vector3(-16, 0, 0), "hr": Vector3(-0.25, 1.24, 0.77), "way": Vector3(0.08, 0.34, 0.94), "slip": 0.24, "gap": 0.64, "rr": 0.0, "hl": Vector3(0.29, 1.2, 0.22)},
		{"t": 44, "el": Vector3(0.81, -0.5, -0.09), "gap": 0.62, "hr": Vector3(-0.35, 1.33, 0.44), "slip": 0.17, "way": Vector3(0.4, 0.82, 0.41)},
		{"t": 51, "gap": 0.75, "hl": Vector3(0.25, 1.15, 0.28), "hr": Vector3(-0.34, 1.46, 0.41), "slip": 0.0, "way": Vector3(-0.71, 0.47, 0.53)},
		{"t": 58, "all": true}],
	# Not a blow of his. It takes him in the stomach, and he holds on to the pole for as long as he has the hands for it.
	&"taken_back_wolf": [
		{"t": 6, "hip": Vector3(0, 1.02, -0.06), "hipr": Vector3(18, -4, 0), "chestr": Vector3(26, -6, 0), "headr": Vector3(10, 8, 0), "hr": Vector3(-0.38, 1.14, 0.50), "way": Vector3(-0.42, 0.84, 0.34), "slip": 0.2, "gap": 0.6},
		{"t": 14, "hip": Vector3(-0.04, 0.96, -0.08), "hipr": Vector3(24, -8, -4), "chestr": Vector3(36, -10, -4), "headr": Vector3(18, 10, 6), "hr": Vector3(-0.46, 1.0, 0.52), "way": Vector3(-0.60, 0.70, 0.38)},
		{"t": 33, "way": Vector3(-0.72, 0.67, 0.07)},
		{"t": 44, "all": true}],
	&"taken_back_man": [
		{"t": 10, "hip": Vector3(0, 0.96, -0.04), "hipr": Vector3(24, 0, 0), "chestr": Vector3(36, 4, 0), "headr": Vector3(18, 0, 0), "hr": Vector3(-0.42, 1.06, 0.52), "way": Vector3(-0.50, 0.78, 0.36), "slip": 0.2, "gap": 0.6},
		{"t": 22, "hip": Vector3(0, 0.94, -0.02), "hipr": Vector3(22, 4, 2), "chestr": Vector3(34, 6, 2), "headr": Vector3(16, -4, 4), "hr": Vector3(-0.40, 1.08, 0.54), "way": Vector3(-0.44, 0.82, 0.34)},
		{"t": 32, "hip": Vector3(0, 1.04, 0.0), "chestr": Vector3(20, 2, 0), "headr": Vector3(6, 0, 0)},
		{"t": 44, "all": true}],
	# The pole stays where it is, in the right hand and out of the way. The left one does this by itself.
	&"echo_claw": [
		{"t": 5, "hip": Vector3(0.02, 1.04, 0.02), "hipr": Vector3(10, 24, 0), "chestr": Vector3(12, 30, 6), "headr": Vector3(-8, -44, 0), "gl": 0.0, "hl": Vector3(0.81, 1.56, 0.14), "el": Vector3(0.9, 0.2, -0.5), "hr": Vector3(-0.66, 1.03, 0.24), "way": Vector3(-0.32, 0.68, 0.63), "slip": 0.07},
		{"t": 9, "hip": Vector3(0.0, 1.0, 0.24), "hipr": Vector3(12, 2, 0), "chestr": Vector3(14, 4, 0), "headr": Vector3(-10, -4, 0), "hl": Vector3(0.45, 1.18, 0.85), "hr": Vector3(-0.61, 1.16, 0.09), "way": Vector3(-0.86, 0.36, 0.30), "er": Vector3(-1.35, -1.23, -0.28), "gap": 0.81, "slip": 0.0},
		{"t": 12, "hard": true, "hip": Vector3(-0.04, 0.97, 0.30), "hipr": Vector3(14, -18, 0), "chestr": Vector3(16, -26, -6), "headr": Vector3(-10, 40, 0), "hl": Vector3(-0.10, 1.10, 0.78), "hr": Vector3(-0.56, 1.18, -0.12), "way": Vector3(-0.92, 0.34, -0.10)},
		{"t": 16, "chestr": Vector3(18, -32, -8), "hl": Vector3(-0.18, 0.98, 0.64)},
		{"t": 24, "hip": Vector3(0, 1.06, 0.12), "hipr": Vector3(8, -8, 0), "chestr": Vector3(10, -12, -2), "headr": Vector3(-2, 20, 0), "hl": Vector3(0.20, 1.10, 0.52), "hr": Vector3(-0.46, 1.24, 0.24), "way": Vector3(-0.70, 0.60, 0.36)},
		{"t": 28, "gap": 0.76, "hr": Vector3(-0.47, 1.36, 0.2), "slip": 0.02, "way": Vector3(-0.3, 0.8, 0.5)},
		{"t": 32, "gap": 0.69, "hr": Vector3(-0.38, 1.35, 0.21), "slip": 0.1, "way": Vector3(-0.48, 0.74, 0.33)},
		{"t": 35, "hr": Vector3(-0.41, 1.55, 0.32), "slip": 0.15, "way": Vector3(-0.59, 0.76, -0.05)},
		{"t": 36, "all": true}]}

const WOLF: Dictionary = {
	&"offensive_metamorphosis": [
		{"t": 6, "hip": Vector3(-0.10, 0.92, -0.10), "hipr": Vector3(22, -26, -4), "chestr": Vector3(24, -36, -6), "neckr": Vector3(70, 50, 0), "look": Vector3(12, 20, 0), "jaw": 10.0, "hr": Vector3(-0.84, 1.04, -0.02), "aim": Vector3(-0.80, 0.0, -0.60), "out": 0.62, "hl": Vector3(0.34, 1.0, 0.62)},
		{"t": 13, "hip": Vector3(-0.12, 0.84, -0.12), "hipr": Vector3(28, -36, -6), "chestr": Vector3(28, -50, -10), "neckr": Vector3(78, 64, 0), "look": Vector3(12, 24, 0), "jaw": 34.0, "hr": Vector3(-0.96, 1.02, -0.20), "aim": Vector3(-0.80, -0.04, -0.60), "out": 0.64},
		{"t": 17.5, "hip": Vector3(-0.02, 0.90, 0.10), "hipr": Vector3(24, -4, 0), "chestr": Vector3(26, -34, -6), "neckr": Vector3(74, 34, 0), "hr": Vector3(-0.98, 1.10, 0.20), "aim": Vector3(-0.99, 0.0, -0.05), "jaw": 48.0, "hl": Vector3(0.66, 1.10, 0.40)},
		{"t": 21, "hip": Vector3(0.06, 0.92, 0.28), "hipr": Vector3(24, 24, 2), "chestr": Vector3(26, 18, 6), "neckr": Vector3(74, -22, 0), "look": Vector3(14, -8, 0), "hr": Vector3(-0.2, 1.08, 1.14), "aim": Vector3(-0.10, 0.02, 1.0), "hl": Vector3(0.92, 1.16, -0.20), "rl": 0.0, "rr": 24.0, "out": 0.66},
		{"t": 25, "hip": Vector3(0.12, 0.88, 0.28), "hipr": Vector3(26, 36, 4), "chestr": Vector3(28, 46, 10), "neckr": Vector3(76, -50, 0), "look": Vector3(16, -20, 0), "hr": Vector3(0.5, 1.02, 0.92), "aim": Vector3(0.92, -0.06, 0.36), "jaw": 54.0, "out": 0.66},
		{"t": 31, "hip": Vector3(0.14, 0.82, 0.24), "chestr": Vector3(34, 52, 12), "hr": Vector3(0.56, 0.89, 0.63), "aim": Vector3(0.82, -0.26, -0.46), "jaw": 24.0, "rr": 14.0, "el": Vector3(0.83, 0.52, -0.93), "out": 0.64},
		{"t": 42, "hip": Vector3(0.08, 0.86, 0.12), "hipr": Vector3(24, 20, 2), "chestr": Vector3(32, 26, 4), "neckr": Vector3(76, -26, 0), "look": Vector3(14, -8, 0), "hr": Vector3(0.22, 0.9, 0.98), "aim": Vector3(0.85, -0.03, 0.52), "out": 0.54, "hl": Vector3(0.72, 0.80, 0.30), "rr": 0.0},
		{"t": 50, "hr": Vector3(-0.42, 0.96, 0.88), "aim": Vector3(0.38, -0.33, 0.86), "out": 0.68, "chestr": Vector3(32, 2, 0), "el": Vector3(0.37, 0.39, -1.51)},
		{"t": 62, "all": true}],
	&"metamorphosis_man": [
		{"t": 4, "hr": Vector3(-0.78, 1.30, 0.46), "aim": Vector3(-0.44, 0.40, 0.72), "out": 0.55, "chestr": Vector3(20, -20, -4)},
		{"t": 8, "hip": Vector3(0, 1.06, -0.02), "hipr": Vector3(8, -14, 0), "chestr": Vector3(4, -20, -4), "neckr": Vector3(48, 22, 0), "look": Vector3(8, 8, 0), "jaw": 46.0, "hr": Vector3(-0.44, 2.10, 0.18), "aim": Vector3(-0.10, 0.74, -0.66), "out": 0.60, "hl": Vector3(0.66, 1.40, 0.62)},
		{"t": 14, "hip": Vector3(0, 1.10, 0.04), "chestr": Vector3(0, -10, 0), "neckr": Vector3(44, 12, 0), "hr": Vector3(-0.30, 2.18, 0.20), "aim": Vector3(-0.04, 0.66, -0.74), "jaw": 30.0, "hl": Vector3(0.40, 1.50, 0.70)},
		{"t": 19, "er": Vector3(-0.97, -0.17, -0.78), "hr": Vector3(-0.23, 1.44, 0.96), "out": 0.68},
		{"t": 21, "hip": Vector3(0, 0.96, 0.24), "hipr": Vector3(18, 2, 0), "chestr": Vector3(20, 0, 0), "neckr": Vector3(70, 0, 0), "hr": Vector3(-0.10, 1.20, 1.16), "aim": Vector3(0, -0.04, 1.0), "jaw": 6.0},
		{"t": 58, "all": true}],
	&"taken_back_wolf": [
		{"t": 9, "aim": Vector3(-0.48, -0.23, 0.85), "hr": Vector3(-0.66, 0.86, 0.43), "out": 0.49},
		{"t": 14, "hip": Vector3(-0.04, 0.82, -0.12), "hipr": Vector3(32, -8, -4), "chestr": Vector3(48, -12, -4), "neckr": Vector3(104, 12, 0), "look": Vector3(34, 0, 8), "jaw": 10.0, "hr": Vector3(-0.72, 0.90, 0.48), "aim": Vector3(-0.7, 0.09, 0.7), "out": 0.5, "hl": Vector3(0.30, 0.80, 0.70)},
		{"t": 22, "hip": Vector3(-0.02, 0.76, -0.14), "chestr": Vector3(50, -6, 0), "neckr": Vector3(108, 6, 0), "look": Vector3(36, 0, -6), "jaw": 24.0, "hr": Vector3(-0.74, 0.82, 0.48), "aim": Vector3(-0.56, -0.20, 0.80)},
		{"t": 30, "hip": Vector3(0, 0.90, 0.0), "hipr": Vector3(18, 0, 0), "chestr": Vector3(18, -4, 0), "neckr": Vector3(56, 4, 0), "look": Vector3(2, 0, 0), "jaw": 50.0},
		{"t": 44, "all": true}],
	&"taken_back_man": [
		{"t": 6, "hip": Vector3(0, 0.90, -0.06), "hipr": Vector3(26, 0, 0), "chestr": Vector3(38, 6, 0), "neckr": Vector3(88, -6, 0), "look": Vector3(26, 0, -10), "jaw": 40.0, "hr": Vector3(-0.72, 0.94, 0.46), "aim": Vector3(-0.56, 0.10, 0.80), "out": 0.5, "hl": Vector3(0.34, 0.86, 0.66)},
		{"t": 10, "aim": Vector3(-0.8, 0.23, 0.56), "el": Vector3(1.28, 0.94, -1.6), "er": Vector3(-0.63, -0.08, -1.37), "hl": Vector3(0.34, 0.86, 0.59), "hr": Vector3(-0.7, 1.04, 0.49), "out": 0.59},
		{"t": 14, "hip": Vector3(0, 0.84, -0.08), "hipr": Vector3(28, 2, 0), "chestr": Vector3(44, 6, 0), "neckr": Vector3(98, -4, 0), "look": Vector3(34, 0, 8), "jaw": 14.0, "aim": Vector3(-0.56, 0.50, 0.60), "el": Vector3(1.38, 1.07, -1.51), "hl": Vector3(0.37, 0.85, 0.59), "hr": Vector3(-0.83, 1, 0.51), "out": 0.57},
		{"t": 27, "aim": Vector3(-0.48, 0.11, 0.87), "el": Vector3(1, 0.66, -1.23), "er": Vector3(-0.59, 0.27, -1.58), "hr": Vector3(-0.78, 0.81, 0.25), "out": 0.55},
		{"t": 44, "all": true}],
	# Only its arm is ever seen in this one.
	&"echo_claw": [
		{"t": 5, "hip": Vector3(0.02, 1.0, 0.02), "chestr": Vector3(16, 30, 6), "hl": Vector3(0.86, 1.60, 0.10), "el": Vector3(0.9, 0.2, -0.5)},
		{"t": 9, "hip": Vector3(0, 0.96, 0.24), "chestr": Vector3(18, 4, 0), "hl": Vector3(0.60, 1.38, 1.0)},
		{"t": 12, "hard": true, "chestr": Vector3(20, -26, -6), "hl": Vector3(-0.10, 1.06, 1.12)},
		{"t": 16, "hl": Vector3(-0.20, 0.92, 0.94)},
		{"t": 24, "hl": Vector3(0.22, 1.06, 0.70)},
		{"t": 36, "all": true}],
	# It straightens. The head stops, the jaws are shut, the other hand goes to the pole, and for one thrust nothing of it moves that need not.
	&"human_vestige": [
		{"t": 6, "hip": Vector3(-0.02, 1.02, -0.06), "hipr": Vector3(8, -26, 0), "chestr": Vector3(10, -30, 0), "neckr": Vector3(44, 48, 0), "look": Vector3(2, 6, 0), "jaw": 0.0, "hr": Vector3(-0.46, 1.24, 0.42), "aim": Vector3(-0.02, 0.04, 1.0), "out": 0.62, "both": 1.0, "er": Vector3(-0.8, -0.2, -0.8), "el": Vector3(0.4, -0.7, -0.4)},
		{"t": 9.5, "hip": Vector3(-0.02, 1.00, 0.06), "hr": Vector3(-0.46, 1.26, 0.48)},
		{"t": 12, "hard": true, "hip": Vector3(0.0, 0.94, 0.28), "hipr": Vector3(12, -10, 0), "chestr": Vector3(12, -8, 0), "neckr": Vector3(50, 14, 0), "look": Vector3(4, 2, 0), "hr": Vector3(-0.22, 1.26, 1.24), "aim": Vector3(0.06, -0.02, 1.0)},
		{"t": 20, "hip": Vector3(0.0, 0.93, 0.28), "hr": Vector3(-0.22, 1.25, 1.22), "both": 1.0},
		{"t": 28, "hip": Vector3(0, 0.98, 0.10), "chestr": Vector3(16, -12, 0), "neckr": Vector3(56, 14, 0), "hr": Vector3(-0.50, 1.10, 0.80), "aim": Vector3(-0.22, -0.18, 0.95), "both": 0.0, "hl": Vector3(0.44, 1.0, 0.60), "jaw": 8.0},
		{"t": 44, "all": true}]}

const WALKS: Dictionary = {
	&"offensive_metamorphosis": [["fr", 1, 7, Vector3(-0.36, 0, -0.20), 0.06], ["fl", 10, 18, Vector3(0.32, 0, 0.44), 0.12], ["fr", 17, 25, Vector3(-0.38, 0, -0.10), 0.08], ["fr", 40, 48, Vector3(-0.40, 0, 0.0), 0.06], ["fl", 48, 56, Vector3(0.40, 0, 0.08), 0.05]],
	&"metamorphosis_man": [["fl", 1, 8, Vector3(0.30, 0, 0.10), 0.07], ["fl", 11, 19, Vector3(0.24, 0, 0.46), 0.14], ["fr", 16, 24, Vector3(-0.30, 0, -0.14), 0.08], ["fr", 36, 44, Vector3(-0.38, 0, 0.0), 0.05], ["fl", 44, 52, Vector3(0.38, 0, 0.14), 0.05]],
	&"taken_back_wolf": [["fr", 4, 11, Vector3(-0.40, 0, -0.18), 0.05], ["fl", 16, 23, Vector3(0.42, 0, 0.10), 0.05], ["fr", 30, 38, Vector3(-0.40, 0, 0.0), 0.05]],
	&"taken_back_man": [["fl", 3, 10, Vector3(0.36, 0, 0.18), 0.05], ["fr", 18, 25, Vector3(-0.36, 0, -0.08), 0.05], ["fl", 32, 40, Vector3(0.38, 0, 0.14), 0.05]],
	&"echo_claw": [["fl", 1, 8, Vector3(0.24, 0, 0.44), 0.08], ["fr", 5, 13, Vector3(-0.32, 0, -0.16), 0.07], ["fr", 21, 28, Vector3(-0.38, 0, 0.0), 0.05], ["fl", 28, 35, Vector3(0.38, 0, 0.14), 0.05]],
	&"human_vestige": [["fr", 1, 6, Vector3(-0.38, 0, -0.26), 0.05], ["fl", 5, 12, Vector3(0.26, 0, 0.50), 0.08], ["fr", 12, 19, Vector3(-0.36, 0, -0.16), 0.05], ["fr", 26, 34, Vector3(-0.40, 0, 0.0), 0.05], ["fl", 34, 42, Vector3(0.40, 0, 0.06), 0.05]]}
const CARRIES: Dictionary = {"offensive_metamorphosis": Vector3(-2, -1, 1), "metamorphosis_man": Vector3(-2, -1, 1), "taken_back_wolf": Vector3(-2, -1, 1), "taken_back_man": Vector3(-2, -1, 1), "echo_claw": Vector3(-2, -1, 1)}
const STROKES: Dictionary = {&"offensive_metamorphosis": Vector2i(16, 26), &"metamorphosis_man": Vector2i(17, 23), &"human_vestige": Vector2i(10, 14)}
