class_name PrologueSim
extends ArtsSim
## The prologue, as rules: the road from Pilgrim's Rest and the Hollow Chapel from late day to the morning after. Everything he can
## do is as in the Vale; here are who comes and when, an hour that waits for him, Vester, whom nothing can hurt, and the few things
## there are to use. What happens in which order is Story's.
## A version by itself: nothing in the Vale knows of it. It joins the game only after Keanu has seen it.

const SPOT: Vector3 = Vector3(-0.42, 0.5, -3.9)       # where Vester stands before the door
const SHOVES_AT: float = 2.5                          # nearer than this nobody comes to him
const BARS_WAY: float = 0.78                          # metres round him that are his
const HEARS: float = 27.0
const RUNS: float = 1.55                              # how much faster one goes that has had enough
const ROOM_FOR_STONE: Rect2 = Rect2(-4.6, -2.6, 9.2, 11.4)
const TIED: Array[Vector3] = [Vector3(-6.1, 0.2, 2.1), Vector3(6.1, 0.2, 0.9), Vector3(-6.1, 0.2, 6.2), Vector3(6.1, 0.2, 5.0)]

var tale: Dictionary                                  # data/vale/prologue.json
var story: Story
var talk: Talk
var vester: Vester
var free: bool = false                                # the Vale is open
var hands_off: bool = false                           # nothing he presses does anything
var seated: bool = false
var sat: int = 0                                      # ticks he has been sitting there
var read: Dictionary = {}                             # papers he has read
var has_paper: Dictionary = {"order": true, "warrant": true, "refusal": true}
var entry: String = "-"                               # what Vester wrote: watch, beast, name, or "" for a space; "-": not yet
var his_bell: bool = false                            # Vester's own bell, on his belt
var second_broom: bool = false
var candle_set: bool = false                          # the candle from the stone stands on the step
var broom_at: int = 0                                 # 0 in Vester's hand, 1 left of him, 2 right of him, 3 against the man, 4 on the ground
var chain_down: bool = false
var door_k: float = 0.0                               # how far open: what is seen
var door_to: float = 0.0
var back_k: float = 0.0
var back_to: float = 0.0
var bricks_gone: bool = false
var brick_turned: bool = false
var tin_taken: bool = false
var stone: Dead                                       # the one with the gravestone
var stone_fell: Vector3 = Vector3.INF
var caught: Vector3 = Vector3.INF                     # what its chain has caught on
var _caught_at: Vector3
var slab_k: float = 0.0                               # how far the slab has lifted
var pull_t: int = -1                                  # ticks the hammer has been held back; -1: it is not
var _parts: Dictionary = {}                           # foe id -> "comes", "stays", "runs", "stone"
var _come: Array[Dictionary] = []                     # who is still to be met: {kind, at, hp, damage, part, id, gone}
var _elsewhere: Array[Foe] = []                       # the dead of the rest of the Vale: they wait until it is open
var _ready_now: bool = false
var _last_kept: int = -999
var _rang_t: int = -99


func _init(seed_value: int, owned: Array[String] = []) -> void:
	tale = JSON.parse_string(FileAccess.get_file_as_string("res://data/vale/prologue.json"))
	super(seed_value, owned)
	talk = Talk.new(tale)
	story = Story.new()
	vester = Vester.new()
	vester.id = _next_id
	_next_id += 1
	vester.kind = "warden"
	vester.radius = BARS_WAY - 0.1
	vester.mass = 9.0
	vester.max_hp = 9999.0
	vester.max_poise = 9999.0
	vester.set_at(SPOT, Vector2(0, 1))
	clock = int(tale["clock"]["starts"])
	_ready_now = true
	for one: Dictionary in tale["road"]:
		comes("husk", Vector3(one["at"][0], 0, one["at"][1]), {"hp": float(one["hp"]), "damage": 11.0}, "", 0)
	comes("husk", Vector3(1.6, 0, 52.0), {"hp": 60.0, "damage": 11.0}, "stays", 0)
	_fill()


