class_name HeroReeve
extends HeroGleaner
## The man as Keanu's model sheet draws him: tall and narrow, a brim over a face that is only iron, one arm in linen and one in
## plate, a great three-sided guard on the left shoulder, red rags down to the ankles, a weight on a chain, a forked pole.

const WINE: Color = Color(0.415, 0.226, 0.258)
const SABLE: Color = Color(0.225, 0.198, 0.212)
const GAUZE: Color = Color(0.540, 0.478, 0.440)
const TAN: Color = Color(0.440, 0.368, 0.342)
const UMBER: Color = Color(0.310, 0.240, 0.230)
const GILT: Color = Color(0.510, 0.430, 0.372)
const BLADE: Color = Color(0.520, 0.465, 0.460)
## Half his width and depth at each height of the trunk, in the chest's space.
const TRUNK: Array = [[-0.06, 0.122, 0.092], [0.04, 0.112, 0.088], [0.14, 0.122, 0.095], [0.27, 0.158, 0.112], [0.37, 0.180, 0.118], [0.43, 0.172, 0.108], [0.48, 0.110, 0.088], [0.54, 0.062, 0.066]]

## Nightfall. The fork goes on his back first, as if he knew he would need both hands. Then it starts in the linen arm.
const NIGHTFALL: Dictionary = {
	"hip": [[0, Vector3(0, 1.262, 0)], [18, Vector3(0.02, 1.23, -0.02)], [34, Vector3(0.06, 1.14, -0.05), true], [48, Vector3(0, 1.02, -0.04)], [58, Vector3(-0.06, 1.10, -0.05), true], [72, Vector3(0, 0.88, -0.10)], [79, Vector3(0, 0.95, -0.12), true], [90, Vector3(0, 0.85, -0.12)], [104, Vector3(0, 0.85, -0.12)]],
	"hipr": [[0, Vector3(1, -6, 0)], [14, Vector3(-4, -18, 2)], [34, Vector3(-6, -16, 6), true], [48, Vector3(22, 0, 0)], [58, Vector3(-4, 14, -6), true], [72, Vector3(34, 0, 0)], [104, Vector3(40, 0, 0)]],
	"chestr": [[0, Vector3(3, 4, 0)], [12, Vector3(-10, -24, -8)], [22, Vector3(4, -20, 0)], [30, Vector3(22, -14, 0)], [34, Vector3(-20, -34, 16), true], [48, Vector3(44, 6, 0)], [58, Vector3(-16, 32, -16), true], [72, Vector3(48, 0, 0)], [79, Vector3(14, -12, 8), true], [90, Vector3(46, 0, 0)], [104, Vector3(38, 0, 0)]],
	"headr": [[0, Vector3(4, 4, 0)], [12, Vector3(6, 22, 6)], [28, Vector3(20, -24, -10)], [34, Vector3(-32, 24, 16), true], [48, Vector3(16, 0, 0)], [58, Vector3(-38, -20, -14), true], [72, Vector3(14, 0, 0)], [79, Vector3(-40, 14, 8), true], [90, Vector3(6, 0, 0)], [96, Vector3(-34, -10, -10), true], [104, Vector3(-20, 0, 0)]],
	"hr": [[0, Vector3(-0.50, 1.34, 0.20)], [10, Vector3(-0.50, 1.92, 0.20)], [17, Vector3(-0.26, 2.00, -0.20)], [27, Vector3(-0.42, 1.42, 0.44)], [31, Vector3(-0.42, 1.44, 0.46)], [35, Vector3(-0.88, 1.62, 0.02), true], [48, Vector3(-0.56, 0.78, 0.50)], [72, Vector3(-0.52, 0.48, 0.54)]],
	"way": [[0, Vector3(-0.10, 1.0, 0.04)], [10, Vector3(-0.30, 0.90, -0.20)], [17, Vector3(0.45, 0.80, -0.35)]], "flat": [[0, Vector3(0.25, 0, 1)]],
	"hl": [[0, Vector3(0.45, 1.085, 0.05)], [18, Vector3(0.40, 1.10, 0.22)], [30, Vector3(-0.12, 1.22, 0.42)], [36, Vector3(0.50, 1.10, 0.40)], [52, Vector3(0.30, 0.98, 0.50)], [58, Vector3(0.86, 1.60, 0.02), true], [72, Vector3(0.46, 0.40, 0.58)], [104, Vector3(0.44, 0.26, 0.58)]],
	"er": [[0, Vector3(-0.8, -0.9, -0.5)], [12, Vector3(-0.9, 0.5, 0.2)], [26, Vector3(-0.8, -0.6, -0.5)]],
	"cl": [[0, 0.12], [20, 0.75], [30, 0.85], [36, 0.0], [58, -0.15]], "cr": [[0, 1.0], [16, 1.0], [24, 0.0], [34, -0.15], [104, 0.1]], "heat": [[0, 1.7]],
	"fl": [[0, Vector3(0.165, 0, 0.10)], [48, Vector3(0.165, 0, 0.10)], [57, Vector3(0.24, 0.08, 0.16)], [64, Vector3(0.30, 0, 0.14), true]], "fr": [[0, Vector3(-0.165, 0, -0.06)], [62, Vector3(-0.165, 0, -0.06)], [70, Vector3(-0.26, 0.08, -0.14)], [76, Vector3(-0.32, 0, -0.18), true]]}
## Daybreak. He comes up out of the crouch by himself, and the last thing he does is take the fork down again.
const DAYBREAK: Dictionary = {
	"hip": [[0, Vector3(0, 0.88, -0.10)], [104, Vector3(0, 0.80, -0.06)], [124, Vector3(0, 0.83, -0.04)], [150, Vector3(0, 1.10, 0.0)], [178, Vector3(0, 1.262, 0)]],
	"hipr": [[0, Vector3(36, 0, 0)], [104, Vector3(34, 0, 0)], [150, Vector3(12, -10, 0)], [178, Vector3(1, -6, 0)]],
	"chestr": [[0, Vector3(38, 0, 0)], [94, Vector3(42, 0, 0)], [104, Vector3(24, -14, 0), true], [124, Vector3(38, 0, 0)], [146, Vector3(12, -20, -4)], [162, Vector3(-4, -18, -6)], [184, Vector3(3, 4, 0)]],
	"headr": [[0, Vector3(6, 0, 0)], [34, Vector3(-20, 0, 0), true], [104, Vector3(8, -20, 0)], [124, Vector3(14, -30, -8)], [150, Vector3(4, 14, 0)], [184, Vector3(4, 4, 0)]],
	"hr": [[0, Vector3(-0.50, 0.48, 0.54)], [104, Vector3(-0.50, 0.48, 0.54)], [124, Vector3(-0.38, 0.95, 0.46)], [142, Vector3(-0.52, 1.50, 0.16)], [152, Vector3(-0.26, 1.86, -0.18)], [158, Vector3(-0.28, 1.92, -0.16)], [170, Vector3(-0.52, 1.86, 0.20)], [186, Vector3(-0.50, 1.34, 0.20)]],
	"way": [[0, Vector3(0.45, 0.80, -0.35)], [156, Vector3(0.45, 0.80, -0.35)], [170, Vector3(-0.30, 0.92, -0.10)], [186, Vector3(-0.10, 1.0, 0.04)]], "flat": [[0, Vector3(0.25, 0, 1)]],
	"hl": [[0, Vector3(0.44, 0.26, 0.56)], [112, Vector3(0.44, 0.26, 0.56)], [150, Vector3(0.46, 0.80, 0.34)], [182, Vector3(0.45, 1.085, 0.05)]],
	"er": [[0, Vector3(-0.8, -0.6, -0.5)], [134, Vector3(-0.8, -0.6, -0.5)], [150, Vector3(-0.9, 0.5, 0.2)], [184, Vector3(-0.8, -0.9, -0.5)]],
	"cr": [[0, 0.0], [146, 0.0], [156, 1.0]], "cl": [[0, 0.1], [104, -0.1], [124, 0.6], [150, 0.25]], "heat": [[0, 1.7]],
	"fl": [[0, Vector3(0.30, 0, 0.14)], [140, Vector3(0.30, 0, 0.14)], [148, Vector3(0.22, 0.07, 0.12)], [156, Vector3(0.165, 0, 0.10)]], "fr": [[0, Vector3(-0.32, 0, -0.18)], [156, Vector3(-0.32, 0, -0.18)], [164, Vector3(-0.24, 0.07, -0.12)], [172, Vector3(-0.165, 0, -0.06)]]}

## His blows. `slip` is how far the pole has run out through his hands: short to turn it, long when the points arrive.
const REAP: Array = [
	{"t": 4.6, "hip": Vector3(-0.05, 1.19, -0.09), "hipr": Vector3(2, -36, 0), "chestr": Vector3(-4, -32, -7), "headr": Vector3(6, 58, 0), "hr": Vector3(-0.56, 1.52, -0.16), "way": Vector3(-0.55, 0.42, -0.72), "flat": Vector3(0.2, 1, 0.3), "slip": 0.10, "fl": Vector3(0.24, 0.05, 0.36)},
	{"t": 7.6, "hr": Vector3(-0.56, 1.42, 0.26), "way": Vector3(-0.92, 0.08, 0.36), "slip": 0.55, "flat": Vector3(0, 1, 0.1), "fl": Vector3(0.24, 0, 0.58)},
	{"t": 10, "hip": Vector3(0, 1.08, 0.20), "hipr": Vector3(10, 6, 0), "chestr": Vector3(15, 12, 4), "headr": Vector3(-4, -14, 0), "hr": Vector3(-0.12, 1.30, 0.62), "way": Vector3(-0.05, -0.04, 1.0), "slip": 0.90},
	{"t": 12.6, "hipr": Vector3(12, 28, 0), "chestr": Vector3(18, 34, 8), "headr": Vector3(-6, -50, 0), "hr": Vector3(0.28, 1.18, 0.46), "way": Vector3(0.94, -0.18, 0.22), "slip": 0.90},
	{"t": 18, "hip": Vector3(0, 1.08, 0.17), "hipr": Vector3(11, 32, 0), "chestr": Vector3(16, 40, 8), "headr": Vector3(-4, -60, 0), "hr": Vector3(0.32, 1.20, 0.30), "way": Vector3(0.78, 0.06, -0.62), "slip": 0.80, "fl": Vector3(0.24, 0, 0.58)},
	{"t": 24, "fl": Vector3(0.32, 0.07, 0.36), "slip": 0.3, "hr": Vector3(0.28, 1.26, 0.48), "way": Vector3(-0.3, 0.8, 0.5)},
	{"t": 31, "all": true}]
const REAP_BACK: Array = [
	{"t": 4.0, "hip": Vector3(0.04, 1.06, 0.04), "hipr": Vector3(12, 38, 0), "chestr": Vector3(16, 42, 6), "headr": Vector3(-6, -66, 0), "hr": Vector3(0.28, 1.28, 0.23), "way": Vector3(0.64, 0.05, -0.76), "slip": 0.55, "flat": Vector3(0, 1, 0.1), "fl": Vector3(0.24, 0, 0.12), "fr": Vector3(-0.30, 0.14, 0.12), "hl": Vector3(0.11, 1.07, 0.52)},
	{"t": 7.6, "hr": Vector3(0.2, 1.33, 0.51), "way": Vector3(0.94, 0.04, 0.34), "slip": 0.80},
	{"t": 10, "hip": Vector3(0, 1.09, 0.18), "hipr": Vector3(8, -8, 0), "chestr": Vector3(8, -12, -4), "headr": Vector3(0, 16, 0), "hr": Vector3(-0.20, 1.40, 0.62), "way": Vector3(-0.08, 0.06, 1.0), "slip": 0.90, "fr": Vector3(-0.32, 0, 0.58), "fl": Vector3(0.24, 0, -0.26)},
	{"t": 12.8, "hipr": Vector3(4, -38, 0), "chestr": Vector3(2, -34, -9), "headr": Vector3(4, 60, 0), "hr": Vector3(-0.60, 1.50, 0.24), "way": Vector3(-0.94, 0.22, -0.02), "slip": 0.88},
	{"t": 18, "hip": Vector3(-0.02, 1.14, 0.08), "hipr": Vector3(2, -44, 0), "chestr": Vector3(-2, -38, -10), "headr": Vector3(6, 70, 0), "hr": Vector3(-0.56, 1.58, 0.0), "way": Vector3(-0.58, 0.55, -0.60), "slip": 0.62, "fr": Vector3(-0.32, 0, 0.40), "fl": Vector3(0.24, 0, -0.12)},
	{"t": 24, "fr": Vector3(-0.38, 0.09, 0.0), "fl": Vector3(0.32, 0.03, 0.10), "slip": 0.2},
	{"t": 31, "all": true, "slip": 0.0}]
