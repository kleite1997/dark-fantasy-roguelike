extends Node
## Whether two blows in a row are one movement. Plays every way out of an ordinary blow, a parry, a riposte and a late dodge into each art
## (the button pressed as early as it is taken), and looks at what lies between the one landing and the next.
##   godot --headless --path game res://tests/flow_audit.tscn -- [--who=man,wolf] [--from=light,heavy] [--to=art1] [--ticks]
## gap    ticks from the first blow to the next one
## rest   how near he comes to standing on guard in between: the mean distance of hands, iron, chest, head and hips from there, in metres. Small is bad.
## still  ticks in which neither the iron (1.2 m/s) nor the hips (0.25 m/s) move: he stops between two blows
## turns  degrees the iron's way bends in its sharpest tick at 9 m/s or more: it is thrown back instead of coming round
## jerk   the hardest change of the iron's speed from one tick to the next, in m/s
## detour how much further the iron goes than from the one blow to the next

const PARTS: Array[String] = ["hips", "head", "chest", "fist_l", "fist_r", "tip"]
const MAN: Array[String] = ["light", "light2", "light3", "heavy", "parry", "riposte", "slip"]
const WOLF: Array[String] = ["light", "light2", "light3", "dodge", "slip"]
const TO: Array[String] = ["art1", "art2", "art3"]

var sim: ArtsSim
var view: ArtsView
var cam: Camera3D


func _ready() -> void:
	cam = Camera3D.new()
	add_child(cam)
	print("body  from     to                    pressed  gap  rest  still  turns  jerk  detour")
	for beast: bool in [false, true]:
		var who := Args.get_value("who")
		if who != "" and ("wolf" if beast else "man") not in who.split(","):
			continue
		var from := Args.get_value("from").split(",", false)
		var to := Args.get_value("to").split(",", false)
		for a: String in WOLF if beast else MAN:
			if not from.is_empty() and a not in from:
				continue
			if a in ["light", "light2"]:
				_say(beast, a, "light")
			for b: String in TO:
				if to.is_empty() or b in to:
					_say(beast, a, b)
	get_tree().quit()


func _fresh(beast: bool) -> ValeSim.Dead:
	sim = ArtsTest._with(&"abyssal_fury" if beast else &"headsmans_reap")
	var worn: Array = [&"abyssal_fury", &"beast_charge", &"earthbreaker"] if beast else [&"headsmans_reap", &"guard_piercer", &"iron_verdict"]
	for i: int in 3:
		sim.kit.wear(worn[i], beast, i)
	if view != null:
		view.free()
	view = ArtsView.new("reeve")
	add_child(view)
	view.setup(sim)
	for rig: HeroRig in [view.man, view.hound]:
		rig.drapes.clear()
	for i: int in 45:
		view._ready_t = 90
		_step([], null)
	return ArtsTest._dummy(sim, 1.6)


func _step(asked: Array, f: ValeSim.Dead) -> Array:
	sim.stamina = 100.0
	sim.hp = 100.0
	if f != null:
		f.hp = 9999.0
		f.poise = 9999.0
	sim.step(Vector2.ZERO, asked)
	var out := sim.events.duplicate()
	view.tell(sim.events)
	sim.events.clear()
	view.draw(1.0 / 60.0, 1.0, cam)
	return out


func _look() -> Dictionary:
	var rig := view.rig
	var back := Transform3D(Basis(Vector3.UP, atan2(sim.action_face.x, sim.action_face.z)), sim.pos).affine_inverse()
	var pole: Node3D = rig._parts["sword"]
	return {"hips": back * (rig.global_transform * rig.hips.origin if not rig.hips.origin.distance_to(rig.global_position) < 3.0 else rig.hips.origin), "head": back * (rig._parts["head"] as Node3D).global_position, "chest": back * (rig._parts["chest"] as Node3D).global_position,
		"fist_l": back * (rig._parts["fist_l"] as Node3D).global_position, "fist_r": back * (rig._parts["fist_r"] as Node3D).global_position, "tip": back * (pole.global_position - pole.global_basis.y.normalized() * 0.9), "at": (rig._parts["chest"] as Node3D).global_position}


