class_name ArtPoses
extends RefCounted
## How every art moves the body, as drawn extremes. Each blow is six things in this order: he settles and winds up, the weight
## goes to one leg, the hips go first and the iron last, it lands (`hard` where it stops dead), it drags him on, he gathers
## himself. What follows from another art starts in the pose that one was left in (AFTER), never from the guard.
## The man, see HeroReeve: hr where his right hand is, `way` where the points go, `slip` how far the pole has run out, + is his left.
## The wolf, see WolfReeve: `aim` where the points go, `out` how far the pole has run out, `both` its other hand on the pole.

const MAN: Dictionary = {
	# Feet first, wide apart; then he turns away from it as far as he goes; and the whole circle in front of him is cut.
	&"headsmans_reap": [
		{"t": 7, "hip": Vector3(-0.03, 1.13, -0.05), "hipr": Vector3(5, -26, 0), "chestr": Vector3(2, -28, -5), "headr": Vector3(4, 50, 0), "hr": Vector3(-0.54, 1.30, 0.02), "way": Vector3(-0.72, 0.16, -0.55), "slip": 0.30, "flat": Vector3(0.1, 1, 0.1), "fl": Vector3(0.34, 0.09, 0.32)},
		{"t": 11, "fl": Vector3(0.38, 0, 0.46), "fr": Vector3(-0.42, 0, -0.18)},
		{"t": 19, "hip": Vector3(-0.12, 1.02, -0.10), "hipr": Vector3(9, -44, 0), "chestr": Vector3(8, -44, -8), "headr": Vector3(2, 82, 0), "hr": Vector3(-0.54, 1.18, -0.16), "way": Vector3(-0.40, -0.04, -0.92), "slip": 0.55},
		{"t": 22, "hipr": Vector3(10, -14, 0), "chestr": Vector3(11, -28, -4), "hr": Vector3(-0.60, 1.18, 0.16), "way": Vector3(-0.99, -0.02, 0.08), "slip": 0.92},
		{"t": 25, "hip": Vector3(0.04, 1.00, 0.14), "hipr": Vector3(12, 14, 0), "chestr": Vector3(15, 10, 2), "headr": Vector3(-3, -20, 0), "hr": Vector3(-0.16, 1.16, 0.60), "way": Vector3(0, -0.02, 1.0), "slip": 1.0},
		{"t": 28, "hipr": Vector3(13, 38, 0), "chestr": Vector3(17, 36, 6), "headr": Vector3(-4, -66, 0), "hr": Vector3(0.42, 1.04, 0.66), "way": Vector3(0.99, 0.0, 0.10), "slip": 1.0},
		{"t": 34, "hip": Vector3(0.10, 1.00, 0.10), "hipr": Vector3(12, 46, 0), "chestr": Vector3(17, 48, 8), "headr": Vector3(-4, -88, 0), "hr": Vector3(0.50, 1.06, 0.34), "way": Vector3(0.66, 0.08, -0.74), "slip": 0.88, "fr": Vector3(-0.32, 0.10, 0.12)},
		{"t": 39, "fr": Vector3(-0.30, 0, 0.34), "slip": 0.80},
		{"t": 46, "hip": Vector3(0.08, 1.03, 0.10), "chestr": Vector3(15, 44, 8), "hr": Vector3(0.48, 1.10, 0.36), "slip": 0.62},
		{"t": 54, "fr": Vector3(-0.38, 0.08, 0.16), "slip": 0.20},
		{"t": 62, "all": true}],
	# The same iron on its way back, the other foot through.
	&"headsmans_return": [
		{"t": 6, "hip": Vector3(0.12, 0.98, 0.02), "hipr": Vector3(12, 52, 0), "chestr": Vector3(15, 52, 8), "headr": Vector3(-4, -94, 0), "hr": Vector3(0.50, 1.02, 0.10), "way": Vector3(0.38, 0.06, -0.92), "slip": 0.72},
		{"t": 13, "hipr": Vector3(10, 24, 0), "chestr": Vector3(12, 26, 4), "hr": Vector3(0.40, 1.10, 0.62), "way": Vector3(0.99, 0.04, 0.08), "slip": 0.94, "fl": Vector3(0.32, 0.10, 0.42)},
		{"t": 16, "hip": Vector3(0.0, 1.02, 0.18), "hipr": Vector3(8, -6, 0), "chestr": Vector3(10, -10, 0), "headr": Vector3(-2, 14, 0), "hr": Vector3(-0.20, 1.24, 0.62), "way": Vector3(-0.02, 0.02, 1.0), "slip": 1.0, "fl": Vector3(0.30, 0, 0.64)},
		{"t": 19, "hipr": Vector3(6, -32, 0), "chestr": Vector3(7, -34, -6), "headr": Vector3(2, 60, 0), "hr": Vector3(-0.60, 1.30, 0.22), "way": Vector3(-0.99, 0.06, 0.06), "slip": 1.0},
		{"t": 25, "hip": Vector3(-0.10, 1.04, 0.10), "hipr": Vector3(4, -44, 0), "chestr": Vector3(2, -42, -8), "headr": Vector3(4, 80, 0), "hr": Vector3(-0.57, 1.38, 0.0), "way": Vector3(-0.56, 0.26, -0.78), "slip": 0.80},
		{"t": 36, "hr": Vector3(-0.54, 1.42, 0.02), "slip": 0.50},
		{"t": 46, "fl": Vector3(0.38, 0.08, 0.34), "slip": 0.20},
		{"t": 56, "all": true}],
	# They can no longer stand. He lifts it straight up, waits as long as a breath, and it falls across all of them.
	&"headsmans_sentence": [
		{"t": 9, "hip": Vector3(-0.04, 1.20, -0.04), "hipr": Vector3(-2, -20, 0), "chestr": Vector3(-10, -20, -4), "headr": Vector3(8, 36, 0), "hr": Vector3(-0.30, 1.84, 0.02), "way": Vector3(-0.28, 0.86, -0.40), "slip": 0.55, "er": Vector3(-0.8, 0.4, 0.4), "el": Vector3(0.8, 0.4, 0.4), "fr": Vector3(-0.30, 0, -0.22), "fl": Vector3(0.24, 0.06, 0.24)},
		{"t": 14, "hip": Vector3(0, 1.27, -0.04), "hipr": Vector3(-5, -10, 0), "chestr": Vector3(-14, -10, 0), "headr": Vector3(16, 18, 0), "hr": Vector3(-0.20, 2.02, 0.06), "way": Vector3(-0.04, 0.99, -0.12), "slip": 0.62, "fl": Vector3(0.20, 0, 0.16)},
		{"t": 27, "hip": Vector3(0, 1.28, -0.06), "chestr": Vector3(-17, -14, 0), "hr": Vector3(-0.20, 2.05, 0.04), "way": Vector3(-0.08, 0.97, -0.24), "slip": 0.62},
		{"t": 31, "hip": Vector3(0, 1.12, 0.14), "hr": Vector3(-0.44, 1.66, 0.72), "way": Vector3(-0.78, 0.20, 0.60), "slip": 0.96, "fl": Vector3(0.24, 0.10, 0.58)},
		{"t": 34, "hip": Vector3(0.04, 0.84, 0.30), "hipr": Vector3(26, 6, 0), "chestr": Vector3(32, 6, 2), "headr": Vector3(-30, -10, 0), "hr": Vector3(-0.12, 0.84, 1.06), "way": Vector3(0.0, -0.18, 0.98), "slip": 1.0, "flat": Vector3(0, 1, 0.1), "er": Vector3(-0.9, -0.3, -0.3), "el": Vector3(0.9, -0.3, -0.3), "fl": Vector3(0.28, 0, 0.78)},
		{"t": 37, "hard": true, "hip": Vector3(0.08, 0.78, 0.30), "hipr": Vector3(28, 30, 0), "chestr": Vector3(34, 34, 8), "headr": Vector3(-28, -58, 0), "hr": Vector3(0.34, 0.70, 0.86), "way": Vector3(0.96, -0.16, 0.20), "slip": 1.0},
		{"t": 50, "hip": Vector3(0.08, 0.76, 0.28), "chestr": Vector3(36, 36, 8), "hr": Vector3(0.36, 0.68, 0.82), "way": Vector3(0.96, -0.16, 0.02), "slip": 0.98},
		{"t": 62, "hip": Vector3(0.02, 1.02, 0.12), "way": Vector3(0.20, 0.30, 0.90), "slip": 0.40, "fl": Vector3(0.32, 0.07, 0.48)},
		{"t": 76, "all": true}],
	# Short back, knees bent; the pole runs through the front hand and stops, all of him in one line behind it.
	&"guard_piercer": [
		{"t": 7, "hip": Vector3(-0.02, 1.05, -0.18), "hipr": Vector3(9, 24, 0), "chestr": Vector3(9, 26, 2), "headr": Vector3(-4, -46, 0), "hr": Vector3(-0.20, 1.14, 0.28), "way": Vector3(0.03, 0.02, 1.0), "slip": 0.06, "flat": Vector3(1, 0, 0), "fl": Vector3(0.22, 0, 0.18), "fr": Vector3(-0.34, 0, -0.34)},
		{"t": 11, "hip": Vector3(-0.02, 1.00, -0.18), "fl": Vector3(0.22, 0.02, 0.20)},
		{"t": 14, "hip": Vector3(0, 1.00, 0.10), "fl": Vector3(0.22, 0.11, 0.56), "slip": 0.24},
		{"t": 17, "hard": true, "hip": Vector3(0.02, 0.91, 0.34), "hipr": Vector3(17, 14, 0), "chestr": Vector3(20, 14, 0), "headr": Vector3(-26, -26, 0), "hr": Vector3(-0.13, 1.14, 1.00), "way": Vector3(0.02, 0.0, 1.0), "slip": 0.86, "fl": Vector3(0.23, 0, 0.84), "fr": Vector3(-0.30, 0, -0.46)},
		{"t": 22, "hip": Vector3(0.02, 0.90, 0.35), "hr": Vector3(-0.13, 1.13, 1.01), "slip": 0.88},
		{"t": 28, "hip": Vector3(0, 1.02, 0.14), "hipr": Vector3(9, 18, 0), "chestr": Vector3(10, 20, 0), "headr": Vector3(-8, -34, 0), "hr": Vector3(-0.22, 1.16, 0.38), "way": Vector3(0.0, 0.08, 1.0), "slip": 0.24, "fl": Vector3(0.28, 0.06, 0.50)},
		{"t": 34, "fl": Vector3(0.36, 0, 0.26)},
		{"t": 44, "all": true}],
	# From over the right shoulder to beside the left foot. It is slow because it is heavy: he waits for it, twice.
	&"iron_verdict": [
		{"t": 9, "hip": Vector3(-0.04, 1.14, -0.06), "hipr": Vector3(2, -24, 0), "chestr": Vector3(-6, -26, -8), "headr": Vector3(6, 48, 0), "hr": Vector3(-0.50, 1.70, -0.02), "way": Vector3(-0.50, 0.74, -0.44), "slip": 0.28, "er": Vector3(-0.9, 0.2, 0.2), "el": Vector3(0.8, 0.2, 0.4), "flat": Vector3(1, 0, 0.4), "fl": Vector3(0.24, 0, 0.18), "fr": Vector3(-0.38, 0, -0.30)},
		{"t": 25, "hip": Vector3(-0.12, 1.05, -0.20), "hipr": Vector3(-3, -36, 0), "chestr": Vector3(-14, -34, -12), "headr": Vector3(12, 68, 0), "hr": Vector3(-0.50, 1.84, -0.14), "way": Vector3(-0.36, 0.42, -0.83), "slip": 0.54, "fl": Vector3(0.24, 0.02, 0.22)},
		{"t": 31, "hip": Vector3(-0.02, 1.18, 0.06), "hipr": Vector3(4, -14, 0), "hr": Vector3(-0.40, 1.94, 0.26), "way": Vector3(-0.62, 0.76, 0.18), "slip": 0.82, "fl": Vector3(0.26, 0.16, 0.54)},
		{"t": 35, "hip": Vector3(0.04, 0.88, 0.32), "hipr": Vector3(24, 12, 0), "chestr": Vector3(28, 12, 6), "headr": Vector3(-28, -22, 0), "hr": Vector3(-0.10, 0.94, 1.08), "way": Vector3(0.02, -0.26, 0.96), "slip": 0.96, "er": Vector3(-0.9, -0.3, -0.3), "el": Vector3(0.9, -0.3, -0.3), "fl": Vector3(0.28, 0, 0.80)},
		{"t": 38, "hard": true, "hip": Vector3(0.08, 0.80, 0.30), "hipr": Vector3(28, 28, 0), "chestr": Vector3(34, 32, 12), "headr": Vector3(-28, -54, 0), "hr": Vector3(0.30, 0.74, 0.94), "way": Vector3(0.78, -0.46, 0.42), "slip": 0.96},
		{"t": 47, "hip": Vector3(0.09, 0.77, 0.28), "hipr": Vector3(29, 31, 0), "chestr": Vector3(36, 35, 12), "hr": Vector3(0.35, 0.72, 0.84), "way": Vector3(0.86, -0.46, 0.22), "slip": 0.94},
		{"t": 58, "hip": Vector3(0.04, 0.94, 0.18), "chestr": Vector3(24, 24, 6), "hr": Vector3(0.06, 0.98, 0.86), "way": Vector3(0.62, 0.02, 0.76), "slip": 0.58},
		{"t": 68, "hr": Vector3(-0.18, 1.12, 0.62), "way": Vector3(-0.20, 0.42, 0.84), "slip": 0.26, "fl": Vector3(0.34, 0.08, 0.42)},
		{"t": 82, "all": true}]}

