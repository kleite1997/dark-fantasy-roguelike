class_name Vault
extends RefCounted
## The leaps of the wolf on four legs by the rules: over the ground (the jump) and at someone. It gathers itself as it runs, is thrown,
## and from then on nothing but its weight moves it: one speed on, one pull down. Where it comes down is settled as its feet leave the ground.
## The wolf's own is "b" (Investida Predatoria, chosen by Keanu 2026-12-29). "a" and "c" are kept for later, "c" for a heavy art of the wolf's
## path; `--leap=a|c` shows them and `--leap=old` the one before all three. Bound draws it.

## `coil`: ticks from the press until its feet leave the ground. `up`, `falls`: metres a second up, and lost each second. `gains`: how much
## faster it goes than it ran. `throws`: metres a second at someone. `lands`: ticks at most from its hands to its hind feet. `rests`: ticks before it can strike again.
## `short`: metres before them its middle comes down. Its claws are on them there, and the vault audit measures it.
const WAYS: Dictionary = {
	"a": {"coil": 8, "up": 8.2, "falls": 27.0, "gains": 1.0, "throws": 14.0, "lands": 7, "rests": 14, "short": 0.74},
	"b": {"coil": 6, "up": 6.2, "falls": 27.0, "gains": 1.66, "throws": 18.5, "lands": 6, "rests": 14, "short": 0.68},
	"c": {"coil": 11, "up": 9.2, "falls": 32.0, "gains": 1.08, "throws": 13.5, "lands": 10, "rests": 17, "short": 0.58}}
const AIRS: Vector2i = Vector2i(9, 38)     # ticks a leap at someone lasts, whatever the distance
const MISSES: float = 0.12                 # metres they may have moved on meanwhile and still be under its claws
const LEADS: float = 6.0                   # metres a second: they are taken to go on as they go, up to this fast, until it is down on them
const TURNS: float = 0.10                  # radians a tick it can turn to that while its feet are on the ground
const CARRIES: float = 0.90                # what it keeps of its speed each tick while there is still someone before it to run into
const AFTER: float = 2.4                   # metres to someone it landed short of and still goes for
const CLEARS: Array[float] = [0.0, 1.0, 2.0, 3.0, 4.2]      # metres a second more upwards, for what stands in its way: at the most it goes as high as it could before
const SLOWS: Array[float] = [1.0, 0.8, 0.6, 0.42, 0.28, 0.16]      # and how much of its speed on: close to a wall it goes up steeply
const HIGHEST: float = 10.4
const STEEPEST := 0.75      # the slope (37 degrees) up which it can still leap at someone
const HARDEST := 22.0      # m/s, all in all, its legs can throw it at someone with; steeper is slower
const PRESSES := 3.2       # m/s it goes on pressing with against stone that stopped it, so that it gets over an edge it has risen past
const ASKED: int = 9                       # ticks a jump asked for in the air is remembered
const PUSHES: float = 4.0                  # ticks in which its hind legs give it its speed

var way: String
var own: Dictionary
var s: float = -1.0                        # -1 none; 0 to 1 it gathers itself, to 2 it is in the air, to 3 its weight comes down
var _over: Vector2 = Vector2.ZERO        # [up, slow] it has settled on to get over something, or nothing
var _ends: Array[Vector2] = []             # where it takes up room besides its middle (ValeSim._length)
var rises: float = 0.0                     # metres a second up, for this jump
var slows: float = 1.0                     # and how much of its speed on
var go: Vector3                            # metres a second it leaves the ground with, or is about to
var left: float = 0.0                      # ticks to the end of that part
var hit: float = 0.0                       # metres a second down as it landed
var lands: float = 7.0                     # ticks from its hands to its hind feet, this time
var at_someone: bool = false
var asked: int = 0                         # ticks a next jump is still wanted
var _bit: bool = false                     # it has had them
var _seen: Vector3                         # where its prey was a tick ago
var _walks: Vector3                        # and metres a second it goes
var _t: int = 0
var _air: int = 0
var _on: float = 0.0                       # metres a second it still goes on after


## Null: as it leapt before.
static func chosen() -> Vault:
	var id := Args.get_value("leap", "b")
	return Vault.new(id) if WAYS.has(id) else null


