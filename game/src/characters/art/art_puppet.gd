class_name ArtPuppet
extends Node2D
## Data-driven 2D skeletal character built at runtime from painted layers (M1 Art Lab).
## Reads data/characters/<id>/rig.json (bones, parts, springs), assets/characters/<id>/parts/*.png +
## parts.json (made by tools/art_pipeline/build_parts.py) and data/characters/<id>/anims.json.
## - rigid parts are Sprite2D children of Bone2D; cloth and hair are skinned Polygon2D grids with automatic
##   distance weights (mesh deformation);
## - secondary motion (cape, hair, tabard, lantern) is a deterministic damped spring per bone, advanced with
##   the fixed physics step, so replays stay identical;
## - front/back three-quarter views swap parts and draw order; left facings mirror the whole puppet;
## - the transformable weapon is driven by one animated value, `reaper` (0 = blade, 1 = reaper);
## - animation events (slash, transform, ...) are emitted as `anim_event` for VFX and sound.
## Origin (0, 0) is the point between the feet on the ground.

signal anim_event(event_name: String)

const REAPER_SLIDE: float = 150.0

var rig: Dictionary = {}
var anims: Dictionary = {}
var skeleton: Skeleton2D
var player: AnimationPlayer
var bones: Dictionary = {}
var view: String = "front"
var current: String = ""
var mirrored: bool = false
var reaper: float = 0.0
## Velocity of the character in puppet pixels per second, in the puppet's own (facing) space: +x is forward.
var external_velocity: Vector2 = Vector2.ZERO
var height_px: float = 680.0
## Optional per-animation duration in physics frames (gameplay frame data); the clip is time-scaled to fit.
var clip_frames: Dictionary = {}
var _speed: float = 1.0
var _clip_time: float = 0.0

var _origin: Vector2
var _space: Dictionary = {}
var _parts: Array[Dictionary] = []
var _springs: Array[Dictionary] = []
var _weapon_rest: Transform2D
var _frame: int = 0


func setup(character_id: String) -> void:
	rig = _json("res://data/characters/%s/rig.json" % character_id)
	anims = _json("res://data/characters/%s/anims.json" % character_id)
	var src: String = rig["source"]
	var meta: Dictionary = _json(src + "parts/parts.json")
	height_px = float(rig["height_px"])
	_origin = _v(rig["origin"])
	skeleton = Skeleton2D.new()
	skeleton.name = "Skeleton"
	add_child(skeleton)
	_build_bones()
	var tex_scale := float(meta["scale"])
	for p: Dictionary in rig["parts"]:
		var info: Dictionary = meta["parts"][p["name"]]
		var tex := _texture(src + "parts/%s.png" % p["name"])
		var node: Node2D
		if p.has("mesh"):
			node = _build_mesh(p, info, tex, tex_scale)
		else:
			node = _build_sprite(p, info, tex, tex_scale)
		_parts.append({"node": node, "z": p["z"]})
	for b: Bone2D in bones.values():
		b.rest = b.transform
	_weapon_rest = (bones["weapon"] as Bone2D).transform
	for chain_name: String in rig["springs"]:
		var s: Dictionary = rig["springs"][chain_name]
		var chain: Array[Bone2D] = []
		for bn: String in s["bones"]:
			chain.append(bones[bn])
		_springs.append({"bones": chain, "p": s, "theta": [], "omega": [], "prev": Vector2.INF, "vel": Vector2.ZERO})
		for i: int in chain.size():
			(_springs[-1]["theta"] as Array).append(0.0)
			(_springs[-1]["omega"] as Array).append(0.0)
	player = AnimationPlayer.new()
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.callback_mode_method = AnimationMixer.ANIMATION_CALLBACK_MODE_METHOD_IMMEDIATE
	add_child(player)
	player.add_animation_library("", _build_library())
	_apply_view()


## Same contract as SpriteQuad.show_frame. Like RigPuppet, only `attack` restarts when asked again with index 0
## (combo chains); other clips restart only when the animation name changes.
func show_pose(anim: String, p_view: String, p_mirrored: bool, index: int) -> void:
	if not player.has_animation(anim):
		anim = "idle"
	if p_view != view:
		view = p_view
		_apply_view()
	mirrored = p_mirrored
	scale.x = -absf(scale.x) if mirrored else absf(scale.x)
	var restart := index == 0 and anim == "attack" and anim == current and player.current_animation_position > 0.1
	if anim != current or restart:
		current = anim
		var blend := float((anims[anim] as Dictionary).get("blend_in", 0.08))
		if restart:
			player.stop()
		player.play(anim, blend)
		player.advance(0.0)
		_clip_time = -0.001
		_speed = 1.0
		if clip_frames.has(anim) and int(clip_frames[anim]) > 0:
			_speed = animation_length(anim) / (int(clip_frames[anim]) / 60.0)


