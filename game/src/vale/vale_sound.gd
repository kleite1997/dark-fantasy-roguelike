class_name ValeSound
extends Node
## What the Vale sounds like. Listens to the simulation and never touches it. Files come from tools/vale/sounds.py.
## Every blow that is about to land has a voice when it begins and the same high bell when it is time to dodge.

const PATH := "res://assets/audio/vale/%s.ogg"
const SETTINGS := "user://settings.cfg"
const EAR := 20  # world sounds at once
## Files with takes: name -> how many.
const TAKES: Dictionary = {"swing": 3, "hit": 3, "hit_iron": 2, "step": 4, "warn_husk": 2, "swipe": 2, "ember": 3, "guard": 2, "lid_stops": 3, "lid_step": 3}
## Measured on the filmed fights: music sits about 8 dB under the blows.
const TRIM: Dictionary = {"World": -5.0, "Music": 5.0}
const IRON: Array[String] = ["bearer", "warden"]
## Louder or softer than recorded, in dB.
const GAIN: Dictionary = {"glint": 1.0, "step": -9.0, "jump": -6.0, "swing": -5.0, "ember": -7.0, "wake_husk": -4.0, "wake_cur": -4.0, "swipe": -4.0,
	"lid_step": -10.0, "lid_down": -4.0, "lid_stops": -1.0, "prayer": -6.0, "sin_breath_1": 13.0, "sin_breath_2": 13.0, "sin_breath_3": 14.0, "sin_bell": 15.0, "sin_grip": 12.0, "sin_low": 6.0, "sin_cut": -2.0, "sin_meets": -5.0, "sin_falls": 4.0, "sin_roar": 9.0, "sin_returns": 3.0, "vestige": -7.0, "vestige_cut": -3.0, "candles_lit": -5.0, "warn_ground": -2.0, "hit": -2.0, "hit_iron": -3.0, "place": -4.0}

var sim: ValeSim
var levels: Dictionary = {"World": 0.8, "Music": 0.6}
var played: Dictionary = {}      # name -> times, for tests

var _streams: Dictionary = {}
var _world: Array[AudioStreamPlayer3D] = []
var _flat: Array[AudioStreamPlayer] = []
var _fires: Array[AudioStreamPlayer3D] = []
var _layers: Dictionary = {}     # music and wind: name -> player
var _ear: AudioListener3D
var _rng := RandomNumberGenerator.new()
var _last: Dictionary = {}       # name -> msec it last started
var _praying: Dictionary = {}    # foe id -> whether she was, when last looked at
var _windups: Dictionary = {}    # foe id -> ticks left when last looked at
var _action_t: int = 999
var _step_at: Vector3
var _hot: float = 0.0            # seconds the fight music still holds
var _hearth: Array[Vector3] = []
var _owned: int = 0
var _hush: int = 0               # ticks the world holds its breath before a blow that needs the room


func _ready() -> void:
	_rng.randomize()
	for bus: String in levels:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	if AudioServer.get_bus_effect_count(0) == 0:
		var limit := AudioEffectHardLimiter.new()
		limit.ceiling_db = -1.0
		AudioServer.add_bus_effect(0, limit)
	var file := ConfigFile.new()
	if file.load(SETTINGS) == OK:
		for bus: String in levels:
			levels[bus] = clampf(float(file.get_value("sound", bus, levels[bus])), 0.0, 1.0)
	_apply()
	for i: int in EAR:
		_world.append(_speaker(9.0, 60.0))
	for i: int in 8:
		var p := AudioStreamPlayer.new()
		p.bus = "World"
		add_child(p)
		_flat.append(p)
	for i: int in 3:
		var f := _speaker(3.0, 20.0)
		f.stream = _looped("loop_fire")
		_fires.append(f)
	for layer: String in ["loop_wind", "loop_night", "music_walk", "music_fight", "music_sexton"]:
		var p := AudioStreamPlayer.new()
		p.stream = _looped(layer)
		p.bus = "World" if layer.begins_with("loop") else "Music"
		p.volume_db = -60.0
		add_child(p)
		p.play()
		_layers[layer] = p
	if Args.get_value("warm") != "no":
		_fetch()
	_ear = AudioListener3D.new()
	add_child(_ear)
	_ear.make_current()


## Every sound is read from the disk while the place loads: read when it was first heard, it held the game up in mid-fight.
func _fetch() -> void:
	for file: String in ResourceLoader.list_directory(PATH.get_base_dir()):
		if file.ends_with(".ogg"):
			_streams[file.get_basename()] = load(PATH % file.get_basename())


