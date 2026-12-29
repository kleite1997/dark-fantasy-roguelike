extends Node
## What each move is worth: on two foes who only stand there, how much it does to the first and to the one beside him, how long he is
## busy with it, and what that makes a second, next to his ordinary chains. godot --headless --path game res://tests/worth.tscn -- [--gap=1.5]


func _ready() -> void:
	print("%-26s %6s %6s %6s %6s %6s %7s %7s" % ["", "ticks", "first", "beside", "poise", "breath", "a sec.", "both"])
	for beast: bool in [false, true]:
		print("the wolf" if beast else "the man")
		for what: String in ["light", "heavy"]:
			_line(beast, what + " x3", what, &"", 0)
		for one: Art in ArtBook.open().learnt():
			if one.fits(beast) and not one.passive and not one.called:
				for g: int in range(1, one.most() + 1):
					_line(beast, "%s %d" % [one.id, g], "ultimate" if one.ultimate else "art1", one.id, g)
	get_tree().quit()


func _line(beast: bool, says: String, does: String, id: StringName, grade: int) -> void:
	var sim := WallTest._yard(beast, [], [], ArtsSim.new(5)) as ArtsSim
	if id != &"":
		sim.kit.known[id] = grade
		sim.kit.wear(id, beast, 0)
	var gap := float(Args.get_value("gap", "1.5"))   # from him to the near side of the first
	sim.gauge = 100.0 if does == "ultimate" else 0.0
	var them: Array[ValeSim.Dead] = [ArtsTest._dummy(sim, gap + 1.0, 0.0, "warden"), ArtsTest._dummy(sim, gap + 0.85, 1.9, "bearer")]
	var stay: Array[Vector3] = [them[0].pos, them[1].pos]
	var poise := 0.0
	var breath := 0.0
	var busy := 0
	for t: int in 600:
		for i: int in 2:
			them[i].wait = 100000
			them[i].pos = stay[i]
			them[i].state = "hunt"
			them[i].poise = 200.0
		var cmds: Array = []
		if does in ["light", "heavy"]:
			if t % 4 == 0 and sim.combo < 3 and t < 200:
				cmds.append({"do": does})
		elif t == 0:
			cmds.append({"do": does})
		var had := sim.stamina
		sim.step(Vector2.ZERO, cmds)
		breath += maxf(0.0, had - sim.stamina)
		poise += maxf(0.0, 200.0 - them[0].poise)
		sim.events.clear()
		busy = t + 1
		if t > 3 and sim.action == "":
			break
	var a := 5000.0 - them[0].hp
	var b := 5000.0 - them[1].hp
	print("%-26s %6d %6.0f %6.0f %6.0f %6.0f %7.0f %7.0f" % [says, busy, a, b, poise, breath, a * 60.0 / busy, (a + b) * 60.0 / busy])
