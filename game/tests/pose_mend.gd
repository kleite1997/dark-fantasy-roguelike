extends "res://tests/anatomy_audit.gd"
## Looks for better keys where a drawn move takes an arm or the pole through the body: it moves or adds ONE key at the worst tick, tries
## the whole move with the real body and solver, and keeps what crosses less without moving the points off their path while they cut.
## It only proposes. tools/vale/mend_keys.py writes what it found into the drawn keys; somebody looks at the film before it stays.
##   godot --headless --path game res://tests/pose_mend.tscn -- --who=man --only=cut_down,skewer --json=/abs/out.json [--rounds=3] [--tries=70]

const AROUND: float = 9.0
const LIMIT: float = 0.018
const SPREAD: Dictionary = {"hr": 0.05, "hl": 0.05, "way": 0.16, "aim": 0.16, "el": 0.28, "er": 0.28, "gap": 0.07, "slip": 0.07, "out": 0.05}


class Judge extends "res://tests/anatomy_audit.gd".Seen:
	var from: float = -99.0
	var to: float = 999.0
	var base: Judge = null
	var cost: float = 0.0
	var each: Dictionary = {}       # tick -> what crosses there
	var tips: Dictionary = {}
	var goes: Dictionary = {}
	var bends: Dictionary = {}
	var _at: Dictionary = {}
	var _was: Array = []

	func look(rig: HeroRig, t: int, c: bool, _lines: Array) -> void:
		if t < from or t > to:
			return
		if (Anatomy.pole(rig) as Array).is_empty():
			return
		ticks += 1
		var sum := 0.0
		var now: Array = [Anatomy.limbs(rig), Anatomy.trunk(rig), Anatomy.pole(rig)]
		var found := {}
		for one: Array in Anatomy.among(now[0], now[1], now[2]):
			found["%s%s" % [one[0], one[1]]] = one[2]
		if _was.size() == 3:      # and half way to here
			var limbs := {}
			for limb: String in now[0]:
				limbs[limb] = [(now[0][limb][0] as Vector3).lerp(_was[0][limb][0], 0.5), (now[0][limb][1] as Vector3).lerp(_was[0][limb][1], 0.5)]
			var parts: Array = []
			for i: int in (now[1] as Array).size():
				parts.append([now[1][i][0], (now[1][i][1] as Transform3D).orthonormalized().interpolate_with((_was[1][i][1] as Transform3D).orthonormalized(), 0.5), now[1][i][2]])
			for one: Array in Anatomy.among(limbs, parts, [(now[2][0] as Vector3).lerp(_was[2][0], 0.5), (now[2][1] as Vector3).lerp(_was[2][1], 0.5)]):
				var name := "%s%s" % [one[0], one[1]]
				found[name] = maxf(one[2], found.get(name, 0.0))
		_was = now
		for name: String in found:
			worst = maxf(worst, found[name])
			sum += pow(maxf(0.0, float(found[name]) - LIMIT), 2.0) * 1.0e4
		each[t] = sum
		cost += sum
		var back := rig.global_transform.affine_inverse()
		var pole := Anatomy.pole(rig)
		var ends: Array = [back * (pole[0] as Vector3), back * (pole[1] as Vector3)]
		tips[t] = ends
		var far := 0.0
		for id: String in ["fore_l", "fore_r", "fist_l", "fist_r"]:
			var at: Vector3 = back * (rig._parts[id] as Node3D).global_position
			if _at.has(id):
				far = maxf(far, at.distance_to(_at[id]))
			_at[id] = at
		goes[t] = far
		var bent := 0.0
		for one: Array in Anatomy.strained(rig):
			bent += absf(float(one[1]) - float(one[2]))
		bends[t] = bent
		if base == null:
			return
		cost += pow(maxf(0.0, far - maxf(0.10, float(base.goes.get(t, 0.0)) * 1.05)), 2.0) * 4.0e3
		cost += maxf(0.0, bent - float(base.bends.get(t, 0.0))) * 0.03
		var was: Array = base.tips.get(t, ends)
		var off := (was[0] as Vector3).distance_to(ends[0])
		cost += pow(maxf(0.0, off - (0.015 if c else 0.25)), 2.0) * (4.0e4 if c else 40.0)
		if rig is HeroReeve and float(rig._last.get("gl", 0.0)) > 0.99:
			var palm: Vector3 = (rig as HeroReeve).sword.affine_inverse() * ((rig._parts["fist_l"] as Node3D).global_transform * HeroPierced.PALM)
			cost += maxf(0.0, Vector2(palm.x, palm.z).length() - 0.008) * 200.0


var _tracks: Dictionary = {}       # the move's, as they are being tried
var _last_t: float
var rng := RandomNumberGenerator.new()


## The body a test plays has the tracks that are being tried.
func _body(who: String) -> HeroRig:
	var rig := super(who)
	if not _tracks.is_empty():
		(rig.moves[_tracks["move"]] as Keyed)._tracks = _tracks["all"]
	return rig


func _try(who: String, move: String, tracks: Dictionary, from: float, to: float, base: Judge) -> Judge:
	_tracks = {"move": move, "all": tracks}
	var judge := Judge.new()
	judge.from = from
	judge.to = to
	judge.base = base
	_alone(who, move, judge, [])
	return judge


