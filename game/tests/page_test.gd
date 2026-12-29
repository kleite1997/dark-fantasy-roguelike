class_name PageTest
extends RefCounted
## The page of the three paths: that everything on it exists and can be reached without a mouse, what clicks and buttons ask for, and that
## the old tree gives back what was paid.


static func run(host: Node, check: Callable) -> void:
	var sim := ArtsTest._with(&"headsmans_reap")
	sim.kit.unlearn()
	sim.phase = "rest"
	var hud := ValeHud.new()
	hud.size = Vector2(1280, 720)
	host.add_child(hud)
	hud.sim = sim
	hud.tree = sim.tree
	hud.screen = "rest"
	hud.page = ArtPage.new(hud)
	var page := hud.page
	hud.art_wanted.connect(func(c: Dictionary) -> void: sim.step(Vector2.ZERO, [c]))
	_whole(check, page)
	_reach(check, page)
	_asks(check, hud, page, sim)
	_paths(check)
	_old(check)
	hud.queue_free()


static func _whole(check: Callable, page: ArtPage) -> void:
	var on: Array = page.spec["arts"].keys()
	var lost: Array = []
	for one: Art in page.kit().book.learnt():
		if String(one.id) not in on or not ArtSigns.MARKS.has(one.id) or page.spec["arts"][String(one.id)]["shows"].is_empty():
			lost.append(one.id)
	check.call("page: every art has a place, a mark and a move to show %s" % [lost], lost.is_empty() and on.size() == page.kit().book.learnt().size())
	var close := 999.0
	for a: String in on:
		for b: String in on:
			if a != b:
				close = minf(close, page.place(StringName(a)).distance_to(page.place(StringName(b))))
	check.call("page: no two marks touch (%.0f apart)" % close, close > 76.0)
	var broken: Array = []
	for a: String in on:
		for p: Array in page.spec["arts"][a]["shows"]:
			if not page.kit().book.arts.values().any(func(o: Art) -> bool: return String(o.pose) == p[0] and o.fits(p[1] == "wolf")):
				broken.append(p)
	check.call("page: every pose it shows is one an art has %s" % [broken], broken.is_empty())


## With nothing but four directions, from the first mark to every other.
static func _reach(check: Callable, page: ArtPage) -> void:
	var seen: Array[StringName] = [&"headsmans_reap"]
	var todo: Array[StringName] = [&"headsmans_reap"]
	while not todo.is_empty():
		var from: StringName = todo.pop_back()
		for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			page.chosen = from
			page.go(way)
			if page.chosen not in seen:
				seen.append(page.chosen)
				todo.append(page.chosen)
	check.call("page: arrows alone reach all %d" % seen.size(), seen.size() == page.spec["arts"].size())


static func _key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = true
	return e


static func _pad(button: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = button
	e.pressed = true
	return e


static func _asks(check: Callable, hud: ValeHud, page: ArtPage, sim: ArtsSim) -> void:
	sim.tree.embers = 200
	page.chosen = &"headsmans_reap"
	page.take(_key(KEY_ENTER), true)
	check.call("page: Enter learns, and it is paid for", sim.kit.grade(&"headsmans_reap") == 1 and sim.tree.embers == 170)
	page.chosen = &"guard_piercer"
	page.take(_pad(JOY_BUTTON_A), true)
	check.call("page: so does A", sim.kit.grade(&"guard_piercer") == 1 and sim.tree.embers == 140)
	page.take(_pad(JOY_BUTTON_X), true)
	check.call("page: X puts it on the first button, and what was there takes its place", sim.kit.at(false, 0).id == &"guard_piercer" and sim.kit.at(false, 1).id == &"headsmans_reap")
	page.take(_key(KEY_3), true)
	check.call("page: 3 on the third", sim.kit.at(false, 2).id == &"guard_piercer")
	page.chosen = &"iron_verdict"
	page.take(_key(KEY_ENTER), false)
	check.call("page: away from a bell nothing is learnt", sim.kit.grade(&"iron_verdict") == 0 and sim.tree.embers == 140)
	page.chosen = &"last_sin"
	page.take(_key(KEY_ENTER), true)
	page.take(_key(KEY_1), true)
	check.call("page: nor what is still shut", sim.kit.grade(&"last_sin") == 0 and sim.tree.embers == 140)
	page.chosen = &"headsmans_reap"
	var lean := InputEventJoypadMotion.new()
	lean.axis = JOY_AXIS_LEFT_X
	lean.axis_value = 1.0
	page.take(lean, true)
	var after := page.chosen
	page.take(lean, true)
	check.call("page: one push of the stick is one mark", after == &"offensive_metamorphosis" and page.chosen == after)
	sim.step(Vector2.ZERO, [{"do": "refund"}])
	check.call("page: taking all back gives all back", sim.kit.known.is_empty() and sim.tree.embers == 200)
	sim.step(Vector2.ZERO, [{"do": "buy", "id": "long_haft"}])
	check.call("page: the old tree sells nothing any more", sim.tree.owned.is_empty() and sim.tree.embers == 200)


## Each path can be walked to its end with what it asks for, and in no other order.
static func _paths(check: Callable) -> void:
	for end: StringName in [&"hunters_requiem", &"soul_devourer", &"last_sin"]:
		var kit := ArtKit.new()
		var paid := 0
		var steps := 0
		while kit.grade(end) == 0 and steps < 12:
			var next := _next(kit, end)
			paid += kit.learn(next, 9999)
			steps += 1
		check.call("page: %s is reached after %d arts and %d embers" % [end, steps, paid], kit.grade(end) == 1)
	var all := 0
	for one: Art in ArtBook.open().learnt():
		for c: int in one.costs:
			all += c
	check.call("page: everything there is costs %d" % all, all > 0)
	var curse := ArtKit.new()
	curse.learn(&"headsmans_reap", 99)
	check.call("page: the curse needs both of them", curse.blocked(&"offensive_metamorphosis", 999) == "Needs Abyssal Fury")


static func _next(kit: ArtKit, want: StringName) -> StringName:
	for need: StringName in kit.book.art(want).needs:
		if kit.grade(need) == 0:
			return _next(kit, need)
	return want


static func _old(check: Callable) -> void:
	var before := ArtsTest._with(&"headsmans_reap")
	var d := before.keep()
	d["owned"] = ["long_haft", "honed_edge"]
	d["embers"] = 7
	d = JSON.parse_string(JSON.stringify(d))
	before.recall(d)
	check.call("a world from before: what the old tree had cost is given back (%d), its gifts are gone, the arts stay" % before.tree.embers, before.tree.embers == 57 and before.tree.owned.is_empty() and before.nodes.is_empty() and before.kit.grade(&"headsmans_reap") == 3)
	var again: Dictionary = JSON.parse_string(JSON.stringify(before.keep()))
	before.recall(again)
	check.call("and only once", before.tree.embers == 57)
