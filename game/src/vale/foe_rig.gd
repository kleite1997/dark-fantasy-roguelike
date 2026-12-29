class_name FoeRig
extends RefCounted
## The parts of the lid's bearer and of the mourner that move by themselves: the lid with its own weight, her head, arms, sleeves,
## candles. Everything here is only drawn: it reads the rules and never changes them. Body space: feet at 0, facing +Z.

const LIGHTS: int = 3               # mourners whose candles light the ground, the nearest first
const UPPER: float = 0.44           # her arms
const FORE: float = 0.46
const NECK: Vector3 = Vector3(0, 1.90, 0.16)
const HALF: Array[Vector2] = [Vector2(0.40, 0.70), Vector2(0.36, 0.66), Vector2(0.24, 0.56)]      # of the lid, as it wears: across and up, its corners cut off
const LIES: float = 5.0             # seconds a dropped lid lies there

## What moves with a weight of its own: it is drawn towards where it should be and goes past it.
class Spring:
	var at: Vector3
	var vel: Vector3

	func _init(p_at: Vector3) -> void:
		at = p_at

	func to(want: Vector3, k: float, damp: float, delta: float) -> Vector3:
		var left := minf(delta, 0.05)
		while left > 0.0:   # small steps, or a slow computer would shake it to pieces
			var d := minf(left, 0.008)
			vel += ((want - at) * k - vel * damp) * d
			at += vel * d
			left -= d
		return at

class Body:
	var foot := Spring.new(Vector3(-0.08, 0.1, 0.62))   # of the lid
	var tilt := Spring.new(Vector3(-0.14, 0.06, 0.05))  # its turns about x, y, z
	var lean := Spring.new(Vector3.ZERO)                # his own: forward, -, to the side
	var head := Spring.new(Vector3.ZERO)
	var hands: Array[Spring] = [Spring.new(Vector3(-0.07, 1.28, 0.36)), Spring.new(Vector3(0.07, 1.28, 0.36))]
	var hung: Array[Spring] = [Spring.new(Vector3.DOWN), Spring.new(Vector3.DOWN)]
	var was: Array[Vector3] = [Vector3.INF, Vector3.INF]
	var lit: float = 1.0
	var seen: int = 0

var view: ValeView
var bodies: Dictionary = {}         # foe id -> Body
var _boards: Array[MultiMesh] = []  # one for each state of wear
var _fore: MultiMesh
var _head: MultiMesh
var _upper: MultiMesh
var _sleeve: MultiMesh
var _hang: MultiMesh
var _flames: MultiMesh
var _held: MultiMesh
var _lamps: Array[OmniLight3D] = []
var _fallen: Array[Dictionary] = []
var _n: Dictionary = {}             # MultiMesh -> how many were laid in this picture
var _time: float = 0.0


func _init(p_view: ValeView, lid: Material, mourner: Material, nail: Material) -> void:
	view = p_view
	for i: int in 3:
		_boards.append(view._many(ValeFoes.board(i), lid, 16, true, true))
	_fore = view._many(ValeFoes.forearm(), lid, 12, true, true)
	_head = view._many(ValeFoes.crown(), mourner, 12, true, true)
	_upper = view._many(ValeFoes.upper_arm(), mourner, 24, true, true)
	_sleeve = view._many(ValeFoes.sleeve_arm(), mourner, 24, true, true)
	_hang = view._many(ValeFoes.sleeve_cloth(), mourner, 24, true, true)
	_held = view._many(ValeFoes.nail(false), nail, 12, true)
	var flame := LowPoly.new()
	flame.cone(Vector3.ZERO, 0.016, 0.030, 0.035, 4).cone(Vector3(0, 0.035, 0), 0.030, 0.0, 0.10, 4)
	_flames = view._many(flame.mesh(), view._flat_colour(), 12 * ValeFoes.CANDLES)
	for i: int in LIGHTS:
		var lamp := OmniLight3D.new()
		lamp.light_color = Color(1.0, 0.56, 0.24)
		lamp.omni_range = 4.2
		lamp.omni_attenuation = 1.4
		lamp.light_volumetric_fog_energy = 0.4
		lamp.light_specular = 0.2
		lamp.visible = false
		view.add_child(lamp)
		_lamps.append(lamp)


