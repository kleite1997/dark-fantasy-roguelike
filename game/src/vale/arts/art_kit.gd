class_name ArtKit
extends RefCounted
## What he knows and what he has ready: the grade of each art, three of them worn in each body, and the rules for learning.
## Embers belong to the tree (HordeTree.embers); this only says what something costs and what was paid.

const SLOTS: int = 3

var book: ArtBook = ArtBook.open()
var known: Dictionary[StringName, int] = {}
var crown: Dictionary = {"man": &"", "beast": &""}   # the ultimate of each body
var worn: Dictionary = {"man": [&"", &"", &""], "beast": [&"", &"", &""]}


func grade(id: StringName) -> int:
	return known.get(id, 0)


## Why the next grade cannot be learnt now, or "" when it can.
func blocked(id: StringName, embers: int) -> String:
	var one := book.art(id)
	if one == null or one.part_of != &"":
		return "Unknown"
	var has := grade(id)
	if has >= one.most():
		return "Mastered"
	for n: StringName in one.needs:
		if grade(n) == 0:
			return "Needs %s" % book.art(n).name
	if one.crest and has == 0:
		for other: Art in book.learnt(one.path):
			if other.crest and grade(other.id) > 0:
				return "Only one calling on each path: %s" % other.name
	return "" if embers >= one.costs[has] else "Needs %d embers" % one.costs[has]


## Learns one grade and says what it cost; 0 when it cannot.
func learn(id: StringName, embers: int) -> int:
	if blocked(id, embers) != "":
		return 0
	var cost := book.art(id).costs[grade(id)]
	known[id] = grade(id) + 1
	if known[id] == 1 and not book.art(id).passive and not book.art(id).called:   # new: worn at once if there is room
		for side: String in _sides(book.art(id)):
			if book.art(id).ultimate:
				if crown[side] == &"":
					crown[side] = id
			elif id not in worn[side] and &"" in worn[side]:
				worn[side][worn[side].find(&"")] = id
	return cost


## Knows it in full from now on, and has it ready if there is room. For trying things out; the game itself only learns.
func grant(id: StringName) -> void:
	var one := book.art(id)
	if one == null or one.part_of != &"":
		return
	known[id] = one.most()
	for side: String in _sides(one):
		if one.ultimate:
			if crown[side] == &"":
				crown[side] = id
		elif not one.passive and not one.called and id not in worn[side] and &"" in worn[side]:
			worn[side][worn[side].find(&"")] = id


## The rite of unlearning: everything back, and what it had cost.
func unlearn() -> int:
	var back := 0
	for id: StringName in known:
		for g: int in known[id]:
			back += book.art(id).costs[g]
	known.clear()
	for side: String in worn:
		worn[side] = [&"", &"", &""]
		crown[side] = &""
	return back


func _sides(one: Art) -> Array[String]:
	var out: Array[String] = []
	if one.fits(false):
		out.append("man")
	if one.fits(true):
		out.append("beast")
	return out


## Puts it on that button; if it was on another one, they change places.
func wear(id: StringName, beast: bool, slot: int) -> bool:
	var one := book.art(id)
	if one != null and one.ultimate and grade(id) > 0 and one.fits(beast):
		crown["beast" if beast else "man"] = id
		return true
	if slot < 0 or slot >= SLOTS or one == null or grade(id) == 0 or one.passive or one.called or one.ultimate or not one.fits(beast):
		return false
	var row: Array = worn["beast" if beast else "man"]
	var was := row.find(id)
	if was >= 0:
		row[was] = row[slot]
	row[slot] = id
	return true


## What is on that button; the one after the last is the ultimate's.
func at(beast: bool, slot: int) -> Art:
	if slot == SLOTS:
		return book.art(crown["beast" if beast else "man"])
	return book.art(worn["beast" if beast else "man"][slot]) if slot >= 0 and slot < SLOTS else null


func keep() -> Dictionary:
	return {"known": known.duplicate(), "worn": worn.duplicate(true), "crown": crown.duplicate()}


## Forgets what no longer exists and never trusts a file: not its types, not its grades, not that he had what an art needs.
func recall(d: Dictionary) -> void:
	known.clear()
	var said: Dictionary = d["known"] if d.get("known") is Dictionary else {}
	var found := true
	while found:   # one round for each step of what needs what
		found = false
		for id: Variant in said:
			var one := book.art(StringName(str(id)))
			if one == null or one.part_of != &"" or known.has(one.id) or not (said[id] is int or said[id] is float) or float(said[id]) < 1.0:
				continue
			if one.needs.any(func(n: StringName) -> bool: return grade(n) == 0) or one.crest and book.learnt(one.path).any(func(o: Art) -> bool: return o.crest and grade(o.id) > 0):
				continue
			known[one.id] = int(clampf(float(said[id]), 1.0, one.most()))
			found = true
	var rows: Dictionary = d["worn"] if d.get("worn") is Dictionary else {}
	for side: String in worn:
		worn[side] = [&"", &"", &""]
		var top: Variant = (d["crown"] as Dictionary).get(side) if d.get("crown") is Dictionary else null
		var one := book.art(StringName(top)) if top is String or top is StringName else null
		crown[side] = one.id if one != null and one.ultimate and grade(one.id) > 0 and one.fits(side == "beast") else &""
		var row: Array = rows[side] if rows.get(side) is Array else []
		for i: int in mini(SLOTS, row.size()):
			if row[i] is String or row[i] is StringName:
				wear(StringName(row[i]), side == "beast", i)
