extends Node
## Every normal blow at a lid held up against him, from near to far and a little to either side: on how many ticks the pole is drawn
## through the wood, and how far its points are behind it.
## godot --headless --path game res://tests/board_audit.tscn -- [--only=man|wolf]

const FROM: Array[float] = [1.4, 1.7, 2.0, 2.3, 2.6, 2.9]
const ASIDE: Array[float] = [-0.4, 0.0, 0.4]


func _ready() -> void:
	var cam := Camera3D.new()
	add_child(cam)
	print("%-6s%-10s%8s%8s%10s%10s%12s" % ["who", "blow", "blows", "barred", "through", "ticks", "deepest m"])
	for beast: bool in [false, true]:
		if OS.get_cmdline_user_args().has("--only=man" if beast else "--only=wolf"):
			continue
		var got := {}
		for far: float in FROM:
			for aside: float in ASIDE:
				_fight(beast, far, aside, cam, got)
		for blow: String in got:
			var g: Dictionary = got[blow]
			print("%-6s%-10s%8d%8d%10d%10d%12.2f" % ["wolf" if beast else "man", blow, g["n"], g["barred"], g["through"], g["ticks"], g["deep"]])
	get_tree().quit()


func _fight(beast: bool, far: float, aside: float, cam: Camera3D, got: Dictionary) -> void:
	var sim := ArtsSim.new(5)
	sim.foes.clear()
	sim.set_hour("night" if beast else "day")
	sim.become(beast)
	sim._fill()
	sim.pos = sim.terrain.grounded(Vector3(62, 0, -42))
	sim.prev = sim.pos
	sim.facing = Vector3.FORWARD
	var f := sim.spawn("lid", sim.terrain.grounded(sim.pos + Vector3(aside, 0, -far))) as ValeSim.Dead
	f.rise = 0
	f.state = "hunt"
	f.max_hp = 40000.0
	f.hp = 40000.0
	var home := f.pos
	var view := ArtsView.new("reeve")
	add_child(view)
	view.setup(sim)
	var last := ""
	var was := false
	for i: int in 130:
		f.pos = home
		f.face = Vector2(sim.pos.x - home.x, sim.pos.z - home.z).normalized()
		f.wait = 100000
		f.poise = f.max_poise
		sim.stamina = 100.0
		sim.step(Vector2.ZERO, [{"do": "light" if i < 80 else "heavy"}] if i in [8, 28, 48, 85] else [])
		view.tell(sim.events.duplicate())
		sim.events.clear()
		view.draw(1.0 / 60.0, 1.0, cam)
		if sim.action not in ["attack", "heavy_attack", "hew"]:
			last = ""
			continue
		var blow := "%s %d" % [sim.action.left(6), sim.combo]
		if not got.has(blow):
			got[blow] = {"n": 0, "barred": 0, "through": 0, "ticks": 0, "deep": 0.0}
		var g: Dictionary = got[blow]
		if blow != last:
			g["n"] += 1
			was = false
			last = blow
		if sim.action_t == sim.action_hit + 1 and view._is_barred():
			g["barred"] += 1
		if view._through_any(view._iron()):
			var w := view._wood(f.id)
			var inv := (w[0] as Transform3D).affine_inverse()
			print("  %s %.1f %.1f t%d/%d hand %.2v tip %.2v barred %.2f" % [blow, far, aside, sim.action_t, sim.action_hit, inv * (view._iron()[0] as Vector3), inv * (view._iron()[1] as Vector3), view._barred_at])
			g["ticks"] += 1
			if not was:
				g["through"] += 1
			was = true
			var wood := view._wood(f.id)
			g["deep"] = maxf(g["deep"], -((wood[0] as Transform3D).affine_inverse() * (view._iron()[1] as Vector3)).z)
	view.free()
