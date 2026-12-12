class_name SpriteQuad
extends MeshInstance3D
## A 2D character drawn on a Y-billboarded quad that is lit and casts shadows (ADR 0007 option B).
## Alpha scissor keeps sorting opaque (no transparency sorting artefacts) and gives cut-out shadows.

var palette: Dictionary = {}
var _mat: StandardMaterial3D


func setup(p_palette: Dictionary, height: float = 1.7) -> void:
	palette = p_palette
	var q := QuadMesh.new()
	q.size = Vector2(height * PlaceholderArt.W / PlaceholderArt.H, height)
	q.center_offset = Vector3(0.0, height * 0.5, 0.0)
	mesh = q
	_mat = StandardMaterial3D.new()
	_mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	_mat.alpha_scissor_threshold = 0.5
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_mat.roughness = 1.0
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func show_frame(anim: String, view: String, mirrored: bool, index: int) -> void:
	_mat.albedo_texture = PlaceholderArt.texture(palette, anim, view, mirrored, index)


func set_flash(on: bool) -> void:
	_mat.emission_enabled = on
	_mat.emission = Color(1.0, 0.3, 0.2)
	_mat.emission_energy_multiplier = 0.8
