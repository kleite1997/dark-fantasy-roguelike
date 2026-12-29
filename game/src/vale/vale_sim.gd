class_name ValeSim
extends HordeSim
## The Vale as pure rules: one open region, a few dangerous dead, and blows she throws herself.
## Movement, the ultimate and the skill tree come from HordeSim; here are stamina, light and heavy blows, stances,
## perfect dodges, foes that think and warn, bells to rest at, relics, and the way to the Sexton.
## The world lasts (Keanu, 2026-12-26: "Dark souls mas o loot fica no local onde morremos"). What she carries falls
## where she dies and waits there; `rules.death` says what falls and what a second death costs. See `keep` and `recall`.

const RULES: String = "res://data/vale/rules.json"
const TREE: String = "res://data/vale/skill_tree.json"

class Dead:
	extends HordeSim.Foe
	var home: Vector3
	var state: String = "idle"   # idle, hunt, windup, strike, recover, parried, broken, home
	var state_t: int = 0
	var wait: int = 0            # ticks before it dares again
	var blow: Dictionary = {}
	var landed: bool = false
	var stays: int = 0           # ticks it stands open after its blow was turned aside
	var poise: float = 0.0
	var max_poise: float = 1.0
	var side: float = 1.0
	var warden_of: String = ""
	var called: bool = false
	var shut: bool = false       # stone stands between them and him
	var before: Vector3          # where they were when that was last looked at
	var cowed: int = 0           # FoeMind: ticks it gives ground
	var startled: int = 0        # the tick on which it took fright
	var menace: int = 0          # and ticks of a threat that is not a blow
	var parried: int = 0         # and times he has turned its blow aside
	var role: String = ""        # FoeCircle: its part in the fight, "" when it is alone with him
	var place: Vector2 = Vector2.INF   # and where that wants it: an angle round him, and metres
	var ward: Vector3            # whom it stands before
	var fades: int = 0           # ticks it gets away after its blow
	var eager: int = 0           # ticks in which it may break in, because he has left himself open
	var worn: float = 0.0        # FoeWays: what the lid has taken so far
	var wear: int = 0            # and how much is left of it: 0 whole, 1 split, 2 half gone
	var gap: int = 0             # ticks it stands knocked aside
	var brace: int = 0           # ticks it is set down on the ground, he behind it
	var braces: int = 0          # ticks until it may be set down again
	var out: int = 0             # ticks her candles stay dark

var minds: FoeMind             # null: as they were before they had any (--old-minds)
var tree: HordeTree
var stamina: float = 100.0
var stamina_rest: int = 0
var flasks: int = 0
var heal_t: int = 0
var combo: int = 0
var combo_t: int = 0
var since_dash: int = 999
var perfects: int = 0
var turn_t: int = 0                   # ticks left of a change of body: nothing can hurt him, his hands are not his own
var turn_len: int = 90
var clock: int = 0                    # ticks into the cycle: day, dusk, night, dawn
var lock: Dead
var relics: Array[Dictionary] = []
var found: Array[String] = []        # places seen
var slain_wardens: Array[String] = []
var boss_slain: bool = false
var last_bell: int = 0
var deaths: int = 0
var here_name: String = ""
var _down_t: int = 0
var _want: String = ""
var _want_t: int = 0
var _bag: Array = []                 # relics not found yet
var pile: Dictionary = {}            # what she dropped: {pos, embers, relics}; empty when nothing waits


func _init(seed_value: int, owned: Array[String] = []) -> void:
	super(seed_value)
	tree = HordeTree.new(TREE)
	for key: String in ["stamina", "poise", "flask"]:
		stats[key] = 0.0
	tree.owned = owned.duplicate()
	_bag = (rules["relics"] as Array).duplicate()
	_rebuild()
	if rules.has("minds"):
		minds = FoeMind.new(rules["minds"])
	clock = int(float(rules["hours"]["first"]) * 60.0)
	pos = terrain.grounded(Vector3(0, 0, 90))
	prev = pos
	found.append("rest")
	here_name = "rest"
	terrain.bells[0]["done"] = true
	_fill()


func vale() -> ValeTerrain:
	return terrain as ValeTerrain


func _rules_path() -> String:
	return RULES


func _make_terrain(seed_value: int) -> HordeTerrain:
	return ValeTerrain.new(rules["map"], seed_value)


## Everything owned, added up again from nothing: nodes of the tree, then relics.
func _rebuild() -> void:
	nodes = tree.owned
	for key: String in stats:
		stats[key] = 0.0 if key in ["max_hp", "regen", "crit", "stamina", "poise", "flask"] else 1.0
	var gifts: Array = []
	for id: String in nodes:
		gifts.append(tree.node(id).get("stats", {}))
	for r: Dictionary in relics:
		gifts.append(r["stats"])  # worn from the moment it is found, but only safe once a bell has rung over it
	for g: Dictionary in gifts:
		for s: String in g:
			stats[s] += float(g[s])
	max_hp = float(rules["player"]["hp"]) + stats["max_hp"]
	hp = minf(hp, max_hp)


# --- day and night --------------------------------------------------------------------------------

## When each part of the cycle ends, in ticks: day, dusk, night, dawn.
func _ends() -> Array[int]:
	var out: Array[int] = []
	var sum := 0
	for part: String in ["day", "dusk", "night", "dawn"]:
		sum += int(float(rules["hours"][part]) * 60.0)
		out.append(sum)
	return out


## "day", "dusk", "night" or "dawn".
func hour() -> String:
	var ends := _ends()
	return "day" if clock < ends[0] else "dusk" if clock < ends[1] else "night" if clock < ends[2] else "dawn"


## From nightfall to dawn. This alone decides which body he has.
func is_night() -> bool:
	return hour() == "night"


## 0 by day, 1 by night, moving through dusk and dawn.
func night_k() -> float:
	var ends := _ends()
	return smoothstep(float(ends[0]), float(ends[1]), clock) if clock < ends[2] else 1.0 - smoothstep(float(ends[2]), float(ends[3]), clock)


## Seconds until the next nightfall or dawn.
func until_turn() -> float:
	var ends := _ends()
	return (ends[1] - clock if clock < ends[1] else ends[2] - clock if clock < ends[2] else ends[3] - clock + ends[1]) / 60.0


