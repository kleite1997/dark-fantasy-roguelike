class_name HordeBot
extends RefCounted
## Plays the Horde Lab through the same commands a player sends: for balance runs, replays and videos.
## Not clever: circles away from the crowd, picks up souls, visits bells and the gate, dodges marked blows.

var looks: bool = true         # also turns the camera, as a player would
var boss_after: float = 215.0  # seconds before it walks to the gate
var _yaw: float = 0.0
var _spin: float = 1.0


func think(sim: HordeSim) -> Dictionary:
	var cmds: Array = []
	if sim.phase == "choice":
		if sim.t % 7 == 0 or true:
			cmds.append({"do": "pick", "n": _best(sim)})
		return {"stick": Vector2.ZERO, "cmds": cmds}
	var want := Vector3.ZERO
	var goal := _goal(sim)
	if goal != Vector3.INF:
		want += (goal - sim.pos).normalized() * 1.1
	var crowd := 0
	for f: HordeSim.Foe in sim.around(sim.pos, 7.0):
		var d := sim.pos - f.pos
		d.y = 0.0
		var l := maxf(d.length() - f.radius, 0.3)
		want += d.normalized() * minf(2.6 / (l * l), 2.2)
		crowd += 1
	if sim.t % 420 == 0:
		_spin = -_spin
	want += want.cross(Vector3.UP).normalized() * 0.5 * _spin
	for z: Dictionary in sim.zones:
		var d: Vector3 = sim.pos - z["pos"]
		d.y = 0.0
		if d.length() < z["r"] + 0.6:
			want += d.normalized() * 5.0
			if z["len"] - z["t"] == 12:
				cmds.append({"do": "jump"})
	if crowd > 9 and sim.dash_wait == 0:
		cmds.append({"do": "dash"})
	if sim.ultimate_ready() and (crowd >= 8 or (sim.boss != null and not sim.boss.dead and sim.pos.distance_to(sim.boss.pos) < 7.0)):
		cmds.append({"do": "ultimate"})
	var here := sim.in_reach()
	if here.get("kind", "") == "gate" and sim.seconds() > boss_after or here.get("kind", "") == "reliquary" and sim.hp > sim.max_hp * 0.6:
		cmds.append({"do": "use"})
	if sim.t % 190 == 0 and sim.on_ground:
		cmds.append({"do": "jump"})
	want.y = 0.0
	want = want.normalized()
	if looks and want != Vector3.ZERO:
		var to := rad_to_deg(atan2(-want.x, -want.z))
		_yaw = wrapf(_yaw + clampf(wrapf(to - _yaw, -180.0, 180.0) * 0.02, -1.1, 1.1), -180.0, 180.0)
		cmds.append({"look": [snappedf(_yaw, 0.01), -24.0]})
	var a := deg_to_rad(_yaw)
	var stick := Vector2(want.dot(Vector3(cos(a), 0, -sin(a))), want.dot(Vector3(-sin(a), 0, -cos(a))))
	return {"stick": Vector2(snappedf(stick.x, 0.001), snappedf(stick.y, 0.001)), "cmds": cmds}


func _goal(sim: HordeSim) -> Vector3:
	if sim.boss != null and not sim.boss.dead:
		var d := sim.pos.distance_to(sim.boss.pos)
		return sim.boss.pos if d > 5.0 else Vector3.INF
	if sim.seconds() > boss_after and not sim.boss_called:
		return sim.terrain.gate
	var best := Vector3.INF
	var least := 30.0
	for b: Dictionary in sim.terrain.bells:
		var d: float = sim.pos.distance_to(b["pos"])
		if not b["done"] and d < least:
			least = d
			best = b["pos"] if d > 1.5 else Vector3.INF
	if sim.hp > sim.max_hp * 0.7:
		for r: Dictionary in sim.terrain.reliquaries:
			var d: float = sim.pos.distance_to(r["pos"])
			if not r["done"] and d < least:
				least = d
				best = r["pos"]
	if least < 14.0:
		return best
	for g: Dictionary in sim.gems:
		var d: float = sim.pos.distance_to(g["pos"])
		if d < minf(least, 12.0):
			least = d
			best = g["pos"]
	return best if best != Vector3.INF else Vector3.ZERO


func _best(sim: HordeSim) -> int:
	var top := -1.0
	var n := 0
	for i: int in sim.offer.size():
		var c := sim.offer[i]
		var worth := float(c["rarity"]) * 2.0 + (3.5 if c.get("new", false) else 0.0) + (1.0 if c["kind"] == "weapon" else 0.0)
		if c["id"] in ["wrath", "flesh", "haste"]:
			worth += 1.2
		if worth > top:
			top = worth
			n = i
	return n
