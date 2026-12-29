class_name HeroPierced
extends HeroOath
## The man: run through by his own sword, which is all that keeps the beast in. To fight he has to pull it out of himself.
## The pull is one long line, not a row of poses: every part of him has its own keys, set a little apart from the others, so
## nothing starts or stops together. The sword only ever moves along its own length until its point is out.

const AXIS: Vector3 = Vector3(-0.2103, 0.5307, -0.8211)   # the line the sword lies on in him, towards the hilt
const HEART: Vector3 = Vector3(0, 0.42, 0)
const BACK: float = 0.24                                  # from the heart to where the blade leaves his back
const LONG: float = 1.50                                  # grip to point
const PALM: Vector3 = Vector3(0, -0.055, 0.045)           # where in a hand the grip lies
const HELD: float = 1.02                                  # where on the blade his left hand takes hold

## channel -> [tick, value, true when it is a collision]. s: how far the grip is from his heart. gr, gl, gw: right hand on the
## grip, left hand on the blade, left hand over the wound. free: the arm decides where the sword is, not the wound.
## cr, cl: how far the fingers are closed. er, el: where the elbows point. up: the shoulder following the arm.
const PULL: Dictionary = {
	"s": [[0, 0.42], [60, 0.42], [71, 0.465], [80, 0.475], [100, 0.66], [110, 0.70], [119, 0.715], [128, 1.16, true]],
	"free": [[0, 0.0], [123, 0.0], [131, 1.0]],
	"gr": [[0, 0.0], [17, 0.0], [40, 1.0]],
	"gl": [[0, 0.0], [16, 0.0], [36, 1.0], [101, 1.0], [114, 0.0]],
	"gw": [[0, 0.0], [143, 0.0], [160, 1.0], [178, 1.0], [198, 0.0]],
	"cr": [[0, 0.22], [20, -0.05], [32, 0.05], [43, 1.0]],
	"cl": [[0, 0.22], [20, -0.05], [28, 0.05], [40, 0.62], [100, 0.62], [112, 0.0], [128, 0.05], [150, 0.15], [164, 0.55], [178, 0.55], [200, 0.25]],
	"heat": [[0, 1.7], [34, 1.7], [64, 2.6], [100, 3.4], [118, 2.6], [128, 8.0, true], [148, 5.0], [166, 2.2], [200, 1.9]],
	"up": [[0, 0.0], [12, 0.0], [32, 0.5], [70, 0.4], [128, 1.0], [146, 0.0]],
	"hr": [[0, Vector3(-0.42, 0.74, 0.16)], [14, Vector3(-0.88, 1.36, 0.22)], [27, Vector3(-0.66, 2.10, 0.04)], [40, Vector3(-0.38, 2.00, -0.26)], [123, Vector3(-0.35, 2.10, -0.42)],
		[132, Vector3(-0.42, 2.22, 0.02)], [139, Vector3(-0.38, 1.92, 0.60)], [146, Vector3(-0.32, 1.06, 0.86)], [153, Vector3(-0.35, 0.80, 0.74)], [160, Vector3(-0.44, 0.84, 0.58)], [174, Vector3(-0.68, 0.98, 0.18)], [200, Vector3(-0.52, 1.22, 0.10)]],
	"hl": [[0, Vector3(0.44, 0.76, 0.14)], [16, Vector3(0.50, 1.02, 0.46)], [34, Vector3(0.30, 1.05, 0.62)], [100, Vector3(0.34, 1.12, 0.60)], [114, Vector3(0.58, 1.20, 0.42)], [131, Vector3(0.74, 1.22, -0.10)],
		[147, Vector3(0.58, 0.98, 0.16)], [166, Vector3(0.40, 1.16, 0.36)], [202, Vector3(0.44, 1.30, 0.46)]],
	"way": [[0, Vector3(0.2, -0.6, 0.75)], [122, Vector3(0.10, -0.80, 0.55)], [130, Vector3(-0.22, -0.72, -0.62)], [134, Vector3(-0.26, 0.12, -0.98)], [138, Vector3(-0.16, 0.92, -0.34)], [142, Vector3(-0.04, 0.72, 0.70)],
		[147, Vector3(0.03, -0.46, 0.88), true], [160, Vector3(-0.30, -0.48, 0.82)], [177, Vector3(-0.90, -0.12, 0.30)], [203, Vector3(-0.66, 0.56, -0.40)]],
	"flat": [[0, Vector3(1, 0, 0)], [150, Vector3(1, 0, 0)], [200, Vector3(0.3, 0.2, 1)]],
	"hip": [[0, Vector3(0.02, 1.13, 0.04)], [30, Vector3(0.02, 1.11, 0.02)], [62, Vector3(0, 1.03, -0.03)], [98, Vector3(0.01, 1.11, 0.02)], [118, Vector3(0, 0.99, -0.07)], [131, Vector3(-0.01, 1.07, 0.12)],
		[148, Vector3(0, 0.84, 0.22)], [168, Vector3(0, 0.91, 0.07)], [198, Vector3(0, 1.0, 0)]],
	"hipr": [[0, Vector3(-4, 6, -3)], [28, Vector3(0, 2, -2)], [60, Vector3(9, 9, 0)], [96, Vector3(-2, 4, 1)], [117, Vector3(5, 14, 0)], [132, Vector3(8, -4, 0)], [149, Vector3(24, 8, 0)], [172, Vector3(8, -26, 0)], [201, Vector3(4, -34, 0)]],
	"chestr": [[0, Vector3(-14, 4, 5)], [26, Vector3(-8, -10, -5)], [58, Vector3(22, 6, 5)], [95, Vector3(-7, -2, 4)], [116, Vector3(8, 12, 5)], [130, Vector3(16, -14, 0)], [148, Vector3(36, 14, 6)], [170, Vector3(12, -4, -2)], [203, Vector3(6, -10, -4)]],
	"headr": [[0, Vector3(28, 0, -9)], [20, Vector3(12, -26, -8)], [56, Vector3(32, 0, -4)], [93, Vector3(-20, 6, 10)], [114, Vector3(16, 4, 0)], [130, Vector3(-28, 4, 0)], [148, Vector3(-6, 0, 0)], [170, Vector3(14, 20, 0)], [204, Vector3(4, 42, 0)]],
	"fl": [[0, Vector3(0.17, 0, 0.16)], [126, Vector3(0.17, 0, 0.16)], [136, Vector3(0.21, 0.13, 0.34)], [146, Vector3(0.24, 0, 0.44), true], [205, Vector3(0.24, 0, 0.44)]],
	"fr": [[0, Vector3(-0.17, 0, -0.12)], [154, Vector3(-0.17, 0, -0.12)], [165, Vector3(-0.25, 0.10, -0.28)], [176, Vector3(-0.30, 0, -0.40)]],
	"er": [[0, Vector3(-0.9, -0.7, -0.35)], [18, Vector3(-1, 0.1, -0.2)], [40, Vector3(-0.75, 0.8, 0.3)], [126, Vector3(-0.8, 0.6, 0.4)], [142, Vector3(-0.95, 0.1, 0.1)], [158, Vector3(-0.9, -0.6, -0.35)], [204, Vector3(-0.9, -0.7, -0.35)]],
	"el": [[0, Vector3(0.9, -0.7, -0.35)], [32, Vector3(1, -0.35, -0.3)], [104, Vector3(1, -0.2, -0.3)], [204, Vector3(0.9, -0.7, -0.35)]]}
