class_name ArtBlow
extends Resource
## One stroke inside an art: where the iron goes, on which ticks, and what it does to whoever it meets. Only data; ArtRunner
## strikes with it. The iron passes: each of them is hit on the tick it gets to them, not all at once.

enum Shape { SWEEP, LINE, WAVE }   # an arc round him, a thrust ahead, a ring that runs out along the ground
enum Mark { NONE, ARC, DOWN, CRACK, WAVE }   # what is left hanging in the air or on the ground (ArtsView)

@export var shape: Shape = Shape.SWEEP
@export var first: int = 10                 ## ticks from the start of the art
@export var last: int = 14
## SWEEP: degrees from straight ahead, to his left above 0. The iron is at `from_deg` on the first tick and at `to_deg` on the last.
@export var from_deg: float = -90.0
@export var to_deg: float = 90.0
@export var angles: PackedFloat32Array      ## SWEEP: where it really is on each tick, read off the drawn body; empty: evenly
@export var reach: float = 3.4              ## metres from his middle; WAVE: from where it starts
@export var half_width: float = 0.5         ## LINE
@export var ahead: float = 0.0              ## WAVE: metres before him where it starts

@export_group("What it does")
@export var damage: float = 20.0
@export var poise: float = 14.0
@export var push: float = 4.0
@export var most: int = 0                   ## no more of them than this, the nearest first; 0: everyone
@export var fells_mass: float = 0.0         ## breaks the stance of anyone up to this heavy, whatever is left of it
@export var lift: float = 0.0
@export var lift_grade: int = 1             ## grade of the art from which it lifts
@export var points_only: bool = false       ## the man's rule: who has come in under the points only gets the shaft
@export var stops_mass: float = 0.0         ## breaks off the blow of anyone up to this heavy who is winding up
@export var opens: int = 0                  ## and leaves him standing open for so many ticks, as a parry does
@export var opens_big: int = 0              ## from the second grade the great ones too
@export var to_winding: float = 1.0         ## times the poise it takes from someone in the middle of his own blow
@export var to_big: float = 1.0             ## times the poise it takes from the great ones, who are too heavy to be thrown about
@export var to_broken: float = 1.0          ## times the damage to someone already broken
@export var broken_grade: int = 1           ## and the grade from which it does
@export var mends: float = 0.0              ## life it gives him back, once, if it meets someone
@export var sharpens: bool = false          ## once it has met someone, all his arts can be used again
@export var gives_grade: int = 2            ## the grade from which it does either
## Stone stops every blow. Only what is not iron may say otherwise, and it must say why.
@export var through_stone: String = ""

@export_group("How it is shown")
@export var by: StringName                  ## what strikes, if it is not what strikes in the rest of the art: "iron", "claw_l", "jaws"
@export var weight: int = 1                 ## strength of the impact, as in HitImpact
@export var mark: Mark = Mark.ARC
@export var tilt: float = 0.0               ## radians the mark leans about the way of the blow


## Where the iron points on this tick, in degrees.
func angle_at(tick: int) -> float:
	if not angles.is_empty():
		return angles[clampi(tick - first, 0, angles.size() - 1)]
	return lerpf(from_deg, to_deg, inverse_lerp(float(first), maxf(first + 1.0, last), float(tick)))


## Whether it has got to someone `dist` metres off (to the near side of him) and `off` degrees round, by this tick.
func passed(tick: int, dist: float, off: float, slack: float) -> bool:
	match shape:
		Shape.SWEEP:
			var a := angle_at(maxi(first, tick - 1))   # only where the iron is: who comes into its reach after it has gone by is not struck
			var b := angle_at(tick)
			return dist <= reach and off >= minf(a, b) - slack and off <= maxf(a, b) + slack
		Shape.LINE:
			return dist <= reach * minf(1.0, float(tick - first + 1) / maxf(1.0, last - first)) + 0.001
		_:
			return dist <= reach * minf(1.0, float(tick - first + 1) / (last - first + 1)) + 0.001
