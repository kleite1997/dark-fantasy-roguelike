class_name RigPuppet
extends Node2D
## M0 test of Godot's native 2D skeletal animation (Skeleton2D + Bone2D + AnimationPlayer), the free
## alternative to Spine (ADR 0003, ADR 0007 option A). Placeholder shapes; the pipeline is what is tested:
## - rigid cut-out parts parented to bones (head, limbs, weapon),
## - one mesh-deformed part (the coat) skinned to four bones with vertex weights,
## - animations as AnimationPlayer tracks, attack timing read from combat frame data,
## - front/back three-quarter views by swapping draw order and face parts, left by mirroring.
## Advanced manually in physics frames so replays stay deterministic.

const SIZE: Vector2i = Vector2i(256, 384)
const HIP: Vector2 = Vector2(128, 236)
const FRAME_DATA_PATH: String = "res://data/combat/poc_frame_data.json"

var palette: Dictionary = {}
var current: String = ""
var skeleton: Skeleton2D
var player: AnimationPlayer
var _bones: Dictionary = {}
var _front_only: Array[Node2D] = []
var _back_only: Array[Node2D] = []
var _arm_front: Bone2D
var _arm_back: Bone2D


func setup(p_palette: Dictionary) -> void:
	palette = p_palette
	position = HIP
	skeleton = Skeleton2D.new()
	skeleton.name = "Skeleton"
	add_child(skeleton)
	_build_bones()
	_build_parts()
	for b: Bone2D in _bones.values():
		b.rest = b.transform
	player = AnimationPlayer.new()
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	add_child(player)
	player.add_animation_library("", _build_library())


## Same arguments as SpriteQuad.show_frame; the frame index only restarts a clip that was already playing.
func show_pose(anim: String, view: String, mirrored: bool, index: int) -> void:
	scale.x = -1.0 if mirrored else 1.0
	var back := view == "back"
	for n: Node2D in _front_only:
		n.visible = not back
	for n: Node2D in _back_only:
		n.visible = back
	_arm_front.z_index = -3 if back else 3
	_arm_back.z_index = 3 if back else -3
	if anim != current or (index == 0 and anim == "attack" and player.current_animation_position > 0.1):
		current = anim
		player.play(anim)
		player.advance(0.0)


func step(delta: float) -> void:
	player.advance(delta)


# --- skeleton -------------------------------------------------------------------------------------

func _bone(bname: String, parent: Node, pos: Vector2, length: float, angle_deg: float) -> Bone2D:
	var b := Bone2D.new()
	b.name = bname
	b.position = pos
	b.set_autocalculate_length_and_angle(false)
	b.set_length(length)
	b.set_bone_angle(deg_to_rad(angle_deg))
	parent.add_child(b)
	_bones[bname] = b
	return b


func _build_bones() -> void:
	var hip := _bone("hip", skeleton, Vector2.ZERO, 10, -90)
	var torso := _bone("torso", hip, Vector2(0, -4), 76, -90)
	_bone("head", torso, Vector2(0, -80), 50, -90)
	var arm_r := _bone("arm_r", torso, Vector2(22, -70), 40, 90)
	var fore_r := _bone("fore_r", arm_r, Vector2(0, 40), 36, 90)
	_bone("weapon", fore_r, Vector2(0, 36), 90, 0)
	var arm_l := _bone("arm_l", torso, Vector2(-22, -70), 40, 90)
	_bone("fore_l", arm_l, Vector2(0, 40), 36, 90)
	var thigh_l := _bone("thigh_l", hip, Vector2(-13, 6), 56, 90)
	_bone("shin_l", thigh_l, Vector2(0, 56), 64, 90)
	var thigh_r := _bone("thigh_r", hip, Vector2(13, 6), 56, 90)
	_bone("shin_r", thigh_r, Vector2(0, 56), 64, 90)
	_arm_front = arm_r
	_arm_back = arm_l


# --- parts ----------------------------------------------------------------------------------------

func _poly(parent: Node, pts: PackedVector2Array, color: Color, z: int, outline: bool = true) -> Polygon2D:
	if outline:
		var c := Vector2.ZERO
		for p: Vector2 in pts:
			c += p
		c /= pts.size()
		var grown := PackedVector2Array()
		for p: Vector2 in pts:
			grown.append(p + (p - c).normalized() * 2.5)
		var o := Polygon2D.new()
		o.polygon = grown
		o.color = Color(0.05, 0.03, 0.06)
		o.z_index = z
		parent.add_child(o)
	var p := Polygon2D.new()
	p.polygon = pts
	p.color = color
	p.z_index = z
	parent.add_child(p)
	return p


static func _ellipse(cx: float, cy: float, rx: float, ry: float, n: int = 18) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i: int in n:
		var a := TAU * i / n
		pts.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	return pts


static func _limb(length: float, w0: float, w1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-w0, -4), Vector2(w0, -4), Vector2(w1, length + 4), Vector2(-w1, length + 4)])


