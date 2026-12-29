class_name Gait
extends RefCounted
## Where the feet go. A foot on the ground stays on that spot of the world until it is lifted, whatever the body does above
## it; a foot in the air is on its way to where the body will be when it lands. So nobody slides. Two feet or four.
## It plans on a flat floor at the height he stands at: slopes and steps are put under it afterwards (Footing).

class Foot:
	var at: Vector3            # the sole, in the world
	var from: Vector3          # where it left the ground
	var down: bool = true
	var step: float = 0.0      # 0 to 1 through a step taken on the spot
	var roll: float = 0.0      # degrees: heel up (+), toes up (-)
	var air: float = 0.0       # 0 to 1 through the swing, 0 when down
	var quick: bool = false    # the step on the spot is a hasty one: nothing else holds him up
	var spent: float = 0.0     # 0 to 1 through its time on the ground
	var soon: bool = false     # in the air, and it comes down at once: that is not thought over again half-way
	var goal: Vector3 = Vector3.INF          # where it is to land; none yet on leaving the ground
	var aside: float = 0.0     # metres it goes further out than its way, round the other leg

const TURNS: float = 11.0      # degrees a foot may turn in a tick
const BESIDE: float = 0.17     # metres between two feet that pass each other
const ROUND: float = 0.13      # metres a tick it may be moved aside for that
const VEERS: float = 0.2      # metres a tick the place a foot is on its way to may move
const HASTE: float = 1.0 / 9.0 # of its way through the air in a tick, at most

var feet: Array[Foot] = []
var beats: Array[float]        # per foot, when in the stride it lands
var phase: float = 0.0
var landed: float = 0.0        # 1 when a foot has just come down, falling to 0
var duty: float = 0.6          # how much of a stride a foot spends on the ground
var going: bool = false
var length: Vector2 = Vector2(1.5, 0.42)      # metres a stride covers: at a creep, and more per metre a second
var share: Vector2 = Vector2(0.62, 0.30)      # duty walking, and at a full run
var span: Vector2 = Vector2(1.6, 6.8)         # metres a second: still a walk, already a full run
var lift: Vector2 = Vector2(0.12, 0.30)
var active: int = 4                            # only the first so many are walked on; the others wait under him
var reach: float = 0.62                       # furthest a foot may be ahead of or behind its hip
var near: float = 0.62                        # the same for the fore feet of four, whose legs are shorter
var fold: float = 0.0                         # metres more the fore feet are lifted than the hind ones
var fling: Vector2 = Vector2.ZERO             # metres on and up the fore feet are thrown before they come down
var heel: float = 0.50                        # how much of its time on the ground has passed when the heel comes up
var strike: Vector2 = Vector2(-16.0, -16.0)   # degrees at landing, walking and running: toes up (-), or on the ball of the foot (+)
var flat_by: Vector2 = Vector2(0.22, 0.22)    # how much of its time on the ground until the whole sole is down
var push: Vector2 = Vector2(46.0, 46.0)       # how far the heel is up when the toes leave
var heels: Vector2 = Vector2.ZERO             # `heel` walking and running, when they differ
var stays: float = 9.0                        # metres behind him a foot may be when it leaves: what his leg can do
var wide: float = 0.45                        # and how far to the side of its own line, when he turns
var trail: float = 0.0                        # and how much of that is because he steps further back than ahead
var toss: float = 30.0                        # degrees more the heel goes up once the foot is in the air
var swing: float = 27.0                       # ticks a foot is in the air at the longest: braking, he takes shorter steps, not slower ones
var rump: float = NAN                          # radians the pelvis came round this tick, if that is not how far he turned
var _facing: float = 0.0                      # which way he looked a tick ago
var _flat: float = 0.0                        # how high that floor was a tick ago


func _init(p_beats: Array[float]) -> void:
	beats = p_beats
	for b: float in beats:
		feet.append(Foot.new())


## 0 walking, 1 running.
func running(speed: float) -> float:
	return smoothstep(span.x, span.y, speed)


func _floor(p: Vector3, flat: float) -> Vector3:
	p.y = flat
	return p


## Puts the feet down where they are being shown, after a move that placed them itself.
func set_down(spots: Array, flat: float) -> void:
	_flat = flat
	for i: int in feet.size():
		feet[i].at = spots[i]
		feet[i].from = spots[i]
		feet[i].down = true
		feet[i].step = 0.0
	going = false


## Somebody else has placed the feet this tick, for a body that is here.
func stands_at(here: Transform3D) -> void:
	_flat = here.origin.y
	_facing = atan2(here.basis.z.x, here.basis.z.z)


