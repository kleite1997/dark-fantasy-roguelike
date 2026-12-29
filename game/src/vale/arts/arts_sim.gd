class_name ArtsSim
extends ReeveSim
## The Reeve with arts on top of the blows he always had. Holds what he knows (ArtKit) and what he is doing (ArtRunner), and is
## the only door between them and the world: the runner moves, looks and strikes through the functions below.
## An art is not on a timer. Used, it is blunt: it comes back when enough of his own blows have landed, or after a long while.
## In one chain each art fits once, so no chain feeds itself. Numbers estimated by hand.

const ART: String = "art"
const FALLS_ON: Array[Vector2] = [Vector2(1.0, 0.35)]   # the wolf throws all of itself into an art, further than into a blow
const FALLS: float = 24.0           # metres a second, each second, on whoever was thrown up
const LIFTS: float = 1.6            # nobody heavier leaves the ground
const WIDE: float = 1.7             # radians to each side of him that still count as before him
const PRESSES: Vector2i = Vector2i(4, 90)   # so many blows landed, none later than so long after the last, wake the instinct
const INSTINCT: Vector2i = Vector2i(120, 600)   # it lasts so long after each blow that lands, and so long at the most
const CALM: int = 300              # and does not wake again for so long
const SHAKES_OFF: float = 18.0     # blows weaker than this do not reach him in it; one of `WAKES` ends it
const WAKES: float = 26.0
const BORROWS: int = 480            # ticks that a body lasts which the hour does not give him
const ROOM: float = 0.25           # metres he may be off the place where the wolf fits; more, and nothing begins
const ECHOES: Vector2i = Vector2i(300, 120)   # the Echo's ticks after he is a man again, and more for each claw that meets someone
const KNOWS: int = 420             # ticks that someone struck by one body is remembered, for the other
const DEBT: int = 300              # the Last Fragment: ticks to bring someone down
const SHAFT_AT: float = 1.0         # as ReeveSim.POINTS

var kit: ArtKit = ArtKit.new()
var doing: ArtRunner = ArtRunner.new()
var guard: Guard:                                  # made when first asked for: the world is filled before his own parts are there
	get:
		if guard == null:
			guard = Guard.new(rules["player"]["guard"])
		return guard
var ways: ComboWays = ComboWays.new()
## Which Last Sin: "" the one in the game, or one of those shown to Keanu for him to choose: a, b, c, d, e. None is in the game until he has.
static var sin: String = _asked()
var vigil: Vigil:
	get:
		if vigil == null:
			vigil = Vigil.new(rules["vigil"])
		return vigil
var second: BrokenSecond:
	get:
		if second == null:
			second = BrokenSecond.new(rules["second"])
		return second
var met: bool = false              # what he is doing has struck someone
var dodged_ago: int = 999          # ticks since a dodge ended, since one was made at the last moment, since he has this body
var slipped_ago: int = 999
var changed_ago: int = 999
var _slips: int = 0
var instinct: int = 0              # ticks of Carnivore's Instinct left
var _instinct_t: int = 0           # how long it has lasted; below 0: how long until it can wake
var _pressed: Vector2i = Vector2i.ZERO   # blows landed one after another, ticks until they are forgotten
var borrowed: int = 0              # ticks left of a body the hour does not give him
var echo: int = 0                  # ticks in which there is still something of the wolf in the man
var fragment: bool = true          # the Last Fragment has not been used since he last rested
var debt: int = 0                  # ticks he has to bring someone down
var knows: Dictionary[int, Vector2i] = {}   # foe id -> until which tick the man and the wolf have struck him
var _kept: int = 0                 # how far he was in his blows when the change began
var blunt: Dictionary[StringName, Vector2i] = {}   # art -> blows still to land, ticks still to wait
var _slot: int = 0                                 # the button he wants
var _stick: Vector2
var _way: Vector3                  # where he looked, or pushed, as this art began
var busy_on: Dead                                     # who he is busy with, for arts that keep their face on one
var _whet_t: int = -1
var _whetted: bool = false           # the blow he is in has sharpened them already
var _bound: Vector3 = Vector3.ZERO    # an art that goes one way and no other
var flung: Dictionary[int, Vector2] = {}   # foe id -> metres off the ground, metres a second


## Who has been thrown up is on the ground for everything the world does, walls above all, and in the air for what comes after.
func _set_down() -> void:
	for f: Foe in foes:
		if flung.has(f.id):
			f.pos.y -= flung[f.id].x


func _throw_up() -> void:
	if flung.is_empty():
		return
	var still: Dictionary[int, Vector2] = {}
	for f: Foe in foes:
		if not flung.has(f.id) or f.dead:
			continue
		var was := flung[f.id].x
		if is_held(f.pos):   # what holds everything holds him up there too
			still[f.id] = flung[f.id]
			f.prev.y += was
			f.pos.y += was
			continue
		var high := was + flung[f.id].y / 60.0
		f.prev.y += was
		if high > 0.0:
			still[f.id] = Vector2(high, flung[f.id].y - FALLS / 60.0)
			f.pos.y += high
	flung = still


