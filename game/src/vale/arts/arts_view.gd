class_name ArtsView
extends KnightsView
## Shows the arts: which pose the body is in, what each stroke leaves behind it, and how strong the impact is. It reads all of
## it from the art (Art, ArtBlow); there is nothing here about any one of them.

## How dark it gets round him in an ultimate. The Devourer's is the darkest, and even there who is about to strike is seen.
const DARK: Dictionary = {&"hunters_requiem": 0.24, &"soul_devourer": 0.38, &"last_sin": 0.32, &"last_sin_a": 0.36, &"last_sin_b": 0.30, &"last_sin_c": 0.28, &"last_sin_d": 0.34, &"last_sin_sentence": 0.36}
static var TURNS: Dictionary = SinPoses.TURNS.merged(SecondPoses.TURNS)
const NEARER: float = 0.86         # the camera's distance in one: closer, never led away from the player
const RAISES: float = 0.2          # of the way, a tick, that the shaft comes up; it is there before a parry can be over

var _lies: Dictionary = {}         # foe id -> [how far over he is, which way, how far over there is room for]
var _dread: float = 0.0            # how much they feel an ultimate coming
var _kneels: Dictionary = {}       # foe id -> how far down he is
var _rings: Array[Dictionary] = []  # shocks on their way out along the ground


var vestiges: Vestiges             # only when one of the new ways of the Last Sin is on trial
var morsels: Morsels                # what the Devourer takes out of them
var second: SecondView             # only when the fifth way of the Last Sin is on trial
var _cursed: float = 0.0            # how far the marks of the Curse have run over him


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


func _warm() -> void:
	super()
	morsels = Morsels.new()   # drawn once while loading, too small to be seen
	add_child(morsels)
	morsels.position = Vector3.ZERO
	if ArtsSim.sin == "":
		return
	if ArtsSim.sin == "e":
		second = SecondView.new()
		add_child(second)
		_specks.append_array(second.warms(sim.pos))
	vestiges = Vestiges.new()
	add_child(vestiges)
	var speck := vestiges._shape(vestiges._paint(0.0), self)
	speck.mesh = BoxMesh.new()
	(speck.mesh as BoxMesh).size = Vector3.ONE * 0.001
	speck.position = sim.pos
	_specks.append(speck)


func _leave_wake() -> void:
	super()
	if second != null:
		var one := art()
		var b := _stroke() if one != null and one.part_of == &"last_sin" and one.id != BrokenSecond.LAST else null
		second.cuts(_iron(), b != null and sim.action_t >= b.first - 1 and sim.action_t <= b.last + 1, arts().second.cut, b != null and b.by != &"", hound if rig == hound else null)
	if vestiges != null and (arts().vigil.open() or art() != null and art().ultimate):
		vestiges.take([man, hound] as Array[HeroRig], _iron(), WolfReeve.FORKED.has(_move_now()) or WolfReeve.CARRIES.has(_move_now()) or rig is HeroReeve)
	_cursed = move_toward(_cursed, _marked(), 0.02)
	for one: HeroRig in [man, hound]:
		one._mat.set_shader_parameter("curse", _cursed)


## The marks of the Curse, in the Last Sin only: they come as he bows, stay while the wolf keeps watch, and are gone with the Vestiges.
func _marked() -> float:
	if ArtsSim.sin == "" or arts() == null:
		return 0.0
	var one := art()
	if one != null and one.part_of == &"last_sin":
		return 1.0 if sim.action_t < one.blows[-1].last + 20 else 0.0
	return 0.55 if arts().vigil.open() else 0.0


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


## The blow of an ultimate that is going on now, or is nearest to it: what strikes is not the same all through it.
func _stroke() -> ArtBlow:
	var best: ArtBlow = null
	var least := INF
	for b: ArtBlow in art().blows:
		var off := maxf(b.first - sim.action_t, sim.action_t - b.last)
		if off < least:
			best = b
			least = off
	return best


## Between these ticks of an ultimate there is only the body: nothing burns, flies or trembles round it.
func _hushed() -> bool:
	return arts() != null and arts().hushed()


func _whirls() -> bool:
	return ArtsSim.sin == "e" and arts() != null and arts().second.phase in ["cuts", "back"]


