class_name ImpactStage
extends Node3D
## The part of an impact that is in the world: the wake of the iron, the wound, what flies out of it, the light it throws and
## what happens to the ground. How much of each comes from an ImpactProfile. The picture itself is HitImpact's.

const HUNTER: Array[Color] = [Color(0.95, 0.44, 0.34), Color(0.66, 0.05, 0.06), Color(0.16, 0.11, 0.12)]
const WOLF: Array[Color] = [Color(0.46, 0.075, 0.06, 0.45), Color(0.40, 0.025, 0.04, 0.40), Color(0.08, 0.015, 0.03, 0.35)]   # alpha: how whole the band is to begin with
const OPEN: Array[Color] = [Color(1.0, 0.92, 0.80), Color(0.72, 0.07, 0.06), Color(0.14, 0.01, 0.02)]
const SPARKS: Array[Color] = [Color(1.0, 0.93, 0.78), Color(1.0, 0.76, 0.42)]
const BLOOD: Array[Color] = [Color(0.22, 0.008, 0.010), Color(0.13, 0.006, 0.009), Color(0.30, 0.014, 0.014)]
const BONE: Array[Color] = [Color(0.36, 0.32, 0.27), Color(0.24, 0.21, 0.19)]
const PLATE: Array[Color] = [Color(0.20, 0.19, 0.20), Color(0.11, 0.105, 0.115)]
const WOOD: Array[Color] = [Color(0.23, 0.15, 0.10), Color(0.13, 0.085, 0.06)]
const BOARD: Array[Color] = [Color(0.42, 0.30, 0.19), Color(0.30, 0.20, 0.13), Color(0.12, 0.08, 0.06)]
const SCRATCH: Array[Color] = [Color(0.40, 0.38, 0.37), Color(0.27, 0.255, 0.26), Color(0.10, 0.095, 0.105)]
const EARTH: Array[Color] = [Color(0.27, 0.245, 0.23), Color(0.20, 0.18, 0.175)]
const STONE: Array[Color] = [Color(0.19, 0.175, 0.185), Color(0.12, 0.112, 0.125)]
const CRACK: Array[Color] = [Color(0.42, 0.10, 0.05), Color(0.05, 0.02, 0.025), Color(0.018, 0.014, 0.018)]

const NIGHT: float = 0.22       # of its daylight colour a band keeps at night: a red line in the dark, not a lamp

var land: ValeTerrain
var ribbons: ImpactRibbons = ImpactRibbons.new()
var spray: ImpactSpray
var _lamp: OmniLight3D = OmniLight3D.new()
var _lamp_t: float = 1.0
var _lamp_life: float = 1.0
var _lamp_much: float = 0.0
var _wakes: Array = [[], [], []]                # the strands now being drawn: of the iron, of the right hand, of the left
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(p_land: ValeTerrain) -> void:
	land = p_land
	_dice.seed = 7
	spray = ImpactSpray.new(land)
	add_child(ribbons)
	add_child(spray)
	_lamp.light_color = Color(1.0, 0.70, 0.45)
	_lamp.omni_attenuation = 1.6
	_lamp.shadow_enabled = false
	_lamp.light_specular = 0.1
	_lamp.light_volumetric_fog_energy = 0.4
	_lamp.visible = false
	add_child(_lamp)


## 0 by day, 1 by night.
func at_night(k: float) -> void:
	(ribbons.material_override as ShaderMaterial).set_shader_parameter("dim", lerpf(1.0, NIGHT, k))


## One more place the iron has been: its far end, half its breadth, and where it is held. `fresh`: a new stroke begins here.
## `whose`: 0 the iron, 1 and 2 the claws of a hand, which are finer.
func trail(p: ImpactProfile, tip: Vector3, half: Vector3, held: Vector3, wild: bool, fresh: bool, whose: int = 0) -> void:
	var wake: Array = _wakes[whose]
	var strands: Array = [0.0]
	if wild:
		strands = [-1.05, 0.05, 1.15]
	if fresh or wake.size() != strands.size():
		wake.clear()
		for i: int in strands.size():
			var tones: Array[Color] = WOLF if wild else HUNTER
			var one := ribbons.add(tones, p.n("wake.life") * (1.0 if i == 1 or not wild else 0.72))
			one.pointed = false
			wake.append(one)
	var across := (held - tip).normalized() * p.n("wake.wide") * (1.0 if whose == 0 else 0.45)
	for i: int in strands.size():
		ribbons.lay(wake[i], tip + half * float(strands[i]) + across, across * ((1.0 if i == 1 else 0.6) if wild else 1.0))


