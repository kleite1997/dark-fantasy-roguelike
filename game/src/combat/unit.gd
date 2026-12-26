class_name Unit
extends CharacterBody3D
## One combatant (party member or enemy) for the M1 Combat Lab. Shared by every combat variant.
## A brain (player, ally AI, enemy AI) fills `intent` each tick; the unit turns intent into actions using
## frame data from game/data/combat/m1_lab.json. Timers count game frames as floats and advance by
## TimeService.sim_scale per physics frame, so slow motion is smooth and replays stay deterministic.

enum State { IDLE, MOVE, ACTION, DODGE, HURT, KNOCKDOWN, DOWNED }

const GRAVITY: float = 20.0

signal died(unit: Unit)

var world: Node  # CombatWorld
var id: int = 0
var team: String = "party"  # "party" or "enemy"
var role: String = ""  # striker, guardian, caster, grunt, elite
var stats: Dictionary = {}
var brain: Object

var hp: float = 0.0
var max_hp: float = 0.0
var state: State = State.IDLE
var state_time: float = 0.0
var facing: Vector3 = Vector3(0, 0, 1)
var action_name: String = ""
var action: Dictionary = {}
var action_target: Vector3 = Vector3.ZERO
var action_fired: bool = false
var cooldowns: Dictionary = {}  # name -> frames left
var poise_damage: float = 0.0
var poise_idle: float = 0.0
var iframes: Vector2 = Vector2(-1, -1)
var dodge_dir: Vector3 = Vector3.ZERO
var knock: Vector3 = Vector3.ZERO
var knock_time: float = 0.0
var slow_time: float = 0.0
var slow_amount: float = 0.0
var kindle_time: float = 0.0
var root_time: float = 0.0
var stance: String = "aggressive"
var orders: Array = []
var anchored: bool = false
var armed_special: bool = false
var last_safe: Vector3 = Vector3.ZERO
var intent: Dictionary = {}
var display_height: float = 1.45
var combo_index: int = 0
var combo_timer: float = 0.0
var fall_speed: float = 0.0
## The Pact (stats "dark_form"): stronger, but it drinks her life and silences Resonance until she lets go.
var dark: bool = false
var _dark_ceiling: float = 0.0  # her life when she turned: hits give some back, never more than this
var _own_stats: Dictionary = {}
var _again_fired: bool = false
var ai_target: Unit = null
var ai_next_think: float = 0.0

## Pixel-art set of the striker, Seris. Empty = placeholder art; `--pixel=<dir>` shows another set.
const SERIS_SET: String = "res://assets/characters/seris/pixel/seris_64"
var _sprite: SpriteQuad
var _hp_label: Label3D
var _anim_clock: float = 0.0
var _hit_set: Array = []
var _hurt_total: float = 0.0
var _respawn_time: float = 0.0


func setup(p_world: Node, p_id: int, p_team: String, p_role: String, p_stats: Dictionary, palette: Dictionary, height: float = 1.45) -> void:
	world = p_world
	id = p_id
	team = p_team
	role = p_role
	stats = p_stats
	max_hp = float(stats["hp"])
	hp = max_hp
	display_height = height
	name = "%s_%d" % [role, id]
	_sprite = SpriteQuad.new()
	add_child(_sprite)
	if role == "striker":
		_sprite.pixel_dir = Args.get_value("pixel", SERIS_SET)
	_sprite.setup(palette, height)
	_hp_label = Label3D.new()
	_hp_label.position.y = height + 0.35
	_hp_label.pixel_size = 0.005
	_hp_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_hp_label.no_depth_test = true
	_hp_label.outline_size = 8
	_hp_label.font_size = 28
	_hp_label.add_to_group("world_text")
	add_child(_hp_label)


func _ready() -> void:
	add_to_group("state_dump")
	collision_layer = 2
	collision_mask = 1
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3 if role != "elite" else 0.55
	cap.height = 1.4
	shape.shape = cap
	shape.position.y = 0.7
	add_child(shape)
	floor_snap_length = 0.3
	last_safe = global_position
	_update_visual()