const OUT: float = 146.0        # the long pull, when the point strikes the stones

## The moves with the sword in his hand. Keys as whole poses; `_flow` then sets the parts a little apart in time: hips lead,
## the point of the sword comes last. pom: how much the left hand is on the pommel.
const CUT_DOWN: Array = [
	{"t": 4, "hip": Vector3(-0.03, 0.99, -0.07), "hipr": Vector3(2, -42, 0), "chestr": Vector3(-8, -28, -8), "headr": Vector3(8, 60, 0), "hr": Vector3(-0.60, 1.66, -0.20), "hl": Vector3(0.36, 1.26, 0.52), "way": Vector3(-0.30, 0.66, -0.68)},
	{"t": 6.3, "hr": Vector3(-0.48, 1.62, 0.44), "way": Vector3(-0.50, 0.70, 0.30)},
	{"t": 8, "hip": Vector3(0, 0.91, 0.19), "hipr": Vector3(12, 8, 0), "chestr": Vector3(16, 12, 4), "headr": Vector3(-4, -14, 0), "hr": Vector3(-0.08, 1.20, 0.82), "way": Vector3(0.18, -0.05, 0.98)},
	{"t": 10.4, "hipr": Vector3(15, 26, 0), "chestr": Vector3(22, 34, 8), "headr": Vector3(-8, -48, 0), "hr": Vector3(0.40, 0.84, 0.56), "hl": Vector3(0.68, 1.02, -0.22), "way": Vector3(0.90, -0.34, 0.05)},
	{"t": 15, "hip": Vector3(0, 0.90, 0.16), "hipr": Vector3(13, 30, 0), "chestr": Vector3(20, 40, 8), "headr": Vector3(-6, -58, 0), "hr": Vector3(0.46, 0.86, 0.42), "way": Vector3(0.74, -0.10, -0.62)},
	{"t": 28, "all": true}]
const CUT_BACK: Array = [
	{"t": 3.4, "hip": Vector3(0.03, 0.88, 0.02), "hipr": Vector3(12, 36, 0), "chestr": Vector3(16, 42, 6), "headr": Vector3(-6, -64, 0), "hr": Vector3(0.46, 1.00, 0.36), "hl": Vector3(0.62, 1.10, -0.10), "way": Vector3(0.72, 0.10, -0.66), "fl": Vector3(0.24, 0, 0.10), "fr": Vector3(-0.27, 0.13, 0.10)},
	{"t": 6.0, "hr": Vector3(0.30, 1.14, 0.70), "way": Vector3(0.88, 0.06, 0.45)},
	{"t": 8, "hip": Vector3(0, 0.90, 0.16), "hipr": Vector3(8, -8, 0), "chestr": Vector3(8, -12, -4), "headr": Vector3(0, 16, 0), "hr": Vector3(-0.26, 1.22, 0.86), "way": Vector3(-0.18, 0.08, 0.98), "fr": Vector3(-0.30, 0, 0.48), "fl": Vector3(0.24, 0, -0.24)},
	{"t": 10.6, "hipr": Vector3(4, -40, 0), "chestr": Vector3(2, -38, -10), "headr": Vector3(4, 66, 0), "hr": Vector3(-0.86, 1.32, 0.30), "hl": Vector3(0.66, 1.10, 0.42), "way": Vector3(-0.92, 0.22, -0.06)},
	{"t": 15, "hip": Vector3(-0.02, 0.96, 0.06), "hipr": Vector3(2, -46, 0), "chestr": Vector3(-2, -42, -10), "headr": Vector3(6, 74, 0), "hr": Vector3(-0.84, 1.40, 0.02), "way": Vector3(-0.60, 0.52, -0.62), "fr": Vector3(-0.30, 0, 0.30), "fl": Vector3(0.24, 0, -0.10)},
	{"t": 21, "fr": Vector3(-0.30, 0.10, -0.12), "fl": Vector3(0.24, 0.03, 0.22)},
	{"t": 28, "all": true}]
const CUT_FALL: Array = [
	{"t": 4.2, "hip": Vector3(0, 1.08, -0.05), "hipr": Vector3(-4, -10, 0), "chestr": Vector3(-24, -4, 0), "headr": Vector3(4, 12, 0), "hr": Vector3(-0.16, 2.04, -0.12), "hl": Vector3(0.10, 1.95, -0.20), "way": Vector3(-0.06, 0.42, -0.90), "pom": 1.0, "fl": Vector3(0.22, 0.12, 0.30)},
	{"t": 6.0, "hr": Vector3(-0.12, 2.04, 0.44), "way": Vector3(-0.02, 0.94, 0.34)},
	{"t": 7.8, "hard": true, "hip": Vector3(0, 0.78, 0.27), "hipr": Vector3(26, 2, 0), "chestr": Vector3(42, 4, 0), "headr": Vector3(-34, 0, 0), "hr": Vector3(-0.08, 0.98, 0.92), "way": Vector3(0.02, -0.42, 0.90), "fl": Vector3(0.24, 0, 0.60)},
	{"t": 14, "hip": Vector3(0, 0.76, 0.25), "chestr": Vector3(44, 4, 0), "headr": Vector3(-26, 0, 0), "hr": Vector3(-0.10, 0.90, 0.84), "pom": 1.0},
	{"t": 20, "way": Vector3(-0.50, -0.30, 0.75), "fl": Vector3(0.24, 0.05, 0.52), "pom": 0.0},
	{"t": 30, "all": true}]
## He turns his back on it, almost, and waits. Then everything at once.
const VERDICT: Array = [
	{"t": 11, "hip": Vector3(-0.05, 0.84, -0.14), "hipr": Vector3(12, -58, 0), "chestr": Vector3(20, -38, -6), "headr": Vector3(-4, 84, 0), "hr": Vector3(-0.56, 0.90, -0.42), "hl": Vector3(-0.10, 0.98, 0.10), "way": Vector3(-0.22, -0.30, -0.92), "pom": 1.0, "flat": Vector3(0, 1, 0.1), "fl": Vector3(0.28, 0, 0.44), "fr": Vector3(-0.36, 0, -0.50)},
	{"t": 26, "hip": Vector3(-0.06, 0.79, -0.18), "hipr": Vector3(14, -64, 0), "chestr": Vector3(24, -42, -6), "headr": Vector3(-6, 90, 0), "hr": Vector3(-0.52, 0.86, -0.48), "way": Vector3(-0.16, -0.28, -0.94), "pom": 1.0},
	{"t": 29.4, "hip": Vector3(-0.02, 0.82, 0.04), "hipr": Vector3(10, -24, 0), "hr": Vector3(-0.80, 1.04, 0.10), "way": Vector3(-0.92, -0.04, -0.36), "flat": Vector3(0, 1, 0.1)},
	{"t": 32, "hip": Vector3(0, 0.86, 0.26), "hipr": Vector3(8, 14, 0), "chestr": Vector3(12, 14, 0), "headr": Vector3(-4, -14, 0), "hr": Vector3(-0.16, 1.22, 0.90), "way": Vector3(-0.22, 0.10, 0.97)},
	{"t": 34.6, "hipr": Vector3(4, 46, 0), "chestr": Vector3(2, 40, -8), "headr": Vector3(-2, -56, 0), "hr": Vector3(0.52, 1.38, 0.50), "way": Vector3(0.94, 0.24, 0.10), "pom": 1.0, "flat": Vector3(0, 1, 0.1)},
	{"t": 39, "hip": Vector3(0.02, 0.92, 0.22), "hipr": Vector3(2, 54, 0), "chestr": Vector3(-6, 48, -10), "headr": Vector3(0, -70, 0), "hr": Vector3(0.56, 1.58, 0.16), "way": Vector3(0.52, 0.52, -0.68), "pom": 0.6},
	{"t": 47, "hip": Vector3(0.02, 0.93, 0.18), "hr": Vector3(0.50, 1.54, 0.18), "way": Vector3(0.40, 0.60, -0.68), "pom": 0.0},
	{"t": 66, "all": true}]
