class_name ArtPage
extends RefCounted
## The three paths on one page: what he knows, what he could learn, what grows from what, and what is on which button. It is drawn by the
## HUD that owns it, in a picture 1280 by 720 that is made to fit, and asks for things through that HUD; it changes nothing itself.
## Mouse: point and click. Keys or gamepad: the arrows, the cross or the left stick go from mark to mark, Enter or A learns, 1 2 3 or
## X Y RB put it on a button.

const FILE: String = "res://data/vale/tree_page.json"
const UNSEEN: int = 4
const SKIN: Shader = preload("res://assets/shaders/art_page.gdshader")
const IVORY: Color = Color(0.89, 0.84, 0.73)
const FADED: Color = Color(0.60, 0.54, 0.46)
const METAL: Color = Color(0.47, 0.39, 0.27)
const DARK: Color = Color(0.070, 0.052, 0.052)
const INK: Color = Color(0.66, 0.10, 0.11)           # deep red: what is his
const FRESH: Color = Color(0.93, 0.74, 0.38)          # what he could have now
const PANEL: Rect2 = Rect2(926, 96, 330, 536)
const R: float = 25.0
const BODIES: Array[String] = ["The man", "The wolf", "Either body"]
const LEARNS: float = 0.7          # seconds the ink takes to reach a new mark

var hud: ValeHud
var spec: Dictionary
var chosen: StringName = &"headsmans_reap"
var mirror: ArtMirror
var _unseen: int = 0               # frames it is still drawn for nobody
var _paper: ColorRect
var _shown: StringName = &""
var _was: Dictionary = {}           # art -> the grade it was drawn with last
var _new: Dictionary = {}           # art -> seconds since he learnt it
var _open_t: float = 0.0
var _by_keys: bool = false          # the mark last chosen was chosen without the mouse, which has not moved since
var _mouse: Vector2 = Vector2(-1, -1)
var _fit: Transform2D
var _spots: Array[Dictionary] = []


func _init(p_hud: ValeHud) -> void:
	hud = p_hud
	spec = JSON.parse_string(FileAccess.get_file_as_string(FILE))


func kit() -> ArtKit:
	return (hud.sim as ArtsSim).kit


func place(id: StringName) -> Vector2:
	var at: Array = spec["arts"][String(id)]["at"]
	return Vector2(at[0], at[1])


# --- what it is asked ---------------------------------------------------------------------------------------

func learn(id: StringName) -> void:
	hud.art_wanted.emit({"do": "learn", "id": String(id)})


## On that button of the body it is made for; what fits both goes on both.
func wear(id: StringName, slot: int) -> void:
	var one := kit().book.art(id)
	if one == null or one.passive or one.called or kit().grade(id) == 0:
		return
	for beast: bool in [false, true]:
		if one.fits(beast):
			hud.art_wanted.emit({"do": "wear", "id": String(id), "beast": beast, "slot": slot})


## The mark nearest to that side of the chosen one.
func go(way: Vector2) -> void:
	var from := place(chosen)
	var best := INF
	for key: String in spec["arts"]:
		var d := place(StringName(key)) - from
		var ahead := d.dot(way)
		if ahead < 12.0:
			continue
		var far := ahead + 2.4 * absf(d.dot(way.orthogonal()))
		if far < best:
			best = far
			chosen = StringName(key)
	_by_keys = true


## True if it was for the page.
func take(event: InputEvent, can_learn: bool) -> bool:
	if event is InputEventMouseMotion:
		_by_keys = false
		return false
	var key: int = (event as InputEventKey).physical_keycode if event is InputEventKey and event.pressed else 0
	var pad: int = (event as InputEventJoypadButton).button_index if event is InputEventJoypadButton and event.pressed else -1
	var way := Vector2.ZERO
	if key != 0:
		way = {KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN}.get(key, Vector2.ZERO)
	elif pad >= 0:
		way = {JOY_BUTTON_DPAD_LEFT: Vector2.LEFT, JOY_BUTTON_DPAD_RIGHT: Vector2.RIGHT, JOY_BUTTON_DPAD_UP: Vector2.UP, JOY_BUTTON_DPAD_DOWN: Vector2.DOWN}.get(pad, Vector2.ZERO)
	elif event is InputEventJoypadMotion and (event as InputEventJoypadMotion).axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		return _lean(event as InputEventJoypadMotion)
	if way != Vector2.ZERO:
		go(way)
		return true
	if key in [KEY_ENTER, KEY_KP_ENTER] or pad == JOY_BUTTON_A:
		if can_learn and not event.is_echo():   # one press, one grade
			learn(chosen)
		return true
	var slot := {KEY_1: 0, KEY_2: 1, KEY_3: 2}.get(key, -1) as int if key != 0 else {JOY_BUTTON_X: 0, JOY_BUTTON_Y: 1, JOY_BUTTON_RIGHT_SHOULDER: 2}.get(pad, -1) as int
	if slot >= 0:
		if can_learn:
			wear(chosen, slot)
		return true
	return false


