class_name SinPoses
extends RefCounted
## The new ways of the Last Sin that are on trial (ArtsSim.sin), as drawn extremes; see UltimatePoses for the one in the game. In all of
## them one stroke is begun by the man and ended by the wolf: both bodies are behind the same iron on the same ticks, and limb after
## limb goes over while it is on its way (TURNS).

const MAN: Dictionary = {
	# All three: the bowed head of the first, the unbroken stroke of the second, the watch of the third.
	&"last_sin_d": [
		{"t": 5.33, "hr": Vector3(-0.47, 1.14, 0.40), "way": Vector3(-0.10, 0.25, 0.96), "slip": 0.3, "gap": 0.40, "er": Vector3(-0.8, -0.6, -0.4), "el": Vector3(0.8, -0.6, -0.1)},
		{"t": 10.66, "hip": Vector3(0, 1.15, 0), "hipr": Vector3(4, -4, 0), "chestr": Vector3(9, -6, 0), "headr": Vector3(12, 6, 0), "hr": Vector3(-0.3, 1.08, 0.36), "way": Vector3(0.16, -0.4, 0.88), "slip": 0.3, "gap": 0.46},
		{"t": 15.58, "hip": Vector3(0, 1.1, -0.02), "hipr": Vector3(8, -6, 0), "chestr": Vector3(18, -8, 0), "headr": Vector3(30, 6, 0), "hr": Vector3(-0.31, 1, 0.36), "way": Vector3(0.2, -0.5, 0.8), "slip": 0.32, "gap": 0.44},
		{"t": 19.68, "chestr": Vector3(9, -6, 0), "hip": Vector3(0, 1.13, -0.01), "hr": Vector3(-0.31, 1.05, 0.36)},
		{"t": 25.42, "chestr": Vector3(23, -10, 1), "hip": Vector3(0, 1.07, -0.03), "headr": Vector3(36, 4, 3), "hr": Vector3(-0.32, 0.95, 0.38)},
		{"t": 28.7, "chestr": Vector3(15, -8, 1), "hip": Vector3(0, 1.09, -0.02), "hr": Vector3(-0.31, 0.99, 0.37)},
		{"t": 33.62, "chestr": Vector3(27, -12, 2), "hip": Vector3(-0.02, 1.03, -0.04), "headr": Vector3(40, 2, 4), "hr": Vector3(-0.33, 0.92, 0.38)},
		{"t": 40, "hr": Vector3(-0.44, 1.00, 0.62), "way": Vector3(-0.62, -0.20, 0.76), "slip": 0.92, "gap": 0.40, "hl": Vector3(0.0, 1.0, 0.50)},
		{"t": 48, "hip": Vector3(-0.12, 0.88, -0.08), "hipr": Vector3(16, -42, 0), "chestr": Vector3(14, -38, -6), "headr": Vector3(-10, 76, 0), "hr": Vector3(-0.42, 1.06, -0.24), "way": Vector3(-0.56, 0.05, -0.83), "slip": 0.92, "gap": 0.37, "hl": Vector3(0.03, 1.1, 0.43)},
		{"t": 57, "hip": Vector3(-0.13, 0.85, -0.09), "hipr": Vector3(17, -43, 0), "chestr": Vector3(15, -39, -6), "headr": Vector3(-10, 78, 0), "hr": Vector3(-0.42, 1.04, -0.25), "way": Vector3(-0.55, 0.04, -0.84), "slip": 0.92, "gap": 0.37},
		{"t": 61, "hip": Vector3(-0.02, 0.88, 0.12), "hipr": Vector3(16, -8, 0), "chestr": Vector3(15, -38, -3), "headr": Vector3(-10, 42, 0), "hr": Vector3(-0.56, 1.07, 0.05), "way": Vector3(-0.92, -0.05, -0.38), "slip": 0.80, "gap": 0.36},
		{"t": 66, "hip": Vector3(0.06, 0.84, 0.26), "hipr": Vector3(17, 26, 0), "chestr": Vector3(19, 8, 2), "headr": Vector3(-16, -30, 0), "hr": Vector3(-0.06, 1.06, 0.84), "way": Vector3(-0.02, -0.02, 1.0), "rr": 30.0, "gap": 0.46, "slip": 0.83},
		{"t": 69, "hipr": Vector3(18, 40, 0), "chestr": Vector3(20, 30, 5), "headr": Vector3(-16, -62, 0), "hr": Vector3(0.38, 1.04, 0.72), "way": Vector3(0.90, 0.0, 0.42), "gap": 0.60},
		{"t": 72, "hard": true, "hip": Vector3(0.12, 0.80, 0.34), "hipr": Vector3(18, 47, 0), "chestr": Vector3(20, 40, 6), "headr": Vector3(-14, -74, 0), "hr": Vector3(0.50, 1.04, 0.46), "way": Vector3(0.97, 0.02, -0.20), "slip": 0.82, "gap": 0.46, "rr": 50.0},
		{"t": 104, "all": true}],
	# C, the craft. Hardly a breath, and the wolf is there; what it is worth is up to who plays it.
	&"last_sin_c": [
		{"t": 4, "hr": Vector3(-0.47, 1.14, 0.40), "way": Vector3(-0.10, 0.25, 0.96), "slip": 0.3, "gap": 0.40, "er": Vector3(-0.8, -0.6, -0.4), "el": Vector3(0.8, -0.6, -0.1)},
		{"t": 9, "hip": Vector3(0, 1.15, 0), "hipr": Vector3(4, -4, 0), "chestr": Vector3(9, -6, 0), "headr": Vector3(12, 6, 0), "hr": Vector3(-0.3, 1.08, 0.36), "way": Vector3(0.16, -0.4, 0.88), "slip": 0.3, "gap": 0.46},
		{"t": 14, "hr": Vector3(-0.44, 1.00, 0.62), "way": Vector3(-0.62, -0.20, 0.76), "slip": 0.92, "gap": 0.40, "hl": Vector3(0.0, 1.0, 0.50)},
		{"t": 19, "hip": Vector3(-0.12, 0.88, -0.08), "hipr": Vector3(16, -42, 0), "chestr": Vector3(14, -38, -6), "headr": Vector3(-10, 76, 0), "hr": Vector3(-0.42, 1.06, -0.24), "way": Vector3(-0.56, 0.05, -0.83), "slip": 0.92, "gap": 0.37, "hl": Vector3(0.03, 1.1, 0.43)},
		{"t": 27, "hip": Vector3(-0.13, 0.85, -0.09), "hipr": Vector3(17, -43, 0), "chestr": Vector3(15, -39, -6), "headr": Vector3(-10, 78, 0), "hr": Vector3(-0.42, 1.04, -0.25), "way": Vector3(-0.55, 0.04, -0.84), "slip": 0.92, "gap": 0.37},
		{"t": 31, "hip": Vector3(-0.02, 0.88, 0.12), "hipr": Vector3(16, -8, 0), "chestr": Vector3(15, -38, -3), "headr": Vector3(-10, 42, 0), "hr": Vector3(-0.56, 1.07, 0.05), "way": Vector3(-0.92, -0.05, -0.38), "slip": 0.80, "gap": 0.36},
		{"t": 36, "hip": Vector3(0.06, 0.84, 0.26), "hipr": Vector3(17, 26, 0), "chestr": Vector3(19, 8, 2), "headr": Vector3(-16, -30, 0), "hr": Vector3(-0.06, 1.06, 0.84), "way": Vector3(-0.02, -0.02, 1.0), "rr": 30.0, "gap": 0.46, "slip": 0.83},
		{"t": 39, "hipr": Vector3(18, 40, 0), "chestr": Vector3(20, 30, 5), "headr": Vector3(-16, -62, 0), "hr": Vector3(0.38, 1.04, 0.72), "way": Vector3(0.90, 0.0, 0.42), "gap": 0.60},
		{"t": 42, "hard": true, "hip": Vector3(0.12, 0.80, 0.34), "hipr": Vector3(18, 47, 0), "chestr": Vector3(20, 40, 6), "headr": Vector3(-14, -74, 0), "hr": Vector3(0.50, 1.04, 0.46), "way": Vector3(0.97, 0.02, -0.20), "slip": 0.82, "gap": 0.46, "rr": 50.0},
		{"t": 74, "all": true}],
	# The last stroke of C and D, when he asks for it: up, still, with a man's arm and a man's head in it, and down.
	&"last_sin_sentence": [
		{"t": 14, "hip": Vector3(0, 1.10, 0.0), "hipr": Vector3(8, 0, 0), "chestr": Vector3(8, 0, 0), "headr": Vector3(-10, 0, 0), "hr": Vector3(-0.20, 1.60, 0.52), "way": Vector3(-0.05, 0.98, 0.10), "slip": 0.66, "gap": 0.42, "er": Vector3(-0.8, 0.0, 0.5), "el": Vector3(0.8, 0.0, 0.5), "rr": 0.0},
		{"t": 24, "hip": Vector3(0, 1.20, 0.02), "hipr": Vector3(3, 0, 0), "chestr": Vector3(-3, 0, 0), "headr": Vector3(2, 0, 0), "hr": Vector3(-0.10, 2.02, 0.20), "way": Vector3(-0.02, 0.80, -0.58), "slip": 0.72, "gap": 0.40},
		{"t": 38, "hip": Vector3(0, 1.20, 0.02), "chestr": Vector3(-5, 0, 0), "headr": Vector3(4, 0, 0), "hr": Vector3(-0.10, 2.04, 0.14), "way": Vector3(-0.02, 0.62, -0.78), "slip": 0.72, "gap": 0.40},
		{"t": 42, "hip": Vector3(0, 1.08, 0.18), "hipr": Vector3(14, 0, 0), "chestr": Vector3(4, 0, 0), "headr": Vector3(-26, 0, 0), "hr": Vector3(-0.09, 1.98, 0.52), "way": Vector3(0, 0.92, 0.40)},
		{"t": 45, "hard": true, "hip": Vector3(0, 0.80, 0.22), "hipr": Vector3(28, 0, 0), "chestr": Vector3(28, 0, 0), "headr": Vector3(-50, 0, 0), "hr": Vector3(-0.08, 0.86, 1.16), "way": Vector3(0, -0.40, 0.92), "er": Vector3(-0.9, -0.2, 0.0), "el": Vector3(0.9, -0.2, 0.0)},
		{"t": 50, "gap": 0.43, "hr": Vector3(-0.13, 0.82, 1.15), "slip": 0.66, "way": Vector3(0, -0.4, 0.92)},
		{"t": 66, "hip": Vector3(0, 0.76, 0.18), "chestr": Vector3(32, 0, 0), "headr": Vector3(-20, 0, 0), "hr": Vector3(-0.14, 0.81, 1.13), "way": Vector3(0, -0.38, 0.92), "gap": 0.64, "hl": Vector3(0.28, 1.13, 0.35)},
		{"t": 110, "all": true}],
	# A, the rite. He bows over it, and breathes; then one stroke, begun by one and ended by the other, and after a long stillness one more.
	&"last_sin_a": [
		{"t": 6.5, "hr": Vector3(-0.47, 1.14, 0.40), "way": Vector3(-0.10, 0.25, 0.96), "slip": 0.3, "gap": 0.40, "er": Vector3(-0.8, -0.6, -0.4), "el": Vector3(0.8, -0.6, -0.1)},
		{"t": 13, "hip": Vector3(0, 1.15, 0), "hipr": Vector3(4, -4, 0), "chestr": Vector3(9, -6, 0), "headr": Vector3(12, 6, 0), "hr": Vector3(-0.3, 1.08, 0.36), "way": Vector3(0.16, -0.4, 0.88), "slip": 0.3, "gap": 0.46},
		{"t": 19, "hip": Vector3(0, 1.1, -0.02), "hipr": Vector3(8, -6, 0), "chestr": Vector3(18, -8, 0), "headr": Vector3(30, 6, 0), "hr": Vector3(-0.31, 1, 0.36), "way": Vector3(0.2, -0.5, 0.8), "slip": 0.32, "gap": 0.44},
		{"t": 24, "chestr": Vector3(9, -6, 0), "hip": Vector3(0, 1.13, -0.01), "hr": Vector3(-0.31, 1.05, 0.36)},
		{"t": 31, "chestr": Vector3(23, -10, 1), "hip": Vector3(0, 1.07, -0.03), "headr": Vector3(36, 4, 3), "hr": Vector3(-0.32, 0.95, 0.38)},
		{"t": 35, "chestr": Vector3(15, -8, 1), "hip": Vector3(0, 1.09, -0.02), "hr": Vector3(-0.31, 0.99, 0.37)},
		{"t": 41, "chestr": Vector3(27, -12, 2), "hip": Vector3(-0.02, 1.03, -0.04), "headr": Vector3(40, 2, 4), "hr": Vector3(-0.33, 0.92, 0.38)},
		{"t": 46, "hr": Vector3(-0.44, 1.00, 0.62), "way": Vector3(-0.62, -0.20, 0.76), "slip": 0.92, "gap": 0.40, "hl": Vector3(0.0, 1.0, 0.50)},
		{"t": 54, "hip": Vector3(-0.12, 0.88, -0.08), "hipr": Vector3(16, -42, 0), "chestr": Vector3(14, -38, -6), "headr": Vector3(-10, 76, 0), "hr": Vector3(-0.42, 1.06, -0.24), "way": Vector3(-0.56, 0.05, -0.83), "slip": 0.92, "gap": 0.37, "hl": Vector3(0.03, 1.1, 0.43)},
		{"t": 65, "hip": Vector3(-0.13, 0.85, -0.09), "hipr": Vector3(17, -43, 0), "chestr": Vector3(15, -39, -6), "headr": Vector3(-10, 78, 0), "hr": Vector3(-0.42, 1.04, -0.25), "way": Vector3(-0.55, 0.04, -0.84), "slip": 0.92, "gap": 0.37},
		{"t": 69, "hip": Vector3(-0.02, 0.88, 0.12), "hipr": Vector3(16, -8, 0), "chestr": Vector3(15, -38, -3), "headr": Vector3(-10, 42, 0), "hr": Vector3(-0.56, 1.07, 0.05), "way": Vector3(-0.92, -0.05, -0.38), "slip": 0.80, "gap": 0.36},
		{"t": 74, "hip": Vector3(0.06, 0.84, 0.26), "hipr": Vector3(17, 26, 0), "chestr": Vector3(19, 8, 2), "headr": Vector3(-16, -30, 0), "hr": Vector3(-0.06, 1.06, 0.84), "way": Vector3(-0.02, -0.02, 1.0), "rr": 30.0, "gap": 0.46, "slip": 0.83},
		{"t": 77, "hipr": Vector3(18, 40, 0), "chestr": Vector3(20, 30, 5), "headr": Vector3(-16, -62, 0), "hr": Vector3(0.38, 1.04, 0.72), "way": Vector3(0.90, 0.0, 0.42), "gap": 0.60},
		{"t": 80, "hard": true, "hip": Vector3(0.12, 0.80, 0.34), "hipr": Vector3(18, 47, 0), "chestr": Vector3(20, 40, 6), "headr": Vector3(-14, -74, 0), "hr": Vector3(0.50, 1.04, 0.46), "way": Vector3(0.97, 0.02, -0.20), "slip": 0.82, "gap": 0.46, "rr": 50.0},
		{"t": 110, "hip": Vector3(0, 1.10, 0.0), "hipr": Vector3(8, 0, 0), "chestr": Vector3(8, 0, 0), "headr": Vector3(-10, 0, 0), "hr": Vector3(-0.20, 1.60, 0.52), "way": Vector3(-0.05, 0.98, 0.10), "slip": 0.66, "gap": 0.42, "er": Vector3(-0.8, 0.0, 0.5), "el": Vector3(0.8, 0.0, 0.5), "rr": 0.0},
		{"t": 126, "hip": Vector3(0, 1.20, 0.02), "hipr": Vector3(3, 0, 0), "chestr": Vector3(-3, 0, 0), "headr": Vector3(2, 0, 0), "hr": Vector3(-0.10, 2.02, 0.20), "way": Vector3(-0.02, 0.80, -0.58), "slip": 0.72, "gap": 0.40},
		{"t": 146, "hip": Vector3(0, 1.20, 0.02), "chestr": Vector3(-5, 0, 0), "headr": Vector3(4, 0, 0), "hr": Vector3(-0.10, 2.04, 0.14), "way": Vector3(-0.02, 0.62, -0.78), "slip": 0.72, "gap": 0.40},
		{"t": 150, "hip": Vector3(0, 1.08, 0.18), "hipr": Vector3(14, 0, 0), "chestr": Vector3(4, 0, 0), "headr": Vector3(-26, 0, 0), "hr": Vector3(-0.09, 1.98, 0.52), "way": Vector3(0, 0.92, 0.40)},
		{"t": 153, "hard": true, "hip": Vector3(0, 0.80, 0.22), "hipr": Vector3(28, 0, 0), "chestr": Vector3(28, 0, 0), "headr": Vector3(-50, 0, 0), "hr": Vector3(-0.08, 0.86, 1.16), "way": Vector3(0, -0.40, 0.92), "er": Vector3(-0.9, -0.2, 0.0), "el": Vector3(0.9, -0.2, 0.0)},
		{"t": 161, "gap": 0.43, "hr": Vector3(-0.13, 0.82, 1.15), "slip": 0.66, "way": Vector3(0, -0.4, 0.92)},
		{"t": 182, "hip": Vector3(0, 0.76, 0.18), "chestr": Vector3(32, 0, 0), "headr": Vector3(-20, 0, 0), "hr": Vector3(-0.14, 0.81, 1.13), "way": Vector3(0, -0.38, 0.92), "gap": 0.64, "hl": Vector3(0.28, 1.13, 0.35)},
		{"t": 226, "all": true}],
	# B, the hunt. No waiting: every stroke is thrown out of the last, and with each of them there is less of the man. His head is the last to go.
	&"last_sin_b": [
		{"t": 12, "hip": Vector3(-0.04, 1.08, 0.02), "hipr": Vector3(6, -18, 0), "chestr": Vector3(6, -30, -4), "headr": Vector3(-4, 44, 0), "hr": Vector3(-0.56, 1.44, 0.18), "way": Vector3(-0.88, 0.24, -0.3), "slip": 0.72, "gap": 0.46},
		{"t": 15, "hip": Vector3(0, 1.05, 0.12), "hipr": Vector3(8, 4, 0), "chestr": Vector3(9, -14, 0), "headr": Vector3(-6, 8, 0), "hr": Vector3(-0.42, 1.36, 0.58), "way": Vector3(-0.8, 0.06, 0.58), "slip": 0.76, "gap": 0.44},
		{"t": 17, "hip": Vector3(0.02, 1.03, 0.17), "hipr": Vector3(9, 16, 0), "chestr": Vector3(10, 6, 2), "headr": Vector3(-6, -20, 0), "hr": Vector3(-0.08, 1.28, 0.8), "way": Vector3(-0.1, -0.04, 1), "slip": 0.78, "gap": 0.44},
		{"t": 20, "hip": Vector3(0.05, 1.02, 0.2), "hipr": Vector3(9, 30, 0), "chestr": Vector3(10, 26, 4), "headr": Vector3(-6, -54, 0), "hr": Vector3(0.32, 1.18, 0.68), "way": Vector3(0.88, -0.14, 0.42), "slip": 0.78, "gap": 0.46, "rr": 18.0},
		{"t": 26, "hip": Vector3(0.08, 1.04, 0.12), "hipr": Vector3(8, 32, 0), "chestr": Vector3(9, 34, 0), "headr": Vector3(-6, -62, 0), "hr": Vector3(0.42, 1.24, 0.44), "way": Vector3(0.94, 0.10, -0.24), "slip": 0.70, "gap": 0.48, "rr": 10.0},
		{"t": 36, "hip": Vector3(0.08, 1.02, 0.08), "hipr": Vector3(9, 14, -4), "chestr": Vector3(10, 30, -4), "headr": Vector3(-7, -42, 4), "hr": Vector3(0.42, 1.24, 0.6), "way": Vector3(0.96, 0.02, 0.24), "slip": 0.74, "gap": 0.46, "rr": 0.0, "flat": Vector3(0.1, 1, 0.1)},
		{"t": 40, "hip": Vector3(0.02, 1.02, 0.14), "hipr": Vector3(8, -10, 0), "chestr": Vector3(10, 2, 0), "headr": Vector3(-6, 8, 0), "hr": Vector3(-0.02, 1.3, 0.82), "way": Vector3(0.04, 0.02, 1), "slip": 0.78, "gap": 0.46},
		{"t": 43, "hip": Vector3(-0.04, 1.03, 0.14), "hipr": Vector3(7, -28, 2), "chestr": Vector3(9, -24, -2), "headr": Vector3(-5, 50, 0), "hr": Vector3(-0.48, 1.36, 0.56), "way": Vector3(-0.92, 0.12, 0.36), "slip": 0.76, "gap": 0.48},
		{"t": 56, "hip": Vector3(-0.12, 0.88, -0.08), "hipr": Vector3(16, -42, 0), "chestr": Vector3(14, -38, -6), "headr": Vector3(-10, 76, 0), "hr": Vector3(-0.42, 1.06, -0.24), "way": Vector3(-0.56, 0.05, -0.83), "slip": 0.92, "gap": 0.37, "hl": Vector3(0.05, 1.1, 0.37)},
		{"t": 61, "hip": Vector3(-0.13, 0.85, -0.09), "hipr": Vector3(17, -43, 0), "chestr": Vector3(15, -39, -6), "headr": Vector3(-10, 78, 0), "hr": Vector3(-0.42, 1.04, -0.25), "way": Vector3(-0.55, 0.04, -0.84), "slip": 0.92, "gap": 0.37},
		{"t": 65, "hip": Vector3(-0.02, 0.88, 0.12), "hipr": Vector3(16, -8, 0), "chestr": Vector3(15, -38, -3), "headr": Vector3(-10, 42, 0), "hr": Vector3(-0.56, 1.07, 0.05), "way": Vector3(-0.92, -0.05, -0.38), "slip": 0.80, "gap": 0.36},
		{"t": 70, "hip": Vector3(0.06, 0.84, 0.26), "hipr": Vector3(17, 26, 0), "chestr": Vector3(19, 8, 2), "headr": Vector3(-16, -30, 0), "hr": Vector3(-0.06, 1.06, 0.84), "way": Vector3(-0.02, -0.02, 1.0), "rr": 30.0, "gap": 0.46, "slip": 0.83},
		{"t": 73, "hipr": Vector3(18, 40, 0), "chestr": Vector3(20, 30, 5), "headr": Vector3(-16, -62, 0), "hr": Vector3(0.38, 1.04, 0.72), "way": Vector3(0.90, 0.0, 0.42), "gap": 0.60},
		{"t": 76, "hard": true, "hip": Vector3(0.12, 0.80, 0.34), "hipr": Vector3(18, 47, 0), "chestr": Vector3(20, 40, 6), "headr": Vector3(-14, -74, 0), "hr": Vector3(0.50, 1.04, 0.46), "way": Vector3(0.97, 0.02, -0.20), "slip": 0.82, "gap": 0.46, "rr": 50.0},
		{"t": 158, "all": true}]}
