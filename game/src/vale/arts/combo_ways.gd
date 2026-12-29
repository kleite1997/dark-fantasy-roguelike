class_name ComboWays
extends RefCounted
## The ways from whatever he is doing, or has just done, into an art: after a blow of his own, a dodge, a parry, a change of
## body. All of them are lines in data/vale/combos.json; the first one that fits is taken, so the more particular stand first.
## Ways from one art into the next are the arts' own (ArtLink). Without a line here nothing is open that was not open before.
##
##   after    one of these or a list of them. What he does: "none" (he stands or walks), "attack1" to "attack3", "heavy_attack", "hew", "parry", "riposte", "shove", an art's id. Or what lies behind
##            him and is over: "dodge", "slip" (a dodge at the last moment), "change" (he has just put on this body)
##   first, last   ticks of that, counted from its beginning (from its end for what is over), in which the button is taken
##   button   "art" (the one worn on the button he pressed), "light", "heavy" or "dash"
##   form     "man", "wolf" or "either"
##   stick    "any", "still", "ahead", "back", "side", "left", "right", or a list: where he leans, seen from the way he faces
##   hit      the blow must have met someone
##   echo     true: only while there is still something of the wolf in the man
##   foe      there must be one before him who is "broken" or "open", within `near` metres; the art goes for him
##   beat     [first, last]: taken within these ticks, it costs him no breath, if he has `beat_grade` of it
##   grade    of the art it leads to, 1 if not said. What he has not learnt is never open
##   needs    another art he must have learnt for this way to be open
##   to       "worn" or the id of an art; enters: the tick of it he comes in at, for one art or for each by its id

const FILE: String = "res://data/vale/combos.json"
const KEYS: Array[String] = ["after", "first", "last", "button", "form", "stick", "hit", "needs", "to", "enters", "note", "foe", "near", "beat", "beat_grade", "grade", "echo"]
const STICKS: Array[String] = ["any", "still", "ahead", "back", "side", "left", "right"]
const FOES: Array[String] = ["broken", "open"]
const OVER: Array[String] = ["dodge", "slip", "change"]
const DOES: Array[String] = ["none", "attack1", "attack2", "attack3", "heavy_attack", "hew", "parry", "riposte", "shove"]

static var _read: Array[Dictionary] = []

var ways: Array[Dictionary] = []


func _init(p_ways: Array[Dictionary] = []) -> void:
	ways = p_ways if not p_ways.is_empty() else read()


static func read() -> Array[Dictionary]:
	if _read.is_empty():
		_read.assign((JSON.parse_string(FileAccess.get_file_as_string(FILE)) as Dictionary)["ways"])
	return _read


## The way that is open for this button now: {"to": Art, "enters": tick, "beat": in time, "foe": who for}, or empty.
func open(sim: ArtsSim, button: String) -> Dictionary:
	for w: Dictionary in ways:
		if w["button"] != button or not _form(w, sim.beast) or not _in_time(w, sim):
			continue
		if w.get("hit", false) and not sim.met and sim.instinct <= 0:
			continue
		if not _leans_so(w.get("stick", "any"), sim):
			continue
		if w.get("echo", false) and sim.echo <= 0:
			continue
		if w.has("needs") and sim.kit.grade(StringName(str(w["needs"]))) < 1:
			continue
		var next := sim.kit.at(sim.beast, sim._slot) if w["to"] == "worn" else sim.kit.book.art(StringName(str(w["to"])))
		if next == null or not next.fits(sim.beast):
			continue
		var grade := sim.kit.grade(sim.kit.book.root(next).id)
		if grade < int(w.get("grade", 1)):
			continue
		var out := {"to": next, "enters": _enters(w, next), "beat": false}
		if w.has("foe"):
			var foe := sim.foe_so(w["foe"], float(w["near"]))
			if foe == null:
				continue
			out["foe"] = foe
		if w.has("beat") and grade >= int(w.get("beat_grade", 1)):
			out["beat"] = sim.action_t >= int(w["beat"][0]) and sim.action_t <= int(w["beat"][1])
		return out
	return {}


## Whether this is the tick on which the time to go on without paying for it begins.
func beat_begins(sim: ArtsSim) -> bool:
	return ways.any(func(w: Dictionary) -> bool:
		return w.has("beat") and sim.action_t == int(w["beat"][0]) and doing(sim) in _all(w["after"]) and sim.kit.grade(sim.kit.book.root(sim.doing.art).id) >= int(w.get("beat_grade", 1)))


