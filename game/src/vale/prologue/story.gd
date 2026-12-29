class_name Story
extends RefCounted
## What happens in the prologue, and in which order (docs/narrative/prologue-script.md). Each stage is one function; `t` is how long it
## has lasted. It speaks through Talk, moves Vester, brings the dead, and says how the hour goes. What it wants seen or heard and
## the rules do not need is an event: `act` is something Aurel does with his body.

const ORDER: Array[String] = ["road", "rises", "door", "refused", "shuts", "hush", "alone", "silence", "salute", "sits", "rest", "knock", "watch", "stone", "after", "black",
	"dawn", "writes", "gives", "inside", "answers", "north", "free"]
const BEGINS: Dictionary = {"gives": "_gives_to"}
const DOORWAY: Array[Vector3] = [Vector3(0, 0, -4.9), Vector3(0, 0, -8.4), Vector3(0, 0, -12.2)]
const OUT_AGAIN: Array[Vector3] = [Vector3(0, 0, -8.4), Vector3(0, 0, -5.4), Vector3(-0.42, 0, -3.9)]
const BY_THE_BELL: Array[Vector3] = [Vector3(0, 0, -4.9), Vector3(0, 0, -8.4), Vector3(-0.6, 0, -12.2), Vector3(-2.9, 0, -13.6)]
const TO_THE_CHAIN: Array[Vector3] = [Vector3(-2.9, 0, -17.0), Vector3(-1.6, 0, -20.6), Vector3(0, 0, -22.6), Vector3(0, 0, -26.5)]
const HOME_AGAIN: Array[Vector3] = [Vector3(0, 0, -22.6), Vector3(-1.6, 0, -20.6), Vector3(-2.7, 0, -16.6), Vector3(-0.6, 0, -12.2), Vector3(0, 0, -8.4), Vector3(0, 0, -5.4), Vector3(-0.42, 0, -3.9)]
const FAR_BELLS: Array[int] = [40, 150, 245, 330, 405, 470]      # each nearer than the last; the one after them passes over
const DARK_FOR: int = 330                                        # ticks between the night and the morning that nobody sees
const LEANT_AT: int = 338                                        # tick of getting up on which the broom leaves his hand

var stage: String = "road"
var t: int = 0
var runs: bool = false               # the hour goes by itself again
var hushed: float = 0.0              # how much of the sound of the world has gone
var fade: float = 0.0                # how dark the picture is
var strokes: Array[bool] = []        # those that were right
var wrong: int = 0
var rim_read: bool = false
var _gives: String = ""              # what he is about to do for what was said
var _slept: bool = false
var _saluted: bool = false
var _far_t: int = 0


func after(what: String) -> bool:
	return ORDER.find(stage) >= ORDER.find(what)


func goes_to(what: String) -> void:
	stage = what
	t = 0


func tick(s: PrologueSim) -> void:
	if s.vester.pose != "write" and not s.vester.going():
		s.vester.eyes = s.pos + Vector3.UP * 1.5
	t += 1
	call(BEGINS.get(stage, "_" + stage), s)


## Ticks the hour takes in this one. The light goes as he does: down the road, and down with the last of the sun when he is refused.
func hour_moves(s: PrologueSim) -> int:
	var at: Dictionary = s.tale["clock"]
	var ends := s._ends()
	match stage:
		"road", "rises", "door":
			var far := clampf((88.0 - s.pos.z) / 74.0, 0.0, 1.0) if stage == "road" else 1.0
			var to := int(lerpf(float(at["starts"]), float(at["last_sun"]), far))
			return clampi(to - s.clock, 0, 6)
		"refused", "shuts":
			return 1 if s.clock < int(at["red"]) and (stage != "refused" or t > 60) else 0
		"hush":
			if s.clock >= ends[1]:
				return 1
			var to := int(remap(t, 0, float(at["falls"]), float(at["red"]), float(ends[1] - 1)))
			return clampi(to - s.clock, 0, 3) if t < int(at["falls"]) else 1
	if stage in ["dawn", "writes", "gives", "inside"] or stage == "answers" and t < 420:
		return 1 if s.clock < ends[2] + 640 else 0
	return 1 if s.clock < ends[2] - 900 else 0


