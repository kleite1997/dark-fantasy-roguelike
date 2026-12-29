class_name BodyChange
extends RefCounted
## From one body into the other without a cut. Both are posed every tick and every joint is somewhere between where the man
## has it and where the wolf has it; limb by limb the wolf's flesh bursts out of the armour, thick at first, and settles.
## Until the last one goes he is part one and part the other. The same backwards at dawn.

const BY_NIGHT: Dictionary = {"arm_r": 34.0, "arm_l": 58.0, "leg_r": 76.0, "leg_l": 80.0, "trunk": 94.0, "head": 104.0}
const BY_DAY: Dictionary = {"head": 34.0, "trunk": 58.0, "leg_l": 76.0, "leg_r": 80.0, "arm_l": 94.0, "arm_r": 104.0}
const OVER: float = 124.0      # by then he is all one thing again

static var refined: bool = Args.get_value("change") == "refined"   # the approved one, or the one with more of the struggle in it: not decided
var man: KnightRig
var wolf: WolfRig
var weapon: Callable           # (k of the wolf, tick, to the wolf?) -> void: what becomes of what he carried
## In the middle of a blow both bodies carry on with it, and the parts go in their own order: the move, its tick, group -> tick.
var move: String = ""
var move_t: float = 0.0
var by: Dictionary = {}
var fist_was: Dictionary = {}  # rig -> where its right hand was before the two were put together
var _at: float
var _to_wolf: bool


func _init(p_man: KnightRig, p_wolf: WolfRig) -> void:
	man = p_man
	wolf = p_wolf


## Ticks since this part gave way; below 0 it has not yet.
func since(group: String) -> float:
	return _at - float((BY_NIGHT if _to_wolf else BY_DAY)[group] if by.is_empty() else by.get(group, 9999.0))


## How much of the wolf's place a group has taken, 0 to 1.
func _k(group: String, before: float, after: float) -> float:
	var k := smoothstep(-before, after, since(group))
	return k if _to_wolf else 1.0 - k


func is_wolf(group: String) -> bool:
	return (since(group) >= 0.0) == _to_wolf


## The pain of a part about to go: it climbs, holds, and lets go once the part has given way.
func _pang(group: String) -> float:
	if not refined:
		return 0.0
	var t := since(group)
	return smoothstep(-20.0, -3.0, t) * (1.0 - smoothstep(0.0, 11.0, t))


## What is left of the blow of its giving way.
func _after(group: String) -> float:
	if not refined:
		return 0.0
	var t := since(group)
	return exp(-t / 8.0) if t >= 0.0 else 0.0


## He breathes like one who is being held under: long pulls that come faster, and stop short whenever something is about to go.
func _breath() -> float:
	if not refined:
		return 0.0
	var on := smoothstep(2.0, 18.0, _at)
	return sin(_at * 0.20 + 0.0007 * _at * _at) * on * (1.0 - 0.7 * maxf(_pang("trunk"), maxf(_pang("arm_r"), _pang("arm_l"))))


## Thickness: it swells and shudders before it gives, comes out too big, and swings back.
func _fat(group: String) -> float:
	var t := since(group)
	if t < 0.0:
		return 1.0 + 0.22 * smoothstep(-14.0, 0.0, t) + 0.06 * sin(t * 2.1) * smoothstep(-14.0, 0.0, t)
	return 1.0 + (0.38 if _to_wolf else 0.24) * exp(-t / 6.0) * cos(t * 0.42)


