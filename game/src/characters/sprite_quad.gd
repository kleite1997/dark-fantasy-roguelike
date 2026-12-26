class_name SpriteQuad
extends MeshInstance3D
## A 2D character drawn on a Y-billboarded quad that is lit (ADR 0007).
## Technique is chosen per run with `-- --sprite=b` (default, baked frames as textures) or
## `-- --sprite=a` (live 2D scene rendered through a SubViewport each frame), or `-- --sprite=rig`
## (option A with a Godot-native Skeleton2D rig, see RigPuppet), or `-- --sprite=art` (M1 Art Lab: painted
## layers on a data-driven rig, see ArtPuppet, with 3D effects from ArtVfx; `--character=<id>`, default seris).
## Alpha scissor keeps sorting opaque (no transparency sorting artefacts).
##
## Readability fixes from the first M0 screenshots:
## - KI-002: a billboard is edge-on to a side light, so its own shadow is a thin line. The visible quad casts
##   no shadow; a shadow-only twin quad turns to face the key light, plus a soft contact blob at the feet.
## - KI-003: sprites facing away from the key light went black. Backlight lets light through the card,
##   and a small self-lit floor keeps the silhouette readable in shade.

## Horizontal direction the key light travels (set by the scene from the main DirectionalLight3D).
static var key_light_dir: Vector3 = Vector3(0.5, 0.0, 0.85)
## How far along key_light_dir that light carries a shadow per metre of height.
static var key_light_reach: float = 0.8

const SELF_LIT: Color = Color(0.12, 0.12, 0.14)
const FLASH: Color = Color(1.0, 0.3, 0.2)

var palette: Dictionary = {}
var live: bool = false
## Set before setup() to use the art rig regardless of --sprite (Art Lab scene).
var force_art: bool = false
var _mat: StandardMaterial3D
## Render layer of pixel characters' shadow cards; torches leave it out of their shadow maps.
const SHADOW_LAYER: int = 1 << 9
## Shadow length on the ground, in heights of the character.
const SHADOW_LENGTH: float = 0.55
const LONGEST_SHADOW: float = 1.6
## Camera shake for sets whose drawings carry their own effects.
const PIXEL_SHAKE: Dictionary = {"slash_heavy": 0.2, "special_release": 0.45, "hurt": 0.12}

var _shadow: MeshInstance3D
var _shadow_mat: StandardMaterial3D
var _viewport: SubViewport
var _live_sprite: Sprite2D
var _live_weapon: Polygon2D
var _live_time: int = 0
var _puppet: RigPuppet

var _blob: MeshInstance3D
## Whole-screen impact frames: drawing -> true when the ground is dark (sheet.json "impact").
var _impacts: Dictionary = {}
## Drawings during which the room goes dark: drawing -> how dark, 0 to 1 (sheet.json "dim", one value per tick).
var _dims: Dictionary = {}
var _impact_frame: ImpactFrame
static var _blob_tex: Texture2D

## Art mode only: animation events from the puppet (slash, transform, ...), already played as VFX.
signal anim_event(event_name: String)

const ART_VIEWPORT: Vector2i = Vector2i(1000, 900)
const ART_SCALE: float = 0.75
const ART_FEET_MARGIN: float = 40.0
## Puppet height (canvas px) that ART_SCALE was tuned for (the first Seris rig).
const ART_REF_HEIGHT_PX: float = 680.0

var art: ArtPuppet
var vfx: ArtVfx
## Optional: the owner's horizontal facing, used to orient effects. Zero = guessed from view and mirror.
var facing_hint: Vector3 = Vector3.ZERO
var _art_view: String = "front"
var _art_mirrored: bool = false
var _prev_pos: Vector3 = Vector3.INF
var _px_per_m: float = 1.0
## Still-image preview (`--still=<png> [--still-back=<png>]`): a generated sprite shown on the art card,
## to judge scale, camera angle and lighting in engine before any rigging. The rig keeps running unseen.
var _still_front: Texture2D
var _still_back: Texture2D
## Pixel-art test (`--pixel=<dir with sheet.json>`): frame-by-frame pixel sprites, 4 drawn facings (no mirroring),
## nearest filtering and an integer on-screen scale. The art rig keeps running unseen for clip lengths.
const PIXEL_TINT: Color = Color(0.86, 0.84, 0.88)
const FIRE_ON_HER: float = 0.07
var _flashing: bool = false
const PIXEL_LOOPS: Array[String] = ["idle", "run", "dark_idle", "dark_run"]
var _pixel_meta: Dictionary = {}
var _pixel_tex: Dictionary = {}  # facing -> anim -> Array[Texture2D]
var _pixel_world_h: float = 1.75
## Set before setup() to show a pixel set on a plain card, without the art rig (combat units).
var pixel_dir: String = ""
## Set before setup(): the drawing takes the light of a dark place (pixel_card.gdshader) instead of a flat tint.
var scene_light: bool = false
const CARD_SHADER: Shader = preload("res://assets/shaders/pixel_card.gdshader")
var _lit: ShaderMaterial
var _sun: DirectionalLight3D
## Where each drawing touches the ground: drawing -> up to two [middle, width], in drawn pixels from her feet.
var _soles: Dictionary = {}
var _contacts: Array[MeshInstance3D] = []