func _init(p_way: String) -> void:
	way = p_way
	own = WAYS[p_way]


## What a replay has to agree on besides where he is.
func state_string() -> String:
	return " leap=%s:%.3f:%d:%d:%.2f:%.2f:%s" % [way, s, _t, asked, _on, rises, go.snappedf(0.01)] if busy() or asked > 0 else ""


func flies() -> bool:
	return s >= 1.0 and s < 2.0


func busy() -> bool:
	return s >= 0.0


func stop() -> void:
	s = -1.0
	_t = 0


func begin(speed: Vector3) -> void:
	_over = Vector2.ZERO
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


## Metres a second on over the ground, this tick of the gathering.
func runs() -> float:
	return lerpf(_on, _on * float(own["gains"]) * slows, pushed())


## How much of its new speed its hind legs have given it by now, 0 to 1.
func pushed() -> float:
	return smoothstep(-PUSHES, 0.0, -left)


## Looks at what lies in its way, as an animal measures a fence while it runs at it: `rises` and `slows` are what takes a body of radius `r`
## over, no more than it needs. When nothing does it jumps as always, and the stone stops it. Asked until its feet leave the ground.
func measures(land: ValeTerrain, from: Vector3, way: Vector3, r: float, ends: Array[Vector2]) -> void:
	_ends = ends
	rises = own["up"]
	slows = 1.0
	var full := _on * float(own["gains"])
	var most := maxf(0.0, left)
	var at := from + way * (_on * maxf(0.0, most - PUSHES) + _on * minf(most, PUSHES)) / 60.0
	if not land.fits(at, r, 0.6):      # it will be up against it by then
		at = land.travel(from, at - from, r, 0.6)
	var plain := _flies_to(land, at, way * full, rises, r)
	if plain.y == 0.0:
		_over = Vector2.ZERO
		return
	if _over != Vector2.ZERO:      # what it had made up its mind to do still does
		var same := _flies_to(land, at, way * full * _over.y, _over.x, r)
		if same.y == 0.0 and same.x > plain.x + r:
			rises = _over.x
			slows = _over.y
			return
	for slow: float in SLOWS:
		for more: float in CLEARS:
			var up := minf(float(own["up"]) + more, HIGHEST)
			var goes := _flies_to(land, at, way * full * slow, up, r)
			if goes.y == 0.0 and goes.x > plain.x + r:
				rises = up
				slows = slow
				_over = Vector2(up, slow)
				return
	_over = Vector2.ZERO
	for more: float in CLEARS:      # too near for any arc: straight up along it, and over the edge
		var up := minf(float(own["up"]) + more, HIGHEST)
		if land.fits(at + way * (plain.x + r) + Vector3.UP * (up * up / (2.0 * float(own["falls"])) - 0.25), r, 0.2):
			rises = up
			slows = SLOWS[-1]
			return


## x: metres on until it is down or stone stops it. y: 1 when it was stone.
func _flies_to(land: ValeTerrain, from: Vector3, flat: Vector3, up: float, r: float) -> Vector2:
	var g: float = own["falls"]
	for tick: int in range(1, 60):
		var on := tick / 60.0
		var at := from + flat * on + Vector3.UP * (up * on - 0.5 * g * on * (on + 1.0 / 60.0))
		if up - g * on < 0.0 and at.y <= land.floor_at(at, at.y + 0.15, 0.15):
			return Vector2(flat.length() * on, 0.0)
		if tick > 2 and at.y < land.floor_at(at, at.y, 0.6) - 0.05:      # a slope comes up under it
			return Vector2(flat.length() * on, 0.0)
		if not land.fits(at, r, 0.2):
			return Vector2(flat.length() * on, 1.0)
		for end: Vector2 in _ends:
			if not land.fits(at + flat.normalized() * end.x, end.y, 0.2 + tips(end.x, on * g / (2.0 * up))):
				return Vector2(flat.length() * on, 1.0)
	return Vector2(flat.length(), 0.0)


## Metres an end of it is higher than its middle, `k` of the way through the air: it goes up nose first and comes down nose first, with its
## hind legs drawn up. Vale's own rule has the ends of a body level.
static func tips(end: float, k: float) -> float:
	return 0.35 * (1.0 - smoothstep(0.1, 0.8, k)) if end > 0.0 else 0.30 * smoothstep(0.3, 0.9, k)


