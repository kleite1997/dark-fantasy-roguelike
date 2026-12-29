class_name ArtRunner
extends RefCounted
## Carries out the art he is in the middle of: turns him, moves him, strikes, and says what may come next. It knows nothing of
## any one art. Everything it does to the world goes through ArtsSim, which goes through the walls.

var art: Art
var tick: int = 0
var chain: Array[StringName] = []        # the arts of this combo, by what he learnt: each only once in it
var stage: int = 0                       # how many stages of what he learnt have followed each other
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


func begin(next: Art, enters: int = 0, goes_on: bool = false) -> void:
	stage = stage + 1 if goes_on else 1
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
	stage = 0
	chain.clear()


func may_dodge() -> bool:
	return tick < art.feint or tick >= art.dodges or art.breaths.any(func(w: Vector2i) -> bool: return tick >= w.x and tick <= w.y)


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
		if _met(sim, l) and (sim.kit.book.root(sim.kit.book.art(l.to)) != sim.kit.book.root(art) or has_more(sim, sim.kit.book.art(l.to))):
			return l
	return null


## Whether there is a stage left of what he learnt.
func has_more(sim: ArtsSim, next: Art) -> bool:
	var root := sim.kit.book.root(art)
	return next.closes or root.stages.is_empty() or stage < root.stages[sim.kit.grade(root.id) - 1]


func _met(sim: ArtsSim, l: ArtLink) -> bool:
	match l.when:
		ArtLink.When.HIT:
			return hits > 0 or sim.instinct > 0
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
	if tick == art.becomes and art.becomes > 0:
		sim.changes_over()
	if tick <= art.tracks:
		sim.turn_to_aim()
	for w: Vector2i in art.breaths:
		if tick == w.x:
			sim.looks_again()
		if tick >= w.x and tick <= w.y:
			sim.turn_to_aim()
	if art.ultimate and tick == art.blows[0].first:   # until here it has cost him nothing
		sim.spends_gauge()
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
		_fits[s] = s.fitted(sim.gap_ahead(s.aims + s.metres * s.fits.y + 0.6)) if s.side == 0.0 else 1.0
	much *= _fits[s]
	if art.next_prey:
		much *= sim.gathers_in()
	if s.gap >= 0.0 and s.side == 0.0:
		much = minf(much, maxf(0.0, sim.gap_ahead(s.gap + much + 0.6) - s.gap))
	if much <= 0.001:
		_stands = Vector3.INF
		return
	sim.advance(much, s.side)
	# From tick to tick, not within one: a wall pushes a long body back, and getting that back is no headway.
	var on := (sim.pos - _stands).dot(sim.action_face.rotated(Vector3.UP, deg_to_rad(s.side))) if _stands.is_finite() else much
	_stands = sim.pos
	_held = _held + 1 if on < much * 0.45 else 0
	stopped = _held >= 3 and s.side == 0.0 and sim.stone_ahead() or _held >= 10   # stone beside him holds him for a moment too, and lets him go


func _strike(sim: ArtsSim, b: ArtBlow, i: int) -> void:
	var now := 0
	var them := sim.reached(b, tick)
	if b.most > 0:
		them.sort_custom(func(one: ValeSim.Dead, other: ValeSim.Dead) -> bool: return sim.comes_first(one, other))
	for f: ValeSim.Dead in them:
		if _struck[i].has(f.id) or b.most > 0 and _struck[i].size() >= b.most:
			continue
		_struck[i][f.id] = true
		now += 1
		sim.land(b, f)
	hits += now
	if now > 0 and _struck[i].size() == now:
		sim.gains(b)
	if tick == b.first and b.shape != ArtBlow.Shape.WAVE:
		sim.scrape(b)
	if tick == b.first or now > 0:
		sim.tell_blow(b, i, now, _struck[i].size() == now)
