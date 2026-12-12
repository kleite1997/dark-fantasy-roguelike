extends Node
## Single source of gameplay randomness. Seeded so runs and replays are reproducible.

var seed_value: int = 1337
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	reset(seed_value)


func reset(new_seed: int) -> void:
	seed_value = new_seed
	_rng.seed = new_seed


func randf_range(from: float, to: float) -> float:
	return _rng.randf_range(from, to)


func randi_range(from: int, to: int) -> int:
	return _rng.randi_range(from, to)
