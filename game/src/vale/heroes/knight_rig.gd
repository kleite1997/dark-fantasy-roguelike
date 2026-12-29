class_name KnightRig
extends HeroPierced
## The body the two new knights share: longer and leaner than the Pierced, plates and cloth from Forge and Drape, feet that
## stay where they step (Gait) and a trunk that answers them. A subclass gives measures, shapes, cloth and stances.
## `sheathed` here only means at rest: nobody near, the weapon stood down.

var own: String = ""                        # an older body to wear, by its look in HeroOath
var stand: Dictionary = {}                  # his own values, on top of BASE, at rest
var guard: Dictionary = {}                  # and with something in front of him
var going: Vector3                          # metres a second, set by whoever moves him
var gait: Gait = Gait.new([0.0, 0.5])
var bare: bool = false                      # somebody else puts the cloth on him this tick (BodyChange)
var drapes: Array = []                      # [Drape, pins: Callable, cores: Callable]
var tone: Dictionary = {}                   # iron, dark, worn, hide, skin, light
const TOE: Vector3 = Vector3(0, 0.012, 0.140)      # where the toes bend, from the sole under the ankle
const FOLDED: float = 0.45                    # how much of a leg is left when the knee is as far shut as it goes
var yields: float = 0.992                   # how much of its length the leg is left with when the toes leave
var stoop: float = 10.0                     # how far he leans into a run
var settle: Vector2 = Vector2(0.045, 0.11)  # how much lower his hips are walking, and running
var gaze: float = 0.0                       # how much lower than level he keeps his eyes when he runs
## How he goes, walking (x) and running (y). Metres: `sway` to the foot that carries him, `bob`, `settle` how much lower than
## standing, `lead` hips ahead of the feet, `behind` how much more of a step is behind him than before him. Degrees: `hips` and
## `chest` lean, `turn` of the pelvis with the leg, `drop` of its free side, `twist` of the shoulders against it, `roll` over the
## carrying foot, `give` of the back when a step lands. `arm`: how far the free arm swings. `narrow`: how near his line the feet fall.
var pace: Dictionary = {"sway": Vector2(0.038, 0.018), "bob": Vector2(-0.018, 0.045), "settle": Vector2(0.045, 0.11), "lead": Vector2(0.06, 0.13), "behind": Vector2.ZERO, "hips": Vector2(2, 10), "chest": Vector2(3, 10),
	"turn": Vector2(6, 9), "drop": Vector2(3, 3.5), "twist": Vector2(9, 14), "roll": Vector2(3.5, 4), "give": Vector2(60, 60), "arm": Vector2(1, 1), "narrow": 1.0}
var _spring: Vector2                        # how far the last step pushed him down, and how fast
var _slow: Vector3                          # his speed a moment ago
var _surge: Vector3                         # what he gains or loses of it, in his own space

const BASE: Dictionary = {"s": 1.2, "free": 1.0, "gr": 1.0, "gl": 0.0, "gw": 0.0, "cr": 1.0, "cl": 0.3, "heat": 1.7, "up": 0.0, "pom": 0.0, "rl": 0.0, "rr": 0.0,
	"hip": Vector3(0, 1.2, 0), "hipr": Vector3.ZERO, "chestr": Vector3.ZERO, "headr": Vector3.ZERO, "fl": Vector3(0.16, 0, 0.06), "fr": Vector3(-0.16, 0, -0.04),
	"hr": Vector3(-0.5, 1.1, 0.1), "hl": Vector3(0.5, 1.1, 0.1), "way": Vector3(0, -1, 0), "flat": Vector3(1, 0, 0), "er": Vector3(-0.9, -0.7, -0.35), "el": Vector3(0.9, -0.7, -0.35)}


func _measure() -> void:
	pass


func _cloak() -> void:
	pass


func _build() -> void:
	if own.is_empty():
		_forge()
	else:  # a body made elsewhere that only wants the feet and the cloth
		look = own
		super()
		_measure()
		for one: Dictionary in [worn, drawn]:
			one.merge({"rl": 0.0, "rr": 0.0})
		_cloak()


