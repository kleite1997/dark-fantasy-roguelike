class_name Bound
extends RefCounted
## How the wolf looks in a leap of Vault, over the ground or at someone. It is one more stride of its gallop, made larger: the hind feet are set
## down under a back that has rounded, all of it is straightened off them, the trunk tips over as it falls, the hands take the ground, the elbows and
## the breast go down between them, and the hind feet come in behind for the next stride. What goes up and down as thrown is the place it is
## given in the world; nothing here lifts it or holds it there.
## Keys: 0 to 10 it gathers itself, to 20 it is in the air, to 30 its weight comes down. hipr 90 is a level back, less is nose up.

const KEYS: Dictionary = {
	# Nothing is wasted: a short, round gathering, and long and loose through the air.
	"a": [
		{"t": 5.0, "hip": Vector3(0, 0.72, -0.31), "hipr": Vector3(66, 0, 0), "chestr": Vector3(27, 0, 0), "neckr": Vector3(72, 0, 0), "look": Vector3(10, 0, 0), "jaw": 8.0, "hl": Vector3(0.15, 0.26, 0.42), "hr": Vector3(-0.15, 0.32, 0.50), "hock": 0.0},
		{"t": 10.0, "hard": true, "hip": Vector3(0, 1.02, -0.08), "hipr": Vector3(56, 0, 0), "chestr": Vector3(-5, 0, 0), "neckr": Vector3(62, 0, 0), "look": Vector3(8, 0, 0), "jaw": 14.0, "hl": Vector3(0.17, 0.86, 0.92), "hr": Vector3(-0.17, 0.96, 1.02), "fl": Vector3(0.17, 0.02, -1.12), "fr": Vector3(-0.17, 0.02, -1.04), "rl": 62.0, "rr": 58.0, "hock": 26.0},
		{"t": 12.4, "hipr": Vector3(64, 0, 0), "chestr": Vector3(-12, 0, 0), "hl": Vector3(0.17, 1.04, 1.24), "hr": Vector3(-0.17, 1.02, 1.32), "fl": Vector3(0.16, 0.14, -1.38), "fr": Vector3(-0.16, 0.2, -1.3), "rl": 100.0, "rr": 98.0, "hock": 46.0, "hip": Vector3(0, 1.0, -0.08)},
		{"t": 15.2, "hip": Vector3(0, 0.96, -0.18), "hipr": Vector3(82, 0, 0), "chestr": Vector3(-2, 0, 0), "neckr": Vector3(66, 0, 0), "look": Vector3(12, 0, 0), "jaw": 18.0, "hl": Vector3(0.16, 0.88, 1.38), "hr": Vector3(-0.16, 0.82, 1.42), "fl": Vector3(0.17, 0.34, -1.2), "fr": Vector3(-0.17, 0.42, -1.08), "rl": 92.0, "rr": 88.0, "hock": 34.0},
		{"t": 18.0, "hipr": Vector3(99, 0, 0), "chestr": Vector3(4, 0, 0), "neckr": Vector3(74, 0, 0), "look": Vector3(16, 0, 0), "hl": Vector3(0.15, 0.38, 1.22), "hr": Vector3(-0.15, 0.46, 1.12), "fl": Vector3(0.18, 0.36, -0.8), "fr": Vector3(-0.18, 0.4, -0.68), "rl": 50.0, "rr": 44.0, "hock": 8.0},
		{"t": 20.0, "hip": Vector3(0, 0.99, -0.32), "hipr": Vector3(106, 0, 0), "chestr": Vector3(6, 0, 0), "neckr": Vector3(80, 0, 0), "look": Vector3(14, 0, 0), "jaw": 10.0, "hl": Vector3(0.14, 0, 1.0), "hr": Vector3(-0.14, 0, 0.86), "fl": Vector3(0.18, 0.3, -0.52), "fr": Vector3(-0.18, 0.34, -0.42), "rl": 18.0, "rr": 14.0, "hock": 0.0},
		{"t": 25.0, "hip": Vector3(0, 0.98, -0.36), "hipr": Vector3(101, 0, 0), "chestr": Vector3(20, 0, 0), "neckr": Vector3(82, 0, 0), "look": Vector3(14, 0, 0), "jaw": 16.0},
		{"t": 30.0, "hip": Vector3(0, 0.84, -0.44), "hipr": Vector3(74, 0, 0), "chestr": Vector3(30, 0, 0), "neckr": Vector3(72, 0, 0), "look": Vector3(10, 0, 0), "jaw": 12.0}],
	# Low, long and flat: all of it is stretched at whoever runs before it. The stretch runs along it, rump, breast, neck, and the breast is
	# still opening as its feet leave the ground. The hands hang from the wrists as they are swung up, then reach, then open for the ground.
	"b": [
		{"t": 5.4, "hip": Vector3(0, 0.82, -0.30), "hipr": Vector3(71, 0, 0), "chestr": Vector3(13, 0, 0), "neckr": Vector3(86, 0, 0), "look": Vector3(5, 0, 0), "jaw": 6.0, "hl": Vector3(0.17, 0.28, 0.46), "hr": Vector3(-0.18, 0.36, 0.52), "hock": 0.0, "wrist": -22.0, "claws": 0.0},
		{"t": 7.6, "hip": Vector3(0, 0.82, -0.17), "hipr": Vector3(71, 0, 0), "chestr": Vector3(11, 0, 0), "neckr": Vector3(84, 0, 0), "hl": Vector3(0.16, 0.39, 0.64), "hr": Vector3(-0.17, 0.48, 0.74), "hock": 14.0, "wrist": -58.0},
		{"t": 10.0, "hip": Vector3(0, 0.85, -0.05), "hipr": Vector3(69, 0, 0), "chestr": Vector3(8, 0, 0), "neckr": Vector3(81, 0, 0), "look": Vector3(6, 0, 0), "jaw": 22.0, "hl": Vector3(0.18, 0.56, 0.90), "hr": Vector3(-0.18, 0.68, 1.06), "fl": Vector3(0.16, 0.02, -1.16), "fr": Vector3(-0.16, 0.02, -1.06), "rl": 70.0, "rr": 66.0, "hock": 34.0, "wrist": -52.0, "claws": 0.1},
		{"t": 12.8, "hip": Vector3(0, 0.885, -0.02), "hipr": Vector3(75, 0, 0), "chestr": Vector3(-12, 0, 0), "neckr": Vector3(80, 0, 0), "jaw": 34.0, "hl": Vector3(0.21, 0.92, 1.48), "hr": Vector3(-0.20, 0.90, 1.58), "fl": Vector3(0.15, 0.25, -1.42), "fr": Vector3(-0.15, 0.32, -1.33), "rl": 108.0, "rr": 104.0, "hock": 54.0, "wrist": -36.0, "claws": 0.3},
		{"t": 15.8, "hip": Vector3(0, 0.875, -0.05), "hipr": Vector3(86, 0, 0), "chestr": Vector3(-8, 0, 0), "neckr": Vector3(83, 0, 0), "look": Vector3(8, 0, 0), "jaw": 40.0, "hl": Vector3(0.21, 0.78, 1.56), "hr": Vector3(-0.21, 0.66, 1.52), "fl": Vector3(0.16, 0.37, -1.27), "fr": Vector3(-0.17, 0.44, -1.14), "rl": 98.0, "rr": 90.0, "hock": 44.0, "wrist": -20.0, "claws": 0.75},
		{"t": 18.2, "hipr": Vector3(96, 0, 0), "chestr": Vector3(1, 0, 0), "neckr": Vector3(86, 0, 0), "hl": Vector3(0.19, 0.36, 1.38), "hr": Vector3(-0.19, 0.27, 1.26), "fl": Vector3(0.18, 0.37, -0.92), "fr": Vector3(-0.18, 0.41, -0.76), "rl": 62.0, "rr": 52.0, "hock": 15.0, "wrist": -2.0, "claws": 1.0},
		{"t": 20.0, "hip": Vector3(0, 0.88, -0.20), "hipr": Vector3(101, 0, 0), "chestr": Vector3(6, 0, 0), "neckr": Vector3(87, 0, 0), "look": Vector3(10, 0, 0), "jaw": 14.0, "hl": Vector3(0.17, 0, 1.14), "hr": Vector3(-0.17, 0, 0.98), "fl": Vector3(0.19, 0.29, -0.60), "fr": Vector3(-0.19, 0.33, -0.48), "rl": 22.0, "rr": 16.0, "hock": 0.0, "wrist": 14.0},
		{"t": 25.0, "hip": Vector3(0, 0.90, -0.33), "hipr": Vector3(97, 0, 0), "chestr": Vector3(20, 0, 0), "neckr": Vector3(84, 0, 0), "look": Vector3(8, 0, 0), "jaw": 20.0},
		{"t": 30.0, "hip": Vector3(0, 0.87, -0.42), "hipr": Vector3(80, 0, 0), "chestr": Vector3(28, 0, 0), "neckr": Vector3(80, 0, 0), "look": Vector3(6, 0, 0), "jaw": 14.0, "wrist": 0.0, "claws": 0.0}],
	# It heaves itself up and throws all it weighs down again. One shoulder leads, and nothing in it is even.
	"c": [
		{"t": 6.0, "hip": Vector3(0.03, 0.6, -0.38), "hipr": Vector3(62, 0, 5), "chestr": Vector3(38, 0, 6), "neckr": Vector3(88, 0, 0), "look": Vector3(14, 0, 6), "jaw": 4.0, "hl": Vector3(0.24, 0.06, 0.34), "hr": Vector3(-0.26, 0.34, 0.40), "twist": Vector3(7, 0, 0), "hock": 0.0},
		{"t": 10.0, "hard": true, "hip": Vector3(0, 1.08, -0.14), "hipr": Vector3(44, 0, 0), "chestr": Vector3(-8, 0, -6), "neckr": Vector3(56, 0, 0), "look": Vector3(4, 0, -6), "jaw": 30.0, "hl": Vector3(0.3, 0.96, 0.86), "hr": Vector3(-0.36, 1.36, 0.86), "fl": Vector3(0.2, 0.02, -1.0), "fr": Vector3(-0.2, 0.02, -1.1), "rl": 50.0, "rr": 62.0, "twist": Vector3(-4, 0, 0), "hock": 22.0},
		{"t": 13.4, "hip": Vector3(0, 1.05, -0.14), "hipr": Vector3(60, 0, 0), "chestr": Vector3(-14, 0, -8), "neckr": Vector3(58, 0, 0), "look": Vector3(8, 0, -8), "jaw": 42.0, "hl": Vector3(0.34, 1.28, 1.16), "hr": Vector3(-0.42, 1.68, 1.08), "fl": Vector3(0.22, 0.26, -1.18), "fr": Vector3(-0.2, 0.16, -1.32), "rl": 84.0, "rr": 100.0, "twist": Vector3(-7, 0, 0), "hock": 40.0},
		{"t": 16.6, "hip": Vector3(0, 1.0, -0.24), "hipr": Vector3(88, 0, 0), "chestr": Vector3(10, 0, -2), "neckr": Vector3(74, 0, 0), "look": Vector3(16, 0, -4), "jaw": 44.0, "hl": Vector3(0.32, 1.0, 1.36), "hr": Vector3(-0.36, 1.2, 1.42), "fl": Vector3(0.24, 0.44, -0.8), "fr": Vector3(-0.22, 0.34, -1.0), "rl": 56.0, "rr": 78.0, "twist": Vector3(-3, 0, 0), "hock": 14.0},
		{"t": 20.0, "hip": Vector3(0, 1.02, -0.36), "hipr": Vector3(108, 0, 0), "chestr": Vector3(18, 0, 4), "neckr": Vector3(92, 0, 0), "look": Vector3(26, 0, 2), "jaw": 10.0, "hl": Vector3(0.23, 0, 1.0), "hr": Vector3(-0.25, 0, 1.12), "fl": Vector3(0.24, 0.36, -0.46), "fr": Vector3(-0.24, 0.3, -0.6), "rl": 6.0, "rr": 12.0, "twist": Vector3(3, 0, 0), "hock": 0.0},
		{"t": 24.5, "hip": Vector3(0.02, 0.96, -0.36), "hipr": Vector3(104, 0, 0), "chestr": Vector3(32, 0, 8), "neckr": Vector3(100, 0, 0), "look": Vector3(30, 0, 8), "jaw": 6.0, "twist": Vector3(6, 0, 0)},
		{"t": 30.0, "hip": Vector3(0, 0.80, -0.46), "hipr": Vector3(70, 0, 0), "chestr": Vector3(38, 0, 0), "neckr": Vector3(82, 0, 0), "look": Vector3(12, 0, 0), "jaw": 32.0, "twist": Vector3.ZERO}]}