const LAG: Dictionary = {"hip": -0.8, "hipr": -1.3, "chestr": -0.5, "headr": 0.6, "hl": 1.0}
## Back into himself, over the shoulder, to the hilt. What was coming out has nowhere to go but everywhere.
const SHUT: Dictionary = {
	"s": [[0, 1.16], [13, 1.16], [18, 0.42, true]], "free": [[0, 1.0], [9, 1.0], [13.5, 0.0]],
	"gr": [[0, 1.0], [27, 1.0], [38, 0.0]], "cr": [[0, 1.0], [25, 1.0], [34, -0.1], [56, 0.22]], "cl": [[0, 0.25], [18, -0.1], [40, -0.1], [56, 0.22]],
	"heat": [[0, 2.4], [13, 3.0], [18, 9.0, true], [34, 5.0], [56, 1.7]], "up": [[0, 0.0], [9, 1.0], [18, 0.5], [32, 0.0]],
	"hr": [[0, Vector3(-0.52, 1.22, 0.10)], [6, Vector3(-0.46, 1.96, 0.42)], [11, Vector3(-0.42, 2.20, -0.04)], [18, Vector3(-0.36, 2.0, -0.3)], [30, Vector3(-0.92, 1.70, 0.02)], [42, Vector3(-0.90, 1.20, 0.05)], [60, Vector3(-0.42, 0.74, 0.16)]],
	"hl": [[0, Vector3(0.44, 1.30, 0.46)], [11, Vector3(0.52, 1.40, 0.40)], [18, Vector3(0.62, 1.05, 0.10)], [28, Vector3(0.98, 1.62, -0.06)], [42, Vector3(0.88, 1.20, 0.02)], [60, Vector3(0.44, 0.76, 0.14)]],
	"way": [[0, Vector3(-0.66, 0.56, -0.40)], [4, Vector3(-0.34, 0.90, 0.10)], [8, Vector3(-0.20, 0.62, -0.72)], [11, Vector3(-0.12, -0.66, -0.70)], [14, Vector3(0.10, -0.80, 0.55)]],
	"flat": [[0, Vector3(0.3, 0.2, 1)], [8, Vector3(1, 0, 0)]],
	"hip": [[0, Vector3(0, 1.0, 0)], [10, Vector3(0, 1.10, 0.02)], [18, Vector3(0, 0.90, 0.02), true], [30, Vector3(0, 1.14, 0.06)], [42, Vector3(0, 1.13, 0.05)], [60, Vector3(0.02, 1.13, 0.04)]],
	"hipr": [[0, Vector3(4, -34, 0)], [11, Vector3(-2, -6, 0)], [18, Vector3(14, 0, 0)], [30, Vector3(-10, 0, 0)], [60, Vector3(-4, 6, -3)]],
	"chestr": [[0, Vector3(6, -10, -4)], [11, Vector3(-14, -8, 0)], [18, Vector3(26, 0, 0), true], [29, Vector3(-34, 0, 0)], [42, Vector3(-30, 0, 2)], [60, Vector3(-14, 4, 5)]],
	"headr": [[0, Vector3(4, 42, 0)], [11, Vector3(-4, 8, 0)], [18, Vector3(24, 0, 0)], [30, Vector3(-40, 0, 0)], [42, Vector3(-36, 0, -4)], [60, Vector3(28, 0, -9)]],
	"fl": [[0, Vector3(0.24, 0, 0.44)], [36, Vector3(0.24, 0, 0.44)], [44, Vector3(0.20, 0.08, 0.30)], [52, Vector3(0.17, 0, 0.16)]],
	"fr": [[0, Vector3(-0.30, 0, -0.40)], [44, Vector3(-0.30, 0, -0.40)], [51, Vector3(-0.22, 0.08, -0.26)], [58, Vector3(-0.17, 0, -0.12)]],
	"er": [[0, Vector3(-0.9, -0.7, -0.35)], [10, Vector3(-0.8, 0.6, 0.4)], [22, Vector3(-0.75, 0.8, 0.3)], [40, Vector3(-0.9, -0.7, -0.35)]]}