const FELL: Array = [
	{"t": 5.0, "hip": Vector3(0, 1.30, -0.06), "hipr": Vector3(-6, -8, 0), "chestr": Vector3(-24, -4, 0), "headr": Vector3(6, 10, 0), "hr": Vector3(-0.17, 2.10, 0.0), "way": Vector3(-0.08, 0.50, -0.86), "slip": 0.45, "flat": Vector3(1, 0, 0), "er": Vector3(-0.75, 0.06, 0.05), "el": Vector3(0.8, 0.5, 0.4), "fl": Vector3(0.24, 0.14, 0.34)},
	{"t": 7.4, "hip": Vector3(0, 1.22, 0.10), "hr": Vector3(-0.14, 2.13, 0.36), "way": Vector3(-0.02, 0.96, 0.24), "slip": 0.81, "er": Vector3(-1.45, 0.28, -0.58), "gap": 0.49},
	{"t": 9.8, "hard": true, "hip": Vector3(0, 0.84, 0.30), "hipr": Vector3(28, 2, 0), "chestr": Vector3(28, 4, 0), "headr": Vector3(-26, 0, 0), "hr": Vector3(-0.15, 0.83, 1.05), "way": Vector3(0.02, -0.44, 0.90), "slip": 0.68, "flat": Vector3(1, 0, 0), "er": Vector3(-0.9, -0.3, -0.3), "el": Vector3(0.9, -0.3, -0.3), "fl": Vector3(0.26, 0, 0.70), "gap": 0.33, "hl": Vector3(0.27, 1.07, 0.33)},
	{"t": 13, "er": Vector3(-0.75, -0.61, -0.85), "gap": 0.32, "hr": Vector3(-0.15, 0.80, 1.05), "slip": 0.71, "way": Vector3(-0.02, -0.41, 0.91)},
	{"t": 17, "hip": Vector3(0, 0.82, 0.28), "chestr": Vector3(31, 4, 0), "headr": Vector3(-20, 0, 0), "hr": Vector3(-0.16, 0.81, 1.06), "way": Vector3(0.02, -0.40, 0.90), "slip": 0.78, "gap": 0.34, "hl": Vector3(0.25, 1.14, 0.35)},
	{"t": 23, "way": Vector3(-0.60, -0.10, 0.75), "slip": 0.86, "fl": Vector3(0.28, 0.08, 0.50), "gap": 0.35, "hr": Vector3(0.03, 1.13, 0.36)},
	{"t": 32, "all": true}]
## He coils round it, low, and the whole of him goes round once behind the points. `spin` turns him, in degrees.
const WHIRL: Array = [
	{"t": 12, "spin": -46.0, "hip": Vector3(-0.05, 0.98, -0.12), "hipr": Vector3(14, -16, 0), "chestr": Vector3(20, -34, -6), "headr": Vector3(-6, 74, 0), "hr": Vector3(-0.50, 1.10, -0.16), "way": Vector3(-0.42, -0.22, -0.88), "slip": 0.62, "flat": Vector3(0, 1, 0.1), "fl": Vector3(0.30, 0, 0.40), "fr": Vector3(-0.38, 0, -0.42), "er": Vector3(-1.03, -0.93, -0.26)},
	{"t": 16, "er": Vector3(-1.03, -0.84, -0.17), "gap": 0.76, "hr": Vector3(-0.5, 1.08, -0.18), "slip": 0.69, "way": Vector3(-0.52, -0.24, -0.82)},
	{"t": 20, "gap": 0.76, "hl": Vector3(0.28, 1.18, 0.32), "hr": Vector3(-0.61, 1.07, -0.2), "slip": 0.66, "way": Vector3(-0.37, -0.21, -0.9)},
	{"t": 26, "spin": -62.0, "hip": Vector3(-0.06, 0.92, -0.16), "hipr": Vector3(16, -18, 0), "chestr": Vector3(24, -38, -6), "headr": Vector3(-8, 86, 0), "hr": Vector3(-0.62, 1.06, -0.22), "way": Vector3(-0.36, -0.20, -0.91), "slip": 0.70, "er": Vector3(-1.62, -0.21, -0.38), "gap": 0.62},
	{"t": 29.5, "spin": -20.0, "hr": Vector3(-0.53, 1.2, 0.26), "way": Vector3(-0.86, -0.02, 0.10), "slip": 0.93, "headr": Vector3(-4, 40, 0), "gap": 0.9, "hl": Vector3(0.33, 1.17, 0.22)},
	{"t": 32, "spin": 40.0, "hip": Vector3(0, 1.02, 0.12), "hipr": Vector3(12, 4, 0), "chestr": Vector3(12, 6, 0), "headr": Vector3(-6, 6, 0), "hr": Vector3(-0.23, 1.28, 0.58), "way": Vector3(-0.42, 0.02, 0.90), "slip": 1.0, "fl": Vector3(0.24, 0, 0.12), "fr": Vector3(-0.42, 0.12, 0.10), "gap": 0.68, "el": Vector3(0.91, 0.06, -0.52)},
	{"t": 36, "er": Vector3(-0.89, -0.31, 0.37), "gap": 0.67, "hipr": Vector3(8, 13, -6), "hr": Vector3(-0.2, 1.31, 0.59), "slip": 0.95, "way": Vector3(-0.26, 0.05, 0.97)},
	{"t": 40, "spin": 312.0, "hipr": Vector3(8, 15, -6), "chestr": Vector3(10, 12, 0), "headr": Vector3(-6, -10, 0), "hr": Vector3(-0.16, 1.32, 0.58), "way": Vector3(-0.10, 0.08, 1.0), "slip": 1.0, "fr": Vector3(-0.42, 0.12, 0.10), "er": Vector3(-0.89, -0.31, 0.37), "hl": Vector3(0.32, 1.19, 0.25)},
	{"t": 45, "spin": 356.0, "hip": Vector3(0, 0.98, 0.16), "hipr": Vector3(12, 30, 0), "chestr": Vector3(14, 36, 6), "headr": Vector3(-6, -52, 0), "hr": Vector3(0.28, 1.22, 0.42), "way": Vector3(0.90, 0.10, 0.0), "slip": 0.90, "fr": Vector3(-0.42, 0, -0.10), "fl": Vector3(0.36, 0, 0.36)},
	{"t": 52, "spin": 360.0, "hip": Vector3(0, 1.02, 0.12), "hr": Vector3(0.31, 1.29, 0.34), "way": Vector3(0.74, 0.43, -0.52), "slip": 0.60},
	{"t": 56, "gap": 0.76, "hr": Vector3(0.19, 1.37, 0.31), "slip": 0.41, "way": Vector3(0.35, 0.5, -0.43)},
	{"t": 60, "hr": Vector3(-0.04, 1.55, 0.39), "way": Vector3(-0.06, 0.62, -0.09)},
	{"t": 66, "spin": 360.0, "all": true}]
## The weight off his belt, thrown with the left hand; then he leans back and it comes, with whoever is on it.
const THROWN: Array = [
	{"t": 3, "gap": 0.76, "hr": Vector3(-0.38, 1.57, 0.46), "slip": 0.17, "way": Vector3(-0.54, 0.63, -0.04)},
	{"t": 5, "hr": Vector3(-0.41, 1.38, 0.53), "slip": 0.46, "way": Vector3(-0.22, 0.25, 0.59)},
	{"t": 7, "hip": Vector3(-0.03, 1.14, -0.10), "hipr": Vector3(0, 26, 0), "chestr": Vector3(-6, 36, 6), "headr": Vector3(4, -56, 0), "gl": 0.0, "cl": 0.9, "hl": Vector3(0.62, 1.62, -0.36), "el": Vector3(0.9, 0.2, -0.4), "hr": Vector3(-0.40, 1.16, 0.34), "way": Vector3(-0.16, 0.10, 1.0), "slip": 0.45, "flat": Vector3(1, 0, 0)},
	{"t": 12, "hip": Vector3(0, 1.10, 0.18), "hipr": Vector3(10, -16, 0), "chestr": Vector3(14, -28, -4), "headr": Vector3(-6, 40, 0), "gl": 0.0, "cl": 0.2, "hl": Vector3(0.16, 1.62, 0.84), "hr": Vector3(-0.50, 1.20, 0.10), "fl": Vector3(0.26, 0, 0.56)},
	{"t": 18, "gl": 0.0, "cl": 1.0, "hl": Vector3(0.18, 1.52, 0.78), "way": Vector3(-0.10, 0.04, 1.0)},
	{"t": 23, "hard": true, "hip": Vector3(0.02, 0.98, -0.16), "hipr": Vector3(-4, 22, 0), "chestr": Vector3(-8, 34, 6), "headr": Vector3(2, -52, 0), "gl": 0.0, "cl": 1.0, "hl": Vector3(0.62, 1.12, -0.20), "hr": Vector3(-0.28, 1.14, 0.44), "way": Vector3(0.05, 0.02, 1.0), "slip": 0.60, "er": Vector3(-1.11, -1, -0.17)},
	{"t": 29, "gl": 0.0, "cl": 0.9, "hl": Vector3(0.60, 1.10, -0.10), "hr": Vector3(-0.24, 1.14, 0.48), "way": Vector3(0.05, 0.02, 1.0), "slip": 0.60},
	{"t": 36, "gap": 0.76, "hr": Vector3(-0.47, 1.36, 0.2), "slip": 0.25, "way": Vector3(-0.3, 0.8, 0.5)},
	{"t": 38, "hr": Vector3(-0.52, 1.5, 0.24), "way": Vector3(-0.61, 0.73, -0.02)},
	{"t": 40, "all": true}]
## On the points, up over his head, and down on the stones in front of him.
const LIFTED: Array = [
	{"t": 3, "hard": true, "hip": Vector3(0, 0.98, 0.22), "hipr": Vector3(14, 10, 0), "chestr": Vector3(16, 14, 0), "headr": Vector3(-14, -20, 0), "hr": Vector3(-0.05, 1.2, 0.47), "way": Vector3(0.1, 0.2, 0.97), "slip": 0.46, "flat": Vector3(1, 0, 0), "fl": Vector3(0.26, 0, 0.62)},
	{"t": 8, "hip": Vector3(0, 0.88, 0.16), "chestr": Vector3(22, 10, 0), "hr": Vector3(-0.16, 1.08, 0.71), "way": Vector3(0, 0.14, 1.0), "slip": 0.26, "el": Vector3(1.09, 0.19, -0.05), "gap": 0.88, "hl": Vector3(0.28, 1.14, 0.36)},
	{"t": 12, "el": Vector3(1.02, 0.35, 0.25), "gap": 0.76, "hr": Vector3(0.05, 1.32, 0.56), "slip": 0.42, "way": Vector3(0.31, 0.8, 0.51)},
	{"t": 17, "hip": Vector3(0, 1.26, 0.0), "hipr": Vector3(-8, 0, 0), "chestr": Vector3(-20, 0, 0), "headr": Vector3(-14, 0, 0), "hr": Vector3(-0.14, 1.94, 0.22), "way": Vector3(0, 0.96, 0.22), "slip": 0.42, "er": Vector3(-0.8, 0.4, 0.4), "el": Vector3(0.8, 0.4, 0.4)},
	{"t": 21, "hip": Vector3(0, 1.28, 0.04), "hr": Vector3(-0.14, 2.03, 0.28), "way": Vector3(0, 0.92, 0.34), "slip": 0.42, "hl": Vector3(0.3, 1.18, 0.27), "el": Vector3(1.19, 1.25, 0.6), "gap": 0.65},
	{"t": 26, "hard": true, "hip": Vector3(0, 0.80, 0.30), "hipr": Vector3(30, 0, 0), "chestr": Vector3(40, 0, 0), "headr": Vector3(-38, 0, 0), "hr": Vector3(-0.1, 0.98, 0.86), "way": Vector3(0, -0.40, 0.92), "slip": 0.62, "er": Vector3(-0.87, -0.06, -0.23), "el": Vector3(0.9, -0.3, -0.3), "fl": Vector3(0.26, 0, 0.74), "gap": 0.76, "hl": Vector3(0.28, 1.11, 0.33)},
	{"t": 30, "gap": 0.76, "hr": Vector3(-0.1, 0.95, 0.83), "slip": 0.62, "way": Vector3(0, -0.4, 0.92)},
	{"t": 35, "hip": Vector3(0, 0.78, 0.28), "hr": Vector3(-0.12, 0.92, 0.80), "way": Vector3(0, -0.38, 0.92), "slip": 0.66, "gap": 0.86},
	{"t": 40, "way": Vector3(-0.51, 0.06, 0.86), "slip": 0.32, "fl": Vector3(0.30, 0.07, 0.46), "hr": Vector3(-0.36, 1.18, 0.71)},
	{"t": 43, "hr": Vector3(-0.25, 1.34, 0.57), "way": Vector3(-0.92, 0.3, 0.25)},
	{"t": 48, "all": true}]
