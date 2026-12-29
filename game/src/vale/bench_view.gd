class_name BenchView
extends ArtsView
## The game's own view with a clock on its parts, for ValeBench: what posing him costs, what posing the dead costs, and what
## the effects cost. `quiet` leaves the effects out altogether, so the same fight can be measured without them.

## A stage nothing happens on.
class Mute:
	extends ImpactStage

	func trail(_p: ImpactProfile, _tip: Vector3, _half: Vector3, _held: Vector3, _wild: bool, _fresh: bool, _whose: int = 0) -> void:
		pass

	func wound(_p: ImpactProfile, _at: Vector3, _vel: Vector3, _out: Vector3, _wild: bool, _id: int, _share: float, _first: bool = true, _foot: Vector3 = Vector3.ZERO) -> void:
		pass

	func ground(_p: ImpactProfile, _from: Vector3, _dir: Vector3, _ahead: float = 0.0, _far: float = 1.6) -> void:
		pass

	func glance(_at: Vector3, _back: Vector3, _dusty: bool = true, _of: String = "stone", _vel: Vector3 = Vector3.ZERO, _much: float = 1.0) -> void:
		pass

	func draw(_delta: float, _where: Dictionary) -> void:
		pass

## The real one, timed.
class Timed:
	extends ImpactStage
	var spent: int = 0

	func draw(delta: float, where: Dictionary) -> void:
		var from := Time.get_ticks_usec()
		super(delta, where)
		spent += Time.get_ticks_usec() - from

var him: int = 0       # microseconds since they were last put to 0
var dead: int = 0
var all: int = 0
var quiet: bool = false:
	set(to):
		quiet = to
		stage = _mute if quiet else _loud as ImpactStage
		_loud.visible = not quiet
var _mute: Mute
var _loud: Timed


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	stage.queue_free()
	_mute = Mute.new(p_sim.terrain as ValeTerrain)
	_loud = Timed.new(p_sim.terrain as ValeTerrain)
	add_child(_mute)
	add_child(_loud)
	quiet = false


func effects() -> int:
	return _loud.spent


func forget() -> void:
	him = 0
	dead = 0
	all = 0
	_loud.spent = 0


func draw(delta: float, between: float, cam: Camera3D) -> void:
	var from := Time.get_ticks_usec()
	super(delta, between, cam)
	all += Time.get_ticks_usec() - from
	if quiet:
		for f: Dictionary in _fx:
			(f["node"] as Node3D).visible = false
		_bits.visible_instance_count = 0
		impact.visible = false


func _draw_hero(between: float, cam: Camera3D) -> void:
	var from := Time.get_ticks_usec()
	super(between, cam)
	him += Time.get_ticks_usec() - from


func _draw_foes(between: float) -> void:
	var from := Time.get_ticks_usec()
	super(between)
	dead += Time.get_ticks_usec() - from
