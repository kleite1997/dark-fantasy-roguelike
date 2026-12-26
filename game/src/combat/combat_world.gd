class_name CombatWorld
extends Node3D
## Shared combat core for every M1 Combat Lab variant: spawns the test fight from data, ticks all units in a
## fixed order, resolves hits, projectiles, fields, telegraphs, Resonance (Ashbrand) and win/lose, and logs
## telemetry. Variants (LabMode) only decide time scale, who gets orders and how input is read.

const DATA_PATH: String = "res://data/combat/m1_lab.json"
const ARENA_PATH: String = "res://data/arenas/m1_lab_arena.json"
const PALETTES: Dictionary = {
	"striker": {"id": "striker", "skin": Color(0.96, 0.86, 0.80), "hair": Color(0.86, 0.86, 0.92), "cloth": Color(0.16, 0.10, 0.20), "accent": Color(0.85, 0.15, 0.20)},
	"guardian": {"id": "guardian", "skin": Color(0.55, 0.45, 0.39), "hair": Color(0.25, 0.22, 0.2), "cloth": Color(0.28, 0.3, 0.34), "accent": Color(0.75, 0.65, 0.35)},
	"caster": {"id": "caster", "skin": Color(0.6, 0.5, 0.46), "hair": Color(0.42, 0.1, 0.1), "cloth": Color(0.12, 0.14, 0.22), "accent": Color(1.0, 0.55, 0.2)},
	"grunt": {"id": "grunt", "skin": Color(0.27, 0.3, 0.28), "hair": Color(0.12, 0.11, 0.12), "cloth": Color(0.3, 0.12, 0.1), "accent": Color(0.75, 0.3, 0.2)},
	"elite": {"id": "elite", "skin": Color(0.24, 0.24, 0.28), "hair": Color(0.2, 0.18, 0.22), "cloth": Color(0.15, 0.12, 0.14), "accent": Color(0.75, 0.2, 0.75)},
}

signal fight_ended(result: String)

var data: Dictionary = {}
var arena: Arena
var grid: TacticalGrid
var elite_grid: TacticalGrid
var rig: CameraRig
var mode: LabMode
var units: Array[Unit] = []
var party: Array[Unit] = []
var enemies: Array[Unit] = []
var controlled_index: int = 0
var selected_index: int = 0  # character receiving orders in planning views
var aim_cell: Vector2i = Vector2i(-1, -1)
var focus_target: Unit = null
var focus_time: float = 0.0
var fight_time: float = 0.0  # game frames
var real_frames: int = 0
var result: String = ""
var omen: bool = false
var resonance_ready: float = 0.0
var resonance_cooldown: float = 0.0
var resonance_target: Unit = null
var swap_lockout: float = 0.0
var telemetry: Dictionary = {}

var _waves_spawned: int = 0
var _next_id: int = 0
var _tokens: Dictionary = {}  # target id -> Array of grunt ids attacking
var _token_granted: Dictionary = {}  # grunt id -> fight_time of the grant
var _buffer: Dictionary = {}  # player action -> real frames left (input buffer, also counts during hitstop)
var _projectiles: Array[Dictionary] = []
var _fields: Array[Dictionary] = []
var _telegraphs: Array[Dictionary] = []  # {unit, node, radius, until}
var _buffs: Array[Dictionary] = []
var _flash: Array = []
var _hitstop: float = 0.0
var _fx: Node3D


func setup(p_rig: CameraRig, p_mode: LabMode, p_omen: bool) -> void:
	rig = p_rig
	mode = p_mode
	omen = p_omen
	data = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	arena = Arena.new()
	arena.name = "Arena"
	add_child(arena)
	arena.load_from_json(ARENA_PATH)
	grid = TacticalGrid.new(arena)
	elite_grid = TacticalGrid.new(arena, 0)
	_fx = Node3D.new()
	_fx.name = "FX"
	add_child(_fx)
	var starts: Dictionary = arena.data["party_start"]
	for role: String in ["striker", "guardian", "caster"]:
		var s: Array = starts[role]
		var u := _spawn("party", role, data["party"][role], Vector2i(int(s[0]), int(s[1])))
		party.append(u)
	rig.camera.size = party[0].snap_camera_size(rig.camera.size)
	telemetry = {"mode": mode.code, "omen": omen, "build": Replay.build_id(), "hits_taken": 0,
		"hits_taken_telegraphed": 0, "orders": 0, "swaps": 0, "ashbrands": 0, "ready_windows": 0,
		"slam_cancels": 0, "slam_hits": 0, "pit_kills": 0, "perfect_dodges": 0, "frames_scale_1": 0,
		"frames_scale_slow": 0, "frames_frozen": 0, "anchor_specials": 0, "party_downs": 0}
	_spawn_waves()
	mode.attach(self)


