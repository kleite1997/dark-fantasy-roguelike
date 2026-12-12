extends Node3D
## M0 Proof of Concept scene, built in code: isometric arena, one character, dummies, tactical overlay.
## `-- --perf` adds 8 scripted characters for the 60 FPS test (ADR 0007).

const ARENA_PATH: String = "res://data/arenas/poc_arena.json"
const FRAME_DATA_PATH: String = "res://data/combat/poc_frame_data.json"
const HERO_PALETTE: Dictionary = {
	"id": "hero", "skin": Color(0.96, 0.86, 0.80), "hair": Color(0.86, 0.86, 0.92),
	"cloth": Color(0.16, 0.10, 0.20), "accent": Color(0.85, 0.15, 0.20)
}

var arena: Arena
var grid: TacticalGrid
var rig: CameraRig
var player: PocCharacter


func _ready() -> void:
	_build_environment()
	arena = Arena.new()
	arena.name = "Arena"
	add_child(arena)
	arena.load_from_json(ARENA_PATH)
	grid = TacticalGrid.new(arena)
	var frame_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FRAME_DATA_PATH))

	rig = CameraRig.new()
	rig.name = "CameraRig"
	add_child(rig)

	player = PocCharacter.new()
	player.name = "Player"
	player.setup(rig, arena, grid, frame_data, HERO_PALETTE)
	var start: Array = arena.data["player_start"]
	player.position = arena.cell_center(Vector2i(int(start[0]), int(start[1]))) + Vector3(0, 0.05, 0)
	add_child(player)
	rig.target = player

	var i := 0
	for d: Array in arena.data["dummies"]:
		var dummy := TrainingDummy.new()
		dummy.name = "Dummy%d" % i
		dummy.position = arena.cell_center(Vector2i(int(d[0]), int(d[1])))
		add_child(dummy)
		i += 1

	if Args.has("perf"):
		_spawn_perf_crowd(frame_data)

	var overlay := GridOverlay.new()
	overlay.name = "GridOverlay"
	add_child(overlay)
	overlay.setup(arena, grid, player, rig.camera)

	var dbg := DebugOverlay.new()
	dbg.player = player
	add_child(dbg)


func _physics_process(_delta: float) -> void:
	if Replay.just_pressed("toggle_tactical"):
		TimeService.set_tactical(not TimeService.tactical)


func _spawn_perf_crowd(frame_data: Dictionary) -> void:
	for k: int in 8:
		var c := PocCharacter.new()
		c.name = "Crowd%d" % k
		var pal := HERO_PALETTE.duplicate()
		pal["id"] = "crowd%d" % (k % 3)
		pal["cloth"] = [Color(0.2, 0.25, 0.35), Color(0.3, 0.12, 0.1), Color(0.15, 0.2, 0.12)][k % 3]
		c.setup(rig, arena, grid, frame_data, pal)
		var cx := 3.5 + (k % 4) * 1.6
		var cz := 7.5 + (k / 4) * 1.6
		c.scripted_circle = Vector3(cx, cz, k * 0.7)
		c.position = Vector3(cx, 1.0, cz)
		add_child(c)


func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.045, 0.06)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.32, 0.42)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "Moon"
	sun.rotation_degrees = Vector3(-55.0, -30.0, 0.0)
	sun.light_color = Color(0.8, 0.82, 1.0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	add_child(sun)
	var travel := -sun.basis.z
	SpriteQuad.key_light_dir = Vector3(travel.x, 0.0, travel.z).normalized()
	var torch := OmniLight3D.new()
	torch.name = "Torch"
	torch.position = Vector3(8.5, 2.2, 2.5)
	torch.light_color = Color(1.0, 0.55, 0.25)
	torch.light_energy = 2.5
	torch.omni_range = 5.0
	torch.shadow_enabled = true
	add_child(torch)