func leans_in() -> float:
	if second != null and not second.asleep:
		return lerpf(NEARER, 1.12, smoothstep(0.0, 1.0, _stays))
	return NEARER if art() != null and art().ultimate else 1.0


func _smearing() -> bool:
	var one := art()
	if one != null and one.ultimate:
		var b := _stroke()
		return b.by == &"" and sim.action_t >= b.first - 2 and sim.action_t <= b.last + 2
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
	if _hushed():
		return 0.0
	var b := _stroke() if one.ultimate else one.blows[0]
	return maxf(maxf(hunts, super()), 0.22 * b.weight * smoothstep(0.0, b.first, sim.action_t) * (1.0 - smoothstep(b.last + 4.0, b.last + 24.0, sim.action_t)))


func _dress() -> void:
	super()
	var one := art()
	if one != null and one.ultimate:
		_hush_to = float(DARK.get(one.id, 0.3)) * (1.0 - smoothstep(one.hushed.y if one.hushed.y > 0 else one.blows[-1].last, one.dodges + 10.0, sim.action_t))
		if _hushed():
			man.aura = 0.0
			shake = 0.0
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


## In an art in which the one becomes the other: [how far the change is, to the wolf?], in the ticks of the long one, whose order
## the parts keep. Empty outside it. The Echo is only an arm of it, there and back.
const QUICK: Vector2 = Vector2(8, 9)    # ticks before and after the one on which the other body has it
const LONG_ONE: Vector2 = Vector2(20, 124)
const EDGE: Vector2 = Vector2(16, 40)    # ticks before the first part gives way, and after the last, in which it is still seen to
const ARM: Vector4 = Vector4(2, 9, 20, 28)  # the Echo's arm: it goes, is there, begins to go back, is his again

func _between_two() -> Array:
	var one := art()
	if one == null:
		return []
	var at := maxf(0.0, _move_tick() - _behind)
	if one.id == &"echo_claw":
		var far := smoothstep(ARM.x, ARM.y, at) * (1.0 - smoothstep(ARM.z, ARM.w, at))
		return [lerpf(-16.0, 24.0, far), true] if far > 0.0 else []
	var shares: Vector4 = SinPoses.SHARES.get(one.pose, Vector4.ZERO)
	if at > shares.x and at < shares.w:
		return [at, true]
	if TURNS.has(one.pose):
		var all: Array = (TURNS[one.pose] as Dictionary).values()
		return [at, true] if at >= all.min() - EDGE.x and at <= all.max() + EDGE.y else []
	if one.becomes == 0 or at < one.becomes - QUICK.x or at > one.becomes + QUICK.y:
		return []
	return [remap(at, one.becomes - QUICK.x, one.becomes + QUICK.y, LONG_ONE.x, LONG_ONE.y), one.form != Art.Form.BEAST]


func _changing() -> bool:
	return super() or not _between_two().is_empty()


func _tick_rig(floor_y: float) -> void:
	var now := _between_two()
	if now.is_empty():
		change.move = ""
		change.by = {}
		super(floor_y)
		return
	var other: HeroRig = man if rig == hound else hound
	other.global_transform = rig.global_transform
	var at := maxf(0.0, _move_tick() - _behind)
	if change.move == "":   # the other one has not been anywhere yet
		other._time = 0
		other._trail.clear()
		if other is WolfReeve:   # as it stands, whatever it was doing when it was last seen
			(other as WolfReeve).prone = 0.0
			(other as WolfReeve).armed = 1.0
		for i: int in 2:
			other.get("gait").feet[i].at = rig.get("gait").feet[i].at
	change.move = _move_now()
	change.move_t = at
	change.by = _parts_at(at)
	var pose := other.moves.get(_move_now()) as ArtPose
	if pose != null:
		pose.stand(other.global_transform, at, {"fl": rig.get("gait").feet[0].at, "fr": rig.get("gait").feet[1].at})
	change.step(now[0], now[1], floor_y)


func _parts_at(at: float) -> Dictionary:
	if art().id == &"echo_claw":
		return {"arm_l": 0.0}
	if SinPoses.SHARES.has(art().pose) and at > (SinPoses.SHARES[art().pose] as Vector4).x:
		return _share(at)
	return TURNS.get(art().pose, {})


