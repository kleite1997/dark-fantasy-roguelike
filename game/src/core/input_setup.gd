class_name InputSetup
## Registers the PoC input actions in code so the project file stays small and reviewable.

const KEYS: Dictionary = {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"move_forward": [KEY_W, KEY_UP],
	"move_back": [KEY_S, KEY_DOWN],
	"attack": [KEY_J],
	"heavy": [KEY_K],
	"special": [KEY_F],
	"resonate": [KEY_R],
	"pact": [KEY_T],
	"swap_1": [KEY_1],
	"swap_2": [KEY_2],
	"swap_3": [KEY_3],
	"dilate": [KEY_SHIFT],
	"omen_toggle": [KEY_O],
	"restart": [KEY_F2],
	"mode_a": [KEY_F5],
	"mode_b": [KEY_F6],
	"mode_c": [KEY_F7],
	"mode_d": [KEY_F8],
	"mode_e": [KEY_F9],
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
	"heavy": [MOUSE_BUTTON_RIGHT],
	"stance_next": [MOUSE_BUTTON_WHEEL_UP],
	"stance_prev": [MOUSE_BUTTON_WHEEL_DOWN],
}

## Actions that are recorded in replays when just pressed.
const RECORDED_PRESSES: Array[String] = [
	"attack", "heavy", "special", "resonate", "dodge", "toggle_tactical", "cam_left", "cam_right",
	"swap_1", "swap_2", "swap_3", "omen_toggle", "restart", "mode_a", "mode_b", "mode_c", "mode_d", "mode_e",
	"stance_next", "stance_prev", "pact",
]

## Actions that are recorded in replays while held (sampled every physics frame).
const RECORDED_HOLDS: Array[String] = ["dilate", "toggle_tactical"]


static func register() -> void:
	var actions: Array = KEYS.keys()
	for a: String in MOUSE:
		if not a in actions:
			actions.append(a)
	for action: String in actions:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: int in KEYS.get(action, []):
			var ev := InputEventKey.new()
			ev.physical_keycode = key as Key
			InputMap.action_add_event(action, ev)
		for button: int in MOUSE.get(action, []):
			var mev := InputEventMouseButton.new()
			mev.button_index = button as MouseButton
			InputMap.action_add_event(action, mev)