func body(f: ValeSim.Dead) -> Body:
	if not bodies.has(f.id):
		bodies[f.id] = Body.new()
	return bodies[f.id]


## How he stands, for whoever draws his body. x: forward, z: to the side.
func stance(f: ValeSim.Dead) -> Basis:
	var b: Body = body(f)
	return Basis.from_euler(Vector3(b.lean.at.x, 0, b.lean.at.z))


## How far his other arm goes up before a blow: it has no part in one that he strikes with the lid.
static func arm_lifts(f: ValeSim.Dead) -> float:
	return 0.15 if f.kind == "lid" and f.blow.get("name", "") == "shove" else 1.0


# --- what happened ------------------------------------------------------------------------------------------

func tell(events: Array[Dictionary]) -> void:
	for e: Dictionary in events:
		var b: Body = bodies.get(e.get("id", -1))
		match e["e"]:
			"shielded":
				if b != null:   # it comes back at him, twists, and he takes a part of it in his knees
					b.foot.vel += Vector3(view._rng.randf_range(-0.8, 0.8), 0.5, -2.6)
					b.tilt.vel += Vector3(-3.4, view._rng.randf_range(-3.0, 3.0), view._rng.randf_range(-2.0, 2.0))
					b.lean.vel += Vector3(-1.5, 0, view._rng.randf_range(-0.6, 0.6))
			"knocked":
				if b != null:
					b.tilt.vel += Vector3(-2.0, -9.0, 7.0)
					b.lean.vel += Vector3(-2.2, 0, 2.0)
			"set_down":
				view._dust(e["pos"], 5, Color(0.42, 0.38, 0.34), 1.5)
			"split":
				for i: int in 12:
					view._bit(e["pos"], (e["dir"] as Vector3) * view._rng.randf_range(0.5, 3.5) + Vector3(view._rng.randf_range(-2, 2), view._rng.randf_range(1.5, 5.0), view._rng.randf_range(-2, 2)), view._rng.randf_range(0.03, 0.10), [ValeFoes.WOOD, ValeFoes.RUST, ValeFoes.SOOT][i % 3])
			"gutter":
				if b != null:
					b.head.vel += Vector3(-5.0, 0, 2.5)
				for i: int in 6:
					view._dust(e["pos"], 1, Color(0.45, 0.44, 0.46), 0.8)
			"slain":
				if e["kind"] == "lid" and b != null:
					_drop(e, b)


## He is gone. What he carried falls the way it leant, and it is heard.
func _drop(e: Dictionary, b: Body) -> void:
	var f := view._drawn_at.get(e["id"], Transform3D(Basis(), e["pos"])) as Transform3D
	_fallen.append({"from": f, "foot": b.foot.at, "tilt": b.tilt.at, "wear": b.seen, "t": 0.0, "down": false})
	if _fallen.size() > 6:
		_fallen.pop_front()


# --- every picture ------------------------------------------------------------------------------------------

func draw(delta: float) -> void:
	_time += delta
	_n.clear()
	var here := {}
	var lamps: Array = []
	for o: HordeSim.Foe in view.sim.foes:
		if o.kind not in ["lid", "mourner"] or not view._drawn_at.has(o.id):
			continue
		var f := o as ValeSim.Dead
		here[f.id] = true
		var b := body(f)
		var on: Transform3D = view._drawn_at[f.id]
		on.origin += on.basis.y * (absf(cos(f.walk)) * 0.06 - f.rise / 30.0 * 2.2)
		var flash := Color(PI / 2.0, f.flash / 6.0 * 0.05 * Comfort.flashes, 0, _wind(f) if f.windup > 0 else 0.0)
		if f.kind == "lid":
			_lid(f, b, on, flash, delta)
		else:
			_mourner(f, b, on, flash, delta)
			lamps.append([on * (NECK + Vector3(0, 0.55, 0.25)), b.lit])
	for id: int in bodies.keys():
		if not here.has(id):
			bodies.erase(id)
	_lay_fallen(delta)
	lamps.sort_custom(func(a: Array, c: Array) -> bool: return (a[0] as Vector3).distance_squared_to(view.sim.pos) < (c[0] as Vector3).distance_squared_to(view.sim.pos))
	for i: int in LIGHTS:
		_lamps[i].visible = i < lamps.size() and lamps[i][1] > 0.02
		if _lamps[i].visible:
			_lamps[i].position = lamps[i][0]
			_lamps[i].light_energy = 0.55 * float(lamps[i][1]) * (0.86 + 0.14 * sin(_time * 9.0 + i * 2.0) * sin(_time * 5.3))
	for mm: MultiMesh in _boards + [_fore, _head, _upper, _sleeve, _hang, _held, _flames]:
		mm.visible_instance_count = _n.get(mm, 0)


