class_name InputSetup
## Registers the PoC input actions in code so the project file stays small and reviewable.

const KEYS: Dictionary = {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"move_forward": [KEY_W, KEY_UP],
	"move_back": [KEY_S, KEY_DOWN],
	"attack": [KEY_J, KEY_K],
	"dodge": [KEY_SPACE],
	"toggle_tactical": [KEY_TAB],
	"cam_left": [KEY_Q],
	"cam_right": [KEY_E],
	"debug_toggle": [KEY_F3],
}

## Mouse buttons per action. Left click attacks in Action Mode; in Tactical Mode the
## character ignores attacks, so the same click only places move orders.
const MOUSE: Dictionary = {
	"attack": [MOUSE_BUTTON_LEFT],
}

## Actions that are recorded in replays when just pressed.
const RECORDED_PRESSES: Array[String] = ["attack", "dodge", "toggle_tactical", "cam_left", "cam_right"]


static func register() -> void:
	for action: String in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: int in KEYS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key as Key
			InputMap.action_add_event(action, ev)
		for button: int in MOUSE.get(action, []):
			var mev := InputEventMouseButton.new()
			mev.button_index = button as MouseButton
			InputMap.action_add_event(action, mev)