func _make_terrain(seed_value: int) -> HordeTerrain:
	return PrologueTerrain.new(rules["map"], seed_value)


func ground() -> PrologueTerrain:
	return terrain as PrologueTerrain


# --- who is there -----------------------------------------------------------------------------------------

func _fill() -> void:
	super()
	seated = false
	if not _ready_now:
		return
	_elsewhere.assign(foes.filter(func(f: Foe) -> bool: return Vector2(f.pos.x, f.pos.z).length() > 34.0 and (f.pos.z < 0.0 or absf(f.pos.x) > 24.0)))
	foes.clear()
	if free:
		foes.assign(_elsewhere)
	foes.append(vester)
	_parts.clear()
	stone = null
	for one: Dictionary in _come:
		if not one["gone"]:
			_bring(one)
	_index_foes()


## Someone who is to be met here, now and again after every death, until he has fallen. `rise`: ticks he takes to dig himself out.
func comes(kind: String, at: Vector3, how: Dictionary, part: String, rise: int, awake: bool = false) -> Dead:
	var one := {"kind": kind, "at": at, "how": how, "part": part, "awake": awake, "gone": false, "id": -1}
	_come.append(one)
	return _bring(one, rise)


func _bring(one: Dictionary, rise: int = 0) -> Dead:
	var f := spawn(one["kind"], _open_ground(one["at"])) as Dead
	one["id"] = f.id
	var how: Dictionary = one["how"]
	f.max_hp = float(how["hp"])
	f.hp = f.max_hp
	f.damage = float(how["damage"])
	f.speed = float(how.get("speed", f.speed))
	f.max_poise = float(how.get("poise", f.max_poise))
	f.poise = f.max_poise
	f.rise = rise
	var to := Vector2(pos.x - f.pos.x, pos.z - f.pos.z)
	f.face = to.normalized() if to != Vector2.ZERO else Vector2(0, 1)
	if one["part"] != "":
		_parts[f.id] = one["part"]
	if one["part"] == "stone":
		stone = f
	if one["awake"]:
		if one["part"] == "":
			_parts[f.id] = "comes"
		_to(f, "hunt")
		f.wait = 40 + rng.randi() % 40
	return f


## How many of those who came for him are still up, without the one with the stone and those by the road.
func up() -> int:
	var n := 0
	for f: Foe in foes:
		if not f.dead and _parts.get(f.id, "") == "comes":
			n += 1
	return n


func runs_off(f: Foe) -> void:
	_parts[f.id] = "runs"
	(f as Dead).windup = 0
	_to(f as Dead, "home")


## Everyone who is left has had enough.
func all_run() -> void:
	for f: Foe in foes:
		if _parts.get(f.id, "") == "comes":
			runs_off(f)


func runner() -> Dead:
	for f: Foe in foes:
		if _parts.get(f.id, "") == "runs" and not f.dead:
			return f as Dead
	return null


func _slay(f: Foe, push: Vector3) -> void:
	super(f, push)
	for one: Dictionary in _come:
		if one["id"] == f.id:
			one["gone"] = true
	if f == stone:
		stone_fell = terrain.grounded(f.pos)
		events.append({"e": "stone_down", "pos": f.pos})


func open_the_vale() -> void:
	free = true
	foes.append_array(_elsewhere)
	_elsewhere.clear()


# --- one tick ---------------------------------------------------------------------------------------------