func _wind(f: ValeSim.Dead) -> float:
	return clampf(1.0 - f.windup / float(maxi(1, f.windup_len)), 0.0, 1.0)


func _put(mm: MultiMesh, at: Transform3D, custom: Color, tone: Color = Color.WHITE) -> void:
	var i: int = _n.get(mm, 0)
	if i >= mm.instance_count:
		return
	_n[mm] = i + 1
	mm.set_instance_transform(i, at)
	mm.set_instance_color(i, tone)
	if mm.use_custom_data:
		mm.set_instance_custom_data(i, custom)


## A part made along +Y, from here to there. `front`: which way its +Z looks.
static func along(a: Vector3, b: Vector3, front: Vector3 = Vector3.BACK) -> Transform3D:
	var up := (b - a).normalized()
	var side := up.cross(front)
	side = side.normalized() if side.length() > 0.01 else up.cross(Vector3.RIGHT).normalized()
	return Transform3D(Basis(side, up, side.cross(up)), a)


# --- the lid ------------------------------------------------------------------------------------------------

## How it is held: [where its foot is, its turns, how he leans]. The openings are told by it: whenever he is not covered, it is
## not before him.
func _holds(f: ValeSim.Dead) -> Array:
	var lost := 1.0 - clampf(f.poise / f.max_poise, 0.0, 1.0)
	var step := sin(f.walk)
	var foot := Vector3(-0.08, 0.10 + 0.07 * absf(step) - 0.10 * lost, 0.62)
	var tilt := Vector3(-0.14 + 0.34 * lost, 0.06 + 0.05 * step, 0.05 + 0.05 * step + 0.10 * lost)
	var lean := Vector3(0.10 + 0.10 * lost, 0, 0.055 * step + 0.05 * lost * sin(_time * 3.1 + f.id))
	if f.brace > 0:
		return [Vector3(-0.03, 0.0, 0.70), Vector3(-0.24, 0.0, 0.0), Vector3(0.24, 0, 0)]
	if f.gap > 0:
		return [Vector3(-0.52, 0.04, 0.42), Vector3(0.10, -1.05, 0.42), Vector3(-0.10, 0, 0.14)]
	match f.state:
		"windup":
			var k := _wind(f)
			if f.blow["name"] == "shove":   # all of him behind it: back, lower, and then out
				return [foot + Vector3(0.05, 0.02, -0.16 * k), Vector3(-0.30 * k, 0.0, 0.0), Vector3(-0.12 * k, 0, 0)]
			return [foot + Vector3(-0.10 * k, -0.04, 0.02), Vector3(0.10 * k, -0.30 * k, 0.12 * k), Vector3(-0.10 * k, 0, 0.06 * k)]
		"strike":
			if f.blow["name"] == "shove":
				return [Vector3(0.0, 0.10, 1.02), Vector3(0.30, 0.0, 0.0), Vector3(0.36, 0, 0)]
			return [Vector3(-0.42, 0.02, 0.46), Vector3(0.10, -0.80, 0.30), Vector3(0.34, 0, -0.10)]
		"recover":   # it has gone down beside him and he has to get it up again
			var k := smoothstep(0.55, 1.0, f.state_t / float(maxi(1, int(f.blow["recover"]))))
			return [Vector3(-0.48, 0.0, 0.44).lerp(foot, k), Vector3(0.22, -0.85, 0.34).lerp(tilt, k), Vector3(0.24, 0, 0.08).lerp(lean, k)]
		"parried":
			return [Vector3(-0.55, 0.05, 0.35), Vector3(-0.1, -1.1, 0.55), Vector3(-0.22, 0, 0.16)]
		"broken":
			return [Vector3(-0.50, 0.0, 0.50), Vector3(0.45, -0.55, 0.75), Vector3(0.12, 0, 0.12)]
	return [foot, tilt, lean]


