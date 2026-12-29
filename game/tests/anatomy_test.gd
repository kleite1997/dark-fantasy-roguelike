class_name AnatomyTest
extends RefCounted
## What must stay true of limbs, claws and pole against the body they belong to (Anatomy, Clearance). The whole table is in
## tests/anatomy_audit.tscn.


## Move -> [metres a limb or the pole may be inside him at worst, ticks times limbs of that, how far in front of him the pole
## reaches while it cuts, 0 for no blow]. In open ground, as measured on 2026-12-28 with a little room.
const HELD: Dictionary = {
	"man": {"walk": [0.0, 0, 0.0], "ready": [0.0, 0, 0.0], "run": [0.0, 0, 0.0], "headsmans_reap": [0.10, 10, 2.38], "riposte": [0.10, 8, 2.30], "drive": [0.13, 22, 1.73], "guard_piercer": [0.11, 36, 2.57], "cut_down": [0.14, 15, 2.29], "hunters_requiem": [0.15, 34, 0.0], "last_sin": [0.12, 60, 0.0]},
	"wolf": {"idle": [0.0, 0, 0.0], "reave_a": [0.10, 20, 0.0], "hew": [0.09, 12, 0.0], "earthbreaker": [0.09, 30, 0.0], "soul_devourer": [0.11, 34, 0.0], "last_sin": [0.12, 55, 0.0]}}
## Moves the solver does not touch, and why.
const LEFT_ALONE: Dictionary = {"man": [], "wolf": []}
## [the wolf?, what he was doing, what comes, on which tick of it, how many limits of tests/transition_audit.gd he may jump].
const PASSES: Array = [[false, "idle", "hurt", 2, 1.0], [false, "art2", "hurt", 34, 1.0], [false, "run", "hurt", 10, 1.0], [true, "idle", "hurt", 2, 1.0], [true, "run", "hurt", 10, 1.0], [true, "turn", "dash", 2, 2.5], [true, "run", "jump", 10, 1.0]]


static func run(host: Node, check: Callable) -> void:
	_volumes(check)
	_solver(check)
	_corners(check)
	_cuts(host, check)
	_passes(host, check)
	_admits(host, check)
	_whole_moves(host, check)


## A move nobody listed is drawn as it is keyed, without a word: so a new one is either listed or said to be left alone.
static func _admits(host: Node, check: Callable) -> void:
	for who: String in ["man", "wolf"]:
		var rig: HeroRig = HeroReeve.new() if who == "man" else ArtsWolf.new()
		host.add_child(rig)
		ArtPoses.teach(rig)
		var may: Array = Anatomy.of(rig)["admits"]
		var lost: Array = rig.moves.keys().filter(func(m: String) -> bool: return m not in may and m not in LEFT_ALONE[who])
		check.call("anatomy: every move of the %s is known to the solver %s" % [who, lost], lost.is_empty())
		rig.free()


static func _whole_moves(host: Node, check: Callable) -> void:
	var audit: Node = (load("res://tests/anatomy_audit.gd") as GDScript).new()
	audit.set("quiet", true)
	host.add_child(audit)
	for who: String in HELD:
		for move: String in HELD[who]:
			var most: Array = HELD[who][move]
			var seen: Object = audit.call("one", who, move)
			var sum := 0
			for h: Array in (seen.get("hits") as Dictionary).values():
				sum += int(h[2])
			var worst: float = seen.get("worst")
			check.call("anatomy: %s of the %s, %.0f mm inside him at worst, %d limb-ticks" % [move, who, worst * 1000.0, sum], worst <= most[0] and sum <= most[1])
			check.call("anatomy: %s of the %s, the hand on the pole is on it (%.0f mm)" % [move, who, float(seen.get("off")) * 1000.0], float(seen.get("off")) < 0.012)
			if most[2] > 0.0:
				var far: float = seen.get("far")
				check.call("anatomy: %s of the %s reaches as far as it did (%.2f m)" % [move, who, far], absf(far - float(most[2])) < 0.06)
	audit.free()


## The volumes are read off what is drawn: whoever changes one has to change the other.
static func _volumes(check: Callable) -> void:
	var same := true
	for i: int in HeroReeve.TRUNK.size():
		for j: int in 3:
			same = same and is_equal_approx(HeroReeve.TRUNK[i][j], Anatomy.MAN_CHEST[i][j])
	check.call("the man's chest is the volume his limbs keep out of", same)
	check.call("a point on his axis is inside, one before him is not", Anatomy.near(Vector3(0, 0.3, 0), Anatomy.MAN_CHEST) < -0.09 and absf(Anatomy.near(Vector3(0, 0.27, 0.212), Anatomy.MAN_CHEST) - 0.10) < 0.01)
	check.call("the wolf's joints are not the man's", Anatomy.WOLF["elbow"] != Anatomy.MAN["elbow"] and Anatomy.WOLF["back"] > Anatomy.MAN["back"])


