class_name ArtBook
extends RefCounted
## Every art there is, read from data/vale/arts once.

const SHELF: String = "res://data/vale/arts/"

static var _one: ArtBook

var arts: Dictionary[StringName, Art] = {}


static func open() -> ArtBook:
	if _one == null:
		_one = ArtBook.new()
	return _one


func _init() -> void:
	var files := ResourceLoader.list_directory(SHELF)
	files.sort()
	for file: String in files:
		var one := load(SHELF + file) as Art
		if one != null:
			arts[one.id] = one


func art(id: StringName) -> Art:
	return arts.get(id)


## The art he learnt, for one of its later stages.
func root(one: Art) -> Art:
	return one if one.part_of == &"" else art(one.part_of)


## Those that can be learnt, of one path or of all.
func learnt(path: int = -1) -> Array[Art]:
	var out: Array[Art] = []
	for one: Art in arts.values():
		if one.part_of == &"" and (path < 0 or one.path == path):
			out.append(one)
	return out


func faults() -> Array[String]:
	var out: Array[String] = []
	for one: Art in arts.values():
		for f: String in one.faults(self):
			out.append("%s: %s" % [one.id, f])
	return out