func _lid(f: ValeSim.Dead, b: Body, on: Transform3D, custom: Color, delta: float) -> void:
	var want := _holds(f)
	var quick := 150.0 if f.state == "strike" or f.gap > 18 else 55.0   # it weighs more than he does: it starts late and stops late
	b.foot.to(want[0], quick, 10.0 if quick < 100.0 else 17.0, delta)
	b.tilt.to(want[1], quick, 8.5 if quick < 100.0 else 16.0, delta)
	b.lean.to(want[2], 70.0, 12.0, delta)
	b.foot.at.y = maxf(b.foot.at.y, -0.02)
	b.seen = f.wear
	custom.a = 0.0
	var held := Transform3D(Basis.from_euler(b.tilt.at), b.foot.at)
	_put(_boards[f.wear], on * held, custom)
	var elbow := Vector3(-0.46, 1.06, 0.26)
	var grip := held * Vector3(0.02, 0.86, -0.07)
	grip = elbow + (grip - elbow).limit_length(0.62)
	var arm := along(elbow, grip)
	_put(_fore, on * Transform3D(arm.basis.scaled_local(Vector3(1, elbow.distance_to(grip) / 0.40, 1)), arm.origin), custom)


## Where the lid of that one is drawn: the middle of its face, +Z out of it, and half of what is left of it across and up. Empty if none is.
func board_of(id: int) -> Array:
	var b: Body = bodies.get(id)
	if b == null or not view._drawn_at.has(id):
		return []
	var at: Transform3D = (view._drawn_at[id] as Transform3D) * Transform3D(Basis.from_euler(b.tilt.at), b.foot.at)
	return [Transform3D(at.basis.orthonormalized(), at * Vector3(0, 0.70, 0.07)), HALF[b.seen]]


func _lay_fallen(delta: float) -> void:
	for d: Dictionary in _fallen:
		d["t"] += delta
		var t: float = d["t"]
		var on: Transform3D = d["from"]
		var tilt: Vector3 = d["tilt"]
		var foot: Vector3 = d["foot"]
		var k := minf(1.0, t * t / 0.36)   # it falls as a door does: slowly, and then all at once
		var bounce := 0.09 * exp(-(t - 0.6) * 9.0) * absf(sin((t - 0.6) * 16.0)) if t > 0.6 else 0.0
		var flat := Basis(Vector3.UP, atan2(on.basis.z.x, on.basis.z.z) + tilt.y * 0.6)
		var at := on * foot
		at.y = view.sim.terrain.floor_at(at, at.y + 0.3, 0.7) + 0.06
		var sink := smoothstep(LIES - 0.8, LIES, t) * 0.4
		if t > 0.6 and not d["down"]:
			d["down"] = true
			view._dust(at + flat.z * 0.7, 12, Color(0.42, 0.38, 0.34), 2.4)
			view.shake = maxf(view.shake, 0.18)
		_put(_boards[d["wear"]], Transform3D(flat * Basis.from_euler(Vector3(lerpf(tilt.x, PI * 0.5 - 0.03, k) - bounce, 0, lerpf(tilt.z, 0.06, k))), at + Vector3.DOWN * sink), Color(PI / 2.0, 0, 0, 0))
	_fallen = _fallen.filter(func(d: Dictionary) -> bool: return d["t"] < LIES)


# --- the candles --------------------------------------------------------------------------------------------

