extends SceneTree
## Moves the drawn extremes of a blow as little as it takes for arms, claws and pole to stay out of the body: what no solver can
## do on the tick, because the pose itself goes through him. It plays the whole move on the real rig, with everything that acts on
## it there, changes one number of one key at a time, and keeps the change when the whole got better. While the iron cuts, its path is
## held where it was drawn. A key is added in the middle of a stretch that is bad and has none.
##   godot --headless --path game --script "$PWD/.claude/skills/combat-bodies/scripts/mend_poses.gd" -- --who=man|wolf --out=/abs/mended.json [--only=a,b] [--part=0/4] [--tries=400] [--seed=1]
## Then write them into the sources with apply_poses.py. Look at each mended move before keeping it: numbers do not see a pose.

const HANDS: Dictionary = {"man": ["hr", "way", "slip", "gap", "hl", "er", "el", "gl"], "wolf": ["hr", "aim", "out", "hl", "er", "el"]}
const TRUNK: Array[String] = ["chestr", "hipr", "hip"]
const STEP: Dictionary = {"hr": 0.10, "hl": 0.10, "way": 0.25, "aim": 0.25, "slip": 0.12, "out": 0.12, "gap": 0.14, "er": 0.5, "el": 0.5, "gl": 1.0, "chestr": 7.0, "hipr": 6.0, "hip": 0.05}
## Ways round the body from one side to another, tried whole: a pole behind him comes to his front upright beside him, not through him.
const VIAS: Dictionary = {"man": {"hr": [Vector3(-0.47, 1.36, 0.20), Vector3(-0.22, 1.34, 0.52), Vector3(0.05, 1.32, 0.56), Vector3(0.28, 1.26, 0.48)], "way": "way"},
	"wolf": {"hr": [Vector3(-0.78, 0.92, 0.16), Vector3(-0.56, 0.95, 0.62), Vector3(-0.15, 0.95, 0.88), Vector3(0.25, 1.00, 0.80)], "way": "aim"}}
const TURNS: Array[Vector3] = [Vector3(0, 1.0, 0.12), Vector3(0.30, 0.80, 0.50), Vector3(-0.30, 0.80, 0.50), Vector3(0, 0.15, 1.0), Vector3(-0.92, 0.30, 0.25), Vector3(0.92, 0.30, 0.25), Vector3(-0.55, -0.20, 0.80)]
const LIMITS: Dictionary = {"slip": Vector2(0.0, 0.95), "out": Vector2(0.0, 0.95), "gap": Vector2(0.20, 0.90), "gl": Vector2(0.0, 1.0)}

var who: String
var rig: HeroRig
var dice: RandomNumberGenerator = RandomNumberGenerator.new()
var arts: GDScript
var guards: GDScript
var _rough: float = 0.0          # the hardest any of its hands and elbows changed pace as it was drawn