## How far it goes on the ground before its feet leave it.
func still() -> Vector3:
	var flat := go.slide(Vector3.UP)
	return flat.normalized() * (_on * maxf(0.0, left - PUSHES) + (_on + flat.length()) * 0.5 * minf(left, PUSHES)) / 60.0


func off(speed: Vector3) -> void:
	s = 1.03      # its feet left the ground within this tick; it does not hang there for one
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
			_ends = sim._length()
			for longer: float in [1.3, 1.6, 2.0, 2.4, 2.8, 3.1]:      # over what stands between them, if it can
				if meant.length() <= HARDEST and _reaches(sim, meant):
					break
				var higher := _aimed(sim, longer)
				if higher.y <= _most_up(sim) and higher.length() <= HARDEST and _reaches(sim, higher):
					meant = higher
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
		if sim.pos.y <= ground and (vy < 0.0 or sim.pos.y < ground - 0.05) or _t > 120:      # also when a slope comes up under it on its way up
			sim.pos.y = ground
			_comes_down(sim, vy)
			return
		falls(vy, sim.pos.y - sim._under(sim.pos + go.slide(Vector3.UP) / 60.0 * left))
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
func _aimed(sim: ReeveSim, longer: float = 1.0) -> Vector3:
	var there := _meets(sim) - sim.action_face * (sim.prey.radius + float(own["short"]))
	var gap := (there - sim.pos).slide(Vector3.UP)
	var on := maxf(0.0, gap.dot(sim.action_face))
	var rests := float(own["coil"]) - _t
	var speed: float = own["throws"]
	on = maxf(0.0, on - (_on + speed) * 0.5 * minf(rests, PUSHES) / 60.0 - _on * maxf(0.0, rests - PUSHES) / 60.0)
	var air := clampf(on / speed * 60.0, AIRS.x, AIRS.y) * longer / 60.0
	var up := (sim.terrain.floor_at(there, sim.prey.pos.y, 0.6) - sim.pos.y) / air + 0.5 * float(own["falls"]) * air
	return sim.action_face * on / air + Vector3.UP * (up if longer > 1.0 else minf(up, _most_up(sim)))      # who stands higher than it can leap is not reached


## Metres a second it can give itself upwards. Up a slope it pushes off along the slope, and has what that takes besides; up a cliff it has not.
func _most_up(sim: ReeveSim) -> float:
	var rise := (sim.prey.pos.y - sim.pos.y) / maxf(1.0, sim._flat(sim.pos, sim.prey.pos))
	return HIGHEST + (float(own["throws"]) * maxf(0.0, rise) if rise <= STEEPEST else 0.0)


## Whether nothing stops it, thrown like that, before it is where it wants to come down.
func _reaches(sim: ReeveSim, speed: Vector3) -> bool:
	var flies := _flies_to(sim.vale(), sim.pos, speed.slide(Vector3.UP), speed.y, sim.rules["player"]["radius"])
	return flies.y == 0.0 and flies.x > (sim._flat(sim.pos, _meets(sim)) - sim.prey.radius - float(own["short"])) * 0.85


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
	sim.iframes = maxi(sim.iframes, 2)      # as in all of its flight, from this tick on
	sim.events.append({"e": "sprung", "pos": sim.pos, "dir": sim.action_face})


func _travel(sim: ReeveSim, flat: Vector3, vy: float) -> void:
	var r: float = sim.rules["player"]["radius"]
	var was := sim.pos
	var step := 0.6 if s < 1.0 or s >= 2.0 else 0.25
	var p := sim.vale().travel(sim.pos, flat / 60.0, r, step, s < 1.0 or s >= 2.0)
	sim.pos = sim.vale().push_out(p, r, step, false)
	if s < 1.0 or s >= 2.0:
		sim.pos.y = sim.terrain.floor_at(sim.pos, was.y, 0.6)
		if not sim.vale().fits(sim.pos, 0.3, step) and sim.vale().fits(was, 0.3, step):      # downhill, and a side of something that was underfoot is beside it now
			sim.pos = was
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
