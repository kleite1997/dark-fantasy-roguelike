extends "res://src/art_lab/art_lab.gd"
## Art Lab with a 3D character model (ADR 0010) in place of the 2D sprite, to judge the toon look in the
## isometric scene. Run: godot --path game res://scenes/model_lab.tscn [-- --model=res://...glb --height=1.7]
## Shows the model twice: toon shader + outline at the hero's spot, original material one cell to the right.
## If the GLB carries animations named "idle" and "walk" (test rig), they loop: walk while the hero moves.
## N cycles through every clip in the GLB (looped, for review), B goes back to automatic idle/walk.

const DEFAULT_MODEL: String = "res://assets/characters/seris3d/source/seris_trellis1_v1.glb"
const TOON: Shader = preload("res://assets/shaders/toon.gdshader")
const OUTLINE: Shader = preload("res://assets/shaders/toon_outline.gdshader")

var toon_model: Node3D
var plain_model: Node3D
var _players: Array[AnimationPlayer] = []
var _last_pos: Vector3
var _clips: PackedStringArray = []
var _clip_index: int = -1


func _ready() -> void:
	super()
	hero.sprite.visible = false
	var path := Args.get_value("model", DEFAULT_MODEL)
	var height := float(Args.get_value("height", "1.7"))
	toon_model = _spawn(path, height, true)
	toon_model.position = hero.position
	plain_model = _spawn(path, height, false)
	plain_model.position = hero.position + rig.ground_right() * 1.1
	_zoomed = Args.has("close")
	_last_pos = hero.position
	if not _players.is_empty():
		_clips = _players[0].get_animation_list()
	_play("idle")


func _physics_process(delta: float) -> void:
	super(delta)
	toon_model.position = hero.position
	var face := atan2(hero.facing.x, hero.facing.z)
	toon_model.rotation.y = face
	plain_model.rotation.y = face
	var moving := hero.position.distance_to(_last_pos) > 0.2 * delta
	_last_pos = hero.position
	if _clip_index < 0:
		_play("walk" if moving else "idle")
	if _hud != null and not _clips.is_empty():
		var clip := "auto (idle/walk)" if _clip_index < 0 else _clips[_clip_index]
		_hud.text += "\nCLIP %s   [N next, B auto]   %d clips" % [clip, _clips.size()]


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo or _clips.is_empty():
		return
	if k.keycode == KEY_N:
		_clip_index = (_clip_index + 1) % _clips.size()
		_play(_clips[_clip_index])
	elif k.keycode == KEY_B:
		_clip_index = -1


func _play(anim: String) -> void:
	for p: AnimationPlayer in _players:
		if p.has_animation(anim) and p.current_animation != anim:
			p.get_animation(anim).loop_mode = Animation.LOOP_LINEAR
			p.play(anim, 0.2)


func _spawn(path: String, height: float, toon: bool) -> Node3D:
	var scene := load(path) as PackedScene
	var root := scene.instantiate() as Node3D
	var holder := Node3D.new()
	holder.add_child(root)
	add_child(holder)
	var aabb := _aabb(root, Transform3D.IDENTITY)
	var s := height / maxf(aabb.size.y, 0.001)
	print("[model_lab] %s aabb=%s scale=%.4f toon=%s" % [path, aabb, s, toon])
	root.scale = Vector3.ONE * s
	root.position = Vector3(-aabb.get_center().x * s, -aabb.position.y * s, -aabb.get_center().z * s)
	_fix_mesh(root)
	for p: Node in root.find_children("*", "AnimationPlayer", true, false):
		_players.append(p as AnimationPlayer)
	if toon:
		_apply_toon(root)
	return holder


## TRELLIS GLBs have no normals (glTF then means flat shading) and default to metallic 1.0:
## rebuild smooth normals (vertices welded by position) and make the original material non-metallic.
func _fix_mesh(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var has_normals: bool = mi.mesh.get_surface_count() > 0 \
				and (mi.mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_NORMAL) != 0
		if has_normals:
			## Already exported with normals (Blender/Mixamo, possibly skinned): keep the mesh, fix metallic only.
			for i: int in mi.mesh.get_surface_count():
				var m := mi.get_active_material(i) as BaseMaterial3D
				if m != null:
					m = m.duplicate() as BaseMaterial3D
					m.metallic = 0.0
					mi.set_surface_override_material(i, m)
			for c: Node in n.get_children():
				_fix_mesh(c)
			return
		var out := ArrayMesh.new()
		for i: int in mi.mesh.get_surface_count():
			var st := SurfaceTool.new()
			st.create_from(mi.mesh, i)
			st.set_smooth_group(0)
			st.index()
			st.generate_normals()
			st.commit(out)
			var mat := mi.mesh.surface_get_material(i) as BaseMaterial3D
			if mat != null:
				mat = mat.duplicate() as BaseMaterial3D
				mat.metallic = 0.0
				out.surface_set_material(i, mat)
		mi.mesh = out
	for c: Node in n.get_children():
		_fix_mesh(c)


func _apply_toon(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		for i: int in mi.mesh.get_surface_count():
			var src := mi.get_active_material(i) as BaseMaterial3D
			var m := ShaderMaterial.new()
			m.shader = TOON
			if src != null and src.albedo_texture != null:
				m.set_shader_parameter("albedo_tex", src.albedo_texture)
			var o := ShaderMaterial.new()
			o.shader = OUTLINE
			m.next_pass = o
			mi.set_surface_override_material(i, m)
	for c: Node in n.get_children():
		_apply_toon(c)


func _aabb(n: Node, xf: Transform3D) -> AABB:
	var out := AABB()
	var first := true
	var t := xf
	if n is Node3D:
		t = xf * (n as Node3D).transform
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var mt := t
		## Skinned meshes are drawn in skeleton space via bind poses, not with their node transform.
		var skel := mi.get_node_or_null(mi.skeleton) as Skeleton3D
		if mi.skin != null and skel != null and skel == mi.get_parent() and mi.skin.get_bind_count() > 0:
			var bone := mi.skin.get_bind_bone(0)
			if bone < 0:
				bone = skel.find_bone(mi.skin.get_bind_name(0))
			if bone >= 0:
				var skel_t := t * mi.transform.affine_inverse()
				mt = skel_t * skel.get_bone_global_rest(bone) * mi.skin.get_bind_pose(0)
		var b := mt * mi.get_aabb()
		out = b
		first = false
	for c: Node in n.get_children():
		var cb := _aabb(c, t)
		if cb.size != Vector3.ZERO:
			out = cb if first else out.merge(cb)
			first = false
	return out
