class_name WolfReeve
extends WolfRig
## What the man of Keanu's first sheet turns into, after his second: up on two bent legs, bowed, arms to the knees, iron grown
## over a long snout. Everything the man wears is still on it; the fork hangs across its back.

## On all fours: the back level, the arms under the shoulders, the head up between them.
const PRONE: Dictionary = {"hip": Vector3(0, 0.93, -0.42), "hipr": Vector3(80, 0, 0), "chestr": Vector3(6, 0, 0), "neckr": Vector3(66, 0, 0), "look": Vector3(10, 0, 0), "jaw": 14.0,
	"hl": Vector3(0.13, 0, 0.50), "hr": Vector3(-0.13, 0, 0.50), "fl": Vector3(0.19, 0, -0.80), "fr": Vector3(-0.19, 0, -0.80)}   # the feet never come as far as the hands
## On two, with the fork in its hand: bowed over, the head hung below the shoulders, one arm limp and the other let down by the
## weight of the iron. It does not hold itself; something holds it up.
const BOWED: Dictionary = {"hip": Vector3(0.02, 0.985, -0.13), "hipr": Vector3(15, 7, -3), "chestr": Vector3(38, 8, 7), "neckr": Vector3(108, -6, 0), "look": Vector3(46, -8, 9), "jaw": 15.0,
	"hl": Vector3(0.48, 0.66, 0.34), "hr": Vector3(-0.54, 0.64, 0.16), "fl": Vector3(0.33, 0, 0.16), "fr": Vector3(-0.38, 0, -0.10)}
const SECOND: Vector3 = Vector3(0, -0.100, -0.068)   # and in the left one, whose fingers are its own, when they are shut
const GRASP: Vector3 = Vector3(0, -0.108, 0.040)   # where in the shut hand the pole lies
const POINTS: float = 0.80      # from where the hand is on it to the points, as in the man's
const END: float = 1.24         # and to the other end
const RUNS: float = 0.46        # how far the pole has run out through its hand while it drags
## The fork in one hand, held by its end. It hangs there, and then all of it goes: the iron comes round and drags the body
## after it, further than anyone who meant to stay on his feet would let it.
## The blow starts in the ground: the hips have turned before the breast, the breast before the arm, and the head goes last. Ticks
## each part is ahead of the key it is drawn in.
const LEADS: Dictionary = {"hip": -1.4, "hipr": -1.6, "chestr": -0.8, "neckr": 0.7, "look": 1.2, "hl": 0.6}
const REAVE_A: Array = [
	{"t": 2.6, "aim": Vector3(-0.93, -0.36, 0.02)},
	{"t": 5.0, "hip": Vector3(-0.06, 0.8, -0.26), "hipr": Vector3(26, -30, -4), "chestr": Vector3(34, -46, -10), "neckr": Vector3(88, 50, 0), "look": Vector3(24, 26, 0), "jaw": 6.0, "hr": Vector3(-0.83, 0.75, -0.36), "aim": Vector3(-0.35, -0.18, -0.92), "out": 0.54, "hl": Vector3(0.3, 0.8, 0.62), "fl": Vector3(0.36, 0, 0.4), "fr": Vector3(-0.42, 0, -0.42)},
	{"t": 8.0, "hip": Vector3(0, 0.92, 0.02), "hr": Vector3(-0.96, 0.98, 0.12), "aim": Vector3(-0.98, -0.05, 0.16), "jaw": 30.0},
	{"t": 10.0, "hip": Vector3(0.06, 0.96, 0.3), "hipr": Vector3(18, 26, 4), "chestr": Vector3(24, 38, 8), "neckr": Vector3(72, -34, 0), "look": Vector3(20, -12, 0), "hr": Vector3(-0.1, 1.06, 0.92), "aim": Vector3(0.1, 0.02, 1.0), "hl": Vector3(0.82, 0.9, -0.3), "fr": Vector3(-0.34, 0, 0.62), "fl": Vector3(0.36, 0, -0.3)},
	{"t": 12.0, "hr": Vector3(0.46, 1.14, 0.62), "aim": Vector3(0.96, 0.14, 0.3), "chestr": Vector3(20, 56, 12), "er": Vector3(-0.33, -0.09, -0.54), "out": 0.62},
	{"t": 16.0, "hip": Vector3(0.16, 0.9, 0.3), "hipr": Vector3(20, 40, 10), "chestr": Vector3(28, 62, 16), "neckr": Vector3(84, -60, 0), "look": Vector3(24, -30, 10), "hr": Vector3(0.54, 1.22, 0.21), "aim": Vector3(0.53, 0.49, -0.7), "out": 0.63, "hl": Vector3(0.86, 0.8, -0.42), "jaw": 18.0, "el": Vector3(0.84, 0.53, -0.93), "er": Vector3(-0.13, -0.03, -0.37)},
	{"t": 20, "aim": Vector3(0.94, -0.06, -0.33), "hl": Vector3(0.87, 0.79, -0.25), "hr": Vector3(0.27, 1.1, 0.3), "out": 0.58},
	{"t": 24, "aim": Vector3(0.66, -0.63, 0.41), "hl": Vector3(0.73, 0.78, 0.08), "hr": Vector3(-0.32, 0.89, 0.47), "out": 0.5, "er": Vector3(-0.45, -0.41, -0.59)},
	{"t": 28.0, "all": true}]
## Back the way it came, from over the other shoulder.
const REAVE_B: Array = [
	{"t": 0.0, "aim": Vector3(0.55, 0.3, -0.78)},
	{"t": 5.0, "hip": Vector3(0.1, 0.82, 0.02), "hipr": Vector3(24, 34, 6), "chestr": Vector3(34, 60, 12), "neckr": Vector3(88, -58, 0), "look": Vector3(22, -28, 0), "hr": Vector3(0.56, 1.28, 0.11), "aim": Vector3(0.45, 0.35, -0.82), "out": 0.59, "hl": Vector3(0.84, 0.84, -0.36), "fr": Vector3(-0.34, 0, 0.46), "fl": Vector3(0.36, 0, -0.24)},
	{"t": 8.0, "hip": Vector3(0.04, 0.96, 0.16), "hr": Vector3(0.44, 1.31, 0.67), "aim": Vector3(0.95, 0.22, 0.2), "jaw": 34.0, "el": Vector3(1.67, 0.47, -0.83), "er": Vector3(-0.66, 0.09, -0.37), "out": 0.6},
	{"t": 10.0, "hip": Vector3(-0.04, 0.94, 0.34), "hipr": Vector3(20, -14, -4), "chestr": Vector3(24, -20, -8), "neckr": Vector3(76, 26, 0), "look": Vector3(24, 10, 0), "hr": Vector3(-0.3, 1.04, 0.96), "aim": Vector3(-0.05, -0.1, 1.0), "hl": Vector3(0.3, 0.96, 0.5), "fl": Vector3(0.36, 0, 0.62), "fr": Vector3(-0.36, 0, -0.3), "out": 0.62},
	{"t": 12.0, "hr": Vector3(-0.86, 0.9, 0.52), "aim": Vector3(-0.98, -0.16, 0.22), "chestr": Vector3(22, -50, -12)},
	{"t": 16.0, "hip": Vector3(-0.14, 0.86, 0.28), "hipr": Vector3(22, -36, -8), "chestr": Vector3(30, -58, -14), "neckr": Vector3(88, 60, 0), "look": Vector3(28, 28, -10), "hr": Vector3(-0.88, 0.72, -0.2), "aim": Vector3(-0.55, -0.22, -0.8), "out": 0.6, "jaw": 16.0, "el": Vector3(0.89, 0.27, -0.79)},
	{"t": 22, "aim": Vector3(-0.82, -0.53, -0.22), "el": Vector3(0.89, 0.27, -0.79), "hl": Vector3(0.52, 0.82, 0.36), "hr": Vector3(-0.84, 0.73, 0.19), "out": 0.46},
	{"t": 28.0, "all": true}]
## And straight down.
const REAVE_C: Array = [
	{"t": 0.0, "aim": Vector3(-0.55, -0.22, -0.8)},
	{"t": 4.4, "hip": Vector3(0, 1.02, -0.2), "hipr": Vector3(-6, -14, 0), "chestr": Vector3(-10, -28, -4), "neckr": Vector3(34, 34, 0), "look": Vector3(4, 12, 0), "jaw": 20.0, "hr": Vector3(-0.55, 1.74, -0.25), "aim": Vector3(-0.1, 0.45, -0.89), "out": 0.62, "hl": Vector3(0.5, 1.05, 0.5), "fl": Vector3(0.34, 0.16, 0.3)},
	{"t": 7.0, "hr": Vector3(-0.36, 2.05, 0.22), "aim": Vector3(-0.06, 0.94, 0.38), "jaw": 40.0, "hip": Vector3(0, 1.08, 0.1), "er": Vector3(-0.62, -0.23, -1.11)},
	{"t": 10.0, "hard": true, "hip": Vector3(0, 0.72, 0.36), "hipr": Vector3(34, 6, 0), "chestr": Vector3(48, 10, 4), "neckr": Vector3(100, -8, 0), "look": Vector3(38, 0, 0), "hr": Vector3(-0.12, 0.84, 0.98), "aim": Vector3(0, -0.33, 0.94), "hl": Vector3(0.74, 0.86, -0.36), "fl": Vector3(0.38, 0, 0.64), "fr": Vector3(-0.38, 0, -0.34)},
	{"t": 14, "aim": Vector3(0.11, -0.47, 0.87), "er": Vector3(-0.76, -0.33, -0.98), "hr": Vector3(-0.12, 0.83, 0.88), "out": 0.57},
	{"t": 17.0, "chestr": Vector3(50, 8, 4), "hip": Vector3(0, 0.7, 0.34), "jaw": 18.0, "out": 0.62, "aim": Vector3(0, -0.33, 0.94)},
	{"t": 28.0, "all": true}]
## Down on three limbs with the iron laid across its bowed back, all but still. Then the ground.
const HEW: Array = [
	{"t": 3.0, "aim": Vector3(-0.80, 0.02, 0.60)},
	{"t": 4, "aim": Vector3(-0.72, 0.24, 0.34), "er": Vector3(-0.26, -0.36, -1.13), "hr": Vector3(-0.69, 0.85, 0.18)},
	{"t": 6.0, "aim": Vector3(-0.72, 0.20, -0.66)},
	{"t": 9.0, "hard": true, "hip": Vector3(0, 0.60, -0.24), "hipr": Vector3(44, -8, 0), "chestr": Vector3(56, -20, -4), "neckr": Vector3(98, 24, 0), "look": Vector3(8, 4, 0), "jaw": 5.0, "hr": Vector3(-0.52, 1.16, -0.2), "aim": Vector3(0.8, 0.14, -0.58), "out": 0.66, "hl": Vector3(0.4, 0.12, 0.46), "fl": Vector3(0.42, 0, 0.22), "fr": Vector3(-0.46, 0, -0.34)},
	{"t": 14, "aim": Vector3(0.8, 0.13, -0.59), "hip": Vector3(0.02, 0.61, -0.23), "hr": Vector3(-0.49, 1.16, -0.27), "out": 0.95},
	{"t": 18, "aim": Vector3(0.8, 0.11, -0.6), "hip": Vector3(0.02, 0.56, -0.17), "hipr": Vector3(48, -20, 4), "hl": Vector3(0.43, 0.12, 0.49), "hr": Vector3(-0.78, 1.16, -0.15), "out": 0.54},
	{"t": 22.0, "hip": Vector3(0, 0.55, -0.28), "hipr": Vector3(46, -10, 0), "chestr": Vector3(59, -24, -5), "look": Vector3(2, 6, 4), "jaw": 9.0, "hr": Vector3(-0.52, 1.12, -0.24), "aim": Vector3(0.8, 0.1, -0.6), "hl": Vector3(0.4, 0.12, 0.42)},
	{"t": 25.5, "hip": Vector3(0, 1.16, 0.05), "hipr": Vector3(-8, -4, 0), "chestr": Vector3(-16, -14, 0), "neckr": Vector3(30, 14, 0), "look": Vector3(2, 0, 0), "jaw": 44.0, "hr": Vector3(-0.38, 2.02, 0.02), "aim": Vector3(0.05, 0.9, -0.42), "hl": Vector3(0.72, 1.4, 0.36), "fl": Vector3(0.34, 0.32, 0.3), "fr": Vector3(-0.34, 0.14, -0.1)},
	{"t": 27.2, "hr": Vector3(-0.25, 1.92, 0.6), "aim": Vector3(0, 0.86, 0.52), "er": Vector3(-0.05, -1.13, -0.55)},
	{"t": 30.0, "hard": true, "hip": Vector3(0, 0.66, 0.36), "hipr": Vector3(40, 4, 0), "chestr": Vector3(50, 8, 4), "neckr": Vector3(104, -6, 0), "look": Vector3(40, 0, 0), "jaw": 20.0, "hr": Vector3(-0.1, 0.76, 0.98), "aim": Vector3(0, -0.3, 0.95), "out": 0.66, "hl": Vector3(0.74, 0.92, -0.38), "fl": Vector3(0.42, 0, 0.66), "fr": Vector3(-0.42, 0, -0.3)},
	{"t": 36.0, "chestr": Vector3(46, 6, 4), "hr": Vector3(-0.11, 0.73, 1.12), "out": 0.55},
	{"t": 43.0, "chestr": Vector3(52, 8, 4), "jaw": 30.0, "hip": Vector3(0, 0.64, 0.34), "aim": Vector3(-0.1, -0.38, 0.92), "hr": Vector3(-0.11, 0.74, 1.08), "out": 0.49},
	{"t": 45, "er": Vector3(-0.55, 0.25, -1.45), "hr": Vector3(-0.19, 0.71, 0.97), "out": 0.66, "aim": Vector3(-0.21, -0.13, 0.96)},
	{"t": 50.0, "hr": Vector3(-0.52, 0.72, 0.56), "aim": Vector3(-0.34, -0.24, 0.91), "hip": Vector3(0, 0.78, 0.16), "chestr": Vector3(40, -10, 0), "out": 0.6},
	{"t": 62.0, "all": true}]