func step(at: float, to_wolf: bool, floor_y: float) -> void:
	_at = at
	_to_wolf = to_wolf
	man.visible = true
	wolf.visible = true
	man.bare = true
	wolf.bare = true
	wolf.global_transform = man.global_transform
	man.sheathed = move == ""
	man.tick(move if move != "" else "turn" if to_wolf else "wake", at if move == "" else move_t, 0.0, floor_y)
	wolf.tick(move if move != "" else "rise" if to_wolf else "fold", at if move == "" else move_t, 0.0, floor_y)
	for rig: HeroRig in [man, wolf]:
		fist_was[rig] = rig._parts["fist_r"].global_transform
	if refined and wolf is WolfReeve:
		(wolf as WolfReeve).lash = 0.55 * _after("trunk") * sin(since("trunk") * 0.45) if to_wolf else 0.35 * _pang("trunk") * sin(at * 0.8)
		(wolf as WolfReeve).pinned = maxf(_pang("trunk"), 1.0 - 0.6 * smoothstep(8.0, 24.0, since("head"))) if to_wolf else _pang("head")
	_trunk()
	for side: String in ["_l", "_r"]:
		_arm(side)
		_leg(side)
	_show()
	var trunk := since("trunk")
	var burnt := smoothstep(-22.0, 6.0, trunk) if to_wolf else 1.0 - smoothstep(0.0, 30.0, trunk)
	var grown := 1.0 - smoothstep(-2.0, 22.0, trunk) if to_wolf else smoothstep(-20.0, 2.0, trunk)
	for d: Array in man.drapes:
		(d[0] as Drape).look("gone", burnt)
		(d[0] as Drape).visible = burnt < 0.98
	for d: Array in wolf.drapes:
		(d[0] as Drape).look("gone", grown)
		(d[0] as Drape).visible = grown < 0.98
	man.set("fire", 1.0 - burnt)
	man.dress(floor_y)
	wolf.dress(floor_y)
	if weapon.is_valid():
		weapon.call(at, to_wolf)


## Everything back as it is worn by one body alone.
func finish(beast: bool) -> void:
	if wolf is WolfReeve:
		(wolf as WolfReeve).lash = 0.0
		(wolf as WolfReeve).pinned = 0.0
	for rig: HeroRig in [man, wolf]:
		rig.set("bare", false)
		rig.set("fire", 1.0)
		rig.visible = (rig == wolf) == beast
		for id: String in rig._parts:
			(rig._parts[id] as Node3D).visible = true
		for d: Array in rig.get("drapes"):
			(d[0] as Drape).look("gone", 0.0)
			(d[0] as Drape).visible = true
		for n: Node3D in rig.call("extras"):
			n.visible = true
	for side: String in man._fingers:
		for n: Node3D in man._fingers[side][1]:
			n.visible = true


static func _between(a: Transform3D, b: Transform3D, k: float) -> Transform3D:
	return Transform3D(Basis(a.basis.get_rotation_quaternion().slerp(b.basis.get_rotation_quaternion(), k)), a.origin.lerp(b.origin, k))


static func _facing(a: Vector3, b: Vector3, k: float) -> Vector3:
	return a.normalized().slerp(b.normalized(), k) if a.normalized().dot(b.normalized()) > -0.98 else b


