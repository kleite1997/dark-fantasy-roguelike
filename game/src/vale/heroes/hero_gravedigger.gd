class_name HeroGravedigger
extends HeroRig
## The Gravedigger, built like the dead of the Vale: few faces, one colour per face, dirt from the shader. He faces +Z.
## Joints are solved, not baked: feet stay where they stand, hands stay on what they hold, cloth and chain have weight.
## Reads what it is told to play and never changes the fight.

const COAT: Color = Color(0.345, 0.31, 0.315)
const HOOD: Color = Color(0.265, 0.24, 0.265)
const WRAP: Color = Color(0.36, 0.28, 0.225)
const APRON: Color = Color(0.37, 0.285, 0.23)
const WOOD: Color = Color(0.42, 0.37, 0.33)
const WOOD_DARK: Color = Color(0.32, 0.275, 0.25)
const SCRATCH: Color = Color(0.72, 0.60, 0.46)
const COLD: Color = Color(0.30, 0.86, 0.80, 0.0)

# tied on aslant, so his hood and one shoulder can be seen from behind
const BACK: Vector3 = Vector3(0.20, 0.24, -0.46)
const BACK_TILT: Vector3 = Vector3(-6, 0, -30)
const BOX: float = 0.86  # how large the coffin is against its drawing

## Channels. Angles in degrees: x leans forward, y turns to his left, z tips to his right side. Coffin off his back: `cof` is
## (angle over the shoulders from straight behind, distance, sideways), `cofa` how it lies.
const REST: Dictionary = {
	"hip": Vector3(0, 0.84, 0.0), "hipr": Vector3(8, -14, 0), "chestr": Vector3(20, -6, 0), "headr": Vector3(6, 14, 0),
	"fl": Vector3(0.24, 0, 0.30), "fr": Vector3(-0.30, 0, -0.26), "hr": Vector3(-0.46, 0.84, 0.28), "hl": Vector3(0.20, 1.22, 0.42),
	"grip": 0.0, "back": 1.0, "cof": Vector3(-10, 0.9, 0), "cofa": Vector3(-60, 0, 0), "lid": 0.0, "arms": 0.0, "sling": 0.0}

const BURIAL: Array = [
	{"t": 0.0, "all": true},
	# he sinks under it and takes the chain over his shoulder
	{"t": 9.0, "hip": Vector3(0.02, 0.66, -0.04), "hipr": Vector3(18, -30, 0), "chestr": Vector3(34, -26, 4), "headr": Vector3(-10, 40, 0),
		"grip": 1.0, "sling": 1.0, "back": 1.0, "fl": Vector3(0.26, 0, 0.30), "fr": Vector3(-0.30, 0, -0.26)},
	# the lid side falls away from his back, and he turns with it
	{"t": 17.0, "back": 0.0, "cof": Vector3(-14, 1.35, -0.42), "cofa": Vector3(-104, 14, 0), "hip": Vector3(-0.06, 0.76, -0.14), "hipr": Vector3(-4, -46, 0),
		"chestr": Vector3(-6, -34, 6), "headr": Vector3(4, 58, 0), "fr": Vector3(-0.32, 0, -0.30), "fl": Vector3(0.26, 0, 0.32)},
	# furthest back: everything is wound up
	{"t": 23.0, "cof": Vector3(-24, 1.62, -0.50), "cofa": Vector3(-116, 16, 0), "hip": Vector3(-0.06, 0.70, -0.16), "hipr": Vector3(-10, -52, 0),
		"chestr": Vector3(-20, -38, 8), "headr": Vector3(10, 66, 0), "fr": Vector3(-0.32, 0, -0.30), "fl": Vector3(0.28, 0.06, 0.40)},
	{"t": 30.0, "cof": Vector3(78, 1.85, -0.16), "cofa": Vector3(-20, 4, 0), "hip": Vector3(0.02, 0.92, 0.16), "hipr": Vector3(-8, -10, 0),
		"chestr": Vector3(-26, -4, 0), "headr": Vector3(-6, 14, 0), "fl": Vector3(0.24, 0.16, 0.72), "fr": Vector3(-0.32, 0.03, -0.26)},
	# down
	{"t": 35.0, "hard": true, "cof": Vector3(210, 2.44, 0.0), "cofa": Vector3(97, 0, 0), "hip": Vector3(0.04, 0.56, 0.36), "hipr": Vector3(34, 12, 0),
		"chestr": Vector3(46, 10, 0), "headr": Vector3(-34, -10, 0), "fl": Vector3(0.26, 0, 0.78), "fr": Vector3(-0.32, 0.05, -0.24), "lid": 0.0, "arms": 0.0},
	{"t": 39.0, "cof": Vector3(206, 2.42, 0.02), "cofa": Vector3(86, 0, 5), "hip": Vector3(0.04, 0.60, 0.33), "hipr": Vector3(28, 10, 0), "chestr": Vector3(38, 8, 0), "lid": 0.0, "arms": 0.0},
	{"t": 43.0, "cof": Vector3(209, 2.44, 0.0), "cofa": Vector3(91, 0, 0), "lid": 118.0, "arms": 0.35, "headr": Vector3(-40, 0, 0)},
	{"t": 48.0, "lid": 126.0, "arms": 1.0, "hip": Vector3(0.04, 0.66, 0.26), "hipr": Vector3(22, 6, 0), "chestr": Vector3(26, 4, 0)},
	{"t": 54.0, "lid": 120.0, "arms": 0.94, "hip": Vector3(0.04, 0.64, 0.22), "chestr": Vector3(28, 2, 0)},
	# she takes them in and shuts it herself
	{"t": 62.0, "hard": true, "lid": 0.0, "arms": 0.0, "cof": Vector3(209, 2.44, 0.0), "cofa": Vector3(91, 0, 0), "headr": Vector3(-34, 0, 0), "chestr": Vector3(34, 0, 0), "hip": Vector3(0.04, 0.62, 0.28)},
	{"t": 68.0, "cof": Vector3(207, 2.36, 0.0), "cofa": Vector3(93, 0, 0), "hip": Vector3(0.0, 0.62, 0.02), "hipr": Vector3(4, 0, 0), "chestr": Vector3(4, 0, 0), "headr": Vector3(0, 0, 0),
		"fl": Vector3(0.26, 0, 0.78), "fr": Vector3(-0.32, 0, -0.24), "back": 0.0},
	{"t": 75.0, "cof": Vector3(96, 1.75, -0.12), "cofa": Vector3(40, -6, 0), "hip": Vector3(-0.02, 0.84, -0.10), "hipr": Vector3(-6, -8, 0), "chestr": Vector3(-14, -6, 0), "headr": Vector3(-14, 0, 0), "grip": 1.0,
		"fl": Vector3(0.25, 0.08, 0.52)},
	# and it comes home: the weight drives him down
	{"t": 82.0, "hard": true, "back": 1.0, "cof": Vector3(8, 0.7, 0), "cofa": Vector3(-6, 0, 0), "hip": Vector3(0.0, 0.64, 0.04), "hipr": Vector3(22, -10, 0), "chestr": Vector3(44, -6, 0), "headr": Vector3(-8, 8, 0),
		"fl": Vector3(0.24, 0, 0.30), "fr": Vector3(-0.30, 0, -0.26), "sling": 1.0, "grip": 0.9},
	{"t": 88.0, "hip": Vector3(0.0, 0.70, 0.02), "chestr": Vector3(36, -6, 0), "grip": 0.2, "sling": 0.4},
	{"t": 98.0, "all": true}]


