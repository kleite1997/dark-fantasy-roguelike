class_name HeroBot
extends RefCounted
## Plays each candidate the way it is meant to be played, through the same commands a player sends. For clips.

## Who stands where when the clip starts: kind, place from him, ticks before it may strike (-1: asleep).
const CAST: Dictionary = {
	"grave": [["husk", Vector3(-2.2, 0, -9.0), 60], ["husk", Vector3(1.0, 0, -9.6), 40], ["husk", Vector3(2.8, 0, -11.0), 110], ["husk", Vector3(-0.6, 0, -12.5), 150], ["bearer", Vector3(1.5, 0, -16.0), 330]],
	"traitor": [["bearer", Vector3(0.2, 0, -7.0), 90], ["husk", Vector3(-2.6, 0, -8.0), 120], ["husk", Vector3(2.8, 0, -8.6), 150]],
	"man": [["husk", Vector3(-0.3, 0, -5.0), 34], ["husk", Vector3(-1.8, 0, -13.0), 400], ["husk", Vector3(1.6, 0, -13.6), 400], ["cur", Vector3(3.0, 0, -21.0), 190], ["bearer", Vector3(0.4, 0, -16.0), 200]],
	"dusk": [["husk", Vector3(-0.3, 0, -5.0), 34], ["husk", Vector3(-3.6, 0, -7.4), 400], ["husk", Vector3(3.4, 0, -7.8), 420], ["bearer", Vector3(0.4, 0, -11.0), 380], ["husk", Vector3(-5.0, 0, -13.0), 460]],
	"pierced": [["husk", Vector3(-0.2, 0, -6.5), 70], ["husk", Vector3(1.7, 0, -8.6), 150], ["husk", Vector3(-2.2, 0, -9.2), 180], ["bearer", Vector3(0.6, 0, -12.5), 260], ["husk", Vector3(-3.6, 0, -13.5), 330], ["husk", Vector3(3.8, 0, -13.0), 350]],
	"reeve": [["husk", Vector3(-0.2, 0, -6.5), 70], ["husk", Vector3(1.7, 0, -8.2), 130], ["husk", Vector3(-2.0, 0, -9.6), 300], ["bearer", Vector3(0.6, 0, -13.5), 330], ["husk", Vector3(-3.6, 0, -13.5), 330], ["husk", Vector3(3.8, 0, -13.0), 350]],
	"reeve_night": [["husk", Vector3(-0.3, 0, -5.2), 150], ["husk", Vector3(0.6, 0, -6.8), 170], ["husk", Vector3(-0.2, 0, -8.4), 190], ["bearer", Vector3(0.4, 0, -15.0), 200], ["husk", Vector3(3.5, 0, -17.0), 300], ["husk", Vector3(-3.5, 0, -18.0), 360]],
	"one": [["husk", Vector3(-0.2, 0, -3.4), 600]], "ring": [["husk", Vector3(-1.9, 0, -2.6), 600], ["husk", Vector3(0.2, 0, -3.3), 600], ["husk", Vector3(2.0, 0, -2.4), 600]],
	"man_big": [["bearer", Vector3(0.0, 0, -5.6), 40]],
	"seam": [["husk", Vector3(-3.4, 0, -10.0), 150], ["husk", Vector3(3.2, 0, -10.5), 190], ["bearer", Vector3(0.2, 0, -13.0), 240], ["husk", Vector3(-6.0, 0, -13.5), 260], ["cur", Vector3(5.4, 0, -14.0), 300]],
	"hound": [["husk", Vector3(-1.4, 0, -13.5), 100], ["husk", Vector3(3.0, 0, -14.5), 170], ["bearer", Vector3(0.4, 0, -17.0), 220], ["cur", Vector3(-5.0, 0, -17.0), 360], ["husk", Vector3(4.5, 0, -18.0), 400]],
	"toll": [["bearer", Vector3(0.0, 0, -7.0), 150], ["husk", Vector3(-1.8, 0, -7.6), 110], ["husk", Vector3(2.0, 0, -8.0), 140], ["husk", Vector3(-6.0, 0, -13.0), -1], ["husk", Vector3(6.0, 0, -12.0), -1]]}