## Camera size near `size` that shows this unit's art pixels as whole screen pixels. Unchanged without a pixel set.
func snap_camera_size(size: float) -> float:
	if not _sprite.has_pixels():
		return size
	var view_h := get_viewport().get_visible_rect().size.y
	return _sprite.pixel_camera_size(_sprite.pixel_scale_for(display_height * view_h / size), view_h)


## Screen pixels per art pixel at this camera size (1 without a pixel set).
func art_pixel_on_screen(size: float) -> float:
	if not _sprite.has_pixels():
		return 1.0
	return float(_sprite.pixel_scale_for(display_height * get_viewport().get_visible_rect().size.y / size))


func alive() -> bool:
	return state != State.DOWNED


func cell() -> Vector2i:
	return world.arena.world_to_cell(global_position)


func steps_above(other: Unit) -> int:
	return world.arena.height_steps(cell()) - world.arena.height_steps(other.cell())


func is_invulnerable() -> bool:
	return (state == State.DODGE or state == State.ACTION) and state_time >= iframes.x and state_time < iframes.y


func ready_to_act() -> bool:
	return state == State.IDLE or state == State.MOVE


func cooldown(key: String) -> float:
	return float(cooldowns.get(key, 0.0))


# --- simulation step ------------------------------------------------------------------------------

func tick(dt: float) -> void:
	if dt <= 0.0:
		return
	_anim_clock += dt
	for k: String in cooldowns.keys():
		cooldowns[k] = maxf(0.0, float(cooldowns[k]) - dt)
	kindle_time = maxf(0.0, kindle_time - dt)
	slow_time = maxf(0.0, slow_time - dt)
	root_time = maxf(0.0, root_time - dt)
	poise_idle += dt
	combo_timer = maxf(0.0, combo_timer - dt)
	if team == "enemy" and poise_idle > float(stats.get("poise_regen_delay", 120)):
		poise_damage = maxf(0.0, poise_damage - float(stats.get("poise_regen_per_s", 20)) * dt / 60.0)
	if state == State.DOWNED:
		_tick_downed(dt)
		return
	if dark:
		_tick_pact(dt)
	var vel := Vector3.ZERO
	match state:
		State.IDLE, State.MOVE:
			vel = _tick_free()
		State.ACTION:
			_tick_action(dt)
		State.DODGE:
			vel = _tick_dodge()
		State.HURT, State.KNOCKDOWN:
			if state_time >= _hurt_total:
				_enter(State.IDLE)
	if knock_time > 0.0:
		vel += knock
		knock_time = maxf(0.0, knock_time - dt)
	var speed_mult := (1.0 - slow_amount) if slow_time > 0.0 else 1.0
	if state != State.DODGE:
		vel *= speed_mult
	_move(vel, dt)
	state_time += dt


func _tick_free() -> Vector3:
	if root_time > 0.0:
		return Vector3.ZERO
	var i := intent
	if i.has("enemy_action"):
		start_action(str(i["enemy_action"]), i.get("aim", global_position + facing))
		return Vector3.ZERO
	if i.get("dodge", false) and cooldown("dodge") <= 0.0:
		var mv: Vector3 = i.get("move", Vector3.ZERO)
		start_dodge(mv if mv.length() > 0.1 else facing)
		return Vector3.ZERO
	if i.get("pact", false) and try_pact():
		return Vector3.ZERO
	for key: String in ["special", "heavy", "light"]:
		if i.get(key, false) and cooldown(key) <= 0.0:
			start_action(key, i.get("aim", global_position + facing))
			return Vector3.ZERO
	var move: Vector3 = i.get("move", Vector3.ZERO)
	if move.length() > 0.1:
		facing = Vector3(move.x, 0.0, move.z).normalized()
		if state != State.MOVE:
			_enter(State.MOVE)
		return facing * float(stats["move_speed"]) * minf(move.length(), 1.0)
	if state != State.IDLE:
		_enter(State.IDLE)
	return Vector3.ZERO