## Iron or claws have gone into someone at `at`, moving at `vel` metres a second; `out` is the way out of him, towards the
## one who struck. `share`: how much of it is for this one, when a blow goes through several. `id`: who, -2 if he is gone,
## and `foot` where he stands. With impacts turned off two fifths of what flies stay: a blow that shows nothing is a riddle.
func wound(p: ImpactProfile, at: Vector3, vel: Vector3, out: Vector3, wild: bool, id: int, share: float, first: bool = true, foot: Vector3 = Vector3.ZERO) -> void:
	var way := vel.normalized() if vel.length() > 0.1 else -out
	out = out.normalized()
	var heat := 0.35 + 0.65 * Comfort.flashes
	var few := share * (0.4 + 0.6 * Comfort.impact)
	var hot: Array[Color] = []
	for c: Color in SPARKS:
		hot.append(c * heat)
	# most goes on with the iron; a little comes back at him
	var on := (way + out * 0.30 + Vector3.UP * 0.12).normalized()
	spray.throw(ImpactSpray.SPARK, roundi(p.n("sparks.many") * few), at, on, p.n("sparks.cone"), p.n("sparks.speed"), p.n("sparks.size"), p.n("sparks.life"), hot)
	spray.throw(ImpactSpray.DROP, roundi(p.n("drops.many") * few), at, (way + out * 0.15 + Vector3.UP * 0.28).normalized(), p.n("drops.cone"), p.n("drops.speed"), p.n("drops.size"), 1.6, BLOOD, 0.08)
	spray.throw(ImpactSpray.CHIP, roundi(p.n("chips.many") * few), at, (way + Vector3.UP * 0.5).normalized(), p.n("drops.cone") * 1.3, p.n("drops.speed") * 0.8, 0.035, 0.9, PLATE if p.on == "iron" else BONE, 0.10)
	if first:
		spray.throw(ImpactSpray.DUST, roundi(p.n("dust.many") * few), at, way, 0.9, p.n("dust.speed"), p.n("dust.size"), p.n("dust.life"), EARTH, 0.15)
		_light(p, at + out * 0.35)
	if id != -2:      # nobody left to wear it
		_cut(p, at, way, out, wild, id, foot)


## The mark itself lies on him, the way the iron went, and goes where he goes.
func _cut(p: ImpactProfile, at: Vector3, way: Vector3, out: Vector3, wild: bool, id: int, foot: Vector3) -> void:
	if out.length() < 0.5:   # he stands in him: there is no side it came from
		out = -way.normalized() if way.length() > 0.01 else Vector3.BACK
	var along := way.slide(out)
	if along.length() < 0.35:      # straight in: a short tear, more or less upright
		along = (Vector3.UP + out.cross(Vector3.UP) * 0.35).slide(out)
	along = along.normalized()
	var beside := out.cross(along).normalized()
	var many := p.whole("wound.marks")
	var lines: Array = []
	for i: int in many:
		var k := i - (many - 1) * 0.5
		lines.append([along, beside * k * 0.115 + along * k * 0.07, p.n("wound.long") * (1.0 if k == 0.0 else 0.72 + 0.16 * _dice.randf()), p.n("wound.wide") * (1.0 if k == 0.0 else 0.7)])
	if p.n("wound.cross") > 0.5:
		lines.append([(along * 0.45 + beside).normalized(), Vector3.ZERO, p.n("wound.long") * 0.6, p.n("wound.wide") * 0.7])
	for l: Array in lines:
		var dir: Vector3 = l[0]
		var wide := out.cross(dir).normalized() * float(l[3])
		var tones: Array[Color] = []
		for c: Color in OPEN:
			tones.append(c * (0.55 + 0.45 * Comfort.flashes))
		var one := ribbons.add(tones, p.n("wound.life"))
		one.bound = id
		one.stood = foot
		var bow := 0.10 if wild else 0.03
		for i: int in 5:
			var s := i / 4.0 * 2.0 - 1.0
			# round his body: the ends lie further back than the middle
			ribbons.lay(one, at + (l[1] as Vector3) + dir * s * float(l[2]) * 0.5 + out * (0.07 - 0.16 * s * s * float(l[2])) + beside * bow * (1.0 - s * s), wide, i * 0.008)


