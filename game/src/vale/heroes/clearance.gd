class_name Clearance
extends RefCounted
## Keeps arms, claws and what they hold out of the body they belong to, in any pose: walks, blows, the guard, whatever comes.
## It is the last word before the joints are drawn, after walls (BodyRoom) and ground (Footing). In this order, each step only for
## what the one before could not do:
##   the hands   go out by the shortest way, both together when they hold the same pole, never further than the arms reach;
##               the pole turns in them, and the second one runs along it to where its arm can go;
##   the collar  gives: a shoulder rises with its arm and comes forward when the arm reaches across;
##   the elbow   goes round the line from shoulder to wrist, no further than it must, always by the outer side.
## It asks the pose of a few ticks from now as well, so it begins before something touches; what it adds comes and goes by a
## limited pace, that of the hand itself when the hand is quick. In a pose that is clear it changes nothing at all.

class Moment:                          # the trunk and the legs at one time
	var parts: Array = []              # [into its space, rows, out of its space, axis from, axis to, half its width]
	var legs: Array = []               # [from, to, half thick there, half thick here]
	var beside: Array = []             # [from, to, half thick, -, whether a forearm minds it too]
	var weight: float = 1.0

const AIR: float = 0.010               # metres it leaves
const LOOKS: Array[int] = [0, 3, 6]    # ticks from now
const LIKE: Array[float] = [1.0, 0.75, 0.45]
const FAR: float = 0.20                # metres a hand may be taken off its place
const CUTTING: float = 0.055           # and while the iron cuts: there its path is the blow
const STEP: float = 0.30               # radians between the angles it tries

## Which moves it may act on: a new one is not touched until somebody measured it with and without, looked at it, and wrote its
## name in Anatomy ("admits"). For the audits: "off", "all", or "" for as it is in the game.
static var asked: String = Args.get_value("solver")

var can: Dictionary                    # Anatomy.MAN or WOLF
var share: float = 1.0                 # 0 it keeps out of the move that runs, 1 it acts; comes and goes over a few ticks
var on: bool = true
var now: Moment
var later: Array = []                  # Moments
var cuts: bool = false
var moved: Dictionary = {}             # hand -> what it has been moved by, in the body's own space
var turned: Dictionary = {}            # side -> radians its elbow is off where the pose has it
var collar: Dictionary = {}            # side -> what the shoulder gives, in the chest's space
var _far: float = FAR
var _was: Dictionary = {}              # hand -> where it was asked to be, in the body's own space
var _pace: Dictionary = {}             # hand -> metres it went since
var _place: Dictionary = {}            # side -> where its wrist was from its shoulder, in the body's own space
var _left: Dictionary = {}             # side -> what the elbow could not do: the hand does it from the next tick on
var _back: Basis
var _deep: float
var _way: Vector3
var _at: Vector3
var _spin: Vector3                     # what the pole is turned by, in the body's own space
var _turns: float = 0.6                # radians it may be, less while it cuts
var _slid: float = 0.0


func _init(p_can: Dictionary) -> void:
	can = p_can


## `trunk` as Anatomy.trunk gives it, `legs`: [name, from, to].
static func moment(trunk: Array, legs: Array, weight: float = 1.0) -> Moment:
	var out := Moment.new()
	out.weight = weight
	for one: Array in trunk:
		var frame: Transform3D = one[1]
		var rows: Array = one[2]
		var wide := 0.0
		for r: Array in rows:
			wide = maxf(wide, maxf(r[1], float(r[2]) + absf(r[3])))
		out.parts.append([frame.affine_inverse(), rows, frame.basis, frame * Vector3(0, rows[0][0], rows[0][3]), frame * Vector3(0, rows[-1][0], rows[-1][3]), wide])
	for leg: Array in legs:
		var fat: Array = Anatomy.FAT[leg[0]]
		out.legs.append([leg[1], leg[2], fat[0], fat[1]])
	return out


## The pose a body will be in `n` ticks from now, as far as it is known: the move goes on, and what is left of the last one melts
## over `takes` ticks. Empty when nothing is known to change.
static func soon(move: Keyed, passage: Passage, keys: Array[String], p: Dictionary, t: float, n: int) -> Dictionary:
	if move == null and not passage.busy():
		return {}
	var out: Dictionary = move.at(minf(t + n, move.last)) if move != null else passage.base.duplicate()
	out.merge(p)
	if passage.busy():
		passage.lay(out, n, keys)
	return out


