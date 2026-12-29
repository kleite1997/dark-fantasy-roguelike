extends "res://src/vale/vale_lab.gd"
## Films of the arts: a list of takes, each with who stands where, what he presses and when, and where the camera is.
## The rules and the bodies are the game's own; only the camera and the staging are not.
##   godot --path game --write-movie /abs/x.avi --fixed-fps 30 res://scenes/arts_show.tscn -- --reel=/abs/reel.json --stand=0,82,0
## A take: {"text", "beast", "long": ticks, "do": {"20": "art1"}, "wear": ["iron_verdict"], "eye": [yaw, pitch, metres],
##   "foes": [["husk", ahead, aside]], "alive": false, "wards": he defends himself, "breath": what he has at the start (else always full), "strikes": {"20": [which foe, which blow]}, "life", "theirs": what he and they have at the start, "rooted": they do not even step back, "crown": the ultimate he has and "gauge": how full it is, "echo": ticks of the Echo he begins with, "fresh": [ticks at which his arts are sharp again], "slow": 1, "plain": false, "lit": a lamp of its own on him, "go": [aside, ahead] he walks with, "from": the tick he sets off, "ways": {"40": [aside, ahead]} he changes to, "at": [x, z, degrees], "ahead": metres before him it looks at}

var _reel: Array = []
var _take: Dictionary = {}
var _left: int = 0
var _beat: int = 0
var _heart: Vector3
var _stood: Vector3
var _said: Label = Label.new()
var _lamp: DirectionalLight3D = DirectionalLight3D.new()


func _ready() -> void:
	super()
	hud.visible = false
	var layer := CanvasLayer.new()
	add_child(layer)
	_said.position = Vector2(28, 20)
	_said.add_theme_font_size_override("font_size", 26)
	_said.add_theme_color_override("font_outline_color", Color.BLACK)
	_said.add_theme_constant_override("outline_size", 8)
	layer.add_child(_said)
	_lamp.light_energy = 1.3
	_lamp.rotation_degrees = Vector3(-42, 30, 0)
	_lamp.visible = false
	add_child(_lamp)
	_stood = sim.pos
	_reel = JSON.parse_string(FileAccess.get_file_as_string(Args.get_value("reel")))
	_next()


func _next() -> void:
	if _reel.is_empty():
		get_tree().quit()
		return
	_take = _reel.pop_front()
	_left = int(_take["long"])
	_beat = 0
	_hold = 0
	var show := sim as ArtsSim
	var beast: bool = _take.get("beast", false)
	show.zones.clear()
	show.doing.stop()
	show.blunt.clear()
	show.action = ""
	show.set_hour("night" if beast else "day")
	show.become(beast)
	show._fill()
	show.foes.clear()
	for one: Art in show.kit.book.learnt():
		show.kit.grant(one.id)
	var worn: Array = _take.get("wear", [])
	for i: int in worn.size():
		show.kit.wear(StringName(worn[i]), beast, i)
	var at: Array = _take.get("at", [_stood.x, _stood.z, 0])
	show.pos = Vector3(at[0], 0, at[1])
	show.pos.y = show.terrain.floor_at(show.pos, 50.0, 0.0)
	show.prev = show.pos
	show.vel = Vector3.ZERO
	show.yaw = at[2]
	show.facing = Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(at[2]))
	show.gauge = float(_take.get("gauge", 0.0))
	show.kit.crown["man"] = &""
	show.kit.crown["beast"] = &""
	if _take.has("crown"):
		show.kit.wear(StringName(_take["crown"]), beast, 0)
	show.hp = float(_take.get("life", show.hp))
	for one: Array in _take.get("foes", []):
		var f := show.spawn(one[0], show.terrain.grounded(show.pos + Vector3(one[2], 0, -one[1]).rotated(Vector3.UP, deg_to_rad(at[2])))) as ValeSim.Dead
		f.rise = 0
		f.state = "hunt"
		f.face = Vector2(show.pos.x - f.pos.x, show.pos.z - f.pos.z).normalized()
		f.wait = 30 if _take.get("alive", false) else 100000
		if not _take.get("alive", false):
			f.max_hp = float(_take.get("theirs", 4000.0))
			f.hp = f.max_hp
	show.events.clear()
	view.rig.global_position = show.pos + Vector3(50, 0, 0)   # so that nothing trails over from the take before
	_said.text = _take.get("text", "")
	_lamp.visible = _take.get("lit", false)
	_heart = show.pos