## How its weight comes down: how quickly it is caught (radians a tick; less goes deeper and lasts longer), and degrees the breast bows for each metre.
const TAKES: Dictionary = {"a": Vector2(0.27, 50.0), "b": Vector2(0.24, 62.0), "c": Vector2(0.19, 45.0)}
const LIMBS: Array[String] = ["fl", "fr", "hl", "hr"]
const PLANTS: Array[Vector2] = [Vector2(0.0, 0.80), Vector2(0.0, 0.66)]      # the part of the gathering in which each hind foot goes to where it will push
const HOME: Array[Vector3] = [Vector3(0.18, 0, -0.42), Vector3(-0.18, 0, -0.52)]   # and where they come down behind its hands, against where its middle is then

var way: String
var at_someone: bool = false
var palm: float = 1.0                # 1 its hands stand, 0 they hang
var dip: Vector2 = Vector2.ZERO      # metres its weight is still going down, and how fast
var wrists: Vector2 = Vector2.ZERO    # left and right; the right hand is a moment ahead
var claws: float = 0.0
var blades: float = 0.0              # metres the shoulders come up through the back under its weight
var _behind: bool = false            # its hind feet have come down as well
var _keys: Keyed
var _part: int = -1
var _from: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]    # the limbs in the world as this part began
var _mine: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]    # and in its own space, against the keys
var _to: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]