func _spawn(team: String, role: String, stats: Dictionary, c: Vector2i) -> Unit:
	var u := Unit.new()
	var height := 2.05 if role == "elite" else (1.3 if role == "grunt" else 1.45)
	u.setup(self, _next_id, team, role, stats, PALETTES[role], height)
	_next_id += 1
	u.position = arena.cell_center(c) + Vector3(0, 0.05, 0)
	u.facing = Vector3(1, 0, 0) if team == "party" else Vector3(-1, 0, 0)
	add_child(u)
	units.append(u)
	if team == "enemy":
		enemies.append(u)
	u.died.connect(_on_died)
	return u


func _spawn_waves() -> void:
	var waves: Array = arena.data["waves"]
	while _waves_spawned < waves.size() and fight_time >= float(waves[_waves_spawned]["frame"]):
		var wv: Dictionary = waves[_waves_spawned]
		for role: String in ["grunt", "elite"]:
			for c: Array in wv.get(role, []):
				_spawn("enemy", role, data["enemies"][role], Vector2i(int(c[0]), int(c[1])))
		_waves_spawned += 1


# --- queries used by brains and modes ------------------------------------------------------------

func controlled() -> Unit:
	return party[controlled_index] if controlled_index < party.size() else null


func unit_by_id(uid: int) -> Unit:
	for u: Unit in units:
		if u.id == uid:
			return u
	return null


func nearest_enemy(from: Unit, radius: float) -> Unit:
	return _nearest(from, enemies, radius)


func nearest_party(from: Unit, radius: float) -> Unit:
	return _nearest(from, party, radius)


func _nearest(from: Unit, pool: Array[Unit], radius: float) -> Unit:
	var best: Unit = null
	var best_d := radius
	for u: Unit in pool:
		if not u.alive() or u == from:
			continue
		var d := _flat(u.global_position - from.global_position).length()
		if d <= best_d:
			best_d = d
			best = u
	return best


func soft_lock(from: Unit, radius: float) -> Unit:
	var pool: Array[Unit] = enemies if from.team == "party" else party
	var best: Unit = null
	var best_score := 1e9
	for u: Unit in pool:
		if not u.alive():
			continue
		var to := _flat(u.global_position - from.global_position)
		if to.length() > radius:
			continue
		var score := to.length() - from.facing.dot(to.normalized()) * 0.8
		if score < best_score:
			best_score = score
			best = u
	return best


func aim_point_for(u: Unit) -> Vector3:
	if aim_cell.x >= 0 and arena.in_bounds(aim_cell):
		return arena.cell_center(aim_cell)
	var t: Unit = soft_lock(u, 6.0)
	return t.global_position if t != null else u.global_position + u.facing * 2.0


func taunter_near(e: Unit) -> Unit:
	for b: Dictionary in _buffs:
		if b["kind"] == "bulwark" and (b["unit"] as Unit).alive():
			if _flat((b["unit"] as Unit).global_position - e.global_position).length() <= float(b["radius"]):
				return b["unit"]
	return null


func aggro_bonus(_e: Unit) -> float:
	return 2.0 if fight_time > 600.0 else 0.0


func take_attack_token(g: Unit, t: Unit) -> bool:
	var cap := int(g.stats.get("attack_tokens_per_target", 2))
	var holders: Array = _tokens.get(t.id, [])
	# A token is held from the tick it is granted until the grunt's attack ends (brains all decide before
	# any unit ticks, so a grant from earlier this tick must still count).
	holders = holders.filter(func(gid: int) -> bool:
		var gu := unit_by_id(gid)
		return gu != null and gu.alive() and ((gu.state == Unit.State.ACTION and gu.action_name == "attack") \
			or float(_token_granted.get(gid, -1.0)) == fight_time))
	if g.id in holders or holders.size() < cap:
		if not g.id in holders:
			holders.append(g.id)
		_token_granted[g.id] = fight_time
		_tokens[t.id] = holders
		return true
	_tokens[t.id] = holders
	return false


