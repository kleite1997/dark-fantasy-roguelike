class_name TrainingDummy
extends StaticBody3D
## Target for attack tests. Counts hits; flashes when struck.

const PALETTE: Dictionary = {
	"id": "dummy", "skin": Color(0.55, 0.5, 0.45), "hair": Color(0.25, 0.2, 0.18),
	"cloth": Color(0.42, 0.12, 0.12), "accent": Color(0.9, 0.7, 0.3)
}

var hp: int = 100
var hits: int = 0
var _flash: int = 0
var _sprite: SpriteQuad
var _label: Label3D


func _ready() -> void:
	add_to_group("hittable")
	add_to_group("state_dump")
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.3
	cyl.height = 1.6
	shape.shape = cyl
	shape.position.y = 0.8
	add_child(shape)
	_sprite = SpriteQuad.new()
	add_child(_sprite)
	_sprite.setup(PALETTE, 1.6)
	_sprite.show_frame("idle", "front", false, 0)
	_label = Label3D.new()
	_label.position.y = 2.0
	_label.pixel_size = 0.006
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	add_child(_label)
	_update_label()


func take_hit(damage: int) -> void:
	hp = maxi(hp - damage, 0)
	hits += 1
	_flash = 8
	_sprite.set_flash(true)
	_update_label()


func _physics_process(_delta: float) -> void:
	if _flash > 0:
		_flash -= 1
		if _flash == 0:
			_sprite.set_flash(false)


func get_state_string() -> String:
	return "%s hp=%d hits=%d" % [name, hp, hits]


func _update_label() -> void:
	_label.text = "Training Dummy  %d HP" % hp
