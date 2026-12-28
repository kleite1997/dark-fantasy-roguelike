class_name ArtsView
extends KnightsView
## Shows the arts: which pose the body is in, what each stroke leaves behind it, and how strong the impact is. It reads all of
## it from the art (Art, ArtBlow); there is nothing here about any one of them.

const LOOKS_ON: int = 4            # ticks ahead that he sees the wall his pole is about to meet
const DRAWS: float = 0.16          # metres a tick the pole runs back through his hands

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


func _move_now() -> String:
	return String(art().pose) if art() != null else super()


func _smearing() -> bool:
	var one := art()
	if one == null:
		return super()
	var from: Vector2i = ArtPoses.STROKES.get(one.pose, Vector2i(-2, -1))
	return sim.action_t >= from.x and sim.action_t <= from.y


func _burning() -> float:
	var one := art()
	if one == null or one.blows.is_empty():
		return super()
	var b := one.blows[0]
	return maxf(super(), 0.22 * b.weight * smoothstep(0.0, b.first, sim.action_t) * (1.0 - smoothstep(b.last + 4.0, b.last + 24.0, sim.action_t)))


func _dress() -> void:
	super()
	var one := art()
	var runs := one != null and one.four and one.pose == &""
	(hound as ArtsWolf).charges = runs
	if runs:   # an art carries him; his legs must know how fast, or they would run on the spot while he slides
		rig.set("going", (sim.pos - sim.prev).slide(Vector3.UP) * 60.0)
	if runs and sim.t % 2 == 0:   # it throws the ground behind it
		_dust(sim.pos - sim.action_face * 0.5, 2, Color(0.13, 0.115, 0.125), 4.0)
	if one != null and one.pose != &"":
		var pose := rig.moves[String(one.pose)] as ArtPose
		var were := {}
		for i: int in 2:
			were["fl" if i == 0 else "fr"] = rig.get("gait").feet[i].at
		pose.stand(rig.global_transform, maxf(0.0, _move_tick() - _behind), were)
		var holds := rig == man or WolfReeve.FORKED.has(String(one.pose))   # an empty hand has no pole to draw in
		pose.short = move_toward(pose.short if sim.action_t > 1 else 0.0, _in_the_way(pose), DRAWS) if holds else 0.0


## Metres of the pole that would be inside a wall, now or in a moment. He draws it in instead.
func _in_the_way(pose: ArtPose) -> float:
	var held := pose.short
	pose.short = 0.0
	var most := 0.0
	for ahead: int in LOOKS_ON:
		var p := pose.at(float(sim.action_t + ahead))
		var way := (rig.global_basis * (p["way" if p.has("way") else "aim"] as Vector3)).slide(Vector3.UP)
		var hand := sim.pos + (rig.global_basis * (p["hr"] as Vector3)).slide(Vector3.UP)
		var tip: float = (HeroReeve.FORK if rig == man else WolfReeve.POINTS) + float(p["slip" if p.has("slip") else "out"]) + 0.1
		most = maxf(most, way.length() * tip * (1.0 - (sim as ValeSim).vale().stopped_at(hand, hand + way * tip)))
	pose.short = held
	return most


## What strikes. If it is not the fork, it is all that is between its two hands.
func _iron() -> Array:
	var one := art()
	if one == null or not rig is WolfReeve or one.blows.is_empty() or WolfReeve.FORKED.has(String(one.pose)):
		return super()
	return ["_r", "_l"].map(func(s: String) -> Vector3: return (rig._parts["fist" + s] as Node3D).global_transform * Vector3(0, -0.30, 0.06))


func tell(events: Array[Dictionary]) -> int:
	if events.any(func(e: Dictionary) -> bool: return e["e"] == "art_blow" and e["hit"]):   # one mark at a time, as with his other great blows
		events = events.filter(func(e: Dictionary) -> bool: return e["e"] != "broken")
	var hold := super(events)
	for e: Dictionary in events:
		if e["e"] == "art_blow":
			hold = maxi(hold, _show_blow(e, events))
		elif e["e"] == "broke_off":
			_embers(e["pos"] + Vector3.UP * 1.3, 8, 7.0)
	return hold


func _show_blow(e: Dictionary, events: Array[Dictionary]) -> int:
	var b: ArtBlow = e["blow"]
	var dir: Vector3 = e["dir"]
	var at: Vector3 = e["pos"]
	var heavy := b.weight >= 3
	if e["opens"]:
		match b.mark:
			ArtBlow.Mark.ARC:
				if b.shape == ArtBlow.Shape.SWEEP:
					var mid := deg_to_rad((b.from_deg + b.to_deg) * 0.5)
					_hung(at + Vector3.UP * 0.5, dir.rotated(Vector3.UP, mid), b.reach, deg_to_rad(absf(b.to_deg - b.from_deg)), heavy or b.weight > 1, b.tilt if b.tilt != 0.0 else 0.2 * signf(b.to_deg - b.from_deg))
			ArtBlow.Mark.DOWN:
				_hung(at + Vector3.UP * 0.7, dir, b.reach, 1.9, true, b.tilt)
			ArtBlow.Mark.CRACK:
				_hung(at + Vector3.UP * 0.8, dir, b.reach, 2.0, true, 1.45)
			ArtBlow.Mark.WAVE:
				_rings.append({"at": at + dir * maxf(0.0, b.ahead * (sim as ValeSim).vale().stopped_at(at, at + dir * b.ahead) - 0.1), "blow": b, "art": e["id"], "t": 0})
	var struck := at + dir * minf(2.0, b.reach * 0.6) + Vector3.UP
	if e["opens"] and b.mark in [ArtBlow.Mark.CRACK, ArtBlow.Mark.DOWN]:   # it goes into the ground, hit or not
		var down := at + dir * b.reach * 0.62
		if (sim as ValeSim).vale().stopped_at(at, down) >= 1.0:
			_slabs(sim.terrain.grounded(down), 6 + 4 * int(heavy))
			_dust(down, 8, Color(0.13, 0.115, 0.125), 6.0)
		shake = maxf(shake, 0.12 * b.weight)
	if not e["hit"]:
		return 0
	for h: Dictionary in events:
		if h["e"] == "hit":
			struck = h["pos"] + Vector3.UP * 0.4 if h["pos"].y < at.y + 0.6 else h["pos"]
			break
	_embers(struck, 3 + 3 * mini(int(e["n"]), 4), 7.0)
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
				_slabs(sim.terrain.grounded(to), 2)


var _rings_t: int = 0