## Direction toward a point along the grid path (units cannot climb more than their step limit).
func steer(u: Unit, target: Vector3) -> Vector3:
	var g := elite_grid if u.role == "elite" else grid
	var from := u.cell()
	var to := arena.world_to_cell(target)
	var dir := _flat(target - u.global_position)
	if from != to and arena.in_bounds(from) and arena.in_bounds(to):
		var p: Array[Vector2i] = g.path(from, to)
		if p.size() >= 2:
			dir = _flat(arena.cell_center(p[1]) - u.global_position)
		elif p.is_empty() and dir.length() > 1.5:
			return Vector3.ZERO  # unreachable (e.g. elite and a ledge): hold position
	return dir.normalized() if dir.length() > 0.05 else Vector3.ZERO


## Allies notice a telegraph only after their reaction time (ally_ai.reaction frames).
func escape_telegraph(u: Unit) -> Vector3:
	var reaction := float(data["ally_ai"].get("reaction", 36))
	for t: Dictionary in _telegraphs:
		if fight_time - float(t["born"]) < reaction:
			continue
		if in_telegraph(t, u.global_position, 0.35):
			var d := _flat(u.global_position - (t["center"] as Vector3))
			return d.normalized() if d.length() > 0.05 else Vector3(1, 0, 0)
	return Vector3.ZERO


func in_telegraph(t: Dictionary, p: Vector3, margin: float) -> bool:
	var d := _flat(p - (t["center"] as Vector3))
	if d.length() > float(t["radius"]) + margin:
		return false
	if float(t["arc"]) >= 360.0 or d.length() < 0.3:
		return true
	return rad_to_deg((t["facing"] as Vector3).angle_to(d.normalized())) <= float(t["arc"]) * 0.5 + 10.0


# --- input buffer (controlled character) ---------------------------------------------------------

const BUFFERED: Array[String] = ["attack", "heavy", "dodge", "special", "pact"]


func _update_buffer() -> void:
	var n := int(data["rules"].get("input_buffer", 6))
	for k: String in _buffer.keys():
		_buffer[k] = int(_buffer[k]) - 1
		if int(_buffer[k]) <= 0:
			_buffer.erase(k)
	for a: String in BUFFERED:
		if Replay.just_pressed(a):
			_buffer[a] = n


func buffered(action: String) -> bool:
	return _buffer.has(action)


func consume_buffer(action: String) -> void:
	_buffer.erase(action)


# --- frame step -----------------------------------------------------------------------------------

## Called once per physics frame by the lab scene. dt = game frames to simulate (0, 0.25 or 1).
func step(dt: float) -> void:
	real_frames += 1
	if dt <= 0.0:
		telemetry["frames_frozen"] += 1
	elif dt < 1.0:
		telemetry["frames_scale_slow"] += 1
	else:
		telemetry["frames_scale_1"] += 1
	_update_buffer()
	if result != "" or dt <= 0.0:
		_update_visuals()
		return
	if _hitstop > 0.0:
		_hitstop -= dt
		_update_visuals()
		return
	fight_time += dt
	swap_lockout = maxf(0.0, swap_lockout - dt)
	resonance_ready = maxf(0.0, resonance_ready - dt)
	resonance_cooldown = maxf(0.0, resonance_cooldown - dt)
	focus_time = maxf(0.0, focus_time - dt)
	if focus_time <= 0.0:
		focus_target = null
	_spawn_waves()
	for u: Unit in units:
		if not u.alive():
			continue
		if u.team == "party":
			u.intent = Brains.player(u, self) if u == controlled() else Brains.ally(u, self)
		else:
			u.intent = Brains.enemy(u, self)
	for u: Unit in units:
		u.tick(dt)
	_tick_projectiles(dt)
	_tick_fields(dt)
	_tick_buffs(dt)
	_tick_telegraphs()
	_tick_flash(dt)
	_check_end()
	_update_visuals()


func _update_visuals() -> void:
	var fwd := rig.ground_forward()
	var right := rig.ground_right()
	for u: Unit in units:
		u.update_visual(fwd, right, true)