func _light(p: ImpactProfile, at: Vector3) -> void:
	var much := p.n("light.energy") * Comfort.flashes
	if much <= 0.0 or much < _lamp_much * pow(1.0 - minf(1.0, _lamp_t / _lamp_life), 2.0):
		return
	_lamp.position = at
	_lamp.omni_range = p.n("light.range")
	_lamp_much = much
	_lamp_life = p.n("light.life")
	_lamp_t = 0.0


## Something heavy has gone into the ground `ahead` metres before `from`, moving on towards `dir` (nothing: straight down). If
## a wall stands before that, it is at the foot of the wall.
func ground(p: ImpactProfile, from: Vector3, dir: Vector3, ahead: float = 0.0, far: float = 1.6) -> void:
	var free := land.stopped_at(from, from + dir * ahead)
	var at := land.on_top(from + dir * (ahead if free >= 1.0 else maxf(0.0, ahead * free - 0.35)))
	var few := 0.4 + 0.6 * Comfort.impact
	var on := (dir * 0.8 + Vector3.UP).normalized()
	if at.y > land.height(at.x, at.z) + 0.08:      # laid stone and no earth: it rings, and more of it breaks than rises
		glance(at, Vector3.UP, false, "stone", dir, 1.3)
	var chips := roundi((p.n("chips.many") + 3) * few)
	spray.throw(ImpactSpray.CHIP, chips, at + Vector3.UP * 0.05, on, 0.75, 5.5, 0.055, 1.2, STONE, 0.25)
	var puffs := roundi((p.n("dust.many") + 2) * few)
	for i: int in puffs:      # it rolls out low, further on ahead than behind
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + _dice.randf()) / puffs)
		var much := 1.0 + 0.6 * out.dot(dir)
		spray.throw(ImpactSpray.DUST, 1, at + Vector3.UP * 0.12 + out * 0.2, out + Vector3.UP * 0.22, 0.2, p.n("dust.speed") * much * 1.4, p.n("dust.size"), p.n("dust.life"), EARTH, 0.1)
	var cracks := 3 + p.whole("chips.many") / 4
	for i: int in cracks:
		var turn := (i - (cracks - 1) * 0.5) * (0.55 if dir != Vector3.ZERO else TAU / cracks)
		_crack(at, (dir if dir != Vector3.ZERO else Vector3.FORWARD).rotated(Vector3.UP, turn + _dice.randf_range(-0.15, 0.15)), far * _dice.randf_range(0.55, 1.0) * (1.0 - 0.10 * absf(i - (cracks - 1) * 0.5)))


func _crack(at: Vector3, dir: Vector3, far: float) -> void:
	far *= land.stopped_at(at, at + dir * far)
	if far < 0.3:
		return
	var one := ribbons.add(CRACK, 1.9)
	one.pointed = false
	var side := dir.cross(Vector3.UP)
	var steps := maxi(3, ceili(far / 0.28))
	var spots: Array[Vector3] = [at]
	for i: int in range(1, steps + 1):
		var p := land.on_top(at + dir * far * i / steps + side * _dice.randf_range(-0.10, 0.10))
		if absf(p.y - spots[-1].y) > 0.35:      # an edge: it ends there
			break
		spots.append(p)
	steps = spots.size() - 1
	if steps < 2:
		return
	for i: int in range(steps, -1, -1):      # laid from its thin end, and born from the other
		var k := float(i) / steps
		var p := spots[i]
		ribbons.lay(one, p + Vector3.UP * 0.02, side * 0.045 * (1.0 - 0.7 * k), k * far * 0.05)


