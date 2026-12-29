class_name PrologueTour
extends ValeBot
## Plays the whole prologue through the same commands a player sends: for the films, and for the test that it can be finished.
##   word: what he says at the door: any of 0, 1, 2, "strike"; empty: nothing      night: "sit", "strike" or "leave"
##   entry: what he has Vester write: 0, 1, 2 or -1 (nothing)                       papers, loft, well (strikes the bell as it should be), parting

var word: Array = [0, 2]
var night: String = "sit"
var entry: int = 0
var papers: bool = true
var loft: bool = true
var well: bool = true
var parting: bool = true
var dies: bool = false            # stands still once at night, until he has fallen
var done: bool = false            # there is nothing left to do
var _way: Array[Vector3] = []
var _for: String = ""             # what `_way` was made for
var _look: Vector3 = Vector3.INF
var _still: int = 0
var _said: int = 0
var _held: int = -1
var _pan: float = 0.0


func _foe(sim: ValeSim) -> ValeSim.Dead:
	var s := sim as PrologueSim
	var best: ValeSim.Dead = null
	var least := 13.0
	for f: HordeSim.Foe in s.around(s.pos, 13.0):
		var d := f as ValeSim.Dead
		if d == s.vester or s._parts.get(d.id, "") == "runs" or s._parts.get(d.id, "") == "stays" and (d.state == "idle" or s.pos.z < 46.0) or d.rise > 12:
			continue
		var far := d.pos.distance_to(s.pos) + (4.0 if d.state in ["idle", "home"] else 0.0) - (2.0 if d.state == "broken" else 0.0) + (2.0 if d == s.stone else 0.0)
		if far < least:
			least = far
			best = d
	return best


func think(sim: ValeSim) -> Dictionary:
	var s := sim as PrologueSim
	if s.phase != "run" or _foe(s) != null and not s.free and not s.hands_off and s.turn_t == 0:
		if dies and s.deaths == 0 and s.story.stage == "watch":
			return {"stick": Vector2.ZERO, "cmds": []}
		return super(s)
	var cmds: Array = []
	var want := _goal(s, cmds)
	want.y = 0.0
	if _look != Vector3.INF:
		var d := _look - s.pos
		if Vector2(d.x, d.z).length() > 0.6:
			var to := rad_to_deg(atan2(-d.x, -d.z))
			_yaw = wrapf(_yaw + clampf(wrapf(to - _yaw, -180.0, 180.0) * 0.035, -1.5, 1.5), -180.0, 180.0)
	elif _pan != 0.0:
		_yaw = wrapf(_yaw + _pan, -180.0, 180.0)
	cmds.append({"look": [snappedf(_yaw, 0.01), _pitch]})
	var a := deg_to_rad(_yaw)
	var stick := Vector2(want.dot(Vector3(cos(a), 0, -sin(a))), want.dot(Vector3(-sin(a), 0, -cos(a))))
	return {"stick": Vector2(snappedf(stick.x, 0.001), snappedf(stick.y, 0.001)), "cmds": cmds}


var _pitch: float = -10.0


## Along these places, one after another. `name`: what for; the way is made once for each.
func _along(s: PrologueSim, name: String, places: Array[Vector3], pace: float) -> Vector3:
	if _for != name:
		_for = name
		_way.assign(places)
	if _way.is_empty():
		return Vector3.ZERO
	var d := (_way[0] - s.pos).slide(Vector3.UP)
	if d.length() < 0.3:
		_way.pop_front()
		return _along(s, name, places, pace)
	return d.normalized() * minf(pace, 0.25 + d.length() * 0.8 if _way.size() == 1 else pace)