func _speaker(near: float, far: float) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.unit_size = near
	p.max_distance = far
	p.attenuation_filter_cutoff_hz = 7000.0  # far things lose their edge
	p.panning_strength = 1.2
	p.bus = "World"
	add_child(p)
	return p


func _looped(file: String) -> AudioStream:
	var s := (load(PATH % file) as AudioStreamOggVorbis).duplicate() as AudioStreamOggVorbis
	s.loop = true
	return s


func open(p_sim: ValeSim, hearth: Array[Vector3]) -> void:
	sim = p_sim
	_hearth = hearth
	_windups.clear()
	_owned = _learnt()
	_step_at = sim.pos
	_hot = 0.0
	_hush = 0


func set_level(bus: String, much: float) -> void:
	levels[bus] = clampf(snappedf(much, 0.1), 0.0, 1.0)
	_apply()
	var file := ConfigFile.new()
	file.load(SETTINGS)
	for b: String in levels:
		file.set_value("sound", b, levels[b])
	file.save(SETTINGS)
	play("tap")


func _apply() -> void:
	for bus: String in levels:
		var i := AudioServer.get_bus_index(bus)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, float(levels[bus]) ** 1.5)) + float(TRIM[bus]))
		AudioServer.set_bus_mute(i, levels[bus] <= 0.0)


## Starts a sound: in the world if `at` is given, else in her head.
func play(what: String, at: Variant = null, louder: float = 0.0, from: float = 0.0, wobble: float = 0.05) -> void:
	var now := Time.get_ticks_msec()
	if now - int(_last.get(what, -999)) < 45:
		return
	_last[what] = now
	played[what] = int(played.get(what, 0)) + 1
	if not is_inside_tree():
		return
	var file := what if not TAKES.has(what) else "%s_%d" % [what, _rng.randi_range(1, TAKES[what])]
	if not _streams.has(file):
		_streams[file] = load(PATH % file)
	var pitch := 1.0 + _rng.randf_range(-wobble, wobble)
	var db := float(GAIN.get(what, 0.0)) + louder
	if at is Vector3:
		var p := _free(_world) as AudioStreamPlayer3D
		p.stream = _streams[file]
		p.position = at
		p.pitch_scale = pitch
		p.volume_db = db
		p.play(from)
	else:
		var p := _free(_flat) as AudioStreamPlayer
		p.stream = _streams[file]
		p.pitch_scale = pitch
		p.volume_db = db
		p.play(from)


## A silent speaker, or the one that has been speaking longest.
func _free(from: Array) -> Node:
	for p: Node in from:
		if not p.get("playing"):
			return p
	var oldest: Node = from[0]
	for p: Node in from:
		if float(p.call("get_playback_position")) > float(oldest.call("get_playback_position")):
			oldest = p
	return oldest


## Once per tick of the world: things that have no event of their own.
func watch() -> void:
	_hush = maxi(0, _hush - 1)
	if _learnt() > _owned:
		play("bought")
	_owned = _learnt()
	var seen := {}
	for o: HordeSim.Foe in sim.foes:
		var f := o as ValeSim.Dead
		if f.kind == "mourner" and sim.minds != null:
			var prays := sim.minds.ways.praying(sim, f)
			if prays and not _praying.get(f.id, false):
				play("prayer", f.pos + Vector3.UP * 2.0)
			_praying[f.id] = prays
		if f.state != "windup":
			continue
		seen[f.id] = f.windup
		var before := int(_windups.get(f.id, 0))
		var up := f.pos + Vector3.UP * 1.5
		if f.windup > before:
			play("warn_" + f.kind, up)
			if f.blow.has("slam"):  # the rumble ends as the blow lands
				play("warn_ground", f.pos, 0.0, maxf(0.0, 1.1 - f.windup / 60.0), 0.0)
		if f.windup <= 18 and (before > 18 or f.windup > before):
			play("glint", up, 0.0, 0.0, 0.0)
	_windups = seen
	if sim.action in ["attack", "heavy_attack"]:
		var heavy := sim.action == "heavy_attack"
		var start := maxi(1, int(sim.action_hit) - (15 if heavy else 5))  # so that the air is loudest as it lands
		if sim.action_t >= start and (_action_t < start or _action_t > sim.action_t):
			play("swing_heavy" if heavy else "swing")
		_action_t = sim.action_t
	else:
		_action_t = 999
	var doing := (sim as ArtsSim).doing if sim is ArtsSim else null
	if doing != null and doing.busy() and doing.art.heard.has(doing.tick):
		play(doing.art.heard[doing.tick])
	if doing != null and doing.busy() and doing.art.bites != &"":   # the air before the iron, as above
		for b: ArtBlow in doing.art.blows:
			if doing.tick == b.first - (9 if b.weight > 1 else 4) and b.shape != ArtBlow.Shape.WAVE:
				play(doing.art.bites, null, 2.0 * b.weight)
	if sim.on_ground and sim.dash_t == 0 and sim.phase == "run":
		if _step_at.distance_to(sim.pos) > 2.3:
			play("step", null, 0.0, 0.0, 0.12)
			_step_at = sim.pos
	else:
		_step_at = sim.pos


