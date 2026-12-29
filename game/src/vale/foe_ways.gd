class_name FoeWays
extends RefCounted
## What two of the dead have that the others do not: the lid one carries, and the candles another wears. FoeMind asks it.
## The lid is heavy: it wears, it is knocked aside, its bearer loses his footing behind it, and he can only turn it slowly.
## Her nails are heated in her own candles: whoever gets to her puts them out, and she has to light them again.

var kinds: Dictionary


func _init(p_spec: Dictionary) -> void:
	kinds = p_spec["kinds"]


func _of(f: ValeSim.Dead, what: String) -> Dictionary:
	return (kinds.get(f.kind, {}) as Dictionary).get(what, {})


func tick(sim: ValeSim, f: ValeSim.Dead) -> void:
	f.gap = maxi(0, f.gap - 1)
	f.brace = maxi(0, f.brace - 1)
	f.braces = maxi(0, f.braces - 1)
	if f.out > 0:
		f.out -= 1
		if f.out == 0:
			sim.events.append({"e": "relit", "pos": f.pos, "id": f.id})
	var s := _of(f, "shield")
	# he sees a blow begin and sets the lid down before it. Then he cannot turn it, so his sides are open; and he cannot do it for ever
	if not s.is_empty() and f.state == "hunt" and f.braces == 0 and f.gap == 0 and sim.busy_with_a_blow() and sim._flat(f.pos, sim.pos) < f.radius + 4.0:
		_set_down(sim, f, int(s["brace"][0]), int(s["brace"][1]))


func _set_down(sim: ValeSim, f: ValeSim.Dead, ticks: int, rest: int) -> void:
	f.brace = ticks
	f.braces = ticks + rest
	sim.events.append({"e": "set_down", "pos": f.pos + Vector3(f.face.x, 0, f.face.y) * 0.7, "id": f.id})


## He begins to change: those with something to stand behind do not run from it.
func changed(sim: ValeSim, near: Array[ValeSim.Dead]) -> void:
	for f: ValeSim.Dead in near:
		if not _of(f, "shield").is_empty():
			_set_down(sim, f, 90, 60)


# --- the lid ------------------------------------------------------------------------------------------------

## It covers him while he waits and winds up; as he strikes, and until he has his feet again, he is open. So is his back, and the
## side he has not turned to him yet, and the whole of him while it is knocked aside. The less footing he has left, the lower it hangs.
func covers(sim: ValeSim, f: ValeSim.Dead, from: Vector3) -> Dictionary:
	var s := _of(f, "shield")
	if s.is_empty() or f.state not in ["hunt", "windup"] or f.gap > 0:
		return {}
	var way := from if from != Vector3.ZERO else sim.pos - f.pos
	var arc := lerpf(float(s["arc"][0]), float(s["arc"][1]), clampf(f.poise / f.max_poise, 0.0, 1.0))
	if f.face.dot(Vector2(way.x, way.z).normalized()) <= cos(deg_to_rad(arc * 0.5)):
		return {}
	return {"through": s["through"][f.wear], "poise": s["poise"], "heavy": s["heavy"]}


## A blow it stopped is a blow it took.
func stopped(sim: ValeSim, f: ValeSim.Dead, dmg: float) -> void:
	f.worn += dmg
	var s := _of(f, "shield")
	if f.wear < (s["wears"] as Array).size() and f.worn >= float(s["wears"][f.wear]):
		f.wear += 1
		sim.events.append({"e": "split", "pos": f.pos + Vector3(f.face.x, 0, f.face.y) * 0.75 + Vector3.UP * 1.1, "dir": Vector3(f.face.x, 0, f.face.y), "id": f.id, "n": f.wear})


## Heavy enough to move it: for a moment there is nothing before him. A blow of his that had begun goes on.
func knocked(sim: ValeSim, f: ValeSim.Dead) -> void:
	if f.gap == 0:
		f.gap = int(_of(f, "shield")["gap"])
		f.brace = 0
		sim.events.append({"e": "knocked", "pos": f.pos + Vector3(f.face.x, 0, f.face.y) * 0.7 + Vector3.UP, "id": f.id})


