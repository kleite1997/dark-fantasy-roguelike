class_name ArtsWolf
extends WolfReeve
## The wolf's body, with what the arts ask of it that no blow did before: the other hand on the pole, and running down on its
## hands because it chose to and not because it is going fast.

var charges: bool = false          # the run of an art: at once the gallop, with its head up and its iron on its back


func tick(move: String, t: float, speed: float, floor_y: float) -> void:
	if charges:
		wary = 0
		prone = minf(1.0 + 1.0 / 24.0, prone + 0.12)   # down, however slow it still is
	elif move == "beast_crouch":
		prone = minf(1.0, prone + 0.18)   # a move stands it up; this one is the way down
	super(move, t, speed, floor_y)


func _hand(side: String, move: String) -> void:
	super(side, move)
	var both: float = _last.get("both", 0.0)
	if side != "_l" or both <= 0.0 or not moves.has(move):
		return
	var fist: Node3D = _parts["fist_l"]          # shut across the pole, as the right one is
	var arm: Vector3 = (_parts["fore_l"].global_position - fist.global_position).normalized()
	var x := _way
	var y := (arm - x * arm.dot(x)).normalized()
	fist.global_basis = Basis(fist.global_basis.get_rotation_quaternion().slerp(Basis(x, y, x.cross(y)).get_rotation_quaternion(), both))
	for i: int in 5:
		var line := _line_of(i, 1.0)
		var bend := Basis.IDENTITY
		var at: Vector3 = line[0]
		for j: int in 3:
			var held: Array = _held["_l"]
			held[j] = lerpf(held[j], GRIPS["shut"][j], 0.12 * both)
			bend = bend * Basis(Vector3.RIGHT, -float(held[j]) * (0.55 if i == 4 else 1.0))
			(_digits["_l"][i * 3 + j] as Node3D).transform = Transform3D(bend, at)
			at += bend * (line[j + 1] - line[j])
