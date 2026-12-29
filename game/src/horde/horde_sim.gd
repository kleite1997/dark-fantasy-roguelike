class_name HordeSim
extends RefCounted
## One night of the Horde Lab, as pure rules: no nodes, no drawing, one step per physics tick, one seed.
## Input arrives as a stick and a list of commands, so replays, the bot and a player all use the same door.
## What happened in a step is told through `events`, which the view reads and clears.

const RULES_PATH: String = "res://data/horde/rules.json"
const HASH: float = 2.0

class Foe:
	extends RefCounted
	var id: int
	var kind: String
	var pos: Vector3
	var prev: Vector3
	var push: Vector3 = Vector3.ZERO
	var face: Vector2 = Vector2(0, 1)
	var hp: float
	var max_hp: float
	var damage: float
	var speed: float
	var radius: float
	var mass: float
	var xp: int
	var flash: int = 0
	var bite: int = 0
	var walk: float = 0.0
	var clock: int = 0
	var windup: int = 0
	var windup_len: int = 1
	var lean: float = 0.0    # reeling backwards, radians
	var rise: int = 30       # climbing out of the ground
	var dead: bool = false
	var censer_wait: int = 0

var rules: Dictionary
var terrain: HordeTerrain
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var nodes: Array[String] = []     # owned skill tree nodes
var stats: Dictionary = {"damage": 1.0, "haste": 1.0, "area": 1.0, "speed": 1.0, "max_hp": 0.0, "regen": 0.0, "crit": 0.0, "magnet": 1.0,
	"ult_charge": 1.0, "scythe_area": 1.0, "scythe_damage": 1.0, "frail": 1.0}

var phase: String = "run"         # run, choice, dead, won
var t: int = 0
var events: Array[Dictionary] = []

# Seris
var pos: Vector3
var prev: Vector3
var vel: Vector3 = Vector3.ZERO
var yaw: float = 0.0              # camera, degrees; the stick is relative to it
var pitch: float = -18.0
var facing: Vector3 = Vector3(0, 0, -1)
var on_ground: bool = true
var hp: float
var max_hp: float
var hurt_t: int = 0
var iframes: int = 0
var dash_t: int = 0
var dash_wait: int = 0
var dash_dir: Vector3 = Vector3.ZERO
var dark_t: int = 0
var action: String = ""           # attack, heavy_attack, special, dark_shift, dark_end
var action_t: int = 0
var action_len: int = 0
var action_hit: int = 0
var action_face: Vector3 = Vector3.FORWARD
var _coyote: int = 0
var _jump_want: int = 0
var _swing: int = 0
var _breath_used: bool = false
var _echo_t: int = -1
var _rite_pos: Vector3

# the build
var level: int = 1
var xp: float = 0.0
var pending: int = 0
var offer: Array[Dictionary] = []
var rerolls: int
var dry: int = 0                  # offers since the last Epic or better
var weapons: Dictionary = {}      # id -> {level, damage, cooldown, area, count, wait}
var vows: Dictionary = {}         # id -> level
var gauge: float = 0.0

# the dead
var foes: Array[Foe] = []
var gems: Array[Dictionary] = []  # {pos, v, pull}
var shots: Array[Dictionary] = [] # wisps {pos, prev, dir, life, damage, area}
var zones: Array[Dictionary] = [] # telegraphs {pos, r, t, len, damage, foe}
var blooms: Array[Dictionary] = [] # thorns about to rise {pos, r, t, damage}
var kills: int = 0
var damage_done: Dictionary = {}
var damage_taken: Dictionary = {}
var wardens_slain: int = 0
var boss: Foe
var boss_called: bool = false
var _next_id: int = 0
var _spawn_debt: float = 0.0
var _grid: Dictionary = {}


func _init(seed_value: int, owned: Array[String] = [], tree: HordeTree = null) -> void:
	rules = JSON.parse_string(FileAccess.get_file_as_string(_rules_path()))
	rng.seed = seed_value
	terrain = _make_terrain(seed_value)
	nodes = owned.duplicate()
	if not nodes.is_empty():
		var t2 := tree if tree != null else HordeTree.new()
		for id: String in nodes:
			var add: Dictionary = t2.node(id).get("stats", {})
			for s: String in add:
				stats[s] += float(add[s])
	max_hp = float(rules["player"]["hp"]) + stats["max_hp"]
	hp = max_hp
	rerolls = int(rules["offer"]["rerolls"])
	pos = terrain.grounded(Vector3(0, 0, 3))
	prev = pos
	add_weapon("scythe")
	if has("answered_bell"):
		add_weapon("toll")


func _rules_path() -> String:
	return RULES_PATH


func _make_terrain(seed_value: int) -> HordeTerrain:
	return HordeTerrain.new(rules["map"], seed_value)


func has(node_id: String) -> bool:
	return node_id in nodes


func seconds() -> float:
	return t / 60.0


