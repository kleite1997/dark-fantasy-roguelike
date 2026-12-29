class_name HordeTree
extends RefCounted
## The permanent skill tree of the Horde Lab: which nodes are owned, what they cost, what they add to a run.
## Nodes are bought from the top of a branch down; only one capstone (it changes the ultimate) may be owned.

const DATA_PATH: String = "res://data/horde/skill_tree.json"
const SAVE_PATH: String = "user://horde_tree.json"

var data: Dictionary
var owned: Array[String] = []
var embers: int = 0
var nights: int = 0


func _init(path: String = DATA_PATH) -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string(path))
	embers = int(data["start_embers"])


func node(id: String) -> Dictionary:
	for branch: Dictionary in data["branches"]:
		for n: Dictionary in branch["nodes"]:
			if n["id"] == id:
				return n
	return {}


## Why a node cannot be bought now, or "" when it can.
func blocked(id: String) -> String:
	if id in owned:
		return "Owned"
	for branch: Dictionary in data["branches"]:
		var before := ""
		for n: Dictionary in branch["nodes"]:
			if n["id"] == id:
				if before != "" and before not in owned:
					return "Needs %s" % node(before)["name"]
				if n.get("capstone", false):
					for other: String in owned:
						if node(other).get("capstone", false):
							return "Only one ultimate: %s" % node(other)["name"]
				return "" if embers >= int(n["cost"]) else "Needs %d embers" % int(n["cost"])
			before = n["id"]
	return "Unknown"


func buy(id: String) -> bool:
	if blocked(id) != "":
		return false
	embers -= int(node(id)["cost"])
	owned.append(id)
	return true


func refund() -> void:
	var paid: Dictionary[String, bool] = {}
	for id: String in owned:   # a save may name one twice, or one there is no more
		if not paid.has(id) and not node(id).is_empty():
			embers += int(node(id)["cost"])
		paid[id] = true
	owned.clear()


func earned(sim: HordeSim) -> int:
	var e: Dictionary = data["earn"]
	return int(sim.t / 3600.0) * int(e["per_minute"]) + int(sim.kills / float(e["kills_per_ember"])) \
		+ sim.wardens_slain * int(e["warden"]) + (int(e["sexton"]) if sim.phase == "won" else 0)


func load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not d is Dictionary:
		return
	owned.clear()
	for id: String in d.get("owned", []):
		if not node(id).is_empty():
			owned.append(id)
	embers = int(d.get("embers", embers))
	nights = int(d.get("nights", 0))


func save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"owned": owned, "embers": embers, "nights": nights}))
