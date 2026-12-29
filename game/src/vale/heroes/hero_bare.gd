class_name HeroBare
extends KnightRig
## The Pierced as he was, with the armour gone from the arm that pulls the sword. `more`: also a great shoulder on the other
## side and a red skirt in rags. All his moves are his own; the feet and the cloth are the new ones.

const HIDE: Color = Color(0.255, 0.180, 0.150)

var more: bool
var _ball: Tether = Tether.new([0.034, 0.034, 0.034, 0.034, 0.034, 0.034, 0.034, 0.034, 0.034], 0.15)
var _links_at: Array[MeshInstance3D] = []


func _init(p_more: bool = false) -> void:
	more = p_more
	own = "g"
	stoop = 13.0
	gaze = 5.0


func _cloak() -> void:
	var loose := Drape.new(3, 9, 0.46, 0.045, 0.05, HeroGleaner.LINEN, 0.25, false, 0.0)  # the end of the bandage
	_drape(loose, func() -> Array:
		var f: Transform3D = _parts["upper_r"].global_transform
		return [-0.02, 0.0, 0.02].map(func(z: float) -> Array: return [f * Vector3(-0.045, -0.40, z), Vector3.DOWN]), func() -> Array: return [])
	if more:
		var lengths: Array = []
		for i: int in 15:
			lengths.append(0.66 + 0.16 * absf(sin(i * 1.3)) + 0.12 * absf(7.0 - i) / 7.0)
		var skirt := Drape.new(15, 8, lengths, 0.98, 2.1, HeroGleaner.RED, 0.42)
		_drape(skirt, func() -> Array: return Drape.belt(hips, 15, 0.60, TAU - 0.25, 0.02, 0.185, 0.165, 0.50), func() -> Array: return _leg_cores(0.135))
	for i: int in 10:
		var m := LowPoly.new()
		m.lift = 0.8
		m.paint = WORN
		if i < 9:
			m.box(Vector3.ZERO, Vector3(0.026, 0.044, 0.010) if i % 2 else Vector3(0.010, 0.044, 0.026))
		else:
			m.stone(Vector3.ZERO, Vector3(0.060, 0.060, 0.060), 0.03, 5)
			m.paint = BLACK
			m.cone(Vector3(0, -0.012, 0), 0.063, 0.063, 0.020, 8)
		_links_at.append(_node(m.mesh()))


func dress(floor_y: float) -> void:
	super(floor_y)
	_ball.tick(hips * Vector3(0.045, 0.02, 0.185), _leg_cores(0.19), floor_y, [], 0.0, 0.06)
	for i: int in 10:
		var up := (_ball.at[maxi(i - 1, 0)] - _ball.at[maxi(i, 1)]).normalized()
		_links_at[i].global_transform = _hang(_ball.at[i], _ball.at[i] - up, hips.basis.z)


func extras() -> Array:
	return _links_at


func _shape(id: String, m: LowPoly) -> void:
	match id:
		"upper_r":
			HeroMartyr.bare_upper(m, 0.50)
		"fore_r":
			HeroMartyr.bare_fore(m, 0.49, HIDE)
		"fist_r":
			m.lift = 0.9
			m.paint = HIDE * 0.8
			m.stone(Vector3(0, -0.045, -0.004), Vector3(0.054, 0.068, 0.035), 0.10, 2)
		"upper_l" when more:
			var kin := HeroGleaner.new()
			kin._measure()
			kin.tone.merge({"iron": STEEL, "dark": BLACK, "worn": WORN}, true)
			kin._shape(id, m)
			kin.free()
			m.paint = BLACK
			for i: int in 4:
				var a := 0.55 + 0.68 * i
				_bone(m, Vector3(0.030 + sin(a) * 0.165, 0.030, cos(a) * 0.165), Vector3(0.030 + sin(a) * 0.265, 0.110, cos(a) * 0.255), 0.026, 0.0, 4)
		"hips":
			super(id, m)
			for i: int in 3:
				var a := -0.55 - 0.62 * i
				var size := Vector3(0.100, 0.115 - 0.012 * i, 0.066)
				var at := Vector3(sin(a) * 0.205, -0.045 - 0.012 * i, cos(a) * 0.180)
				m.paint = HIDE * (1.0 - 0.10 * i)
				m.box(at, size, Vector3(0, a, 0.05 * i), 0.012)
				m.paint = HIDE * 1.25
				m.box(at + Vector3(sin(a) * 0.008, 0.032, cos(a) * 0.008), Vector3(size.x * 1.06, 0.055, size.z * 1.06), Vector3(0, a, 0.05 * i), 0.008)
		_:
			super(id, m)


func _grow_fingers(side: String, skin: Color, tip: Color, blunt: float = 0.0) -> void:
	super(side, skin if side == "_l" else HIDE, tip if side == "_l" else HIDE * 0.85, blunt if side == "_l" else 0.5)


## With the sword out he drags it behind him; in him, both arms swing.
func _arms_on(p: Dictionary, k: float, run: float, a: float) -> void:
	super(p, k, run, a)
	var hip: float = (p["hip"] as Vector3).y
	var swing := cos(a - 0.4)
	if sheathed:
		p["hr"] = (p["hr"] as Vector3).lerp(Vector3(-0.42, hip - lerpf(0.18, 0.02, run) + 0.10 * run * swing, 0.05 + lerpf(0.18, 0.36, run) * swing), k)
		return
	p["hr"] = (p["hr"] as Vector3).lerp(Vector3(-0.55, hip - 0.10 + 0.03 * swing, -0.14 + 0.10 * swing), k)
	p["way"] = (p["way"] as Vector3).lerp(Vector3(-0.38, -0.34 - 0.9 * _spring.x + 0.05 * swing, -0.86), k)
	p["flat"] = (p["flat"] as Vector3).lerp(Vector3(0.9, 0.4, -0.3), k)