const WOLF: Dictionary = {
	# All three: the bowed head of the first, the unbroken stroke of the second, the watch of the third.
	&"last_sin_d": [
		{"t": 48, "hip": Vector3(-0.13, 0.68, -0.26), "hipr": Vector3(37, -36, -8), "chestr": Vector3(40, -56, -14), "neckr": Vector3(98, 60, 0), "jaw": 12.0, "hr": Vector3(-0.86, 0.69, -0.23), "aim": Vector3(-0.56, -0.20, -0.80), "out": 0.62, "el": Vector3(0.32, -0.07, -1.35)},
		{"t": 60, "hip": Vector3(-0.13, 0.68, -0.26), "hipr": Vector3(37, -36, -8), "chestr": Vector3(40, -56, -14), "neckr": Vector3(98, 60, 0), "jaw": 12.0, "hr": Vector3(-0.86, 0.69, -0.23), "aim": Vector3(-0.56, -0.20, -0.80), "out": 0.62, "el": Vector3(0.32, -0.07, -1.35)},
		{"t": 63.5, "hip": Vector3(-0.02, 0.88, 0.04), "hipr": Vector3(26, -8, 0), "chestr": Vector3(32, -44, -8), "hr": Vector3(-1.06, 0.87, 0.05), "aim": Vector3(-0.93, -0.01, 0.37), "jaw": 44.0, "hl": Vector3(0.48, 0.86, 0.11), "el": Vector3(-1.31, 0.06, -1.66), "er": Vector3(-0.11, 1.03, -0.82), "out": 0.69},
		{"t": 66, "hip": Vector3(0.10, 0.94, 0.30), "hipr": Vector3(24, 32, 4), "chestr": Vector3(28, 36, 10), "neckr": Vector3(78, -36, 0), "look": Vector3(20, -12, 0), "hr": Vector3(-0.08, 0.94, 1.10), "aim": Vector3(-0.02, 0.03, 1), "hl": Vector3(0.88, 1.04, -0.36), "rl": 30.0, "el": Vector3(0.61, -0.43, -1.58)},
		{"t": 68.5, "hr": Vector3(0.56, 0.84, 0.88), "aim": Vector3(0.98, -0.12, 0.18), "chestr": Vector3(32, 60, 14)},
		{"t": 74.5, "hip": Vector3(0.14, 0.76, 0.14), "hipr": Vector3(38, 44, 10), "chestr": Vector3(38, 54, 12), "neckr": Vector3(100, -56, 0), "look": Vector3(22, -26, 6), "hr": Vector3(0.68, 0.74, 0.52), "aim": Vector3(0.44, -0.22, -0.86), "out": 0.68, "hl": Vector3(0.70, 0.40, 0.44), "jaw": 10.0, "rl": 0.0},
		{"t": 104, "all": true}],
	# C, the craft. Hardly a breath, and the wolf is there; what it is worth is up to who plays it.
	&"last_sin_c": [
		{"t": 19, "hip": Vector3(-0.13, 0.68, -0.26), "hipr": Vector3(37, -36, -8), "chestr": Vector3(40, -56, -14), "neckr": Vector3(98, 60, 0), "jaw": 12.0, "hr": Vector3(-0.86, 0.69, -0.23), "aim": Vector3(-0.56, -0.20, -0.80), "out": 0.62, "el": Vector3(0.32, -0.07, -1.35)},
		{"t": 30, "hip": Vector3(-0.13, 0.68, -0.26), "hipr": Vector3(37, -36, -8), "chestr": Vector3(40, -56, -14), "neckr": Vector3(98, 60, 0), "jaw": 12.0, "hr": Vector3(-0.86, 0.69, -0.23), "aim": Vector3(-0.56, -0.20, -0.80), "out": 0.62, "el": Vector3(0.32, -0.07, -1.35)},
		{"t": 33.5, "hip": Vector3(-0.02, 0.88, 0.04), "hipr": Vector3(26, -8, 0), "chestr": Vector3(32, -44, -8), "hr": Vector3(-1.06, 0.87, 0.05), "aim": Vector3(-0.93, -0.01, 0.37), "jaw": 44.0, "hl": Vector3(0.48, 0.86, 0.11), "el": Vector3(-1.31, 0.06, -1.66), "er": Vector3(-0.11, 1.03, -0.82), "out": 0.69},
		{"t": 36, "hip": Vector3(0.10, 0.94, 0.30), "hipr": Vector3(24, 32, 4), "chestr": Vector3(28, 36, 10), "neckr": Vector3(78, -36, 0), "look": Vector3(20, -12, 0), "hr": Vector3(-0.08, 0.94, 1.10), "aim": Vector3(-0.02, 0.03, 1), "hl": Vector3(0.88, 1.04, -0.36), "rl": 30.0, "el": Vector3(0.61, -0.43, -1.58)},
		{"t": 38.5, "hr": Vector3(0.56, 0.84, 0.88), "aim": Vector3(0.98, -0.12, 0.18), "chestr": Vector3(32, 60, 14)},
		{"t": 44.5, "hip": Vector3(0.14, 0.76, 0.14), "hipr": Vector3(38, 44, 10), "chestr": Vector3(38, 54, 12), "neckr": Vector3(100, -56, 0), "look": Vector3(22, -26, 6), "hr": Vector3(0.68, 0.74, 0.52), "aim": Vector3(0.44, -0.22, -0.86), "out": 0.68, "hl": Vector3(0.70, 0.40, 0.44), "jaw": 10.0, "rl": 0.0},
		{"t": 74, "all": true}],
	# The last stroke of C and D, when he asks for it: up, still, with a man's arm and a man's head in it, and down.
	&"last_sin_sentence": [
		{"t": 9, "hip": Vector3(-0.06, 1.08, 0.08), "hipr": Vector3(6, -16, 0), "chestr": Vector3(2, -24, -4), "neckr": Vector3(46, 28, 0), "hr": Vector3(-0.50, 1.86, 0.36), "aim": Vector3(-0.22, 0.95, 0.10), "jaw": 24.0, "rr": 0.0, "rl": 8.0, "hl": Vector3(0.50, 1.30, 0.40), "el": Vector3(0.45, 0.05, -1.0)},
		{"t": 16, "hip": Vector3(0, 1.10, 0.02), "hipr": Vector3(4, -4, 0), "chestr": Vector3(-2, -6, 0), "neckr": Vector3(42, 8, 0), "look": Vector3(4, 2, 0), "jaw": 6.0, "hr": Vector3(-0.24, 1.96, 0.34), "aim": Vector3(-0.04, 0.98, -0.16), "out": 0.60, "both": 1.0, "rl": 0.0},
		{"t": 24, "hip": Vector3(0, 1.13, 0.0), "hipr": Vector3(2, 0, 0), "chestr": Vector3(-7, -2, 0), "neckr": Vector3(36, 2, 0), "look": Vector3(3, 0, 0), "jaw": 0.0, "hr": Vector3(-0.18, 2.10, 0.24), "aim": Vector3(0, 0.74, -0.66), "out": 0.60, "rl": 18.0, "rr": 18.0},
		{"t": 38, "hip": Vector3(0, 1.12, 0.0), "chestr": Vector3(-19, -6, -12), "hr": Vector3(-0.18, 2.09, 0.18), "aim": Vector3(0.25, 0.38, -0.89), "both": 1.0, "rl": 18.0, "rr": 20.0, "er": Vector3(0.06, 1.54, -0.73), "hipr": Vector3(13, 3, 2)},
		{"t": 42, "hip": Vector3(0, 1.10, 0.18), "hipr": Vector3(14, 0, 0), "chestr": Vector3(-3, -4, -12), "neckr": Vector3(56, 0, 0), "look": Vector3(16, 0, 0), "hr": Vector3(-0.16, 2.02, 0.66), "aim": Vector3(0.35, 0.88, 0.33), "both": 1.0, "rl": 0.0, "rr": 20.0, "er": Vector3(0.06, 1.54, -0.73)},
		{"t": 45, "hard": true, "hip": Vector3(0, 0.68, 0.26), "hipr": Vector3(36, 0, 0), "chestr": Vector3(36, 2, 0), "neckr": Vector3(90, 0, 0), "look": Vector3(30, 0, 0), "jaw": 0.0, "hr": Vector3(-0.14, 0.76, 1.26), "aim": Vector3(0, -0.32, 0.94), "out": 0.66, "both": 1.0, "el": Vector3(1.05, -0.16, -1.22), "rr": 40.0, "hl": Vector3(-0.09, 0.8, 0.97)},
		{"t": 62, "aim": Vector3(0.06, -0.2, 0.98), "hr": Vector3(-0.13, 0.74, 1.35), "out": 0.66},
		{"t": 66, "hip": Vector3(0, 0.62, 0.20), "chestr": Vector3(40, 2, 0), "neckr": Vector3(96, 0, 0), "look": Vector3(40, 0, 0), "hr": Vector3(-0.16, 0.72, 1.24), "aim": Vector3(0, -0.32, 0.94), "out": 0.66, "both": 1.0, "rr": 36.0},
		{"t": 84, "hip": Vector3(-0.04, 0.74, 0.0), "hipr": Vector3(32, -10, -2), "chestr": Vector3(38, -16, -6), "neckr": Vector3(92, 20, 0), "look": Vector3(24, 8, 10), "jaw": 40.0, "hr": Vector3(-0.65, 0.74, 0.86), "aim": Vector3(-0.44, -0.26, 0.84), "out": 0.56, "both": 0.0, "hl": Vector3(0.54, 0.52, 0.74), "rr": 0.0},
		{"t": 110, "all": true}],
	# A, the rite. He bows over it, and breathes; then one stroke, begun by one and ended by the other, and after a long stillness one more.
	&"last_sin_a": [
		{"t": 54, "hip": Vector3(-0.13, 0.68, -0.26), "hipr": Vector3(37, -36, -8), "chestr": Vector3(40, -56, -14), "neckr": Vector3(98, 60, 0), "jaw": 12.0, "hr": Vector3(-0.86, 0.69, -0.23), "aim": Vector3(-0.56, -0.20, -0.80), "out": 0.62, "el": Vector3(0.32, -0.07, -1.35)},
		{"t": 68, "hip": Vector3(-0.13, 0.68, -0.26), "hipr": Vector3(37, -36, -8), "chestr": Vector3(40, -56, -14), "neckr": Vector3(98, 60, 0), "jaw": 12.0, "hr": Vector3(-0.86, 0.69, -0.23), "aim": Vector3(-0.56, -0.20, -0.80), "out": 0.62, "el": Vector3(0.32, -0.07, -1.35)},
		{"t": 71.5, "hip": Vector3(-0.02, 0.88, 0.04), "hipr": Vector3(26, -8, 0), "chestr": Vector3(32, -44, -8), "hr": Vector3(-1.06, 0.87, 0.05), "aim": Vector3(-0.93, -0.01, 0.37), "jaw": 44.0, "hl": Vector3(0.48, 0.86, 0.11), "el": Vector3(-1.31, 0.06, -1.66), "er": Vector3(-0.11, 1.03, -0.82), "out": 0.69},
		{"t": 74, "hip": Vector3(0.10, 0.94, 0.30), "hipr": Vector3(24, 32, 4), "chestr": Vector3(28, 36, 10), "neckr": Vector3(78, -36, 0), "look": Vector3(20, -12, 0), "hr": Vector3(-0.08, 0.94, 1.10), "aim": Vector3(-0.02, 0.03, 1), "hl": Vector3(0.88, 1.04, -0.36), "rl": 30.0, "el": Vector3(0.61, -0.43, -1.58)},
		{"t": 76.5, "hr": Vector3(0.56, 0.84, 0.88), "aim": Vector3(0.98, -0.12, 0.18), "chestr": Vector3(32, 60, 14)},
		{"t": 82.5, "hip": Vector3(0.14, 0.76, 0.14), "hipr": Vector3(38, 44, 10), "chestr": Vector3(38, 54, 12), "neckr": Vector3(100, -56, 0), "look": Vector3(22, -26, 6), "hr": Vector3(0.68, 0.74, 0.52), "aim": Vector3(0.44, -0.22, -0.86), "out": 0.68, "hl": Vector3(0.70, 0.40, 0.44), "jaw": 10.0, "rl": 0.0},
		{"t": 102, "hip": Vector3(-0.06, 1.08, 0.08), "hipr": Vector3(6, -16, 0), "chestr": Vector3(2, -24, -4), "neckr": Vector3(46, 28, 0), "hr": Vector3(-0.50, 1.86, 0.36), "aim": Vector3(-0.22, 0.95, 0.10), "jaw": 24.0, "rr": 0.0, "rl": 8.0, "hl": Vector3(0.50, 1.30, 0.40), "el": Vector3(0.45, 0.05, -1.0)},
		{"t": 112, "hip": Vector3(0, 1.10, 0.02), "hipr": Vector3(4, -4, 0), "chestr": Vector3(-2, -6, 0), "neckr": Vector3(42, 8, 0), "look": Vector3(4, 2, 0), "jaw": 6.0, "hr": Vector3(-0.24, 1.96, 0.34), "aim": Vector3(-0.04, 0.98, -0.16), "out": 0.60, "both": 1.0, "rl": 0.0},
		{"t": 126, "hip": Vector3(0, 1.13, 0.0), "hipr": Vector3(2, 0, 0), "chestr": Vector3(-7, -2, 0), "neckr": Vector3(36, 2, 0), "look": Vector3(3, 0, 0), "jaw": 0.0, "hr": Vector3(-0.18, 2.10, 0.24), "aim": Vector3(0, 0.74, -0.66), "out": 0.60, "rl": 18.0, "rr": 18.0},
		{"t": 146, "hip": Vector3(0, 1.12, 0.0), "chestr": Vector3(-19, -6, -12), "hr": Vector3(-0.18, 2.09, 0.18), "aim": Vector3(0.25, 0.38, -0.89), "both": 1.0, "rl": 18.0, "rr": 20.0, "er": Vector3(0.06, 1.54, -0.73), "hipr": Vector3(13, 3, 2)},
		{"t": 150, "hip": Vector3(0, 1.10, 0.18), "hipr": Vector3(14, 0, 0), "chestr": Vector3(-3, -4, -12), "neckr": Vector3(56, 0, 0), "look": Vector3(16, 0, 0), "hr": Vector3(-0.16, 2.02, 0.66), "aim": Vector3(0.35, 0.88, 0.33), "both": 1.0, "rl": 0.0, "rr": 20.0, "er": Vector3(0.06, 1.54, -0.73)},
		{"t": 153, "hard": true, "hip": Vector3(0, 0.68, 0.26), "hipr": Vector3(36, 0, 0), "chestr": Vector3(36, 2, 0), "neckr": Vector3(90, 0, 0), "look": Vector3(30, 0, 0), "jaw": 0.0, "hr": Vector3(-0.14, 0.76, 1.26), "aim": Vector3(0, -0.32, 0.94), "out": 0.66, "both": 1.0, "el": Vector3(1.05, -0.16, -1.22), "rr": 40.0, "hl": Vector3(-0.09, 0.8, 0.97)},
		{"t": 178, "aim": Vector3(0.06, -0.2, 0.98), "hr": Vector3(-0.13, 0.74, 1.35), "out": 0.66},
		{"t": 182, "hip": Vector3(0, 0.62, 0.20), "chestr": Vector3(40, 2, 0), "neckr": Vector3(96, 0, 0), "look": Vector3(40, 0, 0), "hr": Vector3(-0.16, 0.72, 1.24), "aim": Vector3(0, -0.32, 0.94), "out": 0.66, "both": 1.0, "rr": 36.0},
		{"t": 198, "hip": Vector3(-0.04, 0.74, 0.0), "hipr": Vector3(32, -10, -2), "chestr": Vector3(38, -16, -6), "neckr": Vector3(92, 20, 0), "look": Vector3(24, 8, 10), "jaw": 40.0, "hr": Vector3(-0.65, 0.74, 0.86), "aim": Vector3(-0.44, -0.26, 0.84), "out": 0.56, "both": 0.0, "hl": Vector3(0.54, 0.52, 0.74), "rr": 0.0},
		{"t": 226, "all": true}],
	# B, the hunt. No waiting: every stroke is thrown out of the last, and with each of them there is less of the man. His head is the last to go.
	&"last_sin_b": [
		{"t": 34.5, "hip": Vector3(0.1, 0.82, 0.02), "hipr": Vector3(24, 34, 6), "chestr": Vector3(34, 60, 12), "neckr": Vector3(88, -58, 0), "look": Vector3(22, -28, 0), "hr": Vector3(0.56, 1.28, 0.11), "aim": Vector3(0.45, 0.35, -0.82), "out": 0.59, "hl": Vector3(0.84, 0.84, -0.36), "fr": Vector3(-0.34, 0, 0.46), "fl": Vector3(0.36, 0, -0.24)},
		{"t": 37.5, "hip": Vector3(0.04, 0.96, 0.16), "hr": Vector3(0.44, 1.31, 0.67), "aim": Vector3(0.95, 0.22, 0.2), "jaw": 34.0, "el": Vector3(1.67, 0.47, -0.83), "er": Vector3(-0.66, 0.09, -0.37), "out": 0.6},
		{"t": 40, "hip": Vector3(-0.04, 0.94, 0.34), "hipr": Vector3(20, -14, -4), "chestr": Vector3(24, -20, -8), "neckr": Vector3(76, 26, 0), "look": Vector3(24, 10, 0), "hr": Vector3(-0.3, 1.04, 0.96), "aim": Vector3(-0.05, -0.1, 1.0), "hl": Vector3(0.3, 0.96, 0.5), "fl": Vector3(0.36, 0, 0.62), "fr": Vector3(-0.36, 0, -0.3), "out": 0.62},
		{"t": 42.5, "hr": Vector3(-0.86, 0.9, 0.52), "aim": Vector3(-0.98, -0.16, 0.22), "chestr": Vector3(22, -50, -12)},
		{"t": 47, "hip": Vector3(-0.14, 0.86, 0.28), "hipr": Vector3(22, -36, -8), "chestr": Vector3(30, -58, -14), "neckr": Vector3(88, 60, 0), "look": Vector3(28, 28, -10), "hr": Vector3(-0.88, 0.72, -0.2), "aim": Vector3(-0.55, -0.22, -0.8), "out": 0.6, "jaw": 16.0, "el": Vector3(0.89, 0.27, -0.79)},
		{"t": 58, "hip": Vector3(-0.13, 0.68, -0.26), "hipr": Vector3(37, -36, -8), "chestr": Vector3(40, -56, -14), "neckr": Vector3(98, 60, 0), "jaw": 12.0, "hr": Vector3(-0.86, 0.69, -0.23), "aim": Vector3(-0.56, -0.20, -0.80), "out": 0.62, "el": Vector3(0.32, -0.07, -1.35)},
		{"t": 64, "hip": Vector3(-0.13, 0.68, -0.26), "hipr": Vector3(37, -36, -8), "chestr": Vector3(40, -56, -14), "neckr": Vector3(98, 60, 0), "jaw": 12.0, "hr": Vector3(-0.86, 0.69, -0.23), "aim": Vector3(-0.56, -0.20, -0.80), "out": 0.62, "el": Vector3(0.32, -0.07, -1.35)},
		{"t": 67.5, "hip": Vector3(-0.02, 0.88, 0.04), "hipr": Vector3(26, -8, 0), "chestr": Vector3(32, -44, -8), "hr": Vector3(-1.06, 0.87, 0.05), "aim": Vector3(-0.93, -0.01, 0.37), "jaw": 44.0, "hl": Vector3(0.48, 0.86, 0.11), "el": Vector3(-1.31, 0.06, -1.66), "er": Vector3(-0.11, 1.03, -0.82), "out": 0.69},
		{"t": 70, "hip": Vector3(0.10, 0.94, 0.30), "hipr": Vector3(24, 32, 4), "chestr": Vector3(28, 36, 10), "neckr": Vector3(78, -36, 0), "look": Vector3(20, -12, 0), "hr": Vector3(-0.08, 0.94, 1.10), "aim": Vector3(-0.02, 0.03, 1), "hl": Vector3(0.88, 1.04, -0.36), "rl": 30.0, "el": Vector3(0.61, -0.43, -1.58)},
		{"t": 72.5, "hr": Vector3(0.56, 0.84, 0.88), "aim": Vector3(0.98, -0.12, 0.18), "chestr": Vector3(32, 60, 14)},
		{"t": 78.5, "hip": Vector3(0.14, 0.76, 0.14), "hipr": Vector3(38, 44, 10), "chestr": Vector3(38, 54, 12), "neckr": Vector3(100, -56, 0), "look": Vector3(22, -26, 6), "hr": Vector3(0.68, 0.74, 0.52), "aim": Vector3(0.44, -0.22, -0.86), "out": 0.68, "hl": Vector3(0.70, 0.40, 0.44), "jaw": 10.0, "rl": 0.0},
		{"t": 85, "hip": Vector3(0.06, 0.84, 0.18), "hipr": Vector3(28, 12, 2), "chestr": Vector3(34, 44, 8), "hr": Vector3(0.34, 0.74, 0.65), "aim": Vector3(0.70, -0.30, 0.62), "jaw": 34.0, "rr": 30.0, "out": 0.64, "el": Vector3(1.44, -0.15, -1.21), "hl": Vector3(0.71, 0.53, 0.04)},
		{"t": 87, "hip": Vector3(0.0, 1.06, 0.26), "hipr": Vector3(12, -8, 0), "chestr": Vector3(18, 4, 0), "neckr": Vector3(66, 0, 0), "look": Vector3(10, 0, 0), "hr": Vector3(-0.06, 1.12, 1.02), "aim": Vector3(0.02, 0.10, 1.0), "hl": Vector3(0.78, 0.72, -0.24), "out": 0.61},
		{"t": 90, "hip": Vector3(-0.06, 1.17, 0.18), "hipr": Vector3(2, -22, -4), "chestr": Vector3(2, -30, -10), "neckr": Vector3(44, 34, 0), "look": Vector3(4, 14, 0), "jaw": 52.0, "hr": Vector3(-0.46, 1.90, 0.52), "aim": Vector3(-0.26, 0.92, 0.28), "hl": Vector3(0.92, 0.94, -0.10), "rr": 20.0, "rl": 30.0},
		{"t": 95, "hip": Vector3(-0.08, 1.13, 0.14), "chestr": Vector3(0, -38, -12), "neckr": Vector3(42, 42, 0), "hr": Vector3(-0.62, 1.90, 0.08), "aim": Vector3(-0.24, 0.62, -0.74), "out": 0.62, "jaw": 38.0, "rr": 0.0, "rl": 14.0},
		{"t": 99.8, "aim": Vector3(-0.08, 0.98, 0.16)},
		{"t": 102, "hip": Vector3(0, 1.42, 0.10), "hipr": Vector3(18, -12, 0), "chestr": Vector3(2, -26, -4), "neckr": Vector3(56, 24, 0), "look": Vector3(28, 6, 0), "jaw": 54.0, "hr": Vector3(-0.44, 2.36, 0.16), "aim": Vector3(-0.06, -0.06, 1.0), "out": 0.50, "hl": Vector3(0.74, 1.94, 0.46)},
		{"t": 106, "hard": true, "hip": Vector3(0, 0.62, 0.26), "hipr": Vector3(48, 8, 0), "chestr": Vector3(34, 14, 4), "neckr": Vector3(90, -14, 0), "look": Vector3(44, -4, 0), "jaw": 14.0, "hr": Vector3(-0.16, 1.02, 1.12), "aim": Vector3(0.0, -0.66, 0.75), "out": 0.50, "hl": Vector3(0.40, 0.40, 0.90)},
		{"t": 111, "hip": Vector3(0, 0.50, 0.22), "hipr": Vector3(52, 8, 0), "chestr": Vector3(38, 14, 4), "hr": Vector3(-0.16, 0.96, 1.10)},
		{"t": 122, "hip": Vector3(0, 0.56, 0.18), "chestr": Vector3(32, 12, 4), "hr": Vector3(-0.16, 0.98, 1.08), "aim": Vector3(0.0, -0.66, 0.75), "out": 0.50, "jaw": 28.0, "er": Vector3(-1.01, 0.52, -1.26)},
		{"t": 129, "hip": Vector3(-0.08, 0.80, 0.04), "hipr": Vector3(28, -20, -4), "chestr": Vector3(30, -34, -10), "neckr": Vector3(84, 38, 0), "look": Vector3(16, 18, 14), "hr": Vector3(-0.71, 0.92, 0.41), "aim": Vector3(-0.72, -0.18, 0.67), "jaw": 40.0, "out": 0.51},
		{"t": 158, "all": true}]}

