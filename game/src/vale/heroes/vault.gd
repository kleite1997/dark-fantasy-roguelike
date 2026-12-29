class_name Vault
extends RefCounted
## The leaps of the wolf on four legs by the rules: over the ground (the jump) and at someone. It gathers itself as it runs, is thrown,
## and from then on nothing but its weight moves it: one speed on, one pull down. Where it comes down is settled as its feet leave the ground.
## Three ways to try, `--leap=a|b|c`; without it the game leaps as it did. Bound draws it.

## `coil`: ticks from the press until its feet leave the ground. `up`, `falls`: metres a second up, and lost each second. `gains`: how much
## faster it goes than it ran. `throws`: metres a second at someone. `lands`: ticks at most from its hands to its hind feet. `rests`: ticks before it can strike again.
## `short`: metres before them its middle comes down. Its claws are on them there, and the vault audit measures it.
const WAYS: Dictionary = {
	"a": {"coil": 8, "up": 8.2, "falls": 27.0, "gains": 1.0, "throws": 14.0, "lands": 7, "rests": 14, "short": 0.74},
	"b": {"coil": 7, "up": 6.2, "falls": 27.0, "gains": 1.35, "throws": 18.5, "lands": 6, "rests": 14, "short": 0.68},
	"c": {"coil": 11, "up": 9.2, "falls": 32.0, "gains": 1.08, "throws": 13.5, "lands": 10, "rests": 17, "short": 0.58}}
const AIRS: Vector2i = Vector2i(9, 38)     # ticks a leap at someone lasts, whatever the distance
const MISSES: float = 0.12                 # metres they may have moved on meanwhile and still be under its claws
const LEADS: float = 6.0                   # metres a second: they are taken to go on as they go, up to this fast, until it is down on them
const TURNS: float = 0.10                  # radians a tick it can turn to that while its feet are on the ground
const CARRIES: float = 0.90                # what it keeps of its speed each tick while there is still someone before it to run into
const AFTER: float = 2.4                   # metres to someone it landed short of and still goes for
const PUSHES: float = 4.0                  # ticks in which its hind legs give it its speed

var way: String
var own: Dictionary
var s: float = -1.0                        # -1 none; 0 to 1 it gathers itself, to 2 it is in the air, to 3 its weight comes down
var go: Vector3                            # metres a second it leaves the ground with, or is about to
var left: float = 0.0                      # ticks to the end of that part
var hit: float = 0.0                       # metres a second down as it landed
var lands: float = 7.0                     # ticks from its hands to its hind feet, this time
var at_someone: bool = false
var _bit: bool = false                     # it has had them
var _seen: Vector3                         # where its prey was a tick ago
var _walks: Vector3                        # and metres a second it goes
var _t: int = 0
var _air: int = 0
var _on: float = 0.0                       # metres a second it still goes on after


## Null when the game leaps as it always did.
static func chosen() -> Vault:
	var id := Args.get_value("leap", "")
	return Vault.new(id) if WAYS.has(id) else null


func _init(p_way: String) -> void:
	way = p_way
	own = WAYS[p_way]


func flies() -> bool:
	return s >= 1.0 and s < 2.0


func busy() -> bool:
	return s >= 0.0


func stop() -> void:
	s = -1.0
	_t = 0


func begin(speed: Vector3) -> void:
	s = 0.0
	_t = 0
	_air = 0
	_on = speed.slide(Vector3.UP).length()
	at_someone = false
	_bit = false
	go = speed
	left = own["coil"]


## The jump, before the rules move him this tick. True when his feet leave the ground now.
func gathers() -> bool:
	if s < 0.0 or s >= 1.0:
		return false
	_t += 1
	left = float(own["coil"]) - _t
	s = minf(0.999, float(_t) / (float(own["coil"]) - 1.0))      # stretched out in the last tick on the ground
	return left <= 0.0


## How much of its new speed its hind legs have given it by now, 0 to 1.
func pushed() -> float:
	return smoothstep(-PUSHES, 0.0, -left)


## How far it goes on the ground before its feet leave it.
func still() -> Vector3:
	var flat := go.slide(Vector3.UP)
	return flat.normalized() * (_on * maxf(0.0, left - PUSHES) + (_on + flat.length()) * 0.5 * minf(left, PUSHES)) / 60.0


func off(speed: Vector3) -> void:
	s = 1.0
	_t = 0
	go = speed


## In the air, when it will be over: `drop` metres to the ground there.
func falls(vy: float, drop: float) -> void:
	_t += 1
	var g: float = own["falls"]
	left = maxf(0.0, (vy + sqrt(maxf(0.0, vy * vy + 2.0 * g * maxf(0.0, drop)))) / g * 60.0)
	s = clampf(maxf(s, 1.0 + _t / (_t + left)), 1.0, 1.999)