func tell(events: Array[Dictionary]) -> void:
	for e: Dictionary in events:
		var at: Variant = e.get("pos")
		match e["e"]:
			"hit":
				play("hit_iron" if e.get("kind", "") in IRON else "hit", at)
			"reap":
				if e["heavy"] and e["hit"]:
					play("hit_heavy")
			"swipe":
				play("swipe_big" if e["kind"] in ["warden", "sexton", "bearer"] else "swipe", at)
			"shielded":
				play("lid_stops", at)
			"rang":
				play("guard" if e["of"] == "wood" else "hit_iron", at, 0.0 if e["of"] == "metal" else -5.0)
			"threw":
				play("nail_thrown", at)
			"split":
				play("lid_splits", at)
			"set_down":
				play("lid_down", at)
			"knocked":
				play("lid_stops", at, 3.0)
			"tread":
				play("lid_step", at)
			"gutter":
				play("candles_out", at)
			"relit":
				play("candles_lit", at)
			"noticed":
				play("wake_" + e["kind"], at)
			"slain":
				play("fall_" + e["kind"], at)
			"slam", "broken", "call", "relic", "boss":
				play(e["e"], at)
			"hurt", "jump", "land", "perfect", "dropped", "recovered", "sealed", "won":
				play(e["e"])
			"dash":
				play("dodge")
			"drink":
				play("drink")
			"dead":
				play("death")
			"dusk", "nightfall", "dawn":
				play(e["e"], null, 0.0, 0.0, 0.0)
			"woke", "travelled":
				play("wake")
			"bell":
				play("bell_rest", at, 0.0, 0.0, 0.0)
			"soul":
				play("ember")
			"ultimate":
				play("rite")
			"cut":
				play("rite_cut")
			"last_cut":
				play("rite_last")
			"place":
				if e["first"]:
					play("place")
			"ring":
				if e["big"]:
					play("bell_rest", at, -6.0)
			"hush":
				_hush = int(e["ticks"])
			"drew":
				play("swing_heavy", null, 3.0)
				play("rite_cut", null, 1.0)
			"cleft":
				play("swing", null, 5.0)
			"art":
				var one := ArtBook.open().art(e["id"])
				if one.voice != &"":
					play(one.voice)
			"art_blow":
				var b: ArtBlow = e["blow"]
				if e["hit"] and e["first"]:
					play("hit_heavy", null, 1.5 * b.weight)
				if e["opens"] and b.mark in [ArtBlow.Mark.CRACK, ArtBlow.Mark.DOWN]:
					play("slam", null, b.weight - 2.0)
			"guarded":
				play("guard", at, clampf(float(e["force"]) * 0.12 - 3.0, -2.0, 4.0))
			"instinct":
				if e["on"]:
					play("wake_cur", at, -5.0)
			"other_body":
				play("wake_cur" if e["beast"] else "parry", at, -5.0)
			"in_time":
				play("glint", at, -8.0)
			"parried":
				play("parry", at, 3.0)
			"guard_broken":
				play("guard_break", at, 4.0)
			"riposte":
				play("swing", null, 4.0)
				if e["hit"]:
					play("hit_heavy", null, 3.0)
			"shove":
				play("swing", null, 1.0)
				if e["hit"]:
					play("guard", null, 3.0)
			"broke_off":
				play("broken", at, 3.0)
			"devoured":
				play("swallow", at)
			"vestige":
				play("vestige", at)
			"held_blow":
				play("sin_meets", at)
			"second":
				if e["what"] == "lets_go":
					_hush = 0
					play("sin_returns", null, 0.0, 0.0, 0.0)
			"vestige_strikes":
				play("vestige_cut", at)
			"vigil_over":
				play("vestige_gone", at)
			"reaved":
				play("swing_heavy", null, 5.0 if e["combo"] == 3 else 3.0)
				if e["hit"]:
					play("hit_heavy", null, 3.0)
			"hewn":
				_hush = 0
				play("swing_heavy", null, 6.0)
				play("slam", null, 4.0)
			"snared":
				play("hit_iron", at)
			"gored", "stabbed", "wrenched":
				play("hit_heavy", at, 2.0)
			"slammed":
				play("slam", null, 2.0)
				play("hit_heavy", null, 4.0)
			"leapt", "mauled":
				play("hit_heavy", null, 2.0)
			"cramped":
				play("sealed", null, -6.0)   # not a growl: that would be a blow coming
			"cracked":
				play("hit_heavy", null, 8.0)
				play("broken", null, 14.0)
			"howled":
				_hush = 0
				play("rite_last", null, 4.0)
				play("slam", null, 4.0)
			"driven":
				_hush = 0
				play("rite_cut", null, 3.0)
				play("slam", null, 2.0)
			"sawn":
				play("rite_cut", null, 1.0)
			"reeled":
				play("slam", null, 1.0)
			"fell", "verdict":
				_hush = 0
				play("swing_heavy", null, 5.0)
				play("slam", null, 2.0)
			"burst":
				_hush = 0
				play("slam", null, 4.0)
				play("rite_last", null, 3.0 * float(e["k"]))