func begin(here: Transform3D, moments: Array, p_cuts: bool, move: String = "", pressed: float = 0.0) -> void:
	var may: bool = asked != "off" and (asked == "all" or move == "" or move in (can["admits"] as Array))
	share = move_toward(share, 1.0 if may else 0.0, 0.2)
	_back = here.basis.inverse()
	now = moments[0]
	later = moments
	cuts = p_cuts
	_far = move_toward(_far, lerpf(CUTTING, FAR, pressed) if cuts else FAR, 0.05 if cuts else 0.02)
	_turns = move_toward(_turns, lerpf(0.10, 0.20, pressed) if cuts else 0.6, 0.12 if cuts else 0.05)


## How near and how far a wrist can be from its shoulder.
func span(l1: float, l2: float) -> Vector2:
	var shut: float = can["elbow"].x
	return Vector2(sqrt(l1 * l1 + l2 * l2 - 2.0 * l1 * l2 * cos(deg_to_rad(shut + 3.0))), l1 + l2 - 0.006)


## How deep the deepest point of this line is, into `_deep`, and the way out, into `_way`. `fat` at each end.
func _line(at: Moment, a: Vector3, b: Vector3, fat_a: float, fat_b: float, with_legs: bool = true) -> void:
	for part: Array in at.parts:
		var pair := Geometry3D.get_closest_points_between_segments(a, b, part[3], part[4])
		var gap := pair[0].distance_to(pair[1])
		if gap > float(part[5]) + maxf(fat_a, fat_b):
			continue
		var long := a.distance_to(b)
		var mid := pair[0].distance_to(a) / maxf(0.001, long)
		var back: Transform3D = part[0]
		var span := minf(0.5, 0.11 / maxf(0.05, long))
		for i: int in 5:
			var k: float = mid + span * [0.0, -1.0, 1.0, -2.0, 2.0][i]
			if k < 0.0 or k > 1.0:
				continue
			var q := back * a.lerp(b, k)
			var deep := lerpf(fat_a, fat_b, k) + AIR - Anatomy.near(q, part[1])
			if deep > _deep:
				_deep = deep
				_at = a.lerp(b, k)
				_way = (part[2] as Basis) * _outwards(q, part[1])
	if with_legs:
		for leg: Array in at.legs:
			var pair := Geometry3D.get_closest_points_between_segments(a, b, leg[0], leg[1])
			var gap := pair[0].distance_to(pair[1])
			var k := pair[1].distance_to(leg[0]) / maxf(0.001, (leg[0] as Vector3).distance_to(leg[1]))
			var deep := lerpf(leg[2], leg[3], k) + lerpf(fat_a, fat_b, pair[0].distance_to(a) / maxf(0.001, a.distance_to(b))) + AIR - gap
			if deep > _deep and gap > 0.001:
				_deep = deep
				_at = pair[0]
				_way = (pair[0] - pair[1]) / gap


## How deep a pole from `a` to `b` and the arms that lead it are in a trunk, all of it together, in whatever space they are given.
## `arms_`: [shoulder, hand] each.
func pole_in(trunk: Array, a: Vector3, b: Vector3, arms_: Array = []) -> float:
	var at := moment(trunk, [])
	_deep = 0.0
	_line(at, a, b, Anatomy.FAT["pole"][0], Anatomy.FAT["pole"][0], false)
	var sum := _deep
	for one: Array in arms_:
		_deep = 0.0
		_line(at, (one[0] as Vector3).lerp(one[1], 0.35), one[1], -0.045, 0.02, false)
		sum += _deep
	return sum


static func _outwards(q: Vector3, rows: Array) -> Vector3:
	var y := clampf(q.y, rows[0][0], rows[-1][0])
	var i := 0
	while i < rows.size() - 2 and y > rows[i + 1][0]:
		i += 1
	var k: float = (y - rows[i][0]) / (rows[i + 1][0] - rows[i][0])
	var w := lerpf(rows[i][1], rows[i + 1][1], k)
	var d := lerpf(rows[i][2], rows[i + 1][2], k)
	var z := q.z - lerpf(rows[i][3], rows[i + 1][3], k)
	var out := Vector3(q.x / (w * w), 0, z / (d * d)).normalized()
	if q.y > y:
		out = (out * 0.5 + Vector3.UP).normalized()
	return out if out != Vector3.ZERO else Vector3.BACK