func touches(vy: float, speed: float) -> void:
	s = 2.0
	_t = 0
	hit = absf(vy)
	lands = clampf(54.0 / maxf(speed, 1.0), 5.0, own["lands"])   # no longer than its arms can stay behind on the ground
	left = lands


func settles() -> void:
	_t += 1
	left = lands - _t
	s = 2.0 + _t / lands
	if s >= 3.0:
		stop()


# --- at someone ----------------------------------------------------------------------------------------

## One tick of the leap at `sim.prey`, all of it: where he goes, and the bite.
func leaps(sim: ReeveSim, stick: Vector2) -> void:
	var g: float = own["falls"]
	if s >= 0.0 and s < 2.0:
		sim.action_len = maxi(sim.action_len, sim.action_t + int(own["rests"]))      # however far it is, it is a leap until it is down
	if s < 0.0:      # it is over, and he only has to get his hands back
		if not _bit and _on > 2.0 and _on_them(sim):
			_bites(sim)
		_on *= 0.7
		_travel(sim, sim.action_face * _on, 0.0)
		return
	if s < 1.0:
		if _t == 0:
			at_someone = true
			_on = maxf(0.0, sim.vel.slide(Vector3.UP).dot(sim.action_face))
			_seen = sim.prey.pos
			_walks = Vector3.ZERO
		_watches(sim)
		var meant := _aimed(sim)
		if gathers():
			go = meant
			_air = roundi(left)
			_leave(sim, meant)
			return
		go = meant
		var speed := lerpf(_on, meant.slide(Vector3.UP).length(), pushed())
		speed = minf(speed, _room(sim, 0.0) * 60.0 / maxf(1.0, left) * 1.5)      # already on them: it checks itself, and does not run them through
		_travel(sim, sim.action_face * speed, 0.0)
		return
	if s < 2.0:
		sim.iframes = maxi(sim.iframes, 2)
		var fell := sim.vel.y - g / 120.0
		sim.vel.y -= g / 60.0
		var vy := sim.vel.y
		_travel(sim, go.slide(Vector3.UP), fell)
		sim.vel.y = vy
		var ground := sim.terrain.floor_at(sim.pos, sim.pos.y, 0.6)
		if sim.pos.y <= ground and vy < 0.0 or _t > 120:
			sim.pos.y = ground
			_comes_down(sim, vy)
			return
		falls(vy, sim.pos.y - ground)
		if s > 1.35 and not _bit and _on_them(sim):      # they came to meet it
			_bites(sim)
		if _bit and not sim.prey.dead:
			go = go.slide(Vector3.UP).limit_length(_room(sim, 0.15) * 60.0 * 0.4) + Vector3.UP * go.y
		return
	if not _bit and _on_them(sim):      # it goes on over its hands, and its jaws reach them
		_bites(sim)
	if not _bit and sim._ahead(sim.prey) < 1.0 and not sim.prey.dead:      # on the ground again it can turn after them
		_turns(sim, sim.prey.pos, TURNS * 0.6)
	settles()
	var wants := sim.stick_to_world(stick)
	var top := float(sim.rules["player"]["speed"]) * float(sim.stats["speed"])
	var gap := sim._flat(sim.pos, sim.prey.pos) - sim.prey.radius
	if not _bit and not sim.prey.dead and gap < AFTER and sim._ahead(sim.prey) < 0.7:      # who gives way before it is run after, for as long as it is still coming down
		_on = maxf(_on * CARRIES, top)
	elif wants.length() > 0.3 and wants.dot(sim.action_face) > 0.0 and sim._flat(sim.pos, sim.prey.pos) > sim.prey.radius + 0.5:
		_on = lerpf(_on, top, 0.15)
	else:
		_on *= 0.66
	if not sim.prey.dead:      # what it lands on stops it
		_on = minf(_on, _room(sim, 0.15) * 60.0 * 0.4)
	_travel(sim, sim.action_face * _on, 0.0)


## Where its prey is going, as far as can be seen, and turns to where they will be. Once its feet are off the ground it can do neither: who
## changes their mind after that is missed.
func _watches(sim: ReeveSim) -> void:
	var by := ((sim.prey.pos - _seen) * 60.0).slide(Vector3.UP).limit_length(LEADS)
	_seen = sim.prey.pos
	_walks = _walks.lerp(by, 0.35) if _t > 1 else by
	_turns(sim, _meets(sim), TURNS)


