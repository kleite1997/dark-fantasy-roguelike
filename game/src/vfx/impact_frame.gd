class_name ImpactFrame
extends Node3D
## Whole-screen impact frame around a pixel-art character: two flat tones for a few ticks, her drawing on top.
## Pixel sets list the ticks in "impact" (sheet.json). `--no-flash` (and later a game option) turns them off for
## players who are sensitive to flashing light; the drawing itself still changes.

const SHADER: Shader = preload("res://assets/shaders/impact_frame.gdshader")
const PAPER: Color = Color(0.957, 1.0, 0.965)
const INK: Color = Color(0.2, 0.04, 0.09)

static var enabled: bool = true

var _screen: MeshInstance3D
var _card: MeshInstance3D
var _screen_mat: ShaderMaterial
var _card_mat: StandardMaterial3D


func _init() -> void:
	enabled = not Args.has("no-flash")
	visible = false
	_screen_mat = ShaderMaterial.new()
	_screen_mat.shader = SHADER
	_screen_mat.render_priority = 100
	_screen = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	_screen.mesh = quad
	_screen.material_override = _screen_mat
	_screen.extra_cull_margin = 16384.0
	_screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_screen)
	_card_mat = StandardMaterial3D.new()
	_card_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_card_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_card_mat.albedo_color = SpriteQuad.PIXEL_TINT
	_card_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_card_mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	_card_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_card_mat.no_depth_test = true
	_card_mat.disable_fog = true
	_card_mat.render_priority = 101
	_card = MeshInstance3D.new()
	_card.material_override = _card_mat
	_card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_card)


## `dark`: light lines on ink instead of ink on paper. `card` is the character's own quad.
func flash(drawing: Texture2D, card: Mesh, dark: bool, screen_px_per_art_px: float) -> void:
	visible = enabled
	if not enabled:
		return
	_card.mesh = card
	_card_mat.albedo_texture = drawing
	_screen_mat.set_shader_parameter("veil", 0.0)
	_screen_mat.set_shader_parameter("paper", INK if dark else PAPER)
	_screen_mat.set_shader_parameter("ink", PAPER if dark else INK)
	_screen_mat.set_shader_parameter("seed", 40.0 if dark else 0.0)
	_screen_mat.set_shader_parameter("cell", maxf(1.0, screen_px_per_art_px))
	var view := get_viewport()
	var cam := view.get_camera_3d()
	if cam != null:
		var at := cam.unproject_position(global_position + Vector3.UP * 0.9 + cam.global_basis.x * 0.7)
		var size := view.get_visible_rect().size
		_screen_mat.set_shader_parameter("center", at / size)


## The room goes dark around her, 0 to 1. Not a flash, so it stays on with `--no-flash`.
func dim(drawing: Texture2D, card: Mesh, amount: float) -> void:
	visible = true
	_card.mesh = card
	_card_mat.albedo_texture = drawing
	_screen_mat.set_shader_parameter("veil", amount)


func card_material() -> StandardMaterial3D:
	return _card_mat


func clear() -> void:
	visible = false