## Up on two legs, from over the shoulder, with all of its weight behind it.
const RAKE: Array = [
	{"t": 2.0, "hip": Vector3(-0.03, 0.92, -0.14), "hipr": Vector3(34, -10, 0), "chestr": Vector3(18, -20, -8), "neckr": Vector3(70, 16, 0), "look": Vector3(16, 8, 0), "jaw": 16.0, "hr": Vector3(-0.72, 0.98, 0.22), "hl": Vector3(0.42, 0.62, 0.56), "er": Vector3(-0.8, 0.25, -0.5)},
	{"t": 3.4, "chestr": Vector3(23, 4, 0), "hr": Vector3(-0.42, 0.92, 0.74)},
	{"t": 5.0, "hip": Vector3(0.04, 0.86, 0.20), "hipr": Vector3(38, 18, 0), "chestr": Vector3(28, 32, 8), "neckr": Vector3(76, -22, 0), "look": Vector3(16, -8, 0), "jaw": 32.0, "hr": Vector3(0.24, 0.70, 1.08), "hl": Vector3(0.56, 0.72, 0.10), "fr": Vector3(-0.32, 0, 0.44), "fl": Vector3(0.38, 0, -0.36), "er": Vector3(-0.8, 0.25, -0.5)},
	{"t": 8.0, "hr": Vector3(0.58, 0.54, 0.80), "chestr": Vector3(30, 38, 8)},
	{"t": 15.0, "all": true}]
const POUNCE: Array = [
	{"t": 4.0, "hip": Vector3(0, 0.62, -0.28), "hipr": Vector3(44, 0, 0), "chestr": Vector3(36, 0, 0), "neckr": Vector3(84, 0, 0), "look": Vector3(14, 0, 0), "hr": Vector3(-0.36, 0.20, 0.42), "hl": Vector3(0.36, 0.20, 0.42), "fl": Vector3(0.36, 0, -0.10), "fr": Vector3(-0.36, 0, -0.26)},
	{"t": 8.0, "hip": Vector3(0, 0.96, 0.0), "hipr": Vector3(60, 0, 0), "chestr": Vector3(6, 0, 0), "neckr": Vector3(66, 0, 0), "look": Vector3(6, 0, 0), "jaw": 30.0, "hr": Vector3(-0.42, 1.36, 1.05), "hl": Vector3(0.42, 1.36, 1.05), "fl": Vector3(0.22, 0.26, -1.0), "fr": Vector3(-0.24, 0.12, -1.1)},
	{"t": 13.0, "hip": Vector3(0, 1.0, 0.0), "hipr": Vector3(20, 0, 0), "chestr": Vector3(-10, 0, 0), "neckr": Vector3(48, 0, 0), "look": Vector3(26, 0, 0), "jaw": 42.0, "hr": Vector3(-0.86, 1.95, 0.30), "hl": Vector3(0.86, 1.95, 0.30), "fl": Vector3(0.30, 0.48, 0.16), "fr": Vector3(-0.30, 0.40, 0.06)},
	{"t": 17.0, "hard": true, "hip": Vector3(0, 0.72, 0.22), "hipr": Vector3(40, 0, 0), "chestr": Vector3(44, 0, 0), "neckr": Vector3(92, 0, 0), "look": Vector3(46, 0, 0), "jaw": 8.0, "hr": Vector3(-0.28, 0.72, 1.05), "hl": Vector3(0.28, 0.72, 1.05), "fl": Vector3(0.42, 0, 0.40), "fr": Vector3(-0.42, 0, 0.14)},
	{"t": 20.0, "chestr": Vector3(50, 0, 0), "look": Vector3(52, 0, 0), "hr": Vector3(-0.26, 0.62, 1.0), "hl": Vector3(0.26, 0.62, 1.0)},
	{"t": 23.0, "hard": true, "hip": Vector3(0, 0.94, 0.0), "chestr": Vector3(2, 12, 0), "neckr": Vector3(48, -20, 0), "look": Vector3(-10, -26, 20), "jaw": 36.0, "hr": Vector3(-1.0, 1.28, 0.28), "hl": Vector3(1.0, 1.34, 0.28)},
	{"t": 31.0, "all": true}]
## Twice round with its arms flung out, claws at the height of a throat; then it digs them in to stop. `spin` in degrees.
const REEL: Array = [
	{"t": 6.0, "spin": -58.0, "hip": Vector3(-0.04, 0.78, -0.22), "hipr": Vector3(26, -14, 0), "chestr": Vector3(38, -30, -8), "neckr": Vector3(80, 56, 0), "look": Vector3(16, 30, 0), "hr": Vector3(-0.62, 0.70, -0.40), "hl": Vector3(-0.10, 0.95, 0.60), "fl": Vector3(0.40, 0, 0.30), "fr": Vector3(-0.44, 0, -0.40)},
	{"t": 9.0, "spin": 30.0, "hip": Vector3(0, 0.98, 0.0), "hipr": Vector3(20, 0, 0), "chestr": Vector3(16, 10, -14), "neckr": Vector3(60, 0, 0), "look": Vector3(14, 0, 0), "jaw": 40.0, "hr": Vector3(-1.06, 1.16, 0.10), "hl": Vector3(1.06, 1.02, -0.10), "fl": Vector3(0.26, 0.06, 0.20), "fr": Vector3(-0.28, 0.20, -0.26)},
	{"t": 18.0, "spin": 360.0, "hip": Vector3(0, 1.10, 0.0), "chestr": Vector3(16, 10, 14), "fl": Vector3(0.28, 0.26, 0.10), "fr": Vector3(-0.26, 0.10, -0.10)},
	{"t": 28.0, "spin": 700.0, "hip": Vector3(0, 0.94, 0.0), "hipr": Vector3(22, 0, 0), "chestr": Vector3(18, 10, -10), "hr": Vector3(-1.06, 1.06, 0.10), "hl": Vector3(1.06, 1.06, -0.10), "fl": Vector3(0.40, 0.04, 0.26), "fr": Vector3(-0.42, 0.06, -0.30)},
	{"t": 31.0, "hard": true, "spin": 720.0, "hip": Vector3(0, 0.62, -0.12), "hipr": Vector3(38, 0, 0), "chestr": Vector3(42, 0, 0), "neckr": Vector3(78, 0, 0), "look": Vector3(8, 0, 0), "jaw": 24.0, "hr": Vector3(-0.70, 0.18, 0.56), "hl": Vector3(0.64, 0.18, 0.44), "fl": Vector3(0.50, 0, 0.22), "fr": Vector3(-0.48, 0, -0.44)},
	{"t": 37.0, "spin": 720.0, "hip": Vector3(0, 0.66, -0.08), "chestr": Vector3(38, 0, 0)},
	{"t": 46.0, "spin": 720.0, "all": true}]
## It is hit, goes down on its hands, looks up once more, and lies down on its side under the fork.
const SINKS: Array = [
	{"t": 9.0, "hard": true, "hip": Vector3(0.08, 1.06, -0.16), "hipr": Vector3(-6, 12, 8), "chestr": Vector3(-8, 14, 12), "neckr": Vector3(20, -20, 0), "look": Vector3(-30, -20, 14), "jaw": 38.0, "hr": Vector3(-0.90, 1.30, 0.20), "hl": Vector3(0.70, 1.00, 0.30)},
	{"t": 28.0, "hard": true, "hip": Vector3(0, 0.66, -0.20), "hipr": Vector3(44, 0, 4), "chestr": Vector3(46, -8, -6), "neckr": Vector3(100, 0, 0), "look": Vector3(56, 10, 0), "jaw": 12.0, "hr": Vector3(-0.44, 0.16, 0.52), "hl": Vector3(0.46, 0.16, 0.44), "fr": Vector3(-0.36, 0, -0.34)},
	{"t": 52.0, "hip": Vector3(0.02, 0.74, -0.18), "hipr": Vector3(36, 0, -3), "chestr": Vector3(30, 6, 4), "neckr": Vector3(36, -8, 0), "look": Vector3(-34, -8, -6), "jaw": 30.0, "hr": Vector3(-0.44, 0.16, 0.52), "hl": Vector3(0.46, 0.16, 0.44)},
	{"t": 80.0, "hard": true, "hip": Vector3(0.04, 0.27, -0.32), "hipr": Vector3(74, 0, 14), "chestr": Vector3(14, 0, 10), "neckr": Vector3(98, 14, 0), "look": Vector3(74, 20, 34), "jaw": 16.0, "hr": Vector3(-0.66, 0.10, 0.62), "hl": Vector3(0.52, 0.10, 0.92), "fl": Vector3(0.54, 0, -0.60), "fr": Vector3(-0.46, 0, -0.90)},
	{"t": 130.0, "hip": Vector3(0.04, 0.24, -0.32), "look": Vector3(80, 22, 40), "jaw": 20.0}, {"t": 400.0, "hip": Vector3(0.04, 0.24, -0.32)}]
## Which hand leaves a mark in the air, from which tick to which.
static var STROKES: Dictionary = {"claw_a": [["_r", 2, 8]], "claw_b": [["_l", 2, 8]], "leap": [["_r", 12, 17], ["_l", 12, 17]], "maul": [["_r", 20, 24], ["_l", 28, 32], ["_r", 36, 40]], "wheel": [["_r", 8, 31]]}
## Two ways to gallop. `beats`: when in the stride each foot lands (hind left, hind right, left hand, right hand). `long`: metres a
## stride, still and per metre a second. `curl`: degrees the back rounds as the hind legs come under and hollows as they push.
## `rock`: degrees it pitches, up over the hind legs and down over the hands. `leap`: metres it rises when nothing touches the ground.
const GALLOPS: Dictionary = {
	"lope": {"beats": [0.0, 0.12, 0.38, 0.50], "long": Vector2(1.5, 0.22), "curl": 20.0, "rock": 7.0, "leap": 0.055, "reach": 0.42, "near": 0.33, "nod": 11.0, "fling": Vector2(0.16, 0.16)},
	"bound": {"beats": [0.0, 0.09, 0.44, 0.54], "long": Vector2(1.6, 0.27), "curl": 30.0, "rock": 10.0, "leap": 0.10, "reach": 0.45, "near": 0.40, "nod": 15.0, "fling": Vector2(0.26, 0.26)}}
static var FORKED: Dictionary = {"reave_a": Vector2i(6, 15), "reave_b": Vector2i(6, 15), "reave_c": Vector2i(6, 12), "hew": Vector2i(24, 32)}   # moves made with the fork, and from when to when it cuts
static var CARRIES: Dictionary = {}   # moves in which its hand lays the iron on its back (z < 0) or takes it from there: from which tick to which it changes hold
const OUT: float = 0.18         # galloping, the knees pass outside the arms by so much
const LONG: float = 0.40        # and the waist, drawn in while it stands, lets go
const IN: float = 0.05
const SWIVELS: float = 0.42   # how far an elbow goes round in a tick while one move gives way to another
const TAIL: Array = [0.13, 0.14, 0.15, 0.15, 0.15, 0.14, 0.13, 0.12, 0.10]
const GIVE: Vector2 = Vector2(5.5, 0.028)   # landing on its hands: degrees the breast sinks, metres the heel of the hand does
const RESTS: Array[float] = [0.024, 0.021, 0.004]   # how high the end of each joint of a finger lies when the hand stands
const HIGH: float = 0.10       # how steeply a link of the tail may point up before it is held back
const LAG: int = 3             # ticks each link of the tail comes after the one before
const PALM: float = 40.0       # degrees a hand that stands may be turned against the chest
const LEAN: Vector2 = Vector2(7.0, 13.0)
const DROPS: float = 4.6        # metres a second at which two legs are no longer enough
const STANDS: float = 3.0       # and at which it gets up again

const MANE: Color = Color(0.206, 0.182, 0.188)

## Up out of the crouch as the last of the man goes, then the howl, thrown open.
const RISE: Dictionary = {
	"hip": [[0, Vector3(0, 0.80, -0.10)], [90, Vector3(0, 0.78, -0.10)], [94, Vector3(0, 0.92, -0.10), true], [104, Vector3(0, 0.80, -0.10)], [120, Vector3(0, 0.66, -0.12)], [128, Vector3(0, 1.17, 0.02), true], [162, Vector3(0, 1.15, 0.02)], [180, Vector3(0, 0.98, -0.05)], [198, Vector3(0, 1.045, -0.05)]],
	"hipr": [[0, Vector3(34, 0, 0)], [104, Vector3(36, 0, 0)], [120, Vector3(46, 0, 0)], [128, Vector3(-10, 0, 0), true], [162, Vector3(-8, 0, 0)], [198, Vector3(10, 0, 0)]],
	"chestr": [[0, Vector3(38, 0, 0)], [90, Vector3(42, 0, 0)], [94, Vector3(12, 8, 10), true], [104, Vector3(40, 0, 0)], [120, Vector3(48, 0, 0)], [128, Vector3(-14, 0, 0), true], [162, Vector3(-10, 0, 0)], [182, Vector3(36, 0, 0)], [198, Vector3(30, 0, 0)]],
	"neckr": [[0, Vector3(104, 0, 0)], [104, Vector3(104, 0, 0)], [120, Vector3(120, 0, 0)], [128, Vector3(6, 0, 0), true], [162, Vector3(4, 0, 0)], [182, Vector3(80, 0, 0)], [198, Vector3(72, 0, 0)]],
	"look": [[0, Vector3(56, 0, 0)], [102, Vector3(56, 0, 0)], [106, Vector3(4, -18, -14), true], [120, Vector3(70, 0, 0)], [128, Vector3(-66, 0, 0), true], [146, Vector3(-60, 6, 4)], [162, Vector3(-68, 0, 0)], [182, Vector3(24, 0, 0)], [198, Vector3(31, 0, 0)]],
	"jaw": [[0, 4.0], [104, 6.0], [106, 34.0, true], [120, 5.0], [128, 38.0, true], [158, 40.0], [176, 8.0], [198, 9.0]], "heat": [[0, 1.7]],
	"hl": [[0, Vector3(0.50, 0.40, 0.46)], [120, Vector3(0.44, 0.34, 0.44)], [129, Vector3(1.00, 1.46, -0.14), true], [162, Vector3(0.96, 1.38, -0.12)], [198, Vector3(0.560, 0.775, 0.30)]], "hr": [[0, Vector3(-0.50, 0.40, 0.46)], [120, Vector3(-0.44, 0.34, 0.44)], [129, Vector3(-1.00, 1.46, -0.14), true], [162, Vector3(-0.96, 1.38, -0.12)], [198, Vector3(-0.560, 0.775, 0.30)]],
	"fl": [[0, Vector3(0.36, 0, 0.10)], [198, Vector3(0.40, 0, 0.02)]], "fr": [[0, Vector3(-0.36, 0, -0.10)], [198, Vector3(-0.40, 0, 0.02)]], "rl": [[0, 0.0]], "rr": [[0, 0.0]]}