## Time stands still during the ultimate, so nightfall never cuts it short.
func _pass_time() -> void:
	if busy():
		return
	var before := hour()
	clock = (clock + 1) % _ends()[3]
	var now := hour()
	if now != before and now != "day":
		events.append({"e": "nightfall" if now == "night" else now, "pos": pos, "waited": false})


## Sitting at a bell until the light changes.
func _wait_for_turn() -> void:
	var ends := _ends()
	var night := is_night()
	clock = 0 if night or clock >= ends[2] else ends[1]
	events.append({"e": "dawn" if clock == 0 else "nightfall", "pos": pos, "waited": true})


## Starts a change of body. What it means is up to whoever calls it. False if he is in the middle of the ultimate.
func begin_turn(ticks: int = 90) -> bool:
	if busy() or phase == "dead":
		return false
	turn_len = maxi(1, ticks)
	turn_t = turn_len
	action = ""
	dash_t = 0
	heal_t = 0
	combo = 0
	_want = ""
	events.append({"e": "turning", "pos": pos, "ticks": turn_len})
	return true


## He can walk again in the last third.
func held_by_turn() -> bool:
	return turn_t > turn_len / 3


func set_hour(what: String) -> void:
	var ends := _ends()
	clock = {"day": int(ends[0] * 0.3), "dusk": ends[0] - 30, "last_light": int(lerpf(ends[0], ends[1], 0.45)), "night": ends[1] + 60, "dawn": int(lerpf(ends[2], ends[3], 0.75))}.get(what, clock)


func max_stamina() -> float:
	return float(rules["player"]["stamina"]) + stats["stamina"]


func max_flasks() -> int:
	return int(rules["player"]["flask"]["count"]) + int(stats["flask"])


## Rested: whole again, and the dead are back. Wardens and the Sexton stay down once they fall.
func _fill() -> void:
	hp = max_hp
	stamina = max_stamina()
	flasks = max_flasks()
	_breath_used = false
	heal_t = 0
	hurt_t = 0
	action = ""
	dash_t = 0
	turn_t = 0
	dark_t = 0
	vel = Vector3.ZERO
	_want = ""
	lock = null
	foes.clear()
	zones.clear()
	if minds != null:
		minds.forget()
	if not boss_slain:
		boss = null
		boss_called = false
	var r := RandomNumberGenerator.new()
	r.seed = rng.seed + 77
	for p: Dictionary in vale().places:
		for kind: String in p["foes"]:
			if kind == "warden" and p["id"] in slain_wardens:
				continue
			for i: int in int(p["foes"][kind]):
				var far: float = float(p["r"]) * sqrt(r.randf_range(0.05, 0.8)) if kind != "warden" else 3.0
				var a := r.randf() * TAU
				var f := spawn(kind, _open_ground(Vector3(p["at"].x + cos(a) * far, 0, p["at"].y + sin(a) * far))) as Dead
				if kind == "warden":
					f.warden_of = p["id"]
	var most := terrain.half - 14.0
	var roam: Dictionary = rules["map"]["wanderers"]
	for kind: String in roam:
		for i: int in int(roam[kind]):
			var at := Vector3(r.randf_range(-most, most), 0, r.randf_range(-most, most))
			if vale().place_at(at).is_empty() and _bells_far(at):
				spawn(kind, _open_ground(at))
	_index_foes()


func _bells_far(at: Vector3) -> bool:
	for b: Dictionary in terrain.bells:
		if _flat(at, b["pos"]) < 15.0:
			return false
	return at.z < 62.0 or absf(at.x) > 25.0


func _open_ground(at: Vector3) -> Vector3:
	var p := terrain.grounded(at)
	for i: int in 4:
		p = terrain.push_out(p, 0.9, 0.3, false)
	p = terrain.grounded(p)
	if vale().fits(p, 0.9, 0.3):
		return p
	for ring: int in range(1, 25):   # pushed from one wall into the next: the nearest place where there is really room
		for i: int in 16:
			var q := terrain.grounded(at + Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 16.0) * ring * 0.6)
			if vale().fits(q, 0.9, 0.3):
				return q
	return p


func spawn(kind: String, at: Vector3) -> Foe:
	var spec: Dictionary = rules["foes"][kind]
	var f := Dead.new()
	f.id = _next_id
	_next_id += 1
	f.kind = kind
	f.pos = at
	f.prev = at
	f.home = at
	f.max_hp = float(spec["hp"])
	f.hp = f.max_hp
	f.damage = float(spec["damage"])
	f.speed = float(spec["speed"]) * rng.randf_range(0.93, 1.07)
	f.radius = float(spec["radius"])
	f.mass = float(spec["mass"])
	f.xp = int(spec["xp"])
	f.max_poise = float(spec["poise"])
	f.poise = f.max_poise
	f.walk = rng.randf() * TAU
	f.face = Vector2.RIGHT.rotated(rng.randf() * TAU)
	f.side = 1.0 if rng.randf() < 0.5 else -1.0
	f.rise = 0
	foes.append(f)
	return f


# --- one tick -------------------------------------------------------------------------------------

func step(stick: Vector2, cmds: Array) -> void:
	for c: Variant in cmds:
		if c is Dictionary:
			_command(c)
	if phase == "dead":
		_down_t += 1
		if _down_t >= int(rules["wake_after"]):
			_wake()
	if phase != "run":
		return
	t += 1
	prev = pos
	_pass_time()
	_breathe()
	if turn_t > 0:
		turn_t -= 1
		_want = ""
	_move(Vector2.ZERO if held_by_turn() else stick.limit_length(1.0))
	_act()
	_wants(stick)
	_index_foes()
	_foes_step()
	_zones_step()
	_gems_step()
	_pick_up_pile()
	_wander()


func _command(c: Dictionary) -> void:
	if held_by_turn() and c.get("do", "") in ["light", "heavy", "dash", "heal", "jump", "ultimate", "use"]:
		return
	match c.get("do", ""):
		"light", "heavy", "dash", "heal":
			_want = c["do"]
			_want_t = 14
		"lock":
			_lock()
		"buy":
			if phase == "rest" and tree.buy(str(c.get("id", ""))):
				_rebuild()
				hp = max_hp
				stamina = max_stamina()
				flasks = max_flasks()
		"refund":
			if phase == "rest":
				tree.refund()
				_rebuild()
				flasks = max_flasks()
		"leave":
			if phase == "rest":
				phase = "run"
		"wait":
			if phase == "rest":
				_wait_for_turn()
		"travel":
			var n := int(c.get("bell", 0))
			if phase == "rest" and n >= 0 and n < terrain.bells.size() and terrain.bells[n]["done"]:
				_stand_at(n)
				phase = "run"
				events.append({"e": "travelled", "pos": pos})
		_:
			super(c)