func _args(name: String, other: String = "") -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % name):
			return a.get_slice("=", 1)
	return other


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	await process_frame
	who = _args("who", "man")
	arts = load("res://src/vale/arts/art_poses.gd")
	guards = load("res://src/vale/defence/guard_poses.gd")
	rig = (load("res://src/vale/heroes/hero_reeve.gd") if who == "man" else load("res://src/vale/arts/arts_wolf.gd")).new()
	root.add_child(rig)
	arts.teach(rig)
	for d: Array in rig.get("drapes"):
		(d[0] as Node).queue_free()
	(rig.get("drapes") as Array).clear()
	dice.seed = int(_args("seed", "1"))
	var all := _sources()
	var only := _args("only").split(",", false)
	var part := _args("part", "0/1").split("/")
	var out := {}
	var n := -1
	for id: String in all:
		if not only.is_empty() and id not in only:
			continue
		n += 1
		if n % int(part[1]) == int(part[0]):
			out[id] = _mend(id, all[id])
	var file := FileAccess.open(_args("out", "/tmp/mended.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(out, " "))
	file.close()
	quit()


## move -> [where it is written, its keys].
func _sources() -> Dictionary:
	var out := {}
	var maps: Dictionary = (load("res://src/vale/heroes/hero_reeve.gd") as GDScript).get_script_constant_map() if who == "man" else (load("res://src/vale/heroes/wolf_reeve.gd") as GDScript).get_script_constant_map()
	var own: Dictionary = {"cut_down": "REAP", "cut_back": "REAP_BACK", "cut_fall": "FELL", "verdict": "WHIRL", "chain": "THROWN", "skewer": "LIFTED", "drive": "TWISTED"} if who == "man" else {"claw_a": "RAKE", "leap": "POUNCE", "wheel": "REEL", "reave_a": "REAVE_A", "reave_b": "REAVE_B", "reave_c": "REAVE_C", "hew": "HEW", "die": "SINKS"}
	for id: String in own:
		out[id] = [own[id], (maps[own[id]] as Array).duplicate(true)]
	var table: Dictionary = arts.get_script_constant_map()["MAN" if who == "man" else "WOLF"]
	for id: StringName in table:
		out[String(id)] = [String(id), (table[id] as Array).duplicate(true)]
	if who == "man":
		for id: StringName in guards.get_script_constant_map()["KEYS"]:
			out[String(id)] = [String(id), (guards.get_script_constant_map()["KEYS"][id] as Array).duplicate(true)]
	return out


func _teach(id: String, keys: Array) -> void:
	keys.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["t"] < b["t"])
	var bare: Array = []      # without our own marks: every name in a key must be a channel of his
	for key: Dictionary in keys:
		var one := {}
		for name: String in key:
			if name != "new" and not name.begins_with("~"):
				one[name] = key[name]
		bare.append(one)
	var made: Keyed = rig.call("_flow", bare) if who == "man" else Keyed.new(rig.rest, bare)
	var old: Keyed = rig.moves[id]
	if old is ArtPose:
		var from := {}
		for channel: String in old._tracks:
			if old._tracks[channel][0][0] <= 0.0:
				from[channel] = old._tracks[channel][0][1]
		var pose := ArtPose.new(made, from, (old as ArtPose).walks + (old as ArtPose).leans)
		pose.heaves = (old as ArtPose).heaves
		made = pose
	rig.moves[id] = made


func _before(id: String) -> Array:
	for table: Dictionary in [load("res://tests/anatomy_audit.gd").get_script_constant_map()["FOLLOWS"], arts.get_script_constant_map()["AFTER"], guards.get_script_constant_map()["AFTER"]]:
		if table.has(StringName(id)):
			return table[StringName(id)]
	return []


func _cuts(id: String, t: float) -> bool:
	if who == "man":
		return (rig as HeroReeve).sweeping(id, t)
	var table: Variant = WolfReeve.FORKED.get(id, WolfReeve.STROKES.get(id))
	if table is Array:
		return (table as Array).any(func(s: Array) -> bool: return t >= s[1] and t <= s[2])
	return table != null and t >= table.x and t <= table.y


func _tick(move: String, t: float) -> void:
	if rig is HeroReeve:
		(rig as HeroReeve).sheathed = false
	else:
		(rig as WolfReeve).wary = 60
	var pose := rig.moves.get(move) as ArtPose
	if pose != null:
		pose.stand(rig.global_transform, t, {"fl": rig.get("gait").feet[0].at, "fr": rig.get("gait").feet[1].at})
	rig.tick(move, t, 0.0, 0.0)


## Plays it from the guard, or from the move it follows, to the guard again: for every tick [what is inside, where the points, the
## butt, the hands and the head are].
func _play(id: String) -> Array:
	rig.global_transform = Transform3D.IDENTITY
	rig._clock = 78
	for i: int in 16:
		_tick("", 0.0)
	var from := _before(id)
	if not from.is_empty():
		for t: int in range(maxi(1, int(from[1]) - 9), int(from[1]) + 1):
			_tick(String(from[0]), float(t))
	var out: Array = []
	var last := int((rig.moves[id] as Keyed).last)
	var before: Array = []
	for t: int in range(1, last + 20):
		_tick(id if t <= last else "", float(t) if t <= last else 0.0)
		var limbs := Anatomy.limbs(rig)
		var pole := Anatomy.pole(rig)
		var bad := 0.0
		for c: Array in Anatomy.among(limbs, Anatomy.trunk(rig), pole, 0.012):
			var legs: bool = c[0].get_slice("_", 0) in ["thigh", "shin", "hock"] and c[1].get_slice("_", 0) in ["thigh", "shin", "hock"]
			var deep := float(c[2]) - 0.012
			bad += (deep + 6.0 * deep * deep) * (0.0 if legs else 1.0)      # deep for a tick is seen sooner than a graze for four
		for one: Array in Anatomy.strained(rig):
			if not String(one[0]).begins_with("knee"):
				bad += absf(float(one[1]) - float(one[2])) * (0.0005 if String(one[0]).begins_with("wrist") else 0.0025)
		var trunk := Anatomy.trunk(rig)
		if not before.is_empty():      # what is seen between two ticks counts too
			var half := {}
			for limb: String in limbs:
				half[limb] = [(limbs[limb][0] as Vector3).lerp(before[0][limb][0], 0.5), (limbs[limb][1] as Vector3).lerp(before[0][limb][1], 0.5)]
			var iron: Array = [] if pole.is_empty() or before[2].is_empty() else [(pole[0] as Vector3).lerp(before[2][0], 0.5), (pole[1] as Vector3).lerp(before[2][1], 0.5)]
			for c: Array in Anatomy.among(half, before[1], iron, 0.03):
				if not (c[0].get_slice("_", 0) in ["thigh", "shin", "hock"] and c[1].get_slice("_", 0) in ["thigh", "shin", "hock"]):
					bad += (float(c[2]) - 0.03) * 0.5
		before = [limbs, trunk, pole]
		var low := 0.0
		for p: Vector3 in ([pole[0], pole[1]] if not pole.is_empty() else []):
			low += maxf(0.0, 0.015 - p.y)
		out.append([bad, pole, limbs["fore_l"], limbs["fore_r"], rig.head.origin, low, t <= last and _cuts(id, float(t))])
	return out


## How bad it is: what is inside, and then how far it went from what was drawn and how much rougher it got.
func _cost(now: Array, was: Array) -> float:
	var sum := 0.0
	for i: int in now.size():
		var a: Array = now[i]
		var b: Array = was[i]
		var cuts: bool = b[6]
		sum += float(a[0]) * (1.4 if cuts else 1.0) + maxf(0.0, float(a[5]) - float(b[5])) * 3.0
		if not (a[1] as Array).is_empty() and not (b[1] as Array).is_empty():
			var off := (a[1][0] as Vector3).distance_to(b[1][0])
			sum += maxf(0.0, off - 0.045) * 3.0 if cuts else off * 0.02
		sum += (a[4] as Vector3).distance_to(b[4]) * 0.6
		for k: int in [2, 3]:
			sum += (a[k][1] as Vector3).distance_to(b[k][1]) * (0.5 if cuts else 0.02)
		if i > 1:
			for k: int in [2, 3]:
				for e: int in 2:
					var rough: float = ((a[k][e] as Vector3) - (now[i - 1][k][e] as Vector3) * 2.0 + now[i - 2][k][e]).length()
					sum += maxf(0.0, rough - _rough * 1.05) * 1.5
	return sum


static func _inside(run: Array) -> float:
	var sum := 0.0
	for one: Array in run:
		sum += one[0]
	return sum


func _mend(id: String, source: Array) -> Dictionary:
	var keys: Array = source[1]
	_teach(id, keys)
	Clearance.asked = "off"        # how hard elbows and hands change pace as he was drawn: the measure for every correction
	var drawn := _play(id)
	Clearance.asked = "all"
	var was := _play(id)
	_rough = 0.0
	for i: int in range(2, drawn.size()):
		for k: int in [2, 3]:
			for e: int in 2:
				_rough = maxf(_rough, ((drawn[i][k][e] as Vector3) - (drawn[i - 1][k][e] as Vector3) * 2.0 + drawn[i - 2][k][e]).length())
	var first := _inside(was)
	var last: float = (rig.moves[id] as Keyed).last
	if first < 0.05:
		print("%-20s clear (%.2f)" % [id, first])
		return {}
	# a stretch that is bad and has no key near it gets one
	var added: Array = []
	for go: int in 4:
		var worst := 0.02
		var at := 0.0
		for i: int in mini(was.size(), int(last) - 1):
			var t := i + 1.0
			if float(was[i][0]) > worst and t > 1.5 and keys.all(func(k: Dictionary) -> bool: return absf(float(k["t"]) - t) > 3.0):
				worst = was[i][0]
				at = t
		if at == 0.0:
			break
		var pose := (rig.moves[id] as Keyed).at(at)
		var key := {"t": at, "new": true}
		for channel: String in (["hr", "way", "slip", "gap"] if who == "man" else ["hr", "aim", "out"]):
			key[channel] = _round(channel, pose[channel])
		keys.append(key)
		added.append(at)
	_teach(id, keys)
	var run := _play(id)
	var best := _cost(run, was)
	for go: int in 2:      # whole ways round first
		var spot := 0.0
		var deep := 0.0
		for i: int in mini(run.size(), int(last) - 2):
			var sum := 0.0
			for j: int in range(maxi(0, i - 2), mini(run.size(), i + 3)):
				sum += float(run[j][0])
			if sum > deep and i > 2 and not was[i][6]:
				deep = sum
				spot = i + 1.0
		if deep < 0.10:
			break
		var kept := keys
		var found: Array = []
		for shift: float in [-1.0, 4.0]:
			var t := clampf(spot + shift, 2.0, last - 3.0)
			if _cuts(id, t):
				continue
			var near_one: Array = kept.filter(func(k: Dictionary) -> bool: return absf(float(k["t"]) - t) < 2.5 and not k.has("hard") and not k.has("all"))
			_teach(id, kept)
			var pose := (rig.moves[id] as Keyed).at(t)
			for hand: Vector3 in VIAS[who]["hr"]:
				for turn: Vector3 in TURNS:
					for lets: float in ([1.0, 0.0] if who == "man" and float(pose["gl"]) > 0.5 else [1.0]):
						var key: Dictionary = (near_one[0] as Dictionary).duplicate() if not near_one.is_empty() else {"t": t, "new": true}
						key.merge({"hr": hand, VIAS[who]["way"]: turn, "~hr": true, "~" + String(VIAS[who]["way"]): true}, true)
						if lets == 0.0:
							key.merge({"gl": 0.0, "~gl": true}, true)
						var with: Array = kept.filter(func(k: Dictionary) -> bool: return near_one.is_empty() or k != near_one[0])
						with.append(key)
						_teach(id, with)
						var tried := _play(id)
						var cost := _cost(tried, was)
						if cost < best - 0.03:
							best = cost
							run = tried
							found = with
		if found.is_empty():
			break
		keys = found
	_teach(id, keys)
	var tries := int(_args("tries", "400"))
	var now := best
	var kept_keys: Array = keys.duplicate(true)
	var kept_run := run
	for go: int in tries:
		# somewhere near what is bad
		var picks := PackedFloat32Array()
		var sum := 0.0
		for i: int in run.size():
			sum += float(run[i][0]) + maxf(0.0, _cost([run[i]], [was[i]]) - float(run[i][0])) * 0.2
			picks.append(sum)
		if sum < 0.03:
			break
		var at := float(picks.bsearch(dice.randf() * sum) + 1)
		var near: Array = keys.filter(func(k: Dictionary) -> bool: return not (k.has("all") and k["t"] == last))
		near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return absf(float(a["t"]) - at) < absf(float(b["t"]) - at))
		var which := mini(near.size() - 1, int(absf(dice.randfn(0.0, 1.1))))
		var size := lerpf(1.0, 0.25, float(go) / tries) * (1.0 if dice.randf() < 0.7 else 2.2)
		var before: Array = []      # [key, channel, what it was, whether it was marked]
		var by := _change(id, near[which], size)
		var both: bool = dice.randf() < 0.3 and near.size() > 1
		for key: Dictionary in ([near[which], near[which + 1 if which + 1 < near.size() else which - 1]] if both else [near[which]]):
			for channel: String in by:
				var value: Variant = key.get(channel, (rig.moves[id] as Keyed).at(float(key["t"])).get(channel))
				if value == null or channel == "hip" and key.has("hard") or channel == "gl" and _cuts(id, float(key["t"])):
					continue
				before.append([key, channel, key.get(channel), key.has("~" + channel)])
				if channel == "gl":
					value = 1.0 - roundf(value)
				elif value is Vector3:
					value = value + by[channel]
					if channel in ["way", "aim"]:
						value = (value as Vector3).normalized()
				else:
					value = clampf(float(value) + float(by[channel]), LIMITS[channel].x, LIMITS[channel].y)
				key[channel] = _round(channel, value)
				key["~" + channel] = true
		if before.is_empty():
			continue
		_teach(id, keys)
		var tried := _play(id)
		var cost := _cost(tried, was)
		if cost < now + 0.05 * (1.0 - float(go) / tries) * dice.randf() * dice.randf():
			now = cost
			run = tried
			if now < best - 0.001:
				best = now
				kept_keys = keys.duplicate(true)
				kept_run = run
		else:
			before.reverse()
			for one: Array in before:
				if one[2] == null:
					(one[0] as Dictionary).erase(one[1])
				else:
					one[0][one[1]] = one[2]
				if not one[3]:
					(one[0] as Dictionary).erase("~" + String(one[1]))
	keys = kept_keys
	run = kept_run
	_teach(id, keys)
	var off := 0.0
	var cut_off := 0.0
	for i: int in run.size():
		if not (run[i][1] as Array).is_empty() and not (was[i][1] as Array).is_empty():
			var d := (run[i][1][0] as Vector3).distance_to(was[i][1][0])
			off = maxf(off, d)
			cut_off = maxf(cut_off, d if was[i][6] else 0.0)
	print("%-20s inside %5.2f > %5.2f  cost %.2f  points moved %.2f m, %.2f while cutting, keys added %s" % [id, first, _inside(run), best, off, cut_off, added])
	var out: Array = []
	for key: Dictionary in keys:
		var one := {"t": key["t"], "new": key.has("new"), "set": {}}
		for channel: String in key:
			if channel in ["t", "new", "hard", "all"] or channel.begins_with("~") or not (key.has("new") or key.has("~" + channel)):
				continue
			one["set"][channel] = [key[channel].x, key[channel].y, key[channel].z] if key[channel] is Vector3 else key[channel]
		if not (one["set"] as Dictionary).is_empty():
			out.append(one)
	return {"in": source[0], "keys": out}