var _leant: Vector2 = Vector2.ZERO
var _rests: bool = true

## One push of the stick is one mark: it has to come back before the next.
func _lean(event: InputEventJoypadMotion) -> bool:
	if event.axis == JOY_AXIS_LEFT_X:
		_leant.x = event.axis_value
	else:
		_leant.y = event.axis_value
	if _leant.length() < 0.35:
		_rests = true
	elif _leant.length() > 0.65 and _rests:
		_rests = false
		go(Vector2(signf(_leant.x), 0) if absf(_leant.x) > absf(_leant.y) else Vector2(0, signf(_leant.y)))
	return true


func lets_go() -> void:
	_spots.clear()


func click(at: Vector2) -> bool:
	for i: int in range(_spots.size() - 1, -1, -1):
		if (_spots[i]["rect"] as Rect2).has_point(_fit.affine_inverse() * at):
			(_spots[i]["act"] as Callable).call()
			return true
	return false


# --- drawing ------------------------------------------------------------------------------------------------

## Its picture, its two bodies and what the card needs for them, while the place loads: the first time it opened at a bell
## it held the game up. Drawn unseen for a few frames.
func prepare() -> void:
	_dress()
	(_paper.material as ShaderMaterial).set_shader_parameter("k", 0.0)
	mirror.both(true)
	_unseen = UNSEEN


func shut() -> void:
	if _unseen > 0:
		_unseen -= 1
		if _unseen > 0:
			return
		mirror.both(false)
	_open_t = 0.0
	if _paper != null:
		_paper.visible = false
	if mirror != null:
		mirror.sleep()


func _dress() -> void:
	if _paper != null:
		return
	_paper = ColorRect.new()
	_paper.show_behind_parent = true
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var mat := ShaderMaterial.new()
	mat.shader = SKIN
	_paper.material = mat
	hud.add_child(_paper)
	mirror = ArtMirror.new()
	hud.add_child(mirror)


func draw(delta: float, can_learn: bool) -> void:
	_dress()
	if _unseen > 0:
		_unseen = 0
		mirror.both(false)
	_open_t += delta
	_paper.visible = true
	(_paper.material as ShaderMaterial).set_shader_parameter("wide", hud.size.x / hud.size.y)
	(_paper.material as ShaderMaterial).set_shader_parameter("k", minf(1.0, _open_t * 5.0))
	var k := minf(hud.size.x / 1280.0, hud.size.y / 720.0)
	_fit = Transform2D(0.0, Vector2.ONE * k, 0.0, (hud.size - Vector2(1280, 720) * k) * 0.5)
	hud.draw_set_transform_matrix(_fit)
	_mouse = _fit.affine_inverse() * hud._hover
	_spots.clear()
	for id: StringName in _new.keys():
		_new[id] += delta
		if _new[id] > 2.0:
			_new.erase(id)
	for one: Art in kit().book.learnt():
		if _was.has(one.id) and kit().grade(one.id) > int(_was[one.id]):
			_new[one.id] = 0.0
		_was[one.id] = kit().grade(one.id)
	if not _by_keys:
		for key: String in spec["arts"]:
			if place(StringName(key)).distance_to(_mouse) < R + 9.0:
				chosen = StringName(key)
	if chosen != _shown:
		_shown = chosen
		mirror.show_moves(spec["arts"][String(chosen)]["shows"])
	mirror.play(delta)
	for path: Dictionary in spec["paths"]:
		var at := Vector2(path["at"][0], path["at"][1])
		_line(at, path["name"], 15, METAL.lightened(0.35))
		_line(at + Vector2(0, 17), path["text"], 12, FADED)
	for one: Art in kit().book.learnt():
		for need: StringName in one.needs:
			_link(need, one.id)
	for one: Art in kit().book.learnt():
		_mark(one, can_learn)
	_panel(can_learn)
	hud.draw_set_transform_matrix(Transform2D.IDENTITY)