func _stand_at(bell: int) -> void:
	last_bell = bell
	pos = _open_ground(terrain.bells[bell]["pos"] + Vector3(0, 0, 2.6))
	prev = pos
	_sound = pos
	vel = Vector3.ZERO


## What falls with her. A pile still waiting from the last time is lost: its embers for good, its relics go back to where
## she found them.
func _drop() -> void:
	var law: Dictionary = rules["death"]
	if not pile.is_empty() and law["second_death_loses_pile"]:
		for r: Dictionary in pile["relics"]:
			terrain.reliquaries[int(r["chest"])]["done"] = false
			_bag.append(_plain(r))
		events.append({"e": "pile_lost", "pos": pile["pos"]})
		pile = {}
	var falls: Array = relics.filter(func(r: Dictionary) -> bool: return law["drops_unbound_relics"] and not r["bound"])
	var embers := tree.embers if law["drops_embers"] else 0
	if falls.is_empty() and embers == 0:
		return
	relics = relics.filter(func(r: Dictionary) -> bool: return r not in falls)
	tree.embers -= embers
	if not pile.is_empty():
		embers += int(pile["embers"])
		falls = falls + (pile["relics"] as Array)
	pile = {"pos": Vector3(pos.x, terrain.floor_at(pos, pos.y, 0.2), pos.z), "embers": embers, "relics": falls}
	_rebuild()
	events.append({"e": "dropped", "pos": pile["pos"]})


func _pick_up_pile() -> void:
	if phase != "run" or pile.is_empty() or pos.distance_to(pile["pos"]) > 1.7:
		return
	tree.embers += int(pile["embers"])
	for r: Dictionary in pile["relics"]:
		relics.append(r)
	events.append({"e": "recovered", "pos": pile["pos"], "embers": pile["embers"], "relics": (pile["relics"] as Array).size()})
	pile = {}
	_rebuild()


static func _plain(relic: Dictionary) -> Dictionary:
	var r := relic.duplicate()
	r.erase("bound")
	r.erase("chest")
	return r


func _wake() -> void:
	_down_t = 0
	deaths += 1
	phase = "run"
	_fill()
	_stand_at(last_bell)
	iframes = 60
	events.append({"e": "woke", "pos": pos})


func hunted() -> bool:
	for f: Foe in around(pos, 24.0):
		if (f as Dead).state not in ["idle", "home"]:
			return true
	return false


# --- Seris ----------------------------------------------------------------------------------------

func _breathe() -> void:
	since_dash += 1
	combo_t = maxi(0, combo_t - 1)
	if combo_t == 0 and action == "":
		combo = 0
	stamina_rest = maxi(0, stamina_rest - 1)
	if stamina_rest == 0 and action == "":
		stamina = minf(max_stamina(), stamina + float(rules["player"]["stamina_per_second"]) / 60.0)
	if heal_t > 0:
		heal_t += 1
		var flask: Dictionary = rules["player"]["flask"]
		if heal_t == int(flask["at"]):
			hp = minf(max_hp, hp + float(flask["heal"]))
			events.append({"e": "healed", "pos": pos})
		if heal_t >= int(flask["length"]):
			heal_t = 0
	if lock != null and (lock.dead or _flat(lock.pos, pos) > 24.0):
		var last := lock.pos
		var fell := lock.dead
		lock = null
		if fell:  # the next one, if the fight goes on
			lock = _pick_lock(last, 11.0, false)


func _spend(much: float) -> void:
	stamina = maxf(-20.0, stamina - much)
	stamina_rest = int(rules["player"]["stamina_pause"])


## A blow of his has begun and not landed yet: this is what they can see coming.
func busy_with_a_blow() -> bool:
	return action != "" and action_t < action_hit


func is_beast() -> bool:
	return false


func _swinging() -> bool:
	return action in ["attack", "heavy_attack"]


## How much longer the step of a blow is for whoever is `gap` metres before him.
func _fits(_gap: float) -> float:
	return 1.0


func _move(stick: Vector2) -> void:
	var held := facing
	if _swinging():
		stick *= 0.12
	elif heal_t > 0:
		stick *= 0.4
	elif t % 6 == 0 or _pace == 0.0:
		_pace = float(rules["player"]["fight_pace"]) if hunted() else 1.0
	stick *= _pace
	var spec := _blow_spec()
	if _swinging() and action_t < action_hit and action_t >= action_hit - 8:
		var gap := INF
		for f: Foe in around(pos + action_face * 1.0, 2.4):
			gap = minf(gap, _flat(f.pos, pos) - f.radius)
		if gap > 1.25:
			_carry_him(action_face * float(spec["lunge"]) * _fits(gap) / 60.0)
	super(stick)
	_step_clear()
	if _swinging():
		facing = held


var _pace: float = 1.0


# --- bodies and stone ------------------------------------------------------------------------------
# Whoever moves, moves through ValeTerrain.travel. Nothing else may write a position, but for putting someone somewhere new.

## Where he takes up room besides the middle: [metres ahead, radius]. A body on four legs is longer than it is wide.
func _length() -> Array[Vector2]:
	return []


func _go(by: Vector3, r: float, step: float) -> void:
	var from := pos
	pos = vale().travel(pos, by, r, step, on_ground)
	_make_room(step)
	var went := Vector2(pos.x - from.x, pos.z - from.z)
	var meant := Vector2(by.x, by.z).length()
	if meant > 0.0 and went.length() < meant * 0.35:   # stone takes the speed as well, or his legs go on running into it
		var speed := went / meant * Vector2(vel.x, vel.z).length()
		vel = Vector3(speed.x, vel.y, speed.y)


var _sound: Vector3 = Vector3.INF   # the last place he stood free