func _goal(s: PrologueSim, cmds: Array) -> Vector3:
	var story := s.story
	var v := s.vester
	_look = v.spot + Vector3.UP * 1.6
	_pitch = -9.0
	_pan = 0.0
	match story.stage:
		"road":
			return _road(s, cmds)
		"rises", "door":
			var go := _along(s, "to him", [Vector3(-0.1, 0, 4.0), Vector3(-0.3, 0, 0.4)], 0.42)
			if go == Vector3.ZERO and s.talk.ask == "word" and s.talk.over() and s.talk.ask_t > 50 and _said < word.size():
				var what: Variant = word[_said]
				if what is String:
					if s.talk.ask_t % 50 == 1 and s._flat(s.pos, v.spot) < 3.2:
						cmds.append({"do": "light"})
						_said += 1
				else:
					cmds.append({"do": "answer", "n": what})
					_said += 1
			if what_strikes() and go == Vector3.ZERO and s._flat(s.pos, v.spot) > 3.0 and s.talk.ask == "word":
				return (v.spot - s.pos).normalized() * 0.4
			return go
		"refused", "shuts":
			_said = 0
			return _along(s, "back a little", [Vector3(0.2, 0, 1.6)], 0.3) if story.stage == "refused" and story.t > 330 else Vector3.ZERO
		"hush":
			_look = Vector3(0, 3, -10) if story.t < 260 else Vector3.INF
			_pan = -0.16 if story.t < 640 else 0.0
			return _along(s, "down", [Vector3(0.6, 0, 3.4)], 0.24) if story.t < 200 else Vector3.ZERO
		"alone", "silence":
			var r := s.runner()
			if r != null:
				_look = r.pos
				return Vector3.ZERO
			_look = Vector3(0, 1.4, -8.0) if v.away else v.spot + Vector3.UP
			return _along(s, "waits for him", [Vector3(0.3, 0, 1.4)], 0.35)
		"salute", "sits":
			return Vector3.ZERO
		"rest":
			return _night(s, cmds)
		"knock":
			_look = PrologueTerrain.SLAB if story.t > 60 else v.spot
			return Vector3.ZERO
		"watch", "stone":
			_look = (s.stone.pos if s.stone != null else Vector3(5.0, 0, 2.0))
			return _along(s, "his post " + str(story.t / 500), [Vector3(1.2, 0, 1.6)], 0.5)
		"after", "black":
			_look = v.spot if story.t > 240 or s.stone_fell == Vector3.INF else s.stone_fell
			return _along(s, "aside", [Vector3(2.6, 0, 0.2) if s.stone_fell.x < 0.5 else Vector3(-2.8, 0, 0.6)], 0.3) if story.t > 200 else Vector3.ZERO
		"dawn", "writes":
			if story.t < 5:
				_yaw = 0.0
			if story.t < 780 and story.stage == "dawn" and s.talk.ask == "":
				return Vector3.ZERO if story.t < 560 else _along(s, "to the step", [Vector3(-0.2, 0, -0.7)], 0.3)
			if s.talk.ask == "entry" and s.talk.over() and s.talk.ask_t > 110:
				if entry >= 0:
					cmds.append({"do": "answer", "n": entry})
				else:
					return _along(s, "walks off", [Vector3(2, 0, 6), Vector3(1, 0, 14)], 0.5)
			return _along(s, "to the step", [Vector3(-0.2, 0, -0.7)], 0.3) if entry >= 0 else Vector3.ZERO
		"gives":
			return _along(s, "takes it", [Vector3(-0.3, 0, -2.0)], 0.3) if v.pose != "stoop" else Vector3.ZERO
		"inside":
			return _bell(s, cmds)
		"answers":
			_look = PrologueTerrain.BELL + Vector3.UP * 1.8 if s.talk.over() else v.spot + Vector3.UP * 1.6 if s.talk.said.has("said_no") else PrologueTerrain.BELL
			return Vector3.ZERO
		"north", "free":
			return _leaves(s, cmds)
	return Vector3.ZERO


func what_strikes() -> bool:
	return _said < word.size() and word[_said] is String


func _road(s: PrologueSim, cmds: Array) -> Vector3:
	_look = s.pos + Vector3(0, 0, -5)
	if s.t < 40:
		_yaw = 0.0
	if s.story.t == 420:
		cmds.append({"do": "put_away"})
	if papers and s.story.t in [470, 900]:
		cmds.append({"do": "read", "id": "warrant" if s.story.t == 470 else "refusal"})
	if papers and s.story.t in [840, 1660]:
		cmds.append({"do": "put_away"})
	if s.story.t < (1690 if papers else 440):
		return Vector3.ZERO
	if s.pos.z < 41.5 and _still < 250:
		_still += 1
		_look = PrologueTerrain.HAND_ON if _still < 190 else s.pos + Vector3(0, 0, -5)
		return Vector3.ZERO
	return _along(s, "road", [Vector3(0.8, 0, 62), Vector3(0.6, 0, 41), Vector3(0.2, 0, 14), Vector3(0, 0, 5)], 0.72)


func _night(s: PrologueSim, cmds: Array) -> Vector3:
	match night:
		"sit":
			if s.seated:
				_look = s.vester.spot + Vector3.UP * 1.2
				_look = _look.lerp(Vector3(-1.2, 1, -8), 0.35)
				return Vector3.ZERO
			if s.in_reach().get("kind", "") == "sit" and s.story.t > 40 and s._flat(s.pos, PrologueTerrain.HEARTH) < 1.9:
				cmds.append({"do": "use"})
			return _along(s, "to the fire", [PrologueTerrain.HEARTH + Vector3(0.1, 0, 1.0)], 0.3)
		"strike":
			if s.talk.said.has("long_day"):
				return _along(s, "leaves", [Vector3(2, 0, 9.5)], 0.4)
			if s._flat(s.pos, s.vester.spot) > 2.9:
				return (s.vester.spot - s.pos).normalized() * 0.4
			if s.story.t % 90 == 0:
				cmds.append({"do": "light"})
		"leave":
			if s.story.t > 60:
				return _along(s, "leaves", [Vector3(2, 0, 8.6), Vector3(3, 0, 9.5)], 0.4)
	return Vector3.ZERO