func _init(p_way: String, rest: Dictionary) -> void:
	way = p_way
	var from := rest.duplicate()
	from.erase("heat")
	from["wrist"] = -30.0   # degrees the hand is bent back from the line of its forearm, or hangs from it (-)
	from["claws"] = 0.0     # 0 the fingers are drawn in, 1 they are open
	from["hock"] = 0.0      # degrees the hock lies further back than it stands: stretched behind it, a hind leg is one line
	_keys = Keyed.new(from, KEYS[way])


## Lays the leap over `p`. `last`: where its limbs were shown a tick ago, in its own space as it was then (`was`).
func draw(p: Dictionary, here: Transform3D, vault: Vault, gait: Gait, last: Dictionary, was: Transform3D) -> void:
	var s := vault.s
	var t := s * 10.0
	if way == "b" and s >= 1.0 and s < 2.0:      # it is flung open: most of the stretch follows at once on the push, and the rest dies out
		t = 10.0 + 10.0 * pow(clampf(s - 1.0, 0.0, 0.9999), 0.7)
	var back := here.affine_inverse()
	var part := int(s)
	var keyed := _keys.at(t)
	if part != _part:
		_part = part
		for i: int in 4:
			_from[i] = was * (last[LIMBS[i]] as Vector3)
			_mine[i] = here.basis.inverse() * was.basis * (last[LIMBS[i]] as Vector3) - (keyed[LIMBS[i]] as Vector3)
		at_someone = vault.at_someone
		if part == 0:
			dip = Vector2.ZERO
			_to = [Vector3.INF, Vector3.INF]
		elif part == 2:
			dip = Vector2(0.0, vault.hit / 60.0)
			_behind = false
			_to = [Vector3.INF, Vector3.INF]
	wrists = Vector2(keyed["wrist"], _keys.at(minf(t + 0.8, part * 10.0 + 9.99))["wrist"])
	claws = keyed["claws"]
	for key: String in keyed:
		if key not in LIMBS and key not in ["wrist", "claws"]:
			p[key] = keyed[key]
	match part:
		0: _gathers(p, keyed, s, here, vault, gait)
		1: _in_the_air(p, keyed, s - 1.0, gait)
		2: _comes_down(p, s - 2.0, here, vault, gait)
	for side: float in [-1.0, 1.0]:      # held out ahead its elbows are underneath, and behind once the arm stands
		p["er" if side < 0.0 else "el"] = Vector3(0.45 * side, 0.05, -1.0).lerp(Vector3(0.40 * side, -0.80, -0.60), smoothstep(0.2, 0.8, s) * (1.0 - smoothstep(2.0, 2.6, s)))
	for i: int in 4:
		var foot := gait.feet[i]
		foot.at = here * (p[LIMBS[i]] as Vector3)
		foot.from = foot.at
		foot.roll = p[["rl", "rr", "rhl", "rhr"][i]]
	gait.going = true
	gait.stands_at(here)
	tick(p)