## A step down can bring the side of something within reach that was underfoot a moment ago.
func _step_clear() -> void:
	var body := float(rules["player"]["radius"]) - 0.03   # as wide as he walks: a crack that took him in and did not let him go again swallowed him for good
	if not vale().fits(pos, body, float(rules["player"]["step_up"])):
		pos = vale().push_out(pos, float(rules["player"]["radius"]), float(rules["player"]["step_up"]), false)
		if not vale().fits(pos, body, float(rules["player"]["step_up"])) and _sound.distance_to(pos) < 1.5:   # fallen into a crack too narrow for him: he stays on its lip
			pos = _sound
			vel.y = 0.0
			on_ground = true
			if absf(terrain.floor_at(_sound, _sound.y, 0.1) - _sound.y) > 0.12:   # with nothing under it he slides off to the side, a little each tick: nobody should see him jump there
				var off := _nearest_free(_sound, body) - _sound
				var aside := _sound + Vector3(off.x, 0, off.z).limit_length(0.1)
				if vale().fits(aside, body, float(rules["player"]["step_up"])):
					pos = aside
					_sound = pos
			return
		if not vale().fits(pos, body, float(rules["player"]["step_up"])):
			pos = _nearest_free(pos, body)
	_sound = pos


## Metres that end of him is higher than his middle now.
func _tips(_end: float) -> float:
	return 0.0


## Somewhere close by where he fits, for when he is in stone and nobody knows how he came there: an old save, for one.
func _nearest_free(p: Vector3, body: float) -> Vector3:
	for ring: int in range(1, 13):
		for i: int in 16:
			var at := p + Vector3(ring * 0.25, 0, 0).rotated(Vector3.UP, TAU * i / 16.0)
			at.y = terrain.floor_at(at, p.y, float(rules["player"]["step_up"]))
			if absf(at.y - p.y) < 1.5 and vale().fits(at, body, float(rules["player"]["step_up"])):
				return at
	return p


## His ends out of the walls, taking the rest of him along. His middle has the last word.
func _make_room(step: float) -> void:
	for part: Vector2 in _length():
		var end := pos + facing * part.x
		var under := step + _tips(part.x)
		var free := vale().push_out(end, part.y, under, false)
		if not vale().fits(free, part.y - 0.02, under):   # a crack too narrow for that end: back the way it came
			free = end - facing * signf(part.x) * 0.25
		if not free.is_equal_approx(end):
			var by := (free - end).limit_length(0.03 if turn_t > 0 else 0.09 if action != "" else 0.25)   # while his body changes, nobody should see him slide
			pos = vale().travel(pos, by, float(rules["player"]["radius"]), step, false)


## A move that carries him: walls and slopes hold as they do when he walks, and a ledge lets him fall.
func _carry_him(by: Vector3) -> void:
	var p: Dictionary = rules["player"]
	pos = vale().travel(pos, by, float(p["radius"]), float(p["step_up"]))
	_make_room(float(p["step_up"]))
	var ground := terrain.floor_at(pos, pos.y, float(p["step_up"]))
	if ground > pos.y - 0.45:
		pos.y = ground
	_step_clear()


## The same for one of the dead who is dragged, thrown or lifted. Returns false when stone kept them from getting there.
func _carry_foe(f: Foe, by: Vector3, over: float = 0.0) -> bool:
	var want := f.pos + Vector3(by.x, 0, by.z)
	var at := vale().travel(Vector3(f.pos.x, terrain.floor_at(f.pos, f.pos.y, 0.7), f.pos.z), by, f.radius * 0.8, 0.7)
	f.pos = Vector3(at.x, terrain.floor_at(at, at.y, 0.7) + over, at.z)
	return _flat(f.pos, want) < 0.25


## Whether a blow from there gets to them, or stone stands between. A big body is reached if either side of it shows.
func _reaches(from: Vector3, f: Foe) -> bool:
	return _open_way(from, f.pos, f.radius)


func _open_way(from: Vector3, to: Vector3, wide: float) -> bool:
	if vale().clear(from, to):
		return true
	var side := (to - from).slide(Vector3.UP).normalized().cross(Vector3.UP) * wide * 0.7
	return vale().clear(from, to + side) or vale().clear(from, to - side)


## Where a blow's iron meets stone, if it does: sparks and a sound, so he knows why nobody behind it was hurt.
func _scrape(reach: float, half_arc: float) -> void:
	for a: float in [0.0, -0.5, 0.5, -1.0, 1.0]:
		var way := action_face.rotated(Vector3.UP, a * half_arc)
		var at := vale().stopped_at(pos, pos + way * reach)
		if at < 1.0:
			events.append({"e": "stone", "pos": pos + way * reach * at + Vector3.UP * ValeTerrain.CHEST, "dir": -way})
			return


## Everyone a blow from here can touch.
func struck(at: Vector3, r: float) -> Array[Foe]:
	return around(at, r).filter(func(f: Foe) -> bool: return _reaches(at, f))


## The rite is not a blade: it goes through stone. Everything else that bursts does not.
func _blast(at: Vector3, r: float, dmg: float, knock: float, source: String) -> void:
	if source == "rite":
		super(at, r, dmg, knock, source)
		return
	for f: Foe in struck(at, r + 1.7):
		if _flat(f.pos, at) <= r + f.radius:
			_strike(f, dmg, (f.pos - at).slide(Vector3.UP).normalized() * knock, source)


## A slam shakes the ground, but not on the other side of a wall.
func _zones_step() -> void:
	for z: Dictionary in zones:
		if z["t"] + 1 == z["len"] and _flat(pos, z["pos"]) < z["r"] and not _open_way(z["pos"], pos, 0.4):
			z["shielded"] = true
	super()


func _blow_spec() -> Dictionary:
	return rules["player"]["heavy" if action == "heavy_attack" else "light"]


func _wants(stick: Vector2) -> void:
	if _want == "":
		return
	_want_t -= 1
	var done := _want_t <= 0
	match _want:
		"light", "heavy":
			done = _swing_at(_want == "heavy", stick) or done
		"dash":
			var free := action == "" or _swinging() and (action_t < mini(action_hit, 10) or action_t > action_hit + 3)
			if free and dash_wait <= 0 and stamina > 0.0 and not busy():
				if stick.length() < 0.2:  # no direction: away from the danger, as she faces it
					facing = -facing if lock != null else facing
				else:
					facing = stick_to_world(stick).normalized()
				heal_t = 0
				_dash()
				_spend(float(rules["player"]["dash"]["stamina"]))
				since_dash = 0
				done = true
		"heal":
			if flasks <= 0 or hp >= max_hp:
				done = true
			elif action == "" and heal_t == 0 and dash_t == 0 and on_ground and dark_t <= 0:
				flasks -= 1
				heal_t = 1
				events.append({"e": "drink", "pos": pos})
				done = true
	if done:
		_want = ""