# --- day ----------------------------------------------------------------------------------------------------

func _road(s: PrologueSim) -> void:
	if s.pos.z < 43.0 and not s.hunted() and s.vel.length() < 1.0 and not s.talk.said.has("_cuff"):
		s.talk.said["_cuff"] = true
		_act(s, "cuff")
	if t > 5400 and s.pos.z > 16.0 and not s.hunted():
		if s.talk.once("linger"):
			_act(s, "sky")
	if s._flat(s.pos, Vector3(0, 0, -4.0)) < 13.5 and s.pos.z < 9.0 and s.pos.z > -7.0:
		s.vester.take("rise", "stand")
		goes_to("rises")


func _rises(s: PrologueSim) -> void:
	if t == LEANT_AT:
		s.vester.holds["broom"] = false
		s.broom_at = 1
		s.events.append({"e": "wood", "pos": s.vester.spot})
	if t > 440:
		s.talk.play("evening")
		goes_to("door")


func _door(s: PrologueSim) -> void:
	if not s.talk.over():
		return
	if s.talk.ask == "" and not s.talk.said.has("_word"):
		s.talk.said["_word"] = true
		s.talk.question("word", [0, 1, 2])
	var gave := 3 - s.talk.left.size() + (1 if s.talk.said.has("word_struck") else 0)
	if s.talk.left.is_empty() or s.talk.ask_t > (300 if gave > 0 else 840):
		s.talk.shut()
		s.talk.play("refused")
		goes_to("refused")


func _refused(s: PrologueSim) -> void:
	if t < 260 or not s.talk.over():
		if t == 250:
			_act(s, "hands")
		return
	if s.talk.once("lock_it"):
		t = 260
		return
	s.vester.go(DOORWAY, "keep")
	goes_to("shuts")


func _shuts(s: PrologueSim) -> void:
	var v := s.vester
	if s.door_to == 0.0 and v.spot.z < -5.8 and not v.away:
		s.door_to = 1.0
		s.events.append({"e": "door_opens", "pos": PrologueTerrain.DOOR})
	if not v.away and v.done():
		v.away = true
		v.set_at(DOORWAY[-1], Vector2(0, 1))
		s.door_to = 0.0
		s.events.append({"e": "door_shuts", "pos": PrologueTerrain.DOOR})
		t = 100000
	if t == 100130:
		s.events.append({"e": "bar_falls", "pos": PrologueTerrain.DOOR})
	if t > 100180:
		goes_to("hush")


# --- the first time ------------------------------------------------------------------------------------------

func _hush(s: PrologueSim) -> void:
	hushed = minf(1.0, hushed + 1.0 / 620.0)
	for i: int in FAR_BELLS.size():
		if t == FAR_BELLS[i]:
			s.events.append({"e": "far_bell", "near": float(i) / FAR_BELLS.size(), "pos": s.pos})
	if t == 560:
		s.events.append({"e": "far_bell", "near": 1.0, "pos": s.pos})
	if t == 70:
		_act(s, "breath")
	elif t == 330:
		_act(s, "hands")
	elif t == 600:
		_act(s, "bows")
	s.last_bell = 0
	if s.beast and s.turn_t == 0 or s.is_night() and t > int(s.tale["clock"]["falls"]) + 900:
		s.last_bell = 1
		goes_to("alone")


func _alone(s: PrologueSim) -> void:
	hushed = maxf(0.35, hushed - 1.0 / 200.0)
	var spec: Dictionary = s.tale["alone"]
	for one: Array in spec["foes"]:
		if t == int(one[2]):
			s.comes("husk", Vector3(one[0], 0, one[1]), {"hp": float(spec["hp"]), "damage": float(spec["damage"])}, "", 44, true)
			s.events.append({"e": "digs", "pos": Vector3(one[0], 0, one[1])})
	var all := t > int(spec["foes"][-1][2])
	var one_left := s.runner()
	if all and s.up() == 1 and one_left == null:
		s.all_run()
		_far_t = t
	elif t == int(spec["longest"]):
		s.all_run()
		_far_t = t
	if all and s.up() == 0 and (one_left == null or t > _far_t + 330):
		goes_to("silence")


