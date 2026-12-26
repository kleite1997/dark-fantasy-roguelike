class_name LabHud
extends CanvasLayer
## Plain readable HUD for the Combat Lab (placeholder until the Art Lab UI direction lands): mode and its
## controls, party status, Resonance state, timers, Omen glyphs on enemies, and the end-of-fight banner.

var w: CombatWorld
var _top: Label
var _party: Label
var _bottom: Label
var _banner: Label
var _omen_labels: Dictionary = {}
var _show_debug: bool = false
var _world_text: Array[Label] = []


func _ready() -> void:
	_top = _label(Vector2(14, 10), 14, Color(0.92, 0.9, 0.95))
	_top.size = Vector2(1250, 80)
	_top.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_party = _label(Vector2(14, 590), 14, Color(0.85, 0.95, 1.0))
	_bottom = _label(Vector2(14, 694), 12, Color(0.75, 0.75, 0.8))
	_bottom.text = "WASD move  LMB/J light  RMB/K heavy  Space dodge  F special  R Resonate  T Pact (striker)  1/2/3 swap  Q/E camera  O Omen  F2 restart  F5-F9 modes A-E  F3 debug"
	_banner = _label(Vector2(380, 300), 34, Color(1.0, 0.85, 0.5))
	_banner.visible = false


func _label(pos: Vector2, size: int, color: Color) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 5)
	add_child(l)
	return l


func bind(world: CombatWorld) -> void:
	w = world
	for l: Label3D in _omen_labels.values():
		if is_instance_valid(l):
			l.queue_free()
	_omen_labels.clear()
	_banner.visible = false


func _process(_delta: float) -> void:
	if w == null or not is_instance_valid(w):
		return
	if Input.is_action_just_pressed("debug_toggle"):
		_show_debug = not _show_debug
	var lines: Array[String] = [w.mode.title + ("   + OMEN" if w.omen else "") + "      time %.1fs" % (w.fight_time / 60.0), w.mode.help]
	lines.append_array(w.mode.hud_lines())
	if _show_debug and not Args.has("capture-frames"):
		lines.append("FPS %d   frame %d   scale %.2f   build %s" % [Engine.get_frames_per_second(), Replay.frame, w.mode.sim_scale(), Replay.build_id()])
	_top.text = "\n".join(lines)
	_party.text = _party_text()
	_update_omen()
	_draw_world_text()
	if w.result != "":
		_banner.visible = true
		_banner.text = {"win": "VICTORY", "lose": "DEFEAT", "timeout": "TIME UP"}.get(w.result, w.result) + \
			"  %.1fs\nF2 retry - F5..F9 try another mode" % (w.fight_time / 60.0)


func _party_text() -> String:
	var out: Array[String] = []
	var res := "RESONANCE: silent while the Pact holds" if w.party[0].dark else "RESONANCE: Ashbrand READY - press R" if w.resonance_available() else \
		("Resonance cooldown %.1fs" % (w.resonance_cooldown / 60.0) if w.resonance_cooldown > 0.0 else "Resonance: caster marks, striker hits the mark")
	out.append(res)
	for k: int in w.party.size():
		var u: Unit = w.party[k]
		var tag := ">" if k == w.controlled_index else (" *" if w.mode.planning_active() and k == w.selected_index else "  ")
		var hp_bar := ""
		for s: int in 10:
			hp_bar += "#" if u.hp > u.max_hp * s / 10.0 else "-"
		var sp := u.cooldown("special")
		var pact := ""
		if u.stats.has("dark_form"):
			var wait := u.cooldown("pact")
			pact = "  PACT: paying life, T lets go, F ends it with the rite" if u.dark else \
				("  pact %.1fs" % (wait / 60.0) if wait > 0.0 else ("  pact READY" if u.hp >= float(u.stats["dark_form"]["min_hp"]) else "  pact: too weak"))
		out.append("%s %d %-8s [%s] %3d  special %s  %s%s%s" % [tag, k + 1, u.role.capitalize(), hp_bar, ceili(u.hp),
			"READY" if sp <= 0.0 else "%.1fs" % (sp / 60.0), u.stance, "  orders %d" % u.orders.size() if not u.orders.is_empty() else "", pact])
	return "\n".join(out)


## The world is drawn in big pixels, too coarse for text: labels that hang in it are written here, over the picture.
func _draw_world_text() -> void:
	var cam := get_viewport().get_camera_3d()
	var used := 0
	for l: Label3D in get_tree().get_nodes_in_group("world_text"):
		l.layers = 0
		if cam == null or not l.is_visible_in_tree() or l.text == "":
			continue
		if used == _world_text.size():
			var fresh := _label(Vector2.ZERO, 13, Color.WHITE)
			fresh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			fresh.size = Vector2(300, 20)
			_world_text.append(fresh)
		var at := _world_text[used]
		at.visible = true
		at.text = l.text
		at.modulate = l.modulate
		at.position = (cam.unproject_position(l.global_position) - Vector2(150, 10)).round()
		used += 1
	for i: int in range(used, _world_text.size()):
		_world_text[i].visible = false


## Omen (F): every enemy shows its next action and when; the elite shows its next two.
func _update_omen() -> void:
	for e: Unit in w.enemies:
		var l: Label3D = _omen_labels.get(e.id)
		if l == null:
			l = Label3D.new()
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.no_depth_test = true
			l.font_size = 30
			l.outline_size = 8
			l.pixel_size = 0.006
			l.modulate = Color(0.85, 0.6, 1.0)
			e.add_child(l)
			l.position.y = e.display_height + 0.75
			l.add_to_group("world_text")
			_omen_labels[e.id] = l
		l.visible = w.omen and e.alive()
		if l.visible:
			l.text = _omen_text(e)


func _omen_text(e: Unit) -> String:
	if e.role == "elite":
		var slam: Dictionary = e.stats["grave_slam"]
		var slam_in := maxf(e.cooldown("grave_slam"), float(slam["first_use"]) - w.fight_time) / 60.0
		var now := "CLEAVE" if e.cooldown("cleave") <= 0.0 else "cleave %.1fs" % (e.cooldown("cleave") / 60.0)
		if e.state == Unit.State.ACTION:
			now = "%s NOW" % e.action_name.to_upper()
		return "%s  |  SLAM %s" % [now, "ready" if slam_in <= 0.0 else "%.1fs" % slam_in]
	if e.state == Unit.State.ACTION:
		return "ATTACK %.1fs" % (maxf(0.0, float(e.action.get("startup", 24)) - e.state_time) / 60.0)
	var t: Unit = w.nearest_party(e, 8.0)
	return "-> %s" % t.role.capitalize() if t != null else "idle"