func _swing_at(heavy: bool, stick: Vector2) -> bool:
	if busy() or dash_t > 3 or heal_t > 0 or stamina <= 0.0:
		return false
	if action != "" and not (_swinging() and action_t >= int(_blow_spec()["next"])):
		return false
	var spec: Dictionary = rules["player"]["heavy" if heavy else "light"]
	combo = 0 if heavy else combo % 3 + 1
	combo_t = 60
	action_face = _aim(stick)
	facing = action_face
	_start("heavy_attack" if heavy else "attack", int(spec["length"]), int(spec["hit"]))
	_spend(float(spec["stamina"]))
	return true


## Where a blow goes: at the locked foe, else where she is pushing, bent towards someone standing there.
func _aim(stick: Vector2) -> Vector3:
	if lock != null and not lock.dead:
		return _dir_to(lock)
	var want := stick_to_world(stick).normalized() if stick.length() > 0.2 else facing
	var best := want
	var least := INF
	for f: Foe in around(pos, 5.5):
		var to := _dir_to(f)
		var off := absf(want.signed_angle_to(to, Vector3.UP))
		var cost := _flat(f.pos, pos) + off * 2.2
		if off < 1.25 and cost < least:
			least = cost
			best = to
	return best


func scythe_reach() -> float:
	return float(rules["player"]["light"]["reach"]) * stats["area"] * stats["scythe_area"]


func _reap(heavy: bool) -> void:
	var spec: Dictionary = rules["player"]["heavy" if heavy else "light"]
	var third := not heavy and combo == 3
	var around_all := third and has("third_swing")
	var reach: float = float(spec["reach"]) * stats["area"] * stats["scythe_area"]
	var arc := TAU if around_all else deg_to_rad(float(spec["arc"]))
	var dmg: float = float(spec["damage"]) * stats["scythe_damage"] * (float(spec["third"]) if third else 1.0) * (1.6 if around_all else 1.0)
	var any := false
	for f: Foe in struck(pos, reach + 1.7):
		var d := f.pos - pos
		if Vector2(d.x, d.z).length() > reach + f.radius or absf(d.y) > 2.8:
			continue
		var dir := _dir_to(f)
		if d.length() < 1.0 or absf(dir.signed_angle_to(action_face, Vector3.UP)) <= arc * 0.5:
			var asleep := (f as Dead).state == "idle"
			_strike(f, dmg * (float(rules["player"]["ambush"]) if asleep else 1.0), dir * float(spec["knock"]), "heavy" if heavy else "light")
			_shake(f as Dead, float(spec["poise"]) * (1.4 if third else 1.0))
			_charge(float(spec["gauge"]))
			any = true
	events.append({"e": "reap", "pos": pos, "dir": action_face, "r": reach, "arc": arc, "heavy": heavy or around_all, "hit": any})


func _charge(much: float) -> void:
	if dark_t <= 0:
		gauge = minf(float(rules["ultimate"]["gauge"]), gauge + much * stats["ult_charge"])


func _strike(f: Foe, dmg: float, push: Vector3, source: String) -> void:
	var d := f as Dead
	if d.dead:
		return
	var shield := _shielded(d, -push if source == "returned" else Vector3.ZERO)
	if not shield.is_empty() and source not in ["rite", "pact", "bell"]:
		minds.ways.stopped(self, d, dmg)
		dmg *= float(shield["through"])
		push *= 0.4
		events.append({"e": "shielded", "pos": d.pos + Vector3(d.face.x, 0, d.face.y) * d.radius * 1.4 + Vector3.UP * 1.15, "dir": Vector3(d.face.x, 0, d.face.y), "id": d.id})
	if d.state == "broken":
		dmg *= float(rules["player"]["broken_bonus"])
	super(f, dmg, push, source)
	if minds != null and not d.dead:
		minds.ways.hurt(self, d)
	if source in ["rite", "pact", "bell"]:
		_shake(d, 60.0)
	if not d.dead and d.state in ["idle", "home"]:
		_notice(d)


## What it holds before it now, or nothing: also nothing if what he does goes through that.
## `from`: the way the blow comes from, if it is not from him.
func _shielded(f: Dead, from: Vector3 = Vector3.ZERO) -> Dictionary:
	return {} if minds == null or _pierces() else minds.past_shield(self, f, from)


## Whether whatever is there spends no time now.
func is_held(_at: Vector3) -> bool:
	return false


func _pierces() -> bool:
	return false


func _shake(f: Dead, much: float) -> void:
	if f.dead or f.state == "broken":
		return
	var shield := _shielded(f)
	if not shield.is_empty() and much < float(shield["heavy"]):   # a light blow does not move it; a heavy one does
		much *= float(shield["poise"])
	elif not shield.is_empty():
		minds.ways.knocked(self, f)
	f.poise -= much * (1.0 + stats["poise"])
	if f.poise <= 0.0:
		_to(f, "broken")
		f.windup = 0
		zones = zones.filter(func(z: Dictionary) -> bool: return z["foe"] != f)
		events.append({"e": "broken", "pos": f.pos, "kind": f.kind})


func _hurt(amount: float, from: Vector3, source: String) -> bool:
	if turn_t > 0:
		return false
	if since_dash <= int(rules["player"]["dash"]["perfect"]) and phase == "run" and not busy():
		since_dash = 900
		perfects += 1
		stamina = minf(max_stamina(), stamina + 30.0)
		iframes = maxi(iframes, 26)
		_charge(8.0)
		events.append({"e": "perfect", "pos": pos})
		if has("answered_bell"):
			_blast(pos, 6.0, 45.0, 8.0, "bell")
			events.append({"e": "ring", "pos": pos, "r": 6.0, "big": false})
		return false
	var braced := action == "heavy_attack" and amount < 34.0  # she swings through the smaller blows
	if not super(amount, from, source):
		return false
	heal_t = 0
	if not braced and not busy():
		action = ""
		combo = 0
	if phase == "dead":
		_down_t = 0
		zones.clear()
		_drop()
	return true