func step(stick: Vector2, cmds: Array) -> void:
	_stick = stick
	_set_down()
	super(stick, cmds)
	_throw_up()
	if action != ART and doing.busy():
		doing.stop()
	if sin == "e":
		if phase == "dead":
			second.falls(self)
	elif sin != "":
		_keeps_watch()


func _command(c: Dictionary) -> void:
	match c.get("do", ""):
		"art1", "art2", "art3":
			var slot := int(str(c["do"]).right(1)) - 1
			if not held_by_turn() and kit.at(beast, slot) != null:   # an empty button must not take the place of a blow he asked for
				_want = ART
				_want_t = 14
				_slot = slot
		"guard":
			if not beast:
				guard.press(bool(c.get("late", false)))
			elif not c.get("late", false) and not held_by_turn():
				_want = "guard"
				_want_t = 8
		"change":
			if not held_by_turn():
				_want = "change"
				_want_t = 14
		"unguard":
			guard.release()
		"ultimate" when _worn(ArtKit.SLOTS) != null:   # the one he has learnt, in the place of the Last Rite
			if not held_by_turn() and (_full() or vigil.open()):
				_want = ART
				_want_t = 14
				_slot = ArtKit.SLOTS
		"ultimate":
			if action not in Guard.DOES or guard.lets_go(self):
				super(c)
		"jump":
			if action in Guard.DOES:
				return
			if action != ART or not doing.busy() or not doing.art.on_ground or doing.may_strike():
				super(c)
		"learn":
			if phase == "rest":
				tree.embers -= kit.learn(StringName(str(c.get("id", ""))), tree.embers)
		"buy":
			pass   # there is nothing left to buy in the old tree: the three paths are in its place
		"unlearn", "refund":
			if phase == "rest":
				tree.embers += kit.unlearn()
				blunt.clear()
		"wear":
			if phase == "rest":
				kit.wear(StringName(str(c.get("id", ""))), bool(c.get("beast", false)), int(c.get("slot", 0)))
		_:
			super(c)


func _own() -> Array:
	return super() + [ART] + Guard.DOES


func _fill() -> void:
	super()
	guard.forget()
	if sin != "":
		vigil.end(self)   # rested, or on his way somewhere: it is behind him
		second.forget()
	met = false
	dodged_ago = 999
	slipped_ago = 999
	changed_ago = 999
	if doing != null:
		doing.stop()
		blunt.clear()
		flung.clear()
		busy_on = null
		instinct = 0
		_instinct_t = 0
		_pressed = Vector2i.ZERO
	borrowed = 0
	echo = 0
	debt = 0
	fragment = true
	knows.clear()


func _length() -> Array[Vector2]:
	if action == ART and doing.busy():
		if not beast:
			return LEANS
		return ON_FOURS if doing.art.four else FALLS_ON if not doing.art.blows.is_empty() else LUNGES
	return super()


# --- beginning and following ------------------------------------------------------------------------------

## Why the art on that button cannot be used now, or "".
func why_not(one: Art) -> String:
	if one == null:
		return "empty"
	if not one.fits(beast):
		return "form"
	if one.ultimate:
		return "gauge" if not _full() and one.id != &"last_sin_sentence" else "air" if one.on_ground and not on_ground else ""
	if blunt.has(one.id):
		return "blunt"
	if stamina <= 0.0:
		return "stamina"
	if one.on_ground and not on_ground:
		return "air"
	return ""


## What is on that button now. In the vigil of the Last Sin the ultimate's is its last stroke.
func _worn(slot: int) -> Art:
	var one := kit.at(beast, slot)
	if sin == "" or slot != ArtKit.SLOTS:
		return one
	if vigil.open():
		return kit.book.art(&"last_sin_sentence")
	return kit.book.art(StringName("last_sin_" + sin)) if one != null and one.id == &"last_sin" else one


## Every stroke of his in the vigil stays where he made it, whether it met anyone or not.
func _keeps_watch() -> void:
	for e: Dictionary in events.duplicate():
		if e["e"] == "art_blow" and e["opens"] and doing.busy() and doing.art.vigil > 0 or vigil.open() and e["e"] == "art_blow" and e["opens"] and not (e["blow"] as ArtBlow).shape == ArtBlow.Shape.WAVE and not doing.art.ultimate:
			vigil.keep(self, e["pos"], e["dir"], e["blow"], String(doing.art.pose))
		elif vigil.open() and e["e"] == "reaved":
			vigil.keep(self, e["pos"], e["dir"], _as_blow(e["r"], int(e["combo"])), ["reave_a", "reave_b", "reave_c"][clampi(int(e["combo"]) - 1, 0, 2)])
		elif vigil.open() and e["e"] == "hewn":
			vigil.keep(self, e["pos"], e["dir"], _as_blow(float(vigil.spec["crack"]), 0), "hew")
		elif e["e"] == "dead":
			vigil.end(self)
	vigil.tick(self)


## An ordinary stroke of the wolf's as an arc that can be made again: from the side it came from to the side it went.
func _as_blow(reach: float, nth: int) -> ArtBlow:
	var b := ArtBlow.new()
	b.first = 0
	b.last = 4
	b.reach = reach
	if nth == 0:
		b.shape = ArtBlow.Shape.LINE
		b.half_width = SPLIT.y
	else:
		var half: float = 40.0 if nth == 3 else float(REAVE["arc"]) * 0.5
		b.from_deg = half if nth == 2 else -half
		b.to_deg = -b.from_deg
	return b