const PLANT: Array = [
	{"t": 0.0, "all": true},
	{"t": 7.0, "hip": Vector3(0.02, 0.66, -0.04), "hipr": Vector3(18, -24, 0), "chestr": Vector3(36, -20, 4), "headr": Vector3(-10, 30, 0), "grip": 1.0, "sling": 1.0, "back": 1.0},
	{"t": 13.0, "back": 0.0, "cof": Vector3(70, 1.05, 0.55), "cofa": Vector3(-4, 80, 0), "hip": Vector3(-0.02, 0.88, 0.0), "chestr": Vector3(-14, 30, 0), "headr": Vector3(0, 0, 0)},
	{"t": 19.0, "hard": true, "cof": Vector3(-46, 0.79, 0.95), "cofa": Vector3(0, 180, 0), "hip": Vector3(0.10, 0.60, 0.06), "hipr": Vector3(18, 26, 0), "chestr": Vector3(34, 22, -8), "headr": Vector3(-16, 10, 0), "grip": 1.0, "back": 0.0},
	{"t": 24.0, "hip": Vector3(0.06, 0.68, 0.04), "chestr": Vector3(24, 10, 0), "grip": 0.5, "sling": 0.6},
	{"t": 30.0, "all": true}]

## He leans his whole weight on the chain; it comes when it comes.
const RECALL: Array = [
	{"t": 0.0, "all": true},
	{"t": 6.0, "hip": Vector3(0, 0.66, 0.14), "hipr": Vector3(20, -10, 0), "chestr": Vector3(30, -6, 0), "headr": Vector3(-30, 0, 0), "sling": 1.0, "hl": Vector3(0.10, 1.10, 0.72), "hr": Vector3(-0.08, 1.06, 0.58)},
	{"t": 13.0, "hip": Vector3(-0.04, 0.66, -0.26), "hipr": Vector3(-14, -40, 0), "chestr": Vector3(-24, -40, 0), "headr": Vector3(10, 50, 0), "hl": Vector3(-0.22, 1.10, 0.10), "hr": Vector3(-0.48, 1.00, -0.16),
		"fl": Vector3(0.24, 0, 0.44), "fr": Vector3(-0.34, 0, -0.46), "sling": 1.0},
	{"t": 22.0, "hip": Vector3(-0.02, 0.70, -0.22), "hipr": Vector3(-10, -30, 0), "chestr": Vector3(-16, -26, 0), "headr": Vector3(4, 30, 0), "hl": Vector3(-0.10, 1.20, 0.10), "hr": Vector3(-0.40, 1.12, -0.10)},
	{"t": 28.0, "hard": true, "hip": Vector3(0, 0.62, 0.10), "hipr": Vector3(24, -8, 0), "chestr": Vector3(44, -6, 0), "headr": Vector3(-8, 8, 0), "sling": 1.0, "fl": Vector3(0.24, 0, 0.30), "fr": Vector3(-0.30, 0, -0.26)},
	{"t": 40.0, "all": true}]

