class_name Brains
## Decision makers for the M1 Combat Lab. Each returns an intent Dictionary for one unit and one tick:
## {move: Vector3, light/heavy/special/dodge: bool, aim: Vector3}. Brains never touch Input; the player
## brain reads Replay, so every fight replays exactly.


## Controlled character: camera-relative movement and buttons from the replay stream.
static func player(u: Unit, w: Node) -> Dictionary:
	var v := Replay.move_vector()
	var move: Vector3 = w.rig.ground_right() * v.x + w.rig.ground_forward() * v.y
	var i := {"move": move.limit_length(1.0), "aim": w.aim_point_for(u)}
	if w.mode.blocks_player_move():
		i["move"] = Vector3.ZERO
	if not w.mode.blocks_player_dodge():
		i["dodge"] = w.buffered("dodge")
	if w.mode.blocks_player_attacks():
		return i
	i["pact"] = w.buffered("pact")
	i["light"] = w.buffered("attack")
	i["heavy"] = w.buffered("heavy")
	i["special"] = w.mode.player_casts_special() and w.buffered("special")
	if i["light"] or i["heavy"]:
		var t: Unit = w.soft_lock(u, float(u.stats["light"].get("range", 1.6)) * 1.6)
		if t != null:
			i["aim"] = t.global_position
	return i


## Ally AI: run the order queue, else follow the stance. Allies use specials only when ordered.
static func ally(u: Unit, w: Node) -> Dictionary:
	var cfg: Dictionary = w.data["ally_ai"]
	var leader: Unit = w.controlled()
	var i := {"move": Vector3.ZERO, "aim": u.global_position + u.facing}
	# Step out of enemy telegraphs unless holding (the guardian's job may be to stand there).
	if cfg.get("leave_telegraph", true) and u.stance != "hold" and not u.anchored:
		var esc: Vector3 = w.escape_telegraph(u)
		if esc != Vector3.ZERO:
			i["move"] = esc
			return i
	if not u.orders.is_empty():
		return _run_order(u, w, u.orders[0], i)
	if u.anchored:
		return _anchor(u, w, i)
	var engage := float((cfg["engage_radius"] as Dictionary).get(u.stance, 3)) if u.stance != "hold" else 0.0
	var range := _attack_range(u)
	var target: Unit = w.focus_target if w.focus_target != null and w.focus_target.alive() else null
	if target == null:
		# Re-evaluate the target only every `reaction` frames (no superhuman instant retargeting).
		if u.ai_target == null or not u.ai_target.alive() or w.fight_time >= u.ai_next_think:
			u.ai_target = w.nearest_enemy(u, engage + range)
			u.ai_next_think = w.fight_time + float(cfg.get("reaction", 36))
		target = u.ai_target
	if target != null and u.stance != "hold":
		return _attack(u, target, range, i)
	if u.stance == "hold":
		var t: Unit = w.nearest_enemy(u, range)
		if t != null:
			return _attack(u, t, range, i)
		return i
	if leader != null and leader != u:
		var d := leader.global_position - u.global_position
		d.y = 0.0
		if d.length() > float(cfg["follow_distance"]):
			i["move"] = w.steer(u, leader.global_position)
	return i


static func _run_order(u: Unit, w: Node, o: Dictionary, i: Dictionary) -> Dictionary:
	match o["kind"]:
		"move":
			var target: Vector3 = w.arena.cell_center(Vector2i(o["cell"][0], o["cell"][1]))
			var d := target - u.global_position
			d.y = 0.0
			if d.length() < 0.2:
				u.orders.pop_front()
				w.on_order_done(u)
				return i
			i["move"] = w.steer(u, target)
		"attack":
			var t: Unit = w.unit_by_id(int(o["target"]))
			if t == null or not t.alive():
				u.orders.pop_front()
				w.on_order_done(u)
				return i
			return _attack(u, t, _attack_range(u), i)
		"special":
			var target: Vector3 = w.arena.cell_center(Vector2i(o["cell"][0], o["cell"][1]))
			if u.cooldown("special") > 0.0:
				u.orders.pop_front()
				return i
			var reach := float(u.stats["special"].get("range", u.stats["special"].get("dash_cells", 3)))
			var d := target - u.global_position
			d.y = 0.0
			if d.length() > reach + 0.5:
				i["move"] = w.steer(u, target)
				return i
			if u.ready_to_act():
				i["special"] = true
				i["aim"] = target
				u.orders.pop_front()
				w.on_order_done(u)
		"hold":
			u.orders.pop_front()
			u.stance = "hold"
		_:
			u.orders.pop_front()
	return i