# --- actions --------------------------------------------------------------------------------------

func on_action_started(u: Unit, key: String) -> void:
	if u == controlled():
		consume_buffer({"light": "attack", "heavy": "heavy", "special": "special", "dark_shift": "pact", "dark_end": "pact"}.get(key, key))
	if u.team != "enemy":
		return
	var a: Dictionary = u.action
	if key == "grave_slam":
		_add_telegraph(u, u.global_position, u.facing, float(a["radius"]), 360.0, float(a["telegraph"]), "SLAM")
	else:
		# The decal is the exact hitbox used by _melee: a sector of the attack's range and arc.
		_add_telegraph(u, u.global_position, u.facing, float(a.get("range", 1.4)), float(a.get("arc", 100)),
			float(a.get("startup", 20)), key.to_upper())


func on_dodge(u: Unit) -> void:
	if u == controlled():
		consume_buffer("dodge")
	if u.team == "party":
		mode.on_party_dodge(u)


func fire_action(u: Unit, key: String, a: Dictionary, aim: Vector3) -> void:
	match key:
		"light", "heavy", "attack", "cleave":
			if a.has("projectile_speed"):
				_spawn_projectile(u, a, aim)
			elif a.has("radius") and u.role == "caster":
				_area_hit(u, _clamp_reach(u, aim, float(a.get("range", 6))), float(a["radius"]), a, false)
			else:
				_melee(u, a)
		"dark_shift":
			_area_hit(u, u.global_position, float(a["radius"]), a, false)
			_hitstop = maxf(_hitstop, float(data["rules"]["hitstop"]["heavy"]))
		"grave_slam":
			_remove_telegraph(u)
			_area_hit(u, u.global_position, float(a["radius"]), a, true)
		"special":
			_fire_special(u, a, aim)
		"ashbrand":
			_area_hit(u, aim, float(a["radius"]), a, false)
			telemetry["ashbrands"] += 1
			for t: Dictionary in _telegraphs.duplicate():
				var src: Unit = t["unit"]
				if _flat(src.global_position - aim).length() <= float(a["radius"]) + 1.0 and src.action_name == "grave_slam":
					src.action_fired = true
					src.stagger(float(src.stats.get("stagger", 60)))
					_remove_telegraph(src)
					telemetry["slam_cancels"] += 1
			_spawn_ring(aim, float(a["radius"]), Color(1.0, 0.5, 0.1), 30.0)
	if u.team == "enemy" and key != "grave_slam":
		_remove_telegraph(u)


func _fire_special(u: Unit, a: Dictionary, aim: Vector3) -> void:
	match str(a.get("id", "")):
		"silent_rite":
			_area_hit(u, u.global_position, float(a["radius"]), a, false)
			telemetry_add("silent_rites", 1)
		"rend":
			pass  # handled as a dash sweep inside Unit
		"bulwark":
			_buffs.append({"kind": "bulwark", "unit": u, "radius": float(a["radius"]), "until": fight_time + float(a["duration"]),
				"mult": float(a["damage_taken_mult"])})
			_spawn_ring(u.global_position, float(a["radius"]), Color(0.9, 0.8, 0.4), float(a["duration"]))
		"cinder_field":
			var c := _clamp_reach(u, aim, float(a["range"]))
			_fields.append({"owner": u, "center": c, "radius": float(a["radius"]), "until": fight_time + float(a["duration"]),
				"next": fight_time, "tick": float(a["tick"]), "damage": float(a["tick_damage"]), "slow": float(a["slow"])})
			_spawn_ring(c, float(a["radius"]), Color(1.0, 0.35, 0.1), float(a["duration"]))


func melee_sweep(u: Unit, a: Dictionary, hit_set: Array) -> void:
	for t: Unit in _opponents(u):
		if t in hit_set or not t.alive():
			continue
		if _flat(t.global_position - u.global_position).length() <= float(a.get("range", 1.2)):
			hit_set.append(t)
			_hit(u, t, a, 0.0)


