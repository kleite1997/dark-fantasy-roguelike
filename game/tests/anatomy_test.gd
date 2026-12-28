class_name AnatomyTest
extends RefCounted
## What must stay true of limbs, claws and pole against the body they belong to (Anatomy, Clearance). The whole table is in
## tests/anatomy_audit.tscn; here is the part that must never break.

## The worst a move may have inside him, in metres, and for how many limb-ticks: what is left after the poses were mended.
## A new move has no line here: it has to be clear (CLEAN).
const CLEAN: Vector2 = Vector2(0.045, 12)


static func run(host: Node, check: Callable) -> void:
	_volumes(check)
	_solver(check)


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