## Where the hand named `id` has to go to be clear: `lines` of it now and later, one Array for each moment, each line
## [from, to, thick there, thick here]; `ties`: [wrist, shoulder, how near and how far they can be]. `iron`: for each moment
## the pole it holds, [from, to], or nothing: that may turn in his hands besides. Says by how much, in the world.
func out(id: String, asked: Vector3, lines: Array, ties: Array, iron: Array = [], grips: Array = []) -> Vector3:
	_pace[id] = asked.distance_to(_was.get(id, asked))
	_was[id] = asked
	var want := Vector3.ZERO
	var spin := Vector3.ZERO
	for n: int in later.size():
		var m: Moment = later[n]
		var by := want
		var bent := spin
		for go: int in 6:
			_deep = 0.0
			for one: Array in lines[n]:
				_line(m, (one[0] as Vector3) + by, (one[1] as Vector3) + by, one[2], one[3])
			var hand := _deep
			if not iron.is_empty():
				var fat: float = Anatomy.FAT["pole"][0]
				var grip: Vector3 = (grips[n] as Vector3) + by
				var turn := Basis(bent.normalized(), bent.length()) if bent.length() > 0.0001 else Basis.IDENTITY
				_line(m, grip + turn * ((iron[n][0] as Vector3) - grips[n]), grip + turn * ((iron[n][1] as Vector3) - grips[n]), fat, fat)
				if _deep > hand + 0.0001:      # the further from his hand it is, the more by turning
					var arm := _at - grip
					var share := smoothstep(0.12, 0.45, arm.length())
					bent = (bent + arm.cross(_way) * (_deep * 1.15 * share / maxf(0.0001, arm.length_squared()))).limit_length(_turns)
					by += _way * _deep * (1.0 - share * 0.8)
					continue
			if _deep <= 0.001:
				break
			by += _way * _deep
		want += (by - want) * m.weight
		spin += (bent - spin) * m.weight
	want += _left.get(id, Vector3.ZERO)
	for tie: Array in ties:
		var d: Vector3 = (tie[0] as Vector3) + want - tie[1]
		var long := d.length()
		if long > tie[3]:
			want -= d / long * minf(long - float(tie[3]), want.length())
		elif long < tie[2] and long > 0.01:
			want += d / long * (float(tie[2]) - long)
	want = _back * want.limit_length(_far) * share
	var was: Vector3 = moved.get(id, Vector3.ZERO)
	var quick: float = (0.030 if want.length() > was.length() else 0.016) + 0.45 * float(_pace[id])
	was = was.move_toward(want, minf(quick, was.distance_to(want) * 0.6 + 0.001))
	moved[id] = was if was.length() > 0.0005 or want != Vector3.ZERO else Vector3.ZERO
	if not iron.is_empty():
		spin = _back * spin * share
		_spin = _spin.move_toward(spin, minf((0.09 if spin.length() > _spin.length() else 0.05) + 0.8 * float(_pace[id]), _spin.distance_to(spin) * 0.6 + 0.002))
	return _back.inverse() * (moved[id] as Vector3)


## The way the pole points, `way`, after what `out` found; in the body's own space.
func turn(way: Vector3) -> Vector3:
	return way.rotated(_spin.normalized(), _spin.length()) if _spin.length() > 0.0005 else way


## How far down the pole the other hand goes: where the pose has it, or nearer to the first one if there its arm would go
## through him, now or in a moment. `each`: for every moment [gap, grip, way, rise, from, low, high]: how far down it is asked to
## be, the pole, from what it holds to its wrist, its shoulder, as near and far as its arm gets.
func along_pole(each: Array) -> float:
	var less := 0.0
	for n: int in each.size():
		var one: Array = each[n]
		var low: float = one[5]
		var asked := clampf(one[0], low, one[6])
		var goal := asked
		var best := _reaches(later[n], one[1] - one[2] * asked, one[3], one[4])
		if best > 0.02:
			var g := asked
			while g > low + 0.02:
				g = maxf(low, g - 0.07)
				var cost := _reaches(later[n], one[1] - one[2] * g, one[3], one[4]) + 0.02 * (asked - g)
				if cost < best - 0.004:
					best = cost
					goal = g
				if cost < 0.02:
					break
		less = maxf(less, (asked - goal) * (1.0 if n == 0 else 0.9))
	less *= share
	var here: Array = each[0]
	_slid = move_toward(_slid, less, minf(0.035 + 0.6 * float(_pace.get("r", 0.0)), absf(less - _slid) * 0.6 + 0.001))
	return clampf(clampf(here[0], here[5], here[6]) - _slid, here[5], here[6])