## Too big to lift: in, turned one way, turned the other, and out through whatever holds it.
const TWISTED: Array = [
	{"t": 3, "hard": true, "hip": Vector3(0, 0.98, 0.24), "hipr": Vector3(14, 10, 0), "chestr": Vector3(16, 14, 0), "headr": Vector3(-18, -20, 0), "hr": Vector3(-0.08, 1.26, 0.75), "way": Vector3(0.1, -0.11, 0.99), "slip": 0.54, "flat": Vector3(1, 0, 0), "fl": Vector3(0.26, 0, 0.64), "fr": Vector3(-0.34, 0, -0.46), "hl": Vector3(0.25, 1.12, 0.31), "gap": 0.44, "er": Vector3(-0.8, -0.5, -0.3)},
	{"t": 5, "el": Vector3(1.08, 0.06, -0.72), "er": Vector3(-1.39, -0.17, -0.88), "hr": Vector3(-0.08, 1.19, 0.68), "way": Vector3(0.27, -0.16, 0.95)},
	{"t": 8, "hard": true, "hip": Vector3(0.05, 0.92, 0.30), "chestr": Vector3(20, 24, 14), "hr": Vector3(-0.14, 1.09, 0.54), "way": Vector3(-0.04, 0.14, 0.99), "flat": Vector3(0.1, 1, 0), "slip": 0.73, "gap": 0.66, "hl": Vector3(0.26, 1.06, 0.36)},
	{"t": 13, "chestr": Vector3(12, -4, -4), "hr": Vector3(-0.15, 1.28, 0.46), "slip": 0.3, "gap": 0.54},
	{"t": 17, "hard": true, "hip": Vector3(-0.05, 0.90, 0.32), "chestr": Vector3(24, -16, -14), "hr": Vector3(-0.19, 1.19, 0.64), "way": Vector3(0.1, 0.3, 0.95), "flat": Vector3(-1, -0.2, 0), "slip": 0.72, "gap": 0.33, "er": Vector3(-0.8, -0.5, -0.2), "el": Vector3(0.64, -0.31, -0.29)},
	{"t": 21, "gap": 0.41, "hr": Vector3(-0.29, 1.34, 0.62), "slip": 0.55, "way": Vector3(0, 0.15, 1)},
	{"t": 26, "hip": Vector3(0, 0.86, 0.12), "hipr": Vector3(18, 16, 0), "chestr": Vector3(28, 20, 0), "headr": Vector3(-24, -30, 0), "hr": Vector3(-0.17, 1.14, 0.76), "way": Vector3(0, 0.36, 1.0), "slip": 0.33, "gap": 0.44, "er": Vector3(-0.94, -0.99, -0.37), "hl": Vector3(0.33, 1.07, 0.52), "el": Vector3(0.85, -0.51, -0.23)},
	{"t": 30, "hard": true, "hip": Vector3(-0.02, 1.22, -0.02), "hipr": Vector3(-6, -24, 0), "chestr": Vector3(-18, -26, -8), "headr": Vector3(4, 44, 0), "hr": Vector3(-0.34, 1.86, 0.30), "way": Vector3(-0.30, 0.94, 0.10), "slip": 0.47, "er": Vector3(-0.9, 0.3, 0.2), "hl": Vector3(0.38, 0.98, 0.44)},
	{"t": 38, "hr": Vector3(-0.36, 1.84, 0.24), "way": Vector3(-0.36, 0.92, -0.10), "slip": 0.4},
	{"t": 50, "all": true}]
const SWIVELS: float = 0.42   # how far an elbow goes round in a tick
## The end: he plants it, hangs from it, and stays there.
const HANGS: Dictionary = {
	"heat": [[0, 1.7]], "gr": [[0, 1.0]], "cr": [[0, 1.0]], "gl": [[0, 1.0], [8, 0.0], [20, 0.0], [32, 1.0]], "slip": [[0, 0.0], [30, 0.0]], "flat": [[0, Vector3(0.12, 0, 1)]],
	"hip": [[0, Vector3(-0.02, 1.185, 0)], [12, Vector3(0.06, 1.10, -0.10)], [34, Vector3(0, 0.60, -0.10), true], [42, Vector3(0, 0.65, -0.08)], [120, Vector3(0, 0.55, -0.12)]],
	"hipr": [[0, Vector3(3, -4, 0)], [12, Vector3(-10, 12, 4)], [34, Vector3(16, 0, 0)], [120, Vector3(20, 0, 2)]],
	"chestr": [[0, Vector3(4, 2, 0)], [10, Vector3(-26, 10, 8), true], [34, Vector3(22, 0, 0), true], [62, Vector3(4, 0, 0)], [120, Vector3(26, 0, 5)]],
	"headr": [[0, Vector3(6, 4, 0)], [10, Vector3(-24, 0, 8)], [34, Vector3(24, 0, 0)], [64, Vector3(-22, 0, -4)], [122, Vector3(40, 0, -12)]],
	"hr": [[0, Vector3(-0.38, 1.545, 0.30)], [16, Vector3(-0.30, 1.50, 0.42)], [34, Vector3(-0.08, 1.34, 0.46), true], [120, Vector3(-0.08, 1.30, 0.44)]],
	"way": [[0, Vector3(-0.72, 0.66, 0.12)], [16, Vector3(-0.20, 1, 0.05)], [34, Vector3(0.02, 1, 0.02), true], [120, Vector3(-0.06, 1, 0.08)]],
	"hl": [[0, Vector3(0.24, 1.10, 0.34)], [12, Vector3(0.62, 1.30, 0.10)], [32, Vector3(0.0, 0.70, 0.46)]],
	"er": [[0, Vector3(-0.9, -0.9, -0.2)]], "el": [[0, Vector3(1.0, -0.1, -0.5)]],
	"fl": [[0, Vector3(0.40, 0, 0.16)], [18, Vector3(0.34, 0.06, 0.24)], [30, Vector3(0.28, 0, 0.32), true]], "fr": [[0, Vector3(-0.42, 0, 0.02)], [20, Vector3(-0.34, 0.04, -0.20)], [34, Vector3(-0.24, 0.02, -0.46), true]]}
static var STROKES: Dictionary = {"cut_down": Vector2(6, 14.5), "cut_back": Vector2(6, 14.5), "cut_fall": Vector2(6, 11.5), "verdict": Vector2(28, 47), "skewer": Vector2(20, 28), "drive": Vector2(27, 33), "chain": Vector2(-2, -1)}

const FORK: float = 0.80      # from his right hand to the points
const END: float = 1.24       # and to the other end

var _pointed: Dictionary = {}   # side -> [along the arm, where its elbow points], in his own space
var _way: String = Args.get_value("way", "hunter")
const STRAIGHT: Array[String] = ["guard_piercer"]      # moves his hands go into by the straight way: measured, each by itself
const QUIET: Array[String] = ["die_out", "die_in"]      # moves that are no effort
var burden: Burden = Burden.new()
var _at: float = 0.0                       # tick of the move
var _wrist: Vector3                         # of the arm that is being solved, and its shoulder
var _joint: Vector3
var _poses: Array = []                      # where he is and where he will be in a moment (Clearance.LOOKS), and in each
var _chests: Array = []                     # his chest
var _slides: float = 0.76                   # how far down the pole his left hand was
var _wrists: Array = []                     # and his wrists, [left, right]
var _off_palm: Dictionary = {"_l": Vector3(0, 0.07, 0), "_r": Vector3(0, 0.07, 0)}   # from the grip in his hand to its wrist, in his own space
var _spun: float = 0.0
const SHINS: float = 0.115      # metres between the middles of his shins at the least: 9 cm is touching
const SUPPLE: float = 0.9     # how much more his empty hand gives at a run than walking
var _hurry: float = 0.0
var empty: bool = false       # as on the sheet: arms away from him and nothing in his hands


## Three ways for him to go; see KnightRig.pace for what each number is. `carry`: what he does with the fork, walking and running.
## At rest with nobody near. He looks one way and then the other; weighs the fork and sets it down; loosens the shoulder under
## the iron; and looks at the hand that will not be his tonight.
const NOTHING: Dictionary = {"hip": Vector3.ZERO, "hipr": Vector3.ZERO, "chestr": Vector3.ZERO, "headr": Vector3.ZERO, "hl": Vector3.ZERO, "hr": Vector3.ZERO, "cl": 0.0}
const WHIMS: Array = [
	[{"t": 26.0, "headr": Vector3(2, -34, 0), "chestr": Vector3(0, -5, 0)}, {"t": 78.0, "headr": Vector3(1, -38, 2), "chestr": Vector3(0, -7, 0)}, {"t": 118.0, "headr": Vector3(5, 30, -2), "chestr": Vector3(1, 6, 0)}, {"t": 170.0, "headr": Vector3(3, 34, -2), "chestr": Vector3(1, 7, 0)}, {"t": 206.0, "all": true}],
	[{"t": 16.0, "hip": Vector3(0, -0.012, 0), "chestr": Vector3(3, 3, 0), "headr": Vector3(6, -10, 0)}, {"t": 40.0, "hr": Vector3(0.02, 0.115, 0.02), "hip": Vector3(0.012, 0.006, 0), "chestr": Vector3(-3, 5, 2), "headr": Vector3(2, -14, 0)}, {"t": 54.0, "hr": Vector3(0.02, 0.120, 0.02)}, {"t": 62.0, "hard": true, "hr": Vector3.ZERO, "chestr": Vector3(3, 0, 0), "hip": Vector3(0, -0.014, 0)}, {"t": 96.0, "all": true}],
	[{"t": 22.0, "chestr": Vector3(-3, -8, -6), "hl": Vector3(0.03, 0.07, -0.07), "headr": Vector3(3, 6, -7)}, {"t": 44.0, "chestr": Vector3(-5, -3, -9), "hl": Vector3(0.05, 0.10, 0.02), "headr": Vector3(2, 4, -11)}, {"t": 64.0, "chestr": Vector3(4, 7, 3), "hl": Vector3(0.01, -0.015, 0.07), "headr": Vector3(2, -4, 6)}, {"t": 100.0, "all": true}],
	[{"t": 34.0, "hl": Vector3(-0.17, 0.20, 0.27), "cl": -0.25, "headr": Vector3(24, 16, 0), "chestr": Vector3(3, 3, 0)}, {"t": 66.0, "hl": Vector3(-0.17, 0.21, 0.27), "cl": -0.30, "headr": Vector3(27, 18, 3)}, {"t": 80.0, "cl": 0.62}, {"t": 104.0, "cl": 0.66, "hl": Vector3(-0.16, 0.19, 0.26), "headr": Vector3(28, 18, 3)}, {"t": 122.0, "cl": -0.10}, {"t": 164.0, "all": true}]]

var loose: Dictionary = {"_l": Digits.new(1), "_r": Digits.new(2)}   # his hands, as far as they hold nothing
var _firm: Dictionary = {"_l": 0.0, "_r": 0.0}                       # and how far they do
var braced: float = 0.0                      # how far he holds the shaft up before him
var whim: Whim = Whim.new(NOTHING, WHIMS, Vector2(280, 620))
var stride: Stride
var _treads: bool = false      # his feet are where Gait has them this tick
var turning: Turning = Turning.new()
var _gone: float = 0.0                      # 0 he stands, 1 he is on his way
var _fore: Vector3                         # the free forearm: how far bent, how fast it goes, where the upper arm was
var heft: float = 0.0                       # metres his load is above where his hand would have it
var _quick: float = 0.0                     # how much of a run it is, for all but the feet
var _borne: float = 0.0                     # the pole on its way from the staff he leans on to what he drags
var _load: Vector2                          # what he carries, behind his own movement: up and down, and how fast