## The same with a last moment of its own (BodyChange.refined): the howl breaks off, it sinks, and then the head comes up.
const RISE_LATE: Dictionary = {
	"hip": [[0, Vector3(0, 0.80, -0.10)], [90, Vector3(0, 0.78, -0.10)], [94, Vector3(0, 0.92, -0.10), true], [104, Vector3(0, 0.80, -0.10)], [120, Vector3(0, 0.66, -0.12)], [128, Vector3(0, 1.17, 0.02), true], [154, Vector3(0, 1.15, 0.02)], [164, Vector3(0, 0.92, -0.08)], [170, Vector3(0, 0.90, -0.08)], [178, Vector3(0, 1.00, -0.05), true], [198, Vector3(0, 1.045, -0.05)]],
	"hipr": [[0, Vector3(34, 0, 0)], [104, Vector3(36, 0, 0)], [120, Vector3(46, 0, 0)], [128, Vector3(-10, 0, 0), true], [154, Vector3(-8, 0, 0)], [166, Vector3(18, 0, 0)], [198, Vector3(10, 0, 0)]],
	"chestr": [[0, Vector3(38, 0, 0)], [90, Vector3(42, 0, 0)], [94, Vector3(12, 8, 10), true], [104, Vector3(40, 0, 0)], [120, Vector3(48, 0, 0)], [128, Vector3(-14, 0, 0), true], [154, Vector3(-10, 0, 0)], [164, Vector3(44, 0, 0)], [170, Vector3(47, 4, 0)], [178, Vector3(26, 0, 0), true], [198, Vector3(30, 0, 0)]],
	"neckr": [[0, Vector3(104, 0, 0)], [104, Vector3(104, 0, 0)], [120, Vector3(120, 0, 0)], [128, Vector3(6, 0, 0), true], [154, Vector3(4, 0, 0)], [164, Vector3(98, 0, 0)], [170, Vector3(104, 0, 0)], [178, Vector3(66, 0, 0), true], [198, Vector3(72, 0, 0)]],
	"look": [[0, Vector3(56, 0, 0)], [102, Vector3(56, 0, 0)], [106, Vector3(4, -18, -14), true], [120, Vector3(70, 0, 0)], [128, Vector3(-66, 0, 0), true], [146, Vector3(-60, 6, 4)], [154, Vector3(-68, 0, 0)], [164, Vector3(58, 0, 0)], [170, Vector3(64, 0, 0)], [178, Vector3(4, 0, 0), true], [188, Vector3(8, 0, 0)], [198, Vector3(31, 0, 0)]],
	"jaw": [[0, 4.0], [104, 6.0], [106, 34.0, true], [120, 5.0], [128, 38.0, true], [152, 40.0], [164, 12.0], [170, 16.0], [178, 24.0, true], [198, 9.0]], "heat": [[0, 1.7]],
	"hl": [[0, Vector3(0.50, 0.40, 0.46)], [120, Vector3(0.44, 0.34, 0.44)], [129, Vector3(1.00, 1.46, -0.14), true], [154, Vector3(0.96, 1.38, -0.12)], [178, Vector3(0.62, 0.70, 0.30)], [198, Vector3(0.560, 0.775, 0.30)]], "hr": [[0, Vector3(-0.50, 0.40, 0.46)], [120, Vector3(-0.44, 0.34, 0.44)], [129, Vector3(-1.00, 1.46, -0.14), true], [154, Vector3(-0.96, 1.38, -0.12)], [178, Vector3(-0.62, 0.70, 0.30)], [198, Vector3(-0.560, 0.775, 0.30)]],
	"fl": [[0, Vector3(0.36, 0, 0.10)], [198, Vector3(0.40, 0, 0.02)]], "fr": [[0, Vector3(-0.36, 0, -0.10)], [198, Vector3(-0.40, 0, 0.02)]], "rl": [[0, 0.0]], "rr": [[0, 0.0]]}
const FOLD: Dictionary = {
	"hip": [[0, Vector3(0, 1.045, -0.05)], [16, Vector3(0, 1.10, 0.0)], [34, Vector3(0, 0.84, -0.10), true], [104, Vector3(0, 0.78, -0.10)]],
	"hipr": [[0, Vector3(10, 0, 0)], [16, Vector3(-6, 0, 0)], [34, Vector3(34, 0, 0), true], [104, Vector3(36, 0, 0)]], "chestr": [[0, Vector3(30, 0, 0)], [16, Vector3(-6, 0, 0)], [34, Vector3(42, 0, 0), true], [104, Vector3(40, 0, 0)]],
	"neckr": [[0, Vector3(72, 0, 0)], [16, Vector3(12, 0, 0)], [34, Vector3(104, 0, 0), true]], "look": [[0, Vector3(31, 0, 0)], [16, Vector3(-58, 0, 0)], [34, Vector3(56, 0, 0), true]], "jaw": [[0, 9.0], [16, 38.0], [34, 4.0]], "heat": [[0, 1.7]],
	"hl": [[0, Vector3(0.560, 0.775, 0.30)], [16, Vector3(0.90, 1.20, 0.0)], [34, Vector3(0.48, 0.40, 0.46), true]], "hr": [[0, Vector3(-0.560, 0.775, 0.30)], [16, Vector3(-0.90, 1.20, 0.0)], [34, Vector3(-0.48, 0.40, 0.46), true]],
	"fl": [[0, Vector3(0.40, 0, 0.02)]], "fr": [[0, Vector3(-0.40, 0, 0.02)]], "rl": [[0, 0.0]], "rr": [[0, 0.0]]}

var _ball: Tether = Tether.new([0.036, 0.036, 0.036, 0.036, 0.036, 0.036, 0.036, 0.036], 0.15)
var _links_at: Array[MeshInstance3D] = []
var _guard: MeshInstance3D
var _waist: MeshInstance3D
var _wake: Array = []            # how the pelvis has been turned, the latest first
var _level_at: float = 0.0
var _was_at: Vector3
var _pace: Vector3
var _tail: Tether = Tether.new(TAIL, 0.42)
var _joints: Array[MeshInstance3D] = []
var lash: float = 0.0            # radians the change throws the tail to one side
var pinned: float = 0.0          # 0 to 1: its ears laid back, by pain or by the howl
var _ears: Array = []            # [node, side, where it turns]
var _lay: Vector2                # how far back they lie, and how fast
var _nod: Basis
var _grown: float = 1.0        # the tail comes out of it when the man goes
var gallop: Dictionary = GALLOPS[Args.get_value("gallop", "lope")]
## Standing, with nothing to kill yet. It takes the wind, twice; listens to one side; stretches its back like a dog that has
## slept; and turns the claws of its free hand over.
const NOTHING: Dictionary = {"hip": Vector3.ZERO, "hipr": Vector3.ZERO, "chestr": Vector3.ZERO, "neckr": Vector3.ZERO, "look": Vector3.ZERO, "jaw": 0.0, "hl": Vector3.ZERO, "hr": Vector3.ZERO}
const WHIMS: Array = [
	[{"t": 34.0, "neckr": Vector3(-34, 8, 0), "look": Vector3(-52, 10, 0), "chestr": Vector3(-6, 0, 0), "jaw": -11.0}, {"t": 48.0, "look": Vector3(-57, 10, 0), "neckr": Vector3(-37, 8, 0)}, {"t": 58.0, "look": Vector3(-51, 11, 0), "neckr": Vector3(-34, 9, 0)}, {"t": 70.0, "look": Vector3(-58, 14, 0), "neckr": Vector3(-38, 11, 0)}, {"t": 104.0, "look": Vector3(-50, 16, 0), "neckr": Vector3(-33, 12, 0), "jaw": -9.0, "chestr": Vector3(-5, 2, 0)}, {"t": 150.0, "all": true}],
	[{"t": 24.0, "neckr": Vector3(-14, -26, 0), "look": Vector3(-24, -46, 0), "chestr": Vector3(-3, -6, 0), "jaw": -10.0}, {"t": 96.0, "neckr": Vector3(-15, -28, 0), "look": Vector3(-25, -50, 9), "chestr": Vector3(-3, -7, 0), "jaw": -10.0}, {"t": 138.0, "all": true}],
	[{"t": 40.0, "hip": Vector3(0, 0.03, -0.06), "hipr": Vector3(-5, 0, 0), "chestr": Vector3(-20, 0, 0), "neckr": Vector3(-22, 0, 0), "look": Vector3(-18, 0, 0), "hl": Vector3(0.05, 0.10, -0.20)}, {"t": 66.0, "hip": Vector3(0, 0.035, -0.07), "chestr": Vector3(-23, 0, 0), "neckr": Vector3(-24, 0, 0), "look": Vector3(-24, 0, 0), "jaw": 17.0, "hl": Vector3(0.06, 0.11, -0.22)}, {"t": 104.0, "hip": Vector3(0, -0.035, 0.02), "chestr": Vector3(5, 0, 0), "neckr": Vector3(4, 0, 0), "look": Vector3(3, 0, 0), "jaw": -6.0}, {"t": 146.0, "all": true}],
	[{"t": 30.0, "hl": Vector3(-0.06, 0.20, 0.16), "chestr": Vector3(-2, 5, 0), "neckr": Vector3(-4, 6, 0), "look": Vector3(4, 14, 0)}, {"t": 74.0, "hl": Vector3(-0.08, 0.22, 0.17), "look": Vector3(6, 16, 5), "neckr": Vector3(-4, 7, 0), "jaw": -6.0}, {"t": 116.0, "all": true}]]

var whim: Whim = Whim.new(NOTHING, WHIMS, Vector2(330, 720))
var prowl: Stride = Stride.new("_wolf")
const QUIET: Array[String] = ["die", "rise", "fold"]      # moves that are no effort
var burden: Burden = Burden.new()
var _elbow_at: Dictionary = {}   # side -> where its elbow points, in its own space
var _poise: float = 1.0
var _over: Quaternion = Quaternion.IDENTITY   # from its back into its hand
var _quick: float = 0.0     # how much of a run it is, for all but the feet
var armed: float = 0.0      # 0 the fork is across its back, 1 it is in its hand
var fork: Transform3D       # where it is; its points are at -y
var _hands: Array[Mesh] = []   # the right one open, and shut round the pole
var _way: Vector3 = Vector3.DOWN
var _hangs: Vector3 = Vector3.DOWN   # the same before it was turned out of its own legs
const GAPS: Array[String] = ["hip", "hipr", "chestr", "neckr", "look", "hr", "hl", "aim", "out", "both"]   # what the look ahead minds
var _poses: Array = []               # the pose now and in a moment (Clearance.LOOKS), and in each
var _trunks: Array = []              # its chest
var _runs: float = 0.0          # metres a wall has pushed the pole through its hand, still to come back after a blow
var _grips: Dictionary = {}    # the pose as it is drawn now: where the pole is held and pointed
var fury: float = 0.0       # 0 it stalks and has itself in hand, 1 it fights and something else has
var _jolt: Vector2          # a twitch, only in that fury, and how fast it goes
var _jolt_at: int = 60
var turning: Turning = Turning.new()
var _palms: Vector2                  # degrees each hand on the ground still points another way than the wolf
var vault: Vault             # the leap being tried, as the rules have it (KnightsView); null: it leaps as it did
var bound: Bound
var _leapt: bool = false
var _loose: float = 0.0      # 1 in a leap and just after
var _was_here: Transform3D
var prone: float = 0.0      # 0 up on two legs, 1 down on four
var _sunk: float = 0.0
const FLIES: float = 0.15    # metres over the ground
var _leans: bool = false    # its hands carry it
var _lets: float = 0.0      # 1 when they have just left the ground, falling to 0
var _left: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]      # and from where
var _at: float = 0.0        # the tick of the move it is in
var _spun: float = 0.0
var wary: int = 0           # ticks it still keeps its hands free: set by whoever has just seen it fight
var _down: bool = false
var _fast: int = 0
var _him: HeroReeve          # only asked for his shapes


func _measure() -> void:
	four = false
	burden.gives = 0.70      # it does not stop its own blows: they stop it
	burden.most = 10.0
	burden.costs = 0.0105
	burden.rests = 0.0042
	burden.heaves = Vector3(12.0, 0.050, -0.022)      # its hips give what the chest takes, and the head is left where it is
	burden.slumps = Vector3(14.0, -8.0, -10.0)
	burden.drawn = 0.045
	turning.ball = Vector2(claws_at, 7.0)
	turning.most = LEAN
	_him = HeroReeve.new()
	_him._measure()
	tone = _him.tone.duplicate()
	tone.merge({"pelt": MANE, "bone": Color(0.600, 0.520, 0.455)})
	legs = Vector2(0.44, 0.43)
	hock = 0.46
	hock_lean = 31.0
	arms = Vector2(0.485, 0.425)
	fists = 0.24
	toes = 0.20
	gives = 0.45
	ankles = Vector3(0, 0.40, -0.24)
	clear = Clearance.new(Anatomy.WOLF)
	shoulders = Vector3(0.245, 0.350, 0.010)
	neck = Vector3(0, 0.455, 0.020)
	neck_long = 0.250
	spine = 0.215
	hip_wide = 0.135
	stand = {"spin": 0.0, "hip": Vector3(0, 1.045, -0.05), "hipr": Vector3(10, 0, 0), "chestr": Vector3(30, 0, 0), "neckr": Vector3(72, 0, 0), "look": Vector3(31, 0, 0), "jaw": 9.0,
		"hl": Vector3(0.560, 0.775, 0.30), "hr": Vector3(-0.560, 0.775, 0.30), "fl": Vector3(0.40, 0, 0.02), "fr": Vector3(-0.40, 0, 0.02),
		"aim": Vector3(-0.36, -0.48, 0.80), "out": RUNS, "er": Vector3(-0.45, 0.05, -1.0), "el": Vector3(0.45, 0.05, -1.0)}

	rest = BASE.merged(stand, true)
	moves = {"claw_a": Keyed.new(rest, RAKE), "claw_b": Keyed.new(rest, Keyed.mirrored(RAKE)), "leap": Pounce.of(rest), "maul": Keyed.new(rest, _hangs_on()), "wheel": Keyed.new(rest, REEL),
		"reave_a": _led(rest, REAVE_A), "reave_b": _led(rest, REAVE_B), "reave_c": _led(rest, REAVE_C), "hew": _led(rest, HEW, 27.0), "die": Keyed.new(rest, SINKS), "rise": HeroPierced._lined(RISE_LATE if BodyChange.refined else RISE), "fold": HeroPierced._lined(FOLD)}
	_tones(Color(1.0, 0.93, 0.90), Color(0.66, 0.15, 0.20), Color(0.17, 0.05, 0.09))