## Nightfall. He drives it deeper to hold it in; every time something breaks in him, it comes back out a hand's breadth.
const TURN: Dictionary = {
	"s": [[0, 0.42], [11, 0.44], [18, 0.34, true], [25, 0.34], [27, 0.52, true], [38, 0.44], [43, 0.44], [45, 0.68, true], [54, 0.60], [57, 0.60], [59, 0.84, true], [65, 0.84], [67, 1.02, true], [90, 1.02]],
	"gr": [[0, 0.0], [10, 1.0], [62, 1.0], [67, 0.0]], "gw": [[0, 0.0], [4, 0.0], [15, 1.0], [38, 1.0], [45, 0.0]],
	"cr": [[0, 0.22], [4, -0.05], [11, 1.0], [62, 1.0], [67, -0.15]], "cl": [[0, 0.22], [15, 0.55], [38, 0.55], [46, -0.15]],
	"heat": [[0, 1.7], [18, 3.2], [26, 7.0, true], [36, 4.0], [44, 8.0, true], [52, 5.0], [58, 10.0, true], [66, 12.0, true], [90, 13.0]],
	"up": [[0, 0.0], [10, 0.9], [62, 0.6], [68, 0.0]],
	"hr": [[0, Vector3(-0.42, 0.74, 0.16)], [5, Vector3(-0.82, 1.62, 0.20)], [10, Vector3(-0.42, 2.06, -0.14)], [62, Vector3(-0.40, 1.60, -0.30)], [69, Vector3(-0.98, 1.36, 0.02)], [78, Vector3(-0.48, 0.14, 0.58)]],
	"hl": [[0, Vector3(0.44, 0.76, 0.14)], [15, Vector3(0.30, 1.20, 0.40)], [38, Vector3(0.30, 0.90, 0.40)], [46, Vector3(0.94, 1.20, 0.06)], [55, Vector3(0.44, 0.14, 0.56)], [90, Vector3(0.46, 0.14, 0.58)]],
	"hip": [[0, Vector3(0.02, 1.13, 0.04)], [18, Vector3(0.0, 0.98, 0.0), true], [26, Vector3(0.03, 1.02, -0.04), true], [36, Vector3(0, 0.66, -0.02), true], [44, Vector3(-0.02, 0.72, -0.05), true], [54, Vector3(0, 0.56, -0.05)], [66, Vector3(0, 0.66, -0.08), true], [78, Vector3(0, 0.52, -0.10)]],
	"hipr": [[0, Vector3(-4, 6, -3)], [18, Vector3(12, 4, 0)], [26, Vector3(-8, -10, 6)], [36, Vector3(22, 0, 0)], [44, Vector3(2, 14, -6)], [54, Vector3(32, 0, 0)], [66, Vector3(8, 0, 0)], [78, Vector3(34, 0, 0)]],
	"chestr": [[0, Vector3(-14, 4, 5)], [11, Vector3(-18, 0, 0)], [18, Vector3(26, 6, 0), true], [26, Vector3(-32, -16, 10), true], [36, Vector3(32, 0, 0)], [44, Vector3(-28, 18, -10), true], [54, Vector3(42, 0, 0)], [58, Vector3(-6, -14, 8), true], [63, Vector3(40, 0, 0)], [67, Vector3(-38, 0, 0), true], [78, Vector3(50, 0, 0)]],
	"headr": [[0, Vector3(28, 0, -9)], [11, Vector3(-8, 0, 0)], [18, Vector3(26, 0, 0)], [26, Vector3(-34, 12, 10)], [36, Vector3(30, 0, 0)], [44, Vector3(-38, -14, -8)], [54, Vector3(32, 0, 0)], [58, Vector3(-26, 10, 8)], [63, Vector3(30, 0, 0)], [67, Vector3(-50, 0, 0)], [78, Vector3(4, 0, 0)]],
	"fl": [[0, Vector3(0.17, 0, 0.16)], [20, Vector3(0.17, 0, 0.16)], [27, Vector3(0.24, 0.08, 0.30)], [34, Vector3(0.30, 0, 0.36), true]],
	"fr": [[0, Vector3(-0.17, 0, -0.12)], [27, Vector3(-0.17, 0, -0.12)], [36, Vector3(-0.24, 0.02, -0.44), true]],
	"er": [[0, Vector3(-0.9, -0.7, -0.35)], [6, Vector3(-1, 0.1, -0.2)], [12, Vector3(-0.75, 0.8, 0.3)], [62, Vector3(-0.75, 0.8, 0.3)], [70, Vector3(-0.9, -0.6, -0.35)]]}
## Daybreak, on his knees, with the thing half out of him. One more time, all the way in.
const WAKE: Dictionary = {
	"s": [[74, 0.66], [93, 0.71], [97, 0.42, true]],
	"gr": [[74, 0.0], [76, 0.0], [86, 1.0], [114, 1.0], [124, 0.0]], "gw": [[74, 0.0], [84, 1.0], [126, 1.0], [142, 0.0]],
	"cr": [[74, 0.0], [87, 1.0], [114, 1.0], [122, 0.0], [150, 0.22]], "cl": [[74, 0.1], [84, 0.55], [128, 0.55], [150, 0.22]],
	"heat": [[74, 6.0], [92, 3.0], [97, 9.0, true], [118, 3.0], [156, 1.7]], "up": [[74, 0.0], [86, 0.8], [112, 0.5], [126, 0.0]],
	"hr": [[74, Vector3(-0.44, 0.16, 0.50)], [80, Vector3(-0.84, 0.96, 0.18)], [86, Vector3(-0.44, 1.62, -0.20)], [114, Vector3(-0.42, 1.60, -0.30)], [126, Vector3(-0.80, 1.20, 0.10)], [152, Vector3(-0.42, 0.74, 0.16)]],
	"hl": [[74, Vector3(0.44, 0.16, 0.50)], [84, Vector3(0.30, 0.90, 0.40)], [126, Vector3(0.36, 1.0, 0.36)], [152, Vector3(0.44, 0.76, 0.14)]],
	"hip": [[74, Vector3(0, 0.52, -0.08)], [92, Vector3(0, 0.62, -0.03)], [97, Vector3(0, 0.54, 0.0), true], [112, Vector3(0, 0.62, -0.02)], [128, Vector3(0, 0.74, 0.04)], [154, Vector3(0.02, 1.13, 0.04)]],
	"hipr": [[74, Vector3(34, 0, 0)], [92, Vector3(2, 0, 0)], [97, Vector3(18, 0, 0)], [112, Vector3(-2, 0, 0)], [130, Vector3(16, 0, 0)], [156, Vector3(-4, 6, -3)]],
	"chestr": [[74, Vector3(50, 0, 0)], [92, Vector3(-14, -8, 0)], [97, Vector3(36, 0, 0), true], [112, Vector3(-20, 0, 2)], [130, Vector3(12, 0, 0)], [156, Vector3(-14, 4, 5)]],
	"headr": [[74, Vector3(30, 0, 0)], [92, Vector3(-14, 0, 0)], [97, Vector3(34, 0, 0)], [112, Vector3(-34, 0, 0)], [130, Vector3(10, 0, 0)], [158, Vector3(28, 0, -9)]],
	"fl": [[74, Vector3(0.30, 0, 0.36)], [134, Vector3(0.30, 0, 0.36)], [142, Vector3(0.24, 0.07, 0.26)], [150, Vector3(0.17, 0, 0.16)]],
	"fr": [[74, Vector3(-0.24, 0.02, -0.44)], [126, Vector3(-0.24, 0.02, -0.44)], [140, Vector3(-0.17, 0, -0.12)]],
	"er": [[74, Vector3(-0.9, -0.7, -0.35)], [87, Vector3(-0.75, 0.8, 0.3)], [114, Vector3(-0.75, 0.8, 0.3)], [130, Vector3(-0.9, -0.7, -0.35)]]}
## The end, with the sword in him: on his knees, one look up, and the light goes out.
const DIE_IN: Dictionary = {
	"heat": [[0, 1.7], [8, 6.0, true], [34, 3.5], [70, 2.0], [135, 0.1]], "gw": [[0, 0.0], [14, 1.0], [62, 1.0], [80, 0.0]],
	"hip": [[0, Vector3(0.02, 1.13, 0.04)], [12, Vector3(0.05, 1.02, -0.06)], [32, Vector3(0, 0.54, -0.02), true], [40, Vector3(0, 0.58, 0)], [120, Vector3(0, 0.50, 0.04)]],
	"hipr": [[0, Vector3(-4, 6, -3)], [12, Vector3(-10, 10, 4)], [32, Vector3(16, 0, 0)], [60, Vector3(2, 0, 0)], [120, Vector3(10, 0, 3)]],
	"chestr": [[0, Vector3(-14, 4, 5)], [10, Vector3(-28, 10, 8), true], [32, Vector3(26, 0, 0), true], [62, Vector3(-4, 0, 0)], [120, Vector3(26, 4, 6)]],
	"headr": [[0, Vector3(28, 0, -9)], [10, Vector3(-24, 0, 8)], [32, Vector3(26, 0, 0)], [64, Vector3(-26, 0, -6)], [122, Vector3(40, 0, -14)]],
	"hr": [[0, Vector3(-0.42, 0.74, 0.16)], [14, Vector3(-0.62, 1.10, 0.24)], [36, Vector3(-0.48, 0.24, 0.20)], [120, Vector3(-0.44, 0.10, 0.22)]],
	"hl": [[0, Vector3(0.44, 0.76, 0.14)], [14, Vector3(0.30, 1.10, 0.40)], [62, Vector3(0.30, 0.90, 0.40)], [86, Vector3(0.46, 0.12, 0.26)]],
	"fl": [[0, Vector3(0.17, 0, 0.16)], [20, Vector3(0.22, 0.06, 0.28)], [30, Vector3(0.30, 0, 0.36), true]],
	"fr": [[0, Vector3(-0.17, 0, -0.12)], [22, Vector3(-0.17, 0, -0.12)], [32, Vector3(-0.24, 0.02, -0.44), true]]}
