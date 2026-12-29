class_name Matter
extends RefCounted
## What things are made of, and where iron meets them. The rules only know that a thing is in the way; what flies out of it, how it
## rings and what mark stays on it depend on this.

const OF: Dictionary = {"tree": "wood", "post": "wood", "lantern": "metal"}      # what is not named is stone
## What is drawn there, and not the room it takes up: half its width and its height, for a thing of size 1.
const DRAWN: Dictionary = {"tree": Vector2(0.26, 1.5), "grave": Vector2(0.30, 0.9), "pillar": Vector2(0.45, 1.6), "rock": Vector2(0.9, 0.8), "lantern": Vector2(0.08, 2.3)}
const LOOKS: int = 4      # places of the pole that are looked at between two ticks


## The first thing a pole meets on its way from one tick to the next. `was` and `now`: [the hand, the points]. Nothing: {}. Else where, the
## way out of it, what it is made of, and which one it is.
static func met(land: ValeTerrain, was: Array, now: Array) -> Dictionary:
	for i: int in range(1, LOOKS + 1):
		var k := float(i) / LOOKS
		var one := on_the_way(land, (was[0] as Vector3).lerp(now[0], k), (was[1] as Vector3).lerp(now[1], k))
		if not one.is_empty():
			return one
	return {}


## The first thing between a hand and the points of what it holds.
static func on_the_way(land: ValeTerrain, hand: Vector3, tip: Vector3) -> Dictionary:
	var best := {}
	var least := INF
	for at: Vector3 in [hand, tip]:
		for b: Dictionary in land._near(at, 0):
			var h: Vector2 = b["half"]
			var box := AABB(Vector3(b["pos"].x - h.x, b["base"], b["pos"].z - h.y), Vector3(h.x * 2.0, b["top"] - b["base"], h.y * 2.0))
			if box.has_point(hand):
				continue
			var hit: Variant = box.intersects_segment(hand, tip)
			if hit != null and (hit as Vector3).distance_to(hand) < least:
				least = (hit as Vector3).distance_to(hand)
				var off := (hit as Vector3) - box.get_center()
				var gap := box.size * 0.5 - off.abs()
				var out := Vector3(0, signf(off.y), 0) if gap.y < minf(gap.x, gap.z) else Vector3(signf(off.x), 0, 0) if gap.x < gap.z else Vector3(0, 0, signf(off.z))
				best = {"pos": hit, "dir": out, "of": "stone", "which": b["pos"]}
	for o: Dictionary in land.rounds:      # those of the picture: trees and lanterns let blows through in the rules
		var foot: Vector3 = o["pos"]
		if absf(foot.x - tip.x) > 3.0 or absf(foot.z - tip.z) > 3.0 or not DRAWN.has(o["kind"]):
			continue
		var big: Vector2 = DRAWN[o["kind"]] * float(o["size"])
		var two := Geometry3D.get_closest_points_between_segments(foot, foot + Vector3.UP * big.y, hand, tip)
		var beside := (two[1] - two[0])
		if beside.length() > big.x or two[1].distance_to(hand) >= least:
			continue
		var out := (hand - foot).slide(Vector3.UP).normalized()
		least = two[1].distance_to(hand)
		best = {"pos": two[0] + out * big.x, "dir": out, "of": OF.get(o["kind"], "stone"), "which": foot}
	return best


## What someone wears where a blow lands.
static func worn(kind: String) -> String:
	return "iron" if kind in ["bearer", "warden"] else "bone"