func step(stick: Vector2, cmds: Array) -> void:
	if hands_off:
		stick = Vector2.ZERO
	if seated and stick.length() > 0.3 and sat > 30:
		stands()
	elif seated:
		stick = _to_the_fire()
	super(stick, cmds)
	if phase != "run":
		return
	if seated:
		sat += 1
	_watch_the_spear()
	vester.tick(vale())
	_keep_off()
	story.tick(self)
	var begun := talk.tick(_flat(pos, vester.spot) < HEARS)
	if not begun.is_empty():
		events.append({"e": "said", "by": begun["by"], "say": begun["say"], "pos": vester.spot if begun["by"] == "v" else pos})
	door_k = move_toward(door_k, door_to, 1.0 / 95.0)
	back_k = move_toward(back_k, back_to, 1.0 / 80.0)
	if pull_t >= 0:
		pull_t += 1
		if pull_t > int(tale["bell"]["long"]) * 2:
			_lets_go()
	if his_bell and on_ground and _flat(pos, prev) > 0.02 and t % 41 == 0:
		events.append({"e": "belt_bell", "pos": pos})
	for one: Dead in [lock, stuck, snared, busy_on]:
		if one == vester:
			lock = null if lock == vester else lock
			stuck = null if stuck == vester else stuck
			snared = null if snared == vester else snared
			busy_on = null if busy_on == vester else busy_on


## He cannot walk through him, nor past him while he bars the door, and not further than the watch lets anyone go.
func _keep_off() -> void:
	if not vester.away:
		var d := (pos - vester.spot).slide(Vector3.UP)
		var need := BARS_WAY + float(rules["player"]["radius"])
		if d.length() < need and absf(pos.y - vester.spot.y) < 1.8:
			var out := d.normalized() if d.length() > 0.01 else Vector3.BACK
			pos = vale().travel(pos, out * minf(need - d.length(), 0.14), float(rules["player"]["radius"]), float(rules["player"]["step_up"]))
	if free:
		return
	var may := PrologueTerrain.kept(pos)
	if may != pos:
		pos = vale().travel(pos, may - pos, float(rules["player"]["radius"]), float(rules["player"]["step_up"]))
		if t - _last_kept > 500 and _flat(pos, Vector3.ZERO) > 23.0:
			_last_kept = t
			events.append({"e": "closed"})


func _command(c: Dictionary) -> void:
	var what: String = c.get("do", "")
	match what:
		"answer":
			story.answered(self, int(c.get("n", -1)))
			return
		"read":
			if has_paper.has(c.get("id", "")):
				read[c["id"]] = true
				events.append({"e": "paper", "id": c["id"]})
			return
		"put_away":
			events.append({"e": "put_away"})
			return
		"strike":
			if c.get("on", false):
				if story.may_strike(self) and pull_t < 0:
					pull_t = 0
			elif pull_t >= 0:
				_lets_go()
			return
	if hands_off and what != "":
		return
	if not free and what in ["ultimate", "change", "wait", "travel"]:
		return
	if seated and what in ["light", "heavy", "dash", "jump", "guard", "use", "third"]:
		stands()
		if what == "use":
			return
	super(c)


func _lets_go() -> void:
	var long := pull_t >= int(tale["bell"]["long"])
	pull_t = -1
	story.struck_bell(self, long)


# --- the hour waits ---------------------------------------------------------------------------------------

func _pass_time() -> void:
	if not _ready_now or story.runs or busy():
		super()
		return
	var goes := story.hour_moves(self)            # ticks the hour takes in this one
	if clock in _ends():
		goes = maxi(goes, 1)                      # it may not stand on the very edge of an hour: that would be told again and again
	var from := clock
	var edge := 0
	for e: int in _ends():
		if clock < e:
			edge = e
			break
	clock = maxi(1, mini(clock + goes - 1, edge - 1))
	super()
	if goes == 0:
		clock = from


## What the talk of the night is about: he may not rest while it lasts.
func resting_shut() -> bool:
	return is_night() and not free


# --- nobody hurts him --------------------------------------------------------------------------------------