func setup(p_palette: Dictionary, height: float = 1.7) -> void:
	palette = p_palette
	var mode := Args.get_value("sprite", "b")
	if force_art or mode == "art":
		_setup_art(height)
		return
	live = pixel_dir == "" and (mode == "a" or mode == "rig")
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
	if pixel_dir != "":
		_setup_pixel(height)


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
	var cam := get_viewport().get_camera_3d()
	if not _pixel_tex.is_empty() and cam != null:
		# Pixel sets stand wide, so the twin's foot line must be the drawing's, or the shadow leaves her boots. Seen
		# from here the moon shines almost along that line and would leave a sliver: the twin leans until the moon
		# throws a short, full silhouette towards the camera.
		var near := Vector3(cam.global_basis.z.x, 0.0, cam.global_basis.z.z).normalized()
		var lands := d * SHADOW_LENGTH + near * SHADOW_LENGTH * 0.9
		if _lit != null:  # among lit things it falls the way theirs do, only never so side-on that nothing is left of it
			lands = d * minf(key_light_reach, LONGEST_SHADOW)
			var depth := lands.dot(near)
			lands += near * ((-1.0 if depth < -0.1 else 1.0) * maxf(absf(depth), 0.8) - depth)
		_shadow.global_basis = Basis(Vector3.UP.cross(near), Vector3.UP + lands - d * key_light_reach, near)
		_shadow.global_position = global_position - near * 0.1  # the shadow map eats the first centimetres at her boots
		_blob.global_rotation = Vector3(0.0, atan2(near.x, near.z), 0.0)
		_take_light()
		if _lit != null:
			_show_contacts()
		return
	_shadow.global_rotation = Vector3(0.0, atan2(d.x, d.z), 0.0)


func show_frame(anim: String, view: String, mirrored: bool, index: int) -> void:
	if art != null:
		_art_view = view
		_art_mirrored = mirrored
		art.show_pose(anim, view, mirrored, index)
		if _still_front != null:
			_show_still(view, mirrored)
		if not _pixel_tex.is_empty():
			_show_pixel(anim, index)
		return
	if not _pixel_tex.is_empty():
		_show_pixel(anim, index)
		return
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
	if not _pixel_tex.is_empty():  # unshaded: tint the drawing itself
		_flashing = on
		_take_light()
		return
	_mat.emission = FLASH * 0.8 if on else SELF_LIT


## The drawing keeps its own shading, but takes some colour from the fires around her, so she belongs to the room.
func _take_light() -> void:
	if _lit != null:
		_light_edges()
		return
	var tint := PIXEL_TINT
	for l: OmniLight3D in get_tree().get_nodes_in_group("firelight"):
		var near := 1.0 - l.global_position.distance_to(global_position + Vector3.UP * 0.7) / l.omni_range
		if near > 0.0:
			tint += l.light_color * l.light_energy * near * near * FIRE_ON_HER
	tint.a = 1.0
	_mat.albedo_color = tint.lerp(FLASH, 0.6) if _flashing else tint


