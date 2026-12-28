class_name ArtsView
extends KnightsView
## Shows the arts: which pose the body is in, what each stroke leaves behind it, and how strong the impact is. It reads all of
## it from the art (Art, ArtBlow); there is nothing here about any one of them.

const RAISES: float = 0.2          # of the way, a tick, that the shaft comes up; it is there before a parry can be over

var _kneels: Dictionary = {}       # foe id -> how far down he is
var _rings: Array[Dictionary] = []  # shocks on their way out along the ground


func arts() -> ArtsSim:
	return sim as ArtsSim


## The art he is in the middle of, or null.
func art() -> Art:
	var s := arts()
	return s.doing.art if s != null and s.action == ArtsSim.ART and s.turn_t == 0 else null


func _make_hound() -> HeroRig:
	return ArtsWolf.new() if who == "reeve" else super()


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	if who == "reeve":
		ArtPoses.teach(man)
		ArtPoses.teach(hound)
		man.room = BodyRoom.new((sim as ValeSim).vale())
		hound.room = BodyRoom.new((sim as ValeSim).vale())


func _move_now() -> String:
	if art() != null:
		return String(art().pose)
	return GuardPoses.SHOWS[sim.action] if GuardPoses.SHOWS.has(sim.action) and sim.turn_t == 0 else super()


func _weighs() -> int:
	var one := art()
	if one == null:
		return HitImpact.HEAVY if sim.action == Guard.RIPOSTE else HitImpact.LIGHT if sim.action in Guard.DOES else super()
	var most := HitImpact.LIGHT
	for b: ArtBlow in one.blows:
		most = maxi(most, b.weight)
	return most


func _smearing() -> bool:
	var one := art()
	if one == null:
		var when: Vector2 = GuardPoses.STROKES.get(StringName(_move_now()), Vector2(-2, -1))
		return super() or sim.action_t >= when.x and sim.action_t <= when.y
	var from: Vector2i = ArtPoses.STROKES.get(one.pose, Vector2i(-2, -1))
	return sim.action_t >= from.x and sim.action_t <= from.y


func _burning() -> float:
	var one := art()
	var hunts := 0.45 * minf(1.0, arts().instinct / 30.0) if arts() != null else 0.0
	if one == null or one.blows.is_empty():
		return maxf(hunts, super())
	var b := one.blows[0]
	return maxf(maxf(hunts, super()), 0.22 * b.weight * smoothstep(0.0, b.first, sim.action_t) * (1.0 - smoothstep(b.last + 4.0, b.last + 24.0, sim.action_t)))


func _dress() -> void:
	super()
	var one := art()
	var runs := one != null and one.four and one.pose == &""
	(hound as ArtsWolf).charges = runs
	if runs:   # an art carries him; his legs must know how fast, or they would run on the spot while he slides
		rig.set("going", (sim.pos - sim.prev).slide(Vector3.UP) * 60.0)
	if runs and sim.t % 2 == 0:   # it throws the ground behind it
		_dust(sim.pos - sim.action_face * 0.5, 2, Color(0.13, 0.115, 0.125), 4.0)
	if rig == man and who == "reeve":
		var up := arts().guard.covers(arts())
		(man as HeroReeve).braced = move_toward((man as HeroReeve).braced, 1.0 if up else 0.0, RAISES if up else RAISES * 0.4)
		if up:   # with nobody near he takes it off his shoulder for this
			_ready_t = maxi(_ready_t, 40)
			man.sheathed = false
	var pose := rig.moves.get(_move_now()) as ArtPose
	if pose != null:
		var were := {}
		for i: int in 2:
			were["fl" if i == 0 else "fr"] = rig.get("gait").feet[i].at
		pose.stand(rig.global_transform, maxf(0.0, _move_tick() - _behind), were)


func _tears() -> bool:
	var one := art()
	if one == null:
		return super()
	return one.blows.any(func(b: ArtBlow) -> bool: return sim.action_t >= b.first - 6 and sim.action_t <= b.last + 3)


## What strikes. If it is not the fork, it is all that is between its two hands.
func _iron() -> Array:
	var one := art()
	if one == null or not rig is WolfReeve or one.blows.is_empty() or WolfReeve.FORKED.has(String(one.pose)):
		return super()
	if one.pose in WolfPoses.BITES:
		var head := (rig._parts["head"] as Node3D).global_transform.orthonormalized()
		return [head * Vector3(-0.05, 0, 0.30), head * Vector3(0.05, 0, 0.30)]
	if _hands().size() == 1:
		var hand := (rig._parts["fist" + _hands()[0]] as Node3D).global_transform
		return [hand.origin, hand * Vector3(0, -0.34, 0.06)]
	return _hands().map(func(s: String) -> Vector3: return (rig._parts["fist" + s] as Node3D).global_transform * Vector3(0, -0.30, 0.06))


## The hands that strike in this move: both, unless it says which.
func _hands() -> Array:
	var said: Array = WolfReeve.STROKES.get(_move_now(), [])
	return ["_r", "_l"] if said.is_empty() or art() == null else said.map(func(s: Array) -> String: return s[0])


func _claws() -> Array:
	var all := super()
	if all.is_empty() or art() == null:
		return all
	return [] if art().pose in WolfPoses.BITES else ["_r", "_l"].filter(func(s: String) -> bool: return s in _hands()).map(func(s: String) -> Array: return all[0 if s == "_r" else 1])


