class_name ComboWays
extends RefCounted
## The ways from whatever he is doing, or has just done, into an art: after a blow of his own, a dodge, a parry, a change of
## body. All of them are lines in data/vale/combos.json; the first one that fits is taken, so the more particular stand first.
## Ways from one art into the next are the arts' own (ArtLink). Without a line here nothing is open that was not open before.
##
##   after    what he does: "attack1" to "attack3", "heavy_attack", "hew", "parry", "riposte", "shove", an art's id. Or what lies behind
##            him and is over: "dodge", "slip" (a dodge at the last moment), "change" (he has just put on this body)
##   first, last   ticks of that, counted from its beginning (from its end for what is over), in which the button is taken
##   button   "art" (the one worn on the button he pressed), "light" or "heavy"
##   form     "man", "wolf" or "either"
##   stick    "any", "still", "ahead", "back", "side": where he leans, seen from the way he faces
##   hit      the blow must have met someone
##   needs    an art he must have learnt for this way to be open
##   to       "worn" or the id of an art; enters: the tick of it he comes in at, for one art or for each by its id

const FILE: String = "res://data/vale/combos.json"
const KEYS: Array[String] = ["after", "first", "last", "button", "form", "stick", "hit", "needs", "to", "enters", "note"]
const STICKS: Array[String] = ["any", "still", "ahead", "back", "side"]
const OVER: Array[String] = ["dodge", "slip", "change"]
const DOES: Array[String] = ["attack1", "attack2", "attack3", "heavy_attack", "hew", "parry", "riposte", "shove"]

static var _read: Array[Dictionary] = []

var ways: Array[Dictionary] = []


func _init(p_ways: Array[Dictionary] = []) -> void:
	ways = p_ways if not p_ways.is_empty() else read()


static func read() -> Array[Dictionary]:
	if _read.is_empty():
		_read.assign((JSON.parse_string(FileAccess.get_file_as_string(FILE)) as Dictionary)["ways"])
	return _read


## The way that is open for this button now: {"to": Art, "enters": tick}, or empty.
func open(sim: ArtsSim, button: String) -> Dictionary:
	for w: Dictionary in ways:
		if w["button"] != button or not _form(w, sim.beast) or not _in_time(w, sim):
			continue
		if w.get("hit", false) and not sim.met:
			continue
		if w.get("stick", "any") != "any" and w["stick"] != leans(sim):
			continue
		if w.has("needs") and sim.kit.grade(StringName(str(w["needs"]))) < 1:
			continue
		var next := sim.kit.at(sim.beast, sim._slot) if w["to"] == "worn" else sim.kit.book.art(StringName(str(w["to"])))
		if next == null or not next.fits(sim.beast):
			continue
		return {"to": next, "enters": _enters(w, next)}
	return {}


static func _form(w: Dictionary, beast: bool) -> bool:
	return w.get("form", "either") == "either" or w["form"] == ("wolf" if beast else "man")


static func _enters(w: Dictionary, next: Art) -> int:
	var at: Variant = w.get("enters", 0)
	return int((at as Dictionary).get(String(next.id), 0)) if at is Dictionary else int(at)


static func _in_time(w: Dictionary, sim: ArtsSim) -> bool:
	var ago := -1
	match String(w["after"]):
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
	var off := absf(rad_to_deg(sim.facing.signed_angle_to(sim.stick_to_world(sim._stick).slide(Vector3.UP), Vector3.UP)))
	return "ahead" if off < 50.0 else "back" if off > 130.0 else "side"


## What is wrong with the lines as data, each in a few words. Empty is right.
func faults(book: ArtBook) -> Array[String]:
	var out: Array[String] = []
	for i: int in ways.size():
		var w := ways[i]
		var line := "way %d (%s)" % [i + 1, w.get("after", "?")]
		for key: String in w:
			if key not in KEYS:
				out.append("%s: what is %s?" % [line, key])
		for key: String in ["after", "first", "last", "button", "to"]:
			if not w.has(key):
				out.append("%s: no %s" % [line, key])
		if not out.is_empty():
			continue
		if w["after"] not in OVER + DOES and book.art(StringName(str(w["after"]))) == null:
			out.append("%s: after what?" % line)
		if w["button"] not in ["art", "light", "heavy"] or w["button"] != "art" and w["to"] == "worn":
			out.append("%s: which button?" % line)
		if w.get("stick", "any") not in STICKS or w.get("form", "either") not in ["man", "wolf", "either"]:
			out.append("%s: no such stick or body" % line)
		if int(w["last"]) < int(w["first"]):
			out.append("%s: closes before it opens" % line)
		if w["to"] != "worn" and book.art(StringName(str(w["to"]))) == null or w.has("needs") and book.art(StringName(str(w["needs"]))) == null:
			out.append("%s: no such art" % line)
			continue
		for one: Art in (book.learnt() if w["to"] == "worn" else [book.art(StringName(str(w["to"])))]):
			var blow := one.blows[0].first if not one.blows.is_empty() else one.length
			if blow - _enters(w, one) < 8 or _enters(w, one) < 0:
				out.append("%s: %s would strike before anyone can see it coming" % [line, one.id])
		if w.get("enters") is Dictionary:
			for id: String in w["enters"]:
				if book.art(StringName(id)) == null:
					out.append("%s: no such art as %s" % [line, id])
	return out