func night_left() -> float:
	return maxf(0.0, float(rules["night_seconds"]) - seconds())


func xp_needed() -> float:
	var x: Dictionary = rules["xp"]
	return float(x["first"]) + (level - 1) * float(x["per_level"]) + pow(level - 1, 2) * float(x["curve"])


func ultimate_ready() -> bool:
	return gauge >= float(rules["ultimate"]["gauge"]) and not busy() and dark_t <= 0


## Held in place by a big moment (the rite, the change of form): nothing can hurt her.
func busy() -> bool:
	return action in ["special", "dark_shift", "dark_end"]


## Something she can use right here, for the prompt on screen: {kind, index}.
func in_reach() -> Dictionary:
	if not boss_called and pos.distance_to(terrain.gate) < 4.0:
		return {"kind": "gate", "index": 0}
	for i: int in terrain.reliquaries.size():
		if not terrain.reliquaries[i]["done"] and pos.distance_to(terrain.reliquaries[i]["pos"]) < 2.4:
			return {"kind": "reliquary", "index": i}
	return {}


# --- one tick -------------------------------------------------------------------------------------

func step(stick: Vector2, cmds: Array) -> void:
	for c: Variant in cmds:
		if c is Dictionary:
			_command(c)
	if phase != "run":
		return
	t += 1
	prev = pos
	_move(stick.limit_length(1.0))
	_act()
	_index_foes()
	_weapons_step()
	_shots_step()
	_spawn()
	_foes_step()
	_zones_step()
	_places()
	_gems_step()
	gauge = minf(float(rules["ultimate"]["gauge"]), gauge + float(rules["ultimate"]["per_second"]) / 60.0 * stats["ult_charge"])
	if hp > 0.0 and dark_t <= 0:
		hp = minf(max_hp, hp + stats["regen"] / 60.0)
	if pending > 0 and phase == "run" and not busy():
		_open_offer()


func _command(c: Dictionary) -> void:
	if c.has("look"):
		yaw = float(c["look"][0])
		pitch = float(c["look"][1])
	match c.get("do", ""):
		"jump":
			_jump_want = int(rules["player"]["jump_buffer"])
		"dash":
			_dash()
		"ultimate":
			_ultimate()
		"use":
			_use()
		"pick":
			_pick(int(c.get("n", 0)))
		"reroll":
			if phase == "choice" and rerolls > 0:
				rerolls -= 1
				_open_offer()


# --- Seris ----------------------------------------------------------------------------------------

func stick_to_world(stick: Vector2) -> Vector3:
	var a := deg_to_rad(yaw)
	return Vector3(-sin(a), 0, -cos(a)) * stick.y + Vector3(cos(a), 0, -sin(a)) * stick.x


func _move(stick: Vector2) -> void:
	var p: Dictionary = rules["player"]
	var wish := stick_to_world(stick)
	if wish.length() > 0.1:
		facing = wish.normalized()
	hurt_t = maxi(0, hurt_t - 1)
	iframes = maxi(0, iframes - 1)
	dash_wait = maxi(0, dash_wait - 1)
	_jump_want = maxi(0, _jump_want - 1)
	_coyote = int(p["coyote"]) if on_ground else maxi(0, _coyote - 1)
	var flat := Vector3(vel.x, 0, vel.z)
	var top: float = float(p["speed"]) * stats["speed"] * (1.12 if dark_t > 0 else 1.0)
	if busy():
		flat = flat.lerp(Vector3.ZERO, 0.3)
	elif dash_t > 0:
		dash_t -= 1
		flat = dash_dir * float(p["dash"]["speed"])
		if dash_t == 0:
			flat *= 0.72 if on_ground else 0.85  # leaving the ground keeps the speed: dash, jump, fly
	else:
		flat = flat.lerp(wish * top, float(p["accel_ground"]) if on_ground else float(p["accel_air"]))
		if on_ground and pos.y <= terrain.height(pos.x, pos.z) + 0.05:
			var s := terrain.slope(pos.x, pos.z)  # downhill is faster, uphill slower
			flat -= Vector3(s.x, 0, s.y) * float(p["slope_push"]) / 60.0
	if _jump_want > 0 and _coyote > 0 and not busy():
		vel.y = float(p["jump"])
		on_ground = false
		_coyote = 0
		_jump_want = 0
		events.append({"e": "jump", "pos": pos})
	vel.y -= float(p["gravity"]) / 60.0
	vel.x = flat.x
	vel.z = flat.z
	var step_up := float(p["step_up"])
	_go(Vector3(flat.x, 0, flat.z) / 60.0, float(p["radius"]), step_up if on_ground else 0.2)
	var ground := terrain.floor_at(pos, pos.y, step_up if on_ground else 0.2)
	pos.y += vel.y / 60.0
	if pos.y <= ground or (on_ground and vel.y <= 0.0 and pos.y - ground < 0.45):
		if not on_ground and vel.y < -7.0:
			events.append({"e": "land", "pos": Vector3(pos.x, ground, pos.z), "v": -vel.y})
		pos.y = ground
		vel.y = 0.0
		on_ground = true
	else:
		on_ground = false