var who: String
var t: int = 0
var step: int = 0
var since: int = 0
var _eyes: ValeBot = ValeBot.new()
var _roll: int = -99


func _init(p_who: String) -> void:
	who = p_who


func think(sim: ValeSim) -> Dictionary:
	t += 1
	since += 1
	var cmds: Array = []
	var go := Vector3.ZERO
	if t > 26:
		match who:
			"grave":
				go = _grave(sim as GraveSim, cmds)
			"traitor":
				go = _traitor(sim as TraitorSim, cmds)
			"man":
				var man := sim as WerewolfSim
				go = Vector3.ZERO if man.held_by_turn() else _hound(man, cmds) if man.beast else _man(man, cmds)
			"pierced":
				var him := sim as PiercedSim
				go = Vector3.ZERO if him.held_by_turn() else _hound(him, cmds) if him.beast else _pierced(him, cmds)
			"reeve":
				var reeve := sim as ReeveSim
				go = Vector3.ZERO if reeve.held_by_turn() else (_possessed(reeve, cmds) if not Args.has("hunt") else _hound(reeve, cmds)) if reeve.beast else _reeve(reeve, cmds)
			"seam":
				go = _seam(sim as SeamSim, cmds)
			"hound":
				go = _hound(sim as HoundSim, cmds)
			"toll":
				go = _toll(sim as TollSim, cmds)
	var a := deg_to_rad(sim.yaw)
	return {"stick": Vector2(go.dot(Vector3(cos(a), 0, -sin(a))), go.dot(Vector3(-sin(a), 0, -cos(a)))).limit_length(1.0), "cmds": cmds}


func _next() -> void:
	step += 1
	since = 0


func _to(sim: ValeSim, at: Vector3) -> Vector3:
	return (at - sim.pos).slide(Vector3.UP)


func _dodge(sim: ValeSim, cmds: Array) -> Vector3:
	var danger: Vector3 = _eyes._danger(sim)
	if danger != Vector3.ZERO and sim.dash_wait == 0 and t - _roll > 26:
		_roll = t
		cmds.append({"do": "dash"})
	return danger


func _grave(sim: GraveSim, cmds: Array) -> Vector3:
	var foe := sim.nearest(sim.pos, 30.0)
	var d := _to(sim, foe.pos) if foe != null else Vector3.ZERO
	match step:
		0:  # up to them with the coffin on his back
			if sim.action == "plant":
				_next()
			elif d.length() < 5.4:
				cmds.append({"do": "third"})
				return Vector3.ZERO
			return d.normalized()
		1:  # quick now: spade, and she holds one
			if since < 34:
				return Vector3.ZERO
			var away := _dodge(sim, cmds)
			if away != Vector3.ZERO:
				return away
			if since > 210:
				_next()
			var prey: HordeSim.Foe = null
			for f: HordeSim.Foe in sim.around(sim.pos, 12.0):
				if f != sim.held and f.kind == "husk" and (prey == null or f.pos.distance_to(sim.pos) < prey.pos.distance_to(sim.pos)):
					prey = f
			if prey == null:
				_next()
				return Vector3.ZERO
			var to := _to(sim, prey.pos)
			var home := _to(sim, sim.box + Vector3(sin(sim.box_yaw), 0, cos(sim.box_yaw)) * 1.6)
			if to.length() > (2.4 if sim.held == null else 3.6) and home.length() > 0.9:  # lets them come to him and to her
				return home.normalized()
			if to.length() > 3.6:
				return Vector3.ZERO
			if to.length() < 2.6 and sim.action == "" or sim.action == "attack" and sim.action_t > 13:
				cmds.append({"do": "light"})
			return to.normalized() if to.length() > 1.9 else to.normalized() * 0.3
		2:  # puts them between himself and it
			var a := deg_to_rad(sim.yaw)
			var go := _to(sim, sim.box + Vector3(-cos(a), 0, sin(a)) * 6.5)  # across the picture; they come after him
			var line := _to(sim, sim.box)
			var between := 0
			for f: HordeSim.Foe in sim.around(sim.pos, 12.0):
				var d2 := _to(sim, f.pos)
				var along := d2.dot(line.normalized())
				if along > 0.8 and along < line.length() - 0.5 and (d2 - line.normalized() * along).length() < 1.3:
					between += 1
			if sim.action == "recall":
				_next()
				return Vector3.ZERO
			if line.length() > 4.2 and (between >= 2 or between == 1 and since > 60) or since > 170:
				cmds.append({"do": "third"})
				return Vector3.ZERO
			if foe != null and line.length() > 4.6:
				go = _to(sim, foe.pos + (foe.pos - sim.box).slide(Vector3.UP).normalized() * 2.6)
			var back := _dodge(sim, cmds)
			return back if back != Vector3.ZERO else go.normalized()
		3:
			if since < 46:
				return Vector3.ZERO
			if sim.action == "heavy_attack":
				_next()
			elif foe != null and d.length() < 3.4 and sim.action == "":
				cmds.append({"do": "heavy"})
				return Vector3.ZERO
			return d.normalized() * 0.8
	return Vector3.ZERO


