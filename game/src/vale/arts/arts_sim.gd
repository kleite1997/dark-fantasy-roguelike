class_name ArtsSim
extends ReeveSim
## The Reeve with arts on top of the blows he always had. Holds what he knows (ArtKit) and what he is doing (ArtRunner), and is
## the only door between them and the world: the runner moves, looks and strikes through the functions below.
## An art is not on a timer. Used, it is blunt: it comes back when enough of his own blows have landed, or after a long while.
## In one chain each art fits once, so no chain feeds itself. Numbers estimated by hand.

const ART: String = "art"
const TURNS: float = 0.075          # radians a tick he can still turn while he winds up
const SHAFT_AT: float = 1.0         # as ReeveSim.POINTS

var kit: ArtKit = ArtKit.new()
var doing: ArtRunner = ArtRunner.new()
var blunt: Dictionary[StringName, Vector2i] = {}   # art -> blows still to land, ticks still to wait
var _slot: int = 0                                 # the button he wants
var _stick: Vector2
var _whet_t: int = -1


func step(stick: Vector2, cmds: Array) -> void:
	_stick = stick
	super(stick, cmds)
	if action != ART and doing.busy():
		doing.stop()


func _command(c: Dictionary) -> void:
	match c.get("do", ""):
		"art1", "art2", "art3":
			if not held_by_turn():
				_want = ART
				_want_t = 14
				_slot = int(str(c["do"]).right(1)) - 1
		"learn":
			if phase == "rest":
				tree.embers -= kit.learn(StringName(str(c.get("id", ""))), tree.embers)
		"unlearn":
			if phase == "rest":
				tree.embers += kit.unlearn()
				blunt.clear()
		"wear":
			if phase == "rest":
				kit.wear(StringName(str(c.get("id", ""))), bool(c.get("beast", false)), int(c.get("slot", 0)))
		_:
			super(c)


func _own() -> Array:
	return super() + [ART]


func _fill() -> void:
	super()
	if doing != null:
		doing.stop()
		blunt.clear()


func _length() -> Array[Vector2]:
	if action == ART and beast and doing.busy():
		return ON_FOURS if doing.art.four else UPRIGHT
	return super()


# --- beginning and following ------------------------------------------------------------------------------

## Why the art on that button cannot be used now, or "".
func why_not(one: Art) -> String:
	if one == null:
		return "empty"
	if not one.fits(beast):
		return "form"
	if blunt.has(one.id):
		return "blunt"
	if stamina <= 0.0:
		return "stamina"
	if one.on_ground and not on_ground:
		return "air"
	return ""


func _wants(stick: Vector2) -> void:
	if _want == ART:
		if _begin_art():
			_want = ""
	elif action == ART and doing.busy() and (_want == "dash" and doing.may_dodge() and dash_wait <= 0 and stamina > 0.0):
		action = ""
	super(stick)


func _swing_at(heavy: bool, stick: Vector2) -> bool:
	if action == ART:
		if not doing.busy() or not doing.may_strike() or stamina <= 0.0:
			return false
		action = ""
	return super(heavy, stick)


func _begin_art() -> bool:
	if busy() or dash_t > 3 or heal_t > 0 or phase != "run":
		return false
	var one := kit.at(beast, _slot)
	if one == null:
		return true   # nothing there: do not keep asking
	if action == ART and doing.busy():
		var same := kit.book.root(doing.art) == one
		var l := doing.open_link(self, one.id, ArtLink.By.SAME if same else ArtLink.By.OTHER)
		if l != null and (same or why_not(one) == "" and one.id not in doing.chain):
			_enter(kit.book.art(l.to), l.enters)
			return true
		if same or not doing.may_strike() or one.id in doing.chain:
			return false
	elif action != "" and not (_swinging() and action_t >= int(_blow_spec()["next"])):
		return false
	if why_not(one) != "":
		return false
	if action != ART:
		doing.stop()
	_enter(one, 0)
	return true