func _go(by: Vector3, r: float, step: float) -> void:
	pos = terrain.push_out(pos + by, r, step, false)


func _dash() -> void:
	var d: Dictionary = rules["player"]["dash"]
	if phase != "run" or dash_wait > 0 or busy():
		return
	dash_t = int(d["ticks"])
	dash_wait = int(d["cooldown"])
	iframes = maxi(iframes, int(d["iframes"]))
	dash_dir = facing
	vel.y = maxf(vel.y, 0.0)
	action = ""
	events.append({"e": "dash", "pos": pos, "dir": dash_dir})


func _start(anim: String, length: int, hit_at: int) -> void:
	action = anim
	action_t = 0
	action_len = length
	action_hit = hit_at


func _act() -> void:
	if _echo_t >= 0:
		_echoes()
	if action != "":
		action_t += 1
		match action:
			"special":
				_rite_step()
			"dark_shift":
				_shift_step()
			"attack", "heavy_attack":
				if action_t == action_hit:
					_reap(action == "heavy_attack")
		if action_t >= action_len:
			action = ""
	if dark_t > 0 and not busy():
		var pact: Dictionary = rules["ultimate"]["pact"]
		dark_t -= 1
		hp = maxf(1.0, hp - float(pact["drain"]) / 60.0)
		if dark_t == 0 or hp <= 1.0:
			dark_t = 0
			_start("dark_end", int(pact["end"]), 0)
			events.append({"e": "dark_end", "pos": pos})


func _hurt(amount: float, from: Vector3, source: String) -> bool:
	if iframes > 0 or busy() or phase != "run":
		return false
	amount *= stats["frail"]
	hp -= amount
	damage_taken[source] = float(damage_taken.get(source, 0.0)) + amount
	iframes = int(rules["player"]["hurt_iframes"])
	hurt_t = 14
	var away := pos - from
	away.y = 0.0
	vel += away.normalized() * 5.0
	events.append({"e": "hurt", "pos": pos, "n": amount})
	if hp <= 0.0:
		if has("last_breath") and not _breath_used:
			_breath_used = true
			hp = 1.0
			iframes = 120
			events.append({"e": "breath", "pos": pos})
		else:
			hp = 0.0
			phase = "dead"
			events.append({"e": "dead", "pos": pos})
	return true


# --- the ultimate ---------------------------------------------------------------------------------

func _ultimate() -> void:
	if phase != "run" or not ultimate_ready():
		return
	gauge = 0.0
	dash_t = 0
	_rite_pos = pos
	var u: Dictionary = rules["ultimate"]
	if has("the_pact"):
		_start("dark_shift", int(u["pact"]["turn"]), int(u["pact"]["blast"]))
	else:
		_start("special", int(u["rite"]["length"]), int(u["rite"]["last"]))
	events.append({"e": "ultimate", "pos": pos, "dark": has("the_pact")})


func _rite_step() -> void:
	var r: Dictionary = rules["ultimate"]["rite"]
	for cut: float in r["cuts"]:
		if action_t == int(cut):
			_blast(pos, float(r["cut_radius"]) * stats["area"], float(r["cut_damage"]), 0.0, "rite")
			events.append({"e": "cut", "pos": pos})
	if action_t == int(r["last"]):
		var nine: Dictionary = rules["ultimate"]["nine"]
		var hard := float(nine["last_mult"]) if has("nine_cuts") else 1.0
		var reach: float = float(r["last_radius"]) * stats["area"]
		_blast(pos, reach, float(r["last_damage"]) * hard, float(r["knock"]), "rite")
		if has("nine_cuts"):
			for f: Foe in foes:
				if not f.dead and f.mass < 9.0 and f.hp < f.max_hp * float(nine["execute_below"]) and _flat(f.pos, pos) < reach:
					_strike(f, f.hp + 1.0, Vector3.ZERO, "rite")
		events.append({"e": "last_cut", "pos": pos, "r": reach})
		if has("endless_toll"):
			_echo_t = 0


func _echoes() -> void:
	var e: Dictionary = rules["ultimate"]["echo"]
	_echo_t += 1
	var at: Array = e["at"]
	for i: int in at.size():
		if _echo_t == int(at[i]) - int(rules["ultimate"]["rite"]["last"]):
			var reach: float = float(e["radius"]) * (0.7 + 0.3 * i) * stats["area"]
			_blast(_rite_pos, reach, float(e["damage"]), 6.0, "rite")
			events.append({"e": "ring", "pos": _rite_pos, "r": reach, "big": true})
			if i == at.size() - 1:
				_echo_t = -1


func _shift_step() -> void:
	var p: Dictionary = rules["ultimate"]["pact"]
	if action_t == int(p["blast"]):
		_blast(pos, float(p["radius"]) * stats["area"], float(p["blast_damage"]), 11.0, "pact")
		events.append({"e": "last_cut", "pos": pos, "r": float(p["radius"]) * stats["area"]})
	if action_t == action_len:
		dark_t = int(p["ticks"])