## His pole has taken a blow at `at`. `off`: the way the other's iron leaves it. `blow`: the way that blow was going, level;
## it is what his `feet` are pushed along the ground by.
func clash(p: ImpactProfile, at: Vector3, off: Vector3, blow: Vector3, feet: Vector3) -> void:
	var few := 0.4 + 0.6 * Comfort.impact
	var hot: Array[Color] = []
	for c: Color in SPARKS:
		hot.append(c * (0.35 + 0.65 * Comfort.flashes))
	spray.throw(ImpactSpray.SPARK, roundi(p.n("sparks.many") * few), at, off, p.n("sparks.cone"), p.n("sparks.speed"), p.n("sparks.size"), p.n("sparks.life"), hot)
	spray.throw(ImpactSpray.CHIP, roundi(p.n("chips.many") * few), at, (off + Vector3.UP * 0.4).normalized(), 0.8, 3.2, 0.030, 0.8, WOOD)
	var side := blow.cross(Vector3.UP) * 0.22
	for i: int in roundi(p.n("dust.many") * few):      # low, from under both feet
		spray.throw(ImpactSpray.DUST, 1, land.on_top(feet) + Vector3.UP * 0.10 + side * (1.0 if i % 2 == 0 else -1.0), (blow + Vector3.UP * 0.2).normalized(), 0.5, p.n("dust.speed"), p.n("dust.size") * 0.7, p.n("dust.life"), EARTH, 0.08)
	_light(p, at)


## Iron on something it does not go into. `back`: the way out of it. `of`: what it is (Matter): stone gives sparks, chips and dust; wood
## hardly a spark, but long splinters and a pale gouge; metal only sparks, many and fast, along the way the iron went. `vel`: that way.
func glance(at: Vector3, back: Vector3, dusty: bool = true, of: String = "stone", vel: Vector3 = Vector3.ZERO, much: float = 1.0) -> void:
	var hot: Array[Color] = []
	for c: Color in SPARKS:
		hot.append(c * (0.35 + 0.65 * Comfort.flashes))
	var few := much * (0.4 + 0.6 * Comfort.impact)
	var along := vel.slide(back).limit_length(1.0)      # it slides on along the face of it
	var off := (back + along * 0.8 + Vector3.UP * 0.4).normalized()
	at += back * 0.05
	match of:
		"wood":
			spray.throw(ImpactSpray.SPARK, roundi(2 * few), at, off, 0.6, 4.0, 0.011, 0.18, hot)
			spray.throw(ImpactSpray.CHIP, roundi(9 * few), at, (back * 0.8 + along + Vector3.UP * 0.5).normalized(), 0.65, 4.4, 0.052, 1.2, BOARD, 0.06)
			spray.throw(ImpactSpray.DUST, 1, at, back, 0.6, 0.6, 0.16, 0.45, WOOD)
			_mark(at, back, along, BOARD, 0.30, 0.020, 1.6)
		"metal":
			spray.throw(ImpactSpray.SPARK, roundi(20 * few), at, (off + along * 0.6).normalized(), 0.55, 10.5, 0.013, 0.40, hot)
			_mark(at, back, along, [SPARKS[0] * 0.6, SPARKS[1] * 0.4, CRACK[1]] as Array[Color], 0.18, 0.008, 0.35)
		_:
			spray.throw(ImpactSpray.SPARK, roundi(14 * few), at, off, 0.75, 7.5, 0.014, 0.32, hot)
			if not dusty:
				return
			spray.throw(ImpactSpray.CHIP, roundi(5 * few), at, (back + along * 0.5 + Vector3.UP * 0.6).normalized(), 0.8, 3.2, 0.035, 0.8, STONE)
			spray.throw(ImpactSpray.DUST, roundi(3 * few), at + back * 0.05, back, 0.6, 0.9, 0.22, 0.5, EARTH)
			_mark(at, back, along, SCRATCH, 0.34, 0.012, 1.6)


## What the iron leaves on the face of a thing that stays where it is.
func _mark(at: Vector3, face: Vector3, along: Vector3, tones: Array[Color], long: float, wide: float, life: float) -> void:
	along = along.normalized() if along.length() > 0.2 else (Vector3.UP + face.cross(Vector3.UP) * 0.5).slide(face).normalized()
	var one := ribbons.add(tones, life)
	var beside := face.cross(along).normalized() * wide
	for i: int in 5:
		ribbons.lay(one, at + along * (i / 4.0 - 0.5) * long, beside, i * 0.006)