func _say(beast: bool, a: String, b: String) -> void:
	for wait: int in range(2, 60):      # the earliest press that is taken as a way
		var got := _play(beast, a, b, wait)
		if not got.is_empty():
			print("%-5s %-8s %-20s  %4d   %4d  %.2f   %3d   %4.0f  %5.1f  %5.2f%s" % ["wolf" if beast else "man", a, got["to"], wait, got["gap"], got["rest"], got["still"], got["turns"], got["jerk"], got["detour"], "   turns %d ticks after" % got["at"]])
			return


func _play(beast: bool, a: String, b: String, wait: int) -> Dictionary:
	var f := _fresh(beast)
	var rest := _look()
	var seen: Array = []
	var hits: Array[int] = []
	var first := -1
	var began := -1
	var to := ""
	for t: int in wait + 110:
		var asked: Array = []
		if a in ["light", "light2", "light3"]:
			var n: int = {"light": 1, "light2": 2, "light3": 3}[a]
			if t in [0, 16, 32].slice(0, n):
				asked = [{"do": "light"}]
		elif a == "heavy" and t == 0:
			asked = [{"do": "heavy"}]
		elif a in ["parry", "riposte"] and t == 0:
			sim.guard.face = sim.facing
			sim.guard.foe = f
			sim.guard.opening = 60
			sim.action_face = sim.facing
			sim._start(a, int(sim.guard.spec[a]["length"]), 0)
		elif a in ["slip", "dodge"] and t == 0:
			asked = [{"do": "dash"}]
		var base: int = {"light2": 16, "light3": 32}.get(a, 0)
		if a in ["slip"] and sim.dash_t > 0:
			sim.slipped_ago = 0
			sim.perfects += 1
		if t == base + wait:
			if a.begins_with("light") and (sim.action != "attack" or sim.combo != {"light": 1, "light2": 2, "light3": 3}[a]):
				return {}                      # that blow has not begun yet, or is over
			asked = [{"do": b}]
		for e: Dictionary in _step(asked, f):
			if e["e"] == "art" and to == "":
				to = e["id"]
				began = t
			if e["e"] == "hit":
				hits.append(t)
		if b == "light" and t > base + wait and sim.action == "attack" and sim.combo == (2 if a == "light" else 3) and began < 0:
			began = t
			to = "light %d" % sim.combo
		seen.append(_look())
		if began >= 0 and t > began + 70:
			break
	if began < 0 or began > base_of(a) + wait + 1:      # it was only kept until something else let it go
		return {}
	var land := began + 14
	for h: int in hits:
		if h < began:
			first = h
		if h > began:
			land = h
			break
	if first < 0:
		first = maxi(2, began - 6)
	var out := {"to": to, "gap": land - first, "rest": 9.0, "still": 0, "turns": 0.0, "jerk": 0.0, "detour": 0.0, "at": 0}
	var gone := 0.0
	for t: int in range(first + 2, land - 1):
		var here: Dictionary = seen[t]
		var was: Dictionary = seen[t - 1]
		var before: Dictionary = seen[t - 2]
		var off := 0.0
		for part: String in PARTS:
			off += (here[part] as Vector3).distance_to(rest[part]) / PARTS.size()
		out["rest"] = minf(out["rest"], off)
		var v: Vector3 = (here["tip"] - was["tip"]) * 60.0
		var u: Vector3 = (was["tip"] - before["tip"]) * 60.0
		gone += v.length() / 60.0
		if v.length() < 1.2 and (here["at"] - was["at"]).length() * 60.0 < 0.25:
			out["still"] += 1
		if rad_to_deg(v.angle_to(u)) > out["turns"] and minf(v.length(), u.length()) > 9.0:
			out["turns"] = rad_to_deg(v.angle_to(u))
			out["at"] = t - first
		out["jerk"] = maxf(out["jerk"], (v - u).length())
		if Args.has("ticks"):
			print("    %3d  %s %d  off %.2f  tip %.1f m/s %.1v  chest %.2f m/s" % [t - first, view._move_now(), sim.action_t, off, v.length(), here["tip"], (here["at"] - was["at"]).length() * 60.0])
	out["detour"] = gone / maxf(0.3, (seen[land - 1]["tip"] as Vector3).distance_to(seen[first + 1]["tip"]))
	return out


func base_of(a: String) -> int:
	return {"light2": 16, "light3": 32}.get(a, 0)
