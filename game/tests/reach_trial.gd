extends Node
## Guard Piercer against someone at every distance, through the game's own rules, with its step as it is and fitted to the
## distance (ArtStep.fits). Not a test: it prints what a decision about balance needs. Keanu
## chose the step fitted by up to 15 % with the reach the iron has (2026-12-28): "in the game" is what the data says now.
##   godot --headless --path game res://tests/reach_trial.tscn [-- "--try=in the game"]

const TRIES: Dictionary = {"in the game": Vector2.ZERO, "as it was": Vector2.ONE, "shorter only": Vector2(0.45, 1.0), "to 115 %": Vector2(0.45, 1.15), "to 135 %": Vector2(0.45, 1.35), "115, true iron": Vector2(0.45, 1.15), "as is, true iron": Vector2.ONE}
const TRUE: float = 2.65   # the reach the rules would count if they counted no more than the iron has
const INTO: float = 0.25   # metres the points are to be in him

var cam: Camera3D
var tip: float = 0.0        # metres before his middle that the drawn points are as it lands


func _ready() -> void:
	cam = Camera3D.new()
	add_child(cam)
	tip = _throw(1.0, 0.0, 0.0, Vector2.ONE, 1.5)["points"] + 1.0
	print("drawn points as it lands: %.2f m before his middle; the rules count %.2f" % [tip, ArtBook.open().art(&"guard_piercer").blows[0].reach])
	for what: String in ["stands", "walks away at 2.5 m/s", "comes at 3.6 m/s", "0.6 m to the side"]:
		print("\nHe %s" % what)
		for name_: String in TRIES:
			if Args.get_value("try") != "" and Args.get_value("try") != name_:
				continue
			var line := "  %-16s" % name_
			var far := 0.0
			var short := 0.0
			for i: int in 23:
				var d := 1.4 + 0.2 * i
				var got := _throw(d, {"walks away at 2.5 m/s": 2.5, "comes at 3.6 m/s": -3.6}.get(what, 0.0), 0.6 if what.begins_with("0.6") else 0.0, TRIES[name_], tip - INTO, name_.contains("true"))
				if got["hit"]:
					far = d
					short = minf(short, got["points"])
				if i % 3 == 0:
					line += " | %.1f: %s %4.2f %+5.2f" % [d, "hit " if got["hit"] else "miss", got["walked"], got["points"]]
			print(line, " | furthest hit %.1f, points at worst %.2f m short of him in a hit" % [far, -short])
	print("\nEach: metres to his near side at the start: walked, and how far the points are past his near side on the tick it counts.")
	get_tree().quit()


func _throw(away: float, goes: float, aside: float, fits: Vector2, aims: float, honest: bool = false) -> Dictionary:
	var sim := ArtsTest._with(&"guard_piercer")
	var step: ArtStep = sim.kit.book.art(&"guard_piercer").steps[0]
	var blow: ArtBlow = sim.kit.book.art(&"guard_piercer").blows[0]
	var was: Array = [blow.reach, step.fits, step.aims]
	if fits != Vector2.ZERO:
		step.fits = fits
		step.aims = aims
		blow.reach = TRUE if honest else 3.0
	var view := ArtsView.new("reeve")
	add_child(view)
	view.setup(sim)
	for rig: HeroRig in [view.man, view.hound]:
		rig.drapes.clear()
	for t: int in 20:
		view._ready_t = 90
		sim.foes.clear()
		ArtsTest._go(sim, 1)
		view.draw(1.0 / 60.0, 1.0, cam)
	var f := ArtsTest._dummy(sim, away + 0.45, aside)
	var stood := f.pos
	var from := sim.pos
	var out := {"hit": false, "walked": 0.0, "points": -9.0}
	for t: int in 30:
		f.pos = stood + sim.facing * goes * t / 60.0
		f.prev = f.pos
		var said := ArtsTest._go(sim, 1, {0: "art1"} if t == 0 else {})
		view.tell(said)
		view.draw(1.0 / 60.0, 1.0, cam)
		if not ArtsTest._named(said, "hit").is_empty() and not out["hit"]:
			out["hit"] = true
			out["points"] = _past(view, sim, f)
		elif not out["hit"] and sim.doing.busy():
			out["points"] = maxf(out["points"], _past(view, sim, f))
	out["walked"] = from.distance_to(sim.pos)
	blow.reach = was[0]
	step.fits = was[1]
	step.aims = was[2]
	view.free()
	return out


func _past(view: ArtsView, sim: ArtsSim, f: ValeSim.Dead) -> float:
	var iron: Array = view._iron()
	var to := sim.action_face
	return maxf((iron[0] - sim.pos).dot(to), (iron[1] - sim.pos).dot(to)) - ((f.pos - sim.pos).dot(to) - f.radius)
