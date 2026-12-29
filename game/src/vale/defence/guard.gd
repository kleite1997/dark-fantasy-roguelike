class_name Guard
extends RefCounted
## The man's defence with the shaft: a guard he holds up, a perfect parry in the first moment of it, what it costs him, and the
## two blows that answer (the points after a parry, the butt after a block). ArtsSim asks it; it never looks at a button itself.
## Every number is in rules.json, under player.guard; what each kind of enemy blow does to it is under "categories" there.

const BLOCK: String = "block"
const PARRY: String = "parry"
const REEL: String = "reel"
const RIPOSTE: String = "riposte"
const SHOVE: String = "shove"
const ANSWERS: Array[String] = [RIPOSTE, SHOVE]
const DOES: Array[String] = [BLOCK, PARRY, REEL, RIPOSTE, SHOVE]
const LONG_AGO: int = 999

var spec: Dictionary
var held: bool = false              # the button is down
var since: int = LONG_AGO           # ticks since it went down
var good: bool = true               # this press may still parry
var opening: int = 0                # ticks left in which he can answer a parry
var foe: ValeSim.Dead = null        # whose blow he met last
var face: Vector3                   # where the shaft is turned
var parries: int = 0
var _more: int = 0                  # ticks after a parry in which the next blow is parried too
var _shoves: Vector3                # what is left of the force that drives him back, metres a tick


func _init(p_spec: Dictionary) -> void:
	spec = p_spec


func n(key: String) -> float:
	return float(spec[key])


## `late`: the button has been down for some time, and is only noticed now. That holds, but parries nothing.
func press(late: bool = false) -> void:
	if held:
		return
	if late:
		held = true
		return
	good = since >= int(n("again"))   # drumming on the button is not timing
	held = true
	since = 0


func release() -> void:
	held = false


func forget() -> void:
	held = false
	since = LONG_AGO
	good = true
	opening = 0
	foe = null
	_more = 0
	_shoves = Vector3.ZERO


## Whether the shaft is between him and them now. A short press still covers him for as long as it could parry.
func covers(sim: ArtsSim) -> bool:
	return (held or since <= int(n("window")) or _more > 0) and can(sim) and sim.action in ["", BLOCK, PARRY]


## Whether he has his hands and feet free for it.
func can(sim: ArtsSim) -> bool:
	return not sim.beast and sim.phase == "run" and sim.on_ground and sim.dash_t == 0 and sim.heal_t == 0 and not sim.busy() and not sim.held_by_turn()


## Whether a blow that lands on this tick is met just in time.
func in_time() -> bool:
	return good and since <= int(n("window")) or _more > 0


func tick(sim: ArtsSim) -> void:
	since = mini(since + 1, LONG_AGO)
	_more = maxi(0, _more - 1)
	opening = maxi(0, opening - 1)
	if foe != null and foe.dead:
		foe = null
	if (held or since <= int(n("window"))) and can(sim) and _breaks_off(sim):
		sim.action = ""
	if covers(sim):
		_turn(sim)


## A blow can be given up for the guard while it is only a wind-up, or once it is over; never in the middle. Only if the button
## went down after the blow began: a blow struck from behind a guard he goes on holding is meant.
func _breaks_off(sim: ArtsSim) -> bool:
	if since > sim.action_t + 1:
		return false
	if sim.action in ["attack", "heavy_attack"]:
		return sim.action_t < mini(sim.action_hit, 10) or sim.action_t > sim.action_hit + 3
	return sim.action == ArtsSim.ART and sim.doing.busy() and sim.doing.may_dodge()


func _turn(sim: ArtsSim) -> void:
	var want := face if face != Vector3.ZERO else sim.facing
	var near := _threat(sim)
	if sim.action in [BLOCK, PARRY]:
		want = face
	elif near != null:
		want = sim._dir_to(near)
	elif since <= 1:
		want = sim.stick_to_world(Vector2(0, 1)).normalized()
	if since <= 1 or face == Vector3.ZERO:
		face = want
	else:
		var off := face.signed_angle_to(want, Vector3.UP)
		face = face.rotated(Vector3.UP, clampf(off, -n("turn"), n("turn"))).normalized()
	sim.facing = face


