class_name ModeAnchors
extends LabMode
## E. Anchors (orders by embodiment): no order menu. When you swap away, the character you leave becomes
## an Anchor: it holds its cell, fights what enters its reach, and fires the special you armed with F.
## Tab = Rally (anchors walk to you). Heavy attack marks the party focus target for 4 s.


func _init() -> void:
	code = "E"
	title = "E  Anchors"
	help = "Play each body. F arms your special (F again casts it now). Swap (1/2/3) leaves an Anchor that holds its cell and fires the armed special. Tab = Rally. Heavy marks the focus target."


func attach(world: CombatWorld) -> void:
	super.attach(world)
	for u: Unit in w.party:
		if u != w.controlled():
			u.anchored = true


func pre_step() -> void:
	var me := w.controlled()
	if me != null and Replay.just_pressed("special") and me.cooldown("special") <= 0.0:
		if not me.armed_special:
			me.armed_special = true
	if Replay.just_pressed("toggle_tactical") and me != null:
		for u: Unit in w.party:
			if u != me and u.alive():
				u.anchored = false
				w.give_order(u, {"kind": "move", "cell": [me.cell().x, me.cell().y]}, false, 1)
	if Replay.just_pressed("heavy") and me != null:
		var t: Unit = w.soft_lock(me, 4.0)
		if t != null:
			w.focus_target = t
			w.focus_time = 240.0
	super.pre_step()
	for u: Unit in w.party:
		if u != me and u.orders.is_empty() and not u.anchored:
			u.anchored = true


## In E, F arms the special; pressing F again while armed casts it yourself.
func player_casts_special() -> bool:
	var me := w.controlled()
	return me != null and me.armed_special and Replay.just_pressed("special") and _armed_before


var _armed_before: bool = false


func post_step(_dt: float) -> void:
	var me := w.controlled()
	_armed_before = me != null and me.armed_special


func on_swap(old: Unit, new_u: Unit) -> void:
	if old != null and old.alive():
		old.anchored = true
		old.orders.clear()
	new_u.anchored = false
	new_u.orders.clear()


func hud_lines() -> Array[String]:
	var armed: Array[String] = []
	for u: Unit in w.party:
		if u.armed_special:
			armed.append(u.role.capitalize())
	return ["Armed: %s   Tab = Rally" % (", ".join(armed) if not armed.is_empty() else "none")]
