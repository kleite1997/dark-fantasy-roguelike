class_name TollSim
extends HeroSim
## The Bell-ringer. His hammer never stops swinging. A blow thrown while it hangs at the end of its swing is a true toll:
## stronger, and the next one comes sooner. Out of time, the count is lost. Whoever has been marked by the time of the
## seventh toll falls. Every toll wakes the dead around him. Hand-estimated.

const LAST: int = 7
const SWING: float = 46.0      # ticks from one side to the other when nobody strikes
const LOUD: float = 17.0       # metres

var tolls: int = 0
var side: float = 1.0          # where the hammer hangs or came from: 1 his left, -1 his right
var phase_t: float = 0.0       # ticks since it last hung still
var from_side: float = 1.0
var true_blow: bool = false
var marked: Array[int] = []
var hang: int = 0              # ticks it still hangs after a blow


func _init(seed_value: int, owned: Array[String] = []) -> void:
	super(seed_value, owned)
	(rules["player"]["light"] as Dictionary).merge({"damage": 17, "stamina": 6, "reach": 3.5, "arc": 200, "lunge": 7.0, "knock": 3.0}, true)


func _own() -> Array:
	return ["seventh"]


## Across his body: 1 at his left, 0 in front of him or below, -1 at his right.
func across() -> float:
	if action == "attack":
		var u := clampf(float(action_t) / (action_hit * 2.0), 0.0, 1.0)
		return from_side * cos(PI * smoothstep(0.0, 1.0, u * u * (1.6 - 0.6 * u)))
	if hang > 0:
		return side
	return side * cos(PI * phase_t / SWING)


func on_time() -> bool:
	return hang > 0 or absf(across()) > 0.94


func _breathe() -> void:
	super()
	if action != "" or dash_t > 0:  # a dodge holds the beat
		return
	if hang == 0 and tolls > 0:  # struck in the middle of a blow
		_lose()
	if hang > 0:
		hang -= 1
		phase_t = 0.0
		if hang == 0 and tolls > 0:
			_lose()
		return
	phase_t += 1.0
	if phase_t >= SWING:
		phase_t = 0.0
		side = -side


func _lose() -> void:
	tolls = 0
	marked.clear()
	events.append({"e": "lost_count", "pos": pos})


func _swing_at(heavy: bool, stick: Vector2) -> bool:
	if heavy or busy() or dash_t > 3 or heal_t > 0 or action != "":
		return false
	true_blow = on_time()
	from_side = signf(across()) if across() != 0.0 else side
	action_face = _aim(stick)
	facing = action_face
	_spend(float(rules["player"]["light"]["stamina"]))
	hang = 0
	if true_blow and tolls == LAST - 1:
		_start("seventh", 78, 34)
		return true
	var hit := 12 - (tolls if true_blow else 0)
	_start("attack", hit * 2 + 3, hit)
	return true


func _reap(_heavy: bool) -> void:
	tolls = tolls + 1 if true_blow else 0
	side = -from_side
	phase_t = 0.0
	hang = 14 if true_blow else 0
	var spec: Dictionary = rules["player"]["light"]
	if not true_blow:
		marked.clear()
	var any := false
	for f: Foe in around(pos, float(spec["reach"]) + 1.7):
		if _flat(f.pos, pos) < float(spec["reach"]) + f.radius and _ahead(f) < deg_to_rad(float(spec["arc"])) * 0.5:
			any = true
			if true_blow and f.id not in marked:
				marked.append(f.id)
			_strike(f, float(spec["damage"]) * (1.0 + 0.16 * tolls), _dir_to(f) * float(spec["knock"]), "toll")
			_shake(f as Dead, 10.0 + 3.0 * tolls)
	events.append({"e": "toll", "pos": pos, "dir": action_face, "n": tolls, "hit": any, "side": from_side})
	_wake_around()


func _act() -> void:
	super()
	if action == "seventh" and action_t == action_hit:
		var falls: Array = []
		for f: Foe in foes.duplicate():
			if f.id in marked and _flat(f.pos, pos) < 14.0:
				falls.append(f.pos)
				_strike(f, 420.0 if f.kind not in ["warden", "sexton"] else 260.0, Vector3.UP, "seventh")
		events.append({"e": "seventh", "pos": terrain.grounded(pos + action_face * 1.9), "falls": falls})
		tolls = 0
		marked.clear()
		side = 1.0
		phase_t = 0.0
		_wake_around()


func _wake_around() -> void:
	for f: Foe in around(pos, LOUD):
		if (f as Dead).state == "idle":
			_notice(f as Dead)


## A true blow is not stopped by the smaller hits, and nothing stops the seventh. It still costs him the life.
func _hurt(amount: float, from: Vector3, source: String) -> bool:
	var going := action
	var through := going == "seventh" or going == "attack" and true_blow and amount < 34.0
	var landed := super(amount, from, source)
	if landed and through and phase == "run":
		action = going
	return landed