func _lock() -> void:
	lock = _pick_lock(pos, 20.0, true) if lock == null else null


func _pick_lock(at: Vector3, reach: float, ahead: bool) -> Dead:
	var look := stick_to_world(Vector2(0, 1))
	var best: Dead = null
	var least := INF
	for f: Foe in around(at, reach):
		var cost := _flat(f.pos, at)
		if ahead:
			cost += absf(look.signed_angle_to(_dir_to(f), Vector3.UP)) * 9.0
		elif (f as Dead).state in ["idle", "home"]:
			continue
		if cost < least:
			least = cost
			best = f as Dead
	return best


# --- the dead think -------------------------------------------------------------------------------

func _to(f: Dead, state: String) -> void:
	var was := f.state
	f.state = state
	f.state_t = 0
	if minds != null and state == "parried":
		minds.parried(self, f)
	elif minds != null and state == "hunt" and was == "recover":
		minds.done(f)
	elif minds != null and state == "broken" and was != "broken":   # held on a fork it falls every tick: once is enough
		minds.broken(self, f)


func _notice(f: Dead) -> void:
	_to(f, "hunt")
	var span: Array = rules["foes"][f.kind]["wait"]
	f.wait = 12 + rng.randi() % int(span[0])
	events.append({"e": "noticed", "pos": f.pos, "kind": f.kind})
	for o: Foe in around(f.pos, float(rules["fight"]["pack"])):
		var d := o as Dead
		if d.state == "idle" and absf(d.pos.y - f.pos.y) < 5.0:
			_to(d, "hunt")
			d.wait = 30 + rng.randi() % int(span[1])


func _foes_step() -> void:
	var held := busy() and t % 8 != 0
	if minds != null and not held:
		minds.tick(self)
	var awake := float(rules["fight"]["awake"])
	var turns := 0
	for f: Foe in foes:
		if (f as Dead).state in ["windup", "strike"] and f != boss and not (f as Dead).blow.has("throw"):
			turns += 1
	for o: Foe in foes.duplicate():
		var f := o as Dead
		if f.dead:
			continue
		f.prev = f.pos
		f.flash = maxi(0, f.flash - 1)
		if held or _flat(f.pos, pos) > awake:
			continue
		if f.rise > 0:
			f.rise -= 1
			continue
		f.state_t += 1
		if f.state != "broken":
			f.poise = minf(f.max_poise, f.poise + float(rules["fight"]["poise_back"]) * f.max_poise / 60.0)
		var before := f.state
		var go := _think(f, turns)
		if f.state == "windup" and before != "windup":
			if not f.blow.has("throw"):
				turns += 1
			if minds != null:
				minds.began(self, f)
		f.lean = move_toward(f.lean, 0.42 if f.state == "broken" else 0.0, 0.05)
		_walk(f, go if minds == null else minds.ways.tread(self, f, go))
	foes = foes.filter(func(f: Foe) -> bool: return not f.dead)


func _think(f: Dead, turns: int) -> Vector2:
	var fight: Dictionary = rules["fight"]
	var spec: Dictionary = rules["foes"][f.kind]
	var to := Vector2(pos.x - f.pos.x, pos.z - f.pos.z)
	var dist := to.length()
	var dir := to / maxf(dist, 0.001)
	match f.state:
		"idle":
			var sees := dist < float(spec["sight"]) * lerpf(1.0, float(rules["hours"]["night_sight"]), night_k()) and (f.face.dot(dir) > 0.1 or dist < 5.0) and absf(f.pos.y - pos.y) < 7.0
			if sees and phase == "run":
				_notice(f)
			if f.kind != "warden" and (f.state_t + f.id * 37) % 400 < 90:  # a few slow steps now and then
				var back := Vector2(f.home.x - f.pos.x, f.home.z - f.pos.z)
				var way := back.normalized() if back.length() > 3.0 else Vector2.RIGHT.rotated(float((f.state_t + f.id * 37) / 400 * 2.4 + f.id))
				f.face = f.face.lerp(way, 0.05).normalized()
				return way * f.speed * 0.3
		"home":
			var back := Vector2(f.home.x - f.pos.x, f.home.z - f.pos.z)
			f.hp = minf(f.max_hp, f.hp + f.max_hp / 240.0)
			if back.length() < 1.5 or f.state_t > 900:
				_to(f, "idle")
			elif dist < 6.0 and f.state_t > 90:
				_notice(f)
			f.face = f.face.lerp(back.normalized(), 0.1).normalized()
			return back.normalized() * f.speed * 0.8
		"hunt":
			f.face = f.face.lerp(dir, float(spec.get("turns", 0.14)) * (0.35 if f.brace > 0 else 1.0)).normalized()
			if f != boss and (_flat(f.pos, f.home) > float(fight["leash"]) or dist > 32.0):
				_to(f, "home")
				return Vector2.ZERO
			f.wait -= 1
			if f == boss:
				_half_way(f, spec)
			if (f.state_t + f.id) % 8 == 0:
				var shut := not _open_way(f.pos, pos, 0.4)
				if shut and f.shut and _flat(f.pos, f.before) < f.speed * 0.03:   # this way round leads nowhere
					f.side = -f.side
				f.shut = shut
				f.before = f.pos
			if f.shut and dist < 14.0:   # a wall between them: round it if there is a way, or else along it
				var round_it := minds.path.toward(f.pos) if minds != null else Vector2.ZERO
				if round_it != Vector2.ZERO:
					return round_it * f.speed
				return dir.rotated(1.25 * f.side) * f.speed
			var may := f.wait <= 0 and (f == boss or (turns < int(fight["attackers"]) if minds == null else minds.may(self, f, turns)))
			if may:
				var pick := _choose(f, spec, dist)
				if not pick.is_empty():
					_begin(f, pick)
					return Vector2.ZERO
				if minds == null or not minds.of(f).has("keeps") and dist > f.radius + 2.4:
					return dir * f.speed if dist > f.radius + 0.9 else Vector2.ZERO
			if minds != null:
				return minds.waits(self, f, dist, dir)
			var ring := f.radius + 4.2 + float(f.id % 3) * 0.8  # waiting its turn: circles her
			var across := Vector2(-dir.y, dir.x) * f.side
			if dist > ring + 5.0:
				return dir * f.speed
			return (across * 0.42 + dir * clampf((dist - ring) * 0.5, -0.7, 0.8)) * f.speed
		"windup":
			f.windup -= 1
			if f.windup > 9:
				f.face = f.face.lerp(dir, float(fight["turn"])).normalized()
			if f.windup <= 0:
				_to(f, "recover" if f.blow.has("slam") or f.blow.has("throw") else "strike")
				f.landed = false
				if f.blow.has("throw"):
					minds.throws(self, f)
				elif not f.blow.has("slam"):
					events.append({"e": "swipe", "pos": f.pos, "dir": Vector3(f.face.x, 0, f.face.y), "r": float(f.blow["reach"]), "arc": deg_to_rad(float(f.blow["arc"])), "kind": f.kind})
		"strike":
			var reach := float(f.blow["reach"])
			if not f.landed and dist < reach + 0.35 and _open_way(f.pos, pos, 0.4) and absf(f.pos.y - pos.y) < 1.5 and f.face.dot(dir) > cos(deg_to_rad(float(f.blow["arc"]) * 0.5)):
				f.landed = true
				if not _meets(f):
					_hurt(f.damage * float(f.blow["mult"]), f.pos, "%s: %s" % [f.kind, f.blow["name"]])
				if f.state != "strike":   # it was stopped
					return Vector2.ZERO
			if f.state_t >= int(fight["active"]):
				_to(f, "recover")
			if dist > f.radius + 0.7:
				return f.face * float(f.blow["lunge"]) * (1.0 - f.state_t / (float(fight["active"]) + 2.0))
		"recover":
			if f.blow.has("then") and dist < 7.0 and (f.state_t == 6 if minds == null or f == boss else f.state_t >= 6 and f.state_t <= 20 and minds.has_room(self, f, spec["blows"][int(f.blow["then"])])):
				_begin(f, spec["blows"][int(f.blow["then"])])
			elif f.state_t >= int(f.blow["recover"]):
				_to(f, "hunt")
				var span: Array = spec["wait"]
				f.wait = rng.randi_range(int(span[0]), int(span[1]))
				if rng.randf() < 0.4:
					f.side = -f.side
		"parried":
			if f.state_t >= f.stays:
				_to(f, "hunt")
				f.wait = 16
		"broken":
			if f.state_t >= int(fight["broken"]):
				f.poise = f.max_poise
				_to(f, "hunt")
				f.wait = 20
	return Vector2.ZERO