## Each part on its own time. Only what comes down on the ground stops dead, and only what leads nothing.
static func _led(from: Dictionary, keys: Array, since: float = 5.0) -> Keyed:
	var out: Array = []
	for k: Dictionary in keys:
		var together := {"t": k["t"], "hard": k.get("hard", false)}
		for channel: String in k:
			if LEADS.has(channel) and float(k["t"]) > since:      # it gathers all at once
				out.append({"t": maxf(0.5, float(k["t"]) + float(LEADS[channel])), channel: k[channel]})
			elif channel not in ["t", "hard"]:
				together[channel] = k[channel]
		out.append(together)
	return Keyed.new(from, out)


## On something too big to bring down at once: its feet in it, one hand and then the other.
static func _hangs_on() -> Array:
	var keys: Array = POUNCE.slice(0, 3)
	var hold := {"hip": Vector3(0, 0.86, 0.02), "hipr": Vector3(12, 0, 0), "chestr": Vector3(22, 0, 0), "neckr": Vector3(66, 0, 0), "look": Vector3(26, 0, 0), "jaw": 24.0, "hr": Vector3(-0.42, 1.52, 0.78), "hl": Vector3(0.42, 1.52, 0.78), "fl": Vector3(0.40, 0.26, 0.44), "fr": Vector3(-0.40, 0.12, 0.44)}
	keys.append(hold.merged({"t": 17.0, "hard": true}))
	for i: int in 3:
		var s := 1.0 if i % 2 == 0 else -1.0
		var t := 23.0 + 8.0 * i
		var hand := "hr" if s > 0.0 else "hl"
		keys.append(hold.merged({"t": t - 4.0, "chestr": Vector3(-14, -28.0 * s, 0), "neckr": Vector3(30, 14.0 * s, 0), "look": Vector3(-14, 8.0 * s, 0), "jaw": 40.0, hand: Vector3(-0.76 * s, 2.12, 0.06)}, true))
		keys.append(hold.merged({"t": t, "hard": true, "hip": Vector3(0, 0.84, 0.14), "chestr": Vector3(34, 28.0 * s, 0), "neckr": Vector3(86, -12.0 * s, 0), "look": Vector3(48, -8.0 * s, 16.0 * s), "jaw": 6.0, hand: Vector3(0.22 * s, 1.10, 0.92)}, true))
	keys.append(hold.merged({"t": 45.0, "hip": Vector3(0, 0.74, 0.10)}, true))
	keys.append({"t": 50.0, "hip": Vector3(0, 1.05, -0.16), "hipr": Vector3(-20, 0, 0), "chestr": Vector3(-8, 0, 0), "neckr": Vector3(50, 0, 0), "look": Vector3(20, 0, 0), "hr": Vector3(-0.90, 1.40, 0.30), "hl": Vector3(0.90, 1.40, 0.30), "fl": Vector3(0.28, 0.32, 0.46), "fr": Vector3(-0.28, 0.28, 0.36)})
	keys.append({"t": 56.0, "hard": true, "hip": Vector3(0, 0.64, -0.18), "hipr": Vector3(38, 0, 0), "chestr": Vector3(40, 0, 0), "neckr": Vector3(80, 0, 0), "look": Vector3(10, 0, 0), "hr": Vector3(-0.44, 0.18, 0.56), "hl": Vector3(0.44, 0.18, 0.56), "fl": Vector3(0.42, 0, 0.06), "fr": Vector3(-0.42, 0, -0.30)})
	keys.append({"t": 60.0, "all": true})
	return keys


func _walks_on() -> Array:
	return ["fl", "fr", "hl", "hr"]


func _on_hands() -> Dictionary:
	var out := {}
	var pose := moves.get(_doing) as ArtPose
	for hand: String in ["hl", "hr"]:
		out[hand] = bound.palm if _doing == "vault" else 1.0 if _leans and _doing == "" else pose.rests(hand, _at) if pose != null else 0.0
	return out


func _flat_out() -> float:
	return smoothstep(0.0, 1.0, prone) if _leans and _doing in ["", "vault"] else 0.0


# --- on the move ---------------------------------------------------------------------------------------

func tick(move: String, t: float, speed: float, floor_y: float) -> void:
	_at = t
	var pace := Vector3(going.x, 0, going.z).length() if going != Vector3.ZERO else speed
	wary = maxi(0, wary - 1)
	var busy := moves.has(move)
	var leaping := vault != null and vault.busy() and not busy and dashing <= 0.0
	var flies := not leaping and not busy and dashing <= 0.0 and global_position.y - floor_y > FLIES    # with nothing under it, it neither goes down on its hands nor pushes off them
	_fast = _fast + 1 if pace > DROPS and not busy and not flies and wary == 0 else 0
	if _fast > 7:
		_down = true
	elif pace < STANDS and not flies or busy:
		_down = false
	if not flies or _leans:
		prone = move_toward(prone, 1.0 if _down else 0.0, 0.10 if busy else 1.0 / 17.0 if _down else 1.0 / 24.0)
	if move == "leap":      # it comes down on its hands, and is only half up when that is over: standing it gets up from there, running it goes on
		prone = move_toward(prone, Pounce.prone(t), 0.16)
		_fast = 7
	_loose = move_toward(_loose, 1.0 if leaping else 0.0, 0.2 if leaping else 0.07)
	belly = _loose
	if leaping:      # it is on four legs, or is going down on them
		prone = move_toward(prone, 1.0, 0.16)
		_down = true
		_fast = 8
	spine = lerpf(0.215, LONG, smoothstep(0.0, 1.0, prone))
	var free := busy and not FORKED.has(move) or _down or prone > 0.45 or dashing > 0.0
	var armed_was := armed
	armed = move_toward(armed, 0.0 if free or bare else 1.0, 1.0 / (8.0 if busy else 10.0))
	if CARRIES.has(move):
		var when: Vector3 = CARRIES[move]
		var k := clampf((t - when.x) / (when.y - when.x), 0.0, 1.0)
		armed = minf(armed_was, 1.0 - k) if when.z < 0.0 else k
	var shut := armed > 0.55
	(_parts["fist_r"] as MeshInstance3D).mesh = _hands[1 if shut else 0]
	for one: Node3D in _digits["_r"]:
		one.visible = not shut
	_poise = move_toward(_poise, 0.0 if busy else 1.0, 1.0 / 9.0)   # taken up and let go over a moment: a head does not snap into place
	steady = smoothstep(0.0, 1.0, armed) * (1.0 - prone) * smoothstep(0.0, 1.0, _poise) * (1.0 - whim.busy())
	fury = move_toward(fury, 1.0 if wary > 0 else 0.0, 1.0 / 40.0)
	_twitch()
	gait.active = 4 if prone > (0.35 if _down else 0.86) or leaping else 2
	if busy or dashing > 0.0:
		_lets = 0.0
		_leans = false
	_spun = float((moves[move] as Keyed).at(t)["spin"]) if move == "wheel" else wrapf(_spun, -180.0, 180.0) * 0.72
	if absf(_spun) > 0.1:
		global_basis = global_basis * Basis(Vector3.UP, deg_to_rad(_spun))
	super(move, t, speed, floor_y)
	_was_here = global_transform
	if FORKED.has(move) and t >= FORKED[move].x and t <= FORKED[move].y:
		if t <= FORKED[move].x:
			_trail.clear()
		var tip := fork.origin - fork.basis.y.normalized() * (POINTS + 0.10)
		_stroke(tip, fork.basis.y.normalized() * 0.30, fork.origin, 9)
	var claw := ""
	for one: Array in STROKES.get(move, []):
		if t >= one[1] and t <= one[2]:
			claw = one[0]
	if claw != "":
		var hand: Transform3D = _parts["fist" + claw].global_transform
		_stroke(hand * Vector3(0, -0.40, 0.09), hand.basis.x * 0.17, hand * Vector3(0, -0.05, 0), 13 if move == "wheel" else 8)


## Slowly it stalks: low, on two bent legs, the arms hanging and the head still. Fast it throws itself down on its hands and
## gallops, and when it slows it pushes off the ground and is up again.
func _walk(p: Dictionary) -> void:
	var here := global_transform
	if _between() == "vault" and not _last.is_empty():
		_leaps(p, here)
		return
	if _leapt:
		_leapt = false
		if _doing == "vault":
			bound.hands_over(gait)
	var speed := Vector3(going.x, 0, going.z).length()
	var run := gait.running(speed)
	var on := smoothstep(0.0, 1.0, prone)
	var bent := smoothstep(0.0, 1.0, armed) * (1.0 - on)
	for one: String in BOWED:
		p[one] = lerp(p[one], BOWED[one], bent)
	var upright := p.duplicate()
	for one: String in PRONE:
		p[one] = lerp(p[one], PRONE[one], on)
	gait.length = prowl.pair("long").lerp(gallop["long"], on)
	gait.share = prowl.pair("stance").lerp(Vector2(0.60, 0.30), on)
	gait.lift = prowl.pair("lift").lerp(Vector2(0.10, 0.12), on)
	var off := smoothstep(0.3, 1.4, speed) * (1.0 - on)
	tuck = on
	splay = lerpf(0.12, OUT, on)
	gait.lift.y = lerpf(gait.lift.y, 0.10, (1.0 - on) * smoothstep(2.5, DROPS, speed))   # about to go down on its hands it does not prance
	gait.push = Vector2.ONE * lerpf(46.0, 14.0, (1.0 - on) * smoothstep(2.5, DROPS, speed))
	gait.toss = lerpf(6.0, 30.0, on)
	gait.swing = lerpf(27.0, 20.0, on)
	gait.strike = Vector2(-5.0, -8.0).lerp(Vector2(-6.0, -6.0), on)
	gait.reach = lerpf(0.56, gallop["reach"], on)
	gait.near = gallop["near"]
	gait.fold = 0.14 * on
	gait.fling = gallop["fling"] * on * run
	if _leans != (gait.active == 4):
		_leans = not _leans
		_lets = 1.0
		for i: int in 2:
			_left[i] = _last[["hl", "hr"][i]] if not _last.is_empty() else p[["hl", "hr"][i]]
			var hand := gait.feet[i + 2]     # it goes to the ground from wherever it is
			hand.at = here * _left[i]
			hand.from = hand.at
			hand.down = false
			hand.air = 0.0
			hand.goal = Vector3.INF
	_lets = move_toward(_lets, 0.0, 1.0 / 16.0)
	var beats: Array = gallop["beats"]
	gait.beats = [beats[0], lerpf(0.5, beats[1], on), beats[2], beats[3]]
	var near_line := Vector3(lerpf(1.0, prowl.of("wide", run), off), 1, 1)
	var after := Vector3(0, 0, -prowl.of("behind", run) * off)
	var homes: Array = [p["fl"] * near_line + after, p["fr"] * near_line + after, PRONE["hl"], PRONE["hr"]]
	var lagged := turning.hips
	turning.turn(_time, atan2(here.basis.z.x, here.basis.z.z), going)
	_calm = _calm.rotated(Vector3.UP, deg_to_rad(turning.swung))
	for i: int in 2:      # the hind legs hang from a rump that is still coming round
		homes[i] = (homes[i] as Vector3).rotated(Vector3.UP, deg_to_rad(turning.hips * on))
	gait.rump = deg_to_rad(turning.by + (turning.hips - lagged) * on)
	gait.tick(here, going, homes, _time <= 1)
	var back := here.affine_inverse()
	p["fl"] = back * gait.feet[0].at
	p["fr"] = back * gait.feet[1].at
	p["rl"] = gait.feet[0].roll
	p["rr"] = gait.feet[1].roll
	if gait.landed > 0.99:
		_spring.y -= lerpf(0.004, 0.010, run)
	_spring.y += -_spring.x * 0.045 - _spring.y * 0.16
	_spring.x += _spring.y
	_run = move_toward(_run, smoothstep(0.3, 1.8, speed), 0.12)   # its feet stop at once, the rest of it a moment later
	_quick = move_toward(_quick, run, 0.10)
	run = _quick
	p["hl"] = upright["hl"]
	p["hr"] = upright["hr"]
	_on_two(p, _run * (1.0 - on), run)
	_on_four(p, _run * on, run)
	_lurch(p, bent, run)
	whim.tick(speed < 0.2 and prone < 0.05 and dashing <= 0.0 and struck <= 0.0, wary == 0)
	whim.lay_on(p)
	_come_round(p, homes, on)
	p["hip"] += Vector3(0, 0.10 * sin(PI * on) * (1.0 if not _down else 0.5), 0)   # it rises off its hands, and dives onto them
	for i: int in 2:
		var one: String = ["hl", "hr"][i]
		p[one] = back * gait.feet[i + 2].at if _leans else (p[one] as Vector3).lerp(_left[i], smoothstep(0.0, 1.0, _lets))
		p["rh" + one[1]] = gait.feet[i + 2].roll * on
	var sinks := maxf(_gives(0), _gives(1)) * _run * on    # the elbows take it: the breast comes down between them, and the head does not go with it
	if bound != null:
		bound.tick(p)
	_sunk = lerpf(_sunk, sinks, 0.45)
	p["chestr"] += Vector3(GIVE.x * _sunk, 0, 0)
	p["neckr"] -= Vector3(GIVE.x * 0.8 * _sunk, 0, 0)


func _between() -> String:
	return "vault" if vault != null and vault.busy() else ""


func _takes(now: String) -> float:
	return 9.0 if now == "vault" else super(now)


func _stands_by_itself(now: String) -> Array:
	return ["fl", "fr", "hl", "hr", "rl", "rr", "rhl", "rhr"] if now == "vault" or _doing == "vault" else []


## In the air and just before and after (Vault, Bound). Its limbs go from where they were, and the gallop has them back where the leap leaves them.
func _leaps(p: Dictionary, here: Transform3D) -> void:
	if bound == null or bound.way != vault.way:
		bound = Bound.new(vault.way, rest.merged(PRONE, true))
	_leapt = true
	tuck = 1.0
	splay = OUT
	_lets = 0.0
	_leans = true
	_run = move_toward(_run, 1.0, 0.12)
	_quick = move_toward(_quick, 1.0, 0.10)
	_spring = Vector2.ZERO
	var was := _was_here if _was_here != Transform3D() and _was_here.origin.distance_to(here.origin) < 3.0 else here
	turning.turn(_time, atan2(here.basis.z.x, here.basis.z.z), going)
	_calm = _calm.rotated(Vector3.UP, deg_to_rad(turning.swung))
	_palms = Vector2.ZERO
	bound.going(going)
	bound.draw(p, here, vault, gait, _last, was)
	gait.landed = 1.0 if vault.s >= 2.0 and vault.s < 2.2 else 0.0


func wants(yaw: float) -> void:
	turning.look = yaw


