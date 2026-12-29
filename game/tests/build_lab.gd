extends Node
## Many short fights on empty ground: every build with the same embers, every habit, three made-up players, four sets of enemies.
##   godot --headless --path game res://tests/build_lab.tscn -- [--runs=20] [--embers=0,150,400,900] [--builds=..] [--habits=..] [--skills=..] [--foes=..] [--csv=file]
## Won, how long it took, what it cost him (100 is one whole bar; flasks give more). Compares; proves nothing about people.

const BUILDS: Dictionary = {   # what is learnt, in this order, while the embers last
	"nothing": [],
	"hunter, weight": [&"guard_piercer", &"iron_verdict", &"hunters_requiem", &"headsmans_reap", &"dance_of_blades"],
	"hunter, flow": [&"headsmans_reap", &"predators_step", &"judgement", &"dance_of_blades", &"silent_execution", &"guard_piercer"],
	"wolf, weight": [&"abyssal_fury", &"earthbreaker", &"soul_devourer", &"beast_charge", &"predators_rend"],
	"wolf, flow": [&"abyssal_fury", &"predators_rend", &"carnivores_instinct", &"beast_charge", &"wild_hunt", &"bonebreaker"],
	"curse": [&"headsmans_reap", &"abyssal_fury", &"offensive_metamorphosis", &"flesh_memory", &"human_vestige", &"convergence", &"last_sin", &"echo_of_the_beast", &"last_fragment"],
	"a bit of each": [&"headsmans_reap", &"abyssal_fury", &"guard_piercer", &"predators_step", &"predators_rend", &"beast_charge"],
}
const FOES: Dictionary = {
	"pack": [["husk", 6, 0], ["husk", 7, 3], ["husk", 7, -3], ["cur", 10, 0]],
	"mixed": [["lid", 6, 0], ["husk", 7, 3], ["mourner", 11, -2], ["cur", 9, -4]],
	"crowd": [["husk", 6, 0], ["husk", 7, 3], ["husk", 7, -3], ["bearer", 9, 1], ["cur", 10, 4], ["cur", 10, -4], ["mourner", 12, 0]],
	"warden": [["warden", 7, 0]],
}
const LONGEST: int = 60 * 120


func _ready() -> void:
	var csv: Array[String] = ["foes,embers,build,body,habit,skill,runs,won,seconds,lost,ultimates"]
	for foes: String in _of("foes", FOES.keys()):
		for budget: String in _of("embers", ["400"]):
			for build: String in _of("builds", BUILDS.keys()):
				for skill: String in _of("skills", PlayerBot.SKILLS.keys()):
					for habit: String in _of("habits", ["arts"]):
						csv.append(_row(foes, int(budget), build, habit, skill))
						print(csv[-1])
	if Args.has("csv"):
		var f := FileAccess.open(Args.get_value("csv"), FileAccess.WRITE)
		f.store_string("\n".join(csv) + "\n")
	get_tree().quit()


func _of(what: String, all: Array) -> Array:
	return Array(Args.get_value(what).split(",")) .map(func(s: String) -> String: return s.replace("+", ",")) if Args.has(what) else all


func _row(foes: String, budget: int, build: String, habit: String, skill: String) -> String:
	var runs := int(Args.get_value("runs", "20"))
	var won := 0
	var secs := 0.0
	var lost := 0.0
	var ults := 0
	var night := build.begins_with("wolf") or Args.has("night")
	for i: int in runs:
		var sim := WallTest._yard(night, [], [], ArtsSim.new(100 + i)) as ArtsSim
		_learns(sim.kit, BUILDS[build], budget)
		sim.gauge = 50.0   # half way: he comes from another fight
		for one: Array in FOES[foes]:
			var f := ReeveTest._foe(sim, one[1], one[2], one[0])
			f.wait = 0
			f.state = "hunt"
		var bot := PlayerBot.new(skill, habit, 7000 + i)
		var t := 0
		while t < LONGEST and sim.phase == "run" and not sim.foes.is_empty() and sim.deaths == 0:
			var b := bot.think(sim)
			sim.step(b["stick"], b["cmds"])
			for e: Dictionary in sim.events:
				if e["e"] == "art" and sim.doing.art != null and sim.doing.art.ultimate:
					ults += 1
			sim.events.clear()
			t += 1
		won += int(sim.foes.is_empty() and sim.deaths == 0)
		secs += t / 60.0
		for what: String in sim.damage_taken:
			lost += float(sim.damage_taken[what])
	return "%s,%d,%s,%s,%s,%s,%d,%d,%.0f,%.0f,%.1f" % [foes, budget, build.replace(",", ":"), "wolf" if night else "man", habit, skill, runs, won, secs / runs, lost / runs, ults / float(runs)]


## First each art once, in order, then their better grades.
func _learns(kit: ArtKit, wants: Array, embers: int) -> void:
	for round: int in 3:
		for id: StringName in wants:
			if kit.grade(id) == round:
				embers -= kit.learn(id, embers)