# --- weapons --------------------------------------------------------------------------------------

func add_weapon(id: String) -> void:
	var w: Dictionary = rules["weapons"][id]
	weapons[id] = {"level": 1, "damage": float(w["damage"]), "cooldown": float(w["cooldown"]), "area": float(w["area"]), "count": float(w["count"]), "wait": 20.0}


func _haste() -> float:
	return stats["haste"] + (float(rules["ultimate"]["pact"]["haste"]) if dark_t > 0 else 0.0)


func _weapons_step() -> void:
	if busy():
		return
	for id: String in weapons:
		var w: Dictionary = weapons[id]
		w["wait"] -= _haste()
		if id == "censers":
			_censers(w)
		elif w["wait"] <= 0.0 and _fire(id, w):
			w["wait"] = w["cooldown"]
	for b: Dictionary in blooms:
		b["t"] -= 1
		if b["t"] == 0:
			_blast(b["pos"], b["r"], b["damage"], float(rules["weapons"]["thorns"]["knock"]), "thorns")
			events.append({"e": "thorns", "pos": b["pos"], "r": b["r"]})
	blooms = blooms.filter(func(b: Dictionary) -> bool: return b["t"] > 0)


func _fire(id: String, w: Dictionary) -> bool:
	var area: float = w["area"] * stats["area"]
	match id:
		"scythe":
			if dash_t > 0:
				return false
			var target := nearest(pos, scythe_reach() + 1.0)
			if target == null:
				return false
			_swing += 1
			action_face = _dir_to(target)
			if has("third_swing") and _swing % 3 == 0:
				_start("heavy_attack", 34, 14)
			else:
				_start("attack", int(rules["weapons"]["scythe"]["length"]), int(rules["weapons"]["scythe"]["hit_tick"]))
			return true
		"toll":
			if nearest(pos, area) == null:
				return false
			_blast(pos, area, w["damage"], float(rules["weapons"]["toll"]["knock"]), "toll")
			events.append({"e": "ring", "pos": pos, "r": area, "big": false})
			return true
		"wisps":
			if nearest(pos, 16.0) == null:
				return false
			var n := int(w["count"])
			for i: int in n:
				var dir := facing.rotated(Vector3.UP, TAU * (i + 0.5) / n)
				shots.append({"pos": pos + Vector3.UP, "prev": pos + Vector3.UP, "dir": dir, "life": 130, "damage": w["damage"], "area": area})
			return true
		"thorns":
			var ready := false
			var where := _crowds(float(rules["weapons"]["thorns"]["range"]), area, int(w["count"]))
			for at: Vector3 in where:
				blooms.append({"pos": at, "r": area, "t": int(rules["weapons"]["thorns"]["delay"]), "damage": w["damage"]})
				ready = true
			return ready
	return false


func scythe_reach() -> float:
	return weapons["scythe"]["area"] * stats["area"] * stats["scythe_area"]


func _reap(heavy: bool) -> void:
	var w: Dictionary = weapons["scythe"]
	var spec: Dictionary = rules["weapons"]["scythe"]
	var reach := scythe_reach() * (1.25 if heavy else 1.0)
	var arc := TAU if heavy else deg_to_rad(float(spec["arc"]))
	var dmg: float = w["damage"] * stats["scythe_damage"] * (2.5 if heavy else 1.0)
	var any := false
	for f: Foe in around(pos, reach + 1.7):
		var d := f.pos - pos
		if Vector2(d.x, d.z).length() > reach + f.radius or absf(d.y) > 2.6:
			continue
		var dir := _dir_to(f)
		if d.length() < 0.9 or absf(dir.signed_angle_to(action_face, Vector3.UP)) <= arc * 0.5:
			_strike(f, dmg, dir * float(spec["knock"]) * (1.8 if heavy else 1.0), "scythe")
			any = true
	events.append({"e": "reap", "pos": pos, "dir": action_face, "r": reach, "arc": arc, "heavy": heavy, "hit": any})


## Where each censer is now; the view draws them there.
func censer_spots() -> Array[Vector3]:
	var out: Array[Vector3] = []
	if not weapons.has("censers"):
		return out
	var w: Dictionary = weapons["censers"]
	var n := int(w["count"])
	for i: int in n:
		var a := t * float(rules["weapons"]["censers"]["spin"]) + TAU * i / n
		out.append(pos + Vector3(cos(a), 0, sin(a)) * w["area"] * stats["area"] + Vector3.UP * 0.8)
	return out