## A blow stopped by what he holds before him: `at` on its boards, which face `face`; `foot` where he stands, `id` who. The iron slides
## off along the wood and tears splinters out, its mark stays pale on the boards, and he is pushed back over the ground. No blood.
func board(p: ImpactProfile, at: Vector3, vel: Vector3, face: Vector3, foot: Vector3, id: int, share: float) -> void:
	var few := share * (0.4 + 0.6 * Comfort.impact)
	var along := vel.slide(face)
	along = along.normalized() if along.length() > 1.0 else (Vector3.UP + face.cross(Vector3.UP) * 0.5).normalized()
	var hot: Array[Color] = []
	for c: Color in SPARKS:
		hot.append(c * (0.35 + 0.65 * Comfort.flashes))
	spray.throw(ImpactSpray.SPARK, roundi((p.n("sparks.many") + 4.0) * few), at + face * 0.05, along + face * 0.55, 0.55, p.n("sparks.speed"), p.n("sparks.size"), p.n("sparks.life"), hot)
	spray.throw(ImpactSpray.CHIP, roundi((p.n("chips.many") + 7.0) * few), at + face * 0.06, face * 0.7 + along * 0.7 + Vector3.UP * 0.7, 0.8, 4.6, 0.050, 1.1, BOARD, 0.10)
	for i: int in roundi(p.n("dust.many") * few):      # his heels
		spray.throw(ImpactSpray.DUST, 1, land.on_top(foot) + Vector3.UP * 0.10, -face + Vector3.UP * 0.2, 0.7, p.n("dust.speed"), p.n("dust.size") * 0.7, p.n("dust.life"), EARTH, 0.2)
	var one := ribbons.add(BOARD, 0.75)
	one.bound = id
	one.stood = foot
	var wide := face.cross(along).normalized() * (0.012 + p.n("wound.wide") * 0.25)
	for i: int in 5:
		ribbons.lay(one, at + face * 0.05 + along * (i / 4.0 - 0.5) * minf(0.62, 0.20 + p.n("wound.long") * 0.45), wide, i * 0.006)
	_light(p, at + face * 0.3)


## It leaves her hand: what glowed on it is torn off behind, with the ash of her candles.
func let_go(at: Vector3, dir: Vector3) -> void:
	spray.throw(ImpactSpray.SPARK, roundi(9 * (0.4 + 0.6 * Comfort.impact)), at, dir + Vector3.UP * 0.25, 0.55, 5.0, 0.013, 0.30, _glows())
	spray.throw(ImpactSpray.DUST, 2, at - dir * 0.15, dir, 0.7, 0.7, 0.20, 0.5, EARTH)


## A nail ends in stone or earth on its way along `dir`. Says where it stands: with its point in, wherever the last tick left it.
func nail_in(at: Vector3, dir: Vector3) -> Vector3:
	var free := land.stopped_at(at, at + dir * 1.2, 0.0)
	var to := at + dir * 1.2 * free
	var out := -dir
	var floor_y := land.on_top(at).y
	if to.y < floor_y + 0.05 and dir.y < -0.001:      # the ground comes first
		to = at + dir * maxf(0.0, (at.y - floor_y) / -dir.y)
		out = (Vector3.UP + dir.slide(Vector3.UP) * 0.5).normalized()
	spray.throw(ImpactSpray.SPARK, roundi(12 * (0.4 + 0.6 * Comfort.impact)), to + out * 0.05, out + Vector3.UP * 0.35, 0.9, 6.0, 0.014, 0.34, _glows())
	spray.throw(ImpactSpray.CHIP, 5, to + out * 0.05, out + Vector3.UP * 0.6, 0.7, 3.4, 0.036, 0.9, STONE)
	spray.throw(ImpactSpray.DUST, 3, to + out * 0.10, out, 0.7, 0.9, 0.24, 0.6, EARTH)
	return to - dir * 0.40


static func _glows() -> Array[Color]:
	var out: Array[Color] = []
	for c: Color in [Color(1.0, 0.62, 0.26), Color(0.95, 0.34, 0.12)]:
		out.append(c * (0.35 + 0.65 * Comfort.flashes))
	return out


## `where`: id -> where each of them is drawn now; a wound goes with whoever wears it.
func draw(delta: float, where: Dictionary) -> void:
	for b: ImpactRibbons.Band in ribbons.bands:
		if b.bound >= 0 and where.has(b.bound):
			b.carried = where[b.bound] - b.stood
	ribbons.draw(delta)
	spray.draw(delta)
	_lamp_t += delta
	var k := minf(1.0, _lamp_t / _lamp_life)
	_lamp.visible = k < 1.0
	_lamp.light_energy = _lamp_much * pow(1.0 - k, 2.0) * minf(1.0, _lamp_t / 0.04)      # at night a light that is there all at once is a flash