## With it in his hand: he plants it, and hangs from it.
const DIE_OUT: Dictionary = {
	"heat": [[0, 2.4], [8, 6.0, true], [34, 3.5], [70, 2.0], [135, 0.1]], "free": [[0, 1.0]], "gr": [[0, 1.0]], "cr": [[0, 1.0]], "pom": [[0, 0.0], [14, 0.0], [28, 1.0]],
	"hip": [[0, Vector3(0, 1.0, 0)], [12, Vector3(0.05, 0.98, -0.08)], [32, Vector3(0, 0.54, -0.04), true], [40, Vector3(0, 0.58, -0.02)], [120, Vector3(0, 0.48, -0.06)]],
	"hipr": [[0, Vector3(4, -34, 0)], [12, Vector3(-10, -14, 4)], [32, Vector3(14, 0, 0)], [120, Vector3(18, 0, 0)]],
	"chestr": [[0, Vector3(6, -10, -4)], [10, Vector3(-26, 0, 8), true], [32, Vector3(18, 0, 0), true], [62, Vector3(4, 0, 0)], [120, Vector3(22, 0, 4)]],
	"headr": [[0, Vector3(4, 42, 0)], [10, Vector3(-22, 10, 8)], [32, Vector3(22, 0, 0)], [64, Vector3(-18, 0, -4)], [122, Vector3(42, 0, -12)]],
	"hr": [[0, Vector3(-0.52, 1.22, 0.10)], [14, Vector3(-0.24, 1.62, 0.42)], [30, Vector3(-0.03, 1.50, 0.50), true], [120, Vector3(-0.03, 1.48, 0.50)]],
	"hl": [[0, Vector3(0.44, 1.30, 0.46)], [28, Vector3(0.05, 1.56, 0.50)]],
	"way": [[0, Vector3(-0.66, 0.56, -0.40)], [8, Vector3(-0.60, -0.10, 0.70)], [18, Vector3(-0.05, -1, 0.10)], [30, Vector3(0, -1, 0.02), true]],
	"flat": [[0, Vector3(0.3, 0.2, 1)], [20, Vector3(1, 0, 0)]],
	"fl": [[0, Vector3(0.24, 0, 0.44)], [24, Vector3(0.27, 0.06, 0.40)], [30, Vector3(0.30, 0, 0.36), true]],
	"fr": [[0, Vector3(-0.30, 0, -0.40)], [32, Vector3(-0.24, 0.02, -0.44)]]}
const SWEEPS: Dictionary = {"draw_long": Vector2(129, 150), "draw": Vector2(16.5, 26), "cut_down": Vector2(4.5, 12), "cut_back": Vector2(4.5, 12), "cut_fall": Vector2(4.5, 11), "verdict": Vector2(27.5, 39), "shut": Vector2(3, 12)}
const DRAW_RATE: float = 1.35   # the quick pull, faster still when it is a blow

var long: float = LONG          # grip to point, for bodies with another weapon
var held: float = HELD          # where along it the other hand takes hold
var pull: Keyed
var quick: Keyed                # the same, out of a fight: no struggle, the pull is already the first blow
var sheathed: bool = true       # it is in him
var aura: float = 0.0           # his hair and coat rise when it is close to getting out
var stir: float = 0.0           # how close it is
var palms: float = 0.4           # how far forward an empty hand faces; 0 the thigh
var swell: float = 0.0          # 0 to 1: how much of him is already the other
var worn: Dictionary            # every channel, standing with it in him
var drawn: Dictionary           # and with it in his hand
var _last: Dictionary = {}      # what was shown a tick ago
var _before: Dictionary = {}    # and the tick before that
var passage := Passage.new()    # from the move he was in into the one he is in
const GAPS: Array[String] = ["hip", "hipr", "chestr", "headr", "hr", "hl", "way", "slip", "gl", "gr", "gap"]   # what the look ahead minds of it
var _doing: String = ""
var _doing_t: float = 0.0          # how far into it he was shown last
var grip: Vector3               # where the sword is held
var heat: float = 1.7
var _held: Dictionary = {}      # part -> the way it was turned a tick ago
var _elbows: Dictionary = {}
var _bends: Dictionary = {}
var _overs: Dictionary = {}
var _head_at: Vector3
var _head_v: Vector3
var _fingers: Dictionary = {}
var _glow: OmniLight3D


static func _lined(tracks: Dictionary) -> Keyed:
	var rest_of := {}
	var keys: Array = []
	for channel: String in tracks:
		rest_of[channel] = tracks[channel][0][1]
		for k: Array in tracks[channel]:
			keys.append({"t": k[0], channel: k[1], "hard": k.size() > 2})
	return Keyed.new(rest_of, keys)


## The struggle taken out and the rest hurried.
static func _hurried(tracks: Dictionary) -> Dictionary:
	var out := {}
	for channel: String in tracks:
		if channel in ["gl", "gw"]:  # the other hand has no time for it
			out[channel] = [[0, 0.0]]
			continue
		var row: Array = []
		for k: Array in tracks[channel]:
			var t: float = k[0]
			if t > 43.0 and t < 112.0:
				continue
			var at := t * 0.24 if t <= 43.0 else 10.5 + (t - 112.0) * 0.40 if t <= 148.0 else 24.9 + (t - 148.0) * 0.62
			var one: Array = [at, k[1]]
			if channel == "s" and t == 119.0:
				one[1] = 0.46
			if k.size() > 2:
				one.append(true)
			row.append(one)
		out[channel] = row
	return out


func _build() -> void:
	super()
	pull = _lined(PULL)
	quick = _lined(_hurried(PULL))
	worn = pull.at(0.0)
	drawn = pull.at(1000.0)
	for one: Dictionary in [worn, drawn]:
		one["pom"] = 0.0
	moves = {"cut_down": _flow(CUT_DOWN), "cut_back": _flow(CUT_BACK), "cut_fall": _flow(CUT_FALL), "verdict": _flow(VERDICT), "shut": _lined(SHUT), "turn": _lined(TURN), "die_in": _lined(DIE_IN), "die_out": _lined(DIE_OUT), "wake": _lined(WAKE), "draw_long": pull, "draw": quick}
	arms = Vector2(0.50, 0.49)
	_grow_fingers("_l", PELT * 1.5, HORN)
	_grow_fingers("_r", PELT * 1.5, HORN)
	var spikes := LowPoly.new()  # what comes through his back before the rest
	spikes.lift = 0.9
	for i: int in 3:
		var x := (i - 1) * 0.12
		_mane(spikes, Vector3(x, 0.58, -0.08), Vector3(x * 1.4, 0.06, -0.12), Vector3(x * 3.0, 0.9, -1), 8, 0.46 - 0.10 * absi(i - 1), 0.065, 0.5)
	for x: float in [-1.0, 1.0]:
		_mane(spikes, Vector3(x * 0.20, 0.55, -0.04), Vector3(x * 0.38, 0.44, -0.02), Vector3(x * 0.8, 1.0, -0.4), 5, 0.36, 0.06, 0.4)
	_parts["spikes"] = _node(spikes.mesh())
	_glow = OmniLight3D.new()
	_glow.light_color = Color(1.0, 0.10, 0.10)
	_glow.omni_range = 3.5
	_glow.top_level = true
	add_child(_glow)
	_tones(Color(1.0, 0.86, 0.84), Color(0.72, 0.16, 0.16), Color(0.20, 0.05, 0.08))


