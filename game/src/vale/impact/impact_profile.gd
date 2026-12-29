class_name ImpactProfile
extends RefCounted
## Everything that can be tuned about one impact, by name. data/vale/impacts.json holds it: a table by strength, then what the
## man or the wolf makes of it, then what a single blow does. `times` multiplies, `set` replaces; whatever is not said stays.
## `like`: the same as another blow. Last comes what it lands on, by the name Matter gives it.

const FILE: String = "res://data/vale/impacts.json"
const STRENGTHS: int = 5

static var _table: Dictionary = {}
static var _made: Dictionary = {}
var _n: Dictionary = {}       # name -> float
var on: String = ""           # what it lands on
var _asked: Array = []        # strength, wild, blow


## `strength` 1 to 5 (HitImpact), `blow` the id of the art or the name of the event that tells of it.
static func of(strength: int, wild: bool, blow: String = "", worn: String = "") -> ImpactProfile:
	if _table.is_empty():
		_table = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	if not (_table["blows"] as Dictionary).has(blow):
		blow = ""
	var key := "%d%s%s/%s" % [strength, "w" if wild else "m", blow, worn]
	if not _made.has(key):
		_made[key] = _make(clampi(strength, 1, STRENGTHS), wild, blow, worn)
	return _made[key]


## The same blow on something else.
func against(worn: String) -> ImpactProfile:
	return of(_asked[0], _asked[1], _asked[2], worn)


static func _make(strength: int, wild: bool, blow: String, worn: String) -> ImpactProfile:
	var one := ImpactProfile.new()
	one.on = worn
	one._asked = [strength, wild, blow]
	for what: String in _table["levels"]:
		one._n[what] = float(_table["levels"][what][strength - 1])
	var changes: Array = [_table["forms"]["wolf" if wild else "man"]]
	if blow != "":
		var own: Dictionary = _table["blows"][blow]
		changes.append(_table["blows"][own["like"]] if own.has("like") else own)
	if (_table["worn"] as Dictionary).has(worn):
		changes.append(_table["worn"][worn])
	for change: Dictionary in changes:
		for what: String in change["times"]:
			one._n[what] *= float(change["times"][what])
		for what: String in change["set"]:
			one._n[what] = float(change["set"][what])
	return one


func n(what: String) -> float:
	return _n[what]


func whole(what: String) -> int:
	return roundi(_n[what])