func _forge() -> void:
	_mat.shader = preload("res://assets/shaders/vale_plate.gdshader")
	_measure()
	worn = BASE.merged(stand, true)
	drawn = worn.merged(guard, true)
	rest = drawn
	_add_parts(BODY)
	_add_parts(["sword"])
	_grow_fingers("_l", tone.get("glove", tone["iron"]), tone.get("tip", tone["worn"]), float(tone.get("blunt", 0.0 if tone.has("glove") else 0.6)))
	_grow_fingers("_r", tone.get("claw", tone["iron"]), tone.get("nail", tone["worn"]), float(tone.get("blunt", 0.0 if tone.has("claw") else 0.6)))
	_glow = OmniLight3D.new()
	_glow.light_color = Color(tone["light"], 1.0)
	_glow.omni_range = 2.2
	_glow.top_level = true
	add_child(_glow)
	_cloak()


func _drape(sheet: Drape, pins: Callable, cores: Callable) -> void:
	add_child(sheet)
	drapes.append([sheet, pins, cores])


func _swollen() -> void:
	if not own.is_empty():
		super()


# --- on the move ---------------------------------------------------------------------------------------

func tick(move: String, t: float, speed: float, floor_y: float) -> void:
	if going == Vector3.ZERO and speed > 0.0:
		going = global_basis.z * speed
	_surge = _surge.lerp(global_basis.inverse() * (going - _slow) * 60.0, 0.12)
	_slow = _slow.lerp(going, 0.25)
	if moves.has(move) or dashing > 0.0:
		gait.set_down([global_transform * (_last["fl"] as Vector3), global_transform * (_last["fr"] as Vector3)] if not _last.is_empty() else [global_position, global_position], global_position.y)
	super(move, t, speed, floor_y)
	going = Vector3.ZERO


## Two steps make one stride. Each landing pushes him down and he comes back up out of it; hips and shoulders turn against
## each other; the head stays on what it looks at.
func _walk(p: Dictionary) -> void:
	var here := global_transform
	var speed := Vector3(going.x, 0, going.z).length()
	var shift := Vector3(0, 0, -lerpf((pace["behind"] as Vector2).x, (pace["behind"] as Vector2).y, gait.running(speed)) * smoothstep(0.3, 1.8, speed))
	var close := lerpf(1.0, pace["narrow"], smoothstep(0.3, 1.8, speed))   # going anywhere, the feet come nearly under him
	var homes := [p["fl"] * Vector3(close, 1, 1) + shift, p["fr"] * Vector3(close, 1, 1) + shift]
	gait.tick(here, going, homes, _time <= 1)
	gait.keep_apart(here.basis, homes)
	var back := here.affine_inverse()
	p["fl"] = back * gait.feet[0].at
	p["fr"] = back * gait.feet[1].at
	p["rl"] = gait.feet[0].roll
	p["rr"] = gait.feet[1].roll
	var k := smoothstep(0.3, 1.8, speed)
	var run := gait.running(speed)
	_run = k
	if gait.landed > 0.99:
		_spring.y -= lerpf(0.004, 0.011, run)
	_spring.y += -_spring.x * 0.045 - _spring.y * 0.16
	_spring.x += _spring.y
	var a := gait.phase * TAU
	var mid := a - PI * gait.duty * 0.74         # 0 when he is right over his left foot
	var sway := cos(mid)
	var step := cos(a)                           # 1 when the left foot lands in front
	var drive := -cos(2.0 * mid)                 # 1 between two steps
	var at := func(key: String) -> float: return lerpf((pace[key] as Vector2).x, (pace[key] as Vector2).y, run)
	p["hip"] += Vector3(at.call("sway") * sway, _spring.x + at.call("bob") * drive - at.call("settle"), at.call("lead")) * k
	p["hipr"] = (p["hipr"] as Vector3).lerp(Vector3(at.call("hips") + 1.5 * drive, -at.call("turn") * step, at.call("drop") * sway), k)
	p["chestr"] = (p["chestr"] as Vector3).lerp(Vector3(at.call("chest") - at.call("give") * _spring.x, at.call("twist") * cos(a - 0.35), -at.call("roll") * cos(mid - 0.3)), k)
	p["headr"] = (p["headr"] as Vector3).lerp(Vector3(-(at.call("hips") + at.call("chest")) * 0.75 + gaze + at.call("give") * 0.7 * _spring.x, -(at.call("twist") - at.call("turn")) * 0.8 * cos(a - 0.35), (at.call("roll") - at.call("drop")) * 0.7 * sway), k)
	p["hipr"] += Vector3(clampf(_surge.z * 0.35, -9.0, 9.0), 0, clampf(-_surge.x * 0.5, -8.0, 8.0))
	_arms_on(p, k, run, a)