const WOLF: Dictionary = {
	# All of it turned away from them, the iron behind it on the ground. Then the iron goes, and it goes along.
	&"abyssal_fury": [
		{"t": 11.0, "hip": Vector3(-0.12, 0.74, -0.30), "hipr": Vector3(30, -40, -6), "chestr": Vector3(38, -58, -14), "neckr": Vector3(92, 62, 0), "look": Vector3(24, 34, 0), "jaw": 5.0, "hr": Vector3(-0.70, 0.68, -0.54), "aim": Vector3(-0.22, -0.20, -0.95), "out": 0.66, "hl": Vector3(0.20, 0.72, 0.68), "fl": Vector3(0.42, 0, 0.44), "fr": Vector3(-0.46, 0, -0.46)},
		{"t": 13.5, "jaw": 9.0, "hip": Vector3(-0.12, 0.72, -0.30), "hr": Vector3(-0.74, 0.70, -0.48)},
		{"t": 16.0, "hip": Vector3(-0.02, 0.88, 0.02), "hipr": Vector3(24, -12, 0), "hr": Vector3(-0.98, 0.94, 0.12), "aim": Vector3(-1.0, -0.06, 0.02), "jaw": 34.0},
		{"t": 18.5, "hip": Vector3(0.08, 0.94, 0.30), "hipr": Vector3(20, 28, 4), "chestr": Vector3(26, 38, 8), "neckr": Vector3(74, -34, 0), "look": Vector3(20, -12, 0), "hr": Vector3(-0.08, 0.98, 1.10), "aim": Vector3(0.06, 0.0, 1.0), "hl": Vector3(0.84, 0.92, -0.30), "fr": Vector3(-0.36, 0, 0.62), "fl": Vector3(0.38, 0, -0.26)},
		{"t": 21.0, "hr": Vector3(0.56, 0.88, 0.86), "aim": Vector3(0.98, -0.10, 0.18), "chestr": Vector3(28, 60, 12)},
		{"t": 27.0, "hip": Vector3(0.18, 0.78, 0.18), "hipr": Vector3(28, 44, 10), "chestr": Vector3(42, 66, 16), "neckr": Vector3(92, -64, 0), "look": Vector3(26, -32, 8), "hr": Vector3(0.64, 0.72, 0.26), "aim": Vector3(0.46, -0.34, -0.82), "out": 0.62, "hl": Vector3(0.88, 0.72, -0.44), "jaw": 18.0},
		{"t": 36.0, "hip": Vector3(0.12, 0.82, 0.12), "chestr": Vector3(38, 50, 12)},
		{"t": 50.0, "all": true}],
	# From where that one ended, low behind its left side: up through them, the legs first.
	&"abyssal_rise": [
		{"t": 5.0, "hip": Vector3(0.12, 0.60, 0.02), "hipr": Vector3(42, 38, 6), "chestr": Vector3(50, 56, 12), "neckr": Vector3(104, -50, 0), "look": Vector3(20, -24, 0), "jaw": 8.0, "hr": Vector3(0.60, 0.52, 0.22), "aim": Vector3(0.48, -0.10, -0.87), "out": 0.62, "fl": Vector3(0.44, 0, -0.18), "fr": Vector3(-0.38, 0, 0.50)},
		{"t": 9.0, "hip": Vector3(0.06, 0.80, 0.20), "hipr": Vector3(28, 16, 2), "hr": Vector3(0.36, 0.78, 0.62), "aim": Vector3(0.72, -0.26, 0.60), "jaw": 30.0},
		{"t": 11.0, "hip": Vector3(0.0, 1.00, 0.28), "hipr": Vector3(8, -4, 0), "chestr": Vector3(18, 6, 0), "neckr": Vector3(66, 0, 0), "look": Vector3(10, 0, 0), "hr": Vector3(-0.06, 1.12, 0.98), "aim": Vector3(0.02, 0.10, 1.0), "hl": Vector3(0.74, 0.80, -0.20), "fl": Vector3(0.36, 0, 0.56)},
		{"t": 14.0, "hip": Vector3(-0.04, 1.14, 0.18), "hipr": Vector3(-8, -16, 0), "chestr": Vector3(-10, -22, -6), "neckr": Vector3(38, 26, 0), "look": Vector3(4, 12, 0), "jaw": 46.0, "hr": Vector3(-0.40, 1.92, 0.44), "aim": Vector3(-0.20, 0.94, 0.28), "hl": Vector3(0.80, 1.10, 0.10)},
		{"t": 19.0, "hip": Vector3(-0.04, 1.12, 0.06), "chestr": Vector3(-16, -28, -6), "neckr": Vector3(32, 32, 0), "hr": Vector3(-0.50, 1.94, -0.04), "aim": Vector3(-0.12, 0.62, -0.78), "out": 0.62, "jaw": 34.0},
		{"t": 27.0, "chestr": Vector3(-8, -26, -4), "hr": Vector3(-0.62, 1.86, 0.04)},
		{"t": 44.0, "all": true}],
	# It is already up there. Everything comes down with it.
	&"abyssal_fall": [
		{"t": 6.0, "hip": Vector3(0, 1.12, -0.18), "hipr": Vector3(-10, -12, 0), "chestr": Vector3(-20, -24, -4), "neckr": Vector3(24, 26, 0), "look": Vector3(4, 10, 0), "jaw": 48.0, "hr": Vector3(-0.46, 1.96, -0.20), "aim": Vector3(-0.06, 0.30, -0.95), "out": 0.66, "hl": Vector3(0.66, 1.50, 0.30), "fl": Vector3(0.34, 0.24, 0.40)},
		{"t": 11.0, "hip": Vector3(0, 1.08, 0.14), "hr": Vector3(-0.26, 1.94, 0.58), "aim": Vector3(0.0, 0.88, 0.48)},
		{"t": 13.0, "hard": true, "hip": Vector3(0, 0.66, 0.36), "hipr": Vector3(40, 6, 0), "chestr": Vector3(40, 8, 4), "neckr": Vector3(94, -6, 0), "look": Vector3(42, 0, 0), "jaw": 16.0, "hr": Vector3(-0.10, 0.72, 1.22), "aim": Vector3(0, -0.30, 0.95), "hl": Vector3(0.78, 0.90, -0.40), "fl": Vector3(0.42, 0, 0.68), "fr": Vector3(-0.42, 0, -0.32)},
		{"t": 18.0, "hip": Vector3(0, 0.60, 0.34), "chestr": Vector3(44, 8, 4), "hr": Vector3(-0.10, 0.70, 1.20)},
		{"t": 30.0, "hr": Vector3(-0.10, 0.70, 1.18), "hip": Vector3(0, 0.60, 0.32), "chestr": Vector3(42, 6, 4), "jaw": 32.0, "aim": Vector3(0, -0.30, 0.95), "out": 0.66},
		{"t": 42.0, "hr": Vector3(-0.56, 0.62, 0.80), "aim": Vector3(-0.34, -0.24, 0.91), "hip": Vector3(0, 0.78, 0.16), "chestr": Vector3(40, -10, 0), "out": 0.58},
		{"t": 58.0, "all": true}],
	# Down on its hands, the haunches loaded under it. The run itself is its own gallop, not a pose.
	&"beast_crouch": [
		{"t": 6.0, "hip": Vector3(0, 0.66, -0.44), "hipr": Vector3(66, 0, 0), "chestr": Vector3(14, 0, 0), "neckr": Vector3(74, 0, 0), "look": Vector3(4, 0, 0), "jaw": 6.0, "hl": Vector3(0.22, 0.16, 0.52), "hr": Vector3(-0.22, 0.16, 0.46), "fl": Vector3(0.30, 0, -0.34), "fr": Vector3(-0.30, 0, -0.52)},
		{"t": 11.0, "hip": Vector3(0, 0.58, -0.54), "hipr": Vector3(70, 0, 0), "chestr": Vector3(10, 0, 0), "jaw": 20.0, "hl": Vector3(0.22, 0.14, 0.48), "hr": Vector3(-0.22, 0.14, 0.42)},
		{"t": 14.0, "hip": Vector3(0, 0.84, -0.16), "hipr": Vector3(74, 0, 0), "chestr": Vector3(2, 0, 0), "hl": Vector3(0.20, 0.34, 0.86), "hr": Vector3(-0.20, 0.30, 0.80)},
		{"t": 30.0, "all": true}],
	# Out of the gallop it comes up under them; the ground it was covering goes into the iron.
	&"beast_strike": [
		{"t": 4.0, "hip": Vector3(-0.04, 0.76, -0.06), "hipr": Vector3(48, -22, -4), "chestr": Vector3(26, -44, -8), "neckr": Vector3(84, 42, 0), "look": Vector3(16, 22, 0), "jaw": 12.0, "hr": Vector3(-0.76, 0.80, -0.36), "aim": Vector3(-0.48, -0.24, -0.84), "out": 0.62, "hl": Vector3(0.34, 0.66, 0.66), "fl": Vector3(0.36, 0, 0.42), "fr": Vector3(-0.40, 0.10, -0.40)},
		{"t": 8.0, "hr": Vector3(-0.96, 0.88, 0.16), "aim": Vector3(-0.98, -0.12, 0.12), "jaw": 40.0, "hip": Vector3(0, 0.92, 0.14)},
		{"t": 10.0, "hip": Vector3(0.04, 1.02, 0.34), "hipr": Vector3(14, 22, 2), "chestr": Vector3(18, 34, 8), "neckr": Vector3(64, -30, 0), "look": Vector3(14, -10, 0), "hr": Vector3(-0.12, 1.12, 1.14), "aim": Vector3(0.02, 0.14, 1.0), "hl": Vector3(0.84, 0.96, -0.30), "fr": Vector3(-0.36, 0, 0.66), "fl": Vector3(0.38, 0, -0.20)},
		{"t": 13.0, "hr": Vector3(0.54, 1.30, 0.94), "aim": Vector3(0.90, 0.40, 0.10), "chestr": Vector3(8, 54, 12)},
		{"t": 19.0, "hip": Vector3(0.14, 0.92, 0.24), "hipr": Vector3(18, 38, 8), "chestr": Vector3(20, 58, 14), "neckr": Vector3(76, -54, 0), "look": Vector3(20, -28, 6), "hr": Vector3(0.64, 1.36, 0.34), "aim": Vector3(0.48, 0.42, -0.77), "out": 0.62, "jaw": 22.0},
		{"t": 28.0, "hr": Vector3(0.48, 0.86, 0.48), "hip": Vector3(0.10, 0.76, 0.10), "chestr": Vector3(32, 42, 10), "neckr": Vector3(92, -44, 0)},
		{"t": 36.0, "hr": Vector3(-0.10, 0.74, 0.92), "aim": Vector3(0.10, -0.16, 0.98)},
		{"t": 48.0, "all": true}],
	# It takes hold low down with both hands. The iron comes up slowly, for it is heavy. It does not go down slowly.
	&"earthbreaker": [
		{"t": 12.0, "hip": Vector3(0, 0.66, -0.12), "hipr": Vector3(36, -6, 0), "chestr": Vector3(50, -8, 0), "neckr": Vector3(100, 10, 0), "look": Vector3(26, 0, 0), "jaw": 6.0, "hr": Vector3(-0.20, 0.60, 1.02), "aim": Vector3(-0.10, -0.24, 0.96), "out": 0.50, "both": 1.0, "fl": Vector3(0.46, 0, 0.20), "fr": Vector3(-0.48, 0, -0.10)},
		{"t": 20.0, "hip": Vector3(0, 0.70, -0.20), "chestr": Vector3(40, -8, 0), "hr": Vector3(-0.20, 0.90, 0.98), "aim": Vector3(-0.06, 0.30, 0.95)},
		{"t": 31.0, "hip": Vector3(0, 0.82, -0.26), "hipr": Vector3(12, -4, 0), "chestr": Vector3(6, -6, 0), "neckr": Vector3(58, 6, 0), "look": Vector3(14, 0, 0), "jaw": 18.0, "hr": Vector3(-0.20, 1.62, 0.44), "aim": Vector3(0.0, 0.96, 0.24)},
		{"t": 40.0, "hip": Vector3(0, 1.08, -0.18), "hipr": Vector3(-8, -2, 0), "chestr": Vector3(-20, -4, 0), "neckr": Vector3(28, 4, 0), "look": Vector3(6, 0, 0), "jaw": 46.0, "hr": Vector3(-0.18, 1.98, 0.10), "aim": Vector3(0, 0.66, -0.75), "out": 0.60},
		{"t": 44.0, "hip": Vector3(0, 1.10, -0.12), "chestr": Vector3(-23, -4, 0), "hr": Vector3(-0.18, 2.00, 0.10), "aim": Vector3(0, 0.56, -0.82)},
		{"t": 47.5, "hip": Vector3(0, 1.02, 0.16), "hr": Vector3(-0.16, 1.86, 0.62), "aim": Vector3(0, 0.86, 0.50), "fl": Vector3(0.44, 0.10, 0.40)},
		{"t": 50.0, "hard": true, "hip": Vector3(0, 0.62, 0.32), "hipr": Vector3(40, 2, 0), "chestr": Vector3(38, 2, 0), "neckr": Vector3(92, 0, 0), "look": Vector3(40, 0, 0), "jaw": 14.0, "hr": Vector3(-0.12, 0.72, 1.20), "aim": Vector3(0, -0.30, 0.95), "out": 0.66, "fl": Vector3(0.48, 0, 0.62), "fr": Vector3(-0.48, 0, -0.28)},
		{"t": 56.0, "hip": Vector3(0, 0.56, 0.28), "hipr": Vector3(44, 2, 0), "chestr": Vector3(43, 2, 0)},
		{"t": 68.0, "hip": Vector3(0, 0.54, 0.26), "chestr": Vector3(41, 2, 0), "jaw": 34.0, "hr": Vector3(-0.12, 0.68, 1.16), "aim": Vector3(0, -0.30, 0.95), "both": 1.0},
		{"t": 78.0, "both": 0.0, "hr": Vector3(-0.54, 0.64, 0.82), "aim": Vector3(-0.36, -0.26, 0.90), "hip": Vector3(0, 0.74, 0.08), "chestr": Vector3(44, -8, 0), "out": 0.56},
		{"t": 94.0, "all": true}]}