func _measure() -> void:
	super()
	clear = Clearance.new(Anatomy.MAN)
	passage.inside = _pole_in
	tone = {"iron": Color(0.330, 0.302, 0.304), "dark": Color(0.246, 0.224, 0.228), "worn": Color(0.415, 0.376, 0.362), "hide": UMBER, "skin": Color(0.170, 0.152, 0.162), "light": Color(1.0, 0.5, 0.12, 0.0),
		"glove": Color(0.215, 0.192, 0.202), "blunt": 0.8, "tip": Color(0.205, 0.182, 0.192), "claw": Color(0.215, 0.192, 0.202), "nail": Color(0.205, 0.182, 0.192)}
	legs = Vector2(0.60, 0.505)
	stoop = 8.0
	palms = 0.05
	yields = 0.972
	gait.stays = 0.63
	go(_way)
	arms = Vector2(0.372, 0.350)
	shoulders = Vector3(0.215, 0.405, 0.0)
	neck = Vector3(0, 0.53, 0.015)
	hip_wide = 0.115
	long = 0.80
	held = -0.76
	stand = {"slip": 0.0, "spin": 0.0, "hip": Vector3(0, 1.262, 0), "hipr": Vector3(1, -6, 0), "chestr": Vector3(3, 4, 0), "headr": Vector3(4, 4, 0), "fl": Vector3(0.165, 0, 0.10), "fr": Vector3(-0.165, 0, -0.06),
		"hr": Vector3(-0.50, 1.34, 0.20), "way": Vector3(-0.10, 1.0, 0.04), "flat": Vector3(0.25, 0, 1), "er": Vector3(-0.8, -0.9, -0.5), "hl": Vector3(0.45, 1.085, 0.05), "el": Vector3(0.9, -0.1, -0.55), "cl": 0.25}
	guard = {"hip": Vector3(-0.02, 1.185, 0), "hipr": Vector3(3, -4, 0), "chestr": Vector3(4, 2, 0), "headr": Vector3(6, 4, 0), "fl": Vector3(0.40, 0, 0.16), "fr": Vector3(-0.42, 0, 0.02),
		"hr": Vector3(-0.38, 1.545, 0.30), "hl": Vector3(0.24, 1.10, 0.34), "gl": 1.0, "way": Vector3(-0.72, 0.66, 0.12), "flat": Vector3(0.12, 0.0, 1.0), "er": Vector3(-0.9, -0.9, -0.2), "el": Vector3(1.0, -0.1, -0.5)}
	moves = {"turn": _lined(NIGHTFALL), "wake": _lined(DAYBREAK)}
	_tones(Color(1.0, 0.93, 0.90), Color(0.66, 0.15, 0.20), Color(0.17, 0.05, 0.09))
	if empty:
		stand.merge({"hipr": Vector3.ZERO, "chestr": Vector3.ZERO, "headr": Vector3.ZERO, "hip": Vector3(0, 1.268, 0), "gr": 0.0, "cr": -0.1, "cl": -0.1, "fl": Vector3(0.165, 0, 0.0), "fr": Vector3(-0.165, 0, 0.0),
			"hr": Vector3(-0.485, 1.115, 0.05), "hl": Vector3(0.485, 1.115, 0.05), "er": Vector3(-0.15, 0.2, -1.0), "el": Vector3(0.15, 0.2, -1.0)}, true)

	for one: Dictionary in [stand, guard]:
		one.merge({"slip": 0.0, "gap": 0.76, "yl": 0.0, "yr": 0.0})


## Which of WAYS he goes by.
func go(way: String) -> void:
	_way = way
	stride = Stride.new(way)
	gait.length = stride.pair("long")
	gait.share = stride.pair("stance")
	gait.lift = stride.pair("lift")
	gait.strike = stride.pair("strike")
	gait.flat_by = stride.pair("flat")
	gait.heels = stride.pair("heel")
	gait.push = stride.pair("push")


func wants(yaw: float) -> void:
	turning.look = yaw


## He breathes standing; going, the steps do it.
func _stand(p: Dictionary) -> void:
	var held := p.duplicate()
	super(p)
	for key: String in ["hip", "chestr", "headr", "hl", "hr"]:
		p[key] = (p[key] as Vector3).lerp(held[key], 0.9 * _gone)
	if not empty:
		whim.lay_on(p)


## The feet first; then the hips over the foot that carries, the back a moment after the hips, the arm after the back; the head
## gives back most of what the others do. Every curve is keyed on contact, down, passing and up (Stride).
func _walk(p: Dictionary) -> void:
	whim.tick(going.length() < 0.2 and dashing <= 0.0 and struck <= 0.0, sheathed)
	var here := global_transform
	var speed := Vector3(going.x, 0, going.z).length()
	var run := gait.running(speed)
	_hurry = run
	var set_off := smoothstep(0.3, 1.8, speed)
	var shift := Vector3(0, 0, -stride.of("behind", run) * set_off)
	var close := Vector3(lerpf(1.0, stride.of("wide", run), set_off), 1, 1.0 - set_off)   # going, neither foot is the front one
	gait.trail = -shift.z
	var homes := [p["fl"] * close + shift, p["fr"] * close + shift]
	gait.tick(here, going, homes, _time <= 1)
	turning.turn(_time, atan2(here.basis.z.x, here.basis.z.z), going)
	_treads = true
	var back := here.affine_inverse()
	p["fl"] = back * gait.feet[0].at
	p["fr"] = back * gait.feet[1].at
	p["rl"] = gait.feet[0].roll
	p["rr"] = gait.feet[1].roll
	_quick = move_toward(_quick, run, 0.10)   # his feet change pace at once, the rest of him takes a moment
	run = _quick
	_gone = move_toward(_gone, set_off, float(stride.own["blend"]) * (1.0 if set_off < _gone else 1.0 - minf(1.0, struck * 2.0)))   # shoved by a blow, his feet catch him; that is not setting off, and he keeps both hands on it
	var k := smoothstep(0.0, 1.0, _gone)
	_run = k
	var ph := gait.phase
	var late: float = stride.own["late"]
	var was_y: float = (p["hip"] as Vector3).y
	p["hip"] += Vector3(stride.side("x", ph, run), stride.both("y", ph, run), stride.both("z", ph, run)) * 0.01 * k
	p["hipr"] = (p["hipr"] as Vector3).lerp(Vector3(stride.both("hip_lean", ph, run), stride.side("hip_turn", ph, run), stride.side("hip_tilt", ph, run)), k)
	p["chestr"] = (p["chestr"] as Vector3).lerp(Vector3(stride.both("back_lean", ph - late, run), stride.side("back_turn", ph - late, run), stride.side("back_tilt", ph - late, run)), k)
	var trunk: Vector3 = (p["hipr"] as Vector3) + (p["chestr"] as Vector3)
	p["headr"] = (p["headr"] as Vector3).lerp(-trunk * Vector3(stride.own["still"], 0.92, stride.own["still"]), k)
	# what he carries is heavy: it goes on up when he comes down, and sinks a moment after him
	var fell := (p["hip"] as Vector3).y - was_y
	_load.y += (fell - _load.x) * 0.10 - _load.y * 0.30
	_load.x += _load.y
	heft = (_load.x - fell) * float(stride.own["heft"]) * k
	turning.lay_on(p, here, going, gait, homes, gait.span.y)
	_head_at.y += turning.glance
	_carry_round(p)
	_arms_on(p, k, run, ph * TAU)
	p["hl"] += Vector3(0.006 * absf(turning.lean.x) * k, 0, 0)      # leaning, the empty hand hangs clear of his thigh
	if braced > 0.0:   # the legs go on with what they do; the rest of him is behind the shaft
		var up := smoothstep(0.0, 1.0, braced)
		var bob: Vector3 = (p["hip"] as Vector3) * Vector3(1, 0, 1)
		for key: String in GuardPoses.HOLD:
			var to: Variant = GuardPoses.HOLD[key]
			p[key] = lerp(p[key], to + bob if key == "hip" else to, up)


## What he holds comes round with his chest, not with the way he faces: also what is left over from a blow.
func _carry_round(p: Dictionary) -> void:
	var by := _turn(Vector3(0, turning.chest, 0))
	for key: String in ["hr", "hl", "way", "flat"]:
		p[key] = by * (p[key] as Vector3)
	if passage.busy():
		passage.turned(_turn(Vector3(0, turning.swung, 0)), ["hr", "hl", "way", "flat"])


## The free arm by its own curves: shoulder first, elbow after it.
func _let_swing(p: Dictionary, s: float, k: float, run: float, _swing: float, _late: float) -> void:
	var trunk := Transform3D(_turn(p["hipr"]), p["hip"]) * Transform3D(_turn(p["chestr"]), Vector3(0, 0.09, 0))
	var from := trunk * Vector3(s * shoulders.x, shoulders.y, shoulders.z)
	var upper := deg_to_rad(stride.round_trip("arm", gait.phase - 0.03, run))
	var bend := deg_to_rad(stride.round_trip("elbow", gait.phase - 0.06, run))
	# the forearm hangs from the elbow on a spring: it comes after the upper arm and goes a little too far
	if k < 0.05:
		_fore = Vector3(bend, 0.0, upper)
	_fore.y += (bend - _fore.x) * 0.16 - _fore.y * 0.34 - (upper - _fore.z) * 0.10
	_fore = Vector3(_fore.x + _fore.y, _fore.y, upper)
	bend = maxf(deg_to_rad(9.0), _fore.x)
	var elbow := from + Vector3(s * stride.of("arm_out", run), -cos(upper), sin(upper)).normalized() * arms.x
	var hand := elbow + Vector3(-s * stride.of("hand_in", run), -cos(upper + bend), sin(upper + bend)).normalized() * (arms.y - 0.004)
	p["hl"] = (p["hl"] as Vector3).lerp(hand, k)
	p["el"] = (p["el"] as Vector3).normalized().lerp((trunk.basis.inverse() * (elbow - (from + hand) * 0.5)).normalized(), k)
	p["cl"] = lerpf(p["cl"], lerpf(0.26, 0.42, run), k)


## `slip`: how far the pole has run out through his hands, in metres. Far out, the fork reaches and drags; the end is all he holds.
func tick(move: String, t: float, speed: float, floor_y: float) -> void:
	_at = t
	var turned := 0.0
	if moves.has(move):
		turned = float((moves[move] as Keyed).at(t).get("spin", 0.0))
		_spun = turned
	else:  # cut short: he finishes the turn by the nearer way
		_spun = wrapf(_spun, -180.0, 180.0) * 0.72
		turned = _spun
	if absf(turned) > 0.1:
		global_basis = global_basis * Basis(Vector3.UP, deg_to_rad(turned))
	if not _last.is_empty() and float(_last["gl"]) > 0.5:      # what lets go of the pole leaves from there, not from where the pose had it
		_last["hl"] = (_last["hr"] as Vector3) - (_last["way"] as Vector3).normalized() * _gap_of(_last)
	if not passage.busy() or t <= 1.0 or _doing != (move if moves.has(move) else _doing):      # with a wall beside him the way round his ribs is through the stone, or back into them
		passage.trunk = ribs if (room == null or room.presses() <= 0.0) and not STRAIGHT.has(move) else Callable()
	super(move, t, speed, floor_y)


## Where his ribs are in a pose, in his own space.
static func ribs(p: Dictionary) -> Transform3D:
	return Transform3D(_turn(p["hipr"]), p["hip"]) * Transform3D(_turn(p["chestr"]), Vector3(0, 0.09, 0))


## How deep his pole and the arms that lead it are in his trunk and head in a pose, in his own space.
func _pole_in(p: Dictionary) -> float:
	if float(p["gr"]) < 0.5:
		return 0.0
	var breast := ribs(p)
	var way := (p["way"] as Vector3).normalized()
	var at: Vector3 = p["hr"]
	return clear.pole_in([["chest", breast, Anatomy.MAN_CHEST], ["hips", Transform3D(_turn(p["hipr"]), p["hip"]), Anatomy.HIPS], ["head", breast * Transform3D(_turn(p["headr"]), neck), Anatomy.MAN_HEAD]],
			at + way * (FORK + float(p["slip"]) - 0.10), at - way * (END - float(p["slip"])),
			[[breast * (shoulders * Vector3(-1, 1, 1)), at], [breast * shoulders, (p["hl"] as Vector3).lerp(at - way * _gap_of(p), clampf(p["gl"], 0.0, 1.0))]])