## The card takes the scene's own numbers, so she darkens, warms and fades with the place she stands in.
func _light_edges() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var place := get_world_3d().environment
	if place != null and place.ambient_light_source == Environment.AMBIENT_SOURCE_COLOR:
		_lit.set_shader_parameter("ambient", _strength(place.ambient_light_color, place.ambient_light_energy))
	if not is_instance_valid(_sun):
		for l: DirectionalLight3D in get_tree().root.find_children("*", "DirectionalLight3D", true, false):
			if not is_instance_valid(_sun) or l.light_energy > _sun.light_energy:
				_sun = l
	if is_instance_valid(_sun):
		_lit.set_shader_parameter("sun", _strength(_sun.light_color, _sun.light_energy if _sun.is_visible_in_tree() else 0.0))
		_lit.set_shader_parameter("sun_way", _sun.global_basis.z * cam.global_basis)
	var strongest := 0.0
	var middle := global_position + Vector3.UP * 0.7
	for l: OmniLight3D in get_tree().get_nodes_in_group("firelight"):
		var power := l.light_energy * pow(maxf(0.0, 1.0 - l.global_position.distance_to(middle) / l.omni_range), 1.5)
		if power > strongest:
			strongest = power
			_lit.set_shader_parameter("fire_way", (l.global_position - middle).normalized() * cam.global_basis)
			_lit.set_shader_parameter("fire", _strength(l.light_color, minf(power, 1.6)))
	if strongest == 0.0:
		_lit.set_shader_parameter("fire", Vector3.ZERO)
	_lit.set_shader_parameter("tint", Color.WHITE.lerp(FLASH, 0.6) if _flashing else Color.WHITE)


func _strength(color: Color, energy: float) -> Vector3:
	var c := color.srgb_to_linear()
	return Vector3(c.r, c.g, c.b) * energy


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
	_blob = blob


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


func _physics_process(delta: float) -> void:
	if art != null:
		_step_art(delta)
		return
	if not live or TimeService.tactical:
		return
	if _puppet != null:
		_puppet.step(1.0 / 60.0)
		return
	_live_time += 1
	_live_weapon.rotation = sin(_live_time * 0.12) * 0.35 - 0.3


# --- art mode (M1 Art Lab) ------------------------------------------------------------------------

func _setup_art(height: float) -> void:
	live = true
	_viewport = SubViewport.new()
	_viewport.size = ART_VIEWPORT
	_viewport.transparent_bg = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_viewport)
	art = ArtPuppet.new()
	_viewport.add_child(art)
	art.setup(Args.get_value("character", "seris"))
	# Puppets are authored at different canvas sizes: fit every one to the same on-screen height.
	var art_scale := ART_SCALE * ART_REF_HEIGHT_PX / art.height_px
	art.scale = Vector2(art_scale, art_scale)
	art.position = Vector2(ART_VIEWPORT.x * 0.5, ART_VIEWPORT.y - ART_FEET_MARGIN)
	var m_per_px := height / (art.height_px * art_scale)
	var q := QuadMesh.new()
	q.size = Vector2(ART_VIEWPORT) * m_per_px
	q.center_offset = Vector3(0.0, (ART_VIEWPORT.y * 0.5 - ART_FEET_MARGIN) * m_per_px, 0.0)
	mesh = q
	_mat = _card_material()
	_mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	_mat.backlight_enabled = true
	_mat.backlight = Color(0.22, 0.22, 0.26)
	_mat.emission_enabled = true
	_mat.emission = SELF_LIT
	_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shadow = MeshInstance3D.new()
	_shadow.mesh = q
	_shadow_mat = _card_material()
	_shadow_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	_shadow.material_override = _shadow_mat
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(_shadow)
	_add_blob(height)
	var vt := _viewport.get_texture()
	_mat.albedo_texture = vt
	_mat.emission_texture = vt
	_shadow_mat.albedo_texture = vt
	vfx = ArtVfx.new()
	vfx.card = self
	vfx.card_texture = vt
	add_child(vfx)
	art.anim_event.connect(_on_art_event)
	_px_per_m = art.height_px / height
	if Args.has("still"):
		_setup_still(height)
	if Args.has("pixel"):
		_setup_pixel(height)


func _load_still(path: String) -> Texture2D:
	var img := Image.load_from_file(path)
	if img == null or img.is_empty():
		push_error("SpriteQuad: cannot load still image %s" % path)
		return null
	img.convert(Image.FORMAT_RGBA8)
	var used := img.get_used_rect()
	if used.size.x > 0:
		img = img.get_region(used)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _setup_still(height: float) -> void:
	_still_front = _load_still(Args.get_value("still"))
	if _still_front == null:
		return
	var back_path := Args.get_value("still-back", "")
	_still_back = _load_still(back_path) if back_path != "" else _still_front
	# The cropped image spans head (hair) to boots: map its height to the character height.
	var size := _still_front.get_size()
	var q := QuadMesh.new()
	q.size = Vector2(height * size.x / size.y, height)
	q.center_offset = Vector3(0.0, height * 0.5, 0.0)
	mesh = q
	_shadow.mesh = q
	_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_shadow_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# Painted sprites carry their own shading: less light through the card keeps hues from washing out.
	_mat.backlight = Color(0.1, 0.1, 0.12)
	_show_still("front", false)