## How much he has bought or learnt.
func _learnt() -> int:
	var out := sim.tree.owned.size()
	if sim is ArtsSim:
		for g: int in (sim as ArtsSim).kit.known.values():
			out += g
	return out


## Every drawn frame: where the ears are, which fires are near, and which music is on top.
func follow(delta: float, heart: Vector3, cam: Camera3D, quiet: bool) -> void:
	_ear.global_transform = Transform3D(cam.global_basis, heart.lerp(cam.global_position, 0.25))
	_hearth.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(heart) < b.distance_squared_to(heart))
	for i: int in _fires.size():
		var f := _fires[i]
		var here := i < _hearth.size() and _hearth[i].distance_to(heart) < 20.0
		if here:
			f.position = _hearth[i]
			if not f.playing:
				f.play(_rng.randf() * 8.0)
		elif f.playing:
			f.stop()
	var bus := AudioServer.get_bus_index("Master")
	var hushed := (sim as ArtsSim).hushed() if sim is ArtsSim else false
	var still := (_hush > 0 or hushed) and not quiet and sim.phase == "run"
	AudioServer.set_bus_volume_db(bus, move_toward(AudioServer.get_bus_volume_db(bus), -20.0 if still else 0.0, delta * (60.0 if hushed else 120.0 if still else 1200.0)))
	var boss := sim.boss != null and not sim.boss.dead and sim.boss_called
	_hot = 3.5 if sim.hunted() and sim.phase == "run" else maxf(0.0, _hot - delta)
	var down := sim.phase == "dead"
	var want := {"loop_wind": -15.0 if not down else -24.0, "music_walk": -13.0, "music_fight": -60.0, "music_sexton": -60.0}
	var dark := sim.night_k()  # at night the tune sinks and the dark itself is heard
	want["loop_night"] = lerpf(-60.0, -9.0, minf(1.0, dark * 1.6)) if not down else -30.0
	want["music_walk"] = lerpf(-13.0, -22.0, dark)
	if down:
		want["music_walk"] = -40.0
	elif boss:
		want["music_walk"] = -60.0
		want["music_sexton"] = -9.0
	elif _hot > 0.0:
		want["music_walk"] = -20.0
		want["music_fight"] = -11.0
	var stands := (sim as ArtsSim).second if sim is ArtsSim and ArtsSim.sin == "e" else null
	var none := stands != null and stands.holds()
	if none:      # one after another they are no longer there: the wind first, the fires last
		for layer: String in want:
			if stands.t > (2 if layer.begins_with("loop") else 12):
				want[layer] = -60.0
	for f: AudioStreamPlayer3D in _fires:
		f.volume_db = move_toward(f.volume_db, -60.0 if none and stands.t > 20 else 0.0, delta * (110.0 if none else 60.0))
	for layer: String in want:
		var p: AudioStreamPlayer = _layers[layer]
		var to: float = want[layer] - (8.0 if quiet and not layer.begins_with("loop") else 0.0)
		var now := db_to_linear(p.volume_db)  # moves evenly to the ear; a fight arrives faster than it leaves
		p.volume_db = linear_to_db(maxf(0.001, move_toward(now, db_to_linear(to), delta * (0.35 if db_to_linear(to) > now else 0.45 if none else 0.12))))