## Where the feet go says little about the shins above them when his hips are still on their way round. So they are looked at as they are
## drawn, and a leg in the air that would touch the other goes further out.
func _legs(p: Dictionary) -> void:
	super(p)
	if not _treads:
		return
	_treads = false
	for i: int in 3:
		if not _part_shins(p):
			return
		super._legs(p)


func _part_shins(p: Dictionary) -> bool:
	var l: Gait.Foot = gait.feet[0]
	var r: Gait.Foot = gait.feet[1]
	if l.down and r.down:
		return false
	var knees: Array[Vector3] = [_parts["shin_l"].global_position, _parts["shin_r"].global_position]
	var heels: Array[Vector3] = [_parts["foot_l"].global_transform * Vector3(0, 0.10, 0), _parts["foot_r"].global_transform * Vector3(0, 0.10, 0)]
	var near := Geometry3D.get_closest_points_between_segments(knees[0], heels[0], knees[1], heels[1])
	var aside := hips.basis.x.normalized()
	var off := near[0] - near[1]
	var room := off.length() * (1.0 if off.dot(aside) > 0.0 else -1.0)
	if room > SHINS:
		return false
	var by := minf(SHINS - room, 0.12) * (1.0 if l.down or r.down else 0.5)
	for i: int in 2:
		var foot: Gait.Foot = gait.feet[i]
		if foot.down:
			continue
		var low := clampf(knees[i].distance_to(near[i]) / knees[i].distance_to(heels[i]), 0.5, 1.0)      # up at the knee a push at the foot does half
		var push := by / low * (1.0 if i == 0 else -1.0)
		foot.aside += push
		foot.at += aside * push
		p["fl" if i == 0 else "fr"] += global_basis.inverse() * aside * push
	return true


func _yield_pole(p: Dictionary, move: String, t: float) -> void:
	if float(p.get("gr", 1.0)) < 0.5:
		room.rest()
		return
	room.cuts = sweeping(move, t) or sweeping(move, t + BodyRoom.AHEAD)
	var next: Dictionary = (moves[move] as Keyed).at(t + BodyRoom.AHEAD) if move != "" and t < (moves[move] as Keyed).last - BodyRoom.AHEAD else {}
	room.hold(self, p, next, "way", "slip", FORK, END)


func sweeping(move: String, t: float) -> bool:
	return STROKES.has(move) and moves.has(move) and t >= STROKES[move].x and t <= STROKES[move].y


## Also where a blow wounds before the stroke that leaves a trail: Driving Thrust bites and turns before it rips.
func wounds(move: String, t: float) -> bool:
	return move == "drive" and (WerewolfSim.RIP as Array).any(func(at: int) -> bool: return t >= at - 3 and t <= at + 1)


## From which tick on the iron has done what it came for. An ultimate comes back for more until it is over.
func _done(move: String) -> float:
	return INF if UltimatePoses.STROKES.has(StringName(move)) else (SWEEPS[move] as Vector2).y if SWEEPS.has(move) else float((ArtPoses.STROKES[StringName(move)] as Vector2i).y) if ArtPoses.STROKES.has(StringName(move)) else INF


## What the blow has left in him, before his feet are put on the ground.
func _settle(p: Dictionary) -> void:
	var plays := moves.has(_doing)
	burden.lay_on(p, plays and not QUIET.has(_doing), (not plays or _at > _done(_doing)), 0.0 if plays or dashing > 0.0 else 1.0 - 0.6 * _gone, [["headr", 0.9]])
	for hand: String in ["hr", "hl"]:
		p[hand] += Vector3(0, burden.shrug * 0.7, 0)
	super(p)


func _dodge(p: Dictionary, k: float) -> void:
	super(p, k)
	p["gl"] = 0.0
	p["hl"] = (p["hl"] as Vector3).lerp(Vector3(0.52, 0.74, 0.34), sin(minf(1.0, k * 1.5) * PI * 0.5) * (1.0 - smoothstep(0.65, 1.0, k)))      # out beside him: he bends down between his arms, not onto them
	p["slip"] = lerpf(p["slip"], 0.55, sin(k * PI))


func _reach(s: float, to: Vector3, on: Transform3D, k: float, pole: Vector3, lift: float) -> Vector3:
	var side := "_l" if s > 0.0 else "_r"
	var rest := shoulders
	if clear != null and clear.on:
		_wrist = to.lerp(on.origin, k)
		shoulders += burden.girdle(side, chest.affine_inverse() * _wrist) * Vector3(s, 1, 1)
		shoulders += clear.gives(side, s, chest, shoulders * Vector3(s, 1, 1), _wrist, arms.x + arms.y) * Vector3(s, 1, 1) * (1.0 - clampf(lift, 0.0, 1.0))   # a move that lifts it has said where it is
		_joint = chest * (shoulders * Vector3(s, 1, 1) + Vector3(s * 0.03, 0.10, -0.08) * lift)
	var grip := super(s, to, on, k, pole, lift)
	shoulders = rest
	_firm[side] = clampf(k, 0.0, 1.0)
	var hand: Digits = loose[side]
	var fist: Node3D = _parts["fist" + side]
	if clear != null and clear.on and s < 0.0:      # the left arm is solved after it, and keeps off it
		clear.now.beside.append([_joint, _elbows[side], 0.055, 0, true])
		clear.now.beside.append([_elbows[side], fist.global_position, 0.042, 0, true])
	hand.tick(fist.global_transform, global_position, 0.30 * (1.0 - _gone))
	if k >= 1.0:
		return grip
	fist.global_basis = fist.global_basis * hand.bent(k, 1.0 + SUPPLE * _hurry)
	return fist.global_transform * PALM


## A hand at rest is a row of fingers each a little more bent than the one before it, the thumb lying in front of the first.
## Shut round something, they shut together and stay so.
func _close(side: String, k: float) -> void:
	var s: float = _fingers[side][0]
	var nodes: Array = _fingers[side][1]
	var hand: Transform3D = _parts["fist" + side].global_transform
	var free: float = (1.0 - _firm[side]) * (1.0 - smoothstep(0.75, 1.0, k))
	var gives: Digits = loose[side]
	for i: int in 5:
		var own := clampf(k + free * [-0.10, -0.01, 0.07, 0.13, -0.05][i], -0.4, 1.0)
		var more_curl := gives.curl[i] * free * (1.0 + SUPPLE * _hurry)
		var root := Vector3((i - 1.5) * 0.031, -0.092 + 0.008 * absf(i - 1.5), 0.004)
		var bend := lerpf(0.22, 1.32, own) + 0.06 * (i % 2) * (1.0 - free) + more_curl * 0.6
		var more := lerpf(0.30, 1.75, own) + more_curl
		var b := Basis(Vector3(0, 0, 1), (i - 1.5) * lerpf(0.16, 0.10, free) * (1.0 - clampf(own, 0.0, 1.0)))
		if i == 4:  # the thumb comes from the side, over the top
			root = Vector3(s * 0.052, -0.030, 0.012)
			b = Basis(Vector3(0, 0, 1), s * lerpf(lerpf(0.75, 0.42, free), 0.15, own))
			bend = lerpf(0.35, 1.15, own) + 0.10 * free + more_curl * 0.5
			more = lerpf(0.25, 1.30, own) + more_curl * 0.5
		var first := Transform3D(b * Basis(Vector3.RIGHT, -bend), root)
		(nodes[i * 2] as Node3D).global_transform = hand * first
		var joint := first * Vector3(0, -0.076 if i < 4 else -0.058, 0)
		(nodes[i * 2 + 1] as Node3D).global_transform = hand * Transform3D(b * Basis(Vector3.RIGHT, -bend - more), joint)


func _bend(side: String, along: Vector3, pole: Vector3) -> Vector3:
	var way := super(side, along, pole)
	if clear == null or not clear.on:
		return way
	var coming: Array = []
	for n: int in range(1, _poses.size()):
		var q: Dictionary = _poses[n]
		var left := side == "_l"
		var trunk: Transform3D = _chests[n]
		var hand: Vector3 = _wrists[n][0 if left else 1]
		coming.append([trunk * (shoulders * Vector3(1 if left else -1, 1, 1)), hand, trunk.basis * (q["el" if left else "er"] as Vector3), trunk.basis])
	way = clear.elbow(side, _joint, _wrist, arms.x, arms.y, way, chest.basis, coming)
	# an elbow goes round; it does not turn over. Where it was, carried along with the arm:
	var arm := global_basis.inverse() * along
	if _pointed.has(side):
		var was: Vector3 = Quaternion(_pointed[side][0], arm) * (_pointed[side][1] as Vector3)
		var now := global_basis.inverse() * way
		way = global_basis * was.rotated(arm, clampf(was.signed_angle_to(now, arm), -SWIVELS, SWIVELS))
	_pointed[side] = [arm, (global_basis.inverse() * way).normalized()]
	return way


## Hands and pole out of his own body, now and in a moment (Clearance).
func _keep_clear(p: Dictionary, move: String, t: float) -> void:
	var here := global_transform
	_poses = [p]
	_chests = [chest]
	_wrists = [[]]
	var moments: Array = [Clearance.moment(Anatomy.trunk(self), _leg_lines())]
	for n: int in range(1, Clearance.LOOKS.size()):
		var q := _soon(p, move, t, Clearance.LOOKS[n])
		if q.is_empty():
			break
		q["chestr"] += burden.over
		_poses.append(q)
		moments.append(_moment(q, Clearance.LIKE[n]))
	clear.begin(here, moments, sweeping(move, t + 3.0) or sweeping(move, t) or wounds(move, t), move, room.presses() if room != null else 0.0)
	var hand: float = Anatomy.FAT["hand"][0]
	var fore: float = Anatomy.FAT["fore"][1]
	var right: Array = []
	var left: Array = []
	var iron: Array = []
	var grips: Array = []
	var back: Vector3 = here.basis * _off_palm["_r"]
	var back_l: Vector3 = here.basis * _off_palm["_l"]
	var from := chest * (shoulders * Vector3(-1, 1, 1))
	var from_l := chest * shoulders
	for q: Dictionary in _poses:
		var at: Vector3 = here * (q["hr"] as Vector3)
		right.append([[at, at + back, hand, fore], [from.lerp(at + back, 0.35), at + back, -0.045, 0.0]])
		grips.append(at)
		var way := (here.basis * (q["way"] as Vector3)).normalized()
		var slips: float = q["slip"]
		iron.append([at + way * (FORK + slips - 0.10), at - way * (END - slips)])
		if float(q["gl"]) > 0.5:
			var on := at - way * minf(_gap_of(q), _slides) + back_l
			right[-1].append([on - back_l, on, hand, fore])
			right[-1].append([from_l.lerp(on, 0.35), on, -0.045, 0.0])
		var at_l: Vector3 = here * (q["hl"] as Vector3)
		left.append([[at_l, at_l + back_l, hand, fore], [from_l.lerp(at_l + back_l, 0.35), at_l + back_l, -0.045, 0.0]])
	var spans := clear.span(arms.x, arms.y)
	p["hr"] += here.basis.inverse() * clear.out("r", p["hr"], right, [[right[0][0][1], from, spans.x, spans.y]], iron if float(p["gr"]) > 0.5 else [], grips)
	if float(p["gr"]) > 0.5:
		p["way"] = clear.turn(p["way"])
	var free: float = 1.0 - p["gl"]
	if free > 0.0:
		p["hl"] += here.basis.inverse() * clear.out("l", p["hl"], left, [[left[0][0][1], from_l, spans.x, spans.y]]) * free
	else:
		clear.rest("l")


func _gap_of(p: Dictionary) -> float:
	return minf(p["gap"], END - float(p["slip"]) - (0.14 if p["gap"] == 0.76 else 0.05))   # a move that says where the other hand goes may use all of it


func _leg_lines() -> Array:
	var out: Array = []
	for s: String in ["_l", "_r"]:
		var knee: Vector3 = _parts["shin" + s].global_position
		out.append(["thigh", (_parts["thigh" + s] as Node3D).global_position, knee])
		out.append(["shin", knee, _parts["foot" + s].global_transform * Vector3(0, 0.1, 0)])
	return out


