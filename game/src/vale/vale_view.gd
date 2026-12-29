class_name ValeView
extends HordeView
## HordeView, plus what this fight needs to be read: a glint before a blow lands, reeling foes, and her dropped mark.

## What the glint before a blow looks like, by what a guard is worth against it (rules.json): [colour, how wide, how tall, turns].
## The shape says it too, for whoever does not see the colour.
const SIGNS: Dictionary = {"parryable": [Color(1.0, 0.95, 0.78), 1.0, 1.0, true], "blockable": [Color(0.70, 0.74, 0.80), 0.8, 0.8, false], "crushing": [Color(1.0, 0.62, 0.18), 2.0, 0.7, false],
	"grab": [Color(0.72, 0.40, 1.0), 1.5, 1.5, false], "missile": [Color(1.0, 0.55, 0.20), 0.7, 0.7, true], "area": [Color(0.95, 0.24, 0.14), 0.7, 2.0, false], "evade": [Color(0.95, 0.24, 0.14), 0.7, 2.0, false]}
const BONE_CUT: Array = [Color(1.0, 0.93, 0.82), Color(0.80, 0.30, 0.22), Color(0.30, 0.10, 0.10)]

var _glints: MultiMesh
var hot: ShaderMaterial        # what still glows
var _nails: MultiMesh           # FoeMind.thrown
var _mark: Node3D
var _mark_at: Vector3
var _hour_shown: int = -1
var _front: DirectionalLight3D  # on bodies only, over the camera's shoulder: the light the place throws back at them
var _under: Array[Decal] = []   # the dark where a body meets the ground
var _open: float = 0.0          # how far the stone before him has opened
var _back: DirectionalLight3D   # on bodies only, from behind them: a cold edge that parts them from the dark without lighting the place

var parts: FoeRig              # the lid, the candles: what the dead carry that moves by itself
var _on_layer: bool = false

const BODIES: int = 1 << 9      # the layer of whoever is alive or was
const BACK: float = 0.8
const FRONT: float = 0.56
const DOOM: Shader = preload("res://assets/shaders/vale_doom.gdshader")
const WARM: int = 6             # pictures for which one of each effect that comes later is kept in the world
const SHADED: int = 12          # how many bodies have ground shadow at once, the nearest first

var _specks: Array[Node] = []
var _warmed: int = 0

func vale() -> ValeSim:
	return sim as ValeSim


func _make_set() -> HordeSet:
	return YardSet.new() if sim.terrain is YardTerrain else ValeSet.new()


func _foe_mesh(kind: String) -> ArrayMesh:
	return ValeFoes.build(kind)


func _lifts(f: HordeSim.Foe) -> float:
	return FoeRig.arm_lifts(f as ValeSim.Dead)


func _stance(f: HordeSim.Foe) -> Basis:
	return super(f) * parts.stance(f as ValeSim.Dead) if parts != null and f.kind in ["lid", "mourner"] else super(f)


func _remains(kind: String) -> Array:
	return ValeFoes.TONES[kind]


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	ground.veil.set_shader_parameter("shroud", 1.0)
	_light.light_energy = 0.12  # the place has light of its own: hers would wash out her shadow
	for m: ShaderMaterial in _foe_mats:
		m.set_shader_parameter("thin", Vector3(2.6, 5.6, 0.12))
		m.set_shader_parameter("shade", Color(0.66, 0.64, 0.72))
		m.set_shader_parameter("grime", 1.0)
		m.set_shader_parameter("heat", 1.5)
	hot = ShaderMaterial.new()
	hot.shader = FOE
	hot.set_shader_parameter("heat", 0.7)
	hot.set_shader_parameter("her_depth", 0.0)   # a body between the camera and him thins out; what is thrown at him must not
	_nails = _many(ValeFoes.nail(), hot, 12, true)
	var kinds: Array = sim.rules["foes"].keys()
	if "lid" in kinds:
		parts = FoeRig.new(self, _foe_mats[kinds.find("lid")], _foe_mats[kinds.find("mourner")], hot)
	_back = DirectionalLight3D.new()
	_back.light_color = Color(0.56, 0.72, 0.95)
	_back.light_cull_mask = BODIES
	_back.light_volumetric_fog_energy = 0.0
	_back.light_specular = 0.0
	add_child(_back)
	_front = DirectionalLight3D.new()
	_front.light_cull_mask = BODIES
	_front.light_volumetric_fog_energy = 0.0
	_front.light_specular = 0.0
	add_child(_front)
	for i: int in SHADED:
		var d := Decal.new()
		d.texture_albedo = _smudge()
		d.cull_mask = 1
		d.upper_fade = 0.4
		d.lower_fade = 0.4
		d.visible = false
		add_child(d)
		_under.append(d)
	var star := LowPoly.new()
	for turn: float in [0.0, PI / 2]:
		star.at = Transform3D(Basis(Vector3.FORWARD, turn), Vector3.ZERO)
		star.cone(Vector3.ZERO, 0.12, 0.0, 0.62, 4).cone(Vector3.ZERO, 0.12, 0.0, 0.62, 4, Vector3(PI, 0, 0))
	_glints = _many(star.mesh(), _flat_colour(), 8)
	if Args.get_value("warm") != "no":   # ValeBench measures what it saves
		_warm()