func _trunk() -> void:
	var k := _k("trunk", 50.0, 10.0) if _to_wolf else _k("trunk", 12.0, 40.0)
	var kh := _k("head", 22.0, 8.0)
	var fat := _fat("trunk")
	var hips := _between(man.hips, wolf.hips, k)
	var chest := _between(man.chest, wolf.chest, k)
	# the two of them pull at the same back: he curls round what hurts, and it throws him open when it gets its way
	var right := _pang("arm_r")
	var left := _pang("arm_l")
	var breath := _breath()
	var curl := 7.0 * maxf(maxf(right, left), _pang("trunk")) - 8.0 * maxf(_after("arm_r"), maxf(_after("arm_l"), _after("trunk"))) - 2.6 * breath
	var shiver := sin(_at * 2.3) * 0.7 * maxf(right, maxf(left, _pang("trunk")))
	chest.basis = chest.basis * HeroRig._turn(Vector3(curl, 4.0 * (right - left) + shiver, 5.0 * (left - right) + shiver))
	var throat := _between(Transform3D(man.head.basis, man.head.origin), wolf.throat, maxf(k, kh))
	throat.origin = chest * man.neck.lerp(wolf.neck, k)
	var head := _between(man.head, wolf.level.orthonormalized(), maxf(kh, k * 0.6))
	head.origin = throat.origin.lerp(throat * Vector3(0, wolf.neck_long, 0), kh)
	man.hips = hips
	man.chest = chest
	man.head = head
	wolf.hips = hips
	wolf.chest = chest
	wolf.throat = throat
	wolf.level = head.scaled_local(Vector3.ONE * lerpf(0.75, wolf.skull, kh) * lerpf(1.0, _fat("head"), 0.5))
	wolf.head = wolf.level
	for rig: HeroRig in [man, wolf]:
		rig._parts["hips"].global_transform = hips.scaled_local(Vector3(fat, 1.0, fat))
		rig._parts["chest"].global_transform = chest.scaled_local(Vector3(fat * (1.0 + 0.018 * breath), lerpf(1.0, fat, 0.4), fat * (1.0 + 0.045 * breath)))
	man._parts["head"].global_transform = head
	wolf._parts["neck"].global_transform = throat.scaled_local(Vector3(1, maxf(0.15, kh), 1))
	wolf._parts["head"].global_transform = wolf.level
	wolf._parts["jaw"].global_transform = wolf.level * Transform3D(HeroRig._turn(Vector3(float(wolf._last["jaw"]) + 26.0 * exp(-maxf(0.0, since("head")) / 9.0), 0, 0)), wolf._hinge())


func _arm(side: String) -> void:
	var g := "arm" + side
	var s := 1.0 if side == "_l" else -1.0
	var k := _k(g, 12.0, 14.0)
	var fat := _fat(g)
	var trunk: float = _k("trunk", 50.0, 10.0) if _to_wolf else _k("trunk", 12.0, 40.0)
	var from := man.chest * (Vector3(s, 1, 1) * man.shoulders.lerp(wolf.shoulders, trunk))
	var pang := _pang(g)
	from += man.chest.basis.orthonormalized() * Vector3(-0.015 * s * pang, 0.045 * pang + 0.010 * _breath(), 0.02 * pang)   # the shoulder comes up round the neck
	var elbow: Vector3 = (man._parts["fore" + side].global_position as Vector3).lerp(wolf._parts["fore" + side].global_position, k)
	var hand: Vector3 = (man._parts["fist" + side].global_position as Vector3).lerp(wolf._parts["fist" + side].global_position, k)
	var front := _facing(man._parts["fore" + side].global_basis.z, wolf._parts["fore" + side].global_basis.z, k)
	var fist := _between(man._parts["fist" + side].global_transform, wolf._parts["fist" + side].global_transform.orthonormalized(), k)
	fist.origin = hand
	# the sinews of the wrist draw tight: the hand is pulled in and turned, and shakes
	var tight := smoothstep(-26.0, -4.0, since(g)) * (1.0 - smoothstep(0.0, 9.0, since(g))) if refined else 0.0
	var shake := sin(_at * 2.7 + s) * 0.05 * tight
	fist.basis = fist.basis * Basis(Vector3.UP, s * 0.35 * tight + shake) * Basis(Vector3.RIGHT, -0.50 * tight + shake)
	front = front.rotated((hand - elbow).normalized(), s * 0.30 * tight + shake)
	for rig: HeroRig in [man, wolf]:
		rig._parts["upper" + side].global_transform = HeroRig._hang(from, elbow, front, from.distance_to(elbow) / rig.arms.x).scaled_local(Vector3(fat, 1, fat))
		rig._parts["fore" + side].global_transform = HeroRig._hang(elbow, hand, front, elbow.distance_to(hand) / rig.arms.y).scaled_local(Vector3(fat, 1, fat))
		rig._parts["fist" + side].global_transform = fist.scaled_local(Vector3.ONE * lerpf(1.0, fat, 0.7))
	var closed: float = man._last["cr" if side == "_r" else "cl"]
	if tight > 0.0 and man is HeroReeve:   # one finger after another, the smallest first, against his will
		var gives: Digits = (man as HeroReeve).loose[side]
		var was := gives.curl.duplicate()
		for i: int in 5:
			var late := float([9, 6, 3, 0, 11][i])
			gives.curl[i] += 0.95 * smoothstep(-26.0 + late, -14.0 + late, since(g)) * tight * (1.0 + 0.10 * sin(_at * 1.9 + i * 2.0))
		man._close(side, minf(closed, 0.55))
		gives.curl = was
	else:
		man._close(side, closed)


