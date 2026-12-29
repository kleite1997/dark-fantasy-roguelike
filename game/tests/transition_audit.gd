extends Node
## Every way from one thing he does into another, broken off at several moments, as the game draws it. Finds what a body cannot do:
## a hand, elbow, head, hip, foot or iron that is somewhere else from one tick to the next.
##   godot --headless --path game res://tests/transition_audit.tscn -- [--who=man,wolf] [--from=light,art1] [--to=dash] [--every=6] [--met] [--tell] [--trace] [--alone]
## --arts=hunters_requiem,judgement: out of these (begun by hand) into everything; --wear=wild_hunt: these on the buttons, art1 to art3.
## --alone: also the jumps each move has by itself, which are taken off the others; with --tell how far each part goes in each tick.
## --met: his blows count as having met someone, so the ways of ComboWays that ask for it are open.
## A jump is a tick in which a part goes much further than in the tick before and in the one after, in his own space (feet: in the
## world). A quick blow is quick for several ticks, so it is not one. What the two moves do by themselves is taken off.
## Also says how long each command waits: ticks from the press until he does it (a press too early waits for its window, by design).

const LIMITS: Dictionary = {"head": 0.05, "hips": 0.04, "chest": 0.05, "upper_l": 0.05, "upper_r": 0.05, "fore_l": 0.07, "fore_r": 0.07, "fist_l": 0.08, "fist_r": 0.08, "foot_l": 0.08, "foot_r": 0.08, "tip": 0.22}
const MAN: Array[String] = ["idle", "walk", "run", "stop", "turn", "light", "light2", "light3", "heavy", "third", "art1", "art2", "art3", "dash", "jump", "guard", "parry", "riposte", "shove", "reel", "hurt", "change"]
const WOLF: Array[String] = ["idle", "walk", "run", "stop", "turn", "light", "light2", "light3", "heavy", "third", "art1", "art2", "art3", "dash", "jump", "hurt", "change"]
const TO_MAN: Array[String] = ["idle", "run", "turn", "light", "heavy", "third", "art1", "art2", "art3", "dash", "jump", "guard", "hurt", "change"]
const TO_WOLF: Array[String] = ["idle", "run", "turn", "light", "heavy", "third", "art1", "art2", "art3", "dash", "jump", "hurt", "change"]
const LONG: Dictionary = {"idle": 8, "walk": 30, "run": 30, "stop": 16, "turn": 16, "light": 26, "light2": 40, "light3": 60, "heavy": 52, "third": 50, "art1": 64, "art2": 60, "art3": 96, "dash": 24, "jump": 46, "guard": 24, "parry": 28, "riposte": 40, "shove": 34, "reel": 64, "hurt": 20, "change": 130}
const AFTER: int = 34

var sim: ArtsSim
var view: ArtsView
var cam: Camera3D
var tells: bool = Args.has("tell")
var quiet: bool = false                 # somebody else asks for one passage at a time (AnatomyTest)


## The worst jump of one passage, in limits: 1 is a jump.
func one(beast: bool, a: String, b: String, at: int) -> Dictionary:
	_meet(beast)
	return _pass(beast, a, b, at, {a: _alone(beast, a), b: _alone(beast, b)})


func _ready() -> void:
	cam = Camera3D.new()
	add_child(cam)
	if quiet:
		return
	var who := Args.get_value("who").split(",", false)
	var every := int(Args.get_value("every")) if Args.get_value("every") != "" else 8
	for beast: bool in [false, true]:
		if not who.is_empty() and ("wolf" if beast else "man") not in who:
			continue
		_body(beast, every)
	get_tree().quit()


func _long(what: String) -> int:
	return int(LONG[what]) if LONG.has(what) else sim.kit.book.art(StringName(what)).length


func _wanted(all: Array[String], key: String) -> Array:
	var only := Args.get_value(key).split(",", false)
	return all.filter(func(s: String) -> bool: return only.is_empty() or s in only)


func _meet(beast: bool) -> void:
	sim = ArtsTest._with(&"abyssal_fury" if beast else &"headsmans_reap")
	var worn: Array = [&"abyssal_fury", &"beast_charge", &"earthbreaker"] if beast else [&"headsmans_reap", &"guard_piercer", &"iron_verdict"]
	var other := Args.get_value("wear").split(",", false)
	for i: int in 3:
		sim.kit.wear(StringName(other[i]) if i < other.size() else worn[i], beast, i)
	_worn = true                        # the view on show is of the last one


