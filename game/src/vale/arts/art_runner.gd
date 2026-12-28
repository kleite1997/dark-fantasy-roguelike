class_name ArtRunner
extends RefCounted
## Carries out the art he is in the middle of: turns him, moves him, strikes, and says what may come next. It knows nothing of
## any one art. Everything it does to the world goes through ArtsSim, which goes through the walls.

var art: Art
var tick: int = 0
var chain: Array[StringName] = []        # the arts of this combo, by what he learnt: each only once in it
var hits: int = 0                        # how many this art has hit
var stopped: bool = false                # stone ended a step of it
var _struck: Array[Dictionary] = []      # for each blow, foe id -> true
var _stands: Vector3 = Vector3.INF      # where the last tick of a step left him
var _fits: Dictionary = {}               # step -> how much of it he walks, if it fits itself to the distance
var _held: int = 0                       # ticks in a row that stone kept him from getting anywhere


func busy() -> bool:
	return art != null


## Which stage of the chain this is, 1 for the first.
func link() -> int:
	return chain.size()


func begin(next: Art, enters: int = 0) -> void:
	art = next
	tick = enters
	hits = 0
	stopped = false
	_stands = Vector3.INF
	_held = 0
	_fits.clear()
	_struck.clear()
	for b: ArtBlow in next.blows:
		_struck.append({})


func stop() -> void:
	art = null
	chain.clear()


func may_dodge() -> bool:
	return tick < art.feint or tick >= art.dodges


func may_strike() -> bool:
	return tick >= art.frees


func holds(amount: float) -> bool:
	return art != null and tick >= art.firm.x and tick <= art.firm.y and amount < art.bears


## The way from here to `next` that is open now, or null.
func open_link(sim: ArtsSim, next: StringName, by: ArtLink.By) -> ArtLink:
	var has := sim.kit.grade(sim.kit.book.root(art).id)
	for l: ArtLink in art.links:
		if l.by != by or by == ArtLink.By.OTHER and l.to != next or tick < l.first or tick > l.last or has < l.grade:
			continue
		if _met(sim, l):
			return l
	return null


func _met(sim: ArtsSim, l: ArtLink) -> bool:
	match l.when:
		ArtLink.When.HIT:
			return hits > 0
		ArtLink.When.BROKEN:
			return sim.broken_within(4.6) >= l.many
		ArtLink.When.NEAR:
			return sim.gap_ahead(l.near + 1.0) <= l.near
		ArtLink.When.ENDED:
			return tick >= l.first
		ArtLink.When.STOPPED:
			return stopped
	return true


## One tick of it, after the clock of the action has moved on.
func run(sim: ArtsSim) -> void:
	tick += 1
	if tick <= art.tracks:
		sim.turn_to_aim()
	for s: ArtStep in art.steps:
		_walk(sim, s)
	for i: int in art.blows.size():
		if tick >= art.blows[i].first and tick <= art.blows[i].last:
			_strike(sim, art.blows[i], i)


func _walk(sim: ArtsSim, s: ArtStep) -> void:
	var much := s.on(tick)
	if much <= 0.0 or stopped:
		return
	if not _fits.has(s):
		_fits[s] = s.fitted(sim.gap_ahead(s.aims + s.metres * s.fits.y + 0.6))
	much *= _fits[s]
	if s.gap >= 0.0:
		much = minf(much, maxf(0.0, sim.gap_ahead(s.gap + much + 0.6) - s.gap))
	if much <= 0.001:
		_stands = Vector3.INF
		return
	sim.advance(much)
	# From tick to tick, not within one: a wall pushes a long body back, and getting that back is no headway.
	var on := (sim.pos - _stands).dot(sim.action_face) if _stands.is_finite() else much
	_stands = sim.pos
	_held = _held + 1 if on < much * 0.45 else 0
	stopped = _held >= 3 and sim.stone_ahead() or _held >= 10   # stone beside him holds him for a moment too, and lets him go


func _strike(sim: ArtsSim, b: ArtBlow, i: int) -> void:
	var now := 0
	for f: ValeSim.Dead in sim.reached(b, tick):
		if _struck[i].has(f.id):
			continue
		_struck[i][f.id] = true
		now += 1
		sim.land(b, f)
	hits += now
	if tick == b.first and b.shape != ArtBlow.Shape.WAVE:
		sim.scrape(b)
	if tick == b.first or now > 0:
		sim.tell_blow(b, i, now, _struck[i].size() == now)