## Where her hands want to be: [left, right, head (its turns), how fast, how hot the nail is (below 0: none)].
func _prays(f: ValeSim.Dead) -> Array:
	var t := _time + f.id * 1.7
	var breath := 0.015 * sin(t * 1.3)
	var fold: Array = [Vector3(-0.07, 1.27 + breath, 0.37), Vector3(0.07, 1.30 + breath, 0.36), Vector3(0.10, 0.10 * sin(t * 0.37), 0.05 * sin(t * 0.61)), 45.0, -1.0]
	match f.state:
		"windup":
			var k := _wind(f)
			if not f.blow.has("throw"):
				return [Vector3(-0.20, 1.35, 0.35), Vector3(0.62, 1.62, -0.28), Vector3(0.05, -0.35 * k, -0.12), 90.0, -1.0]
			if k < 0.20:    # out of her sleeve
				return [Vector3(-0.10, 1.24, 0.38), Vector3(-0.10, 1.26, 0.40), Vector3(0.28, 0, 0), 70.0, 0.0]
			if k < 0.60:    # into the flames, her head bowed to it
				return [Vector3(-0.16, 1.42, 0.42), Vector3(0.10, 2.20, 0.40 + 0.01 * sin(t * 11.0)), Vector3(0.34, -0.10, -0.10), 60.0, smoothstep(0.24, 0.58, k)]
			if k < 0.90:    # drawn back; the other hand shows whom it is for
				return [Vector3(-0.10, 1.56, 0.86), Vector3(0.50, 1.90, -0.28), Vector3(-0.10, 0.25, 0.0), 75.0, 1.0]
			return [Vector3(-0.28, 1.30, 0.20), Vector3(0.12, 1.62, 0.80), Vector3(0.22, -0.20, 0.0), 420.0, 1.0]
		"strike":
			return [Vector3(-0.30, 1.30, 0.10), Vector3(-0.32, 1.32, 0.70), Vector3(0.15, 0.40, 0.0), 420.0, -1.0]
		"recover":
			if f.state_t < 24:
				return [Vector3(-0.26, 1.20, 0.18), Vector3(0.02, 1.08, 0.62), Vector3(0.30, 0, 0), 60.0, -1.0]
			return fold
		"parried", "broken":
			return [Vector3(-0.42, 1.10, 0.30), Vector3(0.46, 1.04, 0.24), Vector3(0.50, 0.2, 0.2), 50.0, -1.0]
	if f.out > 60:     # her hands over what is left of it
		return [Vector3(-0.20, 2.10, 0.34), Vector3(0.20, 2.12, 0.34), Vector3(0.42, 0.06 * sin(t * 13.0), 0), 110.0, -1.0]
	if f.out > 0:      # one after another
		var a := lerpf(-1.4, 1.4, 1.0 - f.out / 60.0)
		return [Vector3(-0.08, 1.36, 0.40), Vector3(sin(a) * 0.24, 2.30, 0.20 + 0.18 * cos(a)), Vector3(0.22, 0, 0), 60.0, -1.0]
	var near := Vector2(f.pos.x - view.sim.pos.x, f.pos.z - view.sim.pos.z).length()
	if f.cowed > 0 or f.state == "hunt" and near < 5.5:   # as if a hand would stop him
		return [Vector3(-0.22, 1.50, 0.62), Vector3(0.20, 1.44, 0.58), Vector3(-0.22, 0.12, 0.06), 90.0, -1.0]
	var minds := (view.sim as ValeSim).minds
	if minds != null and minds.ways.praying(view.sim as ValeSim, f):
		var rite: Array = minds.ways.kinds[f.kind]["candles"]["rite"]
		var k := ((view.sim.t + f.id * 97) % int(rite[0]) - int(rite[0]) + int(rite[1])) / float(rite[1])
		if k < 0.30:    # to the brow
			return [Vector3(-0.07, 1.27, 0.37), Vector3(0.03, 1.92, 0.46), Vector3(0.20, 0, 0), 40.0, -1.0]
		if k < 0.75:    # and open, to nobody
			return [Vector3(-0.60, 1.74, 0.26), Vector3(0.60, 1.74, 0.26), Vector3(-0.38, 0, 0), 26.0, -1.0]
	return fold