func _show_still(view: String, mirrored: bool) -> void:
	var tex := _still_back if view == "back" else _still_front
	var flip := Vector3(-1.0 if mirrored else 1.0, 1.0, 1.0)
	for m: StandardMaterial3D in [_mat, _shadow_mat]:
		m.albedo_texture = tex
		m.uv1_scale = flip
		m.uv1_offset = Vector3(1.0 if mirrored else 0.0, 0.0, 0.0)
	_mat.emission_texture = tex


func _step_art(delta: float) -> void:
	if delta <= 0.0:
		return
	var pos := global_position
	var v := Vector3.ZERO if _prev_pos == Vector3.INF else (pos - _prev_pos) / delta
	_prev_pos = pos
	if TimeService.tactical:
		return
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		var screen_x := v.dot(cam.global_basis.x) * _px_per_m
		art.external_velocity = Vector2(-screen_x if _art_mirrored else screen_x, 0.0)
	art.step(delta)


## Art mode: fit an animation clip to a gameplay action length (frames at 60 Hz). No-op in other modes.
func set_clip_frames(anim: String, frames: int) -> void:
	if art != null:
		art.clip_frames[anim] = frames


func art_facing() -> Vector3:
	if facing_hint != Vector3.ZERO:
		return facing_hint
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return Vector3.FORWARD
	var right := cam.global_basis.x * (-1.0 if _art_mirrored else 1.0)
	var toward := cam.global_basis.z * (1.0 if _art_view == "front" else -1.0)
	var f := right + toward
	f.y = 0.0
	return f.normalized()


func _on_art_event(event_name: String) -> void:
	if not (_pixel_tex.get("front_right", {}) as Dictionary).has("heavy_attack"):  # else the frames carry their own smears
		vfx.play(event_name, global_position, art_facing())
	elif PIXEL_SHAKE.has(event_name):
		vfx.shake.emit(PIXEL_SHAKE[event_name])
	if event_name == "hurt":
		set_flash(true)
		get_tree().create_timer(0.1, true, true).timeout.connect(set_flash.bind(false))
	anim_event.emit(event_name)


# --- pixel-art test -------------------------------------------------------------------------------