## `homes`: under its hip or shoulder, where each foot stands when he stands (in his own space).
func tick(here: Transform3D, vel: Vector3, homes: Array, first: bool) -> void:
	var rolls := feet.map(func(f: Foot) -> float: return f.roll)
	_step(here, vel, homes, first)
	for i: int in feet.size():   # starting, stopping and landing included, an ankle turns; it does not jump
		feet[i].roll = move_toward(rolls[i], feet[i].roll, TURNS)


## A leg in the air goes round the one he stands on, not through it. Which side is which is up to his hips, and in a turn they are not yet
## where he faces: so whoever moves him calls this once they are placed. `hips` is their turn in the world. `first` 2: the same for the hands of four, and then the shoulders say it.
func keep_apart(hips: Basis, homes: Array, first: int = 0) -> void:
	for i: int in range(first, first + 2):
		var foot := feet[i]
		if foot.down:
			continue
		var other := feet[2 * first + 1 - i]
		var off := hips.inverse() * (foot.at - other.at)
		var out := 1.0 if i == first else -1.0
		var room := minf(BESIDE, 0.8 * absf((homes[first] as Vector3).x - (homes[first + 1] as Vector3).x))
		var by := maxf(0.0, room - off.x * out) * (1.0 - smoothstep(0.25, 0.60, absf(off.z)))
		foot.aside = move_toward(foot.aside, out * minf(by, 0.40) * (1.0 if other.down else 0.5), ROUND)
		foot.at += hips.x * foot.aside