## Whether something of his stops the blow of `f` before it gets to his body.
func _meets(_f: Dead) -> bool:
	return false


func _choose(f: Dead, spec: Dictionary, dist: float) -> Dictionary:
	var can: Array = []
	for b: Dictionary in spec["blows"]:
		if minds == null and b.has("throw"):   # nobody to carry what it throws
			continue
		var from := float(b["from"])
		if from > 0.0 and dist < from and (dist > from * 0.45 or from < 6.0 or minds != null and minds.pressed(f)):
			can.append(b)
	if minds != null:
		can = minds.choice(self, f, can)
	return can[rng.randi() % can.size()] if not can.is_empty() else {}


func _begin(f: Dead, blow: Dictionary) -> void:
	f.blow = blow
	_to(f, "windup")
	f.windup = int(blow["windup"])
	if f == boss and f.called:
		f.windup = int(f.windup * float(rules["foes"]["sexton"]["half"]["windup"]))
	f.windup_len = f.windup
	if blow.has("slam"):
		var r := float(blow["slam"])
		var ahead := Vector3(f.face.x, 0, f.face.y) * r * 0.5
		zones.append({"pos": terrain.grounded(f.pos + ahead), "r": r, "t": 0, "len": f.windup, "damage": f.damage * float(blow["mult"]), "foe": f})


func _half_way(f: Dead, spec: Dictionary) -> void:
	if f.called or f.hp > f.max_hp * 0.5:
		return
	f.called = true
	var n := int(spec["half"]["call"])
	for i: int in n:
		var a := TAU * i / n
		var o := spawn("husk", _open_ground(f.pos + Vector3(cos(a), 0, sin(a)) * 7.0)) as Dead
		o.rise = 40
		_to(o, "hunt")
		o.wait = 80 + 50 * i
	events.append({"e": "call", "pos": f.pos})


func _walk(f: Dead, go: Vector2) -> void:
	var by := (Vector3(go.x, 0, go.y) + f.push) / 60.0
	f.push *= 0.84
	for o: Foe in around(f.pos, f.radius + 1.6):
		if o != f:
			var gap := Vector2(f.pos.x - o.pos.x, f.pos.z - o.pos.z)
			var want := f.radius + o.radius + 0.25
			var l := gap.length()
			if l < want:
				gap = gap / l if l > 0.01 else Vector2.RIGHT.rotated(f.id)
				var give := (want - l) * 0.4 * o.mass / (f.mass + o.mass)
				by += Vector3(gap.x, 0, gap.y) * give
	f.pos = vale().travel(f.pos, by, f.radius * 0.8, 0.7, false)
	var ground := terrain.floor_at(f.pos, f.pos.y, 0.7)
	f.pos.y = move_toward(f.pos.y, ground, 0.16 if ground > f.pos.y else 0.24)
	f.walk += go.length() / 60.0 * 2.6


func _slay(f: Foe, push: Vector3) -> void:
	f.dead = true
	kills += 1
	_charge(float(rules["ultimate"]["per_kill"]))
	events.append({"e": "slain", "pos": f.pos, "id": f.id, "kind": f.kind, "push": push / f.mass, "face": f.face})
	gems.append({"pos": f.pos + Vector3.UP * 0.6, "prev": f.pos + Vector3.UP * 0.6, "v": ceili(f.xp * (float(rules["hours"]["night_embers"]) if is_night() else 1.0)), "pull": 0.2})
	if f.kind == "warden":
		if minds != null:
			minds.broken(self, f)
		wardens_slain += 1
		slain_wardens.append((f as Dead).warden_of)
		events.append({"e": "warden_down", "pos": f.pos, "left": maxi(0, int(rules["wardens_needed"]) - wardens_slain)})
	if f == boss:
		boss_slain = true
		for o: Foe in foes:
			if not o.dead and _flat(o.pos, f.pos) < 40.0 and o != f:
				o.dead = true
				events.append({"e": "slain", "pos": o.pos, "id": o.id, "kind": o.kind, "push": Vector3.UP, "face": o.face})
		events.append({"e": "won", "pos": f.pos})