func _strike(f: Foe, dmg: float, push: Vector3, source: String) -> void:
	if f == vester:
		_turned_aside()
		return
	if f == stone and _on_the_stone(f as Dead):
		dmg *= float(tale["stone"]["through"])
		push = Vector3.ZERO
		var out := (pos - f.pos).slide(Vector3.UP).normalized()
		if t != _rang_t:
			events.append({"e": "on_stone", "pos": f.pos + out * 1.05 + Vector3.UP * 1.4, "dir": out})
		_rang_t = t
	super(f, dmg, push, source)


## While it has the stone before it, that is what a blow from the front meets. It is open when the stone is stuck in the ground.
func _on_the_stone(f: Dead) -> bool:
	return f.state in ["hunt", "windup", "strike"] and f.face.dot(Vector2(pos.x - f.pos.x, pos.z - f.pos.z).normalized()) > 0.25


func _turned_aside() -> void:
	if vester.away:
		return
	vester.meet(pos)
	if vester.struck_t == t:
		return
	vester.struck_t = t
	vester.struck += 1
	var way := (pos - vester.spot).slide(Vector3.UP).normalized()
	events.append({"e": "turned_aside", "pos": vester.spot + way * 0.85 + Vector3.UP * 1.35, "dir": way})
	story.struck(self)


## He has seen it coming: the spear is there before the blow is.
func _watch_the_spear() -> void:
	if vester.away or vester.guard > 20 or not busy_with_a_blow():
		return
	if _flat(pos, vester.spot) < 4.6 and action_face.angle_to((vester.spot - pos).slide(Vector3.UP)) < 0.7:
		vester.meet(pos)


func _shake(f: Dead, much: float) -> void:
	if f != vester:
		super(f, much * (float(tale["stone"]["through"]) if f == stone and _on_the_stone(f) else 1.0))


func _to(f: Dead, state: String) -> void:
	if f != vester:
		super(f, state)


func _notice(f: Dead) -> void:
	if f != vester:
		super(f)


func _gore(f: Dead) -> void:
	if f != vester:
		super(f)


func _carry_foe(f: Foe, by: Vector3, over: float = 0.0) -> bool:
	return true if f == vester else super(f, by, over)


func _pick_lock(at: Vector3, reach: float, ahead: bool) -> Dead:
	var had: Array = _grid.values().filter(func(cell: Array) -> bool: return vester in cell)
	for cell: Array in had:
		cell.erase(vester)
	var out := super(at, reach, ahead)
	for cell: Array in had:
		cell.append(vester)
	return out


# --- what the dead do here ---------------------------------------------------------------------------------

func _think(f: Dead, turns: int) -> Vector2:
	if f == vester:
		return Vector2.ZERO
	match _parts.get(f.id, ""):
		"runs":
			return _runs(f)
		"stays":
			if pos.z < PrologueTerrain.HAND_ON.z - 2.0 and f.state in ["idle", "hunt", "home"] and _flat(f.pos, pos) > 2.4 or f.state == "idle":
				if f.state != "idle" or _flat(f.pos, PrologueTerrain.HAND_ON) > 1.2 or pos.z < PrologueTerrain.HAND_ON.z + 4.0:
					return _by_the_stone(f)
		"stone":
			return _drags(f, turns)
	var go := super(f, turns)
	if not vester.away and _flat(f.pos, vester.spot) < SHOVES_AT and f.state != "broken":
		_shoved(f)
	return go


## It has reached what it was following, or what it had forgotten: it goes no further.
func _by_the_stone(f: Dead) -> Vector2:
	if f.state != "idle":
		_to(f, "idle")
	f.home = f.pos
	var at := PrologueTerrain.HAND_ON + Vector3(-0.95, 0, 0.25)
	var d := Vector2(at.x - f.pos.x, at.z - f.pos.z)
	if d.length() < 0.35:
		f.face = f.face.lerp(Vector2(0.95, -0.25), 0.05).normalized()
		return Vector2.ZERO
	f.face = f.face.lerp(d.normalized(), 0.06).normalized()
	return d.normalized() * f.speed * 0.42