func _enter(next: Art, enters: int) -> void:
	var root := kit.book.root(next).id
	if root not in doing.chain:
		doing.chain.append(root)
		blunt[root] = Vector2i(next.whet, next.tires)
	if doing.art == null or next.form != Art.Form.BEAST or not doing.art.four:   # out of a gallop he goes on the way he was going
		action_face = _aim(_stick)
	facing = action_face
	forked = beast and not next.four
	combo = 0
	stuck = null
	snared = null
	doing.begin(next, enters)
	_start(ART, next.length, next.blows[0].first if not next.blows.is_empty() else 0)
	action_t = enters
	_spend(next.stamina)
	events.append({"e": "art", "id": next.id, "pos": pos, "dir": action_face, "link": doing.link()})


func _act() -> void:
	super()
	if action != ART or not doing.busy():
		return
	doing.run(self)
	if action != ART:   # someone died of it, or the world ended
		return
	var l := doing.open_link(self, &"", ArtLink.By.ITSELF)
	if l != null:
		_enter(kit.book.art(l.to), l.enters)


func _breathe() -> void:
	super()
	for id: StringName in blunt.keys():
		blunt[id] -= Vector2i(0, 1)
		if blunt[id].y <= 0 or blunt[id].x <= 0:
			blunt.erase(id)


## His own blows sharpen the arts again: one for each blow that lands, however many it hits.
func _strike(f: Foe, dmg: float, push: Vector3, source: String) -> void:
	if action != ART and GAUGE.has(source) and not f.dead and _whet_t != t:
		_whet_t = t
		for id: StringName in blunt:
			blunt[id] -= Vector2i(1, 0)
	super(f, dmg, push, source)


## Some arts are not broken off by a small blow. It still hurts.
func _hurt(amount: float, from: Vector3, source: String) -> bool:
	var firm := action == ART and doing.holds(amount) and _grade() >= doing.art.firm_grade
	var at := action_t
	var ends := action_len
	var lands := action_hit
	if not super(amount, from, source):
		return false
	if firm and phase == "run":
		action = ART
		action_t = at
		action_len = ends
		action_hit = lands
		hurt_t = 5
	return true


## The grade of what he is doing.
func _grade() -> int:
	return kit.grade(kit.book.root(doing.art).id)


# --- what the runner may do ----------------------------------------------------------------------------------

func turn_to_aim() -> void:
	var want := _aim(_stick)
	var off := action_face.signed_angle_to(want, Vector3.UP)
	action_face = action_face.rotated(Vector3.UP, clampf(off, -TURNS, TURNS)).normalized()
	facing = action_face


## Moves him on the way he faces; returns how far he got.
func advance(metres: float) -> float:
	var was := pos
	_carry_him(action_face * metres)
	return _flat(was, pos)


## Metres to the near side of the first one ahead, INF if there is none within `far`.
func gap_ahead(far: float) -> float:
	var least := INF
	for f: Foe in struck(pos, far + 1.7):
		var d := _flat(f.pos, pos) - f.radius
		if d < least and (_ahead(f) < 0.7 or d < 0.4):
			least = d
	return least


func broken_within(far: float) -> int:
	return struck(pos, far).filter(func(f: Foe) -> bool: return (f as Dead).state == "broken").size()