func _setup_pixel(height: float) -> void:
	var dir := pixel_dir if pixel_dir != "" else Args.get_value("pixel")
	var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("sheet.json")))
	if not meta is Dictionary:
		push_error("SpriteQuad: cannot read %s/sheet.json" % dir)
		return
	_pixel_meta = meta
	var size := Vector2.ZERO
	var loaded: Dictionary = {}  # file -> texture; held poses repeat the same file
	for facing: String in _pixel_meta["facings"]:
		_pixel_tex[facing] = {}
		for anim: String in _pixel_meta["facings"][facing]:
			var frames: Array[Texture2D] = []
			for f: String in _pixel_meta["facings"][facing][anim]:
				if not loaded.has(f):
					var img := _load_pixel_frame(dir, f)
					loaded[f] = ImageTexture.create_from_image(img)
					if scene_light:
						_soles[loaded[f]] = _find_soles(img)
				frames.append(loaded[f])
				size = (loaded[f] as Texture2D).get_size()
			_pixel_tex[facing][anim] = frames
			for span: Array in ((_pixel_meta.get("impact", {}) as Dictionary).get(facing, {}) as Dictionary).get(anim, []):
				for tick: int in int(span[1]):  # [first tick, ticks, 0 light or 1 dark ground]
					_impacts[frames[int(span[0]) + tick]] = int(span[2]) == 1
			var dim: Array = ((_pixel_meta.get("dim", {}) as Dictionary).get(facing, {}) as Dictionary).get(anim, [])
			for tick: int in dim.size():
				_dims[frames[tick]] = float(dim[tick])
	if not _impacts.is_empty() or not _dims.is_empty():
		_impact_frame = ImpactFrame.new()
		add_child(_impact_frame)
	# The camera looks down at PITCH_DEG and the card only turns around Y, so it is foreshortened by cos(pitch):
	# make the card taller by 1/cos so every art pixel lands on a whole number of screen pixels (see pixel_camera_size).
	_pixel_world_h = height * size.y / float(_pixel_meta["pixel_height"])
	var card_h := _pixel_world_h / cos(deg_to_rad(absf(CameraRig.pitch_deg)))
	var q := QuadMesh.new()
	q.size = Vector2(card_h * size.x / size.y, card_h)
	# "pivot" is the canvas pixel under her feet. What is drawn below it (dust, rings, a blade in the ground) would sink
	# into the floor, so the card moves straight towards the camera until its lower edge is clear of the ground: the
	# camera is orthographic, so nothing moves on screen. The shadow card stays where she stands.
	var pivot: Array = _pixel_meta.get("pivot", [size.x * 0.5, size.y])
	var px := card_h / size.y
	var below := (size.y - float(pivot[1])) * px
	var pitch := deg_to_rad(absf(CameraRig.pitch_deg))
	var lift := below / sin(pitch) * 1.05
	var feet := Vector3((size.x * 0.5 - float(pivot[0])) * px, card_h * 0.5 - below, 0.0)
	q.center_offset = feet + Vector3(0.0, sin(pitch), cos(pitch)) * lift
	mesh = q
	var shadow_card := q.duplicate() as QuadMesh
	shadow_card.center_offset = feet
	_shadow.mesh = shadow_card
	for m: StandardMaterial3D in [_mat, _shadow_mat]:
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.uv1_scale = Vector3.ONE
		m.uv1_offset = Vector3.ZERO
	# Pixel art carries its own palette and shading: draw it unshaded (slightly dimmed to sit in the night scene),
	# because scene lighting on a lit card washed the 40-colour palette out to pink.
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.albedo_color = PIXEL_TINT
	_blob.scale = Vector3(1.7, 1.0, 0.9)
	if scene_light:
		for i: int in 2:
			var patch := _blob.duplicate() as MeshInstance3D
			patch.mesh = PlaneMesh.new()
			(patch.mesh as PlaneMesh).size = Vector2.ONE
			var ink := (_blob.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
			ink.albedo_color = Color(1, 1, 1, 1.6)
			patch.material_override = ink
			add_child(patch)
			_contacts.append(patch)
	_shadow.layers = SHADOW_LAYER  # the moon only: a second shadow from every torch hides her footing
	_shadow_mat.alpha_scissor_threshold = 0.97  # effects are stored a little under full alpha: they cast no shadow
	_pixel_size_px = size.y
	if scene_light:
		_lit = ShaderMaterial.new()
		_lit.shader = CARD_SHADER
		_lit.set_shader_parameter("lift", lift)
		_lit.set_shader_parameter("feet", float(pivot[1]) / size.y)
		_lit.set_shader_parameter("tall", float(_pixel_meta["pixel_height"]))
		q.center_offset = feet
		material_override = _lit


## What stands on the ground in a drawing: the solid pixels of the last rows above her feet, as at most two patches.
func _find_soles(img: Image) -> Array:
	var pivot: Array = _pixel_meta.get("pivot", [img.get_width() * 0.5, img.get_height()])
	var patches: Array = []
	var start := -1
	var last := -9
	for x: int in img.get_width() + 5:
		var solid := false
		if x < img.get_width():
			for y: int in range(int(pivot[1]) - 3, mini(int(pivot[1]) + 2, img.get_height())):
				solid = solid or img.get_pixel(x, y).a > 0.97
		if solid:
			start = x if start < 0 else start
			last = x
		elif start >= 0 and x - last > 3:
			patches.append([(start + last + 1) * 0.5 - float(pivot[0]), last + 1 - start])
			start = -1
	patches.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	return patches.slice(0, 2)


## A dark, tight patch under each boot, so she presses on the ground instead of hovering over it.
func _show_contacts() -> void:
	var soles: Array = _soles.get(_shadow_mat.albedo_texture, [])
	var px := (mesh as QuadMesh).size.y / _pixel_size_px
	var deep := 8.0 / maxf(0.25, absf(sin(get_viewport().get_camera_3d().global_rotation.x)))  # 8 pixels tall in the picture
	for i: int in _contacts.size():
		_contacts[i].visible = i < soles.size()
		if i < soles.size():
			var side := float(soles[i][0]) * (-1.0 if _mirrored else 1.0)
			_contacts[i].position = _blob.basis.x.normalized() * side * px + _blob.basis.z.normalized() * deep * 0.1 * px + Vector3.UP * 0.05
			_contacts[i].rotation = _blob.rotation
			_contacts[i].scale = Vector3((float(soles[i][1]) + 8.0) * px, 1.0, deep * px)


## One drawing: a single image, or the set's layers stacked in order (64x64 body, then weapon and smear).
func _load_pixel_frame(dir: String, file: String) -> Image:
	var layers: Dictionary = _pixel_meta.get("layers", {})
	if layers.is_empty() or file.contains("/"):  # a folder in the name: one picture on the whole canvas
		return _load_pixel_image(dir.path_join(file))
	var canvas := Image.create_empty(int(_pixel_meta["canvas"][0]), int(_pixel_meta["canvas"][1]), false, Image.FORMAT_RGBA8)
	for layer: String in layers:
		var part := _load_pixel_image(dir.path_join(layer).path_join(file))
		canvas.blend_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), Vector2i(int(layers[layer][0]), int(layers[layer][1])))
	return canvas


