class_name Comfort
extends RefCounted
## How much of what is hard on the eyes a player wants, 0 (none) to 1 (as made). Read by whoever draws; the settings write it.

static var flashes: float = 0.0 if Args.has("no-flash") else 1.0   # sudden light: struck foes going pale, bright cores
static var impact: float = 0.0 if Args.has("no-flash") else 1.0    # impact frames: ink, lines, bending
static var shake: float = 1.0                                       # the camera

const SETTINGS: String = "user://settings.cfg"
const ALL: Array[String] = ["flashes", "impact", "shake"]


static func level(what: String) -> float:
	return {"flashes": flashes, "impact": impact, "shake": shake}[what]


static func put(what: String, much: float) -> void:
	much = clampf(snappedf(much, 0.25), 0.0, 1.0)
	match what:
		"flashes":
			flashes = much
		"impact":
			impact = much
		"shake":
			shake = much


static func keep() -> void:
	var file := ConfigFile.new()
	file.load(SETTINGS)
	for what: String in ALL:
		file.set_value("comfort", what, level(what))
	file.save(SETTINGS)


## What was chosen last time. Films and tests are always made with everything on, or with --no-flash.
static func recall() -> void:
	var file := ConfigFile.new()
	if Args.has("no-flash") or Args.has("capture-frames") or Args.has("bot") or file.load(SETTINGS) != OK:
		return
	for what: String in ALL:
		put(what, float(file.get_value("comfort", what, 1.0)))