func _full() -> bool:
	return gauge >= float(rules["ultimate"]["gauge"])


## The first blow of an ultimate goes: only now is it paid for. Who is stopped before that has lost nothing but time.
func spends_gauge() -> void:
	if sin == "e" and second.holds() and doing.art.id != BrokenSecond.FIRST:   # it is all one
		return
	gauge = 0.0
	events.append({"e": "spent", "id": doing.art.id, "pos": pos})


## An ultimate does not fill the next one.
func _charge(much: float) -> void:
	if not (action == ART and doing.busy() and doing.art.ultimate) and not (sin != "" and vigil.open()):
		super(much)


func _wants(stick: Vector2) -> void:
	if _want == ART:
		if _begin_art():
			_want = ""
	elif _want in ["dash", "guard", "change"] and _by_a_way(_want):
		_want = ""
	elif action == ART and doing.busy() and (_want == "dash" and doing.may_dodge() and dash_wait <= 0 and stamina > 0.0):
		action = ""
	elif _want == "dash" and action in Guard.DOES and guard.lets_go(self) and dash_wait <= 0 and stamina > 0.0:
		action = ""
	super(stick)


func _swing_at(heavy: bool, stick: Vector2) -> bool:
	if _by_a_way("heavy" if heavy else "light"):
		return true
	if action == ART:
		if not doing.busy() or not doing.may_strike() or stamina <= 0.0:
			return false
		if doing.art.becomes > 0 and kit.grade(&"flesh_memory") > 0:   # the other body goes on where this one was
			combo = _kept
			combo_t = 60
		action = ""
	var what := guard.answer(self, heavy)
	if what != "":
		guard.begin(self, what)
		return true
	if action in Guard.DOES:
		if not guard.lets_go(self) or stamina <= 0.0:
			return false
		action = ""
	return super(heavy, stick)


## Behind the shaft he goes slowly, and always with his face to them.
func _move(stick: Vector2) -> void:
	if not guard.covers(self):
		super(stick)
		return
	super(stick * guard.n("walk"))
	facing = guard.face


func _meets(f: Dead) -> bool:
	return guard.meets(self, f)


## The arts that are made for whoever hides behind something, and the ultimates.
func _pierces() -> bool:
	return action == ART and doing.busy() and (doing.art.ultimate or String(doing.art.id) in rules["minds"]["pierce"])


## Hurt behind his guard: it costs him life, but he does not let go for it.
func _bleed(amount: float, from: Vector3, source: String) -> void:
	var safe := iframes
	var goes := vel
	if _hurt(amount, from, source) and phase == "run":
		iframes = maxi(safe, iframes if iframes > int(rules["player"]["hurt_iframes"]) else 0)   # Last Breath gives more than a wound does
		vel = goes
		hurt_t = 0


func _begin_art() -> bool:
	if busy() or dash_t > 3 or heal_t > 0 or phase != "run":
		return false
	var one := _worn(_slot)
	if one == null:
		return true   # nothing there: do not keep asking
	if _by_a_way("art"):
		return true
	if action == ART and doing.busy():
		var same := kit.book.root(doing.art) == one
		var l := doing.open_link(self, one.id, ArtLink.By.SAME if same else ArtLink.By.OTHER)
		if l != null and (same or why_not(one) == "" and one.id not in doing.chain):
			_enter(kit.book.art(l.to), l.enters)
			return true
		if same or not doing.may_strike() or one.id in doing.chain:
			return false
	elif action != "" and not (_swinging() and action_t >= int(_blow_spec()["next"])) and not guard.lets_go(self):
		return false
	if why_not(one) != "":
		return false
	if one.becomes > 0 and not beast and not _fits_here():
		return true   # told once, and nothing is spent
	if action != ART:
		doing.stop()
	_enter(one, 0)
	return true


## Takes the way that is open for this button (ComboWays), if it may be taken.
func _by_a_way(button: String) -> bool:
	if busy() or dash_t > 3 or heal_t > 0 or phase != "run":
		return false
	var way := ways.open(self, button)
	if way.is_empty():
		return false
	if (way["to"] as Art).becomes > 0 and not beast and not _fits_here():
		_want = ""   # told once
		return false
	var root := kit.book.root(way["to"])
	if _goes_on(root):   # a further stage of what he is doing: what it asks is breath, and that there are stages left
		if stamina <= 0.0 or not doing.has_more(self, way["to"]):
			return false
	elif why_not(root) != "" or root.id in doing.chain:
		return false
	if action != ART:
		doing.stop()
	busy_on = way.get("foe", guard.foe if guard.opening > 0 else null)
	var had := stamina
	_enter(way["to"], way["enters"])
	if way["beat"]:   # in time: it costs him nothing
		stamina = had
		events.append({"e": "beat", "pos": pos, "stage": doing.stage})
	return true


## The nearest one in reach of a run who is not `last`; him again if there is nobody else.
func _another(last: Dead) -> Dead:
	var best: Dead = null
	for f: Foe in struck(pos, 12.0):
		if f != last and (f as Dead).state not in ["idle", "home"] and absf(f.pos.y - pos.y) < 2.8 and (best == null or _flat(f.pos, pos) < _flat(best.pos, pos)):
			best = f as Dead
	return best if best != null else last


