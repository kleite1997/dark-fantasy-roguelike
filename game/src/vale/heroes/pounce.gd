class_name Pounce
extends ArtPose
## The wolf's leap at someone out of reach. It folds up over its hind legs, they throw it, and it goes low and long with its head at whoever
## it wants. It comes down on its hands: the elbows take it, the back comes down after them, and only then do the hind feet land under
## it. It does not end on two legs; whoever plays it goes on from there (WolfReeve gets up from its hands, or gallops on).

const OFF: float = 7.0               # the tick its feet leave the ground
const HANDS: Vector2 = Vector2(12.5, 17.0)     # when its hands go down, and are there
const FEET: Vector2 = Vector2(22.0, 23.5)      # when the left foot is there, and the right
const HIGH: float = 0.42             # metres at the top of it
const UPON: Array = [["hl", 12.5, 17.0, Vector3(0.27, 0, 0.92), 27.0], ["hr", 13.5, 17.6, Vector3(-0.30, 0, 0.84), 29.0]]
const LEAPT: Array = [
	{"t": 5.0, "hip": Vector3(0, 0.66, -0.46), "hipr": Vector3(74, 0, 0), "chestr": Vector3(8, 0, 0), "neckr": Vector3(74, 0, 0), "look": Vector3(12, 0, 0), "jaw": 10.0, "hr": Vector3(-0.30, 0.16, 0.34), "hl": Vector3(0.30, 0.16, 0.40), "fl": Vector3(0.26, 0, -0.30), "fr": Vector3(-0.26, 0, -0.42)},
	{"t": 8.0, "hip": Vector3(0, 0.86, 0.06), "hipr": Vector3(58, 0, 0), "chestr": Vector3(-6, 0, 0), "neckr": Vector3(60, 0, 0), "look": Vector3(4, 0, 0), "jaw": 26.0, "hr": Vector3(-0.34, 0.98, 0.96), "hl": Vector3(0.34, 0.94, 1.02), "fl": Vector3(0.20, 0.10, -0.86), "fr": Vector3(-0.22, 0.04, -0.98), "rl": 40.0, "rr": 46.0},
	{"t": 12.0, "hip": Vector3(0, 0.92, 0.04), "hipr": Vector3(74, 0, 0), "chestr": Vector3(-14, 0, 0), "neckr": Vector3(66, 0, 0), "look": Vector3(12, 0, 0), "jaw": 40.0, "hr": Vector3(-0.40, 1.06, 1.22), "hl": Vector3(0.40, 1.06, 1.26), "fl": Vector3(0.22, 0.52, -0.92), "fr": Vector3(-0.24, 0.44, -1.02), "rl": 50.0, "rr": 50.0},
	{"t": 17.0, "hip": Vector3(0, 0.98, -0.10), "hipr": Vector3(94, 0, 0), "chestr": Vector3(10, 0, 0), "neckr": Vector3(96, 0, 0), "look": Vector3(40, 0, 0), "jaw": 8.0, "hr": Vector3(-0.30, 0.10, 0.84), "hl": Vector3(0.27, 0.10, 0.92), "fl": Vector3(0.24, 0.46, -0.66), "fr": Vector3(-0.26, 0.40, -0.76), "rl": 34.0, "rr": 34.0},
	{"t": 20.0, "hip": Vector3(0, 0.82, 0.02), "hipr": Vector3(86, 0, 0), "chestr": Vector3(26, 0, 0), "neckr": Vector3(98, 0, 0), "look": Vector3(40, 0, 0), "fl": Vector3(0.32, 0.20, -0.18), "fr": Vector3(-0.32, 0.26, -0.40), "rl": 0.0, "rr": 0.0},
	{"t": 23.5, "hip": Vector3(0, 0.66, 0.0), "hipr": Vector3(66, 0, 0), "chestr": Vector3(40, 0, 0), "neckr": Vector3(92, 0, 0), "look": Vector3(32, 0, 0), "jaw": 20.0, "fl": Vector3(0.36, 0.0, 0.10), "fr": Vector3(-0.38, 0.0, -0.12), "hr": Vector3(-0.30, 0.02, 0.84), "hl": Vector3(0.27, 0.02, 0.92)},
	{"t": 31.0, "hip": Vector3(0, 0.76, -0.16), "hipr": Vector3(52, 3, 0), "chestr": Vector3(38, 5, 0), "neckr": Vector3(84, -10, 0), "look": Vector3(14, -14, 8), "jaw": 30.0, "hr": Vector3(-0.44, 0.30, 0.66), "hl": Vector3(0.40, 0.34, 0.66), "fl": Vector3(0.36, 0.0, 0.10), "fr": Vector3(-0.38, 0.0, -0.12)}]


static func of(rest: Dictionary) -> Pounce:
	return Pounce.new(Keyed.new(rest, LEAPT), {}, UPON)


## How far down on all fours it is: stretched out in the air, and half up again when it is over.
static func prone(t: float) -> float:
	return smoothstep(4.0, 12.0, t) * lerpf(1.0, 0.62, smoothstep(24.0, 31.0, t))


## In the air its feet belong to its body; before and after they belong to the ground.
func stand(here: Transform3D, t: float, were: Dictionary) -> void:
	super(here, t, were)
	for limb: String in ["fl", "fr"]:
		var lands := FEET.x if limb == "fl" else FEET.y
		if t > OFF and t < lands:
			var way: Vector3 = _sample(_tracks[limb], t)
			_shown[limb] = way
			_stood[limb] = here * way
			_from[limb] = _stood[limb]