static func _anchor(u: Unit, w: Node, i: Dictionary) -> Dictionary:
	var range := _attack_range(u)
	var t: Unit = null
	if w.focus_target != null and w.focus_target.alive() \
			and CombatWorld._flat(w.focus_target.global_position - u.global_position).length() <= range + 0.2:
		t = w.focus_target
	if t == null:
		t = w.nearest_enemy(u, range + 0.2)
	if t == null:
		return i
	if u.armed_special and u.cooldown("special") <= 0.0 and u.ready_to_act():
		var sp: Dictionary = u.stats["special"]
		var reach := float(sp.get("range", sp.get("dash_cells", sp.get("radius", 3))))
		var t2: Unit = w.nearest_enemy(u, reach)
		if t2 != null:
			u.armed_special = false
			i["special"] = true
			i["aim"] = t2.global_position
			w.telemetry_add("anchor_specials", 1)
			return i
	var to := t.global_position - u.global_position
	to.y = 0.0
	if to.length() > 0.05:
		u.facing = to.normalized()
	i["aim"] = t.global_position
	i["light"] = u.ready_to_act()
	return i


static func _attack(u: Unit, t: Unit, range: float, i: Dictionary) -> Dictionary:
	var d := t.global_position - u.global_position
	d.y = 0.0
	i["aim"] = t.global_position
	if d.length() > range * 0.9:
		i["move"] = u.world.steer(u, t.global_position)
		return i
	if u.ready_to_act():
		u.facing = d.normalized() if d.length() > 0.05 else u.facing
		i["light"] = true
	return i


static func _attack_range(u: Unit) -> float:
	return float(u.stats["light"].get("range", 1.5))


## Grunts: chase the nearest party member (taunt wins), at most N grunts attacking one target.
## Elite: close on the controlled character, cleave in range, Grave Slam on its timer.
static func enemy(u: Unit, w: Node) -> Dictionary:
	var i := {"move": Vector3.ZERO, "aim": u.global_position + u.facing}
	if u.role == "elite":
		return _elite(u, w, i)
	var t: Unit = w.taunter_near(u)
	if t == null:
		t = w.nearest_party(u, float(u.stats.get("aggro_radius", 6)) + w.aggro_bonus(u))
	if t == null:
		return i
	var a: Dictionary = u.stats["attack"]
	var d := t.global_position - u.global_position
	d.y = 0.0
	i["aim"] = t.global_position
	if d.length() > float(a["range"]) * 0.9:
		i["move"] = w.steer(u, t.global_position)
		return i
	if u.ready_to_act() and u.cooldown("attack") <= 0.0 and w.take_attack_token(u, t):
		u.facing = d.normalized() if d.length() > 0.05 else u.facing
		i["enemy_action"] = "attack"
	return i


static func _elite(u: Unit, w: Node, i: Dictionary) -> Dictionary:
	var t: Unit = w.taunter_near(u)
	if t == null:
		t = w.controlled()
	if t == null or not t.alive():
		t = w.nearest_party(u, 99.0)
	if t == null:
		return i
	var d := t.global_position - u.global_position
	d.y = 0.0
	if d.length() > float(u.stats["cleave"]["range"]) * 0.9 and not w.reachable(u, t):
		# Cannot walk to the chosen target (ledge): go for the nearest party member it can reach.
		var best: Unit = null
		var best_d := 1e9
		for p: Unit in w.party:
			if p.alive() and w.reachable(u, p):
				var pd := CombatWorld._flat(p.global_position - u.global_position).length()
				if pd < best_d:
					best_d = pd
					best = p
		if best != null:
			t = best
			d = CombatWorld._flat(t.global_position - u.global_position)
	i["aim"] = t.global_position
	var slam: Dictionary = u.stats["grave_slam"]
	var cleave: Dictionary = u.stats["cleave"]
	if u.ready_to_act() and w.fight_time >= float(slam["first_use"]) and u.cooldown("grave_slam") <= 0.0 \
			and d.length() <= float(slam["radius"]):
		i["enemy_action"] = "grave_slam"
		return i
	if d.length() > float(cleave["range"]) * 0.9:
		i["move"] = w.steer(u, t.global_position)
		return i
	if u.ready_to_act() and u.cooldown("cleave") <= 0.0:
		u.facing = d.normalized() if d.length() > 0.05 else u.facing
		i["enemy_action"] = "cleave"
	return i