## What of him is in it at the end of the Last Sin. Each part is told since when it is the wolf's: long since, or not yet.
func _share(at: float) -> Dictionary:
	var when: Vector4 = SinPoses.SHARES[art().pose]
	var his := smoothstep(when.x, when.y, at) * (1.0 - smoothstep(when.z, when.w, at))
	var since := at - lerpf(40.0, -40.0, his)
	return {"arm_r": -999.0, "leg_r": -999.0, "leg_l": -999.0, "trunk": -999.0, "arm_l": since, "head": since}


## In a blow the iron never leaves the hand: it goes with the hand that has it now.
func _carry(at: float, to_wolf: bool) -> void:
	if change.move == "":
		super(at, to_wolf)
		return
	var has: HeroRig = hound if change.is_wolf("arm_r") else man
	var poles := [man, hound].map(func(one: HeroRig) -> Transform3D: return (one._parts["sword"] as Node3D).global_transform)
	var offs := [man, hound].map(func(one: HeroRig) -> Vector3: return (one._parts["sword"] as Node3D).global_position - (change.fist_was[one] as Transform3D).origin)
	var k := change._k("arm_r", 12.0, 14.0)
	var way := (poles[0] as Transform3D).basis.get_rotation_quaternion().slerp((poles[1] as Transform3D).basis.get_rotation_quaternion(), k)
	for i: int in 2:   # both hold it the same way, and the hand turns with it
		var one: HeroRig = [man, hound][i]
		var pole := one._parts["sword"] as Node3D
		var fist := one._parts["fist_r"] as Node3D
		var hand := (change.fist_was[one] as Transform3D).basis
		pole.visible = one == has
		pole.global_transform = Transform3D(Basis(way).scaled(Vector3.ONE) * Basis.from_scale((poles[i] as Transform3D).basis.get_scale()), fist.global_position + (offs[0] as Vector3).lerp(offs[1], k))
		fist.global_basis = Basis(way * (poles[i] as Transform3D).basis.get_rotation_quaternion().inverse()) * hand


func _tears() -> bool:
	var one := art()
	if one == null:
		return super()
	return not one.ultimate and one.blows.any(func(b: ArtBlow) -> bool: return sim.action_t >= b.first - 6 and sim.action_t <= b.last + 3)


## What strikes. If it is not the fork, it is all that is between its two hands.
func _iron() -> Array:
	var one := art()
	if one != null and change.move != "" and TURNS.has(one.pose):   # between the two of them: whoever's hand is on it
		var pole := ((hound if change.is_wolf("arm_r") else man)._parts["sword"] as Node3D).global_transform
		var way := pole.basis.y.normalized()
		return [pole.origin + way * 0.5, pole.origin - way * (HeroReeve.FORK + 0.12)]
	if one != null and one.pose == &"echo_claw" and rig is HeroReeve:   # the claw at the end of his left arm
		var claw := ((hound if change.is_wolf("arm_l") else man)._parts["fist_l"] as Node3D).global_transform
		return [claw.origin, claw * Vector3(0, -0.34, 0.06)]
	if one != null and one.ultimate and rig is WolfReeve and _stroke().by != &"":
		if _stroke().by == &"jaws":
			return _jaws()
		var hand := (rig._parts["fist_l"] as Node3D).global_transform
		return [hand.origin, hand * Vector3(0, -0.34, 0.06)]
	if one == null or not rig is WolfReeve or one.blows.is_empty() or WolfReeve.FORKED.has(String(one.pose)):
		return super()
	if one.pose in WolfPoses.BITES:
		return _jaws()
	if _hands().size() == 1:
		var hand := (rig._parts["fist" + _hands()[0]] as Node3D).global_transform
		return [hand.origin, hand * Vector3(0, -0.34, 0.06)]
	return _hands().map(func(s: String) -> Vector3: return (rig._parts["fist" + s] as Node3D).global_transform * Vector3(0, -0.30, 0.06))