## The spade, both ways: `way` is where the blade points from his hands.
const CUT_A: Array = [
	{"t": 0.0, "all": true},
	{"t": 4.0, "swing": 1.0, "way": Vector3(-0.95, 0.35, -0.55), "hip": Vector3(-0.05, 0.76, -0.06), "hipr": Vector3(2, -44, 0), "chestr": Vector3(6, -46, 0), "headr": Vector3(0, 70, 0), "hr": Vector3(-0.42, 1.14, 0.06), "hl": Vector3(-0.14, 1.20, 0.16)},
	{"t": 8.0, "hard": true, "swing": 1.0, "way": Vector3(0.75, -0.10, 0.75), "hip": Vector3(0.06, 0.72, 0.16), "hipr": Vector3(16, 26, 0), "chestr": Vector3(24, 34, 0), "headr": Vector3(-14, -40, 0), "hr": Vector3(0.06, 1.02, 0.62), "hl": Vector3(0.26, 1.08, 0.48), "fl": Vector3(0.24, 0, 0.52)},
	{"t": 12.0, "way": Vector3(1.0, 0.12, -0.12), "chestr": Vector3(18, 52, 0), "hr": Vector3(0.22, 1.06, 0.42), "hl": Vector3(0.44, 1.12, 0.22)},
	{"t": 24.0, "all": true}]
const CUT_B: Array = [
	{"t": 0.0, "swing": 1.0, "way": Vector3(1.0, 0.12, -0.12), "chestr": Vector3(18, 52, 0), "hipr": Vector3(10, 20, 0), "headr": Vector3(-6, -50, 0), "hr": Vector3(0.22, 1.06, 0.42), "hl": Vector3(0.44, 1.12, 0.22)},
	{"t": 4.0, "swing": 1.0, "way": Vector3(0.80, 0.55, -0.45), "chestr": Vector3(4, 62, 0), "hr": Vector3(0.20, 1.20, 0.34), "hl": Vector3(0.42, 1.26, 0.12)},
	{"t": 8.0, "hard": true, "swing": 1.0, "way": Vector3(-0.70, -0.16, 0.80), "hip": Vector3(-0.03, 0.70, 0.18), "hipr": Vector3(18, -22, 0), "chestr": Vector3(26, -30, 0), "headr": Vector3(-14, 40, 0), "hr": Vector3(-0.30, 0.98, 0.56), "hl": Vector3(-0.02, 1.04, 0.56), "fr": Vector3(-0.28, 0, 0.36), "fl": Vector3(0.24, 0, -0.10)},
	{"t": 13.0, "way": Vector3(-1.0, 0.05, 0.05), "chestr": Vector3(18, -48, 0)},
	{"t": 24.0, "all": true}]

var pivot: Vector3 = Vector3(0, 1.42, 0.05)
var coffin: Transform3D             # world space
var grabbed: Array[Vector3] = []     # world places the wife reaches for
var away: bool = false               # the coffin stands somewhere without him
var stand: Transform3D               # where, when it does
var hungry: float = 0.0              # how far the lid is open while it stands
var _links: MultiMeshInstance3D
var _glow: OmniLight3D
var _jolt: float = 0.0