## Head, shoulders, rump, and the tail after them (Turning). What it holds comes round with its chest; a hand that stands on the ground stays
## as it was put down until it is lifted.
func _come_round(p: Dictionary, homes: Array, on: float) -> void:
	turning.down = on
	turning.lay_on(p, global_transform, going, gait, homes, gait.span.y)
	if _leans:
		gait.keep_apart(global_basis * _turn(Vector3(0, turning.chest, 0)), homes, 2)
	var by := _turn(Vector3(0, turning.chest * (1.0 - on), 0))
	for key: String in ["hr", "hl", "aim", "er", "el"]:
		p[key] = by * (p[key] as Vector3)
	if passage.busy():
		passage.turned(_turn(Vector3(0, turning.swung * (1.0 - on), 0)), ["hr", "hl", "aim", "er", "el"])
	for i: int in 2:
		var now := _palms[i] - turning.by
		_palms[i] = clampf(now, turning.chest - PALM, turning.chest + PALM) if _leans and gait.feet[i + 2].down else lerpf(_palms[i], 0.0, Turning.SWINGS)


## How far a hand gives under the weight that has just come onto it: at once, and slowly back. 0 to 1.
func _gives(i: int) -> float:
	var foot := gait.feet[i + 2]
	return smoothstep(0.0, 0.22, foot.spent) * (1.0 - smoothstep(0.30, 0.85, foot.spent)) if foot.down and _leans and gait.going else 0.0


## Every step is put down with care, near its own line: hips over the foot that carries, the back a moment after them, the
## shoulder blades sliding with the arms, and the head where it was. Keyed poses, as the man's (Stride).
func _on_two(p: Dictionary, k: float, run: float) -> void:
	if k <= 0.0:
		return
	var ph := gait.phase
	var late: float = prowl.own["late"]
	p["hip"] += Vector3(prowl.side("x", ph, run), prowl.both("y", ph, run), prowl.both("z", ph, run)) * 0.01 * k
	p["hipr"] += Vector3(prowl.both("hip_lean", ph, run), prowl.side("hip_turn", ph, run), prowl.side("hip_tilt", ph, run)) * k
	p["chestr"] += Vector3(prowl.both("back_lean", ph - late, run), prowl.side("back_turn", ph - late, run), prowl.side("back_tilt", ph - late, run)) * k
	p["neckr"] += Vector3(lerpf(4.0, 8.0, run), 0, 0) * k
	p["look"] += Vector3(lerpf(-6.0, -12.0, run), 0, 0) * k
	p["jaw"] += (3.0 + 8.0 * run) * k
	for hand: Array in [["hl", 0.0], ["hr", 0.5]]:
		p[hand[0]] += Vector3(0, prowl.round_trip("hand_up", ph + hand[1] - 0.05, run), prowl.round_trip("hand_fore", ph + hand[1] - 0.05, run)) * 0.01 * k


## It walks as if it were being walked: all of it falls onto the left foot and the right is brought up after, late. Stalking
## there is little of that; in its fury there is much, and once in a long while something jerks it straight. The head is still.
func _lurch(p: Dictionary, k: float, run: float) -> void:
	if k <= 0.0:
		return
	var a := gait.phase * TAU
	var walk := _run * (1.0 - 0.6 * run) * k * fury
	var fall := pow(maxf(0.0, cos(a - 0.7)), 2.0)        # just after the left foot has come down
	p["hip"] += Vector3(0.045 * fall, -0.075 * fall, 0.03 * fall) * walk
	p["hipr"] += Vector3(5.0 * fall, 0, -5.0 * fall) * walk
	p["chestr"] += Vector3(9.0 * pow(maxf(0.0, cos(a - 1.1)), 2.0) - 3.0, 0, 9.0 * cos(a - 1.0)) * walk
	p["hl"] += Vector3(-0.04 * cos(a - 1.4), 0.0, 0.04 * cos(a - 2.6)) * walk
	p["hr"] = (p["hr"] as Vector3).lerp(Vector3(-0.74, 0.66 + 0.02 * cos(a), -0.04 + 0.05 * cos(a - 0.6)), _run * k)
	var breath := sin(_clock * 0.055)
	p["chestr"] += Vector3(2.6 * breath, 0, 0) * k * (1.0 - _run)
	var jolt := _jolt.x * k * fury
	p["chestr"] += Vector3(-15.0, 9.0, -7.0) * jolt
	p["neckr"] += Vector3(-30.0, 14.0, 0) * jolt
	p["look"] += Vector3(-34.0, 20.0, 26.0) * jolt
	p["jaw"] += 22.0 * absf(jolt)
	p["hl"] += Vector3(0.10, 0.16, -0.06) * jolt


func _twitch() -> void:
	_jolt_at -= 1
	if _jolt_at <= 0:   # seldom, and never evenly
		_jolt_at = 260 + int(_clock * 7) % 280
		_jolt.y = 0.42 * (1.0 if int(_clock) % 2 == 0 else -0.8)
	_jolt.y += -_jolt.x * 0.16 - _jolt.y * 0.38
	_jolt.x += _jolt.y


func _on_four(p: Dictionary, k: float, run: float) -> void:
	if k <= 0.0:
		return
	var curl := cos((gait.phase - 0.97) * TAU)     # 1 with all four gathered under it, -1 stretched out
	var rock := cos((gait.phase - 0.20) * TAU)     # 1 over the hind legs, -1 over the hands
	var up := cos((gait.phase - 0.95) * TAU)
	var more := run * k
	var bend: float = gallop["curl"]
	var nod: float = gallop["nod"]
	p["hip"] += Vector3(0, _spring.x * 0.5 + (gallop["leap"] * up - 0.05 * curl - 0.04 * rock) * run, 0.03 * run * curl) * k
	p["hipr"] += Vector3(-bend * curl - gallop["rock"] * rock, 0, 0) * more
	p["chestr"] += Vector3(1.75 * bend * curl, 0, 3.0 * sin((gait.phase - 0.60) * TAU)) * more
	p["neckr"] += Vector3(nod * curl - nod * 0.8 * rock, 0, 0) * more
	p["look"] = (p["look"] as Vector3).lerp(PRONE["look"], k) + Vector3(-nod * 0.5 * rock, 0, 0) * more
	p["jaw"] += (10.0 - 7.0 * curl) * more


func _hinge() -> Vector3:
	return Vector3(0, -0.040, 0.075)


func _build() -> void:
	super()
	gait = Gait.new([0.0, 0.5, 0.6, 0.48])
	_mat.set_shader_parameter("rust", 0.05)
	_mat.set_shader_parameter("cold", 0.22)
	_mat.set_shader_parameter("grain", 34.0)
	_mat.set_shader_parameter("grime", 1.0)
	_glow.visible = false
	_add_parts(["sword"])
	var m := LowPoly.new()
	m.lift = 0.5
	_claw(m, -1.0, tone["dark"], tone["worn"], true)
	_hands = [(_parts["fist_r"] as MeshInstance3D).mesh, m.mesh()]
	m = LowPoly.new()
	m.lift = 1.3
	m.at = Transform3D(Basis.IDENTITY, -_him.shoulders)
	HeroReeve._guard_plate(m, tone["iron"] * 1.05, HeroReeve.GILT * 0.92)
	_guard = _node(m.mesh())
	_grow_digits()
	m = LowPoly.new()
	m.lift = 1.0
	m.paint = tone["skin"]
	Forge.loft(m, [[-0.16, 0.100, 0.086], [0.0, 0.112, 0.094], [0.16, 0.110, 0.092]], 10)
	for i: int in 3:
		Forge.band(m, -0.09 + 0.085 * i, 0.114, 0.097, 0.044, HeroReeve.SABLE * (0.78 + 0.10 * (i % 2)), Vector3(0.05, 0, 0.09 * (1 - i)), 10)
	_waist = _node(m.mesh())
	for x: float in [-1.0, 1.0] if BodyChange.refined else []:   # they turn on the head, so they are its children and are seen with it
		m = LowPoly.new()
		m.lift = 0.9
		var root := Vector3(x * 0.066, 0.092, -0.024)
		m.at = Transform3D(Basis.IDENTITY, -root)
		_ear(m, x)
		var ear := _node(m.mesh())
		remove_child(ear)
		ear.top_level = false
		ear.position = root
		_parts["head"].add_child(ear)
		_ears.append([ear, x])
	for i: int in TAIL.size():
		_joints.append(_node(_tail_link(i)))
	for i: int in 9:
		_links_at.append(_node(HeroReeve._link(i, 8)))


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_him):
		_him.free()


# --- what hangs from it --------------------------------------------------------------------------------

func _cloak() -> void:
	# long before and behind, cut away over the thighs; begins and ends at the side that carries the guard
	_rag([0.36, 0.26, 0.30, 0.24, 0.42, 0.86, 0.50, 0.62, 0.30, 0.25, 0.27, 0.30, 0.42, 0.62, 0.50, 0.92, 0.60, 0.90, 0.52, 0.56, 0.38], 1.60, 1.60 - TAU, HeroReeve.WINE, 0.0)
	_rag([0.24, 0.32, 0.28, 0.34, 0.26], 0.70, 2.10, HeroReeve.WINE * 1.08, 0.018)
	var sash := Drape.new(4, 7, 0.40, 0.085, 0.080, HeroReeve.WINE, 0.16, false, 0.04)
	HeroReeve._plainly(sash)
	_drape(sash, func() -> Array:
		var out: Array = []
		for i: int in 4:
			out.append([chest * Vector3(0.082 + 0.026 * i, 0.420 - 0.008 * i, 0.160), Vector3.DOWN])
		return out, func() -> Array: return [[hips.origin, chest * Vector3(0, 0.30, 0), 0.150]])


func _rag(lengths: Array, a0: float, a1: float, dye: Color, out: float) -> void:
	var n := lengths.size()
	var far: float = lengths.max()
	var sheet := Drape.new(n, 9, far, absf(a1 - a0) * 0.150, absf(a1 - a0) * (0.150 + 0.34 * far), dye, 0.75, false, 0.12)
	HeroReeve._plainly(sheet)
	var cut := PackedFloat32Array()
	for l: float in lengths:
		cut.append(l / far)
	cut.resize(24)
	sheet.look("cut", cut)
	sheet.look("cuts", n)
	_drape(sheet, func() -> Array:
		var pins: Array = []
		for i: int in n:
			var a := lerpf(a0, a1, float(i) / (n - 1))
			var o := Vector3(sin(a), 0, cos(a))
			var lean := Vector3(o.x * (0.70 if o.x > 0.0 else 0.42), 0, o.z * (0.30 if o.z > 0.0 else 0.50))
			pins.append([hips * Vector3(o.x * (0.150 + out), 0.055, o.z * (0.122 + out)), (hips.basis * lean + Vector3.DOWN).normalized()])
		return pins, func() -> Array: return _leg_cores(0.110) + (_arm_cores(hips.origin, 0.085, 0.30) if prone < 0.3 else []))


## From which tick on the iron has done what it came for. An ultimate comes back for more until it is over.
func _done(move: String) -> float:
	return INF if UltimatePoses.STROKES.has(StringName(move)) else float((FORKED[move] as Vector2i).y) if FORKED.has(move) else float((ArtPoses.STROKES[StringName(move)] as Vector2i).y) if ArtPoses.STROKES.has(StringName(move)) else INF


## What the blow has left in it. Out of breath it hangs over the side that carries the iron, and all of it heaves; its head stays where it was.
func _settle(p: Dictionary) -> void:
	var plays := moves.has(_doing)
	var tight := room != null and room.presses() > 0.0      # beside a wall every hand's breadth is spoken for
	burden.lay_on(p, plays and not QUIET.has(_doing), not tight and (not plays or _at > _done(_doing)), 0.0 if plays or dashing > 0.0 else (1.0 - prone) * (1.0 - 0.5 * _run), [])
	var much := burden.spent * burden.still
	p["jaw"] += (13.0 - 9.0 * burden.air) * much
	p["hip"] += Vector3(0.035, -0.035, 0) * much
	p["hl"] += Vector3(0.05 * much, burden.shrug * 1.2 + 0.03 * much, 0.04 * much)
	p["hr"] += Vector3(0, burden.shrug * 0.6 - 0.03 * much, 0)
	super(p)


func _put(p: Dictionary, move: String, t: float, floor_y: float) -> void:
	_grips = p
	if clear.on:
		_keep_clear(p, move, t)
	super(p, move, t, floor_y)
	for side: String in ["_l", "_r"]:
		_hand(side, move)
	if BodyChange.refined and move == "rise" and t >= BodyChange.OVER:   # flat while it howls; up again with the head, when it has found what it is
		pinned = 1.0 - smoothstep(160.0, 178.0, t)
	elif not bare:
		pinned = move_toward(pinned, 0.0, 0.05)


## Hands, claws and fork out of its own body, now and in a moment (Clearance). A hand that carries it stays where it stands.
func _keep_clear(p: Dictionary, move: String, t: float) -> void:
	var here := global_transform
	_poses = [p]
	_trunks = [chest]
	var legs_: Array = []
	for s: String in ["_l", "_r"]:
		var knee: Vector3 = _parts["shin" + s].global_position
		legs_.append(["thigh", (_parts["thigh" + s] as Node3D).global_position, knee])
		legs_.append(["shin", knee, (_parts["hock" + s] as Node3D).global_position])
	var moments: Array = [Clearance.moment(Anatomy.trunk(self), legs_)]
	for n: int in range(1, Clearance.LOOKS.size()):
		var q := Clearance.soon(moves.get(move), passage, GAPS, p, t, Clearance.LOOKS[n])
		if q.is_empty():
			break
		q["chestr"] += burden.over
		_poses.append(q)
		moments.append(_moment(q, Clearance.LIKE[n]))
	var strikes: Variant = FORKED.get(move)
	clear.begin(here, moments, strikes != null and t + 3.0 >= strikes.x and t <= strikes.y, move, room.presses() if room != null else 0.0)
	var hand: float = Anatomy.FAT["hand"][0]
	var fore: float = Anatomy.FAT["fore"][1]
	var spans := clear.span(arms.x, arms.y)
	var bears := _on_hands()
	var held := armed > 0.5
	var led: bool = FORKED.has(move) or CARRIES.has(move)
	var was := _under(p)
	for side: Array in [["hr", -1.0, "r"], ["hl", 1.0, "l"]]:
		var id: String = side[0]
		var free: float = (1.0 - float(bears[id])) * (1.0 - smoothstep(0.35, 1.0, prone) * float(_doing == ""))
		var lines: Array = []
		var iron: Array = []
		var grips: Array = []
		for n: int in _poses.size():
			var q: Dictionary = _poses[n]
			var at: Vector3 = here * (q[id] as Vector3)
			var from: Vector3 = (_trunks[n] as Transform3D) * (shoulders * Vector3(side[1], 1, 1))
			var low: Vector3 = (at - from).normalized()
			lines.append([[at, at + low * 0.17, hand, fore], [from.lerp(at, 0.35), at, -0.045, 0.0]])
			if held and id == "hr":
				var way: Vector3 = (here.basis * (q["aim"] as Vector3)).normalized() if led else _hangs
				var grip := fork.origin - _way * float(p["out"]) - (_parts["fist_r"] as Node3D).global_position   # from the wrist to where the pole lies in the hand
				var out: float = q["out"]
				grips.append(at + grip)
				iron.append([at + grip + way * (out + 0.70), at + grip - way * (END - out)])
		if free > 0.01:
			p[id] += here.basis.inverse() * clear.out(side[2], p[id], lines, [[lines[0][0][0], chest * (shoulders * Vector3(side[1], 1, 1)), spans.x, spans.y]], iron, grips) * free
		else:
			clear.rest(side[2])
	p["hl"] += ((p["hr"] as Vector3) - clear.turn((p["aim"] as Vector3).normalized()) * ArtPose.LOWER - was) * float(p.get("both", 0.0))