func _traitor(sim: TraitorSim, cmds: Array) -> Vector3:
	var big: HordeSim.Foe = null
	var small: HordeSim.Foe = null
	for f: HordeSim.Foe in sim.around(sim.pos, 16.0):
		if f.kind == "bearer":
			big = f
		elif small == null or f.pos.distance_to(sim.pos) < small.pos.distance_to(sim.pos):
			small = f
	match step:
		0:  # two into a small one, then straight through him
			if small == null:
				_next()
				return Vector3.ZERO
			if sim.inside(small).size() >= 2 and sim.dash_wait == 0:
				cmds.append({"do": "dash"})
				_next()
				return _to(sim, small.pos).normalized()
			return _press(sim, small, cmds)
		1:  # seven into the big one
			if since < 26:
				return Vector3.ZERO
			if big == null or sim.inside(big).size() >= 7 or sim.on_back() == 0:
				_next()
				return Vector3.ZERO
			return _press(sim, big, cmds)
		2:  # and out with all of them
			if sim.action == "heavy_attack":
				_next()
				return Vector3.ZERO
			var back := _dodge(sim, cmds) if since < 60 else Vector3.ZERO
			if back != Vector3.ZERO:
				return back
			if sim.action == "":
				cmds.append({"do": "heavy"})
			return Vector3.ZERO
		3:
			if since > 70 and small != null:
				return _press(sim, small, cmds)
	return Vector3.ZERO


func _press(sim: ValeSim, foe: HordeSim.Foe, cmds: Array) -> Vector3:
	var away := _dodge(sim, cmds)
	if away != Vector3.ZERO:
		return away
	var to := _to(sim, foe.pos)
	if to.length() < foe.radius + 2.2 and (sim.action == "" or sim.action == "attack" and sim.action_t > 13):
		cmds.append({"do": "light"})
	return to.normalized() if to.length() > foe.radius + 1.5 else to.normalized() * 0.25


## Walks in between swings and strikes when the hammer hangs still.
func _toll(sim: TollSim, cmds: Array) -> Vector3:
	var foe := sim.nearest(sim.pos, 20.0)
	if foe == null or step > 0:
		return Vector3.ZERO
	var to := _to(sim, foe.pos)
	if sim.action == "seventh":
		_next()
		return Vector3.ZERO
	var away := _dodge(sim, cmds)
	if away != Vector3.ZERO and (sim.dash_t > 0 or sim.hang == 0 or not cmds.is_empty()):
		return away
	var near := to.length() < foe.radius + 2.6
	if sim.action == "" and (sim.hang in range(4, 10) or sim.tolls == 0 and near and absf(sim.across()) > 0.97):
		cmds.append({"do": "light"})
	return to.normalized() * (1.0 if not near else 0.2)