func _silence(s: PrologueSim) -> void:
	hushed = minf(0.8, hushed + 1.0 / 120.0)
	var v := s.vester
	if t == 250:
		s.events.append({"e": "bar_lifts", "pos": PrologueTerrain.DOOR})
	elif t == 330:
		s.door_to = 1.0
		s.events.append({"e": "door_opens", "pos": PrologueTerrain.DOOR})
	elif t == 390:
		v.away = false
		v.set_at(DOORWAY[-1], Vector2(0, 1))
		v.go(OUT_AGAIN, "stand")
	elif t > 400 and v.done():
		s.door_to = 0.0
		if s._flat(s.pos, v.spot) > 20.0 and t < 4000:      # he waits for him
			return
		var d := s.pos - v.spot
		v.turn_to = Vector2(d.x, maxf(d.z, 0.6)).normalized()
		_far_t += 1
		if _far_t > 230:
			_far_t = 0
			goes_to("salute")
	else:
		_far_t = 0


func _salute(s: PrologueSim) -> void:
	hushed = 0.8
	var v := s.vester
	if t == 1:
		if s.deaths > 0 and _saluted:
			t = 100000
			return
		v.take("salute", "stand")
		_saluted = true
	elif t == 71:
		s.events.append({"e": "butt", "pos": v.spot})
	elif t == 122:
		s.events.append({"e": "fist", "pos": v.spot})
	elif t == 268:
		s.talk.play("night_watch")
	elif t > 340 and s.talk.over() and v.done():
		v.turn_to = Vector2(0, 1)
		if absf(v.face.angle_to(Vector2(0, 1))) < 0.06:
			v.turn_to = Vector2.ZERO
			v.face = Vector2(0, 1)
			v.take("sit_down", "sit")
			goes_to("sits")


func _sits(s: PrologueSim) -> void:
	hushed = maxf(0.0, hushed - 1.0 / 500.0)
	if t == 124:
		s.events.append({"e": "sits_down", "pos": s.vester.spot})
	elif t == 242:
		s.vester.holds["broom"] = true
	elif t == 374:
		s.vester.holds["broom"] = false
		s.broom_at = 2
		s.events.append({"e": "wood", "pos": s.vester.spot})
	elif s.vester.done():
		goes_to("rest")


func _rest(s: PrologueSim) -> void:
	if s.seated and s.by_the_fire():
		for id: String in ["sat_1", "sat_2", "sat_3"]:
			if s.talk.over() and s.talk.once(id):
				_far_t = t
				return
	elif not s.seated and s.sat > 0 and not s.talk.over() and s.talk.line.is_empty():
		s.talk.cut()      # what he had not said yet he keeps
	if s.sat == 0 and s._flat(s.pos, s.vester.spot) > 11.0 and s.talk.over():
		if s.talk.once("east_first"):
			_far_t = t
	if s.talk.over() and (s.talk.said.has("sat_3") and t > _far_t + 640 or t > 3600 and not s.seated or s.sat > 0 and not s.seated and t > _far_t + 900):
		goes_to("knock")


func _knock(s: PrologueSim) -> void:
	if t in [1, 78, 176]:
		s.events.append({"e": "knock", "pos": PrologueTerrain.SLAB, "n": 1 if t == 1 else 2 if t == 78 else 3})
	if t == 104:
		s.vester.take("up", "keep")
	if t == 240:
		s.talk.play("east_side")
	if t > 260 and s.talk.over():
		if s.seated:
			s.stands()
		goes_to("watch")


# --- the watch ------------------------------------------------------------------------------------------------