## The card prepares an effect the first time something with it is put in the world, and that stopped the game for a tenth
## of a second in the middle of the road. So one speck of each is there while the place loads.
func _warm() -> void:
	var band := ImpactRibbons.new()
	var one := band.add([Color.BLACK, Color.BLACK, Color.BLACK], 1.0)
	band.lay(one, sim.pos, Vector3.UP * 0.001)
	band.lay(one, sim.pos + Vector3.FORWARD * 0.001, Vector3.UP * 0.001)
	add_child(band)
	band.draw(0.0)
	var doom := MeshInstance3D.new()
	var mat := ShaderMaterial.new()
	mat.shader = DOOM
	doom.mesh = ground.band(sim.pos, 0.0, 0.01)
	doom.material_override = mat
	add_child(doom)
	_wall_ring(sim.pos, 0.001, 1, Color.BLACK, Color.BLACK, Color.BLACK, 0.001)
	var ring: Dictionary = _fx.pop_back()
	_specks.assign([band, doom, ring["node"]])


func draw(delta: float, between: float, cam: Camera3D) -> void:
	if not _specks.is_empty():
		_warmed += 1
		if _warmed > WARM:
			for one: Node in _specks:
				one.queue_free()
			_specks.clear()
	super(delta, between, cam)
	if parts != null:
		parts.draw(delta)
	_draw_hour()
	_draw_nails(between)
	_edge(cam)
	_uncover(delta, between, cam)
	_ground_them(between)
	if not sim.boss_called:
		ground.veil.set_shader_parameter("open", 0.0)
	var pile := vale().pile
	if _mark != null and (pile.is_empty() or pile["pos"] != _mark_at):
		(ground as ValeSet).forget(_mark)
		_mark = null
	if _mark == null and not pile.is_empty():
		_mark = (ground as ValeSet).fallen_mark()
		_mark_at = pile["pos"]
		_mark.position = _mark_at
	_draw_glints(between, cam)


## Behind them as the camera sees them, high, and on the moon's side.
func _edge(cam: Camera3D) -> void:
	_back.visible = _back.light_energy > 0.02
	if not _back.visible:
		return
	var way := cam.global_rotation.y + PI
	var moon := (ground as ValeSet).moon_side()
	var lean := clampf(angle_difference(way, moon), -0.7, 0.7)
	_back.global_rotation = Vector3(deg_to_rad(-34.0), way + lean, 0.0)
	_front.global_rotation = Vector3(deg_to_rad(-38.0), cam.global_rotation.y + (0.75 if lean > 0.0 else -0.75), 0.0)   # across him, so he keeps a dark side
	if _on_layer:
		return
	_on_layer = true
	for node: Node in find_children("*", "GeometryInstance3D", true, false):
		var mat := (node as GeometryInstance3D).material_override as ShaderMaterial
		if mat != null and mat.shader != null and mat.shader.resource_path.get_file().get_basename() in ["horde_foe", "vale_hero", "vale_plate", "vale_cloth"]:
			(node as GeometryInstance3D).layers |= BODIES


## When stone stands between the camera and him it opens round him, and closes again when he comes out.
func _uncover(delta: float, between: float, cam: Camera3D) -> void:
	var feet := hero_at(between)
	var from := cam.global_position
	var right := cam.global_basis.x * 0.4
	var hid := 0
	for spot: Vector3 in [Vector3.UP * 1.7, Vector3.UP * 1.1, Vector3.UP * 0.5, Vector3.UP * 1.1 + right, Vector3.UP * 1.1 - right]:
		if vale().vale().stopped_at(feet + spot, from, 0.0) < 0.995:
			hid += 1
	_open = move_toward(_open, 1.0 if hid > 0 else 0.0, delta * (6.0 if hid > 0 else 2.5))
	var middle := feet + Vector3.UP * 1.05
	RenderingServer.global_shader_parameter_set("him_at", Vector4(middle.x, middle.y, middle.z, smoothstep(0.0, 1.0, _open)))