## Imported textures inside the project (these also exist in an exported build), plain files outside it.
func _load_pixel_image(path: String) -> Image:
	var img: Image = (load(path) as Texture2D).get_image() if ResourceLoader.exists(path) else Image.load_from_file(path)
	img.convert(Image.FORMAT_RGBA8)
	return img


## Pixel sets only: shows a one-shot so that its hit drawing lands on the action's hit tick, whatever the action's
## length. The set names the drawing in "hits" ({clip: clip tick}); without it the clip is simply stretched.
func show_action(anim: String, tick: float, hit_tick: float, total_ticks: float) -> void:
	var frames: Array = (_pixel_tex.get(_drawn_facing(anim), {}) as Dictionary).get(anim, [])
	if frames.is_empty():
		_show_pixel(anim, int(tick))
		return
	var clip_hit := float((_pixel_meta.get("hits", {}) as Dictionary).get(anim, frames.size() * hit_tick / total_ticks))
	var at := tick / maxf(hit_tick, 1.0) * clip_hit
	if tick >= hit_tick:
		at = clip_hit + (tick - hit_tick) / maxf(total_ticks - hit_tick, 1.0) * (frames.size() - clip_hit)
	_set_pixel_texture(frames[clampi(int(at), 0, frames.size() - 1)])


func _set_pixel_texture(tex: Texture2D) -> void:
	_mat.albedo_texture = tex
	_mat.emission_texture = tex
	_shadow_mat.albedo_texture = tex
	if _lit != null:
		_lit.set_shader_parameter("card", tex)
	if _impacts.has(tex):
		var cam := get_viewport().get_camera_3d()
		var px := get_viewport().get_visible_rect().size.y / cam.size * _pixel_world_h / _pixel_size_px if cam != null else 1.0
		if art_px_on_screen > 0.0:
			px = art_px_on_screen
		_impact_frame.flash(tex, mesh, _impacts[tex], maxf(1.0, roundf(px * get_viewport().scaling_3d_scale)))
	elif float(_dims.get(tex, 0.0)) > 0.0:
		_impact_frame.dim(tex, mesh, _dims[tex])
	elif _impact_frame != null:
		_impact_frame.clear()


## Length in ticks of a one-shot in the pixel set for the way she faces, 0 when it has none.
func pixel_ticks(anim: String) -> int:
	return ((_pixel_tex.get(_drawn_facing(anim), {}) as Dictionary).get(anim, []) as Array).size()


func has_pixels() -> bool:
	return not _pixel_tex.is_empty()


var _pixel_size_px: float = 1.0
## Set by scenes with a perspective camera, where the camera's size says nothing: screen pixels per art pixel.
var art_px_on_screen: float = 0.0
var _mirrored: bool = false


## Orthographic camera size that shows one art pixel as `scale` screen pixels (pixel mode only).
func pixel_camera_size(scale: int, viewport_h: float) -> float:
	var px_per_m := _pixel_size_px * scale / _pixel_world_h
	return viewport_h / px_per_m


## Whole-number scale that shows the character close to `height_px` tall on screen, for sets of any resolution.
func pixel_scale_for(height_px: float) -> int:
	return maxi(1, roundi(height_px / float(_pixel_meta.get("pixel_height", height_px))))