func _goes_on(root: Art) -> bool:
	return action == ART and doing.busy() and not root.stages.is_empty() and kit.book.root(doing.art) == root


## The nearest one before him who is so: "broken" or "open" (broken, parried, or getting over a blow of his own).
func foe_so(how: String, near: float) -> Dead:
	var is_so: Array = {"broken": ["broken"], "open": ["broken", "parried", "recover"]}[how]
	var best: Dead = null
	for f: Foe in struck(pos, near + 1.7):
		if (f as Dead).state in is_so and _flat(f.pos, pos) - f.radius <= near and absf(f.pos.y - pos.y) < 1.4 and _ahead(f) < 1.3 and (best == null or _flat(f.pos, pos) < _flat(best.pos, pos)):
			best = f as Dead
	return best


## Where a blow does not take everyone: the one he is busy with, then the nearest.
func comes_first(one: Dead, other: Dead) -> bool:
	return one == busy_on if (one == busy_on) != (other == busy_on) else _flat(one.pos, pos) < _flat(other.pos, pos)


func _start(anim: String, length: int, hit_at: int) -> void:
	met = false
	_whetted = false
	super(anim, length, hit_at)


func become(p_beast: bool) -> void:
	if p_beast != beast:
		changed_ago = 0
		if not p_beast and kit.grade(&"echo_of_the_beast") > 0:
			echo = ECHOES.x
	super(p_beast)


# --- the other body ------------------------------------------------------------------------------------------

## The hour says which body he has. One he has called holds for a while against it.
func wants_beast() -> bool:
	return beast if borrowed > 0 else super()


## Whether the wolf could stand up where he is now. If not, nothing begins and nothing is spent.
func _fits_here(tells: bool = true) -> bool:
	var at := room_near()
	if at != Vector3.INF and _flat(at, pos) < ROOM:
		return true
	if tells:
		events.append({"e": "cramped", "pos": pos})
	return false


## In the middle of an art: from this tick on it is the other one who does it.
func changes_over() -> void:
	var to := not beast
	var holds := kit.grade(&"flesh_memory") > 1
	var open := guard.foe if holds and guard.opening > 0 else null
	var slipped := slipped_ago
	borrowed = 0 if to == is_night() else BORROWS
	become(to)
	forked = beast and not doing.art.four
	if holds:   # who stood open to the one stands open to the other
		slipped_ago = mini(slipped, 0 if slipped < 40 else slipped)
		if open != null and open.state == "parried":
			open.stays += 30
	events.append({"e": "other_body", "pos": pos, "beast": beast})


func _pass_time() -> void:
	super()
	echo = maxi(0, echo - 1)
	if debt > 0:
		debt -= 1
		if debt == 0 and phase == "run":   # nobody fell: what had been put off happens
			iframes = 0
			_pays()
	if borrowed <= 0:
		return
	if beast == is_night():   # the hour has come round to him
		borrowed = 0
		return
	borrowed = maxi(1, borrowed - 1)
	if borrowed == 1 and _may_be_taken():
		borrowed = 0
		_enter(kit.book.art(&"taken_back_man" if beast else &"taken_back_wolf"), 0, false)


## It does not tear him out of a blow; it waits for the end of one.
func _may_be_taken() -> bool:
	if phase != "run" or busy() or dash_t > 0 or heal_t > 0 or not on_ground or turn_t > 0:
		return false
	if not (action == "" or action == ART and doing.busy() and doing.may_strike() or _swinging() and action_t >= int(_blow_spec()["next"])):
		return false
	return beast or t % 12 == 0 and _fits_here(false)   # he asks again and again; he is not told each time


func _pays() -> void:
	hp = 0.0
	phase = "dead"
	events.append({"e": "dead", "pos": pos})
	_down_t = 0
	action = ""
	doing.stop()
	zones.clear()
	_drop()


## A blow that would have ended him: once between two rests the other body takes it, and then it wants someone in his place.
func _last_fragment(from: Vector3) -> void:
	fragment = false
	debt = DEBT
	hp = 1.0
	hurt_t = 0
	events.append({"e": "fragment", "pos": pos})
	var next := kit.book.art(&"taken_back_man" if beast else &"taken_back_wolf")
	if kit.grade(&"last_fragment") > 1:   # and it strikes back
		next = kit.book.art(&"metamorphosis_man" if beast else &"offensive_metamorphosis")
	if beast or _fits_here():
		_enter(next, 0, false)
		if not next.blows.is_empty() and _flat(from, pos) > 0.1:   # at the one who did it, wherever the stick points
			_bound = (from - pos).slide(Vector3.UP).normalized()
			_way = _bound
			action_face = _bound
			facing = _bound


## Which bodies have struck him lately: x the man, y the wolf.
func known_by_both(f: Dead) -> bool:
	var by: Vector2i = knows.get(f.id, Vector2i.ZERO)
	return by.x > t and by.y > t