func _physics_process(_delta: float) -> void:
	if _take.is_empty():
		return
	_beat += 1
	if _beat % int(_take.get("slow", 1)) != 0:
		return
	if _hold > 0:
		_hold -= 1
		return
	var t := int(_take["long"]) - _left
	var does: Dictionary = _take.get("do", {})
	if not _take.get("alive", false):   # they stay where they were put
		for f: HordeSim.Foe in sim.foes:
			(f as ValeSim.Dead).wait = 100000
			if _take.get("rooted", false) and (f as ValeSim.Dead).state == "hunt":   # nor do they shuffle back, which they do to someone too near
				f.pos = f.prev
	if _take.has("breath") and t == 0:
		sim.stamina = float(_take["breath"])
	elif not _take.has("breath"):
		sim.stamina = 100.0
	if t == 0 and _take.has("echo"):
		(sim as ArtsSim).echo = int(_take["echo"])
	if float(t) in _take.get("fresh", []):   # as if blows enough had landed since
		(sim as ArtsSim).blunt.clear()
	var now: Array = (_take.get("strikes", {}) as Dictionary).get(str(t), [])
	if not now.is_empty():
		var f := sim.foes[int(now[0])] as ValeSim.Dead
		sim._begin(f, sim.rules["foes"][f.kind]["blows"][int(now[1])])
	if t > int(_take.get("opens", 999)) and _take.get("dazed", false) and (sim.foes[0] as ValeSim.Dead).state == "recover":
		(sim.foes[0] as ValeSim.Dead).state_t = 7
	if t == int(_take.get("opens", -1)):   # he has just missed
		var one := sim.foes[0] as ValeSim.Dead
		one.blow = sim.rules["foes"][one.kind]["blows"][0]
		sim._to(one, "recover")
	if t == int(_take.get("tires", -1)):   # worn out by a fight that is not shown
		(sim.foes[0] as ValeSim.Dead).poise = 20.0
	var ways: Dictionary = _take.get("ways", {})
	if ways.has(str(t)):
		_take["go"] = ways[str(t)]
	var go: Array = _take.get("go", [0, 0])
	sim.step(Vector2(go[0], go[1]) if t >= int(_take.get("from", 0)) else Vector2.ZERO, _wards() if _take.get("wards", false) else [{"do": does[str(t)]}] if does.has(str(t)) else [])
	if Args.has("tell"):   # --tell: what came of it, to try a list without drawing it
		for e: Dictionary in sim.events:
			if e["e"] in ["art", "parried", "guarded", "guard_broken", "riposte", "broken", "slain", "hurt", "shielded", "threw", "changed", "turned", "no_room"]:
				print("%-30s %4d  %s %s" % [_take.get("text", "").left(30), t, e["e"], e.get("id", e.get("kind", ""))])
	_hold = view.tell(sim.events)
	sound.tell(sim.events)
	sound.tell(view.rung)
	view.rung.clear()
	sound.watch()
	sim.events.clear()
	_left -= 1
	if _left <= 0:
		_next()


## He looks after himself: parries what can be parried, rolls away from the rest, answers when they stand open.
func _wards() -> Array:
	var him := sim as ArtsSim
	if him.guard.held and him.guard.since > 5:
		return [{"do": "unguard"}]
	if him.guard.opening > 0 and him.guard.foe != null and him.action == Guard.PARRY and him.action_t > 8:
		return [{"do": "light"}]
	for f: HordeSim.Foe in him.around(him.pos, 6.0):
		var d := f as ValeSim.Dead
		if d.state == "windup" and d.windup == 4 and not him.guard.held:
			return [{"do": "guard" if d.blow["category"] in ["parryable", "blockable", "crushing"] else "dash"}]
	if him.action == "" and him.t % 40 == 0 and him.around(him.pos, 3.0).size() > 0:
		return [{"do": "light"}]
	return []


func _process(delta: float) -> void:
	if _take.is_empty():
		return
	var slow := int(_take.get("slow", 1))
	var between := float(_beat % slow + 1) / slow if _hold == 0 and slow > 1 else 1.0
	var eye: Array = _take["eye"]
	_heart = _heart.lerp((view as ArtsView).looks_at(between) + sim.facing * float(_take.get("ahead", 0.0)), 0.12)
	var way := Basis.from_euler(Vector3(deg_to_rad(eye[1]), deg_to_rad(eye[0] + float((_take.get("at", [0, 0, 0]) as Array)[2])), 0))
	cam.global_basis = way
	cam.global_position = _heart + Vector3.UP * 1.15 + way.z * float(eye[2]) * ((view as ArtsView).leans_in() / ArtsView.NEARER if ArtsSim.sin == "e" else 1.0)
	cam.global_position.y = maxf(cam.global_position.y, sim.terrain.height(cam.global_position.x, cam.global_position.z) + 0.4)
	cam.h_offset = view.shake * 0.12 * sin(sim.t * 2.1)
	cam.v_offset = view.shake * 0.12 * sin(sim.t * 2.9 + 1.0)
	sound.follow(delta, _heart, cam, true)
	view.draw(delta / slow, between, cam)
	_look_inside()
	if _take.get("plain", false):   # the motion alone
		(view as ArtsView).motion_only()
	else:
		(view as HeroView).stage.visible = true