## Four claws and a thumb, two bones each. `blunt`: 0 ends in a point, 1 as thick as it began.
func _grow_fingers(side: String, tone: Color, tip: Color, blunt: float = 0.0) -> void:
	var nodes: Array = []
	for i: int in 5:
		for j: int in 2:
			var m := LowPoly.new()
			m.lift = 0.9
			m.paint = tone if j == 0 else tip
			var far := (0.078 if i < 4 else 0.060) if j == 0 else (0.105 if i < 4 else 0.080) * (1.0 - 0.3 * blunt)
			_bone(m, Vector3.ZERO, Vector3(0, -far, 0), 0.021 if j == 0 else 0.018, 0.019 if j == 0 else 0.015 * blunt, 5)
			nodes.append(_node(m.mesh()))
	_fingers[side] = [1.0 if side == "_l" else -1.0, nodes]


func _shape(id: String, m: LowPoly) -> void:
	match id:
		"fist_l", "fist_r":  # only the palm: the claws are joints of their own
			m.lift = 0.9
			m.paint = PELT * 1.4
			m.stone(Vector3(0, -0.045, -0.004), Vector3(0.062, 0.070, 0.036), 0.12, 2)
		"sword":
			m.lift = 1.4
			m.paint = LEATHER * 1.3
			_bone(m, Vector3(0, 0.22, 0), Vector3(0, -0.10, 0), 0.022, 0.024, 6)
			m.paint = WORN
			m.cone(Vector3(0, 0.21, 0), 0.030, 0.052, 0.05, 6).cone(Vector3(0, 0.26, 0), 0.052, 0.0, 0.05, 6)
			_bone(m, Vector3(0, -0.12, 0), Vector3(-0.27, -0.075, 0), 0.034, 0.018, 4)
			_bone(m, Vector3(0, -0.12, 0), Vector3(0.27, -0.075, 0), 0.034, 0.018, 4)
			m.paint = Color(0.40, 0.40, 0.45)
			m.slab(PackedVector2Array([Vector2(-0.082, -0.12), Vector2(0.082, -0.12), Vector2(0.066, -1.25), Vector2(0.0, -LONG), Vector2(-0.066, -1.25)]), 0.034)
			m.paint = LIGHT
			m.slab(PackedVector2Array([Vector2(-0.012, -0.45), Vector2(0.012, -0.45), Vector2(0.004, -1.38), Vector2(-0.004, -1.38)]), 0.044)
		_:
			super(id, m)


## Poses to tracks, each part on its own time.
func _flow(poses: Array) -> Keyed:
	var tracks := {}
	for channel: String in drawn:
		tracks[channel] = [[0.0, drawn[channel]]]
	for pose: Dictionary in poses:
		for channel: String in drawn:
			if not pose.has(channel) and not pose.has("all"):
				continue
			var lag: float = LAG.get(channel, 0.0) if not pose.has("all") else 2.0 * absf(sin(channel.length() * 2.1 + channel.unicode_at(0)))
			var one: Array = [maxf(0.5, float(pose["t"]) + lag), pose.get(channel, drawn[channel])]
			if pose.has("hard") and lag == 0.0:
				one.append(true)
			(tracks[channel] as Array).append(one)
	return _lined(tracks)


# --- his arms --------------------------------------------------------------------------------------------

## Turns a part with its bone by the shortest way, then lets it drift back to how it wants to face. Never flips over.
func _follow(id: String, y: Vector3, front: Vector3, ease: float = 0.14) -> Basis:
	var side := y.cross(front)
	var clear := side.length_squared()
	var want := Basis.IDENTITY
	if clear > 0.0001:
		side = side.normalized()
		want = Basis(side, y, side.cross(y))
	if not _held.has(id) or _time <= 1:
		_held[id] = want
		return want
	var was: Basis = _held[id]
	var now := (Basis(Quaternion(was.y, y)) * was).orthonormalized()
	if clear > 0.0001:
		now = now.slerp(want, ease * clear).orthonormalized()
	_held[id] = now
	return now


## Which way the elbow points. When the arm swings past the direction it should bend in, that direction means nothing for a
## moment and the elbow would jump across: so it is carried along with the arm, and only turns so fast.
func _bend(side: String, along: Vector3, pole: Vector3) -> Vector3:
	var want := pole - along * pole.dot(along)
	if _time <= 1 or not _bends.has(side):
		_bends[side] = [along, want.normalized()]
		return want.normalized()
	var was: Vector3 = Quaternion(_bends[side][0], along) * (_bends[side][1] as Vector3)
	was = (was - along * was.dot(along)).normalized()
	var angle := was.signed_angle_to(want, along) if want.length() > 0.05 else 0.0
	var most := 0.13 if _doing in ["draw_long", "worn", "drawn"] else 0.30
	was = was.rotated(along, clampf(angle * 0.22 * minf(1.0, want.length() * 2.0), -most, most))
	_bends[side] = [along, was]
	return was


## `on`: the hand as it lies on what it holds, `k`: how much it does. Returns where the grip in his palm ended up.
func _reach(s: float, to: Vector3, on: Transform3D, k: float, pole: Vector3, lift: float) -> Vector3:
	var side := "_l" if s > 0.0 else "_r"
	var shoulder := chest * (Vector3(s * shoulders.x, shoulders.y, shoulders.z) + Vector3(s * 0.03, 0.10, -0.08) * lift)
	var wrist := to.lerp(on.origin, k)
	var elbow := _elbow(shoulder, wrist, arms.x, arms.y, _bend(side, (wrist - shoulder).normalized(), (chest.basis * pole).normalized()))
	var hand := elbow + (wrist - elbow).normalized() * arms.y
	_elbows[side] = elbow
	_parts["upper" + side].global_transform = Transform3D(_follow("upper" + side, (shoulder - elbow).normalized(), chest.basis.z), shoulder)
	_parts["fore" + side].global_transform = Transform3D(_follow("fore" + side, (elbow - hand).normalized(), chest.basis.z), elbow)
	var loose := _follow("fist" + side, (elbow - hand).normalized(), chest.basis * Vector3(-s, 0, palms))
	var from := loose.get_rotation_quaternion()
	var over := from.inverse() * on.basis.get_rotation_quaternion()   # from hanging to holding; the same way round all the time
	if over.dot(_overs.get(side, Quaternion.IDENTITY) if k > 0.0 else Quaternion.IDENTITY) < 0.0:
		over = -over
	_overs[side] = over
	var turned := Basis((from * Quaternion.IDENTITY.slerpni(over, k)).normalized())
	var fist := Transform3D(turned, hand)
	_parts["fist" + side].global_transform = fist
	return fist * PALM