## The trunk and the thighs of a pose that is not drawn.
func _moment(q: Dictionary, weight: float) -> Clearance.Moment:
	var here := global_transform
	var hip := here * Transform3D(_turn(q["hipr"]), q["hip"])
	var breast := hip * Transform3D(_turn(q["chestr"]), Vector3(0, 0.09, 0))
	_chests.append(breast)
	return Clearance.moment([["chest", breast, Anatomy.MAN_CHEST], ["hips", hip, Anatomy.HIPS], ["head", breast * Transform3D(_turn(q["headr"]), neck), Anatomy.MAN_HEAD]], [], weight)


func _put(p: Dictionary, move: String, t: float, floor_y: float) -> void:
	if clear != null and clear.on:
		_keep_clear(p, move, t)
	p["cl"] = lerpf(p["cl"], maxf(p["cl"], 0.90), smoothstep(0.75, 1.0, float(p["gl"])))   # a hand that holds the pole is shut round it
	var out: float = p.get("slip", 0.0)
	long = FORK + out
	held = -_gap_of(p)
	if clear != null and clear.on:
		held = -_within(p)
	super(p, move, t, floor_y)
	for side: String in ["_l", "_r"]:
		var fist: Transform3D = _parts["fist" + side].global_transform
		_off_palm[side] = global_basis.inverse() * (fist.origin - fist * PALM)
	_parts["sword"].global_transform = sword.translated_local(Vector3(0, -out, 0))


## How far down the pole his left hand is: where the pose has it, or as near to that as his arm gets. The same for the next
## moments, and with it where both his wrists will be.
func _within(p: Dictionary) -> float:
	var here := global_transform
	var rise: Vector3 = here.basis * _off_palm["_l"]
	var most := arms.x + arms.y - 0.004
	var shifted: Vector3 = here.basis * (clear.moved.get("r", Vector3.ZERO) as Vector3)
	var each: Array = []
	for n: int in _poses.size():
		var q: Dictionary = _poses[n]
		var way: Vector3 = (here.basis * (q["way"] if n == 0 else clear.turn(q["way"])) as Vector3).normalized()
		var grip: Vector3 = here * (q["hr"] as Vector3) + (Vector3.ZERO if n == 0 else shifted)
		var from: Vector3 = (_chests[n] as Transform3D) * shoulders
		var along := -(from - rise - grip).dot(way)
		var aside := (from - rise - grip + way * along).length()
		var spare := sqrt(maxf(0.0, most * most - aside * aside))
		var high := maxf(0.18, minf(END - float(q["slip"]) - 0.05, along + spare))
		each.append([_gap_of(q), grip, way, rise, from, clampf(along - spare, 0.18, high), high])
	var gap := clear.along_pole(each) if float(p["gl"]) > 0.0 else _gap_of(p)
	_wrists.clear()
	for n: int in _poses.size():
		var one: Array = each[n]
		var on: Vector3 = (one[1] as Vector3) - (one[2] as Vector3) * clampf(minf(one[0], gap + 0.1 * n), one[5], one[6])
		_wrists.append([(here * (_poses[n]["hl"] as Vector3)).lerp(on, clampf(_poses[n]["gl"], 0.0, 1.0)) + rise, (one[1] as Vector3) + here.basis * (_off_palm["_r"] as Vector3)])
	_slides = gap
	if float(p["gr"]) > 0.5:
		for n: int in _poses.size():
			var one: Array = each[n]
			var slips: float = _poses[n]["slip"]
			clear.later[n].beside = [[one[1] + one[2] * (FORK + slips - 0.10), one[1] - one[2] * (END - slips), Anatomy.FAT["pole"][0], 0, false]]
	return gap


func _forge() -> void:
	super()
	_add_parts(["toes_l", "toes_r"])
	for one: Array in [["cut_down", REAP], ["cut_back", REAP_BACK], ["cut_fall", FELL], ["verdict", WHIRL], ["chain", THROWN], ["skewer", LIFTED], ["drive", TWISTED]]:
		moves[one[0]] = _flow(one[1])
	moves["die_out"] = _lined(HANGS)
	moves["die_in"] = moves["die_out"]
	_glow.visible = false
	_mat.set_shader_parameter("rust", 0.05)
	_mat.set_shader_parameter("cold", 0.22)
	_mat.set_shader_parameter("grain", 34.0)
	_mat.set_shader_parameter("grime", 1.0)
	_parts["sword"].visible = not empty
	_ball = Tether.new([0.036, 0.036, 0.036, 0.036, 0.036, 0.036, 0.036, 0.036, 0.036, 0.036], 0.15)


# --- cloth ---------------------------------------------------------------------------------------------

func _cloak() -> void:
	super()
	for d: Array in drapes:  # the Gleaner's rags; only his chain is kept
		(d[0] as Drape).queue_free()
	drapes.clear()
	for i: int in _links_at.size():
		_links_at[i].mesh = _link(i, _links_at.size() - 1)
	# under it all, short and nearly black
	var lining := Drape.new(16, 7, 0.74, 0.66, 1.35, SABLE * 0.85, 0.36, false, 0.10)
	_plainly(lining)
	_drape(lining, func() -> Array: return _hung(16, 1.35, TAU - 0.35, 0.07, 0.130, 0.105, 0.24), func() -> Array: return _leg_cores(0.098) + _arm_cores(hips.origin, 0.075, 0.16))
	# his right side: the long panel in front, longest at the side, round to the middle of the back
	_panel([0.40, 0.66, 0.90, 1.02, 0.94, 0.90, 1.00, 1.14, 1.27, 1.24, 1.10, 1.00, 0.98, 0.94, 1.02, 0.88], 0.16, -PI + 0.05, 0.10, WINE)
	# his left: cut away in front so the armoured leg comes out of it
	_panel([0.20, 0.30, 0.44, 0.62, 0.84, 1.06, 1.24, 1.27, 1.16, 1.04, 0.98, 1.04, 0.92, 1.00, 0.84], 0.22, PI - 0.08, 0.10, WINE * 0.96)
	# and what is left of an older one over the hips
	_panel([0.24, 0.33, 0.30, 0.36, 0.26, 0.30], 0.62, 2.05, 0.016, WINE * 1.08)
	for z: float in [1.0, -1.0]:  # the sash hangs down before and behind the left shoulder
		var sash := Drape.new(4, 8, [0.34, 0.37, 0.33, 0.36] if z > 0.0 else [0.40, 0.44, 0.38, 0.42], 0.085, 0.080, WINE, 0.12, false, 0.05)
		_plainly(sash)
		_drape(sash, func() -> Array:
			var out: Array = []
			for i: int in 4:
				out.append([chest * Vector3(0.058 + 0.026 * i, 0.452 - 0.008 * i, z * 0.158 + 0.012), (chest.basis * Vector3(-0.05, -1, z * 0.02)).normalized()])
			return out, func() -> Array: return [[chest * Vector3(0, -0.05, 0), chest * Vector3(0, 0.36, 0), 0.128]])


## The knees stand further out than the rest of the legs.
func _skirt_cores() -> Array:
	var out := _leg_cores(0.100)
	for s: String in ["_l", "_r"]:
		var knee: Transform3D = _parts["shin" + s].global_transform
		out.append([knee * Vector3(0, 0.10, 0.01), knee * Vector3(0, -0.10, 0.01), 0.148])
	var end := sword.basis.y.normalized()
	return out + _arm_cores(hips.origin, 0.085, 0.16) + [[sword.origin - end * 0.4, sword.origin + end * 0.9, 0.05, hips.origin]]


## Broad pixels at the hem and no cold light on it, like the sheet.
static func _plainly(sheet: Drape) -> void:
	sheet.look("weft", 34.0)
	sheet.look("cold", 0.25)


func _panel(lengths: Array, a0: float, a1: float, out: float, dye: Color) -> void:
	var n := lengths.size()
	var turn := absf(a1 - a0)
	var far: float = lengths.max()
	var sheet := Drape.new(n, 10, far, turn * 0.145, turn * (0.145 + 0.40 * far), dye, 0.75, false, 0.22)
	var cut := PackedFloat32Array()
	for l: float in lengths:
		cut.append(l / far)
	cut.resize(24)
	sheet.look("cut", cut)
	sheet.look("cuts", n)
	_plainly(sheet)
	sheet.look("holes", 0.0)
	var lift := 0.02 if out < 0.05 else 0.0
	_drape(sheet, func() -> Array: return _hung(n, a0, a1, 0.075, 0.140 + lift, 0.114 + lift, 0.42), func() -> Array: return _skirt_cores())


## Pins round the belt. The cloth stands out to the sides more than it does in front.
func _hung(n: int, a0: float, a1: float, y: float, wide: float, deep: float, flare: float) -> Array:
	var out: Array = []
	for i: int in n:
		var a := lerpf(a0, a1, float(i) / (n - 1))
		var o := Vector3(sin(a), 0, cos(a))
		var lean := Vector3(o.x * flare, 0, o.z * flare * (0.45 if o.z > 0.0 else 0.85))
		out.append([hips * Vector3(o.x * wide, y, o.z * deep), (hips.basis * lean + Vector3.DOWN).normalized()])
	return out


## The chain leaves the buckle on his left and lies across to the right of the split.
func _swing_ball(floor_y: float) -> void:
	_ball.tick(hips * Vector3(0.062, 0.085, 0.142), _leg_cores(0.175), floor_y, [], 0.0, 0.06)
	for i: int in range(1, _ball.at.size()):
		_ball.at[i] -= hips.basis.x * 0.0016
	_link_up()


## One link of the chain, or the weight at its end.
static func _link(i: int, last: int) -> Mesh:
	var m := LowPoly.new()
	m.lift = 0.9
	m.paint = GILT
	if i < last:
		m.box(Vector3(0.007 if i % 2 else -0.007, 0, 0), Vector3(0.024, 0.040, 0.010) if i % 2 else Vector3(0.010, 0.046, 0.024), Vector3(0, 0, 0.35 if i % 2 else -0.35))
		return m.mesh()
	m.cone(Vector3(0, 0.050, 0), 0.024, 0.017, 0.040, 8)
	var rings: Array = []
	for j: int in 7:
		var a := PI * (0.06 + 0.88 * j / 6.0)
		rings.append([0.060 * cos(a), 0.060 * sin(a), 0.060 * sin(a)])
	Forge.loft(m, rings, 10)
	return m.mesh()