func _build() -> void:
	rest = REST.duplicate()
	rest.merge({"swing": 0.0, "way": Vector3(-0.34, -0.50, 0.80)})
	moves = {"burial": Keyed.new(rest, BURIAL), "plant": Keyed.new(rest, PLANT), "recall": Keyed.new(rest, RECALL), "cut_a": Keyed.new(rest, CUT_A), "cut_b": Keyed.new(rest, CUT_B)}
	_add_parts(BODY)
	_add_parts(["spade", "coffin", "lid", "her_upper_l", "her_upper_r", "her_fore_l", "her_fore_r", "her_hand_l", "her_hand_r"])
	for i: int in 11:  # the coat, all the way round, longer behind
		var a := TAU * i / 11.0
		var behind := 0.5 - 0.5 * cos(a)
		_cloth.add(5, 0.50 + 0.30 * behind + 0.08 * (i % 3), 0.27, 0.06, COAT if i % 3 else HOOD, Vector3(cos(a), 0, -sin(a)), 0.10)
	for i: int in 7:   # the mantle over his shoulders
		_cloth.add(3, 0.24 + 0.07 * (i % 2), 0.22, 0.05, HOOD, Vector3(cos(TAU * i / 7.0), 0, -sin(TAU * i / 7.0)), 0.25)
	for i: int in 3:   # rags torn from the coffin ropes
		_cloth.add(5, 0.55 + 0.12 * i, 0.10, 0.03, WRAP, Vector3.RIGHT, 0.0)
	var link := LowPoly.new()
	link.paint = IRON
	link.box(Vector3.ZERO, Vector3(0.075, 0.035, 0.125))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = link.mesh()
	mm.instance_count = 140
	_links = MultiMeshInstance3D.new()
	_links.multimesh = mm
	_links.material_override = _mat
	_links.top_level = true
	_links.custom_aabb = WIDE
	add_child(_links)
	_glow = OmniLight3D.new()
	_glow.top_level = true
	_glow.light_color = Color(0.35, 0.95, 0.85)
	_glow.omni_range = 5.0
	_glow.light_energy = 0.0
	add_child(_glow)


# --- shapes: every limb hangs down from its joint ----------------------------------------------------