func _mourner(f: ValeSim.Dead, b: Body, on: Transform3D, custom: Color, delta: float) -> void:
	var want := _prays(f)
	var k: float = want[3]
	b.head.to(want[2], 46.0, 8.0, delta)
	var drift := on.basis.inverse() * ((f.pos - f.prev) * 60.0)
	b.lean.to(Vector3(clampf(drift.z * 0.03, -0.08, 0.12) + (0.10 if f.out > 0 else 0.0), 0, clampf(-drift.x * 0.04, -0.12, 0.12)), 30.0, 7.0, delta)
	b.lit = move_toward(b.lit, 0.0 if f.out > 60 else 1.0 - f.out / 60.0, delta * (7.0 if f.out > 60 else 2.0))
	var head := Transform3D(Basis.from_euler(b.head.at), NECK)
	_put(_head, on * head, custom)
	for i: int in 2:
		var side := -1.0 if i == 0 else 1.0
		var root := Vector3(side * 0.21, 1.65, 0.06)
		var hand: Vector3 = b.hands[i].to(want[i], k, 2.0 * sqrt(k) * 0.72, delta)
		var to := hand - root
		var far := clampf(to.length(), 0.12, UPPER + FORE - 0.02)
		hand = root + to.normalized() * far
		var lift := acos(clampf((UPPER * UPPER + far * far - FORE * FORE) / (2.0 * UPPER * far), -1.0, 1.0))
		var pole := (Vector3(side * 0.9, -0.8, -0.35)).slide(to.normalized()).normalized()   # her elbows hang out and down
		var elbow := root + to.normalized() * cos(lift) * UPPER + pole * sin(lift) * UPPER
		_put(_upper, on * along(root, elbow), custom)
		var fore := along(elbow, hand, Vector3.UP)
		_put(_sleeve, on * fore, custom)
		var wrist := on * hand
		var went := Vector3.ZERO if b.was[i] == Vector3.INF or delta <= 0.0 else ((wrist - b.was[i]) / delta).limit_length(7.0)
		b.was[i] = wrist
		var falls: Vector3 = b.hung[i].to(Vector3.DOWN - went * 0.16, 60.0, 7.0, delta)   # the cloth comes after the hand
		falls.y = minf(falls.y, -0.25)
		_put(_hang, along(on * (elbow.lerp(hand, 0.86)), on * (elbow.lerp(hand, 0.86)) + falls.normalized(), on.basis.z), custom)
		if i == 1 and float(want[4]) >= 0.0:
			var aim := (Vector3(0, 0.25, 1) if _wind(f) > 0.6 else Vector3(-0.55, 0.5, 0.35)).normalized()
			var hot := float(want[4])
			_put(_held, on * Transform3D(Basis.looking_at(-aim) * Basis.from_scale(Vector3.ONE * 0.95), hand + aim * 0.07), Color(0, 0, 0, 0), Color(1, 1, 1) * lerpf(0.22, 1.0, hot) * (1.0 if hot < 1.0 else 0.85 + 0.15 * sin(_time * 30.0)))
	for i: int in ValeFoes.CANDLES:
		var lit := clampf(b.lit * ValeFoes.CANDLES - i, 0.0, 1.0)   # they come back one by one
		if lit <= 0.0:
			continue
		var tip := on * head * ValeFoes.candle(i)[1]
		var tongue := sin(_time * (8.0 + i) + i * 2.1) * 0.5 + sin(_time * 13.7 + i * 4.0 + f.id) * 0.5
		var bend := Vector3(sin(_time * 2.3 + i) * 0.10, 1.0, cos(_time * 1.9 + i * 1.3) * 0.10) - (f.pos - f.prev) * 60.0 * 0.13
		var tall := (0.95 + 0.28 * tongue) * lit
		var up := along(Vector3.ZERO, bend.normalized()).basis
		_put(_flames, Transform3D(up * Basis.from_scale(Vector3(0.9 + 0.12 * tongue, tall, 0.9 + 0.12 * tongue)), tip), Color.BLACK, Color(1.0, 0.72, 0.34).lerp(Color(1.0, 0.45, 0.14), 0.5 - 0.5 * tongue))
