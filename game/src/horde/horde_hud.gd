class_name HordeHud
extends Control
## Everything written over the Horde Lab: life, souls, time, map, damage numbers, the three cards and the skill tree.
## Drawn directly, so it stays sharp over the coarse 3D picture. It asks for things through signals and changes nothing.

signal picked(n: int)
signal reroll_wanted
signal node_wanted(id: String)
signal refund_wanted
signal begin_wanted
signal resume_wanted

const PALE: Color = Color(0.93, 0.9, 0.83)
const DIM: Color = Color(0.74, 0.71, 0.66)
const GOLD: Color = Color(0.93, 0.74, 0.38)
const TEAL: Color = Color(0.37, 0.83, 0.69)
const BLOOD: Color = Color(0.72, 0.16, 0.17)
const PANEL: Color = Color(0.055, 0.05, 0.06, 0.92)
const LETTER: Dictionary = {"scythe": "S", "toll": "T", "wisps": "W", "thorns": "G", "censers": "C"}

var sim: HordeSim
var view: HordeView
var tree: HordeTree
var screen: String = "tree"      # tree, night, paused, over
var earned: int = 0
var font: Font
var _spots: Array[Dictionary] = []  # clickable: {rect, act}
var _hover: Vector2 = Vector2(-1, -1)
var _banner: String = ""
var _banner_t: float = 0.0
var _shown_hp: float = 1.0
var _open_t: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Georgia", "Palatino Linotype", "Times New Roman", "DejaVu Serif", "Liberation Serif", "serif"])
	font = f


func say(text: String) -> void:
	_banner = text
	_banner_t = 2.6


func _process(delta: float) -> void:
	_banner_t = maxf(0.0, _banner_t - delta)
	_open_t = _open_t + delta if sim != null and sim.phase == "choice" else 0.0
	if sim != null:
		_shown_hp = lerpf(_shown_hp, sim.hp / sim.max_hp, minf(1.0, delta * 5.0))
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_hover = (event as InputEventMouseMotion).position
	elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		for s: Dictionary in _spots:
			if (s["rect"] as Rect2).has_point((event as InputEventMouseButton).position):
				(s["act"] as Callable).call()
				accept_event()
				return


# --- drawing --------------------------------------------------------------------------------------

func _draw() -> void:
	_spots.clear()
	if screen == "tree":
		_draw_tree(true)
		return
	if sim == null:
		return
	_draw_numbers()
	_draw_night()
	match screen:
		"night":
			if sim.phase == "choice":
				_draw_cards()
		"paused":
			_draw_tree(false)
		"over":
			_draw_over()


func _text(at: Vector2, s: String, size: int, c: Color = PALE, align: int = HORIZONTAL_ALIGNMENT_LEFT, wide: float = -1.0) -> void:
	if align == HORIZONTAL_ALIGNMENT_CENTER and wide < 0.0:
		wide = 900.0
		at.x -= 450.0
	draw_string_outline(font, at, s, align, wide, size, maxi(3, size / 5), Color(0.02, 0.015, 0.02, 0.85 * c.a))
	draw_string(font, at, s, align, wide, size, c)


func _wrapped(at: Vector2, s: String, size: int, c: Color, wide: float) -> void:
	draw_multiline_string(font, at, s, HORIZONTAL_ALIGNMENT_CENTER, wide, size, -1, c)


func _bar(r: Rect2, k: float, c: Color, back: Color = Color(0.08, 0.07, 0.08, 0.85)) -> void:
	draw_rect(r.grow(2), Color(0.02, 0.015, 0.02, 0.9))
	draw_rect(r, back)
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(k, 0.0, 1.0), r.size.y)), c)
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(k, 0.0, 1.0), maxf(1.0, r.size.y * 0.25))), c.lightened(0.25))