const WALKS: Dictionary = {
	&"last_sin_d": [["fr", 3, 11, Vector3(-0.3, 0, -0.04), 0.04], ["fl", 42, 50, Vector3(0.26, 0, 0.18), 0.04], ["fl", 57, 65, Vector3(0.24, 0, 0.62), 0.1], ["fr", 60, 70, Vector3(-0.3, 0, -0.42), 0.06], ["fr", 80, 89, Vector3(-0.4, 0, 0), 0.07], ["fl", 90, 98, Vector3(0.4, 0, 0.1), 0.05]],
	&"last_sin_c": [["fr", 2, 10, Vector3(-0.3, 0, -0.04), 0.04], ["fl", 27, 35, Vector3(0.24, 0, 0.62), 0.1], ["fr", 30, 40, Vector3(-0.3, 0, -0.42), 0.06], ["fr", 50, 59, Vector3(-0.4, 0, 0), 0.07], ["fl", 60, 68, Vector3(0.4, 0, 0.1), 0.05]],
	&"last_sin_sentence": [["fr", 1, 8, Vector3(-0.3, 0, 0), 0.06], ["fl", 9, 16, Vector3(0.3, 0, 0.04), 0.05], ["fl", 36, 45, Vector3(0.3, 0, 0.58), 0.16], ["fr", 40, 49, Vector3(-0.34, 0, -0.34), 0.07], ["fr", 76, 86, Vector3(-0.4, 0, -0.06), 0.06], ["fl", 90, 100, Vector3(0.4, 0, 0.06), 0.06]],
	&"last_sin_a": [["fr", 3, 12, Vector3(-0.3, 0, -0.04), 0.04], ["fl", 50, 58, Vector3(0.26, 0, 0.18), 0.04], ["fl", 65, 73, Vector3(0.24, 0, 0.62), 0.1], ["fr", 68, 78, Vector3(-0.3, 0, -0.42), 0.06], ["fr", 96, 105, Vector3(-0.3, 0, 0), 0.06], ["fl", 112, 120, Vector3(0.3, 0, 0.04), 0.05], ["fl", 144, 153, Vector3(0.3, 0, 0.58), 0.16], ["fr", 148, 157, Vector3(-0.34, 0, -0.34), 0.07], ["fr", 186, 196, Vector3(-0.4, 0, -0.06), 0.06], ["fl", 202, 212, Vector3(0.4, 0, 0.06), 0.06]],
	&"last_sin_b": [["fr", 1, 7, Vector3(-0.36, 0, -0.06), 0.04], ["fl", 8, 17, Vector3(0.26, 0, 0.5), 0.09], ["fr", 12, 21, Vector3(-0.34, 0, -0.1), 0.05], ["fr", 30, 39, Vector3(-0.28, 0, 0.52), 0.12], ["fl", 38, 45, Vector3(0.34, 0, -0.08), 0.05], ["fl", 60, 69, Vector3(0.24, 0, 0.66), 0.12], ["fr", 64, 73, Vector3(-0.32, 0, -0.36), 0.08], ["fr", 82, 88, Vector3(-0.34, 0, 0.3), 0.14], ["fl", 83, 90, Vector3(0.38, 0, -0.1), 0.12], ["fl", 97, 106, Vector3(0.42, 0, 0.36), 0.42], ["fr", 98, 106, Vector3(-0.44, 0, -0.1), 0.46], ["hl", 103, 106, Vector3(0.44, 0.16, 0.92), 122], ["fl", 128, 136, Vector3(0.4, 0, 0.06), 0.08], ["fr", 138, 146, Vector3(-0.4, 0, 0), 0.06]]}