func tell(events: Array[Dictionary]) -> int:
	if events.any(func(e: Dictionary) -> bool: return e["e"] == "art_blow" and e["hit"]):   # one mark at a time, as with his other great blows
		events = events.filter(func(e: Dictionary) -> bool: return e["e"] != "broken")
	var hold := super(events)
	for e: Dictionary in events:
		if e["e"] == "art_blow":
			hold = maxi(hold, _show_blow(e, events))
		elif e["e"] == "felled":
			_kneels[e["id"]] = 0.0
		elif e["e"] == "in_time":   # the points catch the light as they come round
			var iron := _iron()
			stage.glance(iron[1], Vector3.UP, false)
		elif e["e"] == "broke_off":
			stage.glance(e["pos"] + Vector3.UP * 1.3, Vector3.UP, false)
	return hold


## Whoever was parried stands open: the arm that struck is thrown up again, and the body goes round after it.
func _draw_foes(between: float) -> void:
	super(between)
	var used := {}
	for f: HordeSim.Foe in sim.foes:
		var mm: MultiMesh = _mobs[f.kind]
		var i: int = used.get(f.kind, 0)
		if i >= mm.instance_count:
			continue
		used[f.kind] = i + 1
		var d := f as ValeSim.Dead
		if _kneels.has(d.id):
			_on_his_knees(mm, i, d, between)
		if d.state != "parried":
			continue
		var at := d.state_t + between
		var open := (1.0 - pow(1.0 - minf(1.0, at / 5.0), 3.0)) * (1.0 - smoothstep(d.stays - 14.0, d.stays, at))
		var c := mm.get_instance_custom_data(i)
		c.a = 1.25 * open
		mm.set_instance_custom_data(i, c)
		var was := mm.get_instance_transform(i)
		var less := 1.0 if f.mass < 2.0 else 0.6
		var sways := 0.05 * sin(at * 0.35)
		mm.set_instance_transform(i, Transform3D(was.basis * Basis(Vector3.UP, (-0.75 + sways) * open * less) * Basis(Vector3.RIGHT, -0.32 * open * less), was.origin))


## Wrenched down: he drops where he stands, holds himself up as long as he is broken, and gets back on his feet.
func _on_his_knees(mm: MultiMesh, i: int, d: ValeSim.Dead, between: float) -> void:
	_kneels[d.id] = move_toward(float(_kneels[d.id]), 1.0 if d.state == "broken" else 0.0, 0.12 if d.state == "broken" else 0.04)
	var k: float = _kneels[d.id]
	k = k * k * (3.0 - 2.0 * k)
	if d.state != "broken" and k <= 0.0:
		_kneels.erase(d.id)
		return
	var was := mm.get_instance_transform(i)
	mm.set_instance_transform(i, Transform3D(was.basis * Basis(Vector3.RIGHT, 0.30 * k + 0.02 * k * sin((d.state_t + between) * 0.14)), was.origin + Vector3.DOWN * 0.52 * k))


func _show_blow(e: Dictionary, events: Array[Dictionary]) -> int:
	var b: ArtBlow = e["blow"]
	var dir: Vector3 = e["dir"]
	var at: Vector3 = e["pos"]
	if e["opens"] and b.mark == ArtBlow.Mark.WAVE:
		_rings.append({"at": at + dir * maxf(0.0, b.ahead * (sim as ValeSim).vale().stopped_at(at, at + dir * b.ahead) - 0.1), "blow": b, "art": e["id"], "t": 0})
	var struck := at + dir * minf(2.0, b.reach * 0.6) + Vector3.UP
	if e["opens"] and b.mark in [ArtBlow.Mark.CRACK, ArtBlow.Mark.DOWN]:   # it goes into the ground, hit or not
		stage.ground(ImpactProfile.of(b.weight, _wild(), String(e["id"])), at, dir, b.reach * 0.62, 1.6 + 0.5 * b.weight)
		shake = maxf(shake, 0.12 * b.weight)
	if not e["hit"]:
		return 0
	for h: Dictionary in events:
		if h["e"] == "hit":
			struck = h["pos"] + Vector3.UP * 0.4 if h["pos"].y < at.y + 0.6 else h["pos"]
			break
	var stops := _landed(b.weight, e, events, struck)
	return stops if e["first"] else mini(stops, 2)   # the iron goes on through the rest of them


## The shock on the ground: slabs come up where it is now, but not beyond a wall.
func draw(delta: float, between: float, cam: Camera3D) -> void:
	super(delta, between, cam)
	for i: int in clampi(sim.t - _rings_t, 0, 6):   # by the game's ticks, however many went by since the last picture
		_ripple()
	_rings_t = sim.t


func _ripple() -> void:
	for r: Dictionary in _rings.duplicate():
		var b: ArtBlow = r["blow"]
		r["t"] += 1
		if art() == null or art().id != r["art"]:   # he was stopped, and it with him
			_rings.erase(r)
			continue
		var n := b.last - b.first + 1
		if r["t"] > n:
			_rings.erase(r)
			continue
		var far := b.reach * float(r["t"]) / n
		if int(r["t"]) % 2 == 0:
			continue
		for i: int in 9:
			var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + 0.5 * (int(r["t"]) % 4)) / 9.0)
			var to: Vector3 = r["at"] + way * far
			if (sim as ValeSim).vale().stopped_at(r["at"], to) >= 1.0:
				_slabs((sim as ValeSim).vale().on_top(to), 2)


var _rings_t: int = 0