func _build_parts() -> void:
	var skin: Color = palette["skin"]
	var hair: Color = palette["hair"]
	var cloth: Color = palette["cloth"]
	var accent: Color = palette["accent"]
	var dark := cloth.darkened(0.4)
	# legs
	for side: String in ["l", "r"]:
		_poly(_bones["thigh_" + side], _limb(56, 9, 8), dark, -1)
		_poly(_bones["shin_" + side], _limb(64, 8, 7), dark, -1)
		_poly(_bones["shin_" + side], _ellipse(0, 66, 10, 6), Color(0.1, 0.08, 0.1), -1)
	# arms (front arm = right, back arm = left; z swapped for back view)
	for side: String in ["l", "r"]:
		var sleeve := cloth if side == "r" else cloth.darkened(0.2)
		_poly(_bones["arm_" + side], _limb(40, 8, 7), sleeve, 0)
		_poly(_bones["fore_" + side], _limb(34, 7, 6), sleeve, 0)
		_poly(_bones["fore_" + side], _ellipse(0, 38, 6, 6, 10), skin, 0)
	# weapon: a long blade held in the front hand
	var blade := PackedVector2Array([Vector2(-6, -3), Vector2(8, -4), Vector2(84, -2), Vector2(92, 0), Vector2(84, 2), Vector2(8, 4), Vector2(-6, 3)])
	_poly(_bones["weapon"], blade, Color(0.78, 0.8, 0.88), 1)
	_poly(_bones["weapon"], PackedVector2Array([Vector2(4, -9), Vector2(9, -9), Vector2(9, 9), Vector2(4, 9)]), accent, 1)
	# head
	var head: Bone2D = _bones["head"]
	_poly(head, _ellipse(0, -26, 25, 27), skin, 2)
	_front_only.append(_poly(head, _ellipse(-4, -40, 27, 17), hair, 2, false))
	var fringe := _poly(head, PackedVector2Array([Vector2(-26, -36), Vector2(24, -42), Vector2(14, -22), Vector2(4, -32), Vector2(-8, -20), Vector2(-16, -30)]), hair, 2, false)
	_front_only.append(fringe)
	_front_only.append(_poly(head, _ellipse(6, -22, 3, 4, 8), accent, 2, false))
	_front_only.append(_poly(head, _ellipse(17, -22, 3, 4, 8), accent, 2, false))
	_back_only.append(_poly(head, _ellipse(0, -28, 27, 29), hair, 2, false))
	_build_coat(cloth, accent)


## The coat is one polygon skinned to torso, hip and both thighs, so its hem follows the legs.
func _build_coat(cloth: Color, accent: Color) -> void:
	var pts := PackedVector2Array([
		Vector2(-27, -78), Vector2(27, -78), Vector2(22, -20), Vector2(32, 42),
		Vector2(10, 48), Vector2(-10, 48), Vector2(-32, 42), Vector2(-22, -20),
	])
	var w := {
		"torso": [1.0, 1.0, 0.6, 0.0, 0.0, 0.0, 0.0, 0.6],
		"hip": [0.0, 0.0, 0.4, 0.3, 0.4, 0.4, 0.3, 0.4],
		"thigh_r": [0.0, 0.0, 0.0, 0.7, 0.6, 0.0, 0.0, 0.0],
		"thigh_l": [0.0, 0.0, 0.0, 0.0, 0.0, 0.6, 0.7, 0.0],
	}
	for layer: int in 2:
		var p := Polygon2D.new()
		if layer == 0:
			var grown := PackedVector2Array()
			for v: Vector2 in pts:
				grown.append(v + (v - Vector2(0, -10)).normalized() * 2.5)
			p.polygon = grown
			p.color = Color(0.05, 0.03, 0.06)
		else:
			p.polygon = pts
			p.color = cloth
		p.z_index = 1
		add_child(p)
		p.skeleton = p.get_path_to(skeleton)
		for bname: String in w:
			p.add_bone(skeleton.get_path_to(_bones[bname]), PackedFloat32Array(w[bname]))
	var stripe := _poly(_bones["torso"], PackedVector2Array([Vector2(-3, -72), Vector2(3, -72), Vector2(3, 0), Vector2(-3, 0)]), accent, 1, false)
	_front_only.append(stripe)


# --- animations -----------------------------------------------------------------------------------

func _track(anim: Animation, bone: String, prop: String, keys: Array) -> void:
	var t := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(t, NodePath("%s:%s" % [str(get_path_to(_bones[bone])), prop]))
	anim.value_track_set_update_mode(t, Animation.UPDATE_CONTINUOUS)
	for k: Array in keys:
		anim.track_insert_key(t, float(k[0]), k[1])


func _rot(anim: Animation, bone: String, keys: Array) -> void:
	var rest: float = (_bones[bone] as Bone2D).rotation
	var ks: Array = []
	for k: Array in keys:
		ks.append([k[0], rest + float(k[1])])
	_track(anim, bone, "rotation", ks)