func start_action(key: String, aim: Vector3) -> void:
	var data: Dictionary = stats[key] if stats.has(key) else {}
	if data.is_empty():
		return
	if key == "light" and data.has("combo_damage"):
		var combo: int = combo_index if combo_timer > 0.0 else 0
		data = data.duplicate()
		data["damage"] = (data["combo_damage"] as Array)[combo % 3]
		if combo % 3 == 2:
			data["recovery"] = data.get("finisher_recovery", data["recovery"])
	if key == "special":
		armed_special = false
	# Cooldowns start when the action starts, so an interrupted move (e.g. a cancelled slam) still pays it.
	if float(data.get("cooldown", 0)) > 0.0:
		cooldowns[key] = float(data["cooldown"])
	var safe: Variant = data.get("iframes")  # a pair of ticks; the dash special keeps a plain number and sets its own
	iframes = Vector2(float(safe[0]), float(safe[1])) if safe is Array else Vector2(-1, -1)
	action_name = key
	action = data
	action_target = aim
	action_fired = false
	_again_fired = false
	_hit_set.clear()
	var to := aim - global_position
	to.y = 0.0
	if to.length() > 0.05:
		facing = to.normalized()
	_enter(State.ACTION)
	world.on_action_started(self, key)


func start_dodge(dir: Vector3) -> void:
	var d: Dictionary = stats["dodge"]
	dodge_dir = Vector3(dir.x, 0.0, dir.z).normalized()
	var fr: Array = d.get("iframes", [0, 8])
	iframes = Vector2(float(fr[0]), float(fr[1]))
	if d.get("type", "") == "blink":
		var target := global_position + dodge_dir * float(d.get("distance", 3))
		var c: Vector2i = world.arena.world_to_cell(target)
		if world.can_blink(self, c):
			global_position = Vector3(target.x, world.arena.cell_top(c) + 0.05, target.z)
		dodge_dir = Vector3.ZERO
	_enter(State.DODGE)
	world.on_dodge(self)


func _tick_dodge() -> Vector3:
	var d: Dictionary = stats["dodge"]
	if state_time >= float(d["duration"]):
		cooldowns["dodge"] = float(d["cooldown"])
		_enter(State.IDLE)
		return Vector3.ZERO
	return dodge_dir * float(d.get("speed", 0.0))


func _tick_action(dt: float) -> void:
	var startup := float(action.get("startup", 10))
	var active := float(action.get("active", 3))
	var recovery := float(action.get("recovery", 12))
	if action_name == "grave_slam":
		startup = float(action["telegraph"])
	if state_time >= startup and not action_fired:
		action_fired = true
		world.fire_action(self, action_name, action, action_target)
	if action.has("again") and state_time >= float(action["again"]) and not _again_fired:
		_again_fired = true  # the dark form's light attack cuts twice
		world.fire_action(self, action_name, action, action_target)
	if state_time >= startup + active + recovery:
		if action_name == "light":
			combo_index = (combo_index + 1) % 3 if combo_timer > 0.0 else 1
			combo_timer = 30.0
		_enter(State.IDLE)
		if dark and action.get("id", "") == "silent_rite":
			end_pact(false)  # the rite spends the form
	if action_name == "special" and action.get("id", "") == "rend":
		_tick_rend_dash(dt, startup)


func _tick_rend_dash(dt: float, startup: float) -> void:
	# Striker special: dash through enemies with i-frames, hitting everything on the way once.
	if state_time < startup or state_time > startup + 12.0:
		return
	iframes = Vector2(startup, startup + float(action.get("iframes", 12)))
	var dash_speed := float(action.get("dash_cells", 4)) / 12.0 * 60.0
	_move(facing * dash_speed, dt)
	world.melee_sweep(self, {"damage": action["damage"], "poise": action["poise"], "range": 1.2, "arc": 360}, _hit_set)


# --- the Pact -------------------------------------------------------------------------------------

## Turn, or let go when already turned. Costs life at once and by the second; needs enough left to pay.
func try_pact() -> bool:
	var form: Dictionary = stats.get("dark_form", {})
	if form.is_empty():
		return false
	if dark:
		end_pact(false)
		return true
	if hp < float(form["min_hp"]) or cooldown("pact") > 0.0:
		return false
	hp -= float(form["entry_cost"])
	_dark_ceiling = hp
	dark = true
	_own_stats = stats
	stats = stats.merged(form["stats"], true)
	cooldowns["special"] = 0.0  # the rite is another move than her dash
	var turn: Dictionary = form["shift"]
	_begin("dark_shift", turn)
	iframes = Vector2(0.0, float(turn["startup"]) + float(turn["active"]) + float(turn["recovery"]))
	world.on_pact(self, true)
	return true