func _shape(id: String, m: LowPoly) -> void:
	match id.trim_suffix("_l").trim_suffix("_r"):
		"hips":
			m.lift = 0.8
			m.paint = COAT
			m.cone(Vector3(0, -0.20, 0), 0.27, 0.235, 0.30, 7, Vector3.ZERO, 0.85)
			m.paint = WRAP
			m.cone(Vector3(0, 0.05, 0), 0.255, 0.25, 0.075, 8, Vector3.ZERO, 0.88)
			m.paint = APRON
			m.box(Vector3(0.0, -0.24, 0.235), Vector3(0.30, 0.52, 0.04), Vector3(-0.10, 0, 0.03), 0.05)
			m.paint = IRON
			m.box(Vector3(-0.13, 0.09, 0.225), Vector3(0.09, 0.09, 0.05))
		"chest":  # broad, bent by the load
			m.lift = 0.95
			m.paint = COAT
			_bone(m, Vector3(0, -0.02, 0), Vector3(0, 0.30, 0.0), 0.245, 0.33, 7)
			_bone(m, Vector3(0, 0.28, 0.0), Vector3(0, 0.56, 0.05), 0.34, 0.24, 7)
			m.stone(Vector3(0, 0.50, -0.03), Vector3(0.40, 0.20, 0.25), 0.10, 3)
			m.paint = HOOD
			for x: float in [-1.0, 1.0]:
				m.stone(Vector3(x * 0.35, 0.47, 0.02), Vector3(0.17, 0.155, 0.18), 0.12, 5 + int(x))
			m.cone(Vector3(0, 0.44, 0.03), 0.30, 0.15, 0.20, 8, Vector3(0.25, 0, 0), 0.9)
			m.paint = IRON  # the chain that holds her on, across his chest
			for s: float in [-1.0, 1.0]:
				for i: int in 7:
					var k := i / 6.0
					m.box(Vector3(s * lerpf(0.27, -0.20, k), lerpf(0.57, 0.04, k), 0.21 + sin(k * PI) * 0.13), Vector3(0.10, 0.045 if i % 2 else 0.085, 0.05), Vector3(0, 0, s * 0.85))
		"head":  # a hood and nothing in it
			m.lift = 1.5
			m.paint = HOOD
			m.stone(Vector3(0, 0.13, 0.03), Vector3(0.175, 0.21, 0.20), 0.08, 4)
			m.cone(Vector3(0, 0.22, -0.03), 0.13, 0.02, 0.20, 5, Vector3(-0.75, 0, 0.1))
			m.cone(Vector3(0, 0.08, 0.14), 0.155, 0.12, 0.13, 6, Vector3(PI / 2, 0, 0), 1.25)
			m.paint = VOID
			m.cone(Vector3(0, 0.08, 0.255), 0.115, 0.10, 0.025, 6, Vector3(PI / 2, 0, 0), 1.25)
			m.paint = HOOD
			for i: int in 5:
				m.box(Vector3((i - 2) * 0.05, 0.02 - 0.03 * (i % 2), 0.285), Vector3(0.035, 0.20 + 0.05 * (i % 2), 0.015), Vector3(0.05, 0, 0.05 * (i - 2)))
		"thigh":
			m.lift = 0.8
			m.paint = COAT
			_bone(m, Vector3(0, 0.04, 0), Vector3(0, -THIGH, 0), 0.155, 0.105)
		"shin":
			m.lift = 0.45
			m.paint = COAT
			_bone(m, Vector3(0, 0.03, 0), Vector3(0, -SHIN, 0), 0.115, 0.08)
			m.paint = WRAP
			for i: int in 4:
				m.cone(Vector3(0, -0.12 - i * 0.085, 0), 0.115 - i * 0.008, 0.112 - i * 0.008, 0.045, 6, Vector3(0.12 * (1 if i % 2 else -1), 0, 0.10))
		"foot":
			m.lift = 0.0
			m.paint = WOOD_DARK
			m.box(Vector3(0, 0.05, 0.07), Vector3(0.17, 0.10, 0.34), Vector3.ZERO, 0.03).box(Vector3(0, 0.11, -0.01), Vector3(0.15, 0.10, 0.17), Vector3.ZERO, 0.02)
		"upper":
			m.lift = 1.4
			m.paint = COAT
			_bone(m, Vector3(0, 0.05, 0), Vector3(0, -UPPER * 0.72, 0), 0.135, 0.125)
			m.cone(Vector3(0, -UPPER * 0.70, 0), 0.15, 0.13, 0.07, 7)
			m.paint = SKIN
			_bone(m, Vector3(0, -UPPER * 0.6, 0), Vector3(0, -UPPER, 0), 0.09, 0.08)
		"fore":
			m.lift = 1.1
			m.paint = SKIN
			_bone(m, Vector3(0, 0.03, 0), Vector3(0, -FORE, 0), 0.09, 0.06)
			m.paint = IRON  # what is left of the chain, wound round
			for i: int in 5:
				m.cone(Vector3(0, -0.09 - i * 0.05, 0), 0.10 - i * 0.004, 0.10 - i * 0.004, 0.028, 6, Vector3(0.16, 0, 0.18 * (1 if i % 2 else -1)))
		"fist":
			m.lift = 1.0
			m.paint = SKIN
			m.stone(Vector3(0, -0.05, 0.01), Vector3(0.075, 0.08, 0.085), 0.12, 2)
			for i: int in 4:
				m.box(Vector3((i - 1.5) * 0.036, -0.075, 0.065), Vector3(0.032, 0.08, 0.045), Vector3(0.3, 0, 0))
			if id.ends_with("_l"):
				m.paint = EDGE
				m.box(Vector3(0.018, -0.05, 0.085), Vector3(0.04, 0.02, 0.05))
		"spade":  # held at the origin; the blade is down -Y
			m.lift = 0.9
			m.paint = WOOD
			_bone(m, Vector3(0, 0.52, 0), Vector3(0, -0.80, 0), 0.028, 0.032, 5)
			m.box(Vector3(0, 0.54, 0), Vector3(0.22, 0.05, 0.05))
			m.paint = IRON
			_bone(m, Vector3(0, -0.68, 0), Vector3(0, -0.92, 0), 0.045, 0.055, 6)
			m.slab(PackedVector2Array([Vector2(-0.17, -0.88), Vector2(0.17, -0.88), Vector2(0.185, -1.12), Vector2(0.10, -1.34), Vector2(0.0, -1.50), Vector2(-0.10, -1.34), Vector2(-0.185, -1.12)]), 0.035)
			m.paint = EDGE
			m.slab(PackedVector2Array([Vector2(0.185, -1.12), Vector2(0.10, -1.34), Vector2(0.0, -1.50), Vector2(-0.10, -1.34), Vector2(-0.185, -1.12), Vector2(-0.075, -1.28), Vector2(0.0, -1.40), Vector2(0.075, -1.28)]), 0.05)
		"coffin":  # upright, the open side to -Z
			m.lift = 1.0
			var rim := _outline(1.0)
			m.paint = WOOD_DARK
			m.at = Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.17))
			m.slab(rim, 0.05)
			m.at = Transform3D.IDENTITY
			for i: int in rim.size():
				var a := rim[i]
				var b := rim[(i + 1) % rim.size()]
				var along := b - a
				m.at = Transform3D(Basis(Vector3.BACK, atan2(-along.x, along.y)), Vector3((a.x + b.x) * 0.5, (a.y + b.y) * 0.5, 0.0))
				m.paint = WOOD if i % 2 else WOOD_DARK
				m.box(Vector3.ZERO, Vector3(0.055, along.length() + 0.03, 0.36))
				m.paint = IRON
				m.box(Vector3(0, along.length() * 0.5, -0.12), Vector3(0.09, 0.13, 0.14)).box(Vector3(0, along.length() * 0.5, 0.13), Vector3(0.09, 0.13, 0.10))
			m.at = Transform3D.IDENTITY
			m.paint = Color(0.10, 0.34, 0.33, 0.0)  # what is in there with her
			var deep := PackedVector2Array()
			for p: Vector2 in _outline(0.90):
				deep.append(p)
			m.at = Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.13))
			m.slab(deep, 0.02)
			m.at = Transform3D.IDENTITY
			m.paint = WRAP  # ropes
			for y: float in [-0.34, 0.12]:
				m.box(Vector3(0, y, 0.21), Vector3(0.72, 0.055, 0.05), Vector3(0, 0, 0.06))
		"lid":  # hinged on its left edge: the hinge is the origin
			m.lift = 1.0
			m.at = Transform3D(Basis.IDENTITY, Vector3(-0.36, 0, -0.03))
			var o := _outline(1.04)
			for i: int in 4:  # planks, one of them broken where the arms come through
				var x0 := -0.38 + i * 0.19
				var plank := PackedVector2Array([Vector2(x0 + 0.006, -2), Vector2(x0 + 0.184, -2), Vector2(x0 + 0.184, 2), Vector2(x0 + 0.006, 2)])
				for piece: PackedVector2Array in Geometry2D.intersect_polygons(o, plank):
					m.paint = [WOOD, WOOD_DARK, WOOD, WOOD_DARK][i].lightened(0.04 * (i % 3))
					if i == 2:
						for hole: PackedVector2Array in Geometry2D.clip_polygons(piece, PackedVector2Array([Vector2(x0 - 0.02, 0.34), Vector2(x0 + 0.10, 0.42), Vector2(x0 + 0.21, 0.36), Vector2(x0 + 0.21, 0.70), Vector2(x0 + 0.12, 0.62), Vector2(x0 - 0.02, 0.73)])):
							m.slab(hole, 0.05)
					else:
						m.slab(piece, 0.05)
			m.paint = COLD
			m.box(Vector3(0.095, 0.53, 0.012), Vector3(0.17, 0.36, 0.01))
			m.paint = PALE  # one hand is always out
			_bone(m, Vector3(0.10, 0.62, 0.0), Vector3(0.05, 0.50, -0.09), 0.035, 0.028, 5)
			m.box(Vector3(0.03, 0.44, -0.095), Vector3(0.08, 0.10, 0.03), Vector3(0, 0, -0.35))
			for i: int in 4:
				_bone(m, Vector3(-0.02 + i * 0.026, 0.40 - i * 0.008, -0.095), Vector3(-0.07 + i * 0.03, 0.25 - 0.015 * (i % 2), -0.06), 0.014, 0.006, 3)
			m.paint = IRON
			for y: float in [-0.62, 0.16]:
				m.box(Vector3(0, y, -0.035), Vector3(0.62 if y < 0.0 else 0.72, 0.055, 0.03))
			m.paint = SCRATCH  # she has been counting
			for g: Vector2 in [Vector2(-0.26, 0.52), Vector2(-0.18, 0.02), Vector2(0.14, -0.14), Vector2(-0.12, -0.36), Vector2(0.10, -0.86)]:
				for i: int in 4:
					m.box(Vector3(g.x + i * 0.034, g.y, -0.03), Vector3(0.013, 0.12, 0.02), Vector3(0, 0, 0.08))
				m.box(Vector3(g.x + 0.05, g.y, -0.032), Vector3(0.17, 0.013, 0.02), Vector3(0, 0, 0.45))
			m.at = Transform3D.IDENTITY
		"her_upper":
			m.lift = 1.3
			m.paint = PALE
			_bone(m, Vector3.ZERO, Vector3(0, -1, 0), 0.042, 0.034, 5)
		"her_fore":
			m.lift = 1.3
			m.paint = PALE
			_bone(m, Vector3(0, 0.02, 0), Vector3(0, -1, 0), 0.040, 0.026, 5)
		"her_hand":  # long fingers down -Y, palm to +Z
			m.lift = 1.2
			m.paint = PALE
			m.box(Vector3(0, -0.045, 0), Vector3(0.075, 0.10, 0.03), Vector3.ZERO, 0.01)
			for i: int in 4:
				var x := (i - 1.5) * 0.027
				_bone(m, Vector3(x, -0.08, 0), Vector3(x * 1.7, -0.17, 0.015), 0.013, 0.011, 3)
				_bone(m, Vector3(x * 1.7, -0.165, 0.015), Vector3(x * 1.9, -0.245, 0.07), 0.012, 0.0, 3)
			_bone(m, Vector3(0.04, -0.03, 0), Vector3(0.085, -0.12, 0.04), 0.014, 0.0, 3)
			if id.ends_with("_l"):
				m.paint = COLD  # the ring he put there
				m.box(Vector3(0.018, -0.105, -0.012), Vector3(0.036, 0.026, 0.036))