## Everyone the iron of this blow has got to by this tick, with no stone between.
func reached(b: ArtBlow, tick: int) -> Array[Dead]:
	var out: Array[Dead] = []
	var from := pos + action_face * b.ahead
	if b.ahead > 0.0 and b.through_stone == "":
		var open := vale().stopped_at(pos, from)
		from = pos + action_face * (b.ahead if open >= 1.0 else maxf(0.0, b.ahead * open - 0.3))   # on his side of the stone
	var far: float = b.reach * (_reach() if b.shape != ArtBlow.Shape.WAVE else stats["area"])
	for f: Foe in around(from, far + 1.7):
		var d := _flat(f.pos, from) - f.radius
		if absf(f.pos.y - from.y) > (1.4 if b.shape == ArtBlow.Shape.WAVE else 2.8):
			continue
		var on := true
		match b.shape:
			ArtBlow.Shape.LINE:
				var to := (f.pos - pos).slide(Vector3.UP)
				var along := to.dot(action_face)
				on = along > -0.3 and (to - action_face * along).length() < b.half_width + f.radius and b.passed(tick, (along - f.radius) * b.reach / far, 0.0, 0.0)
			ArtBlow.Shape.SWEEP:
				var off := rad_to_deg(action_face.signed_angle_to(_dir_to(f), Vector3.UP))
				var slack := rad_to_deg(asin(clampf(f.radius / maxf(f.radius, _flat(f.pos, pos)), 0.0, 0.9)))
				on = b.passed(tick, d * b.reach / far, off, slack) or d < 0.1 and tick >= (b.first + b.last) / 2
			_:
				on = b.passed(tick, d * b.reach / far, 0.0, 0.0)
		if on and (b.through_stone != "" or _reaches(from, f)):
			out.append(f as Dead)
	return out


## One of them, hit. The Hound that stirs in the man and the heat of the wolf count as in any other blow.
func land(b: ArtBlow, f: Dead) -> void:
	var dir := _dir_to(f) if b.shape != ArtBlow.Shape.LINE else action_face
	var by := Vector3.ONE
	if b.points_only and not beast and _flat(f.pos, pos) - f.radius < SHAFT_AT:
		by = SHAFT
	elif not beast:
		stir = minf(1.0, stir + 0.08)
	scent[f.id] = mini(MOST, int(scent.get(f.id, 0)) + 1)
	var much := b.damage * by.x * (_firm() if not beast else 1.0 + 0.5 * heat)
	if f.state == "idle":
		much *= float(rules["player"]["ambush"])
	if f.state == "broken" and _grade() >= b.broken_grade:
		much *= b.to_broken
	var winding := f.state == "windup"
	if winding and f.mass <= b.stops_mass:
		_to(f, "hunt")
		f.windup = 0
		f.wait = maxi(f.wait, 40)
		zones = zones.filter(func(z: Dictionary) -> bool: return z["foe"] != f)
		events.append({"e": "broke_off", "pos": f.pos, "kind": f.kind})
	_strike(f, much, dir * b.push * by.y + Vector3.UP * (b.lift if _grade() >= b.lift_grade else 0.0), "heavy" if b.weight > 1 else "light")
	_shake(f, b.poise * by.z * (b.to_winding if winding else 1.0))
	if beast:
		_warm(0.10)


## Sparks where the iron meets stone.
func scrape(b: ArtBlow) -> void:
	_scrape(b.reach, deg_to_rad(minf(90.0, absf(b.to_deg - b.from_deg) * 0.5)) if b.shape == ArtBlow.Shape.SWEEP else 0.0)


## How much of a thrust there is room for, 0 to 1. The body draws the pole in by the rest.
func room(metres: float) -> float:
	return vale().stopped_at(pos, pos + action_face * metres)


func tell_blow(b: ArtBlow, which: int, now: int, first: bool) -> void:
	events.append({"e": "art_blow", "id": doing.art.id, "blow": b, "which": which, "pos": pos, "dir": action_face, "n": now, "hit": now > 0, "first": first and now > 0, "opens": doing.tick == b.first})


# --- kept ------------------------------------------------------------------------------------------------------

func keep() -> Dictionary:
	var d := super()
	d["arts"] = kit.keep()
	return d


## A world saved before there were arts opens as it was, with none learnt.
func recall(d: Dictionary) -> void:
	kit.recall(d.get("arts", {}))
	super(d)


func state_string() -> String:
	return super() + " art=%s:%d" % [doing.art.id if doing.busy() else &"-", doing.tick]