func _melee(u: Unit, a: Dictionary) -> void:
	var hit_any := false
	for t: Unit in _opponents(u):
		if not t.alive():
			continue
		var to := _flat(t.global_position - u.global_position)
		var reach := float(a.get("range", 1.5)) + (0.4 if t.role == "elite" else 0.0)  # elite body is wider
		if to.length() <= reach and (to.length() < 0.3 or rad_to_deg(u.facing.angle_to(to.normalized())) <= float(a.get("arc", 100)) * 0.5):
			_hit(u, t, a, float(a.get("startup", 0)) if u.team == "enemy" else 0.0)
			hit_any = true
	if u.team == "party" and not u.dark:  # her drawings carry their own cut
		_spawn_slash(u, float(a.get("range", 1.5)), hit_any)


func _area_hit(u: Unit, center: Vector3, radius: float, a: Dictionary, is_slam: bool) -> void:
	for t: Unit in _opponents(u):
		if not t.alive():
			continue
		if _flat(t.global_position - center).length() > radius:
			continue
		if is_slam and t.steps_above(u) >= int(a.get("immune_if_steps_above", 2)):
			continue
		_hit(u, t, a, float(a.get("telegraph", 0)) if u.team == "enemy" else 0.0)
		if is_slam:
			telemetry["slam_hits"] += 1
	_spawn_ring(center, radius, Color(1, 0.2, 0.2) if u.team == "enemy" else Color(1, 0.7, 0.3), 12.0)


## tele_frames: how long the attack's danger zone was shown before it hit (0 = no telegraph).
func _hit(src: Unit, t: Unit, a: Dictionary, tele_frames: float) -> void:
	if t.is_invulnerable():
		if t.team == "party" and t.state_time <= float(data["rules"]["perfect_dodge_window"]) + t.iframes.x:
			telemetry["perfect_dodges"] += 1
			mode.on_perfect_dodge(t)
		return
	var dmg := float(a.get("damage", 0))
	var steps := src.steps_above(t)
	if steps > 0:
		var el: Dictionary = data["rules"]["elevation"]
		dmg *= 1.0 + minf(float(el["max_bonus"]), float(el["damage_bonus_per_step_above"]) * steps)
	for b: Dictionary in _buffs:
		if b["kind"] == "bulwark" and b["unit"] == t:
			dmg *= float(b["mult"])
	var kb := Vector3.ZERO
	if a.has("knockback"):
		kb = _flat(t.global_position - src.global_position).normalized() * float(a["knockback"]) * 60.0 / 12.0
	var stagger := float(a.get("knockdown", 0)) if a.has("knockdown") else (12.0 if dmg >= 15.0 else 8.0)
	t.take_hit(dmg, float(a.get("poise", 10)), kb, stagger)
	if t.team == "party":
		telemetry["hits_taken"] += 1
		if tele_frames >= 20.0:
			telemetry["hits_taken_telegraphed"] += 1
		if tele_frames >= 75.0:
			telemetry_add("hits_taken_telegraph_75", 1)
		if src.role == "elite":
			telemetry_add("elite_hits_taken", 1)
	else:
		mode.on_party_hit_landed(src)
		if src.dark:
			src.pact_feed()
	if src == controlled() or t == controlled():
		var hs: Dictionary = data["rules"]["hitstop"]
		_hitstop = maxf(_hitstop, float(hs.get("resonance", 10)) if a.get("resonance", false) else float(hs.get("heavy" if dmg >= 20.0 else "light", 3)))
	_resonance_hit(src, t)


func _opponents(u: Unit) -> Array[Unit]:
	return enemies if u.team == "party" else party


# --- resonance: Ashbrand (caster marks, striker opens the window, R fires) -----------------------

func _resonance_hit(src: Unit, t: Unit) -> void:
	if src.team != "party" or not t.alive():
		return
	var r: Dictionary = data["resonance"]
	if src.role == "caster":
		t.kindle_time = float(r["mark_duration"])
	elif src.role == "striker" and not src.dark and t.kindle_time > 0.0 and resonance_cooldown <= 0.0:
		if resonance_ready <= 0.0:
			telemetry["ready_windows"] += 1
		resonance_ready = float(r["ready_window"])
		resonance_target = t


func resonance_available() -> bool:
	if resonance_ready <= 0.0 or resonance_cooldown > 0.0 or resonance_target == null or not resonance_target.alive():
		return false
	var s := _party_role("striker")
	var c := _party_role("caster")
	if s == null or c == null or not s.alive() or not c.alive() or s.dark:  # the Pact silences the bond
		return false
	return _flat(s.global_position - c.global_position).length() <= float(data["resonance"]["max_pair_distance"])