func _turns(sim: ReeveSim, there: Vector3, most: float) -> void:
	var to := (there - sim.pos).slide(Vector3.UP)
	if to.length() > 0.3:
		sim.action_face = sim.action_face.rotated(Vector3.UP, clampf(sim.action_face.signed_angle_to(to, Vector3.UP), -most, most))


## Where its prey will be as it comes down.
func _meets(sim: ReeveSim) -> Vector3:
	var gap := sim._flat(sim.pos, sim.prey.pos) - sim.prey.radius - float(own["short"])
	var takes := maxf(0.0, float(own["coil"]) - _t) / 60.0 + clampf(gap / float(own["throws"]), AIRS.x / 60.0, AIRS.y / 60.0)
	var goes := _walks
	var nears := goes.dot(sim.action_face)
	if nears < 0.0:      # who comes on is not aimed at short of where they are: they may stop to strike
		goes -= sim.action_face * nears
	return sim.prey.pos + goes * takes


## The speed that takes it from here to just before who it wants, falling as everything falls. Only asked until its feet leave the ground.
func _aimed(sim: ReeveSim) -> Vector3:
	var there := _meets(sim) - sim.action_face * (sim.prey.radius + float(own["short"]))
	var gap := (there - sim.pos).slide(Vector3.UP)
	var on := maxf(0.0, gap.dot(sim.action_face))
	var rests := float(own["coil"]) - _t
	var speed: float = own["throws"]
	on = maxf(0.0, on - (_on + speed) * 0.5 * minf(rests, PUSHES) / 60.0 - _on * maxf(0.0, rests - PUSHES) / 60.0)
	var air := clampf(on / speed * 60.0, AIRS.x, AIRS.y) / 60.0
	return sim.action_face * on / air + Vector3.UP * ((sim.terrain.floor_at(there, sim.prey.pos.y, 0.6) - sim.pos.y) / air + 0.5 * float(own["falls"]) * air)


## Metres it can still go before its middle is nearer to its prey than where it comes down, `more` nearer than that.
func _room(sim: ReeveSim, more: float) -> float:
	if sim._ahead(sim.prey) > 1.2:
		return INF
	return maxf(0.0, sim._flat(sim.pos, sim.prey.pos) - sim.prey.radius - float(own["short"]) + more)


func _leave(sim: ReeveSim, speed: Vector3) -> void:
	off(speed)
	sim.action_face = speed.slide(Vector3.UP).normalized() if speed.slide(Vector3.UP).length() > 1.0 else sim.action_face
	sim.vel = speed
	sim.on_ground = false
	sim.events.append({"e": "sprung", "pos": sim.pos, "dir": sim.action_face})


func _travel(sim: ReeveSim, flat: Vector3, vy: float) -> void:
	var r: float = sim.rules["player"]["radius"]
	var was := sim.pos
	var step := 0.6 if s < 1.0 or s >= 2.0 else 0.25
	var p := sim.vale().travel(sim.pos, flat / 60.0, r, step, s < 1.0 or s >= 2.0)
	sim.pos = sim.vale().push_out(p, r, step, false)
	if s < 1.0 or s >= 2.0:
		sim.pos.y = sim.terrain.floor_at(sim.pos, was.y, 0.6)
		sim.on_ground = true
	else:
		sim.pos.y = was.y + vy / 60.0
	var went := (sim.pos - was).slide(Vector3.UP) * 60.0
	if flat.length() > 1.0 and went.length() < flat.length() * 0.35:      # stone takes the speed as well
		go = Vector3(went.x, go.y, went.z)
		_on = minf(_on, went.length())
		flat = went
	sim.vel = Vector3(flat.x, 0.0, flat.z)


func _comes_down(sim: ReeveSim, vy: float) -> void:
	_on = go.slide(Vector3.UP).length()
	sim.vel = sim.vel.slide(Vector3.UP)
	sim.on_ground = true
	touches(vy, _on)
	sim.action_len = sim.action_t + int(own["rests"])
	if _bit:
		return
	if _on_them(sim):
		_bites(sim)
	else:
		sim.events.append({"e": "land", "pos": sim.pos, "v": -vy})


## Its claws or its jaws touch its prey.
func _on_them(sim: ReeveSim) -> bool:
	var prey := sim.prey
	return not prey.dead and sim._flat(sim.pos, prey.pos) <= prey.radius + float(own["short"]) + MISSES and absf(prey.pos.y - sim.pos.y) <= 1.4 and sim._ahead(prey) <= 0.7


func _bites(sim: ReeveSim) -> void:
	_bit = true
	sim._lands_on()
	if s >= 2.0 and sim.prey.dead:
		sim.action_len = sim.action_t + 5