func _line(at: Vector2, text: String, big: int, tone: Color, wide: float = 300.0, how: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> void:
	_write(at - Vector2(wide * 0.5 if how == HORIZONTAL_ALIGNMENT_CENTER else 0.0, 0), text, how, wide, big, tone, 1)


## Letters are drawn at the size they have on the screen, not made bigger afterwards, or they would blur.
func _write(at: Vector2, text: String, how: HorizontalAlignment, wide: float, big: int, tone: Color, lines: int = -1, round_: Color = Color.TRANSPARENT) -> void:
	var k := _fit.get_scale().x
	hud.draw_set_transform_matrix(Transform2D.IDENTITY)
	if round_.a > 0.0:
		hud.draw_multiline_string_outline(hud.font, _fit * at, text, how, wide * k, roundi(big * k), lines, roundi(6 * k), round_)
	hud.draw_multiline_string(hud.font, _fit * at, text, how, wide * k, roundi(big * k), lines, tone)
	hud.draw_set_transform_matrix(_fit)


## Ink from one mark to the next: scratched in while it is not his, red and running once it is.
func _link(from: StringName, to: StringName) -> void:
	var a := place(from)
	var b := place(to)
	var way := (b - a).normalized()
	a += way * (R + 3.0)
	b -= way * (R + 3.0)
	var bow := (b - a).orthogonal().normalized() * minf(26.0, (b - a).length() * 0.08) * signf(a.x - 455.0 + 0.5)
	var points := PackedVector2Array()
	for i: int in 21:
		var u := i / 20.0
		points.append(a.lerp(b, u) + bow * 4.0 * u * (1.0 - u))
	var has := kit().grade(from) > 0
	var his := has and kit().grade(to) > 0
	hud.draw_polyline(points, Color(0, 0, 0, 0.55), 5.0, true)
	hud.draw_polyline(points, METAL.darkened(0.25) if not has else METAL.lightened(0.1), 1.6, true)
	if his:
		var far := clampf(float(_new.get(to, LEARNS)) / LEARNS, 0.0, 1.0)
		var n := maxi(2, roundi(20 * far) + 1)
		hud.draw_polyline(points.slice(0, n), INK, 3.0, true)
	elif has:   # it is looking for the next one
		var u := fmod(_open_t * 0.45 + a.x * 0.013, 1.0)
		hud.draw_circle(points[int(u * 20.0)], 2.2, Color(INK.lightened(0.25), sin(u * PI)))


## The frame says how it is used: a round one is on a button, a six-sided one comes out of other blows, a square on its corner is always with
## him, and the great ones have a second frame.
func _frame(one: Art, at: Vector2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var sides := 4 if one.passive else 6 if one.called else 28
	var grow := 1.18 if one.passive else 1.06 if one.called else 1.0
	for i: int in sides + 1:
		out.append(at + Vector2.UP.rotated(TAU * i / sides) * r * grow)
	return out


func _mark(one: Art, can_learn: bool) -> void:
	var at := place(one.id)
	var r := R * (1.28 if one.ultimate else 1.0)
	var grade := kit().grade(one.id)
	var why := kit().blocked(one.id, hud.tree.embers)
	var locked := why.begins_with("Needs ") and not why.ends_with(" embers") or why.begins_with("Only")
	var shape := _frame(one, at, r)
	var ring := INK.lightened(0.12) if grade > 0 else METAL.darkened(0.35) if locked else METAL
	hud.draw_colored_polygon(shape.slice(0, -1), Color(0.17, 0.035, 0.04) if grade > 0 else DARK)
	if one.id == chosen:
		hud.draw_polyline(_frame(one, at, r + 7.0), Color(IVORY, 0.75 + 0.2 * sin(_open_t * 4.0)), 1.5, true)
	if one.ultimate:
		hud.draw_polyline(_frame(one, at, r + 4.0), ring.darkened(0.25), 1.2, true)
		for i: int in 8:
			var out := Vector2.UP.rotated(TAU * i / 8.0)
			hud.draw_line(at + out * (r + 4.0), at + out * (r + (12.0 if i % 2 == 0 else 8.0)), ring.darkened(0.15), 1.6, true)
	hud.draw_polyline(shape, ring, 2.4, true)
	if why == "":
		hud.draw_polyline(_frame(one, at, r + 2.5), Color(FRESH, 0.45 + 0.35 * sin(_open_t * 3.0 + at.x)), 1.5, true)
	ArtSigns.draw(hud, one.id, at, r * (0.52 if one.passive else 0.60), IVORY if grade > 0 else Color(FADED, 0.62) if locked else FADED.lightened(0.12), 1.8)
	if _new.has(one.id):
		var u := clampf((float(_new[one.id]) - LEARNS * 0.8) / 0.8, 0.0, 1.0)
		if u > 0.0 and u < 1.0:
			hud.draw_polyline(_frame(one, at, r + 26.0 * u), Color(INK.lightened(0.2), 1.0 - u), 2.0, true)
	for g: int in one.most():
		var pip := at + Vector2((g - (one.most() - 1) * 0.5) * 11.0, r + (16.0 if one.ultimate else 10.0))
		hud.draw_circle(pip, 3.4, Color(0, 0, 0, 0.8))
		hud.draw_circle(pip, 2.6, INK.lightened(0.25) if g < grade else METAL.darkened(0.4))
	var wide := 88.0
	for word: String in one.name.split(" "):
		wide = maxf(wide, hud.font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 4.0)
	_write(at + Vector2(-wide * 0.5, r + (32.0 if one.ultimate else 26.0)), one.name, HORIZONTAL_ALIGNMENT_CENTER, wide, 12, IVORY if grade > 0 else FADED if locked else FADED.lightened(0.25), 2, Color(0.03, 0.022, 0.022, 0.9))
	for b: Array in _buttons_of(one):
		var spot := at + Vector2(r * 0.86 if not b[1] else -r * 0.86, -r * 0.80)
		hud.draw_circle(spot, 8.5, Color(0, 0, 0, 0.9))
		hud.draw_arc(spot, 8.5, 0, TAU, 20, METAL.lightened(0.2), 1.2, true)
		_line(spot + Vector2(0, 4.5), b[0], 12, IVORY, 20.0)
	var id := one.id
	_spots.append({"rect": Rect2(at - Vector2.ONE * (r + 6.0), Vector2.ONE * 2.0 * (r + 6.0)), "act": func() -> void:
		chosen = id
		if can_learn:
			learn(id)})


## Where it is worn: [what stands on the button, the wolf's?].
func _buttons_of(one: Art) -> Array:
	var out: Array = []
	for beast: bool in [false, true]:
		for i: int in ArtKit.SLOTS + 1:
			if kit().at(beast, i) == one:
				out.append(["Q" if i == ArtKit.SLOTS else str(i + 1), beast])
	return out


func _panel(can_learn: bool) -> void:
	var one := kit().book.art(chosen)
	var grade := kit().grade(chosen)
	var why := kit().blocked(chosen, hud.tree.embers)
	var x := PANEL.position.x + 16.0
	var y := PANEL.position.y
	var wide := PANEL.size.x - 32.0
	hud.draw_rect(PANEL, Color(0.035, 0.026, 0.028, 0.80))
	for i: int in 2:   # the metal round it, with its corners bitten off
		var b := PANEL.grow(-3.0 * i)
		var c := 12.0
		var edge := PackedVector2Array([b.position + Vector2(c, 0), Vector2(b.end.x - c, b.position.y), Vector2(b.end.x, b.position.y + c), b.end - Vector2(0, c), b.end - Vector2(c, 0), Vector2(b.position.x + c, b.end.y), Vector2(b.position.x, b.end.y - c), b.position + Vector2(0, c), b.position + Vector2(c, 0)])
		hud.draw_polyline(edge, METAL if i == 0 else METAL.darkened(0.5), 2.0 - i, true)
	hud.draw_texture_rect(mirror.get_texture(), Rect2(PANEL.position + Vector2(4, 4), Vector2(PANEL.size.x - 8, 186)), false)
	hud.draw_line(Vector2(PANEL.position.x + 6, y + 192), Vector2(PANEL.end.x - 6, y + 192), METAL.darkened(0.2), 1.5)
	y += 218.0
	_line(Vector2(x, y), one.name, 21, IVORY, wide, HORIZONTAL_ALIGNMENT_LEFT)
	y += 17.0
	_line(Vector2(x, y), "%s, %s" % [BODIES[one.form], "his ultimate" if one.ultimate and one.form == Art.Form.MAN else "its ultimate" if one.ultimate else "always with him" if one.passive else "comes out of other blows" if one.called else "on a button"], 12, FADED, wide, HORIZONTAL_ALIGNMENT_LEFT)
	y += 18.0
	y = _words(Vector2(x, y), one.text, 12, METAL.lightened(0.45), wide) + 7.0
	for g: int in one.most():
		var his := g < grade
		var tone := IVORY if his else FADED.lightened(0.18) if g == grade else FADED.darkened(0.12)
		hud.draw_circle(Vector2(x + 4, y - 4), 3.0, INK.lightened(0.25) if his else METAL.darkened(0.3))
		if not his:
			_line(Vector2(x + wide - 40, y), str(one.costs[g]), 13, FRESH if g == grade and why == "" else FADED, 40.0, HORIZONTAL_ALIGNMENT_RIGHT)
		y = _words(Vector2(x + 15, y), one.grades[g], 12, tone, wide - 15.0 - (0.0 if his else 34.0)) + 5.0
	var foot := PANEL.end.y - 12.0
	if one.passive or one.called or grade == 0 or not can_learn:
		var said := "Learnt in full" if why == "Mastered" else why
		if said != "" and (said.begins_with("Learnt") or not can_learn or grade == 0 or said.begins_with("Needs")):
			_line(Vector2(x, foot - 34.0), said, 13, INK.lightened(0.35) if said.begins_with("Needs") else METAL.lightened(0.35), wide, HORIZONTAL_ALIGNMENT_LEFT)
	if can_learn:
		var id := chosen
		var some := not (one.passive or one.called or one.ultimate or grade == 0)
		if some:
			for i: int in ArtKit.SLOTS:
				var on := kit().at(one.form == Art.Form.BEAST, i) == one
				_press(Rect2(x + i * 34.0, foot - 28.0, 29, 28), str(i + 1), wear.bind(id, i), true, on)
		var crowns := one.ultimate and grade > 0
		if crowns:   # of two he knows for one body, the one that is on Q
			var worn := [false, true].any(func(b: bool) -> bool: return one.fits(b) and kit().at(b, ArtKit.SLOTS) == one)
			_press(Rect2(x, foot - 28.0, 97, 28), "Q" if worn else "Put on Q", wear.bind(id, ArtKit.SLOTS), true, worn)
		if why == "":
			_press(Rect2(x + (112.0 if some or crowns else 0.0), foot - 28.0, wide - (112.0 if some or crowns else 0.0), 28), "Learn   %d embers" % one.costs[grade], learn.bind(id), true, false)
		elif some or crowns:
			_line(Vector2(x + 112.0, foot - 9.0), "Learnt in full" if why == "Mastered" else why, 13, METAL.lightened(0.35) if why == "Mastered" else INK.lightened(0.35), wide - 112.0, HORIZONTAL_ALIGNMENT_LEFT)
	elif why != "Mastered":
		_line(Vector2(x, foot - 9.0), "Arts are learnt where a bell keeps him", 12, FADED, wide, HORIZONTAL_ALIGNMENT_LEFT)


## Written over as many lines as it takes; says where the next one goes.
func _words(at: Vector2, text: String, big: int, tone: Color, wide: float) -> float:
	var k := _fit.get_scale().x
	_write(at, text, HORIZONTAL_ALIGNMENT_LEFT, wide, big, tone)
	return at.y + hud.font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, wide * k, roundi(big * k)).y / k


func _press(r: Rect2, label: String, act: Callable, on: bool, lit: bool) -> void:
	var over := r.has_point(_mouse)
	hud.draw_rect(r, Color(0.20, 0.045, 0.05) if lit else Color(0.13, 0.095, 0.085) if over else DARK)
	hud.draw_rect(r, INK.lightened(0.2) if lit else METAL.lightened(0.2) if over else METAL.darkened(0.15), false, 1.5)
	_line(r.position + Vector2(r.size.x * 0.5, r.size.y * 0.5 + 5.0), label, 14, IVORY if on else FADED, r.size.x)
	if on:
		_spots.append({"rect": r, "act": act})