## A hand lying round something that runs along `along`, its back towards `arm`.
func _hold(at: Vector3, along: Vector3, arm: Vector3) -> Transform3D:
	var y := arm - at
	y = (y - along * y.dot(along)).normalized()
	var b := Basis(along, y, along.cross(y))
	return Transform3D(b, at - b * PALM)


func _close(side: String, k: float) -> void:
	var s: float = _fingers[side][0]
	var nodes: Array = _fingers[side][1]
	var hand: Transform3D = _parts["fist" + side].global_transform
	for i: int in 5:
		var root := Vector3((i - 1.5) * 0.031, -0.092 + 0.008 * absf(i - 1.5), 0.004)
		var bend := lerpf(0.22, 1.32, k) + 0.06 * (i % 2)
		var more := lerpf(0.30, 1.75, k)
		var b := Basis(Vector3(0, 0, 1), (i - 1.5) * 0.16 * (1.0 - clampf(k, 0.0, 1.0)))
		if i == 4:  # the thumb comes from the side, over the top
			root = Vector3(s * 0.052, -0.030, 0.012)
			b = Basis(Vector3(0, 0, 1), s * lerpf(0.75, 0.15, k))
			bend = lerpf(0.35, 1.15, k)
			more = lerpf(0.25, 1.30, k)
		var first := Transform3D(b * Basis(Vector3.RIGHT, -bend), root)
		(nodes[i * 2] as Node3D).global_transform = hand * first
		var joint := first * Vector3(0, -0.076 if i < 4 else -0.058, 0)
		(nodes[i * 2 + 1] as Node3D).global_transform = hand * Transform3D(b * Basis(Vector3.RIGHT, -bend - more), joint)


# --- standing and pulling --------------------------------------------------------------------------------

## From which tick of a move its blow counts: until then he has time to come into it.
func strikes(move: String) -> float:
	return float((ArtPoses.STROKES[StringName(move)] as Vector2i).x) if ArtPoses.STROKES.has(StringName(move)) else 0.0


func _blow_of(move: String) -> float:
	return strikes(move)


## The whole of him, one tick. Whatever starts, starts from where he is: the difference is carried over and melts away.
func tick(move: String, t: float, speed: float, floor_y: float) -> void:
	_time += 1
	_clock += 1
	var playing := moves.has(move)
	_run = lerpf(_run, clampf(speed / 6.0, 0.0, 1.0) if not playing and dashing <= 0.0 else 0.0, 0.18)
	_stride += (0.115 + 0.075 * _run) * minf(1.0, _run * 3.0)
	var still: Dictionary = worn if sheathed else drawn
	var p := still.duplicate()
	var anew := playing and (move != _doing or t < _doing_t - 2.0)   # the same one again is begun like any other
	if anew:
		_take_up(move, t, _doing, _last, _blow_of(move))
	if playing:
		p.merge((moves[move] as Keyed).at(t * DRAW_RATE if move == "draw" else t), true)
	else:
		_stand(p)
		if dashing > 0.0:   # not out of a step that is no longer being taken: the passage has him from there
			_dodge(p, dashing)
		else:
			_walk(p)
	var doing := move if playing else "dash" if dashing > 0.0 else "worn" if sheathed else "drawn"
	if (doing != _doing or anew or playing and t <= 1.0 and not passage.busy()) and not _last.is_empty():
		passage.begin(_last, _before, p, (moves[move] as Keyed).at(t + 1.0) if playing else p, clampf(strikes(move) - t - 5.0, 6.0, 9.0) if playing else 14.0, playing and (moves[move] as Keyed).taken_up())
		if not playing:      # a move has its own way in, drawn
			passage.look_over(func(_n: float) -> Dictionary: return p)
	_doing = doing
	_doing_t = t if playing else 0.0
	passage.tick(p)
	_before = _last
	_last = p.duplicate()
	if struck > 0.0:
		p["hip"] += Vector3(0, -0.10, -0.12) * struck
		p["chestr"] += Vector3(-34, 16, 8) * struck
		p["headr"] += Vector3(26, -20, 0) * struck
	if _time <= 1:
		_head_at = p["headr"]
		_head_v = Vector3.ZERO
	_head_v = _head_v * 0.72 + ((p["headr"] as Vector3) - _head_at) * (0.085 if move in ["draw_long", ""] else 0.16)   # the head comes after, and swings past a little
	_head_at += _head_v
	p["headr"] = _head_at
	if room != null:
		room.fit(self, p)
		_yield_pole(p, move if playing else "", t)
	_settle(p)
	hips = global_transform * Transform3D(_turn(p["hipr"]), p["hip"])
	chest = hips * Transform3D(_turn(p["chestr"]), Vector3(0, 0.09, 0))
	head = chest * Transform3D(_turn(p["headr"]), neck)
	_parts["hips"].global_transform = hips
	_parts["chest"].global_transform = chest
	_parts["head"].global_transform = head
	_legs(p)
	_put(p, move, t, floor_y)
	if sweeping(move, t):
		var wide := 0.12 if move == "verdict" else 0.07
		_stroke(sword * Vector3(0, -long, 0), sword.basis.x * wide, sword * Vector3(0, -0.10, 0), 14 if move == "verdict" else 11)


func _soon(p: Dictionary, move: String, t: float, n: int) -> Dictionary:
	return Clearance.soon(moves.get(move), passage, GAPS, p, t, n)


## Onto the ground that is there. Whoever moves him has put him at the height of the rules before each tick.
func _settle(_p: Dictionary) -> void:
	pass


func sweeping(move: String, t: float) -> bool:
	if not SWEEPS.has(move):
		return false
	var span: Vector2 = SWEEPS[move]
	t = t * DRAW_RATE if move == "draw" else t
	return t >= span.x and t <= span.y


func _stand(p: Dictionary) -> void:
	var b := sin(_clock * 0.042)
	p["hip"] += Vector3(0.012 * sin(_clock * 0.021), 0.012 * b - 0.01, 0)
	p["chestr"] += Vector3(-2.2 * b, 0, 0.8 * sin(_clock * 0.021))
	p["headr"] += Vector3(1.6 * sin(_clock * 0.042 - 0.7), 3.0 * sin(_clock * 0.013), 0)
	p["hl"] += Vector3(0, 0.010 * b, 0)
	p["hr"] += Vector3(0, 0.008 * b, 0)
	p["heat"] += 2.2 * stir