## Back to herself. `exhausted`: her life ran out, so she drops to her knees instead of choosing the moment.
func end_pact(exhausted: bool) -> void:
	var form: Dictionary = stats["dark_form"]
	dark = false
	stats = _own_stats
	cooldowns["pact"] = float(form["cooldown"])
	cooldowns["special"] = float(stats["special"]["cooldown"])
	world.on_pact(self, false)
	if exhausted:
		stagger(float(form["exhausted"]))
	else:
		_begin("dark_end", form["end"])


func _begin(key: String, a: Dictionary) -> void:
	action_name = key
	action = a
	action_target = global_position
	action_fired = false
	_again_fired = false
	iframes = Vector2(-1, -1)
	_enter(State.ACTION)
	world.on_action_started(self, key)


func _tick_pact(dt: float) -> void:
	if state == State.ACTION and action_name in ["dark_shift", "special"]:
		return  # the turn is paid, and the rite may always be finished
	hp = maxf(1.0, hp - float(stats["dark_form"]["drain_per_s"]) * dt / 60.0)
	if hp <= 1.0 and state != State.KNOCKDOWN and state != State.HURT:
		end_pact(true)


## A hit gives back some of what the form drinks.
func pact_feed() -> void:
	hp = minf(maxf(_dark_ceiling, hp), hp + float(stats["dark_form"]["hp_per_hit"]))


func _leave_pact_dead() -> void:
	if dark:
		dark = false
		stats = _own_stats


func _tick_downed(dt: float) -> void:
	if _respawn_time > 0.0:
		_respawn_time -= dt
		if _respawn_time <= 0.0:
			global_position = last_safe + Vector3(0, 0.1, 0)
			velocity = Vector3.ZERO
			_enter(State.IDLE)
			visible = true


func _move(vel: Vector3, dt: float) -> void:
	# velocity is in units per second; dt is the fraction of a 60 Hz step this physics frame simulates.
	velocity.x = vel.x * dt
	velocity.z = vel.z * dt
	if is_on_floor():
		fall_speed = 0.0
		var c := cell()
		if world.arena.is_walkable(c) and absf(global_position.y - world.arena.cell_top(c)) < 0.2:
			last_safe = world.arena.cell_center(c)
	else:
		fall_speed += GRAVITY * dt / 60.0
	velocity.y = -fall_speed * dt
	_step_up(vel)
	move_and_slide()
	if global_position.y < -3.0:
		world.on_fell(self)


## Climb onto a neighbouring cell up to max_climb_steps high (default 1 step).
func _step_up(vel: Vector3) -> void:
	var horiz := Vector3(vel.x, 0.0, vel.z)
	if horiz.length() < 0.01 or not is_on_floor():
		return
	var ahead: Vector2i = world.arena.world_to_cell(global_position + horiz.normalized() * 0.4)
	if ahead == cell() or not world.arena.is_walkable(ahead):
		return
	var max_steps := int(stats.get("max_climb_steps", 1))
	var rise: float = world.arena.cell_top(ahead) - global_position.y
	if rise > 0.05 and rise <= world.arena.step_height * max_steps + 0.01:
		global_position.y = world.arena.cell_top(ahead) + 0.01


# --- damage ---------------------------------------------------------------------------------------

func take_hit(dmg: float, poise: float, knockback: Vector3, stagger_frames: float) -> void:
	if not alive():
		return
	hp -= dmg
	poise_damage += poise
	poise_idle = 0.0
	if knockback.length() > 0.0 and role != "elite":
		knock = knockback
		knock_time = 12.0
	_sprite.set_flash(true)
	world.flash_off_later(self)
	if hp <= 0.0:
		hp = 0.0
		_leave_pact_dead()
		_enter(State.DOWNED)
		died.emit(self)
		if team == "enemy":
			visible = false
			global_position.y = -50.0
		return
	if team == "party":
		# Super-armor during Ashbrand: the Resonance cost is paid up front, so a poke must not waste it.
		if state != State.DODGE and not (state == State.ACTION and action_name == "ashbrand"):
			_hurt_total = maxf(10.0, stagger_frames)
			_enter(State.KNOCKDOWN if stagger_frames >= 30.0 else State.HURT)
	elif poise_damage >= float(stats.get("poise", 20)):
		poise_damage = 0.0
		_hurt_total = float(stats.get("stagger", 30))
		_enter(State.HURT)
		world.on_stagger(self)