## What his arms do meanwhile.
func _arms_on(p: Dictionary, k: float, run: float, a: float) -> void:
	_let_swing(p, 1.0, k, run, -cos(a - 0.45), -cos(a - 0.85))


## A free arm hangs from its shoulder and swings against its leg, a little behind it; the forearm comes later still. It goes
## further forward than back, and running the elbow closes and the hand crosses towards the chest.
func _let_swing(p: Dictionary, s: float, k: float, run: float, swing: float, late: float) -> void:
	var trunk := Transform3D(_turn(p["hipr"]), p["hip"]) * Transform3D(_turn(p["chestr"]), Vector3(0, 0.09, 0))
	var from := trunk * Vector3(s * shoulders.x, shoulders.y, shoulders.z)
	var upper := deg_to_rad(lerpf(2.0 + 13.0 * swing * pace["arm"].x, -13.0 + 27.0 * swing * pace["arm"].y, run))
	var bend := deg_to_rad(lerpf(14.0 + 9.0 * late * pace["arm"].x, 54.0 + 15.0 * late, run))
	var out := lerpf(0.27, 0.24, run)   # clear of the cloth over the hips
	var elbow := from + Vector3(s * out, -cos(upper), sin(upper)).normalized() * arms.x
	var hand := elbow + Vector3(s * lerpf(0.10, -0.02 - 0.16 * late, run), -cos(upper + bend), sin(upper + bend)).normalized() * (arms.y - 0.004)
	var side := "_l" if s > 0.0 else "_r"
	p["h" + side[1]] = (p["h" + side[1]] as Vector3).lerp(hand, k)
	p["e" + side[1]] = (p["e" + side[1]] as Vector3).normalized().lerp((trunk.basis.inverse() * (elbow - (from + hand) * 0.5)).normalized(), k)
	p["c" + side[1]] = lerpf(p["c" + side[1]], lerpf(0.42, 0.78, run), k)


func _dodge(p: Dictionary, k: float) -> void:
	var tall: float = legs.x + legs.y
	var deep := sin(minf(1.0, k * 1.5) * PI * 0.5) * (1.0 - 0.45 * smoothstep(0.65, 1.0, k))   # he comes up out of it into what he does next
	for one: Array in [["hip", Vector3(0, tall * 0.55, 0.16)], ["hipr", Vector3(38, -20, 0)], ["chestr", Vector3(34, -14, -8)], ["headr", Vector3(-50, 20, 0)], ["fl", Vector3(0.22, 0.05, 0.66)], ["fr", Vector3(-0.24, 0.10, -0.70)],
			["hr", Vector3(-0.62, tall * 0.76, -0.36)], ["way", Vector3(-0.30, 0.06, -0.95)]]:
		p[one[0]] = (p[one[0]] as Vector3).lerp(one[1], deep)


func _settle(p: Dictionary) -> void:
	global_position.y = footing.settle(global_transform, p, ["fl", "fr"], {}, (legs.x + legs.y) * 0.955, Vector3(hip_wide, -0.08, 0), 0.10, [10.0 + float(p.get("yl", 0.0)), -12.0 + float(p.get("yr", 0.0))])


