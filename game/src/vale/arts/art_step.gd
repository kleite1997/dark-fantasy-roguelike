class_name ArtStep
extends Resource
## A stretch of ground an art covers. It is walked, never jumped to: ValeSim._carry_him has the last word, so walls hold.

@export var first: int = 0
@export var last: int = 10
@export var metres: float = 1.5
@export var gap: float = 1.2           ## stops this far from whoever is ahead (from his near side); below 0: goes on through
@export var side: float = 0.0          ## degrees from straight ahead it goes, to his left above 0; his face stays where it is
@export var ease_out: bool = false     ## most of it at the beginning, as after a push
@export var gathers: int = 0           ## ticks it takes to get up to speed, from standing: nothing this heavy starts at a run

## Off when ones: how much of its metres it may be shortened and lengthened to, so that he ends `aims` metres
## from the near side of who is ahead when it begins. It never turns him and never goes round the walls.
@export var fits: Vector2 = Vector2.ONE
@export var aims: float = 1.5


## What its metres are to be multiplied by, with someone `away` metres off (INF: nobody).
func fitted(away: float) -> float:
	return clampf((away - aims) / metres, fits.x, fits.y) if is_finite(away) and fits != Vector2.ONE and metres > 0.0 else 1.0


## Metres on this tick.
func on(tick: int) -> float:
	if tick < first or tick > last:
		return 0.0
	var n := last - first + 1
	if gathers > 0:
		var g := mini(gathers, n)
		return metres * minf(1.0, float(tick - first + 1) / (g + 1)) / (n - g * 0.5)
	if not ease_out:
		return metres / n
	var a := float(tick - first) / n
	var b := float(tick - first + 1) / n
	return metres * ((1.0 - (1.0 - b) * (1.0 - b)) - (1.0 - (1.0 - a) * (1.0 - a)))