func _leg(side: String) -> void:
	var g := "leg" + side
	var s := 1.0 if side == "_l" else -1.0
	var k := _k(g, 14.0, 12.0)
	var fat := _fat(g)
	var trunk: float = _k("trunk", 50.0, 10.0) if _to_wolf else _k("trunk", 12.0, 40.0)
	var from := man.hips * Vector3(s * lerpf(man.hip_wide, wolf.hip_wide, trunk), lerpf(-0.08, -0.04, trunk), 0.0)
	var foot := _between(man._parts["foot" + side].global_transform, wolf._parts["foot" + side].global_transform, k)
	var knee: Vector3 = (man._parts["shin" + side].global_position as Vector3).lerp(wolf._parts["shin" + side].global_position, k)
	var ankle: Vector3 = (man._parts["foot" + side].global_transform * Vector3(0, 0.10, 0) as Vector3).lerp(wolf._parts["hock" + side].global_position, k)
	var front := _facing(man._parts["shin" + side].global_basis.z, wolf._parts["shin" + side].global_basis.z, k)
	for rig: HeroRig in [man, wolf]:
		rig._parts["thigh" + side].global_transform = HeroRig._hang(from, knee, front, from.distance_to(knee) / rig.legs.x).scaled_local(Vector3(fat, 1, fat))
		rig._parts["shin" + side].global_transform = HeroRig._hang(knee, ankle, front, knee.distance_to(ankle) / rig.legs.y).scaled_local(Vector3(fat, 1, fat))
		rig._parts["foot" + side].global_transform = foot
	if man._parts.has("toes" + side):
		man._parts["toes" + side].global_transform = foot * Transform3D(Basis.IDENTITY, KnightRig.TOE)
	wolf._parts["hock" + side].global_transform = HeroRig._hang(ankle, foot.origin, foot.basis.z, ankle.distance_to(foot.origin) / wolf.hock).scaled_local(Vector3(fat, 1, fat))


func _show() -> void:
	for id: String in ["hips", "chest"]:
		man._parts[id].visible = not is_wolf("trunk")
		wolf._parts[id].visible = is_wolf("trunk")
	man._parts["head"].visible = not is_wolf("head")
	for id: String in ["neck", "head", "jaw"]:
		wolf._parts[id].visible = is_wolf("head")
	for side: String in ["_l", "_r"]:
		for id: String in ["upper", "fore", "fist"]:
			man._parts[id + side].visible = not is_wolf("arm" + side)
			wolf._parts[id + side].visible = is_wolf("arm" + side)
		for id: String in ["thigh", "shin", "foot"]:
			man._parts[id + side].visible = not is_wolf("leg" + side)
			wolf._parts[id + side].visible = is_wolf("leg" + side)
		wolf._parts["hock" + side].visible = is_wolf("leg" + side)
		if man._parts.has("toes" + side):
			man._parts["toes" + side].visible = not is_wolf("leg" + side)
		for n: Node3D in man._fingers[side][1]:
			n.visible = not is_wolf("arm" + side)
	for n: Node3D in man.extras():
		n.visible = not is_wolf("head" if n is Strands else "trunk")
	for n: Node3D in wolf.extras():
		n.visible = is_wolf("trunk")