## Walking he leans on it like a staff: its end comes down with the left foot, stays where it is while he goes past it, and is
## lifted on. Running he lets it run out behind him, and its points drag along the stones.
func _arms_on(p: Dictionary, k: float, run: float, a: float) -> void:
	var upright: Array = [p["hr"], p["way"], p["flat"], p["er"]]
	super(p, k, run, a)
	var hip: float = (p["hip"] as Vector3).y
	_borne = move_toward(_borne, smoothstep(0.05, 0.45, run), 1.0 / 13.0)
	var fast := smoothstep(0.0, 1.0, _borne) * k
	var ph := fposmod(gait.phase + 0.02, 1.0)
	var far := 0.27 * (gait.length.x + gait.length.y * 1.8)   # half of what he covers while it stands
	var up := smoothstep(0.54, 1.0, ph)
	var foot := lerpf(far, -far, ph / 0.54) if ph < 0.54 else lerpf(-far, far, up)
	var lifted := 0.10 * sin(PI * up)
	var hand := Vector3(-0.44, 0, 0.21 + 0.30 * foot)
	var lean := hand.z - (foot + 0.20)
	hand.y = 0.07 + lifted + sqrt(END * END - lean * lean) - 0.02
	var staff := (hand - Vector3(-0.47, 0.05 + lifted, foot + 0.20)).normalized()
	var trunk := Transform3D(_turn(p["hipr"]), p["hip"]) * Transform3D(_turn(p["chestr"]), Vector3(0, 0.09, 0))
	var swing := cos(a - 0.45)
	# where the hand is, which way the points go, how the blade lies, where the elbow goes, how far the pole has run out
	var holds: Dictionary = {
		"staff": [hand, staff, upright[2], upright[3], 0.0],
		"level": [Vector3(-0.37 - 0.02 * swing, hip - 0.02 + 0.03 * absf(swing), 0.04 + 0.13 * swing), Vector3(0.05, 0.13 + 0.05 * swing, 1.0), Vector3(0, 1, 0), Vector3(-0.5, -0.2, -1.0), 0.02],
		"shoulder": [trunk * Vector3(-0.245, 0.135, 0.275), trunk.basis * Vector3(-0.10, 0.80, -0.68), Vector3(1, 0, 0.2), Vector3(-0.8, -0.8, -0.1), 0.42],
		"low": [Vector3(-0.37, hip - 0.14 + 0.012 * cos(2.0 * a), 0.02 + 0.05 * swing), Vector3(0.10, -0.20 + 0.03 * swing, 1.0), Vector3(0.3, 1, 0), Vector3(-0.6, -0.1, -1.0), 0.10],
		"drag": [Vector3(-0.42, hip - 0.09 + 0.015 * cos(2.0 * a), -0.15 - 0.045 * swing), Vector3(-0.30 - 0.03 * cos(a), -0.46, -0.89), Vector3(0.3, 0.9, -0.5), Vector3(-0.7, -0.2, -0.9), 0.86]}
	var by := _turn(Vector3(0, turning.chest, 0))
	for way: String in holds:
		if way != "shoulder":      # that one is laid on the chest already
			for i: int in 3:
				holds[way][i] = by * (holds[way][i] as Vector3)
	var slow: Array = holds[stride.own["carry"][0]]
	var quick: Array = holds[stride.own["carry"][1]]
	p["hr"] = (upright[0] as Vector3).lerp(slow[0], k).lerp(quick[0], fast)
	p["hr"] += Vector3.UP * heft * (1.0 - (1.0 - fast) * float(stride.own["carry"][0] == "staff"))
	var carried := (upright[1] as Vector3).normalized().lerp((slow[1] as Vector3).normalized(), k).normalized()
	var beside := by * Vector3(-0.30, 0.95, -0.15).normalized()   # from before him to behind him it goes over his shoulder, upright: its lower end would sweep through his thighs if it went round his side
	p["way"] = carried.slerp(beside, minf(1.0, fast * 2.0)) if fast < 0.5 else beside.slerp((quick[1] as Vector3).normalized(), fast * 2.0 - 1.0)
	var over := 4.0 * fast * (1.0 - fast)
	p["hr"] += by * Vector3(-0.12, 0.06, 0) * over
	p["flat"] = (upright[2] as Vector3).lerp(slow[2], k).lerp(quick[2], fast)
	p["er"] = (upright[3] as Vector3).lerp(slow[3], k).lerp(quick[3], fast)
	p["slip"] = lerpf(lerpf(p.get("slip", 0.0), slow[4], k), quick[4], fast)
	p["gl"] = lerpf(p["gl"], 0.0, maxf(fast, smoothstep(0.4, 1.0, k)))   # only one hand on it when he goes anywhere


# --- shapes --------------------------------------------------------------------------------------------

static func _girth(y: float) -> Vector2:
	for i: int in TRUNK.size() - 1:
		if y <= TRUNK[i + 1][0]:
			var k := clampf(inverse_lerp(TRUNK[i][0], TRUNK[i + 1][0], y), 0.0, 1.0)
			return Vector2(lerpf(TRUNK[i][1], TRUNK[i + 1][1], k), lerpf(TRUNK[i][2], TRUNK[i + 1][2], k))
	return Vector2(TRUNK[-1][1], TRUNK[-1][2])


## A strap all the way round the trunk, high on one side and low on the other.
static func _sling(m: LowPoly, mid: float, rise: float, tall: float, out: float, dye: Color, sides: int = 18) -> void:
	for j: int in sides:
		var at: Array = []
		for a: float in [TAU * j / sides, TAU * (j + 1) / sides]:
			for up: float in [0.5, -0.5]:
				var y := mid + rise * sin(a) + tall * up
				var r := _girth(y) + Vector2.ONE * out
				at.append([Vector3(sin(a) * r.x, y, cos(a) * r.y), Vector3(sin(a) * (r.x - out), y, cos(a) * (r.y - out))])
		m.paint = dye * (0.94 + 0.12 * absf(sin(j * 2.7)))
		m.quad(at[0][0], at[2][0], at[3][0], at[1][0])
		m.paint = dye * 0.62
		m.quad(at[0][1], at[2][1], at[2][0], at[0][0])
		m.quad(at[1][0], at[3][0], at[3][1], at[1][1])


## Cloth laid round the neck in folds that sag before and behind.
static func _folds(m: LowPoly, dye: Color) -> void:
	var sides := 20
	var rows: Array = []      # height at the shoulders, how far it sags in front and behind, half width, half depth
	for i: int in 5:
		var k := i / 4.0
		var y := lerpf(0.600, 0.440, k)
		var sag := lerpf(0.0, 0.150, pow(k, 1.2))
		var wide := lerpf(0.080, 0.205, pow(k, 0.9))
		var deep := lerpf(0.088, 0.146, pow(k, 0.7))
		rows.append([y + 0.016, sag, wide * 0.97, deep * 0.97])
		rows.append([y - 0.012, sag, wide * 1.04, deep * 1.05])
		rows.append([y - 0.032, sag, wide * 1.01, deep * 1.01])
	var spot := func(row: Array, j: int) -> Vector3:
		var a := TAU * j / sides
		var c := cos(a)
		var droop: float = row[1] * pow(absf(c), 1.25) * (0.80 if c > 0.0 else 1.25)
		return Vector3(sin(a) * row[2] * (1.0 - 0.10 * absf(c)), row[0] - droop + 0.007 * sin(j * 2.1 + row[2] * 40.0), c * row[3] + 0.012)
	for i: int in rows.size() - 1:
		m.paint = dye * [1.10, 0.90, 0.72][i % 3]
		m.paint.a = 1.0
		for j: int in sides:
			m.quad(spot.call(rows[i], j), spot.call(rows[i], j + 1), spot.call(rows[i + 1], j + 1), spot.call(rows[i + 1], j))


## Three sides of iron to one point, every edge of it worn down.
static func _guard_plate(m: LowPoly, iron: Color, edge: Color) -> void:
	var top := Vector3(0.262, 0.640, -0.020)
	var low: Array = [Vector3(0.118, 0.372, 0.160), Vector3(0.392, 0.262, 0.070), Vector3(0.400, 0.252, -0.105), Vector3(0.128, 0.362, -0.172)]
	for i: int in 4:
		var a: Vector3 = low[i]
		var b: Vector3 = low[(i + 1) % 4]
		m.paint = iron * [1.0, 1.10, 0.94, 0.72][i]
		m.paint.a = 1.0
		var c := (a + b) * 0.5
		var mid := top.lerp(c, 0.56) + (c - Vector3(0.24, 0.32, -0.01)).normalized() * 0.014
		m.tri(top, a, mid)
		m.tri(top, mid, b)
		m.tri(a, b, mid)
		m.paint = iron * 0.45
		m.paint.a = 1.0
		m.tri(a, Vector3(0.25, 0.40, -0.01), b)
		m.paint = edge
		HeroRig._bone(m, a, b, 0.0085, 0.0085, 4)
		HeroRig._bone(m, top, a, 0.004, 0.0075, 4)


## The brim runs from a point over the face up to two corners behind; iron to the chin under it.
static func _helm(m: LowPoly, iron: Color, edge: Color) -> void:
	var top := Vector3(0, 0.302, 0.014)
	var peak := Vector3(0, 0.118, 0.142)
	var chin := Vector3(0, -0.026, 0.104)
	var nape := Vector3(0, 0.195, -0.150)
	m.paint = VOID
	Forge.loft(m, [[-0.10, 0.052, 0.058], [0.04, 0.062, 0.068], [0.17, 0.088, 0.084, 0, -0.03]], 8)
	for x: float in [-1.0, 1.0]:
		var ear := Vector3(x * 0.138, 0.226, -0.118)
		var jaw := Vector3(x * 0.064, 0.000, 0.020)
		var back := Vector3(x * 0.050, 0.000, -0.080)
		var half := (peak + ear) * 0.5 + Vector3(x * 0.012, -0.004, 0.012)
		m.paint = iron * (1.05 if x < 0.0 else 0.92)
		m.tri(top, peak, half)
		m.paint = iron * (0.96 if x < 0.0 else 0.86)
		m.tri(top, half, ear)
		m.paint = iron * 0.80
		m.tri(top, ear, nape)
		m.paint = iron * 0.70
		m.tri(peak, chin, jaw)
		m.paint = iron * 0.60
		m.tri(peak, jaw, half)
		m.tri(half, jaw, ear)
		m.paint = iron * 0.52
		m.tri(ear, jaw, back)
		m.tri(ear, back, nape)
		m.tri(nape, back, Vector3(0, 0.0, -0.092))
		m.paint = edge
		_bone(m, peak, half, 0.0095, 0.0088, 4)
		_bone(m, half, ear, 0.0088, 0.0065, 4)
		m.paint = edge * 0.80
		_bone(m, ear, nape, 0.0060, 0.0060, 4)
	m.paint = edge * 0.9
	_bone(m, peak, chin, 0.0075, 0.0035, 4)
	m.paint = iron * 1.25
	_bone(m, top, peak, 0.0035, 0.0045, 4)


## A cuff that flares downwards: one lame of an arm or a leg.
static func _cuff(m: LowPoly, y0: float, y1: float, r0: Vector2, r1: Vector2, dye: Color, edge: Color, keel: float = 0.0, z: float = 0.0, sides: int = 8) -> void:
	Forge.plate(m, [[y0, r0.x, r0.y, 0, z, keel * 0.5], [y1, r1.x, r1.y, 0, z, keel]], -PI, PI, sides, dye, edge, 0.007, 0.014)