## As HeroRig, but the foot rolls over its toes before it leaves the ground.
func _legs(p: Dictionary) -> void:
	var here := global_transform
	for s: Array in [["_l", hip_wide, "fl", 10.0, "rl"], ["_r", -hip_wide, "fr", -12.0, "rr"]]:
		var from := hips * Vector3(s[1], -0.08, 0)
		var flat_foot := footing.tilt(s[2]) * here.basis * _turn(Vector3(0, float(s[3]) + float(p.get("y" + s[0][1], 0.0)), 0))
		var rolled := flat_foot * _turn(Vector3(p[s[4]], 0, 0))
		var toe := here * (p[s[2]] as Vector3) + flat_foot * Vector3(0, 0.02, 0.15)
		var ankle := toe + rolled * Vector3(0, 0.08, -0.15) if p[s[4]] > 0.0 else here * (p[s[2]] as Vector3) + flat_foot.y * 0.10
		var foot: Gait.Foot = gait.feet[0 if s[1] > 0.0 else 1]
		var gives := smoothstep(0.55, 1.0, foot.spent) if foot.down else 1.0 - smoothstep(0.55, 1.0, foot.air)
		var most: float = (legs.x + legs.y) * lerpf(0.992, yields, gives)   # the knee gives while the toes still push, and goes on giving in the air
		if not foot.down:
			most -= (legs.x + legs.y) * 0.035 * sin(PI * minf(1.0, foot.air * 2.0))
		if from.distance_to(ankle) > most and p[s[4]] >= 0.0 and (ankle - from).dot(flat_foot.z) < 0.15:   # the leg behind him is too short for the step: the heel comes up for the rest
			var least: float = p[s[4]]
			var far := 75.0
			for i: int in 8:
				var tried := (least + far) * 0.5
				if from.distance_to(toe + flat_foot * _turn(Vector3(tried, 0, 0)) * Vector3(0, 0.08, -0.15)) > most:
					least = tried
				else:
					far = tried
			rolled = flat_foot * _turn(Vector3(far, 0, 0))
			ankle = toe + rolled * Vector3(0, 0.08, -0.15)
		if from.distance_to(ankle) > most:   # still: then the whole foot
			ankle = from + (ankle - from).normalized() * most
		if from.distance_to(ankle) < FOLDED * (legs.x + legs.y) and footing.high(s[2]) > 0.03:   # in the air a foot stays away from his seat, however steep the ground
			ankle = from + (ankle - from).normalized() * FOLDED * (legs.x + legs.y)
		var bends := flat_foot * _turn(Vector3(0, float(p.get("k" + s[0][1], 0.0)), 0)) * Vector3.BACK
		var knee := _elbow(from, ankle, legs.x, legs.y, bends + Vector3.UP * 0.15)
		_parts["thigh" + s[0]].global_transform = _hang(from, knee, bends)
		_parts["shin" + s[0]].global_transform = _hinged(knee, ankle, _parts["thigh" + s[0]].global_basis.x)
		_parts["foot" + s[0]].global_transform = Transform3D(rolled, ankle - rolled * Vector3(0, 0.10, 0))
		if _parts.has("toes" + s[0]):   # they stay flat while the heel comes up, and hang a little in the air
			var up := maxf(0.0, rad_to_deg((flat_foot.inverse() * rolled).get_euler().x))
			_parts["toes" + s[0]].global_transform = _parts["foot" + s[0]].global_transform * Transform3D(_turn(Vector3(-minf(up, 58.0) * (1.0 - smoothstep(0.02, 0.40, foot.air)), 0, 0)), TOE)


func _dress_down(floor_y: float) -> void:
	if not own.is_empty():
		super(floor_y)
	if not bare and hangs:
		dress(floor_y)


## What hangs from him and is not a part or a cloth.
func extras() -> Array:
	return []


func dress(floor_y: float) -> void:
	for d: Array in drapes:
		(d[0] as Drape).tick((d[1] as Callable).call(), (d[2] as Callable).call(), floor_y, _wind(), _time <= 1)


func _leg_cores(fat: float = 0.12) -> Array:
	var out: Array = []
	for s: String in ["_l", "_r"]:
		var knee: Vector3 = _parts["shin" + s].global_position
		out.append([_parts["thigh" + s].global_position, knee, fat])
		out.append([knee, _parts["foot" + s].global_transform * Vector3(0, 0.1, 0), fat * 0.85])
	return out
