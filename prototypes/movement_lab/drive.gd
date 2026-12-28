extends RefCounted
## Plays one test on one body, a tick at a time, without the game: where he goes, how he faces, which move. The same script
## drives the body of the game and the body on trial, so whatever differs is the body.

const Volumes: GDScript = preload("volumes.gd")

var rig: HeroRig
var spec: Dictionary
var t: int = 0
var yaw: float = 0.0
var vel: Vector3
var floor_at: Callable = func(_p: Vector3) -> float: return 0.0
var art: Art
var _move: String = ""


## who: "man" or "wolf"; script: the body; spec: {move, art, go: Callable(t)->Vector3, face: Callable(t)->float, lead: ticks before the move, ticks}
func _init(p_rig: HeroRig, p_spec: Dictionary) -> void:
	rig = p_rig
	spec = p_spec


func ready() -> void:
	ArtPoses.teach(rig)
	if rig is HeroReeve:
		(rig as HeroReeve).sheathed = not spec.get("ready", true)
	else:
		(rig as WolfReeve).wary = 9999 if spec.get("ready", true) else 0
	if spec.has("floor"):
		floor_at = spec["floor"]
	rig.get("gait").ground = floor_at
	if spec.has("art"):
		art = ArtBook.open().art(spec["art"])


## The move he is in on this tick, and its own tick.
func doing() -> Array:
	var at := t - int(spec.get("lead", 40))
	if not spec.has("move") or at < 1:
		return ["", 0]
	for one: Array in spec["move"]:
		if at <= one[1]:
			return [one[0], at + int(one[2]) if one.size() > 2 else at]
		at -= one[1]
	return ["", 0]


func step() -> void:
	t += 1
	var now := doing()
	_move = now[0]
	var want: Vector3 = spec["go"].call(t) if spec.has("go") else Vector3.ZERO
	vel = vel.lerp(want, 0.24)        # as HordeSim._move does it on the ground
	if want == Vector3.ZERO and vel.length() < 0.05:
		vel = Vector3.ZERO
	if want.length() > 0.1:
		yaw = lerp_angle(yaw, atan2(want.x, want.z), 0.25)      # as HeroView turns him
	if spec.has("face"):
		yaw = spec["face"].call(t)
	if rig.get("turns_on") != null:
		rig.set("look_to", spec["face"].call(t) if spec.has("face") else atan2(want.x, want.z) if want.length() > 0.1 else yaw)
	rig.global_basis = Basis(Vector3.UP, yaw)
	var on := vel / 60.0
	if art != null and _move != "":
		for s: ArtStep in art.steps:
			on += rig.global_basis.z * s.on(int(now[1]))
	if spec.has("carry") and _move != "":
		on += rig.global_basis.z * float(spec["carry"].call(_move, now[1]))
	rig.global_position += on
	if spec.has("foe") and _move != "":      # a thrust on trial: the same steps, made longer or shorter to where the foe is
		rig.global_position += rig.global_basis.z * float(spec["foe"].call(_move, now[1], on.dot(rig.global_basis.z)))
	rig.global_position.y = floor_at.call(rig.global_position) + (float(spec["up"].call(_move, now[1])) if spec.has("up") else 0.0)
	rig.set("going", on * 60.0 if _move != "" and spec.get("feels", false) else vel)
	var pose := rig.moves.get(_move) as ArtPose
	if pose != null:
		var were := {}
		for i: int in 2:
			were["fl" if i == 0 else "fr"] = rig.get("gait").feet[i].at
		pose.stand(rig.global_transform, float(now[1]), were)
	rig.tick(_move, float(now[1]), vel.length(), rig.global_position.y)
