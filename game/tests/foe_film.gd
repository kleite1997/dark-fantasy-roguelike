extends Node3D
## One of the dead close by, in the Vale's own light, playing what the rules make it do. Forward+ only.
##   xvfb-run -a godot --path game --rendering-method forward_plus --fixed-fps 60 res://tests/foe_film.tscn -- --who=lid --out=/abs/dir
##       --play=idle:60,wind0:110,struck:40,knock:60,...  [--every=2] [--from=35] [--far=3.6] [--hour=night] [--gap=3.0] [--front]
## idle, near (he stands close), wind0, wind1 (its blows), struck (a light blow stopped or taken), knock (a heavy one), brace, wear, reel (footing
## nearly gone), break, change, die. A gun shot of one picture for each `every` ticks; list.txt says what each shows.

func _ready() -> void:
	var sim := ArtsSim.new(5)
	sim.foes.clear()
	sim.pos = sim.terrain.grounded(Vector3(0, 0, 26))
	sim.prev = sim.pos
	sim.set_hour(Args.get_value("hour", "day"))
	var view := KnightsView.new("reeve")
	add_child(view)
	view.setup(sim)
	var cam := Camera3D.new()
	cam.fov = 38.0
	add_child(cam)
	cam.make_current()
	var lamp := OmniLight3D.new()   # to see it by
	lamp.light_energy = float(Args.get_value("light", "0.8"))
	lamp.omni_range = 9.0
	cam.add_child(lamp)
	lamp.position = Vector3(-1.5, 1.5, 0)
	var gap := float(Args.get_value("gap", "3.0"))
	var kind := Args.get_value("who", "lid")
	var f := sim.spawn(kind, sim.terrain.grounded(sim.pos + sim.facing * gap)) as ValeSim.Dead
	f.home = sim.pos
	f.state = "hunt"
	f.face = Vector2(-sim.facing.x, -sim.facing.z)
	var out := Args.get_value("out")
	var list := FileAccess.open(out + "/list.txt", FileAccess.WRITE)
	var every := int(Args.get_value("every", "2"))
	var turn := deg_to_rad(float(Args.get_value("from", "35")))
	var n := 0
	var t := 0
	for part: String in ("idle:30," + Args.get_value("play")).split(",", false):
		var what := part.get_slice(":", 0)
		for i: int in int(part.get_slice(":", 1)):
			f.wait = 9999
			f.braces = 9999 if what != "brace" else f.braces
			sim.hp = sim.max_hp
			sim.minds.lull = 999
			if i == 0:
				match what:
					"wind0", "wind1":
						f.gap = 0
						sim._begin(f, sim.rules["foes"][kind]["blows"][int(what.right(1))])
					"knock":
						sim._shake(f, 45.0)
					"brace":
						sim.minds.ways._set_down(sim, f, 50, 50)
					"wear":
						sim.minds.ways.stopped(sim, f, 200.0)
					"break":
						sim._shake(f, 999.0)
					"change":
						sim.minds.ways.changed(sim, [f] as Array[ValeSim.Dead])
					"die":
						f.hp = 1.0
						f.face = -f.face
						sim._strike(f, 50.0, sim.facing * 4.0, "light")
			if what == "struck" and i % 24 == 0:
				sim._strike(f, 6.0, sim.facing * 3.0, "light")
			if what == "reel":
				f.poise = f.max_poise * 0.12
			f.hp = maxf(f.hp, f.max_hp * 0.6)
			sim.step(Vector2.ZERO, [])
			view.tell(sim.events)
			sim.events.clear()
			var at := f.pos + Vector3.UP * (1.35 if kind == "mourner" else 1.0)
			var to := f.face if Args.has("front") else Vector2(-sim.facing.x, -sim.facing.z)
			cam.position = at + Vector3(to.x, 0.12, to.y).rotated(Vector3.UP, turn) * float(Args.get_value("far", "4.2"))
			cam.look_at(at)
			view.draw(1.0 / 60.0, 1.0, cam)
			view.rig.visible = Args.has("him")
			view._glints.visible_instance_count = 0 if not Args.has("him") else view._glints.visible_instance_count
			for m: ShaderMaterial in view._foe_mats + [view.hot]:   # nothing thins out: this is a picture of it
				m.set_shader_parameter("her_depth", 0.0)
				m.set_shader_parameter("thin", Vector3(0.1, 0.2, 0.0))
			await RenderingServer.frame_post_draw
			if t > 25 and t % every == 0:
				get_viewport().get_texture().get_image().save_png("%s/%04d.png" % [out, n])
				list.store_line("%d %s %d %s" % [n, what, i, f.state])
				n += 1
			t += 1
	get_tree().quit()