## Which one it takes up from, and at which tick of that one it is as a rule left.
const AFTER: Dictionary = {&"headsmans_return": [&"headsmans_reap", 40], &"headsmans_sentence": [&"headsmans_return", 30], &"abyssal_rise": [&"abyssal_fury", 28], &"abyssal_fall": [&"abyssal_rise", 20]}
## From when to when the iron draws a stroke in the air.
const STROKES: Dictionary = {&"headsmans_reap": Vector2i(21, 32), &"headsmans_return": Vector2i(12, 23), &"headsmans_sentence": Vector2i(30, 39), &"guard_piercer": Vector2i(15, 18), &"iron_verdict": Vector2i(31, 40),
	&"abyssal_fury": Vector2i(15, 24), &"abyssal_rise": Vector2i(8, 17), &"abyssal_fall": Vector2i(10, 15), &"beast_strike": Vector2i(7, 16), &"earthbreaker": Vector2i(46, 52)}


## Gives a body every art that is made for it. Call it once, after the body is in the tree.
static func teach(rig: HeroRig) -> void:
	if rig is HeroReeve:
		var man := rig as HeroReeve
		for id: StringName in MAN:
			rig.moves[String(id)] = ArtPose.new(man._flow(MAN[id]), _left(rig, id))
			HeroReeve.STROKES[String(id)] = Vector2(STROKES[id])
	elif rig is WolfReeve:
		rig.rest["both"] = 0.0
		for id: StringName in WOLF:
			rig.moves[String(id)] = ArtPose.new(Keyed.new(rig.rest, WOLF[id]), _left(rig, id))
			if STROKES.has(id):
				WolfReeve.FORKED[String(id)] = STROKES[id]


static func _left(rig: HeroRig, id: StringName) -> Dictionary:
	return (rig.moves[String(AFTER[id][0])] as ArtPose).at(float(AFTER[id][1])) if AFTER.has(id) else {}