func step(delta: float) -> void:
	_frame += 1
	var before := _clip_time
	player.advance(delta * _speed)
	var now := player.current_animation_position
	if now < before:  # looped
		_fire_events(current, before, animation_length(current) + 0.001)
		before = -0.001
	_fire_events(current, before, now)
	_clip_time = now
	_apply_weapon_form()
	_step_springs(delta)


## Puts cloth and hair back at rest (after a teleport, or between captures).
func reset_springs() -> void:
	for s: Dictionary in _springs:
		s["prev"] = Vector2.INF
		s["vel"] = Vector2.ZERO
		for i: int in (s["theta"] as Array).size():
			s["theta"][i] = 0.0
			s["omega"][i] = 0.0


func animation_length(anim: String) -> float:
	return float((anims.get(anim, {}) as Dictionary).get("length", 0.0))


# --- build ----------------------------------------------------------------------------------------

static func _json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert(parsed is Dictionary, "invalid JSON: " + path)
	return parsed


static func _v(a: Array) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))


static var _tex_cache: Dictionary = {}


static func _texture(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path]
	var img := (load(path) as Texture2D).get_image()
	img.decompress()
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_tex_cache[path] = tex
	return tex


func _build_bones() -> void:
	for b: Dictionary in rig["bones"]:
		var bone := Bone2D.new()
		bone.name = b["name"]
		bone.set_autocalculate_length_and_angle(false)
		bone.set_length(16.0)
		var parent_name: String = b["parent"]
		var parent: Node = skeleton if parent_name == "" else bones[parent_name]
		var parent_space: Vector2 = _origin if parent_name == "" else _space[parent_name]
		bone.position = _v(b["at"]) - parent_space
		bone.rotation = deg_to_rad(float(b.get("rot", 0.0)))
		parent.add_child(bone)
		bones[b["name"]] = bone
		_space[b["name"]] = _v(b["frame"]) if b.has("frame") else _v(b["at"])


func _build_sprite(p: Dictionary, info: Dictionary, tex: Texture2D, tex_scale: float) -> Node2D:
	var s := Sprite2D.new()
	s.name = p["name"]
	s.texture = tex
	s.centered = false
	s.scale = Vector2.ONE / tex_scale
	s.position = _v(info["origin"]) - (_space[p["bone"]] as Vector2)
	(bones[p["bone"]] as Bone2D).add_child(s)
	return s


## Skinned grid over the part's bounding box; each vertex is weighted to the listed bone segments by
## inverse distance (a cheap stand-in for "automatic weights").
func _build_mesh(p: Dictionary, info: Dictionary, tex: Texture2D, tex_scale: float) -> Node2D:
	var m: Dictionary = p["mesh"]
	var cols := int(m["cols"])
	var rows := int(m["rows"])
	var o := _v(info["origin"])
	var size := _v(info["size"])
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for j: int in rows + 1:
		for i: int in cols + 1:
			var c := o + size * Vector2(float(i) / cols, float(j) / rows)
			pts.append(c - _origin)
			uvs.append((c - o) * tex_scale)
	var polys: Array = []
	for j: int in rows:
		for i: int in cols:
			var a := j * (cols + 1) + i
			polys.append(PackedInt32Array([a, a + 1, a + cols + 2, a + cols + 1]))
	var poly := Polygon2D.new()
	poly.name = p["name"]
	poly.texture = tex
	poly.polygon = pts
	poly.uv = uvs
	poly.polygons = polys
	add_child(poly)
	poly.skeleton = poly.get_path_to(skeleton)
	var segs: Array = m["bones"]
	var weights: Array[PackedFloat32Array] = []
	for s: Array in segs:
		weights.append(PackedFloat32Array())
	for k: int in pts.size():
		var c := pts[k] + _origin
		var ws: Array[float] = []
		var total := 0.0
		for s: Array in segs:
			var a: Vector2 = _bone_canvas_pos(s[0])
			var d := c.distance_to(Geometry2D.get_closest_point_to_segment(c, a, Vector2(float(s[1]), float(s[2]))))
			var w := 1.0 / pow(d + 12.0, 3.0)
			ws.append(w)
			total += w
		for n: int in segs.size():
			weights[n].append(ws[n] / total)
	for n: int in segs.size():
		poly.add_bone(poly.get_path_to(bones[segs[n][0]]), weights[n])
	return poly


func _bone_canvas_pos(bone_name: String) -> Vector2:
	for b: Dictionary in rig["bones"]:
		if b["name"] == bone_name:
			return _v(b["at"])
	return Vector2.ZERO


func _apply_view() -> void:
	for p: Dictionary in _parts:
		var n: Node2D = p["node"]
		var z: Dictionary = p["z"]
		n.visible = z.has(view)
		if n.visible:
			n.z_index = int(z[view])


# --- animation ------------------------------------------------------------------------------------

func _loops(anim: String) -> bool:
	return bool((anims.get(anim, {}) as Dictionary).get("loop", false))


