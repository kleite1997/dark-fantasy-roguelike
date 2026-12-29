class_name PlayerBot
extends ValeBot
## The bot of the Vale as somebody in particular: how good he is, and what he likes to do. Only for balance runs. A made-up player is
## not a player: these numbers compare one path or habit with another, and say nothing certain about how hard the game is.

## How often he gets out of a blow or parries it, how often a chance to strike is let go by, at how much health he drinks,
## and how often he keeps an art for when nobody is about to strike him.
const SKILLS: Dictionary = {
	"new": {"dodges": 0.40, "parries": 0.25, "idles": 0.45, "drinks": 0.30, "waits": 0.2},
	"used": {"dodges": 0.75, "parries": 0.60, "idles": 0.15, "drinks": 0.45, "waits": 0.75},
	"good": {"dodges": 0.95, "parries": 0.90, "idles": 0.0, "drinks": 0.50, "waits": 1.0},
}
const HABITS: Array[String] = ["light", "heavy", "arts", "parry", "away"]

var skill: Dictionary = SKILLS["used"]
var habit: String = "arts"
var _luck := RandomNumberGenerator.new()
var _met: Dictionary[int, Array] = {}   # foe -> [when last asked, what came out]: a blow is missed or not, once
var _back: int = 0
var _struck: int = 0


func _init(p_skill: String = "used", p_habit: String = "arts", p_seed: int = 1) -> void:
	skill = SKILLS[p_skill]
	habit = p_habit
	bold = habit == "parry"
	waits = false
	_luck.seed = p_seed


func think(sim: ValeSim) -> Dictionary:
	var out := super.think(sim)
	var foe := _foe(sim) if sim.phase == "run" else null
	if foe == null:
		return out
	var him := sim as ArtsSim
	var dist := foe.pos.distance_to(sim.pos) - foe.radius
	var cmds: Array = []
	for c: Dictionary in out["cmds"]:
		var what: String = c.get("do", "")
		var strikes := what in ["light", "heavy", "ultimate"] or what.begins_with("art")
		if strikes and hash([sim.t / 24, foe.id]) % 100 < float(skill["idles"]) * 100.0:
			continue
		if what == "heal" and sim.hp > sim.max_hp * float(skill["drinks"]):
			continue
		if habit in ["light", "heavy"] and what in ["light", "heavy"]:
			c = {"do": habit if sim.stamina > 34.0 or habit == "light" else "light"}
		elif habit in ["light", "heavy"] and what.begins_with("art"):
			c = {"do": habit}
		if strikes:
			_struck += 1
		cmds.append(c)
	if habit not in ["light", "heavy"] and him.kit.grade(&"offensive_metamorphosis") > 0 and dist < 3.0 and sim.t % 240 < 2:
		cmds.append({"do": "change"})
	if habit == "away" and _struck >= 2 and sim.action == "":   # two blows and out again
		_struck = 0
		_back = 45
	if _back > 0:
		_back -= 1
		cmds = cmds.filter(func(c: Dictionary) -> bool: return c.has("look") or c.get("do", "") in ["dash", "heal"])
		out["stick"] = Vector2(0.3, -1.0).normalized()
	out["cmds"] = cmds
	return out


func _misses(d: ValeSim.Dead, t: int) -> bool:
	return _comes_out(d, t, float(skill["dodges"]))


## An art takes long: who knows them does not begin one under a raised blade.
func _art(sim: ArtsSim, dist: float) -> int:
	var one := super._art(sim, dist)
	if one > 0:
		for f: HordeSim.Foe in sim.around(sim.pos, 5.0):
			if (f as ValeSim.Dead).state in ["windup", "strike"] and hash([sim.t / 40, f.id]) % 100 < float(skill["waits"]) * 100.0:
				return 0
	return one


func _brave(him: ArtsSim, dist: float, cmds: Array) -> bool:
	var had := cmds.size()
	var did := super._brave(him, dist, cmds)
	if cmds.size() > had and cmds[-1]["do"] == "guard" and _luck.randf() > float(skill["parries"]):
		cmds[-1] = {"do": "light"}   # he took it for an opening
	return did


## True when it goes wrong. Asked on every tick of a blow, answered once.
func _comes_out(d: ValeSim.Dead, t: int, chance: float) -> bool:
	if not _met.has(d.id) or t - int(_met[d.id][0]) > 10:
		_met[d.id] = [t, _luck.randf() > chance]
	_met[d.id][0] = t
	return _met[d.id][1]