func _build_library() -> AnimationLibrary:
	var lib := AnimationLibrary.new()
	var hip_rest: Vector2 = (_bones["hip"] as Bone2D).position

	var idle := Animation.new()
	idle.length = 1.2
	idle.loop_mode = Animation.LOOP_LINEAR
	_track(idle, "hip", "position", [[0.0, hip_rest], [0.6, hip_rest + Vector2(0, 3)], [1.2, hip_rest]])
	_rot(idle, "torso", [[0.0, 0.0], [0.6, 0.04], [1.2, 0.0]])
	_rot(idle, "head", [[0.0, 0.0], [0.6, -0.05], [1.2, 0.0]])
	_rot(idle, "arm_r", [[0.0, -0.25], [0.6, -0.18], [1.2, -0.25]])
	_rot(idle, "fore_r", [[0.0, -0.6], [1.2, -0.6]])
	_rot(idle, "weapon", [[0.0, 0.5], [0.6, 0.45], [1.2, 0.5]])
	_rot(idle, "arm_l", [[0.0, 0.15], [0.6, 0.2], [1.2, 0.15]])
	lib.add_animation("idle", idle)

	var run := Animation.new()
	run.length = 0.4
	run.loop_mode = Animation.LOOP_LINEAR
	var bob := hip_rest + Vector2(0, -6)
	_track(run, "hip", "position", [[0.0, hip_rest], [0.1, bob], [0.2, hip_rest], [0.3, bob], [0.4, hip_rest]])
	_rot(run, "torso", [[0.0, 0.18], [0.4, 0.18]])
	_rot(run, "thigh_l", [[0.0, -0.7], [0.2, 0.6], [0.4, -0.7]])
	_rot(run, "thigh_r", [[0.0, 0.6], [0.2, -0.7], [0.4, 0.6]])
	_rot(run, "shin_l", [[0.0, 0.2], [0.1, 0.9], [0.2, 0.3], [0.4, 0.2]])
	_rot(run, "shin_r", [[0.0, 0.3], [0.2, 0.2], [0.3, 0.9], [0.4, 0.3]])
	_rot(run, "arm_r", [[0.0, 0.5], [0.2, -0.5], [0.4, 0.5]])
	_rot(run, "fore_r", [[0.0, -0.7], [0.4, -0.7]])
	_rot(run, "weapon", [[0.0, 1.2], [0.4, 1.2]])
	_rot(run, "arm_l", [[0.0, -0.6], [0.2, 0.6], [0.4, -0.6]])
	_rot(run, "fore_l", [[0.0, -0.8], [0.4, -0.8]])
	lib.add_animation("run", run)

	# Attack keys follow the gameplay frame data: wind-up during startup, swing during active frames.
	var fd: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FRAME_DATA_PATH))
	var la: Dictionary = fd["light_attack"]
	var t_start := float(la["startup"]) / 60.0
	var t_active := t_start + float(la["active"]) / 60.0
	var t_end := t_active + float(la["recovery"]) / 60.0
	var atk := Animation.new()
	atk.length = t_end
	_rot(atk, "torso", [[0.0, 0.0], [t_start, -0.2], [t_active, 0.3], [t_end, 0.0]])
	_rot(atk, "arm_r", [[0.0, -0.25], [t_start, -2.6], [t_active, -0.2], [t_end, -0.25]])
	_rot(atk, "fore_r", [[0.0, -0.6], [t_start, -0.4], [t_active, 0.0], [t_end, -0.6]])
	_rot(atk, "weapon", [[0.0, 0.5], [t_start, -0.6], [t_active, 0.9], [t_end, 0.5]])
	_rot(atk, "arm_l", [[0.0, 0.15], [t_start, 0.6], [t_active, -0.3], [t_end, 0.15]])
	_rot(atk, "thigh_l", [[0.0, 0.0], [t_active, -0.35], [t_end, 0.0]])
	_rot(atk, "thigh_r", [[0.0, 0.0], [t_active, 0.3], [t_end, 0.0]])
	lib.add_animation("attack", atk)

	var dodge := Animation.new()
	dodge.length = float(fd["dodge"]["duration"]) / 60.0
	_track(dodge, "hip", "position", [[0.0, hip_rest + Vector2(0, 18)], [dodge.length, hip_rest + Vector2(0, 18)]])
	_rot(dodge, "torso", [[0.0, 0.6], [dodge.length, 0.6]])
	_rot(dodge, "thigh_l", [[0.0, -1.2], [dodge.length, -1.2]])
	_rot(dodge, "shin_l", [[0.0, 1.6], [dodge.length, 1.6]])
	_rot(dodge, "thigh_r", [[0.0, -0.6], [dodge.length, -0.6]])
	_rot(dodge, "shin_r", [[0.0, 1.8], [dodge.length, 1.8]])
	_rot(dodge, "arm_r", [[0.0, 0.8], [dodge.length, 0.8]])
	_rot(dodge, "arm_l", [[0.0, 0.9], [dodge.length, 0.9]])
	lib.add_animation("dodge", dodge)
	return lib