func _build_library() -> AnimationLibrary:
	var lib := AnimationLibrary.new()
	for anim_name: String in anims:
		if anim_name.begins_with("_"):
			continue
		var d: Dictionary = anims[anim_name]
		var a := Animation.new()
		a.length = float(d["length"])
		a.loop_mode = Animation.LOOP_LINEAR if bool(d.get("loop", false)) else Animation.LOOP_NONE
		var interp := Animation.INTERPOLATION_CUBIC if d.get("interp", "cubic") == "cubic" else Animation.INTERPOLATION_LINEAR
		var tracks: Dictionary = d.get("bones", {})
		for bone_name: String in tracks:
			var bone: Bone2D = bones[bone_name]
			var path := str(get_path_to(bone))
			var tr: Dictionary = tracks[bone_name]
			if tr.has("rot"):
				var t := _value_track(a, path + ":rotation", interp)
				for k: Array in tr["rot"]:
					a.track_insert_key(t, float(k[0]), bone.rotation + deg_to_rad(float(k[1])))
			if tr.has("pos"):
				var t2 := _value_track(a, path + ":position", interp)
				for k: Array in tr["pos"]:
					a.track_insert_key(t2, float(k[0]), bone.position + Vector2(float(k[1]), float(k[2])))
		# every clip owns the weapon form, so cancelling a reaper move (dodge, hurt) returns to the blade
		var tw := _value_track(a, ".:reaper", Animation.INTERPOLATION_LINEAR)
		for k: Array in d.get("reaper", [[0.0, 0.0]]):
			a.track_insert_key(tw, float(k[0]), float(k[1]))
		lib.add_animation(anim_name, a)
	return lib


func _value_track(a: Animation, path: String, interp: Animation.InterpolationType) -> int:
	var t := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(t, NodePath(path))
	a.value_track_set_update_mode(t, Animation.UPDATE_CONTINUOUS)
	a.track_set_interpolation_type(t, interp)
	return t


## Fires the clip's events whose time falls in (from, to]. Done here rather than with method tracks so events
## fire exactly once per pass on the manual, fixed-tick advance (method tracks did not fire with manual mode).
func _fire_events(anim: String, from: float, to: float) -> void:
	for k: Array in (anims[anim] as Dictionary).get("events", []):
		var t := float(k[0])
		if (t > from and t <= to) or (from < 0.0 and t <= 0.0 and to >= 0.0):
			anim_event.emit(str(k[1]))


## Weapon transformation: the blade folds 90 degrees at the hinge into a reaper's edge, the shaft
## telescopes out of the pommel, and the grip slides forward so the hand ends up on the shaft.
func _apply_weapon_form() -> void:
	var r := clampf(reaper, 0.0, 1.0)
	var e := r * r * (3.0 - 2.0 * r)
	(bones["blade"] as Bone2D).rotation = e * PI * 0.5
	var shaft: Bone2D = bones["shaft"]
	shaft.scale = Vector2(lerpf(0.02, 1.0, e), 1.0)
	shaft.visible = e > 0.01
	var w: Bone2D = bones["weapon"]
	w.position = _weapon_rest.origin + Vector2.RIGHT.rotated(w.rotation) * REAPER_SLIDE * e


# --- secondary motion -----------------------------------------------------------------------------

func _step_springs(dt: float) -> void:
	if dt <= 0.0:
		return
	var inv := (get_global_transform()).affine_inverse()
	var t := _frame * dt
	for s: Dictionary in _springs:
		var chain: Array[Bone2D] = s["bones"]
		var p: Dictionary = s["p"]
		var parent: Node2D = chain[0].get_parent()
		var local := inv * parent.get_global_transform()
		var anchor := local.origin
		var vel := Vector2.ZERO
		if s["prev"] != Vector2.INF:
			vel = (anchor - (s["prev"] as Vector2)) / dt
		var acc := (vel - (s["vel"] as Vector2)) / dt
		s["prev"] = anchor
		s["vel"] = vel
		if not vel.is_finite():
			vel = Vector2.ZERO
			s["vel"] = vel
			acc = Vector2.ZERO
		var rel_v := vel.x + external_velocity.x
		var parent_rot := local.get_rotation()
		var limit := float(p["limit"])
		for i: int in chain.size():
			var target := float(p["drag"][i]) * rel_v + float(p["inertia"][i]) * acc.x
			target += float(p["wind"][i]) * sin(t * 1.7 + i * 0.9)
			if i == 0:
				target -= rad_to_deg(parent_rot) * float(p["gravity"])
			target = clampf(target, -limit, limit)
			var th: float = s["theta"][i]
			var om: float = s["omega"][i]
			om += (float(p["stiffness"][i]) * (target - th) - float(p["damping"][i]) * om) * dt
			th += om * dt
			if not is_finite(th) or not is_finite(om):
				th = 0.0
				om = 0.0
			s["theta"][i] = th
			s["omega"][i] = om
			chain[i].rotation = deg_to_rad(th)