## He does not run like a man in a hurry: leaning into it, the sword dragging behind if it is out.
func _walk(p: Dictionary) -> void:
	if _run < 0.01:
		return
	var k := _run
	var a := _stride
	p["hip"] = (p["hip"] as Vector3).lerp(Vector3(0.03 * sin(a), 0.98 + 0.05 * absf(cos(a)), 0.05), k)
	p["hipr"] = (p["hipr"] as Vector3).lerp(Vector3(12, 10 * sin(a), 3 * sin(a)), k)
	p["chestr"] = (p["chestr"] as Vector3).lerp(Vector3(14, -14 * sin(a) - (8.0 if not sheathed else 0.0), -4 * sin(a)), k)
	p["headr"] = (p["headr"] as Vector3).lerp(Vector3(-14, 5 * sin(a) + (8.0 if not sheathed else 0.0), 0), k)
	for s: Array in [["fl", 0.0, 0.14], ["fr", PI, -0.14]]:
		var b: float = a + s[1]
		p[s[0]] = (p[s[0]] as Vector3).lerp(Vector3(s[2], maxf(0.0, cos(b)) * 0.26, sin(b) * 0.56 + 0.04), k)
	p["hl"] = (p["hl"] as Vector3).lerp(Vector3(0.46, 0.92 + 0.05 * cos(a), 0.10 - 0.34 * sin(a)), k)
	if sheathed:
		p["hr"] = (p["hr"] as Vector3).lerp(Vector3(-0.46, 0.92 - 0.05 * cos(a), 0.10 + 0.34 * sin(a)), k)
	else:
		p["hr"] = (p["hr"] as Vector3).lerp(Vector3(-0.58, 0.92 + 0.03 * cos(a * 2.0), -0.20 + 0.06 * sin(a)), k)
		p["way"] = (p["way"] as Vector3).lerp(Vector3(-0.38, -0.34 + 0.05 * sin(a * 2.0), -0.86), k)
		p["flat"] = (p["flat"] as Vector3).lerp(Vector3(0.9, 0.4, -0.3), k)


func _dodge(p: Dictionary, k: float) -> void:
	super(p, k)
	var deep := sin(k * PI)
	if not sheathed:
		p["hr"] = (p["hr"] as Vector3).lerp(Vector3(-0.60, 0.86, -0.34), deep)
		p["way"] = (p["way"] as Vector3).lerp(Vector3(-0.30, 0.06, -0.95), deep)


func _wind() -> Vector3:
	return super() + Vector3(1.2 * sin(_time * 0.31), 5.5, 0) * aura


func _put(p: Dictionary, _move: String, _t: float, floor_y: float) -> void:
	var here := global_transform
	heat = p["heat"] * (1.0 + 0.10 * sin(_clock * 0.11))
	_mat.set_shader_parameter("heat", heat)
	_glow.global_position = chest * Vector3(0, 0.34, 0.45)
	_glow.light_energy = maxf(0.0, heat - 1.4) * 0.32
	# where the sword is: on its line through him, or where the arm carries it
	var axis := (chest.basis * AXIS).normalized()
	var in_him := chest * (HEART + AXIS * (p["s"] as float))
	var free: float = p["free"]
	var way := (here.basis * (p["way"] as Vector3)).normalized()
	way = (-axis).slerp(way, free) if free < 1.0 else way
	grip = in_him.lerp(here * (p["hr"] as Vector3), free)
	# its point does not go into the ground: it runs along it
	var low := floor_y + 0.03 - grip.y
	if way.y * long < low:
		var flatly := Vector3(way.x, 0, way.z).normalized()
		var down := clampf(low / long, -1.0, 1.0)
		way = flatly * sqrt(1.0 - down * down) + Vector3.UP * down
	var arm: Vector3 = _elbows.get("_r", chest * Vector3(-0.6, 0.5, 0))
	var got := _reach(-1.0, here * (p["hr"] as Vector3), _hold(grip, -way, arm), p["gr"], p["er"], p["up"])
	if p["gr"] > 0.999:  # it is where his hand is, whatever the keys say
		grip = got
	sword = Transform3D(_follow("sword", -way, (chest.basis.x if free < 0.01 else here.basis * (p["flat"] as Vector3)), 0.3), grip)
	_parts["sword"].global_transform = sword
	_close("_r", p["cr"])
	# the left hand: on the blade, then on the hole
	arm = _elbows.get("_l", chest * Vector3(0.6, 0.2, 0.1))
	var both: float = p["pom"]
	var on := _hold(grip - way * 0.15, way, arm) if both > p["gl"] else _hold(grip + way * held, way, arm)
	var k: float = maxf(both, p["gl"])
	if p["gw"] > 0.0:
		var out := (chest.basis * Vector3(0.75, -0.45, 0.10)).normalized()
		var palm := -(chest.basis.z - out * chest.basis.z.dot(out)).normalized()
		on = Transform3D(Basis(out.cross(palm), out, palm), chest * Vector3(0.09, 0.27, 0.27))
		k = p["gw"]
	_reach(1.0, here * (p["hl"] as Vector3), on, k, p["el"], 0.0)
	_close("_l", lerpf(p["cl"], 1.0, both))
	_swollen()
	_dress_down(floor_y)


## It is bigger than he is. Limbs thicken from the shoulder out, the back opens.
func _swollen() -> void:
	var k := swell
	_parts["spikes"].visible = k > 0.02
	if k <= 0.0:
		return
	_parts["spikes"].global_transform = chest.scaled_local(Vector3(1.0, lerpf(0.75, 1.0, k), lerpf(0.10, 1.0, k)))
	_parts["chest"].global_transform = chest.scaled_local(Vector3(1.0 + 0.26 * k, 1.0 + 0.08 * k, 1.0 + 0.22 * k))
	for id: String in ["upper_l", "upper_r", "fore_l", "fore_r", "thigh_l", "thigh_r"]:
		var fat := 1.0 + (0.62 if id[0] in ["u", "f"] else 0.35) * k * (1.0 if id.ends_with("_r") else 0.85)
		var part: MeshInstance3D = _parts[id]
		part.global_transform = part.global_transform.scaled_local(Vector3(fat, 1.0, fat))


func _dress_down(floor_y: float) -> void:
	var roots: Array = []
	for h: Array in _hang_from:
		var from: Transform3D = {"head": head, "chest": chest, "hips": hips}[h[0]]
		roots.append([from * (h[1] as Vector3), (from.basis * (h[2] as Vector3) * (h[3] as float) + Vector3.DOWN).normalized(), from.basis])
	_cloth.tick(roots, _shins() + [[hips.origin, chest * Vector3(0, 0.40, 0), _thick]], floor_y, _wind(), _time <= 1)
	_cloth.draw(roots)


## Where everything is, for tools that look for jumps.
func report(t: int, m: float) -> void:
	var spots: Array = []
	for id: String in ["head", "fist_r", "fist_l", "fore_r", "fore_l", "shin_r", "shin_l", "chest", "hips"]:
		spots.append(_parts[id].global_position)
	spots += [sword * Vector3(0, -long, 0), sword.origin, chest * Vector3(0, 0.42, 0), head * Vector3(0, 0.17, 0), hips.origin]
	var turns: Array = []
	for id: String in ["upper_r", "upper_l", "fore_r", "fore_l", "fist_r", "fist_l", "head", "chest", "sword"]:
		var q: Quaternion = _parts[id].global_basis.get_rotation_quaternion()
		turns.append([q.x, q.y, q.z, q.w])
	print("LOG %s" % JSON.stringify({"t": t, "m": m, "p": spots.map(func(v: Vector3) -> Array: return [v.x, v.y, v.z]), "q": turns}))
