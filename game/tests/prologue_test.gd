class_name PrologueTest
## The prologue in the Hollow Chapel: that it can be played to its end in every way the script knows, that nothing hurts Vester, that
## the hour waits, and that a death loses nothing.

const LONGEST: int = 60 * 60 * 24


static func play(how: Dictionary, until: String = "", log: bool = false) -> Array:
	var s := PrologueSim.new(5)
	var bot := PrologueTour.new()
	for k: String in how:
		bot.set(k, how[k])
	var seen: Array[Dictionary] = []
	var was := ""
	while s.t < LONGEST and not bot.done and (until == "" or s.story.stage != until):
		var b := bot.think(s)
		s.step(b["stick"], b["cmds"])
		if s.phase != "run" and s.t >= LONGEST - 1:
			break
		for e: Dictionary in s.events:
			var one := e.duplicate()
			one["t"] = s.t
			one["stage"] = s.story.stage
			one["clock"] = s.clock
			seen.append(one)
			if log and e["e"] == "said":
				print("        %6.1f  %s: %s" % [s.t / 60.0, e["by"], e["say"]])
		s.events.clear()
		if log and s.story.stage != was:
			was = s.story.stage
			print("  %6.1f s  %-8s clock %5d %-5s him %s hp %.0f %s" % [s.t / 60.0, was, s.clock, s.hour(), s.pos.snapped(Vector3.ONE * 0.1), s.hp, "wolf" if s.beast else "man"])
	return [s, bot, seen]