func try_resonate() -> bool:
	if not resonance_available():
		return false
	var r: Dictionary = data["resonance"]
	var s := _party_role("striker")
	var c := _party_role("caster")
	if not s.ready_to_act():
		return false
	var a := {"startup": r["startup"], "active": 1, "recovery": 12, "damage": r["damage"], "poise": r["poise"],
		"radius": r["radius"], "resonance": true}
	s.action_name = "ashbrand"
	s.action = a
	s.action_target = resonance_target.global_position
	s.action_fired = false
	s.state = Unit.State.ACTION
	s.state_time = 0.0
	s.root_time = float(r["startup"])
	c.root_time = float(r["startup"])
	s.cooldowns["special"] = float(s.stats["special"]["cooldown"])
	c.cooldowns["special"] = float(c.stats["special"]["cooldown"])
	resonance_cooldown = float(r["cooldown"])
	resonance_ready = 0.0
	return true


func _party_role(role: String) -> Unit:
	for u: Unit in party:
		if u.role == role:
			return u
	return null


# --- projectiles, fields, buffs, telegraphs ------------------------------------------------------

func _spawn_projectile(u: Unit, a: Dictionary, aim: Vector3) -> void:
	var dir := _flat(aim - u.global_position)
	dir = dir.normalized() if dir.length() > 0.05 else u.facing
	var mesh := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.12
	sm.height = 0.24
	mesh.mesh = sm
	mesh.material_override = _unshaded(Color(1.0, 0.55, 0.2))
	mesh.position = u.global_position + Vector3(0, 1.0, 0)
	_fx.add_child(mesh)
	_projectiles.append({"owner": u, "pos": u.global_position + Vector3(0, 1.0, 0), "dir": dir,
		"speed": float(a["projectile_speed"]), "left": float(a["range"]), "a": a, "node": mesh})


func _tick_projectiles(dt: float) -> void:
	for p: Dictionary in _projectiles.duplicate():
		var stepv: float = float(p["speed"]) * dt / 60.0
		p["pos"] = (p["pos"] as Vector3) + (p["dir"] as Vector3) * stepv
		p["left"] = float(p["left"]) - stepv
		(p["node"] as Node3D).position = p["pos"]
		var hit: Unit = null
		for t: Unit in _opponents(p["owner"]):
			if t.alive() and _flat(t.global_position - (p["pos"] as Vector3)).length() < (0.7 if t.role == "elite" else 0.45):
				hit = t
				break
		if hit != null:
			_hit(p["owner"], hit, p["a"], 0.0)
		if hit != null or float(p["left"]) <= 0.0:
			(p["node"] as Node3D).queue_free()
			_projectiles.erase(p)


func _tick_fields(_dt: float) -> void:
	for f: Dictionary in _fields.duplicate():
		if fight_time >= float(f["until"]):
			_fields.erase(f)
			continue
		for t: Unit in enemies:
			if t.alive() and _flat(t.global_position - (f["center"] as Vector3)).length() <= float(f["radius"]):
				t.slow_time = 10.0
				t.slow_amount = float(f["slow"])
		if fight_time >= float(f["next"]):
			f["next"] = float(f["next"]) + float(f["tick"])
			for t: Unit in enemies:
				if t.alive() and _flat(t.global_position - (f["center"] as Vector3)).length() <= float(f["radius"]):
					_hit(f["owner"], t, {"damage": f["damage"], "poise": 2}, 0.0)


func _tick_buffs(_dt: float) -> void:
	for b: Dictionary in _buffs.duplicate():
		if fight_time >= float(b["until"]) or not (b["unit"] as Unit).alive():
			_buffs.erase(b)


