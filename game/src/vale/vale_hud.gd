class_name ValeHud
extends HordeHud
## Everything written over the Vale: life, stamina, phials, embers, the compass, foes in the fight, bells and the map.

signal wait_wanted
signal travel_wanted(bell: int)
signal leave_wanted
signal restart_wanted
signal art_wanted(command: Dictionary)   # to learn one, or to put it on a button

const HELP: Array[String] = ["WASD  move     Mouse  look     Space  jump     Shift  dodge", "Left click  light blow     Right click  heavy blow, or a leap by night",
	"Left Ctrl or side button  hold to block, press just before a blow lands to parry",
	"1 2 3  the arts you have learnt     C  the other body, once learnt     F  the chain, or a roll by night     Q  ultimate",
	"R  drink a phial     Tab  lock on     E  use     M  map     Esc  pause"]

var _note: String = ""
var _note_t: float = 0.0
var _small: String = ""
var _shown_stamina: float = 1.0
var _down: float = 0.0
var _sure: bool = false
var _help_t: float = 14.0


var sound: ValeSound
var page: ArtPage                # the three paths, for whoever has arts


func vale() -> ValeSim:
	return sim as ValeSim


## A line under the banner, for what a thing does.
func note(big: String, small: String = "", long: float = 3.4) -> void:
	_note = big
	_small = small
	_note_t = long


func _process(delta: float) -> void:
	super(delta)
	_note_t = maxf(0.0, _note_t - delta)
	_help_t = maxf(0.0, _help_t - delta)
	if sim != null:
		_shown_stamina = lerpf(_shown_stamina, vale().stamina / vale().max_stamina(), minf(1.0, delta * 14.0))
		_down = _down + delta if sim.phase == "dead" else 0.0
	if screen != "paused":
		_sure = false


func _draw() -> void:
	_spots.clear()
	if sim == null:
		return
	if page != null and not _on_page():
		page.shut()
	match screen:
		"rest":
			_draw_tree(true)
		"map":
			_draw_play()
			_draw_whole_map()
		"paused":
			_draw_tree(false)
		_:
			_draw_foes()
			_draw_numbers()
			_draw_play()
			if sim.phase == "dead":
				_draw_down()