func _ground_them(between: float) -> void:
	var here := hero_at(between)
	var all: Array = [[here, 0.85]]
	var near := sim.foes.filter(func(f: HordeSim.Foe) -> bool: return f.rise <= 0 and _flat_far(f.pos, here) < 24.0)
	if near.size() >= SHADED:
		near.sort_custom(func(a: HordeSim.Foe, b: HordeSim.Foe) -> bool: return _flat_far(a.pos, here) < _flat_far(b.pos, here))
	for f: HordeSim.Foe in near:
		all.append([f.prev.lerp(f.pos, between), f.radius * 1.9])
	for i: int in SHADED:
		var d := _under[i]
		d.visible = i < all.size()
		if d.visible:
			var r: float = all[i][1]
			d.size = Vector3(r * 2.0, 1.2, r * 2.0)
			d.global_position = all[i][0]


func _flat_far(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


static var _smudged: ImageTexture

## A soft dark spot in the coarse pixels of everything else.
static func _smudge() -> ImageTexture:
	if _smudged == null:
		var img := Image.create(32, 32, true, Image.FORMAT_RGBA8)
		for y: int in 32:
			for x: int in 32:
				var r := Vector2(x - 15.5, y - 15.5).length() / 16.0
				img.set_pixel(x, y, Color(0, 0, 0, floorf(smoothstep(1.0, 0.15, r) * 0.78 * 6.0) / 6.0))
		img.generate_mipmaps()
		_smudged = ImageTexture.create_from_image(img)
	return _smudged


## For measuring: nothing but him, or nothing but the dead, on flat green.
func only_bodies(cam: Camera3D, him: bool) -> void:
	const ALONE: int = 1 << 11
	for node: Node in find_children("*", "GeometryInstance3D", true, false):
		var mat := (node as GeometryInstance3D).material_override as ShaderMaterial
		if mat != null and mat.shader != null and mat.shader.resource_path.get_file().get_basename() in (["vale_hero", "vale_plate", "vale_cloth"] if him else ["horde_foe"]):
			(node as GeometryInstance3D).layers |= ALONE
	cam.cull_mask = ALONE
	if cam.environment == null:
		cam.environment = Environment.new()
		cam.environment.background_mode = Environment.BG_COLOR
		cam.environment.background_color = Color.GREEN


## The light moves in small steps: a few times a second, more often while it is changing hands.
func _draw_hour() -> void:
	var now := vale().clock / (3 if vale().hour() in ["dusk", "dawn"] else 30)
	if now == _hour_shown:
		return
	_hour_shown = now
	var look := ValeHours.at(vale().clock, sim.rules["hours"])
	(ground as ValeSet).light_as(look)
	_back.light_energy = BACK * float(look["rim"])
	_front.light_energy = FRONT * lerpf(1.0, 0.42, float(look["stars"]))
	_front.light_color = (look["mist_tone"] as Color).lerp(Color(1.0, 0.93, 0.84), lerpf(0.45, 0.1, float(look["stars"])))
	for m: ShaderMaterial in _foe_mats:
		m.set_shader_parameter("heat", look["eyes"])
		m.set_shader_parameter("shade", Color(0.66, 0.64, 0.72).lerp(Color(0.45, 0.47, 0.52), float(look["stars"])))   # by night he and they were one grey
		m.set_shader_parameter("threat", lerpf(0.35, 1.0, float(look["stars"])))


func _draw_nails(between: float) -> void:
	var minds := vale().minds
	var n := 0 if minds == null else mini(minds.thrown.size(), _nails.instance_count)
	for i: int in n:
		var s := minds.thrown[i]
		var at := (s["prev"] as Vector3).lerp(s["pos"], between)
		_nails.set_instance_transform(i, Transform3D(Basis.looking_at(-(s["vel"] as Vector3)).rotated((s["vel"] as Vector3).normalized(), _time * 9.0).scaled(Vector3.ONE * 1.5), at))
		_nails.set_instance_custom_data(i, Color(0, 0, 0, 0))
	if n == 0 and not _specks.is_empty():   # seen once while the place loads
		_nails.set_instance_transform(0, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), sim.pos))
		n = 1
	_nails.visible_instance_count = n


