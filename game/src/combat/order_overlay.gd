class_name OrderOverlay
extends Node3D
## Mouse layer of the Combat Lab. Every physics frame it raycasts the cursor and pushes an "aim" command;
## while the mode is planning it shows the grid and turns clicks into recorded order commands:
## LMB on a party member = select it; RMB on the ground = move; RMB on an enemy = attack; Shift+RMB = queue.
## Mode D uses LMB for move. All clicks go through Replay.push_command, so orders replay exactly.

var w: CombatWorld
var camera: Camera3D
var _tiles: Dictionary = {}
var _hover: Vector2i = Vector2i(-1, -1)
var _hover_unit: Unit = null
var _last_aim: Vector2i = Vector2i(-2, -2)
var _mat_tile: StandardMaterial3D
var _mat_hover: StandardMaterial3D
var _mat_order: StandardMaterial3D
var _select_ring: MeshInstance3D
var _order_marks: Array[MeshInstance3D] = []
var _was_planning: bool = false


func setup(world: CombatWorld, cam: Camera3D) -> void:
	w = world
	camera = cam
	_mat_tile = CombatWorld._unshaded(Color(0.35, 0.85, 1.0, 0.18), true)
	_mat_hover = CombatWorld._unshaded(Color(1.0, 0.85, 0.3, 0.6), true)
	_mat_order = CombatWorld._unshaded(Color(0.4, 0.95, 1.0, 0.85), true)
	var start: Vector2i = w.party[0].cell()
	var reach: Dictionary = w.grid.reachable(start, 999)  # only cells a party member can walk to
	for z: int in w.arena.depth:
		for x: int in w.arena.width:
			var c := Vector2i(x, z)
			if not reach.has(c):
				continue
			var t := MeshInstance3D.new()
			var pm := PlaneMesh.new()
			pm.size = Vector2(0.9, 0.9)
			t.mesh = pm
			t.material_override = _mat_tile
			t.position = w.arena.cell_center(c) + Vector3(0, 0.03, 0)
			t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			t.visible = false
			add_child(t)
			_tiles[c] = t
	_select_ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.45
	tm.outer_radius = 0.55
	_select_ring.mesh = tm
	_select_ring.material_override = CombatWorld._unshaded(Color(0.4, 0.95, 1.0))
	add_child(_select_ring)


func _physics_process(_delta: float) -> void:
	_raycast()
	if _hover != _last_aim and _hover.x >= 0:
		_last_aim = _hover
		Replay.push_command({"type": "aim", "cell": [_hover.x, _hover.y]})
	var planning := w.mode.planning_active()
	if planning != _was_planning:
		for t: MeshInstance3D in _tiles.values():
			t.visible = planning
		_was_planning = planning
	if planning:
		for c: Vector2i in _tiles:
			(_tiles[c] as MeshInstance3D).material_override = _mat_hover if c == _hover else _mat_tile
	var sel: Unit = w.party[w.selected_index]
	_select_ring.visible = planning and sel.alive()
	_select_ring.position = sel.global_position + Vector3(0, 0.06, 0)
	_draw_orders(planning)


func _draw_orders(planning: bool) -> void:
	for m: MeshInstance3D in _order_marks:
		m.queue_free()
	_order_marks.clear()
	if not planning:
		return
	for u: Unit in w.party:
		var n := 1
		for o: Dictionary in u.orders:
			var pos := Vector3.ZERO
			if o.has("cell"):
				pos = w.arena.cell_center(Vector2i(int(o["cell"][0]), int(o["cell"][1])))
			elif o.has("target"):
				var t: Unit = w.unit_by_id(int(o["target"]))
				if t == null:
					continue
				pos = t.global_position
			var m := MeshInstance3D.new()
			var pr := PrismMesh.new()
			pr.size = Vector3(0.3, 0.3, 0.3)
			m.mesh = pr
			m.material_override = _mat_order
			m.position = pos + Vector3(0, 0.9 + 0.2 * n, 0)
			m.rotation_degrees = Vector3(180, 0, 0)
			add_child(m)
			_order_marks.append(m)
			n += 1


func _raycast() -> void:
	var vp := get_viewport()
	if vp == null or camera == null:
		return
	var mp := vp.get_mouse_position()
	var from := camera.project_ray_origin(mp)
	var to := from + camera.project_ray_normal(mp) * 200.0
	var q := PhysicsRayQueryParameters3D.create(from, to, 1 | 2)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	_hover_unit = null
	if hit.is_empty():
		return
	var col: Object = hit["collider"]
	if col is Unit:
		_hover_unit = col
		_hover = (col as Unit).cell()
	else:
		var p: Vector3 = hit["position"] - (hit["normal"] as Vector3) * 0.05
		_hover = w.arena.world_to_cell(p)


func _unhandled_input(event: InputEvent) -> void:
	if Replay.mode == Replay.Mode.PLAY or not (event is InputEventMouseButton) or not event.pressed:
		return
	if not w.mode.planning_active():
		return
	var mb := event as InputEventMouseButton
	var sel: Unit = w.party[w.selected_index]
	if mb.button_index == MOUSE_BUTTON_LEFT and _hover_unit != null and _hover_unit.team == "party":
		Replay.push_command({"type": "select", "index": w.party.find(_hover_unit)})
		return
	var is_move_click := mb.button_index == MOUSE_BUTTON_RIGHT or (mb.button_index == MOUSE_BUTTON_LEFT and w.mode.mouse_orders_lmb_move())
	if not is_move_click or not w.arena.in_bounds(_hover):
		return
	var queue := mb.shift_pressed
	if _hover_unit != null and _hover_unit.team == "enemy" and mb.button_index == MOUSE_BUTTON_RIGHT:
		Replay.push_command({"type": "order", "unit": sel.id, "kind": "attack", "target": _hover_unit.id, "queue": queue})
	else:
		Replay.push_command({"type": "order", "unit": sel.id, "kind": "move", "cell": [_hover.x, _hover.y], "queue": queue})
