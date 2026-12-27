class_name KnightsView
extends PiercedView
## One of the two new knights in the Vale, man by day and wolf by night. Standing, walking, running and the change; their
## blows are not made yet, so in a fight they only stand there.

var who: String


func _init(p_who: String) -> void:
	who = p_who


func _make_rig() -> HeroRig:
	man = HeroVigil.new() if who == "vigil" else HeroGleaner.new()
	return man


func _make_hound() -> HeroRig:
	return WolfVigil.new() if who == "vigil" else WolfGleaner.new()


func setup(p_sim: HordeSim) -> void:
	super(p_sim)
	blade = [Color(0.97, 0.92, 1.0), Color(0.42, 0.16, 0.72), Color(0.12, 0.05, 0.20)] if who == "vigil" else [Color(1.0, 0.95, 0.84), Color(0.80, 0.34, 0.10), Color(0.22, 0.07, 0.05)]
	blood = blade
	var over := func(p: Vector3) -> float: return sim.terrain.height(p.x, p.z)
	(man as KnightRig).gait.ground = over
	(hound as WolfRig).gait.ground = over


func _dress() -> void:
	super()
	var v := sim.vel
	rig.set("going", Vector3(v.x, 0, v.z))
	if not me().beast:
		man.sheathed = not Args.has("ready") and not sim.hunted()