func _draw_night() -> void:
	var w := size.x
	var h := size.y
	_bar(Rect2(0, 0, w, 7), sim.xp / sim.xp_needed(), TEAL)
	_text(Vector2(w - 14, 34) - Vector2(200, 0), "Level %d" % sim.level, 20, PALE, HORIZONTAL_ALIGNMENT_RIGHT, 200)
	# life
	var bar := Rect2(24, 26, 270, 20)
	_bar(bar, _shown_hp, Color(0.85, 0.75, 0.6))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(sim.hp / sim.max_hp, 0, 1), bar.size.y)), BLOOD if sim.dark_t <= 0 else Color(0.2, 0.5, 0.45))
	_text(bar.position + Vector2(8, 16), "%d / %d" % [ceili(sim.hp), roundi(sim.max_hp)], 15)
	# what she carries
	var x := 24.0
	for id: String in sim.weapons:
		_chip(Rect2(x, 56, 34, 34), LETTER[id], int(sim.weapons[id]["level"]), GOLD)
		x += 40.0
	x = 24.0
	for id: String in sim.vows:
		_chip(Rect2(x, 98, 26, 26), (sim.rules["vows"][id]["name"] as String).trim_prefix("Vow of ").left(1), int(sim.vows[id]), TEAL)
		x += 32.0
	# the night
	var left := sim.night_left()
	var after := sim.seconds() - float(sim.rules["night_seconds"])
	_text(Vector2(w * 0.5, 44), "%d:%02d" % [int(left) / 60, int(left) % 60] if left > 0.0 else "+%d:%02d" % [int(after) / 60, int(after) % 60], 30,
		PALE if left > 0.0 else Color(1.0, 0.4, 0.3), HORIZONTAL_ALIGNMENT_CENTER)
	var goal := "Find the bell gate" if not sim.boss_called else ""
	if left <= 0.0 and sim.boss_called == false:
		goal = "The dead do not stop. Find the bell gate"
	_text(Vector2(w * 0.5, 66), goal, 15, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	_text(Vector2(w - 214, 210), "%d slain" % sim.kills, 15, DIM, HORIZONTAL_ALIGNMENT_RIGHT, 200)
	_draw_map(Vector2(w - 90, 118), 74.0)
	if sim.boss != null and not sim.boss.dead:
		_bar(Rect2(w * 0.5 - 280, h - 132, 560, 13), sim.boss.hp / sim.boss.max_hp, BLOOD)
		_text(Vector2(w * 0.5, h - 140), "The Sexton", 20, PALE, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_ultimate(Vector2(w * 0.5, h - 62))
	var ready := sim.dash_wait <= 0
	_text(Vector2(w * 0.5 + 62, h - 44), "Shift  dash" if ready else "dash %.1f" % (sim.dash_wait / 60.0), 15, PALE if ready else DIM)
	var here := sim.in_reach() if sim.phase == "run" else {}
	if not here.is_empty():
		var price := ceili(minf(sim.max_hp * float(sim.rules["map"]["reliquary_price"]), sim.hp - 1.0))
		_text(Vector2(w * 0.5, h * 0.72), "E   Open the bell gate" if here["kind"] == "gate" else "E   Open the reliquary   (it takes %d life, and holds an Epic or better)" % price, 21, PALE, HORIZONTAL_ALIGNMENT_CENTER)
	if _banner_t > 0.0:
		var c := PALE
		c.a = minf(1.0, _banner_t * 1.5)
		_text(Vector2(w * 0.5, h * 0.27), _banner, 38, c, HORIZONTAL_ALIGNMENT_CENTER)


func _chip(r: Rect2, letter: String, level: int, c: Color) -> void:
	draw_rect(r.grow(1.5), Color(0.02, 0.015, 0.02, 0.9))
	draw_rect(r, Color(0.13, 0.115, 0.12, 0.95))
	draw_rect(r, c.darkened(0.25), false, 1.5)
	var s := int(r.size.y * 0.6)
	draw_string(font, r.position + Vector2(0, r.size.y * 0.7), letter, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, s, c)
	_text(r.position + Vector2(r.size.x - 9, r.size.y + 2), str(level), 13, PALE)


func _draw_ultimate(at: Vector2) -> void:
	var full: float = sim.gauge / float(sim.rules["ultimate"]["gauge"])
	var ready := sim.ultimate_ready()
	var c := Color(1.0, 0.86, 0.5) if ready else GOLD.darkened(0.2)
	if ready:
		draw_arc(at, 47 + 3 * sin(Time.get_ticks_msec() * 0.008), 0, TAU, 40, Color(1.0, 0.86, 0.5, 0.5), 3)
	draw_circle(at, 42, Color(0.02, 0.015, 0.02, 0.9))
	draw_arc(at, 37, -PI / 2, -PI / 2 + TAU * full, 48, c, 6)
	var bell := PackedVector2Array()
	for p: Vector2 in [Vector2(-3, -17), Vector2(3, -17), Vector2(9, -9), Vector2(11, 5), Vector2(17, 12), Vector2(-17, 12), Vector2(-11, 5), Vector2(-9, -9)]:
		bell.append(at + p)
	draw_colored_polygon(bell, c)
	draw_circle(at + Vector2(0, 15), 4, c)
	var name_ := "Dark Form" if sim.has("the_pact") else "Last Rite"
	if sim.dark_t > 0:
		_text(at + Vector2(-262, 18), "Dark Form %d s" % ceili(sim.dark_t / 60.0), 17, TEAL, HORIZONTAL_ALIGNMENT_RIGHT, 200)
	else:
		_text(at + Vector2(-262, 18), ("Q   %s" % name_) if ready else "%s %d%%" % [name_, int(full * 100)], 17 if ready else 15, c if ready else DIM, HORIZONTAL_ALIGNMENT_RIGHT, 200)


## Turns with the camera: up on the map is ahead on the screen.
func _draw_map(at: Vector2, r: float) -> void:
	draw_circle(at, r + 3, Color(0.02, 0.015, 0.02, 0.85))
	draw_circle(at, r, Color(0.13, 0.13, 0.125, 0.85))
	var a := deg_to_rad(sim.yaw)
	var scale_ := r / 46.0
	var put := func(p: Vector3) -> Vector2:
		var d := Vector2(p.x - sim.pos.x, p.z - sim.pos.z).rotated(a) * scale_
		return at + d.limit_length(r - 5)
	for b: Dictionary in sim.terrain.blocks:
		if b["pos"].distance_to(sim.pos) < 44.0:
			draw_rect(Rect2(put.call(b["pos"]) - Vector2.ONE * 2.5, Vector2.ONE * 5), Color(0.33, 0.33, 0.33))
	for f: HordeSim.Foe in sim.foes:
		if f.pos.distance_squared_to(sim.pos) < 42.0 * 42.0:
			draw_rect(Rect2(put.call(f.pos) - Vector2.ONE, Vector2.ONE * (2 if f.mass < 5.0 else 5)), Color(0.85, 0.3, 0.25, 0.85))
	for b: Dictionary in sim.terrain.bells:
		if not b["done"]:
			draw_circle(put.call(b["pos"]), 3.5, GOLD)
	for b: Dictionary in sim.terrain.reliquaries:
		if not b["done"] and b["pos"].distance_to(sim.pos) < 40.0:
			draw_rect(Rect2(put.call(b["pos"]) - Vector2.ONE * 3, Vector2.ONE * 6), Color(0.85, 0.35, 0.3))
	if not sim.boss_called:
		var g: Vector2 = put.call(sim.terrain.gate)
		draw_arc(g, 5, 0, TAU, 12, PALE, 2.5)
	draw_colored_polygon(PackedVector2Array([at + Vector2(0, -7), at + Vector2(5, 5), at + Vector2(-5, 5)]), TEAL)


func _draw_numbers() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or view == null:
		return
	for n: Dictionary in view.numbers:
		var p: Vector3 = n["pos"] + Vector3.UP * (n["t"] * 1.6)
		if cam.is_position_behind(p):
			continue
		var pop := 1.0 + 0.6 * maxf(0.0, 1.0 - n["t"] * 9.0)
		var c := Color(1.0, 0.8, 0.35) if n["crit"] else PALE
		c.a = clampf((0.6 - n["t"]) * 5.0, 0.0, 1.0)
		_text(cam.unproject_position(p) - Vector2(40, 0), str(roundi(n["n"])), int((24 if n["crit"] else 16) * pop), c, HORIZONTAL_ALIGNMENT_CENTER, 80)


func _button(r: Rect2, label: String, act: Callable, on: bool = true, c: Color = GOLD) -> void:
	var over := on and r.has_point(_hover)
	draw_rect(r, Color(0.2, 0.17, 0.15) if over else Color(0.11, 0.1, 0.105))
	draw_rect(r, c if on else DIM.darkened(0.4), false, 2 if over else 1)
	draw_string(font, r.position + Vector2(0, r.size.y * 0.5 + 6), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 18, PALE if on else DIM)
	if on:
		_spots.append({"rect": r, "act": act})


func _draw_cards() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.015, 0.02, 0.62))
	var mid := size * 0.5
	_text(Vector2(mid.x, mid.y - 196), "The dead teach you something", 32, PALE, HORIZONTAL_ALIGNMENT_CENTER)
	var rarities: Array = sim.rules["offer"]["rarities"]
	var card := Vector2(268, 268)
	for i: int in sim.offer.size():
		var c := sim.offer[i]
		var tone := Color(rarities[c["rarity"]]["color"]) if not c.get("new", false) else GOLD
		var rise := maxf(0.0, 1.0 - (_open_t - i * 0.06) * 6.0)
		var r := Rect2(Vector2(mid.x + (i - (sim.offer.size() - 1) * 0.5) * 292.0 - card.x * 0.5, mid.y - 150 + rise * rise * 60.0), card)
		var over := r.has_point(_hover)
		draw_rect(r.grow(4 if over else 2), tone if over else tone.darkened(0.3))
		draw_rect(r, PANEL.lightened(0.05) if over else PANEL)
		draw_rect(Rect2(r.position, Vector2(r.size.x, 34)), tone.darkened(0.62))
		draw_string(font, r.position + Vector2(0, 23), "New" if c.get("new", false) else rarities[c["rarity"]]["id"], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 16, tone)
		draw_string(font, r.position + Vector2(0, 78), c["name"], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 23, PALE)
		draw_string(font, r.position + Vector2(0, 104), ("Attack" if c["kind"] == "weapon" else "Vow") + ("" if c.get("new", false) else "  level %d" % c["level"]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 14, DIM)
		_wrapped(r.position + Vector2(18, 148), c["text"], 19, tone.lightened(0.3), r.size.x - 36)
		draw_string(font, r.position + Vector2(0, r.size.y - 16), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 22, tone)
		_spots.append({"rect": r, "act": func() -> void: picked.emit(i)})
	_button(Rect2(mid.x - 95, mid.y + 140, 190, 36), "R   Reroll (%d left)" % sim.rerolls, func() -> void: reroll_wanted.emit(), sim.rerolls > 0)
	var odds: Array[String] = []
	for q: Dictionary in rarities:
		odds.append("%s %s%%" % [q["id"], str(snappedf(float(q["odds"]) * 100.0, 0.1)).trim_suffix(".0")])
	var until := maxi(0, int(sim.rules["offer"]["pity_after"]) - sim.dry)
	_text(Vector2(mid.x, mid.y + 208), "Odds per card:  " + "   ".join(odds), 15, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	_text(Vector2(mid.x, mid.y + 230), "An Epic or better is certain within %d more offers" % (until + 1), 15, DIM, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_tree(can_buy: bool) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.03, 0.038, 0.80 if can_buy else 0.86))
	var mid := size.x * 0.5
	_text(Vector2(mid, 52), _tree_title(can_buy), 34, PALE, HORIZONTAL_ALIGNMENT_CENTER)
	_text(Vector2(mid, 80), "%d embers" % tree.embers, 20, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var branches: Array = tree.data["branches"]
	var tip: Dictionary = {}
	var gap := (size.y - 270.0) / 4.0
	for b: int in branches.size():
		var branch: Dictionary = branches[b]
		var tone := Color(branch["color"])
		var x := mid + (b - 1) * 390.0
		_text(Vector2(x, 118), branch["name"], 20, tone, HORIZONTAL_ALIGNMENT_CENTER)
		var nodes: Array = branch["nodes"]
		for i: int in nodes.size():
			var n: Dictionary = nodes[i]
			var at := Vector2(x - 130, 158 + i * gap)
			var have: bool = n["id"] in tree.owned
			var why := tree.blocked(n["id"])
			if i < nodes.size() - 1:
				draw_line(at + Vector2(0, 24), at + Vector2(0, gap - 24), tone if have else Color(0.25, 0.24, 0.25), 3)
			var r := 27.0 if n.get("capstone", false) else 20.0
			var rect := Rect2(at - Vector2(34, 34), Vector2(340, 68))
			var over := rect.has_point(_hover)
			if over:
				draw_rect(rect, Color(1, 1, 1, 0.05))
				tip = {"text": "" if have else why}
			draw_circle(at, r + 3, tone if have or why == "" else Color(0.3, 0.29, 0.3))
			draw_circle(at, r, tone.darkened(0.35) if have else Color(0.09, 0.08, 0.09))
			if have:
				draw_colored_polygon(PackedVector2Array([at + Vector2(0, -9), at + Vector2(7, 0), at + Vector2(0, 9), at + Vector2(-7, 0)]), PALE)
			else:
				draw_string(font, at + Vector2(-20, 6), str(int(n["cost"])), HORIZONTAL_ALIGNMENT_CENTER, 40, 17, GOLD if why == "" else DIM)
			var lit := have or why == ""
			draw_string(font, at + Vector2(42, -10), n["name"], HORIZONTAL_ALIGNMENT_LEFT, 260, 18, PALE if lit else DIM)
			draw_multiline_string(font, at + Vector2(42, 9), n["text"], HORIZONTAL_ALIGNMENT_LEFT, 252, 13, 3, Color(0.76, 0.74, 0.7) if lit else Color(0.47, 0.46, 0.44))
			if can_buy and not have and why == "":
				var id: String = n["id"]
				_spots.append({"rect": rect, "act": func() -> void: node_wanted.emit(id)})
	_tree_footer(can_buy, mid, size.y - 56.0)
	if not tip.is_empty() and tip["text"] != "":
		_text(_hover + Vector2(16, 22), tip["text"], 15, Color(1.0, 0.6, 0.5))


func _tree_title(can_buy: bool) -> String:
	return "What the dead left her" if can_buy else "Paused"


func _tree_footer(can_buy: bool, mid: float, y: float) -> void:
	if can_buy:
		_button(Rect2(mid - 150, y - 12, 300, 44), "Enter   Begin the night", func() -> void: begin_wanted.emit())
		_button(Rect2(mid + 180, y - 6, 170, 32), "Take all back", func() -> void: refund_wanted.emit(), not tree.owned.is_empty())
		_text(Vector2(28, y + 4), "WASD move   Space jump   Shift dash", 14, DIM)
		_text(Vector2(28, y + 24), "Mouse camera   Q ultimate   E open", 14, DIM)
	else:
		_button(Rect2(mid - 150, y - 12, 300, 44), "Esc   Back to the night", func() -> void: resume_wanted.emit())


func _draw_over() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.012, 0.015, 0.72))
	var mid := size * 0.5
	var won := sim.phase == "won"
	_text(Vector2(mid.x, mid.y - 130), "The bell falls silent" if won else "Another grave", 48, GOLD if won else Color(0.8, 0.25, 0.23), HORIZONTAL_ALIGNMENT_CENTER)
	_text(Vector2(mid.x, mid.y - 86), "%d:%02d   level %d   %d slain" % [int(sim.seconds()) / 60, int(sim.seconds()) % 60, sim.level, sim.kills], 21, PALE, HORIZONTAL_ALIGNMENT_CENTER)
	_text(Vector2(mid.x, mid.y - 52), "+%d embers" % earned, 24, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var y := mid.y - 14.0
	var total := 0.0
	for k: String in sim.damage_done:
		total += sim.damage_done[k]
	var keys := sim.damage_done.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return sim.damage_done[a] > sim.damage_done[b])
	for k: String in keys.slice(0, 6):
		var name_: String = sim.rules["weapons"][k]["name"] if sim.rules["weapons"].has(k) else {"rite": "Last Rite", "pact": "Dark Form", "bell": "Silent bells"}.get(k, k)
		_text(Vector2(mid.x - 330, y + 13), name_, 16, PALE, HORIZONTAL_ALIGNMENT_RIGHT, 200)
		_bar(Rect2(mid.x - 116, y, 320, 14), sim.damage_done[k] / total, TEAL.darkened(0.2))
		_text(Vector2(mid.x + 214, y + 13), "%d" % roundi(sim.damage_done[k]), 15, DIM)
		y += 25.0
	_button(Rect2(mid.x - 150, size.y - 96, 300, 44), "Enter   Spend the embers", func() -> void: begin_wanted.emit())