func _body(beast: bool, every: int) -> void:
	var name_ := "wolf" if beast else "man"
	_meet(beast)
	var froms := _wanted(WOLF if beast else MAN, "from")
	var arts := Array(Args.get_value("arts").split(",", false)).filter(func(id: String) -> bool: return sim.kit.book.art(StringName(id)).fits(beast))
	if Args.has("arts"):
		froms = arts
	var tos := _wanted(TO_WOLF if beast else TO_MAN, "to")
	var own := {}
	for what: String in Array(WOLF if beast else MAN) + arts:
		if what in froms or what in tos:
			own[what] = _alone(beast, what)
			if Args.has("alone"):
				for part: String in LIMITS:
					if own[what][part] > LIMITS[part]:
						print("%-5s %-8s by itself: %s %.2f m, %.1f times the limit, at tick %d" % [name_, what, part, own[what][part], own[what][part] / LIMITS[part], own[what][part + " at"]])
	var rows: Array = []
	var runs := 0
	var waits := {}
	for a: String in froms:
		for b: String in tos:
			if a == b and a in ["idle", "run", "change"]:
				continue
			var worst := {"much": 0.0}
			var bad := 0
			var n := 0
			for at: int in range(2, _long(a) + 1, every):
				var got := _pass(beast, a, b, at, own)
				runs += 1
				n += 1
				if got["much"] > 1.0:
					bad += 1
				if got["much"] > worst["much"]:
					worst = got
				if got["waits"] >= 0 and a == "idle":
					waits[b] = got["waits"]
			if bad > 0:
				rows.append([worst["much"], "%-5s %-8s to %-7s %2d of %2d  worst %.1f times the limit: %s %.2f m, broken off at tick %d, %d ticks after" % [name_, a, b, bad, n, worst["much"], worst["part"], worst["far"], worst["at"], worst["late"]]])
	rows.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	for r: Array in rows:
		print(r[1])
	print("%s: %d passages, %d of %d pairs with a jump. From standing, ticks until he does it: %s" % [name_, runs, rows.size(), froms.size() * tos.size(), waits])


## --- driving him -----------------------------------------------------------------------------------------------

func _fresh(beast: bool) -> void:
	sim.foes.clear()
	sim.zones.clear()
	sim._fill()
	sim.foes.clear()
	sim.turn_t = 0
	sim.set_hour("night" if beast else "day")
	sim.become(beast)
	sim._start("", 0, 0)
	sim.action = ""
	sim.dash_t = 0
	sim.dash_wait = 0
	sim.hurt_t = 0
	sim.vel = Vector3.ZERO
	sim.pos = sim.terrain.grounded(WallTest.YARD)
	sim.prev = sim.pos
	sim.facing = Vector3.FORWARD
	sim.action_face = Vector3.FORWARD
	sim.yaw = 0.0
	if view == null or _worn:
		_worn = false
		if view != null:
			view.free()
		view = ArtsView.new("reeve")
		add_child(view)
		view.setup(sim)
		for rig: HeroRig in [view.man, view.hound]:   # cloth is not looked at here, and is most of the time it takes
			rig.drapes.clear()
	for i: int in 45:
		view._ready_t = 90
		_step(Vector2.ZERO)


func _step(stick: Vector2, asked: Array = []) -> void:
	sim.stamina = 100.0
	sim.hp = 100.0
	sim.blunt.clear()
	var hour := sim.clock
	sim.met = Args.has("met") and sim.action != "" and sim.action_t >= sim.action_hit
	sim.step(stick, asked)
	if sim.turn_t == 0 and not _changing:
		sim.clock = hour
	sim.foes.clear()
	view.tell(sim.events)
	sim.events.clear()
	view.draw(1.0 / 60.0, 1.0, cam)


var _changing: bool = false
var _worn: bool = false            # the drawn bodies have been through a change: take new ones

## Tick `t` of doing `what`. `stands`: he was still before, so a run has to be begun.
func _do(what: String, t: int) -> void:
	var stick := Vector2.ZERO
	var asked: Array = []
	match what:
		"walk":
			stick = Vector2(0, 0.45)
		"run":
			stick = Vector2(0, 1)
		"stop":
			stick = Vector2(0, 1) if t < 0 else Vector2.ZERO
		"turn":
			stick = Vector2(0, 1) if t < 0 else Vector2(0, -1)
		"light2", "light3":
			var press: Array = [0, 14] if what == "light2" else [0, 14, 30]
			asked = [{"do": "light"}] if t in press else []
		"guard":
			asked = [{"do": "guard"}] if t == 0 else []
		"parry", "riposte", "shove", "reel":
			if t == 0:
				sim.guard.face = sim.facing
				sim.action_face = sim.facing
				var spec: Dictionary = sim.guard.spec
				sim._start(what, int((spec["broken"] if what == "reel" else spec[what])["length"]), 0)
		"hurt":
			if t == 0:
				sim.iframes = 0
				sim._hurt(8.0, sim.pos + sim.facing * 1.5, "a test")
		"change":
			if t == 0:
				_changing = true
				_worn = true
				sim.clock = sim._ends()[2 if sim.beast else 1] - 1
		"idle":
			pass
		_:
			if sim.kit.book.arts.has(StringName(what)):
				if t == 0:
					sim._enter(sim.kit.book.art(StringName(what)), 0)
			else:
				asked = [{"do": what}] if t == 0 else []
	_step(stick, asked)