func _add_telegraph(u: Unit, center: Vector3, facing: Vector3, radius: float, arc: float, frames: float, label: String) -> void:
	_remove_telegraph(u)
	var node := MeshInstance3D.new()
	node.mesh = _sector_mesh(radius, arc)
	node.material_override = _unshaded(Color(0.9, 0.1, 0.1, 0.3), true)
	node.position = Vector3(center.x, arena.cell_top(arena.world_to_cell(center)) + 0.04, center.z)
	node.rotation.y = atan2(facing.x, facing.z)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var inner := MeshInstance3D.new()
	inner.mesh = _sector_mesh(radius, arc)
	inner.material_override = _unshaded(Color(1.0, 0.3, 0.1, 0.45), true)
	inner.position.y = 0.01
	inner.scale = Vector3(0.01, 1, 0.01)
	inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(inner)
	var lbl := Label3D.new()
	lbl.position.y = 0.4
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.font_size = 26
	lbl.outline_size = 8
	lbl.pixel_size = 0.006
	lbl.modulate = Color(1, 0.6, 0.5)
	lbl.add_to_group("world_text")
	node.add_child(lbl)
	_fx.add_child(node)
	_telegraphs.append({"unit": u, "node": node, "inner": inner, "label": lbl, "radius": radius, "arc": arc,
		"center": center, "facing": facing.normalized(), "frames": frames, "name": label, "born": fight_time})


static func _sector_mesh(radius: float, arc: float) -> ArrayMesh:
	var segs := maxi(8, int(arc / 10.0))
	var verts := PackedVector3Array()
	var half := deg_to_rad(minf(arc, 360.0)) * 0.5
	for i: int in segs:
		var a0 := -half + 2.0 * half * i / segs
		var a1 := -half + 2.0 * half * (i + 1) / segs
		verts.append(Vector3.ZERO)
		verts.append(Vector3(sin(a1), 0, cos(a1)) * radius)
		verts.append(Vector3(sin(a0), 0, cos(a0)) * radius)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


func _remove_telegraph(u: Unit) -> void:
	for t: Dictionary in _telegraphs.duplicate():
		if t["unit"] == u:
			(t["node"] as Node3D).queue_free()
			_telegraphs.erase(t)


func _tick_telegraphs() -> void:
	for t: Dictionary in _telegraphs.duplicate():
		var u: Unit = t["unit"]
		if not u.alive() or u.state != Unit.State.ACTION:
			_remove_telegraph(u)
			continue
		var k := clampf(u.state_time / maxf(1.0, float(t["frames"])), 0.0, 1.0)
		(t["inner"] as Node3D).scale = Vector3(maxf(0.01, k), 1, maxf(0.01, k))
		(t["label"] as Label3D).text = "%s %.1fs" % [t["name"], maxf(0.0, float(t["frames"]) - u.state_time) / 60.0]


func _spawn_ring(center: Vector3, radius: float, color: Color, frames: float) -> void:
	var node := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = maxf(0.05, radius - 0.08)
	tm.outer_radius = radius
	node.mesh = tm
	node.material_override = _unshaded(color)
	node.position = Vector3(center.x, arena.cell_top(arena.world_to_cell(center)) + 0.05, center.z)
	_fx.add_child(node)
	_flash.append({"node": node, "until": fight_time + frames})


func _spawn_slash(u: Unit, reach: float, hit: bool) -> void:
	var node := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(reach * 1.1, 0.05, 0.22)
	node.mesh = bm
	node.material_override = _unshaded(Color(1.0, 0.85, 0.45) if hit else Color(0.8, 0.8, 0.9, 0.6), not hit)
	node.position = u.global_position + u.facing * reach * 0.55 + Vector3(0, 0.8, 0)
	node.rotation.y = atan2(u.facing.x, u.facing.z)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fx.add_child(node)
	_flash.append({"node": node, "until": fight_time + 6.0})


func flash_off_later(u: Unit) -> void:
	_flash.append({"unit": u, "until": fight_time + 5.0})


func _tick_flash(_dt: float) -> void:
	for f: Dictionary in _flash.duplicate():
		if fight_time >= float(f["until"]):
			if f.has("node"):
				(f["node"] as Node3D).queue_free()
			else:
				(f["unit"] as Unit).flash_off()
			_flash.erase(f)


# --- events ---------------------------------------------------------------------------------------

func on_fell(u: Unit) -> void:
	var pit: Dictionary = data["rules"]["pit"]
	if u.team == "enemy":
		telemetry["pit_kills"] += 1
	u.fall_into_pit(float(pit["party_damage"]), float(pit["party_respawn"]))


func on_pact(_u: Unit, begins: bool) -> void:
	if begins:
		resonance_ready = 0.0
		telemetry_add("pacts", 1)


func on_stagger(_u: Unit) -> void:
	pass