func by_the_stone(f: Foe) -> bool:
	return _parts.get(f.id, "") == "stays" and (f as Dead).state == "idle" and _flat(f.pos, PrologueTerrain.HAND_ON) < 1.35


func _runs(f: Dead) -> Vector2:
	if f.state == "broken" and f.state_t < 60:
		return Vector2.ZERO
	var away := Vector2(f.pos.x - pos.x, f.pos.z - pos.z).normalized()
	var road := (Vector2(0.0, f.pos.z + 9.0) - Vector2(f.pos.x, f.pos.z)).normalized()
	var way := (away * 0.35 + road).normalized()
	f.face = f.face.lerp(way, 0.12).normalized()
	if f.pos.z > 38.0 or _flat(f.pos, pos) > 42.0:
		f.dead = true      # out of sight: nobody sees it go, and nothing falls
		for one: Dictionary in _come:
			if one["id"] == f.id:
				one["gone"] = true
	return way * f.speed * RUNS


## Vester keeps the door. He does not strike: he puts them back where they came from.
func _shoved(f: Dead) -> void:
	if vester.pose not in ["stand", "keep", "shove"] or vester.going() or vester.pose == "shove" and vester.pose_t < 30:
		return
	vester.take("shove", "stand")
	var out := (f.pos - vester.spot).slide(Vector3.UP).normalized()
	vester.face = Vector2(out.x, out.z)
	f.push = out * 13.0
	f.windup = 0
	_to(f, "broken")
	f.state_t = 40
	events.append({"e": "shoved", "pos": f.pos, "dir": out})


## The one with the gravestone. It fights as the bearers of the Vale do, on the end of its chain.
func _drags(f: Dead, turns: int) -> Vector2:
	f.home = f.pos
	var spec: Dictionary = tale["stone"]
	if caught == Vector3.INF and f.hp < f.max_hp * 0.5 and f.state in ["hunt", "recover", "broken"]:
		_caught_at = f.pos
		caught = TIED[0]
		for one: Vector3 in TIED:
			if _flat(one, f.pos) < _flat(caught, f.pos):
				caught = one
		events.append({"e": "caught", "pos": f.pos, "at": caught})
	var go := super._think(f, turns)
	if f.state == "hunt" and f.wait > int(spec["waits"][1]):
		f.wait = int(spec["waits"][1])
	if f.state in ["strike", "windup", "recover"]:
		go = go.limit_length(3.0)
	var next := f.pos + Vector3(go.x, 0, go.y) / 60.0
	if caught != Vector3.INF and _flat(next, _caught_at) > float(spec["tether"]):
		var back := Vector2(_caught_at.x - f.pos.x, _caught_at.z - f.pos.z)
		return back * 0.8 if _flat(f.pos, _caught_at) > float(spec["tether"]) else Vector2.ZERO
	if not ROOM_FOR_STONE.has_point(Vector2(next.x, next.z)):
		var in_ := Vector2(clampf(f.pos.x, ROOM_FOR_STONE.position.x, ROOM_FOR_STONE.end.x), clampf(f.pos.z, ROOM_FOR_STONE.position.y, ROOM_FOR_STONE.end.y))
		return (in_ - Vector2(f.pos.x, f.pos.z)) * 3.0 + Vector2(go.x if in_.x == f.pos.x else 0.0, go.y if in_.y == f.pos.z else 0.0) * 0.6
	return go


func _choose(f: Dead, spec: Dictionary, dist: float) -> Dictionary:
	if f != stone:
		return super(f, spec, dist)
	return super(f, spec.merged({"blows": tale["stone"]["blows"]}, true), dist)


# --- what there is to use ----------------------------------------------------------------------------------