func fall_into_pit(party_damage: float, respawn: float) -> void:
	if team == "enemy":
		hp = 0.0
		_enter(State.DOWNED)
		visible = false
		global_position.y = -50.0
		died.emit(self)
		return
	hp -= party_damage
	if hp <= 0.0:
		hp = 0.0
		_leave_pact_dead()
		_enter(State.DOWNED)
		visible = false
		global_position = last_safe + Vector3(0, -50, 0)
		died.emit(self)
		return
	_enter(State.DOWNED)
	visible = false
	_respawn_time = respawn
	global_position = last_safe + Vector3(0, -40, 0)


## Interrupt whatever the unit is doing (e.g. a cancelled Grave Slam) and stagger it.
func stagger(frames: float) -> void:
	_hurt_total = frames
	_enter(State.HURT)


func flash_off() -> void:
	if _sprite:
		_sprite.set_flash(false)


func _enter(s: State) -> void:
	state = s
	state_time = 0.0


# --- visuals --------------------------------------------------------------------------------------

func update_visual(cam_fwd: Vector3, cam_right: Vector3, show_hp: bool) -> void:
	var view := "back" if facing.dot(cam_fwd) > 0.0 else "front"
	var mirrored := facing.dot(cam_right) < 0.0
	if view == "back":
		mirrored = not mirrored
	var anim := "idle"
	var index := int(_anim_clock / 20.0) % 2
	match state:
		State.MOVE:
			anim = "run"
			index = int(_anim_clock / 6.0) % 4
		State.ACTION:
			anim = {"light": "attack", "heavy": "heavy_attack", "special": "special"}.get(action_name, "attack")
			index = mini(int(state_time / 6.0), 2)
		State.DODGE:
			anim = "dodge"
			index = 0
		State.HURT, State.KNOCKDOWN:
			anim = "hurt"
			index = 0
	if state == State.ACTION and action_name in ["dark_shift", "dark_end"]:
		anim = action_name
	elif dark:
		anim = "dark_" + anim
	if _sprite.has_pixels():
		_show_pixels(anim)
	else:
		_sprite.show_frame(anim, view, mirrored, index)
	_hp_label.visible = show_hp and alive() and team == "enemy"
	var tag := ""
	if kindle_time > 0.0:
		tag += " [KINDLED]"
	if team == "party" and anchored:
		tag += " [ANCHOR]"
	_hp_label.text = "%d%s" % [ceili(hp), tag]
	_hp_label.modulate = Color(0.7, 0.9, 1.0) if team == "party" else Color(1.0, 0.6, 0.55)


## Pixel sets are timed in ticks: loops run on the unit's own clock, one-shots land their hit drawing on the real hit.
func _show_pixels(anim: String) -> void:
	_sprite.facing_hint = facing
	match state:
		State.ACTION:
			var startup := float(action.get("startup", 10))
			_sprite.show_action(anim, state_time, startup, startup + float(action.get("active", 3)) + float(action.get("recovery", 12)))
		State.DODGE:
			_sprite.show_action(anim, state_time, 0.0, float(stats["dodge"]["duration"]))
		State.HURT, State.KNOCKDOWN:
			_sprite.show_action(anim, state_time, 0.0, maxf(_hurt_total, 1.0))
		_:
			_sprite.show_frame(anim, "front", false, int(_anim_clock))


func _update_visual() -> void:
	_sprite.show_frame("idle", "front", false, 0)


func get_state_string() -> String:
	var p := global_position
	return "%s hp=%.2f pos=(%.3f,%.3f,%.3f) st=%s" % [name, hp, p.x, p.y, p.z, State.keys()[state]]