static func _outline(k: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-0.20, -1.02) * k, Vector2(0.20, -1.02) * k, Vector2(0.37, 0.48) * k, Vector2(0.23, 0.98) * k, Vector2(-0.23, 0.98) * k, Vector2(-0.37, 0.48) * k])


# --- movement ------------------------------------------------------------------------------------------

## Now and then she knocks from inside, and he listens.
func _idle(p: Dictionary) -> void:
	var beat := _clock % 260
	_jolt = 0.0
	if away:
		p["hipr"] += Vector3(-2, 0, 0)
		p["chestr"] += Vector3(-10, 0, 0)
		return
	for knock: int in [96, 108, 126]:
		if beat >= knock:
			_jolt += exp(-(beat - knock) * 0.42) * cos((beat - knock) * 1.1)
	p["chestr"] += Vector3(5.0 * _jolt, 0, 0)
	if beat > 126 and beat < 190:
		p["headr"] += Vector3(4, -38, 6) * smoothstep(0.0, 12.0, beat - 126.0) * (1.0 - smoothstep(44.0, 64.0, beat - 126.0))


func _put(p: Dictionary, move: String, t: float, floor_y: float) -> void:
	var here := global_transform
	# the coffin: on his back, or at the end of its chain
	var tied := chest * Transform3D(_turn(BACK_TILT), BACK)
	tied = Transform3D(tied.basis * _turn(Vector3(5.0 * _jolt, 0, 2.5 * _jolt)), tied.origin + chest.basis.z * (-0.05 * _jolt))
	var c: Vector3 = p["cof"]
	var way := Vector3(0, sin(deg_to_rad(c.x)), -cos(deg_to_rad(c.x)))
	var loose := here * Transform3D(_turn(p["cofa"]), pivot + way * c.y + Vector3(c.z, 0, 0))
	var held: float = clampf(p["back"], 0.0, 1.0)
	if away:
		held = 0.0
	coffin = stand if away else Transform3D(loose.basis.orthonormalized().slerp(tied.basis.orthonormalized(), held), loose.origin.lerp(tied.origin, held))
	var sized := Transform3D(coffin.basis * BOX, coffin.origin)
	_parts["coffin"].global_transform = sized
	var open: float = maxf(0.0, hungry * 105.0 if away else p["lid"])
	_parts["lid"].global_transform = sized * Transform3D(Basis(Vector3.UP, deg_to_rad(open)), Vector3(0.36, 0, -0.185))
	_glow.global_position = coffin * Vector3(0, 0.1, -0.5)
	_glow.light_energy = open / 120.0 * 2.2
	# his hands: on the spade and the strap, or both on the chain
	var ring := coffin * Vector3(0, -0.88, 0)  # the chain leaves the foot of the coffin
	if held > 0.5:
		ring = coffin * Vector3(0, 0.75, 0.2)
	var grip: float = clampf(p["grip"], 0.0, 1.0) if not away else 0.0
	var pull := (ring - chest * Vector3(0, 0.45, 0.10)).normalized()
	var fists := {}
	for s: Array in [["_l", 1.0, "hl"], ["_r", -1.0, "hr"]]:
		var free := here * (p[s[2]] as Vector3)
		if held > 0.5:  # reaching back over the shoulder for the chain
			free = free.lerp(chest * Vector3(s[1] * 0.17, 0.60, 0.16), grip)
		else:
			free = free.lerp(chest * Vector3(0, 0.45, 0.10) + pull * (0.60 if s[1] > 0.0 else 0.46), grip)
		fists[s[0]] = _arm(s[1], free)
	var stowed: float = clampf(p["sling"], 0.0, 1.0)
	var way_down := (here.basis * (p["way"] as Vector3)).normalized()
	var flat := here.basis.x.lerp(Vector3.UP, clampf(p["swing"], 0.0, 1.0))
	var in_hand := Transform3D(_hang(Vector3.ZERO, way_down, flat).basis, fists["_r"])
	var at_hip := hips * Transform3D(_turn(Vector3(-28, 0, -34)), Vector3(-0.30, 0.06, -0.12))
	var spade := Transform3D(in_hand.basis.orthonormalized().slerp(at_hip.basis.orthonormalized(), stowed), in_hand.origin.lerp(at_hip.origin, stowed))
	_parts["spade"].global_transform = spade
	_her_arms(p, chest, head, held, open)
	_chain(ring, fists, chest, 1.0 if move == "recall" else grip, held, floor_y)
	var roots := _ring(hips, 11, Vector3(0, -0.02, 0), 0.245, 0.21, 0.32) + _ring(chest, 7, Vector3(0, 0.47, 0), 0.40, 0.24, 0.55)
	for i: int in 3:
		roots.append([coffin * Vector3(0.34 - 0.34 * i, -0.34 + 0.06 * i, 0.0 if i != 1 else -0.2), Vector3.DOWN, coffin.basis])
	_cloth.tick(roots, _shins(), floor_y, _wind(), _time <= 1)
	_cloth.draw(roots)
	if move == "burial" and t >= 24.0 and t <= 36.0:
		_stroke(coffin * Vector3(0, 0.95, 0), coffin.basis.x * 0.34, coffin.origin)
	elif move.begins_with("cut") and t >= 4.0 and t <= 9.0:
		_stroke(spade * Vector3(0, -1.5, 0), Vector3.UP * 0.05, spade * Vector3(0, -0.8, 0), 6)