func _censers(w: Dictionary) -> void:
	var size: float = float(rules["weapons"]["censers"]["size"]) * stats["area"]
	for at: Vector3 in censer_spots():
		for f: Foe in around(at, size + 1.7):
			if f.censer_wait <= 0 and _flat(f.pos, at) < size + f.radius and absf(f.pos.y - pos.y) < 2.5:
				f.censer_wait = int(w["cooldown"] / _haste())
				_strike(f, w["damage"], _dir_to(f) * float(rules["weapons"]["censers"]["knock"]), "censers")


func _shots_step() -> void:
	for s: Dictionary in shots:
		s["prev"] = s["pos"]
		s["life"] -= 1
		var target := nearest(s["pos"], 14.0)
		if target != null:
			var to: Vector3 = (target.pos + Vector3.UP * 0.8 - s["pos"]).normalized()
			s["dir"] = (s["dir"] as Vector3).lerp(to, 0.13).normalized()
			if s["pos"].distance_to(target.pos + Vector3.UP * 0.8) < s["area"] + target.radius:
				_strike(target, s["damage"], to * float(rules["weapons"]["wisps"]["knock"]), "wisps")
				s["life"] = 0
				events.append({"e": "spark", "pos": s["pos"]})
		s["pos"] += s["dir"] * float(rules["weapons"]["wisps"]["speed"]) / 60.0
		s["pos"].y = maxf(s["pos"].y, terrain.height(s["pos"].x, s["pos"].z) + 0.5)
	shots = shots.filter(func(s: Dictionary) -> bool: return s["life"] > 0)


func _crowds(reach: float, r: float, count: int) -> Array[Vector3]:
	var found: Array[Vector3] = []
	var near := around(pos, reach)
	if near.is_empty():
		return found
	for i: int in count:
		var best: Foe = null
		var most := -1
		for tries: int in 7:
			var f: Foe = near[rng.randi() % near.size()]
			var seen := 0
			for o: Vector3 in found:
				if o.distance_to(f.pos) < r * 1.4:
					seen -= 6
			seen += around(f.pos, r).size()
			if seen > most:
				most = seen
				best = f
		if best != null:
			found.append(best.pos)
	return found


func _blast(at: Vector3, r: float, dmg: float, knock: float, source: String) -> void:
	for f: Foe in around(at, r + 1.7):
		if _flat(f.pos, at) <= r + f.radius:
			var d := f.pos - at
			d.y = 0.0
			_strike(f, dmg, d.normalized() * knock, source)


func _strike(f: Foe, dmg: float, push: Vector3, source: String) -> void:
	if f.dead:
		return
	dmg *= stats["damage"] + (float(rules["ultimate"]["pact"]["damage"]) if dark_t > 0 else 0.0)
	if has("executioner") and f.hp < f.max_hp * 0.35:
		dmg *= 1.4
	var crit: bool = rng.randf() < float(rules["player"]["crit"]) + stats["crit"]
	if crit:
		dmg *= float(rules["player"]["crit_mult"])
	damage_done[source] = float(damage_done.get(source, 0.0)) + minf(dmg, f.hp)
	f.hp -= dmg
	f.flash = 6
	f.push += push / f.mass
	if dark_t > 0:
		hp = minf(max_hp, hp + float(rules["ultimate"]["pact"]["heal_per_hit"]))
	events.append({"e": "hit", "pos": f.pos, "n": dmg, "crit": crit, "id": f.id, "kind": f.kind})
	if f.hp <= 0.0:
		_slay(f, push)


func _slay(f: Foe, push: Vector3) -> void:
	f.dead = true
	kills += 1
	gauge = minf(float(rules["ultimate"]["gauge"]), gauge + float(rules["ultimate"]["per_kill"]) * stats["ult_charge"])
	if has("red_harvest") and kills % 12 == 0:
		hp = minf(max_hp, hp + 2.0)
	events.append({"e": "slain", "pos": f.pos, "id": f.id, "kind": f.kind, "push": push / f.mass, "face": f.face})
	if gems.size() > 260:  # far souls join the last one, so nothing is lost
		gems[-1]["v"] += f.xp
	else:
		gems.append({"pos": f.pos + Vector3.UP * 0.4, "prev": f.pos + Vector3.UP * 0.4, "v": f.xp, "pull": 0.0})
	if f.kind == "warden":
		wardens_slain += 1
	if f == boss:
		phase = "won"
		events.append({"e": "won", "pos": f.pos})


# --- the dead -------------------------------------------------------------------------------------

func _spawn() -> void:
	var h: Dictionary = rules["horde"]
	if busy():
		return
	var minutes := seconds() / 60.0
	var rate := float(h["rate_start"]) + minutes * float(h["rate_per_minute"])
	if night_left() <= 0.0:
		rate *= float(h["after_night_rate"])
	if boss != null and not boss.dead:
		rate *= 0.55
	_spawn_debt += rate / 60.0
	while _spawn_debt >= 1.0:
		_spawn_debt -= 1.0
		if foes.size() >= int(h["cap"]):
			continue
		var roll := rng.randf()
		var kind := "husk"
		if seconds() > float(h["bearer_from"]) and roll < 0.09:
			kind = "bearer"
		elif seconds() > float(h["cur_from"]) and roll < 0.34:
			kind = "cur"
		spawn(kind, _ring_spot())
	if t % (int(h["warden_every"]) * 60) == 0:
		spawn("warden", _ring_spot())
		events.append({"e": "warden"})


