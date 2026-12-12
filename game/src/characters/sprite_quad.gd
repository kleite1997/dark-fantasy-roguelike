class_name SpriteQuad
extends MeshInstance3D
## A 2D character drawn on a Y-billboarded quad that is lit (ADR 0007).
## Technique is chosen per run with `-- --sprite=b` (default, baked frames as textures) or
## `-- --sprite=a` (live 2D scene rendered through a SubViewport each frame), or `-- --sprite=rig`
## (option A with a Godot-native Skeleton2D rig, see RigPuppet).
## Alpha scissor keeps sorting opaque (no transparency sorting artefacts).
##
## Readability fixes from the first M0 screenshots:
## - KI-002: a billboard is edge-on to a side light, so its own shadow is a thin line. The visible quad casts
##   no shadow; a shadow-only twin quad turns to face the key light, plus a soft contact blob at the feet.
## - KI-003: sprites facing away from the key light went black. Backlight lets light through the card,
##   and a small self-lit floor keeps the silhouette readable in shade.

## Horizontal direction the key light travels (set by the scene from the main DirectionalLight3D).
static var key_light_dir: Vector3 = Vector3(0.5, 0.0, 0.85)

const SELF_LIT: Color = Color(0.12, 0.12, 0.14)
const FLASH: Color = Color(1.0, 0.3, 0.2)

var palette: Dictionary = {}
var live: bool = false
var _mat: StandardMaterial3D
var _shadow: MeshInstance3D
var _shadow_mat: StandardMaterial3D
var _viewport: SubViewport
var _live_sprite: Sprite2D
var _live_weapon: Polygon2D
var _live_time: int = 0
var _puppet: RigPuppet

static var _blob_tex: Texture2D


func setup(p_palette: Dictionary, height: float = 1.7) -> void:
	palette = p_palette
	var mode := Args.get_value("sprite", "b")
	live = mode == "a" or mode == "rig"
	var q := QuadMesh.new()
	q.size = Vector2(height * PlaceholderArt.W / PlaceholderArt.H, height)
	q.center_offset = Vector3(0.0, height * 0.5, 0.0)
	mesh = q
	_mat = _card_material()
	_mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	_mat.backlight_enabled = true
	_mat.backlight = Color(0.3, 0.3, 0.34)
	_mat.emission_enabled = true
	_mat.emission = SELF_LIT
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	_shadow = MeshInstance3D.new()
	_shadow.mesh = q
	_shadow_mat = _card_material()
	_shadow.material_override = _shadow_mat
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(_shadow)
	_add_blob(height)
	if live:
		_build_viewport(mode == "rig")


func _card_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.roughness = 1.0
	return m


func _process(_delta: float) -> void:
	# Shadow twin faces the key light so its shadow is the full silhouette, whatever the camera angle.
	var d := key_light_dir
	_shadow.global_rotation = Vector3(0.0, atan2(d.x, d.z), 0.0)


func show_frame(anim: String, view: String, mirrored: bool, index: int) -> void:
	if not PlaceholderArt.FRAMES.has(anim):  # M1 names (heavy_attack, hurt, special) on placeholder art
		anim = {"heavy_attack": "attack", "special": "attack", "hurt": "dodge"}.get(anim, "idle")
		index = mini(index, int(PlaceholderArt.FRAMES[anim]) - 1)
	var tex := PlaceholderArt.texture(palette, anim, view, mirrored, index)
	if _puppet != null:
		_puppet.show_pose(anim, view, mirrored, index)
		return
	if live:
		_live_sprite.texture = tex
		_live_weapon.scale.x = -1.0 if mirrored else 1.0
		_live_weapon.visible = view == "front"
		return
	_mat.albedo_texture = tex
	_mat.emission_texture = tex
	_shadow_mat.albedo_texture = tex


func set_flash(on: bool) -> void:
	_mat.emission = FLASH * 0.8 if on else SELF_LIT


func _add_blob(height: float) -> void:
	if _blob_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(0, 0, 0, 0.55))
		g.set_color(1, Color(0, 0, 0, 0))
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(1.0, 0.5)
		gt.width = 64
		gt.height = 64
		_blob_tex = gt
	var blob := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(height * 0.5, height * 0.38)
	blob.mesh = pm
	blob.position.y = 0.02
	var bm := StandardMaterial3D.new()
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.albedo_texture = _blob_tex
	bm.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
	blob.material_override = bm
	blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(blob)


## Option A: a live 2D scene (here a frame sprite plus a procedurally swung weapon standing in for a
## skeletal rig) rendered to a SubViewport every frame and used as the card texture.
func _build_viewport(rig: bool) -> void:
	_viewport = SubViewport.new()
	_viewport.size = RigPuppet.SIZE if rig else Vector2i(PlaceholderArt.W, PlaceholderArt.H)
	_viewport.transparent_bg = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_viewport)
	if rig:
		_puppet = RigPuppet.new()
		_viewport.add_child(_puppet)
		_puppet.setup(palette)
	else:
		_build_live_sprite()
	var vt := _viewport.get_texture()
	_mat.albedo_texture = vt
	_mat.emission_texture = vt
	_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	_shadow_mat.albedo_texture = vt
	_shadow_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR


func _build_live_sprite() -> void:
	_live_sprite = Sprite2D.new()
	_live_sprite.centered = false
	_viewport.add_child(_live_sprite)
	_live_weapon = Polygon2D.new()
	_live_weapon.polygon = PackedVector2Array([Vector2(0, -3), Vector2(46, -2), Vector2(50, 0), Vector2(46, 2), Vector2(0, 3)])
	_live_weapon.color = Color(0.8, 0.82, 0.9)
	_live_weapon.position = Vector2(PlaceholderArt.W * 0.5 + 18, 108)
	_viewport.add_child(_live_weapon)


func _physics_process(_delta: float) -> void:
	if not live or TimeService.tactical:
		return
	if _puppet != null:
		_puppet.step(1.0 / 60.0)
		return
	_live_time += 1
	_live_weapon.rotation = sin(_live_time * 0.12) * 0.35 - 0.3