static func _form(w: Dictionary, beast: bool) -> bool:
	return w.get("form", "either") == "either" or w["form"] == ("wolf" if beast else "man")


static func _enters(w: Dictionary, next: Art) -> int:
	var at: Variant = w.get("enters", 0)
	return int((at as Dictionary).get(String(next.id), 0)) if at is Dictionary else int(at)


static func _in_time(w: Dictionary, sim: ArtsSim) -> bool:
	return _all(w["after"]).any(func(after: String) -> bool: return _since(after, w, sim))


static func _all(said: Variant) -> Array:
	return said if said is Array else [said]


static func _leans_so(stick: Variant, sim: ArtsSim) -> bool:
	var so := _all(stick)
	return "any" in so or leans(sim) in so or "side" in so and leans(sim) in ["left", "right"]


static func _since(after: String, w: Dictionary, sim: ArtsSim) -> bool:
	var ago := -1
	match after:
		"none":
			return sim.action == "" and sim.dash_t <= 3 and not sim.held_by_turn()
		"dodge":
			ago = sim.dodged_ago if sim.action == "" and sim.dash_t <= 3 else -1
		"slip":
			ago = sim.slipped_ago if sim.action == "" and sim.dash_t <= 3 else -1
		"change":
			ago = sim.changed_ago if sim.action == "" and not sim.held_by_turn() else -1
		var does:
			ago = sim.action_t if doing(sim) == does else -1
	return ago >= int(w["first"]) and ago <= int(w["last"])


## What he is in the middle of, in the words of `after`.
static func doing(sim: ArtsSim) -> String:
	if sim.action == ArtsSim.ART:
		return String(sim.doing.art.id) if sim.doing.busy() else ""
	return "attack%d" % sim.combo if sim.action == "attack" else sim.action


## Where the stick points, seen from the way he faces.
static func leans(sim: ArtsSim) -> String:
	if sim._stick.length() < 0.35:
		return "still"
	var off := rad_to_deg(sim.facing.signed_angle_to(sim.stick_to_world(sim._stick).slide(Vector3.UP), Vector3.UP))
	return "ahead" if absf(off) < 50.0 else "back" if absf(off) > 130.0 else "left" if off > 0.0 else "right"


## What is wrong with the lines as data, each in a few words. Empty is right.
func faults(book: ArtBook) -> Array[String]:
	var out: Array[String] = []
	for i: int in ways.size():
		var w := ways[i]
		var line := "way %d (%s)" % [i + 1, str(w.get("after", "?"))]
		for key: String in w:
			if key not in KEYS:
				out.append("%s: what is %s?" % [line, key])
		for key: String in ["after", "button", "to"] + ([] if _all(w.get("after")) == ["none"] else ["first", "last"]):
			if not w.has(key):
				out.append("%s: no %s" % [line, key])
		if not out.is_empty():
			continue
		for after: String in _all(w["after"]):
			if after not in OVER + DOES and book.art(StringName(after)) == null:
				out.append("%s: after what?" % line)
		if w.has("foe") and (w["foe"] not in FOES or not w.has("near")):
			out.append("%s: which foe, and how near?" % line)
		if w["button"] not in ["art", "light", "heavy", "dash", "guard", "change"] or w["button"] != "art" and w["to"] == "worn":
			out.append("%s: which button?" % line)
		if _all(w.get("stick", "any")).any(func(s: String) -> bool: return s not in STICKS) or w.get("form", "either") not in ["man", "wolf", "either"]:
			out.append("%s: no such stick or body" % line)
		if int(w.get("last", 0)) < int(w.get("first", 0)):
			out.append("%s: closes before it opens" % line)
		if w["to"] != "worn" and book.art(StringName(str(w["to"]))) == null or w.has("needs") and book.art(StringName(str(w["needs"]))) == null:
			out.append("%s: no such art" % line)
			continue
		for one: Art in (book.learnt().filter(func(a: Art) -> bool: return not a.called) if w["to"] == "worn" else [book.art(StringName(str(w["to"])))]):
			var blow := one.blows[0].first if not one.blows.is_empty() else one.length
			if blow - _enters(w, one) < 8 or _enters(w, one) < 0:
				out.append("%s: %s would strike before anyone can see it coming" % [line, one.id])
		if w.get("enters") is Dictionary:
			for id: String in w["enters"]:
				if book.art(StringName(id)) == null:
					out.append("%s: no such art as %s" % [line, id])
	return out