func on_order_done(_u: Unit) -> void:
	pass


func telemetry_add(key: String, n: int) -> void:
	telemetry[key] = int(telemetry.get(key, 0)) + n


func _on_died(u: Unit) -> void:
	if u.team == "party":
		telemetry["party_downs"] += 1
		if u == controlled():
			swap_to_next_alive()
	_remove_telegraph(u)


func swap_to(index: int) -> bool:
	if index < 0 or index >= party.size() or index == controlled_index or not party[index].alive():
		return false
	if swap_lockout > 0.0:
		return false
	var old := controlled()
	controlled_index = index
	swap_lockout = float(data["rules"]["swap_lockout"])
	telemetry["swaps"] += 1
	mode.on_swap(old, controlled())
	rig.target = controlled()
	return true


func swap_to_next_alive() -> void:
	var old := controlled()
	for k: int in party.size():
		var idx := (controlled_index + 1 + k) % party.size()
		if party[idx].alive():
			controlled_index = idx
			rig.target = party[idx]
			telemetry["swaps"] += 1
			mode.on_swap(old, party[idx])
			return


func give_order(u: Unit, order: Dictionary, queue: bool, max_queue: int) -> void:
	if order.has("cell") and not order_cell_ok(u, Vector2i(int(order["cell"][0]), int(order["cell"][1]))):
		telemetry_add("orders_rejected", 1)
		return
	if not queue or max_queue <= 1:
		u.orders.clear()
	if u.orders.size() < max_queue:
		u.orders.append(order)
		telemetry["orders"] += 1


## A cell an ally can actually reach (in bounds, walkable, connected by the grid).
func order_cell_ok(u: Unit, c: Vector2i) -> bool:
	if not arena.in_bounds(c) or not arena.is_walkable(c):
		return false
	return c == u.cell() or not grid.path(u.cell(), c).is_empty()


func can_blink(u: Unit, c: Vector2i) -> bool:
	if not arena.in_bounds(c) or not arena.is_walkable(c):
		return false
	if c == u.cell():
		return true
	var p := grid.path(u.cell(), c)
	return not p.is_empty() and p.size() <= 6


## True if the unit can walk to the target's cell (or is already in melee reach).
func reachable(u: Unit, t: Unit) -> bool:
	var g := elite_grid if u.role == "elite" else grid
	return u.cell() == t.cell() or not g.path(u.cell(), t.cell()).is_empty()


func _check_end() -> void:
	var waves_done := _waves_spawned >= (arena.data["waves"] as Array).size()
	if waves_done and enemies.all(func(e: Unit) -> bool: return not e.alive()):
		_end("win")
	elif party.all(func(p: Unit) -> bool: return p.state == Unit.State.DOWNED and p.hp <= 0.0):
		_end("lose")
	elif fight_time >= float(data["rules"]["lab_cap_seconds"]) * 60.0:
		_end("timeout")


func _end(r: String) -> void:
	result = r
	telemetry["result"] = r
	telemetry["fight_seconds"] = snappedf(fight_time / 60.0, 0.01)
	telemetry["real_seconds"] = snappedf(real_frames / 60.0, 0.01)
	var line := JSON.stringify(telemetry)
	print("TELEMETRY %s" % line)
	var f := FileAccess.open("user://lab_telemetry.jsonl", FileAccess.READ_WRITE if FileAccess.file_exists("user://lab_telemetry.jsonl") else FileAccess.WRITE)
	if f != null:
		f.seek_end()
		f.store_line(line)
	fight_ended.emit(r)


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


func _clamp_reach(u: Unit, aim: Vector3, reach: float) -> Vector3:
	var d := _flat(aim - u.global_position)
	if d.length() > reach:
		d = d.normalized() * reach
	return u.global_position + d


static func _unshaded(c: Color, transparent: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	if transparent or c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func get_state_string() -> String:
	var orders := 0
	var cds := 0.0
	for u: Unit in units:
		orders += u.orders.size()
		for v: float in u.cooldowns.values():
			cds += v
	return "world t=%.2f res=%s orders=%d cds=%.2f res_cd=%.2f mode=%s tel=%s" % [fight_time, result, orders, cds,
		resonance_cooldown, mode.debug_state(), JSON.stringify(telemetry).md5_text()]