## The trunk of a pose that is not drawn.
func _moment(q: Dictionary, weight: float) -> Clearance.Moment:
	var here := global_transform
	var hip := pelvis(q)
	var ribs := breast(q, hip)
	var nape := Transform3D(here.basis * _turn(q["neckr"]), ribs * neck)
	var skull_ := Transform3D(here.basis * _turn(q["look"]), nape * Vector3(0, neck_long, 0))
	_trunks.append(ribs)
	return Clearance.moment([["chest", ribs, Anatomy.WOLF_CHEST], ["hips", hip, Anatomy.HIPS], ["neck", nape, Anatomy.WOLF_NECK], ["head", skull_ * Transform3D(Anatomy.NOSE_UP, Vector3.ZERO), Anatomy.WOLF_HEAD]], [], weight)


func _yield_pole(p: Dictionary, move: String, t: float) -> void:
	if not FORKED.has(move):
		_runs = room.rest()
		return
	room.cuts = t + BodyRoom.AHEAD >= FORKED[move].x and t <= FORKED[move].y
	var next: Dictionary = (moves[move] as Keyed).at(t + BodyRoom.AHEAD) if t < (moves[move] as Keyed).last - BodyRoom.AHEAD else {}
	var was := _under(p)
	room.hold(self, p, next, "aim", "out", POINTS, END)
	p["hl"] += (_under(p) - was) * float(p.get("both", 0.0))   # the other hand goes where the pole goes
	_runs = 0.0


## Where on the pole its other hand is.
func _under(p: Dictionary) -> Vector3:
	return (p["hr"] as Vector3) - (p["aim"] as Vector3).normalized() * ArtPose.LOWER


func dress(floor_y: float) -> void:
	super(floor_y)
	_guard.global_transform = Transform3D(global_basis * Basis(Vector3.RIGHT, 0.10) * Basis((global_basis.inverse() * chest.basis).get_rotation_quaternion().slerp(Quaternion.IDENTITY, 0.80)), _parts["upper_l"].global_position)
	_take(floor_y)
	_wag(floor_y)
	_prick()
	_ball.tick(hips * Vector3(0.062, 0.070, 0.150), _leg_cores(0.165), floor_y, [], 0.0, 0.06)
	for i: int in range(1, _ball.at.size()):
		_ball.at[i] -= hips.basis.x * 0.0014
	for i: int in 9:
		var up := (_ball.at[maxi(i - 1, 0)] - _ball.at[maxi(i, 1)]).normalized()
		_links_at[i].global_transform = _hang(_ball.at[i], _ball.at[i] - up, hips.basis.z)


## Its ears. Still while the head is; a turn of the head leaves them behind for a moment, and pain lays them flat.
func _prick() -> void:
	if not BodyChange.refined:
		return
	var now := level.basis.orthonormalized()
	var turned := (_nod.inverse() * now).get_rotation_quaternion() if _time > 1 else Quaternion.IDENTITY
	_nod = now
	var by := clampf(-(turned.get_axis() * turned.get_angle()).x, -0.12, 0.12) if turned.get_angle() > 0.001 else 0.0
	_lay.y = _lay.y * 0.74 + (pinned * 0.75 - _lay.x) * 0.12 + by * 0.35
	_lay.x = clampf(_lay.x + _lay.y, -0.25, 0.95)
	for one: Array in _ears:
		(one[0] as Node3D).basis = Basis(Vector3.RIGHT, -_lay.x) * Basis(Vector3.BACK, float(one[1]) * -0.22 * maxf(0.0, _lay.x))


## The end of its spine. It hangs low and hooked while it stands and stalks, and goes out behind when it runs. Nothing wags it:
## each link points where the pelvis pointed a moment before the last link did, so a step, a turn or the bend of the back runs
## down it as a wave and dies away; and it is thrown forward when he brakes, and left behind when he springs off.
func _wag(floor_y: float) -> void:
	_waist.global_transform = _hang(hips.origin.lerp(chest.origin, 0.42), hips.origin, chest.basis.z)
	_grown = move_toward(_grown, 1.0 if _joints[0].visible else 0.0, 1.0 / 45.0)
	var here := global_transform.basis.orthonormalized()
	var on := smoothstep(0.0, 1.0, prone)
	var side := here.inverse() * hips.basis.x.normalized()
	var up := here.inverse() * hips.basis.y.normalized()
	var pitch := atan2(up.z, up.y)
	_level_at = pitch if _wake.is_empty() else lerpf(_level_at, pitch, 0.035)
	var sway := Vector3(clampf(pitch - _level_at, -0.6, 0.6) * lerpf(0.5, 0.9, on), atan2(-side.z, side.x) * 1.5 + lash, asin(clampf(side.y, -1.0, 1.0)))
	_wake.push_front(here * Basis.from_euler(sway))
	if _wake.size() > LAG * TAIL.size():
		_wake.pop_back()
	var vel := (global_position - _was_at) * 60.0 if _time > 1 else Vector3.ZERO
	_was_at = global_position
	if vel.length() > 25.0:
		vel = Vector3.ZERO
	_pace = _pace.lerp(vel, 0.10)
	var thrown := (_pace - vel).limit_length(4.0) * 0.16
	var root := hips * Vector3(0, -0.045, -0.085)
	var tense := 0.5 + 0.5 * sin(_clock * 0.013) * sin(_clock * 0.0083 + 1.0)      # at rest: slow, and never twice the same
	var shape: Array = [root]
	for i: int in TAIL.size():
		var k := float(i) / (TAIL.size() - 1)
		var low := Vector3(0.10 * sin(_clock * 0.021 - k * 1.7) * tense * (1.0 - _run), lerpf(-0.75, -0.95, sin(k * PI)) + (0.80 + 0.30 * tense) * k * k, -0.75)
		var out := Vector3(0, -0.20 + 0.34 * k, -1.0)
		var way := (_wake[mini(i * LAG, _wake.size() - 1)] as Basis) * low.normalized().lerp(out.normalized(), on).normalized()
		way = (way + thrown * k + Vector3.UP * thrown.length() * 0.12 * k).normalized()
		if way.y > HIGH:   # it may lift, not stand up
			way.y = HIGH + (way.y - HIGH) * 0.2
			way = way.normalized()
		shape.append(shape[-1] + way * TAIL[i])
	_tail.tick(root, _leg_cores(0.10), floor_y, shape, lerpf(0.13, 0.22, on), 0.05, 0.40, shape[1] - root)
	for i: int in TAIL.size():
		var k := clampf(_grown * 1.6 - 0.6 * i / TAIL.size(), 0.001, 1.0)
		_joints[i].global_transform = _hang(root.lerp(_tail.at[i], _grown), root.lerp(_tail.at[i + 1], _grown), here.y).scaled_local(Vector3(k, maxf(0.01, _grown), k))


## Mane all along it, longest past the middle; iron rings where it leaves the back, and a strip of his coat still tied round it.
static func _tail_link(i: int) -> ArrayMesh:
	var m := LowPoly.new()
	m.lift = 1.1
	var k := float(i) / (TAIL.size() - 1)
	var r := lerpf(0.046, 0.018, k)
	var long: float = TAIL[i]
	m.paint = MANE * 0.75
	Forge.loft(m, [[0.02, r, r], [-long * 0.5, r * 1.04, r * 1.04], [-long - 0.02, r * 0.90, r * 0.90]], 7)
	if i < 3:   # plates, one over the next
		m.paint = Color(0.330, 0.302, 0.304) * (0.95 - 0.08 * i)
		Forge.loft(m, [[0.015, r + 0.010, r + 0.010], [-long * 0.62, r + 0.026, r + 0.026], [-long * 0.62 - 0.004, r, r]], 7)
		_bone(m, Vector3(0, -long * 0.30, r + 0.008), Vector3(0, -long * 0.75, r + 0.075), 0.020, 0.0, 4)
		return m.mesh()
	var bush := 0.075 + 0.115 * sin(PI * clampf(0.15 + 0.75 * k, 0.0, 1.0))
	for j: int in 6:
		var a := TAU * j / 6.0 + i * 0.5
		var o := Vector3(sin(a), 0, cos(a))
		for row: int in 2:
			_tufts(m, o * r * 0.7 + Vector3(0, -long * (0.15 + 0.5 * row), 0), o * r * 0.7 + Vector3(0, -long * (0.15 + 0.5 * row), 0), o * 0.42 + Vector3(0, -1, 0), 1, bush, i * 7 + j * 3 + row)
	if i == 3:
		Forge.band(m, -0.03, r + 0.022, r + 0.022, 0.060, HeroReeve.WINE * 1.05, Vector3(0.1, 0, 0.15), 8)
	return m.mesh()


func extras() -> Array:
	return _links_at + [_guard, _waist] + _joints


## From its back into its hand, or in it. Let down, the points drag on the ground: before it when it stands, behind it when it goes.
func _take(floor_y: float) -> void:
	var back := seated()
	var k := smoothstep(0.0, 1.0, armed)
	if k <= 0.0:
		fork = back
		_way = -back.basis.y.normalized()
		_hangs = _way
		_parts["sword"].global_transform = back
		return
	var here := global_transform.basis.orthonormalized()
	var out: float = float(_grips.get("out", RUNS)) + _runs
	var want := Vector3.ZERO
	var fist: Node3D = _parts["fist_r"]
	var wrist := fist.global_position
	var turn := lerpf(-0.42, -2.75, _run)                 # from before it, round its right side, to behind it
	var level := here * Vector3(sin(turn), 0, cos(turn))
	var down := clampf((wrist.y - floor_y - 0.17) / (POINTS + out), 0.0, 0.95)
	want = level * sqrt(1.0 - down * down) + Vector3.DOWN * down
	var quick := 0.22
	if FORKED.has(_doing) or CARRIES.has(_doing):
		want = (here * (_grips["aim"] as Vector3)).normalized()
		quick = clampf(_at / 5.0, 0.30, 1.0)
	elif room != null:   # let down, it is dragged round what stands beside it
		want = room.turned(wrist, want, POINTS + out, END - out)
	_hangs = _hangs.slerp(want, quick).normalized() if _hangs.dot(want) > -0.98 else _hangs.slerp((here * Vector3(-1, -0.1, 0)).normalized(), quick).normalized()   # straight behind: round its right side
	_way = here * clear.turn(here.inverse() * _hangs) if clear.on else _hangs
	# the hand shuts across the pole, its back turned out
	var arm: Vector3 = (_parts["fore_r"].global_position - wrist).normalized()
	var x := -_way
	var y := arm - x * arm.dot(x)
	y = y.normalized() if y.length() > 0.12 else (Vector3.UP - x * x.y).normalized()
	var hand := Transform3D(Basis(x, y, x.cross(y)), wrist)
	fist.global_transform = Transform3D(Basis(fist.global_basis.get_rotation_quaternion().slerp(hand.basis.get_rotation_quaternion(), k)), wrist)
	var flat := here * Vector3(0, 1, 0)
	var side := _way.cross(flat).normalized()
	var held := Transform3D(Basis(side, -_way, side.cross(-_way)), fist.global_transform * GRASP + _way * out)
	var from := back.basis.get_rotation_quaternion()
	var over := from.inverse() * held.basis.get_rotation_quaternion()   # the same way round until it is there
	if over.dot(_over) < 0.0:
		over = -over
	_over = over
	fork = Transform3D(Basis((from * Quaternion.IDENTITY.slerpni(over, k)).normalized()), back.origin.lerp(held.origin, k) + (chest.basis.z * -0.16 - chest.basis.x * 0.20) * sin(PI * k) * minf(1.0, back.origin.distance_to(held.origin) * 1.5)).scaled_local(Vector3.ONE * lerpf(0.80, 1.0, k))
	_parts["sword"].global_transform = fork
	_second_hand()


## The left hand on the pole: turned across it, shut round it, the wrist as far off it as a palm is deep.
func _second_hand() -> void:
	var k := _both()
	if k <= 0.0:
		return
	var from: Vector3 = _parts["upper_l"].global_position
	var bent: Vector3 = _parts["fore_l"].global_position
	var fist: Node3D = _parts["fist_l"]
	var wrist := fist.global_position
	var arm := (bent - wrist).normalized()
	var y := arm - _way * arm.dot(_way)
	y = y.normalized() if y.length() > 0.12 else (Vector3.UP - _way * _way.y).normalized()
	var hand := Basis(-_way, y, y.cross(_way))
	var on := fork.origin + _way * maxf((wrist - fork.origin).dot(_way), 0.09 - END)
	var to := wrist.lerp(on - hand * SECOND, k)
	to = from + (to - from).limit_length((arms.x + arms.y) * 0.985)
	var elbow := _elbow(from, to, arms.x, arms.y, bent - from.lerp(wrist, 0.5))
	var front := (global_basis.z - global_basis.x * 0.45).normalized()
	_parts["upper_l"].global_transform = _hang(from, elbow, front)
	_parts["fore_l"].global_transform = _hang(elbow, to, front)
	fist.global_transform = Transform3D(Basis(fist.global_basis.get_rotation_quaternion().slerp(hand.get_rotation_quaternion(), k)), to)


## How much of its left hand is on the pole now.
func _both() -> float:
	return smoothstep(0.55, 0.95, float(_grips.get("both", 0.0))) if armed > 0.9 and moves.has(_doing) else 0.0


## The fork, slung: its head up behind the left shoulder, its end by the right hip.
func seated() -> Transform3D:
	var up := (chest.basis.orthonormalized() * Vector3(0.52, 0.80, -0.30)).normalized()
	return Transform3D(_facing_back(-up), chest * Vector3(0.10, 0.29, -0.215)).scaled_local(Vector3.ONE * 0.80)