func _watch(s: PrologueSim) -> void:
	var spec: Dictionary = s.tale["watch"]
	s.vester.turn_to = Vector2(0, 1)
	for one: Array in spec["foes"]:
		if t == int(one[2]) + 1:
			s.comes("husk", Vector3(one[0], 0, one[1]), {"hp": float(spec["hp"]), "damage": float(spec["damage"])}, "", 50, true)
			s.events.append({"e": "digs", "pos": Vector3(one[0], 0, one[1])})
	if t > int(spec["foes"][-1][2]) + 60 and (s.up() == 0 or t > int(spec["slab_after"])):
		goes_to("stone")
		_far_t = 0


func _stone(s: PrologueSim) -> void:
	var spec: Dictionary = s.tale["stone"]
	if t < 150:
		if t == 40 or t == 96:
			s.events.append({"e": "knock", "pos": PrologueTerrain.SLAB, "n": 3})
		return
	s.slab_k = minf(1.0, s.slab_k + 1.0 / 70.0)
	if t == 150:
		s.events.append({"e": "slab_lifts", "pos": PrologueTerrain.SLAB})
	elif t == 190:
		s.comes("bearer", PrologueTerrain.SLAB, {"hp": float(spec["hp"]), "damage": float(spec["damage"]), "speed": float(spec["speed"]), "poise": float(spec["poise"])}, "stone", 120, true)
		s.stone.wait = 60
	elif t == 330:
		s.talk.once("candles")
	if t > 190 and s.stone_fell != Vector3.INF:
		s.all_run()
		s.zones.clear()
		goes_to("after")
		return
	if t > 600 and s.up() < 2 and _far_t < int(s.tale["watch"]["most"]) and t % int(s.tale["watch"]["two"]) == 0:
		var side: Array = s.tale["watch"]["foes"][_far_t % 4]
		_far_t += 1
		s.comes("husk", Vector3(side[0], 0, side[1]), {"hp": float(s.tale["watch"]["hp"]) * 0.7, "damage": float(s.tale["watch"]["damage"])}, "", 50, true)
		s.events.append({"e": "digs", "pos": Vector3(side[0], 0, side[1])})


## The candles on the fallen stone are still lit. He takes one.
func _after(s: PrologueSim) -> void:
	hushed = minf(0.7, hushed + 1.0 / 300.0)
	var v := s.vester
	var there := s.stone_fell + (v.spot - s.stone_fell).slide(Vector3.UP).normalized() * 1.25 if s.stone_fell != Vector3.INF else v.spot
	if t == 330:
		v.go([Vector3(-0.2, 0, -2.4), there], "stand")
		_far_t = 0
	elif t > 340 and _far_t == 0 and v.done() and not v.going():
		v.take("stoop", "stand")
		_far_t = t
	elif _far_t > 0 and t == _far_t + 84:
		v.holds["candle"] = true
		s.events.append({"e": "candle", "pos": s.stone_fell})
	elif _far_t > 0 and t == _far_t + 176:
		v.go([Vector3(-0.2, 0, -2.2), Vector3(-0.42, 0, -3.5)], "stand")
	elif _far_t > 0 and t > _far_t + 190 and not v.holds["candle"]:
		if s.candle_set and v.done() and t > _far_t + 190:
			fade = minf(1.0, fade + 1.0 / 110.0)
			if fade >= 1.0 and s.on_ground:
				goes_to("black")
	elif _far_t > 0 and t > _far_t + 190 and v.done() and v.pose == "stand":
		v.take("stoop", "stand")
		s.talk.said["_puts"] = t
	elif v.pose == "stoop" and v.pose_t == 84 and v.holds["candle"] and s.talk.said.has("_puts"):
		v.holds["candle"] = false
		s.candle_set = true
		s.events.append({"e": "candle", "pos": v.spot})