## What he does by himself without being broken off: the biggest jump of each part.
func _alone(beast: bool, what: String) -> Dictionary:
	_begin(beast, what)
	var seen: Array = [_look()]
	for t: int in _long(what) + 20:
		_do(what if t < _long(what) or what in ["run", "walk"] else "idle", t)
		seen.append(_look())
	if Args.has("alone") and tells:
		print("%s, centimetres a tick" % what)
		for part: String in ["hips", "chest", "head", "fore_l", "fore_r", "fist_l", "fist_r", "foot_l", "foot_r", "tip"]:
			print("  %-7s%s" % [part, range(1, seen.size()).map(func(i: int) -> String: return "%4d" % roundi(100.0 * (seen[i][part] as Vector3).distance_to(seen[i - 1][part])) if seen[i]["beast"] == seen[i - 1]["beast"] else "   -").reduce(func(a: String, b: String) -> String: return a + b)])
	var out := {}
	for part: String in LIMITS:
		out[part] = 0.0
		for i: int in range(2, seen.size() - 1):
			var far := _jump(seen, i, part)
			if far > out[part]:
				out[part] = far
				out[part + " at"] = i - 1
	return out


func _begin(beast: bool, what: String) -> void:
	_changing = false
	_fresh(beast)
	if what in ["stop", "turn"]:
		for t: int in 30:
			_do(what, t - 30)


func _pass(beast: bool, a: String, b: String, at: int, own: Dictionary) -> Dictionary:
	_begin(beast, a)
	var seen: Array = []      # two looks before the command as well, so the tick it takes effect on is judged
	for t: int in at:
		_do(a, t)
		if t >= at - 3:
			seen.append(_look())
	if a == "guard" and b != "guard":
		sim.guard.release()
	var early := seen.size() - 1
	var was := _what()
	var out := {"much": 0.0, "part": "", "far": 0.0, "at": at, "late": 0, "waits": -1}
	for t: int in AFTER:
		_do(b, t)
		seen.append(_look())
		if Args.has("trace") and t < 26:
			var q: Dictionary = view.rig._last
			var l: Dictionary = seen[-1]
			print("%2d %s | head %.2v fist_l %.2v fore_r %.2v tip %.2v hr %.2v hl %.2v gl %.2f chest %.0v hip %.2v foot %.2v fl %.2v fore_l %.2v" % [t, view.rig._doing, l["head"], l["fist_l"], l["fore_r"], l["tip"], q["hr"], q["hl"], q.get("gl", 0.0), q["chestr"], q["hip"], l["foot_l"], q["fl"], l["fore_l"]])
		if out["waits"] < 0 and _what() != was:
			out["waits"] = t
	for part: String in LIMITS:
		for i: int in range(2, seen.size() - 1):
			var far := _jump(seen, i, part) - maxf(own[a][part], own[b][part])
			var much: float = far / float(LIMITS[part])
			if much > out["much"]:
				out.merge({"much": much, "part": part, "far": far, "late": i - early}, true)
	if tells and out["much"] > 1.0:
		print("   %s to %s at %d: %s %.2f m, %d ticks after, %s" % [a, b, at, out["part"], out["far"], out["late"], _what()])
	return out


func _what() -> String:
	return "%s %s %s %s" % [sim.action if sim.action != ArtsSim.ART else String(sim.doing.art.id), sim.dash_t > 0, sim.turn_t > 0, sim.on_ground]


## --- looking ---------------------------------------------------------------------------------------------------

func _look() -> Dictionary:
	var rig := view.rig
	var back := rig.global_transform.affine_inverse()
	var out := {"beast": rig == view.hound}
	out["hips"] = back * rig.hips.origin
	for part: String in ["head", "chest", "upper_l", "upper_r", "fore_l", "fore_r", "fist_l", "fist_r"]:
		out[part] = back * (rig._parts[part] as Node3D).global_position
	for part: String in ["foot_l", "foot_r"]:
		out[part] = (rig._parts[part] as Node3D).global_position
	var pole: Node3D = rig._parts["sword"]
	out["tip"] = back * (pole.global_position - pole.global_basis.y.normalized() * 0.9)
	return out


## How much further it went on tick `i` than on both ticks beside it.
func _jump(seen: Array, i: int, part: String) -> float:
	if seen[i]["beast"] != seen[i - 1]["beast"] or seen[i + 1]["beast"] != seen[i]["beast"] or seen[i - 2]["beast"] != seen[i]["beast"]:   # one body puts on the other: the change has its own test
		return 0.0
	var here := (seen[i][part] as Vector3).distance_to(seen[i - 1][part])
	return here - maxf((seen[i - 1][part] as Vector3).distance_to(seen[i - 2][part]), (seen[i + 1][part] as Vector3).distance_to(seen[i][part]))