## What to try on a key: channel -> how much. A few of its numbers; or the hand further out from the trunk; or the hand along the
## pole, which leaves points and other hand where they are.
func _change(id: String, key: Dictionary, size: float) -> Dictionary:
	var out := {}
	var pose := (rig.moves[id] as Keyed).at(float(key["t"]))
	var points := "way" if who == "man" else "aim"
	var runs := "slip" if who == "man" else "out"
	var kind := dice.randf()
	if kind < 0.16:
		var off: Vector3 = ((pose["hr"] as Vector3) - (pose["hip"] as Vector3)) * Vector3(1, 0, 1)
		out["hr"] = off.normalized() * dice.randf_range(0.03, 0.16) * size
		if who == "man" and float(pose["gl"]) < 0.5 or who == "wolf" and dice.randf() < 0.5:
			var other: Vector3 = ((pose["hl"] as Vector3) - (pose["hip"] as Vector3)) * Vector3(1, 0, 1)
			out["hl"] = other.normalized() * dice.randf_range(0.03, 0.16) * size
	elif kind < 0.36:
		var d := dice.randfn(0.0, 0.10) * size
		out["hr"] = (key.get(points, pose[points]) as Vector3).normalized() * d
		out[runs] = -d
		if who == "man":
			out["gap"] = d
	else:
		for n: int in 1 + int(dice.randf() < 0.5) + int(dice.randf() < 0.25):
			var names: Array = HANDS[who]
			var channel: String = names[mini(names.size() - 1, int(absf(dice.randfn(0.0, 3.2))))]
			if dice.randf() < 0.12:
				channel = TRUNK[dice.randi() % 3]
			if channel == "gl":
				out[channel] = 0.0
			elif pose.get(channel) is Vector3:
				out[channel] = Vector3(dice.randfn(), dice.randfn(), dice.randfn()) * float(STEP[channel]) * size * 0.7
			else:
				out[channel] = dice.randfn() * float(STEP[channel]) * size
	return out


static func _round(channel: String, value: Variant) -> Variant:
	var by := 1.0 if channel in ["chestr", "hipr"] else 0.01
	return (value as Vector3).snapped(Vector3.ONE * by) if value is Vector3 else snappedf(value, by)