## How badly an arm from there gets to a hand here: what of the hand is inside, and how deep the straight way to it goes.
func _reaches(at: Moment, hold: Vector3, rise: Vector3, from: Vector3) -> float:
	_deep = 0.0
	_line(at, hold, hold + rise, 0.040, 0.034)
	var hand := _deep
	_deep = 0.0
	_line(at, from.lerp(hold + rise, 0.35), hold + rise, -0.045, 0.0, false)
	return hand + _deep


## A hand that is led by something else for now: what was given to it melts, and is not there when it is let go.
func rest(id: String) -> void:
	if moved.has(id):
		var by: Vector3 = moved[id]
		moved[id] = by * 0.85 if by.length() > 0.002 else Vector3.ZERO


## What the shoulder gives, in the chest's space. `s`: 1 on the left. `rest`: where it is.
func gives(side: String, s: float, chest: Transform3D, rest: Vector3, wrist: Vector3, long: float) -> Vector3:
	var play: Vector4 = can["collar"]
	var to := chest.affine_inverse() * wrist - rest
	var far := clampf(to.length() / long, 0.0, 1.0)
	var way := to.normalized()
	var up := smoothstep(deg_to_rad(60.0), deg_to_rad(150.0), way.angle_to(Vector3.DOWN))
	var across := smoothstep(0.10, 0.7, -way.x * s)
	var reaches := smoothstep(0.80, 1.0, far)
	var want := Vector3(-s * play.w * across, play.x * up, 0)
	want.z = play.y * maxf(maxf(way.z, 0.0) * reaches, across) if way.z > -0.2 else play.z * way.z * reaches
	var was: Vector3 = collar.get(side, want)
	collar[side] = was + ((want - was) * 0.35).limit_length(0.012)
	return collar[side] * share


func _arm(at: Moment, from: Vector3, elbow: Vector3, wrist: Vector3, chest: Basis) -> float:
	_deep = 0.0
	_line(at, from.lerp(elbow, 0.5), elbow, 0.056, Anatomy.FAT["upper"][1])
	_line(at, elbow, wrist, Anatomy.FAT["fore"][0], Anatomy.FAT["fore"][1])
	for one: Array in at.beside:      # what crosses the arm without being the body: the pole, the other arm
		_past(from, elbow, 0.055, one)
		if one[4]:
			_past(elbow, wrist, 0.044, one)
	var behind := -(elbow - from).normalized().dot(chest.z) - sin(deg_to_rad(can["back"]))
	return _deep + 0.3 * maxf(0.0, behind)


func _past(a: Vector3, b: Vector3, fat: float, one: Array) -> void:
	var pair := Geometry3D.get_closest_points_between_segments(a, b, one[0], one[1])
	var gap := pair[0].distance_to(pair[1])
	var deep := fat + float(one[2]) + AIR * 0.5 - gap
	if deep > _deep and gap > 0.001:
		_deep = deep
		_at = pair[0]
		_way = (pair[0] - pair[1]) / gap


## One arm at one time, ready to be tried at any angle: [moment, shoulder, wrist, along, middle, radius, way, chest].
func _bow(at: Moment, from: Vector3, wrist: Vector3, l1: float, l2: float, way: Vector3, chest: Basis) -> Array:
	var d := wrist - from
	var far := clampf(d.length(), absf(l1 - l2) + 0.01, l1 + l2 - 0.002)
	var along := d.normalized()
	var x := (l1 * l1 - l2 * l2 + far * far) / (2.0 * far)
	return [at, from, wrist, along, from + along * x, sqrt(maxf(0.0, l1 * l1 - x * x)), (way - along * way.dot(along)).normalized(), chest]