func _facing_back(y: Vector3) -> Basis:
	var side := y.cross(global_basis * Vector3(0.55, 0, 0.83).rotated(Vector3.UP, deg_to_rad(turning.chest))).normalized()   # turned enough that its two points show from the side as well
	if _loose > 0.0:      # with its trunk level, or its nose down, it lies as it does on a back at rest
		side = side.lerp((chest.basis.orthonormalized() * Vector3(-0.832, 0.552, 0.029)).normalized(), _loose).normalized()
		side = (side - y * side.dot(y)).normalized()
	return Basis(side, y, side.cross(y))


## Held out ahead the front of an arm is on top, and drawn back it is underneath.
static func _front_of(bone: Vector3, front: Vector3) -> Vector3:
	var ahead := front.dot(bone.normalized())
	return front + Vector3.UP * signf(ahead) * smoothstep(0.5, 0.9, absf(ahead))


## Arms that hang, elbows behind; the hands drop from the wrists. On four they stand on the hands, claws spread, and the
## claws are the last to leave the ground.
func _reach(side: String, s: float, to: Vector3, _floor_y: float) -> void:
	var pose := moves.get(_doing) as Pounce
	var on := bound.palm * smoothstep(0.35, 1.0, prone) if _doing == "vault" else smoothstep(0.35, 1.0, prone) if _doing == "" else pose.rests("h" + side[1], _at) if pose != null else 0.0
	var roll: float = _last.get("rh" + side[1], 0.0)
	var palm := (footing.tilt("h" + side[1]) if on > 0.0 else Basis.IDENTITY) * global_basis * _turn(Vector3(roll, _palms[0 if side == "_l" else 1] * on, 0)) * Vector3(0, -0.34, 0.94)
	var wrist := to.lerp(to - palm * 0.16 + Vector3.UP * (0.075 - GIVE.y * _gives(0 if side == "_l" else 1)), on)
	var blade := Vector3(0, 0, -bound.blades) if bound != null and _loose > 0.0 else Vector3.ZERO
	var from := chest * (shoulders * Vector3(s, 1, 1) + blade + burden.girdle(side, chest.affine_inverse() * wrist) * (1.0 - on) + (clear.gives(side, s, chest, shoulders * Vector3(s, 1, 1), wrist, arms.x + arms.y) * (1.0 - on) if clear.on else Vector3.ZERO))
	var most := (arms.x + arms.y) * lerpf(1.0, 0.97, on)   # never quite straight, or the elbow snaps when it bends again
	if on > 0.0 and from.distance_to(wrist) > most:
		wrist = from + (wrist - from).normalized() * most
	var bends: Vector3 = _grips.get("e" + side[1], Vector3(s * 0.45, 0.05, -1.0))
	bends.x = lerpf(bends.x, s * IN, on)
	var way := global_basis * bends      # galloping the elbows keep in, between the knees
	if clear.on and on < 0.5 and not _poses.is_empty():
		var x := (wrist - from).normalized()
		var coming: Array = []
		for n: int in range(1, _poses.size()):
			var q: Dictionary = _poses[n]
			coming.append([(_trunks[n] as Transform3D) * (shoulders * Vector3(s, 1, 1)), global_transform * (q["h" + side[1]] as Vector3) + global_basis * (clear.moved.get(side[1], Vector3.ZERO) as Vector3), global_basis * (q.get("e" + side[1], bends) as Vector3), (_trunks[n] as Transform3D).basis])
		way = way.lerp(clear.elbow(side, from, wrist, arms.x, arms.y, (way - x * way.dot(x)).normalized(), chest.basis, coming), 1.0 - smoothstep(0.0, 0.5, on))
	var line := (wrist - from).normalized()
	var points := (way - line * way.dot(line)).normalized()
	var pointed: Vector3 = global_basis * (_elbow_at.get(side, global_basis.inverse() * points) as Vector3)
	pointed -= line * pointed.dot(line)
	if passage.busy() and pointed.length() > 0.2:   # from one move into the next an elbow goes round; it does not turn over
		pointed = pointed.normalized()
		var off := pointed.signed_angle_to(points, line)
		points = pointed.rotated(line, clampf(off, -SWIVELS, SWIVELS))
	_elbow_at[side] = global_basis.inverse() * points
	var elbow := _elbow(from, wrist, arms.x, arms.y, points)
	var hand := elbow + (wrist - elbow).normalized() * arms.y
	var front := (global_basis.z - global_basis.x * s * 0.45).normalized()
	var hinge := line.cross(points)      # in a leap an arm points every way there is, and only its own elbow says where its front is
	_parts["upper" + side].global_transform = _hang(from, elbow, _front_of(elbow - from, front).lerp(hinge.cross((from - elbow).normalized()), _loose))
	_parts["fore" + side].global_transform = _hang(elbow, hand, _front_of(hand - elbow, front).lerp(hinge.cross((elbow - hand).normalized()), _loose))
	var limp := (hand - elbow).normalized() * (1.0 if STROKES.has(_doing) else 0.45) + Vector3.DOWN * (0.12 if STROKES.has(_doing) else 0.75)   # in a blow the claws lead
	if _doing == "vault":
		limp = (hand - elbow).normalized().rotated(hinge, -deg_to_rad(bound.wrists.x if side == "_l" else bound.wrists.y))
	front = front.lerp(hinge.cross(-limp.normalized()), _loose)
	_parts["fist" + side].global_transform = _hang(hand, hand + limp.lerp(palm, on), front.lerp(global_basis.z.rotated(Vector3.UP, deg_to_rad(_palms[0 if side == "_l" else 1])) + Vector3.UP * 0.6, on))


# --- shapes --------------------------------------------------------------------------------------------

func _shape(id: String, m: LowPoly) -> void:
	var left := id.ends_with("_l")
	var iron: Color = tone["iron"]
	var dark: Color = tone["dark"]
	var edge: Color = tone["worn"]
	var skin: Color = tone["skin"]
	var part := id.trim_suffix("_l").trim_suffix("_r")
	m.lift = {"hips": 1.1, "chest": 1.3, "neck": 1.5, "head": 1.6, "jaw": 1.5, "thigh": 0.8, "shin": 0.6, "hock": 0.5, "foot": 0.35}.get(part, 1.0)
	match part:
		"hips":
			_him._shape("hips", m)
		"chest":
			m.paint = skin
			Forge.loft(m, [[-0.10, 0.120, 0.100], [0.02, 0.122, 0.104], [0.14, 0.150, 0.124], [0.27, 0.196, 0.150, 0, -0.012], [0.37, 0.204, 0.150, 0, -0.024], [0.45, 0.140, 0.124, 0, -0.012], [0.52, 0.080, 0.086]], 12)
			for i: int in 3:
				Forge.band(m, -0.04 + 0.055 * i, 0.126 + 0.006 * i, 0.106 + 0.006 * i, 0.050, HeroReeve.SABLE * (0.80 + 0.10 * (i % 2)), Vector3(0.03, 0, 0.07 * (1 - i)), 12)
			m.at = Transform3D(Basis.from_scale(Vector3(1.16, 1.0, 1.24)), Vector3(0, 0.0, -0.012))
			HeroReeve._sling(m, 0.215, 0.135, 0.076, 0.020, HeroReeve.TAN)
			HeroReeve._sling(m, 0.190, -0.110, 0.050, 0.014, HeroReeve.UMBER * 1.1)   # what the fork hangs from
			m.at = Transform3D(Basis.from_scale(Vector3(1.14, 0.94, 1.26)), Vector3(0, -0.020, -0.010))
			HeroReeve._folds(m, HeroReeve.SABLE)
			m.at = Transform3D.IDENTITY
			for row: int in 5:  # the mane goes on down between the shoulders
				var y := 0.500 - 0.070 * row
				var wide := 0.150 - 0.018 * row
				_tufts(m, Vector3(-wide, y - 0.02, -0.135), Vector3(wide, y - 0.02, -0.135), Vector3(0, -0.60, -0.70), 5, 0.20, row)
			m.paint = HeroReeve.WINE * 0.84
			for i: int in 3:
				var a0 := PI * (0.10 + 0.27 * i)
				var a1 := PI * (0.10 + 0.27 * (i + 1))
				var p0 := Vector3(0, 0.415 + 0.055 * sin(a0), 0.165 * cos(a0))
				var p1 := Vector3(0, 0.415 + 0.055 * sin(a1), 0.165 * cos(a1))
				m.quad(p0 + Vector3(0.078, 0.012, 0), p0 + Vector3(0.166, -0.012, 0), p1 + Vector3(0.166, -0.012, 0), p1 + Vector3(0.078, 0.012, 0))
		"neck":
			m.paint = MANE * 0.8
			Forge.loft(m, [[-0.10, 0.125, 0.125], [0.05, 0.112, 0.118], [0.17, 0.094, 0.102], [0.29, 0.078, 0.086]], 9)
			for row: int in 5:  # overlapping, from the skull back
				var y := 0.300 - 0.075 * row
				for j: int in 7:
					var a := PI + (j - 3) * 0.50 + 0.2 * (row % 2)
					var o := Vector3(sin(a), 0, cos(a))
					_tufts(m, o * (0.080 + 0.010 * row) + Vector3(0, y, 0), o * (0.080 + 0.010 * row) + Vector3(0, y, 0), o * 0.60 + Vector3(0, -0.85, 0), 1, 0.150 + 0.02 * row, row * 7 + j)
			for j: int in 5:  # and a beard of it under the throat
				_tufts(m, Vector3((j - 2) * 0.034, 0.15 - 0.02 * (j % 2), 0.085), Vector3((j - 2) * 0.034, 0.15, 0.085), Vector3(0, -0.75, 0.55), 1, 0.12, j)
		"head":
			_skull(m)
			if not BodyChange.refined:
				_ear(m, -1.0)
				_ear(m, 1.0)
		"jaw":
			var rows: Array = [[0.0, 0.056, -0.022], [0.12, 0.040, -0.026], [0.24, 0.025, -0.020], [0.335, 0.008, -0.004]]
			for i: int in rows.size() - 1:
				var a: Array = rows[i]
				var b: Array = rows[i + 1]
				for x: float in [-1.0, 1.0]:
					m.paint = dark * 1.05
					m.quad(Vector3(x * a[1], 0, a[0]), Vector3(x * b[1], 0, b[0]), Vector3(0, b[2], b[0]), Vector3(0, a[2], a[0]))
					m.paint = Color(0.17, 0.09, 0.10)
					m.quad(Vector3(0, 0.0, a[0]), Vector3(0, 0.0, b[0]), Vector3(x * b[1], 0.0, b[0]), Vector3(x * a[1], 0.0, a[0]))
					m.paint = edge
					_bone(m, Vector3(x * a[1], 0, a[0]), Vector3(x * b[1], 0, b[0]), 0.0045, 0.0045, 4)
			_fangs(m, [[0.012, 0.0, 0.312, 0.034], [0.020, 0.0, 0.265, 0.020], [0.026, 0.0, 0.225, 0.022], [0.031, 0.0, 0.185, 0.018], [0.036, 0.0, 0.145, 0.018]], true)
		"thigh":
			m.at = Transform3D(Basis.from_scale(Vector3(1.10, legs.x / _him.legs.x, 1.14)), Vector3.ZERO)
			_him._shape("thigh_l", m)
			m.at = Transform3D.IDENTITY
		"shin":
			Forge.plate(m, [[0.050, 0.068, 0.078, 0, 0.012, 0.018], [-0.020, 0.086, 0.100, 0, 0.012, 0.030], [-0.100, 0.082, 0.096, 0, 0.006, 0.020]], -PI, PI, 9, iron * 1.04, edge, 0.008)
			m.paint = dark * 1.25
			m.stone(Vector3(0, 0.004, 0.012), Vector3(0.082, 0.086, 0.096), 0.0)
			for i: int in 4:
				var r := 0.071 - 0.007 * i
				HeroReeve._cuff(m, -0.085 - 0.075 * i, -0.172 - 0.075 * i, Vector2(r * 0.97, r * 1.10), Vector2(r * 1.02, r * 1.16), dark * (1.05 if i % 2 else 1.18), edge * 0.8, 0.010)
			Forge.plate(m, [[-legs.y + 0.075, 0.046, 0.056], [-legs.y - 0.005, 0.062, 0.082, 0, -0.008], [-legs.y - 0.050, 0.050, 0.062, 0, -0.006]], -PI, PI, 8, iron, edge, 0.007)
		"hock":
			m.paint = dark * 1.1
			m.stone(Vector3(0, 0.004, -0.004), Vector3(0.056, 0.060, 0.064), 0.0)   # the heel, seen from behind
			for i: int in 4:
				var r := 0.052 - 0.003 * i
				HeroReeve._cuff(m, -0.010 - 0.088 * i, -0.112 - 0.088 * i, Vector2(r * 0.97, r * 1.12), Vector2(r * 1.02, r * 1.16), dark * (1.18 if i % 2 else 1.05), edge * 0.8, 0.010)
			Forge.plate(m, [[-hock + 0.115, 0.044, 0.050], [-hock + 0.040, 0.066, 0.078, 0, 0.008, 0.016]], -PI, PI, 8, iron, edge, 0.008)
		"foot":
			m.paint = dark
			m.box(Vector3(0, 0.050, 0.010), Vector3(0.112, 0.090, 0.150), Vector3.ZERO, 0.014)
			for i: int in 4:  # toes as long as fingers
				var x := (i - 1.5) * 0.040
				var fan := (i - 1.5) * 0.030
				var z := 0.175 - 0.014 * absf(i - 1.5)
				m.paint = dark * (1.25 if i % 2 else 1.08)
				_bone(m, Vector3(x * 0.8, 0.066, 0.040), Vector3(x + fan * 0.6, 0.060, z - 0.030), 0.034, 0.029, 5)
				_bone(m, Vector3(x + fan * 0.6, 0.060, z - 0.030), Vector3(x + fan, 0.028, z + 0.045), 0.028, 0.021, 5)
				m.paint = tone["bone"]
				_bone(m, Vector3(x + fan, 0.034, z + 0.040), Vector3(x + fan * 1.6, 0.004, z + 0.135), 0.0165, 0.0, 5)
		"upper", "fore":
			m.at = Transform3D(Basis.from_scale(Vector3(1.10, arms.x / _him.arms.x if part == "upper" else arms.y / _him.arms.y, 1.10)), Vector3.ZERO)
			_him._shape(id, m)
			if id == "fore_l":  # so its elbow is not hollow when it closes on four legs
				m.paint = dark * 1.2
				m.stone(Vector3(0, 0.030, 0), Vector3(0.062, 0.050, 0.066), 0.0)
			m.at = Transform3D.IDENTITY
		"fist":
			_claw(m, 1.0 if left else -1.0, dark, edge)
		"sword":
			HeroReeve._fork(m)