func _jaws() -> Array:
	var head := (rig._parts["head"] as Node3D).global_transform.orthonormalized()
	return [head * Vector3(-0.05, 0, 0.30), head * Vector3(0.05, 0, 0.30)]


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
	if vestiges != null:
		vestiges.tell(events)
	if second != null:
		second.tell(events, _iron())
		for e: Dictionary in events:
			if e["e"] == "second" and e["what"] == "lets_go":
				hold = maxi(hold, _all_lands(e))
	for e: Dictionary in events:
		if e["e"] == "art_blow":
			hold = maxi(hold, _show_blow(e, events))
		elif e["e"] == "devoured" and morsels != null and rig is WolfReeve:
			var teeth := _jaws()
			morsels.take((teeth[0] as Vector3).lerp(teeth[1], 0.5) + sim.action_face * 0.35)
		elif e["e"] == "felled":
			if e["back"] != Vector3.ZERO:
				_lies[e["id"]] = [0.0, (e["back"] as Vector3).slide(Vector3.UP).normalized(), FLAT_OUT]
			else:
				_kneels[e["id"]] = _kneels.get(e["id"], 0.0)
		elif e["e"] == "in_time":   # the points catch the light as they come round
			var iron := _iron()
			stage.glance(iron[1], Vector3.UP, false)
		elif e["e"] == "broke_off":
			stage.glance(e["pos"] + Vector3.UP * 1.3, Vector3.UP, false)
	return hold


## Everything that was struck suffers it now: one great blow, out of the middle, for all of them.
func _all_lands(e: Dictionary) -> int:
	var struck: Array[Dictionary] = []
	for f: HordeSim.Foe in sim.foes:
		if f.id in e["ids"]:
			struck.append({"e": "hit", "pos": f.pos + Vector3.UP, "id": f.id, "crit": false})
	var at: Vector3 = e["pos"]
	stage.ground(ImpactProfile.of(HitImpact.LAST, true, String(BrokenSecond.LAST)), at, sim.action_face, 0.0, 3.4)
	if struck.is_empty():
		shake = maxf(shake, 0.4)
		return 0
	return _landed(HitImpact.LAST, {"id": BrokenSecond.LAST, "dir": Vector3.ZERO}, struck, at + Vector3.UP)


## Whoever was parried stands open: the arm that struck is thrown up again, and the body goes round after it.
func _draw_foes(between: float) -> void:
	super(between)
	var coming := (sim as ArtsSim).dreaded()
	_dread = move_toward(_dread, 1.0 if coming > 0 else 0.0, 0.03)
	var used := {}
	for f: HordeSim.Foe in sim.foes:
		var mm: MultiMesh = _mobs[f.kind]
		var i: int = used.get(f.kind, 0)
		if i >= mm.instance_count:
			continue
		used[f.kind] = i + 1
		var d := f as ValeSim.Dead
		if _dread > 0.0 and d.state == "hunt" and not _lies.has(d.id):
			_shrinks(mm, i, d, between)
		if _lies.has(d.id):
			_thrown_down(mm, i, d)
		elif _kneels.has(d.id):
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


const FLAT_OUT: float = 1.40            # radians from standing to lying
const TALL: float = 1.9             # metres he needs to lie down
const FEELS: float = 8.0            # metres from which they feel an ultimate coming

## The ones who can be afraid lean away from him while it comes, and do not hold still.
func _shrinks(mm: MultiMesh, i: int, d: ValeSim.Dead, between: float) -> void:
	var s := sim as ArtsSim
	if s.minds == null or not s.minds.of(d).get("fears", false):
		return
	var k := _dread * (1.0 - smoothstep(FEELS * 0.6, FEELS, s._flat(d.pos, s.pos)))
	var was := mm.get_instance_transform(i)
	mm.set_instance_transform(i, Transform3D(was.basis * Basis(Vector3.RIGHT, -0.20 * k) * Basis(Vector3.UP, 0.05 * k * sin((s.t + between) * 0.9 + d.id)), was.origin + Vector3.DOWN * 0.07 * k))