func in_reach() -> Dictionary:
	if hands_off:
		return {}
	var one := story.offers(self)
	if not one.is_empty():
		return one
	var land := ground()
	if story.after("inside") and not brick_turned and pos.distance_to(PrologueTerrain.BRICKS) < 1.9:
		return {"kind": "loose_brick", "index": 0}
	if brick_turned and not bricks_gone and pos.distance_to(PrologueTerrain.BRICKS) < 1.9:
		return {"kind": "bricks", "index": 0}
	if bricks_gone and not tin_taken and land.in_loft(pos) and _flat(pos, TIN) < 1.7:
		return {"kind": "tin", "index": 0}
	var here := super()
	if not free and here.get("kind", "") in ["gate"]:
		return {}
	return here


const TIN: Vector3 = Vector3(-10.0, 4.6, -20.6)


func _use() -> void:
	if phase != "run" or busy() or not on_ground:
		return
	var here := in_reach()
	match here.get("kind", ""):
		"sit":
			seated = true
			sat = 0
			vel = Vector3.ZERO
			events.append({"e": "sat", "pos": pos})
		"vester", "bell_rim", "thumb":
			story.used(self, here["kind"])
		"loose_brick":
			brick_turned = true
			events.append({"e": "brick", "pos": PrologueTerrain.BRICKS + Vector3.UP})
		"bricks":
			bricks_gone = true
			PrologueTerrain.swing(ground().bricks, true)
			events.append({"e": "bricks_down", "pos": PrologueTerrain.BRICKS + Vector3.UP})
		"tin":
			tin_taken = true
			for r: Dictionary in _bag.duplicate():
				if r["id"] == "nail":
					_bag.erase(r)
					var relic := r.duplicate()
					relic.merge({"bound": true, "chest": -1, "text": tale["nail"]["text"]}, true)
					relics.append(relic)
					_rebuild()
					events.append({"e": "nail", "pos": pos, "relic": relic})
		"bell" when not free:      # it keeps the place and closes wounds; there is no sitting down here tonight
			if resting_shut():
				events.append({"e": "not_over"})
				return
			if hunted():
				events.append({"e": "no_rest"})
				return
			last_bell = here["index"]
			terrain.bells[here["index"]]["done"] = true
			hp = max_hp
			stamina = max_stamina()
			flasks = max_flasks()
			events.append({"e": "bell_keeps", "pos": terrain.bells[here["index"]]["pos"]})
		_:
			super()


func has_nail() -> bool:
	return relics.any(func(r: Dictionary) -> bool: return r["id"] == "nail")


## Nothing of his is lost here: whatever had fallen stays fallen, and he keeps what he has.
func _drop() -> void:
	if free:
		super()


func _wake() -> void:
	super()
	if not free:
		clock = clampi(clock, 1, _ends()[3] - 1)
		become(wants_beast())
		story.woke(self)


# --- sitting down -----------------------------------------------------------------------------------------

func _to_the_fire() -> Vector2:
	var d := (PrologueTerrain.HEARTH - pos).slide(Vector3.UP)
	if d.length() < 0.12:
		facing = facing.slerp(Vector3(-0.25, 0, 1).normalized(), 0.08).normalized()
		return Vector2.ZERO
	var a := deg_to_rad(yaw)      # as the stick would have to be held to go there
	var way := d.normalized() * clampf(d.length() * 0.8, 0.16, 0.42)
	return Vector2(way.dot(Vector3(cos(a), 0, -sin(a))), way.dot(Vector3(-sin(a), 0, -cos(a))))


func by_the_fire() -> bool:
	return seated and _flat(pos, PrologueTerrain.HEARTH) < 0.3


func stands() -> void:
	seated = false
	events.append({"e": "stood", "pos": pos})


func _hurt(amount: float, from: Vector3, source: String) -> bool:
	if hands_off:
		return false
	if seated:
		stands()
	return super(amount, from, source)


func state_string() -> String:
	return super() + " stage=%s/%d entry=%s door=%.2f vester=%s/%d %s" % [story.stage, story.t, entry, door_k, vester.pose, vester.pose_t, str(vester.spot)]