## Under that weight he does not walk evenly: he heaves it forward, and stands, and heaves again.
func tread(sim: ValeSim, f: ValeSim.Dead, go: Vector2) -> Vector2:
	if not (kinds.get(f.kind, {}) as Dictionary).get("march", false) or f.state in ["strike", "home"] or go == Vector2.ZERO:
		return go
	var now := absf(sin(f.walk))
	if signf(sin(f.walk)) != signf(sin(f.walk + go.length() / 60.0 * 2.6)):
		sim.events.append({"e": "tread", "pos": f.pos, "id": f.id})
	return go * (0.42 + 0.95 * now)


# --- the candles --------------------------------------------------------------------------------------------

## Hurt, she loses her light, and with it the nail she was heating.
func hurt(sim: ValeSim, f: ValeSim.Dead) -> void:
	var c := _of(f, "candles")
	if c.is_empty():
		return
	if f.out == 0:
		sim.events.append({"e": "gutter", "pos": f.pos + Vector3.UP * 2.2, "id": f.id})
	f.out = int(c["out"])
	if f.state == "windup" and f.blow.has("throw"):
		f.windup = 0
		f.wait = 50
		sim._to(f, "hunt")


## Ticks until what is thrown from there is at him.
func flight(sim: ValeSim, from: Vector3, b: Dictionary) -> int:
	return int(sim._flat(from, sim.pos) / float(b["throw"]) * 60.0) if b.has("throw") else 0


## Between nails: she walks to where she can see him, slowly, and stops to pray. If he comes too near she backs off behind
## somebody, and does not turn her face from him.
func keeps(sim: ValeSim, f: ValeSim.Dead, dist: float, dir: Vector2) -> Vector2:
	var span: Array = kinds[f.kind]["keeps"]
	var c := _of(f, "candles")
	var across := Vector2(-dir.y, dir.x) * f.side
	if dist < float(c["pressed"]) or f.out > 0 and dist < float(span[0]):
		var behind := _behind(sim, f)
		return (-dir + across * 0.35).normalized() * f.speed if behind == Vector2.ZERO else (behind - dir * 0.5).normalized() * f.speed
	if dist < float(span[0]):
		return (-dir + across * 0.35).normalized() * f.speed * 0.8
	if dist > float(span[1]):
		return dir * f.speed
	if praying(sim, f):
		return Vector2.ZERO
	var off := 0.0 if f.place == Vector2.INF else angle_difference((-dir).angle(), f.place.x)
	if absf(off) > 0.12:
		return Vector2(dir.y, -dir.x) * clampf(off * 3.0, -1.0, 1.0) * f.speed * 0.5
	return across * f.speed * 0.3


func praying(sim: ValeSim, f: ValeSim.Dead) -> bool:
	var rite: Array = _of(f, "candles")["rite"]
	return f.state == "hunt" and f.out == 0 and (sim.t + f.id * 97) % int(rite[0]) >= int(rite[0]) - int(rite[1])


## Towards the far side of the nearest of the others who can stand between them; nothing if there is none, or it lies past him.
func _behind(sim: ValeSim, f: ValeSim.Dead) -> Vector2:
	var best := Vector2.ZERO
	var least := 12.0
	for o: HordeSim.Foe in sim.around(f.pos, 12.0):
		var d := o as ValeSim.Dead
		if d == f or d.state in ["idle", "home", "broken"] or (kinds.get(d.kind, {}) as Dictionary).has("keeps"):
			continue
		var past := (d.pos - sim.pos).slide(Vector3.UP).normalized() * 2.6
		var to := Vector2(d.pos.x + past.x - f.pos.x, d.pos.z + past.z - f.pos.z)
		var me := Vector2(sim.pos.x - f.pos.x, sim.pos.z - f.pos.z)
		if to.length() < least and to.normalized().dot(me.normalized()) < 0.5:
			least = to.length()
			best = to.normalized()
	return best