func _ring_spot() -> Vector3:
	var ring: Array = rules["horde"]["ring"]
	var edge := terrain.half - 6.0
	for tries: int in 12:
		var a := rng.randf() * TAU
		var p := pos + Vector3(cos(a), 0, sin(a)) * rng.randf_range(float(ring[0]), float(ring[1]))
		if absf(p.x) < edge and absf(p.z) < edge:
			return terrain.grounded(p)
	return terrain.grounded(Vector3(clampf(pos.x, -30, 30) * -0.4, 0, clampf(pos.z, -30, 30) * -0.4))


func spawn(kind: String, at: Vector3) -> Foe:
	var spec: Dictionary = rules["foes"][kind]
	var minutes := seconds() / 60.0
	var f := Foe.new()
	f.id = _next_id
	_next_id += 1
	f.kind = kind
	f.pos = at
	f.prev = at
	f.max_hp = float(spec["hp"]) * (1.0 if kind == "sexton" else 1.0 + minutes * float(rules["horde"]["hp_per_minute"]))
	f.hp = f.max_hp
	f.damage = float(spec["damage"]) * (1.0 + minutes * float(rules["horde"]["damage_per_minute"]))
	f.speed = float(spec["speed"]) * rng.randf_range(0.9, 1.12)
	f.radius = float(spec["radius"])
	f.mass = float(spec["mass"])
	f.xp = int(spec["xp"])
	f.walk = rng.randf() * TAU
	f.clock = rng.randi() % 60
	foes.append(f)
	return f


func _index_foes() -> void:
	_grid.clear()
	for f: Foe in foes:
		var key := Vector2i(floori(f.pos.x / HASH), floori(f.pos.z / HASH))
		if _grid.has(key):
			(_grid[key] as Array).append(f)
		else:
			_grid[key] = [f]


func around(at: Vector3, r: float) -> Array[Foe]:
	var out: Array[Foe] = []
	var r2 := r * r
	for z: int in range(floori((at.z - r) / HASH), floori((at.z + r) / HASH) + 1):
		for x: int in range(floori((at.x - r) / HASH), floori((at.x + r) / HASH) + 1):
			for f: Foe in _grid.get(Vector2i(x, z), []):
				if not f.dead and Vector2(f.pos.x - at.x, f.pos.z - at.z).length_squared() <= r2:
					out.append(f)
	return out


func nearest(at: Vector3, r: float) -> Foe:
	var best: Foe = null
	var least := INF
	for f: Foe in around(at, r):
		var d := f.pos.distance_squared_to(at)
		if d < least:
			least = d
			best = f
	return best


func _foes_step() -> void:
	var slow := float(rules["ultimate"]["rite"]["slow"]) if action in ["special", "dark_shift"] else 1.0
	var far := pow(float(rules["horde"]["ring"][1]) + 14.0, 2)
	for f: Foe in foes:
		if f.dead:
			continue
		f.prev = f.pos
		f.flash = maxi(0, f.flash - 1)
		f.censer_wait = maxi(0, f.censer_wait - 1)
		if f.rise > 0:
			f.rise -= 1
			continue
		var to := Vector2(pos.x - f.pos.x, pos.z - f.pos.z)
		var dist := to.length()
		if to.length_squared() > far and f != boss:  # left behind: comes back out of the ground ahead
			f.pos = _ring_spot()
			f.prev = f.pos
			f.rise = 30
			continue
		var dir := to / maxf(dist, 0.001)
		f.face = f.face.lerp(dir, 0.15 * slow)
		var go := dir * f.speed * slow
		if rules["foes"][f.kind].has("slam"):
			if _big_one(f, dist, slow):
				go = Vector2.ZERO
		if dist < f.radius + 0.35:
			go = Vector2.ZERO
		f.pos += (Vector3(go.x, 0, go.y) + f.push) / 60.0
		f.push *= 0.86
		if (f.id + t) % 2 == 0:  # they do not stand inside each other
			for o: Foe in _grid.get(Vector2i(floori(f.pos.x / HASH), floori(f.pos.z / HASH)), []):
				if o != f and not o.dead:
					var gap := Vector2(f.pos.x - o.pos.x, f.pos.z - o.pos.z)
					var want := (f.radius + o.radius) * 0.95
					var l := gap.length()
					if l < want:
						gap = gap / l if l > 0.01 else Vector2.RIGHT.rotated(f.id)
						var give := (want - l) * 0.5 * o.mass / (f.mass + o.mass)
						f.pos += Vector3(gap.x, 0, gap.y) * give
		f.pos = terrain.push_out(f.pos, f.radius * 0.8, 9.0, true)
		var ground := terrain.floor_at(f.pos, 99.0, 0.0)
		f.pos.y = move_toward(f.pos.y, ground, 0.09 if ground > f.pos.y else 0.2) if absf(ground - f.pos.y) < 4.0 else ground
		f.walk += go.length() / 60.0 * 3.4
		f.bite -= 1
		if f.bite <= 0 and slow == 1.0 and f.windup == 0 and dist < f.radius + 0.75 and absf(f.pos.y - pos.y) < 1.5:
			f.bite = 45
			_hurt(f.damage, f.pos, f.kind)
	foes = foes.filter(func(f: Foe) -> bool: return not f.dead)