## When each part of him is the wolf's, in ticks of the move.
const TURNS: Dictionary = {
	&"last_sin_a": {"arm_r": 71.0, "trunk": 75.0, "leg_r": 76.0, "head": 79.0, "leg_l": 78.0, "arm_l": 76.5},
	&"last_sin_b": {"arm_r": 31.0, "leg_r": 45.0, "arm_l": 54.0, "trunk": 71.0, "leg_l": 74.0, "head": 92.0},
	&"last_sin_c": {"arm_r": 33.0, "trunk": 37.0, "leg_r": 38.0, "head": 40.0, "leg_l": 40.0, "arm_l": 38.5},
	&"last_sin_d": {"arm_r": 63.0, "trunk": 67.0, "leg_r": 68.0, "head": 71.0, "leg_l": 70.0, "arm_l": 68.5}}
## When his head and his left arm come back into it, are there, go, are gone.
const SHARES: Dictionary = {&"last_sin": Vector4(138, 156, 226, 242), &"last_sin_a": Vector4(98, 116, 186, 202), &"last_sin_sentence": Vector4(4, 20, 70, 86)}
const HEAVES: Dictionary = {&"last_sin_a": Vector2(190, 222), &"last_sin_b": Vector2(114, 152), &"last_sin_sentence": Vector2(72, 108)}
const CARRIES: Dictionary = {"last_sin_a": Vector3(-2, -1, 1), "last_sin_b": Vector3(-2, -1, 1), "last_sin_c": Vector3(-2, -1, 1), "last_sin_d": Vector3(-2, -1, 1), "last_sin_sentence": Vector3(-2, -1, 1)}
const STROKES: Dictionary = {&"last_sin_a": Vector2i(68, 78), &"last_sin_b": Vector2i(13, 21), &"last_sin_c": Vector2i(30, 40), &"last_sin_d": Vector2i(60, 70), &"last_sin_sentence": Vector2i(43, 46)}