## On his back her arms lie round his neck. Loose, they stream behind; open, they go out far longer than arms should.
func _her_arms(p: Dictionary, chest: Transform3D, head: Transform3D, held: float, open: float) -> void:
	var reach: float = p["arms"]
	for s: Array in [["_l", 1.0], ["_r", -1.0]]:
		var from := coffin * Vector3(0.10 if open < 5.0 else s[1] * 0.12, 0.52, -0.16 if open < 5.0 else 0.0)
		var hug := chest * (Vector3(0.12, 0.40, 0.33) if s[1] > 0.0 else Vector3(-0.22, 0.52, 0.24))
		hug += chest.basis.y * 0.012 * sin(_time * 0.11 + s[1])
		var over := chest * Vector3(s[1] * 0.24, 0.74, -0.10)
		var long := 0.62
		var to: Vector3
		var pole: Vector3
		if held > 0.5:
			to = hug
			pole = over - (from + to) * 0.5
			long = maxf(0.44, from.distance_to(over) * 0.5 + over.distance_to(to) * 0.5)
		elif open < 5.0:  # knuckles white on the broken plank
			to = coffin * Vector3(0.10 + s[1] * 0.16, 0.30 if s[1] > 0.0 else 0.80, -0.27)
			pole = coffin.basis * Vector3(0, 0, -1)
			long = 0.20
		else:
			reach = hungry if away else reach
			var prey := coffin * Vector3(s[1] * 0.75, 0.55 + 0.12 * sin(_time * 0.09 + s[1]), -0.9)
			if not grabbed.is_empty():
				prey = grabbed[0 if s[1] > 0.0 or grabbed.size() == 1 else 1] + Vector3.UP * 1.0
			to = (coffin * Vector3(s[1] * 0.10, 0.2, -0.1)).lerp(prey, clampf(reach, 0.0, 1.0))
			pole = Vector3.UP * 1.4 + coffin.basis.x * s[1]
			long = maxf(0.25, from.distance_to(to) * 0.56)
		var elbow := _elbow(from, to, long, long, pole)
		var hand := elbow + (to - elbow).normalized() * long
		_parts["her_upper" + s[0]].global_transform = _thick(_hang(from, elbow, chest.basis.z, long), 1.0 + 0.8 * clampf(reach, 0.0, 1.0))
		_parts["her_fore" + s[0]].global_transform = _thick(_hang(elbow, hand, chest.basis.z, long), 1.0 + 0.8 * clampf(reach, 0.0, 1.0))
		var palm := -chest.basis.z if held > 0.5 else Vector3.DOWN
		var big := 1.0 if held > 0.5 else 1.0 + 0.9 * clampf(reach, 0.0, 1.0)
		var h := _hang(hand, hand + (hand - elbow), palm)
		_parts["her_hand" + s[0]].global_transform = Transform3D(h.basis * big, hand)