## Convergence: whoever both of them have struck has no stance left against the blow in which the one becomes the other.
func _converges(f: Dead) -> void:
	knows.erase(f.id)
	if f.dead:
		return
	events.append({"e": "converged", "pos": f.pos, "id": f.id})
	_shake(f, f.poise + 1.0)
	blunt.erase(&"offensive_metamorphosis")
	if kit.grade(&"convergence") > 1:
		for id: StringName in blunt.keys():
			if id not in doing.chain:
				blunt.erase(id)


## `asked`: he did it himself. What the hour or a last blow does with him blunts nothing.
func _enter(next: Art, enters: int, asked: bool = true) -> void:
	var whole := kit.book.root(next)
	var root := whole.id
	_bound = Vector3.ZERO
	var goes_on := _goes_on(kit.book.root(next))
	if root not in doing.chain:
		doing.chain.append(root)
		if asked and not whole.ultimate and not whole.passive:   # a part costs what the whole costs
			blunt[root] = Vector2i(whole.whet, whole.tires)
	if next.next_prey:
		busy_on = _another(busy_on)
	_way = stick_to_world(_stick).normalized() if _stick.length() > 0.2 and not (next.keeps_face and action == ART) else facing
	if doing.art == null or next.form != Art.Form.BEAST or not doing.art.four:   # out of a gallop he goes on the way he was going
		var middle := _middle(4.6) if next.gathers else Vector3.ZERO
		action_face = middle if middle != Vector3.ZERO else _busy_with(next)
	facing = action_face
	forked = beast and not next.four
	if next.becomes > 0:
		_kept = combo
	combo = 0
	stuck = null
	snared = null
	doing.begin(next, enters, goes_on)
	if next.lingers > 0 and _grade() >= next.linger_grade and guard.opening > 0:
		guard.linger(next.lingers)
	_start(ART, next.length, next.blows[0].first if not next.blows.is_empty() else 0)
	action_t = enters
	_spend(next.stamina)
	events.append({"e": "art", "id": next.id, "pos": pos, "dir": action_face, "link": doing.link()})


func _act() -> void:
	super()
	guard.act(self)
	_does()
	if sin == "e":
		second.tick(self)


func _does() -> void:
	if action != ART or not doing.busy():
		return
	if sin == "e" and second.carries(self):   # still on his way there: the body keeps what it is in the middle of
		action_t -= 1
		return
	doing.run(self)
	if doing.busy() and doing.art.vigil > 0 and doing.tick == doing.art.vigil:
		vigil.begin(self)
	if action != ART:   # someone died of it, or the world ended
		return
	if not kit.book.root(doing.art).stages.is_empty() and ways.beat_begins(self):
		events.append({"e": "in_time", "pos": pos})
	var l := doing.open_link(self, &"", ArtLink.By.ITSELF)
	if l != null:
		if l.when == ArtLink.When.STOPPED:   # whatever of him gets there first strikes sparks from it
			_scrape(1.6, 0.0)
		_enter(kit.book.art(l.to), l.enters)


func _breathe() -> void:
	guard.tick(self)
	_hunts()
	dodged_ago = 0 if dash_t > 0 else mini(dodged_ago + 1, 999)
	slipped_ago = 0 if perfects > _slips else mini(slipped_ago + 1, 999)
	_slips = perfects
	changed_ago = 0 if held_by_turn() else mini(changed_ago + 1, 999)
	var had := stamina
	super()
	if guard.covers(self) and stamina > had:   # holding it up is work
		stamina = had + (stamina - had) * guard.n("regen")
	for id: StringName in blunt.keys():
		blunt[id] -= Vector2i(0, 1)
		if blunt[id].y <= 0 or blunt[id].x <= 0:
			blunt.erase(id)


## His own blows sharpen the arts again: one for each blow that lands, however many it hits.
func _strike(f: Foe, dmg: float, push: Vector3, source: String) -> void:
	met = met or action != "" and GAUGE.has(source)
	if action != ART and GAUGE.has(source) and not f.dead and _whet_t != t and not (action != "" and _whetted):   # a wide one lands over several ticks
		_whet_t = t
		_whetted = action != ""
		for id: StringName in blunt:
			blunt[id] -= Vector2i(1, 0)
	var lived := not f.dead
	super(f, dmg, push, source)
	if lived and f.dead:   # whoever falls by him falls in his place, whatever it was that did it
		debt = 0
	if GAUGE.has(source) and lived and not (action == ART and doing.busy() and doing.art.ultimate):   # an ultimate cannot itself make ready what Convergence asks for
		var by: Vector2i = knows.get(f.id, Vector2i.ZERO)
		knows[f.id] = Vector2i(by.x, t + KNOWS) if beast else Vector2i(t + KNOWS, by.y)
		if f.dead:
			knows.erase(f.id)
	if beast and GAUGE.has(source) and lived:
		_presses(f.dead)


## Carnivore's Instinct: who goes on landing blows as the wolf stops thinking. What he misses no longer ends what he began, and
## small blows do not turn him. It feeds on nothing but the next blow that lands, and one hard blow brings him back.
func _presses(killed: bool) -> void:
	if kit.grade(&"carnivores_instinct") < 1:
		return
	if instinct > 0:
		instinct = INSTINCT.x
		if killed and kit.grade(&"carnivores_instinct") > 1:   # the kill gives him back what he had used
			for id: StringName in blunt.keys():
				if id not in doing.chain:
					blunt.erase(id)
		return
	if _pressed.y < PRESSES.y - 2:   # one swing through many of them is one blow
		_pressed.x += 1
	_pressed.y = PRESSES.y
	if _pressed.x >= PRESSES.x and _instinct_t >= 0:
		instinct = INSTINCT.x
		_instinct_t = 0
		events.append({"e": "instinct", "pos": pos, "on": true})


