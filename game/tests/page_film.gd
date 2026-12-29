extends "res://src/vale/vale_lab.gd"
## Films the page of the three paths being used, with the gamepad's own events: from mark to mark, learning on the way.
##   xvfb-run ... godot --path game --write-movie /abs/x.avi --fixed-fps 30 res://tests/page_film.tscn -- --page=headsmans_reap --embers=600

const DOES: Array = [[30, JOY_BUTTON_A], [80, JOY_BUTTON_DPAD_RIGHT], [105, JOY_BUTTON_DPAD_RIGHT], [130, JOY_BUTTON_DPAD_DOWN], [155, JOY_BUTTON_A], [210, JOY_BUTTON_DPAD_LEFT], [240, JOY_BUTTON_A], [295, JOY_BUTTON_DPAD_UP], [320, JOY_BUTTON_A], [365, JOY_BUTTON_DPAD_RIGHT], [390, JOY_BUTTON_A], [435, JOY_BUTTON_DPAD_UP], [460, JOY_BUTTON_A], [510, JOY_BUTTON_DPAD_UP], [550, JOY_BUTTON_A]]

var _frames: int = 0


func _process(delta: float) -> void:
	super(delta)
	_frames += 1
	for d: Array in DOES:
		if d[0] == _frames:
			var e := InputEventJoypadButton.new()
			e.button_index = d[1]
			e.pressed = true
			Input.parse_input_event(e)
			print(_frames, " ", hud.page.chosen, " ", sim.tree.embers)