static func _thick(at: Transform3D, k: float) -> Transform3D:
	return Transform3D(Basis(at.basis.x * k, at.basis.y, at.basis.z * k), at.origin)


func _chain(ring: Vector3, fists: Dictionary, chest: Transform3D, grip: float, held: float, floor_y: float) -> void:
	var path := PackedVector3Array()
	if away:  # it lies on the ground between them until he pulls
		var hold: Vector3 = fists["_l"]
		var tight := grip > 0.9
		for i: int in 13:
			var k := i / 12.0
			var at := ring.lerp(hold, k)
			if not tight:
				at.y = maxf(floor_y + 0.04, at.y - sin(k * PI) * 1.6)
				at += global_basis.x * sin(k * 9.0) * 0.12 * sin(k * PI)
			path.append(at)
	elif held < 0.5:
		path = PackedVector3Array([ring, fists["_l"], fists["_r"]])
		var tail: Vector3 = fists["_r"]
		for i: int in range(1, 5):
			path.append(tail + Vector3(0, -0.13 * i, 0) - chest.basis.z * 0.05 * i)
	elif grip > 0.1:
		path = PackedVector3Array([fists["_l"], chest * Vector3(0.16, 0.66, -0.12), ring, chest * Vector3(-0.16, 0.66, -0.12), fists["_r"]])
	var n := 0
	for i: int in path.size() - 1:
		var a := path[i]
		var b := path[i + 1]
		var many := maxi(1, int(a.distance_to(b) / 0.12))
		for j: int in many:
			if n >= 140 or a.distance_to(b) < 0.02:
				break
			var at := a.lerp(b, (j + 0.5) / many)
			at.y = maxf(at.y, floor_y + 0.03)
			var up := Vector3.UP if absf((b - a).normalized().y) < 0.95 else Vector3.RIGHT
			_links.multimesh.set_instance_transform(n, Transform3D(Basis.looking_at(b - a, up).rotated((b - a).normalized(), PI / 2 * (j % 2)), at))
			n += 1
	_links.multimesh.visible_instance_count = n