func _hunts() -> void:
	_pressed.y = maxi(0, _pressed.y - 1)
	if _pressed.y == 0:
		_pressed.x = 0
	if instinct <= 0:
		_instinct_t = mini(_instinct_t + 1, 0)
		return
	instinct -= 1
	_instinct_t += 1
	if instinct <= 0 or _instinct_t > INSTINCT.y or not beast:
		_calms()


func _calms() -> void:
	instinct = 0
	_instinct_t = -CALM
	_pressed = Vector2i.ZERO
	events.append({"e": "instinct", "pos": pos, "on": false})


## Some arts are not broken off by a small blow. It still hurts.
func _hurt(amount: float, from: Vector3, source: String) -> bool:
	var firm := action == ART and doing.busy() and (doing.holds(amount) and _grade() >= doing.art.firm_grade or instinct > 0 and amount < SHAKES_OFF)
	var at := action_t
	var ends := action_len
	var lands := action_hit
	var spared := phase == "run" and fragment and turn_t == 0 and kit.grade(&"last_fragment") > 0 and amount * float(stats["frail"]) >= hp
	var had := hp
	if spared:
		hp = amount * float(stats["frail"]) + 1.0
	if not super(amount, from, source):
		hp = had if spared else hp
		return false
	if spared:
		_last_fragment(from)
		return true
	if instinct > 0 and (amount >= WAKES or phase != "run"):
		_calms()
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

## In an art he keeps to the way he looked when it began, however often he looks again: help does not add up.
func _meant() -> Vector3:
	return _way if action == ART and doing.busy() or not true_iron else super()


## In the middle of an ultimate, the ticks in which there is only the body: whoever draws and whoever plays the sounds is quiet.
func hushed() -> bool:
	return action == ART and turn_t == 0 and doing.art != null and doing.art.hushed.y > 0 and action_t >= doing.art.hushed.x and action_t <= doing.art.hushed.y


## Between two blows of a long one he may choose again where the next goes: with the stick, else he keeps to the way he has.
func looks_again() -> void:
	_way = stick_to_world(_stick).normalized() if _stick.length() > 0.2 else action_face
	busy_on = null


func turn_to_aim() -> void:
	if _bound != Vector3.ZERO:
		return
	var want := _middle(4.6) if doing.art.gathers else Vector3.ZERO
	if want == Vector3.ZERO:
		want = _busy_with(doing.art)
	var off := action_face.signed_angle_to(want, Vector3.UP)
	action_face = action_face.rotated(Vector3.UP, clampf(off, -doing.art.turns, doing.art.turns)).normalized()
	facing = action_face


## The way to the middle of those before him, the broken ones first; nothing if there are not two.
func _middle(far: float) -> Vector3:
	var near := struck(pos, far).filter(func(f: Foe) -> bool: return _ahead(f) < (1.3 if true_iron else WIDE) and absf(f.pos.y - pos.y) < 2.8)
	var broken := near.filter(func(f: Foe) -> bool: return (f as Dead).state == "broken")
	var them := broken if broken.size() > 1 else near
	var least := 0.0
	var most := 0.0
	for f: Foe in them:
		var off := action_face.signed_angle_to(_dir_to(f), Vector3.UP)
		least = minf(least, off) if f != them[0] else off
		most = maxf(most, off) if f != them[0] else off
	if them.size() < 2:
		return Vector3.ZERO
	var to := action_face.rotated(Vector3.UP, (least + most) * 0.5)
	if not true_iron:
		return to
	var want := stick_to_world(_stick).normalized() if _stick.length() > 0.2 else _meant()
	return want.rotated(Vector3.UP, clampf(want.signed_angle_to(to, Vector3.UP), -HELPS.y, HELPS.y))


## Which way the art looks: at the one he is busy with if it keeps its face on him, else where the stick and the foes say.
func _busy_with(one: Art) -> Vector3:
	if one.keeps_face:
		if busy_on == null or busy_on.dead or _flat(busy_on.pos, pos) > (13.0 if one.four else 6.0):
			busy_on = _pick_lock(pos, 12.0 if one.four else 6.0, false) if one.four or not true_iron else null   # only a hunt looks for its prey
			if busy_on == null and not one.four:
				return _aim(Vector2.ZERO if action == ART else _stick)   # going on in one, the stick says where he steps, not where he strikes
		return _dir_to(busy_on) if busy_on != null else action_face if action == ART else facing
	return _aim(_stick)


## Moves him on the way he faces, or `side` degrees to the left of it; returns how far he got.
func advance(metres: float, side: float = 0.0) -> float:
	var was := pos
	_carry_him(action_face.rotated(Vector3.UP, deg_to_rad(side)) * metres)
	if not beast and doing.busy() and doing.tick < doing.art.becomes and not _fits_here(false):   # not where the wolf could not stand up
		pos = was
	return _flat(was, pos)