## Who he guards against: the one he has locked, else whoever strikes first, else whoever is nearest.
func _threat(sim: ArtsSim) -> ValeSim.Dead:
	if sim.lock != null and not sim.lock.dead:
		return sim.lock
	var best: ValeSim.Dead = null
	var least := INF
	for f: HordeSim.Foe in sim.around(sim.pos, 9.0):
		var d := f as ValeSim.Dead
		if d.state in ["idle", "home"]:
			continue
		var cost := sim._flat(d.pos, sim.pos) + (0.0 if d.state == "strike" else 4.0 + d.windup * 0.1 if d.state == "windup" else 30.0)
		if cost < least:
			least = cost
			best = d
	return best


# --- a blow arrives ----------------------------------------------------------------------------------------

## What this blow is worth against a guard, from the enemy's own data.
func category(blow: Dictionary) -> Dictionary:
	return spec["categories"][blow["category"]]


## The blow of `f` has reached him. True if the shaft took it, whatever that did to him; false if it goes on into his body.
func meets(sim: ArtsSim, f: ValeSim.Dead) -> bool:
	if not covers(sim) or sim.turn_t > 0 or sim.iframes > 0 or sim.since_dash <= int(sim.rules["player"]["dash"]["perfect"]):
		return false
	var kind := category(f.blow)
	if not bool(kind["block"]):
		return false
	var to := sim._dir_to(f)
	if absf(rad_to_deg(face.signed_angle_to(to, Vector3.UP))) > n("arc") * 0.5:
		return false
	var much: float = f.damage * float(f.blow["mult"])
	var force := much * float(kind["weight"])
	var e := {"pos": sim.pos + to * 0.62 + Vector3.UP * 1.25, "dir": Vector3(f.face.x, 0, f.face.y), "id": f.id, "kind": f.kind, "force": force, "category": f.blow["category"]}
	var timed := in_time()
	if (opening == 0 or timed and bool(kind["opens"])) and not f.blow.has("throw"):   # who throws stands too far off for an answer; who stands open for an answer is not forgotten for the next one
		foe = f
	face = to
	sim.action_face = to
	sim.facing = to
	if timed:
		_parried(sim, f, e, bool(kind["opens"]))
	else:
		_blocked(sim, f, e, much, float(kind["through"]))
	return true


func _parried(sim: ArtsSim, f: ValeSim.Dead, e: Dictionary, opens: bool) -> void:
	var p: Dictionary = spec["parry"]
	parries += 1
	since = LONG_AGO
	_more = int(p["more"])
	sim._spend(float(p["stamina"]))
	sim._charge(float(p["gauge"]))
	sim._start(PARRY, int(p["length"]), int(p["free"]))
	sim.events.append(e.merged({"e": "parried", "opens": opens, "side": Vector3.UP.cross(sim.action_face)}))   # out past his left shoulder
	if not opens:   # too heavy to turn aside: he gives way with it and that is all
		_shoves = (e["dir"] as Vector3) * n("push") * float(e["force"]) * 0.4
		sim._to(f, "recover")
		return
	opening = int(p["opening"])
	f.stays = int(p["opens_big"] if f.mass > 2.0 else p["opens"])
	f.push = -to_flat(f) * float(p["throws"]) / f.mass
	sim._to(f, "parried")
	if f.mass > 2.0:   # the big ones lose their footing in the end; the small ones are open enough as it is
		sim._shake(f, float(p["poise"]))


func _blocked(sim: ArtsSim, f: ValeSim.Dead, e: Dictionary, much: float, through: float) -> void:
	var force := float(e["force"])
	var whole := sim.fragment
	_shoves = (e["dir"] as Vector3) * n("push") * force
	sim._spend(force * n("stamina_per_force"))
	sim._to(f, "recover")
	if sim.stamina <= 0.0:
		var b: Dictionary = spec["broken"]
		sim.stamina = float(b["stamina_left"])
		since = LONG_AGO
		sim._bleed(much * float(b["through"]), f.pos, "%s: %s" % [f.kind, f.blow["name"]])
		sim.iframes = maxi(sim.iframes, int(sim.rules["player"]["hurt_iframes"]))   # as after any wound
		sim.events.append(e.merged({"e": "guard_broken"}))
		if sim.phase == "run" and not _taken_over(sim, whole):
			sim._start(REEL, int(b["length"]), 0)
		return
	if through > 0.0:
		sim._bleed(much * through, f.pos, "%s: %s" % [f.kind, f.blow["name"]])
	sim.events.append(e.merged({"e": "guarded"}))
	if sim.phase == "run" and not _taken_over(sim, whole):
		var span: Array = spec["recoil"]
		sim._start(BLOCK, clampi(roundi(force * n("recoil_per_force")), int(span[0]), int(span[1])), 0)