## What is left of a landing, also after the leap is over.
func tick(p: Dictionary) -> void:
	blades = clampf(dip.x * 0.35, 0.0, 0.05)
	if dip == Vector2.ZERO:
		return
	var w: float = (TAKES[way] as Vector2).x
	for i: int in 2:      # caught as a weight on springs is that does not swing back
		dip.y += (-w * w * dip.x - 2.0 * w * dip.y) * 0.5
		dip.x += dip.y * 0.5
	if absf(dip.x) < 0.001 and absf(dip.y) < 0.001:
		dip = Vector2.ZERO
	p["hip"] -= Vector3(0, dip.x, 0)
	p["chestr"] += Vector3(dip.x * (TAKES[way] as Vector2).y, 0, 0)
	p["neckr"] -= Vector3(dip.x * 20.0, 0, 0)


## The last stride: each hind foot goes to where it will push from, stands, and the body goes on over it. The hands let go of the ground.
func _gathers(p: Dictionary, keyed: Dictionary, s: float, here: Transform3D, vault: Vault, gait: Gait) -> void:
	var back := here.affine_inverse()
	for i: int in 2:
		var u := smoothstep(PLANTS[i].x, PLANTS[i].y, s)
		var foot := gait.feet[i]
		if _to[i] == Vector3.INF and u > 0.0:      # behind its middle as the legs are straight; until then it has so far to go
			var push: Vector3 = _keys.at(10.0)[LIMBS[i]]
			_to[i] = here * Vector3(push.x, 0, push.z) + vault.still()
			_to[i] = here.origin + (_to[i] - here.origin).slide(Vector3.UP)
		var at := _from[i] if u <= 0.0 else _from[i].lerp(_to[i], u) + Vector3.UP * 0.07 * sin(PI * u)
		p[LIMBS[i]] = back * at
		foot.down = u <= 0.0 or u >= 1.0
		foot.air = 0.0 if foot.down else u
		foot.spent = smoothstep(PLANTS[i].y, 1.0, s) if u >= 1.0 else 0.0
		p["rl" if i == 0 else "rr"] = float(keyed["rl" if i == 0 else "rr"]) if u >= 1.0 else 20.0 * sin(PI * u)
	var k := smoothstep(0.0, 0.45, s)
	palm = 1.0 - k
	for i: int in 2:
		var id: String = LIMBS[i + 2]
		var foot := gait.feet[i + 2]
		p[id] = (keyed[id] as Vector3) + (back * _from[i + 2] - (_keys.at(0.0)[id] as Vector3)).limit_length(0.9) * (1.0 - smoothstep(0.0, 0.95, s)) if s > 0.0 else back * _from[i + 2]
		foot.down = false
		foot.air = 0.5
		foot.spent = 0.0
		p["rh" + id[1]] = 26.0 * sin(PI * k)