static func _solver(check: Callable) -> void:
	var trunk: Array = [["chest", Transform3D(Basis.IDENTITY, Vector3(0, 1.2, 0)), Anatomy.MAN_CHEST]]
	var clear := Clearance.new(Anatomy.MAN)
	var from := Vector3(-0.215, 1.6, 0)
	var asked := Vector3(-0.05, 1.45, 0.05)
	var by := Vector3.ZERO
	var step := 0.0
	for i: int in 30:
		clear.begin(Transform3D.IDENTITY, [Clearance.moment(trunk, [])], false)
		var now := clear.out("r", asked, [[[asked, asked + Vector3(0, 0, 0.05), 0.04, 0.034]]], [[asked, from, 0.12, 0.7]])
		step = maxf(step, now.distance_to(by))
		by = now
	var left := 0.034 - Anatomy.near(asked + by - Vector3(0, 1.2, 0), Anatomy.MAN_CHEST)
	check.call("a hand asked for inside his chest comes out of it (%.3f left)" % left, left < Anatomy.GRAZE)
	check.call("and not in one jump (%.3f in a tick)" % step, step < 0.05)
	var free := Clearance.new(Anatomy.MAN)
	free.begin(Transform3D.IDENTITY, [Clearance.moment(trunk, [])], false)
	var away := Vector3(-0.5, 1.3, 0.4)
	check.call("one that is clear stays exactly where it was asked", free.out("r", away, [[[away, away, 0.04, 0.034]]], [[away, from, 0.12, 0.7]]) == Vector3.ZERO)
	# an elbow asked to go inwards goes round to the outside, and stays there
	var wrist := Vector3(-0.10, 1.35, 0.30)
	var way := Vector3.ZERO
	for i: int in 30:
		clear.begin(Transform3D.IDENTITY, [Clearance.moment(trunk, [])], false)
		var along := (wrist - from).normalized()
		var asks := Vector3(1, 0, -0.6)
		way = clear.elbow("_r", from, wrist, 0.372, 0.35, (asks - along * asks.dot(along)).normalized(), Basis.IDENTITY)
	var elbow := HeroRig._elbow(from, wrist, 0.372, 0.35, way)
	check.call("an elbow asked for in his ribs goes to where there is room (%.3f from them)" % Anatomy.near(elbow - Vector3(0, 1.2, 0), Anatomy.MAN_CHEST), Anatomy.near(elbow - Vector3(0, 1.2, 0), Anatomy.MAN_CHEST) > 0.03)


## What the audits of 2026-12-28 found by reading and by made-up input (M3, L1, L3): each fails without its fix.
static func _corners(check: Callable) -> void:
	var trunk: Array = [["chest", Transform3D(Basis.IDENTITY, Vector3(0, 1.2, 0)), Anatomy.MAN_CHEST]]
	var clear := Clearance.new(Anatomy.MAN)
	var grip := Vector3(0, 1.45, 0)
	var off := Vector3(0, 0, 3)
	for i: int in 3:      # the pole is deepest exactly where he holds it: there is no arm to turn it by
		clear.begin(Transform3D.IDENTITY, [Clearance.moment(trunk, [])], false)
		clear.out("r", grip, [[[off, off, 0.01, 0.01]]], [], [[grip + Vector3.LEFT, grip + Vector3.RIGHT]], [grip])
	check.call("a pole deepest at his very grip can still be turned afterwards %s" % clear._spin, clear._spin.is_finite())
	var hand := Vector3(-0.05, 1.45, 0.05)
	for i: int in 20:
		clear.begin(Transform3D.IDENTITY, [Clearance.moment(trunk, [])], false)
		clear.out("l", hand, [[[hand, hand, 0.04, 0.034]]], [])
	var given := (clear.moved["l"] as Vector3).length()
	for i: int in 40:
		clear.rest("l")
	check.call("what a hand was given is gone once the pole has led it for a while (%.3f, then %.3f)" % [given, (clear.moved["l"] as Vector3).length()], given > 0.03 and (clear.moved["l"] as Vector3) == Vector3.ZERO)


## While a blow wounds, the solver may move its iron only a little: also where no trail says so.
static func _cuts(host: Node, check: Callable) -> void:
	var rig := HeroReeve.new()
	host.add_child(rig)
	ArtPoses.teach(rig)
	var held := {}
	for t: int in int((rig.moves["drive"] as Keyed).last):
		rig.tick("drive", float(t), 0.0, 0.0)
		held[t] = rig.clear.cuts
	check.call("the solver holds back on every tick Driving Thrust wounds %s" % [WerewolfSim.RIP], (WerewolfSim.RIP as Array).all(func(at: int) -> bool: return held[at]))
	check.call("and not while he draws it back", not held[1])
	rig.free()


static func _passes(host: Node, check: Callable) -> void:
	var audit: Node = (load("res://tests/transition_audit.gd") as GDScript).new()
	audit.set("quiet", true)
	host.add_child(audit)
	for one: Array in PASSES:
		var got: Dictionary = audit.call("one", one[0], one[1], one[2], one[3])
		check.call("anatomy: %s, %s broken off by %s: no limb jumps (%s %.2f m, %.1f of the limit)" % ["wolf" if one[0] else "man", one[1], one[2], got["part"], got["far"], got["much"]], float(got["much"]) <= float(one[4]))
	audit.free()