## Thrown down by the last blow of an ultimate: over backwards, the way it went, and there he lies until he has his senses back. Against
## a wall he goes only as far over as there is room.
func _thrown_down(mm: MultiMesh, i: int, d: ValeSim.Dead) -> void:
	var one: Array = _lies[d.id]
	var down := d.state == "broken"
	if down and float(one[0]) < 1.0:
		var ground := (sim as ValeSim).vale()
		var there := d.pos + (one[1] as Vector3) * TALL
		var rise := ground.floor_at(there, d.pos.y, 1.0) - d.pos.y      # up a slope he lies less far over, down one further
		one[2] = minf(FLAT_OUT - atan2(clampf(rise, -1.0, 1.0), TALL), lerpf(0.30, FLAT_OUT, ground.stopped_at(d.pos, there)))
	one[0] = move_toward(float(one[0]), 1.0 if down else 0.0, 0.085 if down else 0.028)
	if not down and float(one[0]) <= 0.0:
		_lies.erase(d.id)
		return
	var k: float = one[0]
	k = k * k if down else k * k * (3.0 - 2.0 * k)      # he falls; he gets up slowly
	var was := mm.get_instance_transform(i)
	mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP.cross(one[1]).normalized(), float(one[2]) * k) * was.basis, was.origin + Vector3.UP * 0.16 * k))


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
	if second != null and arts().second.holds():      # nobody has suffered anything yet
		shake = maxf(shake, 0.10 * b.weight)
		shake_way = dir
		return 0
	for h: Dictionary in events:
		if h["e"] == "hit":
			struck = h["pos"] + Vector3.UP * 0.4 if h["pos"].y < at.y + 0.6 else h["pos"]
			break
	var stops := _landed(b.weight, e, events, struck)
	return stops if e["first"] else mini(stops, 2)   # the iron goes on through the rest of them


## The shock on the ground: slabs come up where it is now, but not beyond a wall.
func draw(delta: float, between: float, cam: Camera3D) -> void:
	if second != null:
		flow = second.flow
	super(delta, between, cam)
	_swallow(clampi(sim.t - _rings_t, 0, 6))
	for i: int in clampi(sim.t - _rings_t, 0, 6):   # by the game's ticks, however many went by since the last picture
		_ripple()
		if vestiges != null:
			vestiges.tick(arts().vigil.left)
		if second != null:
			second.tick(arts().second, sim.pos, sim.action_t)
	if vestiges != null:
		vestiges.dim = lerpf(1.0, 0.5, (sim as ValeSim).night_k())
		vestiges.draw(hero_at(between), between)
	if second != null:
		second.dim = lerpf(1.0, 0.55, (sim as ValeSim).night_k())
		second.draw(hero_at(between), between)
	_rings_t = sim.t


func _swallow(ticks: int) -> void:
	if morsels == null:
		return
	if art() == null or not rig is WolfReeve:
		morsels.let_go()
	morsels.dim = lerpf(1.0, 0.6, (sim as ValeSim).night_k())
	morsels.draw(ticks, (hound._parts["head"] as Node3D).global_transform.orthonormalized() * Vector3(0, -0.05, 0.10), (hound._parts["chest"] as Node3D).global_transform.orthonormalized())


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


## Dust that is thrown up while nothing moves goes a little way and hangs.
func _bit(at: Vector3, v: Vector3, size: float, tone: Color) -> void:
	if second != null and flow < 0.5:
		second.throws_up(at, v, size, tone)
	else:
		super(at, v, size, tone)


## Where the camera looks: at him, and while the second is held, half way to the place he will come back to, so that all of it is seen.
func looks_at(between: float) -> Vector3:
	var him := hero_at(between)
	if second == null or second.asleep:
		return him
	var s := arts().second
	_stays = move_toward(_stays, 1.0 if s.phase == "cuts" else 0.0, 0.03 if s.phase == "cuts" else 0.02)
	var to := him + (s.centre - him) * 0.42 * smoothstep(0.0, 1.0, _stays)
	return him.lerp(to, (sim as ValeSim).vale().stopped_at(him, to))


var _stays: float = 0.0
var _rings_t: int = 0


## Takes every effect off the picture just drawn: for judging the motion alone (films, --plain).
func motion_only() -> void:
	for f: Dictionary in _fx:
		(f["node"] as Node3D).visible = false
	_shroud.visible = false
	_hush.visible = false
	_bits.visible_instance_count = 0
	impact.visible = false
	stage.visible = false
	if vestiges != null:
		vestiges.visible = false
	if second != null:
		second.visible = false
	if morsels != null:
		morsels.visible = false
	rig._smear_mesh.clear_surfaces()
