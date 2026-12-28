class_name ValeHours
extends RefCounted
## What each hour looks like. The world's clock (ValeSim.clock) picks two looks and mixes them.
## Day is a grey, sick light; the low sun of dusk is the look the region was first built in; night belongs to the moon.

const GREY: Dictionary = {"rim": 0.60, "turn": 118.0, "drop": -47.0, "light": Color(0.88, 0.90, 0.82), "power": 1.25, "beams": 0.12,
	"ambient": Color(0.60, 0.64, 0.62), "fill": 0.80, "fog": Color(0.285, 0.30, 0.275), "thick": 0.0125, "mist": 0.012, "mist_tone": Color(0.72, 0.76, 0.70),
	"high": Color(0.20, 0.215, 0.215), "mid": Color(0.31, 0.325, 0.305), "low": Color(0.37, 0.365, 0.31), "sun": Color(0.62, 0.62, 0.52),
	"open": 1.0, "colour": 0.80, "bite": 1.0, "wide": 0.0, "stars": 0.0, "far": Color(0.17, 0.18, 0.17), "eyes": 1.3}
const EMBER: Dictionary = {"rim": 0.50, "turn": 158.0, "drop": -23.0, "light": Color(1.0, 0.86, 0.68), "power": 2.5, "beams": 0.2,
	"ambient": Color(0.42, 0.50, 0.72), "fill": 0.78, "fog": Color(0.13, 0.165, 0.235), "thick": 0.0105, "mist": 0.011, "mist_tone": Color(0.58, 0.68, 0.86),
	"high": Color(0.055, 0.065, 0.10), "mid": Color(0.17, 0.175, 0.215), "low": Color(0.30, 0.225, 0.20), "sun": Color(1.0, 0.86, 0.66),
	"open": 1.08, "colour": 1.08, "bite": 1.0, "wide": 0.0, "stars": 0.0, "far": Color(0.075, 0.08, 0.105), "eyes": 1.5}
const SUNK: Dictionary = {"rim": 0.55, "turn": 166.0, "drop": -9.0, "light": Color(0.95, 0.36, 0.22), "power": 0.0, "beams": 0.1,
	"ambient": Color(0.36, 0.36, 0.60), "fill": 0.74, "fog": Color(0.115, 0.095, 0.15), "thick": 0.012, "mist": 0.014, "mist_tone": Color(0.58, 0.55, 0.80),
	"high": Color(0.035, 0.035, 0.07), "mid": Color(0.10, 0.075, 0.125), "low": Color(0.30, 0.085, 0.065), "sun": Color(0.75, 0.18, 0.10),
	"open": 1.05, "colour": 1.05, "bite": 1.0, "wide": 0.0, "stars": 0.2, "far": Color(0.045, 0.04, 0.065), "eyes": 2.0}
const MOONRISE: Dictionary = {"rim": 0.80, "turn": 206.0, "drop": -12.0, "light": Color(0.62, 0.72, 1.0), "power": 0.0, "beams": 0.1,
	"ambient": Color(0.32, 0.36, 0.64), "fill": 0.74, "fog": Color(0.08, 0.08, 0.13), "thick": 0.0125, "mist": 0.015, "mist_tone": Color(0.52, 0.56, 0.86),
	"high": Color(0.02, 0.022, 0.045), "mid": Color(0.055, 0.055, 0.095), "low": Color(0.12, 0.065, 0.085), "sun": Color(0.85, 0.55, 0.42),
	"open": 1.05, "colour": 1.0, "bite": 0.0, "wide": 1.0, "stars": 0.6, "far": Color(0.028, 0.03, 0.05), "eyes": 2.4}
const NIGHT: Dictionary = {"rim": 1.00, "turn": 207.0, "drop": -21.0, "light": Color(0.70, 0.79, 0.96), "power": 2.1, "beams": 0.16,
	"ambient": Color(0.29, 0.35, 0.52), "fill": 0.92, "fog": Color(0.034, 0.045, 0.068), "thick": 0.0145, "mist": 0.013, "mist_tone": Color(0.55, 0.63, 0.80),
	"high": Color(0.008, 0.010, 0.020), "mid": Color(0.022, 0.029, 0.047), "low": Color(0.052, 0.066, 0.090), "sun": Color(0.92, 0.84, 0.68),
	"open": 1.10, "colour": 0.86, "bite": 0.0, "wide": 1.0, "stars": 1.0, "far": Color(0.011, 0.015, 0.025), "eyes": 3.0}
const PALE: Dictionary = {"rim": 0.60, "turn": 100.0, "drop": -14.0, "light": Color(0.80, 0.86, 0.86), "power": 0.0, "beams": 0.1,
	"ambient": Color(0.42, 0.48, 0.56), "fill": 0.74, "fog": Color(0.17, 0.19, 0.205), "thick": 0.016, "mist": 0.020, "mist_tone": Color(0.66, 0.72, 0.78),
	"high": Color(0.09, 0.10, 0.125), "mid": Color(0.18, 0.19, 0.205), "low": Color(0.28, 0.26, 0.235), "sun": Color(0.55, 0.52, 0.46),
	"open": 1.02, "colour": 0.84, "bite": 1.0, "wide": 0.0, "stars": 0.2, "far": Color(0.09, 0.10, 0.11), "eyes": 1.8}


## The look at `clock` ticks into the cycle.
static func at(clock: float, spec: Dictionary) -> Dictionary:
	var s := clock / 60.0
	var day := float(spec["day"])
	var dusk := day + float(spec["dusk"])
	var night := dusk + float(spec["night"])
	var dawn := night + float(spec["dawn"])
	var moonset := MOONRISE.merged({"turn": 188.0}, true)
	var keys: Array = [[0.0, GREY], [day * 0.60, GREY], [day * 0.85, EMBER], [day, EMBER], [lerpf(day, dusk, 0.6), SUNK],
		[lerpf(day, dusk, 0.6) + 0.01, SUNK.merged({"turn": MOONRISE["turn"], "drop": MOONRISE["drop"], "light": MOONRISE["light"]}, true)],
		[lerpf(day, dusk, 0.8), MOONRISE], [dusk, NIGHT], [night, NIGHT], [lerpf(night, dawn, 0.4), moonset],
		[lerpf(night, dawn, 0.4) + 0.01, moonset.merged({"turn": PALE["turn"], "drop": PALE["drop"], "light": PALE["light"]}, true)],
		[lerpf(night, dawn, 0.6), PALE], [dawn, GREY]]
	for i: int in keys.size() - 1:
		if s <= float(keys[i + 1][0]):
			return _between(keys[i][1], keys[i + 1][1], smoothstep(float(keys[i][0]), float(keys[i + 1][0]), s))
	return GREY


static func _between(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var out := {}
	for key: String in a:
		out[key] = lerp(a[key], b[key], k)
	return out