func _draw_play() -> void:
	var w := size.x
	var h := size.y
	var v := vale()
	if v.held_by_turn():  # nothing written over his face while he changes
		return
	var wide := minf(420.0, 250.0 * v.max_hp / 100.0)
	_bar(Rect2(30, 28, wide, 11), _shown_hp, Color(0.72, 0.62, 0.46))
	if v.hp > 0.0:
		var x1 := 30.0 + wide * clampf(v.hp / v.max_hp, 0, 1)
		var life := Color(0.55, 0.11, 0.12) if v.dark_t <= 0 else Color(0.15, 0.42, 0.37)
		draw_rect(Rect2(27, 28, x1 - 27, 11), life.darkened(0.25))
		draw_rect(Rect2(27, 30, x1 - 27, 3), life.lightened(0.15))
	_bar(Rect2(30, 48, minf(380.0, 210.0 * v.max_stamina() / 100.0), 6), _shown_stamina, Color(0.36, 0.44, 0.30) if v.stamina > 0.0 else Color(0.5, 0.36, 0.2))
	_draw_inside(v as PiercedSim)
	for i: int in v.max_flasks():
		var at := Vector2(36 + i * 21, 86)
		var full := i < v.flasks
		draw_colored_polygon(PackedVector2Array([at + Vector2(-3, -11), at + Vector2(3, -11), at + Vector2(3, -4), at + Vector2(8, 4), at + Vector2(6, 10), at + Vector2(-6, 10), at + Vector2(-8, 4), at + Vector2(-3, -4)]),
			Color(0.70, 0.38, 0.18) if full else Color(0.16, 0.14, 0.14, 0.9))
	_text(Vector2(34 + v.max_flasks() * 21, 92), "R", 15, PALE if v.flasks > 0 else DIM)
	draw_colored_polygon(PackedVector2Array([Vector2(w - 34, h - 44), Vector2(w - 26, h - 32), Vector2(w - 34, h - 20), Vector2(w - 42, h - 32)]), GOLD)
	_text(Vector2(w - 254, h - 24), str(v.tree.embers), 24, PALE, HORIZONTAL_ALIGNMENT_RIGHT, 200)
	for i: int in v.relics.size():
		_chip(Rect2(24 + i * 34, h - 48, 26, 26), (v.relics[i]["name"] as String).left(1), 0, GOLD if v.relics[i]["bound"] else TEAL)
	_draw_compass(w)
	_draw_hour(Vector2(w * 0.5 + 262, 31))
	if v.boss != null and not v.boss.dead:
		_bar(Rect2(w * 0.5 - 280, h - 132, 560, 13), v.boss.hp / v.boss.max_hp, BLOOD)
		_bar(Rect2(w * 0.5 - 280, h - 114, 560, 4), maxf(0.0, (v.boss as ValeSim.Dead).poise / (v.boss as ValeSim.Dead).max_poise), GOLD)
		_text(Vector2(w * 0.5, h - 140), "The Sexton", 20, PALE, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_ultimate(Vector2(w * 0.5, h - 62))
	if v.phase == "run" and screen == "play":
		_text(Vector2(w * 0.5, h * 0.74), _prompt(), 21, PALE, HORIZONTAL_ALIGNMENT_CENTER)
	if _help_t > 0.0 and not Args.has("bot"):
		for i: int in HELP.size():
			var c := PALE
			c.a = minf(1.0, _help_t)
			_text(Vector2(w * 0.5, h * 0.77 + i * 22), HELP[i], 16, c, HORIZONTAL_ALIGNMENT_CENTER)
	if _banner_t > 0.0:
		var c := PALE
		c.a = minf(1.0, _banner_t * 1.5)
		_text(Vector2(w * 0.5, h * 0.17), _banner, 38, c, HORIZONTAL_ALIGNMENT_CENTER)
	if _note_t > 0.0:
		var c := GOLD
		c.a = minf(1.0, _note_t * 1.5)
		_text(Vector2(w * 0.5, h * 0.235), _note, 24, c, HORIZONTAL_ALIGNMENT_CENTER)
		c = Color(DIM, c.a)
		_text(Vector2(w * 0.5, h * 0.235 + 26), _small, 17, c, HORIZONTAL_ALIGNMENT_CENTER)


## What is inside him. By day how far the Hound has stirred, by night how hot the hunt is; it blinks while it feeds on him.
func _draw_inside(v: PiercedSim) -> void:
	if v == null:
		return
	var k := v.heat if v.beast else v.stir
	var eating := v.feeding()
	var c := Color(0.62, 0.10, 0.13)
	if eating and (v.t / 12) % 2 == 0:
		c = Color(1.0, 0.45, 0.40)
		k = 1.0
	_bar(Rect2(30, 60, 150, 4), k, c)
	if eating:
		_text(Vector2(192, 68), "The Hound feeds on you", 15, Color(0.95, 0.42, 0.38))


## Thin, dark-edged, with pointed ends: part of the picture instead of a gauge laid on it.
func _bar(r: Rect2, k: float, c: Color, back: Color = Color(0.05, 0.045, 0.055, 0.82)) -> void:
	var tip := r.size.y * 0.5
	var shape := func(x0: float, x1: float, grow: float) -> PackedVector2Array:
		return PackedVector2Array([Vector2(x0 - tip - grow, r.position.y + tip), Vector2(x0, r.position.y - grow), Vector2(x1, r.position.y - grow),
			Vector2(x1 + tip + grow, r.position.y + tip), Vector2(x1, r.end.y + grow), Vector2(x0, r.end.y + grow)])
	draw_colored_polygon(shape.call(r.position.x, r.end.x, 1.5), Color(0.36, 0.29, 0.18, 0.85) if r.size.y > 8.0 else Color(0.02, 0.015, 0.02, 0.8))
	draw_colored_polygon(shape.call(r.position.x, r.end.x, 0.0), Color(back, 1.0))
	if k > 0.01:
		var x1 := r.position.x + r.size.x * clampf(k, 0.0, 1.0)
		draw_colored_polygon(shape.call(r.position.x, x1, 0.0), c.darkened(0.28))
		draw_rect(Rect2(r.position.x, r.position.y + r.size.y * 0.18, x1 - r.position.x, r.size.y * 0.3), c.lightened(0.08))


func _prompt() -> String:
	var v := vale()
	var here := v.in_reach()
	match here.get("kind", ""):
		"bell":
			return "E   Ring the bell and rest" if not v.hunted() else "The dead are too close to rest"
		"reliquary":
			return "E   Open the reliquary"
		"gate":
			return "E   Open the bell gate" if v.gate_open() else "The gate is sealed.  Wardens still standing: %d of %d must fall" % [int(v.rules["wardens_needed"]) - v.wardens_slain, int(v.rules["wardens_needed"])]
	return ""


## A small sun or moon, and how long it has left.
func _draw_hour(at: Vector2) -> void:
	var v := vale()
	var night := v.is_night() or v.hour() == "dawn"
	var spec: Dictionary = v.rules["hours"]
	var whole := float(spec["night"]) if v.is_night() else float(spec["dawn"]) + float(spec["day"]) + float(spec["dusk"])
	draw_circle(at, 12.0, Color(0.03, 0.025, 0.035, 0.8))
	draw_arc(at, 12.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(v.until_turn() / whole, 0.0, 1.0), 28, Color(0.62, 0.72, 0.95) if v.is_night() else GOLD, 2.0)
	draw_circle(at, 6.0, Color(0.86, 0.84, 0.76) if night else Color(0.80, 0.52, 0.26))
	if night:
		draw_circle(at + Vector2(3.0, -1.5), 5.0, Color(0.03, 0.025, 0.035))


## Bells she has rung, the gate, and what she dropped, along the top of the screen.
func _draw_compass(w: float) -> void:
	var half := 230.0
	draw_rect(Rect2(w * 0.5 - half, 30, half * 2.0, 2), Color(PALE, 0.35))
	var v := vale()
	for i: int in 8:
		_mark_on(w * 0.5, half, i * 45.0, ["N", "", "W", "", "S", "", "E", ""][i], Color(PALE, 0.55), 15)
	for b: int in v.terrain.bells.size():
		if v.terrain.bells[b]["done"]:
			_point_on(w * 0.5, half, v.terrain.bells[b]["pos"], GOLD, 4.0)
	if not v.boss_slain:
		_point_on(w * 0.5, half, v.terrain.gate, Color(0.86, 0.3, 0.26), 6.0)
	if not v.pile.is_empty():
		_point_on(w * 0.5, half, v.pile["pos"], TEAL, 7.0)


func _mark_on(mid: float, half: float, bearing: float, label: String, c: Color, s: int) -> void:
	var off := wrapf(sim.yaw - bearing, -180.0, 180.0) / 65.0
	if absf(off) < 1.0:
		draw_rect(Rect2(mid + off * half - 1, 26, 2, 10), Color(c, c.a * (1.0 - absf(off) * 0.6)))
		_text(Vector2(mid + off * half - 20, 54), label, s, Color(c, c.a * (1.0 - absf(off) * 0.6)), HORIZONTAL_ALIGNMENT_CENTER, 40)


func _point_on(mid: float, half: float, at: Vector3, c: Color, r: float) -> void:
	var d := at - sim.pos
	var off := wrapf(sim.yaw - rad_to_deg(atan2(-d.x, -d.z)), -180.0, 180.0) / 65.0
	if Vector2(d.x, d.z).length() < 4.0:
		return
	var x := mid + clampf(off, -1.0, 1.0) * half
	draw_colored_polygon(PackedVector2Array([Vector2(x, 31 - r), Vector2(x + r, 31), Vector2(x, 31 + r), Vector2(x - r, 31)]), c if absf(off) < 1.0 else Color(c, 0.45))


## Life over whoever is in the fight, and the mark of the one she has locked on to.
func _draw_foes() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for o: HordeSim.Foe in sim.foes:
		var f := o as ValeSim.Dead
		if f == sim.boss or f.pos.distance_to(sim.pos) > 26.0 or cam.is_position_behind(f.pos):
			if f != vale().lock:
				continue
		var tall: float = {"husk": 1.9, "cur": 1.5, "bearer": 2.7, "lid": 2.1, "mourner": 2.75, "warden": 3.6, "sexton": 5.6}[f.kind]
		var top := f.pos + Vector3.UP * tall
		if cam.is_position_behind(top):   # beside or behind the eye it has no place on the screen, and the sum gives millions
			continue
		var at := cam.unproject_position(top)
		if not get_viewport_rect().grow(200.0).has_point(at):
			continue
		if f != sim.boss and (f.hp < f.max_hp or f == vale().lock):
			var wide := 46.0 if f.mass < 3.0 else 74.0 if f.mass < 8.0 else 130.0
			_bar(Rect2(at.x - wide * 0.5, at.y - 8, wide, 5), f.hp / f.max_hp, BLOOD if f.state != "broken" else GOLD)
			if f.kind == "warden":
				_text(at + Vector2(0, -14), "Warden", 15, DIM, HORIZONTAL_ALIGNMENT_CENTER)
		if f == vale().lock:
			var m := cam.unproject_position(f.pos + Vector3.UP * tall * 0.52)
			draw_arc(m, 9, 0, TAU, 20, Color(0.02, 0.015, 0.02, 0.8), 5)
			draw_arc(m, 9, 0, TAU, 20, TEAL, 2.5)


func _draw_down() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.012, 0.015, clampf(_down * 0.45 - 0.3, 0.0, 0.72)))
	var c := Color(0.8, 0.25, 0.23, clampf(_down * 1.2 - 0.3, 0.0, 1.0))
	_text(size * Vector2(0.5, 0.46), "The earth takes you back", 46, c, HORIZONTAL_ALIGNMENT_CENTER)
	if not vale().pile.is_empty():
		_text(size * Vector2(0.5, 0.46) + Vector2(0, 40), "What you carried waits where you fell", 20, Color(TEAL, c.a), HORIZONTAL_ALIGNMENT_CENTER)