func _in_the_air(p: Dictionary, keyed: Dictionary, k: float, gait: Gait) -> void:
	var late := 1.0 - smoothstep(0.0, 0.45, k)
	for i: int in 4:
		p[LIMBS[i]] = (keyed[LIMBS[i]] as Vector3) + _mine[i] * late
		gait.feet[i].down = false
		gait.feet[i].air = lerpf(0.30, 0.75, k)
		gait.feet[i].spent = 0.0
	if at_someone:      # down through them, not under them
		for id: String in ["hl", "hr"]:
			p[id] += Vector3.UP * 0.22 * sin(PI * smoothstep(0.50, 1.0, k))
	palm = smoothstep(0.72, 0.98, k)
	p["rhl"] = -22.0 * sin(PI * palm)
	p["rhr"] = p["rhl"]


## Its hands stand where they came down and it goes on over them; the hind feet are set down behind them.
func _comes_down(p: Dictionary, k: float, here: Transform3D, vault: Vault, gait: Gait) -> void:
	var back := here.affine_inverse()
	palm = 1.0
	var speed := vault.go.slide(Vector3.UP).length()
	var lets := smoothstep(0.72, 1.0, k) * smoothstep(3.0, 6.0, speed)
	for i: int in 2:
		var foot := gait.feet[i + 2]
		var at := _from[i + 2]
		at.y = here.origin.y
		p[LIMBS[i + 2]] = back * at + Vector3(0, 0.10, 0.10) * lets
		p["rh" + LIMBS[i + 2][1]] = 40.0 * lets
		foot.down = lets <= 0.0
		foot.spent = k * 0.8
		foot.air = lets * 0.2
	for i: int in 2:
		var foot := gait.feet[i]
		var u := smoothstep(0.0, 0.92 if i == 0 else 1.0, k)
		var land := here * HOME[i] + _goes * maxf(0.0, vault.left)
		if _to[i] != Vector3.INF:
			land = _to[i].move_toward(land, 0.12)
		_to[i] = land
		var at := (here * ((_keys.at(20.0)[LIMBS[i]] as Vector3) + _mine[i])).lerp(land, u)      # from its own body to the ground
		at.y = here.origin.y + ((_keys.at(20.0)[LIMBS[i]] as Vector3).y + _mine[i].y) * (1.0 - u)
		p[LIMBS[i]] = back * at
		foot.down = u >= 0.999
		foot.air = lerpf(0.75, 1.0, u)
		foot.spent = 0.0
		p["rl" if i == 0 else "rr"] = lerpf(8.0, -6.0, u)
	if k > 0.85 and not _behind:      # and the rump goes down over the hind legs after the breast: two weights, not one
		_behind = true
		dip.y += vault.hit / 60.0 * 0.22


var _goes: Vector3                   # metres a tick it goes now


func going(by: Vector3) -> void:
	_goes = by.slide(Vector3.UP) / 60.0


## The leap is over and the gallop has it: the hind feet are down, and it is their turn to push.
func hands_over(gait: Gait) -> void:
	_part = -1
	palm = 1.0
	gait.phase = gait.beats[1] - 0.095 if gait.beats[1] < 0.3 else 0.02      # both only now begin to stand: they have the whole of it to push
	for i: int in 4:
		var foot := gait.feet[i]
		foot.from = foot.at
		foot.down = i < 2
		foot.spent = 0.0
		foot.air = 0.0
		foot.soon = false
		foot.aside = 0.0
		foot.goal = Vector3.INF
	gait.going = true