## Metres to the near side of the first one ahead, INF if there is none within `far`.
func gap_ahead(far: float) -> float:
	var least := INF
	for f: Foe in struck(pos, far + 1.7):
		var d := _flat(f.pos, pos) - f.radius
		if absf(f.pos.y - pos.y) < 2.8 and d < least and (_ahead(f) < 0.7 or d < 0.4):
			least = d
	return least


## A hunt that comes round upon someone close beside it takes shorter strides, or it runs in a circle about them for ever.
func gathers_in() -> float:
	return 0.5 if busy_on != null and not busy_on.dead and _flat(busy_on.pos, pos) < 3.6 and _ahead(busy_on) > 0.6 else 1.0


## Those a last blow in front of him would still find.
func broken_within(far: float) -> int:
	return struck(pos, far).filter(func(f: Foe) -> bool: return (f as Dead).state == "broken" and absf(f.pos.y - pos.y) < 2.8 and _ahead(f) < WIDE).size()


## Everyone the iron of this blow has got to by this tick, with no stone between.
func reached(b: ArtBlow, tick: int) -> Array[Dead]:
	var out: Array[Dead] = []
	var from := pos + action_face * b.ahead
	if b.ahead > 0.0 and b.through_stone == "":
		var open := vale().stopped_at(pos, from)
		from = pos + action_face * (b.ahead if open >= 1.0 else maxf(0.0, b.ahead * open - 0.3))   # on his side of the stone
	var far: float = b.reach * (stats["area"] if b.shape == ArtBlow.Shape.WAVE else 1.0 if b.shape == ArtBlow.Shape.LINE else _reach())   # a thrust goes as far as its points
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
		if on and b.shape != ArtBlow.Shape.WAVE and doing.art != null and _past_iron(String(doing.art.pose), f):
			continue
		if on and (b.through_stone != "" or _reaches(from, f)):
			out.append(f as Dead)
	return out


## The first one a blow meets: what it gives him.
func gains(b: ArtBlow) -> void:
	if _grade() < b.gives_grade:
		return
	if b.mends > 0.0 and phase == "run":
		hp = minf(max_hp, hp + b.mends)
		events.append({"e": "devoured", "pos": pos, "much": b.mends})
	if b.sharpens:
		blunt.clear()


## In what The Last Sin holds: the next stroke of it, that way and no other.
func enters_held(next: Art, way: Vector3) -> void:
	_enter(next, 0)
	faces_held(way)


func faces_held(way: Vector3) -> void:
	if way == Vector3.ZERO:
		return
	_bound = way
	_way = way
	action_face = way
	facing = way


func is_held(at: Vector3) -> bool:
	return sin == "e" and second.held(at)


## Who is held does nothing and is nowhere else; everyone else goes on.
func _foes_step() -> void:
	if sin != "e" or not second.holds():
		super()
		return
	var all := foes
	foes = []
	for f: Foe in all:
		if is_held(f.pos):
			f.prev = f.pos
		else:
			foes.append(f)
	super()
	foes = all.filter(func(f: Foe) -> bool: return not f.dead)


func _zones_step() -> void:
	if sin != "e" or not second.holds():
		super()
		return
	var still := zones.filter(func(z: Dictionary) -> bool: return is_held((z["foe"] as Foe).pos))
	zones = zones.filter(func(z: Dictionary) -> bool: return not is_held((z["foe"] as Foe).pos))
	super()
	zones.append_array(still)


func _gems_step() -> void:
	if sin != "e" or not second.holds():
		super()
		return
	for g: Dictionary in gems:
		g["prev"] = g["pos"]


## One of them, hit. The Hound that stirs in the man and the heat of the wolf count as in any other blow.
func land(b: ArtBlow, f: Dead) -> void:
	var dir := _dir_to(f) if b.shape != ArtBlow.Shape.LINE else action_face
	if sin == "e" and doing.art != null and kit.book.root(doing.art).id == &"last_sin":
		if second.holds() and b.shape != ArtBlow.Shape.WAVE:
			second.writes(self, b, f, dir if b.shape == ArtBlow.Shape.LINE else _along(b, dir))
		return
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
	if winding and not f.dead and b.opens > 0 and (f.mass <= b.stops_mass or b.opens_big > 0 and _grade() > 1):
		if f.mass > b.stops_mass:
			f.windup = 0
			zones = zones.filter(func(z: Dictionary) -> bool: return z["foe"] != f)
			events.append({"e": "broke_off", "pos": f.pos, "kind": f.kind})
		f.stays = b.opens if f.mass <= b.stops_mass else b.opens_big
		_to(f, "parried")
	var both := known_by_both(f)   # before this blow, which counts too
	_strike(f, much, dir * b.push * by.y, "heavy" if b.weight > 1 else "light")
	if b.lift > 0.0 and _grade() >= b.lift_grade and f.mass <= LIFTS and not f.dead:
		_off_the_ground(f, b.lift / maxf(1.0, f.mass))
	var ends := ends_it(b)
	if f.mass <= b.fells_mass and not f.dead:
		events.append({"e": "felled", "pos": f.pos, "id": f.id, "back": dir if ends and f.mass <= LIFTS else Vector3.ZERO})
	_shake(f, maxf(b.poise * by.z * (b.to_winding if winding else 1.0) * (b.to_big if f.mass > 2.0 else 1.0), f.poise + 1.0 if f.mass <= b.fells_mass else 0.0))
	if ends and f.state == "broken":   # however long they had been so: this one counts from now
		f.state_t = 0
	if ends and f.mass > b.fells_mass and f.state == "broken" and not f.dead:   # what is too heavy to be thrown goes down on its knees
		events.append({"e": "felled", "pos": f.pos, "id": f.id, "back": Vector3.ZERO})
	if beast:
		_warm(0.10)
	if doing.art.becomes > 0 and kit.grade(&"convergence") > 0 and both:
		_converges(f)
	if doing.art.id == &"echo_claw" and _grade() > 1:
		echo += ECHOES.y