func _shape(id: String, m: LowPoly) -> void:
	var left := id.ends_with("_l")
	var iron: Color = tone["iron"]
	var dark: Color = tone["dark"]
	var edge: Color = tone["worn"]
	var skin: Color = tone["skin"]
	var part := id.trim_suffix("_l").trim_suffix("_r")
	m.lift = {"hips": 1.1, "chest": 1.3, "head": 1.8, "thigh": 0.8, "shin": 0.6, "foot": 0.35, "toes": 0.35}.get(part, 1.3)
	match part:
		"hips":
			m.paint = SABLE
			Forge.loft(m, [[-0.16, 0.125, 0.105], [-0.02, 0.140, 0.112], [0.12, 0.122, 0.098], [0.20, 0.112, 0.090]], 10)
			Forge.band(m, 0.150, 0.124, 0.100, 0.040, UMBER * 0.72, Vector3(0, 0, 0.02), 12)
			Forge.band(m, 0.092, 0.146, 0.120, 0.052, UMBER * 1.22, Vector3(0.02, 0, -0.17), 14)
			m.paint = GILT
			m.at = Transform3D(Basis.from_euler(Vector3(0, 0.30, -0.17)), Vector3(0.058, 0.082, 0.124))
			for b: Array in [[Vector3(0, 0.026, 0), Vector3(0.050, 0.010, 0.014)], [Vector3(0, -0.026, 0), Vector3(0.050, 0.010, 0.014)], [Vector3(-0.022, 0, 0), Vector3(0.010, 0.056, 0.014)], [Vector3(0.022, 0, 0), Vector3(0.010, 0.056, 0.014)]]:
				m.box(b[0], b[1])
			m.at = Transform3D.IDENTITY
			for one: Array in [[-0.50, 1.0], [-1.02, 0.94], [-1.95, 0.98], [-2.45, 0.90]]:  # two pouches before the hip and two behind it
				var a: float = one[0]
				var shade: float = one[1]
				m.at = Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 0.196, -0.030, cos(a) * 0.172))
				m.paint = UMBER * 1.0 * shade
				m.box(Vector3(0, -0.030, 0), Vector3(0.090, 0.130, 0.066), Vector3.ZERO, 0.008)
				m.paint = UMBER * 1.18 * shade
				m.box(Vector3(0, 0.026, 0.004), Vector3(0.096, 0.056, 0.074), Vector3.ZERO, 0.006)
				m.paint = UMBER * 0.85
				m.box(Vector3(0, -0.018, 0.038), Vector3(0.018, 0.075, 0.008))
			for a: float in [-0.76, -2.20]:  # the loops they hang from
				m.at = Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 0.168, 0.080, cos(a) * 0.142))
				m.paint = UMBER * 1.2
				m.box(Vector3(0, 0, 0), Vector3(0.026, 0.150, 0.014), Vector3(0.10, 0, 0.06))
			m.at = Transform3D.IDENTITY
		"chest":
			m.paint = skin
			Forge.loft(m, TRUNK, 12)
			for i: int in 3:  # the coat is wrapped under the ribs
				var g := _girth(0.02 + 0.055 * i)
				Forge.band(m, 0.02 + 0.055 * i, g.x + 0.004, g.y + 0.004, 0.050, SABLE * (0.80 + 0.10 * (i % 2)), Vector3(0.03, 0, 0.07 * (1 - i)), 12)
			for x: float in [-1.0, 1.0]:  # and stops in a point at each shoulder
				m.paint = SABLE * 0.95
				_bone(m, Vector3(x * 0.10, 0.440, 0), Vector3(x * 0.222, 0.425, 0), 0.078, 0.050, 6)
			_sling(m, 0.275, 0.150, 0.080, 0.018, TAN)
			_folds(m, SABLE)
			m.paint = WINE * 0.84  # the sash where it goes over the shoulder
			for i: int in 5:
				var a0 := PI * i / 5.0
				var a1 := PI * (i + 1) / 5.0
				var p0 := Vector3(0, 0.455 + 0.062 * sin(a0), 0.012 + 0.158 * cos(a0))
				var p1 := Vector3(0, 0.455 + 0.062 * sin(a1), 0.012 + 0.158 * cos(a1))
				m.quad(p0 + Vector3(0.054, 0.012, 0), p0 + Vector3(0.140, -0.012, 0), p1 + Vector3(0.140, -0.012, 0), p1 + Vector3(0.054, 0.012, 0))
			_guard_plate(m, iron * 1.05, GILT * 0.92)
		"head":
			_helm(m, dark * 1.35, GILT)
		"thigh":
			m.paint = skin
			Forge.loft(m, [[0.05, 0.080, 0.084], [-0.20, 0.080, 0.084], [-legs.x, 0.052, 0.058]], 8)
			m.paint = dark * 0.8
			Forge.loft(m, [[-0.44, 0.070, 0.080, 0, 0.008], [-0.545, 0.076, 0.088, 0, 0.012]], 9)   # so the plates are not hollow from below
			Forge.plate(m, [[-0.10, 0.082, 0.088, 0, 0, 0.012], [-0.24, 0.084, 0.092, 0, 0, 0.016], [-0.40, 0.076, 0.084, 0, 0, 0.014]], -PI, PI, 9, iron * 0.90, edge * 0.85, 0.006)
			Forge.plate(m, [[-0.370, 0.080, 0.088, 0, 0.004, 0.016], [-0.480, 0.094, 0.108, 0, 0.012, 0.034]], -PI, PI, 9, iron, edge, 0.009)
			Forge.plate(m, [[-0.470, 0.076, 0.086, 0, 0.008, 0.016], [-0.560, 0.082, 0.094, 0, 0.012, 0.020]], -PI, PI, 9, iron * 0.86, edge, 0.0)
		"shin":
			Forge.plate(m, [[0.060, 0.076, 0.088, 0, 0.010, 0.018], [-0.020, 0.084, 0.098, 0, 0.012, 0.024], [-0.095, 0.098, 0.112, 0, 0.012, 0.040]], -PI, PI, 9, iron * 1.04, edge, 0.009)
			m.paint = dark * 1.25
			m.stone(Vector3(0, 0.004, 0.012), Vector3(0.080, 0.086, 0.094), 0.0)   # the knee between the two plates
			m.paint = dark
			Forge.loft(m, [[-0.02, 0.072, 0.080, 0, 0, 0.012], [-0.14, 0.070, 0.080, 0, -0.006, 0.016], [-0.30, 0.056, 0.064, 0, -0.004, 0.014], [-legs.y + 0.05, 0.045, 0.050, 0, 0, 0.010], [-legs.y, 0.045, 0.050]], 10)
			m.paint = iron * 0.92  # a ridge down the front of it
			_bone(m, Vector3(0, -0.09, 0.090), Vector3(0, -legs.y + 0.05, 0.056), 0.009, 0.006, 4)
			Forge.plate(m, [[-legs.y + 0.075, 0.052, 0.058, 0, 0, 0.010], [-legs.y + 0.005, 0.078, 0.088, 0, 0.008, 0.026]], -PI, PI, 9, iron, edge, 0.009)
		"foot", "toes":  # three plates to a point, the last of them on a joint
			var rows: Array = [[-0.078, 0.046, 0.100], [0.0, 0.056, 0.125], [0.070, 0.058, 0.088], [0.135, 0.050, 0.060], [0.200, 0.030, 0.038], [0.262, 0.004, 0.016]]
			if part == "toes":
				m.at = Transform3D(Basis.IDENTITY, -TOE)
			for i: int in range(3 if part == "toes" else 0, rows.size() - 1 if part == "toes" else 3):
				var a: Array = rows[i]
				var b: Array = rows[i + 1]
				for x: float in [-1.0, 1.0]:
					m.paint = iron * (1.02 if i % 2 else 0.88)
					m.quad(Vector3(0, a[2], a[0]), Vector3(x * a[1] * 0.72, a[2] * 0.72, a[0]), Vector3(x * b[1] * 0.72, b[2] * 0.72, b[0]), Vector3(0, b[2], b[0]))
					m.paint = dark * 1.15
					m.quad(Vector3(x * a[1] * 0.72, a[2] * 0.72, a[0]), Vector3(x * a[1], 0.004, a[0]), Vector3(x * b[1], 0.004, b[0]), Vector3(x * b[1] * 0.72, b[2] * 0.72, b[0]))
			if part == "toes":
				return
			m.paint = dark
			m.box(Vector3(0, 0.050, -0.078), Vector3(0.078, 0.092, 0.010))
			m.box(Vector3(0, 0.006, 0.030), Vector3(0.100, 0.012, 0.215))
		"upper":
			if left:
				m.paint = skin
				Forge.loft(m, [[0.05, 0.050, 0.056], [-0.08, 0.062, 0.066], [-arms.x, 0.044, 0.048]], 8)
				_cuff(m, -0.02, -0.160, Vector2(0.066, 0.070), Vector2(0.072, 0.076), dark, edge)
				_cuff(m, -0.145, -0.275, Vector2(0.060, 0.064), Vector2(0.076, 0.082), iron, edge)
				_cuff(m, -0.262, -0.335, Vector2(0.054, 0.058), Vector2(0.060, 0.064), dark, edge)
			else:  # bandaged from the shoulder down
				var rough := [[0.075, 0.020], [0.055, 0.058], [0.0, 0.074], [-0.070, 0.070], [-0.120, 0.056], [-0.128, 0.066], [-0.185, 0.066], [-0.195, 0.054], [-0.205, 0.062], [-0.262, 0.060], [-0.272, 0.049], [-0.282, 0.057], [-0.340, 0.054], [-0.350, 0.046], [-arms.x - 0.01, 0.050]]
				_wrapped(m, rough)
		"fore":
			if left:
				m.paint = skin
				Forge.loft(m, [[0.02, 0.044, 0.047], [-arms.y, 0.034, 0.036]], 7)
				m.stone(Vector3(0, 0.0, 0), Vector3(0.056, 0.060, 0.060), 0.0)
				Forge.plate(m, [[0.075, 0.056, 0.060, 0, -0.004], [0.010, 0.078, 0.084, 0, -0.006, 0.010], [-0.062, 0.088, 0.096, 0, -0.004, 0.020]], -PI, PI, 8, iron * 1.05, edge, 0.009)
				for i: int in 5:
					var r := 0.060 - 0.0045 * i
					_cuff(m, -0.050 - 0.054 * i, -0.112 - 0.054 * i, Vector2(r * 0.96, r), Vector2(r * 1.03, r * 1.07), dark * (1.06 if i % 2 else 1.18), edge)
				_cuff(m, -0.305, -0.372, Vector2(0.040, 0.043), Vector2(0.058, 0.062), iron, edge)
			else:
				_wrapped(m, [[0.050, 0.040], [0.030, 0.052], [-0.020, 0.052], [-0.040, 0.046]])
				for i: int in 5:
					var r := 0.057 - 0.0045 * i
					_cuff(m, -0.012 - 0.060 * i, -0.078 - 0.060 * i, Vector2(r * 1.03, r * 1.07), Vector2(r * 0.93, r * 0.97), UMBER * (0.92 if i % 2 else 1.04), UMBER * 1.45, 0.0, 0.0, 9)
				_cuff(m, -0.310, -0.368, Vector2(0.038, 0.041), Vector2(0.050, 0.054), UMBER * 1.2, UMBER * 1.5)
		"fist":
			m.paint = tone["glove"]
			m.stone(Vector3(0, -0.045, -0.002), Vector3(0.050, 0.066, 0.031), 0.08, 2)
			m.at = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)   # the back of the hand is plated
			Forge.plate(m, [[0.012, 0.050, 0.042, 0, 0, 0.004], [-0.055, 0.058, 0.040, 0, 0, 0.008], [-0.092, 0.054, 0.034, 0, 0, 0.004]], -1.25, 1.25, 6, dark * 1.12 if left else dark * 0.95, edge * 0.9, 0.006, 0.010)
			m.at = Transform3D.IDENTITY
		"sword":
			_fork(m)


## Linen wound round an arm: rough rings, some of them slack.
static func _wrapped(m: LowPoly, rings: Array) -> void:
	for i: int in rings.size() - 1:
		var out: Array = []
		for one: Array in [rings[i], rings[i + 1]]:
			out.append([one[0], one[1] * 0.96, one[1] * 1.03])
		m.paint = GAUZE * (0.86 + 0.20 * absf(sin(i * 2.3)))
		m.paint.a = 1.0
		Forge.loft(m, out, 8, 0.35 * sin(i * 1.7))


## Its head is one piece: a long blade with a hook under it, and a straight tine on the other side.
static func _fork(m: LowPoly) -> void:
	m.paint = UMBER * 1.22
	m.cone(Vector3(0, -0.17, 0), 0.0205, 0.0215, 1.42, 8)
	for y: float in [-0.02, 0.24, 0.50, 0.76, 1.02]:
		m.paint = TAN * 1.05
		m.cone(Vector3(0, y, 0), 0.0265, 0.0265, 0.026, 8)
	m.paint = GILT
	m.cone(Vector3(0, 1.22, 0), 0.027, 0.030, 0.055, 8)
	m.cone(Vector3(0, -0.185, 0), 0.031, 0.031, 0.030, 8)
	m.cone(Vector3(0, -0.225, 0), 0.026, 0.030, 0.045, 8)
	# as drawn, in hundredths from the collar up; y runs down the pole
	var outline := [[2.4, 0], [2.7, 21], [4.6, 36], [7.4, 61], [2.6, 48], [-0.6, 34], [-3.6, 27.5], [-8.6, 26.5], [-13.2, 30], [-15.4, 38], [-14.2, 50], [-12.2, 61], [-18.5, 51], [-24.0, 38], [-26.0, 24], [-24.5, 12], [-19.4, 1], [-18.0, 9], [-14.0, 15.5], [-7.5, 18.5], [-2.6, 17.5], [-2.4, 0]]
	var pts := PackedVector2Array()
	for p: Array in outline:
		pts.append(Vector2(p[0] * 0.86, -21.0 - float(p[1]) * 0.90) * 0.01)
	m.paint = BLADE * 0.80
	m.slab(pts, 0.022)
	var bright := PackedVector2Array()     # ground along the outer edge
	for p: Array in [[-19.4, 1], [-24.5, 12], [-26.0, 24], [-24.0, 38], [-18.5, 51], [-12.2, 61], [-16.4, 50], [-20.6, 38], [-22.2, 24], [-21.4, 13]]:
		bright.append(Vector2(p[0] * 0.86, -21.0 - float(p[1]) * 0.90) * 0.01)
	m.paint = BLADE * 1.12
	m.slab(bright, 0.028)
	m.slab(PackedVector2Array([Vector2(0.004, -0.40), Vector2(0.040, -0.53), Vector2(0.064, -0.758), Vector2(0.029, -0.61)]), 0.028)


func _blow_of(move: String) -> float:
	return (STROKES[move] as Vector2).x if STROKES.has(move) else 0.0