func _black(s: PrologueSim) -> void:
	s.hands_off = true
	fade = 1.0
	if t in [70, 128, 180, 238]:
		s.events.append({"e": "sweeps", "pos": s.pos})
	if t < DARK_FOR:
		return
	# the morning: he is there again, on his feet
	s.clock = s._ends()[2] + 420
	s.turn_t = 0
	s.become(false)
	s.pos = s._open_ground(Vector3(0.35, 0, 4.2))
	s.prev = s.pos
	s._sound = s.pos
	s.vel = Vector3.ZERO
	s.facing = Vector3(0, 0, -1)
	s.yaw = 0.0
	s.hp = s.max_hp
	s.flasks = s.max_flasks()
	s.foes.assign(s.foes.filter(func(f: HordeSim.Foe) -> bool: return f == s.vester))
	s.gems.clear()
	var v := s.vester
	v.set_at(PrologueSim.SPOT, Vector2(0, 1))
	v.take("sit", "sit")
	v.holds["book"] = true
	s.broom_at = 3
	_slept = true
	s.events.append({"e": "wakes", "pos": s.pos})
	goes_to("dawn")


# --- the morning -----------------------------------------------------------------------------------------------

func _dawn(s: PrologueSim) -> void:
	fade = maxf(0.0, 1.0 - t / 150.0)
	hushed = maxf(0.0, 0.7 - t / 700.0)
	if t in [60, 150, 240]:
		s.events.append({"e": "far_bell", "near": 0.7 - 0.0035 * t, "pos": s.pos})
	if t == 210:
		s.hands_off = false
	if s.broom_at == 3 and t > 210 and s.vel.length() > 0.6:
		s.broom_at = 4
		s.events.append({"e": "broom_falls", "pos": s.pos})
	if t == 240:
		s.talk.play("morning")
	if t < 260 or not s.talk.over():
		return
	if s.talk.ask == "" and not s.talk.said.has("_asked"):
		s.talk.said["_asked"] = true
		s.talk.question("entry", [0, 1, 2])
		_far_t = 0
	_far_t = _far_t + 1 if s._flat(s.pos, s.vester.spot) > 12.0 else 0
	if s.talk.ask_t > 2700 or _far_t > 200:
		s.talk.shut()
		_writes_down(s, "")


func _writes_down(s: PrologueSim, what: String) -> void:
	s.entry = what
	_gives = what
	s.vester.eyes = Vector3.INF
	goes_to("writes")


func _writes(s: PrologueSim) -> void:
	if t == 2 and s.entry != "":
		s.talk.play("entry_" + s.entry)
	if t <= 40:
		t = mini(t, 39) if not s.talk.over() else t
		return
	if t == 41:
		s.vester.take("write", "sit")
	elif t == 74:
		s.events.append({"e": "entry", "what": s.entry, "pos": s.vester.spot})
	elif t == 250:
		s.talk.play("thank_you")
	elif t > 270 and s.talk.over():
		s.vester.holds["book"] = false
		s.vester.take("up", "stand")
		goes_to("gives")


func _gives_now(s: PrologueSim) -> void:
	match _gives:
		"watch":
			s.second_broom = true
			s.events.append({"e": "wood", "pos": s.vester.spot})
		"beast":
			s.his_bell = true
			s.events.append({"e": "belt_bell", "pos": s.pos})
		"name":
			s.has_paper["page"] = true
			s.events.append({"e": "page", "pos": s.vester.spot})
	_gives = ""


## What stays of his answer: a second broom on the step, a bell on his belt, a page.
func _gives_to(s: PrologueSim) -> void:
	var v := s.vester
	if t < 126 or not v.done() and v.pose == "up":
		return
	if _gives == "":
		if v.pose in ["stoop", "reach"] and not v.done():
			return
		s.talk.play("go_in")
		PrologueTerrain.swing(s.ground().door, true)
		s.door_to = 1.0
		s.events.append({"e": "bar_lifts", "pos": PrologueTerrain.DOOR})
		s.events.append({"e": "door_opens", "pos": PrologueTerrain.DOOR})
		v.go(BY_THE_BELL, "stand")
		goes_to("inside")
	elif v.pose == "stand" and (_gives == "watch" or s._flat(s.pos, v.spot) < 2.3 or t > 1500):
		if _gives != "watch":
			var d := s.pos - v.spot
			v.face = v.face.slerp(Vector2(d.x, d.z).normalized(), 0.1).normalized()
			if absf(v.face.angle_to(Vector2(d.x, d.z))) > 0.2:
				return
		v.take("stoop" if _gives == "watch" else "reach", "stand")
	elif v.pose == "stoop" and v.pose_t == 84 or v.pose == "reach" and v.pose_t == 60:
		_gives_now(s)