func _at_angle(bow: Array, a: float) -> float:
	return _arm(bow[0], bow[1], (bow[4] as Vector3) + (bow[6] as Vector3).rotated(bow[3], a) * float(bow[5]), bow[2], bow[7])


## The angle nearest to what the pose asks at which the arm is as clear as it gets: [radians, what is still inside]. It looks
## first where an elbow is furthest from the trunk, straight out from its axis, and from there back towards the pose.
func _best(bow: Array, start: float) -> Array:
	var along: Vector3 = bow[3]
	var mid: Vector3 = bow[4]
	var chest: Array = (bow[0] as Moment).parts[0]
	var axis := Geometry3D.get_closest_point_to_segment(mid, chest[3], chest[4])
	var away := (mid - axis).normalized() - (bow[7] as Basis).y * 0.35
	away -= along * away.dot(along)
	var a := (bow[6] as Vector3).signed_angle_to(away, along) if away.length() > 0.02 else 0.0
	var best := _at_angle(bow, a)
	var at := a
	if best > 0.002:
		for i: int in range(1, 4):
			for sign_: float in [1.0, -1.0]:
				var one := _at_angle(bow, a + sign_ * STEP * 1.2 * i) + 0.003 * i
				if one < best - 0.003:
					best = one
					at = a + sign_ * STEP * 1.2 * i
	if start <= best + 0.004:
		return [0.0, start]
	at = wrapf(at, -PI, PI)
	var free := at
	var pose := 0.0
	for i: int in 3:
		var half := (free + pose) * 0.5
		if _at_angle(bow, half) <= best + 0.003:
			free = half
		else:
			pose = half
	return [free, best]


## The unit way, square to the line from shoulder to wrist, in which the elbow goes; `way`: where the pose wants it, square to
## that line. `coming`: the same arm in the moments after this one: [shoulder, wrist, way, chest].
func elbow(side: String, from: Vector3, wrist: Vector3, l1: float, l2: float, way: Vector3, chest: Basis, coming: Array = []) -> Vector3:
	var bows: Array = [_bow(now, from, wrist, l1, l2, way, chest)]
	for n: int in range(1, mini(later.size(), coming.size() + 1)):
		var c: Array = coming[n - 1]
		bows.append(_bow(later[n], c[0], c[1], l1, l2, c[2], c[3]))
	var was: float = turned.get(side, 0.0)
	var goal := 0.0
	var worst := 0.0
	var lead := 0.0
	for n: int in bows.size():
		var start := _at_angle(bows[n], 0.0) if float(bows[n][5]) > 0.015 else 0.0
		if start <= 0.002:
			continue
		worst = maxf(worst, start)
		var one: float = _best(bows[n], start)[0]
		if lead == 0.0:
			goal = one * (1.0 if n == 0 else lerpf(LIKE[n], 1.0, 0.4))
			lead = LIKE[n]
		else:      # and a little of what comes after
			goal += wrapf(one - goal, -PI, PI) * 0.35 * LIKE[n]
	goal = was + wrapf(goal * share - was, -PI, PI)
	if absf(goal - was) > 1.0:      # a long way round: by the side where there is room now
		var half := (goal + was) * 0.5
		if _at_angle(bows[0], half) > _at_angle(bows[0], half + PI) + 0.01:
			goal -= signf(goal - was) * TAU
	var hand := side.right(1)
	# as quick as the arm itself goes, whoever leads it: a hand on the pole is carried by the other one
	var place := _back * (wrist - from)
	var quick: float = 0.20 + 3.0 * place.distance_to(_place.get(side, place))
	_place[side] = place
	was += clampf((goal - was) * 0.55, -quick, quick)
	if goal == 0.0 and absf(was) < 0.002:
		was = 0.0
	turned[side] = wrapf(was, -PI, PI)
	# what is still inside is for the hand
	var still := Vector3.ZERO
	if worst > 0.002:
		_at_angle(bows[0], was)
		if _deep > 0.012 and absf(goal - was) < 0.5:
			still = _way * _deep
	_left[hand] = ((_left.get(hand, Vector3.ZERO) as Vector3) * 0.85 + still * 0.35).limit_length(FAR)
	return way.rotated(bows[0][3], was) if was != 0.0 else way