func _show_pixel(anim: String, index: int) -> void:
	var facing := _drawn_facing(anim)
	var anims: Dictionary = _pixel_tex.get(facing, {})
	var key := anim if anims.has(anim) else "idle"
	var frames: Array = anims.get(key, [])
	if frames.is_empty():
		return
	var fps := float((_pixel_meta["fps"] as Dictionary).get(key, 8))
	var at := int(index * fps / 60.0)
	if key == anim and anim not in PIXEL_LOOPS:  # one-shots fill the gameplay action and hold their last frame
		var ticks := int(art.clip_frames.get(anim, 0)) if art != null else 0
		if ticks > 0:
			at = index * frames.size() / ticks
		at = mini(at, frames.size() - 1)
	var tex: Texture2D = frames[at % frames.size()]
	_set_pixel_texture(tex)


## Clips not drawn for a facing borrow another's, turned over when she looks left: the right-hand one of the same
## side of her if it exists, else the front. A stopgap to try the moves in a fight: finished clips have four drawn
## facings (ADR 0009).
func _drawn_facing(anim: String) -> String:
	var facing := _pixel_facing()
	var drawn := facing
	if anim in ((_pixel_meta.get("turned_over", {}) as Dictionary).get(facing, []) as Array):  # sheet.json prefers it
		drawn = facing.replace("left", "right")
	for other: String in [facing.replace("left", "right"), "front_right"]:
		if not (_pixel_tex.get(drawn, {}) as Dictionary).has(anim) and (_pixel_tex.get(other, {}) as Dictionary).has(anim):
			drawn = other
	_mirror_pixels(drawn != facing and facing.ends_with("left"))
	return drawn


func _mirror_pixels(on: bool) -> void:
	if on == _mirrored:
		return
	_mirrored = on
	if _lit != null:
		_lit.set_shader_parameter("mirrored", on)
	for card: QuadMesh in [mesh, _shadow.mesh]:  # she turns over around her own feet
		card.center_offset.x = -card.center_offset.x
	var mats: Array[StandardMaterial3D] = [_mat, _shadow_mat]
	if _impact_frame != null:
		mats.append(_impact_frame.card_material())
	for m: StandardMaterial3D in mats:
		m.uv1_scale = Vector3(-1.0 if on else 1.0, 1.0, 1.0)
		m.uv1_offset = Vector3(1.0 if on else 0.0, 0.0, 0.0)


## For a camera that turns freely (Horde Lab; needs scene_light): the card lies parallel to the picture, and what was
## approved for the front right stands in, turned over, for the front left and for the big moments seen from behind.
func use_free_camera() -> void:
	_pixel_tex["front_left"] = {}
	for facing: String in ["back_right", "back_left"]:
		for anim: String in ["special", "form_shift"]:
			(_pixel_tex[facing] as Dictionary).erase(anim)
	_lit.set_shader_parameter("face_view", true)
	_impact_frame.card_material().billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED


## Free camera only: size of the card so that one art pixel is one drawn pixel, in a picture of `rows` drawn rows.
func fit_to_camera(cam: Camera3D, rows: float) -> void:
	var size := (_pixel_tex["front_right"]["idle"][0] as Texture2D).get_size()
	var pivot: Array = _pixel_meta["pivot"]
	var below := size.y - float(pivot[1])
	var depth := -(cam.global_transform.affine_inverse() * global_position).z
	var px := depth * 2.0 * tan(deg_to_rad(cam.fov) * 0.5) / rows
	var q := mesh as QuadMesh
	q.size = size * px
	var side := size.x * 0.5 - float(pivot[0])
	q.center_offset = Vector3(-side if _mirrored else side, size.y * 0.5 - below, 0.0) * px
	_lit.set_shader_parameter("lift", below * px / tan(maxf(0.2, absf(cam.global_rotation.x))) * 1.05)


func _pixel_facing() -> String:
	var cam := get_viewport().get_camera_3d()
	if cam == null or facing_hint == Vector3.ZERO:
		return "front_right"
	var right := cam.global_basis.x
	var away := -cam.global_basis.z
	away.y = 0.0
	var side := "right" if facing_hint.dot(right) >= 0.0 else "left"
	var depth := "back" if facing_hint.dot(away.normalized()) > 0.0 else "front"
	return "%s_%s" % [depth, side]
