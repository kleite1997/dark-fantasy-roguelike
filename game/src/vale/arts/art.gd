class_name Art
extends Resource
## What an art is, apart from how it is carried out (ArtRunner), learnt (ArtKit), moved (ArtPoses) and shown (ArtsView).
## One file each in data/vale/arts. Adding one is adding a file and, if it has a body of its own, a pose.

enum Path { HUNTER, WOLF, CURSE }
enum Form { MAN, BEAST, EITHER }

@export var id: StringName
@export var name: String
@export_multiline var text: String
@export var path: Path = Path.HUNTER
@export var form: Form = Form.MAN
@export var part_of: StringName                   ## a further stage of another art: never learnt or worn by itself

@export_group("Learning")
@export var needs: Array[StringName] = []         ## arts that must be known first
@export var grades: PackedStringArray             ## what each grade lets him do; as many as there are grades
@export var costs: PackedInt32Array               ## embers for each
@export var passive: bool = false
@export var called: bool = false                  ## never on a button: only a way (ComboWays) leads to it, when the fight offers it
@export var ultimate: bool = false                ## asks for a full gauge and nothing else, and has a place of its own in each body
@export var crest: bool = false                   ## a specialisation: only one of these on each path

@export_group("Using it")
@export var stamina: float = 16.0
@export var whet: int = 3                         ## blows of his own that must land before it can be used again
@export var tires: int = 600                      ## or so many ticks
@export var on_ground: bool = true
@export var ends_hunt: bool = false
@export var stages: PackedInt32Array              ## with each grade, how many stages of it one go may have; empty: its own links say
@export var closes: bool = false                  ## a stage that ends it, and may always be taken
@export var lingers: int = 0                      ## ticks longer that whoever he parried stands open for it
@export var linger_grade: int = 2

@export_group("Ticks, 60 a second")
@export var length: int = 60
@export var tracks: int = 8                       ## until then he still turns towards who he is after
@export var turns: float = 0.075                  ## radians a tick he does so
@export var keeps_face: bool = false              ## his face stays on the one he is busy with, wherever the stick points
@export var next_prey: bool = false               ## goes for another one than the last, if there is one
@export var becomes: int = 0                      ## the tick on which he has the other body; 0: never. What follows it is done with that one
@export var vigil: int = 0                        ## from this tick he fights on as he is, and what he does stays in the air (Vigil); 0: never
@export var gathers: bool = false                 ## turns towards the middle of all he can reach, and not to one
@export var feint: int = 6                        ## until then a dodge breaks it off
@export var dodges: int = 40                      ## and again from here
@export var breaths: Array[Vector2i] = []         ## between blows, from when to when he looks again where he is going, and may leave it with a dodge
@export var hushed: Vector2i = Vector2i(-1, -1)   ## between these nothing flies, burns or trembles: only the body is seen
@export var frees: int = 48                       ## from here any other blow may follow
@export var firm: Vector2i = Vector2i(-1, -1)     ## between these, blows weaker than `bears` do not break it off
@export var bears: float = 0.0
@export var firm_grade: int = 1                   ## the grade from which it holds

@export_group("Parts")
@export var pose: StringName                      ## in ArtPoses; empty: he goes as he goes
@export var four: bool = false                    ## the wolf is down on its hands
@export var steps: Array[ArtStep] = []
@export var blows: Array[ArtBlow] = []
@export var links: Array[ArtLink] = []
@export var voice: StringName                     ## what is heard when it begins, in ValeSound
@export var heard: Dictionary = {}                ## and on these ticks of it: tick -> the sound's name
@export var bites: StringName = &"swing"          ## and when the iron goes


func fits(beast: bool) -> bool:
	return form == Form.EITHER or (form == Form.BEAST) == beast


func most() -> int:
	return grades.size()


## What is wrong with it as data, each in a few words. Empty is right.
func faults(book: ArtBook) -> Array[String]:
	var out: Array[String] = []
	if id == &"" or name == "":
		out.append("no name")
	if part_of == &"" and (grades.is_empty() or costs.size() != grades.size()):
		out.append("grades and costs do not match")
	if part_of == &"" and text == "":
		out.append("no description")
	if part_of != &"" and book.art(part_of) == null:
		out.append("part of nothing")
	for n: StringName in needs:
		if book.art(n) == null:
			out.append("needs %s, which does not exist" % n)
	if not stages.is_empty() and stages.size() != grades.size():
		out.append("stages and grades do not match")
	if passive:
		return out
	if frees > length or dodges > length or feint > dodges:
		out.append("windows outside it")
	for b: ArtBlow in blows:
		if b.last < b.first or b.last >= length:
			out.append("a blow outside it")
		if b.first < 5:
			out.append("a blow nobody can see coming")
		if not b.angles.is_empty() and b.angles.size() != b.last - b.first + 1:
			out.append("angles do not match the ticks")
	for w: Vector2i in breaths:
		if w.y < w.x or w.x <= feint or w.y >= dodges or blows.any(func(b: ArtBlow) -> bool: return b.first <= w.y and b.last >= w.x):
			out.append("a breath that is none")
	if ultimate and (blows.is_empty() or called or passive):
		out.append("an ultimate that cannot be used")
	if becomes > 0 and (becomes < 8 or becomes >= length):
		out.append("a change nobody can see coming")
	for s: ArtStep in steps:
		if s.last < s.first or s.last >= length:
			out.append("a step outside it")
	for l: ArtLink in links:
		var next := book.art(l.to)
		if next == null:
			out.append("leads to %s, which does not exist" % l.to)
		elif l.enters >= next.length or not next.blows.is_empty() and l.enters >= next.blows[0].first:
			out.append("enters %s after its blow" % l.to)
	return out