func _bell(s: PrologueSim, cmds: Array) -> Vector3:
	var go := _along(s, "in", [Vector3(-0.2, 0, -2.6), Vector3(0.2, 0, -5.0), Vector3(0.2, 0, -9.0), Vector3(0.9, 0, -13.9)], 0.32)
	_look = PrologueTerrain.BELL + Vector3.UP * 2.0 if s.pos.z < -7.5 else Vector3(0, 1, -14)
	_pitch = -4.0
	if go != Vector3.ZERO or not s.talk.said.has("not_cracked") or not s.talk.over():
		return go
	if not s.story.rim_read:
		cmds.append({"do": "use"})
	elif s.story.may_strike(s) and s.pull_t < 0:
		_still += 1
		if _still > 330:
			_still = 262
			_held = 0
			cmds.append({"do": "strike", "on": true})
	elif s.pull_t >= 0:
		_held += 1
		var long: bool = s.tale["bell"]["rhythm"][s.story.strokes.size()] == well
		if _held > (34 if long else 7):
			cmds.append({"do": "strike", "on": false})
	return Vector3.ZERO


func _leaves(s: PrologueSim, cmds: Array) -> Vector3:
	_look = s.pos + s.facing * 4.0 + Vector3.UP
	_pitch = -8.0
	if loft and not s.tin_taken:
		if s.in_reach().get("kind", "") in ["loose_brick", "bricks", "tin"]:
			_still += 1
			_look = PrologueTerrain.BRICKS + Vector3(-1.0, 1.0, 0)
			if _still % 170 == 0:
				cmds.append({"do": "use"})
			return Vector3.ZERO if not s.bricks_gone or s.in_reach()["kind"] == "tin" else Vector3.LEFT * 0.3
		var up := PrologueTerrain.steps()
		var way: Array[Vector3] = [Vector3(-2.6, 0, -13.2), Vector3(-3.5, 0, -12.9)]
		way.append_array(up)
		way.append(Vector3(-4.9, 3.78, -21.9))
		if s.bricks_gone:
			return _along(s, "loft", [Vector3(-7.4, 3.78, -21.9), Vector3(-9.2, 3.78, -21.4), Vector3(-9.0, 3.78, -20.9)], 0.3)
		var go := _along(s, "stair", way, 0.42)
		if s.on_ground and s.pos.y > 1.9 and s.pos.y < 2.4 and s.pos.z < -16.4:
			cmds.append({"do": "jump"})
		return go
	if s.tin_taken and _for in ["loft", "down"]:
		_still = 0
		var down := _along(s, "down", [Vector3(-7.4, 3.78, -21.9), Vector3(-5.0, 3.78, -21.9), Vector3(-3.4, 0, -21.6), Vector3(-1.4, 0, -21.4), Vector3(0, 0, -22.6), Vector3(0, 0, -24.4)], 0.42)
		if down != Vector3.ZERO:
			return down
	if s.story.stage == "north":
		_look = s.vester.spot + Vector3.UP * 1.6
		return _along(s, "after him", [Vector3(-2.4, 0, -14.6), Vector3(-2.6, 0, -17.0), Vector3(-1.4, 0, -21.0), Vector3(0, 0, -23.2), Vector3(0.6, 0, -24.6)], 0.34) if s.chain_down or s.vester.spot.z < -21.0 or _for == "after him" else Vector3.ZERO
	if parting and not s.talk.said.has("say_then"):
		if s.vester.going() or s.vester.pose != "sit":
			_look = s.vester.spot + Vector3.UP
			return _along(s, "lets him by", [Vector3(2.2, 0, -25.0)], 0.3)
		_look = s.vester.spot + Vector3.UP * 1.3
		var back := _along(s, "back to him", [Vector3(0, 0, -22.8), Vector3(-1.6, 0, -20.6), Vector3(-2.7, 0, -16.6), Vector3(-0.6, 0, -12.2), Vector3(0, 0, -8.4), Vector3(1.9, 0, -5.0), Vector3(1.9, 0, -2.6), Vector3(0.4, 0, -1.9)], 0.6)
		if back != Vector3.ZERO:
			_look = s.pos + back * 5.0 + Vector3.UP
			return back
		if s.talk.ask == "parting" and s.talk.over():
			_still += 1
			if _still % 60 == 0:
				cmds.append({"do": "answer", "n": s.talk.left[-1]})
		elif s.talk.over() and s.in_reach().get("kind", "") == "vester":
			cmds.append({"do": "use"})
		return Vector3.ZERO
	if not s.talk.over():
		return Vector3.ZERO
	var out: Array[Vector3] = [Vector3(1.9, 0, -2.6), Vector3(1.4, 0, -5.0), Vector3(0, 0, -7.4), Vector3(-0.6, 0, -12.2), Vector3(-2.7, 0, -16.6), Vector3(-1.6, 0, -20.6), Vector3(0, 0, -22.8), Vector3(0, 0, -28.0), Vector3(0, 0, -39.0)]
	if s.pos.z < -20.0 and _for != "away":
		out = [Vector3(0, 0, -28.0), Vector3(0, 0, -39.0)]
	var last := _along(s, "away", out, 0.5)
	done = last == Vector3.ZERO
	return last