func _inside(s: PrologueSim) -> void:
	var v := s.vester
	if v.done():
		var d := (PrologueTerrain.BELL if s.pos.z < -11.0 else s.pos) - v.spot
		v.turn_to = Vector2(d.x, d.z).normalized()
	if s.ground().in_hall(s.pos) and s._flat(s.pos, v.spot) < 11.0:
		s.talk.once("not_cracked")


func may_strike(s: PrologueSim) -> bool:
	return stage == "inside" and rim_read and s.talk.over() and _by_the_bell(s) and strokes.size() < 4 and wrong < int(s.tale["bell"]["tries"])


func _by_the_bell(s: PrologueSim) -> bool:
	return s._flat(s.pos, PrologueTerrain.BELL) < PrologueTerrain.BELL_R + 1.5 and s.pos.y < 1.0


## There is no way to fail: a wrong stroke only waits, and after three of them he does it himself.
func struck_bell(s: PrologueSim, long: bool) -> void:
	var want: Array = s.tale["bell"]["rhythm"]
	if strokes.size() >= want.size():
		return
	var right: bool = long == want[strokes.size()]
	s.events.append({"e": "stroke", "long": long, "right": right, "pos": PrologueTerrain.BELL + Vector3.UP * 2.0})
	if right:
		strokes.append(long)
	else:
		strokes.clear()
		wrong += 1
	if strokes.size() == want.size():
		goes_to("answers")
	elif wrong >= int(s.tale["bell"]["tries"]):
		goes_to("answers")
		t = -330


func _answers(s: PrologueSim) -> void:
	if t < 0:      # by himself: long, long, short, long
		for one: Array in [[-300, true], [-215, true], [-130, false], [-80, true]]:
			if t == int(one[0]):
				strokes.append(one[1])
				s.events.append({"e": "stroke", "long": one[1], "right": true, "pos": PrologueTerrain.BELL + Vector3.UP * 2.0})
		return
	if t == 95:
		s.events.append({"e": "answers", "pos": PrologueTerrain.BELL + Vector3.UP * 2.6})
	hushed = clampf(t / 90.0, 0.0, 1.0) if t < 430 else maxf(0.0, 1.0 - (t - 430) / 400.0)
	if t == 420:
		runs = true
	if t == 520:
		_act(s, "thumb")
		s.talk.play("the_lamp")
	if t > 560 and s.talk.over():
		if s.talk.once("said_no"):
			return
		s.vester.go(TO_THE_CHAIN, "stand")
		goes_to("north")


func _north(s: PrologueSim) -> void:
	var v := s.vester
	if s.back_to == 0.0 and v.spot.z < -19.0:
		s.back_to = 1.0
		PrologueTerrain.swing(s.ground().back, true)
		s.events.append({"e": "door_opens", "pos": PrologueTerrain.BACK})
	if s.chain_down:
		if s._flat(s.pos, v.spot) < 11.0 or t > 2400:
			s.talk.once("the_gate")
		if s.talk.said.has("the_gate") and s.talk.over() and v.done() and v.spot.z < -20.0:
			s.open_the_vale()
			v.go(HOME_AGAIN, "sit_down")
			goes_to("free")
		elif v.done() and v.spot.z < -20.0:
			var d := s.pos - v.spot
			v.turn_to = Vector2(d.x, d.z).normalized()
		return
	if v.pose == "reach" and v.pose_t == 70:
		s.chain_down = true
		s.events.append({"e": "chain_down", "pos": Vector3(0, 0.6, -27.5)})
	elif v.pose == "stand" and v.done() and v.spot.z < -25.0:
		v.take("reach", "stand")


