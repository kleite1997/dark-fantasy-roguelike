extends Node
## Reads off the drawn bodies how far the iron goes in each swinging blow, and writes data/vale/iron.json (IronMap). Ordinary blows
## count on one tick for the whole swing, so all of the swing is seen from where he stands on that tick; an art counts tick by tick.
##   godot --headless --path game res://tests/iron_measure.tscn [-- --dry]

const HIGH: float = 1.9      # metres over the ground: what goes over this goes over their heads
const SWINGS: Dictionary = {"cut_down": Vector2i(6, 15), "cut_back": Vector2i(6, 15), "cut_fall": Vector2i(6, 13), "verdict": Vector2i(28, 47), "reave_a": Vector2i(6, 15), "reave_b": Vector2i(6, 15), "reave_c": Vector2i(6, 14)}

var cam: Camera3D


func _ready() -> void:
	cam = Camera3D.new()
	add_child(cam)
	var out := {}
	for beast: bool in [false, true]:
		for asks: Dictionary in [{0: "light", 15: "light", 31: "light"}, {0: "heavy"}]:
			if not (beast and asks.size() == 1):   # standing by itself, its heavy one is a leap or the crack along the ground
				out.merge(_swing(beast, asks))
		for i: int in ([0] if beast else [0, 2]):
			var again := {}
			for t: int in range(0, 120, 6):
				again[t] = "art%d" % (i + 1)
			out.merge(_swing(beast, again, i))
	print(JSON.stringify(out))
	if not Args.has("dry"):
		FileAccess.open(IronMap.PATH, FileAccess.WRITE).store_string(JSON.stringify(out, "\t") + "\n")
	get_tree().quit()


func _swing(beast: bool, asks: Dictionary, slot: int = 0) -> Dictionary:
	var sim := ArtsTest._with(&"abyssal_fury" if beast else &"headsmans_reap")
	if slot == 2:
		sim.kit.wear(&"iron_verdict", false, 2)
	var view := ArtsView.new("reeve")
	add_child(view)
	view.setup(sim)
	for rig: HeroRig in [view.man, view.hound]:
		rig.drapes.clear()
	for t: int in 16:
		view._ready_t = 90
		sim.foes.clear()
		ArtsTest._go(sim, 1)
		view.draw(1.0 / 60.0, 1.0, cam)
	var seen: Dictionary = {}     # move -> [[tick, [points]]]
	var stood: Dictionary = {}    # move -> where he was, and which way, on the tick it counts
	for t: int in 130:
		sim.stamina = 100.0
		view.tell(ArtsTest._go(sim, 1, {0: asks[t]} if asks.has(t) else {}))
		view.draw(1.0 / 60.0, 1.0, cam)
		var move := view._move_now()
		if sim.doing.busy():
			var one := sim.doing.art
			if one.blows.is_empty() or one.id in [&"guard_piercer"]:
				continue
			var b: ArtBlow = one.blows[0]
			if sim.doing.tick >= b.first - 2 and sim.doing.tick <= b.last + 2:
				move = String(one.pose)
				if not seen.has(move):
					seen[move] = []
					stood[move] = [Vector3.ZERO, sim.action_face]
				seen[move].append(view._iron().map(func(p: Vector3) -> Vector3: return p - sim.pos))
			continue
		if not SWINGS.has(move) or sim.action == "":
			continue
		if sim.action_t == sim.action_hit:
			stood[move] = [sim.pos, sim.action_face]
		if sim.action_t >= SWINGS[move].x and sim.action_t <= SWINGS[move].y:
			if not seen.has(move):
				seen[move] = []
			var iron: Array = view._iron()
			seen[move].append([iron[0], iron[1]])
	view.free()
	var out := {}
	for move: String in seen:
		if SWINGS.has(move):      # and where it is on each tick, as he sees it: x to his left, z ahead
			var to := Transform3D(Basis(Vector3.UP, atan2(stood[move][1].x, stood[move][1].z)), stood[move][0]).affine_inverse()
			out[move + "_path"] = [SWINGS[move].x] + seen[move].map(func(iron: Array) -> Array:
				var a: Vector3 = to * (iron[0] as Vector3)
				var b: Vector3 = to * (iron[1] as Vector3)
				return [a.x, a.y, a.z, b.x, b.y, b.z].map(func(v: float) -> float: return snappedf(v, 0.01)))
	for move: String in seen:
		var far: Array = []
		far.resize(int(360.0 / IronMap.STEP))
		far.fill(0.0)
		var each: Array = range(far.size()).map(func(_i: int) -> Dictionary: return {})   # direction -> tick -> how far
		var from: Vector3 = stood[move][0]
		var face: Vector3 = stood[move][1]
		for i: int in range(1, seen[move].size()):
			for j: int in 9:                      # between two ticks it goes on
				var a: Vector3 = (seen[move][i - 1][0] as Vector3).lerp(seen[move][i][0], j / 8.0)
				var b: Vector3 = (seen[move][i - 1][1] as Vector3).lerp(seen[move][i][1], j / 8.0)
				for n: int in 13:
					var p := a.lerp(b, n / 12.0) - from
					if p.y > HIGH:
						continue
					p.y = 0.0
					var off := rad_to_deg(face.signed_angle_to(p.normalized(), Vector3.UP))
					var k := roundi(fposmod(off + 180.0, 360.0) / IronMap.STEP) % far.size()
					each[k][i] = maxf(each[k].get(i, 0.0), p.length())
					far[k] = snappedf(maxf(far[k], p.length()), 0.01)
		out[move] = far
		if move == "verdict":   # nineteen ticks from one end to the other: whoever is struck is struck when it comes past
			out["verdict_when"] = range(far.size()).map(func(k: int) -> int: return SWINGS[move].x + int(each[k].keys().filter(func(i: int) -> bool: return each[k][i] > far[k] - 0.6).min()))
	return out