## Wardens and the Sexton: a slow blow that marks the ground first. Jump over the shock or be elsewhere.
func _big_one(f: Foe, dist: float, slow: float) -> bool:
	if slow < 1.0:
		return true
	var spec: Dictionary = rules["foes"][f.kind]
	var slam: Dictionary = spec["slam"]
	f.clock += 1
	if f.windup > 0:
		f.windup -= 1
		return true
	if f.clock >= int(slam["every"]) and dist < float(slam["range"]):
		f.clock = 0
		f.windup = int(slam["windup"])
		f.windup_len = f.windup
		var ahead := Vector3(f.face.x, 0, f.face.y).normalized() * float(slam["radius"]) * 0.45
		zones.append({"pos": terrain.grounded(f.pos + ahead), "r": float(slam["radius"]), "t": 0, "len": int(slam["windup"]), "damage": f.damage * 1.3, "foe": f})
		return true
	if spec.has("call") and t % int(spec["call"]["every"]) == 0:
		for i: int in int(spec["call"]["count"]):
			var a := TAU * i / float(spec["call"]["count"])
			spawn("cur" if f.hp < f.max_hp * 0.5 else "husk", terrain.grounded(pos + Vector3(cos(a), 0, sin(a)) * 9.0))
		events.append({"e": "call", "pos": f.pos})
	return false


func _zones_step() -> void:
	if busy():
		return
	for z: Dictionary in zones:
		z["t"] += 1
		if (z["foe"] as Foe).dead:
			z["t"] = 9999
		elif z["t"] == z["len"]:
			events.append({"e": "slam", "pos": z["pos"], "r": z["r"]})
			if _flat(pos, z["pos"]) < z["r"] and pos.y < z["pos"].y + 1.0 and not z.has("shielded"):
				_hurt(z["damage"], z["pos"], (z["foe"] as Foe).kind + " slam")
	zones = zones.filter(func(z: Dictionary) -> bool: return z["t"] < z["len"])


# --- places and souls -----------------------------------------------------------------------------

func _places() -> void:
	var m: Dictionary = rules["map"]
	for b: Dictionary in terrain.bells:
		if b["done"]:
			continue
		if _flat(pos, b["pos"]) < float(m["bell_radius"]):
			b["charge"] += 1.0 / float(m["bell_ticks"])
			if b["charge"] >= 1.0:
				b["done"] = true
				pending += 1
				events.append({"e": "bell", "pos": b["pos"]})
				_blast(b["pos"], 12.0, 60.0, 12.0, "bell")
		else:
			b["charge"] = maxf(0.0, b["charge"] - 0.004)


func _use() -> void:
	if phase != "run" or busy():
		return
	var here := in_reach()
	match here.get("kind", ""):
		"gate":
			boss_called = true
			var ahead := (pos - terrain.gate).normalized() * -5.0
			boss = spawn("sexton", terrain.grounded(terrain.gate + ahead))
			boss.rise = 80
			events.append({"e": "boss", "pos": terrain.gate})
		"reliquary":  # a price in blood, never the last drop
			terrain.reliquaries[here["index"]]["done"] = true
			var price := minf(max_hp * float(rules["map"]["reliquary_price"]), hp - 1.0)
			hp -= price
			pending += 1
			dry = int(rules["offer"]["pity_after"])  # paid in blood: at least one Epic
			events.append({"e": "reliquary", "pos": pos, "n": price})


func _gems_step() -> void:
	var reach: float = float(rules["player"]["magnet"]) * stats["magnet"]
	var heart := pos + Vector3.UP * 0.8
	for g: Dictionary in gems:
		g["prev"] = g["pos"]
		var d: float = g["pos"].distance_to(heart)
		if g["pull"] > 0.0 or d < reach:
			g["pull"] = minf(g["pull"] + 0.9, 26.0)
			g["pos"] = g["pos"].move_toward(heart, g["pull"] / 60.0)
			if d < 0.6:
				xp += g["v"]
				g["v"] = 0
				events.append({"e": "soul", "pos": g["pos"]})
	gems = gems.filter(func(g: Dictionary) -> bool: return g["v"] > 0)
	while xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		pending += 1
		events.append({"e": "level", "pos": pos})


# --- level-up offers ------------------------------------------------------------------------------