## The way the iron goes as it passes somebody that way from him.
func _along(b: ArtBlow, dir: Vector3) -> Vector3:
	return dir.rotated(Vector3.UP, 1.2 * signf(b.to_deg - b.from_deg))


## Whether this is the blow an ultimate was for.
func ends_it(b: ArtBlow) -> bool:
	if sin == "e" and doing.art != null and kit.book.root(doing.art).id == &"last_sin":
		return action == ART and doing.art.id == BrokenSecond.LAST
	return action == ART and doing.art != null and doing.art.ultimate and doing.art.vigil == 0 and b == doing.art.blows[-1]


## How long until that blow, for whoever is watching: 0 when there is none to come.
func dreaded() -> int:
	return maxi(0, doing.art.blows[-1].first - doing.tick) if action == ART and doing.busy() and doing.art.ultimate else 0


## In the air nobody strikes.
func _off_the_ground(f: Dead, up: float) -> void:
	if f.state == "windup":
		_to(f, "hunt")
		f.windup = 0
		zones = zones.filter(func(z: Dictionary) -> bool: return z["foe"] != f)
	var was: Vector2 = flung.get(f.id, Vector2.ZERO)
	flung[f.id] = Vector2(was.x, maxf(was.y, up))
	f.wait = maxi(f.wait, int(2.0 * up / FALLS * 60.0) + 20)


## Sparks where the iron meets stone.
func scrape(b: ArtBlow) -> void:
	_scrape(b.reach, deg_to_rad(minf(90.0, absf(b.to_deg - b.from_deg) * 0.5)) if b.shape == ArtBlow.Shape.SWEEP else 0.0)


## How much of a thrust there is room for, 0 to 1. The body draws the pole in by the rest.
func room(metres: float) -> float:
	return vale().stopped_at(pos, pos + action_face * metres)


## Whether there is stone right before him, for the width of his shoulders.
func stone_ahead() -> bool:
	var side := action_face.cross(Vector3.UP) * 0.4
	return [Vector3.ZERO, side, -side].any(func(by: Vector3) -> bool: return vale().stopped_at(pos + by, pos + by + action_face * 1.7) < 1.0)


func tell_blow(b: ArtBlow, which: int, now: int, first: bool) -> void:
	if sin == "e" and doing.art.id == BrokenSecond.LAST and doing.tick == b.first and second.holds():
		second.lets_go(self)
	if ends_it(b) and doing.tick == b.first and minds != null:   # whoever saw it and still stands gives ground
		minds.awe(self)
	if sin != "" and ends_it(b) and doing.tick == b.first and vigil.open():
		vigil.release()
	events.append({"e": "art_blow", "id": doing.art.id, "blow": b, "which": which, "pos": pos, "dir": action_face, "n": now, "hit": now > 0, "first": first and now > 0, "opens": doing.tick == b.first})


# --- kept ------------------------------------------------------------------------------------------------------

func keep() -> Dictionary:
	var d := super()
	d["arts"] = kit.keep()
	return d


## A world saved before there were arts opens as it was, with none learnt.
func recall(d: Dictionary) -> void:
	super(d)
	if not tree.owned.is_empty():   # what he had paid for in the old tree is his again, to spend on the three paths
		tree.refund()
		_rebuild()
		flasks = mini(flasks, max_flasks())
	kit.recall(d["arts"] if d.get("arts") is Dictionary else {})


func state_string() -> String:
	return super() + " art=%s:%d guard=%s:%d:%d ways=%s:%d:%d:%d instinct=%d:%d:%d body=%d:%d:%d:%s" % [doing.art.id if doing.busy() else &"-", doing.tick, guard.held, guard.since, guard.parries, met, dodged_ago, slipped_ago, changed_ago, instinct, _instinct_t, _pressed.x, borrowed, echo, debt, fragment] + " gauge=%.2f blunt=%s knows=%s" % [gauge, blunt, knows] + ("" if sin == "" else " vigil=%d:%d:%d:%.1f" % [vigil.left, vigil.marks.size(), vigil.again.size(), vigil.budget] + (second.state_string() if sin == "e" else ""))


## Which of the ways on trial was asked for; a letter that is none of them is said, and the game stays as it is.
static func _asked() -> String:
	var way := Args.get_value("sin")
	if way in ["", "a", "b", "c", "d", "e"]:
		return way
	push_warning("--sin=%s is not one of a, b, c, d, e: the Last Sin stays as it is" % way)
	return ""