## Whether the page of the arts is what is open.
func _on_page() -> bool:
	return screen in ["rest", "paused"] and sim is ArtsSim


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and page != null:   # its buttons hold it, and it holds them
		page.lets_go()


func _draw_tree(can_buy: bool) -> void:
	if not sim is ArtsSim:
		super(can_buy)
		return
	if page == null:
		page = ArtPage.new(self)
	page.draw(get_process_delta_time(), can_buy)
	_text(Vector2(size.x * 0.5, 50), _tree_title(can_buy), 32, PALE, HORIZONTAL_ALIGNMENT_CENTER)
	_text(Vector2(size.x * 0.5, 76), "%d embers" % tree.embers, 19, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_tree_footer(can_buy, size.x * 0.5, size.y - 56.0)


func _gui_input(event: InputEvent) -> void:
	if _on_page() and page != null and event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and page.click((event as InputEventMouseButton).position):
		accept_event()
		return
	super(event)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not _on_page() or page == null:
		return
	var back: bool = event is InputEventJoypadButton and event.pressed and (event as InputEventJoypadButton).button_index in [JOY_BUTTON_B, JOY_BUTTON_START]
	if back:
		(leave_wanted if screen == "rest" else resume_wanted).emit()
	if back or page.take(event, screen == "rest"):
		get_viewport().set_input_as_handled()


## What is on 1, 2 and 3, and how far each is from being sharp again; then the ultimate he has learnt, or the Last Rite.
func _draw_ultimate(at: Vector2) -> void:
	var his := sim as ArtsSim
	if his == null:
		super(at)
		return
	for i: int in ArtKit.SLOTS:
		var one := his.kit.at(his.beast, i)
		if one == null:
			continue
		var spot := at + Vector2(78 + i * 52, 14)
		var why := his.why_not(one)
		var tone := PALE if why in ["", "air"] else DIM.darkened(0.45)
		draw_circle(spot, 21, Color(0.02, 0.015, 0.02, 0.88))
		draw_arc(spot, 20, 0, TAU, 30, Color(0.47, 0.39, 0.27, 0.9 if why == "" else 0.45), 1.5, true)
		if his.blunt.has(one.id):   # each blow of his own that lands closes one part of the ring
			var whole := maxi(1, one.whet)
			var left := clampi(his.blunt[one.id].x, 0, whole)
			for part: int in whole - left:
				draw_arc(spot, 20, -PI / 2 + TAU * part / whole + 0.10, -PI / 2 + TAU * (part + 1) / whole - 0.10, 14, BLOOD.lightened(0.15), 3.0, true)
		ArtSigns.draw(self, one.id, spot, 12.0, tone, 1.5)
		_text(spot + Vector2(0, 35), str(i + 1), 13, tone, HORIZONTAL_ALIGNMENT_CENTER)
	var great := his.kit.at(his.beast, ArtKit.SLOTS)
	if great == null:
		super(at)
		return
	var full := clampf(sim.gauge / float(sim.rules["ultimate"]["gauge"]), 0.0, 1.0)
	var ready := full >= 1.0
	var c := Color(1.0, 0.86, 0.5) if ready else GOLD.darkened(0.2)
	if ready:
		draw_arc(at, 47 + 2 * sin(Time.get_ticks_msec() * 0.005), 0, TAU, 40, Color(BLOOD.lightened(0.3), 0.6), 3, true)
	draw_circle(at, 42, Color(0.02, 0.015, 0.02, 0.9))
	draw_arc(at, 37, -PI / 2, -PI / 2 + TAU * full, 48, BLOOD.lightened(0.15) if not ready else c, 5, true)
	ArtSigns.draw(self, great.id, at, 21.0, PALE if ready else DIM.darkened(0.2), 2.0)
	_text(at + Vector2(-262, 18), ("Q   %s" % great.name) if ready else "%s %d%%" % [great.name, int(full * 100)], 17 if ready else 15, c if ready else DIM, HORIZONTAL_ALIGNMENT_RIGHT, 200)


# --- bells, pause, map ----------------------------------------------------------------------------

func _tree_title(can_buy: bool) -> String:
	return "The bell keeps you" if can_buy else "VAELORN"


## Loudness, a tenth at a time.
func _dial(at: Vector2, label: String, bus: String) -> void:
	_text(at + Vector2(0, 19), label, 15, DIM)
	_button(Rect2(at + Vector2(62, 0), Vector2(28, 28)), "-", func() -> void: sound.set_level(bus, float(sound.levels[bus]) - 0.1))
	_text(at + Vector2(92, 20), "%d%%" % roundi(float(sound.levels[bus]) * 100.0), 16, PALE, HORIZONTAL_ALIGNMENT_CENTER, 52)
	_button(Rect2(at + Vector2(146, 0), Vector2(28, 28)), "+", func() -> void: sound.set_level(bus, float(sound.levels[bus]) + 0.1))


## How much of what is hard on the eyes: a quarter at a time, and "off".
func _ease(at: Vector2, label: String, what: String) -> void:
	_text(at + Vector2(0, 19), label, 15, DIM)
	var set_to := func(much: float) -> void:
		Comfort.put(what, much)
		Comfort.keep()
		if sound != null:
			sound.play("tap")
	_button(Rect2(at + Vector2(112, 0), Vector2(28, 28)), "-", func() -> void: set_to.call(Comfort.level(what) - 0.25))
	_text(at + Vector2(142, 20), "%d%%" % roundi(Comfort.level(what) * 100.0) if Comfort.level(what) > 0.0 else "off", 16, PALE, HORIZONTAL_ALIGNMENT_CENTER, 52)
	_button(Rect2(at + Vector2(196, 0), Vector2(28, 28)), "+", func() -> void: set_to.call(Comfort.level(what) + 0.25))


func _tree_footer(can_buy: bool, mid: float, y: float) -> void:
	if not can_buy:
		_ease(Vector2(28, 8), "Flashes", "flashes")
		_ease(Vector2(28, 38), "Impact frames", "impact")
		_ease(Vector2(28, 68), "Camera shake", "shake")
		if sound != null:
			_dial(Vector2(size.x - 206, 22), "Sound", "World")
			_dial(Vector2(size.x - 206, 56), "Music", "Music")
		_button(Rect2(mid - 150, y - 12, 300, 44), "Esc   Back", func() -> void: resume_wanted.emit())
		_button(Rect2(mid + 200, y - 6, 260, 32), "Erase this world?  Click again" if _sure else "Begin the world again", func() -> void:
			if _sure:
				restart_wanted.emit()
			_sure = true, true, BLOOD.lightened(0.2) if _sure else DIM)
		for i: int in HELP.size():
			_text(Vector2(28, y + 2 + i * 15), HELP[i], 12, DIM)
		return
	var v := vale()
	_button(Rect2(mid - 150, y - 12, 300, 44), "E   Rise", func() -> void: leave_wanted.emit())
	_button(Rect2(mid + 180, y - 6, 150, 32), "Take all back", func() -> void: refund_wanted.emit(), not ((sim as ArtsSim).kit.known.is_empty() if sim is ArtsSim else tree.owned.is_empty()))
	_button(Rect2(mid + 340, y - 6, 170, 32), "Wait for morning" if v.is_night() or v.hour() == "dawn" else "Wait for night", func() -> void: wait_wanted.emit())
	var x := 24.0
	_text(Vector2(x, y - 24), "Walk the bell road to", 14, DIM)
	for i: int in v.terrain.bells.size():
		var b: Dictionary = v.terrain.bells[i]
		if b["done"] and i != v.last_bell:
			var label: String = v.vale().place(b["place"])["name"]
			var col := (x - 24.0) / 158.0
			_button(Rect2(24 + fmod(col, 3.0) * 158.0, y - 14 + floorf(col / 3.0) * 32.0, 152, 27), "", func() -> void: travel_wanted.emit(i))
			draw_string(font, Vector2(24 + fmod(col, 3.0) * 158.0, y + 4 + floorf(col / 3.0) * 32.0), label, HORIZONTAL_ALIGNMENT_CENTER, 152, 14, PALE)
			x += 158.0


func _draw_whole_map() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.025, 0.03, 0.86))
	var v := vale()
	var land := v.vale()
	var scale_ := (size.y - 130.0) / (land.half * 2.0)
	var mid := size * 0.5 + Vector2(0, 16)
	var put := func(p: Vector2) -> Vector2: return mid + p * scale_
	_text(Vector2(size.x * 0.5, 44), "The Vale", 32, PALE, HORIZONTAL_ALIGNMENT_CENTER)
	draw_rect(Rect2(mid - Vector2.ONE * land.half * scale_, Vector2.ONE * land.half * 2.0 * scale_), Color(0.11, 0.105, 0.10))
	for r: Array in land.roads:
		var ends: Array = [r[0], r[1]]
		var known := land.places.any(func(p: Dictionary) -> bool: return p["id"] in v.found and p["at"] in ends)
		if known:
			draw_dashed_line(put.call(r[0]), put.call(r[1]), Color(0.45, 0.41, 0.35), 3.0, 9.0)
	for p: Dictionary in land.places:
		var at: Vector2 = put.call(p["at"])
		if p["id"] in v.found:
			draw_arc(at, float(p["r"]) * scale_, 0, TAU, 40, Color(0.5, 0.46, 0.4), 2.0)
			_text(at + Vector2(0, float(p["r"]) * scale_ + 18), p["name"], 17, PALE, HORIZONTAL_ALIGNMENT_CENTER)
			if (p["foes"] as Dictionary).has("warden"):
				var down: bool = p["id"] in v.slain_wardens
				_text(at + Vector2(0, float(p["r"]) * scale_ + 36), "Warden slain" if down else "A Warden stands here", 13, DIM if down else Color(0.86, 0.36, 0.3), HORIZONTAL_ALIGNMENT_CENTER)
		else:
			_text(at + Vector2(0, 8), "?", 26, Color(0.5, 0.46, 0.4), HORIZONTAL_ALIGNMENT_CENTER)
	for b: Dictionary in land.bells:
		if b["done"]:
			draw_circle(put.call(Vector2(b["pos"].x, b["pos"].z)), 5, GOLD)
	if not v.pile.is_empty():
		var at: Vector2 = put.call(Vector2(v.pile["pos"].x, v.pile["pos"].z))
		draw_circle(at, 6, TEAL)
		_text(at + Vector2(10, 5), "What you dropped", 14, TEAL)
	var me: Vector2 = put.call(Vector2(v.pos.x, v.pos.z))
	var a := -deg_to_rad(v.yaw)
	draw_colored_polygon(PackedVector2Array([me + Vector2(0, -11).rotated(a), me + Vector2(7, 8).rotated(a), me + Vector2(-7, 8).rotated(a)]), Color(0.95, 0.5, 0.45))
	_text(Vector2(size.x * 0.5, size.y - 16), "M   Close", 16, DIM, HORIZONTAL_ALIGNMENT_CENTER)