## Shards of hair, flat and pointed, lying back.
static func _tufts(m: LowPoly, a: Vector3, b: Vector3, way: Vector3, count: int, long: float, turn: int) -> void:
	for i: int in count:
		var h := absf(sin((i + 1) * 12.9 + turn * 4.7))
		var at := a.lerp(b, float(i) / maxi(1, count - 1))
		var to := (way.normalized() + Vector3(0.34 * sin(i * 2.4 + turn), 0.10 * cos(i * 3.1 + turn), 0)).normalized()
		m.paint = MANE * (0.80 + 0.55 * h)
		m.paint.a = 1.0
		_bone(m, at - to * 0.03, at + to * long * 0.35, 0.026, 0.036, 4)
		_bone(m, at + to * long * 0.35, at + to * long * (0.85 + 0.4 * h), 0.036, 0.0, 4)


## Hands that reach the knees: a plated back, four long fingers and a thumb, each ending in a point.
static func _claw(m: LowPoly, s: float, dark: Color, edge: Color, shut: bool = false) -> void:
	m.paint = dark * 0.9
	m.box(Vector3(0, -0.060, 0), Vector3(0.098, 0.130, 0.050), Vector3.ZERO, 0.010)
	m.paint = dark * 1.25
	m.box(Vector3(s * 0.010, -0.058, -0.022), Vector3(0.092, 0.112, 0.018), Vector3.ZERO, 0.006)
	if shut:   # round a pole that lies along x
		for i: int in 5:
			var thumb := i == 4
			var x := (i - 1.5) * 0.029 if not thumb else -s * 0.050
			var line: Array[Vector3] = []
			for j: int in 5:
				var a := deg_to_rad(-150.0 + 72.0 * j) if not thumb else deg_to_rad(150.0 - 58.0 * j)   # over the knuckles and under, the claws back against the palm
				var r := 0.050 if j < 4 else 0.036
				line.append(GRASP + Vector3(x + (s * 0.012 * j if thumb else 0.0), -cos(a) * r if thumb else sin(a + PI * 0.5) * -r, sin(a) * r if thumb else -cos(a + PI * 0.5) * -r))
			for j: int in 4 if not thumb else 3:
				m.paint = dark * [1.15, 0.95, 1.05, 1.2][j]
				_bone(m, line[j], line[j + 1], 0.0245 - 0.002 * j, (0.0225 - 0.002 * j) if j < (3 if not thumb else 2) else 0.0, 5)
				m.paint = edge
				_bone(m, line[j + 1] + Vector3(0.005, 0, 0), line[j + 1] - Vector3(0.005, 0, 0), 0.022, 0.022, 5)
		return


## Where a finger's joints lie from the wrist, as the sheet has them. The thumb is the last.
static func _line_of(i: int, s: float) -> Array[Vector3]:
	var thumb := i == 4
	var x := (i - 1.5) * 0.030 if not thumb else -s * 0.052
	var fan := (i - 1.5) * 0.016 if not thumb else -s * 0.040
	var k := 1.0 - 0.10 * absf(i - 1.4) if not thumb else 0.72
	var p0 := Vector3(x, -0.115 if not thumb else -0.045, 0.0)
	var p1 := p0 + Vector3(fan, -0.095, 0.022) * k
	var p2 := p1 + Vector3(fan * 0.5, -0.085, 0.036) * k
	return [p0, p1, p2, p2 + Vector3(-fan * 0.2, -0.100, 0.052) * k]


static func _digit(i: int, j: int, s: float, dark: Color, edge: Color) -> ArrayMesh:
	var m := LowPoly.new()
	m.lift = 0.5
	var line := _line_of(i, s)
	m.paint = dark * [1.15, 0.95, 1.05][j]
	_bone(m, Vector3.ZERO, line[j + 1] - line[j], [0.0255, 0.0245, 0.0205][j], [0.0220, 0.0195, 0.0][j], 5)
	if j == 1:
		m.paint = edge
		_bone(m, Vector3(0, 0.006, 0), Vector3(0, -0.006, 0), 0.0260, 0.0260, 5)
	return m.mesh()


## How the three joints of every finger are bent, on top of the sheet's shape. Radians: below 0 into the palm.
const GRIPS: Dictionary = {
	"hang": [-0.30, -0.32, -0.30],        # half shut, nothing on its mind
	"stalk": [-0.16, -0.52, -0.56],       # the claws hooked
	"rake": [0.12, -0.36, -0.50],       # spread and hard: for whoever is about to be hit
	"shut": [-1.25, -1.45, -1.05],
	"flat": [-0.66, 0.62, -0.18],       # on the ground, the hand standing on them
	"fold": [-0.40, -0.48, -0.46],        # carried forward through the air
	"spread": [0.16, 0.10, -0.10],      # in a leap, reaching
	"meet": [-0.24, 0.16, -0.06]}       # and held out for the ground before it comes

var _stood: Dictionary = {"_l": 0.0, "_r": 0.0}      # how high the ground was where each hand last stood
var _digits: Dictionary = {}           # side -> fifteen joints
var loose: Dictionary = {"_l": Digits.new(3), "_r": Digits.new(4)}
var _held: Dictionary = {"_l": GRIPS["hang"].duplicate(), "_r": GRIPS["hang"].duplicate()}
var clench: Dictionary = {"_l": -1.0, "_r": -1.0}   # a blow may ask for a hand: 0 spread, 1 shut; below 0 it is left alone


func _grow_digits() -> void:
	for side: String in ["_l", "_r"]:
		var nodes: Array = []
		for i: int in 5:
			for j: int in 3:
				var one := _node(_digit(i, j, 1.0 if side == "_l" else -1.0, tone["dark"], tone["worn"]))
				one.top_level = false
				remove_child(one)
				_parts["fist" + side].add_child(one)
				nodes.append(one)
		_digits[side] = nodes


## Which shape a hand wants now, how fast it goes there, and how much of its own life it keeps.
func _hand(side: String, move: String) -> void:
	var s := 1.0 if side == "_l" else -1.0
	var gives: Digits = loose[side]
	var fist: Node3D = _parts["fist" + side]
	var foot: Gait.Foot = gait.feet[2 if side == "_l" else 3]
	var want: Array = GRIPS["hang"]
	var quick := 0.10
	var free := 1.0
	if side == "_r" and armed > 0.0:
		want = GRIPS["shut"]
		quick = 0.35
		free = 0.0
	elif prone > 0.5 and not moves.has(move):
		free = 0.35
		if foot.down or foot.air < 0.16:
			want = GRIPS["flat"].duplicate()
			want[0] += deg_to_rad(foot.roll)      # the heel of the hand comes up; the fingers stay on the ground till the last
			quick = 0.55
		elif _doing == "vault":
			want = [0, 1, 2].map(func(j: int) -> float: return lerpf(GRIPS["fold"][j], GRIPS["spread"][j], bound.claws))
			free = 0.8
		else:
			want = GRIPS["fold"] if foot.air < 0.55 else GRIPS["meet"]
			quick = 0.24
	elif side == "_l" and _both() > 0.5:
		want = GRIPS["shut"]
		quick = 0.45
		free = 0.0
	elif moves.has(move):
		want = GRIPS["rake"]
		quick = 0.45
		free = 0.5
	elif clench[side] >= 0.0:
		want = [0, 1, 2].map(func(j: int) -> float: return lerpf(GRIPS["rake"][j], GRIPS["shut"][j], clench[side]))
		quick = 0.40
	else:
		want = [0, 1, 2].map(func(j: int) -> float: return lerpf(GRIPS["hang"][j], GRIPS["stalk"][j], maxf(_run, fury)))
	gives.tick(fist.global_transform, global_position, (-0.42 if _run < 0.2 else -0.15) * free)
	var now: Array = _held[side]
	for j: int in 3:
		now[j] = lerpf(now[j], want[j], quick)
	if free > 0.0 and prone < 0.5:
		fist.global_basis = fist.global_basis * gives.bent(1.0 - free)
	var stands := smoothstep(0.35, 1.0, prone) if _doing == "" and _leans else 0.0
	if foot.down:
		_stood[side] = foot.at.y
	var here := fist.global_transform
	for i: int in 5:
		var thumb := i == 4
		var line := _line_of(i, s)
		var uneven: float = [0.08, 0.0, -0.06, -0.13, 0.05][i] * free
		if prone < 0.5 and armed * (1.0 if side == "_r" else 0.0) <= 0.0:   # never all alike: each opens and shuts in its own time, and a step runs through them
			uneven += (0.10 * sin(_clock * [0.031, 0.023, 0.027, 0.019, 0.017][i] + i * 1.9 + s) + 0.07 * _run * sin(gait.phase * TAU - 0.7 * i + s)) * free
		var give3: Array[float] = [0.0, 0.0, 0.0]
		for j: int in 3:
			give3[j] = now[j] * (0.55 if thumb else 1.0) + uneven + gives.curl[i] * free * [0.5, 1.0, 0.8][j]
		if stands > 0.0:   # each claw finds the ground for itself
			for j: int in 3:   # knuckle by knuckle, none of them through it; the claw itself comes down to it
				for n: int in 2:
					var off: float = float(_stood[side]) + RESTS[j] - (here * _tip(line, give3, j + 1)).y
					if off > 0.0 or j == 2 and foot.down:
						give3[j] = clampf(give3[j] + off / 0.095 * stands, -1.4, 1.2)
		var bend := Basis.IDENTITY
		var at: Vector3 = line[0]
		for j: int in 3:
			var give := give3[j]
			bend = bend * Basis(Vector3.RIGHT, -give)
			var node: Node3D = _digits[side][i * 3 + j]
			node.transform = Transform3D(bend, at)
			at += bend * (line[j + 1] - line[j])


## Iron over a long skull: a ridge down the middle, a worn edge from each ear to the tip of the nose. The ears are apart (_ear).
func _skull(m: LowPoly) -> void:
	var iron: Color = tone["iron"]
	var dark: Color = tone["dark"]
	var edge: Color = tone["worn"]
	# along, ridge, half width and height of the edge, half width and height of the lip
	var rows: Array = [[-0.085, 0.112, 0.074, 0.070, 0.070, -0.050], [0.030, 0.138, 0.098, 0.064, 0.082, -0.062], [0.135, 0.108, 0.082, 0.048, 0.066, -0.050], [0.215, 0.070, 0.054, 0.028, 0.050, -0.036], [0.340, 0.036, 0.034, 0.008, 0.032, -0.026], [0.470, -0.006, 0.006, -0.016, 0.005, -0.026]]
	for i: int in rows.size() - 1:
		var a: Array = rows[i]
		var b: Array = rows[i + 1]
		for x: float in [-1.0, 1.0]:
			m.paint = iron * (1.06 if i % 2 else 0.94)
			m.quad(Vector3(0, a[1], a[0]), Vector3(x * a[2], a[3], a[0]), Vector3(x * b[2], b[3], b[0]), Vector3(0, b[1], b[0]))
			m.paint = dark * (1.12 if i % 2 else 0.98)
			m.quad(Vector3(x * a[2], a[3], a[0]), Vector3(x * a[4], a[5], a[0]), Vector3(x * b[4], b[5], b[0]), Vector3(x * b[2], b[3], b[0]))
			m.paint = Color(0.14, 0.08, 0.09)
			m.quad(Vector3(x * a[4], a[5], a[0]), Vector3(0, a[5] + 0.012, a[0]), Vector3(0, b[5] + 0.006, b[0]), Vector3(x * b[4], b[5], b[0]))
			if i > 0:
				m.paint = edge * 1.12
				_bone(m, Vector3(x * a[2], a[3], a[0]), Vector3(x * b[2], b[3], b[0]), 0.0060, 0.0052, 4)
		if i > 0:
			m.paint = edge * 0.95
			_bone(m, Vector3(0, a[1], a[0]), Vector3(0, b[1], b[0]), 0.0050, 0.0050, 4)
	m.paint = MANE
	Forge.loft(m, [[-0.05, 0.070, 0.04, 0, -0.085], [0.05, 0.078, 0.05, 0, -0.085], [0.105, 0.05, 0.04, 0, -0.075]], 7)
	for x: float in [-1.0, 1.0]:
		m.paint = VOID   # the eye lies under the edge
		_bone(m, Vector3(x * 0.090, 0.024, 0.100), Vector3(x * 0.064, 0.008, 0.192), 0.0150, 0.0100, 4)
		m.paint = Color(0.86, 0.78, 0.64)
		_bone(m, Vector3(x * 0.094, 0.026, 0.120), Vector3(x * 0.075, 0.012, 0.176), 0.0098, 0.0050, 4)
	_fangs(m, [[0.010, -0.026, 0.440, 0.030], [0.024, -0.026, 0.385, 0.040], [0.032, -0.028, 0.335, 0.022], [0.038, -0.030, 0.290, 0.024], [0.044, -0.034, 0.245, 0.020], [0.050, -0.038, 0.205, 0.018]], false)


func _ear(m: LowPoly, x: float) -> void:
	var iron: Color = tone["iron"]
	var edge: Color = tone["worn"]
	var tip := Vector3(x * 0.112, 0.268, -0.070)
	var front := Vector3(x * 0.062, 0.108, 0.050)
	var inner := Vector3(x * 0.022, 0.120, -0.040)
	var outer := Vector3(x * 0.104, 0.066, -0.030)
	var behind := Vector3(x * 0.066, 0.082, -0.090)
	var deep := Vector3(x * 0.072, 0.130, -0.030)
	m.paint = MANE * 0.7
	m.tri(front, deep, tip)
	m.tri(outer, tip, deep)
	m.tri(front, outer, deep)
	m.paint = iron
	m.tri(inner, front, tip)
	m.tri(inner, tip, behind)
	m.tri(outer, behind, tip)
	m.paint = edge
	_bone(m, front, tip, 0.0062, 0.0030, 4)
	_bone(m, outer, tip, 0.0062, 0.0030, 4)


## Where a finger ends after so many of its joints, seen from the wrist, with its joints bent so.
static func _tip(line: Array, give: Array[float], joints: int) -> Vector3:
	var bend := Basis.IDENTITY
	var at: Vector3 = line[0]
	for j: int in joints:
		bend = bend * Basis(Vector3.RIGHT, -give[j])
		at += bend * (line[j + 1] - line[j])
	return at


func _blow_of(move: String) -> float:
	return float((FORKED[move] as Vector2i).x) if FORKED.has(move) else super(move)