func _free(s: PrologueSim) -> void:
	if s.vester.pose == "sit_down" and s.vester.pose_t == 1:
		s.vester.face = Vector2(0, 1)
	if s.vester.pose == "sit_down" and s.vester.done():
		s.vester.take("sit", "sit")
	if s.entry == "" and s.vester.pose == "sit":
		s.vester.holds["book"] = true
	if (s.pos.z < -33.0 or t > 2700) and not s.talk.said.has("_end"):
		s.talk.said["_end"] = true
		s.events.append({"e": "the_end", "pos": s.pos})
	if s.vester.pose == "write" and s.vester.pose_t == 40:
		s.events.append({"e": "entry", "what": s.entry, "pos": s.vester.spot})
		_gives_now(s)


# --- what he does and says -------------------------------------------------------------------------------------

func offers(s: PrologueSim) -> Dictionary:
	var v := s.vester
	var near := not v.away and s._flat(s.pos, v.spot) < 2.9
	if stage == "rest" and not s.seated and s.beast and s.action == "" and s._flat(s.pos, PrologueTerrain.HEARTH) < 2.7:
		return {"kind": "sit", "index": 0}
	if stage == "inside" and _by_the_bell(s) and s.talk.over():
		return {"kind": "bell_rim", "index": 0} if not rim_read else {"kind": "bell_strike", "index": 0}
	if stage == "free" and near and v.pose == "sit" and s.talk.over() and s.talk.ask == "":
		return {"kind": "vester", "index": 0}
	return {}


func used(s: PrologueSim, what: String) -> void:
	match what:
		"bell_rim":
			rim_read = true
			s.events.append({"e": "inscription", "pos": PrologueTerrain.BELL})
			s.talk.play("her_hand")
			if s.read.has("refusal"):
				s.talk.play("the_pen")
			else:
				s.events.append({"e": "marked"})
		"vester":
			if s.entry == "":
				s.talk.play("write_again")
				s.talk.question("entry", [0, 1, 2])
				return
			var may: Array[int] = []
			if not s.talk.said.has("say_shut"):
				may.append(0)
			elif not s.talk.said.has("say_then"):
				may.append(1)
			if s.has_nail() and not s.talk.said.has("say_nail"):
				may.append(2)
			if not may.is_empty():
				s.talk.question("parting", may)


func answered(s: PrologueSim, n: int) -> void:
	var what := s.talk.ask
	if what == "" or not s.talk.over():
		return
	if n not in s.talk.left:
		if n == -1 and what == "parting":
			s.talk.shut()
		return
	match what:
		"word":
			s.talk.left.erase(n)
			s.talk.ask_t = 0
			s.talk.play(["word_orders", "word_none", "word_unknown"][n])
		"entry":
			s.talk.shut()
			var key: String = ["watch", "beast", "name"][n]
			if stage == "dawn":
				_writes_down(s, key)
			else:
				s.entry = key
				_gives = key
				s.talk.play("entry_" + key)
				s.talk.play("thank_you")
				s.vester.take("write", "sit")
				s.vester.holds["book"] = true
		"parting":
			s.talk.shut()
			s.talk.play(["say_shut", "say_then", "say_nail"][n])
			if n == 2:
				s.events.append({"e": "nail_shown", "pos": s.pos})


## He has struck at Vester. That has been tried.
func struck(s: PrologueSim) -> void:
	if stage in ["rises", "door"] and s.talk.line.is_empty():
		if s.talk.once("word_struck"):
			s.talk.ask_t = 0
	elif stage in ["salute", "sits", "rest"] and s.talk.over():
		s.talk.once("long_day")


func woke(s: PrologueSim) -> void:
	if not s.vester.away and s.is_night():
		s.talk.said.erase("still_here")
		s.talk.play("still_here")


func _act(s: PrologueSim, what: String) -> void:
	s.events.append({"e": "act", "what": what, "pos": s.pos})