func _step(here: Transform3D, vel: Vector3, homes: Array, first: bool) -> void:
	vel.y = 0.0
	var speed := vel.length()
	var flat := here.origin.y
	landed = maxf(0.0, landed - 0.09)
	for foot: Foot in feet:      # the floor goes up and down with him
		foot.at.y += flat - _flat
		foot.from.y += flat - _flat
	_flat = flat
	var facing := atan2(here.basis.z.x, here.basis.z.z)
	var swung := Basis(Vector3.UP, wrapf(facing - _facing, -PI, PI)) if not first else Basis.IDENTITY
	_facing = facing
	var hind := swung if is_nan(rump) or first else Basis(Vector3.UP, rump)
	var round_: Array[Basis] = [hind, hind, swung, swung]
	if first or feet[0].at.distance_to(here.origin) > 3.0:
		for i: int in feet.size():
			feet[i].at = _floor(here * (homes[i] as Vector3), flat)
			feet[i].from = feet[i].at
			feet[i].down = true
	for i: int in range(active, feet.size()):
		feet[i].at = _floor(here * (homes[i] as Vector3), flat)
		feet[i].from = feet[i].at
		feet[i].down = false      # it carries nothing
		feet[i].goal = Vector3.INF
		feet[i].air = 0.0
		feet[i].roll = 0.0
	if speed < 0.45:
		if going:  # a foot caught in the air goes on from where it is, not from where it left the ground
			for foot: Foot in feet:
				if not foot.down:
					foot.from = foot.at
					foot.aside = 0.0
					foot.step = 0.0
			var first_down := 0     # and one of them comes down at once
			for i: int in mini(active, feet.size()):
				if feet[i].down or feet[i].air > feet[first_down].air:
					first_down = i
				if feet[i].down:
					break
			if not feet[first_down].down:
				feet[first_down].quick = true
		going = false
		for foot: Foot in feet:
			foot.spent = 0.0
			foot.soon = false
			foot.goal = Vector3.INF
		_shuffle(here, homes, flat)
		return
	var long := length.x + length.y * speed
	duty = minf(lerpf(share.x, share.y, running(speed)), 2.0 * reach / long)
	var way := vel / speed
	if not going:  # the foot that is furthest behind goes first
		going = true
		for foot: Foot in feet:   # one that was in the air already goes on from where it is
			if not foot.down:
				foot.from = foot.at
				foot.goal = foot.at
				foot.aside = 0.0
				foot.air = 0.0
		var back := 0
		for i: int in mini(active, feet.size()):
			if (feet[i].at - here.origin).dot(way) < (feet[back].at - here.origin).dot(way):
				back = i
		phase = fposmod(duty - beats[back] + 0.02, 1.0)
	duty = minf(duty, 2.0 * (stays - trail) / long)
	var goes := speed / 60.0 / long
	if goes < (1.0 - duty) / swing:
		goes = (1.0 - duty) / swing
		long = speed / 60.0 / goes
		duty = minf(duty, 2.0 * reach / long)
	phase = fposmod(phase + goes, 1.0)
	var hinds := duty
	var run := running(speed)
	var lands := lerpf(strike.x, strike.y, run)
	var leaves := lerpf(push.x, push.y, run)
	var up_from := lerpf(heels.x, heels.y, run) if heels != Vector2.ZERO else heel
	for i: int in mini(active, feet.size()):
		var foot := feet[i]
		var ph := fposmod(phase - beats[i], 1.0)
		duty = hinds if i < 2 else minf(hinds, 2.0 * near / long)
		var late := (here.origin - foot.at).dot(way) > stays + 0.06      # his pace has changed: this leg can follow no further
		late = late or absf((foot.at - here * (homes[i] as Vector3)).dot(Vector3(way.z, 0, -way.x))) > wide      # or he turned away from it
		if foot.down and not late and (ph < duty or ph > 0.9 and foot.spent < 0.3):
			foot.air = 0.0
			foot.spent = ph / duty if ph < duty else 0.0
			foot.roll = leaves * smoothstep(up_from, 1.0, foot.spent) + lands * (1.0 - smoothstep(0.0, lerpf(flat_by.x, flat_by.y, run), foot.spent))
			continue
		if foot.down:
			foot.down = false
			foot.soon = false
			foot.goal = Vector3.INF
			foot.aside = 0.0
			foot.from = foot.at
			foot.air = maxf(ph - duty - goes, -goes) / (1.0 - duty) if ph >= duty and ph - duty < goes else 0.0
		if i < 2:      # a leg in the air hangs from the pelvis: when he turns it turns with him, and does not cross the other one
			foot.from = here.origin + round_[i] * (foot.from - here.origin)
		# through the air it only goes forward, whatever his pace does meanwhile, and it is down when it has arrived
		var left := (1.0 - ph) / goes
		if foot.soon or ph < duty and (duty - ph) / goes > (1.0 - foot.air) / HASTE + 3.0:
			foot.soon = true
			left = 0.0     # late: it should be standing already. With hardly time to stand, it goes on to its next place
		elif ph < duty and foot.air > 0.8:
			left = 0.0     # nearly down: its next place is a whole stride away, and it would fly there and back
		var u := maxf(0.0, foot.air + minf(HASTE, (1.0 - foot.air) / (left + 1.0)))
		left = maxf(left, (1.0 - u) / HASTE)
		foot.air = u
		if u > 0.999:
			foot.down = true
			foot.air = 0.0
			foot.spent = 0.0
			foot.roll = lands
			foot.at = _floor(foot.at, flat)
			landed = 1.0
			continue
		var home: Vector3 = here.basis * (homes[i] as Vector3)
		var land := _floor(here.origin + home + vel * left / 60.0 + way * duty * long * 0.5, flat)
		if foot.goal.is_finite():      # he may think better of it half-way, but a leg has to be swung there
			land = _floor(here.origin + round_[i] * (foot.goal - here.origin), flat).move_toward(land, VEERS)
		foot.goal = land
		var k := u * u * (3.0 - 2.0 * u)
		k = lerpf(u, k, 0.6)
		foot.at = foot.from.lerp(land, k)
		foot.at.y += (lerpf(lift.x, lift.y, running(speed)) + (fold if i > 1 else 0.0)) * sin(PI * pow(u, 0.75)) * smoothstep(-0.05, 0.22, u) * clampf(1.0 - (foot.from.y - land.y) * 2.5, 0.0, 1.0)   # already high, it only comes down
		if i > 1:
			var thrown := pow(sin(PI * smoothstep(0.30, 1.0, u)), 1.5)
			foot.at += way * fling.x * thrown + Vector3.UP * fling.y * thrown
		foot.roll = lerpf(leaves + toss * sin(PI * minf(1.0, u * 1.6)), lands, smoothstep(0.25, 0.85, u))
	duty = hinds


## Standing or turning on the spot: one foot at a time, and only when it has got too far from where it belongs.
func _shuffle(here: Transform3D, homes: Array, flat: float) -> void:
	var busy := false
	for i: int in mini(active, feet.size()):
		busy = busy or not feet[i].down
	for i: int in mini(active, feet.size()):
		var foot := feet[i]
		var home := _floor(here * (homes[i] as Vector3), flat)
		if foot.down:
			foot.roll = lerpf(foot.roll, 0.0, 0.3)
			if not busy and foot.at.distance_to(home) > 0.10:
				foot.down = false
				foot.from = foot.at
				foot.aside = 0.0
				foot.step = 0.0
				busy = true
			continue
		foot.step = minf(1.0, foot.step + (1.0 / 7.0 if foot.quick else 1.0 / 13.0))
		var k := smoothstep(0.0, 1.0, foot.step)
		foot.at = foot.from.lerp(home, k) + Vector3.UP * 0.09 * sin(PI * k)
		foot.roll = lerpf(foot.roll, 22.0 * sin(PI * foot.step), 0.5)
		foot.air = foot.step
		if foot.step >= 1.0:
			foot.quick = false
			foot.down = true
			foot.air = 0.0
			landed = maxf(landed, 0.35)