## What came through would have ended him and the other body has taken it (Last Fragment): the change goes before the recoil.
func _taken_over(sim: ArtsSim, whole: bool) -> bool:
	return whole and not sim.fragment and sim.action == ArtsSim.ART


static func to_flat(f: ValeSim.Dead) -> Vector3:
	return Vector3(f.face.x, 0, f.face.y)


# --- what he does about it ------------------------------------------------------------------------------------

## The answer that is open to him now, or "".
func answer(sim: ArtsSim, heavy: bool) -> String:
	if heavy or not can(sim) or sim.stamina <= 0.0:
		return ""
	if opening > 0 and foe != null and foe.state in ["parried", "broken"] and (sim.action == "" or sim.action == PARRY and sim.action_t >= sim.action_hit):
		return RIPOSTE
	if sim.action == BLOCK and sim.action_t >= int((spec["shove"] as Dictionary)["from"]):
		return SHOVE
	return ""


func begin(sim: ArtsSim, what: String) -> void:
	var s: Dictionary = spec[what]
	if foe != null:
		sim.action_face = sim._dir_to(foe)
		sim.facing = sim.action_face
	sim.combo = 0
	opening = 0
	sim._start(what, int(s["length"]), int(s["hit"]))
	sim._spend(float(s["stamina"]))


## Whoever he parried stands open for longer, and so does the answer to it.
func linger(ticks: int) -> void:
	opening += ticks
	if foe != null and foe.state == "parried":
		foe.stays += ticks


## Whether what he is doing lets go of him for something else.
func lets_go(sim: ArtsSim) -> bool:
	match sim.action:
		BLOCK:
			return sim.action_t >= int((spec["shove"] as Dictionary)["from"])
		PARRY:
			return sim.action_t >= sim.action_hit
		RIPOSTE, SHOVE:
			return sim.action_t >= int((spec[sim.action] as Dictionary)["next"])
	return false


func act(sim: ArtsSim) -> void:
	if _shoves.length() > 0.002:
		sim._carry_him(_shoves)
		_shoves *= 0.80
	if sim.action not in ANSWERS:
		return
	var s: Dictionary = spec[sim.action]
	var hit := int(s["hit"])
	if sim.action_t < hit and sim.action_t >= hit - 6 and sim.gap_ahead(4.0) > float(s["stops"]):
		sim._carry_him(sim.action_face * float(s["lunge"]) / 6.0)
	if sim.action_t == hit:
		_land(sim, s)


func _land(sim: ArtsSim, s: Dictionary) -> void:
	var many := 0
	var them: Array = sim.struck(sim.pos, float(s["reach"]) + 1.7).filter(func(f: HordeSim.Foe) -> bool:
		return sim._flat(f.pos, sim.pos) <= float(s["reach"]) + f.radius and absf(f.pos.y - sim.pos.y) < 2.8 and sim._ahead(f) < deg_to_rad(float(s["arc"])) * 0.5)
	if int(s["most"]) < them.size():   # the points go through one of them: the one he answers, if he is there
		var cost := func(f: HordeSim.Foe) -> float: return -1.0 if f == foe else sim._flat(f.pos, sim.pos)
		them.sort_custom(func(a: HordeSim.Foe, b: HordeSim.Foe) -> bool: return cost.call(a) < cost.call(b))
		them = them.slice(0, int(s["most"]))
	for f: ValeSim.Dead in them:
		many += 1
		var more := float(s.get("to_parried", 1.0)) if f.state == "parried" else 1.0
		sim._strike(f, float(s["damage"]) * more * sim._firm(), sim.action_face * float(s["knock"]), "heavy" if sim.action == RIPOSTE else "light")
		sim._shake(f, float(s["poise"]))
	sim._scrape(float(s["reach"]), 0.0)
	sim.events.append({"e": sim.action, "pos": sim.pos, "dir": sim.action_face, "hit": many > 0, "n": many, "r": float(s["reach"])})