func _ready() -> void:
	cam = Camera3D.new()
	add_child(cam)
	await get_tree().process_frame
	var out := {}
	var who := Args.get_value("who", "man")
	for move: String in Args.get_value("only").split(",", false):
		rng.seed = 7
		out[move] = _mend(who, move)
		FileAccess.open(Args.get_value("json"), FileAccess.WRITE).store_string(JSON.stringify(out, " "))
	get_tree().quit()


func _mend(who: String, move: String) -> Array:
	_tracks = {}
	var rig := super._body(who)
	var tracks: Dictionary = (rig.moves[move] as Keyed)._tracks.duplicate(true)
	_last_t = (rig.moves[move] as Keyed).last
	rig.free()
	var found: Array = []
	var first := _try(who, move, tracks, 1, 999, null)
	print("%s %s: %.0f mm, cost %.1f" % [who, move, first.worst * 1000.0, first.cost])
	var tired: Array = []
	for go: int in int(Args.get_value("rounds", "3")):
		var now := _try(who, move, tracks, 1, 999, null)
		var bad := -1
		for t: int in now.each:
			if t <= _last_t - 1.0 and now.each[t] > maxf(3.0, now.each.get(bad, 0.0)) and not tired.any(func(x: int) -> bool: return absi(x - t) < 3):
				bad = t
		if bad < 0:
			break
		var from := bad - AROUND
		var to := bad + AROUND
		var base := _try(who, move, tracks, from, to, first)
		var best := base.cost
		var at := _place(tracks, float(bad))
		var p := _sampled(tracks, at)
		var keys: Array = ["hr", "way", "el", "er", "gap", "slip"] if who == "man" else ["hr", "aim", "el", "er", "out"]
		if float(p.get("gl", p.get("both", 0.0))) < 0.5:
			keys.append("hl")
			keys.erase("gap")
		var mean := {}
		for key: String in keys:
			mean[key] = p[key]
		var wide := 1.0
		var kept: Dictionary = {}
		for i: int in int(Args.get_value("tries", "70")):
			var one := {}
			var far := 0.0
			var few := rng.randf() < 0.5
			for key: String in keys:
				var s: float = SPREAD[key] * wide * (0.0 if few and rng.randf() < 0.6 else 1.0)
				if mean[key] is Vector3:
					one[key] = mean[key] + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * s
					if key in ["way", "aim"]:
						one[key] = (one[key] as Vector3).normalized() * (p[key] as Vector3).length()
					far += ((one[key] as Vector3) - p[key]).length_squared() / pow(SPREAD[key], 2.0)
				else:
					one[key] = mean[key] + rng.randfn() * s
					if key == "gap":
						one[key] = clampf(one[key], 0.22, 0.95)
					elif key in ["slip", "out"]:
						one[key] = clampf(one[key], 0.0, 1.0)
					far += pow((one[key] - p[key]) / SPREAD[key], 2.0)
			var tried := _with(tracks, at, one)
			var cost := _try(who, move, tried, from, to, first).cost + far * 0.12
			if cost < best:
				best = cost
				mean = one
				kept = one
				wide = minf(1.3, wide * 1.25)
			else:
				wide = maxf(0.25, wide * 0.97)
		print("  t%d: %.1f -> %.1f" % [bad, base.cost, best])
		if best > base.cost * 0.8:
			tired.append(bad)
			continue
		for key: String in kept.keys():      # what did nothing stays as it was drawn
			var less := kept.duplicate()
			less.erase(key)
			if not less.is_empty() and _try(who, move, _with(tracks, at, less), from, to, first).cost < best * 1.03 + 0.1:
				kept = less
		tracks = _with(tracks, at, kept)
		var row := {"t": at}
		for key: String in kept:
			row[key] = [snappedf(kept[key].x, 0.01), snappedf(kept[key].y, 0.01), snappedf(kept[key].z, 0.01)] if kept[key] is Vector3 else snappedf(kept[key], 0.01)
		found.append(row)
	var end := _try(who, move, tracks, 1, 999, first)
	print("%s %s: now %.0f mm, cost %.1f" % [who, move, end.worst * 1000.0, end.cost])
	return found


## The tick of the key nearest to `t`, or `t` itself if none is near.
func _place(tracks: Dictionary, t: float) -> float:
	var near := t
	var gap := 1.6
	for one: Array in tracks["hr"]:
		if one[0] > 0.0 and absf(one[0] - t) < gap:
			gap = absf(one[0] - t)
			near = one[0]
	return near


func _sampled(tracks: Dictionary, t: float) -> Dictionary:
	var out := {}
	var keyed := Keyed.new({}, [])
	for key: String in tracks:
		out[key] = keyed._sample(tracks[key], t + _lag(key))
	return out


func _lag(key: String) -> float:
	return HeroPierced.LAG.get(key, 0.0)


func _with(tracks: Dictionary, t: float, keys: Dictionary) -> Dictionary:
	var out := tracks.duplicate()
	for key: String in keys:
		var track: Array = (tracks[key] as Array).duplicate()
		var when := t + _lag(key)
		var i := 0
		while i < track.size() and track[i][0] < when - 0.3:
			i += 1
		if i < track.size() and absf(track[i][0] - when) <= 0.3:
			track[i] = [track[i][0], keys[key], track[i][2]]
		else:
			track.insert(i, [when, keys[key], false])
		out[key] = track
	return out