func _open_offer() -> void:
	if phase == "run":
		pending -= 1
	phase = "choice"
	offer.clear()
	var pool: Array[String] = []
	var o: Dictionary = rules["offer"]
	for id: String in rules["weapons"]:
		if weapons.has(id) or weapons.size() < int(o["weapon_slots"]):
			pool.append("w:" + id)
			if weapons.has(id):  # what she carries comes up more often
				pool.append("w:" + id)
	for id: String in rules["vows"]:
		if vows.has(id) or vows.size() < int(o["vow_slots"]):
			pool.append("v:" + id)
	var best := 0
	while offer.size() < 3 and not pool.is_empty():
		var rarity := _roll_rarity()
		if offer.size() == 2 and best < 2 and dry >= int(o["pity_after"]):  # the promised Epic: never a new weapon, those have no rarity
			rarity = maxi(rarity, 2)
			pool = pool.filter(func(x: String) -> bool: return x.begins_with("v:") or weapons.has(x.substr(2)))
		var pick := pool[rng.randi() % pool.size()]
		pool = pool.filter(func(x: String) -> bool: return x != pick)
		offer.append(_card(pick, rarity))
		best = maxi(best, offer[-1]["rarity"])
	dry = 0 if best >= 2 else dry + 1
	events.append({"e": "offer"})


func _roll_rarity() -> int:
	var roll := rng.randf()
	var list: Array = rules["offer"]["rarities"]
	for i: int in list.size():
		roll -= float(list[i]["odds"])
		if roll < 0.0:
			return i
	return 0


func _card(pick: String, rarity: int) -> Dictionary:
	var id := pick.substr(2)
	var r: Dictionary = rules["offer"]["rarities"][rarity]
	var power := float(r["power"])
	if pick.begins_with("v:"):
		var v: Dictionary = rules["vows"][id]
		var add := float(v["add"]) * power
		var line := "%s +%s" % [v["text"], ("%.1f" % add).trim_suffix(".0") if v.get("flat", false) else "%d%%" % roundi(add * 100.0)]
		return {"kind": "vow", "id": id, "name": v["name"], "text": line, "rarity": rarity, "level": int(vows.get(id, 0)) + 1, "add": {v["stat"]: add}}
	var w: Dictionary = rules["weapons"][id]
	if not weapons.has(id):
		return {"kind": "weapon", "id": id, "name": w["name"], "text": w["text"], "rarity": 0, "level": 1, "add": {}, "new": true}
	var add := {}
	var lines: Array[String] = []
	for g: String in w["grow"]:
		var much := float(w["grow"][g]) * power
		if g == "count":
			much = float(maxi(1, roundi(much)))
			lines.append("+%d %s" % [int(much), {"wisps": "wisp", "thorns": "eruption", "censers": "censer"}[id] + ("s" if much > 1.0 else "")])
		else:
			lines.append({"damage": "Damage +%d%%", "area": "Area +%d%%", "cooldown": "Cooldown -%d%%"}[g] % roundi(absf(much) * 100.0))
		add[g] = much
	# Commons improve one thing, better cards more
	while add.size() > (1 if rarity == 0 else 2 if rarity < 3 else 3):
		var k := rng.randi() % add.size()
		add.erase(add.keys()[k])
		lines.remove_at(k)
	return {"kind": "weapon", "id": id, "name": w["name"], "text": "\n".join(lines), "rarity": rarity, "level": int(weapons[id]["level"]) + 1, "add": add}


func _pick(n: int) -> void:
	if phase != "choice" or n < 0 or n >= offer.size():
		return
	var c := offer[n]
	if c["kind"] == "vow":
		vows[c["id"]] = int(vows.get(c["id"], 0)) + 1
		for s: String in c["add"]:
			if s == "max_hp":
				max_hp += c["add"][s]
				hp += c["add"][s]
			stats[s] += c["add"][s]
	elif c.get("new", false):
		add_weapon(c["id"])
	else:
		var w: Dictionary = weapons[c["id"]]
		w["level"] += 1
		for g: String in c["add"]:
			if g == "count":
				w["count"] += c["add"][g]
			else:
				w[g] *= 1.0 + float(c["add"][g])
	offer.clear()
	phase = "run"
	iframes = maxi(iframes, 30)
	events.append({"e": "picked", "pos": pos})


# --- small things ---------------------------------------------------------------------------------

func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _dir_to(f: Foe) -> Vector3:
	var d := f.pos - pos
	d.y = 0.0
	return d.normalized() if d.length_squared() > 0.0001 else facing


func state_string() -> String:
	var sum := 0.0
	for f: Foe in foes:
		sum += f.pos.x + f.pos.z * 1.7 + f.hp
	return "t=%d phase=%s pos=(%.3f,%.3f,%.3f) hp=%.2f level=%d kills=%d foes=%d sum=%.3f weapons=%s" % [t, phase, pos.x, pos.y, pos.z, hp, level, kills,
		foes.size(), sum, ",".join(weapons.keys())]