## Never stands: from one to the next, claws between leaps.
func _hound(sim: HoundSim, cmds: Array) -> Vector3:
	var foe := sim.nearest(sim.pos, 26.0)
	if foe == null:
		return Vector3.ZERO
	var to := _to(sim, foe.pos)
	if sim.action in ["leap", "maul", "wheel"]:
		return Vector3.ZERO
	if sim is PiercedSim and sim.action == "" and sim.stamina > 45.0 and to.length() < 7.0 and to.length() > 2.0:
		var way := to.normalized()
		var lined := sim.around(sim.pos + way * 4.0, 4.5).filter(func(f: HordeSim.Foe) -> bool: return absf((f.pos - sim.pos).dot(way.cross(Vector3.UP))) < 2.2)
		if lined.size() >= 2:
			cmds.append({"do": "third"})
			return way
	var away := _dodge(sim, cmds)
	if away != Vector3.ZERO:
		return away
	var far := to.length() - foe.radius
	var ripe: bool = foe.kind == "bearer" and sim.scent.get(foe.id, 0) >= 3
	if ripe and sim.action == "attack":
		return Vector3.ZERO
	if sim.action == "" and sim.stamina > 6.0 and (far > 2.6 and far < 7.6 or ripe):
		cmds.append({"do": "heavy"})
	elif far < 1.9 and (sim.action == "" or sim.action == "attack" and sim.action_t >= 8):
		cmds.append({"do": "light"})
	return to.normalized() if far > 1.0 else to.normalized() * 0.2


## On its hind legs, the fork in one hand: walks at them, does not step aside, and finishes every blow.
func _possessed(sim: ReeveSim, cmds: Array) -> Vector3:
	var foe := sim.nearest(sim.pos, 26.0)
	if foe == null or sim.action not in ["", "attack"]:
		return Vector3.ZERO
	var to := _to(sim, foe.pos)
	var d := to.length() - foe.radius
	var ready := sim.action == "" or sim.action_t >= int(ReeveSim.REAVE["next"])
	var close := sim.around(sim.pos, 4.4).size()
	if ready and d < 2.7 and sim.stamina > 8.0:
		cmds.append({"do": "heavy" if sim.stamina > 40.0 and sim.combo == 3 and (close >= 2 or foe.kind == "bearer") else "light"})
		return to.normalized() * 0.2
	return to.normalized() * (0.55 if d < 7.0 else 1.0) if sim.action == "" and d > 1.8 else Vector3.ZERO


## Backs away, sews in whoever has no thread yet, and hauls when enough of them hang together.
func _seam(sim: SeamSim, cmds: Array) -> Vector3:
	var foes := sim.around(sim.pos, 16.0)
	var bare: HordeSim.Foe = null
	for f: HordeSim.Foe in foes:
		if not sim.sewn(f) and (bare == null or f.pos.distance_to(sim.pos) < bare.pos.distance_to(sim.pos)):
			bare = f
	var away := _dodge(sim, cmds)
	if away != Vector3.ZERO:
		return away
	if sim.action == "" and (sim.seam.size() >= 4 or bare == null and sim.seam.size() >= 2):
		cmds.append({"do": "heavy"})
		return Vector3.ZERO
	if sim.action == "" and bare != null and sim.needles.is_empty():
		cmds.append({"do": "light"})
		return _to(sim, bare.pos).normalized() * 0.25
	var close := sim.nearest(sim.pos, 5.0)
	if close != null and sim.action == "":
		return -_to(sim, close.pos).normalized() * 0.7
	return Vector3.ZERO


## Lets them come: the butt in the ground when they jump, thrusts at arm's length, the chain for one who hangs back.
func _man(sim: WerewolfSim, cmds: Array) -> Vector3:
	var foe := sim.nearest(sim.pos, 16.0) as ValeSim.Dead
	if foe == null or sim.action != "" and not sim._swinging() and sim.action != "brace":
		return Vector3.ZERO
	var d := sim._flat(foe.pos, sim.pos) - foe.radius
	var coming: ValeSim.Dead = null
	for f: ValeSim.Dead in sim.around(sim.pos, 7.5):
		if f.state in ["windup", "strike"] and not f.blow.has("slam") and (coming == null or f.windup < coming.windup):
			coming = f
	if coming != null:
		if sim.action != "brace" and coming.windup < 22 and coming.windup > 8:
			sim.facing = _to(sim, coming.pos).normalized()
			cmds.append({"do": "heavy"})
		return Vector3.ZERO
	if sim.action == "brace" and sim.action_t < 20:
		return Vector3.ZERO
	var away := _dodge(sim, cmds) if foe.kind == "bearer" and foe.blow.has("slam") and sim.action == "" else Vector3.ZERO
	if away != Vector3.ZERO:
		return away
	if d < 3.3 and sim.stamina > 20.0 and (foe.kind != "bearer" or foe.state == "broken" or sim.around(sim.pos, 9.0).size() > 1):
		cmds.append({"do": "light"})
		return _to(sim, foe.pos).normalized() * 0.2
	if sim.action == "" and d > 3.6 and d < 9.0 and foe.mass < 2.0 and sim.chain_wait == 0 and sim.kills == 1 and foe.kind == "husk":
		cmds.append({"do": "third"})
		return _to(sim, foe.pos).normalized() * 0.2
	if sim.action == "" and (foe.kind == "bearer" and d > 1.4 or sim.kills > 1 and d > 3.0):  # up to them, if they will not come
		return _to(sim, foe.pos).normalized()
	return Vector3.ZERO