func _draw_zones() -> void:
	for key: int in _zone_nodes.keys():
		if not sim.zones.any(func(z: Dictionary) -> bool: return (z["foe"] as HordeSim.Foe).id == key):
			(_zone_nodes[key] as Node).queue_free()
			_zone_nodes.erase(key)
	for z: Dictionary in sim.zones:
		var id: int = (z["foe"] as HordeSim.Foe).id
		if not _zone_nodes.has(id):
			var node := MeshInstance3D.new()
			var mat := ShaderMaterial.new()
			mat.shader = DOOM
			mat.set_shader_parameter("middle", z["pos"])
			mat.set_shader_parameter("reach", z["r"])
			node.mesh = ground.band(z["pos"], 0.0, z["r"])
			node.material_override = mat
			add_child(node)
			_zone_nodes[id] = node
		((_zone_nodes[id] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("grown", clampf(float(z["t"]) / float(z["len"]), 0.0, 1.0))


## The moment to dodge: a glint swells over whoever is about to strike.
func _draw_glints(between: float, cam: Camera3D) -> void:
	var n := 0
	for o: HordeSim.Foe in sim.foes:
		var f := o as ValeSim.Dead
		if f.state != "windup" or f.windup > 18 or n >= _glints.instance_count:
			continue
		var sign_: Array = SIGNS[f.blow["category"]]
		var k := 1.0 - f.windup / 18.0
		var tall: float = {"husk": 1.75, "cur": 1.35, "bearer": 2.3, "lid": 1.95, "mourner": 2.55, "warden": 3.2, "sexton": 5.0}[f.kind]
		var at := f.prev.lerp(f.pos, between) + Vector3.UP * tall + cam.global_basis.z * 0.6
		_glints.set_instance_transform(n, Transform3D((cam.global_basis.rotated(cam.global_basis.z, k * 1.6 if sign_[3] else 0.0) * Basis.from_scale(Vector3(sign_[1], sign_[2], 1.0))).scaled(Vector3.ONE * (0.4 + 1.1 * sin(k * PI * 0.9)) * (1.0 + tall * 0.12) * clampf(at.distance_to(cam.global_position) / 6.0, 0.3, 1.0)), at))   # near the camera it would fill a corner of the picture
		_glints.set_instance_color(n, (sign_[0] as Color).lerp(Color.WHITE, 0.5 * smoothstep(0.6, 1.0, k)))
		n += 1
	_glints.visible_instance_count = n


func tell(events: Array[Dictionary]) -> int:
	if parts != null:
		parts.tell(events)
	var hold := super(events)
	for e: Dictionary in events:
		match e["e"]:
			"swipe":
				_slash({"pos": e["pos"] + Vector3.UP * (0.0 if e["kind"] in ["husk", "cur"] else 0.5), "dir": e["dir"], "r": e["r"], "arc": e["arc"], "heavy": false, "tones": BONE_CUT})
			"reap":
				if e["hit"]:
					hold = maxi(hold, 5 if e["heavy"] else 2)
			"stone":
				_dust(e["pos"] + e["dir"] * 0.15, 9, Color(1.0, 0.78, 0.42), 3.0)
				_dust(e["pos"] + e["dir"] * 0.15, 7, Color(0.42, 0.40, 0.42), 1.6)
			"broken":
				_wall_ring(e["pos"], 3.4, 20, Color(1.0, 0.97, 0.82), Color(0.93, 0.7, 0.32), Color(0.42, 0.26, 0.12), 1.4)
				shake = maxf(shake, 0.5)
				hold = maxi(hold, 6)
			"perfect":
				_wall_ring(e["pos"], 4.2, 22, Color.WHITE, TEAL, Color(0.1, 0.38, 0.36), 0.7)
				hold = maxi(hold, 7)
			"healed", "woke", "recovered", "travelled":
				_wall_ring(e["pos"], 2.6, 26, Color.WHITE, TEAL, Color(0.1, 0.38, 0.36), 2.4)
				for i: int in 14:
					_dust(e["pos"], 1, TEAL, 2.0)
			"relic":
				_wall_ring(e["pos"], 3.0, 30, Color(1.0, 0.97, 0.82), Color(0.93, 0.7, 0.32), Color(0.42, 0.26, 0.12), 2.6)
			"dropped":
				_dust(e["pos"], 30, TEAL, 4.0)
				shake = 0.7
	return hold