# --- the region -----------------------------------------------------------------------------------

func gate_open() -> bool:
	return wardens_slain >= int(rules["wardens_needed"])


func in_reach() -> Dictionary:
	if not boss_called and not boss_slain and _flat(pos, terrain.gate) < 5.0:
		return {"kind": "gate", "index": 0}
	for i: int in terrain.bells.size():
		if _flat(pos, terrain.bells[i]["pos"]) < 3.2:
			return {"kind": "bell", "index": i}
	for i: int in terrain.reliquaries.size():
		if not terrain.reliquaries[i]["done"] and pos.distance_to(terrain.reliquaries[i]["pos"]) < 2.6:
			return {"kind": "reliquary", "index": i}
	return {}


func _use() -> void:
	if phase != "run" or busy() or not on_ground:
		return
	var here := in_reach()
	match here.get("kind", ""):
		"bell":
			if hunted():
				events.append({"e": "no_rest"})
				return
			var b: Dictionary = terrain.bells[here["index"]]
			var first: bool = not b["done"]
			b["done"] = true
			last_bell = here["index"]
			for r: Dictionary in relics:
				r["bound"] = true
			_fill()
			phase = "rest"
			events.append({"e": "bell", "pos": b["pos"], "first": first})
		"reliquary":
			terrain.reliquaries[here["index"]]["done"] = true
			if not _bag.is_empty():
				var relic: Dictionary = (_bag.pop_at(rng.randi() % _bag.size()) as Dictionary).duplicate()
				relic.merge({"bound": false, "chest": here["index"]})
				relics.append(relic)
				var more := stats["max_hp"] as float
				_rebuild()
				hp = minf(max_hp, hp + maxf(0.0, stats["max_hp"] - more))
				flasks += int(relic["stats"].get("flask", 0))
				events.append({"e": "relic", "pos": pos, "relic": relic})
		"gate":
			if not gate_open():
				events.append({"e": "sealed", "left": int(rules["wardens_needed"]) - wardens_slain})
				return
			boss_called = true
			boss = spawn("sexton", terrain.grounded(terrain.gate + Vector3(0, 0, 11.0)))  # he digs himself out behind her, in the open yard
			boss.rise = 70
			(boss as Dead).face = Vector2(0, -1)
			_to(boss as Dead, "hunt")
			(boss as Dead).wait = 40
			events.append({"e": "boss", "pos": boss.pos})


## Souls of the slain are embers here, spent at the bells.
func _gems_step() -> void:
	var heart := pos + Vector3.UP * 0.8
	for g: Dictionary in gems:
		g["prev"] = g["pos"]
		g["pull"] = minf(g["pull"] + 0.35, 30.0)
		if g["pull"] > 8.0:
			g["pos"] = g["pos"].move_toward(heart, g["pull"] / 60.0)
		if g["pos"].distance_to(heart) < 0.6 or g["pull"] >= 30.0:
			tree.embers += int(g["v"])
			g["v"] = 0
			events.append({"e": "soul", "pos": g["pos"]})
	gems = gems.filter(func(g: Dictionary) -> bool: return g["v"] > 0)


func _wander() -> void:
	if t % 10 != 0:
		return
	var p := vale().place_at(pos)
	var id: String = p.get("id", "")
	if id != "" and id != here_name:
		var first := id not in found
		if first:
			found.append(id)
			tree.embers += int(rules["found_embers"])
		events.append({"e": "place", "name": p["name"], "first": first})
	if id != "":
		here_name = id


# --- a world that lasts ---------------------------------------------------------------------------

## Everything worth keeping, as plain data. She always comes back at the last bell.
func keep() -> Dictionary:
	return {"version": 1, "owned": tree.owned, "embers": tree.embers, "found": found, "wardens": slain_wardens, "boss_slain": boss_slain,
		"last_bell": last_bell, "clock": clock, "deaths": deaths, "kills": kills, "bells": terrain.bells.map(func(b: Dictionary) -> bool: return b["done"]),
		"chests": terrain.reliquaries.map(func(c: Dictionary) -> bool: return c["done"]), "relics": relics,
		"pile": {} if pile.is_empty() else {"pos": [pile["pos"].x, pile["pos"].y, pile["pos"].z], "embers": pile["embers"], "relics": pile["relics"]}}


func recall(d: Dictionary) -> void:
	if int(d.get("version", 0)) != 1:
		return
	tree.owned.assign(d["owned"])
	tree.embers = int(d["embers"])
	found.assign(d["found"])
	slain_wardens.assign(d["wardens"])
	wardens_slain = slain_wardens.size()
	boss_slain = d["boss_slain"]
	deaths = int(d["deaths"])
	clock = int(d.get("clock", clock)) % _ends()[3]
	kills = int(d["kills"])
	for i: int in terrain.bells.size():
		terrain.bells[i]["done"] = d["bells"][i]
	for i: int in terrain.reliquaries.size():
		terrain.reliquaries[i]["done"] = d["chests"][i]
	relics.assign(d["relics"])
	pile = {}
	var out: Array = relics.duplicate()
	if not (d["pile"] as Dictionary).is_empty():
		var p: Array = d["pile"]["pos"]
		pile = {"pos": Vector3(p[0], p[1], p[2]), "embers": int(d["pile"]["embers"]), "relics": d["pile"]["relics"]}
		out += d["pile"]["relics"]
	_bag = (rules["relics"] as Array).filter(func(r: Dictionary) -> bool: return not out.any(func(o: Dictionary) -> bool: return o["id"] == r["id"]))
	_rebuild()
	_fill()
	_stand_at(clampi(int(d["last_bell"]), 0, terrain.bells.size() - 1))


func state_string() -> String:
	return super() + " stamina=%.2f embers=%d relics=%d found=%d wardens=%d deaths=%d clock=%d" % [stamina, tree.embers, relics.size(), found.size(), wardens_slain, deaths, clock] + (minds.state_string(self) if minds != null else "")