## Keeps them at the end of the fork: hauls in whoever hangs back, sweeps, and goes right round when they stand about him.
func _reeve(sim: ReeveSim, cmds: Array) -> Vector3:
	var foe := sim.nearest(sim.pos, 26.0) as ValeSim.Dead
	if foe == null or sim.action not in ["", "attack"]:
		return Vector3.ZERO
	var to := _to(sim, foe.pos)
	var d := to.length() - foe.radius
	if sim.action == "":
		var away := _dodge(sim, cmds)
		if away != Vector3.ZERO:
			return away
	var calm := sim.around(sim.pos, 5.0).all(func(f: HordeSim.Foe) -> bool: return (f as ValeSim.Dead).state not in ["windup", "strike"])
	var close := sim.around(sim.pos, 4.6).size()
	if sim.action == "" and sim.chain_wait == 0 and sim.stamina > 25.0 and calm and d > 2.6 and d < 8.5 and (foe.mass < 2.0 or sim.stir >= ReeveSim.HOLDS):
		cmds.append({"do": "third"})
		return Vector3.ZERO
	if (sim.action == "" or sim.action_t >= 17) and d < 2.9 and sim.stamina > 6.0:
		cmds.append({"do": "heavy" if calm and sim.stamina > 45.0 and close >= 2 and sim.combo in [0, 3] else "light"})
		return to.normalized() * 0.2
	return to.normalized() * (1.0 if d > 2.2 else 0.0) if sim.action == "" else Vector3.ZERO


## Walks up to them with it still in him. Pulls it out into the first, cuts, takes his time over the heavy one when nobody is
## about to strike, and puts it back when it is wide awake and enough of them stand round him.
func _pierced(sim: PiercedSim, cmds: Array) -> Vector3:
	var foe := sim.nearest(sim.pos, 26.0) as ValeSim.Dead
	if foe == null or sim.action in ["shut", "heavy_attack"]:
		return Vector3.ZERO
	var to := _to(sim, foe.pos)
	var d := to.length() - foe.radius
	if sim.action == "":
		var away := _dodge(sim, cmds)
		if away != Vector3.ZERO:
			return away
	var close := sim.around(sim.pos, 4.6).size()
	if not sim.sheathed and sim.action in ["", "attack"] and (sim.stir > 0.62 and close >= 2 or sim.stir > 0.85 and close >= 1):
		if sim.action == "":
			cmds.append({"do": "third"})
		return Vector3.ZERO
	var ready := sim.action == "" or sim.action == "draw" and sim.action_t >= PiercedSim.DRAW.z or sim.action == "attack" and sim.action_t >= 15
	if ready and d < (3.0 if sim.sheathed else 2.5) and sim.stamina > 6.0:
		var calm := true
		for f: ValeSim.Dead in sim.around(sim.pos, 5.0):
			calm = calm and f.state not in ["windup", "strike"]
		cmds.append({"do": "heavy" if not sim.sheathed and calm and sim.stamina > 45.0 and (foe.kind == "bearer" or close >= 2) and sim.combo in [0, 3] else "light"})
		return to.normalized() * 0.2
	return to.normalized() if d > 1.6 and sim.action == "" else Vector3.ZERO
