extends Node
## Plays the prologue without a picture and tells what happens when. godot --headless --path game res://tests/prologue_play.tscn -- --entry=1


func _ready() -> void:
	var how := {"entry": int(Args.get_value("entry", "0")), "night": Args.get_value("night", "sit"), "well": not Args.has("wrong"), "dies": Args.has("dies"), "papers": not Args.has("unread")}
	if Args.has("word"):
		how["word"] = Array(Args.get_value("word").split(",", false)).map(func(w: String) -> Variant: return int(w) if w.is_valid_int() else w)
	var out := PrologueTest.play(how, "", true)
	print("ended after %.0f s at %s, stage %s, done %s, deaths %d" % [out[0].t / 60.0, out[0].pos, out[0].story.stage, out[1].done, out[0].deaths])
	get_tree().quit()
