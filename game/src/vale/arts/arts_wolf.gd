class_name ArtsWolf
extends WolfReeve
## The wolf's body, with what the arts ask of it that no blow did before: running down on its hands because it chose to and not because it is going fast.

var charges: bool = false          # the run of an art: at once the gallop, with its head up and its iron on its back


func tick(move: String, t: float, speed: float, floor_y: float) -> void:
	if charges:
		wary = 0
		prone = minf(1.0 + 1.0 / 24.0, prone + 0.12)   # down, however slow it still is
	elif move == "beast_crouch":
		prone = minf(1.0, prone + 0.18)   # a move stands it up; this one is the way down
	super(move, t, speed, floor_y)

